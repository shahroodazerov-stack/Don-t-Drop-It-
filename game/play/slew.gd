## The crane brake locks the moving boom. Current can only flow with
## the brake down and the generator facing the aerial. Time drives the
## motor, so slowing the truck gives the operator another pass.
extends RefCounted
const AT:=[43.,86.,139.,182.,241.,284.]
const BANK:=[-1.,1.,1.,-1.,1.,-1.]
const RATE:=[2.158,2.592,2.37,2.8,2.748,3.038]
const SWEEP:=22.25
const REAR:=4.31
const THROUGH:=7.17
const LEAD:=41.
var phase:=.0
var arm:=.0
var needed:=.0
var rate:=.0
var contact:=.0
var locked:=false
var release:=false

func reset()->void:
    phase=.0
    arm=.0
    needed=.0
    rate=.0
    contact=.0
    locked=false
    release=false

func ready(q)->bool:
    return q.index<AT.size() and arm*BANK[q.index]>=needed

func gap(q)->float:
    return q.gap()+REAR

func step(d,q,stop:Dictionary,dt:float,metres:float)->void:
    if not stop:
        locked=false
        arm=move_toward(arm,.0,dt*2.138)
        return
    var k:int=q.index
    needed=clampf(.552+.033*k+.52*(q.difficulty()-1.),.32,.88)
    rate=RATE[k]*(.81 if d.steering_assist==d.TRAINING else 1.)
    # A charged brake holds the arm for the next knock. A fresh
    # squeeze is required at each generator, even on the same side.
    if not q.pressed:release=false
    if d.twist.boost>.0:needed-=.146
    var engaged:bool=q.pressed and not release and gap(q)<=LEAD
    if engaged and not locked:d.emit("detent",ready(q))
    locked=engaged
    if not locked:
        phase=fmod(phase+dt*rate,TAU)
        arm=sin(phase)
    var dist:=gap(q)
    if dist>=THROUGH*.5:return
    if locked and ready(q):
        # Only count fresh road covered while sweeping the receiver.
        # Stopping beside it, or reversing over it, can't top it up.
        var overlap:=clampf(minf(dist+metres,THROUGH*.5)-maxf(dist,-THROUGH*.5),.0,metres)
        contact+=overlap
        q.progress=minf(1.,contact/(THROUGH*.543))
    if q.progress>=1. or dist<=-THROUGH*.5:
        var clean:=absf(arm)
        q._settle(d.twist,q.progress>=1.,"Wake up!" if clean>=.93 else "Power on",clean)
        contact=.0
        locked=false
        release=q.pressed
