## Storm chasers. One cloud follows a yellow umbrella from the rain
## tunnel to the potting shed. It lags on the turns and waters the cacti.
extends "res://play/workshop.gd"
const SPANS:={"Storm chasers":Vector2(9.191,6.384)}
const TUNNEL:=Vector3(-5.827,.0,-1.368)
const HOUSE:=Vector3(3.817,.0,-2.641)
const MINT:=Color("9bdfbd")
const TURQ:=Color("338374")
const SUN:=Color("ffcf37")
const INK:=Color("333451")
const RUST:=Color("ae5135")
const ORANGE:=Color("f98d45")
const WHITE:=Color("fff6df")
const DARK:=Color("475a75")
const STORM:=Color("7482a5")
const GLINT:=Color(.517,.926,1.,.264)
const DROP:=Vector3(.204,.914,.264)
var fan:Dictionary
var tunnel:Dictionary
var runner:Actor
var brolly:Node3D
var cloud:Node3D
var drips:MultiMesh
var spray:MultiMesh
var opens:MultiMesh
var bolt:Node3D
var roses:Array[Vector3]=[]
var clap:=-10.

func dress()->void:
    dye=Color("826164")
    path(-1.612)
    tunnel=anchor(1496,TUNNEL,1.033)
    tunnel.attached=true
    tunnel.driven=true
    var shell:=HOUSE+Y*3.336
    house(HOUSE.x,HOUSE.z+2.631,7.343,5.257,2.792,TURQ,MINT)
    anchor(597,shell,.915)
    var front:=shell+Z*2.664-Y*3.336
    for i in 3:
        window(front+Vector3(i*1.616-2.548,1.622,.0),1.413,1.344,INK,i==0 or town.job.night)
    door(front+X*2.397,1.527,2.299,RUST,true)
    # Storm factory water tower. The rain drops on the house are tin signs.
    var tank:=Vector3(-1.496,.0,-2.08)
    for s:float in [-1.,1.]:
        for j:float in [-1.,1.]:
            var v:=Vector3(s,.0,j)
            g.rod(tank+v*.825,tank+Y*2.436+v*.668,.076,INK)
            g.rod(tank+v*.824,tank+Y*2.362+Vector3(s,.0,-j)*.669,.054,STORM)
    g.rod(tank+Y*2.063,tank+Y*3.726,1.097,Tin.BLUE,14)
    for j in 2:g.rod(tank+Y*(2.049+j*1.589),tank+Y*(2.206+j*1.589),1.128,GLINT,14)
    g.rod(tank+Y*3.743,tank+Y*4.467,1.223,INK,16,.136)
    g.bulb(tank+Y*4.492,.136,SUN)
    var drop:=PackedVector2Array([Vector2(.0,.789),Vector2(.424,.0),Vector2(.411,-.222),
        Vector2(.284,-.395),Vector2(.0,-.491),Vector2(-.284,-.395),Vector2(-.411,-.222),Vector2(-.424,.0)])
    g.cut(drop,tank+Y*2.828+Z*1.094,.872,.089,GLINT)
    g.block(front+Vector3(.0,2.772,.466),Vector3(7.411,.502,1.269),INK)
    g.block(front+Vector3(.0,2.492,.937),Vector3(7.442,.075,.378),MINT)
    for i in 8:
        var p:=front+Vector3(-3.037+i*.867,2.71,1.109)
        g.cut(drop,p,.361,.093,GLINT)
    fan=put(193,-1.111,.426,1.354,.0,-.342)
    fan.attached=true
    # Inspection checklist pinned to the shed wall.
    put(463,5.249,.234,1.33,1.037,.0)
    put(467,2.597,.731,1.702,.839,-.229)
    bench(2.529,.772,3.349,1.264,.825,DARK)
    put(194,6.813,1.407,1.104,.0,PI)
    g.block(Vector3(6.767,.445,.578),Vector3(2.618,.928,1.022),DARK)
    helper(1105,1.068,1.871,-.554,"worry")
    helper(1104,4.269,1.407,-.426,"laugh")
    for i in 11:
        var at:=Vector3(-7.931+i*1.583,.0,5.557)
        if absf(at.x+1.612)<1.32:continue
        _cactus(at,.906+.216*cos(i*4.677))
    _cloud()
    _umbrella()

func _cactus(at:Vector3,k:float)->void:
    g.rod(at,at+Y*.383,.213,RUST,8,.339)
    g.rod(at+Y*.314,at+Y*.419,.374,ORANGE,8)
    g.rod(at+Y*.423,at+Y*.433,.309,INK,8)
    var bud:=at+Y*.413
    var tip:=bud+Y*(k*.627)
    g.rod(bud,tip,.141,TURQ,8)
    g.bulb(tip,.143,TURQ)
    for s:float in [-1.,1.]:
        var corner:=bud+Vector3(s*.268,k*(.251+.076*s),.0)
        g.rod(corner-X*(s*.281),corner,.073,Tin.PINE,7)
        g.bulb(corner,.075,Tin.PINE)
        g.rod(corner,corner+Y*.159,.073,Tin.PINE,7)
        g.bulb(corner+Y*.164,.073,LIME)
    roses.append(tip+Y*.184)

func _cloud()->void:
    var m:=Tin.new()
    m.oval(O,Vector3(1.437,.611,.862),DARK)
    for j in 6:
        var u:=TAU*j/6.
        m.oval(Vector3(1.116*cos(u),.197+.092*sin(u*2.),.512*sin(u)),Vector3(.77,.6,.646),STORM)
    m.oval(Y*.619,Vector3(.987,.803,.994),STORM)
    for s:float in [-1.,1.]:
        var at:=Vector3(.379*s,.377,1.152)
        m.oval(at,Vector3(.183,.212,.099),WHITE)
        m.oval(at+Z*.074-X*.049,Vector3(.104,.149,.072),INK)
        m.bulb(at+Vector3(-.081,.067,.136),.037,GLINT)
        m.block(at+Y*.235,Vector3(.376,.071,.141),INK,Basis(Z,s*.47))
        for j in 2:
            m.oval(at+Vector3(s*(.281+.119*j),-.187,-.059),Vector3(.078,.051,.062),Tin.PINK)
    m.oval(Vector3(.0,.149,1.101),Vector3(.098,.113,.169),INK)
    cloud=m.fit(lot,"Squall")
    m=Tin.new()
    var points:=PackedVector2Array([Vector2(-.176,.0),Vector2(.316,.0),Vector2(.093,-.676),
        Vector2(.328,-.676),Vector2(-.351,-1.755),Vector2(-.118,-.794),Vector2(-.384,-.794)])
    m.cut(points,O,1.382,.126,Tin.LIGHT,SUN)
    bolt=m.fit(cloud,"Crash",Vector3(1.425,.0,.021))
    var drop:=Tin.new()
    drop.rod(-Y*.141,Y*.169,.039,GLINT,5,.019)
    drips=_many(drop,"Shower",43)
    spray=_many(drop,"Test",39)
    var d:=Tin.new()
    for i in 6:
        d.pose=Transform3D(Basis(X,-.347)*Basis(Z,i*TAU/6.),O)
        d.oval(Y*.184,Vector3(.118,.181,.079),Tin.PINK if i%2 else Tin.RED,7,4)
    d.pose=Transform3D.IDENTITY
    d.bulb(Z*.061,.133,SUN)
    opens=_many(d,"DesertRose",roses.size())

func _umbrella()->void:
    runner=helper(1107,.0,3.416,.0,"walk",.0,1.184)
    staff[-1].call=""
    runner.reach("_R",DROP)
    var m:=Tin.new()
    m.rod(-Y*.174,Y*.566,.034,INK)
    m.rod(-Y*.172,Y*.126,.059,RUST)
    m.bulb(-Y*.171,.074,INK)
    # Sewn from ten panels. The high point lies a little to one
    # side of the grip so the walker gets the benefit of the shade.
    var cap:=Y*1.382-X*.177-Z*.16
    m.rod(Y*.316,cap,.041,INK)
    m.bulb(cap+Y*.033,.078,BEET)
    for i in 10:
        var turn:=Basis(Y,i*TAU/10.)
        var a:=turn*Z
        var b:=turn*Basis(Y,TAU/10.)*Z
        var mid:=(a+b)*.537
        for half:float in [-1.,1.]:
            var u:=a if half<0. else mid
            var v:=mid if half<0. else b
            var p:=cap+u*.607-Y*.146
            var q:=cap+v*.607-Y*.146
            var s:=cap+u*.946-Y*(.357 if half<0. else .526)
            var t:=cap+v*.946-Y*(.526 if half<0. else .357)
            var color:=SUN if i%2 else ORANGE
            m.panel(cap,p,q,cap+Y*.002,BEET)
            m.panel(cap,q,p,cap+Y*.002,color)
            m.panel(p,s,t,q,BEET)
            m.panel(q,t,s,p,color)
            m.rod(s,t,.018,WHITE,5)
        m.rod(cap,a*.946+cap-Y*.357,.017,INK,5)
    brolly=m.fit(runner,"Umbrella",DROP)

const BEET:=Color("be3738")

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:clap=t
    var thunder:=1.-smoothstep(.194,.583,t-clap)
    var turn:=t*.487
    var rate:=cos(turn)
    var reach:=6.912
    var shade:=.04*sin(t*9.831)
    runner.position.x=reach*sin(turn)
    runner.basis=Basis(Y,1.479*tanh(rate*5.)).scaled(Vector3.ONE*1.184)
    runner.player.speed_scale=.281+1.742*absf(rate)
    runner.turn=Vector2(-.294*signf(rate),.287)
    runner.mood="Gasp" if thunder>.02 else "Worry"
    brolly.basis=Basis(X,.186*rate)*Basis(Z,shade-.264*thunder)
    var centre:=Vector3(reach*sin(turn-.14),4.727+.367*cos(2.807*t),3.742)
    cloud.transform=Transform3D(Basis(Z,.12*rate+.166*thunder*sin(t*21.138)),centre)
    bolt.visible=thunder>.01
    bolt.position.x=-1.449*signf(rate)
    bolt.scale=Vector3.ONE*(.819+.204*cos(26.143*t))
    if fan.has("node"):
        Motion.pose(fan.node,town.db.assets[193],"Rotor",523.*t)
    var sweep:=sin(t*1.933)*2.3
    if tunnel.has("node"):
        Motion.pose(tunnel.node,town.db.assets[1496],"Rinse",sweep/1.033)
    for i in 39:
        var p:=TUNNEL+Vector3(sin(i*1.825)*1.534,3.334*(1.-fposmod(2.753*t+i*.732,1.)),sweep+.216*cos(i))
        spray.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
    for i in 43:
        var elapsed:=fposmod(t*.981+i*.735,1.)
        var x:=sin(i*2.948)*1.741
        var z:=cos(i*1.782)*1.276
        var near:=Vector2(centre.x+x-runner.position.x,centre.z+z-runner.position.z)
        var roof:=near.length()<.924
        var point:=centre+Vector3(x,-.262,z)
        var y:=lerpf(centre.y-.367,2.241 if roof else .034,elapsed*(.817+.183*elapsed))
        point.y=y
        drips.set_instance_transform(i,Transform3D(Basis(Z,-.093*rate),point))
    for i in roses.size():
        # Their flowers follow the water, then fold as it moves away.
        var where:=roses[i]
        var wet:=reach*sin(turn-.319)
        var petals:=.18+.949*(1.-smoothstep(1.612,5.716,absf(wet-where.x)))
        var axis:=Basis(Z,.23*cos(t*3.12+i))
        opens.set_instance_transform(i,Transform3D(axis.scaled(Vector3.ONE*petals),where))
