## The valley lift and mail flights. Use world metres and absolute simulation
## time so that an open photo screen or a pause cannot move the passengers.
extends Node3D
const Fleet:=preload("res://inspection/traffic.gd")
const Street:=preload("res://inspection/street.gd")
const Rig:=preload("res://play/rig.gd")
const Course:=preload("res://play/course.gd")
const Valley:=preload("res://play/valley.gd")
const CABLE:=Color("343243")
const RED:=Color("cc4736")
const STEEL:=Color("626880")
const SNOW:=Color("ebe5cc")
const CHAIR:=976
const HELI:=1200
const POST:=1201
const BALLOON:=1202
const CAR:=1203
const TURN_RADIUS:=160.
const BANK_LIMIT:=.61
const PASS_TIME:=3.76
const DRIFT:=6.8
var speed:=0.
var r:Course
var world:Valley
var fleet:Fleet
var props:Street
var midpoint:=Vector3.ZERO
var station:=.0
var across:=Vector3.ZERO
var axis:=Vector3.ZERO
var lifts:Array[Dictionary]=[]
var road_clearance:=INF
var under_wire:=INF
var aircraft:Node3D
var flight_id:=0
var flight_station:=.0
var target:=Vector3.ZERO
var bearing:=Vector3.ZERO
var departure:=-1.
var touchdown:=-1.
var pull_away:=false
var overflight:=false
var sounds:Array=[]
var last_update:=-100.

func build(field:Valley,town) -> void:
    name="Skyline"
    world=field
    r=field.r
    fleet=Fleet.new(r.db)
    props=town.street
    var key:=int(r.job.key)
    if r.job.zone==3:
        _pass(town)
        if key in [29,30] or key%5==2:flight_id=HELI
    elif r.job.zone==0:
        if key==0 or key%3==0:flight_id=BALLOON
        elif key%3==2:flight_id=POST
    elif r.job.zone==6 and key!=55:
        flight_id=HELI if key%2 else POST
    elif r.job.zone==1 and key%2==1:
        flight_id=HELI
    elif r.job.zone==2 and key%3==1:
        flight_id=POST
    elif r.job.zone==4 and key%2:
        flight_id=BALLOON
    elif key==41:
        flight_id=POST
    if flight_id:
        _fly(town)

# View from 35–75 metres before the crossing. Prefer roads that point
# towards it without a hairpin, tunnel or low landmark cutting in front.
func _sight(s:float) -> float:
    var score:=.0
    var mark:=r.at(s)
    for gap in [37.,57.,74.]:
        var at:=maxf(r.start,s-float(gap))
        var pt:=r.at(at)
        var view:=(mark-pt).normalized()
        var dir:=r.tangent(at,4.)
        score+=pow(maxf(.0,1.-dir.dot(view)),.73)*141.
        if r.road(at).id in Course.TUNNELS+[652,661]:score+=93.
        score+=maxf(.0,(view.y-dir.y)*194.)
    for e in r.events:
        if e.id and s-e.s>-.4 and s-e.s<70.:score+=104.
    for gate in r.stops:
        if gate.s<s and gate.s>s-58.:score+=57.
    return score

func _pass(town) -> void:
    # Fit footings to the ground on either side of a real, open stretch.
    # The tall freight route gets a correspondingly higher line.
    var preferred:=r.start+r.distance*(.36 if r.job.key%2==0 else .61)
    var best:=INF
    var feet:Array[Vector3]=[]
    for section in r.stretches:
        if section.id not in [625,629,626,630]:continue
        var s:=float(section.x)
        if s<r.start+51. or s>r.finish-47.:continue
        var rating:=absf(s-preferred)*.31+_sight(s)
        if rating>best:continue
        var clear:=true
        for g in r.events:
            if absf(g.s-s)<12.:clear=false
        if not clear:continue
        for dist in [15.,20.,26.,31.]:
            var a:=world.ground(s,-dist)
            var b:=world.ground(s,dist)
            if minf(a.y,b.y)<world.lake_height+.17:continue
            if not town.space(a,3.9) or not town.space(b,3.9):continue
            if maxf(a.y,b.y)-r.at(s).y>14.:continue
            best=rating
            station=s
            feet=[a,b]
            break
    if not feet:return
    axis=r.tangent(station)
    axis.y=.0
    axis=axis.normalized()
    across=axis.cross(Vector3.UP)
    var height:=r.at(station).y
    var clearance:=9.48 if not r.wide else 13.
    if r.config.truck==23:clearance=11.6
    clearance=maxf(clearance,float(r.db.assets[r.job.cargo].size[1])+7.6)
    # The higher post always sits on the uphill bank, to the driver's right.
    var low:=maxf(height+clearance,feet[0].y+7.6)
    var high:=maxf(low+3.1,feet[1].y+7.74)
    if (high-low)>feet[0].distance_to(feet[1])*.28:low=high-7.8
    var start:=feet[0]
    var end:=feet[1]
    start.y=low
    end.y=high
    midpoint=(start+end)*.5
    for index in 2:
        var pin:=start if not index else end
        _tower(pin,feet[index])
        town.used(feet[index],4.16)
        var f:=axis*(2.08 if not index else -2.08)
        var p:=(start if not index else end)+f
        var q:=(end if not index else start)+f
        _bar(p,q,.047,CABLE)
        var id:=CAR if r.job.key%3!=1 or r.job.key==28 else CHAIR
        var car:Node3D
        if id==CAR:
            car=fleet.spawn(id)
            fleet.ride(car,"Uphill_L" if index else "Valley_R")
            if r.job.night:fleet.lights(car)
        else:
            car=props.prop(CHAIR)
        add_child(car)
        town._cull(car,121.)
        var actor:={"node":car,"a":p,"b":q,"id":id,"pin":pin}
        lifts.append(actor)
        for n in 41:
            var z:=float(n)/40.
            var mount:=p.lerp(q,z)
            var below:=world.elevation(mount)
            var gap:=mount.y-(4.92 if id==CAR else 3.82)
            if absf((mount-midpoint).dot(across))<r.span*3.6:
                road_clearance=minf(road_clearance,gap-maxf(height,below))
            under_wire=minf(under_wire,gap-below)
    _lift(.0)

func _bar(a:Vector3,b:Vector3,radius:float,hue:Color) -> void:
    var post:=Rig.cylinder(self,a,b,radius,hue)
    post.visibility_range_end=162.
    post.lod_bias=.6
    post.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _tower(top:Vector3,base:Vector3) -> void:
    # Twin sheaves pass on the outer edges of the crossarm.
    var root:=base-Vector3.UP
    _bar(root,base+Vector3.UP*1.7,.64,STEEL)
    _bar(base+Vector3.UP*1.7,top,.296,RED)
    _bar(top-Vector3.UP*3.8,top-Vector3.UP*3.02,.31,SNOW)
    _bar(top-Vector3.UP*1.95,top-Vector3.UP*1.17,.31,SNOW)
    _bar(top-Vector3.UP*.29-axis*2.21,top-Vector3.UP*.29+axis*2.21,.16,STEEL)
    for sign_z:float in [-1.,1.]:
        var point:=top-Vector3.UP*.29+axis*2.08*sign_z
        _bar(top-Vector3.UP*1.7,point,.128,RED)
        _bar(point-axis*.14,point+axis*.14,.278,CABLE)
        _bar(point-axis*.16,point+axis*.16,.184,SNOW)

func _lift(t:float)->void:
    var z:=.5-.408*cos(t*.263)
    for item in lifts:
        var model:Node3D=item.node
        if int(item.id)==CHAIR:
            props.hang(model,item.a,item.b,z)
        else:
            var along:Vector3=item.b-item.a
            along.y=.0
            model.basis=Basis.looking_at(along,Vector3.UP,true)*Basis(Vector3.BACK,.026*sin(t*.82))
            Fleet.align_socket(model,"Wire",item.a.lerp(item.b,z))

func _fly(town) -> void:
    # A short straight approach gives the pilot a place in the driver's view.
    # Route geometry and the intended horizon set the heading of each pass.
    var desired:=.76 if lifts else (.52 if flight_id==BALLOON else .56)
    var wanted:=r.start+desired*r.distance
    var cost:=INF
    var wind:=1. if int(r.job.key)%2 else -1.
    for strip in r.stretches:
        var s:=float(strip.x)
        if s<r.start+116. or s>r.finish-36.:continue
        if strip.id in Course.TUNNELS+[652,661,1219]:continue
        var approach:=r.tangent(s-52.,4.1)
        var view:=(r.at(s)-r.at(s-52.)).normalized()
        var score:=absf(s-wanted)*.31+141.*absf(1.-view.dot(approach))+_sight(s)
        for block in r.stretches:
            if block.b<s-117. or block.a>s+14.:continue
            if block.id in Course.TUNNELS+[652,661,1219]:score+=395.
        if absf(s-station)<75.:score+=248.
        if score>cost:continue
        cost=score
        flight_station=s
        var tangent:=r.tangent(s,5.)
        tangent.y=.0
        tangent=tangent.normalized()
        bearing=tangent.cross(Vector3.UP)*wind
        target=r.at(s)
    if flight_station==0.:
        flight_id=0
        return
    # Rise clear of tall terrain at both ends of the flight.
    var lift:=6. if flight_id==BALLOON else 14.4 if flight_id==HELI else 13.8
    target.y+=lift
    speed=18.6 if flight_id==HELI else 26.8
    if flight_id==BALLOON:
        # Place the basket near the waterfall in the opening shot. The
        # envelope must stay above the ledge, even at the bottom of its drift.
        target+=bearing*17.
        if r.job.key==0:
            flight_station=r.start+152.
            target=r.at(flight_station,1.4)+Vector3.UP*6.85
    for k in range(-2,3) if flight_id==BALLOON else range(-21,28):
        var distance_m:float=k*(DRIFT*.5 if flight_id==BALLOON else 5.)
        var offset:=_offset(distance_m)
        var spot:=target+offset
        for u in [0.,-5.,5.]:
            var floor_y:=world.elevation(spot+bearing.cross(Vector3.UP)*u)
            var margin:=4.1 if flight_id==BALLOON else 5.6
            target.y=maxf(target.y,floor_y+margin-offset.y)
    for spring in town.springs:
        var top:Vector3=spring.position+Vector3.UP*(spring.ledge+1.)
        if flight_id==BALLOON:
            if (target-top).length()<22.:
                target.y=maxf(target.y,top.y+2.3)
        elif absf((top-target).dot(bearing.cross(Vector3.UP)))<26.:
            target.y=maxf(target.y,top.y+5.)
    aircraft=fleet.spawn(flight_id)
    if flight_id==POST:fleet.ride(aircraft,"Cockpit")
    if flight_id==BALLOON:fleet.ride(aircraft,"Ride")
    add_child(aircraft)
    town._cull(aircraft,194.)
    if flight_id==BALLOON:
        aircraft.basis=Basis.looking_at(bearing,Vector3.UP,true)
        aircraft.position=target
        if r.job.night:fleet.lights(aircraft,true)
    else:
        aircraft.hide()

# Arc length gives both heading and position. Follow the tangent once
# outside the turn and climb into the mist at either end.
func _offset(metres:float) -> Vector3:
    if flight_id==BALLOON:return bearing*metres
    var a:=clampf(metres/TURN_RADIUS,-BANK_LIMIT,BANK_LIMIT)
    var turn:=bearing*TURN_RADIUS*sin(a)-bearing.cross(Vector3.UP)*TURN_RADIUS*(1.-cos(a))
    var straight:=bearing.rotated(Vector3.UP,a)*(metres-TURN_RADIUS*a)
    return turn+straight+Vector3.UP*(.46*sin(metres*.041)+.00174*metres*metres)

func _flight(seconds:float,station_m:float) -> void:
    var delta:=flight_station-station_m
    if flight_id==BALLOON:
        # A gentle drift in the updraft. The basket stays under the envelope.
        aircraft.position=target-bearing*DRIFT*sin(seconds*.103) + Vector3.UP*.97*sin(seconds*.432)
        aircraft.rotation.z=.044*sin(seconds*.51)
        fleet.drive(aircraft,.0,.0,seconds)
        return
    if touchdown>=.0 and delta<148.:return
    if delta>148.:
        departure=-1.
        touchdown=-1.
        overflight=false
        aircraft.hide()
        return
    if departure<.0:
        if delta>124.:return
        departure=seconds
    var elapsed:=seconds-departure
    if elapsed>=9.7:
        touchdown=seconds
        aircraft.hide()
        return
    var t:=elapsed-PASS_TIME
    var distance_m:=speed*t
    var angle:=clampf(distance_m/TURN_RADIUS,-BANK_LIMIT,BANK_LIMIT)
    var path:=bearing.rotated(Vector3.UP,angle)
    var point:=target+_offset(distance_m)
    aircraft.transform=Transform3D(Basis.looking_at(path,Vector3.UP,true)*Basis(Vector3.BACK,-.074-.211*(1.-smoothstep(.5,.67,absf(angle))))*Basis(Vector3.RIGHT,-.01-.00332*distance_m),point)
    aircraft.show()
    fleet.drive(aircraft,distance_m,angle,seconds)
    if not overflight and t>=(-2.93 if flight_id==POST else -3.15):
        overflight=true
        sounds.append([&"rotor" if flight_id==HELI else &"biplane",target])

func reset() -> void:
    departure=-1.
    touchdown=-1.
    overflight=false
    pull_away=false
    last_update=-100.
    sounds.clear()
    if aircraft and flight_id!=BALLOON:aircraft.hide()

func update(seconds:float,station_m:float)->void:
    if seconds==last_update:return
    last_update=seconds
    if flight_id:_flight(seconds,station_m)
    if not lifts:return
    var distance:=station-station_m
    if distance>93.:
        pull_away=false
    if absf(distance)<125.:
        _lift(seconds)
        if not pull_away and distance<19.:
            pull_away=true
            sounds.append([&"liftcable",midpoint])

func corridor(p:Vector3,radius:float) -> bool:
    if flight_id:
        var shift:=p-target
        var along:=shift.dot(bearing)
        var depth:=absf(shift.dot(bearing.cross(Vector3.UP)))
        if flight_id==BALLOON:
            if depth<4.+radius and absf(along)<DRIFT+4.+radius:return true
        elif absf(along)<105.+radius and depth<53.+radius:
            var a:=clampf(along/TURN_RADIUS,-sin(BANK_LIMIT),sin(BANK_LIMIT))
            var offset:=_offset(asin(a)*TURN_RADIUS)
            var delta:=shift-offset
            if absf(delta.dot(bearing.cross(Vector3.UP)))<9.+radius and delta.y+radius*3.7> -14.:
                return true
    if not lifts:return false
    var offset:=p-midpoint
    if absf(offset.dot(across))<=midpoint.distance_to(lifts[0].pin)+radius+1.7 and absf(offset.dot(axis))<4.16+radius:
        return true
    return false

func lift_view(s:float) -> float:
    var weight:=.0
    if lifts:
        var gap:=station-s
        weight=smoothstep(11.,38.,gap)*(1.-smoothstep(72.,108.,gap))
    if flight_id:
        var gap:=flight_station-s
        weight=maxf(weight,smoothstep(26.,54.,gap)*(1.-smoothstep(95.,134.,gap)))
    return weight
