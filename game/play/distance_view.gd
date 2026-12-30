## The far country is stage scenery: sheets of card cut out with scissors, stood
## one behind another round the road, each a little paler than the one in front.
extends Node3D

const Handmade := preload("res://inspection/handmade.gd")
# Per district: far rock, near rock, snow or cap, hills, firs.
const SHEETS := [
    ["8296a8","5f7689","f4ecdc","8ea468","4d7160"],
    ["a98f97","7d6a7c","f3ddc6","a99a55","5a6b4c"],
    ["8fa9b4","6c8b97","f3ead6","8fae7c","4f7f72"],
    ["93abc4","7090b0","fbf6ea","b9cbd6","4f7384"],
    ["d79a72","b8694e","f1cf96","d0955f","8b6a48"],
    ["a5a0b4","7e7c96","f1e2d2","9aa66b","56705c"],
    ["b4808a","8e5a6b","ecc59c","b08a64","66605a"],
]
const MOON := ["39426b","2c3459","8d95c0","333f58","222b49"]
const MIST := ["dbe6e2","f0d9c2","dcebe6","e4eef2","f4d8b4","f0dccb","e6c6b6"]
# Radius, cut (0 crags, 1 hills, 2 firs), height, drop below the edge, sheet colour, haze.
const LAYERS := [[405.,0,72.,150.,0,.50],[352.,0,50.,130.,1,.34],[268.,1,24.,100.,3,.40],[214.,2,15.,80.,4,.28],[160.,1,8.5,70.,3,.14]]
const STEP := .0062 ## radians between two snips

var zone := 0
var rng := RandomNumberGenerator.new()
var _land := FastNoiseLite.new()
var _mist := Color.WHITE
var _shadow := StandardMaterial3D.new()

func setup(district: int, night: bool, seed_value: int, home: Vector3) -> void:
    name="Backcloth"
    zone=district
    position=home
    rng.seed=seed_value
    _land.seed=seed_value
    _land.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    _land.frequency=.011
    _mist=Color("5a5f92") if night else Color(MIST[zone])
    _shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    _shadow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    _shadow.albedo_color=Color(.10,.10,.20,.16)
    _shadow.disable_fog=true
    _shadow.cull_mode=BaseMaterial3D.CULL_DISABLED
    var dyes: Array = MOON if night else SHEETS[zone]
    for n in LAYERS.size():
        var row: Array = LAYERS[n]
        var edge := _cut(int(row[1]),float(row[2]),n)
        var dye := Color(dyes[row[4]])
        # Each sheet drops a soft shadow on the one behind it.
        _sheet(float(row[0])+4.,edge,float(row[3]),_shadow,Vector2(.011,1.9))
        _sheet(float(row[0]),edge,float(row[3]),_card(dye,float(row[5]),float(row[2])))
        if int(row[1])==0 and zone not in [4,6]:
            var caps := PackedFloat32Array()
            for k in edge.size():
                var tall := smoothstep(float(row[2])*.62,float(row[2])*1.25,edge[k])
                caps.append(tall*float(row[2])*(.30+.13*_zigzag(k*.41+n))-.6)
            _cap(float(row[0])-1.5,edge,caps,_card(Color(dyes[2]),float(row[5])*.55,999.))
    follow(home)

## Straight snips between hand-picked points give a cut edge. Noise would not.
func _cut(kind: int, height: float, n: int) -> PackedFloat32Array:
    var count := roundi(TAU/STEP)
    var out := PackedFloat32Array()
    out.resize(count)
    if kind==1:
        for k in count:
            var a := k*STEP
            out[k]=height*(.72+.34*sin(a*(5+n)+n*1.7)+.20*sin(a*(11+n)+n)+.26*_land.get_noise_2d(cos(a)*130.,sin(a)*130.+n*91.))
        return out
    if kind==2:
        var k := 0
        while k<count:
            var span := rng.randi_range(3,6)
            var tall := height*rng.randf_range(.72,1.25)
            var a := k*STEP
            var ground := height*(.42+.30*sin(a*7.+1.)+.2*sin(a*13.))
            for j in span:
                if k+j>=count: break
                var u := float(j)/span
                out[k+j]=ground+tall*(1.-absf(u*2.-1.))*.8
            k+=span
        return out
    var mesa := zone in [4,6]
    var points: Array[Vector2]=[]
    var x := 0.
    while x<count-24.:
        if mesa:
            var top := height*rng.randf_range(.55,1.15)
            var low := height*rng.randf_range(.16,.36)
            var wide := rng.randf_range(16.,46.)
            points.append_array([Vector2(x,low),Vector2(x+5.,low*1.25),Vector2(x+8.,top*.93),Vector2(x+8.+wide*.6,top),Vector2(x+9.+wide,top*.95),Vector2(x+13.+wide,low*1.3)])
            x+=wide+rng.randf_range(18.,40.)
        else:
            var top := height*rng.randf_range(.70,1.45)
            var wide := rng.randf_range(26.,58.)
            var low := height*rng.randf_range(.34,.60)
            points.append_array([Vector2(x,low),Vector2(x+wide*.24,lerpf(low,top,.52)),Vector2(x+wide*.31,lerpf(low,top,.49)),
                Vector2(x+wide*.5,top),Vector2(x+wide*.60,lerpf(low,top,.66)),Vector2(x+wide*.68,lerpf(low,top,.69))])
            x+=wide
    points.append(Vector2(count,points[0].y))
    var at := 0
    for k in count:
        while at<points.size()-2 and points[at+1].x<k: at+=1
        var p := points[at]
        var q := points[at+1]
        out[k]=lerpf(p.y,q.y,clampf((k-p.x)/maxf(.01,q.x-p.x),0.,1.))
    return out

func _zigzag(x: float) -> float:
    return absf(fposmod(x,2.)-1.)*2.-1.

func _card(dye: Color, haze: float, height: float) -> ShaderMaterial:
    var mat := ShaderMaterial.new()
    mat.shader=preload("res://play/backcloth.gdshader")
    mat.set_shader_parameter("dye",dye.lerp(_mist,haze))
    mat.set_shader_parameter("mist",_mist)
    mat.set_shader_parameter("fall",height)
    mat.set_shader_parameter("paper",Handmade.shade("card"))
    return mat

func _sheet(radius: float, edge: PackedFloat32Array, drop: float, mat: Material, shift := Vector2.ZERO) -> void:
    var low := PackedFloat32Array()
    low.resize(edge.size())
    low.fill(drop)
    _cap(radius,edge,low,mat,shift,true)

## A strip hanging from the cut edge. UV is metres along and metres below it.
func _cap(radius: float, edge: PackedFloat32Array, depth: PackedFloat32Array, mat: Material, shift := Vector2.ZERO, floor_level := false) -> void:
    var points := PackedVector3Array()
    var uv := PackedVector2Array()
    var faces := PackedInt32Array()
    var n := edge.size()
    for k in n+1:
        var a := k*TAU/n+shift.x
        var dir := Vector3(sin(a),0.,cos(a))*radius
        var top := edge[k%n]+shift.y
        var length := maxf(0.,depth[k%n])+(top if floor_level else 0.)
        points.append(dir+Vector3.UP*top)
        points.append(dir+Vector3.UP*(top-length))
        uv.append(Vector2(k*TAU/n*radius,0.))
        uv.append(Vector2(k*TAU/n*radius,length))
        if k<n: faces.append_array(PackedInt32Array([k*2,k*2+1,k*2+2,k*2+2,k*2+1,k*2+3]))
    var arr := []
    arr.resize(Mesh.ARRAY_MAX)
    arr[Mesh.ARRAY_VERTEX]=points
    arr[Mesh.ARRAY_TEX_UV]=uv
    arr[Mesh.ARRAY_INDEX]=faces
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
    var model := MeshInstance3D.new()
    model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    model.mesh=mesh
    model.material_override=mat
    add_child(model)

func follow(point: Vector3) -> void:
    position=Vector3(point.x,position.y,point.z)
