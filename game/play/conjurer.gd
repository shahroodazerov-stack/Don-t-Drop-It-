## Frostcap's hat trick. The rabbit is small enough to fit inside the
## hat. First the brim moves, then the ears, then the rest of the guest.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const ICE:=Color("bcdfeb")
const SNOW:=Color("eaf6ee")
const VIOLET:=Color("363264")
var mask:MeshInstance3D
var hat:MeshInstance3D
var bunny:MeshInstance3D
var ears:Array[MeshInstance3D]=[]
var wand:MeshInstance3D

func assemble(key:int)->void:
    name="SnowMaking"
    var t:=Tin.new()
    var band:=Tin.RED if key%3 else Tin.BLUE
    t.rod(O,Y*.57,3.211,VIOLET,26)
    t.rod(Y*.19,Y*.27,3.236,Tin.HONEY,26)
    t.oval(Y*.63,Vector3(3.187,.451,2.69),SNOW,18)
    t.oval(Y*3.,Vector3(2.563,2.716,2.219),ICE,20,12)
    t.oval(Y*3.3,Vector3(2.5,2.574,2.224),SNOW,20,12)
    for i in 3:
        var p:=Vector3(0.,2.2+i*.946,2.119 if i==1 else 1.935)
        t.rod(p-.18*Z,p+.255*Z,.267,VIOLET,16)
        t.rod(p+.25*Z,p+.285*Z,.146,Tin.HONEY,10)
    t.oval(Vector3(1.48,3.98,1.7),Vector3(.49,1.55,.211),band,12,8,Basis(Z,.48))
    for i in 5:
        var p:=Vector3(1.74+.16*i,2.78+.066*i,1.69)
        t.rod(p,p+Vector3(.24,-.41,.09),.07,Tin.CREAM,6)
    t.oval(Y*5.153,Vector3(2.377,.749,2.134),Tin.CHERRY,18)
    t.oval(Y*5.396,Vector3(2.33,.583,2.177),band,18)
    for i in 11:
        var a:=(i-5)*.282
        t.star(Vector3(2.34*sin(a),5.421,2.17*cos(a)),.216,Tin.CREAM,4)
    t.rod(Vector3(2.21,3.666,.14),Vector3(3.681,5.619,.47),.21,Tin.WOOD,8,.129)
    t.rod(Vector3(3.681,5.619,.47),Vector3(3.274,7.289,.637),.144,Tin.WOOD)
    t.oval(Vector3(3.274,7.416,.637),Vector3(.549,.81,.456),band)
    t.bulb(Vector3(2.822,7.317,.61),.281,band)
    t.rod(Vector3(3.406,6.68,.61),Vector3(3.314,6.99,.646),.533,Tin.CREAM,12)
    t.fit(self,"SnowSuit")
    t=Tin.new()
    t.oval(O,Vector3(2.186,2.066,1.997),SNOW,22,14)
    for side:float in [-1.,1.]:
        t.oval(Vector3(.702*side,.21,1.895),Vector3(.194,.317,.173),Tin.INK)
        t.bulb(Vector3(.638*side,.314,2.049),.071,Tin.WHITE)
        t.oval(Vector3(1.265*side,-.267,1.635),Vector3(.354,.28,.091),Tin.PINK,10,6,Basis(Y,.591*side))
        t.rod(Vector3(.637*side,.721,1.859),Vector3(.948*side,.691,1.782),.069,VIOLET,6)
    for i in 7:
        var a:=(i-3.)*.317
        t.bulb(Vector3(1.122*sin(a),.033-1.011*cos(a),1.706),.108,Tin.DEEP)
    t.rod(Vector3(0.,-.113,1.912),Vector3(-.796,-.025,3.366),.299,Color("ff7018"),10,.05)
    mask=t.fit(self,"Carrot",Y*7.026)
    t=Tin.new()
    t.rod(-Y*.18,Y*.11,2.384,VIOLET,26)
    t.rod(-Y*.14,Y*.14,2.402,Tin.DEEP,26)
    t.rod(O,Y*2.231,1.44,VIOLET,24,1.792)
    t.rod(Y*.22,Y*.778,1.586,Tin.CHERRY,24,1.685)
    t.rod(Y*2.161,Y*2.32,1.838,Tin.DEEP,24)
    t.star(Vector3(.0,.625,1.655),.448,Tin.HONEY)
    hat=t.fit(self,"Hat",Y*8.741)
    t=Tin.new()
    t.oval(O,Vector3(.756,.73,.671),Tin.CREAM)
    for s:float in [-1.,1.]:
        t.bulb(Vector3(.28*s,.15,.597),.089,Tin.DEEP)
        t.bulb(Vector3(.127*s,-.092,.643),.179,Tin.WHITE)
        t.bulb(Vector3(.513*s,-.053,.508),.132,Tin.PINK)
    t.bulb(Vector3(.0,.029,.789),.098,Tin.CHERRY)
    bunny=t.fit(self,"Assistant")
    for s:float in [-1.,1.]:
        t=Tin.new()
        t.oval(Y*.397,Vector3(.224,.714,.181),Tin.CREAM)
        t.oval(Y*.388+.099*Z,Vector3(.151,.577,.123),Tin.PINK)
        ears.append(t.fit(bunny,"Ear",Y*.49+X*.289*s))
    t=Tin.new()
    t.rod(O,X*-1.574+Y*.541,.189,Tin.WOOD,8,.16)
    t.rod(-1.574*X+Y*.541,-2.059*X+Y*1.698,.174,Tin.WOOD,8,.142)
    var hold:=Vector3(-2.04,1.601,.09)
    t.oval(hold,Vector3(.488,.675,.479),band)
    t.bulb(hold+.396*X,.273,band)
    t.rod(hold-.588*Y+.143*X,hold-.333*Y+.102*X,.435,Tin.CREAM)
    var end:=hold+Vector3(-.671,2.381,.211)
    t.rod(hold,end,.146,VIOLET)
    t.star(end,.716,Tin.HONEY,5,.38)
    t.star(end+Z*.242,.399,Tin.LIGHT,5,.141)
    wand=t.fit(self,"Wand",Vector3(-1.913,3.768,.372))
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float)->void:
    var big:=maxf(approach,reply)
    var salute:=smoothstep(.04,.88,big)
    var jump:=smoothstep(.46,1.,big)
    wand.rotation.z=.076*cos(t*2.3)-salute*.308-.13*reply*sin(11.*t)
    mask.rotation.y=.14*sin(t*1.43)-.12*salute
    hat.position=Y*(8.69+2.4*salute)+X*(2.419*salute)+Z*.11
    hat.rotation.z=-salute*.686+.033*sin(2.*t)
    bunny.position=Y*(8.201+1.296*jump+.139*reply*absf(sin(t*8.)))
    bunny.rotation.z=.173*sin(t*3.79)
    bunny.visible=salute>.08
    for i in 2:
        var side:=i*2.-1.
        ears[i].rotation.z=-side*(1.39-jump*.966+.18*sin(t*6.+i))
