## Half of a market stall unfolds from the kerb. At a collection stop a
## porter passes something into the truck, on a round it works in reverse.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Actor:=preload("res://play/actor.gd")
const Crowd:=preload("res://play/crowd.gd")
const O:=Vector3.ZERO
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const WICKER:=Color("bd6728")
const CANE:=Color("ecaa46")
const TIMBER:=Color("a56238")
const FELT:=Color("b73026")
const POST:=Color("414853")
const BRICK:=Color("c75f39")
const LABEL:=Color(1.,.94,.62,.25)
const TOSS:=.51
const BOARD:=.68
var hand:Actor
var goods:MeshInstance3D
var basket:MeshInstance3D
var paddle:MeshInstance3D
var handoff:=O
var stand:=O
var sending:=false
var rail:=false
var side:=1.
var stop:Dictionary
var dispatch:=O
var delivered:=false
var tossing:=false
var home:Transform3D
var heading:=Basis.IDENTITY
var flag_size:=1.
var shift:=0.
var rider:MeshInstance3D

func open(d,bay:Dictionary,earth)->void:
    stop=bay
    rail=d.job.cargo==336
    sending=d.job.twist=="round"
    side=bay.side
    name=("Basket" if sending else "Halt")+str(bay.n)
    var road=d.route
    var s:float=bay.door
    var x:float=side*(road.width(s)+2.04)
    position=road.at(s,x)
    position.y=maxf(position.y-.12,minf(position.y+.38,earth.elevation(position)))+.21
    # Both ends face slightly into the oncoming traffic.
    var way:Vector3=-road.tangent(s,2.)
    way.y=0.
    basis=Basis.looking_at(way.normalized(),Y,true)
    _booth(d.job.zone)
    var who:int=Crowd.LOCALS[d.job.zone][(int(d.job.cargo)+bay.n*3)%8]
    if d.job.key==2:who=[1087,1077,1088,1085][bay.n]
    if rail:who=[1092,1111,1074,1083][bay.n]
    hand=Actor.make(str(who),31+d.job.key+bay.n)
    add_child(hand)
    stand=Vector3(side*(.42 if sending else .12),.0,.37)
    heading=Basis(Y,-side*(.76 if sending else .48)).scaled(Vector3.ONE*1.13)
    hand.transform=Transform3D(heading,stand)
    hand.on_foot()
    hand.mood="Smile"
    var art:=Tin.new()
    _cargo(art,d.job.cargo)
    goods=art.fit(self,"Consignment")
    handoff=stand+heading*Vector3(.0,1.02,.43)
    if sending:
        basket=_basket()
        handoff=basket.position+Y*.51
    _blade()
    home=hand.transform
    shift=bay.n*.8
    close()

func _booth(zone:int)->void:
    var t:=Tin.new()
    var paint:=Tin.RED if sending else (Tin.BLUE if rail else Tin.PINE)
    var trim:=CANE if sending else Tin.HONEY
    # Two folding steps, a timber deck and fluted boards.
    for x0:float in [-1.2,1.2]:
        for z0:float in [-1.14,1.14]:
            t.block(Vector3(x0,-1.,z0),Vector3(.21,2.,.21),Tin.WOOD)
    t.block(-Y*.29,Vector3(2.96,.36,2.86),paint.darkened(.26))
    t.block(-Y*.165,Vector3(3.02,.073,2.92),trim)
    for n in 8:
        t.block(Vector3(0.,-.063,(n-3.5)*.372),Vector3(3.05,.126,.36),TIMBER.lightened(.086*(n%3)))
    for i in 2:
        var v:=Vector3(side*(1.32-i*2.64),.0,-1.19)
        t.rod(v-Y*.23,v+Y*2.91,.079,paint,9)
        t.bulb(v+Y*2.96,.12,trim)
        for h in [1.24,2.55]:t.rod(v+Y*h,v+Y*(h+.14),.094,Tin.WHITE,9)
        t.rod(v+2.48*Y,v+Y*2.68+Z*.78,.049,trim)
        if i==0:
            t.block(v+Y*.61+Z*1.18,Vector3(.095,.12,2.37),paint)
            t.rod(v+Z*2.35,v+Z*2.35+Y*.78,.076,paint)
            t.bulb(v+Z*2.35+Y*.82,.113,trim)
    # A scalloped canvas valance on a brass roller.
    for i in 9:
        var at:=Vector3((i-4)*.352,2.794,-.814)
        var tint:=paint if i%2==0 else Tin.CREAM
        t.block(at,Vector3(.357,.076,1.25),tint,Basis(X,.213))
        t.block(at+Vector3(0.,-.206,.604),Vector3(.356,.178,.055),tint)
        t.oval(at+Vector3(0.,-.272,.604),Vector3(.177,.121,.029),tint,10,5)
        if zone==3:t.oval(at+Y*.058,Vector3(.224,.111,.653),Tin.WHITE,8,5,Basis(X,.213))
    # A timetable & a pair of rivets. The red flag has enough room to flip.
    for i in 5:
        t.block(Vector3(.0,.128+i*.237,-1.25),Vector3(2.7,.227,.114),paint.lerp(Tin.INK,i*.05))
    t.block(Vector3(.0,1.208,-1.25),Vector3(2.89,.12,.151),trim)
    if not sending:
        t.block(Vector3(side*.694,1.924,-1.172),Vector3(.792,.962,.123),Tin.DEEP)
        t.block(Vector3(side*.694,1.924,-1.099),Vector3(.698,.864,.065),Tin.WHITE)
        for i in 4:
            t.block(Vector3(side*.695,2.2-.18*i,-1.052),Vector3(.47,.075,.029),Tin.RED if i==0 else paint)
    for i in 3:
        t.bulb(Vector3((i-1)*1.18,-.33,1.433),.052,trim)
    t.fit(self,"Platform")

func _basket()->MeshInstance3D:
    var t:=Tin.new()
    # Plaited willow strips below a checked rim. The angled opening faces
    # the truck, so the player can see an apple settle inside it.
    t.rod(-Y*.11,Y*.05,.48,WICKER,16,.56)
    for n in 16:
        var a:=Basis(Y,TAU*n/16.)
        var b:=Basis(Y,TAU*(n+1)/16.)
        var col:=CANE.lerp(WICKER,.13) if n%2 else WICKER
        var high:=Tin.WHITE if n%2==0 else FELT
        for j in 4:
            var base:=j*.146
            var r:=.514+base*.291
            var rise:=base+.161
            var lip:=r+.046
            var hue:=col.lightened(.13 if j%2 else .03)
            if j==3:hue=high
            var p0:=Y*base+a.z*r
            var p1:=Y*base+b.z*r
            var p2:=Y*rise+b.z*lip
            var p3:=Y*rise+a.z*lip
            t.panel(p0,p3,p2,p1,hue)
            t.panel(p1,p2,p3,p0,hue.darkened(.23))
        var r0:=Y*.61+a.z*.7
        t.rod(r0,Y*.61+b.z*.7,.055,Tin.HONEY,6)
        if not n%2:t.rod(a.z*.538,Y*.41+a.z*.655,.027,Tin.WOOD,5)
    t.rod(O,-Y*.39,.12,POST)
    t.rod(-Y*.38,-Y*.49,.403,Tin.WOOD,12)
    t.rod(Y*.006,Y*.037,.52,Tin.CHERRY,16)
    t.star(Vector3(.0,.189,.628),.18,Tin.WHITE,5,.048)
    return t.fit(self,"Willow",Vector3(-.699*side,.477,.465))

func _blade()->void:
    var t:=Tin.new()
    var tip:=Vector3(-.934*side,2.622,.071)
    t.rod(-Z*.115,Z*.115,.455,Tin.DEEP,20)
    t.ring(.12*Z,.466,.064,.047,Tin.HONEY,24)
    t.cut(PackedVector2Array([Vector2(-.27,.056),Vector2(-.097,.056),Vector2(-.097,.278),Vector2(.097,.278),
        Vector2(.097,.056),Vector2(.27,.056),Vector2(.0,-.255)]),Z*.158,1.,.05,LABEL)
    t.pose=Transform3D(Basis(Y,PI),O)
    t.rod(.114*Z,.121*Z,.409,Tin.PINE,16)
    t.heart(.143*Z,.288,LABEL,.045)
    paddle=t.fit(self,"Bell",tip)

func _cargo(t:Tin,id:int)->void:
    match id:
        267,212:
            if id==267:
                t.oval(O,Vector3(.31,.27,.3),FELT,12,8)
                for i in [-1.,1.]:
                    t.oval(Vector3(.107*i,.087,.0),Vector3(.211,.226,.235),Tin.RED)
                t.bulb(Vector3(-.155,.173,.206),.065,Tin.PINK)
            else:
                t.oval(O,Vector3(.372,.285,.285),Tin.PINE,12,8)
                for j in 8:
                    var u:=Basis(X,TAU*j/8.)
                    t.oval(u.y*.233,Vector3(.247,.06,.035),Color("91bf4c"),8,6,u)
            t.rod(Y*.16,Vector3(-.054,.427,.0),.047,Tin.WOOD,7,.026)
            t.oval(Vector3(.124,.383,.0),Vector3(.167,.081,.053),Color("87b140"),8,6,Basis(Z,.35))
        226,228:
            t.rod(-Y*.05,Y*.074,.405,WICKER,16,.468)
            t.rod(Y*.075,Y*.092,.407,CANE if id==226 else Tin.WHITE,16)
            for i in 6:
                var v:=Basis(Y,i*PI/3.).z
                t.rod(v*.248+Y*.094,v*.248+Y*.11,.077,Tin.RED,7)
                t.oval(v*.139+Y*.12,Vector3(.057,.017,.033),Tin.PINE if id==226 else Tin.CHERRY,7,4)
        273:
            t.block(O,Vector3(.651,.29,.373),BRICK)
            for i in [-1.,0.,1.]:
                t.rod(X*i*.186+Y*.142,X*i*.186+Y*.154,.064,Tin.WOOD)
            t.block(-Y*.124,Vector3(.654,.056,.382),Tin.RED)
        239:
            t.block(O,Vector3(.51,.134,.532),Tin.WHITE)
            for i in [-1.,1.]:t.block(Y*.086*i,Vector3(.535,.046,.56),Tin.PINE)
            t.block(-X*.251,Vector3(.06,.213,.56),Tin.PINE)
            t.star(Y*.124,.139,Tin.HONEY,5,.028)
        215,220:
            t.rod(-Y*.25,Y*.22,.183,Tin.RED,10,.28)
            for i in 10:
                var v:=Basis(Y,i*TAU/10.).z
                t.bulb(v*.195+Y*.245,.095,Tin.CREAM)
                t.rod(v*.175-Y*.232,v*.271+Y*.221,.028,Tin.WHITE,6)
            t.bulb(Y*.266,.164,Tin.HONEY)
        _:
            var ink:=Tin.BLUE if rail else (TIMBER if sending else CANE)
            t.block(O,Vector3(.564,.426,.378),ink)
            for i in [-1.,1.]:
                t.block(X*.19*i,Vector3(.064,.434,.39),FELT if sending else Tin.CHERRY)
            t.block(Vector3(.0,.0,.197),Vector3(.209,.124,.025),Tin.CREAM,Basis(Z,.11))
            t.rod(Vector3(-.092,.25,.0),Vector3(.092,.25,.0),.039,Tin.WOOD)
            for i in [-1.,1.]:t.rod(X*.11*i+Y*.2,X*.09*i+Y*.25,.025,Tin.WOOD)

func close()->void:
    if is_instance_valid(rider):rider.free()
    delivered=false
    tossing=false
    hand.show()
    hand.transform=home
    hand.play("hold" if not sending else "lookout",.0)
    hand.settle()
    goods.visible=not sending
    goods.transform=Transform3D(heading.orthonormalized(),handoff)
    paddle.rotation=O
    if basket:basket.rotation=O

func arrive(rig)->void:
    tossing=true
    # Start on the actual deck. Only pickups keep tracking the truck.
    dispatch=to_local(_deck(rig))
    var length:float=handoff.distance_to(dispatch)
    flag_size=clampf(length*.104,.83,1.36)

func _deck(rig)->Vector3:
    if is_instance_valid(rig.cargo):
        var top:Vector3=rig.cargo_center+Y*float(rig.item.size[1])
        return rig.cargo.global_transform*top+Y*.178
    return rig.global_position+Y*rig.height

func _boarding(rig,u:float)->void:
    if not is_instance_valid(rig.cargo):return
    var car:Transform3D=rig.cargo.global_transform
    var aft:=1. if car.basis.z.dot(rig.global_basis.z)<0. else -1.
    var open_door:=smoothstep(.06,.33,u)*(1.-smoothstep(.81,.99,u))
    rig.Motion.pose(rig.cargo,rig.item,"End_1" if aft>0. else "End_2",-.66*aft*open_door)
    var rear:=Vector3(.0,.88,2.061*aft)
    var platform:=to_local(car*rear)
    var stop0:=.78
    var a:=clampf(u/stop0,.0,1.)
    var land:=stand.lerp(platform,smoothstep(.0,1.,a))+Y*sin(a*PI)*1.58
    var within:=rear-Z*.99*aft
    if u>stop0:land=platform.lerp(to_local(car*within),smoothstep(stop0,1.,u))
    var to_tram:=platform-stand
    to_tram.y=0.
    var face:=Basis.looking_at(to_tram.normalized(),Y,true)
    face=face.slerp(Basis.looking_at(-aft*(global_basis.inverse()*car.basis.z).normalized(),Y,true),smoothstep(.48,.88,u))
    hand.transform=Transform3D(face.scaled(Vector3.ONE*lerpf(1.13,.95,smoothstep(.24,.67,u))),land)
    hand.play("walk",.083,1.62)
    hand.visible=u<.96
    goods.position=hand.transform*Vector3(.43,.651,.11)
    goods.visible=hand.visible

# The two outer lights are fixed. The two smallest passengers sit together
# on the middle bench and their silhouettes move with the sliding door.
func _seat(rig)->void:
    var car:Node3D=rig.cargo
    var aft:=1. if car.global_basis.z.dot(rig.global_basis.z)<0. else -1.
    var center:bool=stop.n>=2
    var index:int=stop.n
    var dims:=.59 if center else .411
    var pane:=Tin.new()
    var amber:=Color(1.,.728,.294,.09)
    var honey:=Color(1.,.87,.568,.11)
    var shadow:=Color("472838")
    var pos:=Vector3(.0 if center else (-.641 if index==0 else .641),2.043,1.999 if center else 1.873)
    pane.block(O,Vector3(dims,.789,.01),amber)
    pane.block(Y*.188+Z*.008,Vector3(dims,.407,.013),honey)
    pane.block(Y*.27+Z*.017,Vector3(dims,.027,.009),TIMBER)
    var size:=.79 if center else 1.
    var perch:=X*((-.143 if index==2 else .143) if center else .0)-Y*(.105 if center else .06)
    pane.pose=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),perch+Z*.022)
    var coat:Color=[Tin.PINE,Tin.CHERRY,Tin.BLUE,Tin.RED][index]
    pane.oval(-Y*.239,Vector3(.17,.117,.024),coat,12)
    pane.rod(-Y*.246,-Y*.061,.065,shadow)
    pane.oval(O,Vector3(.117,.158,.036),shadow,12,8)
    pane.oval(-X*.106+Y*.011,Vector3(.052,.032,.031),shadow)
    match index:
        0:
            pane.oval(Y*.149,Vector3(.141,.077,.029),Tin.DEEP)
            pane.block(Vector3(-.016,.111,.019),Vector3(.331,.047,.031),Tin.BLUE,Basis(Z,.086))
            pane.bulb(Vector3(.0,.141,.053),.032,Tin.LIGHT)
        1:
            pane.bulb(Vector3(.088,.167,.0),.085,shadow)
            pane.oval(-Y*.149+Z*.029,Vector3(.124,.036,.026),Tin.RED)
        2:
            for sign0 in [-1.,1.]:pane.bulb(X*(sign0*.119)+Y*.126,.062,shadow)
        3:
            pane.rod(Y*.079,Y*.216,.142,Tin.RED,8,.04)
            pane.bulb(Y*.231,.044,Tin.WHITE)
    pane.bulb(Vector3(-.062,.041,.031),.018,Tin.CREAM)
    rider=pane.fit(car,"Window"+str(index+1))
    var turn:=Basis(Y,0. if aft>0. else PI)
    rider.transform=Transform3D(turn,turn*pos)
    if center:
        var door:Node3D=car.find_child("End_1" if aft>0. else "End_2",true,false)
        if door:rider.reparent(door)

func _give(rig,u:float)->void:
    var catch_at:=handoff if sending else to_local(_deck(rig))
    var start:=dispatch if sending else handoff
    goods.position=start.lerp(catch_at,u)+Y*(4.*u*(1.-u)*flag_size*1.84)
    goods.basis=heading.orthonormalized()*Basis(Y,TAU*u)*Basis(X,TAU*u*(1. if sending else .33))
    var size:=1. if sending else 1.-smoothstep(.81,.998,u)
    goods.scale=Vector3.ONE*maxf(.001,size)
    goods.visible=size>.001

func tick(d,rig,fx,mixer,dt:float,clock:float)->void:
    var gap:float=stop.s-d.s
    visible=gap<94. and gap> -20.
    if not visible:return
    var t:float=d.time-stop.time if stop.hit else -1.
    var duration:=TOSS if sending else (BOARD+.29 if rail else BOARD)
    var u:=clampf(t/duration,.0,1.)
    var won:bool=stop.success
    var landing:=smoothstep(.8,1.,u) if won else 0.
    var bob:=sin(shift+clock*5.21)
    var spring:=maxf(0.,t-duration)
    var jolt:=sin(spring*16.7)*exp(-spring*5.8) if won else 0.
    paddle.rotation.y=PI*(landing+jolt*.16)
    paddle.position.y=2.63+bob*.07+jolt*.49
    if gap>45. or not is_instance_valid(rig.cargo):return
    if won and not tossing:arrive(rig)
    if won and rail:
        if not delivered:_boarding(rig,u)
    elif won:_give(rig,u)
    if won and not delivered and u>=1.:
        delivered=true
        if rail:_seat(rig)
        var p0:Vector3=to_global(handoff) if sending else (hand.global_position+Y if rail else _deck(rig))
        fx.celebrate(p0,.41,19)
        if mixer:
            mixer.play(&"ding" if rail else (&"thump" if sending else &"latch"),-6.,1.21 if sending else 1.08)
    if basket:
        basket.rotation.x=.102+jolt*.37
        basket.position.y=.52+maxf(-.19,-jolt*.22)
        if won and delivered:
            goods.position=basket.position+Y*(.412+absf(jolt)*.28)
    if not rail or not won:
        var excited:=won and u>.72
        hand.mood="Grin" if excited else ("Gasp" if stop.hit and not won else "Smile")
        var pose:="cheer" if excited else ("gasp" if stop.hit and not won else ("flag" if sending or rail else "hold"))
        hand.play(pose,.12,1.16)
        hand.turn=Vector2(clampf(side*(.53-.017*gap),-.6,.6),-.08*bob)
        if not sending and not rail:
            var release:=1.-smoothstep(.0,.34,u)
            for k in 2:
                var sign0:=1. if k==1 else -1.
                hand.reach("_R" if k else "_L",Vector3(.232*sign0,1.03+(1.-release)*.4,.428),release)
            if not won:goods.position=handoff+Y*bob*.021
    hand.advance(minf(dt,.12))
