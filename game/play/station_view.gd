## Seekable hand-off camera. All positions are calculated from the visible
## cargo and its carrier, including stages, booms, trailers and moving lifts.
extends RefCounted

const Dock := preload("res://play/dock.gd")
const Rig := preload("res://play/rig.gd")
const Drive := preload("res://play/drive.gd")
const Lens := preload("res://play/camera.gd")
const Porter := preload("res://play/porter.gd")
const Toss := preload("res://play/toss.gd")
const Pad := preload("res://play/launch_pad.gd")

const ALCOVE := [1301,1315,1316]

# Directions in the loading station's own coordinates. Stay on the side
# opposite winch drums, tall gates, the bear's blanket and the hive cover.
const LOADING := [
    Vector3(.94,.36,.55), Vector3(-.88,.31,.64), Vector3(.94,.35,.59),
    Vector3(-.95,.42,.49), Vector3(.98,.41,.52), Vector3(-1.,.35,.32),
    Vector3(.94,.36,.61), Vector3(1.,.36,.49), Vector3(-1.,.38,.37),
    Vector3(-.96,.33,.51), Vector3(.94,.47,.66), Vector3(-.83,.42,.63),
    Vector3(.96,.44,.58)
]

# Keep the true subject before moving the picture to make room for a receipt.
var subject:=Vector3.ZERO

func aim(camera: Lens, stop: Dock, d: Drive, rig: Rig, progress: float, time: float, comfort: float) -> void:
    if not stop or not is_instance_valid(stop.item):
        return
    var t := clampf(progress,.0,1.)
    var bounds := get_box(stop)
    var viewport := camera.get_viewport().get_visible_rect().size
    var aspect := clampf(viewport.x/maxf(1.,viewport.y),.9,3.)
    var sway := clampf(comfort,.0,1.)
    if stop.porter:
        _porter(camera,stop,t,time,aspect,sway)
        return
    if stop.toss and t<1.:
        # Close on the people for the throw or the catch, then ease into the portrait.
        var late := smoothstep(.80,.995,t) if stop.inbound else 0.
        if late>0.:aim(camera,stop,d,rig,1.,0.,comfort)
        var last := [camera.position,camera.target,camera.fov,subject]
        _toss(camera,stop,t*stop.length(),aspect,sway)
        if late>0.:
            subject=subject.lerp(last[3],late)
            camera.set_shot(camera.position.lerp(last[0],late),camera.target.lerp(last[1],late),lerpf(camera.fov,last[2],late))
        return
    var center := bounds.get_center()
    var size := bounds.size
    var frame := stop.global_basis
    var phase := (smoothstep(.0,1.,t)-.5)*sway
    var arrive := stop.inbound
    var side := stop.side()
    var focus := stop.focus()
    var length := size.length()
    var aperture := 39.
    var radius := maxf(5.3,3.52+.956*length)
    var dir := Vector3(.359*side,.415,-.97)
    var follow := .665
    if stop._kind=="station":
        dir = stop.model.basis*LOADING[stop.site_id-1480]
        dir = dir.rotated(Vector3.UP,-.225*phase)
        aperture = 35.6
        radius = maxf(radius,6.47)+.64*phase
        if rig.vehicle_id in [11,12,20]:
            radius += 1.86
        if stop.site_id in [1487,1491]:
            radius += .94
        follow = .706-.177*phase
    elif stop._kind=="recovery":
        dir = Vector3(.978,.36,.47-.26*phase)
        radius = 9.28+1.33*phase
        follow = .871
    else:
        # A closed tailgate opens toward this view. Follow the cargo past
        # the hinges before swinging across the aisle to the customer's side.
        var transfer := t if arrive else 1.-t
        var rear := 1.-smoothstep(.273,.568,transfer)
        var actor := rig.vehicle_id
        if stop._rear:
            dir.x *= 1.-.918*rear
            dir.y *= 1.-.752*rear
            follow = .792+.196*rear
        elif stop._kind in ["pasture","garage"]:
            dir.x = .163*side
            dir.y = .32
            radius += 1.02
            follow = .894
        elif actor==20:
            dir.z = .97
        elif actor in [11,12,22,23] or rig.carrier_id==90:
            radius += 1.29
            if arrive and (rig.carrier_id==90 or actor in [12,22]):
                # Look along the bed from the cab side, away from the banner.
                dir=Vector3(.76*side,.55,.81)
        else:
            dir.x += .168*phase*side
        if not arrive:
            radius += .76
            dir.y += .06
    var target := focus.lerp(center,follow)
    if not arrive:
        target.y -= .086
    var results := smoothstep(.482,.97,t) if arrive else .0
    var offset := .0
    if arrive:
        var drift := time if t>=1. else .0
        var end := _portrait(stop,drift,sway)
        dir = dir.normalized().slerp(end.normalized(),results)
        target = target.lerp(center,results)
        aperture = lerpf(aperture,42.,results)
        offset = .407*smoothstep(.618,.983,t)
        radius = lerpf(radius,1.48,results)
        # The platform is seven metres above the pavement. Stay with the
        # passenger so we can see his eyes through the narrow lift doors.
        if stop.greeters and stop.greeters.host and not stop.platform_robot():
            var party := stop.global_transform*stop.greeters.box()
            # These buildings swallow the load, so the people make the picture.
            var whole := party if stop.site_id in ALCOVE else bounds.merge(party)
            bounds = AABB(bounds.position.lerp(whole.position,results),bounds.size.lerp(whole.size,results))
            target = target.lerp(bounds.get_center(),results)
        if d.twist and d.twist.milk and d.twist.milk.count>0:
            # Include the riders. Keep the rightmost pair of ears below
            # the race envelope, even on a narrow screen.
            target.y+=.381*results
            offset=lerpf(offset,.314,results)
        if stop.reception:
            var together:=smoothstep(.69,1.,t)
            target=target.lerp(stop.reception.portrait(together),together)
            radius=lerpf(radius,6.16*maxf(1.,1.58/aspect),together)
            aperture=lerpf(aperture,37.,together)
        if stop.nightfall and t>=1.:
            var u:=smoothstep(.471,2.817,time) if sway>.05 else 1.
            var scope:=stop.item.global_position+Vector3.UP*2.426
            var eye:Vector3=-(stop.model.basis*stop.nightfall.TOWARD)-Vector3.UP*.147
            offset=lerpf(offset,lerpf(.359,.201,smoothstep(1.36,1.936,aspect)),u)
            target=target.lerp(scope,u)
            bounds=AABB(bounds.position.lerp(scope-Vector3.ONE*.428,u),bounds.size.lerp(Vector3.ONE*.856,u))
            dir=dir.slerp(eye.normalized(),u)
            radius=lerpf(radius,5.296*maxf(1.,1.589/aspect),u)
            aperture=lerpf(aperture,49.,u)
        if stop.pony:
            var nuzzle:=smoothstep(.782,1.,t)
            target+=stop.pony.global_basis*Vector3(.556,.276,.305)*nuzzle
            dir=dir.slerp(Vector3(-side*.928,.377,-1.).normalized(),nuzzle)
            radius=lerpf(radius,5.349*maxf(1.,1.61/aspect),nuzzle)
            offset=lerpf(offset,.337,nuzzle)
        if stop.fledgling and t>=1.:
            var u:=smoothstep(.264,2.218,time) if sway>.05 else 1.
            var meet:=stop.model.global_transform*Vector3(5.417,3.91,7.583)
            bounds=AABB(bounds.position.lerp(meet-Vector3.ONE*.616,u),bounds.size.lerp(Vector3.ONE*1.232,u))
            target=target.lerp(meet,u)
            offset=lerpf(offset,.149,u)
            aperture=lerpf(aperture,38.,u)
            radius=lerpf(radius,7.866*maxf(1.,1.514/aspect),u)
            var toe:=atan(offset*aspect*tan(deg_to_rad(.5*aperture)))
            var angle:Vector3=stop.model.basis.z.rotated(Vector3.UP,-toe+.113)+Vector3.UP*.167
            dir=dir.slerp(angle.normalized(),u)
        if stop.orbit and t>=1.:
            var u:=smoothstep(.428,3.574,time) if sway>.05 else 1.
            var screen:=stop.model.global_transform
            var picture:=screen*AABB(Vector3(-5.67,.0,-.405),Vector3(11.34,14.9,8.617))
            bounds=AABB(bounds.position.lerp(picture.position,u),bounds.size.lerp(picture.size,u))
            target=target.lerp(screen*Vector3(.0,6.643,2.532),u)
            offset=lerpf(offset,.352,u)
            radius=lerpf(radius,maxf(23.063,26.182/aspect),u)
            aperture=lerpf(aperture,42.,u)
            var toe:=atan(offset*aspect*tan(deg_to_rad(.5*aperture)))
            var end_view:Vector3=stop.model.basis.z.rotated(Vector3.UP,-toe+.214)+Vector3.UP*.133
            dir=dir.slerp(end_view.normalized(),u)
        if stop.matinee and t>=1.:
            var u:=smoothstep(.383,2.174,time) if sway>.05 else 1.
            var screen:=stop.model.global_transform
            var picture:=screen*AABB(Vector3(-7.386,3.14,.443),Vector3(14.772,9.221,.412))
            bounds=AABB(bounds.position.lerp(picture.position,u),bounds.size.lerp(picture.size,u))
            target=target.lerp(screen*Vector3(.0,6.469,.564),u)
            offset=lerpf(offset,.364,u)
            radius=lerpf(radius,maxf(20.653,36.411/aspect),u)
            aperture=lerpf(aperture,42.,u)
            var toe:=atan(offset*aspect*tan(deg_to_rad(.5*aperture)))
            dir=dir.slerp(stop.model.basis.z.rotated(Vector3.UP,-toe),u)
        if stop.site_id==1286 and t>=1.:
            # First show the keeper at the door. As the lamp turns, reveal
            # the tower above and the boats beyond the new sea wall.
            var u:=smoothstep(.48,3.28,time) if sway>.05 else 1.
            var tower:=stop.model.global_position
            var target_box:=AABB(tower+Vector3(-2.,.0,-2.),Vector3(4.,19.8,4.))
            var whole:=bounds.merge(target_box)
            bounds=AABB(bounds.position.lerp(whole.position,u),bounds.size.lerp(whole.size,u))
            target=target.lerp(tower+Vector3.UP*8.355,u)
            dir=dir.slerp(Vector3(.938*side,.624,-.266).normalized(),u)
            radius=lerpf(radius,26.,u)
            aperture=lerpf(aperture,44.,u)
        if stop.final_pad and stop.final_pad.connected and t>=1.:
            _launch(camera,stop,aspect,center,bounds,dir,time,sway)
            return
    var axes := _axes(frame*dir,aperture,aspect,offset)
    var depth := _distance(axes,bounds,target,aperture,aspect,offset)
    var back := maxf(radius,depth)
    _place(camera,axes,target,back,aperture,aspect,offset)

## Watch the courier work. The camera drifts, the action does the moving.
func _porter(camera: Lens, stop: Dock, t: float, time: float, aspect: float, sway: float) -> void:
    var frame := stop.global_transform
    if not stop.inbound:
        var u := lerpf(.5,smoothstep(.12,.86,t),sway)
        var eye := Vector3(5.6,2.05,-1.9).lerp(Vector3(5.3,2.35,-4.3),u)
        var aim := Vector3(.2,1.42,-3.6).lerp(Vector3(-.1,1.5,-1.9),u)
        # Look up with the cake, so the lens needs to back off less.
        var rise := maxf(0.,(frame.affine_inverse()*get_box(stop).get_center()).y-aim.y)*.51
        _hold(camera,stop,frame*(eye+Vector3.UP*rise*.5),frame*(aim+Vector3.UP*rise),aspect)
        return
    if t>=Porter.CUT/Porter.DROP:
        # Stay inside the tent for the stumble, then back through the
        # middle of the opening, under the row of hanging lanterns.
        var walk:=t*Porter.DROP-Porter.CUT
        var step:=smoothstep(.0,2.47,walk)
        var set_down:=smoothstep(1.52,2.36,walk)
        var present:=smoothstep(.87,3.03,walk)
        var drift:=sin(time*.317)*sway if t>=1. else .0
        var tent:=stop.model.global_transform
        var narrow:=(1.-smoothstep(1.33,1.88,aspect))*present
        # On a tablet, widen the angle while the courier is holding the
        # cake. Wait for both hands to clear before easing out of the tent.
        var retreat:=narrow*smoothstep(2.25,3.47,walk)
        var eye:=tent*Vector3(lerpf(-.51,.31,step)+.18*drift,2.75-.18*narrow,4.8+1.29*retreat)
        var couple:=tent*Vector3(.3*present+.145*narrow,lerpf(2.36,1.78,set_down),-1.79)
        var offset:=lerpf(.08,.407,present)
        var lens:=lerpf(56.,54.5+1.5*narrow,step)+8.5*(narrow-retreat)
        var axes:=_axes(eye-couple,lens,aspect,offset)
        # _place measures distance along the lens axis.
        _place(camera,axes,couple,axes.z.dot(eye-couple),lens,aspect,offset)
        return
    var k := lerpf(.5,t*Porter.DROP/Porter.CUT,sway)
    var side := stop.side()
    _hold(camera,stop,frame*Vector3(side*(4.3+.35*k),1.9,-4.6),frame*Vector3(-side*.35,1.35,-2.1-.15*k),aspect)

func _toss(camera: Lens, stop: Dock, time: float, aspect: float, sway: float) -> void:
    var play := stop.toss
    var side := stop.side()
    var u := (1.-smoothstep(Toss.POP+.12,Toss.CATCH+.15,time)) if stop.inbound else smoothstep(play.fly()-.14,play.fly()+.5,time)
    var inside:=play.path.is_valid()
    var push := 1.-.07*sway*smoothstep(Toss.CATCH,Toss.DOWN,time) if stop.inbound else 1.-.09*sway*smoothstep(.2,1.9,time)
    var ground := Vector3(play.b.x,play.people.deck.y,play.b.z)
    var mid := play.a.lerp(ground,.42)
    var aim := (ground+Vector3(side*.12,1.22,0.)).lerp(Vector3(mid.x,maxf(play.a.y,ground.y)+.85,mid.z),u)
    # See past a wide load to the host, without crossing the line of the throw.
    var close := Vector3(side*(4.3 if play.heavy else (3.56 if inside else 2.18)),1.02,-4.1)
    var wide := Vector3(side*(2.84 if play.heavy else 1.83),1.67,-5.4)
    var eye := aim+(close*push).lerp(wide,u)
    var people := AABB(ground+Vector3(-.9,0.,-.4),Vector3(1.8,1.9,.8))
    var truck := AABB(play.a+Vector3(-.8,-.3,-1.),Vector3(1.6,1.4,2.))
    _hold(camera,stop,stop.global_transform*eye,stop.global_transform*aim,aspect,stop.global_transform*people if u<.5 else stop.global_transform*people.merge(truck),absf(u-.5)*2.)

## The chosen angle, pulled back as far as it takes to keep the whole load in.
func _hold(camera: Lens, stop: Dock, eye: Vector3, aim: Vector3, aspect: float, keep := AABB(), keen := 1.) -> void:
    var axes := Basis.looking_at(aim-eye,Vector3.UP)
    var back := maxf(eye.distance_to(aim),_distance(axes,get_box(stop),aim,42.,aspect,0.))
    if keep.has_volume():back = maxf(back,lerpf(back,_distance(axes,keep,aim,42.,aspect,0.),keen))
    _place(camera,axes,aim,back,42.,aspect,0.)

## The turn of the lens is independent of screen size. A horizontal offset
## of .407 puts the subject 70.35% across the frame, clear of the receipt.
func _axes(direction: Vector3, aperture: float, aspect: float, offset: float) -> Basis:
    var x := offset*aspect*tan(deg_to_rad(.5*aperture))
    var unit := direction.normalized()
    var y := clampf(unit.y*sqrt(1.+x*x),-.949,.949)
    var z := sqrt(1.-y*y)
    var horizontal := Vector3(unit.x,0,unit.z).normalized()
    var axis := horizontal.rotated(Vector3.UP,atan2(x,z))*z+Vector3.UP*y
    return Basis.looking_at(-axis,Vector3.UP)

func _place(camera: Lens, axes: Basis, target: Vector3, distance: float, aperture: float, aspect: float, offset: float) -> void:
    subject=target
    var center := target-axes.x*(distance*offset*aspect*tan(deg_to_rad(.5*aperture)))
    camera.set_shot(center+axes.z*distance,center,aperture)

func _distance(axes: Basis, bounds: AABB, target: Vector3, aperture: float, aspect: float, offset: float) -> float:
    # Solve each side of the safe picture for the nearest acceptable lens
    # distance. Tall and wide loads have different constraints in perspective.
    var h := tan(deg_to_rad(aperture*.5))
    var w := h*aspect
    var left := lerpf(-.884,-.109,offset/.407)
    var right := .896
    var bottom := lerpf(.705,.77,offset/.407)
    var distance := .5
    for k in 8:
        var corner := bounds.get_endpoint(k)-target
        var z := corner.dot(axes.z)
        var x := corner.dot(axes.x)/w
        var y := corner.dot(axes.y)/h
        distance = maxf(distance,(x+right*z)/(right-offset))
        distance = maxf(distance,(-x-left*z)/(offset-left))
        distance = maxf(distance,z+y/.769)
        distance = maxf(distance,z-y/bottom)
    return distance+.055

func get_box(stop: Dock) -> AABB:
    var bottom := stop._base-Vector3(stop._size.x,0,stop._size.z)*.5
    return stop.item.global_transform*AABB(bottom,stop._size)

func _portrait(stop: Dock, time: float, sway: float) -> Vector3:
    var side := stop.side()
    var ray := Vector3(side*.839,.519,-.732)
    if stop.platform_robot():
        return Vector3(side,.028,side*.025*sway*sin(time*.37))
    if stop._kind in ["yard","fitted"] and stop._rig.vehicle_id==23:
        # A view down the walkway clears the high walls of the quarry bed.
        ray=Vector3(side*.58,.21,-1.)
    elif stop._kind=="fitted":
        ray = Vector3(side,.344,-.53) if stop.site_id not in ALCOVE else ray
        match stop.site_id:
            1271: ray = Vector3(side,.127,-.029)
            1284,1294,1319: ray = Vector3(side,.298,-.275)
            1280,1286,1287,1293,1302,1306,1312,1313: ray = Vector3(side*.63,.58,-.806)
            1303: ray = Vector3(side,.739,-.24)
    elif stop.toss and stop.toss.open_corner:
        ray=Vector3(side,.56,-.38)
    elif stop._kind=="pasture":
        # The animals face the barn. See their faces over the near rail
        # without crossing the far wall, even in the taller tablet frame.
        ray = Vector3(-side*.73,.48,-1.)
    elif stop._kind=="garage":
        ray = Vector3(side*.8,.347,.816)
    return ray.rotated(Vector3.UP,.051*sway*sin(time*.317))

func _launch(camera: Lens, stop: Dock, aspect: float, center: Vector3, bounds: AABB, dir: Vector3, time: float, sway: float) -> void:
    var rig:=stop.final_pad
    rig.seek(time)
    var pad:=stop.model.global_transform
    if time>=Pad.RETURN:
        # The returning camera catches the person who ordered this cargo.
        # Keep the engineer to the far side of the waving hand. The
        # console and boots have to share this shot with the prize tray.
        var seat:=pad*(rig.watch+Vector3(.0,1.16,-.31))
        var eye:=Vector3(1.,.153,.085-.15*maxf(.0,aspect-1.6)+.025*sway*sin(time*.434))
        var offset:=.292+.054*(1.-smoothstep(1.1,1.7,aspect))
        var axis:=_axes(pad.basis*eye,39.,aspect,offset)
        var distance:=lerpf(4.28,4.02,smoothstep(Pad.RETURN,Pad.RETURN+2.25,time))
        _place(camera,axis,seat,distance,39.,aspect,offset)
        # A print has space for both the pilot and the engineer. Aim
        # between their sightlines so the closer pilot stays in front.
        var ray_to_pilot:=seat-camera.position
        var engineer:=stop.greeters.host.global_position+Vector3.UP*1.15
        var pair:=ray_to_pilot.normalized().slerp(camera.position.direction_to(engineer),.31)
        subject=camera.position+pair*ray_to_pilot.length()
        rig.focus=seat
        return
    var from:=_axes(stop.global_basis*dir,42.,aspect,.407)
    var first:=_distance(from,bounds,center,42.,aspect,.407)
    var reel:=smoothstep(.24,1.46,time)
    var pan:=smoothstep(1.44,3.512,time)
    var zoom:=smoothstep(3.95,5.72,time)
    var sky:=maxf(.0,time-Pad.IGNITION)
    var climb:=Pad.altitude(time)
    var look:=center.lerp(pad*rig.payload,reel)
    # Fall back as the clamps release. After tower clearance the launcher
    # pulls ahead and flies out through the top of the composition.
    var track:=minf(69.,climb)
    if climb>43.:track=43.+26.*(1.-exp(-(climb-43.)/26.))
    var aim:=pad*Vector3(0,15.82+track,0)
    look=look.lerp(aim,zoom)
    var sweep:=Vector3(.87+.61*pan,.077-.276*pan,1.)
    var ray:=_axes(pad.basis*sweep,42.,aspect,.407)
    var heading:=from.slerp(ray,reel)
    var aperture:=lerpf(42.,43.85,zoom)
    var side:=-.48-.125*smoothstep(.0,5.5,sky)+.047*sin(time*.37)*sway
    var elevation:=-.085-.596*smoothstep(.0,78.,track)
    var orbit:=Vector3(side,elevation,1.)
    var final:=_axes(pad.basis*orbit,aperture,aspect,.407)
    var depth:=lerpf(first,17.55+3.87*pan,reel)
    depth=lerpf(depth,50.34+.18*track,zoom)
    _place(camera,heading.slerp(final,zoom),look,depth,aperture,aspect,.407)
    rig.focus=look
