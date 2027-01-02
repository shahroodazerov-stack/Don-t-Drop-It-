## A skinned resident: clips on one shared skeleton, face shapes, blinking and
## two-bone reaches. The owner calls advance() once per presented frame.
extends Node3D
const Spring:=preload("res://play/spring.gd")
const CLIPS:=preload("res://art/10_people/cast/clips.glb")
# Keep the five regulars once they appear. Two only arrive at the far end
# of a route, so loading all their meshes and skin maps on the title hurts
# both phone launch time and the browser's first download.
const WHO:=["courier","bride","groom","gran","guest"]
const CAST:="res://art/10_people/cast/%s.glb"
static var regulars:Dictionary[String,PackedScene]={}
const CROWD:="res://art/10_people/crowd/%s.glb" ## any resident by number, from authoring/crowd.py
const LOOPS:=["idle","walk","carry","hold","worry","cheer","clap","sway","cling","drive",
    "lookout","flag","pump","gasp","laugh","floss","disco","polish","tap","totter"]
const STRIDE:=.84 ## metres per walk cycle, from authoring/puppet_motion.py
const HEIGHT:=1.85
static var library:AnimationLibrary
var who:="" ## a name in WHO or a resident's number
var body:Skeleton3D
var soles:MultiMesh
var hop:=0. ## extra height scripted by a bouncing dock, relative to the deck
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
var _features:=PackedStringArray()
var _weights:=PackedFloat32Array()
var _targets:=PackedFloat32Array()
var _shown:=PackedFloat32Array()
var _last_mood:=""
# Open-eyed expressions for eye contact. The sculpted laugh and big smile
# close the eyelids and are still used for the high points of a celebration.
const EXPRESSIONS:={"Grin":{"Cheer":.62,"Gasp":.38},"Smile":{"Happy":.68,"Wide":.32}}
var _bones:={}
var _next_blink:=1.7
var _clock:=0.
var _rng:=RandomNumberGenerator.new()

static func resident(id:int) -> String:
    match id:
        1065:return "courier"
        1075:return "bride"
        1076:return "groom"
    return str(id)

static func make(name0:="courier",seed0:=1) -> Node3D:
    var actor:=new()
    actor.who=name0
    actor.name=name0.capitalize()
    actor._build(seed0)
    return actor

func _build(seed0:int) -> void:
    _rng.seed=seed0
    _next_blink=_rng.randf_range(.6,3.)
    var source_model:PackedScene
    if who in WHO:
        if not regulars.has(who):regulars[who]=load(CAST%who)
        source_model=regulars[who]
    else:source_model=load(CROWD%who)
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
        var n:=face.get_blend_shape_count()
        for k in n:_features.append(face.mesh.get_blend_shape_name(k))
        _weights.resize(n)
        _targets.resize(n)
        _shown.resize(n)
    for k in body.get_bone_count():_bones[body.get_bone_name(k)]=k
    play("idle",0.)
    player.seek(_rng.randf()*2.)
    advance(0.)

## A pair of footprints follows the ankles and a broader spot softens the
## gap between them. Just for people at the counter. The cast inside the cab,
## distant crowds and the little figures on the cake never pay for these.
func on_foot() -> void:
    if soles or not _bones.has("Foot_L") or not _bones.has("Foot_R"):return
    var plane:=PlaneMesh.new()
    plane.size=Vector2.ONE
    var ink:=ShaderMaterial.new()
    ink.shader=preload("res://play/contact.gdshader")
    ink.set_shader_parameter("strength",1.)
    plane.material=ink
    soles=MultiMesh.new()
    soles.transform_format=MultiMesh.TRANSFORM_3D
    soles.mesh=plane
    soles.use_colors=true
    soles.instance_count=3
    var marks:=MultiMeshInstance3D.new()
    marks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    marks.multimesh=soles
    add_child(marks)
    _footsteps()

func _footsteps() -> void:
    if not is_visible_in_tree():return
    var frame:=global_transform.affine_inverse()*body.global_transform
    var up:=INF
    var middle:=Vector3.ZERO
    for i in 2:
        var foot:=frame*body.get_bone_global_pose(_bones.Foot_L if i==0 else _bones.Foot_R)
        var p:=foot.origin
        var lift:=maxf(.0,p.y-.125+hop)
        up=minf(lift,up)
        p.y=.016-hop
        p.z+=.047
        middle+=p*.5
        var air:=smoothstep(.0,.24,lift)
        var size:=Vector3(.41,1.,.55)*(1.+air*.4)
        _footfall(i,p,size,.58*(1.-air))
    var softness:=smoothstep(.0,1.3,up)
    var span:=Vector3(1.21,1.,.85) if who=="bride" else Vector3(1.03,1.,.72)
    middle.y-=.003
    _footfall(2,middle,span*(1.+softness*.29),lerpf(.27,.092,softness))

func _footfall(i:int,at:Vector3,size:Vector3,opacity:float) -> void:
    soles.set_instance_transform(i,Transform3D(Basis.from_scale(size),at))
    soles.set_instance_color(i,Color(1.,1.,1.,opacity))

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

## Instant retry moves the actor a long way without a walk between shots.
func settle() -> void:
    _was=Vector3.INF
    _going=Vector3.ZERO
    _give=0.
    _give_rate=0.
    _tip=Vector2.ZERO
    _tip_rate=Vector2.ZERO
    turn=Vector2.ZERO
    _look=Vector2.ZERO
    _soft.basis=Basis.IDENTITY

func advance(dt:float) -> void:
    _clock+=dt
    player.advance(dt)
    if dt>0.:_yield(dt)
    _look=_look.lerp(turn,1.-exp(-9.*dt)) if dt>0. else turn
    if _look.length_squared()>.00001:
        var id:int=_bones.Head
        var pose:=body.get_bone_global_pose(id)
        pose.basis=Basis(Vector3.UP,_look.x)*Basis(Vector3.RIGHT,_look.y)*pose.basis
        body.set_bone_global_pose(id,pose)
    for tag:String in reaches:
        if reaches[tag][1]>.001:_solve(tag,_soft.transform.affine_inverse()*reaches[tag][0],reaches[tag][1])
    _expression(dt)
    if soles:_footsteps()

## Clay gives. The whole figure stretches on the way up, squashes on landing and
## tips against every start and stop, on top of whatever the clip is doing.
func _yield(dt:float) -> void:
    var at:=position
    at.y+=body.get_bone_pose_position(_bones.Hips).y
    if not _was.is_finite():_was=at
    var speed:=(at-_was)/dt
    _was=at
    if speed.length()>9.:speed=_going # put somewhere else, not moved there
    var delta:=(speed-_going)*(1.-exp(-dt*24.))
    _going+=delta
    # Acceleration of the filtered motion. Dividing the unfiltered speed
    # error by dt made the same step look more violent on a faster screen.
    var push:=basis.orthonormalized().inverse()*(delta/dt)
    var stretch:=clampf(speed.y*.035,-.05,.09)
    var vertical:=Spring.response(dt,330.,13.)*Vector2(_give-stretch,_give_rate)
    _give=clampf(stretch+vertical.x,-.13,.12)
    _give_rate=vertical.y
    var lean:=Vector2(push.x,push.z).clampf(-5.,5.)*.025
    var spring:=Spring.response(dt,150.,10.)
    var offset:=_tip-lean
    _tip=(lean+spring.x.x*offset+spring.y.x*_tip_rate).limit_length(.22)
    _tip_rate=spring.x.y*offset+spring.y.y*_tip_rate
    _soft.basis=Basis(Vector3.BACK,_tip.x)*Basis(Vector3.RIGHT,-_tip.y)*Basis.from_scale(Vector3(1.-_give*.5,1.+_give,1.-_give*.5))

func _expression(dt:float) -> void:
    if not face:return
    if _clock>_next_blink+.15:_next_blink=_clock+_rng.randf_range(1.4,4.2)
    var lid:=maxf(0.,1.-absf(_clock-_next_blink-.075)/.075)
    if mood in ["Happy","Cheer","Blink","Grit"]:lid=0.
    if _last_mood!=mood:
        _last_mood=mood
        var expression:Dictionary=EXPRESSIONS.get(mood,{})
        for i in _features.size():
            var key:=_features[i]
            _targets[i]=expression.get(key,1. if key==mood else 0.)
    var blend:=1.-exp(-22.*dt) if dt>0. else 1.
    for i in _features.size():
        _weights[i]=lerpf(_weights[i],_targets[i],blend)
        var amount:=_weights[i]
        # Two eye shapes added together would overshoot, so the lid replaces them.
        amount=lerpf(amount,1.,lid) if _features[i]=="Blink" else amount*(1.-lid)
        if absf(_shown[i]-amount)>.0001:
            _shown[i]=amount
            face.set_blend_shape_value(i,amount)

func _aim(id:int,from:Vector3,to:Vector3) -> void:
    var pose:=body.get_bone_global_pose(id)
    pose.basis=Basis(Quaternion(from.normalized(),to.normalized()))*pose.basis
    body.set_bone_global_pose(id,pose)

func _solve(tag:String,point:Vector3,weight:float,wrist:=false) -> void:
    var s:int=_bones["Shoulder"+tag]
    var e:int=_bones["Elbow"+tag]
    var h:int=_bones["Hand"+tag]
    var a:=body.get_bone_global_pose(s).origin
    var b:=body.get_bone_global_pose(e).origin
    var c:=body.get_bone_global_pose(h).origin
    # The palm sits a little past the wrist.
    var goal:=c.lerp(point if wrist else point-(point-a).normalized()*.07,weight)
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
