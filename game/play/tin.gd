## Turned wood, tin strip and paper cutouts for the roadside automata.
## One indexed mesh per moving part. Shape coordinates use +Z as the front.
extends RefCounted
const CREAM:=Color("ffedbb")
const WHITE:=Color("fff8e4")
const HONEY:=Color("ffb62f")
const BRASS:=Color("cf742a")
const RED:=Color("cf4135")
const CHERRY:=Color("92293a")
const PINK:=Color("fa8984")
const BLUE:=Color("087998")
const SEA:=Color("37afa0")
const PINE:=Color("156058")
const DEEP:=Color("123248")
const INK:=Color("2a1e32")
const WOOD:=Color("874631")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
var point:=PackedVector3Array()
var tint:=PackedColorArray()
var normal:=PackedVector3Array()
var index:=PackedInt32Array()
# Index ranges for the curved pieces, in assembly order.
var rounds:=PackedInt32Array()
var pose:=Transform3D.IDENTITY
static var paint:ShaderMaterial
const LIGHT:=Color(1.,.893,.513,.17)

func vertex(p:Vector3,n:Vector3,col:Color) -> void:
    point.append(pose*p)
    normal.append(pose.basis*n)
    tint.append(col)

func panel(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color) -> void:
    var i:=point.size()
    var n:=(c-a).cross(b-a).normalized()
    if n.length_squared()<.8:n=(d-a).cross(c-a).normalized()
    if n.length_squared()<.8:return
    vertex(a,n,col)
    vertex(b,n,col)
    vertex(c,n,col)
    vertex(d,n,col)
    index.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))

func block(center:Vector3,size:Vector3,col:Color,turn:=Basis.IDENTITY) -> void:
    var a:=turn.x*size.x*.5
    var b:=turn.y*size.y*.5
    var c:=turn.z*size.z*.5
    for side in [-1.,1.]:
        var u:Vector3=a*side
        var w:Vector3=c*side
        var v:Vector3=b*side
        panel(center-u-b+w,center-u+b+w,center+u+b+w,center+u-b+w,col)
        panel(center+u-b+w,center+u+b+w,center+u+b-w,center+u-b-w,col)
        panel(center-a+v-w,center+a+v-w,center+a+v+w,center-a+v+w,col)

func rod(a:Vector3,b:Vector3,r:float,col:Color,sides:=8,end:=-1.) -> void:
    var axis:=(b-a).normalized()
    if axis.length_squared()<.5:return
    var u:=axis.cross(Y if absf(axis.y)<.96 else Z).normalized()
    var v:=axis.cross(u)
    var r2:=end if end>=.0 else r
    var k:=point.size()
    if sides>6:
        rounds.append_array(PackedInt32Array([index.size(),k,sides,0]))
    for i in sides:
        var dir:=u*cos(TAU*i/sides)+v*sin(TAU*i/sides)
        var n:=(dir+axis*((r-r2)/a.distance_to(b))).normalized()
        vertex(a+dir*r,n,col)
        vertex(b+dir*r2,n,col)
        vertex(a+dir*r,-axis,col)
        vertex(b+dir*r2,axis,col)
    for i in sides:
        var j:=k+i*4
        var f:=k+((i+1)%sides)*4
        index.append_array(PackedInt32Array([j,j+1,f,f,j+1,f+1]))
        if i>0 and i<sides-1:
            index.append_array(PackedInt32Array([k+2,j+2,f+2,k+3,f+3,j+3]))

func oval(p:Vector3,r:Vector3,col:Color,sides:=10,rows:=6,turn:=Basis.IDENTITY) -> void:
    var start:=point.size()
    if sides>=6 and rows>=3:
        rounds.append_array(PackedInt32Array([index.size(),start,sides,rows]))
    for j in rows+1:
        var h:=PI*(float(j)/rows-.5)
        for i in sides:
            var a:=TAU*i/sides
            var n:=Vector3(cos(h)*cos(a),sin(h),cos(h)*sin(a))
            vertex(p+turn*(n*r),turn*(n/r).normalized(),col)
            if j==rows:continue
            var q:=start+j*sides+i
            var f:=start+j*sides+(i+1)%sides
            if j>0:index.append_array(PackedInt32Array([q,f,q+sides]))
            if j+1<rows:index.append_array(PackedInt32Array([q+sides,f,f+sides]))

func bulb(p:Vector3,r:float,col:Color) -> void:
    oval(p,Vector3.ONE*r,col,8,5)

func ring(p:Vector3,r:float,width:float,depth:float,col:Color,sides:=48) -> void:
    var rise:=Z*depth*.5
    for i in sides:
        var a:=Vector3(cos(TAU*i/sides),sin(TAU*i/sides),0.)
        var b:=Vector3(cos(TAU*(i+1)/sides),sin(TAU*(i+1)/sides),0.)
        var u:=p+a*r
        var v:=p+b*r
        var s:=u-a*width
        var t:=v-b*width
        panel(u+rise,s+rise,t+rise,v+rise,col)
        panel(u-rise,v-rise,t-rise,s-rise,col)
        panel(u+rise,v+rise,v-rise,u-rise,col)
        panel(s+rise,s-rise,t-rise,t+rise,col)

## Die-cut a closed profile and dress its edge with a contrasting ink.
func cut(path:PackedVector2Array,p:Vector3,scale:float,thick:float,col:Color,trim:Color=CHERRY) -> void:
    var order:=Geometry2D.triangulate_polygon(path)
    assert(order.size()>0)
    var k:=point.size()
    var z:=Z*thick*.5
    var sign0:=1. if Geometry2D.is_polygon_clockwise(path) else -1.
    for a in path:
        var v:=p+Vector3(a.x*scale,a.y*scale,0.)
        vertex(v+z,Z,col)
        vertex(v-z,-Z,col)
    for i in range(0,order.size(),3):
        var a:=k+order[i]*2
        var b:=k+order[i+1]*2
        var c:=k+order[i+2]*2
        index.append_array(PackedInt32Array([a,c,b,a+1,b+1,c+1]))
    z*=sign0
    for i in path.size():
        var a:=p+Vector3(path[i-1].x,path[i-1].y,0.)*scale
        var b:=p+Vector3(path[i].x,path[i].y,0.)*scale
        panel(a+z,a-z,b-z,b+z,trim)

func heart(at:Vector3,size:float,col:Color,thick:=.1) -> void:
    cut(PackedVector2Array([Vector2(0.,-.94),Vector2(-.87,-.08),Vector2(-1.,.24),Vector2(-.91,.61),
        Vector2(-.63,.82),Vector2(-.27,.78),Vector2(0.,.5),Vector2(.27,.78),Vector2(.63,.82),
        Vector2(.91,.61),Vector2(1.,.24),Vector2(.87,-.08)]),at,size,thick,col)

func star(at:Vector3,size:float,col:Color,count:=5,thick:=.1) -> void:
    var path:=PackedVector2Array()
    for i in 2*count:
        path.append(Vector2.DOWN.rotated(PI*i/count)*(1. if i%2==0 else .48))
    cut(path,at,size,thick,col,BRASS)

## A second index buffer, reusing the exact vertices and normals of the
## originals. Keep the ends of every rod and both poles of the ellipsoids.
## A thinner silhouette must never open a crack in the surrounding panels.
func _distant()->Dictionary:
    if index.size()<594 or rounds.size()<4:return {}
    var low:=PackedInt32Array()
    var last:=0
    for n in range(0,rounds.size(),4):
        var head:=rounds[n]
        var base:=rounds[n+1]
        var sides:=rounds[n+2]
        var rows:=rounds[n+3]
        if head>last:low.append_array(index.slice(last,head))
        if rows==0:
            var steps:=maxi(5,ceili(sides*.58))
            for i in steps:
                var j:=base+roundi(i*sides/float(steps))*4
                var f:=base+roundi((i+1)*sides/float(steps))%sides*4
                low.append_array(PackedInt32Array([j,j+1,f,f,j+1,f+1]))
                if i>0 and i<steps-1:
                    low.append_array(PackedInt32Array([base+2,j+2,f+2,base+3,f+3,j+3]))
            last=head+12*(sides-1)
        else:
            var steps:=maxi(4,ceili(sides*.553))
            var bands:=maxi(3,ceili(rows*.576))
            for j in bands:
                var a:=base+roundi(float(j*rows)/bands)*sides
                var b:=base+roundi(float((j+1)*rows)/bands)*sides
                for i in steps:
                    var left:=roundi(float(i*sides)/steps)
                    var right:=roundi(float((i+1)*sides)/steps)%sides
                    if j>0:low.append_array(PackedInt32Array([a+left,a+right,b+left]))
                    if j+1<bands:low.append_array(PackedInt32Array([b+left,a+right,b+right]))
            last=head+6*sides*(rows-1)
    if last<index.size():low.append_array(index.slice(last))
    return {.086:low} if low.size()<index.size()*.832 else {}

func mesh() -> ArrayMesh:
    if not paint:
        paint=ShaderMaterial.new()
        paint.shader=preload("res://play/tin.gdshader")
        paint.set_shader_parameter("paint",preload("res://materials/brush_shade.png"))
    var arrays:=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=point
    arrays[Mesh.ARRAY_NORMAL]=normal
    arrays[Mesh.ARRAY_COLOR]=tint
    arrays[Mesh.ARRAY_INDEX]=index
    var result:=ArrayMesh.new()
    result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],_distant())
    result.surface_set_material(0,paint)
    return result

func fit(parent:Node3D,label:String,at:=Vector3.ZERO) -> MeshInstance3D:
    var part:=MeshInstance3D.new()
    part.name=label
    part.mesh=mesh()
    part.position=at
    parent.add_child(part)
    return part
