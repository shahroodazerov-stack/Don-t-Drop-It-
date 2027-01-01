## The river is held up at the height of its bridge. Where it runs out
## above the valley, close the exposed banks and let it spill into the lake.
extends RefCounted
const Falls:=preload("res://play/cascade.gd")
const ROCK:=preload("res://play/escarpment.gdshader")
const CASCADE:=preload("res://play/cataract.gdshader")
const SHALE:=["989185","897b70","a08e7c","627183","ad5e42","887c70","84706c"]
const RIM:=["83ad44","7f943d","97bc63","effaff","ecab63","90a054","d9a967"]
const Y:=Vector3.UP
var stone:=SurfaceTool.new()
var silk:=SurfaceTool.new()
var rng:=RandomNumberGenerator.new()
var sections:=0
var spills:=0
var rise:=.0
var width:=.0
var half:=.0
var ash:Color
var moss:Color
var ledge:=Vector2(INF,INF)

func fit(valley,river:MeshInstance3D,station:float)->void:
    rise=river.position.y-valley.lake_height
    if rise<.09:return
    rng.seed=roundi(station*159.)+int(valley.r.job.seed)
    ash=Color(SHALE[valley.zone])
    moss=Color(RIM[valley.zone])
    var patch:=river.mesh as PlaneMesh
    width=patch.size.x*.5
    half=patch.size.y*.5
    stone.begin(Mesh.PRIMITIVE_TRIANGLES)
    silk.begin(Mesh.PRIMITIVE_TRIANGLES)
    if rise>3.7:ledge=_outlet(valley,river.transform)
    for side:float in [-1.,1.]:
        _bank(valley,river.transform,side)
        _chute(valley,river.transform,side)
    if sections:
        var face:=ShaderMaterial.new()
        face.shader=ROCK
        _attach(river,"Cut stone",stone,face)
    if spills or ledge.is_finite():
        if not valley.sky.spill:
            var water:=ShaderMaterial.new()
            water.shader=CASCADE
            var hue=valley.sky.stream.get_shader_parameter("shallows")
            if hue is Color:water.set_shader_parameter("pool",hue.darkened(.18))
            valley.sky.spill=water
        if spills:_attach(river,"Overflow",silk,valley.sky.spill)
        if ledge.is_finite():
            var falls:=Falls.new()
            falls.position=Vector3(ledge.x,-rise,ledge.y*(half+1.1))
            if ledge.y<.0:falls.rotation.y=PI
            falls.outlet(rise,valley.zone,rng.randi(),valley.sky.spill)
            river.add_child(falls)

# A long exposed bank can carry a side channel. Keep the pool out of
# navigation lanes and leave room for the rock columns at either end.
func _outlet(valley,frame:Transform3D)->Vector2:
    var best:=Vector2(INF,INF)
    var lowest:=3.41
    for sign0:float in [1.,-1.]:
        for x:float in [29.,34.,25.,-29.,-34.,-25.]:
            var head:=rise
            for offset:float in [.0,-4.4,4.4]:
                for distance:float in [.0,5.1]:
                    var p:=frame*Vector3(x+offset,.0,sign0*(half+distance))
                    if valley.from_path(p)<15.:head=.0
                    head=minf(head,p.y-float(valley.elevation(p)))
            if head>lowest:
                best=Vector2(x,sign0)
                lowest=head
    return best

func _attach(parent:MeshInstance3D,label:String,surface:SurfaceTool,material:ShaderMaterial)->void:
    var piece:=MeshInstance3D.new()
    piece.name=label
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    piece.mesh=surface.commit()
    piece.material_override=material
    piece.visibility_range_end=194.
    parent.add_child(piece)

func _panel(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color,sign0:float)->void:
    var n:=(d-a).cross(b-a).normalized()*sign0
    stone.set_color(tint)
    stone.set_normal(n)
    if sign0>0.:
        for p in [a,b,c,a,c,d]:stone.add_vertex(p)
    else:
        for p in [a,d,c,a,c,b]:stone.add_vertex(p)

# A folded cap, an undercut and alternating courses of warm and cool stone.
# The inner edge stays outside the declared width of the navigable channel.
func _bank(valley,frame:Transform3D,side:float)->void:
    var count:=ceili(width*2./1.85)
    var last:=PackedVector3Array()
    var visible_last:=false
    var courses:=clampi(ceili(rise/1.69),1,9)
    for k in count+1:
        var x:=lerpf(-width,width,float(k)/count)
        var p:=frame*Vector3(x,0.,side*half)
        var clear:float=valley.from_path(p)
        var open:=clear>4.6 and float(valley.elevation(p))<p.y+.4
        var spread:=smoothstep(4.6,11.,clear)
        var inlay:=side*(half-rng.randf_range(.37,.77))
        var cap:=rng.randf_range(.28,.67)
        var shelf:=side*(half+spread*rng.randf_range(.87,1.94))
        if side==ledge.y and absf(x-ledge.x)<5.36:
            cap=-.18
            shelf=side*(half+.83)
        var edge:=PackedVector3Array([Vector3(x,-.34,inlay),Vector3(x,cap,inlay),
            Vector3(x,cap+.084,shelf),Vector3(x,-.07,shelf-side*.24)])
        for band in courses:
            var y:=-(rise+.52)*float(band+1)/courses
            var foot:=shelf+side*spread*(.41*band+rng.randf_range(-.16,.65))
            if side==ledge.y and absf(x-ledge.x)<5.36:foot=side*(half+1.15)
            edge.append(Vector3(x,y+.14,foot))
            edge.append(Vector3(x,y,foot-side*.17))
        if k and (open or visible_last) and absf(x-.92)>4.35*valley.span:
            for i in edge.size()-1:
                var tint:=ash.lightened(rng.randf_range(.0,.147))
                if i==1:tint=moss
                elif i==0 or i%2==1:tint=tint.darkened(.21)
                _panel(last[i],edge[i],edge[i+1],last[i+1],tint,side)
            sections+=1
        visible_last=open
        last=edge

func _drop(z:float,u:float,side:float)->void:
    var fold:=.73+.096*sin(z*2.13)+.14*sin(z*.93)
    var out:=width-.24+u*(1.14+.51*sqrt(rise))*fold
    var y:=.057-u*u*(rise+.63)
    silk.set_normal(Vector3(side*u,.108,0.).normalized())
    silk.set_color(Color(.0,u,.5))
    silk.set_uv(Vector2(z,u))
    silk.add_vertex(Vector3(side*out,y,z))

func _chute(valley,frame:Transform3D,side:float)->void:
    var count:=ceili(half*2.)
    var last:=-half
    var visible_last:=false
    for k in count+1:
        var z:=lerpf(-half,half,float(k)/count)
        var p:=frame*Vector3(side*width,.0,z)
        var open:=float(valley.elevation(p))<p.y+.41
        if k and (open or visible_last):
            for row in 5:
                var a:=.2*row
                var b:=a+.2
                _drop(last,a,side)
                _drop(z,a,side)
                _drop(z,b,side)
                _drop(z,b,side)
                _drop(last,b,side)
                _drop(last,a,side)
            spills+=1
        last=z
        visible_last=open
