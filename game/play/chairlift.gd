## Stranded patrol chairs over the piste. The ski tips, safety bar,
## lunch tray and rider hang from one swinging hanger.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Actor:=preload("res://play/actor.gd")
const Press:=preload("res://play/sandwich.gd")
const Lunch:=preload("res://play/lunch.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const STEEL:=Color("374766")
const PINE:=Color("145c65")
const RIM:=Color("f7bf30")
const LAMPS:=Color(.952,.722,.233,.126)
const PAINT:=[Tin.RED,Tin.BLUE,Tin.SEA,Tin.CHERRY]
const SHIFT:=3.147
const MEAL:=Vector3(.39,.69,.883)
var mark:Dictionary
var swing:Node3D
var tray:Node3D
var rider:Actor
var bulbs:Node3D
var parcel:MeshInstance3D
var start:=O
var duration:=.78
var arrived:=false
var rise:=.0
var middle:=.0
var last:=-INF
var paint:Color

func install(d,rig,stop:Dictionary,press:Press)->void:
    var index:int=stop.n
    name="Lunch"+str(index)
    mark=stop
    paint=PAINT[index]
    var f:Transform3D=d.route.frame(stop.s,.0)
    transform=Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z),f.origin)
    rise=maxf(3.873,rig.height+1.927)+float(Lunch.RISE[index])
    middle=rise+SHIFT
    var g:=Tin.new()
    var span:float=maxf(5.411,d.route.width(stop.s)+1.924)
    for sign0:float in [-1.,1.]:
        var foot:=X*sign0*span
        var cap:=foot+Y*middle
        g.rod(foot-2.419*Y,cap,.238,PINE,10,.131)
        g.rod(foot-1.247*Y,foot+Y*1.034,.357,Tin.RED)
        for k in 3:
            var p:=foot+Y*(.249+k*.267)
            g.rod(p,p+Y*.129,.366,Tin.WHITE)
        g.block(cap+Y*.153,Vector3(.845,.731,1.345),paint)
        g.block(cap+Y*.543,Vector3(.968,.092,1.427),Tin.WHITE)
        for j in 2:
            var end:=cap+Z*(.726 if j else -.721)
            g.rod(end-Z*.08,end+Z*.08,.301,STEEL,12)
            g.rod(end-Z*.101,end+Z*.101,.182,RIM,10)
        g.rod(cap-Y*1.551,cap+Vector3(-sign0*.471,.0,.0),.091,STEEL,6)
        g.rod(cap,cap+X*2.912*sign0-Y*.14,.041,STEEL)
    g.rod(-X*span+Y*middle,X*span+Y*middle,.064,STEEL)
    g.rod(-X*span+Y*(middle+.46),X*span+Y*(middle+.46),.034,Tin.WOOD)
    g.fit(self,"Ski patrol line")
    swing=Node3D.new()
    add_child(swing)
    swing.name="Hanger"
    tray=Node3D.new()
    swing.add_child(tray)
    tray.position=-Y*SHIFT
    var cabin:=Tin.new()
    _seat(cabin)
    cabin.fit(tray,"Patrol")
    var light:=Tin.new()
    for i in 6:light.bulb(Vector3(-.772+.311*i,.014,1.101),.087,LAMPS)
    bulbs=light.fit(tray,"Catch lights")
    rider=Actor.make(Actor.resident([1100,1099,1069,1100][index]),2819+index)
    tray.add_child(rider)
    rider.play("drive")
    rider.position=Vector3(-.146,-.481,-.136)
    rider.scale=Vector3.ONE*1.163
    rider.mood="Smile"
    parcel=MeshInstance3D.new()
    parcel.mesh=press.loaf
    parcel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(parcel)
    parcel.hide()
    hide()

func _seat(g:Tin)->void:
    # Chair back and frame, with the front open for the catch.
    g.block(-Z*.062,Vector3(2.021,.194,1.034),paint)
    g.block(Y*.486-Z*.516,Vector3(2.071,1.062,.17),paint)
    g.block(Y*.048,Vector3(1.922,.187,.937),Tin.CREAM)
    for sign0:float in [-1.,1.]:
        var post:=X*.962*sign0
        g.rod(post-Z*.257,post+Y*1.741-Z*.181,.053,STEEL,6)
        g.rod(post+Y*1.741-Z*.181,Y*2.096,.063,STEEL,6)
        g.rod(post+Y*.557-Z*.181,post+Y*.466+Z*.914,.061,RIM)
        g.rod(post+Y*.466+Z*.911,post*.641-Y*.126+Z*.849,.051,STEEL)
        var tail:=X*(.291*sign0-.146)-Y*.618
        g.block(tail,Vector3(.179,.092,2.613),RIM)
        g.block(tail+Z*1.162,Vector3(.194,.096,.213),paint)
        g.rod(tail+Z*1.29,tail+Y*.197+Z*1.54,.081,RIM,6,.045)
    g.block(Y*.422+Z*.874,Vector3(1.96,.124,.596),paint)
    g.block(Y*.004+Z*.93,Vector3(1.903,.292,.16),paint)
    g.rod(Y*2.058,Y*SHIFT,.083,STEEL)
    g.block(Y*SHIFT,Vector3(.641,.267,.375),RIM)
    g.block(Y*1.943,Vector3(2.357,.163,1.363),paint)
    g.block(Y*2.055,Vector3(2.444,.067,1.471),Tin.WHITE)
    for i in 7:
        g.block(Vector3(-.942+.316*i,1.831,.676),Vector3(.316,.231,.071),Tin.CREAM if i%2 else paint)

func launch(p:Vector3)->void:
    arrived=false
    start=to_local(p)
    duration=mark.flight

func reset()->void:
    last=-INF
    arrived=false
    rider.settle()
    parcel.hide()

func tick(d,fx,mixer,t:float,dt:float)->void:
    var gap:float=mark.s-d.s
    visible=gap<103. and gap> -23.
    if not visible:return
    var k:int=mark.n
    var flight:float=d.time-mark.throw_at
    var served:bool=mark.success and flight>=duration
    var clock:=t*(.789+.112*k)+.714*k
    var sway:float=sin(clock)*.176+.101*cos(2.14*clock)
    var shift:=.0
    if served:
        var age:=flight-duration
        sway+=.143*sin(11.81*age)*exp(-age*3.15)
        shift=smoothstep(.0,2.211,age)
    swing.position=Vector3(mark.side*(1.162+shift*2.467),middle,.0)
    swing.rotation=Vector3(sin(clock*2.128)*.113,.0,sway)
    tray.rotation.y=-.121*mark.side
    bulbs.visible=served or not mark.hit and d.twist.errand.index==k and d.twist.errand.cue()
    if absf(gap)>57. and gap>.0:return
    var f:=clampf(flight/duration,.0,1.)
    var ready:=smoothstep(45.,21.,gap)
    rider.turn=Vector2(-mark.side*.234,-.21+f*.172)
    rider.mood="Grin" if served else ("Gasp" if mark.hit and not mark.success else "Smile")
    for s:float in [-1.,1.]:
        var grip:=Vector3(s*.276,1.018,.538)
        if s>.0:grip.y+=.581*ready*(1.-f)*(.5+.5*cos(t*9.177))
        if served:grip=Vector3(.187+.211*s,1.021,.661)
        rider.reach("_L" if s<.0 else "_R",grip)
    rider.advance(minf(.117,dt) if last>=.0 else .0)
    last=t
    parcel.visible=is_finite(flight) and (mark.success or flight<duration+.187)
    if not parcel.visible:return
    var destination:=swing.transform*tray.transform*MEAL
    if not mark.success and not (d.twist.errand.lunch.flying and d.twist.errand.lunch.fair):
        var near:bool=mark.thrown<.0
        destination=Vector3(mark.side*2.197,.347 if near else 2.486,clampf(-mark.thrown,-13.,start.z*.764))
    var lift:float=4.*f*(1.-f)*(.833+.043*start.z)
    var aim:=start.lerp(destination,f)+Y*lift
    var shrink:=1. if mark.success else (1.-smoothstep(.0,.187,flight-duration))
    var turn:=Basis(Y,PI*.5*f)*Basis(X,-f*TAU)
    parcel.transform=Transform3D(turn.scaled_local(Vector3.ONE*maxf(.006,shrink)),aim)
    if served and not arrived:
        arrived=true
        fx.celebrate(to_global(destination),.429,15)
        if mixer:mixer.play(&"ding",-6.,1.06+.076*k)
