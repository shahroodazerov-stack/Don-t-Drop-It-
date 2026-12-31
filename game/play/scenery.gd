## The packed files keep one surface per distant silhouette. Only passive
## scenery participates. Active road actors always keep their original rigs.
extends RefCounted
const Motion:=preload("res://inspection/motion.gd")
const Library:=preload("res://inspection/library.gd")
var db:Library
var meshes:Dictionary[int,ArrayMesh]={}
var pairs:Array[Pair]=[]
var quality:int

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

func focus(eye:Vector3) -> void:
    for p in pairs:
        var actor:=p.near_node
        var d:=eye.distance_squared_to(actor.position)
        var near_view:=d<(p.outer if actor.visible else p.inner)
        if actor.visible!=near_view:
            actor.visible=near_view
            p.far_node.visible=not near_view
        if p.moves and not near_view:p.far_node.transform=actor.transform
