"""Refresh the top-level guide from the completed asset books."""

from plan import ROOT, BOOKS, book
import json


def update():
    rows = []
    total = 0
    files = set()
    count = 0
    reviewed = 0
    for key, n, label in BOOKS:
        prefix, start, _, _ = book(key)
        guide = f"docs/books/{prefix}.md"
        if not (ROOT / guide).exists():
            continue
        data = json.loads((ROOT / "game/catalog" / f"{prefix}.json").read_text())
        files.update(r["source"] for r in data)
        total += len(data)
        revised = sum(r.get("revision") == 4 for r in data)
        reviewed += revised
        count += sum(r["triangles"] for r in data)
        pair = f"[{revised}](docs/comparison/{prefix}/README.md)" if revised else "0"
        rows.append(
            f"| {start:04}–{start+n-1:04} | [{label}]({guide}) | {len(data)} | {pair} | [GLB](game/art/{prefix}) · [Blender](authoring/blends/{prefix}) · [Index](game/catalog/{prefix}.json) |"
        )
    table = "\n".join(rows)
    # The player guide and screenshots above the index are edited by hand.
    target = ROOT / "README.md"
    heading = "## 3D model library"
    intro = target.read_text().partition(heading + "\n")[0] if target.exists() else "# Don't Drop It!"
    readme = f"""{intro.rstrip()}

## 3D model library

**{total:,} individual models** across **{len(rows)} collections**. Each entry has a Godot-ready GLB, an editable Blender collection and a reproducible source recipe. The source library contains {len(files)} grouped Blender files.

[Vehicle builds](docs/GARAGE.md) · [Workshop scenes](docs/WORKSHOP.md) · [Buildings](docs/BUILDINGS.md) · [Roads and railways](docs/ROUTES.md) · [Nature](docs/NATURE.md) · [Street props](docs/STREET.md) · [Wildlife](docs/ANIMALS.md) · [Residents](docs/CHARACTERS.md) · [Traffic](docs/TRAFFIC.md) · [Machinery](docs/HAZARDS.md) · [Landmarks](docs/LANDMARKS.md) · [Keepsakes](docs/KEEPSAKES.md) · [Damage](docs/DAMAGE.md) · [Stations](docs/STATIONS.md) · [Sound and music](docs/AUDIO.md) · [Delivery gallery](docs/CARGO.md) · [Fit by carrier](docs/CARGO_FIT.md) · [Distance meshes](docs/DISTANCE.md) · [Blender workflow](authoring/README.md)

## Find an asset

Open a category for renders and file links. Select a number under **Reviewed** to compare the original and revised models from two angles. **{reviewed:,} of {total:,}** have completed a second art and fit review after the initial release. The four-digit ID stays the same in Blender, the directory, the JSON metadata and the revision records.

| IDs | Visual catalog | Models | Reviewed | Files |
|---|---|---:|---:|---|
{table}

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

The library contains {count:,} triangles in aggregate. Stream only the assets used in a scene. Use Godot's mesh LOD and instancing for repeated world props. See [distance meshes](docs/DISTANCE.md) for a lighter second set that keeps the part hierarchy.
"""
    target.write_text(readme)


if __name__ == "__main__":
    update()
