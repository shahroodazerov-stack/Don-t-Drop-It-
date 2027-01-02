## Give each real pane its own rectangle. A shop window may cross several
## metres of wall. It should still have just one room lit behind it.
extends RefCounted
const Motion:=preload("res://inspection/motion.gd")

static func collect(building:Node3D) -> ArrayMesh:
    var tool:=SurfaceTool.new()
    var any:=false
    for m:MeshInstance3D in building.find_children("*","MeshInstance3D",true,false):
        if not m.mesh: continue
        for k in m.mesh.get_surface_count():
            var glass:=m.mesh.surface_get_material(k)
            if glass and "Clear glazing" in glass.resource_name:
                tool.append_from(m.mesh,k,Motion.transform_in_asset(building,m))
                any=true
    return _sheet(tool.commit_to_arrays()) if any else null

static func _root(links:PackedInt32Array,i:int) -> int:
    while links[i]!=i:i=links[i]
    return i

static func _sheet(data:Array) -> ArrayMesh:
    var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
    var faces:PackedInt32Array=data[Mesh.ARRAY_INDEX]
    var links:=PackedInt32Array()
    links.resize(points.size())
    var same:Dictionary[Vector3,int]={}
    # The imported mesh may split vertices at a corner. Join them
    # first, then join each triangle to its neighbours.
    for i in points.size():
        links[i]=same.get_or_add(points[i],i)
    for i in range(0,faces.size(),3):
        var a:=_root(links,faces[i])
        var b:=_root(links,faces[i+1])
        var c:=_root(links,faces[i+2])
        var first:=mini(a,mini(b,c))
        links[a]=first
        links[b]=first
        links[c]=first
    var low:=points.duplicate()
    var high:=points.duplicate()
    for i in points.size():
        # Links only point back, so every parent is settled by now.
        var root:=links[links[i]]
        links[i]=root
        low[root]=low[root].min(points[i])
        high[root]=high[root].max(points[i])
    var coords:=PackedVector2Array()
    var rooms:=PackedVector2Array()
    coords.resize(points.size())
    rooms.resize(points.size())
    var spans:=PackedColorArray()
    spans.resize(points.size())
    for i in points.size():
        var n:=links[i]
        var span:=high[n]-low[n]
        var p:=points[i]-low[n]
        var w:=maxf(span.x,span.z)
        coords[i]=Vector2((p.x if span.x>span.z else p.z)/maxf(w,.001),p.y/maxf(span.y,.001))
        var wide:=maxf(maxf(w,span.y),.001)
        spans[i]=Color(w/wide,span.y/wide,0.)
        if i==n:
            var center:=(low[i]+high[i])*.5
            # Double doors and the two sides of thin glass usually
            # share a room. Snap its address to a doorway-sized grid.
            var address:=(center/Vector3(1.79,.8,1.79)).round()
            # An atrium spanning several floors gets cool sky reflections.
            var measure:=-1. if span.y>4.2 or w>6.4 else minf(w,span.y)
            rooms[i]=Vector2(address.dot(Vector3(7.,23.,13.)),measure)
        else:rooms[i]=rooms[n]
    var clean:=[]
    clean.resize(Mesh.ARRAY_MAX)
    clean[Mesh.ARRAY_VERTEX]=points
    clean[Mesh.ARRAY_NORMAL]=data[Mesh.ARRAY_NORMAL]
    clean[Mesh.ARRAY_TEX_UV]=coords
    clean[Mesh.ARRAY_TEX_UV2]=rooms
    clean[Mesh.ARRAY_COLOR]=spans
    clean[Mesh.ARRAY_INDEX]=faces
    var mesh:=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,clean)
    return mesh
