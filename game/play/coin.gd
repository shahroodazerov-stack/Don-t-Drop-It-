## One double-sided token for road lines and spilled tips. The star is
## stamped into the brass, with a polished lip on the rim to catch the sun.
extends RefCounted
const EDGES:=20
const FACE:=.046
const RIM:=.374
static var token:ArrayMesh

static func mesh() -> ArrayMesh:
    if token:return token
    var tool:=SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    tool.set_smooth_group(-1)
    for i in EDGES:
        var a:=_point(i,RIM,.034)
        var b:=_point(i,RIM,-.034)
        var c:=_point(i+1,RIM,-.034)
        var d:=_point(i+1,RIM,.034)
        _band(tool,a,b,c,d,Color("e49127") if i%2 else Color("f4ac31"))
    for side in [1.,-1.]:
        var turn:=Basis.from_scale(Vector3(side,1.,side))
        for i in EDGES:
            var a:=turn*_point(i,.285,FACE)
            var b:=turn*_point(i,.308,.069)
            var c:=turn*_point(i,.343,.069)
            var d:=turn*_point(i,RIM,.034)
            _band(tool,a,b,turn*_point(i+1,.308,.069),turn*_point(i+1,.285,FACE),Color("cc7416"))
            _band(tool,b,c,turn*_point(i+1,.343,.069),turn*_point(i+1,.308,.069),Color("ffea88"))
            _band(tool,c,d,turn*_point(i+1,RIM,.034),turn*_point(i+1,.343,.069),Color("ffbb35"))
        for k in 10:
            var i:=k*2
            var a:=turn*_point(i,.25 if k%2==0 else .135,FACE)
            var b:=turn*_point(i+2,.135 if k%2==0 else .25,FACE)
            var c:=turn*_point(i+1,.285,FACE)
            # Share edges with the star. No overlapping coplanar discs.
            tool.set_color(Color("f9a421"))
            _triangle(tool,a,turn*_point(i,.285,FACE),c)
            _triangle(tool,a,c,b)
            _triangle(tool,b,c,turn*_point(i+2,.285,FACE))
            var aa:=turn*_point(i,.222 if k%2==0 else .112,.072)
            var bb:=turn*_point(i+2,.112 if k%2==0 else .222,.072)
            _band(tool,aa,a,b,bb,Color("ffe15f") if b.x>a.x else Color("d27f17"))
            tool.set_color(Color("fff6c1"))
            _triangle(tool,turn*Vector3(0.,0.,.081),aa,bb)
    var gold:=StandardMaterial3D.new()
    gold.vertex_color_use_as_albedo=true
    gold.vertex_color_is_srgb=true
    gold.roughness=.34
    gold.metallic=.21
    gold.emission_enabled=true
    gold.emission=Color("fff1ae")
    gold.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
    gold.emission_energy_multiplier=.44
    tool.set_material(gold)
    tool.generate_normals()
    tool.index()
    token=tool.commit()
    return token

static func _point(i:int,r:float,z:float) -> Vector3:
    var a:=float(i%EDGES)*TAU/EDGES
    return Vector3(r*sin(a),r*cos(a),z)

static func _band(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,hue:Color) -> void:
    tool.set_color(hue)
    _triangle(tool,a,b,c)
    _triangle(tool,a,c,d)

static func _triangle(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3) -> void:
    tool.add_vertex(a)
    tool.add_vertex(b)
    tool.add_vertex(c)
