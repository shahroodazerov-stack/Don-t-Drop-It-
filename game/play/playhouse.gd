## Riverton's sign painter worked the late show. Neon letters, dancing paws
## and a sardine that travels along a brass track over the cat's head.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const MAUVE:=Color("412442")
const COAT:=Color("24314c")
const SIGN:=Color(1.,.277,.244,.0)
const GLASS:=Color(.16,.992,.937,.0)
const VELVET:=Color("a01b41")
const TYPE:=[
    [[-.49,-.65],[-.44,.65],[.0,-.08],[.44,.65],[.49,-.65]],
    [[.41,-.65],[-.41,-.65],[-.41,.65],[.41,.65]],
    [[-.4,.41],[-.17,.65],[.17,.65],[.4,.41],[.4,-.41],[.17,-.65],[-.17,-.65],[-.4,-.41],[-.4,.41]],
    [[-.63,.65],[-.325,-.65],[.0,.147],[.325,-.65],[.63,.65]]]
var cat:MeshInstance3D
var pupils:Array[MeshInstance3D]=[]
var fish:MeshInstance3D
var paws:Array[MeshInstance3D]=[]
var lights:Array[MeshInstance3D]=[]
var start:=.0

func assemble(key:int)->void:
    name="MidnightMatinee"
    start=.32*key
    var t:=Tin.new()
    t.block(Y*3.69-Z*.75,Vector3(8.17,7.38,2.06),MAUVE)
    for i in 3:
        t.block(Y*6.372+Z*.097,Vector3(8.-i*.63,3.4+.771*i,.77),VELVET)
    t.block(Y*1.95+Z*.355,Vector3(7.2,3.91,.66),Tin.CHERRY)
    for i in 10:
        var p:=X*((i-4.5)*.638)+Z*.53
        t.rod(p,p+Y*3.669,.39,VELVET if i%2 else Tin.RED,9)
    for s:float in [-1.,1.]:
        t.block(X*3.79*s+Y*3.227+Z*.643,Vector3(.677,6.58,.82),Tin.DEEP)
        for j in 3:
            t.rod(Vector3(s*(3.533+j*.236),.25,1.089),Vector3(s*(3.533+j*.236),7.25,1.089),.057,GLASS)
        t.star(X*3.77*s+Y*7.37+Z*1.182,.799,Tin.LIGHT,6,.151)
    t.block(Y*4.054+Z*1.268,Vector3(9.223,2.444,2.255),Tin.CHERRY)
    t.block(Y*4.054+Z*2.452,Vector3(8.771,2.049,.146),Tin.DEEP)
    for sign0:float in [-1.,1.]:
        t.rod(Vector3(-4.523,4.054+1.216*sign0,2.393),Vector3(4.523,4.054+1.216*sign0,2.393),.063,Tin.LIGHT)
    for i in 4:
        var p:=Vector3((i-1.5)*1.684-.109,4.054,2.591)
        var last:=Vector3.ZERO
        for q:Array in TYPE[i]:
            var pt:Vector3=p+X*q[0]+Y*q[1]
            if last!=O:t.rod(last,pt,.095,SIGN)
            t.bulb(pt,.093,SIGN)
            last=pt
        if i==1:t.rod(p-X*.41,p+X*.185,.095,SIGN)
    for i in 18:
        var a:=.08+(PI-.16)*i/18.
        var b:=.08+(PI-.16)*(i+1)/18.
        t.rod(Vector3(3.46*cos(a),9.066+2.86*sin(a),-.475),
            Vector3(3.46*cos(b),9.066+2.86*sin(b),-.475),.059,Tin.BRASS,5)
    t.fit(self,"Stage")
    for j in 2:
        t=Tin.new()
        for i in 12:
            for sign0:float in [-1.,1.]:
                var x:float=.363*(2*i-11+(j if sign0>0. else -j))
                t.bulb(Vector3(x,4.054+sign0*.952,2.532),.073,Tin.LIGHT)
        lights.append(t.fit(self,"Footlights"))
    t=Tin.new()
    t.oval(O,Vector3(2.561,2.167,1.037),COAT,22,12)
    for s:float in [-1.,1.]:
        var ear:=PackedVector2Array([Vector2(s*2.407,.264),Vector2(s*2.041,3.086),Vector2(s*.348,1.37)])
        t.cut(ear,O,1.,.96,COAT,MAUVE)
        t.cut(ear,Vector3(.473*s,.492,.539),.667,.109,Tin.PINK)
        t.oval(Vector3(.952*s,.209,.939),Vector3(.611,.798,.213),Tin.LIGHT,15)
        t.oval(Vector3(.422*s,-.677,1.),Vector3(.594,.42,.273),Tin.CREAM)
        for j in 3:
            var a:=Vector3(1.02*s,-.56-j*.133,1.)
            t.rod(a,a+X*1.77*s+Y*(.4-.408*j),.041,GLASS,5)
    t.heart(Vector3(0.,-.45,1.358),.34,Tin.PINK)
    for s:float in [-1.,1.]:
        t.oval(Vector3(.592*s,-1.89,.88),Vector3(.636,.436,.247),Tin.RED,12,6,Basis(Z,s*.207))
    t.bulb(Vector3(.0,-1.893,1.196),.323,Tin.HONEY)
    cat=t.fit(self,"Soloist",Y*7.631+Z*.631)
    for s:float in [-1.,1.]:
        t=Tin.new()
        t.oval(O,Vector3(.219,.411,.124),Tin.INK,10)
        t.bulb(Vector3(-.068,.23,.117),.09,Tin.WHITE)
        pupils.append(t.fit(cat,"Eyes"))
        t=Tin.new()
        t.oval(Y*.547,Vector3(.52,1.047,.369),COAT)
        t.bulb(Y*1.517,.622,Tin.WHITE)
        for n in 3:t.bulb(Y*1.577+Z*.404+X*(n-1)*.326,.237,Tin.CREAM)
        paws.append(t.fit(self,"Paw",Vector3(s*2.311,5.786,1.709)))
    t=Tin.new()
    t.oval(O,Vector3(1.051,.534,.296),GLASS,14)
    t.cut(PackedVector2Array([Vector2(-.764,.0),Vector2(-1.727,.651),Vector2(-1.515,.0),Vector2(-1.727,-.651)]),O,1.,.224,Tin.LIGHT)
    for side:float in [-1.,1.]:
        t.oval(Vector3(.497,.089,side*.249),Vector3(.131,.131,.108),Tin.DEEP)
        for i in 3:t.rod(Vector3(-.417+i*.215,.213,.257*side),Vector3(-.585+i*.215,-.149,.287*side),.044,Tin.BLUE,5)
    fish=t.fit(self,"FlyingFish")
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float)->void:
    var turn:=t*1.577+start
    var drift:=sin(turn)
    var a:=PI*.5+drift*1.417
    fish.position=Vector3(3.46*cos(a),9.066+2.86*sin(a),.021)
    fish.rotation.z=-.326*sin(turn*2.)
    fish.rotation.y=PI*.5*(1.+tanh(cos(turn)*5.))
    cat.rotation.z=-.162*drift
    for i in 2:
        var s:=2.*i-1.
        var interested:=.53+.47*approach
        pupils[i].position=Vector3(.952*s-.266*drift*interested,.316+.156*interested,1.144)
        var bat:=smoothstep(.0,.75,-s*drift)*interested
        paws[i].rotation.z=s*(-.567+.497*bat+.627*reply*sin(11.1*t))
        paws[i].position.y=5.76+1.549*bat
        lights[i].visible=(floori(t*4.)+i)%2==0 or reply>.03
