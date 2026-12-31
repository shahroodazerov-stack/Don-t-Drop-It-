## The courier carries the load by hand. Both walks are absolute functions of
## time, so skipping and stepping agree. Units are metres in the stop's space,
## where the truck sits at the origin with its nose along +Z.
extends RefCounted
const Actor:=preload("res://play/actor.gd")
const PICKUP:=4.7
const DROP:=5.6
const CUT:=2.05 ## arrival: from the tailgate to the dance floor
const SAFE:=2.45 ## after the cut: let go, and off to celebrate
const SETBACK:=1.6 ## room for a person between the counter and the truck
const ARM:=1.08 ## from the courier's feet to the middle of the cake
const TAIL:=-2.70
const OVERHEAD:=1.80 ## from the soles to a load on both palms
const BOARD:=Vector2(.755,.73)
var hero:Node3D
var home:Transform3D ## load on the truck
var shelf:Transform3D ## load on the counter or the table
var stage:Transform3D ## arrival hall
var ground:=0.
var stepped:=false

func _init(host:Node3D) -> void:
    hero=Actor.make("courier",3)
    host.add_child(hero)
    hero.on_foot()

## Awnings and the bandstand roof keep the sun off faces. Give it back.
static func lamp(host:Node3D,at:Vector3,energy:float) -> void:
    var bulb:=OmniLight3D.new()
    bulb.light_color=Color("ffe2b8")
    bulb.light_energy=energy
    bulb.omni_range=8.5
    bulb.omni_attenuation=.8
    bulb.light_specular=.1
    host.add_child(bulb)
    bulb.position=at

static func over(t:float,a:float,b:float) -> float:
    return smoothstep(a,b,t)

func _stand(at:Vector3,yaw:float) -> void:
    hero.transform=Transform3D(Basis(Vector3.UP,yaw),at)

## Both mittens under the rim in front, or under the middle of the board overhead.
func _grip(load:Vector3,weight:float,high:=0.) -> void:
    var p:=hero.transform.affine_inverse()*load
    for tag in ["_L","_R"]:
        var x:=.36*(-1. if tag=="_L" else 1.)
        var rim:=BOARD.y*sqrt(1.-pow(x/BOARD.x,2.))
        hero.reach(tag,p+Vector3(x,.03-.05*high,lerpf(-rim+.05,0.,high)),weight)

func _gait(clip:String,speed:float) -> void:
    hero.play(clip,.16,clampf(speed/(Actor.STRIDE*(.72 if clip=="carry" else 1.)),.55,2.1))

## Counter to truck, overhead, so the face and the struggle are always in view.
## Returns the load's pose.
func out(t:float) -> Transform3D:
    var turn:=over(t,1.25,2.15)
    var z:=lerpf(-3.45,-3.20,over(t,.55,.8))
    z=lerpf(z,TAIL,over(t,1.5,2.75))
    # The turn goes by the camera's side, with a stumble on the way.
    var yaw:=PI*(1.-turn)
    var beat:=(t-1.2)*TAU/.72
    var sway:=sin(beat)*over(t,1.15,1.4)*(1.-over(t,2.6,2.8))
    var trip:=over(t,1.86,2.02)*(1.-over(t,2.06,2.44))
    _stand(Vector3(0.,0.,z+sway*.10-trip*.30),yaw)
    var ahead:=Vector3(sin(yaw),0.,cos(yaw))*ARM
    var strain:=over(t,.34,.58)*(1.-over(t,.62,.70))
    var up:=over(t,.62,.84)+.10*over(t,.74,.84)*(1.-over(t,.86,1.02))
    var high:=hero.position+Vector3(0.,OVERHEAD-.06*absf(sway)-.10*trip,sway*-.07)
    var at:=shelf.origin+Vector3(0.,strain*(.04+.010*sin(t*70.)),0.)
    # Off the counter first, then over the head: the board clears the cap.
    at=at.lerp(Vector3(high.x,high.y,high.z),up)
    var down:=over(t,2.80,3.18)
    var front:=hero.position+ahead
    at=at.lerp(Vector3(front.x,1.42,front.z),down)
    var drop:=clampf((t-3.20)/.20,0.,1.)
    at=at.lerp(home.origin,drop*drop)
    if t<.16:hero.play("idle",.1)
    elif t<1.24:hero.play("hoist",.08)
    elif t<2.80:hero.play("totter",.12,1.+.35*trip)
    elif t<3.62:hero.play("set_down",.1)
    else:hero.play("thumb",.12)
    # A look round at you once it is safe in the truck.
    if t>3.42:hero.rotation.y=lerp_angle(0.,PI*.56,over(t,3.42,3.72))
    hero.mood="Basis" if t<.2 else ("Grit" if t<1.2 else ("Gasp" if trip>.25 else ("Worry" if t<3.3 else "Cheer")))
    _grip(at,over(t,.16,.32)*(1.-over(t,3.22,3.40)),over(t,.62,.80)*(1.-down))
    var spin:=shelf.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.UP,PI*.5)*shelf.basis.get_rotation_quaternion(),minf(1.,turn*2.))
    spin=spin.slerp(home.basis.get_rotation_quaternion(),maxf(0.,turn*2.-1.))
    # The cake leans late, and the courier runs under it.
    var rock:=(.10*sin(beat-.9)*over(t,1.2,1.5)*(1.-over(t,2.6,2.85))+.15*trip)*(1.-drop)
    return Transform3D(Basis(Vector3.RIGHT,.012*strain*sin(t*62.)-rock)*Basis(spin),at)

## Truck to table, with a cut on the walk across the lawn.
func inside(t:float,side:float) -> Transform3D:
    if t<CUT:
        var turn:=over(t,1.05,1.5)
        var yaw:=-side*PI*.5*turn
        var from:=Vector3(0.,0.,TAIL)
        from=from.lerp(from+Vector3(-side*1.9,0.,-.5),over(t,1.15,2.5))
        var sway:=sin((t-1.)*TAU/.6)*over(t,1.,1.2)
        _stand(from+Vector3(0.,0.,sway*.07),yaw)
        var strain:=over(t,.24,.46)*(1.-over(t,.50,.56))
        var up:=over(t,.50,.74)+.10*over(t,.64,.74)*(1.-over(t,.76,.92))
        var high:=hero.position+Vector3(0.,OVERHEAD-.06*absf(sway),0.)
        # Up off the bed before it comes back over the tailgate.
        var at:=home.origin+Vector3(0.,strain*(.04+.010*sin(t*70.)),0.)
        at.y=lerpf(at.y,high.y,up)
        at.x=lerpf(at.x,high.x,over(t,.58,.84))
        at.z=lerpf(at.z,high.z,over(t,.58,.84))
        if t<1.12:hero.play("hoist",.1)
        else:hero.play("totter",.1,1.25)
        hero.mood="Grit" if t<.9 else "Worry"
        _grip(at,over(t,.1,.24),over(t,.56,.78))
        var swing:=Quaternion(Vector3.UP,yaw)*home.basis.get_rotation_quaternion()
        return Transform3D(Basis(Vector3.RIGHT,.09*sin((t-1.)*TAU/.6-.9)*over(t,1.05,1.3))*Basis(swing),at)
    # Hall space: the table is ahead along -Z.
    var table:=stage.affine_inverse()*shelf
    var u:=t-CUT
    var walk:=over(u,-.5,1.45)
    var z:=lerpf(table.origin.z+2.7,table.origin.z+ARM,walk)
    var beat:=u*TAU/.66
    var sway:=sin(beat)*(1.-over(u,1.25,1.5))
    var trip:=over(u,.62,.80)*(1.-over(u,.86,1.2))
    var x:=table.origin.x+sway*.11+trip*.30
    hero.transform=stage*Transform3D(Basis(Vector3.UP,PI),Vector3(x,ground,z))
    var high:=Vector3(x-sway*.05,ground+OVERHEAD-.06*absf(sway)-.09*trip,z)
    var down:=over(u,1.46,1.82)
    var at:=high.lerp(Vector3(table.origin.x,maxf(table.origin.y+.22,ground+1.2),table.origin.z),down)
    var drop:=clampf((u-1.86)/.17,0.,1.)
    at=at.lerp(table.origin,drop*drop)
    if u<1.46:hero.play("totter",.1,1.1+.35*trip)
    else:hero.play("set_down",.1)
    hero.mood="Gasp" if trip>.25 else ("Worry" if u<1.95 else "Happy")
    var rock:=(.11*sin(beat-.9)*(1.-over(u,1.2,1.5))+.16*trip)*(1.-drop)
    var pose:=stage*Transform3D(Basis(Vector3.BACK,-rock)*table.basis,at)
    _grip(pose.origin,1.-over(u,2.05,2.25),1.-down)
    if u>SAFE:_step_aside(u-SAFE,1)
    return pose

## Out of the photograph, then celebrate. Seconds since the load was let go.
func _step_aside(t:float,joy:int) -> void:
    var table:=stage.affine_inverse()*shelf
    var a:=Vector3(table.origin.x,ground,table.origin.z+ARM)
    var b:=Vector3(table.origin.x+2.1,ground,table.origin.z+1.15)
    var u:=over(t,.0,1.5)
    var yaw:=lerp_angle(PI,PI*.5,over(t,0.,.3))
    yaw=lerp_angle(yaw,-.22,over(t,1.2,1.6))
    hero.transform=stage*Transform3D(Basis(Vector3.UP,yaw),a.lerp(b,u))
    if t<1.42:_gait("walk",1.9)
    else:party(hero,t-1.42,joy)

## The better the delivery, the bigger the show.
static func party(who:Node3D,t:float,joy:int) -> void:
    who.mood="Cheer" if t<8. else "Happy"
    if joy>=3 and t<1.9:who.play("flip",.10)
    elif joy>=3 and t<7.6:who.play("floss",.18)
    elif joy==2 and t<2.4:who.play("cheer",.12)
    elif joy==2 and t<7.2:who.play("disco",.2)
    elif joy<2 and t<1.5:
        who.play("salute",.15)
        who.mood="Happy"
    else:who.play("clap",.3)

func settle(t:float,joy:=3) -> void:
    _step_aside(t+DROP-CUT-SAFE,joy)
