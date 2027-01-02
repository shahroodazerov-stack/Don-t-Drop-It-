## One active errand, owned by Twist. All measurements, including the chalk
## marks seen on the road, use the same centreline as the wheels. The driver
## and the player see the same signals. Nothing here depends on frame rate.
extends RefCounted
const Errands:=preload("res://play/errands.gd")
const Premiere:=preload("res://play/premiere.gd")
var race:Premiere
const Conker:=preload("res://play/conker.gd")
var foal:Conker
const Flurry:=preload("res://play/flurry.gd")
var globe:Flurry
const Polarity:=preload("res://play/polarity.gd")
var field:Polarity
const Slew:=preload("res://play/slew.gd")
var motor:Slew
const Lunch:=preload("res://play/lunch.gd")
var lunch:Lunch
const Roost:=preload("res://play/roost.gd")
var roost:Roost
const THREE:=3
const CALLS:=["round","local","band","dynamo","relay","shoal","sling"]
const LEVER:=["round","band","hop","salvage","kettle","sling","crane","coil"]
const SENSOR:=["sail","slosh","lookout"]
## The lane changes on these two roads need the exit of the S bend.
## Distance in metres along the survey line of the assigned truck.
const GATE_POSTS:={
    1284:[79.,128.,182.,229.,307.,347.],
    1378:[45.,109.,163.,217.,310.]
}
const CAST:=21. ## metres from the first bubble to the hoop
const RAIL:=30. ## working length between the stops
const STARTER:=4.8
const STRIP:=15. ## length of the copper winding
const HOT:=.36
const HOP:=6.8
const GUST:=24.
const SHUT:=.94
var owner:WeakRef
var d:
    get:return owner.get_ref()
var rule:String
var rank:int
var stops:Array[Dictionary]=[]
var index:=0
var good:=0
var bad:=0
var streak:=0
var exact:=0
var pressed:=false
var sounding:=false
var clock:=-1.
var beat:=-1
var late:=0.
var strain:=0.
var risk:=0.
var peak:=0.
var warned:=false
var slow:=0.
var progress:=0.
var due:=0
var iron:=0
var wave:=Vector2.ZERO
var flow:=Vector2.ZERO
var furthest:=0.
var travelled:=0.
var last_spill:=0.
var pulse:=0.
var coasting:=0.
var opening_delay:=2.
var quiet:=0.
var _seed:=RandomNumberGenerator.new()

func _init(drive)->void:
    owner=weakref(drive)
    rule=drive.job.twist
    rank=drive.job.rank
    _seed.seed=int(drive.job.seed)+4189
    if rule=="flurry":
        globe=Flurry.new()
        globe.first=drive.route.start
        due=Flurry.TARGET
        drive.route.bays.clear()
    elif rule=="colt":
        foal=Conker.new()
        due=Conker.TOTAL
        drive.route.bays.clear()
    elif rule=="roost":
        roost=Roost.new()
        due=Roost.TOTAL
        drive.route.bays.clear()
    elif rule=="premiere":
        race=Premiere.new()
        drive.route.bays.clear()
    elif rule in ["stars","kettle"]:
        due=ALTITUDE.size() if rule=="stars" else 8
        drive.route.bays.clear()
    elif rule=="salvage":
        # The fraction on the dash is the actual three-star target.
        due=maxi(1,ceili((.64 if drive.job.key==32 else .73)*drive.world.tools))
        drive.route.bays.clear()
        for part in drive.world.obstacles:
            if part.type in ["iron","tool"]:drive.route.bays.append(Vector2(part.s,signf(part.x)))
    else:
        if rule=="coil":field=Polarity.new()
        if rule=="crane":motor=Slew.new()
        if rule=="sling":lunch=Lunch.new()
        _place(drive)

func _place(drive)->void:
    var road=drive.route
    road.bays.clear()
    var meters:float=road.distance
    var length:=4
    var first:=55.
    var last:=meters-32.
    match rule:
        "coil":length=Polarity.AT.size()
        "crane":length=Slew.AT.size()
        "band","lookout":
            first=27.
            last=meters-62.
        "sail","slosh":
            length=clampi(floori(meters/61.),4,10)
            first=45.
            last=meters-46.
        "span","hop":
            length=clampi(floori(meters/59.),4,10)
            first=47.
        "dynamo":
            last=meters-48.
        "relay":
            first=46.
            last=meters-RAIL-21.
    var shelter:Array[Vector2]=[]
    if rule=="sail":
        # Keep the whole gust and a full second of recovery clear of
        # unguarded bridges, passing traffic and people crossing the road.
        var recovery:=maxf(16.,drive.speed_limit)
        for section in road.stretches:
            if section.id in [644,645,1254,651,653,657]:
                shelter.append(Vector2(section.a-GUST-recovery,section.b+7.))
        for obj in drive.world.obstacles:
            if obj.type in ["park","animal","rolling","traffic"]:
                shelter.append(Vector2(obj.s-GUST-11.,obj.s+13.))
    # Leave the same first approach on retries. A short sequence can double
    # back to one side before crossing, unlike a regular left/right slalom.
    var side:float=1. if _seed.randf()>.5 else -1.
    var repeat:=_seed.randi_range(1,length-1)
    for i in length:
        if i!=0 and (i!=repeat or length<4) and (i<5 or _seed.randf()<.78):side=-side
        var at:float=road.start+lerpf(first,last,float(i)/(length-1))
        var span:=minf(27.,(last-first)/(length-1)*.38)
        var pick:=at
        var best:=INF
        for k in range(-floori(span),floori(span)+1):
            var s:=at+k
            if s<road.start+31. or s>road.finish-21.:continue
            if stops and s<stops[-1].s+_separation(drive):continue
            if shelter and _sheltered(s,shelter):continue
            var cost:=_cost(drive,s)+absf(k)
            if cost<best:
                pick=s
                best=cost
        # A quiet stretch makes a better change of pace than a blind turn.
        if best==INF and rule=="sail":continue
        if field:
            pick=road.start+float(Polarity.AT[i])*meters/308.
            side=Polarity.SIGNS[i]
        if motor:
            pick=road.start+float(Slew.AT[i])
            side=Slew.BANK[i]
        if rule=="sling":
            # Between the snow shed, summit dip, skier and truss bridge.
            pick=road.start+float([61.,161.,229.,327.][i])*meters/360.
        if rule=="span" and drive.job.key in GATE_POSTS and road.span==1.:
            pick=road.start+float(GATE_POSTS[drive.job.key][i])
        if rule=="dynamo" and drive.job.key==1351:
            # The service cars use the left lane. The two take-offs
            # lie 96 and 201 metres out. Keep both landings clear.
            pick=road.start+float([48.,142.,238.,282.][i])*meters/322.
            side=1. if i<2 or i==3 else -1.
        var width:float=minf(road.width(pick)-drive.width*.5,road.span*1.53)
        var x:=side*maxf(.75,width*.88) if rule in ["local","round","dynamo","span","relay","shoal"] else 0.
        # At the launch site the generator lines cross a pair of
        # railway points. The last two windings lead into the other lane.
        var turn:=.0
        if rule=="dynamo" and drive.job.zone==6 and i>=(1 if rank==3 else 2):
            turn=-x*(2. if rank==3 else 1.51)
        var tempo:=.76-.035*rank
        if i>=1:tempo+=_seed.randf_range(-.068,.07)
        var door:=pick+(4. if rule=="local" else .65)
        match rule:
            "round","local":road.bays.append(Vector2(door,side))
            "span","shoal","sling","coil":
                road.bays.append(Vector2(pick,-side))
                road.bays.append(Vector2(pick,side))
            "sail":road.bays.append(Vector2(pick,-side))
            "crane","hop":road.bays.append(Vector2(pick,side))
            "relay":
                for k in 6:road.bays.append(Vector2(pick+RAIL*k*.2,side))
            "dynamo":
                for f:float in [.0,.5,1.]:road.bays.append(Vector2(pick+STRIP*f,side))
        stops.append({"s":pick,"x":x,"side":side,"turn":turn,"tempo":tempo,"n":stops.size(),"door":door,
            "hit":false,"success":false,"time":-1.,"from":0.,"lane":0.,"grade":0.})
        if rule in ["relay","shoal"]:stops[-1].release=-1.
        if rule=="shoal":
            stops[-1].tempo=[1.71,2.27,1.6,1.975][i]
        if rule=="relay":
            stops[-1].speed=float([30,40,25,36][i])/3.6

func _sheltered(s:float,intervals:Array[Vector2])->bool:
    for zone in intervals:
        if s>=zone.x and s<=zone.y:return true
    return false

func _separation(drive)->float:
    match rule:
        "local":return 45.
        "relay":return 53.
        "shoal":return 42.
        "band","lookout":return minf(65.,drive.route.distance*.178)
        "hop":return 37.
        "sail":return GUST+10.
    return 33.

func _cost(drive,s:float)->float:
    var road=drive.route
    var tally:=0.
    var samples:=[-5.,.0,6.]
    if rule=="relay":samples.append_array([11.,16.,21.,26.,31.,35.])
    for distance in samples:
        var at:float=s+distance
        if rule=="dynamo":at+=STRIP*.5
        var id:int=road.road(at).id
        if id in road.TUNNELS:tally+=114.
        elif id in road.BRIDGES:tally+=45.
        elif id in road.JUNCTIONS or id>=1205:tally+=34.
        var bend:float=absf(road.bend(at))
        var grade:float=absf(road.grade(at))
        if rule in ["hop","local","relay","shoal"]:
            tally+=minf(bend*460.,68.)+minf(grade*98.,62.)
        else:tally+=minf(bend*168.,24.)+minf(grade*34.,16.)
    if rule=="shoal":
        for k in 3:tally+=minf(absf(road.bend(s-k*6.-7.))*191.,9.)
    for event in road.events:
        if absf(s-event.s)<12.:tally+=45.
    for gate in drive.world.gates:
        if absf(s-gate.s)<24.:tally+=70.
    for obj in drive.world.obstacles:
        if absf(s-obj.s)<(5. if obj.type=="break" else 18.):tally+=40.
    return tally

func reset(tuning:=1.)->void:
    if field:field.reset()
    if motor:motor.reset()
    if lunch:lunch.reset()
    if foal:foal.reset(d,tuning)
    if globe:globe.reset(d,tuning)
    if roost:roost.reset(d,tuning)
    if race:race.start(d,tuning)
    good=0
    bad=0
    streak=0
    exact=0
    index=0
    pressed=false
    sounding=false
    clock=-1.
    beat=-1
    late=0.
    strain=0.
    risk=0.
    peak=0.
    warned=false
    slow=0.
    progress=0.
    iron=0
    wave=Vector2.ZERO
    flow=Vector2.ZERO
    furthest=d.route.start
    travelled=0.
    last_spill=-10.
    pulse=0.
    coasting=0.
    opening_delay=2.
    quiet=0.
    batch=-1
    cooked=-INF
    snapped=-INF
    for stop in stops:
        stop.hit=false
        stop.success=false
        stop.time=-1.
        stop.from=0.
        stop.lane=0.
        stop.grade=0.
        if lunch:
            stop.flight=.0
            stop.throw_at=-INF
            stop.thrown=.0
        if rule in ["relay","shoal"]:stop.release=-1.

func next()->Dictionary:
    return stops[index] if index<stops.size() else {}

func gap()->float:
    return float(stops[index].s)-d.s if index<stops.size() else INF

func in_use()->bool:
    return rule in ["salvage","kettle"] or rule in LEVER and index<stops.size()

## Let a held brake keep the truck still as long as someone is climbing
## aboard, even after the normal reverse delay.
func hold_brake()->bool:
    return rule=="local" and absf(gap())<bay_length()+2. or rule=="lookout" and clock>=0.

func wait_for_clear()->bool:
    if index>=stops.size():return false
    return rule in ["local","lookout","relay","shoal"] and gap()<maxf(42.,(d.v+9.)*4.)

func repel()->bool:
    return rule=="salvage" and pulse>1.23+.41*(difficulty()-1.)

func scrap_reach(iron_item:bool)->float:
    if iron_item:return (3.71+.48*(difficulty()-1.))*minf(d.route.span,1.39)
    return (2.81-.67*(difficulty()-1.))*minf(d.route.span,1.39)

## The road coins bend into a receiving lane, then relax between duties.
func line(s:float)->float:
    for stop in stops:
        var delta:float=stop.s-s
        var end:float=-STRIP if rule=="dynamo" else 0.
        if rule=="relay":end=-RAIL
        if delta>31.:break
        if delta<end-15.:continue
        return wire(stop,-delta)*smoothstep(end-15.,end,delta)*(1.-smoothstep(12.,31.,delta))
    return 0.

## Success is three out of four. A good throw gives a tip, the fourth keeps
## the chain alive. Losing a chance only costs a star once it's unrecoverable.
func _settle(t,won:bool,why:String,quality:=.7)->void:
    var stop:=stops[index]
    stop.hit=true
    stop.success=won
    stop.time=d.time
    stop.from=d.s
    stop.lane=d.x
    stop.grade=quality if won else 0.
    index+=1
    if won:
        good+=1
        streak+=1
        var neat:=quality>=.90
        exact+=int(neat)
        t.pay((4. if neat else 2.)+minf(2.,.5*streak),why)
        d.emit("served",stop)
    else:
        bad+=1
        streak=0
        d.emit("passed",stop)
        var spare:=stops.size()-THREE if rule in CALLS else 0
        if bad>spare:
            d.grace=0.
            t.drop(rule,rule in CALLS or rule in ["crane","coil"])
    clock=-1.
    beat=-1
    late=0.
    slow=0.
    progress=0.
    peak=0.
    risk=0.
    warned=false
    quiet=0.

func difficulty()->float:
    var assistance:=.82 if d.steering_assist==d.TRAINING else 1.
    return clampf(d.twist.level*assistance,.52,1.72)

func cue()->bool:
    if not in_use():return false
    match rule:
        "coil":return field.cue(self)
        "crane":return motor.gap(self)<=Slew.LEAD and motor.ready(self)
        "sling":return lunch.ready()
        "kettle":return progress>=popping()
        "salvage":
            var item:=scrap()
            return not item.is_empty() and item.type=="iron" and item.s-d.s<maxf(4.,d.v*.87) and pulse<=0.
        "round":return close_enough() and on_side()
        "band":return beat>=1 and absf(clock-stops[index].tempo*2.)<=tolerance()
        "hop":
            var arrive:=gap()/maxf(4.,d.v)
            return d.v>=3. and arrive<=.73 and arrive>=.12 and not d.jumping
    return false

func throw_length()->float:
    return 5.55-2.6*(difficulty()-1.)

func close_enough()->bool:
    return absf(gap()-8.)<=throw_length()

func edge(stop:Dictionary={})->float:
    var line:=.44+.055*rank+1.06*(difficulty()-1.)
    # Mark the driver's side of the basket. Bigger trailers make the road
    # wider but can only steer so far in the length of the throwing box.
    if rule=="round":
        if not stop:stop=next()
        if stop:
            var shoulder:float=d.route.width(stop.s-8.)-d.width*.5
            return maxf(-.18,minf(line,minf(absf(stop.x)-.16,shoulder-.22)))
    return maxf(-.18,line*d.route.span)

func on_side()->bool:
    var allowance:=.173 if rule=="relay" and progress>0. else .0
    return index<stops.size() and d.x*stops[index].side>edge()-allowance

func tolerance()->float:
    return .235/difficulty()

func input(down:bool)->void:
    # A held horn is handy in a chase. Here a throw, reply or hop must come
    # from a fresh tap, including a tap shorter than a displayed frame.
    sounding=down and not pressed
    pressed=down
    if rule=="salvage" and sounding and pulse<=0.:
        pulse=2.35
        d.emit("reverse_poles")

func _throw(t,stop:Dictionary)->void:
    if sounding and gap()<=22. and late<=0.:
        if cue() or (t.boost>0. and gap()>0.):
            var quality:=1.-absf(gap()-9.)*.045-absf(d.x-stop.x)*.065
            _settle(t,true,"Bullseye" if quality>=.9 else "Delivered",quality)
            return
        late=.62
        d.emit("almost","Side" if not on_side() else "Wait")
    if gap()<.12:
        _settle(t,false,"")

## The starting pawl is tripped by the approaching truck. The same clock
## drives the pulleys on screen and the actual position of the receiver.
## Keep running after a catch so the last parcel can land on a moving cart.
func trolley(stop:Dictionary)->float:
    if stop.release<0.:return stop.s
    var age:float=maxf(.0,d.time-stop.release)
    var roll:float=stop.speed*(age*age/1.28 if age<.64 else age-.32)
    return stop.s+minf(RAIL+2.,roll)

func reach()->float:
    return 3.73-.98*(difficulty()-1.)

func margin()->float:
    return 2.42-1.48*(difficulty()-1.)

func transfer()->float:
    return .76+.35*(difficulty()-1.)

func abreast(stop:Dictionary)->bool:
    return stop.release>=0. and on_side() and not d.jumping and absf(trolley(stop)-d.s)<=reach() and absf(stop.speed-d.v)<=margin()

## A driver who is behind needs to close the gap, then settle at line speed.
func pedal(stop:Dictionary)->int:
    var diff:float=trolley(stop)-d.s
    var rate:float=stop.speed-d.v
    if under_way(stop):
        if diff< -reach():return -1 if rate<1.7 else 0
        if diff>reach():return 1 if rate> -1.7 else 0
    return int(signf(rate)) if absf(rate)>margin() else 0

func under_way(stop:Dictionary)->bool:
    return stop.release>=0. and d.time>=stop.release+.64

## One direction for both the enamel sign and the optional text strip.
func direction(stop:Dictionary)->String:
    if abreast(stop):return "check"
    var steer:=pedal(stop)
    if not on_side() and (gap()>10. or steer==0):return "back" if stop.side<0. else "right"
    return "down" if steer<0 else ("up" if steer>0 else "road")

func _relay(t,stop:Dictionary,dt:float)->void:
    if stop.release<0.:
        if gap()>STARTER:return
        stop.release=d.time
        d.emit("pulley")
    var travel:=trolley(stop)
    if travel>=stop.s+RAIL or d.s>stop.s+RAIL:
        _settle(t,false,"")
        return
    if abreast(stop):
        peak=maxf(peak,absf(travel-d.s)*.038+absf(stop.speed-d.v)*.049)
        var count:=floori(progress/transfer()*3.)
        progress+=dt
        quiet=0.
        if progress>=transfer():
            _settle(t,true,"Handoff",1.-peak)
        elif floori(progress/transfer()*3.)>count:d.emit("ratchet",count)
    else:
        quiet+=dt
        if quiet>.14:progress=maxf(0.,progress-1.35*dt)
    risk=smoothstep(.46,.93,(maxf(d.s,travel)-stop.s)/RAIL)

## Each toss describes a fixed arc, even if the truck stops. Check the
## centre of the bowl at the bottom of the arc. The other seal catches
## a missed fish, so the next attempt always starts with a clean road.
func splash_in(stop:Dictionary)->float:
    if stop.release<0.:return stop.tempo
    return stop.tempo-(d.time-stop.release)

func net()->Vector2:
    return Vector2(1.08-.54*(difficulty()-1.),3.19-1.48*(difficulty()-1.))

func under_ring(stop:Dictionary)->bool:
    return absf(stop.x-d.x)<net().x

func to_hoop(stop:Dictionary)->float:
    if stop.release<0.:return CAST/stop.tempo
    return maxf(0.,stop.s-d.s)/maxf(.061,splash_in(stop))

func _shoal(t,stop:Dictionary)->void:
    if stop.release<0.:
        if gap()>CAST:return
        stop.release=d.time
        d.emit("flip")
    var remaining:=splash_in(stop)
    var reach0:=net()
    var off:float=absf(d.x-stop.x)/reach0.x
    var predicted:float=(gap()-d.v*remaining)/reach0.y
    risk=smoothstep(.5,1.73,maxf(off,absf(predicted)))*(1.-smoothstep(.0,.97,remaining))
    if remaining>.0:return
    # Interpolate back to water contact, between two fixed simulation steps.
    var depth:float=absf(gap()-d.v*remaining)/reach0.y
    if off<1. and depth<1.:
        _settle(t,true,"In the bowl",1.-(off+depth)*.152)
    else:_settle(t,false,"")

func bay_length()->float:
    return 6.3-2.2*(difficulty()-1.)

func in_bay()->bool:
    return absf(gap())<bay_length() and on_side()

func stopping_distance()->float:
    return maxf(0.,d.v*d.v/(2.*maxf(2.,d.tune.brakes*d.tire_slip+.33)))

func _lift(t,_stop:Dictionary,dt:float)->void:
    if in_bay() and absf(d.v)<=2.7/difficulty():
        slow+=dt
        if slow>=.28:
            var quality:=1.-absf(gap())*.025-absf(d.v)*.026
            var receipt:="Right on time" if quality>=.9 else "Loaded"
            if d.job.cargo==336:receipt="All aboard" if quality>=.9 else "Hop in"
            _settle(t,true,receipt,quality)
            return
    else:slow=maxf(0.,slow-dt*1.5)
    if gap()< -bay_length():_settle(t,false,"")

## A call is timed in seconds. Open the first beat far enough from the
## next call for the response to finish even in a fast loaner.
func _band(t,stop:Dictionary,dt:float)->void:
    if clock<0.:
        if gap()>0.:return
        clock=0.
    clock+=dt
    var tempo:float=stop.tempo
    var next_beat:=mini(2,floori(clock/tempo))
    if next_beat>beat:
        beat=next_beat
        d.emit("knock",beat)
    if beat>0 and sounding and late<=0.:
        if cue() or t.boost>0.:
            var accuracy:=1.-absf(clock-tempo*2.)*.92
            _settle(t,true,"In time" if accuracy>=.9 else "Encore",accuracy)
            return
        late=.58
        d.emit("almost","Wait")
    if clock>2.*tempo+tolerance():_settle(t,false,"")

func opening()->float:
    return (.40+.08*rank+1.12*(difficulty()-1.))*minf(d.route.span,1.75)

func _span(t,stop:Dictionary)->void:
    if gap()>d.nose*.62:return
    var offset:float=d.x+sin(d.yaw)*minf(1.,d.nose*.32)
    var won:bool=offset*stop.side>=opening() or t.boost>0.
    if not won:
        d.v*=.72
        d.load_state.spin.x+=stop.side*.72
    _settle(t,won,"Clear",1.-absf(offset-stop.x)*.19)

func jump_height()->float:
    return minf(1.14,.49*difficulty()*difficulty())

func _hop(t,stop:Dictionary)->void:
    if sounding and gap()<24. and not d.jumping and late<=0. and d.v>=3.:
        if d.airborne and d.zrate<0.:d.zrate=0.
        d.launch(HOP,d.x)
        late=.89
        d.emit("spring",stop)
    if gap()>.06:return
    var won:bool=d.lift>=jump_height() or t.boost>0.
    if not won:d.v*=.68
    var height:float=clampf(d.lift*.72,0.,1.)
    _settle(t,won,"High hop" if height>=.9 else "Over",height)

## Only the parts of the copper rail that passed under the freewheeling
## truck count. Backing up and coasting over the same inch earns nothing.
func wire(stop:Dictionary,meters:float)->float:
    return float(stop.x)+float(stop.turn)*clampf(meters/STRIP,.0,1.)

func spread()->float:
    return (1.17/difficulty())*minf(d.route.span,1.3)

func contact()->bool:
    return index<stops.size() and absf(d.x-wire(stops[index],-gap()))<spread()

func copper()->float:
    return STRIP*clampf(.54+(difficulty()-1.)*.49,.37,.81)

func _dynamo(t,_stop:Dictionary,step:float)->void:
    if gap()>0.:return
    var thick:bool=t.boost>0.
    if (thick or contact()) and d.throttle<=.05 and not d.braking and not d.jumping:
        var old:=floori(progress/copper()*6.)
        progress+=minf(step,-gap())
        if old<6 and floori(progress/copper()*6.)>old:d.emit("lamp",old)
    if gap()< -STRIP:
        _settle(t,progress>=copper(),"Power on" if progress>STRIP*.84 else "Charge",progress/STRIP)

## The flag shows where the wind is blowing. On a wide road the truck's
## exposed area is bigger, but a trailer responds to the gust more slowly.
func wind()->float:
    if rule!="sail" or not d.twist or d.twist.boost>0. or index>=stops.size():return 0.
    var u:=-gap()/GUST
    var strength:float=stops[index].side*9.7*minf(d.route.span,1.53)
    return strength*smoothstep(0.,.25,u)*(1.-smoothstep(.71,1.,u))

func wind_limit()->float:
    return maxf(1.,d.route.width(d.s)-d.width*.48)*.77/difficulty()

func _sail(t,_stop:Dictionary,step:float)->void:
    if gap()>0.:return
    var across:float=absf(d.x)/wind_limit()
    if step>0. and t.boost<=0.:
        peak=maxf(peak,across)
        strain+=smoothstep(.83,1.23,across)*step/GUST
        risk=maxf(.76*smoothstep(.6,1.55,across),smoothstep(.08,.31,strain))
    if gap()< -GUST:
        _settle(t,strain<.31 or t.boost>0.,"Steady",1.-peak*.18)
        strain=0.

## The return wave is usually worse than the turn itself. Count actual
## overflow, with no penalty for the surface moving below the lip. Each
## stretch of dry road is a chance to earn back a little breathing room.
func dip() -> float:
    return .038*clampi(d.twist.FULL-d.twist.left,0,2)

func surface() -> Vector2:
    return wave*difficulty()*(1.-coasting*.22)

func _slosh(t,_stop:Dictionary,dt:float)->void:
    var p:=Vector2(.092*d.lateral,-.085*d.longitudinal)
    p+=Vector2(.67*d.camber,-.61*d.slope)
    var relief:float=clampf(d.tune.balance,.89,1.32)
    coasting=move_toward(coasting,1. if d.throttle<.08 and not d.braking else 0.,dt*3.1)
    var damping:=2.95+coasting*2.45
    flow+=((p/relief-wave)*19.4-flow*damping)*dt
    if d.impact>.06:flow+=Vector2(sin(d.time*12.),-1.)*d.impact*d.tune.cushion*2.6
    wave=(wave+flow*dt).limit_length(2.)
    if t.boost>0.:
        wave*=exp(-6.*dt)
        flow*=exp(-6.*dt)
    d.load_state.wave=wave
    # A shallower load has further to climb to reach the lip.
    var wet:=surface().length()/(1.+dip()/.248)
    # Side taps against a wall still spill under full throttle, even if the
    # wheels were pointing straight into a fence the whole time.
    if d.time-d.last_touch<.24 and d.v>6.:wet=maxf(wet,1.32)
    if wet>1. and t.boost<=0.:
        strain+=minf(1.,wet-1.)*dt*1.9
        quiet=0.
        if d.time-last_spill>.37:
            d.emit("slop",wave)
            last_spill=d.time
    else:
        quiet+=dt
        if d.v>2. and quiet>1.2:strain=maxf(0.,strain-dt*.082)
    peak=maxf(peak,wet)
    risk=maxf(smoothstep(.84,1.58,wet)*.8,strain)
    if strain>=1.:
        strain=0.
        peak=2.
        bad+=1
        flow*=.25
        wave*=.33
        t.drop("slosh")
    if gap()<=0.:
        # Measure smooth sections without consuming lives at fixed intervals.
        if peak<1. and travelled>18.:
            t.pay(3.,"Dry lid")
            good+=1
        peak=0.
        travelled=0.
        index+=1

func opening_time()->float:
    return opening_delay

func _lookout(t,_stop:Dictionary,dt:float)->void:
    if clock<0.:
        if gap()>0.:return
        clock=0.
        # Give every truck its own braking distance plus the driver's
        # reaction time. A light brake before the warning buys some margin.
        var speed:float=maxf(0.,d.v)
        var decel:=maxf(3.,d.tune.brakes*d.tire_slip+.33)
        opening_delay=maxf(1.1,(speed-.95)/decel+.34-(difficulty()-1.)*.45)
        d.emit("wake")
    clock+=dt
    var eyes:=clock-opening_time()
    if eyes>=0.:
        if not warned:
            d.emit("watch")
            warned=true
        if absf(d.v)>1.35/difficulty() and t.boost<=0.:strain+=dt
        risk=smoothstep(.0,HOT,strain)
    if eyes>=SHUT:
        _settle(t,strain<HOT or t.boost>0.,"Out of sight",1.-strain)
        strain=0.

func scrap()->Dictionary:
    for obj in d.world.obstacles:
        if obj.type in ["tool","iron"] and not obj.hit and obj.s>d.s-2.:return obj
    return {}

func _salvage(t)->void:
    for event in d.requests:
        if event[0]=="repelled":
            t.pay(3.,"Pushed away")
            continue
        if event[0]!="magnet":continue
        if event[1].type=="iron":
            iron+=1
            if t.boost<=0.:
                bad+=1
                d.grace=0.
                t.drop("salvage")
                if d.state!=d.RUNNING:return
        else:
            good+=1
            t.pay(1.75,"Tool")
    _count(t)

## A batch is heated by a belt from the axle. Waiting for the needle
## to touch brass doubles the yield, but it can go all the way round.
## Only fresh road turns the crank. A hill or a stall can save a batch.
const PAN:=[66.,78.,57.,79.,64.,71.]
var batch:=-1
var cooked:=-INF

func popping()->float:
    return .615+.093*(difficulty()-1.)

func butter()->float:
    return 1.-.185/difficulty()

func _popcorn(t,step_m:float)->void:
    var turn:float=PAN[(exact+bad)%PAN.size()]
    var before:=progress
    progress+=step_m/turn
    if progress>=popping() and before<popping():
        d.emit("rattle_pan")
    if progress>=butter() and before<butter():d.emit("butter")
    risk=smoothstep(butter(),1.,progress)
    if sounding and progress<popping() and late<=0.:
        # A little slack on the pawl for a tap right on the seam.
        late=.52
        if progress>=popping()-.019:progress=popping()
        else:d.emit("almost","Wait")
    if progress>=1. or sounding and cue():
        batch=0 if progress>=1. else (2 if progress>=butter() else 1)
        cooked=d.time
        if batch:
            good+=batch
            exact+=1
            streak+=1
            t.pay(6.5 if batch==2 else 2.5,"Double batch" if batch==2 else "Popcorn")
        else:
            bad+=1
            streak=0
        d.emit("popcorn",batch)
        progress=.0
        risk=.0
    _count(t)

## The drive shaft winds a tracking mount and pulls the film through
## the gate. Only fresh film counts. A downhill coast extends a clean
## exposure. Let the star leave the finder and the image starts to blur.
const ALTITUDE:=[30.,45.,24.,41.,26.,46.]
var snapped:=-INF

func sight()->float:
    return ALTITUDE[mini(good,ALTITUDE.size()-1)]/3.6

func aperture()->float:
    var steady:float=1.412 if d.twist.boost>.0 else 1.
    var glass:=2.044-1.263*(difficulty()-1.)
    # Start with a wide field on the brightest star of the six.
    if good==0:glass=maxf(glass,2.247)
    return steady*glass

func still()->bool:
    return good<due and absf(d.v-sight())<=aperture() and not d.airborne

func expose()->float:
    return 32.43+13.65*(difficulty()-1.)

func _stargaze(t,step_m:float)->void:
    if good<due:
        if still():
            var inches:float=step_m*(1.191 if t.boost>0. else 1.)
            progress+=inches
            if absf(d.v-sight())<.945:quiet+=inches
            if progress>=expose():
                var sharp:=quiet>=.61*expose()
                good+=1
                exact+=int(sharp)
                snapped=d.time
                progress=.0
                quiet=.0
                t.pay(7. if sharp else 4.,"Pin sharp" if sharp else "Star")
                d.emit("exposure",good)
        elif step_m>.0:
            var blur:=minf(progress,step_m*.602)
            quiet=maxf(.0,quiet-blur)
            progress-=blur
        risk=1.-smoothstep(.0,51.,d.route.finish-d.s-(due-good)*expose()+progress)
    else:risk=0.
    _count(t)

func servings()->int:
    return THREE if good>=due else (2 if good*2>=due else int(good>0))

func _count(t)->void:
    if d.s<d.route.finish:return
    var ceiling:=servings()
    while t.left>ceiling:
        if not t.drop(rule,true):break

func step(t,dt:float)->void:
    late=maxf(0.,late-dt)
    if globe:
        globe.step(d,t,self,dt)
        _count(t)
        return
    if foal:
        foal.step(d,t,self,dt)
        _count(t)
        return
    if roost:
        roost.step(d,t,self)
        return
    if race:
        race.finish(d,t,self)
        return
    if rule=="salvage":
        pulse=maxf(0.,pulse-dt)
        _salvage(t)
        return
    var step_m:=maxf(0.,d.s-furthest)
    furthest=maxf(furthest,d.s)
    travelled+=step_m
    if rule=="stars":
        _stargaze(t,step_m)
        return
    if rule=="kettle":
        _popcorn(t,step_m)
        return
    var stop:=next()
    if field:
        field.step(d,self,stop,dt)
        return
    if motor:
        motor.step(d,self,stop,dt,step_m)
        return
    if rule=="slosh":
        _slosh(t,stop,dt)
        return
    if not stop:return
    match rule:
        "relay":_relay(t,stop,dt)
        "shoal":_shoal(t,stop)
        "sling":lunch.step(d,self,stop,dt)
        "local":_lift(t,stop,dt)
        "round":_throw(t,stop)
        "band":_band(t,stop,dt)
        "span":_span(t,stop)
        "hop":_hop(t,stop)
        "sail":_sail(t,stop,step_m)
        "lookout":_lookout(t,stop,dt)
        "dynamo":_dynamo(t,stop,step_m)
