## A carp streamer. Three tapered sections and a forked tail turn around
## the wire mouth. The current is visible before it reaches the truck.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const TANGELO:=Color("ee5522")
const PAPER:=Color("ffefc8")
const EDGE:=Color("a52828")
const OCHRE:=Color("d88b1f")
const WILLOW:=Color("48684d")
const FALL:=Color("d78322")
const GRIT:=Color("d29058")
const LAKE:=Color("24667d")
const WHIRLS:=17

var joints:Array[MeshInstance3D]=[]
var swirls:MultiMesh
var stop:Dictionary
var blow:=1.
var span:=3.
var scale0:=1.
var at:=O
var origin:=Transform3D.IDENTITY
var sections:Array[Transform3D]=[]

func build(d,rig,site:Dictionary)->void:
    stop=site
    blow=site.side
    name="Kite"+str(site.n)
    var road=d.route
    span=road.width(site.s)
    scale0=clampf(road.span,1.,1.46)
    var local:Transform3D=road.frame(site.s,.0)
    origin=Transform3D(Basis(-local.basis.x,local.basis.y,-local.basis.z),local.origin)
    transform=origin
    var height:=maxf(4.2,rig.height+1.35)
    at=Vector3(-blow*(span+.96),height,.0)
    var post:=Tin.new()
    var foot:=at-height*Y
    post.rod(foot-Y*1.48,foot+Y*.19,.324,Tin.DEEP,10)
    post.rod(foot+Y*.113,at+Y*.19,.124,Tin.WOOD,10,.076)
    post.rod(foot+Y*.26,foot+Y*1.93,.157,Tin.PINE,9,.117)
    for i in 4:
        var p:=foot+Y*(.281+.407*i)
        post.rod(p,p+Y*.111,.158,Tin.HONEY,9)
    post.rod(at-Y*.246,at+Y*.256,.108,LAKE,12)
    post.bulb(at+Y*.322,.154,Tin.HONEY)
    post.rod(at+Y*.455,at+Y*.982,.04,Tin.BRASS,8)
    # On a calm day even the little vane knows its way to the sea.
    post.cut(PackedVector2Array([Vector2(.0,.19),Vector2(.75,.0),Vector2(.0,-.18)]),at+Y*.813,blow,.055,Tin.RED)
    post.fit(self,"Ferrule")
    _sew()
    _flakes(d)

func _sew()->void:
    var a:=Tin.new()
    for i in 4:
        var v:=Basis(X,i*PI*.5)*Y
        a.rod(O,X*.722+v*.479,.014,Tin.CREAM,5)
    a.ring(O,.106,.029,.036,Tin.BRASS,12)
    a.rod(X*.686,X*1.486,.489,TANGELO,16,.452)
    a.rod(X*.658,X*.747,.504,Tin.HONEY,16)
    a.rod(X*.64,X*.664,.426,EDGE,16)
    a.rod(X*.636,X*.647,.32,Tin.DEEP,16)
    a.rod(X*1.38,X*1.524,.47,PAPER,16)
    for n:float in [-1.,1.]:
        var socket:=Vector3(1.063,.099,.443*n)
        a.oval(socket,Vector3(.232,.221,.063),Tin.WHITE,12,6)
        a.oval(socket+Vector3(-.021,.0,n*.051),Vector3(.14,.144,.049),Tin.INK)
        a.bulb(socket+Vector3(-.091,.041,n*.091),.05,Tin.WHITE)
        a.oval(Vector3(1.194,-.169,n*.424),Vector3(.096,.042,.041),Tin.PINK)
    a.rod(Vector3(1.21,.413,.0),Vector3(1.464,.654,.0),.128,EDGE,7,.028)
    joints.append(a.fit(self,"Mouth"))
    for i in 3:
        a=Tin.new()
        var r:=.461-i*.071
        a.rod(O,X*.751,r,TANGELO,14,r-.071)
        a.rod(-X*.063,X*.197,r+.02,PAPER,14,r+.004)
        a.rod(X*.192,X*.216,r+.006,Tin.BRASS,14)
        for j in 2:
            var base:=Basis(X,j*.472)
            for k in 6:
                var u:=base*Basis(X,k*TAU/6.)
                var p:=u.y*(r-.028-.022*j)+X*(.359+j*.242)
                a.oval(p,Vector3(.117,.034,.139),Tin.HONEY if not j else EDGE,7,4,u)
        if i==0:
            for side:float in [-1.,1.]:
                var fin:=Vector3(.428,-r*.74,side*r*.801)
                a.oval(fin,Vector3(.306,.049,.17),EDGE,9,5,Basis(Z,-.63)*Basis(X,side*.74))
        joints.append(a.fit(self,"Silk"))
    a=Tin.new()
    a.rod(-X*.039,X*.186,.279,PAPER,12,.24)
    var tail:=PackedVector2Array([Vector2(.0,.187),Vector2(.889,.466),Vector2(.504,.0),
        Vector2(.889,-.466),Vector2(.0,-.187)])
    a.cut(tail,X*.073,1.,.127,Tin.RED,EDGE)
    for i:float in [1.,-1.]:
        var p:=Vector3(.848,.384*i,.0)
        a.rod(X*.152+Y*i*.135,p,.042,Tin.HONEY,7,.021)
    joints.append(a.fit(self,"Fork"))

func _flakes(d)->void:
    var t:=Tin.new()
    var seed0:Color=[FALL,WILLOW,PAPER,Tin.WHITE,GRIT,Tin.CREAM,Tin.HONEY][d.job.zone]
    if d.job.zone in [3,6]:
        t.star(O,.14,seed0,5,.033)
    elif d.job.zone==5:
        # Pages escaping an edition of the evening paper.
        t.block(O,Vector3(.282,.322,.018),seed0)
        t.block(Vector3(.0,.096,.014),Vector3(.209,.049,.019),Tin.RED)
        for k in 3:
            t.block(Vector3(.0,.02-.051*k,.014),Vector3(.213,.024,.019),Tin.INK)
    else:
        t.oval(O,Vector3(.191,.024,.091),seed0,6,4)
        t.rod(-X*.247,X*.107,.013,Tin.HONEY,4,.007)
    var pieces:=MultiMeshInstance3D.new()
    swirls=MultiMesh.new()
    swirls.transform_format=MultiMesh.TRANSFORM_3D
    swirls.instance_count=WHIRLS
    swirls.mesh=t.mesh()
    pieces.multimesh=swirls
    pieces.name="Scattered"
    pieces.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(pieces)
    var gust:float=d.twist.errand.GUST
    for i in WHIRLS:
        var s:float=stop.s+fposmod(i*7.322,gust)
        var f:Transform3D=d.route.frame(s,.0)
        sections.append(origin.affine_inverse()*Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z),f.origin))

func tick(d,clock:float)->void:
    var gap:float=stop.s-d.s
    visible=gap<106. and gap> -44.
    if not visible:return
    var phase:float=clock*8.6+stop.n
    var slack:=smoothstep(1.,32.,gap)*.26
    var age:float=d.time-stop.time if stop.hit else -1.
    if age>0.:slack=smoothstep(.0,.612,age)*.4
    var tip:=at
    for i in joints.size():
        var turn:=sin(phase-i*.91)*(.087+.068*i)-slack+.079
        var yaw:=sin(phase*.55-i*.82)*(.155+.067*i)
        var pose:=Basis(Y,yaw+(PI if blow<0. else .0))*Basis(Z,turn)
        pose=pose.scaled(Vector3.ONE*scale0)
        joints[i].transform=Transform3D(pose,tip)
        tip+=pose.x*(1.476 if i==0 else .714)
    if gap>41. or gap< -38.:
        swirls.visible_instance_count=0
        return
    swirls.visible_instance_count=WHIRLS
    for i in WHIRLS:
        var u:=fposmod(clock*(.72+.053*(i%7))+i*.321,1.)
        var drift:=sin(u*PI)*sin(2.2*phase+i)*.456
        var h:=.205+drift*.322+sin(u*PI)*(.58+.353*(i%6))
        var x:=blow*(u*2.-1.)*(span+1.19)
        var roll:=Basis(X,u*13.+i)*Basis(Z,u*7.91)*Basis(Y,drift)
        var size:=minf(.94,7.*minf(u,1.-u))*(1.+(i%4)*.193)
        var pose:=Transform3D(roll.scaled(Vector3.ONE*size),Vector3(x,h,drift))
        swirls.set_instance_transform(i,sections[i]*pose)
