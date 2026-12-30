## Handmade jobs must be won by driving. Holding full gas always loses the load,
## a sloppy but attentive driver usually arrives, and a careful one earns 3 stars.
## godot --headless --path game -s res://tests/handmade.gd
extends SceneTree
const Board:=preload("res://play/dispatch.gd")
const Library:=preload("res://inspection/library.gd")
const Depot:=preload("res://play/depot.gd")
const Course:=preload("res://play/course.gd")
const Drive:=preload("res://play/drive.gd")
const Pilot:=preload("res://tests/pilot.gd")
const DT:=1./60.
var db:=Library.new()
var depot:=Depot.new(db)
var board:=Board.new(db,depot)

func trip(job:Dictionary,mode:int,bot:String,seed0:=0) -> Drive:
    var spec:=depot.resolve(job,Depot.Factory,true)
    var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),mode,null)
    var pilot:=Pilot.new()
    pilot.precise=true
    var rng:=RandomNumberGenerator.new()
    rng.seed=seed0+7
    var stick:=0.
    var react:=0.
    while d.state==Drive.RUNNING and d.time<120.:
        match bot:
            "gas":d.tick(DT,1.,0.,0.)
            "careful":pilot.step(d,DT)
            "casual":
                # Looks up every fifth of a second and steers roughly at the road ahead.
                react-=DT
                if react<=0.:
                    react=rng.randf_range(.12,.24)
                    var look:=d.route.at(d.s+maxf(5.,d.v*.75))-d.frame.origin
                    var nose:=d.frame.basis.z
                    var angle:=Vector2(nose.x,nose.z).angle_to(Vector2(look.x,look.z))
                    stick=clampf(angle*5.+rng.randf_range(-.2,.2),-1.,1.)
                    if absf(d.load_state.sway.x)>.55:stick=-signf(d.load_state.sway.x)
                var top:=minf(11.5,d.hint_limit+.8)
                var scared:=d.load_state.risk>.7
                d.tick(DT,.85 if d.v<top and not scared else 0.,.6 if d.v>top+1.2 else 0.,stick,scared)
        d.requests.clear()
    return d

func _init() -> void:
    var bad:=0
    for job:Dictionary in board.orders:
        if not job.handmade:continue
        for mode in [Drive.TRAINING,Drive.CLASSIC,Drive.MANUAL]:
            var lost:=trip(job,mode,"gas").state==Drive.FAILED
            var best:=trip(job,mode,"careful").result()
            var finished:=0
            for k in 5:finished+=int(trip(job,mode,"casual",k).state==Drive.ARRIVED)
            var ok:bool=lost and best.stars==3 and finished>=[5,3,0][mode]
            bad+=int(not ok)
            print("%s job %d mode %d | full gas %s | careful %d stars | casual %d/5" % [
                "OK" if ok else "BAD",job.key,mode,"loses" if lost else "WINS",best.stars,finished])
    quit(bad)
