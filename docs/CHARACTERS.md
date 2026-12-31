# Residents, drivers and equipment

[85 models](books/10_people.md) · [Before and after](comparison/10_people/README.md) · [Catalogue](../game/catalog/10_people.json) · [Resident API](../game/inspection/people.gd) · [Driver API](../game/inspection/cab.gd)

![Bluebell driving the cake to the chapel](gallery/at-the-wheel.jpg)

Open [people_view.tscn](../game/inspection/people_view.tscn), select the root and choose **View**. Run the scene with **F6**. All 50 residents appear in the 42 setups. Disable **Demonstrate** to freeze a pose or scrub the **Pose** slider before launching. The pictures here come from Godot 4.8 Compatibility using the shipped models.

## Handmade cast

All fifty residents share the look of the cast: a lump of clay for a head, bead eyes under heavy lids, yarn hair, three fat fingers, knitted and felt clothes. `Face` in [portrait.py](../authoring/portrait.py) picks each skull, nose and set of teeth from the character's own numbers. [people_check.py](../authoring/people_check.py) proves that every hat still fits. The far-off versions come from `authoring/roadside.cjs` and the portraits from `authoring/stamps.py`; run both after a change.

Job 1 uses the first five handmade residents: courier, groom, bride, gran and guest, in `game/art/10_people/cast/`. They are skinned and have nine face shapes. Rebuild one with `blender -b -P authoring/puppets.py -- courier`.

Everyone who moves in play shares one skeleton and the 35 clips in `cast/clips.glb`, played by [actor.gd](../game/play/actor.gd). The clips are written in [puppet_motion.py](../authoring/puppet_motion.py); export them with `blender -b -P authoring/puppets.py -- clips`. [crowd.py](../authoring/crowd.py) folds the other residents onto that skeleton as one skinned mesh each, in `game/art/10_people/crowd/`: run `blender -b --factory-startup -P authoring/crowd.py -- 1101` after changing resident 1101. `Actor.make("1101")` then plays any clip. `Actor` adds squash, stretch and tipping on top of every clip, driven by how the body moves. [toss.gd](../game/play/toss.gd) stages nearly every other stop: a throw and a catch, a stomp on the boardwalk for heavy loads, and a shove through the opening at a landmark, and [porter.gd](../game/play/porter.gd) the overhead wedding cake carry. [crowd.gd](../game/play/crowd.gd) places them along each route and has them react to the driving. [Job 1 before and after](comparison/job1_before_after.jpg).

## Put Bluebell in the cab

```gdscript
extends Node3D

const Library := preload("res://inspection/library.gd")
const Cast := preload("res://inspection/people.gd")
const Cab := preload("res://inspection/cab.gd")

var library := Library.new()
var cast := Cast.new(library)
var driver := Cab.new(cast)

func _ready() -> void:
    var car := library.instance(1)
    add_child(car)
    var occupant := driver.board(car, 1)
    if occupant:
        driver.steer(-.46)

func _exit_tree() -> void:
    driver.disembark()
```

The vehicle owns its driver. Use the same ID for the model and cab. Pass a normalized steering input between −1 and 1 on each update. The seat socket is the reference for driver scale, the steering ring, the bar on the trike and the hovercraft yoke. The elbows use a two-link solve with a preferred bend direction. Both palms follow the controls. The yoke stays fixed. Posing the driver leaves the vehicle's own controls and running gear to the caller.

The seated poses are fitted to courier 1065. Keep the bag and loose props off the driver. Open cabs have posed legs and feet. Trucks with solid lower hulls hide the obscured legs. If fitting someone else, measure the reach again. These are rigid articulated figures with named pivots. They have no weighted skeleton or baked animation clips.

[Tractor](gallery/orchard-days.jpg) · [Cart](gallery/club-cart.jpg) · [Six-wheeler](gallery/lorry-cab.jpg) · [Forklift](gallery/forklift-cab.jpg)

## Walk a route and change gear

```gdscript
extends Node3D

const Library := preload("res://inspection/library.gd")
const Cast := preload("res://inspection/people.gd")
const Wardrobe := preload("res://inspection/wardrobe.gd")
var cast := Cast.new(Library.new())
var courier: Node3D
var metres := 0.0

func _ready() -> void:
    courier = cast.person(1065)
    add_child(courier)
    cast.dress(courier, 1118)
    cast.dress(courier, 1143)
    cast.dress(courier, 1131, "Grip_L")
    cast.solid(courier)

func _physics_process(dt: float) -> void:
    metres += .85 * dt
    courier.position.z = metres
    cast.walk(courier, metres)
    cast.gesture(courier, metres * .47)
    if metres > 1.5 and Cast.worn(courier, "Grip_L"):
        Wardrobe.clear_slot(courier, "Grip_L")
```

Move the root the same distance along local +Z as the stride solve. Supply **cumulative metres**. The solver dips the hips, bends the knee and compensates at the ankle to plant the foot. Skater 1094 can alternate between walking and coasting with `glide(courier, metres)`. The optional nine joint boxes follow the pose for picking and physics queries. Skip them for a crowd or a driver.

`gesture(actor, phase)` takes cycles, including fractional and negative values. It handles the head turn, blink, wave, bells, flags and job-specific actions. The juggler carries each ball toward the centre before release. A full three-ball pattern takes about 2.2 seconds, so use elapsed seconds divided by 2.2. The drummer alternates wrists and the sticks stop at the skin. Swapping in a hand item suppresses the gesture for the occupied hand. For different animation sets, restore the imported pose with the [motion helper](../game/inspection/motion.gd) before changing sets.

| IDs | Equipment | Slot | What changes |
|---|---|---|---|
| 1115–1129 | Hats, helmets and crowns | Hat | Cover the original headpiece and tuck any conflicting curls, ears or spectacles |
| 1130–1141 | Hand tools | Grip_R or Grip_L | Orient the handle in the palm and curl the fingers around it |
| 1142–1149 | Bags and cases | Back | Replace the built-in pack and fit the straps to the shoulders |

`_R` is the positive X side in library coordinates. New gear uses the fastening point as its origin. The [wardrobe](../game/inspection/wardrobe.gd) owns a successful attachment, restores hidden parts when cleared and hides a two-handed tray or the juggling set until both hands are free. Hat, grip and back sockets follow their parent joints. For a uniform scale change apply it to the whole actor. Test combined accessories at the poses you use, especially long tools and raised collars.

![Fruit delivery at the market](gallery/market-day.jpg)

## Find a resident in town

| Setting | Examples |
|---|---|
| Morning route | [Courier](gallery/bluebell-wave.jpg) · [Bag](gallery/mail-pouch.jpg) · [Patch](gallery/route-eight.jpg) · [Night round](gallery/night-round.jpg) · [Trail gear](gallery/hat-and-pack.jpg) |
| Garage and depot | [Apprentice](gallery/garage-apprentice.jpg) · [Tow crew](gallery/tow-crew.jpg) · [Sorting office](gallery/express-post.jpg) · [Express](gallery/express.jpg) · [Winner](gallery/race-winner.jpg) |
| Wedding | [Ceremony](gallery/special-day.jpg) · [Chapel](gallery/chapel-route.jpg) · [Portraits](gallery/wedding-portraits.jpg) · [Florist and photographer](gallery/florist-and-photographer.jpg) · [Pastry chef](gallery/cherry-tart.jpg) |
| Valley | [Bookmobile](gallery/bookmobile.jpg) · [Flock](gallery/flock.jpg) · [Rescue](gallery/rescue-crew.jpg) · [Crier](gallery/town-crier.jpg) · [Case](gallery/guitar-case.jpg) |
| Coast and mountains | [Early catch](gallery/early-catch.jpg) · [Rescue radio](gallery/harbour-radio.jpg) · [Piste](gallery/piste-crew.jpg) · [Woodland](gallery/woodland-crew.jpg) · [Prospect](gallery/out-west.jpg) |
| Research and fair | [Launch](gallery/launch-crew.jpg) · [Field work](gallery/fieldwork.jpg) · [Parade](gallery/drum-major.jpg) · [Juggler](gallery/fair-juggler.jpg) · [Harvest court](gallery/harvest-court.jpg) |

![Three balls in flight and in hand](gallery/fair-juggler.jpg)

## Verify the poses

Run in the repository root with Blender 4.3.2 and Godot 4.8. Remove `-- --packed` from the three character tests to exercise direct GLB loading. The portrait scenes use the editor imports.

```sh
mkdir -p .scratch
godot --headless --path game --import
for test in people wardrobe people_views
do
  godot --headless --path game -s inspection/check_$test.gd -- --packed
done
godot --headless --path game -s inspection/check_cab.gd -- --packed --dump "$PWD/.scratch/cabs.json"
for test in people_check people_motion hand_actions
do
  blender -b -t 1 --factory-startup --python-exit-code 1 -P authoring/$test.py --
done
blender -b -t 1 --factory-startup --python-exit-code 1 -P authoring/cab_check.py -- --poses .scratch/cabs.json
```

Godot checks motion, visible actors, ball separation, grip targets, contact rays and 2,350 single-item fits. Blender checks exported triangles in the wardrobe, hems and gestures, the stick tips at the drum and the driver at centre and both steering limits. Cab clearance excludes intentional contact at the fingers, palms, hips and upper legs. It checks the displayed courier meshes against the vehicle, with three sampled poses per vehicle. These checks sample specified motions and outfits. They do not exhaust all simultaneous swaps or arbitrary joint rotations.

