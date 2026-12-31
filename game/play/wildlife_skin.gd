## The pasture animals arrive as many small hinged pieces. Keep their named
## joints and animation, but draw one skinned surface per finish. A vertex
## belongs entirely to its own joint, like a wooden toy on brass pins.
extends RefCounted
const Library:=preload("res://inspection/library.gd")
const Motion:=preload("res://inspection/motion.gd")
const LIMITS:=[.031,.068,.137,.31,.63]
var cache:Dictionary[int,ArrayMesh]={}
var live:Dictionary[Node3D,Body]={}
class Body:
    var skeleton:=Skeleton3D.new()
    var parts:Array[Node]=[]
    var model:Node3D
    func pose() -> void:
        for i in parts.size():
            var part:=parts[i] as MeshInstance3D
            skeleton.set_bone_pose(i,Motion.transform_in_asset(model,part))

func dress(model:Node3D,row:Dictionary) -> void:
    var id:=int(row.id)
    var parts:=model.find_children("*","MeshInstance3D",true,false)
    if parts.size()<5:return
    var size:=Library.vector(row.size)
    if not cache.has(id):cache[id]=_combine(parts,maxf(size.y,size.z))
    if not cache[id]:return
    var body:=Body.new()
    body.parts=parts
    body.model=model
    model.add_child(body.skeleton)
    var skin:=Skin.new()
    for i in parts.size():
        var part:=parts[i] as MeshInstance3D
        body.skeleton.add_bone("Piece%d"%i)
        skin.add_bind(i,Transform3D.IDENTITY)
        part.hide()
    var actor:=MeshInstance3D.new()
    actor.name="Timber"
    actor.mesh=cache[id]
    actor.skin=skin
    actor.skeleton=NodePath("..")
    # The sheet lists folded wings. Leave space for their full span.
    var extra:=size.z*.61 if id>=1060 else .09
    actor.custom_aabb=AABB(Library.vector(row.minimum),size).grow(extra)
    body.skeleton.add_child(actor)
    live[model]=body
    body.pose()

func pose(model:Node3D) -> void:
    if model.visible and live.has(model):live[model].pose()

# Use existing reduced triangles from the imported mesh. The silhouettes
# stay whole as the camera crosses from one distance to another.
class Finish:
    var tools:=SurfaceTool.new()
    var bones:=PackedInt32Array()
    var weights:=PackedFloat32Array()
    var levels:={}
    var count:=0

func _combine(parts:Array[Node],size:float) -> ArrayMesh:
    var groups:Dictionary[Material,Finish]={}
    for i in parts.size():
        var part:=parts[i] as MeshInstance3D
        var mesh:=part.mesh as ArrayMesh
        if not mesh or not part.visible:return null
        for k in mesh.get_surface_count():
            var mat:=part.get_active_material(k)
            if not mat:return null
            if not groups.has(mat):groups[mat]=Finish.new()
            var batch:=groups[mat]
            batch.tools.append_from(mesh,k,Transform3D.IDENTITY)
            var length:=mesh.surface_get_array_len(k)
            if length>65535 or mesh.surface_get_array_index_len(k)==0:return null
            var first:=batch.count
            batch.count+=length
            batch.bones.resize(4*batch.count)
            batch.weights.resize(4*batch.count)
            for j in range(first*4,batch.count*4,4):
                batch.bones[j]=i
                batch.weights[j]=1.
            var lods:Array=RenderingServer.mesh_get_surface(mesh.get_rid(),k).get("lods",[])
            for threshold:float in LIMITS:
                var target:=threshold*size
                var indices:PackedInt32Array=batch.levels.get_or_add(target,PackedInt32Array())
                var lower:=PackedByteArray()
                for lod:Dictionary in lods:
                    if lod.edge_length>target:break
                    lower=lod.index_data
                # Godot stores the index buffer in 16 bits for these small surfaces.
                if not lower.is_empty():
                    for j in range(0,lower.size(),2):indices.append(first+lower.decode_u16(j))
                else:
                    var original:PackedInt32Array=mesh.surface_get_arrays(k)[Mesh.ARRAY_INDEX]
                    for j in original:indices.append(first+j)
                batch.levels[target]=indices
    var result:=ArrayMesh.new()
    for material:Material in groups:
        var finish:=groups[material]
        var arrays:=finish.tools.commit_to_arrays()
        if arrays[Mesh.ARRAY_VERTEX].size()!=finish.count:return null
        arrays[Mesh.ARRAY_BONES]=finish.bones
        arrays[Mesh.ARRAY_WEIGHTS]=finish.weights
        var keep:={}
        var faces:int=arrays[Mesh.ARRAY_INDEX].size()
        for target:float in finish.levels:
            if finish.levels[target].size()<faces:
                faces=finish.levels[target].size()
                keep[target]=finish.levels[target]
        var index:=result.get_surface_count()
        result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],keep)
        result.surface_set_material(index,material)
    return result
