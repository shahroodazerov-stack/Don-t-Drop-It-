## Sheltered water. Establish a waterline and a low quay in the frame
## of the surveyed lot. Swimmers and the moored models share the waves.
extends "res://play/workshop.gd"
const Weather:=preload("res://play/weather.gd")
const FOAM:=Color("fff4ce")
const JADE:=Color("279794")
const LEMON:=Color("ffb533")
const RUBBER:=Color("27283f")
const TARP:=Color("0e5e7b")
const FLAG:=Color("d74332")
const BUFF:=Color("dbab79")
const WAKE:=Color("91e9df")
const SALT:=Color("e6dfbc")
const LEVEL:=.058
var ripples:MultiMesh
var froth:MultiMesh

func pool(p:Vector3,span:float,depth:float,edging:=true) -> void:
    var sea:=PlaneMesh.new()
    sea.size=Vector2(span,depth)
    sea.subdivide_depth=ceili(depth)
    sea.material=town.valley.sky.stream
    var body:=MeshInstance3D.new()
    body.mesh=sea
    body.transform=Transform3D(site.frame,site.center+site.frame*(p+Y*LEVEL))
    body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    body.visibility_range_end=150.
    town.add_child(body)
    site.pool=body
    if not edging:return
    for i in [-1.,1.]:
        var rail:Vector3=p+X*span*.5*i
        g.block(rail,Vector3(.369,.392,depth+.288),IRON)
        g.block(rail+Y*.224,Vector3(.434,.133,depth+.404),BUFF)
        var lip:Vector3=p+Z*depth*.5*i
        g.block(lip,Vector3(span,.341,.293),BARK)
        g.block(lip+Y*.18,Vector3(span,.117,.331),BUFF)
        for j in 6:
            var post:=lip+X*span*(j/5.-.5)
            g.rod(post,post+Y*.444,.172,BARK)
            g.rod(post+Y*.442,post+Y*.516,.177,CUT_WOOD)

const CUT_WOOD:=Color("dfa668")
func height(p:Vector3,t:float) -> float:
    var world:Vector3=site.center+site.frame*p
    return LEVEL+Weather.stream_level(site.pool,world,t-moment).x

func jetty(x:float,z:float,width:float,depth:float,y:=.446,col:=REED) -> void:
    var planks:=ceili(depth/.378)
    var thick:=depth/planks
    var at:=Vector3(x,y,z)
    for i in planks:
        var p:=at+Z*((i+.5)*thick-depth*.5)-Y*.097
        g.block(p,Vector3(width,.193,thick-.012),col.lightened((i*47%11)*.012))
    for side in [-1.,1.]:
        var p:Vector3=at+X*(width*.5-.254)*side
        g.block(p-Y*.264,Vector3(.28,.197,depth),BARK)
        for j in (floori(depth/3.)+2):
            var q:=p+Z*(depth-.19)*(j/float(floori(depth/3.)+1)-.5)
            g.rod(q-Y*y,q+Y*.427,.132,BARK)
            g.rod(q+Y*.257,q+Y*.361,.148,CUT_WOOD)
            g.rod(q+Y*.422,q+Y*.459,.123,PAPER)

func buoy(at:Vector3,size:float,yaw:=.0,base:=false) -> void:
    g.pose=Transform3D(Basis(Y,yaw),at)
    if base:
        g.rod(-Y*1.62-Z*.163,-Z*.163+Y*.331,.097,BARK)
        g.block(-Z*.196,Vector3(1.214,.146,.185)*size,BARK)
    g.ring(O,.499*size,.157*size,.169*size,FLAG,20)
    for i in 4:
        var rot:=Basis(Z,i*PI*.5+.436)
        g.block(rot*X*.418*size,Vector3(.166,.196,.177)*size,FOAM,rot)
    g.pose=Transform3D.IDENTITY

func rings(count:int) -> void:
    var r:=Tin.new()
    r.pose=Transform3D(Basis(X,PI*.5),O)
    r.ring(O,1.,.055,.027,WAKE,22)
    ripples=_many(r,"Ripples",count)

func ripple(i:int,at:Vector3,r:float,t:float) -> void:
    var p:=at
    p.y=height(p,t)+.042
    var basis:=Basis.IDENTITY.scaled(Vector3(r,.92,r*.726))
    ripples.set_instance_transform(i,Transform3D(basis,p))

func drops(count:int) -> void:
    var m:=Tin.new()
    m.oval(O,Vector3(.078,.178,.081),FOAM,6,4)
    froth=_many(m,"Spray",count)

func splash(start:int,n:int,at:Vector3,age:float,scale0:float) -> void:
    for i in n:
        var u:=clampf(age-.016*(i%5),.0,1.)
        var b:=Basis(Y,i*2.4)
        var p:=at+b*Z*scale0*(.334+u*(1.21+.183*(i%4)))
        p.y+=scale0*(4.36+.498*(i%7))*u*(1.-u)
        var m:=(b*Basis(X,u*PI)).scaled(Vector3.ONE*sin(PI*u)*scale0)
        froth.set_instance_transform(start+i,Transform3D(m,p))
