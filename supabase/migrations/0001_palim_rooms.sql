-- PALIM cooperative rooms.
-- Clients never write tables directly: every mutation goes through a
-- SECURITY DEFINER RPC that validates membership and marks server-side.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Profiles (pseudonymous: an anonymous auth user + a display label)
-- ---------------------------------------------------------------------------

create table if not exists public.palim_profiles (
    user_id      uuid primary key references auth.users (id) on delete cascade,
    palim_id     text not null check (palim_id ~ '^PAL-[A-F0-9]{4,8}$'),
    display_name text not null check (char_length(display_name) between 2 and 24),
    created_at   timestamptz not null default now(),
    last_seen    timestamptz not null default now()
);

alter table public.palim_profiles enable row level security;

drop policy if exists "own profile read" on public.palim_profiles;
create policy "own profile read" on public.palim_profiles
    for select to authenticated
    using (user_id = auth.uid());

drop policy if exists "own profile update" on public.palim_profiles;
create policy "own profile update" on public.palim_profiles
    for update to authenticated
    using (user_id = auth.uid())
    with check (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- Rooms
-- ---------------------------------------------------------------------------

create table if not exists public.palim_rooms (
    id         uuid primary key default gen_random_uuid(),
    code       text not null unique check (code ~ '^[A-Z2-9]{6}$'),
    host_id    uuid not null references auth.users (id) on delete cascade,
    subject    text not null check (char_length(subject) between 3 and 32),
    topic_ids  text[] not null check (array_length(topic_ids, 1) between 1 and 12),
    mode       text not null default 'duel' check (mode in ('duel', 'coop')),
    status     text not null default 'lobby' check (status in ('lobby', 'active', 'finished')),
    round      integer not null default 1 check (round between 1 and 20),
    created_at timestamptz not null default now(),
    expires_at timestamptz not null default now() + interval '6 hours'
);

create index if not exists palim_rooms_code_idx on public.palim_rooms (code);
create index if not exists palim_rooms_expiry_idx on public.palim_rooms (expires_at);

create table if not exists public.palim_room_players (
    room_id      uuid not null references public.palim_rooms (id) on delete cascade,
    user_id      uuid not null references auth.users (id) on delete cascade,
    display_name text not null check (char_length(display_name) between 2 and 24),
    score        integer not null default 0 check (score between 0 and 10000),
    answered     integer not null default 0 check (answered between 0 and 200),
    joined_at    timestamptz not null default now(),
    primary key (room_id, user_id)
);

create table if not exists public.palim_room_answers (
    id          bigserial primary key,
    room_id     uuid not null references public.palim_rooms (id) on delete cascade,
    user_id     uuid not null references auth.users (id) on delete cascade,
    topic_id    text not null check (char_length(topic_id) between 3 and 64),
    question_id text not null check (char_length(question_id) between 3 and 96),
    correct     boolean not null,
    ms          integer not null check (ms >= 0 and ms < 900000),
    marks       integer not null default 0 check (marks between 0 and 2),
    created_at  timestamptz not null default now(),
    unique (room_id, user_id, question_id)
);

alter table public.palim_rooms enable row level security;
alter table public.palim_room_players enable row level security;
alter table public.palim_room_answers enable row level security;

-- Membership helper used by every policy.
create or replace function public.palim_is_member(p_room_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
    select exists (
        select 1 from public.palim_room_players
        where room_id = p_room_id and user_id = auth.uid()
    );
$$;

drop policy if exists "members read room" on public.palim_rooms;
create policy "members read room" on public.palim_rooms
    for select to authenticated
    using (public.palim_is_member(id));

drop policy if exists "members read players" on public.palim_room_players;
create policy "members read players" on public.palim_room_players
    for select to authenticated
    using (public.palim_is_member(room_id));

drop policy if exists "members read answers" on public.palim_room_answers;
create policy "members read answers" on public.palim_room_answers
    for select to authenticated
    using (public.palim_is_member(room_id));

-- No insert/update/delete policies: all writes happen inside the RPCs below.
revoke insert, update, delete on public.palim_rooms from authenticated;
revoke insert, update, delete on public.palim_room_players from authenticated;
revoke insert, update, delete on public.palim_room_answers from authenticated;

-- ---------------------------------------------------------------------------
-- Profile bootstrap on anonymous sign-in
-- ---------------------------------------------------------------------------

create or replace function public.palim_handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.palim_profiles (user_id, palim_id, display_name)
    values (
        new.id,
        coalesce(nullif(new.raw_user_meta_data ->> 'palim_id', ''), 'PAL-' || upper(substr(new.id::text, 1, 6))),
        left(coalesce(nullif(new.raw_user_meta_data ->> 'display_name', ''), 'Learner'), 24)
    )
    on conflict (user_id) do nothing;
    return new;
end;
$$;

drop trigger if exists palim_new_user on auth.users;
create trigger palim_new_user
    after insert on auth.users
    for each row execute function public.palim_handle_new_user();

-- ---------------------------------------------------------------------------
-- Room code generator
-- ---------------------------------------------------------------------------

create or replace function public.palim_new_code()
returns text
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
    alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    candidate text := '';
    i integer;
begin
    for attempt in 1..24 loop
        candidate := '';
        for i in 1..6 loop
            candidate := candidate || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
        end loop;
        if not exists (select 1 from public.palim_rooms where code = candidate) then
            return candidate;
        end if;
    end loop;
    raise exception 'could not allocate a room code';
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: create a room
-- ---------------------------------------------------------------------------

create or replace function public.palim_create_room(
    p_subject text,
    p_topic_ids text[],
    p_display_name text,
    p_mode text default 'duel'
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
    v_room public.palim_rooms;
    v_name text := left(coalesce(nullif(trim(p_display_name), ''), 'Learner'), 24);
    v_topics text[];
begin
    if auth.uid() is null then
        return jsonb_build_object('error', 'Sign in required');
    end if;
    v_topics := coalesce(p_topic_ids, '{}');
    if array_length(v_topics, 1) is null
       or array_length(v_topics, 1) < 1
       or array_length(v_topics, 1) > 12 then
        return jsonb_build_object('error', 'A room needs 1 to 12 topics');
    end if;
    if p_mode not in ('duel', 'coop') then
        return jsonb_build_object('error', 'Unknown room mode');
    end if;

    insert into public.palim_rooms (code, host_id, subject, topic_ids, mode, status)
    values (public.palim_new_code(), auth.uid(), p_subject, v_topics, p_mode, 'lobby')
    returning * into v_room;

    insert into public.palim_room_players (room_id, user_id, display_name)
    values (v_room.id, auth.uid(), v_name)
    on conflict (room_id, user_id) do update set display_name = excluded.display_name;

    return public.palim_room_snapshot(v_room.id);
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: join a room by code
-- ---------------------------------------------------------------------------

create or replace function public.palim_join_room(
    p_code text,
    p_display_name text
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
    v_room public.palim_rooms;
    v_name text := left(coalesce(nullif(trim(p_display_name), ''), 'Learner'), 24);
    v_count integer;
begin
    if auth.uid() is null then
        return jsonb_build_object('error', 'Sign in required');
    end if;

    select * into v_room
    from public.palim_rooms
    where code = upper(trim(p_code))
      and expires_at > now()
      and status <> 'finished';

    if v_room.id is null then
        return jsonb_build_object('error', 'That code did not open a room');
    end if;

    select count(*) into v_count from public.palim_room_players where room_id = v_room.id;
    if v_count >= 4 and not exists (
        select 1 from public.palim_room_players
        where room_id = v_room.id and user_id = auth.uid()
    ) then
        return jsonb_build_object('error', 'That room is full');
    end if;

    insert into public.palim_room_players (room_id, user_id, display_name)
    values (v_room.id, auth.uid(), v_name)
    on conflict (room_id, user_id) do update set display_name = excluded.display_name;

    return public.palim_room_snapshot(v_room.id);
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: snapshot
-- ---------------------------------------------------------------------------

create or replace function public.palim_room_snapshot(p_room_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
    v_room public.palim_rooms;
    v_players jsonb;
begin
    if auth.uid() is null or not public.palim_is_member(p_room_id) then
        return jsonb_build_object('error', 'Not in that room');
    end if;

    select * into v_room from public.palim_rooms where id = p_room_id;
    if v_room.id is null then
        return jsonb_build_object('error', 'Room not found');
    end if;

    select coalesce(jsonb_agg(jsonb_build_object(
        'name', display_name,
        'score', score,
        'answered', answered,
        'you', user_id = auth.uid()
    ) order by score desc, joined_at asc), '[]'::jsonb)
    into v_players
    from public.palim_room_players
    where room_id = p_room_id;

    return jsonb_build_object(
        'room_id', v_room.id,
        'code', v_room.code,
        'subject', v_room.subject,
        'topic_ids', to_jsonb(v_room.topic_ids),
        'mode', v_room.mode,
        'status', v_room.status,
        'round', v_room.round,
        'you_are_host', v_room.host_id = auth.uid(),
        'players', v_players
    );
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: answer, leave, finish
-- ---------------------------------------------------------------------------

create or replace function public.palim_submit_answer(
    p_room_id uuid,
    p_topic_id text,
    p_question_id text,
    p_correct boolean,
    p_ms integer,
    p_marks integer
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
    v_room public.palim_rooms;
    v_marks integer := greatest(0, least(coalesce(p_marks, 0), 2));
begin
    if auth.uid() is null or not public.palim_is_member(p_room_id) then
        return jsonb_build_object('error', 'Not in that room');
    end if;
    select * into v_room from public.palim_rooms where id = p_room_id;
    if v_room.id is null or v_room.status = 'finished' then
        return jsonb_build_object('error', 'That round is closed');
    end if;
    if p_topic_id <> all (v_room.topic_ids) then
        return jsonb_build_object('error', 'That topic is not in this room');
    end if;
    -- A mark can only be awarded when the answer is right.
    if not coalesce(p_correct, false) then
        v_marks := 0;
    end if;

    insert into public.palim_room_answers (room_id, user_id, topic_id, question_id, correct, ms, marks)
    values (p_room_id, auth.uid(), p_topic_id, p_question_id, coalesce(p_correct, false),
            greatest(0, least(coalesce(p_ms, 0), 899000)), v_marks)
    on conflict (room_id, user_id, question_id) do nothing;

    update public.palim_room_players
    set score = score + v_marks,
        answered = answered + 1
    where room_id = p_room_id and user_id = auth.uid();

    if v_room.status = 'lobby' then
        update public.palim_rooms set status = 'active' where id = p_room_id;
    end if;

    return public.palim_room_snapshot(p_room_id);
end;
$$;

create or replace function public.palim_leave_room(p_room_id uuid)
returns jsonb
language plpgsql
volatile
security definer
set search_path = public
as $$
begin
    if auth.uid() is null then
        return jsonb_build_object('error', 'Sign in required');
    end if;
    delete from public.palim_room_players
    where room_id = p_room_id and user_id = auth.uid();
    return jsonb_build_object('ok', true);
end;
$$;

create or replace function public.palim_finish_round(p_room_id uuid, p_won boolean)
returns jsonb
language plpgsql
volatile
security definer
set search_path = public
as $$
declare
    v_room public.palim_rooms;
begin
    if auth.uid() is null or not public.palim_is_member(p_room_id) then
        return jsonb_build_object('error', 'Not in that room');
    end if;
    select * into v_room from public.palim_rooms where id = p_room_id;
    if v_room.id is null then
        return jsonb_build_object('error', 'Room not found');
    end if;
    if v_room.host_id = auth.uid() then
        update public.palim_rooms
        set status = 'finished'
        where id = p_room_id;
    end if;
    return public.palim_room_snapshot(p_room_id);
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants: RPCs are the only door
-- ---------------------------------------------------------------------------

revoke all on function public.palim_create_room(text, text[], text, text) from public;
revoke all on function public.palim_join_room(text, text) from public;
revoke all on function public.palim_room_snapshot(uuid) from public;
revoke all on function public.palim_submit_answer(uuid, text, text, boolean, integer, integer) from public;
revoke all on function public.palim_leave_room(uuid) from public;
revoke all on function public.palim_finish_round(uuid, boolean) from public;
revoke all on function public.palim_is_member(uuid) from public;

grant execute on function public.palim_create_room(text, text[], text, text) to authenticated;
grant execute on function public.palim_join_room(text, text) to authenticated;
grant execute on function public.palim_room_snapshot(uuid) to authenticated;
grant execute on function public.palim_submit_answer(uuid, text, text, boolean, integer, integer) to authenticated;
grant execute on function public.palim_leave_room(uuid) to authenticated;
grant execute on function public.palim_finish_round(uuid, boolean) to authenticated;
grant execute on function public.palim_is_member(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Housekeeping
-- ---------------------------------------------------------------------------

create or replace function public.palim_expire_rooms()
returns integer
language sql
volatile
security definer
set search_path = public
as $$
    with gone as (
        delete from public.palim_rooms where expires_at < now() returning 1
    )
    select count(*)::int from gone;
$$;
