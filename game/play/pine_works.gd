## Two apprentices on a rescue winch, a line crew in the forest,
## and the mill stamping out red wooden hearts for the valley wedding.
extends "res://play/workshop.gd"
const SPANS:={
    "Sawmill":Vector2(8.884,4.793),
    "Storm damage":Vector2(10.4,5.199),
    "Winch school":Vector2(7.86,4.957),
    "Old workings":Vector2(8.961,6.118),
    "Rope works":Vector2(8.451,5.383)
}
const CUT:=Color("fbc37c")
const PLUM:=Color("8f3841")
const FIR:=Color("2e5648")
const DARK:=Color("333245")
const WIRE:=Color("452f37")
const HONEY:=Tin.HONEY
var a:Dictionary
var b:Dictionary
var pet:Node3D
var friend:Actor
var cargo:Node3D
var jib:Node3D
var scraps:MultiMesh
var hearts:MultiMesh
var blanks:MultiMesh
var birds:Array[Node3D]=[]

func dress() -> void:
    match site.title:
        "Sawmill":_mill()
        "Storm damage":_storm()
        "Winch school":_rescue()
        "Old workings":_drift()
        "Rope works":_bridge()

func move(t:float,hail:bool,view:Vector3) -> void:
    match site.title:
        "Sawmill":_stamp(t,hail)
        "Storm damage":_fix(t,hail)
        "Winch school":_ride(t,hail)
        "Old workings":_dig(t,hail,view)
        "Rope works":_test(t,hail)

func _mill() -> void:
    dye=Color("95704b")
    path(3.547,1.83)
    # The press stands over a pair of rollers. Each stroke leaves a
    # wooden heart on the outfeed, rings still bright on the cut face.
    a=put(1229,-.74,-1.466)
    a.driven=true
    put(1237,5.315,-1.943,1.07,.0,-.311)
    put(103,-5.994,-.13,1.362)
    put(34,6.031,2.966,1.174,.0,.607)
    put(113,-7.66,-.15,.923,1.665)
    put(109,-4.651,.231,1.097,2.549)
    put(105,-5.777,-.109,1.1)
    bench(-6.11,2.577,2.92,1.07,.98,IVY)
    put(424,-7.025,2.59,1.26,.986,.691)
    for i in 3:
        var p:=Vector3(-5.928+i*.39,1.117,2.582)
        g.rod(p+Z*.411,p-Z*.462,.164,BARK,9)
        g.rod(p+Z*.409,p+Z*.44,.147,CUT,9)
    for i in 4:
        var x:=3.656+(i%2)*3.433
        var z:=-.033-(i>>1)*3.703
        g.rod(Vector3(x,.0,z),Vector3(x,3.478,z),.134,BARK)
        for y in [.41,2.638,3.097]:
            g.rod(Vector3(x,y,z),Vector3(x,y+.122,z),.155,REED)
    for side in [-1.,1.]:
        g.block(Vector3(5.36+side*1.238,3.829,-1.918),Vector3(2.861,.167,4.631),FIR,Basis(Z,-side*.48))
        g.block(Vector3(5.36+side*1.239,3.818,.403),Vector3(2.866,.242,.241),CUT,Basis(Z,-side*.48))
    g.block(Vector3(5.36,3.17,.12),Vector3(4.261,.294,.238),REED)
    g.heart(Vector3(5.351,3.508,.621),.782,PLUM,.249)
    g.heart(Vector3(5.351,3.508,.756),.628,Tin.RED)
    g.heart(Vector3(5.351,3.508,.816),.253,PAPER)
    g.block(Vector3(-.74,.858,.012),Vector3(2.976,.145,7.634),IRON)
    for i in 23:
        var p:=Vector3(-.74,.935,3.711-.332*i)
        g.rod(p-X*1.447,p+X*1.447,.135,Color("718686"),8)
    for side in [-1.,1.]:
        var x:float=-.74+1.45*side
        for z in [1.16,3.596]:
            g.block(Vector3(x,.451,z),Vector3(.183,.912,.216),BARK)
        g.block(Vector3(x,.969,.0),Vector3(.183,.227,7.722),HONEY)
    var model:=Tin.new()
    model.pose=Transform3D(Basis(X,-PI*.5),O)
    model.heart(O,1.17,BARK,.423)
    model.heart(Z*.23,1.038,CUT)
    model.heart(Z*.314,.871,Tin.RED)
    model.heart(Z*.378,.38,Tin.CREAM)
    hearts=_many(model,"Heartwood",2)
    g.pose=Transform3D(Basis(Z,-.487),Vector3(-4.46,.691,3.564))
    g.heart(O,.835,BARK,.236)
    g.heart(Z*.142,.695,Tin.RED)
    g.pose=Transform3D.IDENTITY
    var raw:=Tin.new()
    raw.rod(-Y*.21,Y*.195,1.213,BARK,13)
    raw.rod(Y*.19,Y*.244,1.122,CUT,13)
    raw.rod(Y*.24,Y*.26,.732,REED,13)
    blanks=_many(raw,"Rounds",1)
    var curl:=Tin.new()
    curl.block(O,Vector3(.063,.053,.334),PAPER,Basis(X,.33))
    curl.block(Vector3(.0,-.055,.199),Vector3(.06,.052,.116),REED,Basis(X,-.12))
    scraps=_many(curl,"Chips",21)
    helper(1101,-3.111,1.268,.923,"clap")
    pet=animal(1039,Vector3(4.14,.0,2.723),-1.597,1.24)
    for i in 3:
        var p:=Vector3(3.516,.348+(i>>1)*.555,1.907+.783*(i%2)+.412*(i>>1))
        g.rod(p+X*.755,p-X*1.791,.341,BARK)
        g.rod(p-X*1.749,p-X*1.815,.31,CUT)

func _stamp(t:float,hail:bool) -> void:
    var u:=fposmod(t*.562,1.)
    var jaw:=smoothstep(.207,.398,u)-smoothstep(.489,.67,u)
    if a.has("node"):a.machines.pose(a.node,"Stamp",.45-1.328*jaw)
    var push:=smoothstep(.682,.998,u)
    var cut:=u>=.392
    blanks.set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(-.74,1.282,-1.466+(-2.752*(1.-push) if cut else .0))))
    for i in 2:
        var offset:float=i+push if cut else 1.+i
        var end:=smoothstep(1.64,2.,offset)
        var at:=Vector3(-.74,1.282-.269*end,-1.466+2.652*offset)
        hearts.set_instance_transform(i,Transform3D(Basis(X,.295*end),at))
    var jump:=clampf((u-.37)*2.93,.0,1.)
    for i in scraps.instance_count:
        var p:=Vector3(-.74,1.32,-1.466)+Basis(Y,2.4*i)*Z*(1.07+jump*(.871+.177*(i%6)))
        p.y+=jump*(5.327+.233*(i%7)-8.*jump)
        var r:=Basis(Z,i+7.*jump)*Basis(Y,i*.659)
        scraps.set_instance_transform(i,Transform3D(r.scaled(Vector3.ONE*sin(PI*jump)),p))
    if pet:town.wildlife.cycle(pet,fposmod(t*.72+(.3 if hail else .0),1.))

func _storm() -> void:
    dye=Color("607a56")
    path(-1.824,1.89)
    put(1236,-4.791,-2.792,.97)
    put(1243,5.622,-2.734,.98)
    put(1460,-8.223,2.126,1.,.0,.896)
    put(1465,-4.841,2.762,1.,.0,-.183)
    put(1462,-.061,3.189,1.12)
    put(1458,5.345,2.225,.97,.0,.136)
    # One sound telegraph pole, one snapped off above its tar band.
    for side in [-1.,1.]:
        var base:Vector3=X*6.21*side-Z*.081
        g.rod(base,base+Y*5.899,.217,REED,9,.174)
        g.rod(base+Y*.013,base+Y*1.181,.234,WIRE)
        for i in 2:
            var p:=base+Y*(5.729-.693*i)
            g.block(p,Vector3(.193,.202,2.017),BARK)
            for j in 3:
                var peg:Vector3=p+Z*(.891*j-.891)
                g.rod(peg,peg+Y*.216,.051,IRON)
                g.rod(peg+Y*.19,peg+Y*.287,.117,Color("66909c"))
                g.bulb(peg+Y*.354,.099,PAPER)
    for i in 4:
        var z:float=[-.972,-.081,.81,-.972][i]
        var p:=Vector3(-6.21,6.041-(.693 if i==3 else .0),z)
        for k in range(1,17):
            var u:=k/16.
            var q:=Vector3(12.42*(u-.5),6.041-(.693 if i==3 else .0)-4.*u*(1.-u)*(.697+.171*i),z)
            g.rod(p,q,.028,DARK,5)
            p=q
    # The crew repairs the lowest wire from a timber gantry.
    for i in 4:
        var p:=Vector3(-.673+2.079*(i%2),.0,-.84+2.461*(i>>1))
        g.rod(p,p+Y*2.732,.131,FIR)
        g.rod(p+Y*.316,p+Y*2.512+X*(1.936 if i%2==0 else -1.936),.083,FIR)
        g.rod(p,p+Y*.24,.159,HONEY)
    g.block(Vector3(.407,2.591,.389),Vector3(2.624,.232,2.795),REED)
    for x in [-.92,1.811]:
        var bottom:=Vector3(x,.0,1.112)
        g.rod(bottom,bottom+Y*3.551,.062,BARK)
        g.rod(bottom+Y*3.453,bottom+Y*3.453-Z*1.98,.079,BARK)
    for i in 7:
        g.rod(Vector3(.988,i*.418+.192,1.899),Vector3(1.768,i*.418+.192,1.899),.051,REED)
    for x in [.927,1.823]:
        g.rod(Vector3(x,.0,1.899),Vector3(x,3.13,1.899),.061,HONEY)
    friend=helper(1093,.0,.433,2.997,"worry",2.714,1.038)
    staff[-1].call=""
    helper(1068,-2.164,1.426,1.242,"lookout")
    for i in 5:
        birds.append(animal(1060,Vector3(1.647+.72*i,5.92,.834),-.351+.526*i,1.427))
    pet=animal(1033,Vector3(-1.81,.0,3.472),.982,1.206)
    var part:=Tin.new()
    part.rod(O,Z*.345,.046,HONEY,5,.013)
    scraps=_many(part,"Flash",11)
    var jar:=Tin.new()
    jar.oval(O,Vector3(.257,.239,.101),Color(.953,.956,.721,.25))
    jar.star(O,.398,Color(.469,.793,.993,.25),7,.061)
    jar.bulb(Z*.079,.141,Tin.WHITE)
    jib=jar.fit(lot,"Mending",Vector3(.0,4.129,-.122))

func _fix(t:float,hail:bool) -> void:
    var u:=fposmod(t*.544,1.)
    var flash:=u<.183 and fmod(u,.061)<.049
    if friend.visible:
        friend.reach("_L",Vector3(-.102,1.359+sin(12.*t)*.053,.45),1.)
        friend.reach("_R",Vector3(.202,1.358,.49),1.)
    jib.visible=flash
    for i in scraps.instance_count:
        var f:=clampf((u-.017*i)*3.63,.0,1.)
        var p:=jib.position+Vector3(sin(2.4*i),.32+sin(9.*i),cos(2.4*i))*1.533*f
        p.y-=3.24*f*f
        scraps.set_instance_transform(i,Transform3D(Basis(X,f*2.+i).scaled(Vector3.ONE*(1.-f)),p))
    if pet:town.wildlife.cycle(pet,fposmod(t*.476,1.))
    for i in birds.size():
        var bird:=birds[i]
        if not bird:continue
        var v:=clampf((u-.019*i)*1.752,.0,1.)
        var hop:=sin(PI*v)
        var x:=1.647+.72*i
        var f:=(x/12.42+.5)
        var y:=6.054-4.*f*(1.-f)*1.039
        bird.position=Vector3(x,y+hop*(.617+.121*i+(.802 if hail else .0)),.81+hop*.718)
        town.wildlife.cycle(bird,fposmod(2.46*t+.153*i,1.))

const TOP:=Vector3(-5.835,6.652,1.122)
const BOTTOM:=Vector3(5.857,3.478,1.122)

func _rescue() -> void:
    dye=Color("60665b")
    path(2.786,1.78)
    put(1494,4.827,-1.071,1.157,.0,-.227)
    b=anchor(97,Vector3(-1.782,1.183,-2.366),1.424,-PI*.5)
    b.attached=true
    bench(-.098,-2.316,4.813,1.786,1.169,TILE)
    a=put(107,-.357,-1.821,1.079,1.183)
    a.attached=true
    put(112,4.917,1.813,1.182)
    put(110,-5.873,1.127,1.627,6.437)
    put(111,5.852,1.127,1.841,3.241)
    put(116,1.157,-1.812,1.,1.212,-.274)
    put(121,4.013,3.429,1.21,.0,-.326)
    for cap:Vector3 in [TOP,BOTTOM]:
        var side:=signf(cap.x)
        var wall:=cap.y-2.79
        var base:=Vector3(cap.x,.0,cap.z)
        var stone:=Color("74665e")
        if side<.0:
            for i in 7:
                var r:float=1.4-.064*i
                var off:=Vector3(.333*sin(i*1.9),.264+i*.523,-1.77)
                g.block(base+off,Vector3(r*2.251,.597,5.677),stone.lightened(.067*(i%3)),Basis(Y,.031*(i%4)))
                g.block(base+off+Z*2.761,Vector3(2.*r,.181,1.058),FIR,Basis(Y,.047*i))
            g.block(base+Vector3(.0,3.763,-.943),Vector3(2.823,.231,4.551),FIR)
            helper(1099,cap.x,-.631,.881,"flag",3.897)
        else:
            g.block(base+Y*(wall*.5),Vector3(2.124,wall,1.162),FIR)
        for k in [-1.,1.]:
            g.rod(cap-Y*.214,base+Z*(.443*k)+Y*wall,.142,BARK)
            g.rod(cap-Y*.332,cap-Y*1.465,.118,REED)
        g.block(cap-Y*.324,Vector3(1.24,.196,1.393),REED)
        g.rod(cap+Y*.181,cap+Y*1.563,.036,IRON)
        for i in 2:
            g.block(cap+Y*(.818+.261*i)+X*.444,Vector3(.931,.274,.059),PAPER if i==1 else Tin.RED)
    g.rod(TOP,BOTTOM,.039,IRON)
    g.rod(TOP+Z*.346,BOTTOM+Z*.346,.028,WIRE)
    var block0:=Tin.new()
    for i in [-1.,1.]:
        block0.rod(X*.188*i-Z*.153+Y*.112,X*.188*i+Z*.174+Y*.112,.163,IRON,11)
        block0.bulb(X*.188*i+Z*.168+Y*.112,.098,HONEY)
    block0.block(O,Vector3(.763,.251,.361),HONEY)
    jib=block0.fit(lot,"Shoe")
    var lift:=Tin.new()
    for side in [-1.,1.]:
        var p:Vector3=X*side*.577-Y*1.63
        lift.rod(O,p+Y*.887,.036,WIRE)
        lift.rod(p+Y*.946,p,.051,IRON)
        lift.rod(p-Z*.07,p+Y*.583-Z*.219,.038,IRON)
    lift.block(Vector3(.0,-1.72,.0),Vector3(1.371,.207,.747),TILE)
    lift.block(Vector3(.0,-1.311,-.342),Vector3(1.371,.576,.106),PLUM)
    lift.block(Vector3(.0,-1.61,.0),Vector3(1.321,.098,.743),HONEY)
    lift.rod(Vector3(-.59,-1.161,.317),Vector3(.59,-1.161,.317),.041,HONEY)
    lift.rod(Vector3(-.59,-1.161,.317),Vector3(-.59,-1.161,.0),.038,IRON)
    lift.rod(Vector3(.59,-1.161,.317),Vector3(.59,-1.161,.0),.038,IRON)
    cargo=lift.fit(lot,"BreechesBuoy")
    friend=seated(1072,O)
    helper(1068,2.188,1.916,-.825,"cheer")
    # Roll up a practice net below the cable.
    for x in [-3.114,.0]:
        for z in [.352,3.629]:
            g.rod(Vector3(x,.0,z),Vector3(x,.834,z),.068,IRON)
            g.bulb(Vector3(x,.84,z),.099,HONEY)
    for i in 13:
        var p:=Vector3(-3.114+i*.259,.663,.352)
        g.rod(p,p+Z*3.277,.035,CUT if i%3==0 else IRON,4)
        p=Vector3(-3.114,.658,.352+i*.273)
        g.rod(p,p+X*3.114,.035,CUT if i%3==0 else IRON,4)

func _ride(t:float,hail:bool) -> void:
    var u:=.5-.5*cos(t*1.221)
    var pos:=TOP.lerp(BOTTOM,.208+.654*u)
    jib.transform=Transform3D(Basis(Z,-.265),pos)
    var swing:=.169*cos(t*1.221-.451)+.081*sin(t*2.678)
    cargo.transform=Transform3D(Basis(Z,swing),pos)
    friend.transform=cargo.transform*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.947),Vector3(.0,-1.991,-.087))
    friend.mood="Gasp" if u>.31 and u<.83 else "Grin"
    friend.reach("_R",Vector3(.338,1.289+sin(t*16.)*.212,.16) if hail else Vector3(.393,.863,.423),1.)
    friend.reach("_L",Vector3(-.393,.863,.423),1.)
    if a.has("node"):Motion.pose(a.node,town.db.assets[107],"Drum",fposmod(933.*u,360.))
    if b.has("node"):Motion.pose(b.node,town.db.assets[97],"Turn",16.*sin(t*.823))

const TUNNEL:=Vector3(-4.445,.0,.0)
const SLOPE:=.79
const LONG:=7.0345*SLOPE
const RISE:=3.236*SLOPE

func _bank(at:Vector3) -> float:
    return smoothstep(-LONG,LONG,-at.z)*RISE

func _drift() -> void:
    dye=Color("896653")
    path(-4.445,2.417)
    anchor(704,TUNNEL,SLOPE)
    put(1231,4.247,-1.96,1.)
    bench(5.783,3.492,3.09,.917,1.073,REED)
    put(125,6.074,3.589,1.28,1.074,-.637)
    put(119,6.697,3.494,1.7,1.092)
    put(118,4.94,3.362,1.347,1.087,.33)
    put(192,1.471,4.213,1.,.0,-.322)
    # Rails laid on the same ease as the old quarry road.
    for i in 27:
        var p:Vector3=TUNNEL+Z*((i/27.-.5)*LONG*2.)
        p.y=_bank(p)
        var q:=p+Z*(LONG*2./27.)
        q.y=_bank(q)
        g.block(p+Y*.075,Vector3(2.037,.128,.214),BARK,Basis(X,atan2(p.y-q.y,q.z-p.z)))
        for side in [-.737,.737]:
            var r:Vector3=X*side+Y*.173
            g.rod(p+r,q+r,.072,IRON,5)
    # Six irregular stacks of slate, the lintel and the miners' lamp.
    var face:=TUNNEL-Z*4.948
    for i in 6:
        var side:=(-1. if i%2 else 1.)
        var col:=Color("635861").lightened(.071*(i%3))
        var x:=side*(2.017+.514*(i>>1))
        for j in 7-(i>>1):
            var p:=face+X*x+Y*(.502+.928*j)+Z*.197*sin(4.*(i+j))
            g.block(p,Vector3(.843+.133*(i%3),1.074,1.536),col,Basis(Y,.107*sin(j+i))*Basis(Z,.1*cos(j+i)))
    g.block(face+Y*5.653,Vector3(3.67,1.41,1.629),IRON)
    g.block(face+Y*3.787,Vector3(3.317,2.647,.15),Color("1e2334"))
    for side in [-1.,1.]:
        var p:Vector3=face+X*1.539*side+Y*2.391+Z*.94
        g.rod(p,p+Y*2.824,.183,BARK)
        g.rod(p+Y*1.881,p+Y*2.602-X*side*.652,.157,REED)
    g.block(face+Y*5.149+Z*.943,Vector3(3.928,.351,.495),BARK)
    g.ring(face+Y*5.846+Z*.957,.493,.108,.183,Tin.HONEY,18)
    g.rod(face+Y*5.846+Z*.88,face+Y*5.846+Z*1.019,.437,GLASS,18)
    g.star(face+Y*5.846+Z*1.054,.335,BULB,4)
    var cart:=Tin.new()
    cart.block(Y*.388,Vector3(1.795,.273,1.92),IRON)
    cart.block(Y*.867,Vector3(1.641,.737,1.948),Color("903437"))
    # Sharp broken faces, with a single glint on the longer crystals.
    for i in 13:
        var p:=Vector3(.55*sin(i*2.473),1.071+.126*(i%3),.655*cos(i*1.804))
        var q:=p+Vector3(.173*cos(i),.291+.058*(i%4),.071*sin(i*3.11))
        var point:=q+(q-p)*.684
        var color:Color=[Tin.HONEY,FIR,IRON,Color("b86a39"),Color("ef854a")][i%5]
        cart.rod(p,q,.234,color,5,.227)
        cart.rod(q,point,.226,color.lightened(.21),5,.024)
        if i==2:cart.star(q+Z*.191,.184,BULB,4)
    for y in [.574,1.229]:
        cart.block(Y*y,Vector3(1.821,.101,2.113),REED)
        for x in [-.715,.715]:
            cart.bulb(Vector3(x,y,1.072),.049,IRON)
    for side in [-1.,1.]:
        for j in [-.713,.713]:
            var p:=Vector3(side*.76,.254,j)
            cart.rod(p-X*.13,p+X*.13,.235,DARK,11)
            cart.rod(p-X*.174,p+X*.174,.113,REED)
    cart.star(Vector3(.0,.872,1.017),.271,HONEY)
    cargo=cart.fit(lot,"Pay dirt")
    helper(1103,-1.562,2.294,-1.227,"flag",.0,1.181)
    helper(1093,3.391,2.839,.719,"polish")
    for i in 7:birds.append(animal(1064,O,.0,1.24+.07*(i%3)))
    var dust:=Tin.new()
    dust.oval(O,Vector3(.168,.145,.196),CUT,6,4)
    scraps=_many(dust,"Dust",14)

func _dig(t:float,hail:bool,view:Vector3) -> void:
    var u:=fposmod(t*.227,1.)
    var v:=smoothstep(.043,.424,u)-smoothstep(.599,1.,u)
    var p:=TUNNEL+Z*(-3.778+7.951*v)
    p.y=_bank(p)+.246
    var fall:=atan((_bank(p-Z*.317)-_bank(p+Z*.317))/.634)
    cargo.transform=Transform3D(Basis(X,fall)*Basis(Z,.022*sin(t*27.)),p)
    var wings:=fposmod(u+.118,1.)
    var interest:=1.-smoothstep(9.,34.,view.length())
    for i in birds.size():
        var bat:=birds[i]
        if not bat:continue
        var x:=sin(wings*TAU+i*.193)
        var z:=-cos(wings*TAU+.173*i)
        bat.position=TUNNEL+Vector3(x*(3.615+.369*i)+1.912,4.913+.494*i+.68*x+sin(4.*t+i)*.377+interest,-.333+z*(3.612+.238*i))
        bat.rotation=Vector3(.0,atan2(-z,x),.348*x)
        town.wildlife.cycle(bat,fposmod(t*(3.861 if hail else 2.941)+i*.796,1.))
    for i in scraps.instance_count:
        var f:=clampf((u-.344-i*.005)*5.326,.0,1.)
        var pos:=TUNNEL+Vector3((1. if i%2 else -1.)*(.761+f*1.519),.4+f*(2.549-2.*f),3.747+cos(i)*.463)
        scraps.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*sin(PI*f)),pos))

const PLANK:=Vector3(-.52,1.434,1.476)
const SCALE:=.928
func _bridge() -> void:
    dye=Color("ad824e")
    path(5.556)
    a=anchor(1218,PLANK,SCALE,PI*.5)
    a.driven=true
    b=put(1223,-.423,-3.619,1.012)
    b.driven=true
    put(124,5.677,3.345,1.142,.0,-1.285)
    put(143,6.65,2.106,1.094,.0,.72)
    put(102,-6.651,1.191,1.218,.0,.233)
    put(100,6.604,-2.017,1.371,.0,-.61)
    for side in [-1.,1.]:
        var x:float=PLANK.x+side*4.975
        for z in [-.813,3.727]:
            var p:=Vector3(x,.0,z)
            g.rod(p,p+Y*4.047,.139,BARK,8,.118)
            for k in 3:g.rod(p+Y*(3.636+.119*k),p+Y*(3.712+.119*k),.157,CUT)
        g.rod(Vector3(x,3.79,-.881),Vector3(x,3.79,3.99),.118,REED)
        for i in 3:
            var p:=Vector3(x+1.267*side,.226+.42*i,-3.697)
            g.rod(p-Z*.267,p+Z*.267,.694,BARK,12)
            g.rod(p-Z*.237,p+Z*.248,.741,CUT,12)
            g.rod(p-Z*.309,p+Z*.319,.201,IRON)
    # The donkey tests this batch of rope. The bridge tips to whichever
    # end is under load. The two counterweights cannot bottom out together.
    for j in 2:
        var z:float=-.818+j*4.561
        var p:=Vector3(PLANK.x-4.975,3.841,z)
        for i in range(1,13):
            var u:=i/12.
            var q:=Vector3(PLANK.x+9.95*(u-.5),3.841-1.884*u*(1.-u),z)
            g.rod(p,q,.046,CUT)
            p=q
    var load0:=Tin.new()
    for y in [1.,-1.]:
        load0.rod(Y*.317*y-Z*.353,Y*.317*y+Z*.354,.24,BARK,12)
    load0.block(O,Vector3(.196,.913,.371),HONEY)
    var cord:=Tin.new()
    cord.rod(O,Y,.034,REED)
    scraps=_many(load0,"Tensions",2)
    hearts=_many(cord,"Warps",4)
    helper(1089,3.944,-2.668,.724,"tap")
    helper(1086,-6.717,2.741,1.27,"laugh",.0,.935)
    pet=animal(1027,O,1.54,1.052)

func _test(t:float,hail:bool) -> void:
    var u:=fposmod(t*.137,1.)
    var along:=2.779*(sin(u*TAU))
    var angle:=10.381*sin(u*TAU-.41)+.619*sin(t*3.)
    if a.has("node"):a.machines.pose(a.node,"Span",angle)
    if b.has("node"):b.machines.passage(b.node,1. if hail else smoothstep(-.4,.4,cos(t*1.04)))
    var rock:=Basis(Z,-deg_to_rad(angle))
    var pivot:=PLANK-Y*.458*SCALE
    if pet:
        var yaw:=PI*.5-PI*(smoothstep(.192,.308,u)-smoothstep(.692,.808,u))
        var feet:=pivot+rock*Vector3(along,.458*SCALE+.024,.0)
        pet.transform=Transform3D((rock*Basis(Y,yaw)).scaled(Vector3.ONE*1.052),feet)
        var turns:=floorf(t*.137)*11.116
        town.wildlife.walk(pet,turns+(5.558-along if u>.25 and u<.75 else along+(11.116 if u>=.75 else .0)))
    for i in 2:
        var side:=2.*i-1.
        var near:=pivot+rock*Vector3(4.104*side,.37,2.016)
        var far:=Vector3(PLANK.x+side*4.975,3.834,3.727)
        var stone:=far-Y*(4.583-near.distance_to(far))
        scraps.set_instance_transform(i,Transform3D(Basis.IDENTITY,stone))
        _wire(i*2,near,far)
        _wire(i*2+1,stone,far)

func _wire(i:int,p:Vector3,q:Vector3) -> void:
    var rod:=Basis(Quaternion(Y,p.direction_to(q))).scaled_local(Vector3(1.,p.distance_to(q),1.))
    hearts.set_instance_transform(i,Transform3D(rod,p))
