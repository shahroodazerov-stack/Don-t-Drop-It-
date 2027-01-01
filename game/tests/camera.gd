## The same save, landing and boost must read the same at 30, 60 and 120 Hz.
## Test on the first road with the truck stationary to isolate the lens and springs.
extends SceneTree
const Board := preload("res://play/dispatch.gd")
const Library := preload("res://inspection/library.gd")
const Depot := preload("res://play/depot.gd")
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Camera := preload("res://play/camera.gd")
const Rig := preload("res://play/rig.gd")
var errors := 0
var checks := 0

func expect(ok:bool, message:String) -> void:
    checks+=1
    if not ok:
        push_error(message)
        errors+=1

func sample(d:Drive, rig:Rig, fps:int, amount:float, comfort:float) -> Vector3:
    var camera:=Camera.new()
    camera.comfort=comfort
    camera.chase(d,rig,0.)
    var steady:=camera.fov
    var label:="%d Hz, %.1f degree impulse, %.1f shake" % [fps,amount,comfort]
    camera.punch=amount
    camera.jolt(2.4)
    camera.shake(.6)
    var peak:=0.
    var at_tenth:=Vector3.ZERO
    for frame in fps:
        camera.chase(d,rig,1./fps)
        var change:=steady-camera.fov
        peak=maxf(absf(change),peak)
        if frame+1==fps/10:
            at_tenth=Vector3(change,camera.kick,camera.kick_rate)
    expect(peak<=absf(amount)*comfort+.001,"Compounding zoom at "+label)
    if comfort>0.:
        expect(at_tenth.x*signf(amount)>.2,"Lost impulse or wrong direction at "+label)
        expect(at_tenth.y<-.04,"Landing did not lower the camera at "+label)
    expect(absf(camera.fov-steady)<.04,"Lens failed to settle at "+label)
    expect(absf(camera.kick)<.003 and absf(camera.kick_rate)<.02,"Unstable landing at "+label)
    camera.free()
    return at_tenth

## Even on a perfectly centred approach the driver needs to see a
## cooling pool over the launch rig. Cargo view can use the rising jet.
func clearance(db:Library,depot:Depot,job:Dictionary) -> void:
    var spec:=depot.resolve(job,Depot.Factory,true)
    var road:=Course.new(db,job,spec)
    var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC)
    d.v=16.
    var rig:=Rig.new()
    # Outer bounds of the standard rocket and trailer in metres.
    rig.front=4.4
    rig.rear=-14.6
    rig.height=4.
    rig.width=7.1
    rig.handmade=true
    var camera:=Camera.new()
    expect(d.twist.wide_fuse and not d.twist.hay.is_empty(),"No launch pools to aim for in job %d"%job.key)
    for mode in 3:
        camera.mode=mode
        var clear:=INF
        var bottom:=-INF
        for pool in d.twist.hay:
            d.x=pool.x
            d.s=pool.s-d.axles.x-1.3*d.v
            d._pose(1./60.,true)
            camera.chase(d,rig,0.,false,true)
            var local:=d.frame.affine_inverse()
            var eye:=local*camera.position
            var target:=road.at(pool.s,pool.x)+Vector3.UP*(2. if mode==2 else .1)
            var aim:=local*target
            var ray:=eye.lerp(aim,inverse_lerp(eye.z,aim.z,rig.front))
            clear=minf(clear,ray.y-rig.height)
            var rear:=camera.transform.affine_inverse()*d.frame*Vector3(0.,.8,rig.rear)
            bottom=maxf(bottom,rear.y/rear.z/tan(deg_to_rad(camera.fov*.5)))
        expect(clear>.1,"View %d masks a pool with 1.3 seconds left to steer in job %d"%[mode,job.key])
        expect(bottom<.95,"View %d cuts off the rear bumper in job %d"%[mode,job.key])
    camera.free()
    rig.free()

## The lower beam of the fan is at 5.41 m, sixteen metres onto
## the deck. Check the moving eye, including its lag behind the truck.
func cable_fan(db:Library,depot:Depot,job:Dictionary)->void:
    var spec:=depot.resolve(job,Depot.Factory,true)
    var road:=Course.new(db,job,spec)
    var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC)
    var rig:=Rig.new()
    rig.rear=-4.725
    rig.front=4.52
    rig.height=4.26
    rig.width=2.63
    rig.handmade=true
    var camera:=Camera.new()
    var seen:=0
    for bridge in road.bridge_sites:
        if bridge.id!=659:continue
        var beam:=road.frame(bridge.a+16.,.0).affine_inverse()
        for mode in 3:
            camera.mode=mode
            d.v=19.
            var crossings:=0
            for k in 180:
                d.s=float(bridge.a)-24.+d.v*k/30.
                d._pose(1./30.,true)
                camera.chase(d,rig,1./30.,false,k==0)
                var eye:=beam*camera.position
                if absf(eye.z)>1.8:continue
                crossings+=1
                expect(eye.y<4.6,"Lens hits cable bridge beam in view %d"%mode)
            expect(crossings>3,"View crosses the tower")
        seen+=1
    expect(seen>0,"Sample a working cable bridge")
    rig.free()
    camera.free()

func _init() -> void:
    var db:=Library.new()
    var depot:=Depot.new(db)
    var board:=Board.new(db,depot)
    cable_fan(db,depot,board.orders[53])
    clearance(db,depot,board.orders[55])
    clearance(db,depot,board.all[1386])
    var job:Dictionary=board.orders[0]
    var spec:=depot.resolve(job,Depot.Factory,true)
    var road:=Course.new(db,job,spec)
    var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC)
    var rig:=Rig.new()
    rig.rear=-2.21
    rig.front=2.19
    rig.width=2.1
    rig.height=3.04
    rig.handmade=true
    var lens:=Camera.new()
    lens.chase(d,rig,0.,false,true)
    var eye:=lens.position.y
    rig.width=4.57
    lens.chase(d,rig,0.,false,true)
    expect(lens.position.y>eye+1.8,"Look over the quarry bed")
    var trailer:=Rig.new()
    trailer.front=4.384
    trailer.rear=-14.556
    trailer.width=7.113
    trailer.handmade=true
    for h in [3.637,3.794]:
        trailer.height=h
        lens.chase(d,trailer,.0,false,true)
        var bumper:=lens.transform.affine_inverse()*d.frame*Vector3(.0,.2,trailer.rear)
        expect(.5+.5*bumper.y/bumper.z/tan(deg_to_rad(.5*lens.fov))<.95,"Lowboy under home indicator")
    trailer.free()
    lens.free()
    rig.width=2.1
    for amount:float in [5.,-9.]:
        var reference:=sample(d,rig,60,amount,1.)
        for fps:int in [10,20,30,40,90,120,240]:
            var probe:=sample(d,rig,fps,amount,1.)
            expect(reference.distance_to(probe)<.005,"Different response after 100 ms at %d Hz"%fps)
        sample(d,rig,60,amount,0.)
    rig.free()
    print("Chase camera: ",checks," checks, ",errors," issues.")
    quit(1 if errors else 0)
