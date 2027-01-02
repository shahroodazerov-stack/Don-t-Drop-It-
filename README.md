# Don't Drop It!

Grandma made the tiny couple on top of the wedding cake. Between the bakery and the orchard lie 349 metres of country road and two trampolines. Bring the cake to the reception in one piece. Tomorrow it’s milk. The barn cats have learned to wait by the potholes.

**[Play in your browser](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/)** · [Controls and play guide](docs/PLAY.md) · [Build for iPhone](docs/IPHONE.md) · [Build and test](docs/DEVELOPMENT.md)

[![The Bluebell on its way to the wedding](docs/play/cake.jpg)](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/)

## Drive the Bluebell

Choose **Deliver the cake** or press **Enter**. Hold **Go** with your right thumb and slide your left between the arrows to steer. On a keyboard, use **WASD** or the **arrow keys**. If the cake starts to lean, steer the same way to catch it.

After the wedding, take the milk round. When the blue cat sign comes up, tap **Feed** and run a wheel through the dip. You’ll know you’ve done it right when one of the churns has a passenger.

In the garage, **Drive now** continues the story. Tap **Goals** for a job that will get you closer to a promotion. Or go to **Job board → Freight board → Choose a drive** and pick the kind of trouble you want.

| | |
|:---:|:---:|
| ![Pip boards a milk churn](docs/play/milk.jpg) | ![A robot plugs in by the road](docs/play/night-shift.jpg) |
| Bring Pip, Dot and Mittens home | Get the night shift back on its feet |
| ![A sandwich bound for a ski lift](docs/play/lunch.jpg) | ![Two rivals in Riverton](docs/play/overtaking.jpg) |
| Pull back and let go as the chair passes | Beat the projectionist to the cinema |
| ![Popping corn under the stars](docs/play/popcorn.jpg) | ![The fishing boats return to Port Limone](docs/play/harbour.jpg) |
| Pop eight bags in time for the late show | Get the lighthouse working before the fleet comes in |
| ![Nell alongside the Bluebell](docs/play/coast.jpg) | ![The Honey Wheel and its letter](docs/play/wheel.jpg) |
| Lift both pedals to take the letter | Wind the key to let the newlyweds ride again |
| ![A postcard from the road](docs/play/surprise.jpg) | ![The local photo album](docs/play/album.jpg) |
| Photograph the wildlife | Star a favourite in the album |

- **248 deliveries** across seven districts, with 56 story jobs, five specials and 187 repeatable freight orders. The story teaches [30 ways to carry a load](docs/PLAY.md#one-rule-each).
- **24 vehicles and a custom chassis**, with trailers, suspension, restraints, twelve free paint options and accessories.
- **Seven wind-up toys** hidden in [Nell’s post](docs/PLAY.md#nells-post). Find all seven to invite her into your photos.
- **Paper plane races** against a personal best or a friend’s shared time, plus seven collectible district stamps for postcards.
- **59 roadside scenes** with their own [wind-up key](docs/PLAY.md#take-in-a-show). Stop by the boxing ring or watch a seal clear a brass hoop.
- **65 keepsakes**, an 18-subject photo safari, a postcard album and a toy box with every model.
- **10 original music tracks** and 152 effects and ambience cues. See the [audio guide](docs/AUDIO.md).

The game is free. Every route and vehicle is available through play. The separate [iPhone test build](docs/IPHONE.md#test-the-shop) adds two cosmetic paint packs with local StoreKit prices and a voluntary bonus using a Google sample ad. No real payments are enabled.

To run locally, import [game/project.godot](game/project.godot) in **Godot 4.8**, wait for the initial import and press **F5**. The [packaging guide](docs/DEVELOPMENT.md#package-a-desktop-build) covers Linux, Windows and macOS.

## 3D model library

**1,500 individual models** across **16 collections**. Each entry has a Godot-ready GLB, an editable Blender collection and a reproducible source recipe. The source library contains 187 grouped Blender files.

[Vehicle builds](docs/GARAGE.md) · [Workshop scenes](docs/WORKSHOP.md) · [Buildings](docs/BUILDINGS.md) · [Roads and railways](docs/ROUTES.md) · [Nature](docs/NATURE.md) · [Street props](docs/STREET.md) · [Wildlife](docs/ANIMALS.md) · [Residents](docs/CHARACTERS.md) · [Traffic](docs/TRAFFIC.md) · [Machinery](docs/HAZARDS.md) · [Landmarks](docs/LANDMARKS.md) · [Keepsakes](docs/KEEPSAKES.md) · [Damage](docs/DAMAGE.md) · [Stations](docs/STATIONS.md) · [Sound and music](docs/AUDIO.md) · [Delivery gallery](docs/CARGO.md) · [Fit by carrier](docs/CARGO_FIT.md) · [Distance meshes](docs/DISTANCE.md) · [Blender workflow](authoring/README.md)

## Find an asset

Open a category for renders and file links. Select a number under **Reviewed** to compare the original and revised models from two angles. **1,500 of 1,500** have completed a second art and fit review after the initial release. The four-digit ID stays the same in Blender, the directory, the JSON metadata and the revision records.

| IDs | Visual catalog | Models | Reviewed | Files |
|---|---|---:|---:|---|
| 0001–0024 | [Player vehicles](docs/books/01_vehicles.md) | 24 | [24](docs/comparison/01_vehicles/README.md) | [GLB](game/art/01_vehicles) · [Blender](authoring/blends/01_vehicles) · [Index](game/catalog/01_vehicles.json) |
| 0025–0209 | [Vehicle parts & attachments](docs/books/02_parts.md) | 185 | [185](docs/comparison/02_parts/README.md) | [GLB](game/art/02_parts) · [Blender](authoring/blends/02_parts) · [Index](game/catalog/02_parts.json) |
| 0210–0389 | [Delivery cargo](docs/books/03_cargo.md) | 180 | [180](docs/comparison/03_cargo/README.md) | [GLB](game/art/03_cargo) · [Blender](authoring/blends/03_cargo) · [Index](game/catalog/03_cargo.json) |
| 0390–0484 | [Garage & workshop](docs/books/04_workshop.md) | 95 | [95](docs/comparison/04_workshop/README.md) | [GLB](game/art/04_workshop) · [Blender](authoring/blends/04_workshop) · [Index](game/catalog/04_workshop.json) |
| 0485–0624 | [Buildings & architectural kit](docs/books/05_buildings.md) | 140 | [140](docs/comparison/05_buildings/README.md) | [GLB](game/art/05_buildings) · [Blender](authoring/blends/05_buildings) · [Index](game/catalog/05_buildings.json) |
| 0625–0729 | [Roads, bridges & infrastructure](docs/books/06_routes.md) | 105 | [105](docs/comparison/06_routes/README.md) | [GLB](game/art/06_routes) · [Blender](authoring/blends/06_routes) · [Index](game/catalog/06_routes.json) |
| 0730–0859 | [Vegetation & terrain](docs/books/07_nature.md) | 130 | [130](docs/comparison/07_nature/README.md) | [GLB](game/art/07_nature) · [Blender](authoring/blends/07_nature) · [Index](game/catalog/07_nature.json) |
| 0860–1019 | [Street & environmental props](docs/books/08_street.md) | 160 | [160](docs/comparison/08_street/README.md) | [GLB](game/art/08_street) · [Blender](authoring/blends/08_street) · [Index](game/catalog/08_street.json) |
| 1020–1064 | [Animals & wildlife](docs/books/09_animals.md) | 45 | [45](docs/comparison/09_animals/README.md) | [GLB](game/art/09_animals) · [Blender](authoring/blends/09_animals) · [Index](game/catalog/09_animals.json) |
| 1065–1149 | [People & wearables](docs/books/10_people.md) | 85 | [85](docs/comparison/10_people/README.md) | [GLB](game/art/10_people) · [Blender](authoring/blends/10_people) · [Index](game/catalog/10_people.json) |
| 1150–1204 | [Traffic & service vehicles](docs/books/11_traffic.md) | 55 | [55](docs/comparison/11_traffic/README.md) | [GLB](game/art/11_traffic) · [Blender](authoring/blends/11_traffic) · [Index](game/catalog/11_traffic.json) |
| 1205–1269 | [Obstacles & moving machinery](docs/books/12_hazards.md) | 65 | [65](docs/comparison/12_hazards/README.md) | [GLB](game/art/12_hazards) · [Blender](authoring/blends/12_hazards) · [Index](game/catalog/12_hazards.json) |
| 1270–1324 | [Landmarks & special locations](docs/books/13_landmarks.md) | 55 | [55](docs/comparison/13_landmarks/README.md) | [GLB](game/art/13_landmarks) · [Blender](authoring/blends/13_landmarks) · [Index](game/catalog/13_landmarks.json) |
| 1325–1389 | [Collectibles & decorations](docs/books/14_keepsakes.md) | 65 | [65](docs/comparison/14_keepsakes/README.md) | [GLB](game/art/14_keepsakes) · [Blender](authoring/blends/14_keepsakes) · [Index](game/catalog/14_keepsakes.json) |
| 1390–1479 | [Damage states & debris](docs/books/15_wreckage.md) | 90 | [90](docs/comparison/15_wreckage/README.md) | [GLB](game/art/15_wreckage) · [Blender](authoring/blends/15_wreckage) · [Index](game/catalog/15_wreckage.json) |
| 1480–1500 | [Loading & recovery stations](docs/books/16_logistics.md) | 21 | [21](docs/comparison/16_logistics/README.md) | [GLB](game/art/16_logistics) · [Blender](authoring/blends/16_logistics) · [Index](game/catalog/16_logistics.json) |

## Use the models

* **Godot** — Open [game/project.godot](game/project.godot) in Godot 4.8. Wait for the initial import. Drag a GLB from `res://art` into a scene. For a single model in another project, copy just its GLB. Colors are embedded. In the Compatibility renderer use [the library loader](game/inspection/library.gd) for [correct vertex colors](docs/COLOUR.md).
* **Blender** — Open a source file with Blender 4.3.2 or newer. Use the named collection for the asset. Set the collection's root empty location to zero after appending to remove the display spacing. The bundled mesh objects have material nodes for their **Pigment** color attribute.
* **Scale** — One unit is one metre. In Godot Y is up and a vehicle's nose aims along +Z. The pickup's `Mount_Deck` is at the load surface. Search recursively for mounts and hinges to avoid dependence on importer wrapper nodes.
* **Status** — The inspection tools provide moving parts, assembly markers and optional road, barrier and terrain collision shapes. Residents walk and gesture, wildlife moves and the courier can steer all 24 vehicles. Working traffic, moving bridges and receiving docks have their own test scenes.

## Assembly notes

* [Fit and pose the player vehicles](docs/VEHICLES.md)
* [Assemble a truck or install accessories](docs/GARAGE.md)
* [Fit the workshop, service lifts and lighting](docs/WORKSHOP.md)
* [Place the building kit, test doors and stage deliveries](docs/BUILDINGS.md)
* [Connect roads and rails, stage crossings and pose the ferry](docs/ROUTES.md)
* [Grow the orchard and align roads, waterlines and rock shelves](docs/NATURE.md)
* [Stage the market, farm, docks, campsites and wedding](docs/STREET.md)
* [Pose wildlife, lift animal cargo and populate the aquarium](docs/ANIMALS.md)
* [Check wheel swaps against actual fender clearance](docs/WHEEL_FIT.md)
* [Pose the 180 deliveries and view complete assemblies](docs/CARGO.md)
* [Look up compatible cargo and deck sizes](docs/CARGO_FIT.md)
* [Pose residents, fit clothing and seat the driver](docs/CHARACTERS.md)
* [Drive the traffic fleet and operate its equipment](docs/TRAFFIC.md)
* [Install crossings, moving spans and obstacles](docs/HAZARDS.md)
* [Stage arrivals and transfer freight to landmarks](docs/LANDMARKS.md)
* [Install cab ornaments, place awards and operate arcade machines](docs/KEEPSAKES.md)
* [Match intact and broken props](docs/DAMAGE.md)
* [Place trucks and cargo at stations](docs/STATIONS.md)

## For artists and future agents

Read [the production guide](authoring/README.md) before changing an asset. Review each model’s [revision record](docs/revisions). Each model has an initial build and three refinement passes. Each model also has a V4 entry describing the later changes in shape, material or assembly. The ledger retains hashes and triangle counts for each step. Only final GLBs are distributed in the game project.

The library contains 19,742,439 triangles in aggregate. Stream only the assets used in a scene. Use Godot's mesh LOD and instancing for repeated world props. See [distance meshes](docs/DISTANCE.md) for a lighter second set that keeps the part hierarchy.
