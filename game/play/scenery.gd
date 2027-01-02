## The packed files keep one surface per distant silhouette. Only passive
## scenery participates. Active road actors always keep their original rigs.
extends RefCounted
const Crops:=preload("res://play/crops.gd")
const Motion:=preload("res://inspection/motion.gd")
const Library:=preload("res://inspection/library.gd")
# Edge length before the importer drops a whole crown or leaves a trunk
# behind. Reuse the profile on the roadside at this distance as well.
const LAST_BRANCH:={
    730:2.12,731:1.12,732:.68,733:1.57,734:.82,735:1.24,
    737:.54,738:.65,741:.98,742:1.86,743:1.63,745:.83,746:.95,747:1.12,
    750:.64,751:.71,752:.65,753:.76,756:.72,757:.79
}

var db:Library
var meshes:Dictionary[int,ArrayMesh]={}
var pairs:Array[Pair]=[]
var quality:int
var city:RefCounted
var view:Camera3D

class Pair:
    var near_node:Node3D
    var far_node:MeshInstance3D
    var inner:float
    var outer:float
    var moves:bool

func _init(library:Library,level:int) -> void:
    db=library
    quality=level

func get_shape(id:int) -> ArrayMesh:
    if meshes.has(id):return meshes[id]
    var path:="res://scenery/group%d.glb"%floori(float(id)/10.)
    if not ResourceLoader.exists(path):return null
    var resource:PackedScene=load(path)
    var sheet:=resource.instantiate()
    for view:MeshInstance3D in sheet.find_children("Distant*","MeshInstance3D",true,false):
        var index:=int(view.name.trim_prefix("Distant"))
        meshes[index]=db.pigment.display_copy(view.mesh,db.grain(db.assets[index])) if db.match_colors else view.mesh
    sheet.free()
    return meshes.get(id)

static func indices(bytes:PackedByteArray,vertices:int) -> PackedInt32Array:
    if vertices>65536:return bytes.to_int32_array()
    var values:=PackedInt32Array()
    values.resize(bytes.size()/2)
    for n in values.size():values[n]=bytes.decode_u16(n*2)
    return values

# One array and one wind material all the way from the truck to the
# horizon. The original screen-space thresholds still pick the closer
# shapes. Add a final row of indices to the little forest silhouette.
func treetop(id:int,source:ArrayMesh) -> ArrayMesh:
    var field:=Crops.LIMIT.has(id)
    if not field and (not LAST_BRANCH.has(id) or source.get_surface_count()!=1):return source
    if source.get_blend_shape_count():return source
    var profile:=Crops.field(id) if field else get_shape(id)
    if not profile:return source
    var limit:float=Crops.LIMIT[id] if field else LAST_BRANCH[id]
    var data:=source.surface_get_arrays(0)
    var extra:=profile.surface_get_arrays(0)
    var first:int=data[Mesh.ARRAY_VERTEX].size()
    var levels:={}
    var faces:=profile.surface_get_array_index_len(0)
    for lod:Dictionary in RenderingServer.mesh_get_surface(source.get_rid(),0).get("lods",[]):
        if float(lod.edge_length)>=limit or lod.index_data.size()<=faces*2:break
        levels[lod.edge_length]=indices(lod.index_data,first)
    var final:PackedInt32Array=extra[Mesh.ARRAY_INDEX]
    for k in final.size():final[k]+=first
    levels[limit]=final
    for channel in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR]:
        data[channel].append_array(extra[channel])
    var wool:=preload("res://inspection/handmade.gd").FINISH.keys().find("Wool")
    for n:Vector3 in extra[Mesh.ARRAY_NORMAL]:
        if data[Mesh.ARRAY_TANGENT]!=null:
            var tangent:=(Vector3.UP if absf(n.y)<.9 else Vector3.RIGHT).cross(n).normalized()
            data[Mesh.ARRAY_TANGENT].append_array(PackedFloat32Array([tangent.x,tangent.y,tangent.z,1.]))
        if data[Mesh.ARRAY_TEX_UV]!=null:data[Mesh.ARRAY_TEX_UV].append(Vector2.ZERO)
        if data[Mesh.ARRAY_TEX_UV2]!=null:data[Mesh.ARRAY_TEX_UV2].append(Vector2(wool,1.))
    var joined:=ArrayMesh.new()
    joined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[],levels)
    joined.surface_set_material(0,source.surface_get_material(0))
    # The underside of the raised soil bed has a different material.
    # Keep its importer levels, even when the ears have changed shape.
    for i in range(1,source.get_surface_count()):
        var other:={}
        var count:=source.surface_get_array_len(i)
        for lod:Dictionary in RenderingServer.mesh_get_surface(source.get_rid(),i).get("lods",[]):
            other[lod.edge_length]=indices(lod.index_data,count)
        joined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,source.surface_get_arrays(i),[],other)
        joined.surface_set_material(i,source.surface_get_material(i))
    return joined

# Passive pieces in the catalogue model's local space. The near plants
# with moving leaves use their own breeze material in dressing.gd instead.
func parts(id:int) -> Array:
    var pieces:=[]
    var source:=db.instance(id)
    if source:
        for piece:MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
            if piece.mesh and piece.visible:
                pieces.append([piece.mesh,Motion.transform_in_asset(source,piece)])
        source.free()
    return pieces

static func batch(part:Array,places:Array) -> MultiMeshInstance3D:
    var group:=MultiMesh.new()
    group.transform_format=MultiMesh.TRANSFORM_3D
    group.mesh=part[0]
    group.instance_count=places.size()
    for i in places.size():group.set_instance_transform(i,places[i]*part[1])
    var piece:=MultiMeshInstance3D.new()
    piece.multimesh=group
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return piece

func watch(id:int,actor:Node3D,reach:float,limit:float,moves:=false) -> void:
    if not actor:return
    var shape:=get_shape(id)
    if not shape:return
    var outer:=MeshInstance3D.new()
    outer.mesh=shape
    outer.transform=actor.transform
    outer.visibility_range_end=limit
    outer.visibility_range_end_margin=3.
    outer.lod_bias=.68
    if not quality:outer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    outer.hide()
    actor.get_parent().add_child(outer)
    var pair:=Pair.new()
    pair.near_node=actor
    pair.far_node=outer
    pair.moves=moves
    var range_m:=reach*(.66 if not quality else 1.24 if quality==2 else 1.)
    pair.inner=pow(range_m-1.,2)
    pair.outer=pow(range_m+1.,2)
    pairs.append(pair)

# The first update after a handoff poses the animals before the camera
# chooses distances. Hidden joints are normally skipped, so restore the
# original visibility first, including models in the hysteresis band.
func reset_focus() -> void:
    for pair in pairs:
        if not pair.near_node.visible:
            pair.near_node.show()
            pair.far_node.hide()

func focus(eye:Vector3,camera:Camera3D=null) -> void:
    if city:
        if camera:view=camera
        if is_instance_valid(view) and view.is_inside_tree():city.focus(view)
    for p in pairs:
        var actor:=p.near_node
        var d:=eye.distance_squared_to(actor.position)
        var near_view:=d<(p.outer if actor.visible else p.inner)
        if actor.visible!=near_view:
            actor.visible=near_view
            p.far_node.visible=not near_view
        if p.moves and not near_view:p.far_node.transform=actor.transform
