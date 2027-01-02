## Inertial chase, wider trailer view, look-back and orbit.
extends Camera3D
const Spring := preload("res://play/spring.gd")
const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Course := preload("res://play/course.gd")
var target := Vector3.ZERO
var offset := Vector3.ZERO
var arm := Vector3.ZERO
var velocity := Vector3.ZERO
var facing := Vector3.ZERO
var ideal := Vector3.ZERO
var pivot := Vector3.ZERO
var shift := Vector2.ZERO
var lens := .0 ## Chase lens before a short zoom. Never feed the zoom back into it.
var trauma := .0
var mode := 0
var roll := .0
var actor_time := .0
var view_scale := 1.
var snap := true
var orbit_angle := .0
var orbit_pitch := .0
var orbit_radius := 1.
var orbit_fov := 41.
var orbit_floor := -.92
var orbit_low := -.49
var tripod := Vector3.ZERO
var base_distance := .0
var comfort := 1.
var tunnel := .0
var glance := .0
var overhead := .0
var phase := .0
var kick := .0
var kick_rate := .0
var punch := .0
var tension := .0

func _init() -> void:
    name="Camera"
    near=.088
    far=670.
    keep_aspect=Camera3D.KEEP_HEIGHT

func set_shot(eye:Vector3, aim:Vector3, aperture:float, tilt:=0.) -> void:
    position=eye
    fov=aperture
    target=aim
    var vec := target-eye
    if vec.length_squared()<.0001: vec=Vector3.FORWARD
    var up := Vector3.UP if absf(vec.normalized().y)<.997 else Vector3.BACK
    basis=Basis.looking_at(vec,up)*Basis(Vector3.BACK,tilt)

func shake(amount:float) -> void:
    trauma=maxf(amount,trauma)

## The operator's knees. A landing drops the view and it springs back.
func jolt(amount:float) -> void:
    kick_rate=clampf(kick_rate-amount,-5.,5.)

## Damped spring x'' + 13x' + 170x = 0. Take the exact step so a slow frame
## cannot turn a landing into a growing bounce or skip the initial dip.
func _settle(dt:float) -> void:
    if absf(kick)+absf(kick_rate)<.0001:
        kick=0.
        kick_rate=0.
        return
    var state:=Spring.response(dt,170.,13.)*Vector2(kick,kick_rate)
    kick=state.x
    kick_rate=state.y

func chase(d:Drive,rig:Rig,dt:float,reverse:=false,force:=false) -> void:
    var route := d.route
    var x := d.x
    var speed := clampf(absf(d.v)/16.,.0,1.52)
    var height := maxf(1.99,rig.height)
    var width := maxf(2.,rig.width)
    var compact := minf(1.,2.87/height)
    var length := rig.front-rig.rear
    var s := d.s
    var behind := maxf(2.,-rig.rear)
    var long := clampf((length-5.)/7.,0.,1.)
    var back := behind+maxf(5.18+width*.174,height*1.92)+.47*speed+1.09*long
    # Frame short beds a little closer without hiding a long trailer.
    if mode==0:
        back-=.709*(1.-long)*compact
    var elevation := height*.643+.755+.339*speed+1.21*long
    var aim := height*.481+.117+.066*speed
    var aperture := 40.4+(4.4+5.2*comfort)*speed+long*5.5-3.4*tension
    var side := .97
    var low := mode==2
    var escort:=smoothstep(.069,11.33,s-route.start) if mode==0 and not reverse and d.twist and d.twist.kind=="colt" else .0
    if mode==1:
        back*=1.191
        elevation+=2.43+height*.19
        aim+=.58
        aperture+=4.5
        side=0.
    if low:
        back=behind+height*1.91+1.69
        elevation=height*.53+.379
        aim=height*.473-.058
        aperture=31.+speed*2.
        side=1.084
    if d.boosting() and d.twist.kind not in ["stars","colt"]:
        # The world stretches and the truck pulls ahead.
        aperture+=9.*comfort
        back+=.5
    if rig.handmade and mode==0:
        # See the road over a tall load.
        elevation+=.82
        back+=.4
        aim+=.12
    if mode==0 and not reverse:
        # Leave room below the hitch for the phone's home indicator at a
        # standstill, then lift our gaze up the road as speed builds.
        var gaze:=smoothstep(.03,.92,speed)
        aim+=(.74+.29*(1.-long))*compact*gaze
        aperture+=3.4
        back+=.45
        # The quarry bed can fill the entire bend. Lift the eye over its
        # far lip, keeping the same aim on the load. Tunnel limits below
        # still apply, and the launch rig has its own lane framing.
        if not (d.twist and d.twist.wide_fuse):
            var wide:=smoothstep(2.98,4.57,width)
            elevation+=2.15*wide
            # A flat load on the long lowboy brings the camera in too
            # close. Leave room for its tail until the speed lens opens.
            var tail:=wide*smoothstep(10.,14.,behind)*(1.-smoothstep(.02,.79,speed))
            back+=tail*maxf(.0,8.5-height*1.92)
        # Leave the next hurdle visible over the roof. Keep a steady height
        # through a line of gates. Rising and dropping at every post makes
        # the player judge the jump with a moving horizon.
        if d.twist and d.twist.errand:
            match d.twist.kind:
                "hop","span","dynamo","relay","shoal":
                    var rise:=1.58+.39*height+.19*maxf(.0,behind-3.)
                    if d.twist.kind=="span":rise*=.89
                    if d.twist.kind=="dynamo":rise*=.82
                    elevation+=rise
                    aim-=.12*long
                    back+=.12*rise
                    aperture+=.41*rise
                "round","local","salvage":elevation+=.64+.4*long
                "coil":
                    # Keep the switch on the tailboard in sight on a crest.
                    aim-=.195
                    aperture+=2.37+.932*long
                    back+=1.027+.42*long
                "crane":
                    elevation+=1.442
                    aperture+=4.278
                    back+=.747
                "sling":
                    elevation+=1.247
                    # Start on the sandwich crates. Tilt to the cable
                    # before the first chair comes into throwing range.
                    aim+=1.331*smoothstep(.0,19.,s-route.start)
                    aperture+=3.803
                    back+=.71
                "colt":
                    # Look across the canvas top of the horse float.
                    # The player follows the foal's feet over the crests.
                    elevation=lerpf(elevation+2.743,height+2.753+.465*speed,escort)
                    aperture=lerpf(aperture+2.6,38.43+3.83*speed,escort)
                    aim=lerpf(aim,height-.247+.22*speed,escort)
                    back=lerpf(back+.583,behind+1.647+.44*speed,escort)
                    side=lerpf(side,.366,escort)
    if d.twist and d.twist.wide_fuse and not reverse:
        # Keep the launch lane in view over a long deck. The shallow
        # chase angle hides a cooling pool directly behind the rocket.
        elevation+=length*.365
        if mode==1:
            elevation+=1.65
            aim-=.43
            aperture+=3.
        elif low:
            # The cargo camera still favours the load, with room above
            # it for the approaching shower.
            aim-=1.25
            aperture+=16.5
            back+=.4
        else:
            aim-=.68
            back+=.85
            aperture+=3.8
    var tight := .0
    for g in route.stretches:
        if int(g.id) not in Course.TUNNELS and int(g.id) not in [652,659,661]: continue
        var gap := maxf(float(g.a)-s,s-float(g.b)-back)
        tight=maxf(tight,1.-smoothstep(-.8,6.,gap))
    for g in route.events:
        if g.id not in Course.LANES.values(): continue
        tight=maxf(tight,1.-smoothstep(4.,12.,maxf(float(g.s)-s,s-float(g.s)-back)))
    tunnel=tight
    if tight>0.:
        elevation=lerpf(elevation,minf(3.19,height*.66+1.21),tight)
        aperture=lerpf(aperture,52.,tight)
        aim=lerpf(aim,height*.53+.35,tight)
        side=lerpf(side,.0,tight)
        back=lerpf(back,behind+maxf(4.7,height*1.37),tight)
    if mode==0 and overhead>.0 and not reverse:
        # On short approaches the lift can already be in view at the
        # loading bay. Keep the rear bumper clear of the home indicator
        # until the player pulls away, then follow the cable overhead.
        var amount:=overhead*(1.-tight)*comfort*smoothstep(.0,15.,s-route.start)
        aim+=.996*amount
        aperture+=4.03*amount
    var f := route.tangent(s+1.,4.1)
    f.y=0.
    f=f.normalized()
    var forward := d.frame.basis.z
    forward.y=0.
    forward=forward.normalized()
    var pull := f.lerp(forward,.29).normalized()
    var turn := route.bend(s+2.,6.)
    var rear_pt := route.at(s-back,x*.56)
    var center := d.frame.origin
    var center_eye := center -pull*back
    var follow := center_eye.lerp(rear_pt,.226+.38*long+tight*.3)
    var right := pull.cross(Vector3.UP).normalized()
    var lead := route.at(s+6.5,x*.43)
    var eye_y := maxf(rear_pt.y+elevation*.72,center.y+elevation-route.grade(s)*back*.33)
    var offset_look := right * (side + clampf(-turn*18.,-1.,1.)*compact)
    follow+=offset_look
    follow.y=eye_y
    var focus := center.lerp(lead,.154)
    focus.y=center.y+aim+minf(1.2,maxf(-.35,lead.y-center.y)*.31)
    if long>0.:
        var hip := rig.cargo.global_position if is_instance_valid(rig.cargo) else route.at(s-behind*.62,x)
        focus=focus.lerp(Vector3(hip.x,center.y+aim,hip.z),long*.36)
    if escort>.0:
        var trail:=center.lerp(lead,.251)
        trail.y=center.y+aim+clampf((lead.y-center.y)*.636,-1.053,1.163)
        focus=focus.lerp(trail,escort)
    if reverse:
        follow=center+pull*(maxf(2.,rig.front)+maxf(height*1.9,6.))+.54*right
        follow.y=eye_y
        focus=center-pull*1.5
        focus.y+=aim
        aperture=44.
    elif mode==0 and s<route.start+12.:
        # A tall load on the lowboy can hide its tail just below the
        # screen. Open the lens only as far as this hitch needs, then
        # ease back to the driving shot over the first twelve metres.
        var hitch:=d.frame*Vector3(.0,.2,rig.rear)
        var eye:=Basis.looking_at(focus-follow).transposed()*(hitch-follow)
        if eye.z<-.1:
            # 0.88 of the half-height leaves 6% below the bumper.
            var required:=rad_to_deg(2.*atan(eye.y/(.88*eye.z)))
            var excess:=maxf(.0,minf(63.,required)-aperture)
            aperture+=excess*(1.-smoothstep(.0,12.,s-route.start))
    if force or snap:
        kick=.0
        kick_rate=.0
        punch=.0
        trauma=.0
    if force or snap or reverse!=(glance>0.):
        pivot=follow
        facing=focus
        lens=aperture
        roll=.0
    else:
        pivot=pivot.lerp(follow,1.-exp(-dt*9.8))
        facing=facing.lerp(focus,1.-exp(-dt*15.4))
        lens=lerpf(lens,aperture,1.-exp(-dt*6.))
    roll=lerpf(roll,clampf(-d.lateral*.0021,-.026,.026)*comfort,1.-exp(-dt*4.2))
    glance=1. if reverse else .0
    snap=false
    trauma=move_toward(trauma,0.,dt*1.94)
    phase+=dt*72.
    var shake_amount := comfort*trauma*trauma
    var bump := Vector3(sin(phase*1.14),cos(phase*.83),sin(phase*.533))*.168*shake_amount
    _settle(dt)
    punch*=exp(-7.*dt)
    set_shot(pivot+bump+Vector3.UP*kick*comfort,facing,lens-punch*comfort,roll+sin(phase)*.034*shake_amount)

func swivel(at:Vector3, eye:Vector3, aperture:=41.) -> void:
    tripod=at
    orbit_fov=aperture
    var off := eye-at
    base_distance=maxf(1.,off.length())
    orbit_angle=atan2(off.x,off.z)
    orbit_pitch=asin(clampf(off.y/base_distance,-.97,.97))
    orbit_radius=1.
    # A shot looking up at the rocket can begin far below its subject.
    orbit_floor=minf(-.92,off.y)
    orbit_low=minf(-.49,orbit_pitch)

func orbit(pan:Vector2, zoom:float, height:=.0) -> void:
    orbit_angle -= pan.x
    orbit_pitch=clampf(orbit_pitch+pan.y,orbit_low,1.48)
    orbit_radius=clampf(orbit_radius*exp(zoom),.38,4.86)
    tripod.y+=height
    var eye := tripod+Vector3(sin(orbit_angle)*cos(orbit_pitch),sin(orbit_pitch),cos(orbit_angle)*cos(orbit_pitch))*base_distance*orbit_radius
    eye.y=maxf(eye.y,tripod.y+orbit_floor)
    set_shot(eye,tripod,orbit_fov)
