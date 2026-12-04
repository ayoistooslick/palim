# PALIM

**NOTHING LEARNED DISAPPEARS.**

PALIM is a native Android learning campaign for the WAEC 2026/2027 syllabus. It is built with
Godot 4.7.2 (Compatibility renderer, typed GDScript) and ships its content as data, not code.

Five subjects. Every syllabus topic gets its own authored episode. Every episode ends with a
retrieval record and a scheduled recall, so the work you did in October is still there in March.

| Subject | Role | Topics |
| --- | --- | --- |
| General Mathematics | Core | 37 |
| English Language | Core | 31 |
| Physics | Elective | 32 |
| Biology | Elective | 28 |
| Chemistry | Elective | 29 |
| **Total** | | **157 topics / 471 quiz items** |

## What an episode contains

Each of the 157 topics is a twelve-beat episode, authored in `content_src/` and validated before it
can load in the app:

1. **Story cold open** — a named character, a real problem, no exposition dump.
2. **Conflict** — what goes wrong if the idea is missing.
3. **Mission** — the question the episode will answer.
4. **Concept** — the explanation written for that topic, plus its formula.
5. **Diagram** — one of sixteen procedural diagram kinds, drawn from data (no stock art).
6. **Field example** — the idea applied once, concretely.
7. **Worked example** — exam-style solution revealed step by step.
8. **Guided practice** — typed answer with a hint and answer matching.
9. **Recall rush** — a timed four-pair matching game.
10. **Retrieval and exam questions** — three to four questions with explanations and marks.
11. **Story conclusion** — the loop closes in the same world it opened in.
12. **Recall record** — mastery is recorded and the next recall is scheduled.

## Features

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

The suite checks content completeness (12 beats, valid answers, 4 pairs, 3+ worked steps), progress
and recall scheduling, the quiz and recall-rush widgets, all six screens, both transports, and the
share caption. It exits non-zero on any failure and the CI job fails with it.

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
tools/              build_content.py, validate_content.py, make_icons.py, ci_configure_godot.py
data/               generated shipping content (curriculum.json, subjects/*.json, badges.json)
scripts/autoload/   Content, Progress, Net
scripts/net/        PalimTransport, SupabaseTransport, OfflineTransport
scripts/ui/         theme kit, screen base, main shell, screens/
scripts/game/       diagram, quiz, recall rush
scripts/services/   share card renderer
supabase/           SQL migrations: schema, RLS, RPCs, Realtime policies
tests/              headless suite and its scene
docs/               architecture, content, multiplayer, privacy, build, syllabus sources
```

## Verification status

What has actually been run on this codebase:

- `tools/build_content.py` and `tools/validate_content.py` pass for all 157 topics.
- `godot --headless --import` completes without script errors.
- The headless suite reports **50 passed, 0 failed**.
- A debug APK exports, is signed with the Android debug key, and contains all five subject packs,
  the curriculum, badges and fonts (`ng.palim.campaign`, `minSdkVersion 24`).

What has **not** been verified, and is not claimed:

- The app has not been run on a physical device or emulator, and no screen has been visually
  inspected. Layout, touch targets and font rendering are unverified.
- The Supabase migrations have not been applied to a hosted project, because no project URL or
  keys were provided. Multiplayer has only been exercised through `OfflineTransport` in tests.
- `.github/workflows/android.yml` has not executed yet; it is written and committed, but no CI run
  has happened.

## Licence and content

The engine code is original. The fonts are Inter and Fraunces under the SIL Open Font License
(`assets/fonts/OFL-*.txt`). PALIM is not affiliated with WAEC; syllabus sections were mapped from
published syllabus copies recorded in [docs/SYLLABUS_SOURCES.md](docs/SYLLABUS_SOURCES.md).
