## A little bedsheet sewn from the same blue cloth as the parcel straps.
## Scalloped hem, a knot at the crown, two sleeves and a startled face.
## Everything shares one surface. The physics owns the shiver.
extends MeshInstance3D
const Rig:=preload("res://play/rig.gd")
const INK:=Color("182047")
const MILK:=Color("fffae5")
const SKY:=Color("98ffff")
const SEA:=Color("2999bb")
const SIDES:=24
var lift:=.0

func _init() -> void:
    name="Rattle"
    var art:=SurfaceTool.new()
    art.begin(Mesh.PRIMITIVE_TRIANGLES)
    var cotton:=StandardMaterial3D.new()
    cotton.vertex_color_use_as_albedo=true
    cotton.vertex_color_is_srgb=true
    cotton.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    cotton.cull_mode=BaseMaterial3D.CULL_DISABLED
    art.set_material(cotton)
    # Each row is a height, radius, sideways sweep, depth of pleats and dye.
    var rows:=[
        [-.43,.03,.0,.0,INK],[-.51,.56,.0,.115,SEA],[-.448,.56,.0,.115,MILK],
        [-.393,.55,.0,.11,SKY],[-.20,.47,.0,.04,SKY],[.08,.49,.0,.0,SKY],
        [.29,.463,.0,.0,MILK],[.47,.346,.0,.0,MILK],[.54,.21,.03,.0,SKY],
        [.59,.13,.095,.0,SEA],[.66,.13,.15,.0,MILK],[.75,.08,.26,.0,SKY],
        [.73,.015,.40,.0,SKY]]
    var prior:=PackedVector3Array()
    var colors:=PackedColorArray()
    for row:Array in rows:
        var points:=PackedVector3Array()
        var dye:=PackedColorArray()
        for i in SIDES:
            var angle:=TAU*i/SIDES
            var pleat:=sin(6.*angle+.67)
            var r:float=row[1]+row[3]*pleat*.47
            points.append(Vector3(sin(angle)*r+row[2],row[0]+row[3]*pleat,-cos(angle)*r*.79))
            var shade:=.12+.11*sin(angle+.45)+float(row[3])*(1.-pleat)*.55
            dye.append((row[4] as Color).darkened(shade))
        if prior:
            for i in SIDES:
                var j:=(i+1)%SIDES
                _point(art,prior[i],colors[i])
                _point(art,prior[j],colors[j])
                _point(art,points[i],dye[i])
                _point(art,points[i],dye[i])
                _point(art,prior[j],colors[j])
                _point(art,points[j],dye[j])
        prior=points
        colors=dye
    for side:float in [-1.,1.]:
        _oval(art,Vector3(.515*side,-.08,-.09),Vector3(.22,.115,.12),SKY,side*.57)
        _oval(art,Vector3(.191*side,.177,-.336),Vector3(.092,.136,.063),INK)
        _oval(art,Vector3(.191*side-.02,.218,-.395),Vector3(.027,.036,.012),MILK)
        _oval(art,Vector3(.283*side,.002,-.31),Vector3(.078,.045,.035),Color("ff967c"))
    _oval(art,Vector3(.0,-.074,-.375),Vector3(.103,.126,.043),INK)
    mesh=art.commit()
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    hide()

func _point(art:SurfaceTool,p:Vector3,color:Color) -> void:
    art.set_color(color)
    art.add_vertex(p)

func _oval(art:SurfaceTool,at:Vector3,size:Vector3,color:Color,angle:=.0) -> void:
    var shape:=SphereMesh.new()
    shape.radius=1.
    shape.height=2.
    shape.radial_segments=12
    shape.rings=6
    var data:=shape.get_mesh_arrays()
    var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
    for i in data[Mesh.ARRAY_INDEX]:
        var p:=points[i]
        _point(art,at+(size*p).rotated(Vector3.BACK,angle),color.darkened(.10*(1.-p.y)))

func reset() -> void:
    hide()
    lift=.0

func follow(rig:Rig,shiver:float,dt:float,clock:float) -> void:
    if not is_instance_valid(rig.cargo):
        reset()
        return
    lift=move_toward(lift,smoothstep(.0,.18,shiver),dt*4.5)
    visible=lift>.01
    if not visible:return
    var u:=smoothstep(.0,1.,lift)
    var top:=rig.cargo_center+Vector3.UP*float(rig.item.size[1])
    var start:=rig.cargo.global_transform*top
    var swing:=sin(clock*4.6)
    var along:=Vector3(.86+.22*swing,.71+.12*cos(clock*5.7),-.26)
    var size:=u+.22*sin(lift*PI)
    var spin:=Basis(Vector3.UP,.12+.25*swing)*Basis(Vector3.BACK,-.22*swing)
    global_transform=Transform3D((rig.global_basis*spin).scaled(Vector3.ONE*size),start+rig.global_basis*along*u)
