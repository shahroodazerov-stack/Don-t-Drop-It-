## Drop a tier, a whole load and a sleeping passenger in the playable scene.
## A slide, a postcard and an instant retry should each preserve their own poses.
extends SceneTree
const Journey:=preload("res://play/journey.gd")
const Assets:=preload("res://play/assets.gd")
const Board:=preload("res://play/dispatch.gd")
const Depot:=preload("res://play/depot.gd")
const Profile:=preload("res://play/profile.gd")
const STEP:=1./60.
var checks:=0
var issues:=0
var prefix:=""
var id:=0

func _initialize() -> void:
    call_deferred("run")

func expect(ok:bool,message:String) -> void:
    checks+=1
    if not ok:
        if issues<10:push_error("Job %d: "%id+message)
        issues+=1

func capture(tag:String) -> void:
    if prefix.is_empty() or DisplayServer.get_name()=="headless":return
    await RenderingServer.frame_post_draw
    expect(root.get_texture().get_image().save_png("%s-%04d-%s.png"%[prefix,id,tag])==OK,"saved plate")

func run() -> void:
    var args:=OS.get_cmdline_user_args()
    if "photo" in args:prefix=args[args.find("photo")+1]
    var jobs:=[0,3003,3001]
    if "jobs" in args:
        jobs=[]
        for tag in args[args.find("jobs")+1].split(","):jobs.append(int(tag))
    var db:=Assets.new()
    var depot:=Depot.new(db)
    var board:=Board.new(db,depot)
    var profile:=Profile.new(depot,"")
    for key:int in jobs:
        id=key
        var job:Dictionary=board.all[id]
        var j:=Journey.new()
        root.add_child(j)
        j.ticket(profile,job,depot.resolve(job,Depot.Factory,true))
        var ready:=true
        for stage in 5:
            if not j.prepare():
                ready=false
                break
        expect(ready,"prepare route")
        if ready:await spill(j)
        j.free()
        db.trim()
        await process_frame
    print("Spills: ",checks," checks, ",issues," issues.")
    quit(1 if issues else 0)

func spill(j:Journey) -> void:
    j.skip()
    var cargo:=j.rig.cargo
    var home:=cargo.get_parent()
    for frame in 105:
        j.advance(STEP,1.)
        j.present(STEP)
    expect(j.started and j.d.v>0.,"rolling start")
    await capture("before")
    j.d.fail("Spill")
    for frame in 85:
        j.advance(STEP)
        j.present(STEP,.5)
        if frame in [4,17,41,58,77]:
            await capture("spill-%02d"%frame)
            for b in j.twist.loose:
                # While in the air, the flying prop follows the simulated centre,
                # even on frames where the truck is being interpolated.
                if not b.hit:
                    var at:Vector3=b.node.global_transform*b.center
                    expect(at.distance_to(b.p)<.01,"detached %s jumped %.2f m from physics at frame %d"%[b.stuff,at.distance_to(b.p),frame])
    expect(j.phase==Journey.RECOVER,"reached recovery")
    for doll in j.rig.toppers:
        expect(doll.player.current_animation=="worry" and doll.mood=="Gasp","Dropped topper stays in character")
    for tick in 120:
        j.advance(STEP)
        if tick%2==0:j.present(STEP*2.)
    var shadows:=[weakref(j.twist.shadow)]
    for piece in j.twist.loose:shadows.append(weakref(piece.patch))
    await capture("settled")
    var view:=j.camera.transform
    var start:=j.camera_home
    j.toggle_photo()
    expect(j.photo and j.camera.tripod.is_equal_approx(j.twist.focus),"camera pivots around the accident")
    j.camera.orbit(Vector2(.4,.1),.2)
    await capture("orbit")
    j.toggle_photo()
    expect(not j.photo and view.is_equal_approx(j.camera.transform),"restore camera")
    expect(start.is_equal_approx(j.camera_home),"preserve cutscene start")
    if id==0:
        var preference:int=j.profile.prefs.assist
        j.guided_recovery()
        j.options()
        expect(j.training and j.d.steering_assist==j.d.TRAINING,"Guidance works on a cake retry")
        expect(j.profile.prefs.assist==preference,"Guidance leaves the saved control preference alone")
    else:j.again()
    j.present(STEP)
    expect(cargo.get_parent()==home and j.twist.loose.is_empty(),"return to the deck")
    expect(j.d.twist.left==3 and j.d.time==0.,"fresh attempt")
    expect(j.rig._act.is_empty() and j.rig.scared<.01,"driver releases the panic pose")
    expect(j.camera.trauma==0. and j.camera.kick==0.,"camera settles")
    for doll in j.rig.toppers:
        expect(cargo.is_ancestor_of(doll) and doll.player.current_animation=="idle","Topper back in place")
    for patch in shadows:expect(patch.get_ref()==null,"Remove footprints on retry")
    await capture("reset")
