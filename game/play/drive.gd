## The deterministic part of a delivery. No scene nodes and no input polling.
## Coordinates are Frenet distance and offset on the surveyed road strip.
## Velocity and yaw change with the engine, wheel angle, camber and tyre grip.
extends RefCounted
const Course := preload("res://play/course.gd")
const Encounter := preload("res://play/encounters.gd")
const Balance := preload("res://play/balance.gd")
const Twist := preload("res://play/twist.gd")

const RUNNING := 0
const FAILED := 1
const ARRIVED := 2
const ESCORT := 3
const TRAINING := 0
const CLASSIC := 1
const MANUAL := 2
const GRAVITY := 15.25 ## metres per second squared
const BRAKE_TAP := .26 ## seconds to release the brake for a slide
const SLIDE_RADIUS := 32. ## metres, before camber, grip and steering assist
## Dips in each kind of road: metres apart and how hard they knock the springs. They
## rock the body, make the load hop and buzz the phone, but never tip or damage a load.
const RUTS := {&"gravel":[7.,.26], &"cobbles":[4.2,.2], &"planks":[3.4,.16], &"blacktop":[13.,.13], &"ice":[17.,.1]}
var route: Course
var world: Encounter
var load_state: Balance
var setup: Dictionary
var tune: Dictionary
var job: Dictionary
var state := RUNNING
var s := 0.
var x := 0.
var v := 0.
var yaw := 0.
var yaw_speed := 0.
var side_speed := 0.
var trip := 0.
var time := 0.
var steering := .0
var input_axis := .0
var throttle := .0
var braking := false
var tire_slip := .0
var speed_limit := 17.
var lateral := .0
var longitudinal := .0
var airborne := false
var jumping := false ## a launch or a high crest, beyond a momentary hop
var ride_y := .0
var bump := .0
var lift := .0
var spring := .0
var zrate := .0
var pitch := .0
var lean := .0
var slope := .0
var camber := .0
var bounce := .0
var pitch_rate := .0
var lean_rate := .0
var skidding := false
var thump := .0
var tractor_angle := .0
var trailer_pitch := .0
## Radians the tail hangs out in a fast bend. Looks only, the line is unchanged.
var drift := .0
## Which way the player is holding a slide: tap the brake while turning, straighten up to stop.
var sliding := .0
var slide_exit := false ## wheel released or countersteered on this tick
var brake_hold := .0 ## how long the driver has pressed the brake during this turn
var yaw_goal := .0
var height_front := .0
var height_back := .0
var true_y := .0
var air_time := .0
var was_bump := .0
var impact := .0
var bump_hz := 0.
var wind := 0.
var surface := &"gravel"
var terrain := ""
var offroad := false
var edge_time := 0.
var brake_wait := 0.
var danger_at := INF
var left_bound := -2.
var right_bound := 2.
var idling := .0
var clean := true
var first_checkpoint := false
var fell := false
var chain := 0
var picked := 0
var chain_peak := 0
var last_stamp := -1
var total_damage := 0.
var recovered := 0
var used := 0
var rewind_at := .0
var checkpoint := .0
var saved_hp := 1.
var saved_thermal := 0.
var last_touch := -4.
var lost_at := 0.
var last_honk := -4.
var handmade := false
## The one rule that makes a handmade job its own game. Null on every other job.
var twist: Twist
var quarry_assist := false
var wheel := 0.
var steering_assist := CLASSIC:
    set(value):
        steering_assist=clampi(value,TRAINING,MANUAL)
        if load_state:load_state.assist=steering_assist
var requests: Array = []
var hint: Dictionary = {}
var axles := Vector3(1.304, -1.256,.821)
var width := 2.31
var nose := 2.28
var tail := -2.31
var distance_moved := 0.
var low_gear := false
var brake_latch := false
var on_road := true
var grace := 0.
var frame := Transform3D()
var delta_s := 0.
var expected_metal := 0
var scrape_at := -7.
var race_mode := false
var target := 0.
var safety := 0.
var induction := false
var pacer := 1.0
var overspeed := false
var hint_limit := 15.
var _guidance_s := -100.
var checkpoint_stamp := 0
var save_slot := -1
var boost := .0

func _init(course: Course, stats: Dictionary, ease := CLASSIC, vehicle: Node3D = null) -> void:
    route = course
    job = course.job
    setup = course.config
    # The fountain and the mechanical bull take the tipper over the
    # longest twisting freight roads. Keep its other loads at full lock.
    quarry_assist=setup.truck==23 and job.cargo in [328,376]
    tune = stats
    handmade = job.get("handmade",false)
    steering_assist = ease
    world = Encounter.new(route)
    load_state = Balance.new(job,tune,route.par,steering_assist)
    speed_limit = tune.speed*(1.1 if job.get("twist","") else 1.)
    width = tune.width
    nose = float(tune.long)*.49
    tail = -float(tune.long)*.51
    if vehicle:
        axles = Vector3(vehicle.axle_front,vehicle.axle_back,vehicle.track)
        nose = vehicle.front
        tail = vehicle.rear
        width = vehicle.width
    else:
        var r: Dictionary = route.db.assets[setup.truck]
        if r.anchors.has("Axle_L1") and r.anchors.has("Axle_L2"):
            axles = Vector3(r.anchors.Axle_L1[2],r.anchors.get("Axle_L3",r.anchors.Axle_L2)[2],absf(r.anchors.Axle_L1[0]))
        nose = r.maximum[2]
        tail = r.minimum[2]
        if setup.trailer: tail -= float(route.db.assets[setup.trailer].size[2])
    expected_metal = mini(6,world.tools)
    s = course.start
    checkpoint = s
    target = course.finish
    if job.get("twist",""): twist = Twist.new(self)
    if twist and twist.kind=="salvage":expected_metal=twist.errand.due
    terrain = route.road(s).surface
    surface = route.road(s).voice
    _pose(1./60.,true)

func emit(key: String, data = null) -> void:
    requests.append([key,data])

func progress() -> float:
    return clampf((s-route.start)/route.distance,0.,1.)

func time_left() -> float: return route.par-time

func tick(dt: float, gas: float, foot: float, steer: float, grip := false, horn := false, handbrake := false) -> void:
    if state != RUNNING: return
    time += dt
    grace = maxf(.0,grace-dt)
    world.advance(dt,s,v)
    wind = world.crosswind(s,time)
    if twist and twist.milk:twist.milk.input(twist,horn)
    if twist and twist.errand:
        twist.errand.input(horn)
        wind+=twist.errand.wind()
    brake_wait = maxf(.0,brake_wait-dt)
    if horn and time-last_honk>.59 and (not twist or not twist.errand or not twist.errand.in_use() or twist.errand.sounding):
        emit("horn")
        load_state.horn()
        if twist: twist.horn()
        last_honk = time
    input_axis = clampf(steer,-1.,1.)
    var prior := route.road(s)
    terrain = prior.surface
    surface = prior.voice
    var area := route.width(s)
    offroad = absf(x) > area-.5*width+.16
    apparent_grip(prior)
    var prior_v := v
    var prior_s := s
    if twist:
        if twist.kind=="roost":twist.errand.roost.pedal(self,foot,handbrake)
        twist.button(grip)
        grip = false
        var feet := twist.pedals(gas,foot)
        gas = feet.x
        foot = feet.y
        # Runaway trucks have no brakes, including the keyboard handbrake.
        if twist.kind=="piano":handbrake=false
    throttle = clampf(gas,0.,1.)
    if absf(s-_guidance_s)>.416:
        _guidance_s=s
        hint_limit=route.brake_hint(s)
        if handmade: hint_limit*=.88
        # The quarry bed leaves less room to straighten out after the bend.
        if quarry_assist and steering_assist==CLASSIC:hint_limit*=.90
    overspeed=v>hint_limit+.72 and v>5.
    var aid := assisted_speed()
    pacer=lerpf(pacer,clampf(.62+(aid-v)*.66,.0,1.),1.-exp(-9.9*dt))
    var control := clampf(foot,0.,1.)
    # Only the driver can start a slide. Assist may apply more brake below.
    _slide(control,dt,handbrake)
    if aid<80. and throttle>0.:
        control=maxf(control,clampf((v-aid-.39)*.315,0.,.8))
        throttle*=pacer
    _acceleration(dt,control,handbrake)
    _turn(dt,grip)
    if state!=RUNNING: return
    if twist and twist.kind=="premiere":twist.errand.race.advance(self,prior_s,dt)
    delta_s = s-prior_s
    distance_moved += absf(v)*dt
    trip += v*dt
    longitudinal = lerpf(longitudinal,clampf((v-prior_v)/dt,-9.,9.),1.-exp(-14.*dt))
    _pose(dt,false)
    _encounters(dt,prior_s)
    if state != RUNNING: return
    var arc := load_state
    var before := arc.health
    arc.thump = thump
    arc.helm = input_axis
    arc.update(dt,lateral,longitudinal,impact,absf(v),terrain,grip,camber,slope,wind)
    total_damage += before-arc.health
    for e in arc.events: requests.append(e)
    arc.events.clear()
    if twist:
        twist.step(dt)
        if state != RUNNING: return
    if arc.lost:
        fail(arc.broken)
        return
    if not twist and progress()>.48 and not first_checkpoint and not (route.is_bridge(s) or route.road(s).id in Course.TUNNELS or route.road(s).id in Course.WAIT) and world.approaching(s,6.).is_empty():
        first_checkpoint = true
        checkpoint = s
        checkpoint_stamp = picked
        saved_hp = maxf(.72,arc.health)
        saved_thermal = arc.heat
        emit("checkpoint")
    if s>=route.finish and twist and twist.rush:
        loop_back()
        return
    if s>=route.finish and not fell:
        # A rolling delivery is accepted in the flag lane. High speed cuts the score.
        if v>12. and not race_mode and not twist:
            arc.damage((v-12.)*.016,"hurt")
        if arc.lost:
            fail(arc.broken)
            return
        if twist: twist.arrive()
        state = ARRIVED
        emit("arrived",result())

## Training limits throttle before sharp corners. The player still chooses
## their line, brakes for road users and manages a wobbly or fragile load.
## A first-time courier gets one guided stretch on the introductory road.
func assisted_speed() -> float:
    if race_mode or steering_assist==MANUAL: return 99.
    # Handmade jobs let the player overcook a bend. Training only trims the top.
    var early:bool = steering_assist==CLASSIC and induction and job.key==0
    var handoff:=115. if early else 86.
    if handmade and not (induction and s-route.start<handoff): return 12.9 if steering_assist==TRAINING else 99.
    if steering_assist==CLASSIC and not early: return 99.
    var recommended := clampf(hint_limit,5.6,14.6)
    if early:
        # Feed the accelerator back in after the first jump, over the
        # length of the straight instead of all at once at the landing.
        var fraction := smoothstep(78.,handoff,s-route.start)
        recommended=lerpf(minf(11.9,recommended*.91),speed_limit+1.,fraction)
        return recommended
    if job.kind in ["bear","live","quiet"]: recommended=minf(recommended,8.98)
    if job.kind in ["cake","fish","liquid","glass","stack","gust"]: recommended=minf(recommended,11.83)
    if danger_at<42. and hint.get("kind","") not in ["traffic","wind"]:
        recommended=minf(recommended,maxf(.0,sqrt(maxf(.0,danger_at-1.86)*7.1)))
    return minf(recommended,clampf(hint_limit*.91,5.8,14.))

func apparent_grip(part:Dictionary) -> void:
    var base := float(tune.grip)
    if job.rain: base *= .9
    match terrain:
        "packed_snow": base *= .81
        "ice": base *= .64
        "mud": base *= .74
        "sand": base *= .85
        "wood","timber": base *= .94
    if offroad: base *= .72
    if setup.truck==24: base = 1.18
    if boosting(): base = 1.48
    tire_slip = clampf(base,.53,1.48)
    left_bound = -route.width(s)+width*.46
    right_bound = -left_bound
    if part.id in Course.TUNNELS: right_bound -= .035

func boosting() -> bool:
    return twist and twist.boost>0.

func _acceleration(dt:float, stop:float, park:bool) -> void:
    var power := float(tune.accel)*(1.32 if twist else 1.)
    var accel := .0
    var rolling := .98 + .006*absf(v)*absf(v)
    if offroad: rolling+=2.65
    if terrain in ["sand","mud","packed_snow"] and setup.truck not in [7,8,15,16,17,24]: rolling+=.55
    if airborne:
        accel = -.19
    elif stop>.08 and not park:
        if v>.1:
            accel = -float(tune.brakes)*stop*tire_slip - .33
            if v + accel*dt <=.1:
                v = .0
                accel=.0
                brake_wait=.42
        elif throttle < .1 and brake_wait<=.0:
            accel = -3.6*stop
    elif park:
        v = move_toward(v,0.,dt*10.6)
    elif throttle>.01:
        var pull := 1.-.45*pow(maxf(.0,v/speed_limit),2.)
        accel = throttle*power*pull - .19*rolling if v>=0. else 7.7
        if v>speed_limit*.9 and not boosting():
            accel -= 2.*smoothstep(speed_limit*.9,speed_limit*1.03,v)
    else:
        v = move_toward(v,0.,rolling*dt)
    if absf(v)>.22 and not airborne and not park:
        accel -= slope*6.7*float(tune.torque)
        if offroad: accel -= minf(2.65,maxf(.0,absf(v)-2.1)*.56)*signf(v)
    if setup.truck==24: accel *= 1.17
    if grip_requested(): accel -= maxf(v-8.9,0.)*.44
    if twist and not airborne: accel += twist.push()
    if absf(v)<.16 and not throttle and not stop: v=.0
    v = clampf(v+accel*dt,-4.1,maxf(speed_limit*(1.38 if boosting() else 1.07),v-12.*dt))
    low_gear = v<-.1
    braking = park or stop>.08 or (v<-.36 and throttle>.1)
    idling = idling+dt if absf(v)<.08 else 0.

func grip_requested() -> bool:
    return load_state.holding and v>9.

## The brake always bites. Lifting quickly in a turn lets the tail step out
## until the driver releases the steering. A longer press is simply a stop.
func _slide(foot:float,dt:float,park:bool) -> void:
    slide_exit=false
    if not twist or route.wide or tune.articulated or airborne or park or v<6.:
        sliding=0.
        brake_hold=0.
    elif foot>.3:
        sliding=0.
        # A press that started on the straight is a stop, too.
        brake_hold=brake_hold+dt if absf(input_axis)>.5 else BRAKE_TAP+dt
    elif brake_hold:
        if brake_hold<=BRAKE_TAP and absf(input_axis)>.5 and v>8.:
            sliding=signf(input_axis)
        brake_hold=0.
    elif sliding and input_axis*sliding<.3:
        sliding=0.
        slide_exit=true

func _turn(dt:float,grip:bool) -> void:
    var road_turn := route.bend(s,clampf(1.98+absf(v)*.119,2.,4.2))
    var wheelbase := maxf(axles.x-axles.y,1.25)
    var assist := float([.995,.76,.0][steering_assist])
    var response := float([.53,.75,1.][steering_assist])
    var speed := absf(v)
    var softness := clampf((.52-speed*.019),.225,.52)
    var max_turn := minf(softness*2.66/wheelbase,.46)
    var command := input_axis*response
    # As the tail catches, the wheels straighten and respond to countersteer.
    var catching:bool=slide_exit or (twist and twist.kick>0. and input_axis*yaw<=0.)
    if not route.wide and setup.truck!=22:
        # The wheel takes a moment to turn, eases out of centre and gives less lock
        # at speed. A tap nudges, a hold commits, and neither can jerk the load.
        # Wide freight and the lowboy need their full lock at once.
        assist = float([.80,.55,.0][steering_assist])
        # Handmade roads are yours to steer. The help only takes the edge off.
        if twist: assist = float([.72,.42,.0][steering_assist])
        if boosting() and steering_assist!=MANUAL: assist = .92
        var rate := 9. if input_axis*wheel<=0. or absf(input_axis)<absf(wheel) else 4.6
        if catching:rate*=1.5
        wheel = move_toward(wheel,input_axis,dt*rate)
        command = wheel*(.55+.45*absf(wheel))
        # The front tyres bite on entry. The rear swings out, then the truck
        # settles into a broad arc a driver can hold with the wheel hard over.
        var lateral_grip:=7.4
        if sliding:
            var arc:=clampf(speed*speed/SLIDE_RADIUS,2.4,7.6)
            lateral_grip=lerpf(9.2,arc,smoothstep(.0,.48,twist.slide))
        max_turn = minf(max_turn,atan(wheelbase*lateral_grip/maxf(9.,speed*speed)))
    if steering_assist == TRAINING:
        if setup.truck==22 and twist and twist.kind=="flurry":
            # The lowboy needs its Classic steering lock to rock the globe
            # across the centre line. Keep the stronger lane guidance.
            command=input_axis*.75
        else:
            max_turn *= .86
    # At speed, soften the wheel slightly. Apply extra damping only if
    # the driver is still steering towards the verge as it approaches.
    if quarry_assist and steering_assist==CLASSIC and not sliding:
        var outward:=x+sin(yaw)*v*.28
        var edge:=smoothstep(.35,.92,absf(outward)/maxf(.8,route.width(s)-width*.5))
        var relief:=.25*edge if outward*input_axis>.0 else .0
        command*=lerpf(1.,.93*(1.-relief),smoothstep(4.,9.,v))
    var desired := atan(road_turn*wheelbase)*assist + max_turn*command
    if steering_assist!=MANUAL:
        # Hold a gentle line when the steering is released. The input still
        # moves the truck between both lanes, including against the road camber.
        var tracking := -.18*x - .97*yaw*signf(v)
        desired += tracking*assist*clampf(5.4/(speed+1.),.31,.96)*(.45 if twist else 1.)
    if grip and load_state.brace>0.:
        desired = lerpf(desired,steering,.16)
    var damp := maxf(.28,tire_slip)
    var speed_scale := smoothstep(.0,3.,speed)
    var steering_dt:=dt*(1.45 if catching else 1.)
    steering = lerpf(steering,clampf(desired,-.77,.77),1.-exp(-steering_dt*(9.5+2.9*damp)))
    var request := v*tan(steering)/wheelbase
    var max_yaw := minf(1.48, (13.2*damp+1.82)/maxf(2.5,speed))
    var limited := clampf(request,-max_yaw,max_yaw)
    yaw_speed = lerpf(yaw_speed, limited,1.-exp(-steering_dt*(7.8*damp+2.3)))
    # A wheel turned above the road changes the attitude of the truck.
    # The centre of gravity keeps going where it was headed at takeoff.
    var world_turn:=0. if jumping else yaw_speed
    var measured := v*world_turn
    lateral = lerpf(lateral,measured,1.-exp(-13.*dt))
    var force := (wind - camber*2.65)*speed_scale
    var slide := (measured-request*v)*.073
    if airborne: slide=0.
    if jumping:
        drift=lerpf(drift,clampf(yaw_speed*.42,-.36,.36),1.-exp(-dt*2.4))
    elif twist:
        # The tail steps out when the truck is thrown at a bend, and catches again.
        var loose := smoothstep(5.2,10.,absf(measured))*signf(measured)*(0. if airborne else .3)
        if sliding: loose = .47*sliding
        drift = lerpf(drift,loose,1.-exp(-dt*(5. if absf(loose)>absf(drift) else 7.5)))
    if jumping:side_speed+=wind*dt*.33
    else:side_speed=lerpf(side_speed,force*.33+slide,1.-exp(-dt*5.5*damp))
    var ds := v*cos(yaw)/maxf(.58,1.-x*road_turn)
    var change := (world_turn-ds*road_turn)*dt
    yaw = clampf(yaw+change,-1.135,1.135)
    if speed<.42 and steering_assist != MANUAL: yaw=move_toward(yaw,0.,dt*.14)
    var dx := v*sin(yaw)+side_speed
    x += dx*dt
    s = clampf(s+ds*dt,route.start-9.,route.finish+2.)
    if s<=route.start-8.99 and v<.0: v=.0
    if tune.articulated:
        var link_length := (10.2 if setup.trailer==90 else (2.35 if setup.truck==10 else 3.22))
        tractor_angle = clampf(tractor_angle + (yaw_speed-v*sin(tractor_angle)/link_length)*dt,-.72,.72)
    var safe := maxf(.35,route.width(s)-width*.48)
    var rim := absf(x)-safe
    var section := route.road(s)
    var abyss = route.is_bridge(s) or section.id in [644,645]
    var limit = safe+(.14 if abyss else .67)
    var barrier = section.id in Course.TUNNELS or (abyss and section.id not in [644,645,1254,651,653,657])
    if barrier: limit = safe+.064
    elif not route.wide:
        # Fences stand .97 m off the road. The bumper corners must stay inside them.
        limit = minf(limit,route.width(s)+.9-width*.5-absf(sin(yaw))*nose)
    if rim > .0: edge_time+=dt
    else: edge_time = .0
    if absf(x)>limit:
        if absf(dx)>4.78 and abyss and not barrier and speed>7. and steering_assist>0 and grace<=0.:
            fail("Off the edge",true)
            return
        if time-last_touch>.59 and grace<=0.:
            var severity := clampf(absf(dx)*.092+.012*speed,.022,.91)
            load_state.hit(severity,-signf(x),"edge")
            emit("edge",severity)
            clean = false
            last_touch = time
            v *= 1.-.27*severity
        x = signf(x)*(limit-.02)
        if yaw*signf(v)*x>0.: yaw *= -.17
        side_speed = -signf(x)*.63
        yaw_speed *= .52
        if steering_assist != MANUAL and edge_time>.32:
            yaw = -signf(x)*.13*signf(v)
        if absf(v)>11. and not barrier and grace<=0.:
            load_state.damage(.14*dt,"hurt")

func launch(impulse:float,lane:float) -> void:
    # Align a guided driver at the springboard. Once the wheels leave it,
    # the truck follows one clean arc, even if the driver turns in mid-air.
    if steering_assist!=MANUAL:
        var flight:=2.*impulse/GRAVITY
        var aim:=route.at(s+maxf(5.,v*flight),lane*.55)-route.at(s,x)
        var line:=route.tangent(s,2.)
        var target_angle:=Vector2(line.x,line.z).angle_to(Vector2(aim.x,aim.z))
        var guide:=.93 if steering_assist==TRAINING else .62
        var turn:=clampf((target_angle-yaw)*guide,-.21,.21)
        yaw+=turn
        drift-=turn
    airborne=true
    jumping=true
    air_time=0.
    zrate+=impulse

func _pose(dt: float, reset: bool) -> void:
    var a := s+axles.x*cos(yaw)
    var b := s+axles.y*cos(yaw)
    var x1 := x+axles.x*sin(yaw)
    var x2 := x+axles.y*sin(yaw)
    var fl := route.height(a,x1-axles.z)
    var fr := route.height(a,x1+axles.z)
    var bl := route.height(b,x2-axles.z)
    var br := route.height(b,x2+axles.z)
    height_front = .5*(fl+fr)
    height_back = .5*(bl+br)
    var center := lerpf(height_back,height_front,inverse_lerp(axles.y,axles.x,.0))
    var incline := (height_front-height_back)/maxf(.75,a-b)
    slope = incline
    camber = (fl+bl-fr-br)/maxf(1.,4.*axles.z)
    var old_y := true_y
    true_y=center
    impact = .0
    lift = .0
    if reset:
        ride_y = center
        zrate = 0.
        spring = 0.
        bounce = 0.
        lean = 0.
        pitch = 0.
        lean_rate = 0.
        pitch_rate = 0.
        airborne = false
        jumping = false
        air_time = 0.
        old_y = center
    var ground_rate := clampf((center-old_y)/dt,-6.,6.)
    if not airborne:
        var departure := zrate-ground_rate
        if departure>1.5 and v>7.2 and slope<.3 and setup.truck!=24:
            airborne = true
            air_time = 0.
        else:
            var diff := ground_rate-zrate
            var hard := maxf(0.,absf(diff)-.31)
            impact = minf(.49,hard*.085)
            zrate = lerpf(zrate,ground_rate,1.-exp(-dt*36.))
            ride_y = center
    if airborne:
        zrate -= dt*GRAVITY
        ride_y += zrate*dt
        lift = maxf(0.,ride_y-center)
        air_time += dt
        if lift>.25 and twist and not tune.articulated and not setup.trailer:jumping=true
        if ride_y<=center:
            var closing:=maxf(.0,ground_rate-zrate)
            impact=minf(.95,closing*.117)
            if jumping:
                # The tyres catch in the direction the chassis is pointing.
                # More compression gives them more grip. Transfer the twist
                # into the path without snapping the truck's visible heading.
                var grip_angle:=atan(.44*closing*tire_slip/maxf(2.,absf(v)))
                var catch_angle:=clampf(drift*.72,-grip_angle,grip_angle)
                var caught_yaw:=clampf(yaw+catch_angle,-1.135,1.135)
                drift-=caught_yaw-yaw
                yaw=caught_yaw
            if air_time>.088: emit("land",impact)
            airborne=false
            jumping=false
            ride_y=center
            zrate = ground_rate
            lift=.0
    var sid := int(route.road(s).id)
    var rough := .003
    if terrain in ["gravel","sand","mud","cobbles"]: rough = .007
    if surface==&"planks": rough = .012
    if sid in [643,1238,1242,1254]: rough = .021
    var ripple := rough*(sin(s*6.37)+sin(s*10.1)*.36)*minf(1.,absf(v)/11.)
    if sid==643 and int(s*2.)!=int((s-v*dt)*2.): impact += absf(v)*.0046
    thump = 0.
    if not airborne and not reset:
        # Front wheels drop in first and lift the nose, then the back follows.
        thump += _rut(a,v*dt,1.)+_rut(b,v*dt,-1.)
    var neutral := ripple-(impact*.082)
    var stiff := 184./maxf(.58,float(tune.cushion))
    spring += (stiff*(neutral-bounce)-spring*9.5)*dt-minf(impact,.7)*1.3-thump*2.
    bounce = clampf(bounce+spring*dt,-.12,.105)
    # The body squats, dives and rolls on soft springs, then rocks back past level.
    # Long trucks hold the same height at the bumpers with a smaller angle.
    var reach := clampf(3./maxf(.9,axles.x-axles.y),.4,1.)
    var dive := clampf((-longitudinal*.0135-impact*.05)*reach+sin(s*.69)*rough,-.085,.085)
    pitch_rate += ((dive-pitch)*74.-pitch_rate*6.8)*dt
    pitch = clampf(pitch+pitch_rate*dt,-.1*reach,.1*reach)
    var heel := clampf(-lateral*.0142/float(tune.balance)-camber*.23,-.15,.15)
    lean_rate += ((heel-lean)*62.-lean_rate*6.2)*dt
    lean = clampf(lean+lean_rate*dt,-.17,.17)
    var pos := route.at(s,x)
    pos.y = ride_y+.003
    var nose_axis := route.tangent(s,maxf(.92,minf(2.45,absf(axles.x-axles.y)*.59)))
    nose_axis.y = 0.
    nose_axis = nose_axis.normalized().rotated(Vector3.UP,-yaw-drift)
    var basis := Basis.looking_at(nose_axis,Vector3.UP,true)
    var bank:=camber
    if jumping:
        # Follow the arc with the whole chassis, easing back to the road's
        # attitude near takeoff and landing so the wheels never pop.
        var clearance:=smoothstep(.0,.55,lift)
        incline=lerpf(incline,clampf(zrate*.032,-.11,.14),clearance)
        bank=lerpf(bank,-drift*.21,clearance)
        slope*=1.-clearance
        camber*=1.-clearance
    basis = basis*Basis(Vector3.RIGHT,-atan(incline))*Basis(Vector3.BACK,atan(bank))
    frame = Transform3D(basis,pos)
    if int(setup.trailer)>0:
        var away := 10.8 if setup.trailer==90 else 3.2
        var trail_end := s+float(route.db.assets[setup.truck].minimum[2])
        trailer_pitch = clampf(atan(incline)-atan((route.height(trail_end,x)-route.height(trail_end-away,x))/away),-.32,.32)
    if impact>.08 and time-scrape_at>.23:
        emit("bump",impact)
        scrape_at=time

func _rut(at:float,step:float,end:float) -> float:
    var row:Array=RUTS.get(surface,RUTS[&"gravel"])
    var gap:=float(row[0])
    if floori(at/gap)==floori((at-step)/gap): return 0.
    # The same hole is always the same depth, on the same side.
    var dice:=fposmod(sin(floorf(at/gap)*12.9898+float(job.key))*43758.5453,1.)
    var knock:=float(row[1])*(.35+.65*dice)*clampf(absf(v)/11.,0.,1.25)*sqrt(float(tune.cushion))
    pitch_rate -= end*knock*2.6*clampf(3./maxf(.9,axles.x-axles.y),.4,1.)
    if knock>.12: emit("rut",knock)
    lean_rate += (1. if int(dice*97.)%2 else -1.)*knock*2.2
    return knock

func _encounters(dt:float,previous:float) -> void:
    var head := s+nose
    hint = {}
    danger_at = INF
    for g in world.gates:
        if g.passed: continue
        var remain := float(g.s)-head
        if remain>-1. and remain<maxf(24.,v*3.2) and g.value<.995 and remain<danger_at:
            danger_at = remain
            hint = {"kind":g.tag,"d":remain, "wait":maxf(.0,float(g.duration)-maxf(0.,g.meter))}
        if g.value>=.999 or remain>=.0 or previous+nose>float(g.s)+.03: continue
        if grace<=.0 and v>1.41 and not g.touched:
            load_state.hit(clampf((v-1.)*.086,.02,1.),signf(-x))
            emit("gate",g)
            clean=false
            chain=0
            g.touched = true
        v = minf(.0,v)
        s = float(g.s)-nose-.025
        yaw_speed=0.
        side_speed=0.
        brake_wait=.21
        if g.touched: braking=true
        _pose(dt,true)
    for e in world.obstacles:
        if e.done or e.hit: continue
        var kind: String = e.type
        var d := float(e.s)-head
        if d>52. or float(e.s)<s+tail-4.5: continue
        if not e.warned and d>0. and d<27. and kind in ["animal","rolling","wind","traffic"]:
            e.warned = true
            emit("approach",e)
        var ahead := d-float(e.l)
        if ahead>0. and ahead<maxf(18.,v*2.1) and ahead<danger_at and kind in ["animal","rolling","wind","traffic","park","puddle"]:
            if kind!="animal" or float(e.x)<3.:
                hint = {"kind":kind,"d":ahead,"x":e.x,"id":e.id}
                danger_at = ahead
        var dx := float(e.x)-x
        var side := -signf(dx)
        var span := absf(dx)
        if kind in ["tool","iron"]:
            var reach := (2.89 if kind=="iron" else 3.39)*minf(route.span,1.39)
            var active:bool=twist and twist.kind=="salvage"
            if active:reach=twist.errand.scrap_reach(kind=="iron")
            var dist := s+minf(-1.,tail*.42)-float(e.s)
            if dist < -5. or dist>1.8: continue
            if span<reach and dist>=-2.75:
                var huge := kind=="iron"
                e.hit=true
                e.hit_time=time
                if huge and active and twist.errand.repel():
                    e.vanish=true
                    emit("repelled",e)
                    continue
                world.metal += 1
                if not huge: world.fresh+=1
                load_state.magnet(-side,.94 if huge else .34)
                if huge:
                    load_state.damage(.105,"hurt")
                    clean=false
                    v *= .9
                emit("magnet",e)
            continue
        if ahead>.0 or e.s<s+maxf(tail,-4.)-float(e.l) or kind=="wind": continue
        if span > float(e.w)+width*.43: continue
        if kind=="puddle":
            e.hit=true
            emit("splash",e)
            v *= .87
            load_state.spin.x += side*absf(v)*.042
            continue
        if kind=="animal":
            # Wildlife has priority. Stop short even if the player keeps holding gas.
            if v>3.85 and grace<=.0 and time-last_touch>.75:
                load_state.hit(minf(.71,v*.053),side)
                clean=false
                emit("near",e)
                last_touch=time
            if previous+nose<=float(e.s)+.5:
                s = minf(s,float(e.s)-float(e.l)-nose-.04)
                v = minf(.0,v)
                brake_wait=.24
                _pose(dt,true)
            continue
        if kind=="traffic" and (v<.1 or grace>.0):
            e.x = signf(e.x)*maxf(absf(e.x),width*.51+float(e.w)+absf(x)+.32)
            continue
        if kind=="break" and boosting():
            # Straight through it. That is what a boost is for.
            e.hit=true
            e.hit_time=time
            twist.pay(2.,"Smash")
            emit("smash",e)
            continue
        if absf(v)<.21 or grace>.0: continue
        if kind in ["park","traffic","break","rolling"]:
            var severity := clampf(absf(v)*(.077 if kind=="traffic" else .055),.033,1.08)
            if kind=="break":
                severity *= .49
            e.hit=true
            e.hit_time=time
            clean=false
            chain=0
            load_state.hit(severity,side)
            v *= .62 if kind=="break" else .28
            side_speed += side*1.35
            if kind=="traffic" or kind=="park":
                x = clampf(float(e.x)+side*(float(e.w)+width*.45+.08),left_bound-.2,right_bound+.2)
            emit("collision",e)
    for index in range(last_stamp+1,route.stamps.size()):
        var stamp := route.stamps[index]
        if stamp.picked: continue
        if stamp.s > s+1.58: break
        if stamp.s < s-1.42:
            chain=0
            last_stamp=index
            emit("miss",index)
            continue
        # Stamps must brush the cab. The tip of an extra-wide trailer is
        # deliberately excluded so the bonus rewards steering on wide roads.
        var alignment:=1.73 if route.wide else 1.48
        var pickup_radius := clampf(.49*width,1.08,alignment)+(.22 if steering_assist==TRAINING else 0.)
        if absf(stamp.x-x)<=pickup_radius and v>=0.:
            stamp.picked=true
            chain+=1
            chain_peak=maxi(chain_peak,chain)
            picked+=1
            last_stamp=index
            emit("stamp",index)

func fail(reason: String, cliff := false) -> void:
    if state != RUNNING: return
    state = FAILED
    fell = cliff
    lost_at = s
    clean = false
    load_state.fail(reason)
    emit("failure",reason)

## The load is already lost. The driver stands on the brakes while it topples.
func slide(dt: float) -> void:
    var room := minf(danger_at-.5,route.finish-s-.5)
    danger_at -= v*dt
    var before := v
    v = clampf(minf(v,sqrt(30.*maxf(0.,room))),0.,maxf(0.,v-17.*tire_slip*dt))
    s += v*cos(yaw)*dt
    trip += v*dt
    x = clampf(x+v*sin(yaw)*dt,left_bound,right_bound)
    longitudinal = lerpf(longitudinal,clampf((v-before)/dt,-9.,9.),1.-exp(-14.*dt))
    lateral *= exp(-5.*dt)
    braking = true
    skidding = v>1.
    _pose(dt,false)
    if not twist: load_state.topple(dt)

func rescue(fresh_trip:=false) -> void:
    if state==ARRIVED: return
    skidding=false
    s=checkpoint
    x=0.
    v=0.
    yaw=0.
    yaw_speed=0.
    side_speed=0.
    drift=0.
    sliding=0.
    slide_exit=false
    brake_hold=0.
    steering=0.
    wheel=0.
    input_axis=0.
    throttle=0.
    braking=false
    low_gear=false
    idling=0.
    pacer=1.
    overspeed=false
    hint_limit=15.
    delta_s=0.
    terrain=route.road(s).surface
    surface=route.road(s).voice
    longitudinal=0.
    lateral=0.
    tractor_angle=0.
    offroad=false
    edge_time=0.
    hint={}
    brake_wait=0.
    if fresh_trip:
        used=0
        recovered=0
        time=0.
    elif used < int(tune.recoveries):
        used+=1
    else:
        recovered+=1
        time+=6.0
    state=RUNNING
    _guidance_s=-100.
    danger_at=INF
    clean=false
    fell=false
    grace=.85
    chain=0
    last_stamp=-1
    for i in route.stamps.size():
        if route.stamps[i].s < s: last_stamp=i
    load_state.restart(fresh_trip)
    load_state.health=saved_hp
    if job.kind=="cold": load_state.heat=saved_thermal
    world.reset(s)
    requests.clear()
    _pose(1./60.,true)
    emit("rescue",s)

## Rush only. The road starts over under a truck that keeps its speed.
func loop_back() -> void:
    s-=route.distance
    yaw=0.
    drift=0.
    side_speed=0.
    last_stamp=-1
    for stamp in route.stamps: stamp.picked=false
    for item in world.obstacles: item.hit=false
    world.reset(route.start)
    grace=maxf(grace,.6)
    _guidance_s=-100.
    danger_at=INF
    _pose(1./60.,true)
    twist.lap()

## From the top, on the same road. Nothing is loaded again.
func again() -> void:
    twist.best_s=maxf(twist.best_s,lost_at if state==FAILED else s)
    twist.tries+=1
    checkpoint=route.start
    saved_hp=1.
    state=RUNNING
    for stamp in route.stamps: stamp.picked=false
    for item in world.obstacles: item.hit=false
    world.metal=0
    world.fresh=0
    rescue(true)
    trip=0.
    distance_moved=0.
    total_damage=0.
    picked=0
    chain_peak=0
    last_touch=-4.
    last_honk=-4.
    scrape_at=-7.
    last_stamp=-1
    clean=true
    grace=0.
    twist.reset()

func result() -> Dictionary:
    var safe := load_state.health>=.84 and recovered==0 and not fell
    var on_time := time<=route.par
    var enough := picked>=ceili(route.stamps.size()*.54)
    if job.cargo==314: enough = world.fresh>=expected_metal
    var star_count := 1 + int(safe) + int(on_time and enough)
    var sheet := {"stars":star_count, "health":load_state.health,"time":time,"distance":distance_moved,
        "chain":chain_peak,"picked":picked, "safe":safe, "fast":on_time, "enough":enough, "clean":clean,
        "stamps":route.stamps.size(),"goal":ceili(route.stamps.size()*.54),"tools":world.fresh,"needed":expected_metal,
        "rescues":recovered+used,"damaged":recovered>0 or load_state.health<.84}
    if twist: sheet.merge(twist.result(),true)
    return sheet
