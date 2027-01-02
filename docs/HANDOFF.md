# Don’t Drop It! · Development handoff

**2 January 2027** · [Play the web build](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/) · [Previous handoff](https://github.com/shahroodazerov-stack/Don-t-Drop-It-/blob/ec42a9f/docs/HANDOFF.md)

The game is free. This build has 56 story deliveries, five House Specials and 187 freight orders. **Test Shop** is an optional unsigned iOS export. It uses a separate bundle, two local StoreKit products and Google sample ads. The ordinary exports have no checkout or ad network. The test transactions earn nothing.

## Nell’s post

- Start on **Something blue**. Lift both pedals when the envelope appears. Watch for the blue cup on the Honey Wheel, then look for the photographer at the reception. Read Ada’s note and wind the wheel.
- Try **Let sleeping bears lie** in Pinewood. Wait for the clock to open. Tap the horn near the show to hear its reply. In Riverton, try the horn near the pigeons and look up at the windows above the shops.
- Miss a letter and deliver the load. Retry with the paper plane visible. The letter should still be available. Once the district has a letter, no other run in that district should award another.
- A full set unlocks the swallow in photo mode. Check both sides of a framed and a plain shot, then resume the drive.

## Freight and paint

- **Drive the quarry truck.** On Park Fountain (1328) or Mechanical Bull (1376), steer out of a tight turn in Classic. Above walking speed the truck eases off steering that would take it over the verge. Turning back toward the road releases the extra damping. After parking, watch the bull for eight seconds. On Robot Helper (1352) watch for a wave through the monorail doors.
- **Pass a time to another player.** On the first seven story jobs, any freight order or any House Special, choose **Copy race link**. Open **Total pay** if another button occupies the space. A browser can replay the challenge even with a fresh save. The [invitation](../game/play/race_mail.gd) carries a job, star rating and sixteen splits. Only the new driver's own performance earns rewards.
- **Print a postcard.** Deliver the daily order on seven different days. A break keeps every [stamp](../game/ui/landmarks.svg) already collected. Open the album, pick a postmark and take a photo on another road.
- **Try the test store.** Follow [the Xcode instructions](IPHONE.md#test-the-shop). Twelve paints stay free. Rally and Coast add three designs each, with a local US test price of $2.99 per pack. The only ad placement offers 75 extra coins on eligible receipts. Leaving, declining or cancelling always keeps the delivery pay.

## Road and release checks for Nell’s post

The drivers below are scripts. They use the real simulation. Their completion rates tell us where to look for difficulty spikes. They cannot establish what a new player will notice.

| Test | Delivered | Three stars | Spills |
|---|---:|---:|---:|
| Classic, uneven steps with pauses | 241/248 | 172 | 7 |
| Classic, 60 Hz | 239/248 | 173 | 9 |
| Training, 60 Hz | 243/248 | 214 | 5 |

- [Touch controls](../game/tests/touch_routes.gd) passed 123,794 checks in those 744 drives. For the uneven run the driver changed between 60, 90 and 30 Hz, introduced occasional 130 ms frames and paused and resumed 493 times. The other two runs used fixed steps.
- The 21 spills involved 20 jobs. On those jobs only, eight seeds per order delivered 137/160 in uneven Classic, 139/160 in uneven Training, 136/160 in fixed Classic and 140/160 in fixed Training. These include the original seed. Every order had at least one finish on each setting.
- **Gallery Bust** had the worst record across the four sets, 19/32. Training still lets you hit a pothole fast enough to crack glass. Across seven fragile loads, a separate driver who slowed before every pothole and saved the boost kept all three pieces in 336/336 attempts at about 44 seconds per run. A faster driver delivered 268/336. The ticket, brake cue and retry advice now give a safe speed in the selected units. Handling and scoring are unchanged.
- **Letter timing** used the [courier](../game/play/courier.gd) on all 56 story roads, two driving styles, 12 seeds and seven input patterns. With identical retry seeds, 227 of 1,160 ordinary finishers banked a letter. Deliberately lifting after 0.62 s brought that to 1,173 of 1,176. Waiting 2.1 s earned 1,155 of 1,172. At 2.4 s the rate fell to 777 of 1,166. Each pattern started with 1,344 attempts. The high early catch rate assumes recognition of the cue.
- **Render cost** increased. At standard detail the mean rose from 544 to 592 draw calls and from 533,389 to 559,506 submitted primitives. The [paired test](../game/tests/render_cost.gd) used four positions on eight roads at 844 × 432, comparing ec42a9f with the new scenery before the glass wording change. Measure frame pacing and heat on a phone before increasing density.
- **Touch boundaries** failed at four points on a 1024 × 768 tablet. The larger selected pin used to take a neighbouring district’s corner. Reset also competed with the workshop action button. Making the pin targets equal and reserving space for Reset cleared the four failures on rerun.
- **Toy collection** opened and closed 64 times with the seven letters unlocked. Each visit wound and turned every model. At each return to the album the scene had 663 nodes, 598 resources and no orphaned nodes. This checks the lifetime of the toy viewport in that session.
- **Coverage** included 56 story sites, 265 dock and truck combinations, 1,183 interface checks and 21 browser tests. One live input check missed its resume deadline under heavy software rendering. Three unchanged reruns passed. A previous race link opened Gallery Bust with its 27.90-second target in the new web build. With HTTP caching disabled, the browser requested 195 distinct chunks in 197 requests on that race. The earlier cake drive fetched 156 chunks without duplicates.
- **Exports** verified 7,202 pack entries in each native archive, including 1,500 models and 138 audio cues. The unsigned Xcode project includes Test Shop. Signing, StoreKit’s purchase sheet and Google’s sample video still require device testing.

## Earlier shop checks (PR 27)

These are scripted runs on Linux. The input rates describe simulated time. They cannot establish iPhone performance, how many people will return or whether anyone will pay.

| Check | Result |
|---|---|
| Driving | 248 jobs × 25 attempts. Full throttle alone never earned three stars. Across 2,976 attempts each, the casual driver made 2,541 deliveries with 1,153 perfect and the practiced driver made 2,868 with 1,980 perfect. |
| Quarry steering | Identical seeds on two orders at 24, 30, 40, 60, 90 and 120 Hz. Classic improved from 48 to 72 deliveries in 96 attempts, with three stars rising from 34 to 64. Training delivered all 96 with 87 perfect. A wider change was dropped because other routes fell outside their difficulty targets. |
| Touch interruptions | 493 pauses across all 248 jobs with uneven timing. Classic delivered 241 orders, 172 with three stars. All 46,726 checks passed. |
| Handoffs | 265 route and vehicle combinations, 25 trucks and 112 sites. All 697,859 dense checks passed, including quarry sightlines, the robot turning on the platform, livestock facing the camera and the bell and bull coming to rest. |
| Presentation | 248 distinct order requests and 744 distinct replies fit their text boxes. The fleet test covered ten new finishes on both sides of 25 trucks in 500 captures. |
| Browser | 21 Node tests passed. Chromium opened a 26.05-second challenge from a link and displayed the time gap while driving. Four shader tours covered 438 programs. Software rendering was slow. |
| Story receipts | Two [scripted campaigns](DEVELOPMENT.md#test-the-shop-and-postcards) each earned the same stars and 64 prizes. Skipping all 38 offers left 64,726 coins. Accepting every offer triggered the cooldown and earned 16 tips, leaving 65,926 coins. Responses were instantaneous. No video played. |
| Store | The [Swift and Godot test](DEVELOPMENT.md#test-the-shop-and-postcards) simulated a purchase, loss of ownership and a single earned reward. It checked the saved balance, acknowledgements and per-launch counts. No Apple payment sheet or Google ad ran in the Linux tests. |

Before using the iOS build for a player study, compile and sign it in Xcode. Check the actual consent, cancellation, reward, restore and refund flows on hardware. Compare eligible receipts with first taps using the [test report](IPHONE.md#read-a-test-run). Keep scripted and human sessions separate. Two one-time packs eventually run out of buyers in a fixed audience.

## Four trips to try

1. **Something blue**. Start with a fresh profile, press **Go** and slide between the steering arrows. Pause with both thumbs down, release them and resume. At the orchard, tap **Total pay** and compare the delivery fee, new stars, tips and bonuses with the wallet. Tap **Again** to race the folded paper plane. It uses the saved splits for that truck and trailer. A faster trip can still earn fewer stars.
2. **Flying fish**. Watch the fish leave the tank and return to the rim. Follow the yellow ring until the check mark appears. Repeat with a trailer. In **Melting point**, follow the blue seam beneath the moving cloud.
3. **Freight board**. In **Glass Sheets** (1257), compare the steering cue with the gap beside each pothole. Take a photo at the dock. Both faces should be visible around the glass. In **Haunted Wardrobe** (1360), honk as the spirit rises, then retry while it is still shaking. On ordinary loads, try **Say hi** near the road crew and finish to collect their tip.
4. **Mechanical Bull** (1376). Look left for the stop sign at the bridge. The raised chase camera clears the far lip of the quarry bed. Tap Brake to see the running lights brighten.

## Where to make changes

| Area | Entry points and behaviour to preserve |
|---|---|
| Roadside shows | [Placement](../game/play/fair.gd), [moving parts](../game/play/tin.gd), [pavement flock](../game/play/crumbs.gd), [banks](../game/play/bank.gd). Check the approach on both sides of the road and retry from a spill. |
| Flying post | [Handoff](../game/play/courier.gd), [tray](../game/ui/letters.gd), [stage](../game/play/theatre.gd). The seven bits of `mail` on disk are separate from daily stamps. A catch counts only on delivery. |
| Steering and cargo | [Bindings](../game/play/bindings.gd), [drive](../game/play/drive.gd), [twists](../game/play/twist.gd), [levels](../game/play/levels.gd). The simulation advances at 60 Hz. Short taps are consumed once. Keep physics independent of presentation. |
| Retry and settlement | [Runtime](../game/play/runtime.gd), [journey](../game/play/journey.gd), [profile](../game/play/profile.gd). Reuse scenery only for a matching job, vehicle setup and graphics setting. Preserve saved splits and reset world interactions. Pay on reaching the terminal state, even if the handoff is skipped. |
| Presentation | [Station camera](../game/play/station_view.gd), [actors](../game/play/actor.gd), [scenery](../game/play/scenery.gd), [interface](../game/ui/interface.gd). Preserve the photographed subject independently of the space reserved for the receipt. Keep touch targets clear of the device cutout. |
| Delivery and builds | [Development guide](DEVELOPMENT.md), [iPhone guide](IPHONE.md), [web packer](../authoring/web.py). The existing Pages workflow builds on changes to the game on main. Use the tracked source and matching export templates to regenerate binaries. |

## Previous road test (PR 26)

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

## Previous rendering measurements (PR 26)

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
