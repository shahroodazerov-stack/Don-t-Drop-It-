## Check the clearance under the rear bumper with the actual cargo aboard.
## Include "fleet" to check every eligible truck in the garage, too.
## godot --headless --path game -s res://tests/bumpers.gd -- fleet
extends "res://tests/handmade.gd"
const Rig:=preload("res://play/rig.gd")
const Chase:=preload("res://play/camera.gd")
var seen:=0
var failures:=0
var worst:=.0
var widest:=.0

func _init()->void:call_deferred("run")

func run()->void:
    var family:=[0]
    if "fleet" in OS.get_cmdline_user_args():family.append_array(Board.STOCK)
    var lens:=Chase.new()
    root.add_child(lens)
    for id:int in family:
        var selection:=Depot.Factory.duplicate()
        if id:selection.truck=id
        for job:Dictionary in board.all.values():
            var spec:=depot.resolve(job,selection,id==0)
            if id and spec.truck!=id:continue
            var rig:=Rig.new()
            root.add_child(rig)
            if not rig.build(depot,spec,job.cargo,true):
                push_error("Could not fit "+str([job.key,spec.truck]))
                failures+=1
                rig.free()
                continue
            var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC,rig)
            rig.transform=d.frame
            rig.handmade=job.handmade
            # The start of Sewer Pipe puts the ski lift in full view.
            # Simulate this even on a route without a lift or flypast.
            lens.overhead=1.
            lens.chase(d,rig,.0,false,true)
            var hitch:=lens.to_local(d.frame*Vector3(.0,.2,rig.rear))
            var bottom:=.5+.5*hitch.y/hitch.z/tan(deg_to_rad(.5*lens.fov))
            seen+=1
            worst=maxf(worst,bottom)
            widest=maxf(widest,lens.fov)
            if hitch.z>=.0 or bottom>=.95:
                failures+=1
                print("Clipping ",job.key," ",spec.truck," ",job.twist," ",bottom," ",lens.fov," deg at ",rig.rear," ",rig.height)
            if not id and job.key==1274:
                d.s+=19.
                d._pose(.016,true)
                lens.chase(d,rig,.0,false,true)
                var up:=lens.fov
                lens.overhead=.0
                lens.chase(d,rig,.0,false,true)
                if up<=lens.fov+3.:
                    failures+=1
                    push_error("No lift view on approach")
            rig.free()
        print("Camera ",id," ",seen," loads, lowest hitch ",worst," widest angle ",widest," failures ",failures)
    lens.free()
    quit(int(failures>0))
