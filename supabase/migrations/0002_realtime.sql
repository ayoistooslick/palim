-- Realtime authorization for PALIM rooms.
-- The client joins the private channel "room:<room_id>". Supabase reads these
-- policies on realtime.messages before it delivers any broadcast or presence
-- event, so a non-member can neither listen nor publish.

alter table realtime.messages enable row level security;

drop policy if exists "palim members receive room signals" on realtime.messages;
create policy "palim members receive room signals" on realtime.messages
    for select to authenticated
    using (
        realtime.messages.extension in ('broadcast', 'presence')
        and exists (
            select 1
            from public.palim_room_players p
            where p.user_id = auth.uid()
              and realtime.topic() = 'room:' || p.room_id::text
        )
    );

drop policy if exists "palim members send presence" on realtime.messages;
create policy "palim members send presence" on realtime.messages
    for insert to authenticated
    with check (
        realtime.messages.extension in ('broadcast', 'presence')
        and exists (
            select 1
            from public.palim_room_players p
            where p.user_id = auth.uid()
              and realtime.topic() = 'room:' || p.room_id::text
        )
    );

-- Rooms are ephemeral signals only; answers and scores live in the tables and
-- are written exclusively through the security definer RPCs in 0001.
