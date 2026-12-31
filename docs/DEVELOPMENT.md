# Working on Don't Drop It!

The game lives in [game](../game). Import [project.godot](../game/project.godot) in **Godot 4.8 stable** and run the project with F5. The standard editor is enough. It will extract embedded textures, make import sidecars and populate `.godot` on the first launch. Allow the import to finish. The game uses the OpenGL Compatibility renderer. It has no network service.

For a clean check from the repository root, set `GODOT` to the 4.8 executable on your path.

```sh
GODOT=godot4.8
"$GODOT" --headless --path game --import
"$GODOT" --headless --path game -s res://tests/game.gd -- --qa - fast
"$GODOT" --path game
```

A checkout that was imported before `bake.gd` existed keeps its old, slower models. Delete the generated sidecars and import again. New models need nothing special.

```sh
find game -name '*.glb.import' -delete
"$GODOT" --headless --path game --import
```

## Where to change things

| Area | Start here | Contract |
|---|---|---|
| Screen flow | [main scene](../game/main.tscn), [game](../game/play/game.gd), [actions](../game/play/actions.gd), [browse](../game/play/browse.gd), [runtime](../game/play/runtime.gd) | Input maps to commands. Runtime owns a single 3D scene, the persistent mixer, a profile and a canvas. The QA pilot is injected by tests. |
| Interface | [interface](../game/ui/interface.gd), [logbook](../game/ui/logbook.gd), [gauges](../game/ui/gauges.gd), [workshop](../game/ui/workshop.gd), [jobs](../game/ui/jobs.gd) | Registered hit areas provide mouse targets and keyboard or pad focus. Inspect both compact and wide aspect ratios. |
| Orders | [dispatch](../game/play/dispatch.gd), [roadbook](../game/play/roadbook.gd), [course](../game/play/course.gd) | Job IDs and model IDs are different. Jobs 0–55 are the career. The freight key is 1000 plus the cargo ID. Preserve existing IDs across saves. |
| Motion | [drive](../game/play/drive.gd), [balance](../game/play/balance.gd), [encounters](../game/play/encounters.gd), [twist](../game/play/twist.gd) | Simulate at 60 Hz. Presentation and camera motion use a separate clock. Distance runs along a surveyed road. Positive offsets are to the driver’s right. Each load uses a row in `Balance.FEEL`. A truck can yaw in flight, but steering only changes its trajectory on landing. |
| Controls | [bindings](../game/play/bindings.gd), [game](../game/play/game.gd), [runtime](../game/play/runtime.gd) | Each finger owns its contact. Convert screen coordinates to canvas units once. Consume short taps on the first physics tick, clear held controls on pause and cancel interrupted touches. |
| Delivery | [journey](../game/play/journey.gd), [dock](../game/play/dock.gd), [accident](../game/play/accident.gd) | Staged load, pickup, driving, crash or recovery, arrival, handoff, payout. Award a receipt only once, even when returning from the photo camera. |
| Truck fitting | [depot](../game/play/depot.gd), [rig](../game/play/rig.gd), [barn](../game/play/barn.gd), [service](../game/play/service.gd) | Preview and fitted parts use the same slots. Keep saved equipment separate from a job loan. |
| World | [valley](../game/play/valley.gd), [roadside](../game/play/roadside.gd), [dressing](../game/play/dressing.gd), [acts](../game/play/acts.gd), [clouds](../game/play/clouds.gd), [habitat](../game/play/habitat.gd) | Respect road clearances. Use deterministic seeds for scenery and keep interactive subjects independent of detail settings. |
| Photos | [postcards](../game/play/postcards.gd), [fieldbook](../game/play/fieldbook.gd) | The album stores local PNGs and metadata. Safari credit comes from seeing a target on the right route through the lens. |
| Saves | [profile](../game/play/profile.gd), [bindings](../game/play/bindings.gd) | Keep old profiles readable. Write and check a temporary file before rotating `user://bluebell.cfg.previous`. Use an isolated profile for tests. |
| Art | [asset cache](../game/play/assets.gd), [library](../game/inspection/library.gd), [authoring](../authoring/README.md) | GLBs, marker data and book JSON are versioned together. Use the library to load and tint instances. GLB sidecars and extracted textures are regenerated. [bake.gd](../game/inspection/bake.gd) joins the painted surfaces of each model while Godot imports it. |
| Audio | [audio guide](AUDIO.md), [mixer](../game/audio/mixer.gd), [soundtrack](../game/play/soundtrack.gd) | Keep loop points, bus assignment, region beds and sound captions in sync. |

## Regression checks

Run scripts from the repository root after import. Each test exits nonzero on a failed assertion. Also check the log for Godot errors, especially when changing shaders and resource paths. Most scripts run headlessly. Use a rendering display for the album, readable UI and visual checks. The `--` separator matters.

```sh
test_game() { script="$1"; shift; "$GODOT" --headless --path game -s "res://tests/$script.gd" -- "$@"; }
test_game profile
test_game dispatch
test_game course
test_game rig
test_game collection
test_game stress
test_game feel
test_game handling
test_game camera
test_game thumbs --qa
test_game handmade
test_game handmade career
test_game handmade freight
test_game rush
test_game sharpness
test_game usage
test_game game --qa - career fast
mkdir -p build/reports
test_game journey all report "$PWD/build/reports/roads.json"
test_game roles "$PWD/build/reports/roads.json" "$PWD/build/reports/roles.json"
test_game live_inputs --qa "$PWD/build/reports/signal.wav"
"$GODOT" --headless --path game -s res://audio/check_mix.gd
"$GODOT" --path game -s res://tests/safari.gd -- --qa "$PWD/build/reports/safari" all high
"$GODOT" --path game -s res://tests/render_cost.gd -- --qa "$PWD/build/reports/cost" 0,16,32 0,1,2 capture
```

`handling` checks brake taps, both slide rewards, jump lines and landings, the opening assist, recovery, fish catches, cooling pools and chases. `camera` checks that the driver can see each cooling pool on both rocket routes with 1.3 seconds left to turn. `thumbs` sends simultaneous touch events through the running game, including drags, cancelled contacts, page swipes and taps shorter than a frame. For a physical phone check, hold Go, sweep the steering pad, pause with both thumbs down and resume with neither pressed. The truck should coast with both arrows and both pedals released.

`handmade` covers the first story delivery and the five special orders. Add `career` for all 56 story orders or `freight` for the 187 repeatable orders. Each route gets one run at full throttle with no steering, 12 casual runs and 12 sharp runs. At least four casual drivers must finish. On standard-width roads, at most nine casual drivers and at least three sharp drivers must save every piece. Only jobs listed in `LEAD_FOOT` can pass with a perfect full-gas run.

`level` estimates the difficulty values in [levels](../game/play/levels.gd). Check the affected orders again after changing `Balance.FEEL`, a route or a rule. To isolate one order, run `test_game handmade 4`. For a group, use `test_game handmade 16,3000,1303`.

`playthrough` drives the shipped game with key presses. On Linux, replay the first cake delivery and the aquarium at 30 Hz using a fresh temporary profile. Check the log for the result of each run. Remove `--headless` to watch the drive or record it with Godot Movie Maker.

```sh
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 30 -s res://tests/playthrough.gd -- sharp 120
```

`rush` drives the endless mode until it ends and checks the [goals](../game/play/missions.gd), the daily order and their saves.

`usage` lists every model the game can load during play and fails if any of the 1,500 has no place. Give a homeless model a spot in a roadside scene in [corners](../game/play/corners.gd), in the prop lists of [dressing](../game/play/dressing.gd), or as a road piece in [roadbook](../game/play/roadbook.gd).

The journey report counts model instantiations while driving. The roles test adds the garage and scripted spills. It deliberately excludes model browsing. The collection test opens every model independently and exercises the actions. Passing the driving tests establishes that a control sequence can finish each order. It says nothing about how easy a course feels for a new player.

## Package a desktop build

Install the **4.8 stable export templates** and use Python 3.10 or newer with Git. The helper exports the **committed revision** into a temporary project. Commit intended changes first. Leave about 10 GB free for a full build.

```sh
python authoring/package.py --godot "$GODOT"
python authoring/package.py --verify
# A subset or a different revision
python authoring/package.py --godot "$GODOT" --ref main --out build/preview Linux Godot
```

Find the zips and checksums under `build/dist` and logs and unwrapped executables under `build/export`. The source zip contains only the Godot project and a short guide. The desktop zips contain the game, a control card and built-in third-party licences. The [packager](../authoring/package.py) checks zip integrity, executable architecture, PCK directory and checksums, resource links, all model IDs and all 131 sound streams. An ad hoc signature is used on macOS. The Windows build is unsigned. A public release needs target-platform testing and appropriate signing and notarization.

The optional Linux export check requires python-xlib, Pillow, Xvfb and xauth. Run on a private display. The script presses real keys, waits for visible states, saves screenshots, sends a window close event and checks for a new save and a clean exit. It does not invoke the game's test interface.

```sh
xvfb-run -a -s "-screen 0 1280x800x24" python authoring/release_check.py build/export/Linux/DontDropIt.x86_64
```

## Publish the browser version

Every change to the game on `main` is built and published to [GitHub Pages](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/) by [the workflow](../.github/workflows/web.yml). To try it locally, install the web export templates, then build and serve the folder.

```sh
mkdir -p build/Web
"$GODOT" --headless --path game --export-release Web
python authoring/web.py build/Web
python -m http.server --directory build/Web
```

[web.py](../authoring/web.py) splits the pack into 512 KB parts, and [pack.js](../authoring/web/pack.js) downloads them as the game reads them. The garage loads first and the career follows ahead of the player. Its docstring shows how to renew the loading order after large changes to the jobs.

A browser stops the picture while it compiles a graphics program. [shaders.js](../authoring/web/shaders.js) therefore prepares the programs in [shaders.json](../authoring/web/shaders.json) during the download. Renew that list after changing shaders or materials, or updating Godot. An old list never breaks the game. It only brings back some short freezes.

```sh
python authoring/shaders.py "$GODOT"
```

[sharpness.gd](../game/play/sharpness.gd) lowers the resolution of the 3D view, never of the interface, while a computer cannot keep up. `render_cost` prints the draw calls and triangles of a job. Keep an eye on both after adding scenery: in the browser each draw call costs processor time.

## Capture the gameplay reel

[The camera script](../game/tests/trailer.gd) drives real orders with an isolated profile, arranged unlocks and the test driver. It renders at 30 fps in Godot Movie Maker. Use a graphics display, a filesystem with symlink support and a separate output directory. Keep the AVI and its matching log together. Movie Maker always writes engine audio. The capture mutes the music bus so the [editor](../authoring/trailer.py) can play one uninterrupted original track under the synchronized engine, cargo and environment sounds.

```sh
python authoring/trailer.py capture build/first.avi --godot "$GODOT"
python authoring/trailer.py sheet build/first.avi build/frames.jpg cake spill crash finish
python authoring/trailer.py edit build/first.avi build/gameplay.mp4
# Optional retake of a single sequence
python authoring/trailer.py capture build/second.avi --godot "$GODOT" --shots finish
python authoring/trailer.py edit build/first.avi build/take2.mp4 --replace build/second.avi --only finish
```

The contact sheet requires Pillow. The edit uses FFmpeg with libx264 and the built-in AAC encoder. Capture can run far below real time with a software renderer. The output is 1280 × 720 with a 48 kHz stereo track.

## GitHub playtest archive

The `windows-playtest` branch contains only the Windows build pieces and launch instructions. Its GitHub ZIP avoids the full asset history. The ordinary Windows export ZIP from [package.py](../authoring/package.py) already has the two final files.

To reproduce the download folder from a verified package, supply a fresh target directory.

```sh
python authoring/windows_download.py build/dist/Dont-Drop-It-Windows-x86_64.zip build/download
```

The [splitter](../authoring/windows_download.py) writes consecutive binary pieces, a short guide, the original SHA-256 values and an ASCII command file with an explicit list for Windows `copy /b`. The command file checks both assembled sizes, leaves existing builds alone and does not launch the game. After unpacking on Windows run `Assemble.cmd`, compare the results to `SHA256.txt` and open the EXE.
