# PALIM

**NOTHING LEARNED DISAPPEARS.**

Palim, is a native Android game for the WAEC 2026/2027 syllabus: a landscape 2D platformer
wrapped in the campaign, curriculum and progress systems described below. You ride the **Nightline**, a bus
route through five Nigerian districts, and every syllabus topic is a mission with a place, a
cast, a problem and a consequence. It is built with Godot 4.7.2 (Compatibility renderer, typed
GDScript) and ships its content as data, not code.

Five districts: Ìjà-Ilé (Mathematics), Ìwé Lane (English), Ìnà Ridge (Physics), Ọ̀gàn Creek
(Biology) and Sábà Works (Chemistry). A visible player character, a discoverable route map,
mission boards, crew bonds, skills, fits and recall all sit on the same saved profile. Every
mission ends with a retrieval record and a scheduled recall, so the work you did in October is
still there in March.

## The game

The app opens on the PALIM title screen and **PLAY** drops you into a full landscape 2D platform
level: momentum run-and-jump movement, enemies, moving platforms, spikes, a checkpoint and
parallax scenery, where WAEC terminals physically block the route until you answer a real
exam-bank question. The terminal shows the topic's field note first, then the question; a correct
answer opens the gate and records mastery, a wrong one explains the method and lets you retry.

* Level 1 — *The Board That Lied* (Ọjà-Ìlé, Mathematics, number bases), two gates, 150 s par.
* Level 2 — *The Fan That Would Not Fit* (Ìnà Ridge, Physics, measurement), its own authored route.
* Every district episode launched from the hub now routes into the level for its topic.

```bash
godot --path .                                                       # play
godot --headless --path . res://tests/game_smoke.tscn                # 34 gameplay checks
godot --headless --path . res://tests/test_main.tscn                 # 98 app/curriculum checks
```

Android: `dist/palim-debug.apk` — landscape-locked, `ng.palim.campaign`, minSdk 24.
Engine choice, level-authoring legend, controls, art attribution and an honest verification
report (what was and was not tested) live in [docs/PLATFORMER.md](docs/PLATFORMER.md).

The tone and the teaching method are documented: [docs/VOICE.md](docs/VOICE.md) for the cast,
dialogue and slang rules, and [docs/CONTENT_STYLE.md](docs/CONTENT_STYLE.md) for missions,
decisions and the five-step metaphor contract.

| Subject | Role | Topics |
| --- | --- | --- |
| General Mathematics | Core | 37 |
| English Language | Core | 31 |
| Physics | Elective | 32 |
| Biology | Elective | 28 |
| Chemistry | Elective | 29 |
| **Total** | | **157 topics / 471 quiz items** |

## What an episode contains

Each of the 157 topics is a fifteen-beat mission, authored in `content_src/` and validated before
it can load in the app:

1. **Brief** — codename, title, stakes, objective, giver, crew and reward.
2. **Cold open** — a specific place, a problem already in motion, three to six dialogue lines.
3. **Decision** — three defensible options with XP, focus or bond consequences.
4. **Intel** — the accurate explanation, key ideas and formula the exam will use.
5. **Metaphor** — the street image, the concept name and the real definition.
6. **Apply** — use the concept inside the mission's situation.
7. **Test** — a new case that cannot be answered by repeating the definition.
8. **Diagram** — one of sixteen procedural diagram kinds, drawn from data (no stock art).
9. **Field example** — the idea applied once, concretely.
10. **Worked example** — exam-style solution revealed step by step.
11. **Guided practice** — typed answer with a hint and answer matching.
12. **Recall rush** — a timed four-pair matching game.
13. **Exam** — three to four explained questions with marks, recorded against the topic.
14. **Debrief** — the choice returns, the cast reacts, mastery and reward show.
15. **Recall record** — mastery is recorded and the next recall is scheduled.

## Features

- **The Nightline** — a home hub with the recommended run, a tappable district map, side jobs and
  the crew, plus a full route screen and per-district mission boards.
- **A visible player** — procedural portrait, five accents, five fits, a room and a profile.
- **Character-driven missions** — ten recurring characters with separate voices, decisions that
  change the debrief, crew bond, items and skills.
- **Metaphor-first teaching** — 46 street-to-science devices across the five subjects, each with
  an apply step and a transfer test. Slang never replaces the definition.
- **Campaign map** per subject, section by section, with mastery per topic.
- **Mastery tracking** — episode accuracy and recall strength combine into a 0–100 mastery value;
  a topic is marked mastered at 80.
- **Daily recall** — SM-2-style scheduling with a due queue, streak, best streak and XP levels.
- **Cooperative rooms** — 6-character codes, 1–4 players, duel or co-op modes, server-validated
  answers through Supabase RPCs, and a fully playable offline solo room when no project is
  configured.
- **Share cards** — a 1080×1350 PNG rendered on device plus a caption, sent through the Android
  share sheet.
- **18 badges**, a pseudonymous profile, and no chat, no direct messages, no ads, no gambling.

## Run it

Requires Godot **4.7.2** (standard build) and Python 3.10+ for the content pipeline.

```bash
python3 tools/build_content.py      # content_src/*.py  ->  data/*.json
python3 tools/validate_content.py   # hard gate: refuses incomplete topics
godot --headless --path . --import  # import fonts, art, icons
godot --path .                      # play on desktop
```

`config/supabase.json` is empty by default. With empty credentials the app boots in offline mode,
and co-op rooms run locally against `OfflineTransport`. See [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md)
to turn on real rooms.

## Test it

```bash
godot --headless --path . res://tests/test_main.tscn
```

The suite checks content completeness (15-beat missions, valid answers, 4 pairs, 3+ worked steps),
the world layer, progress and recall scheduling, the quiz and recall-rush widgets, every screen,
both transports, and the share caption. It currently reports **83 passed, 0 failed** and exits
non-zero on any failure.

## Build the APK

```bash
export JAVA_HOME=/path/to/jdk17
export ANDROID_HOME=/path/to/android-sdk
python3 tools/ci_configure_godot.py
mkdir -p build
godot --headless --path . --export-debug "Android" build/palim-debug.apk
```

`tools/ci_configure_godot.py` writes the JDK/SDK/keystore paths Godot keeps in its editor settings.
[.github/workflows/android.yml](.github/workflows/android.yml) does the whole thing on a clean
runner: installs Godot 4.7.2 and its export templates, validates content, imports, runs the tests,
exports, verifies the signature and uploads the APK as an artifact.

## Repository map

```
content_src/        authored syllabus content (Python DSL, one file per subject)
content_src/world.py  districts, characters, decisions, metaphors, mission generation
tools/              build_content.py, validate_content.py, serve_web.py, make_icons.py
data/               generated content (curriculum.json, world.json, subjects/*.json, badges.json)
scripts/autoload/   Content, Progress, Net
scripts/net/        PalimTransport, SupabaseTransport, OfflineTransport
scripts/ui/         theme kit, screen base, main shell, avatar/backdrop/district art, route map
scripts/ui/screens/ home, map, subject board, 15-beat mission, crew, recall, profile, room
scripts/game/       diagram, quiz, recall rush
scripts/services/   share card renderer
supabase/           SQL migrations: schema, RLS, RPCs, Realtime policies
tests/              headless suite and its scene
docs/               architecture, content, multiplayer, privacy, build, syllabus sources
```

## Verification status

What has actually been run on this codebase:

- `tools/build_content.py` and `tools/validate_content.py` pass: 5 subjects, 157 topics, 471 quiz
  items, 5 districts, 10 characters and 46 metaphors.
- `godot --headless --import` completes without script errors.
- The headless suite reports **83 passed, 0 failed**.
- The Web export loads in the cloud browser at a 430 x 932 phone viewport. The home hub, mission
  brief, cold open and dialogue, decision with consequences, intel, metaphor, apply feedback and
  the `Number Bases` mission flow were visually inspected.
- A debug APK previously exported, was signed with the Android debug key, and contains all five
  subject packs, the curriculum, badges and fonts (`ng.palim.campaign`, `minSdkVersion 24`).

What has **not** been verified, and is not claimed:

- No physical device or emulator run. Touch behaviour on Android, system back, the share sheet and
  the Android soft keyboard are unverified.
- The full 15-beat mission has not been played to the exam and debrief in the browser; the timed
  rush and the final recall record were exercised by the headless suite, not visually.
- The map, crew, recall, profile and room screens have not all been visually reviewed.
- Every district and every one of the 157 missions has not been read end to end; the content
  validator and the generated mission data are the coverage gate.
- The Supabase migrations have not been applied to a hosted project, because no project URL or
  keys were provided. Multiplayer has only been exercised through `OfflineTransport` in tests.
- `.github/workflows/android.yml` has not executed; no CI run has happened.

## Licence and content

The engine code is original. The fonts are Inter and Fraunces under the SIL Open Font License
(`assets/fonts/OFL-*.txt`). PALIM is not affiliated with WAEC; syllabus sections were mapped from
published syllabus copies recorded in [docs/SYLLABUS_SOURCES.md](docs/SYLLABUS_SOURCES.md).
