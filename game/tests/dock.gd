## Full pickup and delivery. Instantiate the destination before departure,
## seek in both directions and verify the original item and all attachments.
extends SceneTree

const Lens := preload("res://play/camera.gd")
const View := preload("res://play/station_view.gd")
const Rig := preload("res://play/rig.gd")
const Dock := preload("res://play/dock.gd")
const Board := preload("res://play/dispatch.gd")
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Depot := preload("res://play/depot.gd")
const Library := preload("res://inspection/library.gd")
const Motion := preload("res://inspection/motion.gd")

var camera: Lens
var view := View.new()
var db: Library
var depot: Depot
var board: Board
var errors := 0
var checks := 0
var routes := 0
var modes := {}
var trucks := {}
var slots := {}
var verbose := false
var label := ""
var dense := false
var trace: FileAccess

func _init() -> void:
    _run.call_deferred()

func check(ok: bool, reason: String) -> void:
    checks += 1
    if ok:
        return
    errors += 1
    if errors<56:
        push_error(label+" "+reason)

func _near(a: Transform3D,b: Transform3D) -> bool:
    return a.origin.distance_to(b.origin)<.0005 and absf(a.basis.x.dot(b.basis.x)-1.)<.001 and absf(a.basis.y.dot(b.basis.y)-1.)<.001

func _run() -> void:
    var args := OS.get_cmdline_user_args()
    camera = Lens.new()
    root.add_child(camera)
    verbose = args.has("verbose")
    dense = args.has("dense")
    db = Library.new(not args.has("raw"))
    depot = Depot.new(db)
    board = Board.new(db,depot)
    var ids: Array[int] = []
    if args.has("keys"):
        for id in args[args.find("keys")+1].split(","):
            ids.append(int(id))
    if args.has("record"):
        trace = FileAccess.open(args[args.find("record")+1],FileAccess.WRITE)
    for job: Dictionary in board.all.values():
        if ids and not ids.has(job.key):
            continue
        if args.has("short") and job.key>=1000:
            continue
        _inspect(job,depot.resolve(job,Depot.Factory,true))
        if routes%7==0:
            await process_frame
    if not ids and not args.has("short"):
        check(routes==board.all.size(),"missing job")
        check(trucks.size()==Board.STOCK.size(),"missing truck")
        for ad_hoc in [
            [0,3,0],[0,140,0],[0,1,84],[8,1,0],[11,13,0],[13,12,0],
            [4,20,0],[48,11,0],[1200+10,1,83],[1219,1,91],[1235,1,92],
            [1256,5,0],[1263,8,0],[1273,20,0],[1288,11,0],[1303,14,0],[1314,6,0]
        ]:
            var job: Dictionary = board.all[ad_hoc[0]]
            var proposal := Depot.Factory.duplicate()
            proposal.truck = ad_hoc[1]
            proposal.trailer = ad_hoc[2]
            var tune := depot.resolve(job,proposal)
            _inspect(job,tune)
            await process_frame
    if trace:
        trace.close()
    camera.free()
    print("%d routes / %d vehicle types, %d sites, %d checks, %d errors" % [routes,trucks.size(),slots.size(),checks,errors])
    print(modes)
    quit(1 if errors else 0)

func _inspect(job: Dictionary, spec: Dictionary) -> void:
    var rig := Rig.new()
    root.add_child(rig)
    label = "%04d %s | truck %03d bed %03d" % [job.key,job.title,spec.truck,spec.carrier]
    var ok := rig.build(depot,spec,int(job.cargo),true)
    check(ok,"build")
    if not ok:
        rig.free()
        return
    var road := Course.new(db,job,spec)
    var d := Drive.new(road,depot.tune(job,spec),Drive.CLASSIC,rig)
    rig.global_transform = d.frame
    rig.roll(.0,.0,.0)
    var item := rig.cargo
    var original := item.get_instance_id()
    var deck := item.get_parent()
    var pose := item.global_transform
    var fish := rig.fish.size()
    var delivery := Dock.new()
    var pickup := Dock.new()
    root.add_child(pickup)
    root.add_child(delivery)
    var remote := delivery.begin(d,rig,true)
    check(remote,"receiver")
    check(_near(rig.global_transform,d.frame) and _near(item.global_transform,pose) and item.get_parent()==deck,"preload moved cargo")
    var shoulder:=1. if int(job.key)%2 else -1.
    var cape:bool=job.zone==2 and job.end==1286
    check(delivery.side()==(1. if cape else shoulder),"lane orientation")
    var loading := pickup.begin(d,rig,false)
    check(loading,"origin")
    if loading:check(pickup.side()==shoulder,"loading lane")
    check(rig.cargo==item and item.get_parent()==deck,"preload detached cargo")
    if remote and loading:
        trucks[int(spec.truck)] = true
        if verbose:
            print(label," ",pickup.site_id," ",pickup._kind," → ",delivery.site_id," ",delivery._kind)
        check(pickup.blocks_road()==(pickup.site_id==1488 and rig.vehicle_id==20),"apron")
        _cycle(pickup,d,rig,item)
        check(item.get_instance_id()==original and item.get_parent()==deck and rig.cargo==item,"identity after pickup")
        check(item.transform.is_equal_approx(rig.cargo_home),"pickup transform")
        check(_near(rig.global_transform,d.frame),"displaced rig")
        check(rig.fish.size()==fish,"lost passenger")
        pickup.free()
        if not is_instance_valid(item):
            check(false,"item lost with pickup")
            delivery.free()
            rig.free()
            return
        rig.roll(36.,.41,4.2,.04,.017,-.039,.31)
        rig.pose(Vector2(.11,.21),Vector2(.24,.44),4.2,.22)
        d.s = d.route.finish
        d._pose(1./60.,true)
        rig.global_transform = d.frame
        _cycle(delivery,d,rig,item)
        check(item.get_instance_id()==original and delivery.is_ancestor_of(item),"receiver lost original")
        check(rig.cargo==null and not rig.is_ancestor_of(item),"truck still loaded")
        check(_near(rig.global_transform,d.frame),"stopped away from finish")
        check(rig.fish.is_empty(),"fish remain on truck")
        if delivery._kind=="fitted":
            check(item.get_parent()==delivery._slot,"missed fitted slot")
        if delivery.site_id==1315 and delivery._kind=="fitted":
            check(is_instance_valid(delivery._glass),"sash")
        check(d.requests.is_empty() and d.state==Drive.RUNNING and d.time==.0,"changed drive state")
        routes += 1
    if is_instance_valid(pickup):
        pickup.free()
    delivery.free()
    rig.free()

func _cycle(dock: Dock, d: Drive, rig: Rig, item: Node3D) -> void:
    modes[dock._kind] = modes.get(dock._kind,0)+1
    slots[dock.site_id] = true
    check(dock.focus().is_finite(),"focus")
    check(dock.model.is_inside_tree(),"building")
    check(dock.site_id==int(d.job.end if dock.inbound else d.job.origin),"stop ID")
    if dock._kind in ["yard","garage","pasture"]:
        var bay:=dock._slot.get_parent()
        var part:=str({"yard":"Boardwalk","garage":"Parking","pasture":"Fencing"}[dock._kind])
        var deck:=bay.get_node(part) as MeshInstance3D
        check(deck.mesh.get_surface_count()==1,"batched stage")
        if dock._kind=="yard":
            var edge:=deck.get_aabb().end.y
            check(edge>=dock._slot.position.y-.001 and edge<=dock._slot.position.y+.006,"standing height")
        check(dock._shade and dock._shade.get_parent()==bay,"contact rides with the boards")
    var who := item.get_instance_id()
    var count := 80 if dense else 16
    var poses: Array[Transform3D] = []
    var inv := dock.global_transform.affine_inverse()
    var peak := .0
    var saved := []
    for k in range(count+1):
        var t := float(k)/count
        dock.sample(t)
        if not is_instance_valid(item):
            check(false,"payload freed mid transfer")
            return
        check(item.get_instance_id()==who and rig.cargo==item,"substitution")
        check(item.is_visible_in_tree(),"hidden cargo")
        var body := inv*item.global_transform
        poses.append(body)
        _framing(dock,d,rig,t,.0)
        if dock.toss:
            _silhouettes(dock,t)
            if k==0 and dock.toss.path.is_valid():_entrance(dock.toss)
        check(body.is_finite() and absf(body.basis.determinant()-1.)<.001,"shape changed")
        # The walk across the lawn is a cut in the picture, not travel.
        var cut := dock.porter!=null and dock.inbound and float(k-1)/count<Dock.Porter.CUT/Dock.Porter.DROP and t>=Dock.Porter.CUT/Dock.Porter.DROP
        if k and not cut:
            peak = maxf(peak,poses[k-1].origin.distance_to(body.origin))
        if trace:
            saved.append([_arr(body),_arr(inv*rig.global_transform)])
        if dock._shade and (k==0 or k==count):
            check(dock._shade.visible==(dock.inbound==(k==count)),"freight shadow remains on empty platform")
        if k==0:
            check((rig.is_ancestor_of(item) if dock.inbound else dock.is_ancestor_of(item)),"incorrect initial endpoint")
        elif k==count:
            check((dock.is_ancestor_of(item) if dock.inbound else rig.is_ancestor_of(item)),"incorrect final endpoint")
    if trace:
        trace.store_line(JSON.stringify({"id":dock.site_id,"truck":rig.vehicle_id,"carrier":rig.carrier_id,
            "cargo":rig.id,"kind":dock._kind,"model":_arr(dock.model.transform),"way":saved,
            "job":d.job.key,"arrive":dock.inbound,"slot":dock._slot.name}))
    check(peak*count<139.,"discontinuous travel %.3f" % peak)
    for k: int in [3,count-2,1,0,count,8,0]:
        dock.sample(float(k)/count)
        check(_near(inv*item.global_transform,poses[k]),"seek drift at %d / %d" % [k,dock.site_id])
    dock.complete()
    dock.sample(.3)
    dock.complete()
    check(_near(inv*item.global_transform,poses[count]),"fast-forward")
    if dock.greeters and dock.greeters.host and not dock.final_pad:
        var recipient:=preload("res://play/actor.gd").resident(d.job.npc)
        check((dock.greeters.host.who==recipient)==dock.inbound,"the customer on the ticket waits at the destination")
    if dock.inbound:
        if dock.reception:
            check(dock.reception.couple.size()==2,"both guests")
            var still:=dock.item.global_transform
            for t in [0.,.5,1.,1.8,2.6,4.,6.,10.,15.,22.,.0]:
                dock.settled(t,.65)
                _framing(dock,d,rig,1.,t)
                for guest:Node3D in dock.reception.couple:
                    var at:=guest.global_position
                    check(absf(guest.position.x)>1.48,"dance floor aisle")
                    _visible(at,.40,.95)
                    _visible(at+Vector3.UP*1.72,.40,.95)
            check(_near(still,dock.item.global_transform),"repeatable cake portrait")
        if rig.id==303:
            check(dock.fish.size()==3,"transferred fish")
            for fish in dock.fish:check(item.is_ancestor_of(fish),"fish aboard")
        _framing(dock,d,rig,1.,4.35)
        _framing(dock,d,rig,1.,22.1)
        if rig.id in [376,381]:
            _ride(dock,rig)
        if dock.platform_robot():
            _platform(dock,d,rig)
        if rig.vehicle_id==23 and dock._kind in ["yard","fitted"]:
            _quarry(dock,d,rig)
        if dock._kind=="pasture":
            var face:=dock.item.global_basis.z.normalized()
            var eye:=view.subject.direction_to(camera.position)
            check(face.dot(eye)>.36,"livestock facing away from the print")
        if d.job.key==55:
            var stack := dock.model.find_child("LaunchStack",true,false) as Node3D
            check(is_instance_valid(stack),"launch actor")
            var pad:=dock.final_pad
            view.aim(camera,dock,d,rig,1.,.0,1.)
            check(pad.connected and pad.cradle.visible,"wait for crane")
            check(dock.greeters.host.who=="1105" and pad.pilot.get_meta("resident_id")==1106,"engineer and pilot")
            var before:=pad.switch.position.y
            for second in [0.,1.,3.,3.25,4.4,5.,5.25,6.25,7.,8.9,11.,12.,13.7,16.,18.5,21.,27.,1.]:
                dock.settled(second,1.)
                view.aim(camera,dock,d,rig,1.,second,1.)
                var live:bool=second>=pad.IGNITION
                check((pad.display.uv1_offset.x>.0)==live,"telemetry at %.2f s"%second)
                check((pad.switch.position.y<before)==live,"switch at %.2f s"%second)
                for i in 3:
                    check(pad.buttons[i].emission_enabled==(second>=pad.IGNITION-3.+i),"lamp %d at %.2f s"%[i,second])
                var rise := pad.altitude(second)
                var original := Library.vector(dock._row.pivots.LaunchStack)
                check(absf(stack.position.y-original.y-rise)<.002,"lift at %.2f s" % second)
                if second>=4.4:
                    var point:=dock.model.to_local(pad.stage.global_transform*pad.CRADLE)
                    check(absf(point.x)<.01 and absf(point.z)<.01 and absf(point.y-rise-25.109)<.012,"coupled")
                if second>=5.71 and second<=11.:
                    for y in [1.524,28.96]:
                        _visible(dock.model.to_global(Vector3(0,y+rise,0)),.41,.95)
                elif second>=pad.RETURN:
                    check(not stack.visible and not pad.stage.visible,"left pad")
                    _visible(pad.pilot.global_position+Vector3.UP*1.42,.41,.88)
                    var face:=camera.to_local(pad.pilot.global_position+Vector3.UP*1.5)
                    var engineer:=camera.to_local(dock.greeters.host.global_position+Vector3.UP*1.5)
                    var separation:=engineer.x/-engineer.z-face.x/-face.z
                    check(separation>1.45/-face.z+.18/-engineer.z,"engineer clear of console")
                elif second<=5.:
                    _visible(pad.stage.global_transform*pad.CRADLE,.41,.95)
            view.aim(camera,dock,d,rig,1.,.0,1.)
            check(pad.cradle.visible and pad.stage.visible and pad.stage.transform.is_equal_approx(Transform3D.IDENTITY),"rewound")
            check(_near(inv*item.global_transform,poses[count]),"launch lost freight")
            _flight_path(dock)

func _ride(stop:Dock,rig:Rig) -> void:
    var part:=stop.item.find_child("Bull" if rig.id==376 else "Bell",true,false) as Node3D
    var foot:=stop.item.global_transform
    for score in [1,2,3]:
        stop.joy=score
        stop.settled(.0,1.)
        var rest:=part.global_transform
        stop.settled(.5,1.)
        var moving:=part.global_transform
        check(not _near(moving,rest),"still at first beat")
        stop.settled(8.,1.)
        var end:=part.global_transform
        stop.settled(14.,1.)
        check(_near(end,part.global_transform),"mechanism failed to stop")
        stop.settled(.5,1.)
        check(_near(moving,part.global_transform),"animation drift")
        check(_near(foot,stop.item.global_transform),"base moves on the boards")

func _platform(stop:Dock,d:Drive,rig:Rig) -> void:
    var bot:=stop.item
    var arm:=bot.find_child("Arm_R",true,false) as Node3D
    var rest:=arm.transform
    var foot:=bot.global_transform*stop._base
    for time in [.0,.32,.8,1.01,1.4,2.3,4.35,13.8]:
        stop.settled(time,1.)
        _framing(stop,d,rig,1.,time)
        check((bot.global_transform*stop._base).distance_to(foot)<.001,"robot slides on the platform")
        check(view.subject.distance_to(camera.position)<5.,"passenger too far away to see")
        if time>1.:
            check(bot.global_basis.z.dot(bot.global_position.direction_to(camera.position))>.82,"passenger facing away")
        if time==1.01:check(not _near(rest,arm.transform),"missed wave")
    stop.settled(.0,1.)
    check(_near(rest,arm.transform) and _near(bot.transform,stop._unloaded),"platform rewind")

func _quarry(stop:Dock,d:Drive,rig:Rig) -> void:
    # Screen bounds alone cannot detect the yellow tailgate in front of the people.
    var bed:=AABB(Vector3(-2.285,.78,-3.97),Vector3(4.57,3.14,5.4))
    for time in [.0,4.95,14.86]:
        _framing(stop,d,rig,1.,time)
        var eye:=rig.to_local(camera.position)
        for point in [view.get_box(stop).get_center(),stop.greeters.hero.global_position+Vector3.UP*1.48,stop.greeters.host.global_position+Vector3.UP*1.48]:
            check(bed.intersects_segment(eye,rig.to_local(point))==null,"quarry bed in front of subject")

func _flight_path(stop:Dock) -> void:
    var pad:=stop.final_pad
    # Keep both ends of the crane clear of a rising booster, even in
    # projection when the camera tilts up and the tower leaves the shot.
    var weight:=AABB(Vector3(-.725,-.59,-4.845),Vector3(1.45,1.86,1.81))
    var truss:=AABB(Vector3(-.48,.0,.0),Vector3(.96,1.1,14.))
    for aspect in [1.33,1.78,2.165,2.4]:
        for second in [6.55,7.3,8.,8.4,9.,9.5,10.,10.5,11.,11.5]:
            view._launch(camera,stop,aspect,Vector3.ZERO,AABB(),Vector3.BACK,second,1.)
            var plate:=camera.global_transform.affine_inverse()*stop.model.global_transform
            var core:=plate*Vector3(0.,33.5,0.)
            var arm:=plate*pad.arm.transform
            for box:AABB in [weight,truss]:
                var clearance:=INF
                for k in 8:
                    var p:=arm*box.get_endpoint(k)
                    clearance=minf(clearance,core.x-p.x*core.z/p.z)
                check(clearance>2.85,"crane clear of boosters at %.1f s"%second)
        for second in [15.45,18.,21.,24.]:
            stop.settled(second,1.)
            view._launch(camera,stop,aspect,Vector3.ZERO,AABB(),Vector3.BACK,second,1.)
            var host:=stop.greeters.host
            var pos:=camera.to_local(host.global_position+Vector3.UP*1.34)
            check(pos.x-.56>-pos.z*aspect*tan(deg_to_rad(camera.fov*.5)),"clear portrait")
            var deck:=stop.greeters
            check(absf(host.position.x-deck.deck.x)<deck.span.x*.5-.32,"engineer on deck")
    stop.settled(.0,1.)
    pad.seek(.0)

func _entrance(toss:Dock.Toss) -> void:
    var p:=toss.b
    var count:=240 if dense else 60
    for i in range(1,count+1):
        var q:=toss.push_in(float(i)/count).origin
        check(p.distance_to(q)<toss.shove*14./count,"load sped through doorway")
        p=q
    check(p.distance_to(toss.path.call(1.).origin)<.0001,"missed final shelf")

# The two actors should never walk into each other or share a face in projection.
func _silhouettes(dock: Dock, t: float) -> void:
    var a:=dock.greeters.hero.global_position
    var b:=dock.greeters.host.global_position
    check((a-b).slide(Vector3.UP).length()>.88,"greeters collide at %.3f" % t)
    var hero:=camera.to_local(a+Vector3.UP*1.50)
    var host:=camera.to_local(b+Vector3.UP*1.48)
    var delta:=Vector2(hero.x,hero.y)/hero.z-Vector2(host.x,host.y)/host.z
    var separation:=.21*(1./-hero.z+1./-host.z)
    check(delta.length()>separation,"faces overlap at %.3f" % t)
    if dock.toss.boards:
        var deck:=dock.greeters.deck.y+dock.toss.boards.position.y-dock.toss._boards_y
        check(absf(dock.greeters.host.position.y-dock.greeters.host.hop-deck)<.002,"feet slide off deck")

func _arr(p: Transform3D) -> Array:
    var a := []
    for v in [p.basis.x,p.basis.y,p.basis.z,p.origin]:
        a.append([v.x,v.y,v.z])
    return a

func _framing(dock: Dock, d: Drive, rig: Rig, t: float, clock: float) -> void:
    view.aim(camera,dock,d,rig,t,clock,1.)
    check(camera.transform.is_finite() and camera.fov>=25. and camera.fov<=56.,"lens")
    check(absf(camera.basis.determinant()-1.)<.001,"camera orientation")
    if d.job.key==55 and dock.inbound and clock>1.:
        return
    if dock.inbound and dock._kind=="fitted" and dock.site_id in view.ALCOVE and t>.8:
        # The load is inside the building by now. The picture is of the people.
        if t==1.:
            for person: Node3D in [dock.greeters.hero,dock.greeters.host]:
                for tall in [.05,1.5]:
                    _visible(person.global_position+Vector3.UP*tall,.41,.98)
        return
    var box := view.get_box(dock)
    for k in 8:
        _visible(box.get_endpoint(k),.41 if dock.inbound and t==1. else .02,.88 if not dock.inbound else .98)

func _visible(point: Vector3, left: float, bottom: float) -> void:
    var pos := camera.to_local(point)
    var lens := -pos.z*tan(deg_to_rad(camera.fov*.5))
    var size := camera.get_viewport().get_visible_rect().size
    var aspect := clampf(size.x/maxf(1.,size.y),.9,3.)
    var x := .5+.5*pos.x/(aspect*lens)
    var y := .5-.5*pos.y/lens
    check(pos.z<-.1 and x>=left and x<=.976 and y>=.025 and y<=bottom,
        "item framing (%.3f, %.3f)" % [x,y])
