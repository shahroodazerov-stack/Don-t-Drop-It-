## Check the skinned fingers and cap against the actual cake during the
## transfer. A wrist marker can reach the board while the hand misses it.
extends "res://tests/dock.gd"

var hz:=30
var vertices:Dictionary[int,PackedVector3Array]={}
var checked:=0
var peak_gap:=.0
var headroom:=INF

func _run() -> void:
    db=Library.new(true)
    depot=Depot.new(db)
    board=Board.new(db,depot)
    var job:Dictionary=board.all[0]
    var spec:=depot.resolve(job,Depot.Factory,true)
    var window:=SubViewport.new()
    root.add_child(window)
    camera=Lens.new()
    window.add_child(camera)
    var sizes:={15:Vector2i(1024,768),30:Vector2i(844,390),60:Vector2i(960,540),120:Vector2i(2532,1170)}
    for rate in sizes:
        window.size=sizes[rate]
        hz=rate
        checked=0
        peak_gap=.0
        headroom=INF
        _inspect(job,spec)
        print("%d Hz: %d frames held, largest gap %.1f mm, minimum headroom %.1f mm"%[hz,checked,peak_gap*1000.,headroom*1000.])
        check(checked>hz*6,"Both trips across the yard")
        await process_frame
    window.free()
    print("Cake: %d checks, %d issues."%[checks,errors])
    quit(int(errors>0))

func _points(body:Skeleton3D) -> void:
    var mesh:=body.find_child("Body",true,false) as MeshInstance3D
    if not mesh or not mesh.skin:
        check(false,"Missing courier skin")
        return
    var bones:={}
    for i in mesh.skin.get_bind_count():
        var tag:=mesh.skin.get_bind_name(i)
        if tag in [&"Cap",&"Head",&"Hand_L",&"Hand_R",&"Fingers_L",&"Fingers_R"]:
            var bone:=body.find_bone(tag)
            bones[i]=bone
            vertices[bone]=PackedVector3Array()
    for surface in mesh.mesh.get_surface_count():
        var arrays:=mesh.mesh.surface_get_arrays(surface)
        var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
        var ids:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
        # Only use vertices rigidly bound to one joint. Include the full
        # silhouette of the fingers, the cap, peak and the courier's hair.
        var stride:=ids.size()/points.size()
        for i in points.size():
            var at:=i*stride
            if bones.has(ids[at]) and weights[at]>.99:
                vertices[bones[ids[at]]].append(points[i])
    check(vertices.size()==6,"All six bone groups")

func _cycle(dock:Dock,d:Drive,rig:Rig,item:Node3D) -> void:
    var body:Skeleton3D=dock.porter.hero.body
    if vertices.is_empty():_points(body)
    var dt:=1./hz
    var count:=ceili(dock.length()*hz)
    var startled:=false
    for i in range(count+1):
        var progress:=minf(1.,i*dt/dock.length())
        dock.sample(progress)
        dock.animate(dt)
        rig.animate(dt,dock.porter.stumble)
        if dock.porter.stumble>.8 and rig._clinging:startled=true
        if dock.porter.grip<.999:continue
        # At the cut to the bandstand the porter stands in front of the
        # table. Both the shoes and the hair of the sugar couple must fit.
        view.aim(camera,dock,d,rig,progress,i*dt,.65)
        if dock.inbound and i*dt>=dock.porter.CUT:
            var eye:=dock.model.to_local(camera.global_position)
            check(eye.z<4.9 and absf(eye.x)<1.,"The lens must stay inside the front festoon")
        _visible(dock.porter.hero.global_position,.03,.96)
        for doll in rig.toppers:_visible(doll.to_global(Vector3.UP*2.05),.03,.96)
        checked+=1
        var relative:=item.global_transform.affine_inverse()*body.global_transform
        var nearest:=[INF,INF,INF]
        for bone in vertices:
            var tag:=body.get_bone_name(bone)
            var group:=0 if tag.ends_with("_L") else (1 if tag.ends_with("_R") else 2)
            var skin:=relative*body.get_bone_global_pose(bone)*body.get_bone_global_rest(bone).affine_inverse()
            var points:PackedVector3Array=skin*vertices[bone]
            var distance:float=nearest[group]
            for p in points:
                if -p.y>=distance:continue
                var radial:=Vector2(p.x/.755,p.z/.724).length()
                var gap:=maxf(-p.y,(radial-1.)*.73)
                if group!=2:gap=maxf(gap,p.y-.092)
                distance=minf(distance,gap)
            nearest[group]=distance
        peak_gap=maxf(peak_gap,maxf(nearest[0],nearest[1]))
        headroom=minf(headroom,nearest[2])
        var stamp:="at %d Hz, %.3f s"%[hz,i*dt]
        for hand in 2:
            check(absf(nearest[hand])<.032,"Palm %d contact %.3f %s"%[hand,nearest[hand],stamp])
        check(nearest[2]>=-.003,"Cap cuts into icing %.3f %s"%[nearest[2],stamp])
    check(startled,"Cake couple react to the stumble")
    dock.complete()
