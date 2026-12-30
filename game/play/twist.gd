## One rule per handmade job. Three things ride on the truck and every one that
## arrives is a star. Losing one never stops the run, losing the last one does.
## Belongs to the simulation: no scene nodes and no input polling.
extends RefCounted
## goal and how are read before the first metre. lost is said as each one goes.
const TEXT := {
    "cake":{"goal":"Get the wedding cake to the party","how":"Cake leaning? Steer the same way",
        "lost":["There goes the happy couple!","The middle tier jumped ship!","No cake, no wedding"],
        "said":["They'll eat the board.","It was a tall cake once.","Nobody will notice. Probably.","The happy couple are speechless."]},
    "bear":{"goal":"Take Maple home without waking her","how":"The engine wakes her. Let go and coast",
        "lost":["She opened one eye","She's sitting up...","Good morning, Maple"],
        "said":["","She growled the whole way.","She only stirred once.","She never heard a thing."]},
    "fish":{"goal":"Three fish go in. Three fish come out","how":"They jump! Drive under the ring to catch them",
        "lost":["Man overboard!","One lonely fish left","It's just a tank now"],
        "said":["","He says he likes the space.","We don't talk about the third one.","All three, and a cracking show."]},
    "eggs":{"goal":"Get away with the eggs","how":"Mother Goose is coming. Honk to scare her",
        "lost":["She took a tray back!","One tray left. Run!","She got them all back"],
        "said":["","Omelette for one, then.","She drives a hard bargain.","Don't look behind you."]},
    "piano":{"goal":"The brakes are gone. Save the piano","how":"Hit the hay to slow down",
        "lost":["A string snapped!","That was the middle C!","That's a flat note"],
        "said":["","It plays one song now.","Slightly out of tune.","Note perfect."]},
    "ice":{"goal":"Get the swan there before it melts","how":"Stay in the shade of the cloud",
        "lost":["It's dripping!","Is that still a swan?","That's a puddle"],
        "said":["","It's more of a duck.","A little slimmer. It suits it.","Cold as the day it was carved."]}}
const FULL := 3
const LANE := 1.6 ## how far from the middle a ring, a bale or the shade can sit
const FLIGHT := 1.35 ## seconds a fish is in the air
const CATCH := Vector2(.92,2.4) ## how near the tank must be, across and along
const SHADE := Vector2(1.42,4.2)
var d
var kind := ""
var left := FULL
var tip := 0.
var best_s := 0. ## furthest point of any attempt, for the flag
var tries := 0
var leaps: Array[float] = []
var leap := {}
var hay: Array[Dictionary] = []
var goose := -INF
var full := 0. ## the goose is busy with what she took
var fright := 0.
var honk_wait := 0.
var melt := 0.
var cloud := Vector2.ZERO ## distance along, offset across
var shaded := true
var air := 0.
var knock := 0.
var rng := RandomNumberGenerator.new()

func _init(drive) -> void:
    d=drive
    kind=d.job.twist
    var a:float=d.route.start+34.
    var b:float=d.route.finish-34.
    if kind=="fish":
        while a<b:
            leaps.append(a)
            a+=42.
    elif kind=="piano":
        a-=4.
        while a<b+14.:
            # On the outside of the bend ahead, where a truck without brakes ends up.
            var turn:float=d.route.bend(a+10.)
            var side:=-signf(turn) if absf(turn)>.02 else (1. if hay.size()%2 else -1.)
            hay.append({"s":a,"x":LANE*.7*side,"hit":false})
            a+=21.
    reset()

func reset() -> void:
    left=FULL
    tip=0.
    leap={}
    full=0.
    fright=0.
    honk_wait=0.
    melt=0.
    shaded=true
    air=0.
    knock=0.
    goose=-INF
    cloud=Vector2(d.route.start+1.,0.)
    rng.seed=int(d.job.seed)+tries
    for bale in hay:bale.hit=false

func text(key:String) -> String:
    return TEXT[kind][key]

func pay(amount:float,why:="") -> void:
    tip+=amount
    if why:d.emit("tip",[roundi(amount),why])

## Called when the load has gone too far. False means that it was the last one.
func drop(why:="") -> bool:
    if d.grace>0. and left>1:return true
    left-=1
    tip*=.75
    d.clean=false
    if left<=0:
        d.fail(TEXT[kind].lost[2])
        return false
    d.grace=1.1
    d.emit("lose",[FULL-left,TEXT[kind].lost[FULL-left-1],why])
    return true

## The truck's own rules bend for some jobs. x is throttle, y is the brake.
func pedals(gas:float,foot:float) -> Vector2:
    if kind=="piano":return Vector2(maxf(gas,.3),0.)
    return Vector2(gas,foot)

## Extra push along the road, in m/s².
func push() -> float:
    if kind=="bear" and d.throttle<.1:return .7 # a loaded truck rolls well
    return 1.45 if kind=="piano" else 0.

func horn() -> void:
    if kind!="eggs" or honk_wait>0.:return
    honk_wait=7.
    if d.s-goose<16.:
        fright=.9
        d.emit("shoo")

func step(dt:float) -> void:
    var l=d.load_state
    l.health=1.
    knock=maxf(0.,knock-dt)
    tip+=maxf(0.,d.v-6.)*dt*.9
    for e in d.requests:
        if e[0]=="stamp":tip+=5.
        elif e[0]=="saved":pay(10.,"Nice save")
    if d.airborne:air+=dt
    else:
        if air>.3:pay(10.,"Big air")
        air=0.
    match kind:
        "bear":_bear(l,dt)
        "fish":_fish(dt)
        "eggs":_eggs(dt)
        "piano":_piano()
        "ice":_ice(dt)
    if d.state==d.RUNNING and l.lost:
        l.settle()
        if kind=="piano":
            # Three strings can snap. The piano itself only falls once.
            left=1
            d.grace=0.
        drop("lean")

func _bear(l,dt:float) -> void:
    # Three seconds of gas is a lot. Two seconds of coasting settles her again.
    if d.throttle>.1:
        l.heat=minf(1.,l.heat+dt*.42*d.throttle)
        l.noise=maxf(l.noise,.7*d.throttle)
    else:l.heat=maxf(0.,l.heat-dt*.2)

func _fish(dt:float) -> void:
    if leap.is_empty():
        if leaps.is_empty():return
        for i in leaps.size():
            # Each spot fires once, on the tick that crosses it.
            if d.s>=leaps[i] and d.s-d.v*dt<leaps[i] and d.v>1.:
                var way:=-1. if d.x>.35 else (1. if d.x< -.35 else (1. if rng.randf()>.5 else -1.))
                var land:float=clampf(d.x+way*rng.randf_range(1.35,1.9),-LANE,LANE)
                leap={"who":left-1,"s0":d.s,"x0":d.x,"s":d.s+maxf(d.v,5.)*FLIGHT,"x":land,"t":0.}
                d.emit("leap",leap)
        return
    leap.t+=dt
    if leap.t<FLIGHT:return
    var was:=leap
    leap={}
    if absf(d.x-was.x)<CATCH.x and absf(d.s-was.s)<CATCH.y:
        pay(20.,"Caught!")
        d.emit("catch",was)
    else:
        d.emit("miss_fish",was)
        d.grace=0.
        drop("fish")

func _eggs(dt:float) -> void:
    full=maxf(0.,full-dt)
    fright=maxf(0.,fright-dt)
    honk_wait=maxf(0.,honk_wait-dt)
    if goose==-INF:
        if d.s>d.route.start+16.:
            goose=d.s-13.
            d.emit("goose")
        return
    var gap:float=d.s+d.tail-goose
    # Faster the longer it goes on, and never far enough behind to forget.
    var pace:float=14.1+2.5*d.progress()+.3*maxf(0.,gap-7.)
    if full>0.:pace=5.
    if fright>0.:pace=5.
    goose+=pace*dt
    if gap<.5 and full<=0. and fright<=0.:
        full=3.2
        d.grace=0.
        d.emit("peck")
        drop("goose")

func _piano() -> void:
    var bumper:float=d.s+d.nose
    for bale in hay:
        if bale.hit or bumper<bale.s-.5 or d.s+d.tail>bale.s:continue
        if absf(d.x-bale.x)>d.width*.5+.55:continue
        bale.hit=true
        d.v*=.58
        d.pitch_rate-=.5
        pay(5.)
        d.emit("hay",bale)
    if knock>0.:return
    for e in d.requests:
        var hard:bool=e[0]=="collision" or e[0]=="gate" or e[0]=="edge" and e[1]>.5
        if hard:
            knock=1.2
            d.grace=0.
            drop("knock")
            return

func _ice(dt:float) -> void:
    if d.v>.5 or cloud.x>d.route.start+2.:
        # It drifts at its own speed, but waits for a slow truck.
        var ahead:float=cloud.x-d.s
        var pace:float=9.6+2.6*sin(cloud.x*.043)-clampf(ahead-2.,-6.,9.)*.75
        # and it does not run off while the truck is still getting going.
        cloud.x+=clampf(pace,0.,d.v+1.5)*dt
        cloud.y=LANE*.8*sin((cloud.x-d.route.start)*.062)
    var off:=Vector2(d.x-cloud.y,d.s-cloud.x)/SHADE
    shaded=off.length()<1. or d.route.road(d.s).id in d.Course.TUNNELS
    if shaded:return
    melt+=dt*.14
    if melt>=float(FULL-left+1)/FULL:
        d.grace=0.
        drop("melt")

func result() -> Dictionary:
    return {"stars":clampi(left,1,FULL),"tip":roundi(tip),"line":TEXT[kind].said[clampi(left,1,FULL)]}
