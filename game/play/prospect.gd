## The crew on the night shift share the quarry with a family of
## very old lizards and the man who makes the cinema's tin signs.
extends "res://play/workshop.gd"
const SPANS:={
    "Mine head":Vector2(9.83,5.46),
    "Rockfall":Vector2(9.661,5.252),
    "Mason's yard":Vector2(8.885,5.018)
}
const RUST:=Color("99462b")
const CHALK:=Color("ffdf98")
const QUARTZ:=Color("6bcbc9")
const JADE:=Color("1c6c63")
const DUSK:=Color("482944")
const GOLD:=Color("f3a324")
const LEMON:=Color(1.,.873,.511,.379)
const PINK:=Color("dc5c53")
var horn:=-10.

func dress()->void:
    dye=Color("ca7951")
    match site.title:
        "Mine head":_pit()
        "Rockfall":_dig()
        "Mason's yard":_sign()

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:horn=t
    match site.title:
        "Mine head":_shift(t)
        "Rockfall":_roll(t)
        "Mason's yard":_polish(t)

func _pear(p:Vector3,size:float,flip:=1.)->void:
    g.pose=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p)
    var stem:=Y*.57
    for k in 4:
        var lean:float=[.112,.69,-.434,-.839][k]*flip
        var dir:=Basis(Z,lean)
        var at:=stem+dir.y*(.0 if k==0 else .938)
        if k==3:at+=Vector3(.364*flip,.961,.0)
        g.oval(at,Vector3(.381,.665,.26),IVY if k%2 else JADE,9,6,dir)
        for i in 5:
            var dot0:=Vector3(.16*cos(3.422*i),-.265+.146*i,.234)
            g.rod(at+dir*dot0,at+dir*(dot0+Vector3(.0,.056,.074)),.032,PAPER,5,.007)
        if k in [1,3]:bloom(at+dir.y*.656,.169,PINK,lean)
    g.pose=Transform3D.IDENTITY

const DROP:=Vector3(-6.217,.103,-1.797)
const BELT:=Vector3(.352,.0,1.241)
const SAND:=Vector3(5.914,.0,1.714)
const ROLLER:=-PI*.5
const LENGTH:=7.362
const SPEED:=2.686
const STRAP:=(LENGTH*2.+TAU*.259)/26.
var cage:Dictionary
var conveyor:Dictionary
var sluice:Dictionary
var miners:Array[Actor]=[]
var lumps:MultiMesh
var light:MultiMesh
var splash:MultiMesh
var inspector:Actor
var tub:Node3D

func _pit()->void:
    path(-5.693,2.431)
    cage=anchor(1232,DROP)
    cage.driven=true
    conveyor=anchor(1225,BELT,1.,ROLLER)
    conveyor.driven=true
    put(808,7.477,-2.979,1.292,-.791,-.216)
    put(813,-.754,-2.806,1.386,-.402,-.568)
    put(814,3.074,-3.282,1.117,-.317,1.91)
    sluice=anchor(999,SAND,1.345,.0)
    sluice.attached=true
    put(37,-8.276,1.867,1.634,.014,-1.723)
    crate(Vector3(-8.423,.0,1.134),1.47,BARK)
    _pear(Vector3(-9.21,.0,-3.268),1.459)
    _pear(Vector3(8.17,.0,.813),1.613,-1.)
    # Brass rail and a louvred desk at the head of the belt.
    var feed:=BELT-X*3.228+Z*.167
    for s:float in [-1.,1.]:
        var leg:=feed+Vector3(-1.094,.0,s*.869)
        g.block(leg+Y*.879,Vector3(.191,1.831,.179),Tin.WOOD)
        g.block(leg+Y*1.518+X*.497,Vector3(1.346,1.067,.16),RUST,Basis(Z,-.234))
        g.rod(leg+Y*2.197-X*.147,leg+Y*1.933+X*1.146,.069,GOLD)
    g.block(feed+Y*1.26-X*.611,Vector3(1.454,.225,1.642),DUSK,Basis(Z,-.234))
    g.block(feed+Y*1.879-X*1.113,Vector3(.179,1.067,1.764),Tin.WOOD)
    for i in 9:
        var nugget:=feed+Vector3(-.927+.231*(i%3),1.557+.124*sin(i*3.794),.473*(floori(i/3.)-1))
        g.oval(nugget,Vector3(.401,.361,.352),REED if i%3 else GOLD,6,4,Basis(Z,i*2.74))
    for i in 2:
        var at:=DROP+Vector3(.747 if i else -.752,.389,.086)
        var miner:=helper(1103 if i else 1072,at.x,at.z,.36 if i==0 else -.32,"lookout" if i else "cheer",at.y,1.199)
        staff[-1].call="pump"
        miners.append(miner)
    inspector=helper(1107,7.892,4.156,-1.547,"hold",.0,1.171)
    staff[-1].call=""
    helper(1101,-7.677,3.221,.87,"flag",.0,1.107)
    var gold:=Tin.new()
    gold.oval(O,Vector3(1.,.847,.884),GOLD,7,4,Basis(Y,.241))
    gold.oval(Vector3(.31,.57,.0),Vector3(.593,.31,.57),LEMON,5,3)
    gold.oval(Vector3(.32,-.19,.381),Vector3(.726,.687,.652),REED,6,4)
    lumps=_many(gold,"Ore",9)
    var sparkle:=Tin.new()
    sparkle.star(O,1.,Tin.LIGHT,4,.052)
    light=_many(sparkle,"Flecks",9)
    var foam:=Tin.new()
    foam.oval(O,Vector3(1.,1.123,.958),QUARTZ,7,4)
    splash=_many(foam,"Spray",31)
    # Panning table at the foot of the sluice.
    var end:=SAND+Z*2.543
    g.rod(end,end+Y*.523,1.238,JADE,16,1.363)
    g.rod(end+Y*.477,end+Y*.594,1.4,Tin.WOOD,16)
    g.rod(end+Y*.592,end+Y*.635,1.295,QUARTZ,16)
    for i in 6:
        var pt:=Vector3(-1.728+i*1.24,.0,3.816)
        g.block(pt+Y*.448,Vector3(.123,.926,.127),Tin.WOOD)
        g.block(pt+Y*.971,Vector3(.155,.119,.167),PAPER)
        if i<5:
            g.block(pt+Vector3(.62,.635,.0),Vector3(1.239,.165,.098),GOLD if i%2==0 else RUST)
    var basket:=Tin.new()
    basket.rod(-Y*.238,O,.553,IRON,14,.728)
    basket.rod(-Y*.013,Y*.052,.738,DUSK,14)
    basket.rod(Y*.039,Y*.057,.645,QUARTZ,14)
    for j in 7:
        basket.oval(Vector3(.36*cos(j*2.456),.048,.356*sin(j*2.456)),Vector3(.153,.125,.184),GOLD,6,4)
    for s:float in [-1.,1.]:
        var grip:=Vector3(1.471,.307,s*.277)
        basket.rod(Vector3(.593,.0,s*.301),grip,.061,BARK)
        basket.rod(grip-X*.103,grip+X*.153,.072,GOLD)
    tub=basket.fit(lot,"Pan",end+Y*.729)

func _shift(t:float)->void:
    var phase:=fposmod(t,6.17)
    var open:=smoothstep(.577,2.427,phase)*(1.-smoothstep(3.51,5.562,phase))
    if cage.has("node"):
        Motion.pose(cage.node,town.db.assets[1232],"Cage",3.136*open)
        Motion.pose(cage.node,town.db.assets[1232],"Gate",1.69+86.*(1.-smoothstep(.0,.056,open)))
    for k in miners.size():
        miners[k].position.y=DROP.y+.397+open*3.136
        miners[k].mood="Grin" if open>.5 else "Smile"
    if conveyor.has("node"):
        var spin:=-rad_to_deg(fposmod(SPEED*t,2.*LENGTH+TAU*.259)/.259)
        conveyor.machines.pose(conveyor.node,"FeedRoller0",spin)
        conveyor.machines.pose(conveyor.node,"FeedRoller1",spin)
    var show:=1.-smoothstep(.086,1.214,t-horn)
    var lean:=Basis(X,.253)
    var turn:=Basis(Y,ROLLER)
    var frame:=turn*lean
    var drum:=BELT+Y*1.767
    for i in lumps.instance_count:
        var step:=fposmod(t*SPEED+(.786+2.*i)*STRAP,STRAP*18.)
        var to:=minf(step,LENGTH)
        var pos:=drum+frame*Vector3(.283*sin(i*2.45),.557,LENGTH*.5-to)
        var free:=maxf(.0,(step-LENGTH)/SPEED)
        var to_y:=.0
        if free>.0:
            pos+=Vector3(SPEED*cos(.253),SPEED*sin(.253)-4.905*free,-.209)*free
            to_y=TAU*.897*free
        var tint:=smoothstep(.0,.23,step)*(1.-smoothstep(.303,.62,free))
        var size:float=(.296+.051*(i%3))*tint
        var roll:=frame*Basis(Y,i*1.632)
        lumps.set_instance_transform(i,Transform3D((Basis(Z,-to_y)*roll).scaled(Vector3.ONE*size),pos))
        var sun:=(.161+.218*show)*tint*pow(maxf(.0,sin(t*5.618+6.941*i)),5.)
        light.set_instance_transform(i,Transform3D(Basis(Z,t*1.663).scaled(Vector3.ONE*sun),pos+Vector3(.14,size+.149,.129)))
    if sluice.has("node"):Motion.pose(sluice.node,town.db.assets[999],"Gate",.089+.043*cos(3.839*t))
    for i in splash.instance_count:
        var v:=fposmod(1.164*t+i*.1834,1.)
        var pos:=SAND+Vector3(.471*cos(i*1.839),1.29+v*(.447-1.324*v),1.876+v*.932)
        var r:float=(.076+.037*(i%3))*sin(v*PI)
        splash.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),pos))
    tub.position.x=SAND.x+.176*cos(2.771*t)
    tub.position.y=.858+.051*sin(2.771*t)
    tub.rotation.x=-.124+.176*sin(t*4.216)
    tub.rotation.z=.079+.082*sin(2.771*t)
    for i in 2:
        var handle:=Vector3(1.471,.307,.277 if i else -.277)
        var here:=inspector.transform.affine_inverse()*(tub.transform*handle)
        inspector.reach("_R" if i else "_L",here)
    inspector.mood="Grin" if show>.11 else "Smile"

const DIG:=Vector3(-3.337,.0,-2.483)
const DRILL:=Vector3(.913,.0,2.257)
const BONE:=Color("ffe6b6")
const ROCK:=Color("763f3e")
var stones:Dictionary
var digger:Actor
var bit:Node3D
var flap:Node3D
var chips:MultiMesh
var visitors:Array[Node3D]=[]
var perch:Array[Vector3]=[]

func _joint(a:Vector3,b:Vector3,size:float)->void:
    g.rod(a,b,size,BONE,7,size*.762)
    g.bulb(a,size*1.38,CHALK)
    g.bulb(b,size*1.166,BONE)

func _museum()->void:
    # A complete fossil still in situ, rib by rib. The jaw is set
    # into a hinge so the research party can demonstrate the bite.
    var panel:=DIG+Vector3(.0,2.687,1.351)
    g.block(panel,Vector3(9.369,4.557,.27),ROCK)
    g.block(panel+Z*.121,Vector3(9.266,4.486,.126),Color("995742"))
    g.pose=Transform3D(Basis.IDENTITY,panel+Z*.286)
    var pelvis:=Vector3(-1.288,.219,.0)
    var prev:=pelvis
    for i in 11:
        var s:=(i+1)/11.
        var point:=pelvis+Vector3(-2.996*s,.393*sin(5.711*s)+.71*pow(s,2),.0)
        var r:=.125-.074*s
        _joint(prev,point,r)
        g.rod(point,point+Vector3(-.105,.375-.229*s,.0),r*.832,BONE,5,.022)
        prev=point
    for s:float in [-1.,1.]:
        var hip:=pelvis+Vector3(-.265*s,.0,s*.054)
        var knee:=hip+Vector3(.778*s,-.863,.0)
        var ankle:=knee+Vector3(-.464,-.629,.0)
        _joint(hip,knee,.163)
        _joint(knee,ankle,.123)
        _joint(ankle,ankle-Y*.394+X*.094,.078)
        for j in 3:
            var toe:=ankle-Y*.436+X*.092
            _joint(toe,toe+Vector3(.551-.087*j,.038*j-.056,.062*j),.059)
    prev=pelvis
    for i in 9:
        var s:=(i+1)/9.
        var p:=pelvis+Vector3(s*2.896,.242*sin(s*PI*1.32)+.827*s,.0)
        _joint(prev,p,.123)
        g.rod(p,p+Y*(.212+.179*sin(PI*s)),.084,CHALK,7,.031)
        if i<7:
            var length0:=.914+.259*sin(.669*i)
            var point:=p+Vector3(-.113,-length0*.71,.0)
            g.rod(p,point,.069,BONE,6)
            g.rod(point,point+Vector3(.197,-length0*.29,.0),.071,BONE,6,.037)
        prev=p
    var elbow:=prev-Vector3(.124,.621,.0)
    var wrist:=elbow+Vector3(.454,.024,.0)
    _joint(prev,elbow,.099)
    _joint(elbow,wrist,.067)
    for i in 2:g.rod(wrist,wrist+Vector3(.19,-.229*i,.0),.061,BONE,5,.023)
    var face:=Vector3(2.442,.938,.012)
    g.oval(face,Vector3(.789,.822,.172),BONE,13,7,Basis(Z,.419))
    g.oval(face+Vector3(1.006,-.16,.0),Vector3(1.036,.495,.153),BONE,14,6,Basis(Z,-.091))
    g.oval(face+Vector3(.029,.084,.158),Vector3(.387,.473,.073),ROCK,10,5,Basis(Z,-.32))
    g.bulb(face+Vector3(1.714,-.131,.149),.122,ROCK)
    var hinge:=face+Vector3(-.071,-.548,.075)
    var jaw:=Tin.new()
    jaw.oval(Vector3(1.041,-.426,.0),Vector3(1.211,.199,.123),BONE,12,6)
    jaw.rod(O,Vector3(.487,-.462,.0),.149,CHALK)
    for n in 7:
        var tip:=hinge+X*(.582+.216*n)-Y*.035
        g.rod(tip+Y*.113,tip-Y*.185,.077,BONE,5,.015)
        jaw.rod(tip-hinge-Y*.341,tip-hinge-Y*.158,.069,CHALK,5,.018)
    flap=jaw.fit(lot,"Bite",g.pose*hinge)
    g.pose=Transform3D.IDENTITY

func _dig()->void:
    path(-.934,1.383)
    anchor(708,DIG,1.687)
    stones=put(1240,5.302,-1.581,1.062,-.493,-.336)
    stones.driven=true
    put(811,8.164,-3.822,.946,-1.277,.537)
    put(819,-6.993,2.216,1.145,-.513,.457)
    put(839,5.387,2.947,.881,-.689,-.261)
    put(865,-8.571,3.913,.83,.0,.289)
    _museum()
    # Frame the find with the red sandstone still showing at the edges.
    for j in 8:
        var pin:=DIG+Vector3((j%4-1.5)*2.965,.689 if j<4 else 4.716,1.568)
        g.rod(pin-Z*.082,pin+Z*.163,.076,REED,6)
        g.rod(pin+Z*.153,pin+Z*.19,.03,DUSK,6)
    extra(442,3.321,3.814,1.134,.0,.076)
    var lead:=[Vector3(3.58,.447,4.235),Vector3(3.667,.071,4.562),Vector3(3.321,.051,4.794),
        Vector3(2.43,.066,4.562),Vector3(1.761,.088,3.583),Vector3(1.551,.121,2.524),
        Vector3(1.429,.346,2.277),Vector3(1.223,.777,2.227),Vector3(.967,.784,2.251)]
    for k in lead.size()-1:g.rod(lead[k],lead[k+1],.042,DUSK,6)
    _pear(Vector3(-9.081,.0,-.761),1.462)
    _pear(Vector3(8.752,.0,.116),1.147,-1.)
    var foreman:=helper(1107,-2.489,2.331,-.916,"lookout",.0,1.177)
    foreman.reach("_R",Vector3(.22,1.321,.317))
    crate(Vector3(-3.871,.0,2.463),.973,JADE)
    var p:=Vector3(-3.788,1.308,2.437)
    g.oval(p,Vector3(.398,.49,.422),BONE,12,6,Basis(Z,-.326))
    for k in 8:
        var a:=k*TAU/8.
        g.oval(p+Vector3(.364*cos(a),.084*cos(3.*a),.396*sin(a)),Vector3(.091,.073,.071),JADE)
    # The geologist works around the ammonites with a pneumatic drill.
    digger=helper(1103,DRILL.x,DRILL.z-.526,.0,"hold",.0,1.289)
    staff[-1].call=""
    var air:=Tin.new()
    air.rod(O,Y*.559,.063,IRON)
    air.rod(Y*.474,Y*1.033,.184,JADE,10,.245)
    air.rod(Y*.844,Y*1.165,.215,GOLD,10)
    air.rod(Y*1.093+X*.434,Y*1.093-X*.434,.065,DUSK)
    air.rod(Y*.55,Y*.616,.203,DUSK)
    bit=air.fit(lot,"QuarryDrill",DRILL)
    var stone:=Tin.new()
    stone.oval(O,Vector3(.924,.631,1.),REED,6,4)
    chips=_many(stone,"Gravel",22)
    for i in 3:
        var at:=DIG+Vector3(1.212+1.291*i,5.342,.56)
        perch.append(at)
        visitors.append(animal(1060,at,.334*(i-1),2.081))

func _roll(t:float)->void:
    var u:=fposmod(t,4.446)
    var active:=smoothstep(.0,.527,u)*(1.-smoothstep(2.641,2.827,u))
    var surprise:=1.-smoothstep(.147,.813,t-horn)
    var impact:=absf(sin(t*24.156))
    bit.position.y=.084*(impact+.147)*active
    bit.rotation.z=.032*sin(t*17.2)
    for k in 2:
        var h:=bit.transform*Vector3(.347 if k else -.347,1.093,.0)
        digger.reach("_R" if k else "_L",digger.transform.affine_inverse()*h)
    digger.mood="Gasp" if u>2.49 and u<3.521 else "Smile"
    var yawn:=smoothstep(1.463,2.32,u)*(1.-smoothstep(2.447,2.611,u))
    flap.rotation.z=-.086-.121*sin(t*13.6)*active-.52*yawn-.205*surprise
    for k in 3:
        var age0:=u-2.434-.131*k
        var v:=clampf(age0/.843,.0,1.)
        var pop:=4.*v*(1.-v)
        var flight:=minf(1.,pop+surprise)
        var bird:=visitors[k]
        bird.position=perch[k]+Vector3(.451*sin(11.*t),1.171+.114*k,.631)*flight
        town.wildlife.flight(bird,flight,fposmod(t*3.817+.173*k,1.))
        if stones.has("node"):
            Motion.pose(stones.node,town.db.assets[1240],"Slide"+str(k),pop*(.36+.147*k)+active*.037*impact)
    for k in chips.instance_count:
        var a:=fposmod(t*1.976+.447*k,1.)
        var r:float=active*(.051+.028*(k%3))*sin(a*PI)
        var pos:=DRILL+Vector3(1.281*cos(k*5.21),(.66+.338*(k%4))*(1.-a),1.242*sin(k*5.21))*a
        chips.set_instance_transform(k,Transform3D(Basis(X,k+7.5*a).scaled(Vector3.ONE*r),pos))

## The little jewelled wind vane turns the hare's legs and sets the
## stars in sequence. The mason's apprentice has to chase that last bulb.
const Chart:=preload("res://play/starchart.gd")
const SHOP:=Vector3(-2.386,3.196,-.447)
const NIGHT:=Color("223461")
const AURORA:=Color("73dbbd")
const JEWEL:=Color(.308,.899,.906,.33)
const BLADE:=Color("be433f")
var rabbit:Node3D
var paws:Array[Node3D]=[]
var ears:Array[Node3D]=[]
var gleams:Array[Node3D]=[]
var vane:Node3D
var painter:Actor
var brush:Node3D

func _sign()->void:
    dye=Color("b67951")
    path(3.163,1.581)
    put(709,4.392,-2.873,1.303,.0,-.151)
    put(710,-3.879,-3.123,1.394,.0,.06)
    bench(5.613,1.671,5.038,1.933,.982,JADE)
    put(127,4.818,2.314,1.237,.989,.079)
    put(128,6.902,2.217,1.087,.989,-.14)
    put(126,6.378,1.13,1.591,.989,.147)
    put(131,5.951,1.682,1.298,.982)
    for i in 3:
        var p:=Vector3(5.819+i*.849,.0,.331)
        g.rod(p,p+Y*(.976+.222*i),.212,BARK)
        g.rod(p+Y*(.867+.222*i),p+Y*(1.113+.222*i),.254,[CHALK,GOLD,JADE][i])
    helper(1093,6.713,3.339,-.934,"clap",.0,1.153)
    _pear(Vector3(8.138,.0,-.862),1.066)
    _pear(Vector3(-7.277,.0,2.006),1.409,-1.)
    for side:float in [-1.,1.]:
        var foot:=Vector3(SHOP.x+side*3.316,.0,SHOP.z-.738)
        g.block(foot+Y*2.383,Vector3(.434,4.784,.586),RUST)
        g.block(foot+Y*.384,Vector3(.648,.791,.817),DUSK)
        g.rod(foot-Z*1.131,foot+Y*2.842,.167,Tin.WOOD)
    # Like the observatory chart, this is made from six jewels, with a
    # silhouette to suggest what to look for in the night sky.
    g.block(SHOP-Z*.451,Vector3(8.716,4.828,.273),RUST)
    g.block(SHOP-Z*.253,Vector3(8.467,4.614,.174),NIGHT)
    for k in 2:
        var s:=1. if k else -1.
        g.block(SHOP+Vector3(.0,2.429*s,-.213),Vector3(9.239,.197,.514),JADE)
        g.block(SHOP+Vector3(.0,2.271*s,-.162),Vector3(8.472,.079,.14),GOLD)
        g.block(SHOP+Vector3(4.314*s,.0,-.218),Vector3(.174,4.769,.449),BLADE)
        for i in 13:
            var pt:=SHOP+Vector3((i-6)*.685,2.431*s,.067)
            g.bulb(pt,.083,LEMON if i%2==0 else PINK)
    # Crescent, cut from one piece of yellow board.
    var moon:=PackedVector2Array()
    for j in 26:
        var a:=1.188+j*(TAU-2.376)/25.
        moon.append(Vector2(cos(a),sin(a)))
    for j in range(1,20):
        var s:=j/20.
        moon.append(Vector2(cos(1.188)-.724*sin(PI*s),sin(1.188)*(2.*s-1.)))
    g.cut(moon,SHOP+Vector3(-2.623,.21,-.066),1.955,.092,GOLD,RUST)
    var paper:=Tin.new()
    paper.oval(O,Vector3(1.318,.736,.166),AURORA,14,8,Basis(Z,.179))
    paper.oval(Vector3(-.124,-.218,.132),Vector3(.844,.441,.055),CHALK,12,6,Basis(Z,.164))
    paper.bulb(Vector3(-1.35,-.078,.032),.399,CHALK)
    paper.oval(Vector3(1.184,.452,.061),Vector3(.831,.701,.217),AURORA,14,8,Basis(Z,-.171))
    paper.oval(Vector3(1.784,.314,.116),Vector3(.415,.425,.237),CHALK,12,6)
    paper.bulb(Vector3(1.232,.617,.281),.178,DUSK)
    paper.bulb(Vector3(1.289,.653,.394),.079,Tin.WHITE)
    paper.bulb(Vector3(2.099,.41,.297),.14,BLADE)
    paper.oval(Vector3(1.243,.272,.307),Vector3(.236,.104,.057),PINK)
    for i in 3:
        var p:=Vector3(1.623,.278+i*.073,.36)
        paper.rod(p,p+Vector3(.84-.103*i,.144*i-.253,.0),.033,CHALK,5,.01)
    rabbit=paper.fit(lot,"MoonHare")
    for i in 2:
        var ear:=Tin.new()
        ear.oval(Y*.811,Vector3(.257,.996,.091),[JADE,AURORA][i],12,6)
        ear.oval(Y*.909+Z*.088,Vector3(.123,.669,.035),PINK,10,5)
        ear.bulb(O,.176,LEMON)
        ears.append(ear.fit(rabbit,"Ear",Vector3(1.048-.331*i,.89,.117-.267*i)))
    for i in 4:
        var leg:=Tin.new()
        var fore:=i>1
        var length0:=1.054 if fore else 1.397
        leg.oval(-Y*(length0*.5),Vector3(.214,length0*.607,.133),AURORA if i%2 else JADE,11,5)
        leg.oval(Vector3(.107,-length0,.0),Vector3(.313,.198,.144),CHALK,9,5)
        leg.rod(O,Z*.21,.121,GOLD)
        paws.append(leg.fit(rabbit,"Foot",Vector3(.781 if fore else -.84,-.273,.243 if i%2 else -.221)))
    # The sign carries a constellation as the shop's maker's mark.
    for k in Chart.PATH.size():
        var p:Vector3=Vector3(5.953,3.738,-.613)+Chart.PATH[k]*4.332
        var start:Vector3=Vector3(5.953,3.738,-.613)+Chart.PATH[Chart.LINKS[k]]*4.332
        if k:g.rod(p,start,.086,JADE)
        g.rod(p-Vector3(.0,p.y,.0),p,.056,IRON)
        g.star(p+Z*.055,.457,DUSK,4,.13)
        var jewel:=Tin.new()
        jewel.star(O,.419,LEMON,4,.141)
        jewel.star(Z*.091,.253,JEWEL,4,.073)
        gleams.append(jewel.fit(lot,"Bulb",p+Z*.139))
    # Slatted windmill, belt and a counterweight.
    var pin:=Vector3(2.446,5.679,-1.516)
    g.block(pin-Y*2.866,Vector3(.266,5.834,.279),BARK)
    var blades:=Tin.new()
    for i in 8:
        var dir:=Basis(Z,i*TAU/8.)
        blades.rod(O,dir.y*1.062,.059,DUSK)
        blades.block(dir.y*1.054,Vector3(.408,.863,.118),JADE if i%2 else CHALK,dir*Basis(Y,.336))
    blades.bulb(Z*.118,.243,BLADE)
    vane=blades.fit(lot,"Pinwheel",pin+Z*.266)
    painter=helper(1082,-.235,.744,-2.713,"hold",.0,1.213)
    staff[-1].call=""
    var stick:=Tin.new()
    stick.rod(O,Y*.79,.038,RUST)
    stick.rod(Y*.733,Y*.856,.107,IRON)
    stick.block(Y*.941,Vector3(.269,.241,.142),AURORA)
    brush=stick.fit(lot,"Brush")
    crate(Vector3(-2.782,.0,2.536),1.124,Tin.WOOD)
    for i in 3:
        var u:=Vector3(-2.824+.313*(i-1),1.064,2.366+.212*(i%2))
        g.rod(u,u+Y*.334,.172,IRON,12)
        g.rod(u+Y*.156,u+Y*.376,.176,[BLADE,AURORA,GOLD][i],12)
    helper(1113,-5.258,2.278,.803,"sway",.0,1.133)

func _polish(t:float)->void:
    var leap:=t*3.387
    var show:=1.-smoothstep(.293,1.003,t-horn)
    var rise:=.5-.5*cos(leap*2.)
    rabbit.position=SHOP+Vector3(.118+.71*sin(t*1.27),-.276+.245*rise+.187*show,.428)
    rabbit.rotation.z=.146*sin(leap*2.)-.011
    for i in 2:
        ears[i].rotation.z=.711+.46*i+.173*cos(leap*2.-.631*i)
    for i in 4:
        var reach:=-1. if i<2 else 1.
        paws[i].rotation.z=reach*(.646+.836*sin(leap+.931*(i%2)))
    var a:=fposmod(t*.327,1.)
    for i in gleams.size():
        var open:=a*7.-i
        gleams[i].visible=open>.0 or show>.11
        var r:=.959+.311*sin(clampf(open,.0,1.)*PI)+.124*show
        gleams[i].scale=Vector3.ONE*r
    vane.rotation.z=-t*1.435-.26*cos(2.537*t)
    var tip:=Vector3(-.724+.356*sin(t*.947),1.564+.277*absf(sin(t*4.214)),-.369)
    var base:=Vector3(-.548,1.371,.375)
    var dir:=(tip-base).normalized()
    brush.basis=Basis(Quaternion(Y,dir))
    brush.position=tip-dir*1.035
    painter.reach("_R",painter.transform.affine_inverse()*(brush.position+dir*.232))
