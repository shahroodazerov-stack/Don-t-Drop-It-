## Frostcap's road crew. The overnight shift run avalanche drills
## across two snow caves. The day shift have a terrible aim.
extends "res://play/workshop.gd"
const SPANS:={"Snow works":Vector2(8.723,4.672),"Avalanche school":Vector2(9.05,4.942)}
const SNOW:=Color("fffceb")
const DRIFT:=Color("dbe9ed")
const SHADE:=Color("a5c7d5")
const FIR:=Color("1b4850")
const POPPY:=Color("db4133")
const SAFFRON:=Color("f6a624")
var spray:MultiMesh
var cheer:=-10.

func dress()->void:
    dye=Color("b4cdda")
    var powder:=Tin.new()
    powder.bulb(O,1.,SNOW)
    spray=_many(powder,"Powder",33)
    if site.title=="Snow works":_motor()
    else:_school()

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:cheer=t
    if site.title=="Snow works":_toss(t)
    else:_search(t)

func drift(x:float,z:float,across:float,height:float,deep:float)->void:
    var p:=Vector3(x,-.163,z)
    g.oval(p,Vector3(across,height+.163,deep),SHADE,12,6)
    g.oval(p+Y*(height*.239),Vector3(across*.932,height*.808+.163,deep*.93),DRIFT,12,6)
    g.oval(p+Y*(height*.396),Vector3(across*.841,height*.696+.163,deep*.81),SNOW,12,6)

func striped(p:Vector3,len0:float)->void:
    g.rod(p,p+Y*len0,.082,POPPY)
    for n in int(len0/.47):g.rod(p+Y*(.47*n+.069),p+Y*(.47*n+.25),.086,SNOW)
    g.bulb(p+Y*len0,.134,SAFFRON)

const MILL:=Vector3(-4.632,.91,.18)
const TARGET:=Vector3(3.517,.293,.387)
const SCALE:=1.156
const SNOWMAN:=1.418
var cutter:Dictionary
var man:Dictionary
var parts:Array[Node3D]=[]
var stop:Dictionary
var mechanic:Actor
var bystander:Actor
var cat:Node3D

func _motor()->void:
    stop=put(1250,.774,-3.154,.986,.0,-.016)
    stop.driven=true
    for i in 6:
        drift(-7.378+i*1.394,-3.416+.226*sin(2.851*i),1.858,.789+.452*cos(1.41*i),1.223)
    # The cab, bogies and pulley table sit under the orange rotary.
    cutter=anchor(1251,MILL,SCALE)
    cutter.driven=true
    var pivot:=MILL-Y*.557-Z*.139
    g.block(pivot+Y*.331,Vector3(4.372,.528,2.302),FIR)
    g.block(pivot+Y*.526,Vector3(4.412,.126,2.352),SAFFRON)
    for i in 2:
        var x:=pivot.x+(1.526 if i else -1.526)
        if i:put(44,x,pivot.z,1.068)
        else:extra(44,x,pivot.z,1.068)
    put(171,pivot.x,1.467,1.442,.315)
    var cab:=MILL-Z*1.548
    g.block(cab+Y*1.279,Vector3(3.466,3.926,1.846),FIR)
    g.block(cab+Y*1.842,Vector3(3.553,1.739,1.931),GLASS.lightened(.15))
    for side:float in [-1.,1.]:
        g.block(cab+X*(side*1.734)+Y*2.032,Vector3(.132,3.511,2.),SAFFRON)
    g.block(cab+Y*3.173,Vector3(3.881,.249,2.223),POPPY)
    g.block(cab+Y*3.387,Vector3(3.813,.239,2.166),SNOW)
    g.rod(cab+Y*3.451-X*1.137,cab+Y*4.148-X*1.137,.201,SAFFRON)
    g.bulb(cab+Y*4.123-X*1.137,.198,Tin.LIGHT)
    # The snowman's flourishes were cut loose in the kerbside model.
    # Rebuild his exact pose, including the rake of that top hat.
    put(161,TARGET.x,TARGET.z,SNOWMAN,.0)
    man=anchor(1466,TARGET,SNOWMAN)
    man.attached=true
    for i in 3:
        drift(6.363+.42*cos(4.*i),-1.358+i*1.763,1.495,.773+.38*sin(i*2.47),1.147)
    for s:float in [-1.,1.]:
        striped(Vector3(-4.632+s*2.534,.0,1.985),1.971)
    for i in 5:
        var a:=Vector3(-1.872+i*.599,.0,-2.478)
        g.rod(a,a+Y*1.016,.057,FIR)
        if i<4:
            g.block(a+Y*.759+X*.2995,Vector3(.599,.344,.123),POPPY if i%2 else SNOW)
    path(-.566,1.93)
    mechanic=helper(1093,-6.607,2.757,.902,"worry",.0,1.121)
    staff[-1].call="gasp"
    bystander=helper(1088,6.748,3.117,-.978,"laugh",.0,1.03)
    cat=animal(1059,Vector3(.073,.018,2.303),.686,1.783)

const POSE:=[
    [Vector3(-.086548,1.016951,-.052404),Quaternion(-.017949,-.059773,-.066999,.995799)],
    [Vector3(-.083154,1.937391,.137825),Quaternion(.15109,-.151948,.342682,.914687)],
    [Vector3(-.124964,2.3809,.085165),Quaternion(.43884,.228745,-.001049,.868962)],
    [Vector3(1.147955,1.929648,.258037),Quaternion(.672904,.164234,.163735,.702438)]
]
const PERIOD:=4.956
const FLIGHT:=.921
const DURATION:=1.033

func _toss(t:float)->void:
    if not cutter.has("node") or not man.has("node"):return
    if parts.is_empty():
        for id:String in ["Postman","Snowball","Hat","Letter"]:
            parts.append(man.node.find_child(id,true,false))
    var phase:=fposmod(t,PERIOD)
    var row:Dictionary=town.db.assets[1251]
    Motion.pose(cutter.node,row,"Cutter",t*316.-89.*sin(t*2.376))
    Motion.pose(cutter.node,row,"Chute",-2.-15.*smoothstep(1.063,2.436,phase)*(1.-smoothstep(3.326,PERIOD,phase)))
    if stop.has("node"):Motion.pose(stop.node,town.db.assets[1250],"SnowNet",-3.+2.65*sin(t*1.962))
    var launch:=MILL+Vector3(1.271,3.138,.023)*SCALE
    var hit:=TARGET+Vector3(-.342,1.905,.143)*SNOWMAN
    for j in spray.instance_count:
        var a:=phase-DURATION*j/spray.instance_count
        var u:=clampf(a/FLIGHT,.0,1.)
        var v:=Vector3(.0,.184*cos(3.83*j),.326*sin(1.393*j))
        var p:=launch.lerp(hit,u)+Y*(1.081*u*(1.-u)*4.)+v
        var r:float=.138+.037*(j%5)
        if a>FLIGHT:
            var bounce:=a-FLIGHT
            var dir:=Vector3(-2.547+4.119*sin(4.714*j),2.143*cos(j*4.201),3.124*sin(2.54*j))
            p+=(dir-Y*5.48*bounce)*bounce
            r*=1.-smoothstep(.529,.851,bounce)
        if a<.0:r=.0
        spray.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),p))
    var start:=phase-FLIGHT
    var kick:=clampf(start,0.,1.575)
    var tilt:=-.176*sin(kick*11.968)*exp(-1.998*kick)
    var buzz:=1.-smoothstep(.126,.663,t-cheer)
    for i in parts.size():
        var reset:Vector3=POSE[i][0]
        var aside:=Basis(Z,tilt)
        var travel:=Vector3.ZERO
        var spin:=Basis.IDENTITY
        if i>0:
            var jump:=clampf(start/[.0,1.16,1.659,1.29][i],.0,1.)
            var air:=4.*jump*(1.-jump)
            var a:Vector3=[O,Vector3(.693,1.041,.156),Vector3(1.346,1.738,-.031),Vector3(.54,1.13,.446)][i]
            travel=air*a
            var somersault:=float(i%2+1)*TAU*smoothstep(.0,1.,jump)
            spin=Basis(Z,-somersault)*Basis(X,.27*sin(10.*jump)*air)
        if i==2:travel+=Vector3(.0,.49*buzz,.068*buzz)
        parts[i].position=aside*reset+travel
        parts[i].basis=spin*aside*Basis(POSE[i][1].normalized())
    mechanic.mood="Gasp" if start>.0 and start<1.663 else "Smile"
    bystander.mood="Grin"
    town.wildlife.cycle(cat,fposmod(t*.871,1.))
    cat.rotation.y=.967-.921*sin(t*1.267)

const CAVE:=3.963
const STOP:=3.179
const LEGS:=3.283
const DASH:=1.464
const DOG:=2.038
var pups:Node3D
var test:Array[Actor]=[]
var peak:Dictionary
var paw:Node3D

func _school()->void:
    put(978,-4.769,-3.454,1.237,.0,.041)
    peak=put(1253,3.526,-2.842,.971,.366,-.036)
    peak.driven=true
    path(-1.724,1.267)
    # Wheeled rescue cot on the jack. The two striped rods can be
    # planted in the snow to mark a safe line from the road.
    extra(977,-7.304,-.653,1.173,.0,.334)
    var cot:=Vector3(-6.754,.675,2.858)
    put(170,cot.x,cot.z,1.467,cot.y)
    put(167,cot.x,cot.z,1.201,cot.y+.25)
    put(155,cot.x,cot.z,1.034)
    for s:float in [-1.,1.]:
        var base:=cot+Z*(s*.862)
        g.rod(base,base-X*1.724,.078,FIR)
        g.rod(base,base+X*1.724,.078,FIR)
        for end:float in [-1.,1.]:
            var from:=base-X*end*1.031
            var to:=from-Y*.366
            g.rod(from,to,.073,FIR)
            g.rod(to-Z*.143,to+Z*.143,.309,IRON,12)
            g.rod(to-Z*.151,to+Z*.151,.172,SAFFRON,10)
        striped(Vector3(cot.x+s*1.724,.0,cot.z-1.369),2.841)
    g.block(cot+Y*.32,Vector3(2.984,.298,1.731),POPPY)
    g.block(cot+Y*.524,Vector3(2.637,.158,1.271),DRIFT)
    g.block(cot+Y*.728-X*.916,Vector3(.719,.283,1.258),SNOW,Basis(Z,-.147))
    g.block(cot+Y*.743+X*.391,Vector3(1.267,.291,1.326),POPPY)
    _badge(cot+Vector3(.476,.773,.674),.216)
    # Waist-deep practice holes. The pair of instructors take it in
    # turns to hide. The pup can never remember which one came last.
    for i in 2:
        var s:=1. if i else -1.
        var x:=s*CAVE
        drift(x,-.022,2.391,1.36,1.598)
        for j in 4:
            drift(x+s*(1.521+.28*cos(j*2.331)),-1.48+j*.593,1.159,1.052+.368*cos(j*.972),.801)
        var p:=Vector3(x,1.46,.132)
        g.oval(p,Vector3(.736,.061,.503),SHADE)
        for j in 8:
            var at:=p+Vector3(.712*cos(j*TAU/8.),.0,.461*sin(j*TAU/8.))
            g.bulb(at,.168+.044*sin(3.713*j),SNOW)
        var a:=helper(1100 if i else 1099,x,.132,-s*.336,"cheer",.0,1.211)
        staff[-1].call=""
        test.append(a)
        striped(Vector3(x-s*1.898,.0,.488),2.412)
        var rod:=Vector3(x-s*1.898,2.011,.488)
        var board:=rod-X*(s*.512)
        g.block(board,Vector3(1.097,.841,.114),POPPY)
        _badge(board+Z*.068,.327)
    for i in 4:
        drift(7.333+.456*cos(i*2.117),-2.984+i*1.011,1.518,1.726-.193*i,1.247)
    helper(1091,6.857,1.931,-.839,"clap",.0,1.103)
    pups=animal(1058,O,.0,DOG)
    var disk:=Tin.new()
    disk.oval(O,Vector3(.584,.019,1.131),SHADE)
    paw=disk.fit(lot,"Trot")

func _badge(at:Vector3,r:float)->void:
    g.block(at,Vector3(r*.713,1.68*r,.042),SNOW)
    g.block(at+Z*.014,Vector3(1.68*r,r*.713,.037),SNOW)

func _search(t:float)->void:
    var r:=fposmod(t,LEGS)
    var to:=floori(t/LEGS)%2
    var s:=1. if to else -1.
    var step:=smoothstep(.0,DASH,r)
    var arrive:=r-DASH
    var scoop:=smoothstep(-.214,.064,arrive)*(1.-smoothstep(.551,.848,arrive))
    var pace:=sin(19.046*t)
    var stride:=TAU*4.*step
    var run:=sin(step*PI)
    var up:=clampf((arrive-.562)/.839,.0,1.)
    var leap:=4.*up*(1.-up)
    var urge:=1.-smoothstep(.0,.66,t-cheer)
    if peak.has("node"):Motion.pose(peak.node,town.db.assets[1253],"Lip",3.-3.*sin(3.42*t))
    for i in 2:
        var a:=test[i]
        var at:=arrive if to==i else arrive+LEGS
        var emerge:=smoothstep(.398,.822,at)*(1.-smoothstep(2.291,2.904,at))
        a.position.y=-1.017+emerge*(1.822+.046*sin(10.76*t))
        a.rotation.z=.141*sin(t*6.206-i)*emerge
        a.visible=a.visible and emerge>.021
        a.mood="Gasp" if emerge<.697 else "Grin"
    var gait:=minf(1.,run*2.)
    var yaw:=s*(lerpf(-2.612,1.084,smoothstep(-.285,.569,r))+1.521*smoothstep(.695,1.491,r))
    if r>LEGS-.285:yaw=s*lerpf(2.605,-1.084,smoothstep(LEGS-.285,LEGS+.569,r))
    var p:=Vector3(s*(step*2.-1.)*STOP,.021,2.569+.634*run)
    paw.position=p
    paw.rotation.y=yaw
    p.y+=leap*(.49+.353*urge)+gait*.066*(1.-cos(stride*2.))+.09*scoop
    var pitch:=.32*scoop-(.426+.14*urge)*leap+.092*cos(stride)*gait
    pups.transform=Transform3D((Basis(Y,yaw)*Basis(X,pitch)).scaled(Vector3.ONE*DOG),p)
    town.wildlife.cycle(pups,fposmod(t*1.82,1.))
    var row:Dictionary=town.db.assets[1058]
    Motion.pose(pups,row,"Tail",37.5*sin(t*16.3))
    # Four bounds between holes. Near and far feet land a beat
    # apart. Pop the forepaws up under the chest before touching down.
    for k in 2:
        var side:="_R" if k else "_L"
        var strike:=(1. if k else -1.)*pace
        var swing:=stride+.442*k
        var front:=gait*sin(swing)
        var back:=gait*sin(swing+2.526)
        var fold:=gait*maxf(.0,-cos(swing))
        var tuck:=gait*maxf(.0,-cos(swing+2.526))
        Motion.pose(pups,row,"Front"+side,34.*strike*scoop-42.*leap+38.*front)
        Motion.pose(pups,row,"Knee_Front"+side,21.*strike*scoop+56.*leap+42.*fold)
        Motion.pose(pups,row,"Ankle_Front"+side,-31.*strike*scoop-22.*leap-38.*front-29.*fold)
        Motion.pose(pups,row,"Back"+side,38.*back-19.*tuck)
        Motion.pose(pups,row,"Knee_Back"+side,44.*tuck)
        Motion.pose(pups,row,"Ankle_Back"+side,-38.*back-26.*tuck)
    for j in spray.instance_count:
        var u:=arrive-.027*(j%27)
        var radius:float=(.076+.035*(j%4))*smoothstep(.0,.069,u)*(1.-smoothstep(.356,.668,u))
        var dir:=Vector3(-s*2.114*cos(j*1.322),3.911+1.346*sin(j*2.41)-6.02*u,1.389*sin(j*6.6))
        var q:=Vector3(s*(STOP+.433),.285,1.736)+dir*clampf(u,.0,.668)
        spray.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*radius),q))
