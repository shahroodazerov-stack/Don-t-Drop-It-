## Drop a parcel on actual sloped tiles, including the banked bend and the
## opening jump. Test the contact face at rest, not just the centre height.
extends SceneTree
const Library:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
const Course:=preload("res://play/course.gd")
const Drive:=preload("res://play/drive.gd")
const Show:=preload("res://play/twist_view.gd")
const STEP:=1./60.
var issues:=0
var checks:=0

func _init() -> void:
    call_deferred("run")

func expect(ok:bool,what:String) -> void:
    checks+=1
    if not ok:
        issues+=1
        push_error(what)

func test(d:Drive,s:float,x:float) -> void:
    var route:=d.route
    var show:=Show.new()
    var box:=MeshInstance3D.new()
    var parcel:=BoxMesh.new()
    var half:=Vector3(.59,.35,.81)
    parcel.size=half*2.
    box.mesh=parcel
    root.add_child(show)
    root.add_child(box)
    d.s=s
    d.x=x
    d.v=0.
    d.frame=route.frame(s,x)
    d.frame.origin.y=route.height(s,x)
    show.d=d
    box.transform=d.frame.translated_local(Vector3.UP*half.y)
    show._throw(box,Vector3.ZERO,Vector3.ZERO,"parcel")
    var b:Dictionary=show.loose[0]
    var worst:=0.
    var high:=0.
    var label:="Job %d, %d m, offset %.1f"%[d.job.key,s,x]
    for tick in 90:
        show.step(STEP)
        if tick%8!=0:continue
        var under:=-INF
        # Project all four bottom corners onto the local road.
        for i in 4:
            var point:=box.transform*(Vector3(-1. if i%2 else 1.,-1.,-1. if i<2 else 1.)*half)
            var gap:=(point-d.frame.origin).dot(d.frame.basis.y)
            under=maxf(under,-gap)
            high=maxf(high,gap)
        worst=maxf(worst,under)
    print(label," intrusion ",snappedf(worst,.001)," m, lift ",snappedf(high,.001)," m, drift ",snappedf(d.frame.origin.distance_to(box.transform*(Vector3.DOWN*half.y)),.001)," m")
    expect(worst<.028 and high<.037,"Corners stay in contact on "+label)
    expect((b.v as Vector3).is_finite() and (b.w as Vector3).is_finite(),"Finite speed on "+label)
    expect(d.frame.origin.distance_to(box.transform*(Vector3.DOWN*half.y))<.1,"Does not walk downhill at rest on "+label)
    show.free()

func run() -> void:
    var db:=Library.new()
    var depot:=Depot.new(db)
    var board:=Board.new(db,depot)
    for key in [0,45]:
        var job:Dictionary=board.all[key]
        var config:=depot.resolve(job,Depot.Factory,true)
        var course:=Course.new(db,job,config)
        var d:=Drive.new(course,depot.tune(job,config))
        for x in [-1.,.0,1.]:
            test(d,course.start,x)
            test(d,155. if key==0 else 125.,x)
    print("Parcel grounding: ",checks," checks, ",issues," issues.")
    quit(int(issues>0))
