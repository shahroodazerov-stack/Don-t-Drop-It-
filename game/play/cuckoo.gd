## A Black Forest clock at the edge of the wood. The clock runs fast.
## A pair of doors has to open before their occupant can slide out.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const PIER:=Color("734131")
const FACE:=Y*6.2
const HATCH:=Y*9.89
const SIDES:=[-1.,1.]
var doors:Array[MeshInstance3D]=[]
var tongue:MeshInstance3D
var head:MeshInstance3D
var jaw:MeshInstance3D
var arm:MeshInstance3D
var hour:MeshInstance3D
var minute:MeshInstance3D
var weights:Array[MeshInstance3D]=[]
var start:=.0

func assemble(key:int)->void:
    name="HalfPastPine"
    start=key*2.307
    var t:=Tin.new()
    var trim:=Tin.RED if key%2 else Tin.SEA
    # Battered timbers around the two long chains.
    t.block(.27*Y,Vector3(6.22,.62,3.2),PIER)
    t.block(.58*Y,Vector3(6.42,.17,3.35),Tin.HONEY)
    for s:float in SIDES:
        t.rod(2.3*s*X,Y*4.26+2.*s*X,.76,Tin.WOOD,8,.57)
        for h in [1.,3.15]:
            t.rod(Y*h+2.2*s*X,Y*(h+.3)+2.2*s*X,.79,Tin.PINE)
        t.rod(2.26*s*X+Y*.62,Y*3.92+.63*s*X,.27,PIER)
    t.block(Y*3.82,Vector3(7.44,.77,3.24),Tin.PINE)
    t.block(Y*4.17,Vector3(7.68,.17,3.5),Tin.HONEY)
    t.cut(PackedVector2Array([Vector2(-3.47,4.),Vector2(-3.47,9.56),Vector2(0.,12.7),
        Vector2(3.47,9.56),Vector2(3.47,4.)]),O,1.,2.46,Tin.WOOD,PIER)
    t.block(Y*8.53+Z*1.46,Vector3(6.93,.33,.74),Tin.PINE)
    t.block(Y*8.72+Z*1.46,Vector3(6.93,.14,.74),Tin.CREAM)
    t.block(HATCH+Z*1.254,Vector3(2.61,2.24,.03),Tin.INK)
    for s:float in SIDES:
        var gable:=Basis(Z,-s*.717)
        var edge:=Vector3(s*2.1,11.07,0.)
        t.block(edge,Vector3(6.046,.57,3.83),Tin.PINE,gable)
        t.block(edge+Z*1.96,Vector3(5.99,.34,.14),trim,gable)
        t.block(edge+Z*2.02+gable.y*.21,Vector3(6.12,.1,.15),Tin.CREAM,gable)
        for i in 8:
            t.bulb(edge+Z*1.73-gable.y*.27+gable.x*(i-3.5)*.729,.30,Tin.RED if i%2 else Tin.BRASS)
        for i in 3:
            var base:=Vector3(2.989*s,4.8+i*1.24,1.46)
            t.oval(base,Vector3(.22,.45,.146),trim,8,5,Basis(Z,-s*.39))
            t.bulb(base+.21*X*-s,.128,Tin.RED)
    t.rod(Y*12.77,Y*13.7,.137,Tin.BRASS)
    t.star(Y*13.65,.62,Tin.HONEY,8,.24)
    t.rod(FACE+Z*1.17,FACE+Z*1.54,2.239,Tin.DEEP,40)
    t.rod(FACE+Z*1.53,FACE+Z*1.62,2.01,Tin.CREAM,40)
    t.ring(FACE+Z*1.61,2.17,.13,.28,Tin.HONEY)
    for i in 12:
        var a:=Basis(Z,i*TAU/12.)
        t.block(FACE+Z*1.665+a.y*1.635,Vector3(.14 if i%3 else .236,.412,.097),Tin.INK,a)
        t.bulb(FACE+Z*1.69+a.y*2.082,.083,Tin.CREAM)
    t.fit(self,"Chalet")
    t=Tin.new()
    t.rod(-Y*.22,Y*1.04,.154,Tin.RED,8,.093)
    t.bulb(Y*1.026,.194,Tin.RED)
    hour=t.fit(self,"Hours",FACE+Z*1.837)
    t=Tin.new()
    t.rod(-Y*.322,Y*1.46,.135,Tin.DEEP,8,.055)
    t.bulb(Z*.13,.218,Tin.HONEY)
    minute=t.fit(self,"Minutes",FACE+Z*2.106)
    t=Tin.new()
    t.rod(O,Y*-2.27,.103,Tin.BRASS)
    t.rod(Y*-2.21-Z*.09,Y*-2.21+Z*.088,.68,Tin.HONEY,24)
    t.heart(Y*-2.21+Z*.168,.446,Tin.RED)
    arm=t.fit(self,"Pendulum",Y*3.87+Z*1.46)
    for s:float in SIDES:
        t=Tin.new()
        t.rod(Y*.26,-Y*1.47,.048,Tin.HONEY)
        for i in 4:
            var p:Vector3=-Y*(1.33+.21*i)
            t.rod(p,p-Y*.46,.25 if i else .184,Tin.BRASS if i%2 else Tin.HONEY,7,.08 if i==3 else .364)
        weights.append(t.fit(self,"FirCone",Y*3.76+Z*.91+s*X*1.36))
        t=Tin.new()
        var c:Vector3=X*(-s*.645)
        t.block(c,Vector3(1.289,2.267,.175),trim)
        for offset in [-.95,.95]:
            t.block(c+Y*offset,Vector3(1.262,.175,.239),Tin.CREAM)
        t.heart(c+Z*.16,.509,Tin.HONEY)
        t.heart(c-Z*.16,.509,Tin.HONEY)
        doors.append(t.fit(self,"Door",HATCH+Z*1.44+X*s*1.30))
    t=Tin.new()
    t.block(Y*-.85-Z*.86,Vector3(1.35,.215,2.77),Tin.BRASS)
    t.oval(-Y*.41,Vector3(.67,.522,.468),Tin.DEEP)
    t.oval(-Y*.414+Z*.236,Vector3(.46,.444,.33),Tin.RED)
    for s:float in SIDES:t.rod(X*.31*s-.89*Y,X*.31*s-Y*.569,.084,Tin.HONEY)
    tongue=t.fit(self,"Sled",HATCH)
    t=Tin.new()
    t.oval(O,Vector3(.64,.607,.641),Tin.BLUE)
    for s:float in SIDES:
        var eye:=Vector3(.277*s,.133,.497)
        t.bulb(eye,.224,Tin.WHITE)
        t.bulb(eye+Z*.166,.114,Tin.INK)
        t.bulb(eye+Z*.248+Y*.04,.041,Tin.WHITE)
    t.rod(Z*.461-Y*.046,Z*1.09-Y*.09,.183,Tin.HONEY,6,.017)
    t.rod(Y*.411,Y*.502,.561,Tin.RED,16)
    t.rod(Y*.483,Y*.762,.384,Tin.RED,12,.317)
    t.rod(Y*.493,Y*.57,.39,Tin.CREAM,12,.382)
    head=t.fit(tongue,"Cuckoo",Y*.241)
    t=Tin.new()
    t.rod(O,Z*.56,.143,Tin.BRASS,6,.007)
    jaw=t.fit(head,"Beak",Z*.46-Y*.178)
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float)->void:
    var beat:=sin(t*3.53+start)
    arm.rotation.z=beat*.34
    minute.rotation.z=-.097*t-.83+start
    hour.rotation.z=minute.rotation.z/12.+.92
    var call:=maxf(approach,reply)
    var show:=smoothstep(.01,.52,call)
    var slide:=smoothstep(.48,.92,call)
    for i in 2:
        doors[i].rotation.y=SIDES[i]*show*1.979
        weights[i].position.y=3.89+SIDES[i]*beat*.23
    tongue.visible=slide>.01
    tongue.position.z=lerpf(.0,2.18,slide)
    head.rotation.y=.55*sin(t*3.4)+reply*.45
    head.rotation.z=.13*beat
    var chirp:=smoothstep(.13,.84,cos(t*12.))
    head.rotation.x=.18*chirp
    jaw.rotation.x=.364*chirp+.07
