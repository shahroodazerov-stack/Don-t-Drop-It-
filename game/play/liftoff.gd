## Attached to the five mouths of the animated LaunchStack. Positions are
## local to the GLB, so lighting, camera and exhaust follow the same rocket.
extends Node3D
const Effects:=preload("res://play/effects.gd")
const BELLS:=[Vector4(0.,0.,0.,.745),Vector4(-2.021,.011,0.,.701),Vector4(2.021,.011,0.,.701),
    Vector4(0.,.034,.921,.445),Vector4(0.,.034,-.921,.445)]
const Pad:=preload("res://play/launch_pad.gd")
const FIRE:=preload("res://play/exhaust.gdshader")
var cloud:Effects
var heat:=OmniLight3D.new()
var flames:Array[MeshInstance3D]=[]
var pulses:=0
var plume:=MeshInstance3D.new()
var glow:=ShaderMaterial.new()
var stack:Node3D
var pad:Vector3
var stream:=RandomNumberGenerator.new()
var fuel:=ShaderMaterial.new()
var light_shake:=.0

func install(model:Node3D,particles:Effects) -> void:
    name="Ignition"
    cloud=particles
    stack=model.find_child("LaunchStack",true,false)
    stack.add_child(self)
    pad=stack.global_position
    stream.seed=917
    fuel.shader=FIRE
    for bell:Vector4 in BELLS:
        var flame:=MeshInstance3D.new()
        var shell:=CylinderMesh.new()
        shell.top_radius=bell.w
        shell.bottom_radius=.014
        shell.radial_segments=18
        shell.rings=15
        shell.height=1.
        flame.mesh=shell
        flame.material_override=fuel
        flame.position=Vector3(bell.x,bell.y,bell.z)
        flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        flame.custom_aabb=AABB(Vector3(-2.,-1.,-2.),Vector3(4.,2.,4.))
        add_child(flame)
        flames.append(flame)
    glow.shader=preload("res://play/plume.gdshader")
    glow.render_priority=2
    var vapour:=QuadMesh.new()
    vapour.size=Vector2(15.,13.)
    vapour.material=glow
    plume.mesh=vapour
    plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    plume.custom_aabb=AABB(Vector3.ONE*-8.,Vector3.ONE*16.)
    add_child(plume)
    heat.light_color=Color("ffae58")
    heat.omni_range=17.
    heat.position.y=-.451
    heat.light_energy=.0
    heat.light_specular=.46
    heat.omni_attenuation=1.1
    add_child(heat)
    hide()

func _burn(u:float) -> float:
    return smoothstep(-.07,.23,u)*(1.-smoothstep(7.82,8.9,u))

func step(t:float,_dt:float) -> void:
    var u:=t-Pad.IGNITION
    if u<-.14 or u>=8.9:
        if u<-.14 and pulses:
            pulses=0
            stream.seed=917
        if visible:
            hide()
            light_shake=.0
            heat.light_energy=.0
            glow.set_shader_parameter("power",.0)
        return
    # Steam vents briefly before ignition, then engine wash spreads on the
    # deck and becomes a trail as the vehicle clears the gantry.
    var fire:=_burn(u)
    visible=fire>.0
    var length:=clampf(.36+Pad.altitude(t),1.17,10.2)
    fuel.set_shader_parameter("seconds",t)
    var shimmer:=1.+.082*sin(t*49.)+.048*sin(t*111.)
    heat.light_energy=fire*shimmer*12.4
    plume.position.y=-length*.36
    plume.scale.y=.77+length*.081
    glow.set_shader_parameter("power",fire*shimmer*.92)
    for i in flames.size():
        var scale_y:=maxf(.007,fire*length*(.914+.094*sin(float(i)+87.*u))*BELLS[i].w/.75)
        var jet:=flames[i]
        jet.scale.y=scale_y
        jet.position.y=BELLS[i].y-scale_y*.5+.083
    light_shake=fire*.056*(1.-smoothstep(.2,3.6,u))
    # Sample the vehicle at the actual emission time. A dropped frame
    # should leave an even trail, never several clumps in a single spot.
    var count:=floori((u+.14)/.043+.00001)
    pulses=clampi(pulses,maxi(0,count-5),count)
    while pulses<count:
        pulses+=1
        _vent(float(pulses)*.043-.14)

func _vent(u:float) -> void:
    if u<2.96:
        var a:=Vector3.RIGHT.rotated(Vector3.UP,stream.randf()*TAU)
        var v:=a*stream.randf_range(3.4,8.3)+Vector3.UP*stream.randf_range(.19,1.7)
        var p:=pad+a*1.3+Vector3.UP*.44
        cloud._bit(p,v,stream.randf_range(3.5,8.),Color("fff4d8",.94),0,2.6,-.01)
        cloud._bit(p,v*.67,stream.randf_range(2.,7.1),Color("f7b571",.89),0,1.5,.3)
    if _burn(u)<.27:return
    var clearance:=Pad.altitude(Pad.IGNITION+u)
    var length:=clampf(.36+clearance,1.17,10.2)
    var height:=maxf(1.1,clearance-.8-length*.61)
    for n in 2:
        var pos:=pad+Vector3(stream.randf_range(-1.8,1.8),height,stream.randf_range(-1.,1.))
        var side:=Vector3(stream.randf_range(-2.,2.),.0,stream.randf_range(-2.,2.))
        var vel:=side+Vector3.DOWN*minf(6.,clearance)
        cloud._bit(pos,vel,stream.randf_range(3.8,7.6),Color("f5d7a9",.94),0,stream.randf_range(.83,2.2),-.15)
        cloud._bit(pos,vel*1.69,.59,Color("ffcf5d"),1,.53,.83)
