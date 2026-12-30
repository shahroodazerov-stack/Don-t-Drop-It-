extends SceneTree
const Library := preload("res://play/assets.gd")
const Depot := preload("res://play/depot.gd")
const Orders := preload("res://play/dispatch.gd")
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Pilot := preload("res://tests/pilot.gd")

var checks := 0
var errors := 0
var depot:Depot
var db:Library
var board:Orders
var crossed := 0
var pace := 1.

func _init() -> void:
    db=Library.new()
    depot=Depot.new(db)
    board=Orders.new(db,depot)
    var args := OS.get_cmdline_user_args()
    if args.has("feel"):
        pace=1.
        for assist in range(3):
            for job in [0,1,5,8,16,24,32,44,55]:
                _coast(job,assist)
        quit()
        return
    for n in [0,1,4,7,8,10,16,19,21,24,32,35,44,55]:
        _rescue(n)
    var alarm := begin(8,1)
    for i in 220:
        alarm.tick(1./60.,0.,0.,0.,false,true)
    expect(alarm.state==Drive.FAILED and alarm.load_state.broken=="Maple woke up","Too many honks must wake up Maple")
    var back := begin(0,1)
    for i in 233: back.tick(1./60.,0.,1.,0.)
    expect(back.s<=back.route.start-8.97 and back.v==0.,"Limit in reverse")
    for i in 150: back.tick(1./60.,1.,0.,0.)
    expect(back.s>back.route.start and back.v>3.,"Forward after reversing")
    for mode in [0,1,2]:
        _jerk(mode)
    print(checks," scenario checks, ",crossed," successful recoveries, ",errors," errors")
    quit(1 if errors else 0)

func begin(n:int,mode:int) -> Drive:
    # The checkpoint and the alarm belong to a job without a rule of its own.
    var job := board.orders[n].duplicate()
    job.twist = ""
    var truck := depot.resolve(job,Depot.Factory,true)
    return Drive.new(Course.new(db,job,truck),depot.tune(job,truck),mode)

func expect(test:bool,msg:String) -> void:
    checks+=1
    if not test:
        errors+=1
        push_error(msg)

func _coast(key:int,mode:int) -> void:
    var d := begin(key,mode)
    d.induction=true
    var events := {}
    var max_side := 0.
    var v := .0
    while d.state==Drive.RUNNING and d.time<d.route.par*1.65:
        d.tick(1./60.,pace,.0,.0)
        for req in d.requests:
            if req[0] in ["edge","gate","near","collision","sway","spill","hurt"]:
                events[req[0]]=int(events.get(req[0],0))+1
        v=maxf(d.v,v)
        max_side=maxf(max_side,absf(d.x))
        d.requests.clear()
    print("%d %02d  %s  %.1f km/h  %.1f/%.0fs  s%d/%d  %.2f hp %.2f sw %.1f lane %d stamps | %s"%[
        mode,key,["STUCK","FAILED","DONE"][d.state],v*3.6,d.time,d.route.par,d.s,d.route.finish,d.load_state.health,d.load_state.tilt_peak,max_side,d.picked,events])

func _rescue(key:int) -> void:
    var d := begin(key,1)
    var pilot := Pilot.new()
    while d.state==Drive.RUNNING and d.progress()<.79 and d.time<d.route.par*2.:
        pilot.step(d,1./60.)
        d.requests.clear()
    var mark := d.s
    expect(d.first_checkpoint,"Checkpoint unavailable "+str(key))
    var before := d.picked
    var index := d.world.fresh
    var was := d.time
    d.fail("test drop")
    expect(d.state==Drive.FAILED and d.clean==false,"No failure")
    d.rescue()
    expect(d.picked==before and index==d.world.fresh,"Lost rewards on recovery")
    expect(d.time==was+6. and d.s<mark and d.progress()>=.46,"Cost or location of rescue "+str(key))
    var observer := Pilot.new()
    while d.state==Drive.RUNNING and d.time<d.route.par*2.6:
        observer.step(d,1./60.)
        d.requests.clear()
    expect(d.state==Drive.ARRIVED, "Recovery could not finish "+str(key))
    crossed+=int(d.state==Drive.ARRIVED)
    expect(d.picked<=d.route.stamps.size() and d.world.fresh<=d.world.tools, "Duplicate earnings")
    expect(d.result().rescues==1 and not d.result().safe,"Scoring with a rescue")

func _jerk(mode:int) -> void:
    var d := begin(0,mode)
    for n in 720:
        var angular := 1. if floori(n/42.)%2==0 else -1.
        d.tick(1./60.,1.,0.,angular,n<288)
        expect(d.frame.is_finite(),"Lost steering control")
        expect(d.load_state.health>=0. and d.load_state.brace<=1.,"Meter exceeds bounds")
        if d.state==Drive.FAILED: break
    expect(d.load_state.tilt_peak>.37,"Swerve not detected")
    # Training's wheel recentres before a quick flick reaches the edge, so lean on it.
    for n in 240:
        if not d.clean or d.state==Drive.FAILED: break
        d.tick(1./60.,1.,0.,1.,false)
    expect(not d.clean,"Scrape not detected")
    d.rescue()
    expect(d.state==Drive.RUNNING and not d.load_state.lost and d.load_state.sway.length()<.001, "Bad reset")
