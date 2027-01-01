## Joinery for the village loading stages. All dimensions are in metres.
## The stage and paving each draw as a single surface, even for long loads.
extends RefCounted
const TIMBER:=preload("res://materials/prints/Quarter_sawn.png")
const STONE:=preload("res://materials/prints/Aggregate.png")
const HONEY:=["dc9b58","e3aa6d","d49055","e8ac63","df9f61","e6a263","d99358"]
const OAK:=Color("775038")
const IRON:=Color("513a35")
const BRASS:=Color("e6a341")
const SPADE:=Color("624638")
const CAP:=Color("ffe5a7")

var _mesh:=SurfaceTool.new()
var _offset:=Vector2.ZERO

func _init() ->void:
    _mesh.begin(Mesh.PRIMITIVE_TRIANGLES)

func _finish(parent:Node3D,label:String,print_map:Texture2D) -> MeshInstance3D:
    var paint:=StandardMaterial3D.new()
    paint.vertex_color_use_as_albedo=true
    paint.vertex_color_is_srgb=true
    paint.roughness=.85
    paint.albedo_texture=print_map
    _mesh.set_material(paint)
    _mesh.index()
    var result:=MeshInstance3D.new()
    result.name=label
    result.mesh=_mesh.commit()
    parent.add_child(result)
    return result

func _point(p:Vector3,n:Vector3) -> void:
    var uv:=Vector2(p.x,p.z)
    if absf(n.y)<.6:uv=Vector2(p.z if absf(n.x)>.7 else p.x,p.y)
    _mesh.set_uv(_offset+uv*Vector2(.54,1.05))
    _mesh.add_vertex(p)

func _face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color) -> void:
    var n:=(c-a).cross(b-a).normalized()
    _mesh.set_normal(n)
    _mesh.set_color(tint)
    _point(a,n)
    _point(b,n)
    _point(c,n)
    _point(a,n)
    _point(c,n)
    _point(d,n)

func _rim(at:Vector3,wide:float,deep:float) -> PackedVector3Array:
    return PackedVector3Array([at+Vector3(-wide,0.,-deep),at+Vector3(wide,0.,-deep),
        at+Vector3(wide,0.,deep),at+Vector3(-wide,0.,deep)])

# Most of the camera time is spent grazing the lip of the board. Bevel it
# and catch the sky along the grain, keeping the contact plane exactly level.
func _block(top:Vector3,span:Vector3,tint:Color,rounding:=.0) -> void:
    var half:=span*.5
    var lip:=_rim(top,half.x-rounding,half.z-rounding)
    var edge:=_rim(top-Vector3.UP*rounding,half.x,half.z)
    var foot:=_rim(top-Vector3.UP*span.y,half.x,half.z)
    _face(lip[0],lip[1],lip[2],lip[3],tint)
    for i in 4:
        var next:=(i+1)%4
        if rounding>0.:_face(lip[i],edge[i],edge[next],lip[next],tint.lightened(.2))
        _face(edge[i],foot[i],foot[next],edge[next],tint.darkened(.1))

func _peg(at:Vector3) -> void:
    var n:=Vector3.UP
    _mesh.set_normal(n)
    _mesh.set_color(IRON)
    for k in 8:
        _point(at,n)
        _point(at+Vector3(cos(k*PI*.25),0.,sin(k*PI*.25))*.023,n)
        _point(at+Vector3(cos((k+1)*PI*.25),0.,sin((k+1)*PI*.25))*.023,n)
    var r:=_rim(at+n*.0018,.009,.009)
    _face(r[0],r[1],r[2],r[3],BRASS)

func stage(parent:Node3D,span:Vector3,h:float,coat:Color) -> MeshInstance3D:
    var x:=span.x*.5
    var z:=span.z*.5
    var count:=clampi(ceili(span.z/.32),5,32)
    var pitch:=(span.z-.034)/count
    # Two continuous skids with three saddle blocks each. Set the feet into
    # the shoulder so the boards can spring a few centimetres either way.
    for s:float in [-1.,1.]:
        var axis:=s*(x-.19)
        for end:float in [-1.,0.,1.]:
            _block(Vector3(axis,h-.235,(z-.3)*end),Vector3(.31,h+.08,.36),SPADE,.014)
        _block(Vector3(axis,h-.173,0.),Vector3(.21,.15,span.z-.18),OAK,.014)
    _block(Vector3(0.,h-.046,0.),Vector3(span.x,.143,span.z),coat,.016)
    for j in count:
        var center:=(j+.5-.5*count)*pitch
        _offset=Vector2(fmod(.618*j,1.),.41*j)
        _block(Vector3(0.,h,center),Vector3(span.x-.062,.05,pitch-.009),Color(HONEY[j%HONEY.size()]),.011)
        for s:float in [-1.,1.]:
            _peg(Vector3(s*(x-.19),h+.0029,center))
    _offset=Vector2.ZERO
    for s:float in [-1.,1.]:
        for end:float in [-1.,1.]:
            _block(Vector3(s*(x-.126),h-.063,end*z),Vector3(.237,.107,.036),BRASS,.008)
            _block(Vector3(s*(x-.126),h-.088,end*(z+.019)),Vector3(.151,.052,.013),CAP)
            _block(Vector3(s*x,h-.063,end*(z-.122)),Vector3(.036,.107,.24),BRASS,.008)
    return _finish(parent,"Boardwalk",TIMBER)

func paving(parent:Node3D,center:Vector3,size:Vector3,base:Color) -> MeshInstance3D:
    # The building is authored against y=0. Mortar sits below the coping
    # stones. Keep their upper faces clear of the sill and moving doors.
    var h:=.5*size.y
    var columns:=clampi(roundi(size.x/1.46),2,12)
    var rows:=clampi(roundi(size.z/.94),2,16)
    var pitch:=Vector3(size.x/columns,.079,size.z/rows)
    _block(Vector3(0.,h-.035,0.),Vector3(size.x-.03,size.y-.035,size.z-.03),base.darkened(.28),.025)
    for i in columns:
        for j in rows:
            var p:=Vector3((i+.5-.5*columns)*pitch.x,h,(j+.5-.5*rows)*pitch.z)
            var tint:=base.darkened(.014*((i*29+j*7+i*j*11)%5))
            _block(p,pitch-Vector3(.009,0.,.009),tint,.012)
    var foot:=_finish(parent,"StoneFooting",STONE)
    foot.position=center
    return foot

func corral(parent:Node3D,span:Vector3,side:float) -> void:
    var z:=span.z*.48
    var rail:=-side*span.x*.472
    var cream:=Color("f6dca3")
    for end:float in [-1.,1.]:
        for x:float in [0.,rail]:
            _block(Vector3(x,1.07,end*z),Vector3(.156,1.19,.156),OAK,.024)
            _block(Vector3(x,1.12,end*z),Vector3(.185,.088,.185),cream,.026)
            _block(Vector3(x,.2,end*z),Vector3(.164,.195,.164),IRON,.01)
        for y:float in [.45,.88]:
            _block(Vector3(rail*.5,y,end*z),Vector3(absf(rail),.161,.098),cream,.013)
    for y:float in [.45,.88]:
        _block(Vector3(rail,y,0.),Vector3(.098,.161,z*2.),cream,.013)
    _finish(parent,"Fencing",TIMBER)

func parking(parent:Node3D,span:Vector3) -> void:
    var straw:=Color("ffef9c")
    _block(Vector3.UP*.002,Vector3(span.x,.252,span.z),Color("969792"),.037)
    for s:float in [-1.,1.]:
        _block(Vector3((span.x*.5-.19)*s,.006,0.),Vector3(.104,.004,span.z-.31),straw)
    var turn:=Basis(Vector3.UP,.61)
    for j in 6:
        var at:=Vector3((j-2.5)*.442,.006,span.z*.5-.27)
        var p:=_rim(Vector3.ZERO,.086,.135)
        _face(at+turn*p[0],at+turn*p[1],at+turn*p[2],at+turn*p[3],straw)
    _finish(parent,"Parking",STONE)
