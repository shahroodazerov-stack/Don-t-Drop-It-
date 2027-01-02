# Don’t Drop It! · Development handoff

**2 January 2027** · [Play the web build](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/) · [Controls](PLAY.md) · [PR 28 results](https://github.com/shahroodazerov-stack/Don-t-Drop-It-/blob/89ee8dac72a56a36a2cd544ea74cad156df5f0ea/docs/HANDOFF.md)

## First play with a new driver

Start a fresh save and hand over the controls. Leave the volume up. Write down what the driver actually does before explaining a rule.

1. **Something blue**. Can they save a leaning cake? When Nell appears, see if they lift both pedals. Let them pick the next button on the receipt. Time how long it takes to get back on the road.
2. **The milk round**. Count the holes they dodge before the blue sign. What do they do when Pip appears? See whether they go back for an animal they missed. Check the garage on the next launch.
3. **A peck of trouble**. The useful line is close to the houses. Does anyone try to throw from the middle of the road? Ask which side the next customer will be on.
4. **Freight board**. Give the player a few minutes with no particular assignment. Which card do they pick? Do they turn the page, choose a style or return to the story? Ask them to find a second order that plays differently.
5. **Photo stop**. Watch for the lemonade stand on the first drive. On the receipt, use the camera to go back there. Stop the juggler at the top of a throw. Save a clean postcard and look for it in the album.

The first player session should answer two questions. Which of the new rules can someone read in the time it takes to cross a yard? What makes them start one more delivery of their own accord?

## Take a second truck

| Ticket | Try this | Look for |
|---|---|---|
| The long way home | Leave room behind Conker. Catch up after a bend and use a carrot. | His pace changes. Chestnut is waiting at the fence. |
| Keeper of the light | Coast across the copper. | The fishing boats turn for home under the beam. |
| Snow inside | Cross the road and let the dial click before turning back. Try truck 22 on Training. | Each clean sweep stirs the snow. Early reversals waste distance. |
| Cable lunch | Let one chair go by with the spring held down. Take the next shot on release. | Payment waits for the sandwich to reach the skier. |
| The late show | Hold out for a double serving and watch the kettle on the descent. | Watch the film at the drive-in when the truck pulls up. |
| Now showing | Follow a rival to pick up speed, pull out and pass. Try clipping a bumper on a different run. | Finish order and contact both affect the result. |
| Something to chew on | Stay off the brake until the birds land on the skull. | The jaws snap and the birds scatter. Look for the egg at the museum. |
| Hook, line and power | Lock the hook over the first robot. Let go in time to connect the next one. | The lights in each face follow the charge. |
| Haunted Wardrobe (1360) | Wait for the sheet to lift. Tap the horn once. | The shiver stops. There should be no lookout on this run. |
| Sewer Pipe (1274) | Wait at the loading bay, then drive towards the lift. | There is room beneath the hitch at rest. The camera tilts towards the chairlift as the truck pulls away. |

## What the scripts checked

The [test guide](DEVELOPMENT.md#regression-checks) gives the commands. Run from the repository root with matching Godot 4.8 templates. The numbers below come from Linux. They describe specific simulations and inspections. Keep a separate log of real players and physical phones.

| Area | Result |
|---|---|
| Variety | 30 rule types across 56 story jobs. All seven districts occur on every page of freight. Each full page has at least 11 rule types across 12 cards. The last seven cards all differ. |
| Road shapes | The [itinerary test](../game/tests/itineraries.gd) sampled 259,310 points on the 248 assigned routes and 2,841 additional truck fits. It found no repeated centre lines within the assigned set or within the jobs available to any single vehicle. |
| Opening camera | The [bumper check](../game/tests/bumpers.gd) covered 3,089 truck and cargo pairings. Five lowboy loads had too little room below the tail. With the revised lens, even the lowest hitch leaves 6% of the picture clear. |
| Players and places | 248 requests, 744 different receipt lines, 131 loading and receiving sites. The [dock test](../game/tests/dock.gd) checked 265 combinations across 25 vehicles and passed 698,592 assertions. |
| Story | A scripted trip through the 56 jobs earned 65 prizes and passed 682 integration checks. The [milk test](../game/tests/creamery.gd) ran 202 trips. The [foal test](../game/tests/escort.gd) ran 96. |
| Frostcap | 162 snow globe drives in 18 trucks, 140 perfect. 170 lunch drives in 17 trucks. The initial camera test found a low hitch. A repeat with the lift in view cleared the bottom of the phone. |
| Riverton and Rocket Ridge | The picture race covered 15 vehicles, 105 drives and 146,496 checks. The night shift covered 72 drives. Polarity covered 160 across 16 trucks. |
| Input | The first uneven Classic pass delivered 247 of 248. Chicken Coop ran off a cliff. After moving the turn and rebuilding the crossing, 12 drives across three timings and four seeds kept all three straps. The touch suite also caught an overlap between a greeting and feeding Dot. The new site leaves at least ten metres between prompts on every compatible truck. |
| Rail and quarry | After six models dropped out of the roads, I put the express and stock train on Cheese Press and Boiler Chest. The lathe truck goes through bollards. The saw truck meets the quarry chain. Valve Block passes a milling crew and Park Fountain passes a burst main. The [errands test](../game/tests/errands.gd) checks the crossings at rest, on approach, after clearance and on retry. |
| Photo stops | The [visits test](../game/tests/visits.gd) passed 673 checks headless and 679 with screenshots. [Location sound](../game/tests/location_sound.gd) passed 5,968 checks on 21 timed effects. |
| Browser | 21 loader tests passed. The local packer produced 893 files, 468 MB of game data in all, with the first 35 MB required for startup. Engine and page files are extra. The loader fetches more data for the first road. |

## Store and saved progress

The ordinary exports have no checkout or ad network. The optional unsigned iOS **Test Shop** uses a separate bundle. The [Xcode setup](IPHONE.md#test-the-shop) has two local StoreKit products and a Google sample ad unit. Test transactions earn nothing.

- Leave all twelve free paint options available. Rally and Coast each add three designs. The US test price is $2.99 per pack.
- On eligible receipts an optional rewarded ad offers 75 coins. Declining, cancelling or losing the network must preserve the original pay. Opening the receipt twice must never award an extra bonus.
- Upgrade an existing profile. Check its album, old goal cards, district stamps and story unlocks before and after a promotion. A change of garage recommendation must leave the chosen truck and paint intact.
- Copy a race link from one of the first seven story jobs, a House Special or a freight order. Try it on a fresh browser profile. The [invitation](../game/play/race_mail.gd) contains the order, stars and sixteen splits. Only the recipient’s driving earns pay.
## Where to make changes

| Area | Entry points and behaviour to preserve |
|---|---|
| Delivery rules | [Assignments](../game/play/errands.gd), [progress](../game/play/rounds.gd), [instructions](../game/ui/twist.gd). Test the new input with a thumb already on the accelerator. Reserve a separate window for crew greetings. |
| Stopping to look | [Plot survey](../game/play/corners.gd), [workshop](../game/play/workshop.gd), [photo stops](../game/play/visits.gd). Frame the local action from the far kerb and check both sides of the road. Winding a toy must leave the truck, delivery clock and coins alone. |
| Garage goals | [Ledger](../game/play/ledger.gd), [promotions](../game/play/missions.gd). Each suggested ticket needs a working example of the action on its card. A retired goal on a previous save must still be possible. |
| Roadside shows | [Placement](../game/play/fair.gd), [moving parts](../game/play/tin.gd), [pavement flock](../game/play/crumbs.gd), [banks](../game/play/bank.gd). Check the approach on both sides of the road and retry from a spill. |
| Flying post | [Handoff](../game/play/courier.gd), [tray](../game/ui/letters.gd), [stage](../game/play/theatre.gd). The seven bits of `mail` on disk are separate from daily stamps. A catch counts only on delivery. |
| Steering and cargo | [Bindings](../game/play/bindings.gd), [drive](../game/play/drive.gd), [twists](../game/play/twist.gd), [levels](../game/play/levels.gd). The simulation advances at 60 Hz. Short taps are consumed once. Keep physics independent of presentation. |
| Retry and settlement | [Runtime](../game/play/runtime.gd), [journey](../game/play/journey.gd), [profile](../game/play/profile.gd). Reuse scenery only for a matching job, vehicle setup and graphics setting. Preserve saved splits and reset world interactions. Pay on reaching the terminal state, even if the handoff is skipped. |
| Presentation | [Station camera](../game/play/station_view.gd), [actors](../game/play/actor.gd), [scenery](../game/play/scenery.gd), [interface](../game/ui/interface.gd). Preserve the photographed subject independently of the space reserved for the receipt. Keep touch targets clear of the device cutout. |
| Delivery and builds | [Development guide](DEVELOPMENT.md), [iPhone guide](IPHONE.md), [web packer](../authoring/web.py). The existing Pages workflow builds on changes to the game on main. Use the tracked source and matching export templates to regenerate binaries. |

## Before a public release

- Follow the [iPhone checklist](IPHONE.md) for signing, both landscape orientations, interrupted touches, haptics, memory and sustained frame times. Review the visibility of progress files alongside postcards in Files.
- On an ordinary network, time a cold browser launch and an immediate start. Software WebGL in the test environment occasionally held up browser callbacks for minutes. The loader has a bounded fallback for a stalled transfer.
- Watch new players try the cake and one special without prompting. Record the first misunderstood cue and whether they choose to retry. Scripted completion rates cannot establish retention, demand or revenue.
