## The harbour master raises three silk mullets before the fleet comes in.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const SILK:=preload("res://play/sock.gdshader")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const INK:=[Tin.RED,Tin.BLUE,Tin.HONEY]
const BANDS:=[Tin.CHERRY,Tin.DEEP,Tin.RED]
const OFFSET:=Vector3(-2.51,0.,0.)
const LEVEL:=[12.17,9.21,6.54]
var fish:Array[MeshInstance3D]=[]
var captain:MeshInstance3D
var pouch:MeshInstance3D
var beacon:MeshInstance3D
var shift:=.0

func assemble(key:int)->void:
    name="TheFlyingCatch"
    shift=key*1.301
    var t:=Tin.new()
    t.pose=Transform3D(Basis.IDENTITY,OFFSET)
    for i in 6:
        t.rod(Y*.796*i,Y*.796*(i+1),1.67-.111*i,Tin.RED if i%2 else Tin.CREAM,16,1.559-.111*i)
    t.rod(Vector3.ZERO,.32*Y,1.969,Tin.DEEP,16)
    t.rod(4.65*Y,4.979*Y,1.467,Tin.DEEP,16)
    t.rod(4.96*Y,5.055*Y,1.47,Tin.CREAM,16)
    t.ring(Vector3(0.,3.222,1.21),.473,.104,.12,Tin.HONEY,18)
    t.rod(Vector3(0.,3.222,1.14),Vector3(0.,3.222,1.265),.391,Tin.DEEP,18)
    for i in 8:
        var u:=Vector3(cos(i*TAU/8.),0.,sin(i*TAU/8.))
        t.rod(u*.81+Y*5.,u*.81+Y*6.22,.058,Tin.DEEP)
    t.rod(Y*6.225,Y*6.884,1.113,Tin.RED,16,.21)
    t.rod(Y*6.76,Y*13.27,.109,Tin.BRASS)
    t.bulb(Y*13.48,.296,Tin.HONEY)
    for i in 3:
        var post:Vector3=Y*LEVEL[i]
        t.bulb(post,.186,Tin.DEEP)
        var size:=1.-.14*i
        for side:float in [-1.,1.]:
            t.rod(post,post+1.31*X+side*Y*.75*size,.033,Tin.CREAM,5)
        _wind(i,(key+i)%3,size,OFFSET+post+X*1.31)
    t.fit(self,"Beacon")
    t=Tin.new()
    t.rod(-Z*.55,Z*.1,.477,Tin.BRASS,12,.511)
    t.rod(Z*.11,Z*.39,.44,Tin.LIGHT,12,.18)
    beacon=t.fit(self,"Lens",OFFSET+Y*5.622)
    _pelican()
    play(.0,.0,.0)

func _wind(i:int,k:int,size:float,at:Vector3)->void:
    var t:=Tin.new()
    var ink:Color=INK[k]
    var dark:Color=BANDS[k]
    # Segmented canvas with an open throat and a taper towards the tail.
    var cuts:=[.0,.14,.25,.64,1.07,1.29,1.44,1.63,2.05,2.54,3.09,3.45,3.73,3.9,4.04,4.31]
    var radius:=[.783,.786,.765,.834,.901,.927,.944,.945,.929,.864,.747,.578,.457,.399,.37,.362]
    for step in cuts.size()-1:
        for j in 14:
            var a:=Vector3(0.,cos(TAU*j/14.),sin(TAU*j/14.)*.813)
            var b:=Vector3(0.,cos(TAU*(j+1)/14.),sin(TAU*(j+1)/14.)*.813)
            var c:Color=ink
            if step in [0,5,12]:c=Tin.CREAM
            elif step in [1,6,13]:c=dark
            elif j in [6,7] and step>=7:c=Tin.CREAM
            elif j in [0,13]:c=dark
            t.panel(cuts[step]*X+a*radius[step],cuts[step+1]*X+a*radius[step+1],
                cuts[step+1]*X+b*radius[step+1],cuts[step]*X+b*radius[step],c)
    for side:float in [-1.,1.]:
        var eye:=Vector3(.805,.161,side*.706)
        t.oval(eye,Vector3(.367,.367,.141),Tin.CREAM,12)
        t.oval(eye+side*Z*.106-X*.069,Vector3(.247,.247,.099),Tin.INK,12)
        t.bulb(eye+side*Z*.198+Y*.096-X*.12,.073,Tin.WHITE)
        for j in 4:
            var x:=1.77+j*.537
            var width:float=[.948,.923,.811,.633][j]
            for n in [-1,0,1]:
                var v:=float(n)*.7
                var spot:=Vector3(x+(absf(n)*.128),sin(v)*width,cos(v)*side*width*.824)
                var turn:=Basis(X,-v*side)
                t.oval(spot,Vector3(.283,.239,.048),Tin.CREAM,9,4,turn)
                t.oval(spot-.073*X+.046*turn.z*side,Vector3(.249,.213,.04),ink,9,4,turn)
    for side:float in [-1.,1.]:
        var v:=Y*side
        t.panel(4.188*X,4.188*X+.331*v,5.889*X+1.063*v,5.019*X,ink)
        t.panel(4.235*X+.163*v+.015*Z,4.31*X+.308*v+.015*Z,5.767*X+.977*v+.015*Z,5.025*X+.26*v+.015*Z,Tin.CREAM)
        t.panel(1.725*X+.77*v,2.226*X+1.231*v,3.258*X+1.139*v,2.889*X+.749*v,dark)
    var body:=t.fit(self,"Silk%d"%i,at)
    var cloth:=ShaderMaterial.new()
    cloth.shader=SILK
    cloth.set_shader_parameter("cloth",preload("res://materials/weave_shade.png"))
    body.material_override=cloth
    body.scale=Vector3.ONE*size
    fish.append(body)

func play(t:float,approach:float,reply:float)->void:
    beacon.rotation.y=t*2.+shift
    var chuckle:=reply*absf(sin(t*12.))
    captain.rotation=Vector3(.21-.24*approach-.26*reply,-.93+.36*approach+.073*sin(t*1.3),.076*cos(t*2.)-.16*chuckle)
    pouch.rotation.x=.04+.104*approach+.58*chuckle
    for i in fish.size():
        var body:=fish[i]
        var w:=t*3.84-i*.921+shift
        var gust:=.21*approach+.74*reply
        body.rotation.z=-.05+.065*sin(w*.697)+.077*gust
        body.rotation.y=.22*cos(w*.47)
        body.material_override.set_shader_parameter("wind",w)
        body.material_override.set_shader_parameter("lift",gust)

## The harbour master dozes with his bill on his chest. The horn
## unhinges his pouch in a short, silent laugh.
func _pelican()->void:
    var body:=Tin.new()
    var breast:=Vector3(1.846,.0,-.312)
    var turn:=Basis(Y,-.74)
    body.pose=Transform3D(turn,breast)
    for side:float in [-1.,1.]:
        var web:=X*.49*side
        body.rod(web,web+.83*Y,.137,Tin.BRASS)
        for toe in 3:
            var finger:=web+X*(toe-1)*.23+Z*.773
            body.rod(web+Y*.119,finger+Y*.078,.149,Tin.HONEY,6,.084)
    body.oval(Y*1.456,Vector3(1.24,1.107,1.44),Tin.CREAM,16,10)
    body.oval(Y*2.17+Z*.483,Vector3(.801,1.26,.841),Tin.WHITE,14,10)
    for side:float in [-1.,1.]:
        var wing:=Y*1.742+X*side*.94
        body.oval(wing,Vector3(.351,.792,1.11),Tin.DEEP,12,8)
        for j in 3:
            var tip:=wing+X*.33*side-Y*.341+Y*.327*j-Z*.409
            body.oval(tip,Vector3(.11,.192,.732),Tin.BLUE if j%2 else Tin.SEA,9,5,Basis(X,.11*j))
        body.oval(wing+X*.224*side+Y*.122+Z*.411,Vector3(.183,.514,.565),Tin.WHITE)
    body.fit(self,"Skipper")
    var t:=Tin.new()
    t.oval(Vector3.ZERO,Vector3(.946,.86,.904),Tin.WHITE,16,10)
    for side:float in [-1.,1.]:
        var eye:=Vector3(.604*side,.11,.551)
        t.bulb(eye,.231,Tin.DEEP)
        t.bulb(eye+Vector3(.057,.058,.199),.067,Tin.WHITE)
        t.oval(eye-Y*.291+X*.093*side,Vector3(.156,.091,.08),Tin.PINK)
    t.rod(Y*.626,Y*.832,.793,Tin.DEEP,16)
    t.rod(Y*.674,Y*.746,.805,Tin.HONEY,16)
    t.oval(Y*.835+Z*.43,Vector3(.918,.106,.748),Tin.DEEP,14)
    t.oval(Y*.962,Vector3(.99,.285,.99),Tin.BLUE,14)
    t.rod(Y*.975+Z*.94,Y*.975+Z*1.044,.21,Tin.HONEY,12)
    t.star(Y*.975+Z*1.057,.142,Tin.CREAM,5,.038)
    var lip:=Vector3(.0,-.169,.59)
    t.oval(lip+Z*.838,Vector3(.615,.196,1.22),Tin.HONEY,14)
    t.bulb(lip+Z*1.996-Y*.083,.143,Tin.RED)
    captain=t.fit(self,"Captain",breast+Y*3.421+turn.z*.511)
    t=Tin.new()
    t.oval(Vector3(.0,-.39,.872),Vector3(.65,.492,1.097),Color("ed6c34"),14,8)
    t.oval(Vector3(.0,-.169,.886),Vector3(.622,.112,1.108),Tin.CHERRY,14)
    t.oval(Vector3(.0,-.098,.956),Vector3(.406,.083,.794),Tin.PINK,12)
    pouch=t.fit(captain,"Pouch",lip)
