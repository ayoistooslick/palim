# PALIM's playable platformer

PALIM is now a landscape 2D side-scrolling platform game built in Godot 4.7.2. The game loads the
same curriculum (`content_src/` → `data/`), the same `Content`, `Progress` and `Net` autoloads and
the same saved learner profile as the rest of the app. What changed is the play layer: it is a real
level with terrain collision, momentum, enemies, moving platforms, parallax scenery, checkpoints and
WAEC terminals that gate the route.

## Engine decision

**Open Surge was investigated first and rejected for this project.** The source was cloned and read,
not just the README:

* Its Android support is a manual cross-compile pipeline, not a switch. `src/misc/android/scripts/`
  contains `pull_allegro.sh`, `build_allegro.sh`, `pull_deps.sh`, `build_deps.sh`,
  `build_surgescript.sh`, `build_opensurge.sh`, `build_java.sh`, `assemble_package.sh` and
  `sign_apk.sh`, driven by `set_ndk.sh` / `set_sdk.sh`. Producing an APK means building Allegro and
  its dependencies (freetype, ogg, vorbis, physfs) for Android with the NDK before the game and the
  Java shell can be assembled.
* The engine has **no networking at all**. `grep` over the engine sources finds no HTTP client, no
  socket or getaddrinfo call, and the SurgeScript runtime contains no networking primitives. That
  matters because PALIM's progress is synced through the `Net` autoload to a hosted backend; inside
  SurgeScript that would have to be reimplemented as a new C engine module.
* Branding a standalone APK is possible (the Android project ships its own assets and game data),
  but the cost is a bespoke NDK toolchain plus a C module for backend sync, and every future
  curriculum/quiz UI would then have to be built in SurgeScript's small 2D object API.

Those two facts — bespoke NDK toolchain and no network layer for the existing backend — are enough
to fail the "standalone Android + educational integration" test, so the second route was taken.

**Godot 4.7.2** was already the project's engine, was already installed with Android export
templates, and preserves every existing PALIM system unchanged. The level structure follows the
layout of the CC0 Godot 2D platformer that was suggested as a fallback: a title screen, a level
scene, data-driven level chunks and a results screen. No code or art from that repository is copied
here; all gameplay scripts, level data and art choices in this repository are PALIM's own.

No Open Surge code, art, music or level design is used, so nothing here is derived from GPL-3.0
source and no Sonic assets are involved. The evaluation above is a reading of the upstream project.

## What is actually playable

Run `scenes/game/title.tscn` (the project's main scene) and press **Enter** / **PLAY**.

* **Title screen** with the route card, the district, the topic and the two exam gates.
* **One complete level** — *The Board That Lied* (Ọjà-Ìlé, Mathematics, `math.number_bases`) — a
  156-tile-wide route stitched from six 26-tile segments, built on a `TileMapLayer` with 8-way
  terrain autotiling, ramps, one-way ledges and pits.
* **Momentum movement**: acceleration, friction, a speed cap, variable jump height, coyote time, jump
  buffering and a roll. The hero is an animated sprite (idle, run, jump, fall) with dust particles.
* **Camera** that follows horizontally with a look-ahead, clamped to the level.
* **Scenery**: gradient sky, tiled clouds, two layers of baked parallax hills and trees, grass and
  stone terrain, decorations (fences, crates, torches, mushrooms, signs).
* **Objects**: coins, knowledge shards, spike hazards, springs, a walker enemy, a flying enemy, a
  moving platform, a checkpoint torch, two WAEC terminals and a finish flag.
* **WAEC terminals**: each gate shows a field note (the topic's key ideas, formula and explanation),
  then one question from the topic's real quiz bank with its marks. A correct answer opens the gate
  and records the attempt through `Progress.record_gate()`; a wrong answer explains the method and
  lets the learner retry. The gate is a physical wall — you cannot pass it by jumping.
* **Checkpoint**: the torch lights and respawn moves to it.
* **Finish**: the flag opens a results panel with time, coins, shards, gates, XP and mastery, saved
  to the profile through `Progress.record_level()`.
* **Touch controls** (left, right, jump, roll) on screen for phones, plus keyboard
  (arrows / A-D, Space, Shift, E, Esc).

Level 2, *The Fan That Would Not Fit* (Ìnà Ridge, Physics, `phys.measurement`), has its own authored
segments, its own stone palette and its own two gates. Every district episode launched from the hub
routes into the level for its topic (`PalimLevels.for_topic()`), falling back to level 1.

## Level authoring

`scripts/game/platform/levels.gd` holds each level as sixteen 26-character rows per segment,
stitched left to right. The legend is the comment block at the top of that file:

| glyph | meaning | glyph | meaning |
| --- | --- | --- | --- |
| `.` / space | sky | `g` | ground |
| `#` | solid block | `W` | brick wall (gatehouse) |
| `a` `b` | shallow ramps | `x` `y` | steep ramps |
| `=` | one-way ledge | `c` | coin |
| `*` | knowledge shard | `n` | sign |
| `^` | spikes | `S` | spring |
| `w` | walker | `E` | flyer |
| `M` | moving platform | `K` | checkpoint |
| `1` `2` | WAEC terminal 1 / 2 | `P` | player spawn |
| `F` | finish flag | | |

A gatehouse is an arch: brick rows above, a two-tile doorway at ground level with the terminal's
collision inside it, so solving the gate is the only way through.

## Build and test

```bash
godot --headless --path . --import                                   # register new class_name scripts
godot --headless --path . res://tests/game_smoke.tscn                # gameplay: 34 checks
godot --headless --path . res://tests/test_main.tscn                 # app + curriculum: 98 checks
godot --headless --path . --export-debug "Web" build/web/index.html  # browser build
JAVA_HOME=... ANDROID_HOME=... godot --headless --path . --export-debug "Android" build/palim-debug.apk
```

The gameplay suite builds the real title screen and the real level scene, spawns the hero, runs,
jumps, lands, walks through an opened gate, activates the checkpoint, answers the gates, finishes the
route and asserts the clear was written to the profile. It is a test of the game scene, not of the
level editor.

## Android build

`dist/palim-debug.apk` (also `build/palim-debug.apk`) is the current build.

| property | value |
| --- | --- |
| package | `ng.palim.campaign` |
| version | 1.0.0 (code 1) |
| min / target SDK | 24 / 36 |
| orientation | `android.hardware.screen.landscape` (declared by the activity, verified with `aapt dump badging`) |
| size | ~57 MB (debug build, arm64 + arm32 + x86_64) |
| signature | debug keystore |

## Verification status — read this honestly

**Verified**

* Both headless suites pass (34/34 gameplay, 98/98 app/curriculum).
* The level was played in a real browser build at 1280×720 through the cloud browser: title → run →
  jump → gate prompt → WAEC terminal → correct answer → gate opens → checkpoint lights → terminal 2.
  Screenshots are in `artifacts/shots/` (`10-title.png`, `50-mid.png`, `60-panel.png`,
  `62-answer.png`, `63-gate-open.png`).
* The APK builds, is signed, and its manifest declares landscape, `ng.palim.campaign`, minSdk 24.

**Not verified here**

* No Android device or emulator is available in this environment (no KVM, no GPU, no X11), so the
  APK has **not** been installed and launched on Android. Touch controls were exercised with mouse
  input on the web build, which is not the same as a finger on a phone.
* Hosted multiplayer/Supabase sync is untouched by this work and was not re-tested.
* Frame rate, battery and memory on a low-end phone are unknown.

## Licensing and attribution

* Engine: Godot Engine 4.7.2, MIT.
* Art, tiles and sound effects: **Kenney, "New Platformer Pack" (1.0, 2025), CC0 1.0**, in
  `assets/kenney/new-platformer/` together with its original `License.txt`. The UI font is the
  project's existing bundled font.
* Parallax strips in `assets/palim/bg/` are baked from that CC0 pack by `tools/bake_backgrounds.py`.
* Curriculum, quiz items and all PALIM text: the project's own, under the repository licence.
* Open Surge (GPL-3.0) and `godot_2d_platformer` (CC0) were evaluated as foundations; no code or
  assets from either are included.
