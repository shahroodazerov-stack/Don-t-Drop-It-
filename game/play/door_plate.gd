## A pair of bent sheet-metal number boards for the open frame. Both bolt
## to the roll cage at the feet and uprights. All faces share one material.
extends MeshInstance3D
const TRIM:=Color("253645")
const CAP:=Color("d9bb86")
const FACE:=Color("ffffff")
var tool:=SurfaceTool.new()

func _init() -> void:
    name="NumberBoards"
    add_to_group("untinted")
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for side in [-1.,1.]:
        var outer:=_outline(side,.747,.624,.253,.054)
        var rim:=_outline(side,.765,.599,.228,.043)
        var plate:=_outline(side,.772,.58,.21,.031)
        for i in 8:
            var j:=(i+1)%8
            _triangle(outer[i],outer[j],rim[j],TRIM)
            _triangle(outer[i],rim[j],rim[i],TRIM)
            _triangle(rim[i],rim[j],plate[j],CAP)
            _triangle(rim[i],plate[j],plate[i],CAP)
            _triangle(plate[i],plate[j],Vector3(side*.772,.28,0.),FACE)
        for z in [-.543,.543]:
            for y in [.12,.44]:
                var center:=Vector3(side*.785,y,z)
                for i in 6:
                    var a:=Vector2.from_angle(i*TAU/6.)*.023
                    var b:=Vector2.from_angle((i+1)*TAU/6.)*.023
                    _triangle(center,Vector3(.772*side,y+a.y,z+a.x),Vector3(.772*side,y+b.y,z+b.x),CAP)
    mesh=tool.commit()
    tool=null

func _outline(side:float,x:float,w:float,h:float,r:float) -> PackedVector3Array:
    var ring:=PackedVector3Array()
    for p:Vector2 in [Vector2(w-r,h),Vector2(w,h-r),Vector2(w,r-h),Vector2(w-r,-h),
        Vector2(r-w,-h),Vector2(-w,r-h),Vector2(-w,h-r),Vector2(r-w,h)]:
        ring.append(Vector3(x*side,.28+p.y,p.x*side))
    return ring

func _triangle(a:Vector3,b:Vector3,c:Vector3,colour:Color) -> void:
    var n:=(b-a).cross(c-a).normalized()
    var flip:=n.x*a.x>0.
    if not flip:n=-n
    for point:Vector3 in ([a,c,b] if flip else [a,b,c]):
        tool.set_normal(n)
        tool.set_color(colour)
        tool.add_vertex(point)
