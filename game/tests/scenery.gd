## Headless validation of the generated silhouettes, channel layout,
## coverage and near/far hysteresis with a moving placement.
extends SceneTree
const Scenery:=preload("res://play/scenery.gd")
const Library:=preload("res://play/assets.gd")
var db:=Library.new()
var errors:=0
var examined:=0
var vertices:=0
var worst:=.0

func _initialize()->void:
    call_deferred("run")

func expect(value:bool,label:String)->void:
    if value:return
    errors+=1
    if errors<12:print("ISSUE ",label)

func inspect_all(s:Scenery)->void:
    for id:int in db.assets:
        if not (Scenery.LAST_BRANCH.has(id) or id in [840,843] or (id>=485 and id<=594) or (id>=932 and id<=937) or (id>=1020 and id<=1111) or (id>=1270 and id<=1324)):continue
        var shape:=s.get_shape(id)
        expect(shape!=null,"missing %d"%id)
        if not shape:continue
        examined+=1
        expect(shape.get_surface_count()==1,"surfaces %d"%id)
        var fmt:=shape.surface_get_format(0)
        expect((fmt & Mesh.ARRAY_FORMAT_COLOR)!=0 and (fmt & Mesh.ARRAY_FORMAT_NORMAL)!=0,"normals & colours %d"%id)
        var paint:=shape.surface_get_material(0) as BaseMaterial3D
        expect(paint!=null and paint.vertex_color_use_as_albedo,"paint %d"%id)
        vertices+=shape.surface_get_array_len(0)
        var box:=shape.get_aabb()
        var orig:=db.assets[id] as Dictionary
        var low:=Library.vector(orig.minimum)
        var high:=Library.vector(orig.maximum)
        if orig.has("flight"):
            # Compare with the same spread-wing pose as the moving model.
            var birds:=preload("res://inspection/animals.gd").new(db)
            var bird:=birds.animal(id)
            birds.flight(bird,.92,.0)
            var pose:=AABB()
            var first:=true
            for m:MeshInstance3D in bird.find_children("*","MeshInstance3D",true,false):
                var t:=preload("res://inspection/motion.gd").transform_in_asset(bird,m)
                for v:Vector3 in m.mesh.get_faces():
                    pose=AABB(t*v,Vector3.ZERO) if first else pose.expand(t*v)
                    first=false
            low=pose.position
            high=pose.end
            bird.free()
            expect(box.size.x>float(orig.size[0])*1.7,"wing span %d"%id)
        var distance:=maxf(box.position.distance_to(low),box.end.distance_to(high))
        var ratio:=distance/(high-low).length()
        worst=maxf(worst,ratio)
        expect(ratio<.09,"silhouette %d changed %.3f of diagonal"%[id,ratio])

func check_aprons() -> void:
    var lanes:=preload("res://inspection/routes.gd").new(db)
    for id:int in [625,626,627,629,630]:
        var piece:=lanes.segment(id)
        var hull:=piece.find_child("Hull",true,false) as MeshInstance3D
        var mesh:=preload("res://play/roadside.gd")._sweep(hull.mesh,id)
        var h:=.0
        for p in mesh.get_faces():
            if absf(p.x)>2.48:h=maxf(h,p.y)
        expect(mesh.get_faces().size()>500 and h<=.019,"raised edge at loading dock "+str(id))
        expect(hull.mesh.get_aabb().end.y>.1,"swept the original road "+str(id))
        piece.free()

func check_rooms() -> void:
    for id in [558,583]:
        var house:=db.instance(id)
        var glass:=preload("res://play/windows.gd").collect(house)
        house.free()
        expect(glass!=null,"lit rooms "+str(id))
        if not glass:continue
        var data:=glass.surface_get_arrays(0)
        var faces:PackedInt32Array=data[Mesh.ARRAY_INDEX]
        var rooms:PackedVector2Array=data[Mesh.ARRAY_TEX_UV2]
        var coords:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
        var separate:={}
        var split:=false
        for i in range(0,faces.size(),3):
            var pane:=rooms[faces[i]]
            if rooms[faces[i+1]]!=pane or rooms[faces[i+2]]!=pane:split=true
            if pane.y>.4:separate[pane]=true
        expect(not split and separate.size()>3,"one light per pane")
        for uv in coords:expect(uv.is_finite() and uv.x>=.0 and uv.y>=.0 and uv.x<=1. and uv.y<=1.,"glass coordinates")

func check_fields(s:Scenery) -> void:
    for id:int in Scenery.Crops.LIMIT:
        var model:=db.instance(id)
        var raw:MeshInstance3D=model.find_child("Hull",true,false)
        var mesh:=s.treetop(id,raw.mesh)
        expect(mesh.get_surface_count()==raw.mesh.get_surface_count(),"all crop materials "+str(id))
        var vertices0:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
        var lods:Array=RenderingServer.mesh_get_surface(mesh.get_rid(),0).get("lods",[])
        var faces:=Scenery.indices(lods.back().index_data,vertices0.size())
        var box:=AABB()
        var base:int=raw.mesh.surface_get_array_len(0)
        for i in faces:
            expect(i>=base and i<vertices0.size(),"last crop indices "+str(id))
            box=box.expand(vertices0[i])
        var source:=Library.vector(db.assets[id].size)
        var fraction:=box.size/source
        expect(fraction.x>.73 and fraction.y>.75 and fraction.z>.61,"crop vanished "+str(id)+" "+str(fraction))
        expect(fraction.x<1.26 and fraction.y<1.28 and fraction.z<1.44,"crop spread "+str(id))
        expect(faces.size()<3400,"heavy field "+str(id))
        model.free()

func check_trees(s:Scenery) -> void:
    var valley:=preload("res://play/distance_view.gd").new()
    valley.scenery=s
    for id:int in Scenery.LAST_BRANCH:
        var model:=db.instance(id)
        var raw:MeshInstance3D=model.find_child("Hull",true,false)
        var original:=raw.mesh as ArrayMesh
        var shape:=s.treetop(id,original)
        var base:=original.surface_get_array_len(0)
        var count:=shape.surface_get_array_len(0)
        var far:=valley._indexed(id)
        expect(count>base and not far.is_empty(),"crown "+str(id))
        if count>base and not far.is_empty():
            var lods:Array=RenderingServer.mesh_get_surface(shape.get_rid(),0).get("lods",[])
            var indices:=Scenery.indices(lods.back().index_data,count)
            expect(indices.size()==s.get_shape(id).surface_get_array_index_len(0),"whole tree "+str(id))
            var fits:=true
            for i in indices.size():
                if indices[i]<base or indices[i]>=count:fits=false
            expect(fits,"last layer indices "+str(id))
            expect(shape.surface_get_material(0)==original.surface_get_material(0),"tree paint")
        model.free()
    for id:int in valley.TREE_CUT:
        var far:=valley._indexed(id)
        var low:=INF
        var high:=-INF
        for i:int in far[4]:
            low=minf(low,far[0][i].y)
            high=maxf(high,far[0][i].y)
        var box:=s.get_shape(id).get_aabb()
        expect(low<box.position.y+.09 and high>box.position.y+.91*box.size.y,"distant tree "+str(id))
    valley.free()

# Two distant chapels share a surface. The second roof must index its own
# walls, and the columns under the bell must survive the distance cut.
func check_village(s:Scenery) -> void:
    var village:=preload("res://play/distance_view.gd").new()
    village.scenery=s
    var id:=1270
    var source:=s.get_shape(id)
    village.pots[Vector2i(id,0)]=[Transform3D.IDENTITY,Transform3D(Basis.IDENTITY,Vector3.RIGHT*48.)]
    village._scatter()
    if village.get_child_count()!=1 or not source:
        expect(false,"one sector for two buildings")
        village.free()
        return
    var joined:MeshInstance3D=village.get_child(0)
    var data:=joined.mesh.surface_get_arrays(0)
    var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
    var faces:PackedInt32Array=data[Mesh.ARRAY_INDEX]
    var count:=source.surface_get_array_len(0)
    expect(points.size()==count*2 and not faces.is_empty(),"indexed village")
    var half:=faces.size()/2
    var paired:=true
    for i in half:
        if faces[i]<0 or faces[i]>=count or faces[i]+count!=faces[i+half]:paired=false
    expect(paired,"separate building indices")
    var top:=source.get_aabb().end.y
    var supports:=false
    for i in half:
        var y:=points[faces[i]].y
        if y>top*.62 and y<top*.78:supports=true
    expect(supports,"bell tower")
    village.free()

# Contact is projected in world space. A quarter turn must rotate the
# mark as well, and overlaps keep the darker print without going black.
func check_imprints() -> void:
    var press:=preload("res://play/ground_shade.gd").new(Rect2(-24.,-16.,48.,32.))
    var spot:=Vector3(6.,.0,-5.)
    var radii:=Vector2(3.,.62)
    var axes:=Basis(Vector3.UP,PI*.5)
    press.oval(spot,axes,radii,.8)
    var pin:=Vector2i(((Vector2(spot.x,spot.z)-press.corner)*press.pixels).floor())
    var middle:=pin.y*press.extent.x+pin.x
    var width:=roundi(press.pixels)
    expect(press.mask[middle+width]==0,"narrow footprint")
    expect(press.mask[middle+width*press.extent.x]>40,"rotated footprint")
    var center:=press.mask[middle]
    press.oval(spot,axes,radii,.2)
    expect(press.mask[middle]==center and center>150,"single contact")
    press.oval(Vector3(-72.,0.,-64.),axes,radii,.8)
    expect(press.mask[0]>0 and press.mask[press.extent.x-1]==0,"clipped contact")

func check_yard() -> void:
    var sky:=preload("res://play/weather.gd").new()
    root.add_child(sky)
    sky.install(0,false,false,0,true)
    var yard:=preload("res://play/yard.gd").new()
    root.add_child(yard)
    yard.install(db,sky)
    var ground:=yard.fields.get_node("Drive") as MeshInstance3D
    var field:=ground.mesh.surface_get_arrays(0)
    var points:PackedVector3Array=field[Mesh.ARRAY_VERTEX]
    var coords:PackedVector2Array=field[Mesh.ARRAY_TEX_UV]
    var normals:PackedVector3Array=field[Mesh.ARRAY_NORMAL]
    # With no UVs, the shader paints the entire garden as a sandy verge.
    expect(coords.size()==points.size(),"driveway coordinates")
    var grass:=false
    var path:=false
    for i in coords.size():
        if points[i].z>=-6.:continue
        if coords[i].y>2.:grass=true
        if coords[i].y<0.:path=true
        expect(normals[i].is_normalized() and normals[i].y>0.,"meadow slope")
    expect(grass and path,"green banks on either side of the path")
    yard.free()
    sky.free()

func check_skin() -> void:
    var wildlife:=preload("res://inspection/animals.gd").new(db)
    var skins:=preload("res://play/wildlife_skin.gd").new()
    for id in [1020,1060,1061,1062,1063,1064]:
        var model:=wildlife.animal(id)
        root.add_child(model)
        skins.dress(model,db.assets[id])
        expect(skins.live.has(model),"pasture skin "+str(id))
        if skins.live.has(model):
            var body:=skins.live[model]
            var mesh:=skins.cache[id]
            expect(mesh.get_surface_count() in [1,2],"one draw per finish")
            var near_count:=0
            var total:=0
            for part:MeshInstance3D in body.parts:
                for k in part.mesh.get_surface_count():total+=part.mesh.surface_get_array_len(k)
            for k in mesh.get_surface_count():
                near_count+=mesh.surface_get_array_len(k)
                expect(mesh.surface_get_material(k)!=null,"keeping the paint")
                var levels:Array=RenderingServer.mesh_get_surface(mesh.get_rid(),k).get("lods",[])
                expect(levels.size()>=2,"keeping the lower levels")
            expect(near_count==total,"all original vertices")
            for phase in [.14,.42,.86]:
                if not wildlife.flight(model,.96,phase):wildlife.cycle(model,phase)
                skins.pose(model)
                for i in body.parts.size():
                    var expected:Transform3D=body.parts[i].global_transform
                    var actual:=body.skeleton.get_bone_pose(i)
                    expect(actual.is_equal_approx(expected),"joint pose "+str(id))
        model.free()

func check_flight() -> void:
    var wildlife:=preload("res://inspection/animals.gd").new(db)
    var rng:=RandomNumberGenerator.new()
    rng.seed=1024
    for id in range(1060,1065):
        var model:=wildlife.animal(id)
        var wing:=model.find_child("Wing_L",true,false) as Node3D
        var path:=preload("res://play/flight_path.gd").new(model,id,Vector3.ZERO,Basis.IDENTITY,1,0,rng)
        path.tick(wildlife,1.,Vector3.ZERO)
        var old:=wing.transform
        var moved:=false
        for t in 30:
            var p:=model.position
            path.tick(wildlife,1.+(t+1)*.04,Vector3.ZERO)
            var forward:=(model.position-p).normalized()
            expect(model.basis.z.dot(forward)>.996,"flight tangent "+str(id))
            moved=moved or not wing.transform.is_equal_approx(old)
        expect(moved,"wing cycle "+str(id))
        if id==1060:
            var post:=Vector3(4.,.9,-17.)
            path.perch(post,Basis.IDENTITY,Vector3.ZERO,0)
            path.tick(wildlife,3.,Vector3.ZERO)
            expect(model.position.is_equal_approx(post),"sitting on rail")
            for t in [3.1,4.3]:path.tick(wildlife,t,Vector3.FORWARD*9.)
            expect(model.position.y>4.,"clears the lane")
            path.tick(wildlife,4.5,Vector3.ZERO)
            expect(model.position.is_equal_approx(post),"retry restores rail")
        model.free()

func run()->void:
    check_flight()
    check_skin()
    check_rooms()
    check_aprons()
    check_yard()
    check_imprints()
    for quality in 3:
        var s:=Scenery.new(db,quality)
        if quality==1:
            inspect_all(s)
            check_village(s)
            check_trees(s)
            check_fields(s)
        var resident:=db.instance(1066)
        resident.position=Vector3(8.,3.,-1.)
        root.add_child(resident)
        s.watch(1066,resident,25.,90.,true)
        expect(s.pairs.size()==1,"attached")
        if s.pairs:
            var p:=s.pairs.front() as Scenery.Pair
            var boundary:=(sqrt(p.inner)+sqrt(p.outer))*.5
            for x in [boundary-3.,boundary,boundary+3.,boundary,boundary-3.]:
                resident.position.z+=1.
                var near_view:bool=(x<boundary if absf(x-boundary)>.1 else resident.visible)
                s.focus(resident.position+Vector3.RIGHT*x)
                expect(near_view==resident.visible,"switch distance or hysteresis")
                expect(near_view!=p.far_node.visible,"exactly one visible")
                if not near_view:expect(resident.transform==p.far_node.transform,"moving root")
            s.focus(resident.position+Vector3.RIGHT*(boundary+3.))
            s.reset_focus()
            expect(resident.visible and not p.far_node.visible,"replay animates joints immediately")
            s.focus(resident.position+Vector3.RIGHT*boundary)
            expect(resident.visible and not p.far_node.visible,"same choice as fresh load")
            p.far_node.free()
        resident.free()
    expect(examined==285,"all variants")
    print("Scenery ",examined," meshes / ",vertices," vertices / widest relative deviation ",snappedf(worst,.0001)," / ",errors," issues")
    quit(1 if errors else 0)
