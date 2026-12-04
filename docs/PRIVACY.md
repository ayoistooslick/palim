# Privacy

PALIM is built for students, so it collects as little as it can and keeps the rest on the device.

## What is stored on the device

| File | Contents |
| --- | --- |
| `user://profile.json` | A random pseudonym (`PAL-XXXXXX`), an optional display name the learner types, XP, level, streak, per-topic mastery, recall dates, completed episode ids, badge ids, co-op round count. |
| `user://sync_queue.json` | Answers waiting to be sent when a room is offline: topic id, question id, correctness, elapsed ms, marks, timestamp. Emptied on flush. |
| `user://palim-<topic>.png` | The share card the learner asked for, if they used Share. |
| `user://supabase.json` | Optional local override of the backend URL/key. |

There is no account, no email, no phone number, no address, no contact list, no location, no
camera, no microphone and no advertising identifier. The Android manifest requests internet access
only.

## What leaves the device, and only when

- Co-op rooms: an anonymous Supabase user id (created by anonymous sign-in), the display name the
  learner chose, the room code, and answers with correctness, elapsed time and marks.
- A shared card, but only through the Android share sheet, to the app the learner picks.

Nothing is uploaded for solo play, including the profile, mastery and recall schedule.

## Why a pseudonym

Rooms need to show who is in them, not who someone is offline. Supabase anonymous auth gives a
throwaway user id; PALIM adds a generated `PAL-XXXXXX` label. The display name is editable at any
time in Profile.

## Server-side protections

- Row level security on every table.
- No client insert/update/delete grants: all writes go through `SECURITY DEFINER` RPCs that check
  membership, room state and that the topic belongs to the room.
- Scores and marks are clamped server-side; a wrong answer always scores zero.
- Realtime channels are private and readable only by members of that room.
- Rooms expire after six hours.

## What PALIM deliberately does not have

- No public chat, no direct messages, no friend requests.
- No leaderboards that expose a learner beyond their room.
- No ads, no in-app purchases, no loot boxes, no gambling mechanic, no energy timers.
- No third-party analytics or crash SDKs.

## Deleting data

- **Erase this profile** in Profile removes the local profile and creates a fresh pseudonym on next
  launch. It cannot be undone.
- **Leaving a room** removes that membership; room answers are deleted with the room when it
  expires.
- Uninstalling the app removes every file PALIM created on the device.

## Children

The app is aimed at senior secondary students preparing for WAEC. It asks for no personal details,
so it can be used without a guardian creating an account. There is no user-to-user messaging.
