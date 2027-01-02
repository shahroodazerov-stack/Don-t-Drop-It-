## Port Limone's lemon boat. The two paddle wheels share an axle,
## driven by the same crank. Local +Z is the bow and y=0 is the waterline.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const PEEL:=Color("ffb419")
const MILK:=Color("fff0cd")
const GUM:=Color("b3382a")
const BODY:=Color("a43e2a")
const NAVY:=Color("16455f")
const ROOF:=Color("236c66")
const ROPE:=Color("c47d37")
const TYRE:=Color("2b303c")
const SEAFOAM:=Color("71c7b1")
const PILOT:=Vector3(.0,.76,-.627)
const BENCH:=Vector3(.0,1.121,.969)
const PIPE:=Vector3(.0,3.217,-1.728)
const OUTLINE:=[
    Vector2(-.816,-2.297),Vector2(-1.064,-1.731),Vector2(-1.166,.422),
    Vector2(-1.013,1.514),Vector2(-.707,2.089),Vector2(.0,2.632),
    Vector2(.707,2.089),Vector2(1.013,1.514),Vector2(1.166,.422),
    Vector2(1.064,-1.731),Vector2(.816,-2.297)
]
var axle:Node3D
var pennant:Node3D
var exhaust:MultiMesh

static func _edge(g:Tin,lo:float,hi:float,bottom:float,top:float,col:Color) -> void:
    for i in OUTLINE.size():
        var a:Vector3=Vector3(OUTLINE[i].x,.0,OUTLINE[i].y)
        var b:Vector3=Vector3(OUTLINE[(i+1)%OUTLINE.size()].x,.0,OUTLINE[(i+1)%OUTLINE.size()].y)
        g.panel(a*bottom+Y*lo,a*top+Y*hi,b*top+Y*hi,b*bottom+Y*lo,col)
        if hi>.719:g.panel(b*top+Y*hi,a*top+Y*hi,Y*hi,Y*hi,ROPE)

func assemble(smoke:=true) -> void:
    name="Citrus"
    var g:=Tin.new()
    _edge(g,-.343,.126,.811,.95,BODY)
    _edge(g,.125,.524,.951,1.013,NAVY)
    _edge(g,.524,.618,1.027,1.044,PEEL)
    _edge(g,.618,.746,1.041,1.045,MILK)
    for side in [-1.,1.]:
        for pos in [.972,1.953]:
            var p:Vector3=Vector3(side*(1.231 if pos<1. else .876),.659,pos)
            g.pose=Transform3D(Basis(Y,side*(1.43 if pos<1. else .816)),p)
            g.ring(O,.249,.093,.144,TYRE,13)
            g.rod(Y*.377,Y*.166,.031,ROPE)
        g.pose=Transform3D.IDENTITY
        for z in [-1.331,.041]:
            var leg:=Vector3(side*.832,1.568,z)
            g.block(leg,Vector3(.141,1.785,.148),MILK)
        # Side covers shelter the paddle on the upstroke.
        g.block(Vector3(side*1.26,1.275,-.622),Vector3(.691,.111,1.671),NAVY)
        g.block(Vector3(side*1.26,1.362,-.622),Vector3(.719,.081,1.712),MILK)
    g.block(Vector3(.0,1.037,-.719),Vector3(1.803,.629,1.653),ROOF)
    g.block(Vector3(.0,1.38,-.719),Vector3(1.88,.113,1.692),PEEL)
    g.block(Vector3(.0,2.517,-.724),Vector3(2.298,.096,1.932),MILK)
    g.block(Vector3(.0,2.641,-.724),Vector3(2.348,.166,1.947),ROOF)
    g.block(Vector3(.0,2.779,-.724),Vector3(2.03,.158,1.73),ROOF)
    # Stack leans aft, with a brass band below the lip.
    var cap:=PIPE-Y*.389
    g.rod(PIPE-Y*2.491+Z*.278,PIPE,.218,TYRE,10,.191)
    g.rod(cap,PIPE-Y*.067,.211,BODY,10)
    g.rod(PIPE-Y*.061,PIPE+Y*.078,.252,PEEL,10,.261)
    g.rod(PIPE+Y*.076,PIPE+Y*.089,.198,TYRE,10)
    g.rod(Vector3(.0,.817,.017),Vector3(.0,1.586,-.264),.047,BODY)
    g.ring(Vector3(.0,1.59,-.237),.262,.047,.067,ROPE,15)
    for i in 3:
        var p:=Basis(Z,i*PI/3.)*X*.251
        g.rod(Vector3(.0,1.59,-.237)+p,Vector3(.0,1.59,-.237)-p,.022,ROPE)
    g.block(BENCH-Y*.073,Vector3(1.689,.146,.521),GUM)
    g.block(BENCH+Y*.126-Z*.294,Vector3(1.689,.455,.13),BODY)
    for side in [-1.,1.]:
        var at:Vector3=BENCH+X*.616*side
        g.block(at-Y*.218,Vector3(.117,.383,.314),NAVY)
        var p:=Vector3(.0,1.038,2.643)
        for v in [Vector3(side*.718,1.038,2.144),Vector3(side*1.037,1.038,1.52),Vector3(side*1.164,1.038,.373)]:
            g.rod(p,v,.033,MILK,5)
            g.rod(v,v-Y*.312,.039,MILK,5)
            p=v
    g.rod(Z*2.647+Y*.698,Z*2.647+Y*1.157,.069,MILK)
    g.rod(Y*2.718,Y*3.851,.031,ROPE)
    g.bulb(Y*3.839,.084,PEEL)
    g.rod(Vector3(.0,2.473,.242),Vector3(.0,2.473,.327),.222,NAVY,12)
    g.rod(Vector3(.0,2.473,.322),Vector3(.0,2.473,.36),.169,Color(.933,.8,.404,.258),12)
    g.fit(self,"Deck")
    var flag:=Tin.new()
    flag.cut(PackedVector2Array([Vector2(.0,.047),Vector2(-.827,.114),Vector2(-.574,-.098),Vector2(-.901,-.34),Vector2(.0,-.36)]),O,1.,.044,GUM)
    flag.oval(Vector3(-.297,-.172,.027),Vector3(.141,.114,.052),PEEL)
    pennant=flag.fit(self,"Windsock",Y*3.69)
    _paddles()
    if smoke:_clouds()

func _paddles() -> void:
    var paddle:=Tin.new()
    paddle.rod(X*1.72,-X*1.72,.115,TYRE)
    for side in [-1.,1.]:
        var p:Vector3=X*side*1.482
        paddle.pose=Transform3D(Basis(Y,side*PI*.5),p)
        paddle.ring(O,.71,.084,.166,GUM,18)
        paddle.bulb(Z*.142,.181,PEEL)
        for i in 8:
            var blade:=Basis(Z,i*TAU/8.)
            paddle.rod(O,blade*X*.61,.05,BODY,6)
            paddle.block(blade*X*.659,Vector3(.201,.106,.447),PEEL,blade)
    axle=paddle.fit(self,"Crank",Vector3(.0,.461,-.606))

func _clouds() -> void:
    var steam:=Tin.new()
    steam.oval(O,Vector3(.258,.222,.265),MILK,7,4)
    steam.bulb(Z*.182+Y*.069,.149,MILK)
    exhaust=MultiMesh.new()
    exhaust.transform_format=MultiMesh.TRANSFORM_3D
    exhaust.mesh=steam.mesh()
    exhaust.instance_count=6
    exhaust.custom_aabb=AABB(PIPE-Vector3(1.,.0,2.86),Vector3(2.,3.56,3.573))
    var funnel:=MultiMeshInstance3D.new()
    funnel.multimesh=exhaust
    funnel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(funnel)

func pull(t:float,distance:float,whistle:bool) -> void:
    axle.rotation.x=distance/.701
    pennant.rotation.y=-.51+.22*sin(t*7.)+.14*sin(t*13.87)
    if not exhaust:return
    for i in exhaust.instance_count:
        var u:=fposmod(t*.623+i*.16667,1.)
        var p:=PIPE+Vector3(.24*sin(6.*u+2.)*u,(3.2 if whistle else 2.413)*u,-1.8*u*u)
        var size0:float=(.421+1.092*u)*(1.-smoothstep(.739,.993,u))
        exhaust.set_instance_transform(i,Transform3D(Basis(Y,u*4.877).scaled(Vector3.ONE*size0),p))
