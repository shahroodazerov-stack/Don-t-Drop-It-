# Don’t Drop It! · Development handoff

**1 January 2027** · [Play the web build](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/) · [Previous handoff](https://github.com/shahroodazerov-stack/Don-t-Drop-It-/blob/f39ad36314d5ea0c814838d40b38b0f61e8903ce/docs/HANDOFF.md)

This pass covers the 56 story deliveries, five House Specials and 187 freight orders in Godot 4.8 stable. The unsigned iPhone project passed archive checks on Linux. The next release decision needs an Xcode build, a device pass and playtests with new players.

## Four trips to try

1. **Something blue**. Start with a fresh profile, press **Go** and slide between the steering arrows. Pause with both thumbs down, release them and resume. At the orchard, tap **Total pay** and compare the delivery fee, new stars, tips and bonuses with the wallet. Tap **Again** to race the folded paper plane. It uses the saved splits for that truck and trailer. A faster trip can still earn fewer stars.
2. **Flying fish**. Watch the fish leave the tank and return to the rim. Follow the yellow ring until the check mark appears. Repeat with a trailer. In **Melting point**, follow the blue seam beneath the moving cloud.
3. **Freight board**. In **Glass Sheets** (1257), compare the steering cue with the gap beside each pothole. Take a photo at the dock. Both faces should be visible around the glass. In **Haunted Wardrobe** (1360), honk as the spirit rises, then retry while it is still shaking. On ordinary loads, try **Say hi** near the road crew and finish to collect their tip.
4. **Mechanical Bull** (1376). Look left for the stop sign at the bridge. The raised chase camera clears the far lip of the quarry bed. Tap Brake to see the running lights brighten.

## Where to make changes

| Area | Entry points and behaviour to preserve |
|---|---|
| Steering and cargo | [Bindings](../game/play/bindings.gd), [drive](../game/play/drive.gd), [twists](../game/play/twist.gd), [levels](../game/play/levels.gd). The simulation advances at 60 Hz. Short taps are consumed once. Keep physics independent of presentation. |
| Retry and settlement | [Runtime](../game/play/runtime.gd), [journey](../game/play/journey.gd), [profile](../game/play/profile.gd). Reuse scenery only for a matching job, vehicle setup and graphics setting. Preserve saved splits and reset world interactions. Pay on reaching the terminal state, even if the handoff is skipped. |
| Presentation | [Station camera](../game/play/station_view.gd), [actors](../game/play/actor.gd), [scenery](../game/play/scenery.gd), [interface](../game/ui/interface.gd). Preserve the photographed subject independently of the space reserved for the receipt. Keep touch targets clear of the device cutout. |
| Delivery and builds | [Development guide](DEVELOPMENT.md), [iPhone guide](IPHONE.md), [web packer](../authoring/web.py). The existing Pages workflow builds on changes to the game on main. Use the tracked source and matching export templates to regenerate binaries. |

## What was tested

The [development guide](DEVELOPMENT.md) includes commands for repeating the tests with disposable profiles. Results below come from scripted play and rendered captures on Linux.

| Check | Result |
|---|---|
| Driving with two thumbs | `touch_routes --qa all` rotated through 24, 30, 40 and 60 Hz. The driver delivered 236 of 248 jobs on the first attempt, 164 with three stars. All 44,214 input and payment checks passed. |
| Spills | The 12 missed jobs were each replayed at six rates from 24 to 120 Hz. The driver finished 51 of 72 attempts and delivered every job at least once. The timing values control simulation steps. They do not measure phone frame rate. |
| Fixed 60 Hz | The same seeds finished 238 of 248 jobs in Classic and 243 in Training. Three-star finishes rose from 172 to 214. All 45,286 Classic and 31,217 Training checks passed. |
| Interrupted touches | The uneven-rate driver paused 493 times over 248 jobs and hit a 130 ms hitch every 271 frames. It made 241 deliveries, 171 with three stars. All 46,752 checks passed. |
| Mechanical Bull | On freight order 1376, eight driver seeds at six rates gave 20 of 48 finishes in Classic and 48 of 48 in Training. Watch how new players handle the bend around 200 m before changing the difficulty. |
| Recovery sweep | A separate journey simulation reached 248 destinations with 44 automatic recoveries and 2,729 checks passed. The roles report passed 858 checks. |
| Balance | Across the story, special and freight trials, no route awarded three stars for holding the accelerator without steering. On job 4 the unsteered run earned two stars. All 12 casual trials finished that job. |
| Camera and animation | The dense dock and portrait tests covered 265 load and vehicle cases at 112 sites. The rig test checks the red lens positions against both sides of 18 imported hulls. The largest measured fish discontinuity was below 0.000031 m across four carrier configurations. |
| Input and receipts | A rendered Linux run used 387 touch events through the cake delivery, pause, rematch and aquarium. The rematch cut 1.23 seconds and lost one tier. The receipt suite checked 744 outcomes. |
| Photography and audio | Photo safari captured 18 subjects on 13 routes. All 271 album checks passed. The mix check covered 131 imports and the live bus test passed 31 checks. |
| Browser | Chromium WebGL reached the cake route, accelerated, steered, paused at 152 m and resumed. The run made 151 pack requests with no duplicates or synchronous fallbacks. The opening pack was 33 MB before the engine download. All 19 Node tests passed. |
| Packaging | Both Linux and unsigned iOS archives passed verification with 7,137 pack entries, 1,500 models and 131 sound cues. The extracted Linux build passed `release_check.py` through the garage, native window close and save. The iOS launch storyboard uses Center for the 316 × 221 point image. |

## Rendering cost

The comparison used the same camera stops on jobs 0, 16 and 32 at 16%, 34%, 54% and 75% of each route. Each row compares the combined counts for those four frames before and after the tree and vehicle shadow changes. The renderer was Mesa llvmpipe at 844 × 432. Draw calls and primitives measure graphics work. Frame pacing and thermal behaviour need measurement on a phone.

| Job | Detail | Fewer draw calls | Fewer primitives |
|---|---|---:|---:|
| 0 | Standard | 3.19% | 10.89% |
| 16 | Standard | 2.82% | 6.03% |
| 32 | Standard | 2.74% | 7.84% |
| 0 | High | 5.17% | 17.36% |
| 16 | High | 4.58% | 11.00% |
| 32 | High | 4.43% | 11.93% |

## Before a public release

- Follow the [iPhone checklist](IPHONE.md) for signing, both landscape orientations, interrupted touches, haptics, memory and sustained frame times. Review the visibility of progress files alongside postcards in Files.
- On an ordinary network, time a cold browser launch and an immediate start. Software WebGL in the test environment occasionally held up browser callbacks for minutes. The loader has a bounded fallback for a stalled transfer.
- Watch new players try the cake and one special without prompting. Record the first misunderstood cue and whether they choose to retry. Scripted completion rates cannot establish retention, demand or revenue.
