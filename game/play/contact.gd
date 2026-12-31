## Small, road-aligned ambient occlusion patches at tyre contact and under
## the chassis. One soft Lambertian shadow from the sun covers the whole rig.
extends Node3D
const Rig := preload("res://play/rig.gd")
const Course := preload("res://play/course.gd")
const Shade := preload("res://play/contact.gdshader")
var rig: Rig
var route: Course
var ink := ShaderMaterial.new()
var soft := ShaderMaterial.new()
var patches: Array[Dictionary] = []
var deck := .0
var sun_shadows:=true

## A single soft, shadowless patch for a free-standing actor or prop.
static func footprint(span:Vector2,strength:float) -> MeshInstance3D:
    var spot:=MeshInstance3D.new()
    var plane:=PlaneMesh.new()
    plane.size=span
    var mat:=ShaderMaterial.new()
    mat.shader=Shade
    mat.set_shader_parameter("strength",strength)
    spot.mesh=plane
    spot.material_override=mat
    spot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return spot

func add_shadow(target: Node3D, offset:Vector3, width:float, length:float, tyre:=false) -> MeshInstance3D:
    var patch := MeshInstance3D.new()
    var quad := PlaneMesh.new()
    quad.size=Vector2(width,length)
    patch.mesh=quad
    patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    patch.material_override=ink if tyre else soft
    add_child(patch)
    patches.append({"node":target,"offset":offset,"patch":patch,"tire":tyre})
    return patch

func install(car:Rig,road:Course=null) -> void:
    name="Footprints"
    rig=car
    route=road
    ink.shader=Shade
    soft.shader=Shade
    for wheel in rig.wheel_groups:
        var r := float(wheel.radius)
        wheel.contact=add_shadow(wheel.node,Vector3.ZERO,clampf(2.08*r,.4,1.54),clampf(3.1*r,.57,2.5),true)
    var middle := (rig.axle_back+rig.axle_front)*.5
    var body := rig.wheel_base+1.19
    if rig.vehicle_id==24: body=rig.front-rig.rear
    add_shadow(rig,Vector3(0,0,middle),rig.width*1.51,body*1.54)
    if rig.trailer:
        var center := (rig.rear+rig.hitch.z)*.5
        add_shadow(rig,Vector3(0,0,center),rig.width*1.31,absf(rig.rear-rig.hitch.z)*1.18)

func place(s:=0.,above:=.0,lit:=true) -> void:
    var air := smoothstep(.03,1.,above)
    var tyres:=(.69 if lit else .56) if sun_shadows else .84
    ink.set_shader_parameter("strength",tyres*(1.-air))
    var shade:=(.38 if lit else .26) if sun_shadows else (.57 if lit else .43)
    soft.set_shader_parameter("strength",shade*(1.-air*.69))
    var travel := rig.global_basis.z
    travel.y=0.
    var axes := Basis.looking_at(-travel.normalized(),Vector3.UP)
    var along := route.tangent(s).slide(Vector3.UP) if route else Vector3.ZERO
    if route:along/=maxf(.1,along.length_squared())
    var base := route.at(s) if route else Vector3.ZERO
    for pair in patches:
        var target: Node3D=pair.node
        var patch: Node3D=pair.patch
        var origin: Vector3=target.global_transform*Vector3(pair.offset)
        if route:
            var near_s := s+(origin-base).dot(along)
            var track := route.frame(near_s,0.)
            var left:=track.basis.x.slide(Vector3.UP)
            var x:=(track.origin-origin).dot(left)/maxf(.1,left.length_squared())
            origin.y=route.height(near_s,x)
            var up := track.basis.y
            var side := up.cross(travel).normalized()
            axes=Basis(side,up,side.cross(up))
        else:
            origin.y=deck
        patch.global_transform=Transform3D(axes,origin+axes.y*(.017 if pair.tire else .012))
