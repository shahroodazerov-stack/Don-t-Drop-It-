## Run the last 53 metres of every approach with the actual loaded truck.
## Include looking back, all camera heights and a full string of pennants.
## godot --headless --path game -s res://tests/salute.gd -- [all]
extends "res://tests/handmade.gd"
const Camera:=preload("res://play/camera.gd")
const Rig:=preload("res://play/rig.gd")
const Gate:=preload("res://play/salute.gd")
const Profile:=preload("res://play/profile.gd")
var gates:=0
var checks:=0
var errors:=0
var headroom:=INF
var overhead:=INF
var profile:=Profile.new(depot,"")

func _init()->void:call_deferred("run")

func check(ok:bool,job:int,message:String)->void:
    checks+=1
    if not ok:
        if errors<8:print("ISSUE ",job," ",message)
        errors+=1

func sample(job:Dictionary)->void:
    var id:int=job.key
    var rig:=Rig.new()
    root.add_child(rig)
    var spec:=depot.resolve(job,Depot.Factory)
    check(rig.build(depot,spec,job.cargo,true),id,"load")
    rig.handmade=true
    var road:=Course.new(db,job,spec)
    var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC,rig)
    for object in d.world.obstacles:
        check(object.id!=860 or object.s<road.finish-57.999,id,"stop sign beside the finish")
    var curtain:=db.instance(1019)
    root.add_child(curtain)
    var s:=road.finish-(19. if road.config.trailer or road.config.truck==10 or road.wide else 8.5)
    var forward:=road.tangent(s)
    forward.y=.0
    var tall:=float(db.assets[job.cargo].size[1])
    curtain.transform=Transform3D(Basis.looking_at(forward.normalized()).scaled_local(Vector3(road.span,maxf(1.,(tall+2.6)/5.3),1.)),road.at(s))
    var gate:=Gate.new()
    root.add_child(gate)
    gate.build(job.zone,s,curtain)
    gate.dress(profile)
    check(gate.honours.mesh and gate.stitching.size()==8,id,"eight ribbons")
    var mesh:=gate.honours.mesh
    gate.dress(profile)
    check(mesh==gate.honours.mesh,id,"no second copy on retry")
    var camera:=Camera.new()
    d.v=17.5
    var roof:=INF
    var lens:=INF
    for view in 4:
        gate.reset()
        check(not gate.trunk.visible and gate.raised==.0 and gate.cloth.position==Vector3.ZERO,id,"rewind lift")
        camera.mode=view%3
        for i in 109:
            d.s=road.finish-54.+i*.5
            d._pose(DT,true)
            rig.transform=d.frame
            camera.chase(d,rig,.5/d.v,view==3,i==0)
            gate.play(d.s,i*.5/d.v,rig,camera.position,.0)
            var point:=gate.to_local(camera.position)
            if absf(point.z)<2.:
                lens=minf(lens,gate.floor_height()-camera.position.y)
                check(gate.floor_height()-camera.position.y>=1.55,id,"lens in view %d"%view)
            if d.s>=s-rig.front and d.s<s-rig.rear:
                roof=minf(roof,gate.floor_height()-rig.global_position.y-rig.height)
                check(gate.floor_height()-rig.global_position.y-rig.height>1.25,id,"roof")
    check(is_finite(roof) and is_finite(lens),id,"truck and lens crossed")
    gates+=1
    overhead=minf(overhead,roof)
    headroom=minf(headroom,lens)
    gate.free()
    camera.free()
    rig.free()

func run()->void:
    var args:=OS.get_cmdline_user_args()
    for k in 56:profile.scores[k]={"stars":1+k%3}
    for job in board.all.values():
        if job.cargo==210:continue
        if not "all" in args and not job.key in [1,10,17,20,23,24,30,31,34,42,43,52,55]:continue
        sample(job)
        if gates%30==0:print("Measured ",gates," arches")
    print("Arrivals ",gates," approaches ",checks," checks, roof ",overhead," m, lens ",headroom," m, ",errors," issues")
    quit(int(errors!=0))
