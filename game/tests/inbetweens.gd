## Draw between two simulation ticks, including repeated and reversed samples.
## The wheels and load should move with the cab without changing the next tick.
extends SceneTree
const Journey:=preload("res://play/journey.gd")
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
const Profile:=preload("res://play/profile.gd")
var checks:=0
var errors:=0

func _init() -> void:call_deferred("run")

func check(ok:bool,label:String) -> void:
    checks+=1
    if not ok:
        errors+=1
        if errors<25:push_error(label)

func run() -> void:
    var j:=Journey.new()
    var db:=Assets.new()
    var depot:=Depot.new(db)
    var job:Dictionary=Board.new(db,depot).all[0]
    root.add_child(j)
    j.ticket(Profile.new(depot,""),job,depot.resolve(job,Depot.Factory,true))
    for i in 5:check(j.prepare(),"Build scene")
    j.skip()
    var d:=j.d
    var rig:=j.rig
    var load:=d.load_state
    var start:=d.frame
    j.advance(1./60.,1.)
    # Exaggerate a pitch, steering correction and load shift in one tick.
    d.frame.origin=start.origin+Vector3(.22,.18,.35)
    d.trip=.39
    d.bounce=.09
    d.steering=.24
    d.lean=-.064
    d.pitch=.046
    d.tractor_angle=-.13
    d.trailer_pitch=.02
    load.whip=Vector2(.22,-.29)
    load.sway=Vector2(-.17,.23)
    load.hop=.13
    load.squash=.08
    var end:=d.frame
    var squash:=load.squash*load.give()
    for t:float in [0.,.25,.5,.75,1.,.25,1.,.0]:
        var msg:=" at %.2f"%t
        var idle:=rig.chug
        j.present(1./240.,t)
        check(rig.position.distance_to(start.origin.lerp(end.origin,t))<.0001,"Cab"+msg)
        check(absf(rig.elapsed-d.time*t)<.00001,"Animation clock"+msg)
        var height:=rig.vehicle.position.y-rig.vehicle_home.y-idle*sin(rig.elapsed*46.)
        check(absf(height-.09*t)<.0001,"Suspension"+msg)
        check(absf(rig.hop-.13*t)<.0001,"Load hop"+msg)
        check(rig.whip.distance_to(Vector2(.22,-.29)*t)<.0001,"Top tier"+msg)
        check(absf(rig.squash-squash*t)<.0001,"Load squash"+msg)
        check(d.frame==end and d.trip==.39 and d.bounce==.09 and d.lean==-.064 and d.time==1./60.,"Drive tick changed"+msg)
        check(load.whip==Vector2(.22,-.29) and load.hop==.13 and load.squash==.08,"Cargo tick changed"+msg)
    d.s+=8.
    j.present(1./120.,.2)
    check(rig.position.distance_to(end.origin)<.0001 and absf(rig.hop-.13)<.0001,"Snap after a discontinuity")
    j.again()
    j.present(1./120.,.75)
    check(absf(rig.hop)<.0001 and rig.whip.is_zero_approx(),"Do not blend through restart")
    j.free()
    print("In-betweens ",checks-errors,"/",checks)
    quit(1 if errors else 0)
