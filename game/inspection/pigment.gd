## glTF specifies linear RGB for COLOR_0. Godot 4's Compatibility
## renderer multiplies these bytes directly into an sRGB albedo.
## Convert the display copy once. Preserve indices, UVs, normals, LODs,
## imported resources and all three alpha modes. The copy is also where a
## surface gets its handmade stuff.
class_name DeliveryPigment
extends RefCounted

const Handmade := preload("res://inspection/handmade.gd")

var cache := {}
var since_cleanup := 0
var srgb := PackedByteArray()

func _init() -> void:
    for value in 256:
        srgb.append(Color(value / 255.0, 0, 0).linear_to_srgb().r8)

static func needed() -> bool:
    return DisplayServer.get_name() != "headless" and RenderingServer.get_current_rendering_method() == "gl_compatibility"

func display_copy(mesh: ArrayMesh, grain := 1.) -> ArrayMesh:
    if mesh.has_meta("ddi_srgb"):
        return mesh
    if mesh.has_meta("ddi_baked"):
        # Its colours are ready, and the mesh belongs to one model, so it needs no copy.
        for i in mesh.get_surface_count():
            mesh.surface_set_material(i, Handmade.dress(mesh.surface_get_material(i), grain))
        mesh.set_meta("ddi_srgb", true)
        return mesh
    var id := mesh.get_instance_id()
    if cache.has(id):
        var previous := (cache[id] as WeakRef).get_ref() as ArrayMesh
        if previous:
            return previous
    since_cleanup += 1
    if since_cleanup >= 128:
        since_cleanup = 0
        for key in cache.keys():
            if not cache[key].get_ref():
                cache.erase(key)
    var target := mesh.duplicate() as ArrayMesh
    target.set_meta("ddi_srgb", true)
    cache[id] = weakref(target)
    for i in mesh.get_surface_count():
        var mat := mesh.surface_get_material(i) as BaseMaterial3D
        target.surface_set_material(i, Handmade.dress(mat, grain))
        if not mat or not mat.vertex_color_use_as_albedo:
            continue
        var fmt := mesh.surface_get_format(i)
        if not (fmt & Mesh.ARRAY_FORMAT_COLOR):
            continue
        var count := mesh.surface_get_array_len(i)
        var stride := RenderingServer.mesh_surface_get_format_attribute_stride(fmt, count)
        var offset := RenderingServer.mesh_surface_get_format_offset(fmt, count, Mesh.ARRAY_COLOR)
        var attributes: PackedByteArray = RenderingServer.mesh_get_surface(mesh.get_rid(), i).attribute_data
        if attributes.size() != stride * count or offset + 4 > stride:
            push_error("Unexpected vertex color layout on " + mesh.resource_name)
            continue
        for j in count:
            var k := offset + stride * j
            attributes[k] = srgb[attributes[k]]
            attributes[k+1] = srgb[attributes[k+1]]
            attributes[k+2] = srgb[attributes[k+2]]
        target.surface_update_attribute_region(i, 0, attributes)
    return target

func apply(model: Node3D, grain := 1.) -> Node3D:
    if not model:
        return null
    for instance in model.find_children("*", "MeshInstance3D", true, false):
        if instance.mesh is ArrayMesh:
            instance.mesh = display_copy(instance.mesh, grain)
    return model

