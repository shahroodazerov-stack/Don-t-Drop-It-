## A pulley serves both floors of the treehouse. Down the road the
## pancake cook has a lodger asleep on the fitter's clean bedroll.
extends "res://play/workshop.gd"
const SPANS:={"Tree house":Vector2(8.712,6.706),"Camp kitchen":Vector2(7.797,4.212)}
const FIR:=Color("144a46")
const BIRCH:=Color("efc58b")
const CEYLON:=Color("ca6941")
var squirrel:Node3D
var basket:Node3D
var chain:Node3D
var wheel:Node3D
var scuttle:Dictionary
var pan:Node3D
var batter:Node3D
var cook:Actor
var steam:MultiMesh
var bear:Node3D
var firelight:OmniLight3D

func dress() -> void:
    dye=Color("7f8053")
    if site.title=="Tree house":treehouse()
    else:camp()

func _bough(root:Vector3,step:Vector3,size:float,index:int) -> void:
    var tip:=root+step
    var elbow:=root+Vector3(.746*step.x,.191*step.y,.617*step.z)
    g.rod(root,elbow,size*.191,Tin.WOOD,8,size*.122)
    g.rod(elbow,tip,size*.133,BARK,7,size*.055)
    var skin:Color=[FIR,IVY,Color("496b48")][index%3]
    for i in 5:
        var turn:=Basis(Y,(i+.06)*TAU/5.)
        var p:=tip+turn*Z*(size*.902)+Y*(size*.193*sin(i*2.16))
        g.oval(p,Vector3(.841,.61,1.092)*size,skin.lightened(.061*(i%3)),8,5,turn*Basis(X,.297))
        g.oval(p+Y*size*.283,Vector3(.702,.506,.744)*size,skin.lightened(.142),8,5,turn)
    g.oval(tip+Y*.397*size,Vector3(1.225,.884,1.22)*size,LIME.darkened(.278),9,6)

func treehouse() -> void:
    var foot:=Vector3(-1.941,.0,-4.697)
    # Low roots bridge the gap under the balcony. No branch crosses the door.
    for i in 9:
        var away:=Basis(Y,i*TAU/9.)
        var v:=away*Z
        g.rod(foot+Y*2.736+v*.514,foot+v*.848,.423,_bark(i),7,.471)
        g.rod(foot+Y*.528+v*.742,foot+v*1.916,.481,_bark(i),6,.194)
    g.rod(foot,foot+Y*10.598,1.206,BARK,11,.557)
    _bough(foot+Y*6.427,Vector3(-2.965,1.786,1.039),1.561,1)
    _bough(foot+Y*8.997,Vector3(.585,1.822,.438),2.192,0)
    _bough(foot+Y*6.756,Vector3(3.472,1.486,.71),1.263,2)
    var perch:=Vector3(-1.076,.0,-2.941)
    put(397,perch.x,perch.z,1.228)
    var floor_y:=3.146
    anchor(618,Vector3(perch.x,.052,-1.086),.973)
    var front:=Vector3(-1.866,floor_y,-2.47)
    house(front.x,front.z,5.313,1.755,3.545,CEYLON,BIRCH,front.y)
    door(front+Vector3(.871,.0,.119),1.393,2.585,Tin.PINE,town.job.night)
    anchor(622,front+Vector3(-2.682,.008,.0),1.056)
    scuttle=anchor(609,front+Vector3(-1.245,.794,.08),.913)
    scuttle.attached=true
    g.block(front+Vector3(.0,3.656,-.571),Vector3(5.737,.336,2.719),FIR)
    for i in 15:
        g.block(front+Vector3((i-7.)*.381,3.831,-.595),Vector3(.35,.168,2.717),FIR.lightened(.049*(i%2)))
    for side:float in [-1.,1.]:
        var peg:=front+X*side*2.498
        g.rod(peg-Y*floor_y-Z*.224,peg,.152,BARK)
        g.rod(peg-Y*1.469-Z*.109,peg-X*side*1.238,.112,BARK)
    # A hoist hung between a forked beech and the big oak.
    var post:=Vector3(6.012,.0,-1.415)
    g.rod(post,post+Y*7.44,.614,_bark(1),10,.363)
    _bough(post+Y*5.28,Vector3(1.01,2.888,.638),1.267,0)
    g.rod(post+Y*4.26,Vector3(3.593,6.325,-1.285),.242,Tin.WOOD)
    g.rod(Vector3(-1.93,6.351,-1.286),Vector3(5.822,6.351,-1.286),.242,BARK)
    var runner:=Tin.new()
    runner.ring(O,.552,.09,.221,REED,17)
    for k in 3:runner.block(O,Vector3(1.023,.104,.105),BIRCH,Basis(Z,k*PI/3.))
    runner.bulb(Z*.191,.193,Tin.HONEY)
    wheel=runner.fit(lot,"Basket pulley",Vector3(3.916,6.376,-.931))
    g.rod(Vector3(3.425,.0,-.931),Vector3(3.425,6.384,-.931),.032,BIRCH,6)
    var rope:=Tin.new()
    rope.rod(O,-Y,.04,BIRCH,6)
    chain=rope.fit(lot,"Fall",Vector3(4.406,6.377,-.931))
    var tub:=Tin.new()
    tub.rod(O,Y*.66,.714,REED,14,.827)
    for i in 5:
        var y0:=.061+i*.142
        tub.rod(Y*y0,Y*(y0+.053),.755+.112*y0,BARK if i==0 or i==4 else BIRCH,14)
    for s:float in [-1.,1.]:
        tub.rod(X*s*.774+Y*.598,Y*1.849,.041,BIRCH,6)
    tub.heart(Z*.773+Y*.354,.217,Tin.RED)
    basket=tub.fit(lot,"Robin's basket")
    squirrel=animal(1034,O,.012,1.687)
    squirrel.reparent(basket,false)
    squirrel.position=Y*.638+Z*.087
    helper(1072,.471,-1.773,.671,"cheer",3.158,.91)
    # The slack end winds onto a spool at the foot of the tree.
    g.rod(Vector3(3.427,.071,-.935),Vector3(3.427,1.,-.935),.108,FIR)
    g.rod(Vector3(3.427,.595,-1.267),Vector3(3.427,.595,-.645),.32,REED,10)
    for j in 4:
        g.ring(Vector3(3.427,.595,-1.204+j*.142),.355,.064,.093,BIRCH,14)
    g.rod(Vector3(3.427,.601,-.626),Vector3(3.427,.601,-.423),.065,IRON)
    for side:float in [-1.,1.]:
        var at:=Vector3(-1.105+side*1.112,1.241,4.945)
        g.rod(at-Y*1.241,at,.084,REED)
        g.rod(at,at+Y*.317,.156,Tin.LIGHT,7)
        for edge:float in [-1.,1.]:
            g.rod(at+Y*.151+Y*.177*edge,at+Y*.181+Y*.177*edge,.223,IRON,8)
        g.rod(at+Y*.36,at+Y*.527,.271,FIR,8,.073)
    bench(-4.766,2.249,4.271,1.033,.96,FIR)
    put(436,-5.963,2.693,1.5,.961)
    put(426,-4.417,2.212,1.62,.975)
    g.block(Vector3(-4.769,1.004,2.242),Vector3(3.968,.091,.622),BIRCH)
    helper(1101,-3.562,1.206,.228,"polish")
    crate(Vector3(6.494,.0,1.918),1.347,FIR)
    g.rod(Vector3(5.413,.262,2.483),Vector3(4.372,.211,2.361),.199,BARK,8)
    path(perch.x,1.843,true)

func _bark(index:int) -> Color:
    return BARK.lightened(.053*(index%3))

func _climb(t:float,hail:bool) -> void:
    var lift:=sin(t*1.871)
    var y:=.221+3.716*smoothstep(-.91,.84,lift)
    var lean:=.083*sin(t*5.25)
    wheel.rotation.z=-(6.376-y)/.49
    var at:=chain.position
    var drop:=6.377-y-1.849
    chain.basis=Basis(Z,lean)*Basis.from_scale(Vector3(1.,drop,1.))
    basket.position=at-chain.basis.y-Basis(Z,lean*1.17)*Y*1.849
    basket.rotation.z=lean*1.17
    squirrel.rotation.y=.531*sin(t*2.091)
    town.wildlife.cycle(squirrel,fposmod(t*.762,1.))
    Motion.pose(scuttle.node,town.db.assets[609],"Scuttle",97. if hail else 68.*smoothstep(.08,.65,lift))

func camp() -> void:
    # The tarp is slung from two cedar poles. The kettle and the
    # frying pan are kept well outside it.
    dye=Color("977e57")
    var fir:=Color("286653")
    var canvas:=Color("da8e3d")
    var hearth:=Vector3(1.217,.0,1.533)
    var p:=Vector3(4.319,.0,-1.684)
    for edge:float in [-1.,1.]:
        var top:=p+Vector3(.0,3.876,edge*1.936)
        g.rod(top,p+Z*edge*1.936,.086,REED)
        for side:float in [-1.,1.]:
            var anchor0:=top+Vector3(side*2.767,-2.39,.0)
            g.rod(top,anchor0,.059,PAPER)
            g.rod(anchor0,p+Vector3(side*3.051,.06,edge*2.177),.024,BIRCH)
        if edge<.0:
            var apex:=PackedVector2Array([Vector2(-2.774,.0),Vector2(2.774,.0),Vector2(.0,2.411)])
            g.cut(apex,top-Y*2.395,1.,.144,Tin.WOOD)
            g.block(top-Y*3.112,Vector3(5.59,1.51,.1),fir)
    for side:float in [-1.,1.]:
        var top:=p+Y*3.874-Z*1.929
        var lip:=top+Vector3(side*2.765,-2.391,.0)
        g.panel(top,lip,lip+Z*3.861,top+Z*3.861,canvas)
        g.panel(top,top+Z*3.861,lip+Z*3.861,lip,canvas.darkened(.038))
        g.block(lip+Z*1.922-Y*.751,Vector3(.066,1.531,3.879),fir)
        g.block(lip+Z*1.922-Y*.235,Vector3(.091,.147,3.881),BIRCH)
        g.block(lip+Z*3.87-Y*.74,Vector3(.923,1.524,.087),fir)
    g.block(p+Y*.037,Vector3(5.763,.081,4.287),BIRCH)
    put(986,4.719,-.968,1.064,.096,.286)
    bear=animal(1021,Vector3(3.846,.093,-.726),.097,1.385)
    put(448,6.271,1.322,1.626,.017)
    put(1497,-5.128,-2.431,1.397)
    put(96,-2.596,-2.103,1.238)
    put(455,-.835,-2.816,1.152)
    put(452,-5.236,2.033,1.237,.0,.817)
    seated(1068,Vector3(-5.228,.578,2.019),.817,1.01)
    bench(-2.873,2.485,2.619,1.221,1.027,FIR)
    put(434,-3.629,2.476,1.277,1.035)
    for j in 6:
        var point:=Vector3(-2.456,1.035+.077*j,2.603)
        g.rod(point,point+Y*.068,.454+.037*cos(j*11.13),BIRCH if j%2 else CEYLON,13)
    g.rod(Vector3(-2.436,1.508,2.598),Vector3(-2.436,1.513,2.598),.37,Color("9c4721"),12)
    g.block(Vector3(-2.434,1.572,2.599),Vector3(.262,.105,.221),Tin.HONEY,Basis(Y,.621))
    for i in 9:
        var b:=Basis(Y,i*TAU/9.)
        g.oval(hearth+Y*.166+b*Z*.553,Vector3(.24,.199,.27),ROAD.lightened(.043*(i%3)),7,4,b)
    for i in 4:
        var end:=Basis(Y,i*PI/4.)*X*.392
        g.rod(hearth+Y*.19-end,hearth+Y*.352+end,.102,BARK,8)
        g.rod(hearth+Y*.19+end*.511,hearth+Y*(.741+.135*cos(i)),.142,Tin.HONEY,6,.038)
    for side:float in [-1.,1.]:
        var at:=hearth+X*.614*side
        g.rod(at,at+Y*.874,.043,IRON)
    for i in 5:
        var at:=hearth+Y*.857+Z*(i-2.)*.172
        g.rod(at-X*.611,at+X*.611,.039,IRON)
    var skillet:=Tin.new()
    skillet.rod(O,X*.69,.068,BARK)
    skillet.rod(X*.665,X*.665+Y*.146,.457,IRON,12,.536)
    pan=skillet.fit(lot,"Cast iron")
    var flip:=Tin.new()
    flip.rod(-Y*.076,Y*.062,.381,BIRCH,13,.392)
    flip.rod(-Y*.092,Y*.014,.343,CEYLON,13)
    for i in 8:
        flip.oval(Vector3(.207*sin(i*6.871),.067,.24*cos(i*1.393)),Vector3(.06,.031,.055),Color("654458"),6,3)
    batter=flip.fit(lot,"Blueberry pancake")
    cook=helper(1080,-.121,1.064,.894,"hold",.0,1.133)
    staff[-1].call=""
    var cloud:=Tin.new()
    cloud.oval(O,Vector3(.233,.279,.287),Color("e1c69b"),7,4)
    steam=_many(cloud,"Sizzle",5)
    firelight=OmniLight3D.new()
    firelight.position=hearth+Vector3(.091,1.117,.02)
    firelight.omni_range=5.436
    firelight.light_color=Color("ff9951")
    firelight.light_energy=.0
    lot.add_child(firelight)
    path(-.442,1.491)

func _flip(t:float,hail:bool) -> void:
    town.wildlife.sleep_cycle(bear,fposmod(t*.474,1.))
    var u:=fposmod(t*.563,1.)
    var flight:=clampf((u-.208)/.631,.0,1.)
    var on:=4.*flight*(1.-flight)
    var scoop:=smoothstep(.076,.223,u)*(1.-smoothstep(.243,.469,u))
    var rise:=maxf(.0,sin((u-.091)*TAU))
    var grip:=Vector3(.557-.238*rise,1.126-.183*cos(u*TAU),1.606)
    var turn:=Basis(Z,.548*scoop-.152*rise)
    pan.transform=Transform3D(turn,grip)
    cook.reach("_R",cook.transform.affine_inverse()*grip)
    cook.reach("_L",Vector3(-.328,1.221+.381*on,.223),.713)
    cook.turn=Vector2(.064,.178-.903*on)
    var from:=pan.transform*Vector3(.664,.224,.0)
    var target:=Vector3(1.157,1.322+2.541*on,1.608)
    batter.position=from.lerp(target,smoothstep(.0,.524,on))
    batter.rotation.z=turn.get_euler().z+PI*smoothstep(.012,.931,flight)
    if int(floor(t*.563))%2:batter.rotation.z+=PI
    for i in 5:
        var a:=fposmod(t*.936+.2*i,1.)
        var pos:=Vector3(1.728+.389*a+.18*sin(a*TAU),.617+1.895*a,1.578-.812*a)
        var size:=.02+.371*4.*a*(1.-a)
        steam.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),pos))
    if hail:
        Motion.pose(bear,town.db.assets[1021],"Head",5.96*cos(6.388*t))
        cook.mood="Grin"

func move(t:float,hail:bool,view:Vector3) -> void:
    if squirrel and scuttle.has("node"):_climb(t,hail)
    if cook:
        _flip(t,hail)
        firelight.light_energy=(2.186+.36*cos(t*12.)+.241*sin(17.1*t))*(1.-smoothstep(16.,44.,view.length()))
