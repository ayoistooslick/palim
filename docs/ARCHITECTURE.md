# Architecture

PALIM is one Godot scene (`scenes/main.tscn`) plus three autoloads. Everything else is either a
screen pushed onto a stack, a self-contained widget, or data.

```
data/*.json ──► Content (autoload) ──► screens
                                      ▲
user://profile.json ──► Progress ─────┤
                                      │
Net (autoload) ──► PalimTransport ────┘
                    ├── SupabaseTransport
                    └── OfflineTransport
```

## Autoloads

| Autoload | Script | Contract |
| --- | --- | --- |
| `Content` | `scripts/autoload/content.gd` | Read-only content database. Loads `curriculum.json`, `subjects/*.json` and `badges.json` at boot, indexes topics by id and by subject, exposes `subjects`, `topic(id)`, `topics_for(subject)`, `all_topic_ids()`, `badge_catalog()`, `load_errors`. Never mutated. |
| `Progress` | `scripts/autoload/progress.gd` | Owns `user://profile.json`: pseudonym, XP, level, streak and best streak, per-topic mastery, SM-2 recall entries, completed episodes, badges, co-op counters. Emits `changed` after every write. All UI state that survives a restart lives here. |
| `Net` | `scripts/autoload/net.gd` | The only multiplayer surface the UI touches. Picks a transport at boot from `config/supabase.json` (or `user://supabase.json`), mirrors room snapshots, emits `room_changed` / `players_changed` / `round_event`, and keeps the offline answer queue. |

## Screens

`scripts/ui/main.gd` is the shell: it owns the screen stack, the safe-area insets, toasts and the
Android back gesture. Screens extend `PalimScreen` (`scripts/ui/screen.gd`), which provides:

- `page(title, eyebrow, show_back)` — builds the scrolling page body and returns its column;
- `go(screen, args)`, `back()`, `toast(text)`;
- `subject_id` and `topic_id` fields, filled by whoever pushes the screen.

Screens are plain `.gd` files instantiated at runtime, never `PackedScene`s, so a new screen is one
file and one `preload` in its parent.

| Screen | Role |
| --- | --- |
| `home_screen.gd` | Campaign entry: daily goal, streak, subject list, recall queue, co-op entry. |
| `subject_screen.gd` | Sections and topics for one subject with per-topic mastery. |
| `episode_screen.gd` | The fifteen-beat mission player: brief, scene, decision, intel, metaphor, apply, test, diagram, field, worked, guided, rush, exam, debrief, recall. |
| `recall_screen.gd` | Daily recall session over due topics. |
| `room_screen.gd` | Host/join, lobby, round, result for co-op rooms. |
| `share_screen.gd` | Renders the 1080×1350 card, copies the caption, opens the share sheet. |
| `profile_screen.gd` | Pseudonym, stats, badges, privacy note, profile reset. |

## Widgets and services

- `scripts/game/diagram.gd` — sixteen procedural diagram kinds (`vector`, `apparatus`, `circuit`,
  `graph`, `cell`, `molecule`, …) drawn with `_draw()` from labels and topic data.
- `scripts/game/quiz.gd` — option buttons, per-question explanation, marks, `answered` /
  `progressed` / `finished` signals.
- `scripts/game/recall_rush.gd` — 50-second four-pair matching game with a penalty clock.
- `scripts/services/share.gd` — builds the share card in a `SubViewport`, writes a PNG to
  `user://`, and sends the caption through an Android `ACTION_SEND` intent (clipboard fallback on
  desktop).

## Theming

`scripts/ui/kit.gd` (`PalimKit`) is the single source of the palette, the two typefaces, spacing,
cards, meters, buttons and the display/body text helpers. Palette: ink `#111217`, paper `#F2EFE8`,
lime `#D5F36B`, muted `#777780`, violet `#6158A6`, clay `#E98C69`. Each subject has an accent drawn
from that set; nothing hard-codes a hex outside `kit.gd`.

## Content and code are separate

Shipping content is JSON under `data/`, generated from `content_src/` by `tools/build_content.py`.
The engine never contains topic prose, quiz text or syllabus lists. That keeps the campaign
re-authorable without touching GDScript and makes the validator the only gate for content quality.
See [CONTENT.md](CONTENT.md).

## Progress model

- An episode records accuracy across its quiz bank; mastery blends that with recall strength.
- `Progress.MASTERED_AT = 80`: at or above 80 a topic counts as mastered.
- `Progress.DAILY_GOAL = 8` is the daily episode target behind the streak.
- Recall uses an SM-2-style schedule: a good recall lengthens the interval, a miss shortens it.
- XP and level come from completed work only; there is no purchasable or randomised reward.

## Multiplayer transport boundary

`PalimTransport` (`scripts/net/transport.gd`) is the interface: `ensure_session`, `create_room`,
`join_room`, `leave_room`, `submit_answer`, `finish_round`, `publish_state`, plus the signals
`session_ready`, `room_ready`, `room_snapshot`, `players_changed`, `round_event`, `status`,
`failed`. The UI knows nothing beyond that, so replacing Supabase with Nakama means one new file
that implements the same contract. Details in [MULTIPLAYER.md](MULTIPLAYER.md).

## Tests

`tests/test_main.tscn` runs `tests/test_runner.gd` as the main scene rather than through
`--script`, because autoloads are only instantiated for a scene run. The runner asserts content
completeness, walks every beat of one episode per subject, exercises progress and recall maths,
drives the quiz and recall-rush widgets, builds every screen, and checks both transports and the
share caption. Any failure calls `quit(1)`, which is what CI gates on.
