## The tabletop show that comes with a letter. One stage exists while the
## drawer is open. Its own world keeps the garage lights out of the glass.
extends SubViewport
const Fair:=preload("res://play/fair.gd")
const Tin:=preload("res://play/tin.gd")
const Swallow:=preload("res://play/swallow.gd")
const DYES:=[Color("ae3639"),Color("22776b"),Color("177da0"),Color("4858a5"),Color("cc5732"),Color("982e56"),Color("503c7d")]
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
var stage:=Node3D.new()
var camera:=Camera3D.new()
var turntable:Node3D
var act
var handle:Node3D
var guest:Swallow
var scene_time:=.0
var age:=.0
var push:=.0
var hand:=.0
var spin:=.0
var motion:=1.
var district:=-1
var opened:=false
var winding:=.0
var angle:=.0

func install(detail:int,comfort:float)->void:
    name="ToyTheatre"
    own_world_3d=true
    transparent_bg=true
    render_target_update_mode=SubViewport.UPDATE_ALWAYS
    var dim:int=[424,598,822][detail]
    size=Vector2i(dim,dim)
    msaa_3d=Viewport.MSAA_2X if detail>0 else Viewport.MSAA_DISABLED
    motion=comfort
    add_child(stage)
    stage.add_child(camera)
    var env:=Environment.new()
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("d5e1ff")
    env.ambient_light_energy=.389
    env.tonemap_exposure=.91
    camera.environment=env
    camera.fov=32.
    camera.position=Vector3(.0,7.916,34.74)
    camera.look_at(Vector3(.0,6.03,.0))
    for i in 3:
        var d:=DirectionalLight3D.new()
        stage.add_child(d)
        d.light_color=Color(["fff6e9","ffca86","cbe7ff"][i])
        d.light_energy=[.566,.397,.148][i]
        if i==0 and detail>0:
            d.shadow_enabled=true
            d.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
            d.directional_shadow_max_distance=45.
        var spot:Vector3=[Vector3(-2.,3.,4.),Vector3(-1.,1.,-2.),Vector3(1.2,1.,1.)][i]
        d.look_at(-spot)

func _foot()->void:
    var t:=Tin.new()
    var dye:Color=DYES[district]
    t.rod(-Y*1.36,-Y*1.16,6.84,Tin.INK,48)
    t.rod(-Y*1.16,-Y*1.05,6.87,Tin.BRASS,48,6.61)
    t.rod(-Y*1.05,-Y*.26,6.61,dye,48)
    t.rod(-Y*.26,-Y*.085,6.65,Tin.HONEY,48,6.98)
    t.rod(-Y*.085,O,6.99,Color("d9954d"),48)
    for i in 32:
        var b:=Basis(Y,TAU*i/32.)
        t.pose=Transform3D(b,b.z*6.593-Y*.646)
        if i%4==0:t.star(O,.307,Tin.HONEY,5,.094)
        else:t.oval(O,Vector3(.087,.093,.099),Tin.LIGHT,6,4)
    t.pose=Transform3D.IDENTITY
    t.fit(turntable,"Enamel")
    t=Tin.new()
    t.rod(-Y*.22,.16*Y,.087,Tin.HONEY)
    t.rod(O,Z*.82,.317,Tin.INK,10)
    t.rod(.048*Z,Z*.925,.21,Tin.HONEY,12)
    for s:float in [-1.,1.]:
        t.ring(Vector3(.479*s,.0,.83),.56,.238,.26,Tin.HONEY,18)
    handle=t.fit(turntable,"Key",Vector3(.0,-.67,6.65))

func show_letter(id:int,owned:bool)->void:
    if turntable:turntable.free()
    district=id
    opened=owned
    turntable=Node3D.new()
    stage.add_child(turntable)
    _foot()
    if owned:
        act=Fair.ACTS[id].new()
        turntable.add_child(act)
        act.assemble(id*8)
    else:
        guest=Swallow.new()
        turntable.add_child(guest)
        guest.assemble()
        guest.scale=Vector3.ONE*2.12
    scene_time=.0
    spin=.0
    age=.0
    angle=.0
    winding=.0
    hand=.0
    push=.79
    tick(.0)

func wind()->void:
    push=minf(1.,push+.87)
    winding+=TAU
    hand=-.15

func drag(dx:float)->void:
    spin+=dx*.0068
    hand=.0

func tick(dt:float)->void:
    if not turntable:return
    age+=dt
    hand+=dt
    if hand>.53:spin=lerp_angle(spin,.0,1.-exp(-dt*5.))
    push=move_toward(push,.0,dt*.378)
    angle=lerpf(angle,winding,1.-exp(-dt*5.9))
    scene_time+=dt*(.24+motion*.58+push*1.41)
    var bow:=1.-smoothstep(.0,.58,age)
    turntable.rotation.y=spin+(.174*sin(scene_time*.79+.6)-bow*.77)*motion
    turntable.position.y=-bow*2.3*motion
    handle.rotation.z=angle+.188*sin(scene_time*.73)
    if opened:
        var jump:=smoothstep(.03,.48,push)
        act.play(scene_time,.52+.48*sin(scene_time*1.18),jump)
    else:
        var lift:=smoothstep(.22,.87,push)
        guest.position=Vector3(.0,5.73+2.*lift+.28*sin(scene_time*4.),.14)
        guest.rotation=Vector3(.17,.38,-.113+.084*sin(scene_time*1.7))
        guest.pose(7.*scene_time,.46+.42*lift,.1,.0,Vector2(-.28+.15*sin(scene_time*2.1),.064))
