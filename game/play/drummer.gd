## Red Mesa's one-man band. The mallet heads trace circles about fixed
## elbows. Their low points just touch the skins of the two oil drums.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const O:=Vector3.ZERO
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const LEAF:=Color("378666")
const SUN:=Color("78b960")
const NEEDLE:=Color("e2db8a")
const PIVOT:=Vector3(2.128,5.077,1.49)
const PAD:=Vector3(3.59,3.14,1.49)
const START:=.388
const FINISH:=-.874
var arms:Array[MeshInstance3D]=[]
var skins:Array[MeshInstance3D]=[]
var hat:MeshInstance3D
var beak:MeshInstance3D

func assemble(key:int)->void:
    name="OilDrumSolo"
    var t:=Tin.new()
    t.rod(O,3.*Y,1.756,Tin.RED,16,2.372)
    t.rod(2.587*Y,2.951*Y,2.475,Tin.HONEY,16)
    t.rod(.285*Y,.648*Y,1.919,Tin.BLUE,16)
    for i in 16:
        var a:=TAU*i/16.
        var tr:=Basis(Y,a)
        t.block(Y*1.568+tr.z*2.107,Vector3(.595,.595,.101),Tin.CREAM,tr*Basis(X,.207)*Basis(Z,PI*.25))
    for i in 12:
        var v:=Basis(Y,TAU*i/12.).z
        var c:=LEAF.lightened(.047) if i%2 else LEAF
        t.rod(2.977*Y+1.05*v,8.15*Y+1.05*v,.519,c,9)
        t.bulb(8.146*Y+1.05*v,.526,c)
        for n in 4:
            var base:=Y*(3.409+n*.684)+v*1.545
            t.rod(base,base+Y*.125+v*.18,.056,NEEDLE,5,.006)
    t.oval(8.23*Y,Vector3(1.39,1.03,1.39),LEAF)
    t.rod(Y*5.643,Y*6.251,1.722,Tin.RED,16,1.674)
    t.cut(PackedVector2Array([Vector2(-1.104,.0),Vector2(1.27,.0),Vector2(.14,-1.452)]),
        Vector3(.0,5.86,1.755),1.,.12,Tin.RED)
    t.star(Vector3(.12,5.422,1.855),.327,Tin.HONEY)
    t.oval(Vector3(.0,7.155,1.58),Vector3(.341,.275,.315),SUN)
    for i in 2:
        var s:=i*2.-1.
        t.oval(Vector3(s*.582,7.579,1.474),Vector3(.185,.295,.215),Tin.INK)
        t.bulb(Vector3(s*.538,7.703,1.631),.086,Tin.WHITE)
        t.oval(Vector3(s*.431,7.003,1.684),Vector3(.606,.162,.172),Tin.INK,10,6,Basis(Z,.161*s))
        t.bulb(Vector3(s*.966,7.154,1.583),.144,Tin.INK)
        t.oval(Vector3(s*1.161,7.356,1.045),Vector3(.301,.194,.14),Tin.PINK,9,5,Basis(Y,s*.737))
        var elbow:=Vector3(PIVOT.x*s,PIVOT.y,PIVOT.z)
        var bend:=Vector3(2.147*s,4.143,-.022)
        t.rod(Vector3(s*.992,4.05,-.03),bend,.47,LEAF)
        t.bulb(bend,.466,LEAF)
        t.rod(bend,elbow,.477,LEAF)
        t.bulb(elbow,.478,SUN)
        var foot:=Vector3(s*PAD.x,0.,PAD.z)
        t.rod(foot,foot+Y*3.141,1.221,Tin.BLUE,14)
        for h in [.1,1.39,2.912]:
            t.rod(foot+Y*h,foot+Y*(h+.218),1.277,Tin.HONEY,14)
        for j in 10:
            var p:=foot+Basis(Y,TAU*j/10.).z*1.212
            t.rod(p+Y*.248,p+Y*2.969,.041,Tin.RED,5)
        var m:=Tin.new()
        m.rod(X*(-s*.3),X*(s*2.102),.101,Tin.BRASS,8,.127)
        m.bulb(X*(s*2.102),.329,Tin.CREAM)
        m.rod(X*(1.794*s),X*(1.938*s),.219,Tin.RED)
        arms.append(m.fit(self,"Mallet",elbow))
        m=Tin.new()
        m.rod(Y*-.033,Y*.038,1.189,Tin.CREAM,16)
        skins.append(m.fit(self,"Drum",foot+Y*3.14))
    t.fit(self,"BarrelCactus")
    t=Tin.new()
    t.rod(-.214*Y,.146*Y,2.457,Tin.WOOD,26,2.516)
    t.rod(.147*Y,.196*Y,2.543,Tin.HONEY,26)
    t.rod(.17*Y,Y*1.72,1.381,Color("b75828"),18,1.16)
    t.rod(.177*Y,.587*Y,1.409,Tin.CHERRY,18,1.352)
    t.star(Z*1.406+Y*.619,.499,Tin.HONEY,5,.18)
    # A small desert quail rides the brim. The crest tilts with the hat.
    t.oval(Vector3(.813,2.217,.095),Vector3(.676,.566,.454),Tin.DEEP)
    t.bulb(Vector3(.408,2.567,.17),.44,Tin.SEA)
    t.bulb(Vector3(.295,2.665,.544),.096,Tin.INK)
    t.rod(Vector3(.21,2.557,.33),Vector3(-.243,2.49,.54),.207,Tin.HONEY,7,.018)
    t.rod(Vector3(.41,2.94,.13),Vector3(.141,3.343,.15),.048,Tin.INK)
    t.bulb(Vector3(.132,3.336,.15),.113,Tin.DEEP)
    t.oval(Vector3(1.46,2.405,.041),Vector3(.454,.12,.161),Tin.BLUE,9,5,Basis(Z,.44))
    hat=t.fit(self,"Quail",Y*8.43)
    t=Tin.new()
    t.oval(O,Vector3(.369,.261,.106),Tin.INK)
    t.oval(Vector3(.0,-.114,.039),Vector3(.218,.114,.091),Tin.PINK)
    beak=t.fit(self,"Whistle",Vector3(0.,6.699,1.62))
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float)->void:
    var beat:=t*7.8
    var grin:=maxf(reply,approach)
    hat.rotation.z=.098+.177*sin(beat)+.147*grin
    hat.position.y=8.551+.146*absf(sin(beat))+.677*reply
    beak.scale.y=.165+.816*grin
    for i in 2:
        var s:=i*2.-1.
        var knock:=pow(maxf(.0,cos(beat+PI*i)),3.)
        arms[i].rotation.z=s*lerpf(START+.281*grin,FINISH,knock)
        skins[i].position.y=3.14-.042*knock
