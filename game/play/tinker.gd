## The night shift at the cutter shed, the sledge test bed and the
## station arch. A pair of red squirrels have taught themselves to drive.
extends "res://play/workshop.gd"
const SPANS:={
    "Snowed-in garage":Vector2(8.433,5.091),
    "Sledge doctor":Vector2(8.566,4.812),
    "Lost property":Vector2(9.492,5.216)
}
const RIME:=Color("cbdfea")
const SNOW:=Color("fffaf0")
const BRICK:=Color("a83434")
const FIR:=Color("133f48")
const EMERALD:=Color("118574")
const BLUE:=Color("368ea1")
const COAL:=Color("25323c")
const AMBER:=Color("f7a62a")
var clap:=-1.
var smoke:MultiMesh

func dress()->void:
    dye=Color("b3cbd0")
    match site.title:
        "Snowed-in garage":_garage()
        "Sledge doctor":_doctor()
        "Lost property":_station()

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:clap=t
    match site.title:
        "Snowed-in garage":_cat(t)
        "Sledge doctor":_weigh(t)
        "Lost property":_catch(t)

func _snow(at:Vector3,r:Vector3)->void:
    g.oval(at,r,RIME,10,6)
    g.oval(at+Y*(.297*r.y),r*Vector3(.921,.803,.933),SNOW,10,6)

func _flue(at:Vector3)->void:
    g.block(at+Y*.676,Vector3(.792,1.656,.722),BRICK)
    g.block(at+Y*1.413,Vector3(.972,.327,.922),FIR)
    g.block(at+Y*1.577,Vector3(.984,.164,.943),SNOW)
    g.rod(at+Y*1.65,at+Y*1.872,.286,COAL,10)
    var p:=Tin.new()
    p.oval(O,Vector3(.82,.686,.694),Color("dee5df"),8,5)
    smoke=_many(p,"Kindling",7)

func _woodsmoke(at:Vector3,t:float)->void:
    for k in 7:
        var a:=fposmod(t*.426+k/7.,1.)
        var size:=(.161+a*.486)*(1.-smoothstep(.612,1.,a))*smoothstep(.0,.08,a)
        var p:=at+Vector3(1.586*a*a+sin(a*11.6+.827*t)*.165,1.827+a*3.872,.329*a)
        smoke.set_instance_transform(k,Transform3D(Basis(Y,a).scaled(Vector3.ONE*size),p))

const CHIMNEY:=Vector3(4.559,4.059,-2.161)
const BAY:=Vector3(-2.785,.0,-.417)
var door0:Dictionary
var press:Dictionary
var tool:Dictionary
var locker:Dictionary
var tracks:Array[Node3D]=[]
var drivers:Array[Node3D]=[]
var plough:Node3D
var chassis:Node3D
var bucket:Node3D
var keeper:Actor
var chaff:MultiMesh

func _garage()->void:
    # Slats unroll along the back of the architrave. There is room
    # for the entire vehicle behind the threshold when shut.
    door0=anchor(401,BAY,1.121)
    door0.attached=true
    g.block(BAY+Vector3(.0,2.417,-4.194),Vector3(5.782,4.902,.274),BARK)
    for j in 4:
        var p:=BAY+Vector3(.0,1.917+.38*j,-4.031)
        g.block(p,Vector3(4.377,.237,.155),BULB)
    for s:float in [-1.,1.]:
        var edge:=BAY+X*(s*2.814)
        g.block(edge+Vector3(.0,2.33,-1.968),Vector3(.46,4.731,4.583),BRICK)
        g.block(edge+Y*2.354+Z*.283,Vector3(.414,4.708,.432),FIR)
        g.block(edge+Y*3.452+Z*.509,Vector3(.466,.875,.194),AMBER)
        g.block(edge+Y*3.477+Z*.622,Vector3(.365,.579,.122),Tin.LIGHT)
        g.block(edge+Y*.424+Z*.319,Vector3(.484,.881,.472),BARK)
        g.pose=Transform3D(Basis(Y,s*PI*.5),edge+X*(s*.247)-Z*2.063)
        window(Y*2.632,1.841,1.744,FIR,true)
        g.pose=Transform3D.IDENTITY
    g.block(BAY+Vector3(.0,4.592,-1.85),Vector3(6.181,.423,4.707),BRICK)
    g.block(BAY+Vector3(.0,4.894,-1.85),Vector3(6.359,.306,4.861),FIR)
    g.block(BAY+Vector3(.0,5.084,-1.85),Vector3(6.374,.196,4.883),SNOW)
    # Red gable with a brass snowflake cut into the barge board.
    var roof:=BAY+Vector3(.0,5.077,.613)
    var ridge:=roof+Y*1.524
    for i in 2:
        var s:float=1. if i else -1.
        var foot:=roof+X*(s*3.414)
        var end:=foot-Z*5.063
        g.panel(foot,roof,ridge,foot.lerp(ridge,.33),BRICK)
        g.panel(end,end-X*(s*3.414),ridge-Z*5.063,end.lerp(ridge-Z*5.063,.33),BRICK)
        var slope:=Basis(Z,-.419*s)
        g.block(foot.lerp(ridge,.5)-Z*2.38,Vector3(3.921,.245,5.287),FIR,slope)
        g.block(foot.lerp(ridge,.5)-Z*2.38+Y*.177,Vector3(3.953,.217,5.253),SNOW,slope)
    var seal:=roof+Y*.613+Z*.122
    g.rod(seal-Z*.157,seal+Z*.08,.676,AMBER,18)
    g.rod(seal+Z*.073,seal+Z*.098,.59,FIR,18)
    for n in 6:
        var dir:=Basis(Z,n*PI/3.)
        var a:=seal+Z*.12
        g.rod(a,a+dir.y*.481,.041,SNOW,6)
        for s:float in [-1.,1.]:
            g.rod(a+dir.y*.234,a+dir.y*.361+dir.x*(s*.14),.037,SNOW,6)
    house(3.182,-.817,5.976,3.189,4.129,EMERALD,FIR)
    g.block(Vector3(3.184,4.185,-2.439),Vector3(6.302,.266,3.731),SNOW)
    _flue(CHIMNEY)
    window(Vector3(4.469,2.486,-.801),1.614,1.773,PUTTY,true,true)
    bench(3.343,.222,5.419,1.647,1.078,BRICK)
    var base:=1.081
    press=put(443,1.451,.176,1.543,base,.181)
    press.attached=true
    tool=put(444,4.375,.313,1.582,base,-.172)
    tool.attached=true
    locker=put(414,2.056,-.371,1.622,2.787)
    locker.attached=true
    put(466,2.879,.52,1.626,base,.11)
    put(450,5.641,.137,1.398,base)
    put(442,5.918,2.491,1.341,.0,-.921)
    var grip:=Vector3(6.15,.993,2.037)
    var last_point:=grip
    for j in range(1,17):
        var a:=j/16.
        var p:=grip+Vector3(-.672*a,.53*sin(a*PI)+.68*a,-1.846*a)
        g.rod(last_point,p,.043,COAL)
        last_point=p
    keeper=helper(1066,3.37,1.638,2.306,"polish",.0,1.124)
    helper(1100,-6.881,2.872,.644,"gasp")
    for i in 4:
        _snow(Vector3(-7.157+.28*cos(i*2.48),.0,-3.474+i*1.487),Vector3(1.446,1.935-i*.321,1.423))
    for i in 5:
        _snow(Vector3(7.313-.49*cos(i*1.421),.0,-3.616+i*1.848),Vector3(1.556,1.783-.191*i,1.351))
    path(BAY.x,4.181)
    for side:float in [-1.,1.]:
        for j in 18:
            g.block(BAY+Vector3(1.141*side,.013,.248+j*.296),Vector3(.753,.034,.087),Color("86a7af"),Basis(Y,.162*side))
    _kit()

func _kit()->void:
    plough=Node3D.new()
    lot.add_child(plough)
    var frame:=Tin.new()
    frame.block(Y*.721,Vector3(2.283,.479,1.823),FIR)
    frame.block(Y*.938,Vector3(2.945,.27,1.916),AMBER)
    frame.block(Y*1.213,Vector3(2.59,.556,1.767),BRICK)
    frame.block(Y*1.472,Vector3(2.679,.094,1.83),AMBER)
    frame.block(Y*1.193+Z*.885,Vector3(.714,.419,.119),COAL)
    for i in 4:frame.rod(Vector3(-.243+.16*i,1.016,.951),Vector3(-.243+.16*i,1.362,.951),.025,IRON)
    for n in 2:
        var s:float=1. if n else -1.
        var wheel:=extra(44,BAY.x,-2.59,.966)
        wheel.reparent(plough,false)
        wheel.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.966),X*(1.141*s))
        tracks.append(wheel)
        var lamp:=Vector3(.866*s,1.27,.891)
        frame.rod(lamp,lamp+Z*.162,.219,FIR,12)
        frame.rod(lamp+Z*.139,lamp+Z*.196,.166,AMBER,12)
        frame.rod(lamp+Z*.197,lamp+Z*.23,.144,Tin.LIGHT,10)
        var pole:=Vector3(1.237*s,1.328,-.817)
        frame.rod(pole,pole+Y*1.242,.11,FIR)
        frame.rod(pole+Y*.992,pole+Y*1.274,.126,COAL)
        var pilot:=animal(1034,Vector3(.527*s,1.525,.056),-s*.134,1.577)
        pilot.reparent(plough,false)
        var hat:=Tin.new()
        hat.oval(Vector3(.0,.183,.023),Vector3(.16,.092,.17),AMBER,10,6)
        hat.rod(Vector3(.0,.16,.052),Vector3(.0,.182,.052),.179,AMBER,10)
        hat.rod(Vector3(.0,.206,.159),Vector3(.0,.206,.209),.062,COAL,8)
        hat.rod(Vector3(.0,.206,.209),Vector3(.0,.206,.219),.048,Tin.LIGHT,8)
        hat.fit(pilot.find_child("Head",true,false),"PitLamp")
        var tiller:=Vector3(.527*s,1.538,.438)
        frame.rod(tiller,tiller+Y*.361-Z*.126,.045,COAL)
        frame.rod(tiller+Y*.363-Z*.126-X*.177,tiller+Y*.363-Z*.126+X*.177,.066,EMERALD)
        drivers.append(pilot)
    chassis=frame.fit(plough,"Digger")
    var blade:=Tin.new()
    for s:float in [-1.,1.]:
        blade.rod(X*(s*.804),X*(s*.804)+Z*.941,.095,IRON)
    var a:=Z*.953
    blade.block(a,Vector3(3.455,.659,.109),EMERALD,Basis(X,.117))
    blade.block(a+Y*.331+Z*.04,Vector3(3.59,.135,.171),AMBER)
    blade.block(a-Y*.322-Z*.04,Vector3(3.519,.121,.16),FIR)
    for j in 7:
        blade.block(a+X*(j-3)*.489+Z*.064,Vector3(.213,.469,.061),SNOW,Basis(X,.117)*Basis(Z,-.481))
    bucket=blade.fit(plough,"Blade",Vector3(.0,.416,.743))
    var dust:=Tin.new()
    dust.oval(O,Vector3(1.,.892,1.424),SNOW,9,4)
    chaff=_many(dust,"Scrape",18)

func _cat(t:float)->void:
    var f:=fposmod(t,7.68)
    var open:=smoothstep(.0,1.194,f)*(1.-smoothstep(6.456,7.678,f))
    var out:=smoothstep(.838,2.629,f)*(1.-smoothstep(4.839,6.641,f))
    if door0.has("node"):Motion.pose(door0.node,town.db.assets[401],"Slats",3.521*open)
    var p:=BAY+Vector3(.0,.018,-2.207+out*4.886)
    plough.position=p
    plough.visible=open>.032
    var shove:=smoothstep(3.134,3.547,f)*(1.-smoothstep(4.671,5.391,f))
    var excited:=1.-smoothstep(.0,.976,t-clap)
    bucket.rotation.x=-.472*shove-.175*excited
    chassis.position.y=.018*cos(t*16.)
    for n in 2:
        var pilot:=drivers[n]
        var wheel:=tracks[n]
        var key:="Front_Sprocket"
        var spin:=rad_to_deg((4.886*out)/(.336*.966))
        Motion.pose(wheel,town.db.assets[44],key,spin)
        Motion.pose(wheel,town.db.assets[44],"Rear_Sprocket",spin)
        town.wildlife.cycle(pilot,fposmod(t*1.163+n*.221,1.))
        pilot.position.y=1.525+chassis.position.y+(.114+.246*excited)*shove*absf(sin(t*8.31-n))
        pilot.rotation.x=.161*sin(t*11.53+n)
        pilot.rotation.y=(.154+.368*sin(t*3.289))*(1. if n==0 else -1.)
    for k in chaff.instance_count:
        var u:=clampf((f-3.132-.014*(k%10))/.718,.0,1.)
        var s:float=1. if k%2 else -1.
        var v:=p+Vector3(s*(.796+.812*cos(k*1.531)+.868*u),.139+.096*cos(k*3.48)+.572*shove,1.95+.121*cos(k*2.131))
        v+=Vector3(.0,(1.812+.258*(k%5))*u*(1.-u),.854*u)
        var r:float=(.172+.045*(k%5))*(1.-smoothstep(.553,1.,u))*smoothstep(1.041,1.852,f)
        chaff.set_instance_transform(k,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),v))
    keeper.mood="Gasp" if shove>.341 else "Smile"
    if locker.has("node"):Motion.pose(locker.node,town.db.assets[414],"Door_0",-34.)
    if press.has("node"):
        Motion.pose(press.node,town.db.assets[443],"Lever",46.+28.*sin(t*2.56))
        Motion.pose(press.node,town.db.assets[443],"Chuck",t*651.)
    if tool.has("node"):
        Motion.pose(tool.node,town.db.assets[444],"Disc_L",t*317.)
        Motion.pose(tool.node,town.db.assets[444],"Disc_R",t*317.)
    _woodsmoke(CHIMNEY,t)

const ROT:=.937
const FOOT:=Vector3(-1.843,.0,.48)
const TREK:=1.634
const TEST:=1.496
const METER:=Vector3(2.761,3.791,-.783)
const DRUM:=Vector3(-5.482,.0,-2.463)
var lift:Dictionary
var skip:Dictionary
var sled:Node3D
var bench0:Node3D
var spring:Node3D
var needle:Node3D
var riders:Array[Actor]=[]
var doctor:Actor
var bits:MultiMesh

func _doctor()->void:
    dye=Color("92b2bc")
    path(2.863,2.139)
    # Salvaged iron is tipped into a low bin beside the anvil.
    skip=anchor(1228,DRUM,1.171,.103)
    skip.driven=true
    var steel:=Tin.new()
    steel.rod(-Y*.5,Y*.5,.736,COAL,6)
    steel.rod(-Y*.63,Y*.63,.389,IRON,8)
    bits=_many(steel,"Washers",16)
    var bin0:=Vector3(-5.132,.0,1.018)
    g.block(bin0+Y*.389,Vector3(3.69,.791,2.632),BARK)
    g.block(bin0+Y*.706,Vector3(3.891,.197,2.738),FIR)
    for i in 9:
        var pt:=bin0+Vector3((i%3-1)*.941,.794+.14*cos(i*2.71),(floori(i/3.)-1)*.704)
        g.oval(pt,Vector3(.732,.373,.592),IRON.darkened(.072*(i%4)),6,4,Basis(Z,.341*i))
        for n in 2:
            var v:=pt+Vector3(.243*cos((n+1)*i*4.165),.262,.267*sin(i*2.513+n*3.41))
            g.rod(v,v+Y*.243,.152,AMBER if i%4==n else COAL,6)
    for side:float in [-1.,1.]:
        g.block(bin0+Vector3(side*1.531,.476,1.309),Vector3(.188,.955,.227),REED)
    helper(1103,-7.341,2.334,.896,"hold")
    extra(970,-6.127,3.451,.973,.0,.319)
    lift=anchor(99,FOOT,TREK,ROT)
    lift.attached=true
    var box:=Tin.new()
    box.block(-Y*.104,Vector3(1.956,.197,3.833),FIR)
    box.block(-Y*.043,Vector3(1.998,.088,3.912),AMBER)
    for j in 7:box.block(Vector3(.0,-.017,1.514-j*.518),Vector3(2.083,.073,.155),BRICK)
    bench0=box.fit(lot,"Cradle")
    var coils:=Tin.new()
    for s:float in [-1.,1.]:
        for edge:float in [-1.,1.]:
            var at:=Vector3(s*.719,.0,edge*.672)
            var prev:=at+X*.183
            for k in range(1,29):
                var a:=k*TAU/7.
                var cur:=at+Vector3(.183*cos(a),k/28.,.183*sin(a))
                coils.rod(prev,cur,.044,BRICK,5)
                prev=cur
            coils.rod(at,at+Y,.108,COAL)
    spring=coils.fit(lot,"Springs")
    sled=extra(975,.0,.0,TEST)
    sled.reparent(lot,false)
    for n in 2:
        var child:=seated(1072 if n else 1108,O,ROT,1.053)
        riders.append(child)
    # The dial is visible over the sledge. A yellow pointer reads
    # the pressure on the springs as the lift drops.
    var at:=Vector3(METER.x,.0,METER.z)
    g.block(at+Y*1.614,Vector3(.481,3.268,.468),FIR)
    g.pose=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.827),METER*.173)
    g.rod(METER-Z*.253,METER+Z*.18,1.347,BRICK,24)
    g.rod(METER+Z*.178,METER+Z*.23,1.251,SNOW,24)
    for i in 13:
        var angle:=(i-6)*.321
        var dir:=Basis(Z,angle)
        var off:=dir.y*(.941 if i%3==0 else 1.016)
        g.block(METER+off+Z*.25,Vector3(.123,.416 if i%3==0 else .269,.059),BRICK if i<3 else FIR,dir)
    g.bulb(METER+Z*.294,.23,COAL)
    g.pose=Transform3D.IDENTITY
    var arrow:=Tin.new()
    arrow.rod(Y*(-.251),Y*.982,.114,Tin.RED,7,.058)
    arrow.bulb(-Y*.168,.138,AMBER)
    needle=arrow.fit(lot,"OilPressure",METER+Z*.268)
    needle.scale=Vector3.ONE*.826
    # Open bench and a small heated room for fitting the runners.
    house(5.889,-1.497,4.594,2.893,3.92,BARK,REED)
    g.block(Vector3(5.901,4.042,-2.918),Vector3(5.13,.347,3.443),SNOW)
    window(Vector3(6.537,2.508,-1.49),1.717,1.531,EMERALD,true,true)
    door(Vector3(4.513,.0,-1.492),1.253,2.764,BRICK)
    bench(5.819,.884,4.613,1.483,1.133,EMERALD)
    put(49,6.547,1.238,1.113,1.139,.092)
    put(50,7.197,.413,1.132,1.139,-.233)
    put(52,3.945,.798,1.422,1.139,.22)
    put(53,4.898,1.113,1.133,1.139,.0)
    put(54,5.494,.565,1.087,.241,.0)
    g.block(Vector3(5.511,.175,.719),Vector3(3.873,.131,1.238),BARK)
    doctor=helper(1091,3.874,2.551,-1.427,"worry",.0,1.223)
    helper(1066,7.247,2.335,-.902,"clap")
    for j in 3:_snow(Vector3(7.872,.0,-3.588+j*1.232),Vector3(1.203,1.931-.524*j,1.107))


func _weigh(t:float)->void:
    var f:=fposmod(t,3.119)
    var floor0:=smoothstep(.0,1.423,f)*(1.-smoothstep(1.743,2.228,f))
    var land:=f-2.176
    var bounce:=maxf(land,.0)
    var excited:=1.-smoothstep(.163,.671,t-clap)
    var sway:=.48-.282*sin(19.138*bounce)*exp(-4.264*bounce)
    var stretch:=sway+.244*excited+.066*sin(3.713*t)
    if lift.has("node"):Motion.pose(lift.node,town.db.assets[99],"Lift",floor0*.982)
    var plate:=FOOT+Basis(Y,ROT)*Vector3(.0,.174+.982*floor0,.966)*TREK
    spring.transform=Transform3D(Basis(Y,ROT).scaled_local(Vector3(1.,stretch,1.)),plate)
    var y:=plate+Y*(stretch+.205)
    bench0.transform=Transform3D(Basis(Y,ROT),y)
    sled.transform=Transform3D(Basis(Y,ROT).scaled(Vector3.ONE*TEST),y+Y*.011)
    var height:=clampf((f-1.763)/1.093,.0,1.)
    var gasp:=4.*height*(1.-height)
    needle.rotation.z=1.463-1.219*floor0-3.071*gasp-1.613*(.449-stretch)
    for k in 2:
        var child:=riders[k]
        var at:=Vector3(.0,.537,(.37 if k==0 else -.45))*TEST
        at.y+=(.331-.097*k)*gasp
        child.position=y+Basis(Y,ROT)*at-Y*.458
        child.mood="Gasp" if gasp>.367 else "Grin"
        child.reach("_L",Vector3(-.324,.696+.839*gasp,.264))
        child.reach("_R",Vector3(.324,.716+.827*gasp,.219))
    doctor.mood="Gasp" if gasp>.665 else "Smile"
    if skip.has("node"):
        var turn:=smoothstep(.079,.942,f)*(1.-smoothstep(1.953,3.069,f))
        Motion.pose(skip.node,town.db.assets[1228],"Skip",turn*84.)
    for k in bits.instance_count:
        var u:=clampf((f-.669-.061*k)/.561,.0,1.)
        var v:=DRUM+Vector3(.359+.771*sin(k*6.94),1.669+.471*sin(k*.319),1.991)
        v+=Vector3(.14*cos(k)*u,.663*u-1.937*u*u,1.334*u)
        var r:float=(.146+.056*(k%3))*smoothstep(.0,.157,u)*(1.-smoothstep(.776,1.,u))
        bits.set_instance_transform(k,Transform3D(Basis(Z,k*2.674+u*6.424).scaled(Vector3.ONE*r),v))

## Nobody ever claims the gloves. The stag has some use for them.
const STAG:=Vector3(-.673,.006,1.863)
const RUN:=Vector3(4.842,.0,2.698)
const HAT:=Vector3(.197,.862,-.094)
const OFFICE:=Vector3(4.662,.0,-2.435)
var deer:Node3D
var hat:Node3D
var gloves:Array[Node3D]=[]
var raccoon:Node3D
var passenger:Node3D
var inspector:Actor
var hands:Array[Node3D]=[]
var toss:Dictionary
var rubbish:Node3D

func _station()->void:
    dye=Color("989fa1")
    path(1.788,2.284)
    var clock0:=OFFICE+Y*5.166+Z*.962
    anchor(712,OFFICE,1.296)
    var roof:=OFFICE+Y*5.659
    # Porters' hall behind a pair of stone arcade openings.
    g.block(OFFICE-Y*.194,Vector3(8.382,.424,4.379),FIR)
    g.block(roof,Vector3(8.129,.526,2.935),BRICK)
    g.block(roof+Y*.254,Vector3(8.388,.188,3.149),FIR)
    g.block(roof+Y*.379,Vector3(8.415,.159,3.223),SNOW)
    for s:float in [-1.,1.]:
        var post:=OFFICE+X*(s*3.99)
        g.block(post+Y*2.739,Vector3(.483,5.512,2.438),FIR)
        g.block(post+Y*5.282,Vector3(.725,.264,2.911),AMBER)
        g.block(post+Y*.433,Vector3(.825,.874,2.861),BARK)
        var at:=OFFICE+X*(s*1.909)-Z*1.617
        g.block(at+Y*2.411,Vector3(3.831,5.865,.425),FIR)
        if s<.0:
            door(at+Z*.23,1.836,3.674,EMERALD,true)
        else:
            window(at+Y*2.647+Z*.23,2.375,2.553,AMBER,true)
            crate(at+Z*1.436,1.196)
            crate(at+Z*1.41+X*.175+Y*1.146,.946,BARK)
    clock0+=Z*.673
    g.rod(clock0-Z*1.21,clock0,.982,FIR,20)
    g.rod(clock0,clock0+Z*.053,.869,SNOW,20)
    g.ring(clock0+Z*.07,.931,.058,.086,AMBER,22)
    for k in 12:
        var v:=Basis(Z,k*PI/6.)
        g.block(clock0+v.y*.718+Z*.083,Vector3(.082,.171,.052),COAL,v)
    for k in 2:
        var bar:=Tin.new()
        bar.rod(-Y*.127,Y*(.827 if k else .538),.052,BRICK if k else FIR,7,.041)
        hands.append(bar.fit(lot,"Hand",clock0+Z*(.114+.051*k)))
    _snow(OFFICE+Vector3(3.601,.0,2.432),Vector3(2.162,1.035,1.246))
    _snow(OFFICE+Vector3(3.949,.0,3.681),Vector3(1.542,.912,1.071))
    # Shelter, lost and found shelf, and the back of the bus in pieces.
    anchor(1461,Vector3(-5.721,.0,-2.372),1.188,.047)
    _snow(Vector3(-8.347,.0,-1.366),Vector3(1.382,1.616,1.514))
    _snow(Vector3(-8.326,.0,-2.87),Vector3(1.534,1.292,1.686))
    for i in 4:
        _snow(Vector3(-7.819+i*1.379,3.414,-2.414),Vector3(.984,.298,.717))
    bench(4.912,.464,4.926,1.278,1.031,EMERALD)
    put(1454,3.641,.42,1.182,1.046,.143)
    put(1452,6.032,.508,1.156,1.046,-.018)
    inspector=helper(1097,2.12,.681,-.858,"flag",.0,1.127)
    helper(1070,-3.518,.111,1.135,"gasp",.0,1.122)
    var bench1:=Vector3(-7.379,.526,.116)
    bench(bench1.x,bench1.z,2.166,.823,bench1.y,FIR)
    seated(1090,bench1,.282,1.019)
    _cases(Vector3(-5.113,.0,.467))
    _cases(Vector3(-4.781,.0,1.736))
    toss=put(1463,-5.449,3.616,1.158,.0,-.361)
    toss.attached=true
    raccoon=animal(1033,Vector3(-7.641,.0,3.381),1.075,1.811)
    # A wind-blown stag carrying a pair of unmatched mittens.
    deer=animal(1031,STAG,.728,1.739)
    var crown:Node3D=deer.find_child("Head",true,false)
    var wool:=Tin.new()
    wool.oval(Y*.082,Vector3(.244,.197,.221),BRICK,14,6)
    wool.rod(-Y*.049,Y*.06,.252,Tin.RED,13,.268)
    wool.rod(Y*.06,Y*.092,.248,AMBER,13,.222)
    wool.bulb(Y*.27-X*.049,.087,SNOW)
    hat=wool.fit(crown,"LeftBehind",HAT)
    var anchor0:=Vector3(-.431,.755,.086)
    for k in 2:
        var hand:=Tin.new()
        var dye0:=EMERALD if k else AMBER
        hand.rod(O,-Y*.184,.016,BRICK)
        hand.rod(-Y*.153,-Y*.217,.09,SNOW)
        hand.oval(-Y*.318,Vector3(.119,.154,.085),dye0)
        hand.bulb(-Y*.29+X*(.115 if k else -.115),.061,dye0)
        hand.rod(-Y*.236,-Y*.283,.106,BRICK)
        gloves.append(hand.fit(crown,"Mitts",anchor0+Vector3(.127*k,.035*k,.128*k)))
    # A woollen scarf runs behind its head.
    var neck:=Tin.new()
    neck.rod(Vector3(.0,1.137,.339),Vector3(.0,1.297,.479),.264,BRICK,10,.253)
    neck.rod(Vector3(.0,1.207,.398),Vector3(.0,1.237,.428),.273,AMBER,10,.26)
    neck.bulb(Vector3(.177,1.177,.553),.126,BRICK)
    for i in 6:
        var off:=Vector3(.237+.023*i,1.156-.084*i,.526+.043*sin(i*.94))
        neck.block(off,Vector3(.139,.11,.058),AMBER if i==4 else BRICK,Basis(Z,.25))
    neck.fit(deer,"Wool")
    # A straggler changes buses.
    passenger=animal(1034,RUN,.0,1.924)
    _cases(RUN+X*1.746)
    helper(1109,7.462,2.671,-.834,"lookout",.0,1.053)

func _cases(p:Vector3)->void:
    var at:=p+Y*.423
    g.block(at,Vector3(1.196,.857,.637),Color("a05330"))
    g.block(at-Y*.312,Vector3(1.22,.087,.684),BARK)
    for s:float in [-1.,1.]:
        g.block(at+X*(.344*s),Vector3(.082,.889,.661),AMBER)
        g.rod(at+Vector3(s*.163,.403,.0),at+Vector3(s*.163,.576,.0),.044,BARK)
    g.rod(at+Vector3(-.163,.576,.0),at+Vector3(.163,.576,.0),.052,BARK)

func _catch(t:float)->void:
    var f:=fposmod(t,5.468)
    var nod:=smoothstep(.0,.514,f)*(1.-smoothstep(.569,.832,f))
    var jump:=clampf((f-.712)/1.793,.0,1.)
    var air:=4.*jump*(1.-jump)
    var hail:=1.-smoothstep(.178,.821,t-clap)
    var row:Dictionary=town.db.assets[1031]
    town.wildlife.cycle(deer,fposmod(t*.812,1.))
    Motion.pose(deer,row,"Head",-24.*cos(t*2.127)+14.*nod-13.*hail)
    var neck:Node3D=hat.get_parent()
    neck.basis=neck.basis*Basis(X,.276*nod-.114*air)*Basis(Z,.114*sin(t*2.314))
    for i in 2:
        var mitt:=gloves[i]
        mitt.rotation.z=-.243+.816*sin(t*4.271+i*.844)*(.38+nod+air*.46)
        mitt.rotation.x=.516*sin(t*3.465+i*1.43)
    hat.position=HAT+air*Vector3(.19,1.173,.031)+Y*.431*hail
    hat.rotation=Vector3(.0,TAU*jump,-.241+TAU*smoothstep(.0,1.,jump))
    inspector.mood="Gasp" if air>.46 else "Smile"
    town.wildlife.cycle(raccoon,fposmod(t,1.))
    raccoon.rotation.x=.021+.048*cos(t*3.243)
    town.wildlife.cycle(passenger,fposmod(t*.83,1.))
    passenger.rotation.y=-1.345+.683*cos(t*2.384)
    if toss.has("node"):
        if rubbish==null:rubbish=toss.node.find_child("Tin0",true,false)
        if rubbish:
            var roll:=sin(t*2.313)
            rubbish.position=Vector3(-.937+.214*roll,.092,.427+.06*roll)
            rubbish.rotation.z=-2.494*roll
    hands[0].rotation.z=.833-.016*t
    hands[1].rotation.z=-2.49-.192*t
