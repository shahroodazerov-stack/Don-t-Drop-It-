## The travelling shade on frozen deliveries. Reuse a hand-modelled tuft
## from the horizon and colour the folds from its baked sky exposure.
extends Node3D
const Clouds:=preload("res://play/clouds.gd")
const Course:=preload("res://play/course.gd")
const Rules:=preload("res://play/twist.gd")
const Hem:=preload("res://play/parasol.gdshader")
var size:=Rules.SHADE*2.3
var wool:=MeshInstance3D.new()
var patch:=MeshInstance3D.new()
var ink:=ShaderMaterial.new()

func _init(radius:=Rules.SHADE) -> void:
    size=radius*2.3
    var sheet:=Clouds.SHAPES.instantiate()
    var tuft:MeshInstance3D=sheet.find_child("Heap",true,false)
    var data:=tuft.mesh.surface_get_arrays(0)
    var colors:PackedColorArray=data[Mesh.ARRAY_COLOR]
    var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
    var sun:=Vector3(.45,.83,-.35).normalized()
    for i in colors.size():
        var light:=smoothstep(-.95,.45,normals[i].dot(sun))
        var exposed:=colors[i].r
        colors[i]=Color("7c90bc").lerp(Color("fffdf4"),.15*exposed+.85*light*exposed)
    data[Mesh.ARRAY_COLOR]=colors
    var shape:=ArrayMesh.new()
    shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    sheet.free()
    var fleece:=StandardMaterial3D.new()
    fleece.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    fleece.vertex_color_use_as_albedo=true
    fleece.vertex_color_is_srgb=true
    wool.mesh=shape
    wool.material_override=fleece
    wool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(wool)
    var cloth:=PlaneMesh.new()
    cloth.size=size
    cloth.subdivide_depth=15
    ink.shader=Hem
    patch.mesh=cloth
    patch.extra_cull_margin=2.
    patch.material_override=ink
    patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(patch)

func follow(route:Course,center:Vector2,clock:float,radius:=Rules.SHADE) -> void:
    # Recovery can switch the driver to Training without rebuilding the road.
    if size!=radius*2.3:
        size=radius*2.3
        (patch.mesh as PlaneMesh).size=size
    transform=route.frame(center.x,center.y)
    var half:=size.y*.5
    var local:=transform.affine_inverse()
    ink.set_shader_parameter("before",local*route.at(center.x-half,center.y)+Vector3.BACK*half)
    ink.set_shader_parameter("after",local*route.at(center.x+half,center.y)-Vector3.BACK*half)
    patch.position.y=.052
    wool.visible=route.road(center.x).id not in Course.TUNNELS
    wool.position.y=5.12+.105*sin(clock*1.3)
    wool.basis=Basis(Vector3.UP,.15*sin(clock*.73)).scaled(Vector3(4.2*size.x/(2.3*Rules.SHADE.x),4.,5.6*size.y/(2.3*Rules.SHADE.y)))
