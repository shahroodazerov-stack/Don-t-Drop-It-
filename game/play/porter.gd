## The courier carries the load by hand. Both walks are absolute functions of
## time, so skipping and stepping agree. Units are metres in the stop's space,
## where the truck sits at the origin with its nose along +Z.
extends RefCounted
const Actor:=preload("res://play/actor.gd")
const PICKUP:=4.9
const DROP:=5.9
const CUT:=2.05 ## arrival: from the tailgate to the dance floor
const SETBACK:=1.6 ## room for a person between the counter and the truck
const ARM:=1.08 ## from the courier's feet to the middle of the cake
const TAIL:=-2.70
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

## Keep both mittens under the rim while the load is held.
func _grip(load:Vector3,weight:float) -> void:
    var p:=hero.transform.affine_inverse()*load
    for tag in ["_L","_R"]:
        var x:=.36*(-1. if tag=="_L" else 1.)
        var rim:=BOARD.y*sqrt(1.-pow(x/BOARD.x,2.))
        hero.reach(tag,p+Vector3(x,.03,-rim+.05),weight)

func _gait(clip:String,speed:float) -> void:
    hero.play(clip,.16,clampf(speed/(Actor.STRIDE*(.72 if clip=="carry" else 1.)),.55,2.1))

## Counter to truck. Returns the load's pose.
func out(t:float) -> Transform3D:
    var turn:=over(t,1.05,2.55)
    var yaw:=PI*(1.+turn) # away from the camera, so the load never hides the work
    var z:=lerpf(-3.45,-3.30,over(t,1.0,1.5))
    z=lerpf(z,TAIL,over(t,2.2,3.15))
    _stand(Vector3(0.,0.,z),yaw)
    var hands:=hero.position+Vector3(sin(yaw),0.,cos(yaw))*ARM
    var y:=lerpf(shelf.origin.y,1.06,over(t,.58,1.0))
    y=lerpf(y,1.47,over(t,2.0,2.75))
    y=lerpf(y,home.origin.y,over(t,3.2,3.72))
    if t>1.05 and t<3.1:y+=.018*absf(sin(t*9.))
    var at:=shelf.origin.lerp(Vector3(hands.x,y,hands.z),over(t,.26,.70))
    at.y=y
    at=at.lerp(home.origin,over(t,3.45,3.95))
    if t<.12:hero.play("idle")
    elif t<1.05:hero.play("heave",.1)
    elif t<3.12:_gait("carry",1.25)
    elif t<3.3:hero.play("hold")
    else:hero.play("set_down",.1)
    hero.mood="Basis" if t<.2 else ("Grit" if t<1.15 else ("Worry" if t<3.7 else "Happy"))
    _grip(at,over(t,.18,.34)*(1.-over(t,3.72,3.95)))
    var spin:=shelf.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.UP,-PI*.5)*shelf.basis.get_rotation_quaternion(),minf(1.,turn*2.))
    spin=spin.slerp(home.basis.get_rotation_quaternion(),maxf(0.,turn*2.-1.))
    # The load rocks a little behind each step.
    var rock:=.030*sin(t*9.)*over(t,1.0,1.4)*(1.-over(t,2.9,3.3))
    return Transform3D(Basis(Vector3.BACK,rock)*Basis(spin),at)

## Truck to table, with a cut on the walk across the lawn.
func inside(t:float,side:float) -> Transform3D:
    if t<CUT:
        var turn:=over(t,1.0,1.9)
        var yaw:=-side*PI*.5*turn
        var from:=Vector3(0.,0.,TAIL)
        from=from.lerp(from+Vector3(-side*1.2,0.,-.5),over(t,1.25,2.6))
        _stand(from,yaw)
        var hands:=from+Vector3(sin(yaw),0.,cos(yaw))*ARM
        var y:=lerpf(home.origin.y,1.47,over(t,.52,.98))
        y=lerpf(y,1.12,over(t,1.35,1.95))
        var at:=home.origin.lerp(Vector3(hands.x,y,hands.z),over(t,.22,.66))
        at.y=y
        if t<1.0:hero.play("heave",.1)
        else:_gait("carry",1.1)
        hero.mood="Grit" if t<1.1 else "Basis"
        _grip(at,over(t,.1,.28))
        var swing:=home.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.UP,yaw)*home.basis.get_rotation_quaternion(),1.)
        return Transform3D(Basis(swing),at)
    # Hall space: the table is ahead along -Z.
    var table:=stage.affine_inverse()*shelf
    var u:=t-CUT
    var walk:=over(u,-.5,1.75)
    var z:=lerpf(table.origin.z+3.3,table.origin.z+ARM,walk)
    var place:=stage*Transform3D(Basis(Vector3.UP,PI),Vector3(table.origin.x,ground,z))
    var y:=lerpf(ground+1.10,table.origin.y+.16,over(u,.9,1.8))
    y=lerpf(y,table.origin.y,over(u,1.95,2.35))
    if u<1.7:y+=.018*absf(sin(t*9.))
    var at:=Vector3(table.origin.x,y,z-ARM)
    var rock:=.032*sin(t*9.)*(1.-over(u,1.5,1.9))
    hero.transform=place
    if u<1.72:_gait("carry",1.3)
    elif u<2.0:hero.play("hold")
    else:hero.play("set_down",.1)
    hero.mood="Worry" if u<2.3 else "Happy"
    var pose:=stage*Transform3D(Basis(Vector3.BACK,rock)*table.basis,at)
    _grip(pose.origin,1.-over(u,2.35,2.6))
    if u>2.75:_step_aside(u-2.75,1)
    return pose

## Out of the photograph, then celebrate. Seconds since the load was let go.
func _step_aside(t:float,joy:int) -> void:
    var table:=stage.affine_inverse()*shelf
    var a:=Vector3(table.origin.x,ground,table.origin.z+ARM)
    var b:=Vector3(table.origin.x+2.55,ground,table.origin.z+.95)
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
    _step_aside(t+DROP-CUT-2.75,joy)
