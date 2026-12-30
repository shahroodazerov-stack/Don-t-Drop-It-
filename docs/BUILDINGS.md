# Buildings and the architectural kit

[All 140 buildings and components](books/05_buildings.md) · [Original and revised views](comparison/05_buildings/README.md) · [Godot measurements](../game/catalog/05_buildings.json)

![Bluebell carrying the cake past the patisserie](gallery/miette.jpg)

Open [building_view.tscn](../game/inspection/building_view.tscn) in Godot 4 after import. Choose a **View** on the scene root, set **Travel** from 0 to 1 and press **F6**. The eleven views assemble the actual models in metre units. The studio lighting and flat apron are local to this inspection scene.

Most houses, flats, shops and cabins are set a little crooked, as if cut and glued by hand. [askew.py](../authoring/askew.py) gives each building its own lean, flare, twist, roof height and sagging ridge at export. Everything below the highest usable door stays straight, so doors, stairs, lifts and vehicle bays keep their clearances. The Blender source packs hold the straight versions.

| Numbers | What you can use |
| --- | --- |
| 0485–0504 | Houses, working doors, porch and garage openings |
| 0505–0516 | Farmyards, greenhouse vents, hayloft, milking bays and the chicken run |
| 0517–0526 | Shops with individual enamel signs, counters and display windows |
| 0527–0534 | Filling stations, charger lanes, workshops and the drive-through wash |
| 0535–0546 | Mills, rail and road plant, kiln, creamery and the vehicle lane under the hopper |
| 0547–0554 | Freight, cold storage, hangar, rail platform, lockups and hoists |
| 0555–0564 | Apartment buildings, stair routes and the five-stop lift |
| 0565–0582 | Waterfront buildings, boat shed, lighthouse, cabins and hill shelters |
| 0583–0594 | Scientific instruments, lifting airlock, school, clinic, courthouse and fire station |
| 0595–0624 | Thirty interchangeable roof, wall, landing, stair and trim pieces |

## Stage an arrival

![Packed Godot scene of the wedding delivery at Miette](gallery/miette-godot.jpg)

The **Miette** view combines the patisserie, florist, bookshop, Bluebell and the wedding cake. The three shops use their own openings and interior display models. These screenshots use the Godot Compatibility renderer.

Use [passages.gd](../game/inspection/passages.gd) with [library.gd](../game/inspection/library.gd). A vehicle's front points along its local **+Z**. A passage normal points out of the building. The example below backs the wedding pickup into the left bay and partially opens the other shutter. The placement is relative to the model, so the entire group can be rotated or moved.

```gdscript
const Library = preload("res://inspection/library.gd")
const Passages = preload("res://inspection/passages.gd")

func _ready() -> void:
    var library = Library.new()
    var site = Passages.new(library)
    var garage = site.building(530)
    add_child(garage)
    var truck = site.cake_run(garage, 530, "Service_0", 0.66, true)
    Passages.aperture(garage, library.assets[530], "Service_1", 0.3)
    # Reuse the same truck if the desired pose changes.
    truck.transform = Passages.driveway(library.assets[530], "Service_0", 0.8, true)
```

| Frontage | Receiving lane |
| --- | --- |
| ![Grange and wedding pickup](gallery/grange.jpg) | ![Garage service shutters](gallery/two-bays.jpg) |
| ![Ice cream counter](gallery/gelato.jpg) | ![Fuel forecourt](gallery/fill-up.jpg) |
| ![Hen house and working hatch](gallery/nest-box.jpg) | ![The lane below the hopper](gallery/concrete.jpg) |

The index has **273 measured openings**. Of these, 231 have a door driver. A `passages` entry records the bottom centre of a clear rectangular volume in local Godot coordinates. Its width runs across the opening, height goes up, and length runs along the normal. The gauge sits slightly above the sill. Use a named marker for an exact mounting surface. When `also_open` is present, `aperture()` operates both ends of the lane. Swing values are degrees, slide values are metres. Use the named driver for double doors and shutter panels.

There are **64 paths with a tested straight approach**. Look for `drive_inside` before using `cake_run`. The interval runs from 4.67 m outside the gauge to the specified distance inside. It checks the pickup with cake at a level sill, including forward and reverse orientations where allowed. It does not guarantee room for a turn, a bouncing suspension, arbitrary loads or an incline. Lay an apron or ramp at the vehicle floor height when the site sits above the street.

## Loading and parking

| Picking up the fishing boat | Transferring a pallet at the kit-built dock |
| --- | --- |
| ![Trailer and boat](gallery/boat-godot.jpg) | ![Freight kit](gallery/bay-godot.jpg) |

![Delivery at the sorting office](gallery/parcel-hall.jpg)

* **Berths** use `site.berth(depot, 547, "Dock_1", 0.35)`. The result holds the loaded truck and a separate staged copy of the freight. Position the second copy with `freight.position = start + delta * t` using the returned vectors. A receiving pallet starts on the platform. A forklift, crane or unloading action must cover the gap to the truck.
* **Creamery** uses `site.berth(dairy, 546, "Receiving")` to align the churns and hatch. The deck on pickup 0001 and the platform are both 0.863 m high.
* **Fire station** uses `site.park(hall, 590, "Stand2", 10)` for the recovery truck. Passing zero as the vehicle ID selects the bay's default. Six spots across four civic buildings list compatible vehicles, yaw and approach distances.
* **Boat shed** uses `site.fishing_boat(shed)`. This places truck 0001 with trailer 0087 and fishing boat 0325 at the sheltered position. Set the Entry aperture to 1 before moving the train towards the quay.
* **Atrium** uses `Passages.floor_stop(block, library.assets[564], 3)`. Floors are numbered 0–4. Attach visitors at `Mount_CarFloor` so the cab carries them.
* **Instruments** use `Passages.aim(station, library.assets[584], 1, 52, 37)` for a bearing of 52° and elevation of 37°. Zero bearing points to local +Z and positive angles turn towards +X. Use index 0 for the observatory and 0 or 1 for the two dishes. Travel clamps at the physical stops.

| Milk collection | Boat storage |
| --- | --- |
| ![Churn platform](gallery/creamery.jpg) | ![Pickup, trailer and boat](gallery/boat-shed.jpg) |

## Airlock sequence

![Pickup on the raised chamber platform](gallery/chamber.jpg)

Use `site.chamber_lift(chamber, t)` on 0587. The same pickup follows the platform for repeated calls. The door first swings to −83° to clear the low platform. The last 16° raise it 1.304 m to the threshold. To load from ground level, park at the marked height of 0.213 m with the door at −83°, then raise. Detach the pickup from `Mount_Raise` before moving it through the chamber. This model extends down into a pit.

## Build a frontage

```gdscript
const Architecture = preload("res://inspection/architecture.gd")

func add_frontage(library) -> void:
    var kit = Architecture.new(library)
    add_child(kit.cottage())
    var dock = kit.goods_room()
    dock.position.x = 13.0
    add_child(dock)
```

The cottage uses roof 0595, paired dormers 0599, stack 0600, flue 0601, entry 0606, side windows 0608, porch 0617 and two courses of corner stones 0622. The goods room combines 0612 with dock 0621. Their receiving walls are simple generated meshes, so they can be replaced without editing the fitted models.

* `kit.facade(605, 615, 1.0)` opens a doorway over a timber balcony. Use zero for the landing ID to omit it. The reference wall is 8 m wide, 6.48 m tall and 174 mm thick, centred on the opening plane. `kit.opening` in the catalog gives the clear cut in that wall. A window's `sill` gives the height from the floor to the cut.
* `kit.roof(596, [602])` attaches a bell cupola. The `hosts` table maps a compatible roof ID to a named seat. Each seat takes one fitting.
* `kit.place(parent, 618, point, "Stair")` puts the top of the timber stair at a landing. The timber and return stairs rise 3.204 m. The stone flight rises 1.264 m. Foot, top and route points are recorded independently. The six-character `Mount_` prefix is omitted from catalog keys.
* Use the `stairs` point arrays as tread-centre guides for authoring smooth walking slopes. The courthouse also has a ramp between two markers. These are placement aids. The GLBs contain visual geometry, with neither navigation nor physics bodies baked into them.

## Recheck after edits

The Blender scripts use the exported triangles. The Godot test checks imported nodes, placement helpers and linked movement. Run the vehicle tests again if a cargo or traffic model changes.

```sh
for test in passage_check driveways building_motion freight_check marina_check civic_check kit_check tambours
do
    blender -b -t 2 --factory-startup --python-exit-code 1 -P authoring/$test.py -- || exit 1
done
godot4.8 --headless --path game -s inspection/check_passages.gd
godot4.8 --headless --path game --import
godot4.8 --headless --path game -s inspection/check_passages.gd -- --packed
```

The tests check sampled poses. They include clear doorway volumes, closed barriers, stair support, headroom, under-vehicle clearance, beam and handwheel motion, platform heights, rear track alignment, swept cargo paths, roof seats and wall clearances. See [building recipes](../authoring/review/buildings.py) for the source of each design.
