# Don’t Drop It! · Development handoff

**1 January 2027** · [Pull request #25](https://github.com/shahroodazerov-stack/Don-t-Drop-It-/pull/25) · [Play the web build](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/)

The source targets Godot 4.8 stable. The existing project has 56 story deliveries, five House Specials and 187 repeatable freight orders. This pass focused on learning to drive, keeping loads readable, making retries quicker and preparing an iPhone build path. The release candidate still needs testing in Xcode and on real phones.

## Start here

Open [game/project.godot](../game/project.godot), allow the import to finish and press F5. On a new profile choose **Deliver the cake**. Hold Go, slide between the arrows and turn toward the lean. Try a short tap on Go before setting off. The prompt should stay with a stopped driver. Pause with both thumbs down and release them before resuming. The truck should coast.

At the orchard, check the amount paid, take a picture from the receipt and choose **Again**. The wedding party should fit in the picture. The new attempt should have all three tiers and an empty clock. There should be a single payment. On the job board, try **Flying fish**, **Wild goose chase** and **Piano forte, brakes no**. The [play guide](PLAY.md) includes controls and the rules of each delivery.

## Where to make changes

| Area | Entry points and behaviour to preserve |
|---|---|
| Steering and cargo | [Bindings](../game/play/bindings.gd), [drive](../game/play/drive.gd), [twists](../game/play/twist.gd), [levels](../game/play/levels.gd). The simulation advances at 60 Hz. Short taps are consumed once. Keep physics independent of presentation. |
| Retry and settlement | [Runtime](../game/play/runtime.gd), [journey](../game/play/journey.gd), [profile](../game/play/profile.gd). Reuse scenery only for a matching job, vehicle setup and graphics setting. Preserve saved splits and reset world interactions. Pay on reaching the terminal state, even if the handoff is skipped. |
| Presentation | [Station camera](../game/play/station_view.gd), [actors](../game/play/actor.gd), [scenery](../game/play/scenery.gd), [interface](../game/ui/interface.gd). Preserve the photographed subject independently of the space reserved for the receipt. Keep touch targets clear of the device cutout. |
| Delivery and builds | [Development guide](DEVELOPMENT.md), [iPhone guide](IPHONE.md), [web packer](../authoring/web.py). The existing Pages workflow builds on changes to the game on main. Use the tracked source and matching export templates to regenerate binaries. |

## Evidence from this pass

| Check | Result and boundary |
|---|---|
| Freeze checks | 321 profile checks, 27 settlement checks, 103 rematch checks, 10 rotation checks, 58 pinch checks, 55 touch checks, 68 handling checks and 114 camera checks passed. All 744 receipt outcomes fit. The shipped browser loader passed 14 Node tests. |
| Road coverage | An earlier Linux simulation reached all 248 destinations with 47 automatic recoveries and 1,985 checks passed. The separate tuning trials covered all 248 jobs. The independent rerun of 53 changed levels stopped after two matches when development wound down. |
| Special jobs | Simulated drivers achieved three stars with all 78 compatible stock configurations and 42 selected upgrade combinations. Some drivers needed several attempts. |
| Retry cost | On six paired headless retries across three routes, median preparation fell from 5.40 s to 0.63 s after reusing scenery. A follow-up cache pass saw no model reloads on those repeats. Tests ran on a shared Linux machine. |
| Rendering and input | A fresh Linux export took real keypresses through driving, pause, garage, exit and save. Chromium WebGL reached the road at 844 × 390 with touch emulation. Separate checks covered six saved photos, 75 garage layouts and 14,048 portrait assertions across 265 load and vehicle cases. |
| Apple export | An earlier unsigned Xcode export was checked on Linux, including artwork, privacy manifest, pack and arm64 libraries. No physical iPhone, Xcode compilation, signing or TestFlight testing was performed. Rebuild from the merge before distribution. |

## Next session

1. **Run the device pass first.** Follow [IPHONE.md](IPHONE.md). Choose an Apple team and a unique bundle ID. The iPhone preset targets iOS 15 and both landscape orientations. Check small screens, interrupted touches, heat, peak memory and frame pacing on hardware. Files sharing exposes the app’s other documents, including progress, alongside postcards. Review that choice before shipping.
2. **Retest the revised balance.** Run the career and freight tests in [DEVELOPMENT.md](DEVELOPMENT.md), then the complete journey survey. Job 4 can still award three stars with full throttle in Classic. A harder obstacle sharply reduced casual completions, so the easier route stayed.
3. **Inspect aquarium launches on long trailers.** In [twist_view.gd](../game/play/twist_view.gd), compare the visible fish takeoff and landing against the moving tank rim, especially on the Lowboy. A separate experimental alignment change was left out. Check Glass Sheets, order 1257, with touch controls as well.
4. **Profile cold browser starts.** The opening pack fell from about 44 MB to 31 MB before engine bytes. Launching immediately can still repeat four part requests. A progress experiment passed isolated tests but repeated the requests in Chromium and was left out. Track actual outstanding parts when revisiting this. A request for a later asset can advance the download counter past missing scenery.
5. **Watch first-time players.** Ask them to try the cake and one special without prompting. Record where they stop, which rule they miss and whether they voluntarily retry. The automated runs provide no evidence about retention, sales or concurrent demand.
