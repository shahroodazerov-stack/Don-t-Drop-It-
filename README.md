# Don't Drop It!

Drive a wedding cake up a mountain in a pickup truck. Keep the couple on top, slide through the bends for a bigger tip and go again the moment it all falls off. Then take a sleeping bear home without waking her or outrun a goose who wants her eggs back.

**[Play in your browser](https://shahroodazerov-stack.github.io/Don-t-Drop-It-/)** · **[Download for Windows x64](https://codeload.github.com/Sazeri02/godot-game-3/zip/refs/heads/windows-playtest)** · [Watch 55 seconds of gameplay](https://raw.githubusercontent.com/Sazeri02/godot-game-3/main/docs/play/Dont-Drop-It-Gameplay.mp4) · [Controls and play guide](docs/PLAY.md) · [Build and test](docs/DEVELOPMENT.md)

[![The wedding cake delivery in Godot](docs/play/cake.jpg)](https://raw.githubusercontent.com/Sazeri02/godot-game-3/main/docs/play/Dont-Drop-It-Gameplay.mp4)

## Play the game

**Windows** — Choose **Extract All** on the [playtest ZIP](https://codeload.github.com/Sazeri02/godot-game-3/zip/refs/heads/windows-playtest). Open the extracted folder. Run **Assemble.cmd** once, wait for **Ready**, then open **DontDropIt.exe**. Keep the PCK beside it. The [download branch](https://github.com/Sazeri02/godot-game-3/tree/windows-playtest) contains the unsigned build, a plain-text Windows command file to join the pieces and checksums for the two game files. No extra software is needed.

**Godot 4.8** — Import [game/project.godot](game/project.godot) from this branch. Wait for the import to finish and press **F5**. The editor runs the game directly. [Export instructions](docs/DEVELOPMENT.md#package-a-desktop-build) cover Linux, Windows and macOS.

Press **Enter** twice to start your first job. Drive with **WASD** or the **arrow keys**. When the load leans, steer the same way. In the garage, choose **Job board** to see the story deliveries or **Freight board** to try any cargo immediately.

| | |
|:---:|:---:|
| ![Buying springs for the Bluebell](docs/play/lift.jpg) | ![A bear rides through the woods](docs/play/bear.jpg) |
| Fit parts and tune the suspension | Bring Maple home without waking her |
| ![Driving the aquarium through Port Limone](docs/play/docks.jpg) | ![A horseshoe magnet collects metal](docs/play/magnet.jpg) |
| Keep water in the aquarium | Collect tools and dodge heavy scrap |
| ![A rubber duck on the harbour road](docs/play/duck.jpg) | ![The milk round on a phone](docs/play/phone.jpg) |
| Keep the duck on the truck | Weave between potholes with your thumbs |

- **56 campaign jobs** in seven districts, from Buttercup Valley to Rocket Ridge.
- **187 freight jobs** with live animals, fragile glass, heavy machinery and more.
- **24 vehicles and a custom chassis**, with trailers, suspension, restraints, paint and accessories.
- **65 keepsakes**, an 18-subject photo safari, a postcard album and a toy box with every model.
- **10 original music tracks** and 121 effects and ambience cues. See the [audio guide](docs/AUDIO.md).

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

The library contains 18,648,228 triangles in aggregate. Stream only the assets used in a scene. Use Godot's mesh LOD and instancing for repeated world props. See [distance meshes](docs/DISTANCE.md) for a lighter second set that keeps the part hierarchy.
