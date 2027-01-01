## Measure the fish against its swimming position on the actual moving rig.
extends SceneTree
const Rig := preload("res://play/rig.gd")
const Board := preload("res://play/dispatch.gd")
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Depot := preload("res://play/depot.gd")
const Library := preload("res://inspection/library.gd")
const View := preload("res://play/twist_view.gd")
const Twist := preload("res://play/twist.gd")

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var db := Library.new()
    var depot := Depot.new(db)
    var board := Board.new(db,depot)
    var job:Dictionary = board.all[3000]
    var failed := false
    for pair in [[1,0],[22,0],[1,84],[1,91]]:
        var proposal := Depot.Factory.duplicate()
        proposal.truck = pair[0]
        proposal.trailer = pair[1]
        var spec := depot.resolve(job,proposal)
        if spec.truck!=pair[0] or spec.trailer!=pair[1]:
            push_error("Requested outfit was substituted")
            failed = true
        var rig := Rig.new()
        root.add_child(rig)
        if not rig.build(depot,spec,303,true):
            push_error("Tank missing")
            quit(1)
            return
        var road := Course.new(db,job,spec)
        var d := Drive.new(road,depot.tune(job,spec),Drive.CLASSIC,rig)
        var view := View.new()
        root.add_child(view)
        var fx := preload("res://play/effects.gd").new()
        view.add_child(fx)
        fx.camera = preload("res://play/camera.gd").new()
        view.add_child(fx.camera)
        view.install(d,rig,null,fx,null)
        var worst := 0.
        for s in d.twist.leaps:
            for slot in 3:
                d.twist.leap = {"who":slot,"s0":s,"x0":-.8,"s":s+18.,"x":.8,"t":0.}
                for u in [0.,.5,1.]:
                    d.s = s+18.*u
                    d.x = lerpf(-.8,.8,u)
                    d.frame = road.frame(d.s,d.x)
                    rig.transform = d.frame
                    rig.roll(d.s,0.,u)
                    rig.pose(Vector2(.07,.02),Vector2.ZERO,u,0.)
                    var fish := rig.fish[slot]
                    var home := fish.global_transform
                    d.twist.leap.t = u*Twist.FLIGHT
                    view._fish()
                    if u==.5:
                        if fish.global_position.y-home.origin.y<1.8:
                            push_error("Jump stays inside tank")
                            failed = true
                        continue
                    worst = maxf(worst,home.origin.distance_to(fish.global_position))
                    if not home.basis.is_equal_approx(fish.global_basis):
                        push_error("Fish changes size or direction at the rim")
                        failed = true
                # A car in the wrong lane must see the fish land outside.
                d.x += 3.
                rig.transform = road.frame(d.s,d.x)
                rig.pose(Vector2.ZERO,Vector2.ZERO,1.,0.)
                var missed := rig.fish[slot]
                var seat := missed.global_position
                view._fish()
                if missed.global_position.distance_to(seat)<1.5:
                    push_error("Fish drawn in the tank on a miss")
                    failed = true
        print("Truck ",spec.truck," trailer ",spec.trailer," leaps ",d.twist.leaps.size()," worst discontinuity ",worst)
        if worst>.01 or d.twist.leaps.is_empty(): failed = true
        view.free()
        rig.free()
    quit(1 if failed else 0)
