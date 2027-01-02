## A latched reversing switch. The sign has to be settled by the time
## the truck is inside the field. The pointer shows the switch in transit.
extends RefCounted
# Clear of the plate joint, short tunnel, raised tube and the crest.
const AT:=[42.,74.,106.,135.,182.,224.,247.,261.,275.,289.]
const SIGNS:=[1,-1,-1,1,1,-1,-1,1,-1,1]
const AQUA:=Color("1c679f")
const RED:=Color("c24036")
var sign0:=-1
var previous:=-1
var elapsed:=1.
var duration:=.0
var spin:=.0
var rpm:=-3.
var burst:=.0
var throttle:=.0

func reset()->void:
    sign0=-1
    previous=-1
    elapsed=1.
    duration=.0
    spin=.0
    rpm=-3.
    burst=.0
    throttle=.0

func switching()->bool:
    return elapsed<duration

func value()->float:
    if not switching():return sign0
    return lerpf(previous,sign0,smoothstep(.0,duration,elapsed))

func cue(q)->bool:
    return q.index<SIGNS.size() and sign0!=SIGNS[q.index] and not switching()

func thrust(d)->float:
    return throttle*minf(1.,burst*3.2) if d.throttle>.12 and not d.braking else .0

func step(d,q,stop:Dictionary,dt:float)->void:
    elapsed+=dt
    burst=maxf(.0,burst-dt)
    if not switching() and q.sounding and stop:
        previous=sign0
        sign0=-sign0
        duration=clampf(.764*q.difficulty(),.431,1.088)
        if d.twist.boost>.0:duration*=.645
        elapsed=.0
        d.emit("pole",sign0)
    var target:float=sign0*(3.141+q.streak*.441+burst*3.)
    rpm=lerpf(rpm,target,1.-exp(-dt*10.26))
    spin=fposmod(spin+rpm*dt,TAU)
    if not stop:return
    var gap:float=q.gap()
    if gap>.0:return
    # Once the cab enters, allow the driver until the
    # measuring loop under the seat has passed the output brushes.
    var zone:float=1.776/q.difficulty()
    var match0:bool=sign0==stop.side and not switching()
    if not match0 and gap> -zone:return
    var timely:=elapsed-duration
    if match0:
        burst=.644+.046*mini(7,q.streak)
        throttle=2.3+.496*mini(7,q.streak)
    else:
        burst=.0
        throttle=.0
    var label:="In phase" if not q.streak else "Chain of %d"%(q.streak+1)
    var grade:=1. if timely>=.065 and gap> -zone*.43 else .76
    q._settle(d.twist,match0,label,grade)
