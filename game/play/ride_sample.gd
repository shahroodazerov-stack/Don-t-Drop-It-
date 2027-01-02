## A previous fixed tick, kept only to draw in-between poses. The simulation
## owns the suspension and the load. A render never writes a pose back to them.
extends RefCounted
const Drive:=preload("res://play/drive.gd")
const Rig:=preload("res://play/rig.gd")

var active:=false
var s:=0.
var x:=0.
var trip:=0.
var frame:=Transform3D()
var time:=0.
var steering:=0.
var bounce:=0.
var pitch:=0.
var lean:=0.
var joint:=0.
var trailer:=0.
var lift:=0.
var whip:=Vector2.ZERO
var sway:=Vector2.ZERO
var wave:=Vector2.ZERO
var hop:=0.
var squash:=0.
var risk:=0.

func record(d:Drive) -> void:
    active=true
    s=d.s
    x=d.x
    trip=d.trip
    frame=d.frame
    time=d.time
    steering=d.steering
    bounce=d.bounce
    pitch=d.pitch
    lean=d.lean
    joint=d.tractor_angle
    trailer=d.trailer_pitch
    lift=d.lift
    var l:=d.load_state
    whip=l.whip
    sway=l.sway
    wave=l.wave
    hop=l.hop
    squash=l.squash
    risk=l.risk

func draw(rig:Rig,d:Drive,t:float) -> void:
    var clock:=lerpf(time,d.time,t)
    rig.transform=d.frame
    rig.roll(d.trip,lerpf(steering,d.steering,t)*2.35,clock,
        lerpf(bounce,d.bounce,t),lerpf(pitch,d.pitch,t),lerpf(lean,d.lean,t),
        lerpf(joint,d.tractor_angle,t),lerpf(trailer,d.trailer_pitch,t))
    rig.brake(d.braking)
    var l:=d.load_state
    rig.whip=whip.lerp(l.whip,t)
    rig.hop=lerpf(hop,l.hop,t)
    rig.squash=lerpf(squash,l.squash,t)*l.give()
    if d.twist and d.twist.kind=="crane":
        var motor:=d.twist.errand.motor
        rig.swing_crane(motor.arm*motor.SWEEP)
    rig.pose(sway.lerp(l.sway,t),wave.lerp(l.wave,t),clock,lerpf(risk,l.risk,t),l.holding)
