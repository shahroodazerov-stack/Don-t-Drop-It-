## Every curve stays closed when the camera changes detail levels.
## godot --headless --path game -s res://tests/tinsmith.gd
extends SceneTree
const Tin:=preload("res://play/tin.gd")
var checks:=0
var errors:=0

func check(pass0:bool,why:String)->bool:
    checks+=1
    if not pass0:
        errors+=1
        if errors<8:printerr(why)
    return pass0

func skin(tool:Tin,triangles:PackedInt32Array)->void:
    if not check(triangles.size()%3==0,"Incomplete triangle"):return
    var edges:={}
    var weld:={}
    var ids:=PackedInt32Array()
    for p in tool.point:
        var key:=Vector3i((p*10000.).round())
        if not weld.has(key):weld[key]=weld.size()
        ids.append(weld[key])
    for i in range(0,triangles.size(),3):
        var a:=triangles[i]
        var b:=triangles[i+1]
        var c:=triangles[i+2]
        if not check(mini(mini(a,b),c)>=0 and maxi(maxi(a,b),c)<ids.size(),"Out of range vertex"):return
        if ids[a]==ids[b] or ids[b]==ids[c] or ids[c]==ids[a]:continue
        var n:=(tool.point[b]-tool.point[a]).cross(tool.point[c]-tool.point[a])
        var out:=tool.normal[a]+tool.normal[b]+tool.normal[c]
        check(n.dot(out)<.0,"Inverted face")
        for edge in [Vector2i(ids[a],ids[b]),Vector2i(ids[b],ids[c]),Vector2i(ids[c],ids[a])]:
            edges[edge]=int(edges.get(edge,0))+1
    for edge in edges:
        check(edges[edge]==1 and edges.has(Vector2i(edge.y,edge.x)),"Loose or doubled edge")

func _initialize()->void:
    var small:=Tin.new()
    small.rod(Vector3.ZERO,Vector3.UP,.1,Color.RED)
    check(small._distant().is_empty(),"Unnecessary level")
    for n in [6,7,8,9,10,11,12,13,15,19,23,32]:
        for rings in [3,4,5,7,8]:
            var t:=Tin.new()
            for i in 4:
                var anchor:=Vector3.RIGHT*(i*5.)
                t.block(anchor,Vector3.ONE,Tin.INK)
                t.rod(anchor+Vector3.UP,anchor+Vector3.UP*3.,.73,Tin.BRASS,n,.16)
                t.oval(anchor+Vector3.DOWN*2.,Vector3(.64,.43,.936),Tin.CREAM,n,rings)
            t.block(Vector3.RIGHT*21.,Vector3.ONE,Tin.RED)
            var lod:=t._distant()
            skin(t,t.index)
            if lod.is_empty():
                check(n==6 and rings<=4,"Curve missing level")
                continue
            var low:PackedInt32Array=lod.values()[0]
            check(low.size()<t.index.size(),"No reduction")
            check(low.slice(-36)==t.index.slice(-36),"Lost trailing panels")
            skin(t,low)
    print(checks," checks, ",errors," failures.")
    quit(1 if errors else 0)
