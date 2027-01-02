## In Red Mesa the afternoon shift shoot westerns for the drive-in.
## The pink ring from the ranch belongs to the ostrich in the cartoon.
extends "res://play/workshop.gd"
const SPANS:={"Wild west":Vector2(10.127,5.393),"Dust-up":Vector2(10.006,5.261)}
const RED:=Color("c23a32")
const GOLD:=Color("f29a27")
const WOOD:=Color("804430")
const IRIS:=Color("1a7670")
const COAL:=Color("30263a")
const CORN:=Color("ffdf94")
const SKY:=Color("78d0bb")
const PINK:=Color("e24568")
var camera:Node3D
var reels:Array[Node3D]=[]
var slate:Node3D
var clack:Node3D
var flash:Node3D
var light:Node3D
var take:=-30.
var clapper:Actor

func dress()->void:
    dye=Color("cf8554")
    if site.title=="Wild west":_western()
    else:_stunt()

func move(t:float,hail:bool,_eye:Vector3)->void:
    if hail:take=t
    if site.title=="Wild west":_western_take(t)
    else:_stunt_take(t)

## Spring-wound camera. The lens follows the performer while the
## assistant on the opposite side snaps a hinged slate.
func _crew(cam:Vector3,at:Vector3,side:float)->void:
    var axis:=cam+Y*1.416
    for k in 3:
        var foot:=cam+Basis(Y,.533+k*TAU/3.)*X*.601
        g.rod(foot,axis,.059,WOOD)
        g.rod(foot,foot.lerp(axis,.379),.074,COAL)
    g.rod(axis-Y*.166,axis+Y*.098,.231,COAL,12)
    camera=Node3D.new()
    lot.add_child(camera)
    camera.position=axis
    var box:=Tin.new()
    box.block(Y*.331,Vector3(.552,.714,1.165),COAL)
    box.block(Y*.059,Vector3(.629,.092,1.278),GOLD)
    box.rod(Vector3(.0,.404,.503),Vector3(.0,.404,1.106),.231,WOOD,12,.333)
    box.rod(Vector3(.0,.404,1.097),Vector3(.0,.404,1.167),.352,COAL,12)
    box.rod(Vector3(.0,.404,1.166),Vector3(.0,.404,1.189),.271,Tin.BLUE,12)
    box.rod(Vector3(.0,.45,-.468),Vector3(.0,.45,-.848),.147,COAL,9)
    box.bulb(Vector3(.307*side,.457,.347),.101,RED)
    box.fit(camera,"Newsreel")
    for i in 2:
        var reel:=Tin.new()
        reel.rod(-X*.186,X*.186,.361,COAL,14)
        for s:float in [-1.,1.]:
            reel.rod(X*(.196*s),X*(.241*s),.339,GOLD,14)
            reel.rod(X*(.239*s),X*(.273*s),.078,COAL)
            for j in 5:
                var offset:=Basis(X,j*TAU/5.)*Z*.209
                reel.rod(offset+X*(.225*s),offset+X*(.259*s),.072,COAL)
        reels.append(reel.fit(camera,"Spool",Vector3(.0,.953,.376 if i else -.376)))
    var op:=helper(1078,cam.x-side*1.058,cam.z,.983*side,"hold",.0,1.057)
    op.reach("_R",Vector3(.209,1.278,.396))
    op.reach("_L",Vector3(-.171,1.514,.333))
    clapper=helper(1072,at.x,at.z,-.694*side,"hold",.0,1.054)
    staff[-1].call=""
    var board:=Tin.new()
    board.block(-Y*.274,Vector3(.943,.641,.112),COAL)
    for j in 3:board.block(Vector3(-.157,-.172-.123*j,.063),Vector3(.367-.086*j,.038,.042),CORN)
    board.star(Vector3(.193,-.324,.088),.167,RED,5,.053)
    var hinge:=Tin.new()
    hinge.block(X*.448,Vector3(.982,.142,.127),COAL)
    for k in 4:
        hinge.block(Vector3(k*.235+.084,.0,.073),Vector3(.127,.139,.018),Tin.WHITE,Basis(Z,-.474))
        board.block(Vector3(k*.235-.364,-.018,.069),Vector3(.127,.128,.017),Tin.WHITE,Basis(Z,.474))
    hinge.bulb(Z*.075,.061,GOLD)
    slate=board.fit(lot,"Scene")
    clack=hinge.fit(slate,"Take",Vector3(-.448,.122,.0))
    var snap:=Tin.new()
    snap.star(O,.486,CORN,7,.043)
    flash=snap.fit(slate,"Click",Vector3(.567,.136,.0))
    var red:=Tin.new()
    red.bulb(O,.104,Tin.LIGHT)
    light=red.fit(camera,"Rolling",Vector3(.348*side,.457,.343))

func _film(t:float,target:Vector3)->void:
    var f:=fposmod(t,3.741)
    var close:=smoothstep(.0,.646,f)*(1.-smoothstep(.702,.826,f))
    var spark:=smoothstep(.744,.828,f)*(1.-smoothstep(.828,1.096,f))
    var aim:=target-camera.position
    camera.basis=Basis.looking_at(aim.normalized(),Y,true)
    light.visible=f>1.261
    for i in 2:reels[i].rotation.x=t*(3.431+.811*i)
    var place:=Vector3(.0,.981,.483)
    clack.rotation.z=.839*close
    slate.transform=clapper.transform*Transform3D(Basis(Z,.075*sin(t*3.7)),place)
    clapper.reach("_L",place+Vector3(-.312,-.311,.0))
    clapper.reach("_R",place+clack.position+clack.basis.x*.727)
    flash.visible=spark>.01
    if flash.visible:flash.scale=Vector3.ONE*spark*.72

func _barrel(at:Vector3)->void:
    g.rod(at,at+Y*.572,.466,WOOD,12,.543)
    g.rod(at+Y*.566,at+Y*1.113,.543,WOOD,12,.469)
    for v:float in [.165,.828]:g.rod(at+Y*v,at+Y*(v+.119),.525,COAL,12)
    g.rod(at+Y*1.109,at+Y*1.139,.462,REED,12)
    g.bulb(at+Vector3(.218,1.116,-.083),.092,BARK)

const RING:=.756
const BIRD:=1.114
const BOARD:=.347
const YARD:=Vector3(2.511,.0,-.472)
const HINGES:=Vector3(-5.571,.417,-1.286)
var wheel:Dictionary
var lead:Node3D
var doors:Dictionary
var horse:Node3D
var rider:Actor
var shadow:Node3D

func _western()->void:
    path(-5.612,2.54)
    anchor(941,Vector3(3.057,.0,-3.653),1.479)
    anchor(997,Vector3(2.518,.066,-3.764),1.199)
    _sky()
    var width:=7.264
    var deck:=HINGES+Z*1.154
    g.block(deck-Y*.256,Vector3(width,.508,2.973),WOOD)
    for j in 10:
        g.block(deck+Z*(j*.278-1.227),Vector3(width,.115,.247),REED.lightened(.011*j))
    g.block(deck+Vector3(.0,-.316,1.791),Vector3(3.247,.231,.683),WOOD)
    g.block(deck+Vector3(.0,-.127,1.527),Vector3(3.079,.174,.37),REED)
    # The saloon is a painted timber false front. Leave a real opening
    # between the wings for the pony's muzzle.
    var crown:=HINGES+Y*3.639
    g.block(crown,Vector3(width,1.163,.323),IRIS)
    g.block(crown+Y*.615,Vector3(width+.388,.211,.583),COAL)
    g.block(crown+Y*.738,Vector3(width+.623,.134,.699),GOLD)
    g.block(crown-Y*.481+Z*.43,Vector3(width+.291,.191,1.166),RED)
    for k in 6:
        g.block(crown+Vector3(.0,(k-2.5)*.144,.172),Vector3(7.246,.023,.047),IRIS.darkened(.23))
    var medal:=crown+Y*.652+Z*.389
    g.rod(medal-Z*.363,medal+Z*.121,1.09,COAL,20)
    g.ring(medal+Z*.149,.961,.084,.091,GOLD,20)
    g.star(medal+Z*.181,.811,RED,5,.116)
    g.star(medal+Z*.304,.557,CORN,5,.071)
    for s:float in [-1.,1.]:
        var side:=HINGES+X*(s*2.662)
        g.block(side+Y*1.551,Vector3(1.924,3.251,.347),IRIS)
        g.block(side+Y*1.557+X*(s*.896),Vector3(.279,3.325,1.247),WOOD)
        for k in 3:
            var brace:=side+Vector3(.69*s,1.054*k+1.12,-1.347)
            g.rod(brace+Z*1.336,brace-Y*.697-Z*.796,.083,WOOD)
        window(side+Y*1.791+Z*.23,1.119,1.214,GOLD,true)
        var pillar:=deck+Vector3(3.306*s,.0,1.054)
        g.block(pillar+Y*1.464,Vector3(.173,3.145,.18),WOOD)
        g.block(pillar+Y*3.073,Vector3(.31,.293,.321),GOLD)
        for i in 3:
            g.bulb(crown+Vector3(s*(1.254+i*.819),-.056,.187),.109,Tin.LIGHT)
    g.block(deck+Vector3(.0,3.294,.032),Vector3(7.61,.171,2.839),WOOD,Basis(X,.123))
    g.block(deck+Vector3(.0,3.398,.041),Vector3(7.74,.13,2.921),RED,Basis(X,.123))
    g.block(deck+Vector3(.0,3.137,1.472),Vector3(7.771,.268,.236),GOLD)
    doors=anchor(998,HINGES+Y*.049,1.171)
    doors.attached=true
    put(480,HINGES.x-2.624,HINGES.z+.185,.987,.536)
    _barrel(Vector3(-3.053,.479,.536))
    _barrel(Vector3(-8.449,.479,.339))
    horse=animal(1026,HINGES-Z*1.328,.0,1.171)
    rider=helper(1102,-3.911,1.976,.967,"cheer",.0,1.236)
    # A plank runway props up the doughnut. Flags show the turnarounds.
    g.block(YARD+Y*.126,Vector3(10.763,.287,2.311),BARK)
    for k in 19:
        g.block(YARD+Vector3((k-9)*.568,.296,.0),Vector3(.546,.102,2.303),REED.lerp(PUTTY,.37+.191*cos(5.46*k)))
    for i in 2:
        var s:float=1. if i else -1.
        var peg:=YARD+Vector3(s*5.226,.0,-.941)
        g.rod(peg,peg+Y*2.238,.082,COAL)
        var a:=peg+Y*2.24
        g.panel(a,a+X*.859-Y*.344,a-Y*.597,a-Y*.257,GOLD if i else RED)
        g.bulb(a,.122,CORN)
        _barrel(peg+X*s*.814+Z*.913)
    wheel=anchor(1259,YARD,RING,-PI*.5)
    wheel.driven=true
    lead=animal(1049,YARD,PI*.5,BIRD)
    var shade:=Tin.new()
    shade.oval(O,Vector3(.894,.025,.413),BARK,10,4)
    shadow=shade.fit(lot,"RoundAndRound")
    # A ten-gallon hat and red bandanna stay with the bird.
    var cap:=Tin.new()
    cap.oval(Vector3(.049,.327,.128),Vector3(.356,.057,.34),REED,13,4)
    cap.rod(Vector3(.047,.314,.104),Vector3(.047,.542,.104),.227,REED,10,.16)
    cap.rod(Vector3(.047,.351,.104),Vector3(.047,.398,.104),.224,RED,10,.207)
    cap.fit(lead.find_child("Head",true,false),"Marshal")
    var scarf:=Tin.new()
    scarf.rod(Vector3(.0,2.044,.383),Vector3(.0,2.161,.406),.146,RED)
    scarf.bulb(Vector3(-.134,2.087,.396),.083,RED)
    scarf.block(Vector3(-.202,2.018,.298),Vector3(.133,.231,.092),RED,Basis(Z,-.718))
    scarf.fit(lead,"Kerchief")
    _crew(Vector3(-2.178,.0,2.782),Vector3(7.89,.0,2.376),1.)

func _western_take(t:float)->void:
    if not wheel.has("node"):return
    var pull:=.27+.73*smoothstep(-.775,.558,sin(t*1.749))
    if doors.has("node"):
        Motion.pose(doors.node,town.db.assets[998],"West",-79.*pull)
        Motion.pose(doors.node,town.db.assets[998],"East",79.*pull)
    horse.position=HINGES+Vector3(.0,.069,-1.49+2.211*pull)
    town.wildlife.walk(horse,pull*1.888)
    town.wildlife.cycle(horse,fposmod(t*.197,1.))
    var row:Dictionary=town.db.assets[1049]
    var phase:=t*.784
    var x:=3.492*sin(phase)
    var a:=-x/(1.804*RING)
    wheel.machines.pose(wheel.node,"Doughnut",rad_to_deg(a))
    var roll:Node3D=wheel.node.find_child("Doughnut",true,false)
    var bar:=YARD+Vector3(x,BOARD,.0)
    shadow.position=bar
    wheel.node.position=site.center+site.frame*bar
    var surface:=.0
    var profile:Array=town.db.assets[1259].hazard.stone.profile
    for edge in profile:surface=maxf(surface,edge[0]*sin(a)+edge[1]*cos(a))
    var spin:=clampf((t-take-.07)/.943,.0,1.)
    var surprise:=4.*spin*(1.-spin)
    var yaw:=-1.387*tanh(cos(phase)*4.21)
    var center:=bar+Y*((roll.position.y+surface)*RING+.018+surprise*.834)
    lead.position=center
    lead.rotation=Vector3(.067*sin(t*9.853),yaw,.064*cos(phase))
    var distance:=sin(phase)*signf(cos(phase))+2.*floorf(phase/PI+.5)
    town.wildlife.walk(lead,3.492*distance/BIRD)
    town.wildlife.cycle(lead,fposmod(t*.81,1.))
    Motion.pose(lead,row,"Head",32.*sin(3.381*t)-11.)
    Motion.pose(lead,row,"Wing_L",12.+7.*cos(t*12.)+6.*surprise)
    Motion.pose(lead,row,"Wing_R",-12.-7.*cos(t*12.)-6.*surprise)
    rider.mood="Grin" if surprise>.3 else "Gasp"
    _film(t,center+Y*1.386)

# Painted wings on the ranch stage. The empty band of sky above
# the mesas keeps the bird's head clear even when the sun has gone down.
func _sky()->void:
    var sun:=Color("ffe38d")
    sun.a=.438
    var dust:=Color("f1a068")
    dust.a=.773
    var mid:=Color("9a4350")
    mid.a=.863
    var far:=Color("c26456")
    far.a=.883
    var origin:=Vector3(3.053,.0,-4.761)
    g.block(origin+Y*3.476,Vector3(11.931,6.934,.162),dust)
    var disk:=origin+X*2.32+Y*4.225
    g.rod(disk+Z*.089,disk+Z*.143,2.143,sun,25)
    var level:=origin+Z*.276
    for i in 2:
        for j in 5:
            var wide:=2.352
            var x:=(j-2)*wide+.311*sin(j*4.35+i)
            var rise:=1.362+.79*i+1.103*cos(j*2.47+i*.785)
            var at:=level+X*x+Y*rise*.5-Z*(i*.067)
            g.block(at,Vector3(wide+.288,rise,.047),mid if not i else far)
            g.block(at+Y*(rise*.456),Vector3(2.742,.15,.085),mid if not i else far)
    for j in 13:
        var v:=origin+Vector3(-5.878+j*.985,5.692+.423*pow((j-6)/6.,2.),.347)
        g.rod(v,v+Y*.932,.019,COAL,5)
        g.bulb(v,.081,Tin.LIGHT)
    for a:float in [-5.941,5.941]:
        g.block(origin+Vector3(a,3.534,.188),Vector3(.136,7.122,.281),WOOD)


## The high striker. A ram under the target drives the little cage up
## a pair of polished rails to ring the brass bell.
const BASE:=Vector3(-6.275,.103,-.839)
const RIG:=Vector3(4.881,.0,.036)
const HAMMER:=Vector3(1.202,2.014,-.135)
const STRIKE:=6.029
var winch:Dictionary
var pedal:Dictionary
var bell:Node3D
var button:Node3D
var flying:Node3D
var piglet:Node3D
var lamp_bar:Array[Node3D]=[]
var wing:Array[Node3D]=[]
var ring:MultiMesh
var boss:Actor

func _stunt()->void:
    path(.037,1.672)
    winch=anchor(1234,BASE,1.,PI*.5)
    winch.driven=true
    put(711,5.456,-3.513,1.243,.0,-.069)
    put(132,5.268,-2.497,1.675,4.436,-.069)
    put(133,2.96,-2.527,1.434,2.874,-.069)
    put(137,RIG.x,RIG.z,1.783)
    pedal=put(138,1.951,1.198,2.152,.563)
    pedal.attached=true
    var p:=HAMMER
    g.block(p+Vector3(1.038,-1.102,.0),Vector3(1.371,1.872,1.941),IRIS)
    g.block(p+Vector3(1.179,.057,.0),Vector3(.647,.942,1.281),COAL)
    g.block(p+Vector3(.841,-1.669,.0),Vector3(1.994,.722,2.373),WOOD)
    # Ram faces left toward the ball. The rim slides up to the sleeve.
    var ram:=Tin.new()
    ram.rod(O,X*1.29,.236,IRON,10)
    ram.rod(O,X*.23,1.267,RED,18)
    ram.rod(-X*.043,X*.271,1.132,CORN,18)
    ram.rod(-X*.061,X*.281,.866,RED,18)
    ram.rod(-X*.074,X*.292,.524,GOLD,14)
    button=ram.fit(lot,"Piston",HAMMER)
    g.block(RIG+Y*.227,Vector3(2.792,.394,2.407),COAL)
    g.block(RIG+Y*.394,Vector3(2.814,.141,2.421),GOLD)
    var foot:=RIG-Z*1.245
    # The pole, enamel scale and a pair of little light strips.
    g.block(foot+Y*3.531,Vector3(1.939,6.719,.284),IRIS)
    for i in 11:
        var mark:=foot+Y*(.922+i*.477)+Z*.216
        g.block(mark,Vector3(1.374 if i%2==0 else .948,.109,.117),CORN)
    for s:float in [-1.,1.]:
        var at:=foot+X*s*1.14+Z*.112
        g.rod(at,at+Y*6.922,.13,WOOD)
        g.rod(at+Y*.304,at+Y*6.471,.069,GOLD)
        g.block(at+Y*6.346,Vector3(.294,.51,.437),COAL)
        for j in 10:
            var loc:=at+Y*(j*.491+1.326)+Z*.214
            g.rod(loc-Z*.218,loc,.118,RED,8)
            var d:=Tin.new()
            d.bulb(O,.112,Tin.LIGHT)
            lamp_bar.append(d.fit(lot,"Footlights",loc+Z*.051))
    var support:=RIG+Y*6.821
    g.block(support-Z*.562,Vector3(2.81,.381,1.996),COAL)
    g.block(support-Z*.562+Y*.202,Vector3(2.923,.146,2.11),GOLD)
    var brass:=Tin.new()
    brass.rod(O,-Y*.696,.209,COAL)
    brass.rod(-Y*.161,-Y*.651,.426,GOLD,15,.692)
    brass.rod(-Y*.633,-Y*.752,.781,CORN,16)
    brass.bulb(-Y*.803,.179,COAL)
    bell=brass.fit(lot,"Bell",support)
    # Flight deck. Everything above the springs is driven as a unit.
    flying=Node3D.new()
    lot.add_child(flying)
    var cabin:=Tin.new()
    cabin.block(-Y*.132,Vector3(2.219,.273,2.09),RED)
    cabin.block(-Y*.276,Vector3(2.128,.103,1.814),COAL)
    cabin.rod(Vector3(-1.277,-.184,-.943),Vector3(1.277,-.184,-.943),.147,IRON)
    for s:float in [-1.,1.]:
        cabin.rod(Vector3(s*.935,.0,.592),Vector3(s*.935,.0,-.854),.097,WOOD)
        var brass_wing:=Tin.new()
        for j in 3:
            var rise:=Vector3(s*(.497-.115*j),-.153*j,.0)
            brass_wing.oval(rise,Vector3(.679-.124*j,.19,.14),CORN,9,5,Basis(Z,s*(.319-.117*j)))
        wing.append(brass_wing.fit(flying,"Wing",Vector3(s*.929,-.017,.153)))
    cabin.star(Vector3(.0,-.107,1.105),.283,CORN,5,.062)
    cabin.fit(flying,"ShootingStar")
    piglet=animal(1023,O,-.179,2.193)
    piglet.reparent(flying,false)
    var cap:=Tin.new()
    cap.oval(Y*.207,Vector3(.218,.123,.219),Tin.BLUE,10,5)
    cap.rod(Y*.153,Y*.198,.235,RED,10)
    cap.rod(Y*.29,Y*.396,.047,COAL)
    cap.bulb(Y*.395,.079,GOLD)
    cap.fit(piglet.find_child("Head",true,false),"FlyingCap")
    var pop:=Tin.new()
    pop.star(O,1.,Tin.LIGHT,5,.147)
    ring=_many(pop,"Stars",12)
    boss=helper(1108,7.956,1.122,-.736,"pump",.0,1.182)
    helper(1103,-8.719,1.359,.916,"flag")
    _barrel(Vector3(8.198,.0,-1.416))
    _crew(Vector3(-3.646,.0,3.448),Vector3(6.937,.0,3.424),1.)

func _stunt_take(t:float)->void:
    var f:=fposmod(t,4.355)
    var a:=smoothstep(.27,1.561,f)*(1.-smoothstep(1.558,2.892,f))
    var swing:=lerpf(32.612,-26.,a)
    if winch.has("node"):Motion.pose(winch.node,town.db.assets[1234],"Pendulum",swing)
    var reach:=BASE.x+5.118-4.43*sin(deg_to_rad(swing))+.972
    var stroke:=maxf(.0,reach-HAMMER.x)
    button.position.x=HAMMER.x+stroke
    if pedal.has("node"):Motion.pose(pedal.node,town.db.assets[138],"Leaf",stroke*115.)
    var u:=clampf((f-1.361)/1.855,.0,1.)
    var air:=4.*u*(1.-u)
    var hit:=maxf(.0,f-2.234)
    var lift:=.793+air*3.478
    var sway:=.41*sin(hit*13.05)*exp(-2.566*hit)
    flying.position=RIG+Y*lift
    bell.rotation.z=sway
    var cheer:=1.-smoothstep(.142,.917,t-take)
    for k in lamp_bar.size():lamp_bar[k].visible=(k%10)*.355+.28<lift
    for i in 2:
        var s:=1. if i else -1.
        wing[i].rotation.z=s*(.118+(.521*air+.416*cheer)*sin(13.911*t))
    town.wildlife.cycle(piglet,fposmod(.934*t,1.))
    Motion.pose(piglet,town.db.assets[1023],"Head",27.*sin(t*2.314))
    boss.mood="Gasp" if air>.576 else "Grin"
    for k in ring.instance_count:
        var v:=clampf(hit-.033*(k%4),.0,.922)
        var r:float=(.144+.057*(k%3))*smoothstep(.0,.123,v)*(1.-smoothstep(.531,.919,v))
        var speed:=.981+1.263*(k%3)
        var p:=RIG+Y*STRIKE+Vector3(3.631*sin(k*1.877),speed-4.961*v,2.832*cos(2.77*k))*v
        ring.set_instance_transform(k,Transform3D(Basis(Z,k*1.619+v*9.).scaled(Vector3.ONE*r),p))
    _film(t,flying.position+Y*.593)
