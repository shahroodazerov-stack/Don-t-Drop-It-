## Rock the clockwork across the centre line, try to wind it without
## moving, then take the globe to Frostcap in each permitted truck.
## godot --headless --path game -s res://tests/flurry.gd
extends "res://tests/handmade.gd"
const Rig:=preload("res://play/rig.gd")
const Snowmaker:=preload("res://play/snowmaker.gd")
const Lens:=preload("res://play/camera.gd")
var trucks:=0
var trips:=0
var faults:=0
var checks:=0
var full:=0
var worst:=.0

func verify(ok:bool,note:String)->void:
    checks+=1
    if ok:return
    if faults<12:push_error(note)
    faults+=1

func _init()->void:
    call_deferred("run")

func wind()->void:
    var d:=make(board.all[24])
    var q:=d.twist.errand
    var f:=q.globe
    var t:=d.twist
    for k in 2:
        d.again()
        var start:=1. if k else -1.
        for i in 32:
            d.input_axis=start
            d.x=0.
            f.step(d,t,q,DT)
            d.x=1.8*start
            f.step(d,t,q,DT)
        verify(not q.good,"Can't wind it on the spot")
        d.s+=20.
        d.v=4.
        d.x=.0
        f.step(d,t,q,DT)
        d.x=start*1.81
        f.step(d,t,q,DT)
        verify(q.good==1 and f.side==-start,"Either direction starts the clock")
        var mark:=d.s
        d.input_axis=-start
        d.x=-start*1.62
        for delta:float in [-6.,.0,1.,f.travel*.91,f.travel-.001]:
            d.s=mark+delta
            f.step(d,t,q,DT)
            verify(q.good==1,"No point for backing up or twitching")
        verify(f.latched,"Early turn acknowledged")
        d.x=.0
        d.s=mark+f.travel+.005
        f.step(d,t,q,DT)
        verify(q.good==2,"Second side clicks")
        d.s=mark+f.travel*2.+.01
        f.step(d,t,q,DT)
        verify(q.good==2,"Can't wind two on one side")
        d.requests.clear()
        d.emit("edge",.81)
        f.step(d,t,q,DT)
        verify(q.good==1 and q.bad==1,"Hard knock loses one")
        d.time+=2.
        f.step(d,t,q,DT)
        verify(q.good==1 and q.bad==1,"The first one stays safe")
        d.requests.clear()
        var tip:=t.pile
        d.s=mark+f.travel*3.
        d.input_axis=start
        d.x=start*1.44
        f.step(d,t,q,DT)
        verify(q.good==2 and t.pile==tip and f.best==2,"Replace a flake without farming tips")
        d.requests.clear()

func drive(d:Drive,seed0:int,dt:float,flat:bool)->int:
    var q:=d.twist.errand
    var f:=q.globe
    d.again()
    trips+=1
    verify(q.good==0 and not f.touch and f.side==1. and f.power==0.,"Spring resets")
    var driver:=Player.new("gas" if flat else "sharp",seed0)
    var total:=0
    var prev:=.0
    var station:=f.last
    while d.state==Drive.RUNNING and d.time<90.:
        driver.read(d,dt)
        d.tick(dt,driver.gas,driver.brake,driver.steer,driver.fire,false)
        for ev in d.requests:
            if ev[0]!="flurry":continue
            total+=1
            var side:float=ev[1]
            verify(side==signf(f.caught_at) and (not prev or side==-prev),"Alternating clicks")
            verify(d.v>0. and d.s-station>=f.travel-.0001,"No repeat mileage")
            station=d.s
            prev=side
        d.requests.clear()
    verify(q.good+q.bad==total and q.good<=q.due,"One click per flake")
    var stars:=d.twist.left if d.state==Drive.ARRIVED else 0
    if flat:verify(total==0 and stars==0,"No steering")
    if stars==3:
        full+=1
        verify(q.good==q.due,"Made all twelve")
    return stars

func run()->void:
    wind()
    var job:Dictionary=board.all[24]
    for truck in Board.STOCK:
        var choice:=Depot.Factory.duplicate()
        choice.truck=truck
        var spec:=depot.resolve(job,choice)
        if spec.truck!=truck:continue
        trucks+=1
        var rig:=Rig.new()
        root.add_child(rig)
        verify(rig.build(depot,spec,job.cargo,true),"Carrier")
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC)
        rig.handmade=true
        rig.transform=d.frame
        var dial:=Snowmaker.new()
        root.add_child(dial)
        dial.draw(d,rig,true)
        verify(dial.visible and dial.rack.global_transform.is_finite(),"Mounted")
        var lens:=Lens.new()
        lens.chase(d,rig,.0,false,true)
        var foot:=lens.transform.affine_inverse()*dial.rack.to_global(Vector3.DOWN*.592)
        var bottom:=.5+.5*foot.y/foot.z/tan(deg_to_rad(.5*lens.fov))
        worst=maxf(worst,bottom)
        verify(foot.z<.0 and bottom<.951,"Rear dial at "+str(bottom)+" in truck "+str(truck))
        lens.free()
        dial.draw(d,rig,false)
        verify(not dial.visible,"Handoff")
        rig.free()
        dial.free()
        drive(d,3,DT,true)
        for mode:int in [Drive.CLASSIC,Drive.TRAINING]:
            d.steering_assist=mode
            var best:=0
            for step:int in [30,60,90,120]:
                best=maxi(best,drive(d,step+truck,1./step,false))
            verify(best==3,"Never finished a full set on "+str(truck)+" in mode "+str(mode))
        print("Globes ",truck," ",full," full, ",trips," trips. Dial bottom ",bottom)
    print("Snow inside ",trucks," trucks, ",trips," drives, ",full," perfect, ",checks," checks, ",worst," low, ",faults," issues.")
    quit(int(faults>0))
