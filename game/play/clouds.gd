## Solid clouds over a district. authoring/clouds.py models the four shapes.
extends Node3D
const SHAPES:=preload("res://scenery/clouds.glb")
const WOOL:=preload("res://play/clouds.gdshader")
const NEAR:=[13,18,24]
const BANKS:=11
var wool:=ShaderMaterial.new()

func install(seed_value:int,detail:int,storm:bool) -> void:
    name="Clouds"
    wool.shader=WOOL
    wool.set_shader_parameter("gloom",.8 if storm else 0.)
    var rng:=RandomNumberGenerator.new()
    rng.seed=seed_value
    var sheet:=SHAPES.instantiate()
    var spots:={}
    var near:int=NEAR[detail]
    for n in near:
        # One to a square of a rough grid, so the sky is never empty on one side.
        var side:=ceili(sqrt(float(near)))
        var at:=Color((n%side+rng.randf())/side,rng.randf(),(floorf(float(n)/side)+rng.randf())/side,rng.randf())
        spots.get_or_add(["Heap","Tower","Loaf","Heap","Loaf"][n%5],[]).append(at)
    for n in BANKS:
        spots.get_or_add(["Bank","Range"][n%2],[]).append(Color((n+rng.randf_range(-.3,.3))/BANKS,-1.,rng.randf(),rng.randf()))
    for kind:String in spots:
        var crowd:=MultiMesh.new()
        crowd.transform_format=MultiMesh.TRANSFORM_3D
        crowd.use_custom_data=true
        crowd.mesh=(sheet.find_child(kind,true,false) as MeshInstance3D).mesh
        crowd.instance_count=spots[kind].size()
        for n in crowd.instance_count:
            crowd.set_instance_transform(n,Transform3D.IDENTITY)
            crowd.set_instance_custom_data(n,spots[kind][n])
        var batch:=MultiMeshInstance3D.new()
        batch.multimesh=crowd
        batch.material_override=wool
        batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        batch.custom_aabb=AABB(Vector3.ONE*-1500.,Vector3.ONE*3000.)
        add_child(batch)
    sheet.free()
