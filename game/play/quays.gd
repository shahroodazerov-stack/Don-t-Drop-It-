## At the harbour lock, the school ferry calls at the jetty. At the
## repair yard, the reason for the sinking dinghy comes up for air.
extends "res://play/basin.gd"
const Boat:=preload("res://play/puffer.gd")
const SPANS:={"Marina works":Vector2(9.461,7.66),"Boatyard":Vector2(8.839,6.357)}
var gates:Dictionary
var launch:Boat
var pilot:Actor
var guest:Actor
var hand:Dictionary
var passenger:Node3D
var bridge:Node3D
var monster:Node3D
var gull:Node3D
var hat:Node3D
var skiff:Dictionary
var marker:Dictionary

func dress() -> void:
    if site.title=="Marina works":_harbour()
    else:_yard()

func move(t:float,hail:bool,_view:Vector3) -> void:
    if site.title=="Marina works":_run(t,hail)
    else:_float(t,hail)

func _harbour() -> void:
    dye=Color("8b6755")
    pool(O,17.734,14.073)
    path(4.518,1.829)
    gates=anchor(1245,Vector3(-3.636,.0,-5.672))
    gates.driven=true
    anchor(719,Vector3(5.196,.817,.0))
    put(868,6.731,4.803,1.,.821,-.287)
    put(898,5.463,-4.089,1.,.827,.421)
    put(110,2.777,-1.723,1.389,.832)
    put(1448,6.729,-1.64,.824,.835,.497)
    # Varnished steps from the lower pavement to the floating landing.
    for i in 4:
        var p:=Vector3(4.518,.114*i,7.453-.314*i)
        g.block(p,Vector3(1.984,.243,.375),BARK)
        g.block(p+Y*.132,Vector3(2.024,.081,.37),REED)
    jetty(-7.84,2.193,1.935,8.562,.647)
    for i in 4:
        var p:=Vector3(-7.828,.649,-.879+1.751*i)
        crate(p,.876,Color("af6935"))
        if i==2:crate(p+Y*.881,.74,REED)
    helper(1095,-7.698,.735,1.34,"hold",.662)
    buoy(Vector3(-6.986,1.961,5.576),1.267,.844,true)
    _canal()
    _queue()
    # A hinged plate is lowered after the last paddle stroke.
    var ramp:=Tin.new()
    ramp.block(-X*1.051,Vector3(2.22,.099,1.246),REED)
    for i in 9:
        ramp.block(-X*(.076+.246*i)+Y*.091,Vector3(.087,.091,1.213),BUFF)
    for side in [-1.,1.]:
        ramp.block(-X*1.048+Z*.625*side+Y*.073,Vector3(2.24,.242,.094),TARP)
    bridge=ramp.fit(lot,"Gangway",Vector3(2.374,.877,3.073))
    launch=Boat.new()
    lot.add_child(launch)
    launch.assemble()
    pilot=helper(1097,.0,.0,.0,"drive",.0,.964)
    pilot.reach("_L",Vector3(-.229,.862,.346))
    pilot.reach("_R",Vector3(.229,.861,.358))
    staff[-1].call=""
    passenger=animal(1058,O,.31,.941)
    rings(4)
    drops(12)

func _queue() -> void:
    # The striped waiting shelter, with open sides facing the channel.
    for i in 4:
        var p:=Vector3(3.718+3.96*(i%2),.829,-.927+3.148*(i>>1))
        g.rod(p,p+Y*2.91,.079,TARP)
        g.rod(p,p+Y*.261,.09,LEMON)
    for i in 11:
        var p:=Vector3(3.533+.434*i,3.587,.647)
        var fabric:=LEMON if i%2==0 else FOAM
        g.block(p,Vector3(.441,.128,3.89),fabric,Basis(X,.084))
        g.rod(p+Z*1.926-Y*.227-X*.215,p+Z*1.926-Y*.227+X*.215,.154,fabric,10)
    bench(5.521,.065,2.997,.683,.553,JADE,.83)
    seated(1084,Vector3(4.841,1.432,.144),-.496)
    guest=helper(1088,3.787,3.182,-.893,"flag",.864,.984)
    hand=staff[-1]
    helper(1081,5.978,2.236,-.436,"laugh",.832)
    crate(Vector3(6.191,.837,3.861),.843)
    animal(1061,Vector3(3.944,3.716,1.53),-.953,1.184)
    animal(1061,Vector3(4.813,3.75,.941),1.321,.961)

func _run(t:float,hail:bool) -> void:
    var u:=fposmod(t*.129,1.)
    var moor:=smoothstep(.041,.427,u)-smoothstep(.726,.991,u)
    var swing:=.546*sin(moor*PI)
    var pier:=Vector3(-.642,.0,2.161)
    var p:=Vector3(-3.728,.0,-1.837).lerp(pier,moor)
    p.y=height(p,t)
    var chop:=.024*sin(t*2.317)
    var pose:=Basis(Y,swing)*Basis(X,chop)*Basis(Z,.029*sin(t*2.891))
    launch.transform=Transform3D(pose,p)
    launch.pull(t,moor*4.919,hail)
    pilot.transform=launch.transform*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.964),Boat.PILOT)
    passenger.transform=launch.transform*Transform3D(Basis(Y,.317).scaled(Vector3.ONE*.863),Boat.BENCH)
    town.wildlife.cycle(passenger,fposmod(t*.524,1.))
    if gates.has("node"):gates.machines.passage(gates.node,1.-smoothstep(.048,.311,moor))
    var berth:=smoothstep(.403,.486,u)-smoothstep(.647,.727,u)
    bridge.rotation.z=lerpf(-1.334,.041,berth)
    var walk:=smoothstep(.475,.579,u)-smoothstep(.581,.668,u)
    var go:=u>.476 and u<.668
    hand.clip="walk" if go else "flag"
    hand.pace=1.366 if go else .94
    hand.call="" if go else "pump"
    var turn:=-1.461+PI*(smoothstep(.543,.599,u)-smoothstep(.653,.746,u))
    guest.transform=Transform3D(Basis(Y,turn).scaled(Vector3.ONE*.984),Vector3(3.787-walk*1.936,.851+.162*walk,3.126))
    for i in 2:
        var side:=2.*i-1.
        var at:=launch.transform*Vector3(1.398*side,.0,-.813)
        ripple(i,at,.591+.118*sin(t*8.+i),t)
        ripple(i+2,at+pose*Z*.66,.539+.073*sin(t*9.+i),t)
        splash(6*i,6,at,fposmod(t*2.41+i*.37,1.1),.13+sin(PI*moor)*.419)

const WRECK:=Vector3(.21,.093,1.321)
func _yard() -> void:
    dye=Color("916244")
    pool(Vector3(.0,.0,1.313),16.382,8.657)
    path(-6.216,2.082)
    jetty(.0,-4.516,15.711,2.879,.611)
    jetty(-6.409,1.185,2.373,8.463,.611)
    jetty(6.989,-.437,1.971,5.577,.611)
    put(186,2.042,-4.413,.947,.619,PI*.5)
    put(158,4.063,-4.236,1.142,1.212,PI*.5)
    put(960,-4.584,-3.823,1.03,.619)
    put(962,-1.641,-3.638,1.241,.626)
    put(961,-3.599,-.345,1.02)
    marker=put(1248,4.893,2.939,1.042)
    marker.driven=true
    skiff=anchor(1249,WRECK,1.,-.163)
    skiff.driven=true
    helper(1095,-6.337,1.142,.927,"gasp",.627)
    helper(1096,6.754,-.229,-1.076,"laugh",.627)
    # A small shed, open below the gable where the boat comes through.
    for i in 4:
        var p:=Vector3(-.516+(i%2)*5.209,.607,-5.639+(i>>1)*2.158)
        g.rod(p,p+Y*3.309,.118,TARP)
    for side in [-1.,1.]:
        var r:=Basis(Z,-side*.416)
        g.block(Vector3(2.127+side*1.527,4.137,-4.608),Vector3(3.389,.191,3.079),FOAM,r)
        g.block(Vector3(2.127+side*1.527,4.131,-3.079),Vector3(3.389,.334,.147),FLAG,r)
    g.block(Vector3(2.122,3.459,-3.341),Vector3(5.92,.257,.182),TARP)
    buoy(Vector3(2.112,3.978,-2.781),1.273,.0)
    # Mate, cap and fittings rise as a single unit, with eight
    # independent arms working underneath the rocking skiff.
    monster=animal(1052,O,.252,2.812)
    gull=animal(1061,O,.417,1.367)
    var cap:=Tin.new()
    cap.rod(-Y*.073,Y*.226,.178,TARP,9,.237)
    cap.rod(Y*.064,Y*.247,.243,FOAM,9,.274)
    cap.oval(Z*.162-Y*.052,Vector3(.216,.033,.182),NAVY)
    cap.bulb(Z*.252+Y*.163,.062,LEMON)
    hat=cap.fit(lot,"Skipper")
    rings(5)
    drops(19)
    crate(Vector3(-6.525,.639,-4.357),1.271)
    crate(Vector3(-6.412,1.869,-4.271),.927)
    animal(1054,Vector3(-6.039,.631,3.975),-.541,1.127)

const NAVY:=Color("212d43")
func _float(t:float,hail:bool) -> void:
    if not skiff.has("node"):return
    var u:=fposmod(t*.232,1.)
    var lift:=smoothstep(.135,.349,u)-smoothstep(.746,.947,u)
    var raise:float=lift*(2.306+sin(t*4.044)*.115)
    var hull:=WRECK+Y*(raise+height(WRECK,t)-LEVEL)
    var roll:=.119*sin(t*4.152)*lift
    var turn:=Basis(Y,-.163)*Basis(Z,roll)*Basis(X,.049*cos(t*2.437))
    skiff.node.transform=lot.transform*Transform3D(turn,hull)
    var perch:=hull+turn*Vector3(-.61,.454,1.22)
    monster.position=hull-Y*2.289
    monster.rotation.z=roll*.73
    town.wildlife.cycle(monster,fposmod(t*.51,1.))
    # The gull leaps, then makes a slow bank before touching down.
    var flight:=clampf((u-.224)/.592,.0,1.)
    var high:=sin(PI*flight)
    var p:=perch+high*Vector3(-2.817*cos(PI*flight),1.531,.874)
    var yaw:=.536+high*1.084
    gull.transform=Transform3D((Basis(Y,yaw)*Basis(Z,roll)).scaled(Vector3.ONE*1.367),p)
    town.wildlife.cycle(gull,fposmod(t*(2.31 if hail else 1.033),1.))
    hat.transform=Transform3D(Basis(Y,yaw),p+Y*.689+gull.basis.z*.212)
    if marker.has("node"):marker.machines.cycle(marker.node,fposmod(t*.473+high*.217,1.))
    var impact:=clampf(fposmod(u+.143,1.)*4.736,.0,1.)
    var up:=clampf((u-.222)*4.511,.0,1.)
    var pulse:=maxf(sin(PI*up),sin(PI*impact))
    for i in 4:ripple(i,WRECK,(1.218+.227*i)*(.834+.246*lift+.281*pulse),t)
    ripple(4,Vector3(4.89,.0,2.939),1.212+.089*sin(t*3.7),t)
    splash(0,19,WRECK,up if u>=.223 and u<.824 else impact,1.559)

func _canal() -> void:
    # The water goes under the footbridge, through a dark tile-lined
    # vault. The white masonry steps follow the opening of the lock.
    var wall:=Color("d68659")
    var brick:=Color("864440")
    var mortar:=Color("efbb81")
    var p:=Vector3(-3.636,.0,-6.834)
    g.block(p+Y*3.197,Vector3(10.132,6.547,.801),wall)
    g.block(p+Y*6.424,Vector3(10.369,.268,1.243),mortar)
    var eye:=p+Y*1.769+Z*.396
    for i in 4:
        var r:=3.401-.294*i
        var col:Color=[brick,GLASS,Color("193244"),Tin.INK][i]
        var center:=eye+Z*i*.078
        g.rod(center-Z*.018,center+Z*.077,r,col,28)
        g.block(center-Y*.887+Z*.039,Vector3(2.*r,1.812,.077),col)
    for i in 16:
        var ang:=PI*(i+.5)/16.
        var b:=Basis(Z,ang)
        var point:=eye+b*X*3.649+Z*.193
        var alt:=mortar.darkened(.179 if i%2 else .0)
        g.block(point,Vector3(.517,.697,.367),alt,b)
    for i in 12:
        var x:float=(-3.67 if i%2 else 3.67)
        g.block(eye+X*x+Y*(.371*(i>>1)-1.672)+Z*.137,Vector3(.629,.342,.481),mortar)
    for i in 14:
        var post:=p+X*(-4.793+.738*i)+Y*6.514
        g.rod(post,post+Y*.871,.089,brick,6)
        g.bulb(post+Y*.847,.122,mortar)
    g.block(p+Y*7.403,Vector3(9.994,.181,.167),brick)
    # Lemon & leaf on a blue ceramic plaque.
    var at:=p+Y*5.821+Z*.976
    g.rod(at-Z*.541,at,.798,TARP,14)
    g.ring(at,.793,.081,.154,FOAM,22)
    g.oval(at,Vector3(.531,.369,.213),LEMON,13,7,Basis(Z,.437))
    g.oval(at+Vector3(.238,.346,.193),Vector3(.218,.142,.083),LIME,9,4,Basis(Z,-.416))
    house(4.816,-5.711,6.701,1.416,5.749,Color("eba85e"),PAPER,.0)
    for i in 2:
        var pos:=Vector3(3.162+i*3.211,4.295,-5.622)
        window(pos,1.486,1.829,PAPER,i==1,true)
        planter(pos-Y*1.126+Z*.323,1.697,FLAG if i==0 else Tin.PINK)
    g.block(Vector3(4.851,5.842,-6.293),Vector3(7.131,.237,2.059),brick)
    for i in 19:
        var vent:=Vector3(1.714+.343*i,5.965,-6.313)
        g.rod(vent-Z*.983,vent+Z*.971,.154,TILE,6)
    window(Vector3(3.55,1.955,-5.608),1.531,1.002,TARP,true)
    door(Vector3(6.385,.808,-5.634),1.081,2.096,TARP,true)
