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
const ARM:=1.35 ## from the courier's feet to the middle of the cake
const TAIL:=-2.70
const OVERHEAD:=1.785 ## from the soles to a load on both palms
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

## Only the cake gets this grip. The board turns and leans independently
## of the walk, so solve in skeleton space after both have been posed.
var grip:=.0
var overhead:=.0
var rim:=.0
var stumble:=.0
var saved:Dictionary[int,Transform3D]={}
const CROWN:=[Vector3(.127,1.897,.02),Vector3(.052,1.888,.188),Vector3(.052,1.887,-.147),
    Vector3(-.234,1.817,.02),Vector3(-.112,1.808,-.151),Vector3(.10,1.765,.33)]

func animate(dt:float,cake:Node3D) -> void:
    var body:Skeleton3D=hero.body
    for id in saved:body.set_bone_pose(id,saved[id])
    saved.clear()
    hero.advance(dt)
    if grip<=.0:return
    var frame:=body.global_transform
    var tray:=frame.affine_inverse()*cake.global_transform
    var normal:=tray.basis.z.cross(tray.basis.x).normalized()
    # The courier ducks under the load. Let the board ride up over the
    # crown of the hat even during the stumble or at the peak of a step.
    if overhead>.0:
        var id:=body.find_bone("Cap")
        var cap:=body.get_bone_global_pose(id)*body.get_bone_global_rest(id).affine_inverse()
        var lift:=.0
        for point:Vector3 in CROWN:
            var gap:=cap*point-tray.origin
            var inside:=1.-smoothstep(.765,1.,gap.slide(normal).length())
            lift=maxf(lift,(normal.dot(gap)+.016)*inside)
        tray.origin+=normal*lift*overhead
        cake.global_position=frame*tray.origin
    for tag in ["_L","_R"]:_steady(body,tag,tray,normal)

## The palms carry the rim when the load is low. As it goes overhead,
## lift the shoulders and roll each hand up on its fingertips.
func _steady(body:Skeleton3D,tag:String,tray:Transform3D,up:Vector3) -> void:
    var centre:=tray.origin
    var side:=-1. if tag=="_L" else 1.
    var shoulder:=body.find_bone("Shoulder"+tag)
    var hand:=body.find_bone("Hand"+tag)
    var fingers:=body.find_bone("Fingers"+tag)
    for id:int in [shoulder,body.find_bone("Elbow"+tag),hand,fingers]:
        saved[id]=body.get_bone_pose(id)
    var start:=body.get_bone_global_pose(shoulder)
    var gap:=up.dot(centre-start.origin)
    var high:=smoothstep(.04,.71,gap)
    var radius:=(start.origin-centre).slide(up).length()
    var pitch:=clampf(.87*atan2(gap,maxf(.085,radius-.668)),.085,1.36)
    pitch=lerpf(pitch,-.35,rim)
    var flat:=(start.origin+Vector3.RIGHT*side*lerpf(.10,.19,high)-centre).slide(up)
    var forward:=Vector3(-side*.84,.0,.54).slide(up).normalized()
    var toward:=(-flat.normalized()).lerp(forward,high*(1.-smoothstep(.32,.68,radius))).normalized()
    var dir:=up*sin(pitch)+toward*cos(pitch)
    var palm:=up*cos(pitch)-toward*sin(pitch)
    var reach:=.661+maxf(.0,.232*cos(pitch)-.033*sin(pitch))
    var height:=.28*sin(pitch)+.045*cos(pitch)-.0035
    if rim>.0:
        # Before there's space beneath the board, pinch the outside of
        # the brass lip. Roll the wrists under it once it clears the table.
        var axis:=tray.basis.inverse()*flat.normalized()
        var edge:=1./Vector2(axis.x/.752,axis.z/.722).length()
        var tip:=.286*cos(pitch)-.016*sin(pitch)
        reach=lerpf(reach,edge+tip-.004,1.-pow(1.-rim,4.))
        height-=rim*.064
    var goal:=centre+flat.limit_length(reach)-up*height
    var stretch:=goal-start.origin
    start.origin+=stretch.normalized()*clampf(stretch.length()-.514,.0,.16)*grip
    body.set_bone_global_pose(shoulder,start)
    hero._solve(tag,goal,grip,true)
    # Reorient the hand from the sculpt's resting axes, preserving the
    # left and right thumbs. The last knuckle straightens against the tray.
    var rest:=Vector3(.70*side,-.71,.03).normalized()
    var inner:=Vector3(-.71*side,-.70,.0).normalized()
    var change:=Basis(dir,palm,dir.cross(palm))*Basis(rest,inner,rest.cross(inner)).transposed()
    var pose:=body.get_bone_global_pose(hand)
    var held:=change*body.get_bone_global_rest(hand).basis
    pose.basis=pose.basis.orthonormalized().slerp(held.orthonormalized(),grip)
    body.set_bone_global_pose(hand,pose)
    var open:=body.get_bone_rest(fingers).basis.get_rotation_quaternion()
    body.set_bone_pose_rotation(fingers,body.get_bone_pose_rotation(fingers).slerp(open,grip))

func _gait(clip:String,speed:float) -> void:
    hero.play(clip,.16,clampf(speed/(Actor.STRIDE*(.72 if clip=="carry" else 1.)),.55,2.1))

## Counter to truck, overhead, so the face and the struggle are always in view.
## Returns the load's pose.
func out(t:float) -> Transform3D:
    var turn:=over(t,1.25,2.15)
    var z:=lerpf(-3.658,-3.20,over(t,.74,1.28))
    z=lerpf(z,TAIL,over(t,1.5,2.75))
    # The turn goes by the camera's side, with a stumble on the way.
    var yaw:=PI*(1.-turn)
    var beat:=(t-1.2)*TAU/.72
    var sway:=sin(beat)*over(t,1.15,1.4)*(1.-over(t,2.6,2.8))
    var trip:=over(t,1.86,2.02)*(1.-over(t,2.06,2.44))
    stumble=trip
    _stand(Vector3(0.,0.,z+sway*.10-trip*.30),yaw)
    var ahead:=Vector3(sin(yaw),0.,cos(yaw))*ARM
    var strain:=over(t,.34,.58)*(1.-over(t,.62,.70))
    var up:=over(t,.60,.93)
    var high:=hero.position+Vector3(0.,OVERHEAD-.06*absf(sway)-.10*trip,sway*-.07)
    var at:=shelf.origin+Vector3(0.,strain*(.04+.010*sin(t*70.)),0.)
    # Off the counter first, then over the head: the board clears the cap.
    at.y=lerpf(at.y,high.y,up)
    at.z=lerpf(at.z,high.z,over(t,.728,1.06))
    var down:=over(t,2.745,3.215)
    var front:=hero.position+ahead
    at.z=lerpf(at.z,front.z,down)
    at.y=lerpf(at.y,1.42,over(t,2.867,3.162))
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
    grip=over(t,.16,.32)*(1.-over(t,3.22,3.40))
    rim=1.-over(t,.68,.813)+over(t,3.22,3.35)
    overhead=over(t,.74,.86)*(1.-over(t,3.055,3.22))
    # The hands turn first and keep the two sugar figures side by side.
    # Square the board with the bed only as the courier sets it down.
    var across:=Quaternion(Vector3.UP,PI*.5)*shelf.basis.get_rotation_quaternion()
    var spin:=shelf.basis.get_rotation_quaternion().slerp(across,over(t,.63,1.33))
    spin=spin.slerp(home.basis.get_rotation_quaternion(),over(t,2.73,3.39))
    # The cake leans late, and the courier runs under it.
    var rock:=(.10*sin(beat-.9)*over(t,1.2,1.5)*(1.-over(t,2.6,2.85))+.15*trip)*(1.-drop)
    return Transform3D(Basis(Vector3.RIGHT,.012*strain*sin(t*62.)-rock)*Basis(spin),at)

## Truck to table, with a cut on the walk across the lawn.
func inside(t:float,side:float) -> Transform3D:
    if t<CUT:
        stumble=.0
        var turn:=over(t,1.05,1.5)
        var yaw:=-side*PI*.5*turn
        var from:=Vector3(0.,0.,TAIL+.045*(1.-over(t,.7,1.08)))
        from=from.lerp(from+Vector3(-side*1.9,0.,-.5),over(t,1.15,2.5))
        var sway:=sin((t-1.)*TAU/.6)*over(t,1.,1.2)
        _stand(from+Vector3(0.,0.,sway*.07),yaw)
        var strain:=over(t,.24,.46)*(1.-over(t,.50,.56))
        var up:=over(t,.50,.84)
        var high:=hero.position+Vector3(0.,OVERHEAD-.06*absf(sway),0.)
        # Up off the bed before it comes back over the tailgate.
        var at:=home.origin+Vector3(0.,strain*(.04+.010*sin(t*70.)),0.)
        at.y=lerpf(at.y,high.y,up)
        at.x=lerpf(at.x,high.x,over(t,.632,.971))
        at.z=lerpf(at.z,high.z,over(t,.632,.971))
        if t<1.12:hero.play("hoist",.1)
        else:hero.play("totter",.1,1.25)
        hero.mood="Grit" if t<.9 else "Worry"
        grip=over(t,.1,.24)
        rim=1.-over(t,.57,.726)
        overhead=over(t,.65,.78)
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
    stumble=trip
    var x:=table.origin.x+sway*.11+trip*.30
    hero.transform=stage*Transform3D(Basis(Vector3.UP,PI),Vector3(x,ground,z))
    var high:=Vector3(x-sway*.05,ground+OVERHEAD-.06*absf(sway)-.09*trip,z)
    var down:=over(u,1.285,1.846)
    var at:=high.lerp(table.origin,down)
    at.y=lerpf(high.y,maxf(table.origin.y+.22,ground+1.2),over(u,1.431,1.80))
    var drop:=clampf((u-1.86)/.17,0.,1.)
    at=at.lerp(table.origin,drop*drop)
    if u<1.46:hero.play("totter",.1,1.1+.35*trip)
    else:hero.play("set_down",.1)
    hero.mood="Gasp" if trip>.25 else ("Worry" if u<1.95 else "Happy")
    var rock:=(.11*sin(beat-.9)*(1.-over(u,1.2,1.5))+.16*trip)*(1.-drop)
    var pose:=stage*Transform3D(Basis(Vector3.BACK,-rock)*table.basis,at)
    grip=1.-over(u,2.05,2.25)
    rim=over(u,1.826,1.974)
    overhead=1.-over(u,1.662,1.84)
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
