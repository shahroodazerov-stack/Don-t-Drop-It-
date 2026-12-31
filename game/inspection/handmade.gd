## What every surface in the library is made of. The models keep their colours
## and shapes. This lays a stuff over them: pressed clay, felt, wool, foil, card.
## The maps are projected from the model's own axes, so they need no UVs and
## travel with a moving part. authoring/stuffs.py draws them.
class_name DeliveryHandmade
extends RefCounted

# Finish: [stuff, repeats per metre, normal strength, roughness, metallic]
const FINISH := {
    "Gouache":["clay",.62,.85,.80,0.], "Glaze":["clay",.62,.7,.42,0.], "Enamel":["brush",.55,1.,.50,0.],
    "Satin metal":["foil",.9,.75,.52,.22], "Polished silver":["foil",1.4,1.,.30,.55],
    "Soft rubber":["clay",.9,1.,.88,0.], "Screen print":["card",.8,.6,.82,0.],
    "Floorboards":["brush",.7,1.1,.86,0.], "Duck canvas":["weave",1.1,1.,.95,0.],
    "Undercoat":["felt",.9,1.3,1.,0.], "Canopy":["felt",.55,1.4,1.,0.], "Cut straw":["yarn",1.1,1.,1.,0.],
    "Riven bark":["felt",.6,1.2,1.,0.], "Mineral":["felt",.45,1.2,1.,0.], "Earth":["weave",.42,.9,1.,0.],
    "Rolled aggregate":["card",.35,1.1,.95,0.],
    # Finishes that only the handmade models use.
    "Wool":["yarn",.55,1.2,1.,0.], "Felt":["felt",.6,1.3,1.,0.], "Knit":["knit",.42,1.2,1.,0.], "Card":["card",.6,1.,.9,0.], "Sacking":["weave",.8,1.,1.,0.],
}
static var made := {}
## What bake.gd gives the plain painted surfaces, all in one.
const MIXED := preload("res://inspection/handmade.tres")

## Wood, canvas and so on, once. The GLBs each carry a copy, which bake.gd swaps for these.
const PRINTS := "res://materials/prints/"

## Row of FINISH for a surface that is nothing but paint, or -1.
static func index(mat: BaseMaterial3D) -> int:
    if not mat or mat.transparency or mat.emission_enabled or mat.albedo_texture: return -1
    if not mat.vertex_color_use_as_albedo or mat.albedo_color != Color.WHITE or mat.cull_mode: return -1
    return FINISH.keys().find(mat.resource_name.trim_prefix("DDI "))

static func finish(source: BaseMaterial3D) -> Array:
    return FINISH.get(source.resource_name.trim_prefix("DDI "),[]) if source else []

static func shade(stuff: String) -> Texture2D:
    return load("res://materials/%s_shade.png"%stuff)

static func normal(stuff: String) -> Texture2D:
    return load("res://materials/%s_normal.png"%stuff)

static func dress(source: Material, grain := 1.) -> Material:
    var row := finish(source as BaseMaterial3D)
    if row.is_empty():
        return source
    # Models with the same finish and a shared print wear the same material.
    var id := str(source.get_instance_id())
    var print_map := (source as BaseMaterial3D).albedo_texture
    if print_map and print_map.resource_path.begins_with(PRINTS):
        id = "%s %s %s %s %d %d" % [source.resource_name,print_map.resource_path,grain,source.albedo_color,source.transparency,source.cull_mode]
    if made.has(id):
        var known: Material = made[id].get_ref()
        if known: return known
    var mat := source.duplicate() as BaseMaterial3D
    mat.roughness=row[3]
    mat.metallic=row[4]
    mat.normal_enabled=true
    mat.normal_scale=row[2]
    mat.detail_enabled=true
    mat.detail_blend_mode=BaseMaterial3D.BLEND_MODE_MUL
    mat.detail_uv_layer=BaseMaterial3D.DETAIL_UV_2
    mat.detail_albedo=shade(row[0])
    mat.detail_normal=normal(row[0])
    mat.uv2_triplanar=true
    mat.uv2_scale=Vector3.ONE*float(row[1])*grain
    made[id]=weakref(mat)
    return mat

## The same stuff for the project's own shaders, see stuff.gdshaderinc.
static func lay(mat: ShaderMaterial, source: BaseMaterial3D) -> void:
    var row := finish(source)
    if row.is_empty(): row=FINISH.Gouache
    mat.set_shader_parameter("stuff_shade",shade(row[0]))
    mat.set_shader_parameter("stuff_normal",normal(row[0]))
    mat.set_shader_parameter("stuff_scale",row[1])
    mat.set_shader_parameter("stuff_relief",row[2])
