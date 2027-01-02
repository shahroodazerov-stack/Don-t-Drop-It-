## The prototype has a hand crank, a moustache and an impractical
## clockwork heart. The apprentice is winding him up for the opening.
extends "res://play/workshop.gd"
const SPANS:={"Tool museum":Vector2(8.812,4.239)}
const DEEP:=Color("18233d")
const PETROL:=Color("19767c")
const OXBLOOD:=Color("933936")
const CORAL:=Color("dd5040")
const MILK:=Color("fff4ca")
const COPPER:=Color("aa5737")
const GILT:=Color("f4ac3a")
const LIGHT:=Color(.987,.078,.122,.446)
const RAISE:=Vector3(.0,.0,-.813)
const HOIST:=Vector3(6.351,.0,-.995)
const HEIGHT:=1.117
const SIZE:=1.27
var lift:Dictionary
var crane:Dictionary
var charge:Node3D
var motor:Node3D
var clock:Node3D
var pupil:Node3D
var hat:Node3D
var weights:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var heart:Node3D
var organ:Node3D
var attendant:Actor
var small:Node3D
var salute:=-10.

func dress()->void:
    dye=Color("92684e")
    path(-2.908,1.687)
    lift=anchor(437,RAISE,SIZE)
    lift.attached=true
    crane=anchor(439,HOIST,1.35,-1.197)
    crane.attached=true
    # Special tools on a hole board in their old travelling case.
    var p:=Vector3(-5.538,.0,-1.205)
    g.block(p+Y*1.833,Vector3(4.733,3.669,.921),OXBLOOD)
    g.block(p+Vector3(.0,2.029,.491),Vector3(4.405,2.982,.112),DEEP)
    for j in 13:
        for i in 18:
            var at:=p+Vector3((i-8.5)*.237,3.447-.229*j,.56)
            g.rod(at,at+Z*.024,.028,ROAD,5)
    for j in 3:
        var level:=p+Vector3(.0,.514+1.49*j,.656)
        g.block(level,Vector3(4.461,.129,.522),REED)
        g.block(level+Z*.261,Vector3(4.532,.091,.069),GILT)
    for side:float in [-1.,1.]:
        var end:=p+Vector3(side*2.24,.0,.491)
        g.block(end+Y*1.851,Vector3(.201,3.632,.308),OXBLOOD)
        for j in 5:
            var at:=end+Vector3(.0,.308+j*.774,.166)
            g.bulb(at,.079,GILT)
        var edge:=p+X*side*2.185
        g.rod(edge+Y*3.742,edge+Y*3.847,.244,MILK)
    put(419,-7.228,-.514,3.861,2.067)
    put(421,-6.226,-.509,2.956,2.067)
    put(429,-5.327,-.521,2.051,2.067)
    put(428,-4.173,-.525,3.012,2.078)
    put(431,-6.581,-.546,3.13,.605)
    put(435,-4.337,-.514,2.218,.603)
    bench(-5.828,1.306,3.314,1.127,.986,PETROL)
    put(464,-5.137,1.271,1.979,.986,-.141)
    helper(1083,-6.889,2.392,.85,"polish")
    attendant=helper(1072,-2.079,.773,.828,"pump",.0,1.092)
    # Velvet rope. Leave a break for the attendant.
    for j in 7:
        var edge:=Vector3(-1.37+j*1.486,.0,2.457)
        g.rod(edge,edge+Y*.088,.247,DEEP)
        g.rod(edge+Y*.071,edge+Y*.787,.057,GILT)
        g.bulb(edge+Y*.811,.101,GILT)
        if j<6:
            var last0:=edge+Y*.741
            for i in 5:
                var u:=(i+1)*.2
                var end:=edge+Vector3(1.486*u,.741-.184*4.*u*(1.-u),.0)
                g.rod(last0,end,.041,OXBLOOD,6)
                last0=end
    _make()
    # A spare heart ready for the crane.
    var battery:=Tin.new()
    battery.block(O,Vector3(.972,.77,.733),PETROL)
    for i in 2:
        battery.block(Y*(i*2.-1.)*.37,Vector3(1.062,.101,.798),GILT)
    battery.heart(Z*.396,.365,CORAL,.11)
    charge=battery.fit(lot,"Spare")
    small=extra(352,3.44,1.397,.736,.0,-.549)

func _make()->void:
    var b:=Tin.new()
    b.block(Y*.092,Vector3(2.008,.177,2.071),DEEP)
    for s:float in [-1.,1.]:
        var at:=X*s*.442
        b.oval(at+Y*.318+Z*.153,Vector3(.4,.204,.543),OXBLOOD)
        b.rod(at+Y*.339,at+Y*.725,.211,GILT,10)
        b.rod(at+Y*.558,at+Y*.738,.23,DEEP,10)
    b.block(Y*1.354,Vector3(1.706,1.585,1.092),PETROL)
    b.block(Y*1.361+Z*.521,Vector3(1.568,1.279,.137),DEEP)
    for z:float in [-1.,1.]:
        b.block(Y*(1.372+z*.727),Vector3(1.754,.181,1.16),GILT)
        for i in 4:
            b.bulb(Vector3((i-1.5)*.433,1.368+z*.719,.608),.054,COPPER)
    var organ0:=Vector3(.0,1.414,.647)
    b.ring(organ0,.551,.067,.157,COPPER,20)
    b.rod(Y*2.084,Y*2.842,.264,GILT,12)
    motor=b.fit(lot,"Grandad")
    b=Tin.new()
    for i in 15:
        var rot:=Basis(Z,i*TAU/15.)
        b.block(rot*Y*.418,Vector3(.119,.092,.107),GILT,rot)
    b.ring(O,.411,.068,.109,GILT,20)
    organ=b.fit(motor,"Winding",organ0)
    b=Tin.new()
    b.heart(Z*.016,.304,LIGHT,.106)
    heart=b.fit(motor,"Tick",organ0)
    b=Tin.new()
    b.block(O,Vector3(1.78,.971,1.109),COPPER)
    b.block(Z*.562,Vector3(1.627,.943,.097),GILT)
    b.block(Y*.017+Z*.617,Vector3(1.504,.783,.094),DEEP)
    for s:float in [-1.,1.]:
        b.rod(X*.846*s,X*s*1.056,.337,OXBLOOD,12)
        b.rod(X*1.047*s,X*s*1.122,.237,GILT,12)
        var at:=Vector3(s*.336,.114,.681)
        b.rod(at,at+Z*.084,.235,MILK,16)
        b.ring(at+Z*.083,.236,.037,.118,OXBLOOD,16)
        b.oval(at-Y*.476+Z*.109,Vector3(.364,.153,.137),Color("5f3744"),13,7,Basis(Z,s*.147))
        b.bulb(at+X*.302*s-Y*.344+Z*.076,.127,Color("5f3744"))
    b.bulb(Vector3(.0,-.159,.857),.181,CORAL)
    clock=b.fit(motor,"Inspector",Y*2.814)
    b=Tin.new()
    for s:float in [-1.,1.]:
        var p:=Vector3(s*.336,.107,.794)
        b.oval(p,Vector3(.087,.134,.057),INK)
        b.bulb(p+Vector3(-.02,.041,.051),.028,Tin.LIGHT)
    pupil=b.fit(clock,"Glance")
    b=Tin.new()
    b.rod(O,Y*.103,.864,DEEP,16)
    b.rod(Y*.096,Y*.889,.539,DEEP,14,.596)
    b.rod(Y*.157,Y*.339,.584,CORAL,14)
    b.block(Vector3(.0,.247,.588),Vector3(.231,.127,.084),GILT)
    hat=b.fit(clock,"Best",Y*.493)
    for s:float in [-1.,1.]:
        b=Tin.new()
        b.bulb(O,.198,GILT)
        b.rod(O,-Y*.889,.164,PETROL,10,.224)
        for i in 3:
            var h0:=-.378-i*.153
            b.rod(Y*h0,Y*(h0-.063),.238,COPPER,9)
        b.rod(-Y*.881,-Y*1.002,.271,CORAL)
        var p:=Vector3(.0,-1.218,.0)
        b.oval(p,Vector3(.226,.268,.282),MILK)
        b.bulb(p+Z*.218+Y*.089,.131,MILK)
        hands.append(b.fit(motor,"Glove",Vector3(1.058*s,1.808,.281)))
    for i in 2:
        b=Tin.new()
        b.rod(O,Z*.364,.073,DEEP)
        b.block(Z*.381,Vector3(.11,.58,.101),GILT)
        for s:float in [-1.,1.]:
            b.ring(Z*.377+Y*.401*s,.214,.101,.083,GILT,9)
        weights.append(b.fit(lot,"Key",RAISE+Vector3((2*i-1)*2.486,2.801,.589)))

const INK:=Color("281f34")

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:salute=t
    var wave:=1.-smoothstep(.372,1.468,t-salute)
    var run:=.5+.5*sin(1.917*t)
    var pulse:=clampf(sin(t*4.61),.0,1.)
    var angle:=-.763+run*1.191
    motor.position=RAISE+Y*((HEIGHT+angle)*SIZE+.01)
    heart.scale=Vector3.ONE*(.843+.242*pulse)
    organ.rotation.z=t*2.71
    clock.position.y=2.736+.334*run+.236*wave
    clock.rotation.y=.371*sin(t*1.894)
    pupil.position=Vector3(.091*cos(t*3.418),.02*sin(t*1.684),.0)
    hat.position.y=.491+.279*wave+.129*run*pulse
    hat.rotation.z=-.228*wave
    for i in 2:
        var s:=-1.+2.*i
        var a:=.753+s*.598*sin(t*3.027)
        if i: a=lerpf(a,2.287+.496*cos(t*11.31),wave)
        hands[i].basis=Basis(X,-a)*Basis(Z,s*.163)
        weights[i].rotation.z=s*t*3.782
    attendant.turn=Vector2(.51,.426*run)
    if not lift.has("node"):return
    Motion.pose(lift.node,town.db.assets[437],"Carriage",angle)
    Motion.pose(crane.node,town.db.assets[439],"Boom",-15.+9.*cos(1.917*t))
    if not crane.has("pin"):crane.pin=crane.node.find_child("Mount_Engine",true,false)
    var pin:Node3D=crane.pin
    charge.position=lot.to_local(pin.global_position)+Y*.481
    Motion.pose(small,town.db.assets[352],"Head",-51.*run)
    Motion.pose(small,town.db.assets[352],"Arm_L",-62.*sin(t*3.027))
