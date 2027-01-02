## Ride under each chair with the available trucks. A held switch never
## fires, a release only counts on contact and a new run starts empty.
## godot --headless --path game -s res://tests/lunch.gd
extends "res://tests/handmade.gd"
const Rig:=preload("res://play/rig.gd")
const Press:=preload("res://play/sandwich.gd")
const Lift:=preload("res://play/chairlift.gd")
var loads:=0
var checks:=0
var trips:=0
var faults:=0
var height:=INF

func _verify(ok:bool,label:String)->void:
    checks+=1
    if ok:return
    if faults<14:push_error(label)
    faults+=1

func _init()->void:
    call_deferred("run")

func _test(d:Drive,style:String,seed0:int,hz:float)->int:
    var q:=d.twist.errand
    var cat:=q.lunch
    var dt:=1./hz
    var hand:=Player.new(style if style!="hold" else "gas",seed0)
    var shots:=0
    var received:=0
    var held:=false
    trips+=1
    d.again()
    _verify(not cat.flying and not cat.armed and cat.elapsed==.0 and not q.good and q.index==0,"Reset")
    for seat in q.stops:_verify(not is_finite(seat.throw_at) and seat.flight==.0,"Clear the lift")
    while d.state==Drive.RUNNING and d.time<111.:
        hand.read(d,dt)
        var hold:=style=="hold" or hand.horn
        d.tick(dt,hand.gas,hand.brake,hand.steer,hand.fire,hold)
        for e in d.requests:
            if e[0]=="catapult":
                _verify(not hold and held and e[1][0]==q.index and cat.flying,"Fire on release")
                var stop:=q.next()
                _verify(stop.flight>.267 and stop.flight<.91 and not stop.hit,"Unscored in flight")
                shots+=1
            if e[0]=="served":
                var chair:Dictionary=e[1]
                received+=1
                _verify(not cat.flying and d.time-chair.throw_at>=chair.flight and chair.hit and chair.success,"Wait for a catch")
        held=hold
        d.requests.clear()
    _verify(shots<=4 and received<=shots and received==q.good,"One per chair")
    if style=="hold":_verify(not shots and d.state!=Drive.ARRIVED,"Held horn")
    return d.twist.left if d.state==Drive.ARRIVED else 0

func cancel()->void:
    var d:=make(board.all[28])
    var q:=d.twist.errand
    var cat:=q.lunch
    var stop:=q.next()
    d.s=stop.s-24.
    for i in 45:
        q.input(true)
        q.step(d.twist,DT)
    _verify(cat.armed and cat.ready(),"Pulled near target")
    cat.relax(q)
    q.input(false)
    q.step(d.twist,DT)
    _verify(not cat.armed and not cat.flying and not q.index and not q.progress,"Pause cancels")
    for i in 45:
        q.input(true)
        q.step(d.twist,DT)
    q.input(false)
    q.step(d.twist,DT)
    _verify(cat.flying and not stop.hit,"Sandwich aloft")
    d.again()
    _verify(not cat.flying and not is_finite(stop.throw_at),"Clear an interrupted throw")

func run()->void:
    cancel()
    var job:Dictionary=board.all[28]
    for truck in Board.STOCK:
        var parts:=Depot.Factory.duplicate()
        parts.truck=truck
        var spec:=depot.resolve(job,parts)
        if spec.truck!=truck:continue
        loads+=1
        var rig:=Rig.new()
        root.add_child(rig)
        _verify(rig.build(depot,spec,job.cargo,true),"Vehicle")
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC)
        var press:=Press.new()
        root.add_child(press)
        press.install(rig)
        press.fit(rig,.0,3.)
        rig.handmade=true
        var lens:=preload("res://play/camera.gd").new()
        lens.chase(d,rig,.0,false,true)
        var hitch:=lens.transform.affine_inverse()*d.frame*Vector3(.0,.2,rig.rear)
        var bottom:=.5+.5*hitch.y/hitch.z/tan(deg_to_rad(.5*lens.fov))
        _verify(hitch.z<.0 and bottom<.95,"Home indicator clear on "+str(truck))
        lens.free()
        var deck:=maxf(rig.height,rig.to_local(press.roll.global_position).y+.725)
        for stop in d.twist.errand.stops:
            var chair:=Lift.new()
            root.add_child(chair)
            chair.install(d,rig,stop,press)
            for i in 18:
                d.s=stop.s-2.
                chair.tick(d,null,null,i*.39,DT)
                for x in [-1.,1.]:
                    var toe:=chair.swing.transform*chair.tray.transform*Vector3(x*.431,-.687,-1.302)
                    height=minf(height,toe.y-deck)
            chair.free()
        press.free()
        rig.free()
        _test(d,"hold",7,60.)
        var medals:=0
        for hz in [30.,60.,90.]:
            for i in 3:medals+=int(_test(d,"sharp",12+i,hz)==3)
        _verify(medals>0,"Reach all lift chairs with "+str(truck))
        print("Truck ",truck," full medal ",medals,"/9 bottom gap ",height)
    _verify(height>.088,"Chair clears the press")
    _verify(loads>=17,"Every available vehicle")
    print("Cable lunch ",loads," trucks, ",trips," drives, ",checks," checks, ",faults," issues")
    quit(int(faults>0))
