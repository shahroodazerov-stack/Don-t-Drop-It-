## The sun needs the shape of a wheel, not separate rubber, enamel and
## hubcap draws. Keep joints on the original rig and group opaque faces
## per moving part. No replacement geometry participates in driving.
extends RefCounted
const Scenery:=preload("res://play/scenery.gd")

static func fit(vehicle:Node3D,cargo:Node3D) -> void:
    for part:MeshInstance3D in vehicle.find_children("*","MeshInstance3D",true,false):
        if cargo and (cargo==part or cargo.is_ancestor_of(part)):continue
        if not (part.name=="Hull" or part.name=="Tailgate" or part.name.begins_with("Wheel_")):continue
        if part.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_ON or part.skin:continue
        var mesh:=part.mesh as ArrayMesh
        if not mesh or mesh.get_surface_count()<3 or mesh.get_blend_shape_count():continue
        var sheet:=_outline(part,mesh)
        if not sheet:continue
        var shade:=MeshInstance3D.new()
        shade.name="Silhouette"
        shade.mesh=sheet
        shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        part.add_child(shade)

static func _outline(part:MeshInstance3D,mesh:ArrayMesh) -> ArrayMesh:
    var points:=PackedVector3Array()
    var normals:=PackedVector3Array()
    var indices:=PackedInt32Array()
    for i in mesh.get_surface_count():
        var paint:=part.get_active_material(i) as BaseMaterial3D
        if not paint:return null
        if paint.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:continue
        var surface:=mesh.surface_get_arrays(i)
        if not surface[Mesh.ARRAY_NORMAL] or not surface[Mesh.ARRAY_INDEX]:return null
        var verts:PackedVector3Array=surface[Mesh.ARRAY_VERTEX]
        var faces:PackedInt32Array=surface[Mesh.ARRAY_INDEX]
        for lod:Dictionary in RenderingServer.mesh_get_surface(mesh.get_rid(),i).get("lods",[]):
            if lod.edge_length>.24:break
            faces=Scenery.indices(lod.index_data,verts.size())
        var offset:=points.size()
        for k in faces.size():faces[k]+=offset
        indices.append_array(faces)
        points.append_array(verts)
        normals.append_array(surface[Mesh.ARRAY_NORMAL])
    if points.is_empty():return null
    var data:=[]
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX]=points
    data[Mesh.ARRAY_NORMAL]=normals
    data[Mesh.ARRAY_INDEX]=indices
    var sheet:=ArrayMesh.new()
    sheet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    return sheet
