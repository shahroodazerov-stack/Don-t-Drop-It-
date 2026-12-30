## Check a representative set or pass --all. Compare a display copy to
## its original, including the non-colour bytes used by textured materials.
extends SceneTree

const Handmade := preload("res://inspection/handmade.gd")
const Library := preload("res://inspection/library.gd")

var count := 0
var vertices := 0
var issues := 0
var surfaces := 0
var library: Library

func expect(ok: bool, label: String) -> void:
    if not ok:
        issues += 1
        if issues < 8:
            push_error(label)

func _init() -> void:
    if DisplayServer.get_name() == "headless":
        push_error("This test reads back a vertex buffer. Use the Compatibility renderer with a real or virtual display.")
        quit(2)
        return
    var args := OS.get_cmdline_user_args()
    library = Library.new("--raw" not in args)
    library.match_colors = false
    var examples := [1, 24, 60, 105, 157, 210, 303, 319, 336, 401, 517, 621, 625, 632, 664, 694, 717, 718, 729]
    var ids := library.assets.keys() if "--all" in args else examples
    for id in ids:
        var model := library.instance(id)
        expect(model != null, str(id))
        if not model:
            continue
        for item in model.find_children("*", "MeshInstance3D", true, false):
            verify(item.mesh, "%04d/%s" % [id, item.name])
        model.free()
        count += 1
    print("Display colors %d models, %d surfaces, %d vertices, %d errors" % [count, surfaces, vertices, issues])
    quit(int(issues != 0 or not vertices))

func verify(original: ArrayMesh, label: String) -> void:
    var rs := RenderingServer
    var copy := library.pigment.display_copy(original)
    expect(copy != original and not original.has_meta("ddi_srgb"), label)
    expect(copy == library.pigment.display_copy(original), label + " duplicate")
    expect(copy == library.pigment.display_copy(copy), label + " double conversion")
    for i in original.get_surface_count():
        var before := rs.mesh_get_surface(original.get_rid(), i)
        var after := rs.mesh_get_surface(copy.get_rid(), i)
        for key in ["format", "vertex_data", "vertex_count", "index_data", "index_count", "lods", "uv_scale"]:
            expect(before.get(key) == after.get(key), label + " changed " + key)
        # The one intended change: the surface wears its handmade stuff, shared by every model.
        var raw := original.surface_get_material(i) as BaseMaterial3D
        var worn := copy.surface_get_material(i) as BaseMaterial3D
        expect(worn == Handmade.dress(raw), label + " material")
        if raw: expect(worn.transparency == raw.transparency and worn.albedo_texture == raw.albedo_texture and worn.cull_mode == raw.cull_mode, label + " finish")
        var a: PackedByteArray = before.attribute_data
        var b: PackedByteArray = after.attribute_data
        var c: int = before.vertex_count
        var step := rs.mesh_surface_get_format_attribute_stride(before.format, c)
        var off := rs.mesh_surface_get_format_offset(before.format, c, Mesh.ARRAY_COLOR)
        for j in [0, c / 2, c - 1]:
            var k: int = j * step
            var color := Color8(a[k+off], a[k+off+1], a[k+off+2]).linear_to_srgb()
            expect(b[k+off] == color.r8 and b[k+off+1] == color.g8 and b[k+off+2] == color.b8, label + " RGB")
            expect(a.slice(k+off+3,k+step) == b.slice(k+off+3,k+step), label + " attributes")
        surfaces += 1
        vertices += c

