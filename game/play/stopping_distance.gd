## The lunar vehicle needs its bumpers checked. A rubber buffer eats
## the impact, the little survey head nods and the observer scores the run.
extends "res://play/workshop.gd"
const SPANS:={"Pit stop":Vector2(9.406,5.948)}
const TRACK:=Vector3(.0,.421,1.117)
const SCALE:=1.416
const YELLOW:=Color("ffb32d")
const WHITE:=Color("fff9d9")
const BLUE:=Color("297b90")
const DARK:=Color("232640")
const RED:=Color("e64a3f")
const VERMILION:=Color(.996,.213,.08,.347)
const GARAGE:=Vector3(4.218,.0,-3.478)
const LAUNCH:=-4.942
const LIMIT:=6.787-2.098-.921*SCALE
const IMPACT:=1.722
const RELEASE:=IMPACT+.377
const BEAT:=4.857
var buffer:Dictionary
var changer:Dictionary
var rover:Node3D
var star:Node3D
var wheel:Node3D
var dash:Node3D
var scrub:Node3D
var bursts:MultiMesh
var lights:MultiMesh
var pilot:Actor
var judge:Actor
var paddle:Node3D
var pet:Node3D
var whistled:=-10.

func dress()->void:
    dye=Color("7e6b67")
    path(-1.816)
    anchor(688,Vector3(-8.648,.0,2.691))
    anchor(687,Vector3(-1.713,.0,-4.071),1.,PI*.5)
    anchor(871,Vector3(8.12,.0,-.887),1.166,-.456)
    anchor(400,TRACK+X*LAUNCH,1.151,PI*.5)
    buffer=anchor(689,TRACK+X*6.787,1.,-PI*.5)
    buffer.attached=true
    g.block(TRACK-Y*.29,Vector3(17.811,.418,3.816),DARK)
    for s:float in [-1.,1.]:
        var side:=TRACK+Z*s*1.277
        g.block(side-Y*.211,Vector3(17.411,.422,1.222),IRON)
        g.block(side+Z*(s*.493),Vector3(17.416,.021,.096),WHITE)
    for i in 2:
        var x:float=[-7.996,3.232][i]
        g.block(TRACK+X*x-Y*.137,Vector3(1.582 if not i else 10.766,.27,1.488),IRON)
    for i in 13:
        g.block(TRACK+Vector3(-1.913+.504*i,.017,.0),Vector3(.279,.03,.073),WHITE)
        var pos:=TRACK+Vector3(-1.93+.506*i,-.178,1.917)
        g.block(pos,Vector3(.2,.358,.02),YELLOW if i%2 else RED,Basis(Z,-.495))
    rover=extra(351,.0,.0,SCALE,.421)
    # Spring-mounted mission flag.
    var m:=Tin.new()
    m.rod(O,Y*1.054,.043,DARK)
    m.block(Vector3(-.462,.878,.0),Vector3(.938,.512,.047),RED)
    m.star(Vector3(-.467,.886,.032),.203,WHITE,5,.027)
    dash=m.fit(lot,"Telemeter")
    m=Tin.new()
    m.block(O,Vector3(.174,.071,.088),VERMILION)
    lights=_many(m,"Launch",21)
    for i in 21:
        lights.set_instance_transform(i,Transform3D(Basis.IDENTITY,TRACK+Vector3(-5.785+i*.449,.059,1.517)))
    m=Tin.new()
    m.star(O,.168,Tin.LIGHT)
    bursts=_many(m,"Bonk",19)
    m=Tin.new()
    var flash:=PackedVector2Array()
    for i in 26:flash.append(Vector2.RIGHT.rotated(i*TAU/26.)*(.63 if i%2 else 1.07+.069*cos(i)))
    m.cut(flash,O,1.,.081,RED)
    m.cut(flash,O+Z*.047,.841,.041,YELLOW)
    m.block(Y*.127+Z*.092,Vector3(.171,.603,.063),DARK)
    m.bulb(-Y*.309+Z*.103,.099,DARK)
    star=m.fit(lot,"Whoops")
    _service()
    pet=animal(1058,Vector3(-4.965,.0,4.491),1.427,1.362)
    judge=helper(1069,2.941,4.396,.142,"idle",.0,1.096)
    staff[-1].call=""
    judge.reach("_R",Vector3(.357,.951,.432))
    m=Tin.new()
    m.rod(-Y*.17,Y*.537,.044,DARK)
    m.rod(Y*.814-Z*.072,Y*.814-Z*.032,.511,RED,18)
    m.rod(Y*.814-Z*.036,Y*.814+Z*.071,.541,DARK,18)
    m.rod(Y*.814+Z*.053,Y*.814+Z*.086,.481,WHITE,18)
    m.block(Vector3(-.162,.811,.111),Vector3(.079,.381,.031),DARK)
    m.block(Vector3(-.213,.948,.111),Vector3(.13,.064,.029),DARK,Basis(Z,.44))
    m.ring(Vector3(.128,.821,.111),.186,.074,.031,DARK,12)
    paddle=m.fit(judge,"FullMarks",Vector3(.357,.951,.432))

func _service()->void:
    var walls:=GARAGE
    house(walls.x,-2.348,5.841,3.016,3.557,BLUE,DARK)
    var door0:=Vector3(4.923,1.578,-2.273)
    g.block(door0,Vector3(3.591,3.151,.129),DARK)
    for i in 7:
        g.block(door0+Y*(1.41-i*.408)+Z*.061,Vector3(3.286,.397,.091),ROAD)
    for j in 2:
        for i in 13:
            var p:=Vector3(1.516+i*.448,3.183+j*.239,-2.189)
            g.block(p,Vector3(.453,.264,.154),DARK if (i+j)%2 else WHITE)
    window(Vector3(2.163,2.141,-2.256),1.115,1.444,WHITE,true)
    changer=anchor(441,Vector3(5.598,.0,-1.419),1.36)
    changer.attached=true
    var m:=Tin.new()
    _tyre(m,O,.543)
    wheel=m.fit(lot,"Balancing",Vector3(5.598,1.287,-1.419))
    for i in 4:
        _tyre(g,Vector3(1.756,.25+i*.482,-1.657),.734)
    g.pose=Transform3D.IDENTITY
    pilot=helper(1073,3.499,-1.274,-.322,"flag",.0,1.135)
    helper(1066,-6.61,-1.507,.717,"pump",.0,1.062)
    extra(146,-5.229,-2.672,1.208,.0,.278)
    var flat:=Tin.new()
    flat.rod(O,Y*.013,1.,DARK,11)
    scrub=flat.fit(lot,"Underbody")

func _tyre(m:Tin,at:Vector3,r:float)->void:
    m.pose=Transform3D(Basis(X,PI*.5),at)
    m.ring(O,r,r*.51,r*.646,DARK,17)
    m.ring(-Z*(r*.322),r*.77,r*.083,r*.022,WHITE,17)
    for i in 19:
        var b:=Basis(Z,i*TAU/19.)
        m.block(b*X*r,Vector3(.052,r*.193,r*.613),INK_TREAD,b*Basis(X,.21))
    m.pose=Transform3D.IDENTITY

const INK_TREAD:=Color("161629")

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:whistled=t
    var response:=1.-smoothstep(.294,.982,t-whistled)
    var time:=fposmod(t,BEAT)
    var phase:=clampf((time-IMPACT)/(RELEASE-IMPACT),.0,1.)
    var dt:=time-IMPACT
    var walk:=clampf((time-RELEASE)/2.164,.0,1.)
    var hit:=sin(phase*PI)
    var speed:=2.*(LIMIT-LAUNCH)/IMPACT
    var compress:=hit*speed*(RELEASE-IMPACT)/PI
    var u:=clampf(time/IMPACT,.0,1.)
    var x:=lerpf(LAUNCH,LIMIT,u*u)+compress-(LIMIT-LAUNCH)*walk*(2.-walk)
    var b:=Basis(Y,PI*.5)
    var height:=.035+.087*hit
    var pos:=TRACK+Vector3(x,height,.0)
    rover.transform=lot.transform*Transform3D((b*Basis(X,hit*.104)).scaled(Vector3.ONE*SCALE),pos)
    dash.transform=Transform3D(Basis(Z,-.358*u+.631*hit+.197*sin(t*5.774)),pos+Vector3(-.921,1.221,.0))
    scrub.transform=Transform3D(Basis.IDENTITY.scaled(Vector3(1.469,.1,1.321)),pos-Y*(height-.018))
    lights.visible_instance_count=clampi(roundi((x+5.785)/.449),0,21)
    if not changer.has("node"):return
    Motion.pose(buffer.node,town.db.assets[689],"Cartridge_1",-compress)
    Motion.pose(rover,town.db.assets[351],"Survey",62.*sin(t*3.141))
    var spin:=rad_to_deg((x-LAUNCH)/(.283*SCALE))
    for key in ["Wheel_L1","Wheel_L2","Wheel_L3","Wheel_R1","Wheel_R2","Wheel_R3"]:
        Motion.pose(rover,town.db.assets[351],key,spin)
    wheel.rotation.y=6.118*t
    Motion.pose(changer.node,town.db.assets[441],"Turntable",rad_to_deg(6.118*t))
    Motion.pose(changer.node,town.db.assets[441],"Head",.082+.114*sin(t*2.71))
    var boom:=sin(PI*clampf(dt/.759,.0,1.))
    star.visible=boom>.016
    star.transform=Transform3D(Basis(Z,dt*1.772-.496).scaled(Vector3.ONE*maxf(boom,.01)),TRACK+Vector3(5.477,2.298+dt,.777))
    bursts.visible_instance_count=19 if dt>.0 and dt<1.03 else 0
    for i in bursts.visible_instance_count:
        var turn:=Basis(Z,2.399*i)
        var h:=.757+.484*cos(i*4.938)
        var at:=TRACK+Vector3(5.618,1.503,.0)+turn.y*(4.171*dt*h)+Vector3(.0,dt*(2.56-4.41*dt),1.429*dt*sin(i))
        bursts.set_instance_transform(i,Transform3D(turn.scaled(Vector3.ONE*h*(1.-dt/1.03)),at))
    var ready:=maxf(response,smoothstep(.0,.209,dt)-smoothstep(.852,1.453,dt))
    paddle.basis=Basis(Z,-.407-.436*(1.-ready))*Basis(X,2.434*(1.-ready))*Basis(Y,-.153*ready)
    judge.turn=Vector2(clampf((x-3.)*.229,-.749,.643),.093)
    judge.mood="Gasp" if ready>.21 else "Smile"
    pilot.turn=Vector2(clampf(x*.219,-.785,.763),.0)
    town.wildlife.cycle(pet,fposmod(t*.97-walk*1.,1.))
    pet.rotation.y=.413+.979*smoothstep(LAUNCH,LIMIT,x)+.217*response
