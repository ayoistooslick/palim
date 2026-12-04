# Multiplayer

PALIM rooms are small, private and scored by the server. They use Supabase (Postgres + anonymous
auth + Realtime), but the game never talks to Supabase directly outside one transport file.

## Transport boundary

`scripts/net/transport.gd` defines `PalimTransport`:

```gdscript
ensure_session(palim_id, display_name)
create_room(subject_id, topic_ids, display_name, mode)
join_room(code, display_name)
leave_room()
submit_answer(topic_id, question_id, correct, ms, marks)
finish_round(won)
publish_state(state)
```

with `session_ready`, `room_ready`, `room_snapshot`, `players_changed`, `round_event`, `status` and
`failed` signals. `Net` chooses a transport at boot:

- `SupabaseTransport` when `config/supabase.json` has an `http…` url (or `user://supabase.json`
  overrides it at runtime);
- `OfflineTransport` otherwise — solo rooms that work with no network, and the same code path the
  UI already uses.

Implementing the same contract over Nakama or a custom server means one new file and one branch in
`Net._ready()`. Nothing in `scripts/ui/` imports Supabase.

## Supabase setup

1. Create a Supabase project.
2. Run the migrations in order, either with the Supabase CLI (`supabase db push`) or by pasting them
   into the SQL editor:
   - `supabase/migrations/0001_palim_rooms.sql` — tables, RLS, RPCs, profile trigger;
   - `supabase/migrations/0002_realtime.sql` — Realtime authorization policies.
3. Enable **anonymous sign-ins** (Authentication → Providers → Anonymous). PALIM never asks for an
   email, phone number or password.
4. Put the project URL and the **anon** key into `config/supabase.json`:

   ```json
   { "url": "https://<ref>.supabase.co", "anon_key": "<public anon key>" }
   ```

   The anon key is a public client key. It is safe in the APK because every table is protected by
   RLS and every write is an RPC. The service role key is never used by the client.

Without step 4 the app stays fully playable offline; nothing dead-ends.

## Data model

| Table | Purpose |
| --- | --- |
| `palim_profiles` | `user_id`, pseudonym `palim_id`, display label. Created by a trigger on `auth.users`. |
| `palim_rooms` | 6-character `code`, host, subject, 1–12 topic ids, `duel`/`coop` mode, `lobby`/`active`/`finished`, expiry. |
| `palim_room_players` | Membership, display name, score, answered count. Primary key `(room_id, user_id)`. |
| `palim_room_answers` | One row per (room, user, question) with topic, correctness, elapsed ms, marks. Unique constraint makes resubmission idempotent. |

All three room tables have RLS enabled. Read policies allow only room members
(`palim_is_member(room_id)`); there is no insert/update/delete policy at all, and those grants are
revoked. A client cannot write a score directly.

## RPCs (SECURITY DEFINER)

| RPC | Rules enforced server-side |
| --- | --- |
| `palim_create_room(p_subject, p_topic_ids, p_display_name, p_mode)` | Signed-in user, 1–12 topics, valid mode; generates a unique code; inserts the host as a player; returns a snapshot. |
| `palim_join_room(p_code, p_display_name)` | Code exists, not expired, not finished, room has fewer than 4 players; upserts membership. |
| `palim_room_snapshot(p_room_id)` | Member only; returns room state and the player list ordered by score. |
| `palim_submit_answer(p_room_id, p_topic_id, p_question_id, p_correct, p_ms, p_marks)` | Member only, room open, topic actually in the room; marks are clamped to 0–2 and forced to 0 when the answer is wrong; one row per question; updates score and answered atomically. |
| `palim_leave_room(p_room_id)` | Removes the caller's membership only. |
| `palim_finish_round(p_room_id, p_won)` | Only the host can close the room. |

`palim_is_member` is SECURITY DEFINER with a pinned `search_path`, so policies cannot recurse
through `palim_room_players`.

## Realtime

After a room is created or joined, the client opens one private channel per room: channel
`room:<room_id>` (wire topic `realtime:room:<room_id>`), with `private: true` and the access token in
the join payload.

`0002_realtime.sql` restricts both `select` and `insert` on `realtime.messages` to authenticated
users who are members of that room:

```sql
realtime.topic() = 'room:' || p.room_id::text
```

A non-member's join is rejected, and the transport reports the refusal instead of pretending it is
connected. Presence lists who is in the room; broadcast carries room state and round events.
Authoritative scores never travel over the channel — they come back in the RPC snapshot.

## Offline-first behaviour

- `Net.submit()` queues every answer in `user://sync_queue.json` when offline, then flushes the
  queue on `session_ready` once online. Replaying an answer is safe because of the unique
  `(room, user, question)` constraint and `on conflict do nothing`.
- Episodes, mastery, streaks and recall scheduling never touch the network at all; they live in
  `user://profile.json`.
- With no credentials the co-op screen still hosts and joins local rooms through
  `OfflineTransport`, so the mode is demonstrable without a backend.

## What is not claimed

The migrations exist and are written to be applied as-is, but no hosted project was available in
this build, so they have not been executed against Postgres. The Supabase transport is therefore
covered only by compile and instantiation tests, not by a live two-client room. That verification
gap is stated in the README rather than papered over.
