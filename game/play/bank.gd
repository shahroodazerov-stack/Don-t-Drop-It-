## The flower banks and the loose things they shelter. Keep these rooted
## in surveyed world space. A very slow driver can watch them settle again.
extends Node3D
const Course:=preload("res://play/course.gd")
const Tin:=preload("res://play/tin.gd")
const PETAL:=Color(1.,1.,1.,.0)
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const DYES:=[
    ["f34725","ed4251","ffedca","ffbb16"],["9154cc","f68a34","fdd477","e84648"],
    ["bc75ed","fff4d8","f64755","e34a89"],["df3242","e63726","e83242","ec484c"],
    ["f84b2f","ffc332","ff8947","e94135"],["e6452f","faad24","e45059","ee706e"],
    ["e9df9b","f4bc37","de5242","bbb2f7"]
]
const LOOSE:=[
    ["ffc326","ffd64b","fffadd"],["bb421e","fe8a21","f5aa34"],["fffdf5","21d3ce","ffae39"],
    ["9ce3ff","c6fcff","feffff"],["ffdf66","e88036","e13220"],["ffe3b9","ffdfac","eceab9"],
    ["fffce5","ffbd2f","ff6347"]
]
var zone:=0
var rng:=RandomNumberGenerator.new()
var dyes:Array[Color]=[]
var loose:Array[Color]=[]
var sprigs:=0
var visitors:=0
var paint:Array[ShaderMaterial]=[]
var shapes:Array[ArrayMesh]=[]
var patches:={}
var offset:=.0

func _leaf(t:Tin,stem:Vector3,tip:Vector3,splay:Vector3,dye:Color)->void:
    var mid:=stem.lerp(tip,.457)
    var rib:=mid+Y*.043
    for dir:float in [-1.,1.]:
        var edge:=mid+splay*dir
        var hue:=dye if dir>0. else dye.lightened(.14)
        t.panel(stem,edge,tip,rib,hue)

func _head(t:Tin,at:Vector3,rad:float,angle:float,quills:int)->void:
    t.pose=Transform3D(Basis(Z,angle)*Basis(X,.63),at)
    for i in quills:
        var along:=Vector3(cos(TAU*i/quills),0.,sin(TAU*i/quills))*rad
        var axis:=Y.cross(along)*(.29 if quills>6 else .51)
        var end:=along+Y*rad*(.14 if i%2 else .3)
        var mid:=along*.64
        t.panel(O,mid-axis,end-axis*.71,end+axis*.68,PETAL)
        t.panel(O,end+axis*.68,mid+axis,O,PETAL)
    t.rod(-Y*.039,Y*.058,rad*.325,Color("53213d") if zone==0 else Tin.HONEY,7,rad*.24)
    t.pose=Transform3D.IDENTITY

func _plant()->Tin:
    var t:=Tin.new()
    var foliage:=Color("276737") if zone in [0,1,3] else Color("208068")
    var tip:=Vector3(.068,.63,.0)
    if zone in [1,2]:tip=Vector3(.07,.91,.04)
    if zone==4:tip*=.84
    if zone==3:tip*=.67
    t.rod(-Y*.134,tip,.019,foliage,4,.014)
    for n in 5:
        var dir:=Basis(Y,n*2.39).x
        var length:=.38-.036*n
        var start:=tip*(.09+n*.089)
        var end:Vector3=start+dir*length+Y*([.23,.07,.15][n%3]+(.23 if zone in [4,6] else .0))
        _leaf(t,start,end,dir.cross(Y)*.096,foliage)
    match zone:
        1,2:
            # Foxglove bells pick up the morning light under the pines.
            for n in 8:
                var dir:=Basis(Y,n*2.39).x
                var base:=tip*(.487+.066*n)
                var outer:=base+dir*(.173-.009*n)+Y*.052
                t.rod(base,outer,.039,PETAL,5,.099-.006*n)
                t.rod(outer,outer+dir*.009,.057-.004*n,Tin.CREAM,5)
        3:
            for n in 4:
                t.oval(tip+Vector3(.089*cos(n*2.4),n*.055,.089*sin(n*2.4)),Vector3(.092,.094,.092),PETAL,6,3)
            _leaf(t,tip+Y*.16,tip+Vector3(.26,.25,.1),Z*.082,foliage)
        _:
            _head(t,tip,.181 if zone!=0 else .216,.429,5 if zone in [0,4] else 9)
    return t

func _paper()->Tin:
    var t:=Tin.new()
    if zone in [0,2,4]:
        t.rod(-Z*.139,Z*.143,.018,Tin.INK,4)
        for s:float in [-1.,1.]:
            for pair in 2:
                var width:=.299 if pair==0 else .231
                var point:=Vector3(width*s,.0,.213 if pair==0 else -.127)
                var heel:=point-Z*.177
                var p:=Z*(.049 if pair==0 else -.095)
                t.panel(p-Z*.04,p+Z*.04,point,heel,Tin.INK)
                t.panel(p+Y*.007,p+Z*.045+Y*.007,point*.829+Y*.007,heel*.82+Y*.007,PETAL)
                t.panel(point*.819,point*.86,point*.89-Z*.056,point*.823-Z*.04,Tin.WHITE)
    elif zone==5 or zone==6:
        t.panel(-X*.17-Z*.109,-X*.17+Z*.109,X*.17+Z*.109,X*.17-Z*.109,PETAL)
        for s:float in [-1.,1.]:
            var p:=Y*.005+Z*(.076*s)
            t.panel(p-X*.17,p-X*.17-Z*.024*s,p+X*.17-Z*.024*s,p+X*.17,Tin.RED if s>0. else Tin.BLUE)
        t.block(Vector3(-.096,.0,.012),Vector3(.075,.019,.071),Tin.RED)
    elif zone==1:
        for i in 5:
            var a:=Basis(Y,-1.17+.586*i)
            _leaf(t,O,a.z*(.19 if i!=2 else .268),a.x*.071,PETAL)
        t.rod(-Z*.14,Z*.2,.009,Tin.BRASS,4)
    else:
        for n in 3:
            t.oval(Vector3(n*.058,n*.018,sin(n*3.7)*.083),Vector3(.102,.066,.08),PETAL,5,3)
    return t

func _scatter(p:Vector3,size:float,air:bool)->void:
    var slot:=int(air)
    var key:=Vector3i(floori(p.x/44.),slot,floori(p.z/44.))
    var group:Array=patches.get_or_add(key,[])
    var palette:=loose if air else dyes
    var color:=palette[rng.randi_range(0,palette.size()-1)]
    if not air:color=palette[posmod(floori(.13*p.z+.072*p.x)+int(offset),palette.size())] if rng.randf()<.68 else color
    color.a=rng.randf()
    var basis:=Basis(Y,TAU*rng.randf()).scaled(Vector3.ONE*size)
    group.append([Transform3D(basis,p),color])
    if air:visitors+=1
    else:sprigs+=1

func install(town)->void:
    name="Wildflowers"
    var route:Course=town.r
    rng.seed=route.job.seed+197027
    zone=town.zone
    offset=rng.randf()*4.
    for hue in DYES[zone]:dyes.append(Color(hue))
    for hue in LOOSE[zone]:loose.append(Color(hue))
    var count:int=[9,13,19][town.quality]
    var s:=route.start+8.
    while s<route.finish-17.:
        var side:float=-1. if rng.randf()<.5 else 1.
        var reach:=rng.randf_range(5.,12.)
        var edge:=maxf(3.52*route.span,route.width(s)+.44)
        var depth:=rng.randf_range(.71,3.16)
        var slope:=rng.randf_range(-.23,.34)
        var flowers:=zone!=5
        var wake:=zone in [1,3,5] or rng.randf()>.49
        for i in (count if flowers else 8):
            var x:=rng.randf_range(-reach*.5,reach*.5)
            var at:=s+x
            var section:=route.road(at)
            if section.kind!="lane" or section.id in [694,1238,1269] or route.is_bridge(at):continue
            var wide:=maxf(edge,route.width(at)+.56)
            var gap:=clampf(depth+slope*x+rng.randf_range(-1.44,1.67),.43,5.6)
            var p:Vector3=town.valley.ground(at,side*(wide+gap))
            if p.y<town.valley.lake_height+.13 or town.valley.submerged(p) or absf(p.y-route.at(at).y)>2.33:continue
            if town._taken(p,.15) or town.shore.in_view(p,.42):continue
            if town.valley.from_path(p)<wide-.21:continue
            if flowers:_scatter(p,rng.randf_range(.66,1.28),false)
            if not wake:continue
            if zone in [1,3,5,6]:
                var ditch:Vector3=town.valley.ground(at,side*(wide+rng.randf_range(.0,.91)))
                if absf(ditch.y-route.at(at).y)<.56 and not town._taken(ditch,.21):
                    _scatter(ditch,rng.randf_range(.69,1.53),true)
            elif i%4==0 and gap<3.7:
                _scatter(p,rng.randf_range(.72,1.22),true)
        s+=rng.randf_range(10.,19.) if flowers else rng.randf_range(21.,36.)
    for i in 2:
        var t:=_plant() if i==0 else _paper()
        var mesh:=t.mesh()
        shapes.append(mesh)
        var mat:=ShaderMaterial.new()
        mat.shader=preload("res://play/orchard.gdshader")
        mat.set_shader_parameter("kind",0 if i==0 else (1 if zone in [0,2,4] else 2))
        paint.append(mat)
        mesh.surface_set_material(0,mat)
    for k:Vector3i in patches:
        var group:Array=patches[k]
        var set0:=MultiMesh.new()
        set0.transform_format=MultiMesh.TRANSFORM_3D
        set0.use_custom_data=true
        # A custom-data stream without a colour stream multiplies vertex
        # colours by black on some Compatibility drivers.
        set0.use_colors=true
        set0.mesh=shapes[k.y]
        set0.instance_count=group.size()
        for n in group.size():
            set0.set_instance_transform(n,group[n][0])
            set0.set_instance_color(n,Color.WHITE)
            set0.set_instance_custom_data(n,group[n][1])
        var row:=MultiMeshInstance3D.new()
        row.multimesh=set0
        row.extra_cull_margin=3.8 if k.y else .44
        row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        row.visibility_range_end=114.
        add_child(row)
    patches.clear()

func update(seconds:float,position0:Vector3,forward:Vector3,speed:float)->void:
    for mat in paint:
        mat.set_shader_parameter("seconds",seconds)
        mat.set_shader_parameter("bumper",position0)
        mat.set_shader_parameter("track",forward)
        mat.set_shader_parameter("strength",smoothstep(2.,14.,speed))
