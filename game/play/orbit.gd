## Opening night. The replacement tubes sputter to life, the double
## doors swing open and the queue turns the corner into the stalls.
extends Node3D
const Actor:=preload("res://play/actor.gd")
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const Y:=Vector3.UP
const Z:=Vector3.BACK
const X:=Vector3.RIGHT
const MAGENTA:=Color("b93254")
const CORAL:=Color("fe6345")
const LEMON:=Color("ffcd4a")
const BLUSH:=Color(1.,.377,.156,.212)
const LIGHT:=Color(1.,.866,.532,.24)
const FRONT:=7.347
const TURN:=1.177
const LENGTH:=TURN*PI*.5
const STEP:=1.054
var queue:Array[Actor]=[]
var spots:Array[Node3D]=[]
var neon:=StandardMaterial3D.new()
var dash:=StandardMaterial3D.new()
var porch:=OmniLight3D.new()
var kick:=OmniLight3D.new()
var torch:=OmniLight3D.new()
var live:=false
var beams:Array[Node3D]=[]
var shaft:=ShaderMaterial.new()

func open(stop)->void:
    name="FirstNight"
    stop.model.add_child(self)
    # The carpet and brass studs lead to the aisle. Leave the other
    # side of the portico clear for the handover at the ticket booth.
    var d:=Tin.new()
    d.block(Vector3(.0,.012,6.845),Vector3(2.937,.034,2.281),MAGENTA)
    for s:float in [-1.,1.]:
        d.block(Vector3(1.294*s,.033,6.845),Vector3(.093,.017,2.281),Tin.HONEY)
    for i in 4:
        var foot:=Vector3(.919-2.21*i,.0,8.149)
        d.rod(foot,foot+Y*.084,.208,Tin.BRASS,12,.142)
        d.rod(foot,foot+Y*.779,.046,Tin.HONEY)
        d.bulb(foot+Y*.795,.107,LEMON)
        if i==3:break
        var last:=foot+Y*.734
        for n in 8:
            var f:=float(n+1)/8.
            var next:=foot-X*(f*2.21)+Y*(.734-.192*sin(f*PI))
            d.rod(last,next,.044,MAGENTA)
            last=next
    shaft.shader=preload("res://play/searchlight.gdshader")
    for side:float in [-1.,1.]:
        _searchlight(d,side)
        _walk(d,side)
    d.fit(self,"Ropes")
    for i in 4:
        var p:=Tin.new()
        for side:float in [-1.,1.]:
            for k in 17:
                if (k*int(side)+16)%4!=i:continue
                p.bulb(Vector3((k-8)*.428,5.141+side*.874,6.939),.093,LIGHT)
        for k in 22:
            if k%4==i:p.bulb(Vector3((k-10.5)*.45,3.617,7.394),.092,BLUSH)
        spots.append(p.fit(self,"Chaser"))
    for id in [1078,1089,1101,1096,1109,1083]:
        var actor:Actor=Actor.make(str(id),id)
        add_child(actor)
        actor.on_foot()
        queue.append(actor)
        actor.mood="Smile"
        actor.play("sway",.0,.965)
    _glow(kick,Vector3(3.541,1.63,6.013),3.657,CORAL)
    _glow(porch,Vector3(-.649,2.987,6.712),8.361,Color("ffc783"))
    _glow(torch,Vector3(-.527,7.857,8.742),13.526,Color("ffcf8a"))
    for p in [neon,dash]:
        p.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    lights(stop,.0,1.)

func _glow(lamp:OmniLight3D,at:Vector3,reach:float,color:Color)->void:
    lamp.position=at
    lamp.omni_range=reach
    lamp.light_specular=.075
    lamp.light_color=color
    add_child(lamp)

func _tube(model:Node3D,key:String,paint:Material)->void:
    var part:=model.find_child(key,true,false)
    if part is MeshInstance3D:part.material_override=paint
    elif part:
        for node in part.find_children("*","MeshInstance3D",true,false):
            node.material_override=paint

func _guest(actor:Actor,u:float,time:float)->void:
    # The corner is a quarter circle of constant radius.
    actor.visible=u<7.182
    if not actor.visible:return
    var a:=clampf(u/TURN,.0,PI*.5)
    var x:=-TURN*(1.-sin(a))+minf(.0,u)
    var z:=FRONT-TURN*(1.-cos(a))-maxf(.0,u-LENGTH)
    actor.position=Vector3(x,.032+(1.-smoothstep(5.643,5.929,z))*.181,z)
    actor.rotation.y=PI*.5+a
    var walking:=time>.0
    actor.play("walk" if walking else "sway",.104,1.579 if walking else .897)
    actor.turn.x=-.078 if walking else -.863

func advance(dt:float)->void:
    for actor in queue:
        if actor.visible:actor.advance(dt)

func lights(stop,time:float,sway:float)->void:
    if time>.0 and not live:
        live=true
        _tube(stop.item,"Neon",neon)
        _tube(stop.item,"Dash",dash)
    var u:=smoothstep(.023,.296,time)
    var lit:=u*(.93+.07*sin(time*3.))
    neon.albedo_color=Color("822738").lerp(CORAL,lit)
    dash.albedo_color=Color("855034").lerp(Color("ffef96"),smoothstep(.175,.433,time))
    kick.light_energy=1.411*lit
    porch.light_energy=.545+1.303*lit
    torch.light_energy=1.621*smoothstep(.848,2.237,time)
    for i in 4:
        spots[i].visible=time>.13 and (sway<.08 or (int(time*6.14)+i)%4<=1)
    shaft.set_shader_parameter("burn",smoothstep(.609,1.46,time))
    for k in 2:
        var side:=1. if k else -1.
        beams[k].rotation=Vector3(-.254,0.,side*(.097+.406*sway*sin(1.197*time+.36*k)))
    var doors:=smoothstep(.253,1.119,time)*(1.-smoothstep(7.441,8.588,time))
    Motion.pose(stop.model,stop._row,"Lobby_A",-92.*doors)
    Motion.pose(stop.model,stop._row,"Lobby_B",92.*doors)
    Motion.pose(stop.model,stop._row,"Orbit",time*(11.4+14.*sway))
    for i in queue.size():
        var start:=.81+.146*i
        var dt:=time-start
        _guest(queue[i],.676-i*STEP+maxf(.0,dt)*1.446,dt)

func _searchlight(d:Tin,side:float)->void:
    var p:=Vector3(7.84*side,0.,4.417)
    d.rod(p-Y*1.272,p+Y*.315,.819,Tin.INK,12)
    d.rod(p+Y*.26,p+Y*.43,.739,Tin.HONEY,12)
    d.rod(p+Y*.43,p+Y*.986,.263,Tin.DEEP)
    for x:float in [-.73,.73]:
        var joint:=p+Y*1.569+X*x
        d.rod(p+Y*.694,joint,.125,MAGENTA)
        d.rod(joint,joint-X*x*.44,.146,Tin.BRASS)
    var lamp:=Tin.new()
    lamp.rod(-Y*.68,Y*.571,.488,Tin.INK,12,.609)
    for n in 4:
        var at:=Y*(.283*n-.474)
        lamp.rod(at,at+Y*.054,.552+.03*n,MAGENTA,12)
    lamp.rod(Y*.464,Y*.677,.696,Tin.HONEY,12)
    lamp.rod(Y*.674,Y*.698,.596,LIGHT,12)
    var fixture:=lamp.fit(self,"CarbonArc",p+Y*1.567)
    var cloud:=Tin.new()
    cloud.rod(Y*.692,Y*28.,.577,Color.WHITE,16,3.036)
    var light:=cloud.fit(fixture,"Shaft")
    light.material_override=shaft
    light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    beams.append(fixture)

## Potted laurels along the two wings. The ticket queues at street
## level have to stay clear of the two swinging lamp heads.
func _walk(d:Tin,s:float)->void:
    var center:=Vector3(9.317*s,.0,.0)
    d.block(center-Y*.489,Vector3(5.913,1.023,11.535),Color("735569"))
    d.block(center+Y*.036,Vector3(5.84,.095,11.466),Color("bc9683"))
    for j in 5:
        d.block(center+Z*((j-2)*2.216)+Y*.094,Vector3(5.84,.02,.057),Color("846256"))
    for i in 3:
        var foot:=center+Vector3(s*(1.194 if i==2 else .0),.088,-4.13+i*4.047)
        var paint:=Color("226456")
        var gold:=Color("d19047")
        d.rod(foot,foot+Y*1.218,.746,MAGENTA,9,.958)
        d.rod(foot+Y*.927,foot+Y*1.083,.98,gold,9)
        d.rod(foot+Y*.167,foot+Y*.263,.829,Tin.INK,9)
        var height:=5.193+(i%2)*1.142+s*.417
        d.rod(foot+Y*.94,foot+Y*(height+.322),.214,Tin.WOOD,8,.128)
        var crown:=foot+Y*height
        d.oval(crown,Vector3(1.626,2.146,1.648),paint,10,6)
        for n in 6:
            var branch:=(X*cos(n*2.22)+Z*sin(n*2.22))*(.966-.098*n)
            var p:=crown+branch+Y*(.498*n-1.058)
            d.oval(p,Vector3(1.038,1.398,1.099),paint.lightened(.028*n+.038),8,5)
        for k in 14:
            var angle:=k*.707+.52*i
            var v:=Vector3(cos(angle),0.,sin(angle))
            var point:=crown+v*(1.825-.039*k)+Y*(k*.199-1.115)
            d.bulb(point,.086,BLUSH if k%2==0 else LIGHT)
