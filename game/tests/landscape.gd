## Deterministic in-engine proof of the exact road used by the delivery.
extends SceneTree
const Board := preload("res://play/dispatch.gd")
const Library := preload("res://play/assets.gd")
const Depot := preload("res://play/depot.gd")
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Valley := preload("res://play/valley.gd")
const Weather := preload("res://play/weather.gd")
const Road := preload("res://play/roadside.gd")
const Houses := preload("res://play/dressing.gd")
const Camera := preload("res://play/camera.gd")
const Pilot := preload("res://tests/pilot.gd")
var db:Library
var garage:Depot
var board:Board
var args:PackedStringArray
var errors := 0
var checked := 0
var terrain_issues := {}
var track_stats := {}

# Inspect the same poses that reach the foliage batches. These long models
# have off-centre pivots and used to protrude into the travel lane.
class County extends Houses:
    var borders:=[]
    func _stamp(id:int,t:Transform3D,far_at:=108.,block:=.0) -> void:
        if id in [739,791,792,797,848,849,902,903,904,907,1018] and t.origin.y>=-40.:borders.append([id,t])
        super(id,t,far_at,block)
    func _single(id:int,p:Vector3,basis:Basis,end:=115.) -> Node3D:
        if id in [902,907]:borders.append([id,Transform3D(basis,p)])
        return super(id,p,basis,end)

func _init() -> void:
    call_deferred("run")

func run() -> void:
    db=Library.new()
    garage=Depot.new(db)
    board=Board.new(db,garage)
    args=OS.get_cmdline_user_args()
    if args.size()<2: args=["0","1"]
    root.msaa_3d=Viewport.MSAA_2X
    root.mesh_lod_threshold=1.85
    for job in board.all.values():
        if job.key<int(args[0]) or job.key>=int(args[1])+int(args[0]): continue
        await show(job)
    print("Checked ",checked," routes, ",errors," issues. Clipping ",terrain_issues)
    quit(1 if errors else 0)

func show(job:Dictionary) -> void:
    var before := Time.get_ticks_msec()
    var set_up := garage.resolve(job,Depot.Factory,true)
    var stage := Node3D.new()
    root.add_child(stage)
    var r := Course.new(db,job,set_up)
    var sky := Weather.new()
    stage.add_child(sky)
    sky.install(job.zone,job.night,job.rain,0 if args.has("low") else 2,false,job.hour)
    var rig := Rig.new()
    stage.add_child(rig)
    rig.build(garage,set_up,int(job.cargo))
    rig.handmade=job.handmade
    var d := Drive.new(r,garage.tune(job,set_up),1,rig)
    var camera := Camera.new()
    stage.add_child(camera)
    camera.current=true
    var floor_mesh := Valley.new()
    stage.add_child(floor_mesh)
    floor_mesh.prepare(r,sky)
    var s1 := Time.get_ticks_msec()
    floor_mesh.paint()
    var s2 := Time.get_ticks_msec()
    var roadway := Road.new()
    stage.add_child(roadway)
    roadway.install(d,rig,floor_mesh)
    var s3 := Time.get_ticks_msec()
    var houses:County
    if args.has("detail") or DisplayServer.get_name()!="headless":
        houses=County.new()
        stage.add_child(houses)
        houses.install(floor_mesh)
        houses.tick(1.,d.frame.origin)
        if not _clear_edges(houses):errors+=1
        if not _grounded(houses):errors+=1
        if houses.zone==5 and not _flock(houses):errors+=1
        print("Set dressing ",Time.get_ticks_msec()-s3,"ms, ",houses.amount," instances, ",houses.count," buildings, ",houses.crowd.cast.size()," visitors")
    print(job.key," ",job.title, "  H ",rig.height," W ",rig.width," L ",rig.front-rig.rear,"  build ",s1-before," + ",s2-s1," + ",s3-s2," ms  ",floor_mesh.tiles.size()," tiles")
    if not _continuous_ends(floor_mesh):errors+=1
    if not _banks(floor_mesh):errors+=1
    if not _valid_tile_meshes(floor_mesh):
        print("Terrain mesh failed on ",job.key)
        errors+=1
    for m in floori(r.total*2.):
        var s := m*.5
        var id := int(r.road(s).id)
        for side in [-1.,-.5,.0,.5,1.]:
            var x:float = side*(r.width(s)-.11)
            var gap := floor_mesh.ground(s,x).y-r.height(s,x)
            if gap>-.008:
                terrain_issues[id]=maxf(float(terrain_issues.get(id,-999.)),gap)
                if args.has("debug") and errors<9: print(s," ",x," height over by ",gap," id ",id)
                errors+=1
    var pilot := Pilot.new()
    if DisplayServer.get_name()!="headless" and args.size()>2:
        var tag := args[2]
        var aims := ["18"]
        if args.size()>3: aims=Array(args[3].split(","))
        for a in aims:
            var where := minf(r.finish-2.,r.start+float(a))
            d.requests.clear()
            while d.s<where and d.state==Drive.RUNNING and d.time<200.:
                pilot.step(d,1./60.)
                if pilot.counter%11==0:
                    rig.transform=d.frame
                    roadway.step(.1833,d.time)
                d.requests.clear()
            rig.transform=d.frame
            rig.roll(d.trip,d.steering*2.35,d.time,d.bounce,d.pitch,d.lean,d.tractor_angle,d.trailer_pitch)
            rig.pose(d.load_state.sway,d.load_state.wave,d.time,d.load_state.risk,d.load_state.holding)
            rig.night(job.night)
            sky.tick(d.time,d.progress())
            roadway.step(.016,d.time)
            houses.tick(d.time,d.frame.origin)
            camera.mode=2 if args.has("close") else (1 if args.has("far") else 0)
            camera.chase(d,rig,.016,false,true)
            houses.scenery.focus(camera.position)
            for k in 2 if checked==0 else 1:
                await RenderingServer.frame_post_draw
            var path := "%s-%02d-%s.png"%[tag,job.key,a]
            var picture := root.get_texture().get_image()
            var rs := RenderingServer
            var draws := rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
            var tris := rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
            print("shot ",path," ",d.s," ",d.v," ",draws," calls ",tris," primitives")
            if picture.save_png(path)!=OK: errors+=1
    stage.free()
    checked+=1

# Batches on the outside of the survey contain fewer tiles. Their indices
# must fit the smaller mesh. Heights and normals must agree at shared edges.
func _valid_tile_meshes(terrain:Valley) -> bool:
    var borders:={}
    var side:=Valley.TILES+1
    var tiles:=0
    for piece in terrain.get_children():
        if not piece is MeshInstance3D or piece.material_override!=terrain.sky.soil:continue
        var arrays:Array=piece.mesh.surface_get_arrays(0)
        var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
        var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
        var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
        var size:=floori(float(points.size())/(side*side))
        if size<1 or indices.size()!=size*Valley.TILES*Valley.TILES*6:return false
        for index in indices:
            if index<0 or index>=points.size():return false
        for i in points.size():
            var x:=i%side
            var slot:=i%(side*side)
            if x>0 and x<side-1 and slot>=side and slot<side*(side-1):continue
            var p:=points[i]
            var key:=Vector2(p.x,p.z)
            var value:=Vector4(normals[i].x,normals[i].y,normals[i].z,p.y)
            if p.y< -199. or borders.get_or_add(key,value)!=value:return false
        tiles+=size
    return tiles==terrain.tiles.size()

# Refine the nearest survey knot to the station under this point.
func _gap(field:Valley,point:Vector3) -> float:
    var route:=field.r
    var i:=field._index(Vector2i(roundi(point.x/Valley.UNIT),roundi(point.z/Valley.UNIT)))
    if i<0 or i>=field.nearest.size() or field.nearest[i]<0:return INF
    var s:=field.station[field.nearest[i]]
    s+=(point-route.at(s)).dot(route.tangent(s))
    var center:=route.at(s)
    var axis:=(route.at(s,1.)-center).normalized()
    return absf((point-center).dot(axis))-route.width(s)

func _clear_edges(town:County) -> bool:
    for item in town.borders:
        var id:int=item[0]
        var pose:Transform3D=item[1]
        var lo:=Library.vector(db.assets[id].minimum)
        var hi:=Library.vector(db.assets[id].maximum)
        for x in [lo.x,hi.x]:
            for z in [lo.z,hi.z]:
                if _gap(town.valley,pose*Vector3(x,0.,z))<-.08:
                    print("Verge enters road: ",town.job.key," model ",id," at ",pose.origin)
                    return false
    for spring in town.springs:
        var wall:=spring.get_node("Gorge") as MeshInstance3D
        var points:PackedVector3Array=wall.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
        for p in wall.global_transform*points:
            if p.y<spring.position.y+.1:continue
            if _gap(town.valley,p)<.5:
                print("Cascade enters road: ",town.job.key," at ",p)
                return false
    return true

# A change of road sections used to produce a vertical curtain more
# than 50 m high on Pinewood 7. Allow deliberate bridge cuts, and check
# the actual above-water rock faces and cascades against the lane.
func _banks(earth:Valley)->bool:
    var found:=false
    for pond in earth.ponds:
        for part:MeshInstance3D in pond.find_children("*","MeshInstance3D",true,false):
            if part.name=="Lace":found=true
            var points:PackedVector3Array=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
            for p in part.global_transform*points:
                if p.y<earth.lake_height or earth.from_path(p)>9.*earth.span:continue
                if _gap(earth,p)<.1:
                    print("Bank enters road on ",earth.r.job.key," at ",p)
                    return false
    if earth.r.job.key==37 and not found:
        print("Missing spill over the high bank in Red Mesa")
        return false
    for i in earth.floor_value.size()-earth.stride:
        if earth.clear[i]>41. or earth.clear[i]<5.*earth.span:continue
        var h:=earth.floor_value[i]
        if h< -199.:continue
        var east:=earth.floor_value[i+1]
        var south:=earth.floor_value[i+earth.stride]
        if maxf(h,maxf(east,south))<earth.lake_height:continue
        if (east> -199. and absf(east-h)>12.) or (south> -199. and absf(south-h)>12.):
            print("Split bank on ",earth.r.job.key," at ",earth.hem[i])
            return false
    return true

# The far hills behind the receiver used to split at the road's centerline.
func _continuous_ends(earth:Valley) -> bool:
    var road:=earth.r
    for s:float in [-34.,road.total+34.]:
        var a:=earth.ground(s,-.61)
        var b:=earth.ground(s,.61)
        if a.y> -90. and b.y> -90. and absf(b.y-a.y)>3.:
            print("Split horizon on ",road.job.key," at ",s," height ",absf(b.y-a.y))
            return false
    return true

func _grounded(town:County) -> bool:
    for entry in town.sheep:
        var model:Node3D=entry[0]
        var anchors:Dictionary=db.assets[entry[3]].anchors
        for key:String in anchors:
            if not key.begins_with("Foot"):continue
            var toe:=model.transform*Library.vector(anchors[key])
            var gap:=toe.y-town.valley.elevation(toe)
            if gap>.035:
                print("Raised foot on ",town.job.key," model ",entry[3]," gap ",gap)
                return false
    var corners:=town.valley.corners
    for item in corners.floats:
        var boat:=item.body as Node3D
        var surface:=item.surface as MeshInstance3D
        var half:Vector2=surface.mesh.size*.5
        for time:float in [.0,1.2,2.62,3.81]:
            corners.tick(time,item.rest.origin)
            var local:=surface.transform.affine_inverse()*boat.position
            var wave:=Weather.stream_level(surface,boat.position,time)
            if absf(local.x)>half.x or absf(local.z)>half.y or absf(local.y-wave.x)>.001:
                print("Beached prop on ",town.job.key," at ",local)
                return false
    return true

func _flock(town:County)->bool:
    var birds:=town.pigeons
    if not birds or not birds.sites:
        print("No pavement flock on ",town.job.key)
        return false
    for site in birds.sites:
        birds.reset()
        birds.step(1.,site.s-19.,false)
        if not birds.visible or birds.alarm>=.0:return false
        for p in site.points:
            if town.valley.from_path(p)<3.17*town.span+.4:return false
        var crust:=birds.crust.position
        birds.step(1.3,site.s-19.,true)
        if birds.alarm<.0:return false
        birds.step(1.431,site.s-19.,false)
        if birds.crust.position.distance_to(crust)>.002:return false
        birds.step(2.1,site.s-19.,false)
        if birds.crust.position.y<crust.y+2.5:return false
        birds.reset()
        birds.step(3.,site.s-9.,false)
        if birds.alarm<.0:return false
    birds.reset()
    return true
