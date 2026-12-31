# Matching the Blender palette in Godot

![The Bluebell pickup on a gravel lane, in Godot Compatibility](gallery/cake-in-godot.jpg)

The GLBs store linear vertex RGB as required by glTF, plus sRGB albedo textures for paint, fabric, timber and road surfaces. On Godot 4.8's Compatibility renderer, standard vertex color materials read those vertex values directly into the display-space albedo. Midtones come out too dark. The inspection scenes use [DeliveryLibrary](../game/inspection/library.gd) to correct this when a model is instanced.

![An unlit section of road in three color states](gallery/palette.jpg)

From left to right the samples are raw Compatibility output, the display correction and the same aggregate texture multiplied by a solid reference swatch. The corrected model retains its shaded edges, sealed cracks, paint and roadside details. The reference deliberately ignores all vertex paint.

## Using a model

For this project's Godot scenes, load the model by ID. The loader handles the check and shares the corrected mesh while it is in use.

```gdscript
var library := DeliveryLibrary.new()
var truck := library.instance(1)
add_child(truck)
```

For a standalone GLB instantiated separately, copy [pigment.gd](../game/inspection/pigment.gd) to your project. Keep a single helper for repeated scenery. Call it on the newly instantiated model before changing its materials.

```gdscript
var pigment := DeliveryPigment.new()

func show_model(scene: PackedScene) -> void:
    var instance := scene.instantiate() as Node3D
    if DeliveryPigment.needed():
        pigment.apply(instance)
    add_child(instance)
```

* The correction targets standard vertex-color materials in this library. Forward+, Mobile, Blender and external glTF viewers use the original assets. Setting `library.match_colors = false` disables the display adjustment.
* The source material and on-disk GLB stay unchanged. A raw GLB dragged into the Compatibility editor still shows unadjusted colors until the helper runs. A corrected mesh is for display only. Export from the original.
* Keep color correction out of custom shaders that already decode the original linear vertex values. Headless geometry checks skip the display copy.
* The helper updates RGB using the format's attribute offset and stride. It preserves opacity, texture coordinates, shape and mesh LODs. The cache holds weak references. First instantiation has a CPU cost, so pre-load large groups outside time-critical frames.

## The handmade look

Everything in the game is meant to look made by hand: clay faces, knitted clothes, a quilt for the hills, cut card for the mountains and stitched felt for the menus. The parts that decide this are few.

| What you see | Where it is set |
|---|---|
| Clay, felt, yarn, knit, foil, card and brushed paint on all 1,500 models | The `FINISH` table in [handmade.gd](../game/inspection/handmade.gd), by material name. [stuffs.py](../authoring/stuffs.py) draws the maps. |
| Knitted, wound and stuffed trees, hedges and rocks | [wool.py](../authoring/wool.py) |
| The quilted hills | [pasture.gdshader](../game/play/pasture.gdshader) |
| Card mountains, hung clouds, cloth water | [distance_view.gd](../game/play/distance_view.gd), [daylight.gdshader](../game/play/daylight.gdshader), [ripples.gdshaderinc](../game/play/ripples.gdshaderinc) |
| Dyes for the sky and fields of each district | `SKIES` and `FIELDS` in [weather.gd](../game/play/weather.gd) |
| Felt patches, stitches and lettering | `felt()` and `board()` in [ink.gd](../game/ui/ink.gd). [faces.gd](../game/tests/faces.gd) draws the two dials. |

Shadows, highlights and gloss should come from the stuff itself. Avoid glossy highlight strokes, glows and gradients on the interface.

## Test

The import already converts the colours of the packed models, see [bake.gd](../game/inspection/bake.gd). This test covers the conversion of a source file. Run it with a graphics display or a virtual one such as Xvfb. The test reads the updated graphics buffers. Godot's dummy headless driver cannot verify those writes.

```sh
godot4.8 --path game --rendering-method gl_compatibility --audio-driver Dummy -s inspection/check_pigment.gd -- --raw --all
```

