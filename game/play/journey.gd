## A delivery owns the road, cargo, end stops and simulation. It can be built
## over several frames while the job ticket is on screen. The owner supplies a
## fixed physics tick, a presentation tick and the persistent mixer/profile.
extends Node3D
const Assets:=preload("res://play/assets.gd")
const Board:=preload("res://play/dispatch.gd")
const Profile:=preload("res://play/profile.gd")
const Course:=preload("res://play/course.gd")
const Drive:=preload("res://play/drive.gd")
const Rig:=preload("res://play/rig.gd")
const Weather:=preload("res://play/weather.gd")
const Track:=preload("res://play/roadside.gd")
const Valley:=preload("res://play/valley.gd")
const Dressing:=preload("res://play/dressing.gd")
const Camera:=preload("res://play/camera.gd")
const Sound:=preload("res://play/soundtrack.gd")
const Mixer:=preload("res://audio/mixer.gd")
const Dock:=preload("res://play/dock.gd")
const Accident:=preload("res://play/accident.gd")
const Pad:=preload("res://play/launch_pad.gd")
const Launch:=preload("res://play/liftoff.gd")
const Effects:=preload("res://play/effects.gd")
const Contact:=preload("res://play/contact.gd")
const TwistView:=preload("res://play/twist_view.gd")
const LOADING:=0
const DRIVING:=1
const SPILL:=2
const RECOVER:=3
const PARK:=4
const HANDOFF:=5
const PAID:=6
const OFF:=7
const PICKUP_TIME:=2.81
const DROP_TIME:=2.61
var pickup_time:=PICKUP_TIME
var drop_time:=DROP_TIME
const CRASH_TIME:=2.12
const ROLLOUT:=.69
const AirMail:=preload("res://play/airmail.gd")
const SAMPLE_STEP:=3.
signal event_sent(key:String,data:Variant)
signal changed(state:int)
var job:Dictionary
var spec:Dictionary
var profile:Profile
var d:Drive
var rig:Rig
var route:Course
var road:Track
var sky:Weather
var earth:Valley
var houses:Dressing
const Courier:=preload("res://play/courier.gd")
var courier:Courier
var camera:Camera
var audio:=Sound.new()
var mixer:Mixer
var start:Dock
var end:Dock
var station
var launch:Launch
var contact:Contact
var crash:Accident
var effects:Effects
var twist:TwistView
var rush:=false
var phase:=OFF
var seconds:=.0
var day:=.0
var detail:=1
var started:=false
var hit:=false
var moved:=false
var photo:=false
var visits:=preload("res://play/visits.gd").new()
var reverse:=false
var terminal:=false
var stats:Dictionary={}
var earnings:Dictionary={}
var old_time:=INF
var scored:=false
var progress:=.0
var ready_stage:=0
var drop_from:=Transform3D()
var path:=PackedFloat32Array()
var plane:AirMail
var comparison:=PackedFloat32Array()
var invitation:={}
var race_link:=""
var personal_time:=INF
const Mail:=preload("res://play/race_mail.gd")
var split:=INF
var rival_progress:=-1. ## -1 when there is no visible best to race
var best_progress:=.0
var passed_stamp:=-1
var training:=false
var camera_home:=Transform3D()
var look_at_home:=Vector3.ZERO
var aperture:=.0
# The spill camera is still moving when the shutter can open. Preserve its
# starting point independently of the frame the player wants to photograph.
var photo_return:=Transform3D()
var photo_target:=Vector3.ZERO
var photo_fov:=0.
var _impact:=.0
var _key:=""
var _curtain:=.0
var _idle_time:=.0
var _spark_stage:=0
var _pop:=.0
var _next_notice:=.0
var _assisted:=false
var _drove:=false
var _skipping:=false
var _hold_clock:=.0
var _wind:=.0
## Time runs slower while the load is about to go. Real seconds in, game speed out.
const SLIDE:=.55
var tempo:=1.
var _freeze:=.0
var _sliding:=.0
var _before:=preload("res://play/ride_sample.gd").new()

func pace(dt:float) -> void:
    var goal:=1.
    if phase==DRIVING and started and not d.boosting():
        var l:=d.load_state
        # Only while it is still falling. The moment it turns back, so does time.
        if l.feel and l.sway.dot(l.spin)>0.:
            goal=lerpf(1.,.45,smoothstep(.74,.95,l.sway.length()/Drive.Balance.FALL))
        if twist and not d.twist.leap.is_empty():goal=minf(goal,.72)
    elif phase==PARK and seconds<.16 and twist:goal=.3 # one breath over the line
    elif phase==SPILL and not hit:goal=.6 if _sliding>.0 else .85
    tempo=move_toward(maxf(tempo,.3),goal,dt*5.)
    if _freeze>.0:
        _freeze-=dt
        tempo=.03
    if is_instance_valid(camera):camera.tension=1.-maxf(tempo,.45)
    if mixer:mixer.muffle(1.-tempo if phase in [DRIVING,SPILL] else 0.)
    AudioServer.playback_speed_scale=clampf(tempo,.55,1.)

func _attach(item:Node3D) -> Node3D:
    add_child(item)
    return item

## Reuse the built terrain, village and sky on an immediate rematch. The
## outgoing journey still owns everything that can be picked up, broken
## or driven. It will disappear before this journey enters the tree.
func take_scenery(last) -> void:
    if last.ready_stage<5:return
    route=last.route
    for stamp in route.stamps:stamp.picked=false
    sky=last.sky
    earth=last.earth
    houses=last.houses
    for node:Node3D in [sky,earth,houses]:node.reparent(self,false)
    _reset_scenery()

func _reset_scenery() -> void:
    earth.turnout.reset(houses)
    houses.crowd.reset()
    houses.fair.reset()
    if houses.pigeons:houses.pigeons.reset()
    if courier:courier.reset()
    houses.overhead.reset()
    if houses.banner:houses.banner.reset()
    houses.last_tick=-5.
    houses.guest_time=.0

func ticket(who:Profile,order:Dictionary,parts:Dictionary,sound:Mixer=null) -> void:
    name="Delivery"
    profile=who
    job=order
    spec=parts.duplicate()
    detail=int(profile.prefs.graphics)
    ready_stage=0
    mixer=sound
    old_time=float(profile.scores.get(int(job.key),{}).get("time",INF))
    _key=str(job.key)+"-"+str(parts.truck)+"-"+str(parts.trailer)
    var record=profile.pace.get(_key,[])
    if not rush and record is PackedFloat32Array:comparison=record
    path.append(.0)

func prepare() -> bool:
    var depot:=profile.depot
    match ready_stage:
        0:
            if not route:
                route=Course.new(depot.db,job,spec)
                sky=_attach(Weather.new())
                sky.install(job.zone,job.night,job.rain,detail,false,job.get("hour",&""))
            # The last sample is at the door, often less than 3 m past the
            # previous one. Ignore records left by a longer or shorter course.
            if comparison.size()!=ceili(route.distance/SAMPLE_STEP)+1:
                comparison=PackedFloat32Array()
            if not comparison.is_empty():personal_time=comparison[-1]
            if invitation:
                comparison=Mail.trace(invitation.times,route.distance,SAMPLE_STEP)
            rig=_attach(Rig.new())
            if not rig.build(depot,spec,job.cargo,true):
                push_error("Could not prepare truck for order "+str(job.key))
                return false
            d=Drive.new(route,depot.tune(job,spec),profile.prefs.assist,rig)
            if rush:d.twist.rush=true
            d.induction=profile.medals(0)==0 and job.key==0
            rig.transform=d.frame
            rig.handmade=job.handmade
            rig.night(job.night)
            camera=_attach(Camera.new())
            options()
            camera.current=true
            camera.chase(d,rig,0.,false,true)
        1:
            earth=_attach(Valley.new())
            earth.prepare(route,sky)
            earth.paint()
        2:
            road=_attach(Track.new())
            road.install(d,rig,earth)
        3:
            houses=_attach(Dressing.new())
            houses.install(earth)
        4:
            if houses.banner:houses.banner.dress(profile)
            start=_attach(Dock.new())
            end=_attach(Dock.new())
            if not start.begin(d,rig,false) or not end.begin(d,rig,true):
                push_error("Missing stop on order "+str(job.key))
                return false
            if route.waterfront():end.harbour(earth)
            end.visible=not end.blocks_road() and not end.occludes_chase()
            contact=_attach(Contact.new())
            contact.install(rig,route)
            if detail>0:preload("res://play/vehicle_shade.gd").fit(rig.vehicle,rig.cargo)
            contact.sun_shadows=sky.sun.shadow_enabled
            effects=_attach(Effects.new())
            effects.install(d,rig,camera,detail)
            # A split from a previous delivery must never lock the district's
            # letter. Only a shared race or rush hour skips the handoff.
            var story:bool=job.key>=0 and job.key<56 and not rush and invitation.is_empty()
            if story and houses.fair.act and not profile.has_letter(job.zone):
                courier=_attach(Courier.new())
                courier.install(houses.fair,route)
            if not comparison.is_empty():plane=_attach(AirMail.new())
            if d.twist:
                twist=_attach(TwistView.new())
                twist.install(d,rig,earth,effects,mixer)
            if ResourceLoader.exists("res://play/station_view.gd"):
                station=load("res://play/station_view.gd").new()
            audio.install(mixer,d)
            if houses.springs:audio.waterfall=houses.springs[0].station
            start.sample(.0)
            if start.length()>0.:pickup_time=start.length()
            # Stage actors, camera and scenery before the first visible frame.
            camera.chase(d,rig,0.,false,true)
            sky.tick(.01)
            houses.tick(.01,d.frame.origin)
            houses.scenery.focus(camera.position,camera)
            contact.place(d.s)
            _change(LOADING)
    ready_stage+=1
    if ready_stage==1 and earth:ready_stage=2
    if ready_stage==3 and houses:ready_stage=4
    return true

## The loading card is about to go.
func reveal() -> void:
    _station_view(start,.0)
    houses.scenery.focus(camera.position,camera)

func options() -> void:
    camera.mode=int(profile.prefs.camera)
    camera.comfort=float(profile.prefs.shake)
    sky.configure(profile.prefs.graphics)
    if contact:contact.sun_shadows=sky.sun.shadow_enabled
    sky.env.fog_enabled=profile.prefs.mist
    if d and phase<PARK and not training:d.steering_assist=profile.prefs.assist

func _change(to:int) -> void:
    phase=to
    seconds=.0
    changed.emit(to)

func skip() -> void:
    match phase:
        LOADING:
            start.complete()
            start.visible=not start.blocks_road() and not start.occludes_chase()
            _launch()
        HANDOFF:
            _arrive()
        PARK:
            _park()
        SPILL:
            _fail()
        _:
            return

func _launch() -> void:
    tempo=1.
    _freeze=.0
    _sliding=.0
    _before.active=false
    camera.snap=true
    started=false
    reverse=false
    _change(DRIVING)
    audio.ready()
    _update_rig()
    camera.chase(d,rig,0.,false,true)
    _curtain=.21

func guided_recovery() -> void:
    if phase!=RECOVER:return
    training=true
    d.steering_assist=Drive.TRAINING
    rescue()

func rescue() -> void:
    if phase not in [RECOVER,SPILL,DRIVING]: return
    if twist:
        again()
        return
    if is_instance_valid(crash):
        crash.restore()
        crash.free()
    d.rescue()
    rig.reset_motion()
    _impact=.0
    effects.reset()
    road.reset()
    houses.crowd.reset()
    houses.fair.reset()
    if houses.pigeons:houses.pigeons.reset()
    if courier:courier.reset()
    _launch()
    _events()

## Straight back to the first metre of a handmade job.
func again() -> void:
    if not twist or phase not in [RECOVER,SPILL,DRIVING]:return
    twist.reset()
    d.again()
    rig.reset_motion()
    effects.reset()
    road.reset()
    _reset_scenery()
    passed_stamp=-1
    best_progress=.0
    split=INF
    rival_progress=-1.
    path=PackedFloat32Array([.0])
    progress=.0
    _impact=.0
    _launch()
    _events()

func _lose() -> void:
    _sliding=.0
    d.load_state.squash=.0
    d.load_state.hop=.0
    _update_rig()
    crash=_attach(Accident.new())
    crash.begin(d,rig)
    camera.shake(.57)
    camera_home=camera.transform
    look_at_home=camera.target
    aperture=camera.fov
    hit=false
    seconds=.0
    if phase!=SPILL:_change(SPILL)

func _fail() -> void:
    if twist:
        _sliding=.0
        camera_home=camera.transform
        look_at_home=camera.target
        aperture=camera.fov
        twist.mourn()
        road.step(0.,d.time) # the stamps leave the picture
        if mixer:mixer.play(&"flop",-6.)
        _change(RECOVER)
        return
    if not is_instance_valid(crash):_lose()
    crash.sample(CRASH_TIME)
    if mixer: mixer.play(&"flop",-4.)
    _change(RECOVER)

func _finish() -> void:
    stats=d.result()
    stats["greeting"]=earth.turnout.score
    stats["mail"]=is_instance_valid(courier) and courier.caught
    _update_rig()
    drop_from=d.frame
    if not scored:
        scored=true
        path.append(d.time)
        if d.time<personal_time:profile.pace[_key]=path
        if not rush:race_link=Mail.link(job.key,stats.stars,path,route.distance,SAMPLE_STEP)
        earnings=profile.record(job,stats)
    rig.brake(true)
    for side in [-1.,1.]:
        effects.celebrate(route.at(route.finish-3.,side*2.4)+Vector3.UP,1.33,64)
    _change(PARK)

func _park() -> void:
    d.frame=route.goal_pose
    rig.transform=d.frame
    rig.roll(d.trip,.0,d.time)
    _flourish(.0)
    rig.pose(Vector2.ZERO,Vector2.ZERO,d.time,.0)
    end.joy=clampi(d.twist.left if twist else int(stats.stars),1,3)
    end.show()
    end.sample(.0)
    if end.length()>0.:drop_time=end.length()
    _change(HANDOFF)
    _station_view(end,.0)
    _curtain=.17

func _arrive() -> void:
    end.complete()
    if job.key==55:
        launch=Launch.new()
        launch.install(end.model,effects)
    visits.advertise(self)
    _change(PAID)
    _station_view(end,1.)
    effects.celebrate(end.focus()+Vector3.UP*1.22,.86,43)
    if mixer: mixer.play(&"winner",-5.)
    _spark_stage=0

## Accepting a challenge only opts in to this plane. Leave the player's
## preference for solo trips untouched.
func showing_rival() -> bool:
    return not invitation.is_empty() or profile.prefs.ghost

func _pace_marker() -> void:
    if not plane:return
    if photo or phase!=DRIVING or not showing_rival():
        plane.hide()
        return
    plane.fly(route,rival_progress,d.s,d.time,float(profile.prefs.shake))

const Swallow:=preload("res://play/swallow.gd")
var sitter:Swallow
var picture_side:=0

func invite(framed:bool)->void:
    if not photo or not profile.all_letters():return
    picture_side=(picture_side+1)%3
    if not sitter:
        sitter=Swallow.new()
        add_child(sitter)
        sitter.assemble()
        sitter.rosette()
    sitter.visible=picture_side!=0
    if picture_side:sitter.sit_for_picture(camera,picture_side,framed)

func toggle_photo() -> void:
    if photo:
        visits.leave(self)
        photo=false
        picture_side=0
        if sitter:sitter.hide()
        _pace_marker()
        camera.set_shot(photo_return.origin,photo_target,photo_fov)
        camera.transform=photo_return
        return
    if phase not in [DRIVING,RECOVER,PAID,LOADING,HANDOFF]: return
    photo=true
    _pace_marker()
    photo_return=camera.transform
    photo_target=camera.target
    photo_fov=camera.fov
    var focus:=rig.position+Vector3.UP*rig.height*.48
    var lens:=41.
    if phase in [LOADING,HANDOFF,PAID]:
        # Removing the receipt should centre the group from this same
        # vantage point, including the wide shot inside the wedding tent.
        focus=station.subject if station else camera.target
        lens=camera.fov
    elif phase==RECOVER:focus=twist.focus if twist else crash.focus()
    camera.swivel(focus,camera.position,lens)
    camera.orbit(Vector2.ZERO,0.)

func advance(dt:float,gas:=.0,brake:=.0,stick:=.0,grip:=false,horn:=false,handbrake:=false,back:=false) -> void:
    if phase==OFF or photo: return
    var last:=seconds
    day+=dt
    seconds+=dt
    _curtain=move_toward(_curtain,.0,dt)
    match phase:
        LOADING,HANDOFF:
            var arrival:=phase==HANDOFF
            var stop:=end if arrival else start
            var duration:=drop_time if arrival else pickup_time
            var ratio:=seconds/duration
            for q in [.04,.341,.879]:
                if last<q*duration and seconds>=q*duration: audio.transfer(q,arrival)
            stop.sample(ratio)
            if arrival and stop.porter and last<Dock.Porter.CUT and seconds>=Dock.Porter.CUT:_curtain=.17
            if seconds>=duration: skip()
        DRIVING:
            if not started:
                _idle_time+=dt
                if gas<.05 and brake<.1 and not horn: return
                started=true
            reverse=back or (spec.assist==179 and d.v<-.4)
            _before.record(d)
            d.tick(dt,gas,brake,stick,grip,horn,handbrake)
            if courier:
                var sound:=courier.step(dt,d.s,d.v,day,gas,1. if handbrake else brake)
                if sound!=&"" and mixer:mixer.play(sound,-7.,1.07)
                if courier.caught and not courier.announced and houses.fair.station-d.s<=43.:
                    houses.fair.honk(day,d.s)
                    courier.announced=true
            progress=d.progress()
            _trace()
            _events()
            if twist:twist.step(dt)
            if d.state==Drive.FAILED:
                if d.fell and not twist:_lose()
                else:
                    # Momentum first: brakes locked, load going over, then the drop.
                    hit=false
                    _sliding=SLIDE if not twist else 1.05
                    _change(SPILL)
            elif d.state==Drive.ARRIVED:
                _finish()
            elif is_instance_valid(start) and d.s>route.start+47.:
                start.free()
        SPILL:
            if _sliding>.0:
                _before.record(d)
                d.slide(dt)
                _sliding-=dt
                if twist:
                    twist.step(dt)
                    if _sliding<=.0:_fail()
                elif _sliding<=.0:_lose()
                return
            crash.sample(seconds)
            if not hit and seconds>=crash.impact_time:
                hit=true
                _impact=.46
                _freeze=.075
                if not crash.attached:effects.thud(crash.landing.origin,1.,18)
                audio.impact()
                if not crash.attached: effects.fling(crash.landing.origin,d.job.kind in ["liquid","fish"],23)
                event_sent.emit("impact",null)
            if seconds>=CRASH_TIME: _fail()
        RECOVER:
            if twist:twist.step(dt)
        PARK:
            if seconds>=ROLLOUT: _park()
        PAID:
            if rig.id==381 and mixer and last<Dock.CHIME_AT and seconds>=Dock.CHIME_AT:
                mixer.play(&"chapel",-20.+end.joy*4.)
            if seconds>=1.73 and last<1.73 and mixer and (earnings.opened>=0 or earnings.ending):
                mixer.play(&"unlock",-7.)
            if launch and mixer:
                if last<.31 and seconds>=.31:mixer.play(&"lift",-2.,.79)
                if last<4.295 and seconds>=4.295:mixer.play(&"buckle",-1.,.64)
                if last<Pad.RETURN and seconds>=Pad.RETURN:mixer.play(&"cheer",-5.)
                for mark:float in [Pad.IGNITION-3.,Pad.IGNITION-2.,Pad.IGNITION-1.]:
                    if seconds>=mark and last<mark:mixer.play(&"ping3",-7.,.82+(mark-Pad.IGNITION+3.)*.18)
                if last<Pad.IGNITION-.035 and seconds>=Pad.IGNITION-.035:
                    mixer.play(&"lift_off",-2.)
                    effects.celebrate(end.focus(),2.11,92)
            if launch and seconds>Pad.RETURN and seconds<Pad.RETURN+4. and _spark_stage<floori((seconds-Pad.RETURN+.32)*2.):
                _spark_stage+=1
                var angle:=_spark_stage*2.4
                var pilot:=end.final_pad.pilot
                effects.celebrate(pilot.global_position+Vector3(sin(angle)*1.55,1.64,cos(angle)*1.55),.46,14)
                if mixer and _spark_stage%2:mixer.varied(&"confetti",-12.,.11)

## Invert the recorded split times to show where the previous best would
## be now. A stationary or reversing truck still has a moving rival.
static func pace_at(times:PackedFloat32Array,seconds_elapsed:float,distance:float) -> float:
    if times.size()<2 or distance<=0.:return -1.
    if seconds_elapsed<=times[0]:return 0.
    if seconds_elapsed>=times[-1]:return 1.
    var next:=mini(times.size()-1,times.bsearch(seconds_elapsed,false))
    var a:=(next-1)*SAMPLE_STEP
    var b:=minf(distance,next*SAMPLE_STEP)
    var fraction:=inverse_lerp(times[next-1],times[next],seconds_elapsed)
    return clampf(lerpf(a,b,fraction)/distance,0.,1.)

func _trace() -> void:
    if rush:return
    var along:=clampf(d.s-route.start,0.,route.distance)
    if along>best_progress:
        while along>=SAMPLE_STEP*path.size() and SAMPLE_STEP*path.size()<route.distance:
            path.append(d.time)
        best_progress=along
    if not comparison.is_empty():
        rival_progress=pace_at(comparison,d.time,route.distance) if showing_rival() else -1.
        var index:=mini(comparison.size()-2,int(along/SAMPLE_STEP))
        if index<0: return
        var span:=route.distance-index*SAMPLE_STEP if index==comparison.size()-2 else SAMPLE_STEP
        var t:=clampf((along-index*SAMPLE_STEP)/maxf(.01,span),.0,1.)
        split=d.time-lerpf(comparison[index],comparison[index+1],t)

func _events() -> void:
    for request in d.requests:
        var key:String=request[0]
        var value=request[1]
        audio.event(key,value)
        event_sent.emit(key,value)
        if twist:twist.event(key,value)
        houses.crowd.event(key)
        if key=="horn":houses.fair.honk(day,d.s)
        rig.cue(key)
        match key:
            "lose":
                _freeze=.09
                camera.shake(.5)
                camera.punch=4.
            "catch":camera.punch=4.
            "bust":
                camera.shake(.45)
                _freeze=maxf(_freeze,.06)
            "bank":camera.punch=maxf(camera.punch,1.5+.3*value[1])
            "kick":camera.punch=-3.*value
            "whoosh":
                camera.shake(.24)
                camera.punch=maxf(camera.punch,2.)
            "lap":
                camera.snap=true
                road.reset()
                _curtain=.21
            "coin":camera.punch=maxf(camera.punch,.35)
            "ramp":
                camera.punch=5.
                camera.jolt(1.6)
            "smash":
                camera.shake(.45)
                _freeze=.03
            "boost":
                camera.shake(.4)
                camera.punch=-9.
            "tip":camera.punch=maxf(camera.punch,1.2+value[2]*.7)
            "hay":
                camera.shake(.42)
                _freeze=.035
            "horn":
                if earth.turnout.credit(d.s,day):
                    var spot:=earth.turnout.mark
                    effects.celebrate(spot,.73,26)
                    effects.spark(spot,12)
                    audio.event("greeting",spot)
                    event_sent.emit("greeting",earth.turnout.score)
            "stamp":
                var id:=int(value)
                passed_stamp=id
                var mark:=route.stamps[id]
                effects.spark(route.at(mark.s,mark.x)+Vector3.UP*1.29,21 if mark.gold else 13)
            "land","bump","edge":
                camera.shake(clampf(float(value)*.57,.02,.66))
                camera.jolt(clampf(float(value)*3.4,.1,2.4))
                if key=="land" and float(value)>.12:effects.thud(d.frame.origin,clampf(float(value)*1.6,.3,1.))
            "rut":camera.jolt(float(value)*1.3)
            "saved":
                camera.punch=5.
                if twist and value>1.02:_freeze=.08
                if is_instance_valid(rig.cargo):effects.spark(rig.cargo.global_transform*rig.cargo_center+Vector3.UP*rig.height*.3,16)
            "collision","gate","near":
                camera.shake(.57 if key!="near" else .36)
                if key!="near":_freeze=.05
                if key!="near":
                    effects.fling(d.frame*Vector3(0,.51,rig.front),false)
            "splash":
                effects.fling(d.frame*Vector3(0,.27,rig.front),true,37)
            "spill":
                if effects.cooldown<=.0 and is_instance_valid(rig.cargo):
                    effects.cooldown=.26
                    effects.fling(rig.cargo.global_position+Vector3.UP*(rig.height*.51),true,7)
            "magnet":
                effects.spark(d.frame*Vector3(0,rig.height*.66,rig.rear+.29),7)
    d.requests.clear()

func _update_rig(alpha:=1.) -> void:
    _before.draw(rig,d,alpha)
    if twist and d.twist.kind=="fuse" and d.twist.melt>.6 and is_instance_valid(rig.cargo) and rig.is_ancestor_of(rig.cargo):
        # Apply once to a freshly posed load, preserving its lean and hop.
        rig.cargo.position+=Vector3(sin(rig.elapsed*67.),0.,cos(rig.elapsed*83.))*.02*d.twist.melt
    rig.metal(d.world.metal)

func _flourish(amount:float) -> void:
    var l:=d.load_state
    rig.whip=l.whip*amount
    rig.hop=l.hop*amount
    rig.squash=l.squash*l.give()*amount

func _station_view(stop:Dock,fraction:float) -> void:
    if station:
        station.aim(camera,stop,d,rig,fraction,seconds,camera.comfort)
    else:
        var target:=stop.focus()
        var delta:=Vector3(stop.side()*6.,3.6,-9.)
        camera.set_shot(target+d.frame.basis*delta,target,44.)

func _aftermath() -> void:
    var u:=smoothstep(.0,.8,seconds)
    var away:=twist.focus-d.frame.origin
    var side:=1. if away.dot(d.frame.basis.x)>0. else -1.
    # From across the road and just ahead, so neither the truck nor the bushes get between.
    var s:=d.s+away.dot(route.tangent(d.s))+1.6
    var fixed:bool=route.is_bridge(s) or route.road(s).id in Course.TUNNELS
    var size:float=twist.loose[-1].half.length() if twist.loose else .8
    var room:=route.width(s)+(-1.1 if fixed else -.4)
    var eye:=route.at(s,side*room)
    var gap:=(eye-twist.focus).slide(Vector3.UP).length()
    # Bridges are narrow. Step back along the deck, not through the railing.
    var want:=4.6+size*.9
    if gap<want:eye=route.at(s+sqrt(want*want-gap*gap),side*room)
    eye.y=maxf(twist.focus.y+.8+size*.25,earth.elevation(eye)+.7)
    camera.set_shot(camera_home.origin.lerp(eye,u),look_at_home.lerp(twist.focus,u),lerpf(aperture,46.,u))

func _failure_view() -> void:
    var t:=minf(1.,seconds/1.65) if phase==SPILL else 1.
    var amt:=smoothstep(.0,.93,t)
    var destination:=crash.focus()
    var comfort:=camera.comfort
    var from:=camera_home.origin
    var side:=signf((crash.landing.origin-d.frame.origin).dot(d.frame.basis.x))
    var wing:=Vector3(side*(1.9+rig.width*.63),2.17+rig.height*.36,-maxf(3.45,rig.height*1.06))
    var final_point:=destination+d.frame.basis*wing
    var eye:=from.lerp(final_point,amt*(.59+comfort*.27)*(1.-camera.tunnel*.74))
    eye.y=maxf(eye.y,d.frame.origin.y+1.33)
    var aim:=look_at_home.lerp(destination,smoothstep(.0,.69,t))
    aim.y=maxf(aim.y,d.frame.origin.y+.48)
    var wide:=40.
    if is_instance_valid(crash.hero):
        # Keep the courier's face between the headline and the buttons.
        aim=aim.lerp(crash.hero.position+Vector3.UP*1.15,.5*smoothstep(.35,1.,t))+Vector3.UP*.34*amt
        wide=47.
    var push:=_impact*camera.comfort
    camera.set_shot(eye+Vector3.UP*push*sin(64.*seconds)*.26,aim,lerpf(aperture,wide,amt),sin(76.*seconds)*push*.044)

## Visual work runs once per presented frame even if the player machine had
## to run several simulation ticks to catch up.
## The simulation keeps its own state. alpha only picks the pose that is drawn,
## between the previous tick and the latest one.
func present(dt:float,alpha:=1.) -> void:
    if phase==OFF or photo: return
    if not _before.active or not (phase==DRIVING or _sliding>.0):
        _draw(dt)
        return
    # The camera, wheels and roadside effects share one interpolated root.
    # Snap for teleports and refresh even when a full tick follows a fraction.
    if alpha>=1. or absf(_before.s-d.s)>=1.:
        _draw(dt)
        return
    var s:=d.s
    var x:=d.x
    var trip:=d.trip
    var frame:=d.frame
    alpha=maxf(alpha,.0)
    d.s=lerpf(_before.s,s,alpha)
    d.x=lerpf(_before.x,x,alpha)
    d.trip=lerpf(_before.trip,trip,alpha)
    d.frame=_before.frame.interpolate_with(frame,alpha)
    _draw(dt,alpha)
    d.s=s
    d.x=x
    d.trip=trip
    d.frame=frame

func _draw(dt:float,alpha:=1.) -> void:
    _impact=move_toward(_impact,.0,dt*1.6)
    sky.tick(day,d.progress())
    houses.tick(day,rig.position,d.wind)
    houses.overhead.update(day,d.s)
    if houses.pigeons:houses.pigeons.step(day,d.s,houses.crowd.horn>1.41)
    houses.fair.animate(day,d.s,rig.position)
    houses.bank.update(day,rig.position,d.frame.basis.z,d.v)
    if courier and phase!=DRIVING:courier.hide()
    camera.overhead=houses.overhead.lift_view(d.s)
    for cue in houses.overhead.sounds:
        audio.event(cue[0],cue[1])
    houses.overhead.sounds.clear()
    match phase:
        LOADING,HANDOFF:
            var pickup:=phase==LOADING
            _station_view(start if pickup else end,seconds/(pickup_time if pickup else drop_time))
            camera.position.y+=_impact*camera.comfort*sin(64.*seconds)*.16
        DRIVING:
            _update_rig(alpha)
            road.step(dt,rig.elapsed)
            for evt in road.events:
                audio.event(evt[0],evt[1])
                event_sent.emit(evt[0],evt[1])
            road.events.clear()
            audio.road(dt)
            camera.chase(d,rig,dt,reverse)
            if houses.fair.answer(day):audio.reply(camera.position,houses.fair.position+Vector3.UP*3.4)
            else:audio.passing(houses,camera.position)
            if courier:courier.follow(camera,camera.comfort)
        SPILL,RECOVER:
            if _sliding>.0:
                _update_rig(alpha)
                camera.chase(d,rig,dt)
            elif twist:_aftermath()
            else:_failure_view()
        PARK:
            var u:=smoothstep(.0,ROLLOUT,seconds)
            rig.transform=drop_from.interpolate_with(route.goal_pose,u)
            rig.roll(d.trip,d.steering*(1.-u),d.time+seconds,d.bounce*(1.-u),d.pitch*(1.-u),d.lean*(1.-u),d.tractor_angle*(1.-u))
            _flourish(1.-u)
            rig.pose(d.load_state.sway*(1.-u),d.load_state.wave*(1.-u),d.time+seconds,.0)
            camera.chase(d,rig,dt)
        PAID:
            end.settled(seconds,camera.comfort)
            _station_view(end,1.)
            if launch:
                launch.step(seconds,dt)
                camera.position+=Vector3(cos(71.*seconds),sin(64.*seconds),.0)*launch.light_shake*camera.comfort
    for stop in [start,end]:
        if is_instance_valid(stop) and stop.visible:
            stop.animate(dt)
            if stop.thump>0.:
                _impact=.42*stop.thump
                if stop.thump_low:effects.thud(stop.item.global_transform*stop._base,stop.thump*.7,10)
                audio.event("land",stop.thump*.8)
                stop.thump=0.
    if phase in [DRIVING,SPILL,RECOVER]:
        houses.crowd.step(dt,d,rig.position)
        if houses.crowd.roar:
            houses.crowd.roar=false
            if mixer:mixer.varied(&"cheer",-15.,.12)
    _pace_marker()
    if twist:twist.draw(dt,phase==DRIVING)
    var alarm:=1. if phase in [SPILL,RECOVER] else .0
    if phase==DRIVING:alarm=lerpf(_before.risk,d.load_state.risk,alpha)
    elif phase==LOADING and start.porter:alarm=start.porter.stumble
    elif phase==HANDOFF and end.porter:alarm=end.porter.stumble
    rig.animate(dt,alarm,d)
    if is_instance_valid(crash):crash.animate(dt)
    if rig.courier and is_instance_valid(rig.courier.actor):
        # One courier. Never in the cab and on foot at once.
        var stop:=start if phase==LOADING else end
        var walking:=phase in [LOADING,HANDOFF,PAID] and is_instance_valid(stop) and (stop.porter!=null or stop.greeters!=null)
        rig.courier.actor.visible=not walking and not (is_instance_valid(crash) and is_instance_valid(crash.hero)) and not (twist and is_instance_valid(twist.hero))
    # On a long truck the reward is filmed from behind the finish banner.
    if houses.banner:
        houses.banner.visible=not (phase==PAID or phase==HANDOFF and (end.toss or seconds>=Dock.Porter.CUT))
        if phase==DRIVING or phase==PARK:
            houses.banner.play(d.s,day,rig,camera.position,houses.crowd.horn)
    houses.scenery.focus(camera.position,camera)
    contact.place(d.s,lerpf(_before.lift,d.lift,alpha),not job.night)
    effects.tick(dt)

func veil() -> float:
    if phase==OFF: return 1.
    var q:=smoothstep(.0,.21,_curtain)
    if phase==LOADING: q=maxf(q,smoothstep(pickup_time-.159,pickup_time,seconds))
    if launch and phase==PAID:
        var cut:=seconds-Pad.RETURN
        q=maxf(q,1.-smoothstep(.0,.37,absf(cut)))
    if phase==PARK: q=maxf(q,smoothstep(ROLLOUT-.173,ROLLOUT,seconds))
    return q

func _exit_tree() -> void:
    AudioServer.playback_speed_scale=1.
    if mixer:
        mixer.muffle(0.)
        mixer.park()
