## Folded silhouettes on the far side of the hills. All seven districts use
## the same three strips of card, with their own outline, dye and snowline.
extends RefCounted

const ROCK:=preload("res://play/ridgeline.gdshader")
# Stone at the foot, high faces, cap, cap height.
const CARD := [
    ["18465b","417590","e5f4f8",61.],
    ["324e63","766583","ecc4af",81.],
    ["3b6778","75a5b3","b6c8be",88.],
    ["234568","548abd","edf5ff",51.],
    ["8a4043","b8694c","ebb978",66.],
    ["49456f","816987","d2acaa",87.],
    ["623e5d","905471","f29d73",76.]
]
const BASE := [30.,35.,18.,43.,20.,25.,26.]
const HEIGHT := [73.,72.,63.,92.,70.,49.,73.]
const ALPS := [
    [.0,.06,.28,.24,.51,.67,.99,.88,.63,.44,.56,.39,.21,.13],
    [.0,.15,.32,.69,.81,.63,.49,.62,.79,.96,.58,.51,.30,.12],
    [.0,.21,.29,.68,.71,.83,.91,.72,.65,.35,.23,.31,.19,.14]
]
const MESA := [
    [.0,.15,.20,.29,.78,.86,.93,.92,.90,.86,.42,.33,.31,.14],
    [.0,.22,.67,.74,.83,.85,.84,.86,.46,.31,.36,.65,.61,.19]
]

var tool:=SurfaceTool.new()
var rng:=RandomNumberGenerator.new()
var palette:Array[Color]=[]

func build(zone:int,seed_value:int,area:Rect2,shore:Callable,sea:float)->MeshInstance3D:
    rng.seed=seed_value+812
    for i in 3:palette.append(Color(CARD[zone][i]))
    var deck:Array=MESA if zone in [4,6] else ALPS
    var count:=11 if zone in [3,4,6] else 13
    var start:=rng.randf()*TAU
    var sections:Array[PackedVector3Array]=[]
    for k in count:
        var profile:Array=deck[rng.randi_range(0,deck.size()-1)]
        var height:float=HEIGHT[zone]*rng.randf_range(.64,1.18)
        var flip:=rng.randf()>.5
        var span:=profile.size()
        for j in span:
            var t:=(j+rng.randf_range(-.14,.14))/span
            var dir:=Vector2.from_angle(start+TAU*(k+t)/count)
            var weight:float=profile[(span-j)%span if flip else j]
            var top:float=BASE[zone]+height*weight+rng.randf_range(-2.4,2.4)
            var at:=dir*rng.randf_range(400.,431.)
            if zone==2 and shore.is_valid() and is_finite(sea):
                # Leave the open water offshore at Port Limone.
                var p:=area.get_center()+at
                var survey:Array=shore.call(Vector3(p.x,0.,p.y))
                top=lerpf(top,sea-10.,smoothstep(-70.,32.,survey[2]))
            var cap:float=CARD[zone][3]+rng.randf_range(-10.,13.)
            var folded:=dir*rng.randf_range(51.,79.)
            var base:=-25.
            var ankle:=at-folded
            var shoulder:=at-folded*rng.randf_range(.29,.62)
            var band:=clampf((top-cap)/maxf(1.,top-base),0.,.48)
            var rim:=at-folded*band*.8
            sections.append(PackedVector3Array([
                Vector3(ankle.x,base,ankle.y),
                Vector3(shoulder.x,lerpf(base,top,.45),shoulder.y),
                Vector3(rim.x,lerpf(top,base,band),rim.y),
                Vector3(at.x,top,at.y)
            ]))
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in sections.size():
        var a:=sections[i-1]
        var b:=sections[i]
        for j in 3:
            _fold(a[j],a[j+1],b[j],palette[j])
            _fold(a[j+1],b[j+1],b[j],palette[j])
    var wall:=MeshInstance3D.new()
    wall.name="Ridge"
    wall.mesh=tool.commit()
    var center:=area.get_center()
    wall.position=Vector3(center.x,0.,center.y)
    wall.extra_cull_margin=area.size.length()*.5
    var material:=ShaderMaterial.new()
    material.shader=ROCK
    wall.material_override=material
    wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return wall

func _fold(a:Vector3,b:Vector3,c:Vector3,ink:Color)->void:
    var normal:=(c-a).cross(b-a).normalized()
    if normal.length_squared()<.9:return
    tool.set_normal(normal)
    tool.set_color(ink.darkened(rng.randf_range(.0,.14)))
    tool.add_vertex(a)
    tool.add_vertex(b)
    tool.add_vertex(c)
