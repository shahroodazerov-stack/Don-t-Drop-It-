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

func _init() -> void:
    var db:=Library.new()
    var depot:=Depot.new(db)
    var job:Dictionary=Board.new(db,depot).orders[0]
    var spec:=depot.resolve(job,Depot.Factory,true)
    var road:=Course.new(db,job,spec)
    var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC)
    var rig:=Rig.new()
    rig.rear=-2.21
    rig.front=2.19
    rig.width=2.1
    rig.height=3.04
    rig.handmade=true
    for amount:float in [5.,-9.]:
        var reference:=sample(d,rig,60,amount,1.)
        for fps:int in [10,20,30,40,90,120,240]:
            var probe:=sample(d,rig,fps,amount,1.)
            expect(reference.distance_to(probe)<.005,"Different response after 100 ms at %d Hz"%fps)
        sample(d,rig,60,amount,0.)
    rig.free()
    print("Chase camera: ",checks," checks, ",errors," issues.")
    quit(1 if errors else 0)
