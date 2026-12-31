## Runs when Godot imports a model. Joins the plain painted surfaces of every
## part into one that wears handmade.tres, and converts the colours that
## pigment.gd would otherwise convert each time the game loads the model.
@tool
extends EditorScenePostImport
const Handmade := preload("res://inspection/handmade.gd")
const Library := preload("res://inspection/library.gd")
const PRINTS := ["Quarter_sawn","Canvas_duck","Aggregate","Mineral","Dry_earth","Undercoat","Riven_bark","Canopy","Cut_straw"]
static var library: Library
var known := {}

func _post_import(scene: Node) -> Object:
    if not library: library = Library.new()
    var file := get_source_file().get_file()
    var id := file.to_int() if file[0].is_valid_int() else 0
    # Player vehicles are repainted surface by surface, see rig.gd.
    var join := id > 24 and id != 140
    for item: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
        var subject := int(item.name.trim_prefix("Distant")) if file.begins_with("group") else id
        if not library.assets.has(subject) or not item.mesh is ArrayMesh: continue
        if not known.has(item.mesh):
            known[item.mesh] = bake(item.mesh, Library.grain(library.assets[subject]), join)
        item.mesh = known[item.mesh]
    return scene

static func bake(mesh: ArrayMesh, grain: float, join: bool) -> ArrayMesh:
    if mesh.get_blend_shape_count(): return mesh
    var plain := SurfaceTool.new()
    var stuff := PackedVector2Array()
    var others := []
    for i in mesh.get_surface_count():
        var arrays := mesh.surface_get_arrays(i)
        var mat := mesh.surface_get_material(i) as BaseMaterial3D
        if arrays[Mesh.ARRAY_BONES] != null: return mesh
        share(mat)
        if mat and mat.vertex_color_use_as_albedo and arrays[Mesh.ARRAY_COLOR] != null:
            var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
            for k in colors.size():
                var c := colors[k]
                colors[k] = Color(c,1.).linear_to_srgb() if c.a == 1. else Color(Color(c,1.).linear_to_srgb(),c.a)
            arrays[Mesh.ARRAY_COLOR] = colors
        var row := Handmade.index(mat) if join else -1
        if row < 0:
            others.append([arrays,mat])
            continue
        var part := ArrayMesh.new()
        for unused in [Mesh.ARRAY_TANGENT,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]: arrays[unused] = null
        part.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        plain.append_from(part,0,Transform3D.IDENTITY)
        var made := PackedVector2Array()
        made.resize(arrays[Mesh.ARRAY_VERTEX].size())
        made.fill(Vector2(row,grain))
        stuff.append_array(made)
    var target := ImporterMesh.new()
    if stuff:
        var arrays := plain.commit_to_arrays()
        arrays[Mesh.ARRAY_TEX_UV2] = stuff
        target.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Handmade.MIXED,"Handmade")
    for other in others:
        target.add_surface(Mesh.PRIMITIVE_TRIANGLES,other[0],[],{},other[1],other[1].resource_name if other[1] else "")
    target.generate_lods(25.,60.,[])
    var baked := target.get_mesh()
    baked.resource_name = mesh.resource_name
    baked.set_meta("ddi_baked",true)
    return baked

## 1,382 of the pictures inside the GLBs are copies of the same nine.
static func share(mat: BaseMaterial3D) -> void:
    if not mat or not mat.albedo_texture: return
    var file := mat.albedo_texture.resource_path.get_file()
    for common in PRINTS:
        if file.ends_with("_"+common+".png"): mat.albedo_texture = load(Handmade.PRINTS+common+".png")
