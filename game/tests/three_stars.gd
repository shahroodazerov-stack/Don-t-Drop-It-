## Verify that all three scoring conditions can be met in the same run.
## Start each attempt on a new course with the actual vehicle dimensions.
## Use only ordinary controls at 60 Hz. Never change the par time, hazards,
## condition or the location of a pickup. This script is excluded from exports.
extends SceneTree
const Board:=preload("res://play/dispatch.gd")
const Library:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Course:=preload("res://play/course.gd")
const Drive:=preload("res://play/drive.gd")
const Pilot:=preload("res://tests/pilot.gd")
const Rig:=preload("res://play/rig.gd")
var db:=Library.new()
var depot:=Depot.new(db)
var orders:=Board.new(db,depot)
var earned:=0
var campaign:=0
var runs:=0

func _initialize()->void:
    call_deferred("run")

func run()->void:
    var args:=OS.get_cmdline_user_args()
    var selected:=orders.all.keys()
    # This pilot does not know their rules. tests/handmade.gd proves those can be aced.
    selected=selected.filter(func(k:int)->bool:return k<3000)
    if "career" in args:selected=range(56)
    # "part 0 3" runs the first third, so several processes can share the list.
    var at:=args.find("part")
    if at>=0:selected=selected.filter(func(k:int)->bool:return k%int(args[at+2])==int(args[at+1]))
    for key:int in selected:
        var job:Dictionary=orders.all[key]
        var spec:=depot.resolve(job,Depot.Factory,"loan" in args)
        var rig:=Rig.new()
        if rig.build(depot,spec,job.cargo):
            for style in 3:
                if drive(job,spec,rig,style):
                    earned+=3
                    if key<1000:campaign+=3
                    break
        rig.free()
        if runs%16==0:await process_frame
    print(runs," attempts | ",campaign,"/",3*selected.filter(func(k:int)->bool:return k<56).size()," campaign stars | ",earned,"/",selected.size()*3," total")
    quit(0 if earned==selected.size()*3 else 1)

func drive(job:Dictionary,spec:Dictionary,rig:Rig,style:int)->bool:
    var route:=Course.new(db,job,spec)
    var d:=Drive.new(route,depot.tune(job,spec),Drive.CLASSIC,rig)
    d.induction=job.key==0
    var pilot:=Pilot.new()
    pilot.precise=style>0
    if style==2:
        pilot.pace=.89
        pilot.clearance=.59
    runs+=1
    while d.state==Drive.RUNNING and d.time<route.par+1.:
        pilot.step(d,1./60.)
        d.requests.clear()
    var result:=d.result()
    var pass_all:bool=d.state==Drive.ARRIVED and result.stars==3 and d.recovered==0 and d.used==0
    if pass_all or style==2:
        print("%04d %s %d  style %d   %.2f / %.0f s   %d%%   %d/%d stamps   %d/%d tools" % [
            job.key,"OK" if pass_all else "MISS",spec.truck,style,d.time,route.par,roundi(result.health*100.),
            result.picked,result.goal,result.tools,result.needed])
    return pass_all
