## Align each brake position to the actual crane. Try parking on a
## receiver, reversing and repeating a charge, then drive at four tick rates.
## godot --headless --path game -s res://tests/crane.gd
extends "res://tests/handmade.gd"
const Rig:=preload("res://play/rig.gd")
const Night:=preload("res://play/night_shift.gd")
const Slew:=preload("res://play/slew.gd")
var checked:=0
var errors:=0
var runs:=0
var clearance:=INF

func _init()->void:
    call_deferred("run")

func check(ok:bool,what:String)->void:
    checked+=1
    if ok:return
    if errors<8:push_error(what)
    errors+=1

func _plant(d:Drive,rig:Rig)->void:
    var crew:=Night.new()
    root.add_child(crew)
    var q:=d.twist.errand
    var spot:=q.next()
    var motor:=q.motor
    crew.install(d,spot)
    # Start at the first centimetre of the working strip.
    d.s=spot.s+Slew.REAR-Slew.THROUGH*.5
    motor.arm=spot.side
    q.furthest=d.s
    q.input(true)
    for n in 76:q.step(d.twist,DT)
    check(motor.locked and q.cue() and q.progress==.0,"Waiting earns no charge")
    d.s+=1.
    q.step(d.twist,DT)
    check(q.progress>.0 and is_equal_approx(motor.contact,1.),"A metre of current")
    var charged:=q.progress
    d.s-=2.5
    q.step(d.twist,DT)
    d.s+=2.5
    q.step(d.twist,DT)
    check(q.progress==charged,"No second pass")
    d.s+=3.1
    q.step(d.twist,DT)
    check(spot.success and q.good==1 and q.index==1 and motor.contact==.0,"One crew, one cell")
    d.time+=.285
    crew.tick(d,d.time)
    check(crew.pupils.visible and crew.lamps.visible and crew.belly.position.y>crew.ground,"Boot sequence")
    d.again()
    crew.tick(d,d.time)
    check(motor.arm==.0 and not motor.locked and not crew.pupils.visible and not spot.success,"Instant retry")
    crew.free()
    for i in range(-90,91):
        var aim:=i/90.
        rig.swing_crane(Slew.SWEEP*aim)
        rig.pose(Vector2.ZERO,Vector2.ZERO,.0,.0)
        var point:=rig.to_local(rig.cargo.global_position)
        if absf(aim)>.23:check(point.x*aim<.0,"Aerial and brake side")
        check(absf(Slew.REAR+point.z)<.214,"Charger directly opposite boom")
        # The chassis ends 3.39 metres behind the datum, the sling
        # carries a 1.014 m deep battery, square to the truck.
        clearance=minf(clearance,-point.z-.507-3.39)
    check(clearance>.227,"Clear of the counterweight")

func run()->void:
    var job:Dictionary=board.all[48]
    var d:=make(job)
    var rig:=Rig.new()
    root.add_child(rig)
    check(rig.build(depot,depot.resolve(job,Depot.Factory),job.cargo,true),"Crane fits delivered generator")
    _plant(d,rig)
    rig.free()
    for hz in [30.,50.,60.,90.]:
        var medals:=0
        for k in 18:
            var dt:float=1./hz
            var hand:=Player.new("sharp",k+6)
            runs+=1
            d.again()
            var q:=d.twist.errand
            var count:=0
            while d.state==Drive.RUNNING and d.time<120.:
                hand.read(d,dt)
                var hold:=hand.horn
                if k==0:hold=false
                if k==1:hold=true
                var before:=q.motor.arm
                d.tick(dt,hand.gas,hand.brake,hand.steer,hand.fire,hold)
                if q.motor.locked:check(hold and is_equal_approx(before,q.motor.arm),"Lock halts motor")
                for event in d.requests:
                    if event[0]=="served":
                        var spot:Dictionary=event[1]
                        check(hold and spot.side*q.motor.arm>=q.motor.needed,"Power reaches correct side")
                        check(absf(spot.s+Slew.REAR-d.s)<=Slew.THROUGH*.5+1.2,"Generator in reach")
                        count+=1
                d.requests.clear()
            check(count==q.good and q.good<=6,"One pulse per worker")
            if k<2:check(d.state!=Drive.ARRIVED,"Automatic completion")
            if d.state==Drive.ARRIVED and d.twist.left==3:
                check(count==6,"All six for a full shift")
                medals+=1
        print(hz," Hz | ",medals," full shifts / 16")
        check(medals>=4,"Reasonable chance at "+str(hz))
    print("Night shift ",runs," drives, ",checked," checks, ",clearance," m aft, ",errors," issues")
    quit(int(errors>0))
