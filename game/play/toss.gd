## An ordinary load is thrown, not carried: hoisted off the deck, tottered about
## overhead and flung into the truck. At the other end the truck bucks it into
## the air and the courier gets under it just in time. Loads nobody could lift are
## jumped off the boardwalk instead, and shake the ground when they come down. Everything is an absolute
## function of seconds, so skipping and stepping agree. Units are metres in the
## stop's space, as in porter.gd.
extends RefCounted
const Porter:=preload("res://play/porter.gd")
const Greeters:=preload("res://play/greeters.gd")
const OUT:=3.45
const IN:=2.95
const PALM:=1.80 ## from the soles to a load held overhead
const APEX:=.72
const LAND:=2.66 ## pickup: the load meets the truck
const POP:=.36 ## delivery: the truck kicks it off
const CATCH:=1.
const DOWN:=2.44
const STOMP:=1.60 ## heavy pickup: both boots on the end of the boardwalk
var people:Greeters
var open_corner:=false
var a:=Vector3.ZERO ## under the load on the truck
var b:=Vector3.ZERO ## under the load on the deck
var truck:=Basis.IDENTITY
var stand:=Basis.IDENTITY
var half:=.5 ## of the load across the deck
var near:=.5 ## and along it
var heavy:=false ## too much for one person
var clear:=APEX ## how high it has to fly, over stakes and rails
var path:=Callable() ## at a landmark: the load's way in through the opening, 0 to 1
var shove:=.44 ## seconds to push the load in past the threshold
var _marks:=PackedFloat32Array()
var rest:=Vector3.ZERO ## where the two of them end up
var boards:Node3D ## the boardwalk, which gives under a stomp or a landing
var _boards_y:=0.

func _init(who:Greeters,planks:Node3D) -> void:
    people=who
    boards=planks
    if boards:_boards_y=boards.position.y

# A snow globe goes much further into the igloo than a tray into a hatch.
# Retime the fitted path by distance without cutting corners at either jamb.
func set_path(route:Callable) -> void:
    path=route
    var at:Transform3D=path.call(0.)
    var distances:=PackedFloat32Array([0.])
    const SAMPLES:=160
    for k in range(1,SAMPLES+1):
        var next:Transform3D=path.call(float(k)/SAMPLES)
        distances.append(distances[-1]+at.origin.distance_to(next.origin))
        at=next
    var metres:=distances[-1]
    shove=maxf(.44,metres/8.85)
    _marks.clear()
    if metres<.01:return
    # Leave some time for the turn in place and the final gentle set-down.
    for i in distances.size():
        _marks.append(lerpf(distances[i]/metres,float(i)/(distances.size()-1),.16))

func push_in(u:float) -> Transform3D:
    if not _marks.is_empty():
        var p:=lerpf(u,smoothstep(0.,1.,u),.24)
        var k:=clampi(_marks.bsearch(p),1,_marks.size()-1)
        var local:=inverse_lerp(_marks[k-1],_marks[k],p)
        u=(k-1+local)/(_marks.size()-1)
    return path.call(u)

func length(inbound:bool) -> float:
    var more:=shove if path.is_valid() else 0.
    if heavy:return (2.35 if inbound else 3.05)+more
    return IN+more if inbound else OUT

## Pickup: when the load leaves the deck, and when it meets the truck.
func fly() -> float:
    return STOMP if heavy else 2.12

func land() -> float:
    return STOMP+.66 if heavy else LAND

static func over(t:float,from:float,to:float) -> float:
    return smoothstep(from,to,t)

## Fast out, past the mark and back.
static func snap(t:float,from:float,to:float) -> float:
    var u:=clampf((t-from)/(to-from),0.,1.)-1.
    return 1.+u*u*(1.8*u+.8)

func _arc(from:Vector3,to:Vector3,u:float) -> Vector3:
    return from.lerp(to,u)+Vector3.UP*clear*(1.-pow(absf(2.*u-1.),3. if clear>1. else 2.))

func _palms(load:Vector3,weight:float,low:float) -> void:
    var hero:=people.hero
    var p:Vector3=hero.transform.affine_inverse()*load
    for tag in ["_L","_R"]:
        var x:=-.34 if tag=="_L" else .34
        hero.reach(tag,p+Vector3(x,lerpf(-.01,.10,low),lerpf(0.,-half+.06,low)),weight)

func _hero(at:Vector3,yaw:float) -> void:
    people.hero.transform=Transform3D(Basis(Vector3.UP,yaw),at)

func _host(load:Vector3,clip:String,mood:String,up:=0.) -> void:
    var host:=people.host
    # Keep the two silhouettes apart. At a fitted door the greeter
    # stands just clear of the truck, otherwise on the far end of the skids.
    var feet:=people.deck.y+(boards.position.y-_boards_y if boards else 0.)
    var from:=Vector3(b.x+people.side*(people.span.x*.5-.35),feet,b.z+near+.72)
    if path.is_valid():
        var line:=maxf(absf(b.x)-half-.19,people.kerb+.42)
        from=Vector3(-people.side*line,.0,b.z+near+.97)
    host.hop=.35*sin(up*PI)
    # A tall delivery hides somebody celebrating behind the far end.
    # On the open boards land the hop on the corner facing the camera.
    var corner:=from.x if open_corner else rest.x-people.side*.1
    host.position=from.lerp(Vector3(corner,feet,b.z+near+.42),up)+Vector3.UP*host.hop
    var way:Vector3=load-host.position
    # Watching the load, but never with their back to you.
    host.rotation.y=lerp_angle(atan2(way.x,way.z),_viewer(),.45+.36*up if open_corner else .45)
    host.play(clip,.14)
    host.mood=mood

func _viewer() -> float:
    return atan2(people.side*.72,-.72)

## The boards drop away and spring back.
func _bounce(t:float,when:float) -> float:
    var dip:=-.13*sin((t-when)*19.)*exp(-(t-when)*6.5) if t>when else 0.
    if not boards:return 0.
    boards.position.y=_boards_y+dip
    return dip

static func _hop(t:float,from:float,to:float,height:float) -> float:
    var u:=clampf((t-from)/(to-from),0.,1.)
    return 4.*height*u*(1.-u)

## Heave at it, get nowhere, jump on the end of the boards instead.
func _launch(t:float) -> Transform3D:
    var feet:=people.deck.y+_bounce(t,STOMP)
    var hero:=people.hero
    var strain:=over(t,.20,.38)*(1.-over(t,.84,.92))
    var p:=b+Vector3(0.,strain*.012*absf(sin(t*31.)),strain*.02*sin(t*47.))
    var pose:=stand
    if t>STOMP:
        var u:=clampf((t-STOMP)/(land()-STOMP),0.,1.)
        p=_arc(b,a,u)
        pose=stand.slerp(truck,over(u,.15,.9))
    var at:=Vector3(b.x,feet,b.z-near-lerpf(.40,.62,over(t,.88,1.02)))
    hero.hop=_hop(t,1.12,STOMP,.95)
    at.y+=hero.hop
    _hero(at,lerp_angle(0.,_viewer(),over(t,.90,1.08)*(1.-over(t,1.72,1.9)*.55)+over(t,2.3,2.5)*.55))
    if t<.16:hero.play("idle",.1)
    elif t<.88:hero.play("heave",.08,.7)
    elif t<1.12:hero.play("tap",.1)
    elif t<STOMP+.1:hero.play("flag",.06)
    elif t<land()+.1:hero.play("gasp",.1)
    else:hero.play("thumb",.1)
    hero.mood="Happy" if t<.2 else ("Grit" if t<STOMP+.1 else ("Wide" if t<land() else "Cheer"))
    _shove(over(t,.16,.30)*(1.-over(t,.84,.92)))
    _host(b if t<STOMP else p,"idle" if t<1. else ("gasp" if t<land()+.1 else "cheer"),"Happy" if t<1. else ("Gasp" if t<land()+.1 else "Cheer"))
    var leap:=_hop(t,STOMP,STOMP+.34,.30)
    people.host.hop+=leap
    people.host.position.y+=leap
    return Transform3D(pose,p)

func _shove(weight:float) -> void:
    var hero:=people.hero
    for tag in ["_L","_R"]:
        hero.reach(tag,hero.transform.affine_inverse()*Vector3(b.x+(.26 if tag=="_L" else -.26),hero.position.y+1.02,b.z-near),weight)

## The truck kicks it off, it lands like a dropped safe and everybody leaves the ground.
func _crash(t:float) -> Transform3D:
    var feet:=people.deck.y+_bounce(t,CATCH)
    var hero:=people.hero
    var p:=a
    var pose:=truck
    if t>=POP:
        var u:=clampf((t-POP)/(CATCH-POP),0.,1.)
        p=_arc(a,Vector3(b.x,people.deck.y,b.z) if path.is_valid() else b,u)
        pose=truck.slerp(stand,over(u,.15,.9))
    var late:=0.
    if t>CATCH:
        p.y+=feet-people.deck.y
        if path.is_valid():
            # Bounces off the pavement and in through the opening.
            late=shove
            var up:=clampf((t-CATCH)/.36,0.,1.)
            p.y=lerpf(p.y,b.y,1.-(1.-up)*(1.-up))
            if up>=1.:return _enter(t,CATCH+.36,_crash_people.bind(t,p,feet,late))
    _crash_people(t,p,feet,late)
    return Transform3D(pose,p)

func _enter(t:float,from:float,act:Callable) -> Transform3D:
    act.call()
    return push_in(clampf((t-from)/shove,0.,1.))

func _crash_people(t:float,p:Vector3,feet:float,late:float) -> void:
    var hero:=people.hero
    var back:=over(t,.42,.80)
    hero.hop=_hop(t,.42,.80,.18)+_hop(t,CATCH,CATCH+.46,.55)
    _hero(Vector3(rest.x-people.side*.1,feet+hero.hop,b.z-near-lerpf(.35,.45,back)),
        lerp_angle(people.side*PI*.42,_viewer(),over(t,CATCH+.42,CATCH+.72)))
    if t<.3:hero.play("shoo",.1)
    elif t<CATCH+.5:hero.play("gasp",.08)
    else:hero.play("dust",.12)
    hero.mood="Happy" if t<.3 else ("Gasp" if t<CATCH+.5 else "Cheer")
    _host(p,"idle" if t<POP else ("gasp" if t<CATCH+.5 else "cheer"),"Happy" if t<POP else ("Gasp" if t<CATCH+.5 else "Cheer"),over(t,CATCH+.62,CATCH+.98))
    var leap:=_hop(t,CATCH,CATCH+.40,.42)
    people.host.hop+=leap
    people.host.position.y+=leap

func out(t:float) -> Transform3D:
    if heavy:return _launch(t)
    var side:=people.side
    var feet:=people.deck.y
    var hero:=people.hero
    var high:=Vector3(b.x,feet+PALM,b.z)
    var up:=snap(t,.66,.92)
    var strain:=over(t,.36,.60)*(1.-over(t,.62,.68))
    var sway:=sin((t-1.02)*TAU/.72)*over(t,1.02,1.2)*(1.-over(t,1.72,1.86))
    var wind:=over(t,1.86,2.06)
    var p:=b.lerp(high,up)+Vector3(sway*.24,strain*(.05+.012*sin(t*70.))-.14*wind,0.)
    p.x-=side*.24*wind
    p.y-=.10*over(t,.90,1.02)*(1.-over(t,1.02,1.3))
    var tilt:=sway*.19+.016*strain*sin(t*62.)+side*.20*wind
    var pose:=stand
    if t>2.12:
        var u:=clampf((t-2.12)/(LAND-2.12),0.,1.)
        p=_arc(p,a,u)
        tilt=side*.20*(1.-u)-side*.26*sin(u*PI)
        pose=stand.slerp(truck,over(u,.1,.85))
    var under:=over(t,.68,.90)
    var at:=Vector3(b.x+sway*.30-side*(half+.24)*(1.-under),feet,b.z)
    at.x-=side*.10*wind*(1.-over(t,2.1,2.3))
    var yaw:=lerp_angle(side*PI*.5,side*PI*.62,over(t,.9,1.2))
    yaw=lerp_angle(yaw,_viewer(),over(t,2.72,2.98))
    _hero(at,yaw)
    if t<.18:hero.play("idle",.1)
    elif t<1.26:hero.play("hoist",.08)
    elif t<1.86:hero.play("totter",.12,1.)
    elif t<2.80:hero.play("fling",.07)
    else:hero.play("thumb",.12)
    hero.mood="Basis" if t<.2 else ("Grit" if t<1. else ("Worry" if t<1.86 else ("Grit" if t<2.2 else ("Wide" if t<LAND else "Cheer"))))
    _palms(p,over(t,.18,.34)*(1.-over(t,2.10,2.16)),1.-over(t,.66,.80))
    _host(p,"idle" if t<.4 else ("worry" if t<1.9 else ("gasp" if t<LAND+.1 else "cheer")),"Happy" if t<.6 else ("Worry" if t<1.9 else ("Gasp" if t<LAND+.1 else "Cheer")))
    return Transform3D(Basis(Vector3.BACK,tilt)*pose,p)

func inside(t:float) -> Transform3D:
    if heavy:return _crash(t)
    var side:=people.side
    var feet:=people.deck.y
    var hero:=people.hero
    var high:=Vector3(b.x,feet+PALM,b.z)
    var p:=a
    var pose:=truck
    var tilt:=0.
    # Hopping about under the shadow of it, then the catch, then the long wobble.
    var dither:=sin(t*17.)*over(t,.30,.42)*(1.-over(t,.80,.96))
    var sway:=sin((t-CATCH)*TAU/.68)*over(t,CATCH+.12,CATCH+.34)*(1.-over(t,1.86,2.04))
    if t>=POP:
        var u:=clampf((t-POP)/(CATCH-POP),0.,1.)
        p=_arc(a,high,u)
        tilt=side*.30*sin(u*PI)
        pose=truck.slerp(stand,over(u,.15,.9))
    if t>CATCH:
        var sink:=over(t,CATCH,CATCH+.11)*(1.-.62*over(t,CATCH+.13,CATCH+.42))
        p=high+Vector3(sway*.24,-.23*sink,0.)
        tilt=sway*.21
        var u:=clampf((t-2.06)/(DOWN-2.06),0.,1.)
        p=p.lerp(b,u*u)
        tilt*=1.-u
    var lower:=over(t,2.02,2.22)
    var indoors:=path.is_valid()
    var late:=shove if indoors else 0.
    # At a landmark the courier comes round to the road side and shoves it in.
    var way:=-1. if indoors else 1.
    _hero(Vector3(b.x+dither*.13+sway*.30,feet,b.z)-Vector3(way*side*(half+.24)*lower,0.,0.),lerp_angle(side*PI*.5*(1.-2.*lower if indoors else 1.),_viewer(),.3*over(t,CATCH,1.3)*(1.-lower)))
    # A skip round to the front, so the load never hides the celebration.
    var skip:=over(t,DOWN+late+.12,DOWN+late+.42)
    hero.hop=.30*sin(skip*PI)
    hero.position=hero.position.lerp(Vector3(rest.x-side*.1,feet,b.z-near-.45),skip)+Vector3.UP*hero.hop
    if t>DOWN+late+.1:hero.rotation.y=lerp_angle(way*side*PI*.5,_viewer(),over(t,DOWN+late+.1,DOWN+late+.36))
    if t<.56:hero.play("gasp" if t>.12 else "idle",.1)
    elif t<1.62:hero.play("snatch",.07)
    elif t<2.04:hero.play("totter",.12,1.06)
    elif t<DOWN+late+.30:hero.play("set_down" if not indoors else ("shoo" if t>DOWN-.1 else "carry"),.08)
    else:hero.play("dust",.1)
    hero.mood="Happy" if t<.15 else ("Gasp" if t<CATCH else ("Grit" if t<1.35 else ("Worry" if t<DOWN else "Happy")))
    var hold:=over(t,CATCH-.10,CATCH)*(1.-over(t,DOWN+late*.4,DOWN+late*.4+.1))
    var there:=Transform3D(Basis(Vector3.BACK,tilt)*pose,p)
    if indoors and t>DOWN:
        there=push_in(clampf((t-DOWN)/shove,0.,1.))
        p=there.origin
    if lower<=0. or not indoors:_palms(p,hold,over(t,2.06,2.28))
    else:
        for tag in ["_L","_R"]:
            hero.reach(tag,hero.transform.affine_inverse()*Vector3(p.x+side*half,clampf(p.y+.25,.7,1.7),p.z+(.3 if tag=="_L" else -.3)*side),hold)
    _host(p,"idle" if t<POP else ("gasp" if t<1.5 else ("worry" if t<DOWN else "cheer")),"Happy" if t<POP else ("Gasp" if t<1.5 else ("Worry" if t<DOWN else "Cheer")),over(t,DOWN+late+.1,DOWN+late+.45))
    return there

func settle(till:float,joy:int) -> void:
    people.hero.rotation.y=_viewer()
    if till>.22:Porter.party(people.hero,till-.22,joy)
    var clip:String=["clap","cheer","flag"][joy-1] if till<4. else ("clap" if joy>2 and till<7. else "sway")
    if people.launch and till>1.64:
        _lookout(till,clip)
    else:_host(b,clip,"Cheer" if till<4. else "Happy",1.)

## When the nose cone clears the deck, walk to the courier's end to
## watch the launch. Ease into a steady stride, then back out to a stop.
func _lookout(till:float,clip:String) -> void:
    var t:=clampf((till-1.88)/4.6,.0,1.)
    var walking:=t>.0 and t<1.
    _host(b,"walk" if walking else clip,"Happy",1.)
    var host:=people.host
    var travel:=Vector3(-.78,.0,people.hero.position.z+1.34-host.position.z)
    var ease:=.08
    var progress:=t-ease*.5
    if t<ease:progress=t*t/(2.*ease)
    elif t>1.-ease:progress=1.-ease-(1.-t)*(1.-t)/(2.*ease)
    host.position+=travel*progress/(1.-ease)
    var turn:=smoothstep(1.64,2.,till)*(1.-smoothstep(6.29,6.72,till))
    host.rotation.y=lerp_angle(host.rotation.y,atan2(travel.x,travel.z),turn)
    if walking:
        var speed:=travel.length()/(4.6*(1.-ease))*minf(1.,minf(t,1.-t)/ease)
        host.player.speed_scale=maxf(.38,speed/Greeters.Actor.STRIDE)
