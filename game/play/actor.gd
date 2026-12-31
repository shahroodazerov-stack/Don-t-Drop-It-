## A skinned resident: clips on one shared skeleton, face shapes, blinking and
## two-bone reaches. The owner calls advance() once per presented frame.
extends Node3D
const CLIPS:=preload("res://art/10_people/cast/clips.glb")
const WHO:={"courier":preload("res://art/10_people/cast/courier.glb"),"bride":preload("res://art/10_people/cast/bride.glb"),"groom":preload("res://art/10_people/cast/groom.glb"),
    "gran":preload("res://art/10_people/cast/gran.glb"),"guest":preload("res://art/10_people/cast/guest.glb")}
const CROWD:="res://art/10_people/crowd/%s.glb" ## any resident by number, from authoring/crowd.py
const LOOPS:=["idle","walk","carry","hold","worry","cheer","clap","sway","cling","drive",
    "lookout","flag","pump","gasp","laugh","floss","disco","polish","tap","totter"]
const STRIDE:=.84 ## metres per walk cycle, from authoring/puppet_motion.py
const HEIGHT:=1.85
static var library:AnimationLibrary
var who:="" ## a name in WHO or a resident's number
var body:Skeleton3D
var face:MeshInstance3D
var player:AnimationPlayer
var mood:="Basis"
var reaches:={}
var turn:=Vector2.ZERO ## extra head yaw and pitch, radians
var _look:=Vector2.ZERO
var _soft:Node3D ## the figure itself, squashed and tipped about its boots
var _give:=0. ## stretch, positive is taller
var _give_rate:=0.
var _tip:=Vector2.ZERO
var _tip_rate:=Vector2.ZERO
var _was:=Vector3.INF
var _going:=Vector3.ZERO
var _weights:={}
var _bones:={}
var _next_blink:=1.7
var _clock:=0.
var _rng:=RandomNumberGenerator.new()

static func make(name0:="courier",seed0:=1) -> Node3D:
    var actor:=new()
    actor.who=name0
    actor.name=name0.capitalize()
    actor._build(seed0)
    return actor

func _build(seed0:int) -> void:
    _rng.seed=seed0
    _next_blink=_rng.randf_range(.6,3.)
    var source_model:PackedScene=WHO[who] if WHO.has(who) else load(CROWD%who)
    var model:Node3D=source_model.instantiate()
    add_child(model)
    _soft=model
    body=model.find_children("*","Skeleton3D",true,false)[0]
    face=model.find_child("Face",true,false) as MeshInstance3D
    if library==null:
        var source:Node=CLIPS.instantiate()
        library=(source.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer).get_animation_library(&"").duplicate(true)
        for clip in LOOPS:library.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
        source.free()
    player=model.find_child("AnimationPlayer",true,false) as AnimationPlayer
    if player:
        for bank in player.get_animation_library_list():player.remove_animation_library(bank)
    else:
        player=AnimationPlayer.new()
        model.add_child(player)
    player.add_animation_library(&"",library)
    player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
    if face:
        for k in face.mesh.get_blend_shape_count():_weights[str(face.mesh.get_blend_shape_name(k))]=0.
    for k in body.get_bone_count():_bones[body.get_bone_name(k)]=k
    play("idle",0.)
    player.seek(_rng.randf()*2.)
    advance(0.)

func play(clip:String,blend:=.18,speed:=1.) -> void:
    if player.current_animation==clip or player.assigned_animation==clip and clip not in LOOPS:
        player.speed_scale=speed
        return
    # Every change of mind starts with a small dip, like a breath in.
    if blend>0.:_give_rate-=.85
    player.play(clip,blend)
    player.speed_scale=speed

func restart(clip:String,blend:=.12) -> void:
    player.stop(true)
    player.play(clip,blend)
    player.speed_scale=1.

## Put a mitten on a point in this actor's space. weight 0 lets the clip have it back.
func reach(tag:String,point:Vector3,weight:=1.) -> void:
    reaches[tag]=[point,weight]

func advance(dt:float) -> void:
    _clock+=dt
    player.advance(dt)
    if dt>0.:_yield(minf(dt,.05))
    _look=_look.lerp(turn,1.-exp(-9.*dt)) if dt>0. else turn
    if _look.length_squared()>.00001:
        var id:int=_bones.Head
        var pose:=body.get_bone_global_pose(id)
        pose.basis=Basis(Vector3.UP,_look.x)*Basis(Vector3.RIGHT,_look.y)*pose.basis
        body.set_bone_global_pose(id,pose)
    for tag:String in reaches:
        if reaches[tag][1]>.001:_solve(tag,_soft.transform.affine_inverse()*reaches[tag][0],reaches[tag][1])
    _expression(dt)

## Clay gives. The whole figure stretches on the way up, squashes on landing and
## tips against every start and stop, on top of whatever the clip is doing.
func _yield(dt:float) -> void:
    var at:=position
    at.y+=body.get_bone_pose_position(_bones.Hips).y
    if not _was.is_finite():_was=at
    var speed:=(at-_was)/dt
    _was=at
    if speed.length()>9.:speed=_going # put somewhere else, not moved there
    var push:=basis.orthonormalized().inverse()*((speed-_going)/dt)
    _going=_going.lerp(speed,1.-exp(-dt*24.))
    _give_rate+=((clampf(speed.y*.035,-.05,.09)-_give)*330.-_give_rate*13.)*dt
    _give=clampf(_give+_give_rate*dt,-.13,.12)
    _tip_rate+=((Vector2(clampf(push.x,-14.,14.),clampf(push.z,-14.,14.))*.009-_tip)*150.-_tip_rate*10.)*dt
    _tip=(_tip+_tip_rate*dt).limit_length(.22)
    _soft.basis=Basis(Vector3.BACK,_tip.x)*Basis(Vector3.RIGHT,-_tip.y)*Basis.from_scale(Vector3(1.-_give*.5,1.+_give,1.-_give*.5))

func _expression(dt:float) -> void:
    if not face:return
    if _clock>_next_blink+.15:_next_blink=_clock+_rng.randf_range(1.4,4.2)
    var lid:=maxf(0.,1.-absf(_clock-_next_blink-.075)/.075)
    if mood in ["Happy","Cheer","Blink","Grit"]:lid=0.
    for key:String in _weights:
        var goal:=1. if key==mood else 0.
        _weights[key]=lerpf(_weights[key],goal,1.-exp(-22.*dt)) if dt>0. else goal
        var amount:float=_weights[key]
        # Two eye shapes added together would overshoot, so the lid replaces them.
        amount=lerpf(amount,1.,lid) if key=="Blink" else amount*(1.-lid)
        face.set("blend_shapes/"+key,amount)

func _aim(id:int,from:Vector3,to:Vector3) -> void:
    var pose:=body.get_bone_global_pose(id)
    pose.basis=Basis(Quaternion(from.normalized(),to.normalized()))*pose.basis
    body.set_bone_global_pose(id,pose)

func _solve(tag:String,point:Vector3,weight:float) -> void:
    var s:int=_bones["Shoulder"+tag]
    var e:int=_bones["Elbow"+tag]
    var h:int=_bones["Hand"+tag]
    var a:=body.get_bone_global_pose(s).origin
    var b:=body.get_bone_global_pose(e).origin
    var c:=body.get_bone_global_pose(h).origin
    # The palm sits a little past the wrist.
    var goal:=c.lerp(point-(point-a).normalized()*.07,weight)
    var l1:=a.distance_to(b)
    var l2:=b.distance_to(c)
    var way:=goal-a
    var reach0:=clampf(way.length(),absf(l1-l2)+.01,(l1+l2)*.998)
    var dir:=way.normalized()
    var x:=(l1*l1-l2*l2+reach0*reach0)/(2.*reach0)
    var side:=-1. if tag=="_L" else 1.
    var pole:=Vector3(side*.8,-1.,-.35).slide(dir).normalized()
    var joint:=a+dir*x+pole*sqrt(maxf(0.,l1*l1-x*x))
    _aim(s,b-a,joint-a)
    b=body.get_bone_global_pose(e).origin
    c=body.get_bone_global_pose(h).origin
    _aim(e,c-b,a+dir*reach0-b)
