## Canter in fits and starts. Repeat across the shoulder and try to
## harvest the same section twice. Keep the colt out of reach on bends.
## godot --headless --path game -s res://tests/escort.gd
extends "res://tests/handmade.gd"
var checks:=0
var faults:=0
var runs:=0
var first:=INF
var nearest:=INF
var count:=0

func _verify(ok:bool,title:String)->void:
    checks+=1
    if ok:return
    if faults<10:push_error(title)
    faults+=1

func _run(d:Drive,seed0:int,style:String,dt:float)->int:
    var driver:=Player.new(style,seed0)
    var q:=d.twist.errand
    var f:=q.foal
    var front:=d.s+d.nose
    var last:=f.s
    var given:=0
    var note:=0
    var worst:=INF
    var along:=INF
    var repeated:=.0
    runs+=1
    _verify(f.s==front+f.WATCH and f.speed==.0 and f.calm==.0 and not f.home and not q.good,"Fresh pony")
    while d.state==Drive.RUNNING and d.time<80.:
        driver.read(d,dt)
        if style=="turn":
            if d.time<3.5:
                driver.gas=1.
                driver.brake=.0
            elif d.time<9.:
                driver.gas=.0
                driver.brake=1.
        var high:=f.moved
        var held:=f.streak
        d.tick(dt,driver.gas,driver.brake,driver.steer,driver.fire,false)
        for e in d.requests:
            if e[0]=="hoof":
                note+=1
                _verify(note==q.good and note==e[1],"One shoe each call")
        d.requests.clear()
        front=d.s+d.nose
        var distance:=f.s-front
        var center:=d.route.at(f.s,f.line(f.s))
        var rel:=d.frame.affine_inverse()*center
        var corner:=Vector3(clampf(rel.x,-d.width*.5,d.width*.5),rel.y,clampf(rel.z,d.tail,d.nose))
        worst=minf(worst,corner.distance_to(rel))
        along=minf(along,distance)
        if f.s<last-.001 or absf(distance-f.gap)>.001:_verify(false,"Gap must measure from the front")
        if high>d.s:
            repeated=maxf(repeated,high-d.s)
            if held!=f.streak or given!=q.good:_verify(false,"No points backing up")
        if q.good!=given:
            given+=1
            _verify(given==q.good and f.open,"Spacing for a shoe")
            if f.home:
                count+=1
                first=minf(first,d.s-d.route.start)
        last=f.s
    nearest=minf(nearest,worst)
    _verify(along>f.LIMIT-.001 and worst>1.655,"No contact even at speed")
    _verify(q.good==note and note<=q.due and (q.good==q.due)==f.home,"Score and phase")
    if style=="turn":_verify(repeated>2.,"Back up before resuming")
    var score:=d.twist.left if d.state==Drive.ARRIVED else 0
    d.again()
    return score

func _init()->void:
    var job:Dictionary=board.all[10]
    var spec:=depot.resolve(job,Depot.Factory)
    for mode:int in [Drive.CLASSIC,Drive.TRAINING]:
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),mode)
        var q:=d.twist.errand
        for i in 720:
            d.tick(DT,0.,.0,.0)
            d.requests.clear()
        _verify(q.foal.s<=d.route.start+d.nose+27. and q.foal.speed<.32,"Wait by the pond")
        _verify(q.good==0,"No time farming")
        d.again()
        for hz:float in [30.,60.,90.]:
            var full:=0
            var saves:=0
            for k in 7:
                full+=int(_run(d,12+k,"sharp",1./hz)==3)
                saves+=int(_run(d,12+k,"casual",1./hz)>0)
            _verify(_run(d,5,"gas",1./hz)<3,"Follow his changes in pace")
            _run(d,15,"turn",1./hz)
            _verify(full>=5 and saves>=4,"Skill and recovery")
            print("Assist ",mode," ",hz," Hz sharp ",full," casual arrived ",saves)
    _verify(first>233.,"The lake road counts all the way home")
    print(runs," drives, ",count," home stretches, first at ",first,", closest truck ",nearest,", ",checks," checks, ",faults," faults")
    quit(int(faults>0))
