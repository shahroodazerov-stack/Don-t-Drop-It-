# Riverton traffic and service vehicles

[All 55 models](books/11_traffic.md) · [Before and after](comparison/11_traffic/README.md) · [Catalogue](../game/catalog/11_traffic.json) · [Godot helper](../game/inspection/traffic.gd) · [Editable Blender packs](../authoring/blends/11_traffic)

![The cake and the wedding car meet at the arch](gallery/11-wedding.jpg)

Open [traffic_view.tscn](../game/inspection/traffic_view.tscn) and press **F6** in Godot 4.8. The **View** menu on the root has eleven locations. Choose **Fleet** to inspect one vehicle. Use **← / →** to cycle through the fleet, drag to orbit and scroll to zoom. **Space** switches the equipment between parked and deployed positions. **P** pauses or resumes the motion. The images here come from Godot's Compatibility renderer.

```sh
godot --path game res://inspection/traffic_view.tscn -- Wedding
godot --path game res://inspection/traffic_view.tscn -- Glacier
godot --path game res://inspection/traffic_view.tscn -- --id 1176 --pose 1
```


Every car, van, bus and lorry has its own face. [faces11.py](../authoring/faces11.py) lists the nose, windscreen lean, roof and lamps for each number, along with the player's big trucks. The shape is applied to the body at export by `askew.Cab`, so wheels, doors and equipment keep their joints. Run `traffic_check.py` after changing an entry.

## Put a vehicle on a road

The model faces local **+Z** with Y up. Use metres and seconds. A road or rail course has a named direction and an origin. On 0625 the zero point is at Z = 6 and the course runs toward negative Z.

```gdscript
extends Node3D

const Library := preload("res://inspection/library.gd")
const Routes := preload("res://inspection/routes.gd")
const Fleet := preload("res://inspection/traffic.gd")

var library := Library.new()
var routes := Routes.new(library)
var fleet := Fleet.new(library)
var bus: Node3D
var seconds := 0.0

func _ready() -> void:
    var road := routes.segment(625, true)
    add_child(road)
    bus = fleet.spawn(1166, true)
    road.add_child(bus)
    fleet.follow(bus, routes, "Main", 3.0, 1.42)

func _physics_process(delta: float) -> void:
    seconds += delta
    var trip := minf(5.6, seconds * 2.0)
    fleet.follow(bus, routes, "Main", 3.0 + trip, 1.42, false, seconds, trip)
    fleet.doors(bus, clampf(seconds - 2.8, 0.0, 1.0), "entry")
```

* `follow` samples the front and rear axle centres, aligns the vehicle, and updates its steering and wheel rotations. It clamps the centre so both samples fit on one segment. Set the reverse argument to face the opposite way on a two-way course. Pass total signed travel as the last argument to maintain wheel phase across joins. The caller controls travel, traffic rules and the transition between segments.
* For a free path, move the root yourself and call `fleet.drive(model, signed_metres, steering, seconds)`. Use absolute travel from the start. Steering runs from −1 to +1, with positive values turning toward local +X. The wheels and track links reverse with travel. Engine-driven parts such as the mixer and rotors use elapsed time.
* `spawn(id, true)` enables simplified collision boxes. For custom physics layers use `spawn(id)` followed by `fleet.solid(model, layer, mask)`. Bodies move with their gates, arms and doors. Update moving colliders in physics time. These proxies leave out fine details such as antennae and spokes. They do not simulate suspension or buoyancy.
* `fleet.lights(model)` adds beams at the headlight or searchlight mounts. Switch them off with `fleet.lights(model, false)`. Use `Fleet.socket(model, "Platform")` to read a moving anchor. `fleet.record(model)` lists each anchor and joint, including motion stops.

![Bus at the village school](gallery/11-school.jpg)

## Equipment and loads

`fleet.deploy(model, fraction)` moves the working equipment from 0 to 1. For independent control call `fleet.operate(model, joint, value)` in degrees or metres using the catalogue's `motion` table. A driver joint moves its linked parts. Set the driver instead of overriding the follower. Call `fleet.doors(model, fraction, group)` for a matching set of doors.

| IDs | What moves | Godot scenes |
|---|---|---|
| 1150–1159 | Front knuckles and road wheels. The wedding car trails three swinging tins. | [Wedding](gallery/11-wedding.jpg) |
| 1160–1169 | Rear hatches use `doors`, boarding doors use `entry` and the vendor hatch and library shade use `awning`. The school stop paddle opens with the entry doors. | [School](gallery/11-school.jpg) · [Market](gallery/11-market-day.jpg) |
| 1170–1179 | Aim `Turntable`, `Ladder` and `Extension` on 1170. The crane on 1175 keeps its cable vertical. Both aerial platforms stay level. | Ladder · [Stockyard](gallery/11-loading-ramp.jpg) |
| 1180–1189 | Steer the combine from the rear. On 1182 and 1183 the two tracks use 36 paired shoes in a MultiMesh. Move `Slew`, `DiggerBoom`, `DiggerStick` and `DiggerBucket` separately on 1182. | [Quarry](gallery/11-quarry.jpg) |
| 1190–1194 | The scooter's parcel lid opens. The three pedal cycles turn their cranks with travel and keep the pedals level. | [Market](gallery/11-market-day.jpg) |
| 1195–1199 | Place the origin on the water plane. Attach spray to `Wake`. Steering turns the runabout outboard and the sloop rudder. | [Lantern](gallery/11-harbor.jpg) · [Swan](gallery/11-swan.jpg) |
| 1200–1204 | Pan the helicopter's searchlight, bank the biplane's ailerons, swing the ballast and roll the cable car and tram. | [AirMail](gallery/11-airmail.jpg) · [Glacier](gallery/11-glacier.jpg) · [Tram](gallery/11-riverton-line.jpg) |

![Daisy on the livestock carrier](gallery/11-loading-ramp.jpg)

The stock carrier 1176 has a 2.014 × 5.37 m timber deck, 2.18 m of headroom and a 1.513 m ramp. Fully opening `Tailgate` extends the ramp by 1.358 m. Read the moving `RampFoot` mount to find the lower edge. Board a detached animal that has a `Stall` marker. The helper checks the width, height, deck limits and other occupants at rest. It places the animal directly on the deck. Keep the returned animal reference to pose it or remove it later.

```gdscript
const Animals := preload("res://inspection/animals.gd")

func stockyard() -> void:
    var animals := Animals.new(library)
    var truck := fleet.spawn(1176, true)
    add_child(truck)
    fleet.deploy(truck, 1.0)
    var cow := animals.animal(1022)
    if not fleet.board(truck, cow, -1.373):
        cow.free()
```

Use 1020, 1022, 1023, 1025, 1026 or 1027. The third argument measures metres from the deck centre toward the cab. Pass `false` as a fourth argument to face forward. To unload, remove the animal from its parent and set its new placement.

## Crew and passengers

![Two riders on the swan boat](gallery/11-swan.jpg)

Call `var actor := fleet.ride(model, "Ride")` on 1196 for the courier or on 1202 for the balloon pilot. Use `Platform` on 1170 or 1177, `Seat_L` and `Seat_R` on 1197, `Cockpit` on 1201 and `Aisle` on 1204. The gondola has four positions named `Uphill_L`, `Uphill_R`, `Valley_L` and `Valley_R`. The actor is parented to the mount. A missing or occupied station returns null. Call `fleet.cast.gesture(actor, seconds * 0.27)` for head turns, blinking and gestures. Free the actor to vacate the station. The fittings use uniform scale for the stylised proportions. The biplane hides the pilot's legs inside its solid fuselage.

![Passengers in the glacier gondola](gallery/11-glacier.jpg)

* The gondola 1203 accepts an 88 mm cable. Call `Fleet.align_socket(model, "Wire", point)` with the desired cable centre in parent coordinates. The wire sits 4.9195 m above the root and the doorway sill is 0.144 m high. Feed signed travel to `drive` to turn both rollers.
* For the tram 1204 use the rail course on 0690 or 0691. Gauge is 1.447 m. The two bogies yaw in opposite directions. At rest the collector touches a wire at Y = 5.38 m relative to the root. The `Wire` marker is the top of the contact roller. Add the wire radius to get its centre.

## Verify or edit

The [review dispatcher](../authoring/review/traffic.py) selects seven families. [wheels11.py](../authoring/wheels11.py) contains shared construction tools. Keep mount names and local joint axes stable. See [the build guide](../authoring/README.md) for updating the Blender source packs, GLBs, catalogue and comparison sheets together.

```sh
python authoring/audit.py --only traffic
blender -b -t 1 --factory-startup --python-exit-code 1 -P authoring/check_native.py -- traffic
blender -b -t 1 --factory-startup --python-exit-code 1 -P authoring/traffic_check.py
godot --headless --path game -s inspection/check_traffic.gd
godot --headless --path game -s inspection/check_traffic_views.gd -- --raw
godot --headless --path game -s inspection/check_traffic.gd -- --packed
godot --headless --path game -s inspection/check_traffic_views.gd
```

Run the last two commands after editor import. The vehicle checks cover 391 joints, 202 mounts, 234 collision boxes, 92 course placements and opening and closing three physical doorways. Run the vehicle check in a window with the Compatibility renderer to include actual MultiMesh transform readback. Blender samples individual and coordinated poses for mesh intersections. Test any new combination of joint settings and payloads before using it in a level.
