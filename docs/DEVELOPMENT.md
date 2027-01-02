# Working on Don't Drop It!

[Read the development handoff](HANDOFF.md) for verification results, known issues and device checks.

For the unsigned phone build, see [Run on iPhone](IPHONE.md). For the browser, see [Publish the browser version](#publish-the-browser-version).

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
| Interface | [interface](../game/ui/interface.gd), [logbook](../game/ui/logbook.gd), [gauges](../game/ui/gauges.gd), [workshop](../game/ui/workshop.gd), [jobs](../game/ui/jobs.gd), [garage](../game/ui/garage.gd), [catalog](../game/ui/catalog.gd), [album](../game/ui/album.gd), [driving](../game/ui/twist.gd), [receipt](../game/ui/receipt.gd) | Registered hit areas provide mouse targets and keyboard or pad focus. Inspect both compact and wide aspect ratios. |
| Orders | [dispatch](../game/play/dispatch.gd), [customer replies](../game/play/customers.gd), [roadbook](../game/play/roadbook.gd), [course](../game/play/course.gd) | Job IDs and model IDs are different. Jobs 0–55 are the career. Jobs 3000–3004 are House Specials. Freight keys add 1000 to a cargo ID. Preserve existing IDs across saves. |
| Delivery rules | [errands](../game/play/errands.gd), [rounds](../game/play/rounds.gd), [road cues](../game/ui/signals.gd), [tuning](../game/play/levels.gd), [freight notes](../game/play/freight.gd) | Match the cargo, truck, difficulty and stops before writing a customer’s request. A thumbnail and the road must give the same instruction. |
| Garage goals | [missions](../game/play/missions.gd), [ledger](../game/play/ledger.gd), [settlement](../game/play/profile.gd) | Each page can keep one set of distinct marks for loads, districts or rules. Pay once on crossing a goal. Older saves keep their previous page until promotion. |
| Motion | [drive](../game/play/drive.gd), [balance](../game/play/balance.gd), [encounters](../game/play/encounters.gd), [twist](../game/play/twist.gd) | Simulate at 60 Hz. Presentation and camera motion use a separate clock. Distance runs along a surveyed road. Positive offsets are to the driver’s right. Each load uses a row in `Balance.FEEL`. A truck can yaw in flight, but steering only changes its trajectory on landing. |
| Controls | [bindings](../game/play/bindings.gd), [game](../game/play/game.gd), [runtime](../game/play/runtime.gd) | Each finger owns its contact. Convert screen coordinates to canvas units once. Consume short taps on the first physics tick, clear held controls on pause and cancel interrupted touches. |
| Delivery | [journey](../game/play/journey.gd), [dock](../game/play/dock.gd), [accident](../game/play/accident.gd), [station camera](../game/play/station_view.gd), [porter](../game/play/porter.gd) | Finish and settle once on entry to PARK or SPILL. Skipping the handoff, opening the camera or suspending during the receipt must never change a payment. |
| Truck fitting | [depot](../game/play/depot.gd), [rig](../game/play/rig.gd), [barn](../game/play/barn.gd), [service](../game/play/service.gd) | Preview and fitted parts use the same slots. Keep saved equipment separate from a job loan. |
| World | [valley](../game/play/valley.gd), [roadside](../game/play/roadside.gd), [dressing](../game/play/dressing.gd), [acts](../game/play/acts.gd), [clouds](../game/play/clouds.gd), [habitat](../game/play/habitat.gd) | Respect road clearances. Use deterministic seeds for scenery and keep interactive subjects independent of detail settings. |
| Roadside scenes | [plots](../game/play/corners.gd), [workshop](../game/play/workshop.gd), [river](../game/play/river_service.gd), [sound](../game/play/foley.gd), [courtyards](../game/play/squares.gd) | Reserve a footprint before scattering trees. Face the front edge towards the road. Tie moving parts to the local clock so a retry, camera visit and low frame rate give the same pose. |
| Photos | [postcards](../game/play/postcards.gd), [fieldbook](../game/play/fieldbook.gd), [visits](../game/play/visits.gd), [border](../game/play/print_border.gd) | The album stores local PNGs and metadata. Safari credit comes from seeing a target on the right route through the lens. |
| Saves | [profile](../game/play/profile.gd), [bindings](../game/play/bindings.gd) | Keep old profiles readable. Check both revision markers in the temporary file before rotating `user://bluebell.cfg.previous`. Use an isolated profile for tests. |
| Art | [asset cache](../game/play/assets.gd), [library](../game/inspection/library.gd), [authoring](../authoring/README.md) | GLBs, marker data and book JSON are versioned together. Use the library to load and tint instances. GLB sidecars and extracted textures are regenerated. [bake.gd](../game/inspection/bake.gd) joins the painted surfaces of each model while Godot imports it. |
| Audio | [audio guide](AUDIO.md), [mixer](../game/audio/mixer.gd), [soundtrack](../game/play/soundtrack.gd) | Keep loop points, bus assignment, region beds and sound captions in sync. |

## Regression checks

Run scripts from the repository root after import. Each test exits nonzero on a failed assertion. Also check the log for Godot errors, especially when changing shaders and resource paths. Most scripts run headlessly. Use a rendering display for the album, readable UI and visual checks. The `--` separator matters.

```sh
test_game() { script="$1"; shift; "$GODOT" --headless --path game -s "res://tests/$script.gd" -- "$@"; }
test_game profile
test_game ledger --qa
test_game counter
test_game shop --qa
test_game race_mail --qa
test_game district_stamps --qa
test_game flying_post --qa -
test_game settlement --qa
test_game rematch --qa
test_game replies
test_game rotation --qa
test_game interface --qa -
test_game prints --qa - touch
test_game portraits
test_game pinch --qa
test_game motion
test_game inbetweens
test_game spills
test_game wake
test_game cake
test_game dock dense
test_game dispatch
test_game course
test_game itineraries
test_game bumpers fleet
test_game errands
test_game creamery
test_game escort
test_game flurry
test_game lunch
test_game premiere
test_game crane
test_game polarity
test_game tinsmith
test_game workshops all high
test_game visits --qa
test_game waterways
test_game gardens
test_game squares all high
test_game salute all
test_game outcrops all
test_game location_sound
test_game visits --qa
test_game scenery
test_game turnouts
test_game rig
test_game collection
test_game stress
test_game feel
test_game handling
test_game aquarium
test_game camera
test_game thumbs --qa
test_game touch_routes --qa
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
"$GODOT" --path game --resolution 844x390 -s res://tests/prints.gd -- --qa "$PWD/build/reports/postcard" touch
node --test authoring/web/*.test.cjs
"$GODOT" --headless --path game -s res://audio/check_mix.gd
"$GODOT" --path game -s res://tests/safari.gd -- --qa "$PWD/build/reports/safari" all high
"$GODOT" --path game -s res://tests/render_cost.gd -- --qa "$PWD/build/reports/cost" 0,16,32 0,1,2 capture
```

For a new roadside scene, put the camera and orbit centre in local plot coordinates in `visits.gd`. Face the front of the model towards +Z. Give it a sound in the road mix or the close-up table. Check the high and low parts of the action with the photo controls open. The road clock and the safari book must stay put while the player winds the local key. `test_game visits --qa` checks the invitation, the shutter controls, key bindings, captions, framing data and the return to the same job.

When tuning a job, run `test_game handmade 24` with its internal ID. It drives one flat-out attempt and two groups of twelve simulated drivers. Inspect the distribution, including zero-star spills. A perfect drive should require a choice. A first attempt should usually make it to the door. Try a tall cab, a long trailer and Training before changing the rule for every truck.

`touch_routes` sends two simulated fingers through 13 deliveries, rotating between 24, 30, 40 and 60 Hz. It checks inputs, progress and the wallet. It reports spills separately. The rates control simulation steps and do not measure device performance. To repeat difficult routes, keep the same job IDs, seed count and rates across assist settings.

```sh
test_game touch_routes --qa all
test_game touch_routes --qa all 60 classic
test_game touch_routes --qa all 60 training
test_game touch_routes --qa all uneven
test_game touch_routes --qa 1376 24,30,40,60,90,120 classic 8
test_game touch_routes --qa 1376 24,30,40,60,90,120 training 8
```

Replace `all` with a list such as `0,1257,1360` for a shorter run. The `uneven` test alternates between 30, 60 and 90 Hz with a 130 ms hitch every 271 frames. At 23% and 73% of the route it waits for an active touch, pauses, releases both thumbs and resumes. It checks that time and distance stayed fixed during the pause and neither finger still holds a control.

`cake` follows the character's skinned fingers and cap at four refresh rates and checks the camera inside the wedding tent. `dock dense` seeks through the pickup and arrival animations, including trailer and doorway clearances. `prints` checks the camera and album. With a rendering display it also writes and compares PNGs. Use a disposable profile and leave the actual player’s save directory alone.

`rematch` checks repeated wins, a pause restart, a spill and a change in detail. On an immediate retry, only a matching landscape and route can carry over. Never carry over payments, pickups or the active truck. `replies` checks every receipt against the available type width. `portraits` checks the camera before and after opening Photo mode at the destination, including the couple, cake toppers and launch crew. `pinch` checks zoom and release order when a second contact joins a drag.

`aquarium` checks all three fish on the Bluebell, Lowboy and two trailers at every jump marker, including off-target landings. `handling` checks brake taps, both slide rewards, jump lines and landings, the opening assist, recovery, fish catches, cooling pools and chases. `camera` checks that the driver can see each cooling pool on both rocket routes with 1.3 seconds left to turn. `thumbs` sends simultaneous touch events through the running game, including drags, cancelled contacts, page swipes and taps shorter than a frame. For a physical phone check, hold Go, sweep the steering pad, pause with both thumbs down and resume with neither pressed. The truck should coast with both arrows and both pedals released.

`handmade` covers the first story delivery and the five special orders. Add `career` for all 56 story orders or `freight` for the 187 repeatable orders. Each route gets one run at full throttle with no steering, 12 casual runs and 12 sharp runs. At least four casual drivers must finish. On standard-width roads, at most nine casual drivers and at least three sharp drivers must save every piece. A perfect full-throttle run with no steering fails the test on every route, including the forklift job.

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

Find the zips and checksums under `build/dist` and logs and unwrapped executables under `build/export`. The source zip contains only the Godot project and a short guide. The desktop zips contain the game, a control card and built-in third-party licences. The [packager](../authoring/package.py) checks zip integrity, executable architecture, PCK directory and checksums, resource links, all model IDs and all 162 sound streams. An ad hoc signature is used on macOS. The Windows build is unsigned. A public release needs target-platform testing and appropriate signing and notarization.

The [iPhone guide](IPHONE.md) covers the unsigned Xcode export, privacy checks and hardware testing.

The optional Linux export check requires python-xlib, Pillow, Xvfb and xauth. Run on a private display. The script presses real keys, waits for visible states, saves screenshots, sends a window close event and checks for a new save and a clean exit. It does not invoke the game's test interface.

```sh
xvfb-run -a -s "-screen 0 1280x800x24" python authoring/release_check.py build/export/Linux/DontDropIt.x86_64
```

## Test the shop and postcards

The ordinary export has twelve paint options. The iOS [Test Shop scheme](IPHONE.md#test-the-shop) adds six more. Prices and entitlements come from [the native adapter](../authoring/ios/Counter.swift). A preview, an order request and a verified purchase are separate events. The app can lose an entitlement after a refund. Never infer ownership from the last finish saved to the garage.

With Swift installed, run this from the repository root. It starts a Godot process and a temporary Swift counter. The test substitutes the store decisions and exercises the actual file exchange, wallet, restart handling and local report. It skips the Apple and Google frameworks on Linux.

```sh
cat authoring/ios/Counter.swift authoring/ios/check.swift | GODOT="$(command -v "$GODOT")" swift -
```

To see how often an optional video would appear, finish the story twice with a mock shop. The first driver ignores every offer. The second accepts each one and gets an instant response. The delivery controls must stay available either way. Compare the final wallets, prizes and session counts. The difference in coins should equal 75 times the number of accepted offers.

```sh
"$GODOT" --headless --path game -s res://tests/game.gd -- --qa - career fast offers
"$GODOT" --headless --path game -s res://tests/game.gd -- --qa - career fast offers claim
```

Run the following with a display to check both sides of every truck, the stamp book, Nell’s letters, the purchase and reward screens, and a race with a known time. Each test uses a temporary profile.

```sh
mkdir -p build/reports
for script in paint_fleet district_stamps flying_post shop race_mail; do
    "$GODOT" --path game --resolution 844x432 -s "res://tests/$script.gd" -- --qa "$PWD/build/reports/$script"
done
```

[Flying post](../game/tests/flying_post.gd) drives the cake route, retries after a catch, completes the delivery, reads the receipt twice and collects again on a simulated pre-update profile. It also checks the seven wind-up models and the photo guest. To inspect the timing on a live drive, release both pedals as the swallow arrives. Try the brake next time. A gate or a fish takes priority over the coasting instruction.

[Race links](../game/play/race_mail.gd) use a versioned URL fragment. The receiver samples the sixteen times onto the usual three-metre grid. A link is a friendly target that anyone can edit. Never use it as proof of a performance. The saved personal trace and the temporary rival stay separate. Update the site constant if the Pages origin changes.

[Freight dialogue](../game/play/freight.gd) is indexed by cargo. The first line is the request. Lines one through three correspond to the remaining stars. Run `replies` to check ticket wrapping, receipt wrapping and uniqueness on all jobs.

## Publish the browser version

Every change to the game on `main` is built and published to [GitHub Pages](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/) by [the workflow](../.github/workflows/web.yml). To try it locally, install the web export templates, then build and serve the folder.

```sh
mkdir -p build/Web
"$GODOT" --headless --path game --export-release Web
python authoring/web.py build/Web
python -m http.server --directory build/Web
```

[web.py](../authoring/web.py) splits the pack into 512 KiB parts. [pack.js](../authoring/web/pack.js) fetches the opening resources first. It reads ahead up to 48 parts on a touchscreen, 96 on desktop or eight when the browser requests data savings. Starting the wedding delivery requests the rest of the first route in four parallel transfers at a time. The packing screen counts outstanding parts, including gaps left by out-of-order reads. A failed part falls back to an on-demand read. The timeout needs 120 browser timer callbacks of at least 100 ms each with no progress. A WebGL frame can arrive while network callbacks are still waiting, so counting rendered frames alone can release a half-loaded route. Hiding the tab stops new background requests. See the docstring in `web.py` to regenerate [the resource order](../authoring/web/first.txt) after changing the title or the order of deliveries.

[shaders.js](../authoring/web/shaders.js) prepares the title programs from [shaders.json](../authoring/web/shaders.json) during the download and starts the rest in idle time. Unlisted programs compile on demand. To refresh the list after changing materials, shaders or the engine, install Playwright for Node with Chromium and run the tour. Set `CHROMIUM` to use an existing Chromium executable.

```sh
python authoring/shaders.py "$GODOT"
```

[sharpness.gd](../game/play/sharpness.gd) lowers the resolution of the 3D view, never of the interface, while a computer cannot keep up. `render_cost` prints draw calls and rendered primitives for a job. Check both after adding scenery. Browser draw calls take processor time even on fast graphics hardware.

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

The ordinary Windows ZIP from [package.py](../authoring/package.py) already has the executable and pack. To distribute a large playtest through a Git branch, the optional splitter below keeps each part small enough to commit.

To reproduce the download folder from a verified package, supply a fresh target directory.

```sh
python authoring/windows_download.py build/dist/Dont-Drop-It-Windows-x86_64.zip build/download
```

The [splitter](../authoring/windows_download.py) writes consecutive binary pieces, a short guide, the original SHA-256 values and an ASCII command file with an explicit list for Windows `copy /b`. The command file checks both assembled sizes, leaves existing builds alone and does not launch the game. After unpacking on Windows run `Assemble.cmd`, compare the results to `SHA256.txt` and open the EXE.
