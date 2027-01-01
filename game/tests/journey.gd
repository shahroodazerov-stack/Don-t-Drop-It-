## Headless invocation uses the same inputs, sim and attached instances as the game.
## Pass -- 0,8,16,32,55 or -- all, optionally 'photo' followed by a path prefix.
extends SceneTree
const Journey:=preload("res://play/journey.gd")
const Library:=preload("res://play/assets.gd")
const Mixer:=preload("res://audio/mixer.gd")
const Profile:=preload("res://play/profile.gd")
const Board:=preload("res://play/dispatch.gd")
const Depot:=preload("res://play/depot.gd")
# Log successful model instantiations in gameplay, independent of the
# collection viewer. Use -- all report /absolute/path.json.
class OnRoad extends Library:
    var loaded:Dictionary={}
    var key:=0
    func instance(id:int)->Node3D:
        var model:=super.instance(id)
        if model:
            if not loaded.has(id):loaded[id]={}
            loaded[id][key]=int(loaded[id].get(key,0))+1
        return model

var db:Library
var depot:Depot
var board:Board
var prefs:Profile
var mix:Mixer
var output:=""
var captures:=0
var shots:=[]
var current:=0
var error_count:=0
var checks:=0
var args:PackedStringArray
var working:=false
var dt:=1./60.
var observed:={}
var sim:Journey

func _initialize() -> void:
    call_deferred("run")

## tests/player.gd behind the five buttons that this loop reads.
class Hand extends "res://tests/player.gd":
    var grip:=false
    func read(d,dt:=5./60.) -> void:
        super(d,dt)
        grip=fire

func expect(value:bool,text:String)->void:
    checks+=1
    if value:return
    error_count+=1
    if error_count<20: print("ISSUE ",current," ",text)

func run() -> void:
    args=OS.get_cmdline_user_args()
    db=OnRoad.new() if args.has("report") else Library.new()
    depot=Depot.new(db)
    board=Board.new(db,depot)
    prefs=Profile.new(depot,"")
    mix=Mixer.new()
    root.add_child(mix)
    if args.has("photo"): output=args[args.find("photo")+1]
    if args.has("high"): prefs.prefs.graphics=2
    if args.has("low"): prefs.prefs.graphics=0
    root.msaa_3d=Viewport.MSAA_2X
    root.mesh_lod_threshold=1.9
    var ids := "0,8,16,32,55" if args.is_empty() else args[0]
    var chosen := board.all.keys() if ids=="all" else []
    if ids=="career": chosen=range(56)
    elif ids=="frost":
        for id in board.all:
            if board.all[id].zone==3:chosen.append(id)
    elif ids!="all":
        for id in ids.split(","): chosen.append(int(id))
    for id in chosen:
        current=id
        if db is OnRoad:db.key=current
        await test_one(id)
        await process_frame
        db.trim(180)
    if db is OnRoad:
        var file:=FileAccess.open(args[args.find("report")+1],FileAccess.WRITE)
        if file:
            file.store_string(JSON.stringify(db.loaded,"  "))
            file.close()
        expect(file!=null,"write model usage report")
        print(db.loaded.size()," unique models loaded on routes")
    print("Drove ",chosen.size()," jobs | ",checks," checks | ",captures," plates | ",error_count," issues | ",mix.samples.size()," cues. ",observed)
    mix.stop_all()
    mix.free()
    quit(1 if error_count else 0)

func capture(label:String) -> void:
    if not output or DisplayServer.get_name()=="headless":return
    for f in 2 if captures<1 else 1: await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    var path := "%s-%04d-%s.png"%[output,current,label]
    expect(image.save_png(path)==OK,"capture")
    captures+=1

func log_event(event:String,_details) -> void:
    observed[event]=int(observed.get(event,0))+1

func test_one(id:int) -> void:
    sim=Journey.new()
    root.add_child(sim)
    sim.event_sent.connect(log_event)
    var job:Dictionary=board.all[id]
    var parts:=depot.resolve(job,prefs.build,true)
    var now:=Time.get_ticks_msec()
    sim.ticket(prefs,job,parts,mix)
    for stage in 5:
        if not sim.prepare():
            expect(false,"Set-up "+str(stage))
            sim.free()
            return
    var d:=sim.d
    var pilot:=Hand.new("casual" if job.twist=="bear" else "sharp",id)
    var tries:=0
    var load_elapsed:=Time.get_ticks_msec()-now
    var full:=args.has("full")
    var crash:=args.has("crash")
    var item:=sim.start.item
    var skyline:=sim.houses.overhead
    var flight_marks:=[.61,2.4,3.94,5.2]
    var gondola_marks:=[69.,48.,31.,16.]
    if "flight" in args:
        if job.zone==3:
            print("Lift ",id," at ",skyline.station," ground ",skyline.under_wire," road ",skyline.road_clearance," need ",sim.rig.height)
            expect(not skyline.lifts.is_empty(),"lift located")
            expect(skyline.under_wire>1.18,"lift clears terrain")
            expect(skyline.road_clearance>sim.rig.height+1.03,"lift clears load")
        if skyline.flight_id:
            print("Flight ",id," vehicle ",skyline.flight_id," at ",skyline.flight_station," height ",skyline.target.y)
    if "flight" in args and skyline.flight_id:
        var previous:=Vector3.INF
        var under:=INF
        var lowest:=INF
        var closest:=INF
        for k in 161:
            var distance_m:=lerpf(-6.8,6.8,k/160.) if skyline.flight_id==1202 else (k*9.7/160.-skyline.PASS_TIME)*skyline.speed
            var path:Vector3=skyline.target+skyline._offset(distance_m)
            if skyline.flight_id==1202:path.y-=.97
            # Horizontal speed is constant. The steepest climb near
            # exit is .58 m per horizontal metre.
            if k:
                var step_m:=.085 if skyline.flight_id==1202 else 9.7/160.*skyline.speed
                var hop:=path-previous
                expect(absf(Vector2(hop.x,hop.z).length()-step_m)<.001,"flight path discontinuity")
                expect(absf(hop.y)<step_m*.6,"ascent rate")
            previous=path
            var ground:=sim.earth.elevation(path)
            if ground> -59.:under=minf(under,path.y-ground)
            for actor:Node in sim.houses.get_children():
                if not actor.has_meta("frontage"):continue
                var row:Dictionary=db.assets[actor.get_meta("frontage")]
                var b:=AABB(Library.vector(row.minimum),Library.vector(row.size))
                var point:Vector3=actor.to_local(path)
                var on_box:=point.clamp(b.position,b.end)
                var gap:float=path.distance_to(actor.to_global(on_box))
                closest=minf(closest,gap)
            lowest=minf(lowest,path.y-sim.route.at(skyline.flight_station).y)
        print("Clearance ",id," floor ",under," house ",closest," deck ",lowest)
        expect(under>1.8,"flight above ground")
        expect(closest>(4. if skyline.flight_id==1202 else (7.4 if skyline.flight_id==1200 else 5.8)),"flight clears buildings")
    if "frontage" in args:
        var buildings:=0
        for actor:Node in sim.houses.get_children():
            if not actor.has_meta("frontage"):continue
            var row:Dictionary=db.assets[actor.get_meta("frontage")]
            var rect:=AABB(Library.vector(row.minimum),Library.vector(row.size))
            var center:Vector3=actor.transform*rect.get_center()
            var half:Vector3=actor.scale*rect.size*.5
            var orientation:Basis=actor.basis.orthonormalized().transposed()
            # Sweep a metre past both road edges at 50 cm intervals.
            for u in range(0,ceili(sim.route.total*2.)):
                var s:=u*.5
                var width:=maxf(sim.route.width(s),3.18*sim.route.span)+.74
                for side in [-1.,1.]:
                    var p:=orientation*(sim.route.at(s,width*side)-center)
                    if absf(p.x)<half.x and absf(p.z)<half.z:
                        expect(false,"frontage %d crosses shoulder at %.2f m"%[row.id,s])
            buildings+=1
        expect(buildings>0,"empty town")
        print("Town ",id," buildings ",buildings)
    if full:
        # The cake porter takes longer than a normal pickup. Run the actual
        # sequence to completion instead of assuming the generic duration.
        sim.reveal()
        var frames:=ceili(sim.pickup_time/dt)
        for tick in frames+1:
            if sim.phase!=Journey.LOADING:break
            sim.advance(dt)
            if tick%3==0:sim.present(3.*dt)
            if tick==frames/2:await capture("pickup")
    else:sim.skip()
    sim.present(dt)
    expect(sim.phase==Journey.DRIVING and sim.rig.cargo==item,"Single cargo aboard")
    expect(not sim.started and d.time==0.,"Clock idle")
    # KEEP_HEIGHT gives the same normalized vertical framing on phone and tablet.
    var hitch:=sim.camera.to_local(d.frame*Vector3(0.,.2,sim.rig.rear))
    var bottom:=.5+hitch.y/(2.*hitch.z*tan(deg_to_rad(sim.camera.fov*.5)))
    expect(hitch.z<0. and bottom<.95,"Hitch clears the home indicator (%.3f)"%bottom)
    var marks:=[.15,.54,.84,.968] if not args.has("short") else [.275]
    var safe:=false
    var step:=0
    var resumed:=false
    var crossings:Dictionary={}
    var crew:=sim.earth.turnout
    var stopped_at:=[22.,13.,6.,1.]
    var honked:=0
    var before_cash:=prefs.coins
    if "crew" in args and crew.id:
        print("Turnout ",id," vehicle ",crew.id," with ",crew.crew.name," station ",crew.station," side ",crew.side," greet ",crew.allowed)
        if crew.id==1176:expect(crew.passenger!=null,"livestock")
        if crew.id in [1170,1177]:expect(crew.rider!=null,"platform operator")
        expect(not crew.credit(crew.station-34.,.0),"no tips from across town")
    for tick in 40000:
        if tick%5==0:pilot.read(d)
        var greet:=false
        if "crew" in args and crew.id and crew.station-d.s<16. and d.s<crew.station and crew.allowed:
            greet=true
            honked+=1
        sim.advance(dt,pilot.gas,pilot.brake,pilot.steer,pilot.grip,pilot.horn or greet)
        step+=1
        if step%12==0 or full and step%3==0 or sim.phase!=Journey.DRIVING:
            mix._process(dt*3.)
            sim.present(dt*3.)
        if "crew" in args and crew.id and stopped_at and crew.station-d.s<stopped_at[0] and step%3==0:
            var gap:=float(stopped_at.pop_front())
            await capture("crew%d"%int(gap))
            if gap==6. and "near" in args:
                var restore:=sim.camera.transform
                var lens:=sim.camera.fov
                var pos:=crew.center+crew.frame.x*10.4-crew.frame.z*crew.side*6.8
                var look:=crew.center+Vector3.UP*1.57
                sim.camera.set_shot(pos+Vector3.UP*3.66,look,41.)
                sim.houses.scenery.focus(sim.camera.position)
                await capture("staff")
                sim.camera.transform=restore
                sim.camera.fov=lens
        if "flight" in args and step%12==0:
            if skyline.lifts:
                if gondola_marks and skyline.station-d.s<gondola_marks[0]:
                    await capture("line"+str(int(gondola_marks.pop_front())))
                for item_on_line in skyline.lifts:
                    var model:Node3D=item_on_line.node
                    var mark:="Mount_Wire" if item_on_line.id==1203 else "Mount_Cable"
                    var pin:=model.find_child(mark,true,false) as Node3D
                    expect(pin!=null,"cable fitting")
                    if pin:
                        var closest:=Geometry3D.get_closest_point_to_segment(pin.global_position,item_on_line.a,item_on_line.b)
                        expect(closest.distance_to(pin.global_position)<.003,"line attachment")
            if skyline.departure>=.0 and flight_marks and sim.day-skyline.departure>=flight_marks[0]:
                await capture("flight"+str(roundi(flight_marks.pop_front()*10.)))
            if skyline.flight_id==1202 and flight_marks and skyline.flight_station-d.s<flight_marks.size()*22.:
                await capture("balloon"+str(roundi(flight_marks.pop_front()*10.)))
        if "cross" in args and step%3==0:
            for a in sim.road.gates:
                var time:=float(a.data.meter)
                if time<.0 or a.data.passed:continue
                var label:=str(a.data.id)+"-"+str(roundi(a.data.s))
                for second in [.63,1.42,2.19,3.09,4.16]:
                    var t:=label+"-"+str(roundi(second*100))
                    if time>=second and not crossings.has(t):
                        crossings[t]=true
                        if a.data.get("streetcar",false):
                            expect(a.cars[0].get_meta("fleet_id")==1204 and sim.rig.height<4.32,"streetcar")
                            var socket:=a.cars[0].find_child("Mount_Wire",true,false) as Node3D
                            var wire:Vector3=a.model.to_local(socket.global_position)
                            expect(absf(wire.x)<.003 and absf(wire.y-5.38)<.003,"collector on wire")
                            if a.data.value>.01:expect(a.train.position.z>8.2,"streetcar clear")
                        await capture(t)
        if crash and not resumed and d.progress()>.55:
            d.fail("Unsecured load")
            resumed=true
            sim.advance(dt,1.)
            for t in 170: # the skid, the fall and the settle
                sim.advance(dt)
                sim.present(dt)
                if t==39:await capture("spill")
            expect(sim.phase==Journey.RECOVER,"Crash settles")
            sim.rescue()
            expect(is_instance_valid(item) and sim.rig.cargo==item and sim.d.state==0,"Rescue restores cargo")
        if marks and d.progress()>marks[0]:
            sim.present(dt)
            var m:float=marks.pop_front()
            await capture("road%02d"%roundi(m*100.))
            if m>.41 and not safe:
                safe=true
                sim.toggle_photo()
                sim.camera.orbit(Vector2(-.52,-.04),-.16)
                sim.advance(dt,1.)
                var time:=d.time
                sim.advance(dt,1.)
                expect(d.time==time,"Frozen view")
                sim.toggle_photo()
        if sim.phase==Journey.RECOVER and tries<8:
            # Anybody can drop it. Anybody can go again.
            tries+=1
            sim.rescue()
        elif sim.phase not in [Journey.DRIVING,Journey.SPILL]:break
    if sim.phase!=Journey.PARK:
        expect(false,"Interrupted %.0f/%.0f %s"%[d.s,d.target,d.load_state.broken])
        sim.free()
        return
    # Parking stages the receiver and measures the way from the truck
    # to the shelf. Earlier, the toss and its duration do not exist yet.
    for tick in ceili(Journey.ROLLOUT/dt)+1:
        sim.advance(dt)
        if tick%4==0:sim.present(dt*4.)
        if sim.phase!=Journey.PARK:break
    expect(sim.phase==Journey.HANDOFF,"Handoff after parking")
    var handoff:=sim.end.length() if sim.end.length()>0. else Journey.DROP_TIME
    expect(is_equal_approx(sim.drop_time,handoff),"Match the staged animation")
    for tick in ceili(handoff/dt)+1:
        sim.advance(dt)
        if tick%4==0:sim.present(dt*4.)
        if full and tick==roundi(handoff*.5/dt):await capture("transfer")
    expect(sim.phase==Journey.PAID,"Payment screen on time")
    for tick in ceili(1.5/dt):
        sim.advance(dt)
        if tick%4==0:sim.present(dt*4.)
    expect(sim.phase==Journey.PAID,"Payday")
    if "crew" in args and crew.id:
        expect(crew.score==(crew.TIP if honked else 0),"horn payout")
        expect(not crew.credit(crew.station,sim.day),"cannot farm tips")
        expect(sim.stats.greeting==crew.score and prefs.coins==before_cash+int(sim.earnings.cash)+int(sim.earnings.goal_bonus)+int(sim.earnings.rank_bonus),"payment includes tip")
    expect(sim.end.item==item and not sim.rig.cargo and sim.end.is_ancestor_of(item),"Delivered original item")
    expect(sim.camera.transform.is_finite(),"Camera transform")
    expect(prefs.scores.has(id) and prefs.scores[id].runs==1,"Payment once")
    if full:await capture("payday")
    print("Job ",id, " ",step," ticks ",load_elapsed,"ms prep. ",d.result().stars," stars. ",Time.get_ticks_msec()-now,"ms")
    sim.free()
