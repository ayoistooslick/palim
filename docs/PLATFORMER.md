# PALIM's playable platformer

PALIM's play layer is a landscape 2D side-scrolling platform game built in Godot 4.7.2. It loads the
same curriculum (`content_src/` → `data/`), the same `Content`, `Progress` and `Net` autoloads and
the same saved learner profile as the rest of the app. Everything below the play layer — the
campaign, the syllabus, mastery, recall, the backend and multiplayer — is unchanged.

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
templates, and preserves every existing PALIM system unchanged.

No Open Surge code, art, music or level design is used, so nothing here is derived from GPL-3.0
source and no Sonic assets are involved. Sonic games were studied for *feel and level grammar*; no
Sonic art, audio, level data or code is present.

## Art direction: risograph West Africa

The look is flat paper-cut colour, chunky ink outlines, visible paper grain and a warm print
vignette. It is original art generated from code so the whole set is reproducible and consistent:

* `tools/artforge.py` draws the hero puppet sheet (26 frames: idle, run cycle, jump, fall, roll,
  skid, hurt, cheer, spindash), the portrait, the paper grain and the vignette, then bakes the five
  district parallax sets and recolours the terrain sheets.
* Every district swaps sky gradient, cloud bank, far silhouette, mid landmark and near foreground,
  plus its own soil and rim colour. The five districts do not share a palette.
* The hero, "Adaeze", is a puppet built from the same flat-shape vocabulary as the world, with a
  satchel, wrap and cap so she reads at 90 px tall.

## The five districts

| District | Place | Subject | Route | Par |
| --- | --- | --- | --- | --- |
| Mathematics | Ọjà-Ìlé market | number bases | *The Board That Lied* | 150 s |
| Physics | Ìnà Ridge | measurement / Newton's laws | *The Fan That Would Not Fit* | 205 s |
| Chemistry | Sábà Works | pH and indicators | *The River Remembers* | 200 s |
| Biology | Ẹgàn Creek | photosynthesis | *The Wilting Plot* | 200 s |
| English | Ìwé Lane | register and audience | *The Word That Would Not Open* | 190 s |

Each route is a different shape: the market rises and falls over stall roofs, the ridge starts high
and steps down to a rail, the works is a straight vat hall broken by an outflow trench, the creek is
a chain of floating garden islands, and the lane is a tight rooftop zig-zag. They share the rules,
not the layout.

Every one of the 157 topics maps to its subject's district through `PalimLevels.for_topic()`, and the
exact topic is carried into the gates and the trial by `PalimGameLevel.requested_topic`, so an
English episode on register still asks register questions.

## Subject mechanics

None of these is a quiz pop-up. Each one is a physical object in the world that has to be operated.

| Subject | Mechanic | What the player does | What it teaches |
| --- | --- | --- | --- |
| Mathematics | **Tally pads** | Three pads carry tallies in different bases; jump the one that matches the board | place value and base conversion |
| Physics | **Crate on plate** | Push a crate onto a pressure plate to open a barrier; mass and friction both matter | force, mass, inertia |
| Chemistry | **pH match** | Read the vat's indicator colour, then carry the reagent whose pH neutralises it | the indicator scale |
| Biology | **Sun vine** | Collect light motes and plant them in the vine's nodes; the vine grows into a bridge | light, water and CO₂ in photosynthesis |
| English | **Word door** | Choose the register that fits the audience on the door's plaque | register, tone, audience |

A wrong operation is not a pop-up: the pads strike, the crate slides back, the vine wilts, the door
refuses. The gate terminals still exist and still ask real exam-bank questions; the trial is the
teaching, the gate is the assessment.

## What is playable

Run `scenes/game/title.tscn` (the project's main scene) and press **Enter** / **PLAY**, or open the
map and pick a district episode.

* Momentum movement: acceleration, friction, a speed cap, variable jump height, coyote time, jump
  buffering, a roll that tucks under hazards, and a spindash charged by holding roll.
* Slopes and one-way ledges, alternate upper routes, hidden shard pockets and ring trails.
* Rings replace hearts: hit and they scatter, and can be recovered before they fade.
* Checkpoints, springs, dash pads, breakable crates, walkers, flyers, moving platforms.
* WAEC terminals are physical walls — the route cannot be jumped past.
* Touch controls (left, right, roll, jump) sized for thumbs and inset for notches and gesture bars;
  keyboard (arrows / A-D, Space, Shift, E, Esc) on desktop.
* Pause, results and the profile write-back through `Progress.record_level()`.

## Level authoring

`scripts/game/platform/levels.gd` holds each district as eight authored 24-character segments of 18
rows, stitched left to right. The legend is the comment block at the top of that file:

| glyph | meaning | glyph | meaning |
| --- | --- | --- | --- |
| `g` | ground (filled below) | `#` | solid block |
| `W` | brick pillar | `a` `b` `/` | ramps |
| `=` | one-way ledge | `~` | breakable brick |
| `c` | ring | `*` | knowledge shard |
| `P` | player spawn | `F` | finish flag |
| `K` | checkpoint | `S` | spring |
| `>` | dash pad | `M` | moving platform |
| `m` | vertical lift | `^` | spikes |
| `E` | walker | `B` | flyer |
| `1` `2` | knowledge gate (quiz) | `n` | sign |
| `Q` | tally bridge (maths) | `R` | mass on a plate (physics) |
| `V` | pH match (chemistry) | `L` | light vine (biology) |
| `D` | set the word (english) | | |

A gatehouse is an arch: brick rows above, a three-tile doorway at ground level with the terminal's
collision in it, so solving the gate is the only way through. `PalimLevels.rows()` repairs any
segment seam that would leave a chasm wider than a jump, so an authored route can never be
impossible.

## Build and test

```bash
godot --headless --path . --import                                   # register new class_name scripts
godot --headless --path . res://tests/game_smoke.tscn                # gameplay: 105 checks
godot --headless --path . res://tests/test_main.tscn                 # app + curriculum: 98 checks
godot --headless --path . --export-debug "Web" build/web/index.html  # browser build
JAVA_HOME=... ANDROID_HOME=... godot --headless --path . --export-debug "Android" build/palim-debug.apk
```

The gameplay suite builds the real title screen and the real level scene for all five districts,
runs, jumps, lands, solves each trial, walks through an opened gate, activates the checkpoint, pauses,
finishes the route, checks the HUD and asserts that all 157 topics resolve to a district.

## Android build

`dist/palim-debug.apk` (also `build/palim-debug.apk`) is the current build.

| property | value |
| --- | --- |
| package | `ng.palim.campaign` |
| version | 1.0.0 (code 1) |
| min / target SDK | 24 / 36 |
| orientation | landscape, declared by the activity |
| size | 62 MB (debug build, arm64 + arm32 + x86_64) |
| signature | debug keystore |

## Verification status — read this honestly

**Verified**

* Both headless suites pass: 105/105 gameplay, 98/98 app and curriculum.
* The five districts were played in the Web build in the cloud browser at 1280×720 with real key
  input: run, jump, land, fall and respawn, and the world was inspected frame by frame from
  screenshots. Evidence: `artifacts/shots/f-level_01_market.png`, `g-level_02_ridge.png`,
  `h-level_03_works.png`, `g-level_04_creek.png`, `h-level_05_lane.png`.
* The defects those screenshots exposed were fixed and re-checked: terrain that rendered teal, HUD
  touch buttons that landed at the top of the screen, unreadable sign cards, notice cards that
  floated and overlapped, backdrops drawn at foreground scale, a camera that lost the ground on a
  jump, and chasms at segment seams that no jump could clear.
* The APK builds, is signed, declares landscape and `ng.palim.campaign`, and contains the generated
  art, the curriculum and all five district tilesets.

**Not verified here**

* **No Android device or emulator is available in this environment** (no KVM, no GPU, no X11), so
  the APK has **not** been installed or launched on Android. Touch controls were exercised with
  mouse input on the Web build, which is not a finger on a phone. The game is therefore **not
  claimed to be production-ready**; a real-device pass is the remaining gate.
* Frame rate, battery, memory and thermal behaviour on a low-end phone are unmeasured.
* System back, the Android soft keyboard and the share sheet were not exercised on Android.
* Hosted multiplayer and Supabase sync are untouched by this work and were not re-tested.

## Licensing and attribution

* Engine: Godot Engine 4.7.2, MIT.
* Terrain base tiles: **Kenney, "New Platformer Pack" (1.0, 2025), CC0 1.0**, in
  `assets/kenney/new-platformer/` with its `License.txt`, recoloured per district by `artforge.py`.
* Hero, portrait, backgrounds, grain and vignette: original art generated by `tools/artforge.py`.
* Curriculum, quiz items and all PALIM text: the project's own, under the repository licence.
