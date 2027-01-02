## The museum jaw runs on inertia. A tap on the brake snaps it
## shut. The birds touch down by distance and peck in real time,
## so a slow driver has to scatter the flock in smaller groups.
extends RefCounted
const GAPS:=[.112,.132,.251,.271,.286,.438,.459,.569,.679,.711,.816,.831,.864]
const SEATS:=[0,1,2,0,3,1,2,0,3,1,2,0,1]
const DROP:=19.
const RESET:=16.383 ## metres of wheel travel to wind the jaw
const TOTAL:=11
const SPEED:=6.351

class Pigeon:
    var s:float
    var seat:int
    var landing:=-1.
    var leave:=-1.
    var stolen:=false
    var patience:float

    func _init(at:float,k:int,wait:float)->void:
        s=at
        seat=k
        patience=wait

    func on_board()->bool:
        return landing>=0. and leave<0.

    func strain(time:float)->float:
        return clampf((time-landing)/patience,.0,1.) if on_board() else .0

var birds:Array[Pigeon]=[]
var count:=0
var taken:=0
var snapped:=-INF
var nipped:=-INF
var landed:=-INF
var best:=0
var primed:=false
var press:=false
var waiting:=false
var slow:=false
var warning:=.0
var delay:=RESET
var speed:=SPEED
var clear:=.0
var wind_from:=-INF

func reset(d,tuning:float)->void:
    var guide:=.813 if d.steering_assist==d.TRAINING else 1.
    var level:=clampf(tuning*guide,.617,1.76)
    birds.clear()
    for i in GAPS.size():
        var spot:float=d.route.start+GAPS[i]*d.route.distance
        var patience:float=([2.58,2.136,1.846,1.732,1.619,1.682,1.468,1.614,1.541,1.383,1.614,1.443,1.124][i])/level
        birds.append(Pigeon.new(spot,SEATS[i],patience))
    delay=RESET*sqrt(level)
    speed=SPEED*sqrt(level)
    count=0
    taken=0
    snapped=-INF
    nipped=-INF
    landed=-INF
    best=0
    primed=false
    press=false
    waiting=false
    slow=false
    warning=.0
    clear=.0
    wind_from=-INF

func pedal(d,foot:float,handbrake:bool)->void:
    var down:=foot>.265 or handbrake
    press=down and not primed and d.v>=speed and not d.airborne
    primed=down

func step(d,t,q)->void:
    count=0
    warning=.0
    var arrival:=false
    for bird in birds:
        if bird.leave>=.0:continue
        if bird.landing<.0 and d.s>=bird.s:
            bird.landing=d.time
            landed=d.time
            arrival=true
        if bird.on_board():
            count+=1
            warning=maxf(warning,bird.strain(d.time))
    if clear>0.:
        clear=clampf(delay+wind_from-d.s,.0,delay)
    slow=d.v<speed
    waiting=clear>.0 or primed
    # A brake on the frame a bird leaves is still a save.
    if count and press and clear==.0:
        snapped=d.time
        clear=delay
        wind_from=d.s
        best=maxi(best,count)
        taken=count
        q.good+=count
        if count>=2:q.exact+=1
        for bird in birds:
            if bird.on_board():bird.leave=snapped
        t.pay(2.*count*count,["","Shoo!","Pair","Hat trick","Whole flock"][mini(count,4)])
        d.emit("chatter",count)
        warning=.0
        count=0
    elif arrival:d.emit("perched",count)
    press=false
    if count and (warning>=1. or d.s>=d.route.finish):
        for bird in birds:
            if not bird.on_board():continue
            if bird.strain(d.time)<1. and d.s<d.route.finish:continue
            bird.leave=d.time
            bird.stolen=true
            nipped=d.time
            count-=1
            q.bad+=1
            d.emit("tooth")
            if q.bad in [GAPS.size()-TOTAL+1,GAPS.size()-ceili(TOTAL*.5)+1,GAPS.size()]:
                if not t.drop("roost",true):return
        warning=.0
        for bird in birds:warning=maxf(warning,bird.strain(d.time))
    q.risk=smoothstep(.38,1.,warning)
