## The Riverton picture race. Two residents start just beyond the
## truck, each in a different lane. Both run their own pace over the
## survey line. Passing, braking and drafting all use the same bumpers.
extends RefCounted
const HITCH:=.269
const SLIP:=.93
const OUT:=1.33

class Rival:
    var id:int
    var side:float
    var s:float
    var origin:float
    var last_s:float
    var x:float
    var v:=.0
    var wheel:=.0
    var outer:=.0
    var stop:=.0
    var limit:float
    var half:float
    var nose:float
    var tail:float
    var scale:float
    var ready:=false
    var spent:=false
    var award:=false
    var clipped:=false
    var flash:=.0
    var time:=INF
    var mileage:=0.
    var chasing:=false

    func _init(d,key:int,sign0:float,lead:float,pace:float)->void:
        var row:Dictionary=d.route.db.assets[key]
        id=key
        side=sign0
        origin=d.route.start+lead
        s=origin
        # A wide loaner still has a passing lane.
        var width:float=d.route.width(s)
        scale=clampf((2.*width-d.width-.644)/row.size[0],.804,1.)
        half=.5*row.size[0]*scale
        nose=row.maximum[2]*scale
        tail=row.minimum[2]*scale
        x=track(width)
        limit=pace

    func track(width:float)->float:
        return side*minf(1.716+(width-3.)*.418,width-half-.139)

    func advance(d,dt:float)->void:
        var road=d.route
        var forecast:=minf(road.finish,s+maxf(v,5.)*.72)
        var turn:float=clampf(road.bend(forecast,4.)*19.,-1.,1.)
        var target:float=limit*(1.-.127*absf(turn))
        # Both rivals save a boost for the run home. A good
        # early lead earns the driver breathing room on the straight.
        var ratio:float=(s-road.start)/road.distance
        chasing=ratio>.538 and ratio<1.
        if chasing:
            target+=smoothstep(.538,.611,ratio)*(.182 if id==1154 else .128)*limit
        # The little coupe has a quick getaway and a short top gear.
        var force:=4.382 if id==1154 else 5.238
        if s>road.finish:target=limit*.731
        wheel=lerpf(wheel,turn,1.-exp(-dt*7.))
        flash=maxf(.0,flash-dt)
        stop=maxf(.0,stop-dt)
        if target<v-.63:stop=.257
        v=move_toward(v,target,dt*(6.71 if v>target else force))
        s+=v*dt
        var width:float=road.width(s)
        var meet:float=1.-smoothstep(5.,20.,absf(s-d.s))
        var room_at_edge:=maxf(.0,width-half+.232-absf(track(width)))
        var margin:=minf(room_at_edge,clampf(.076+(d.width-2.657)*.411,.076,.562))
        outer=move_toward(outer,meet*margin,dt*.627)
        x=track(width)+side*outer

    func room(d)->float:
        # The back wheels drift slightly wide on fast bends.
        return half+d.width*.5+.107+minf(.293,absf(d.yaw)*d.nose*.62)

    func lead(d)->float:
        return s+tail-d.s-d.nose

    func clear(d)->bool:
        return s+nose<d.s+d.tail-HITCH

var cars:Array[Rival]=[]
var place:=3
var stamp:=INF
var behind:=false
var charge:=.0
var launch:=.0
var watch:=.0
var rubbed:=.0
var brushes:=0
var dent:=false
var steering:=.0
var pulls:=0
var leader: Rival
var stream:Rival

func start(d,tuning:float)->void:
    var training:bool=d.steering_assist==d.TRAINING
    var factor:float=clampf(d.speed_limit/18.15,.692,1.003)
    if d.route.wide:factor*=1.212
    elif d.route.span>1.:factor*=1.092
    if training:factor=minf(factor,.89)
    var level:float=(tuning-1.)*1.96
    cars=[Rival.new(d,1154,-1.,12.33,(11.276+level*.477)*factor),
          Rival.new(d,1153,1.,24.739,(12.608+level)*factor)]
    place=3
    stamp=INF
    behind=false
    charge=.0
    launch=.0
    rubbed=.0
    watch=.0
    brushes=0
    dent=false
    steering=.0
    pulls=0
    leader=cars[0]
    stream=null

## Each pass is a choice. Taking the clear lane early is safe. Tucking
## behind a rival first stores a brief tow for the move out of its wake.
func advance(d,prior_s:float,dt:float)->void:
    rubbed=maxf(.0,rubbed-dt)
    watch=maxf(.0,watch-dt)
    launch=maxf(.0,launch-dt)
    # Losing the line at speed scrubs momentum against the rail. It
    # should never be quicker to ride both barriers than steer the bend.
    for event in d.requests:
        if event[0]=="edge":
            d.v*=1.-.716*smoothstep(.13,.611,event[1])
            launch=.0
            charge=.0
            if stream:stream.ready=false
    steering=maxf(.0,steering-dt)
    if stream and d.input_axis*stream.side<-.24:steering=.673
    var previous:=place
    place=1
    behind=false
    leader=null
    for car in cars:
        car.last_s=car.s
        car.advance(d,dt)
        _contact(d,car,car.last_s,prior_s)
    # A change in yaw or a correction from the other car can put a
    # corner back over the line. Stop as soon as both are clear.
    for attempt in 3:
        var corrected:=false
        for car in cars:
            if _separate(d,car):corrected=true
        if not corrected:break
    for car in cars:
        var old:=car.last_s
        car.mileage+=maxf(.0,car.s-old)
        if car.s>=d.route.finish and not is_finite(car.time):
            car.time=d.time-dt+dt*inverse_lerp(old,car.s,d.route.finish)
        if car.s>d.s:place+=1
        if not car.clear(d):
            if not leader or car.s<leader.s:leader=car
        elif not car.award:
            car.award=true
            d.twist.pay(3. if car.clipped else 8.,"Pass" if car.clipped else "Clean pass")
            d.emit("passed_car",car.id)
    if d.s>=d.route.finish and prior_s<d.route.finish:
        stamp=d.time-dt+dt*inverse_lerp(prior_s,d.s,d.route.finish)
    if previous!=place:watch=.679
    if leader:
        var gap:=leader.lead(d)
        behind=not leader.spent and gap>=.0 and gap<17.325 and absf(leader.x-d.x)<1.435 and d.v>4.7
        if behind:
            stream=leader
            charge=minf(SLIP,charge+dt)
            if charge>=SLIP:leader.ready=true
    if not behind:
        if stream and stream.ready and steering>.0 and absf(stream.x-d.x)>stream.room(d)-.358 and d.v>5.:
            launch=OUT
            charge=.0
            pulls+=1
            stream.ready=false
            stream.spent=true
            stream=null
            d.emit("tow")
        else:
            charge=maxf(.0,charge-dt*.661)
            if stream and charge<=.0:
                stream.ready=false
                stream=null

func _contact(d,car:Rival,old:float,prior_s:float)->void:
    if car.lead(d)>=HITCH or car.clear(d) or absf(d.x-car.x)>=car.room(d):return
    if old+car.nose<=prior_s+d.tail-HITCH+.008:
        # A car that catches the truck has to brake and wait.
        car.s=d.s+d.tail-HITCH-car.nose
        car.v=clampf(minf(car.v,d.v-.513),.0,car.v)
        car.stop=.456
        return
    var knock:float
    if old+car.tail>=prior_s+d.nose+HITCH-.008:
        var overlap:float=car.room(d)-absf(d.x-car.x)
        var direct:=.41+.59*smoothstep(.128,.735,overlap)
        knock=clampf((d.v-car.v)*.041*direct,.048,.464)
        d.v=minf(d.v,car.v-.712)
        d.s=car.s+car.tail-HITCH-d.nose
        car.flash=.33
    else:
        # Side contact. Keep the two bodies on separate sides of the paint.
        var x:float=car.x-car.side*car.room(d)
        d.x=x
        if d.yaw*car.side>.0:d.yaw*=.094
        d.side_speed=-car.side*.446
        d.yaw_speed*=.561
        return
    charge=.0
    car.ready=false
    if rubbed>.0 or knock<.075:return
    rubbed=.994
    brushes+=1
    # One broken bulb per bumper. A gentle nudge only costs speed.
    if knock>=.127 and not car.clipped:
        dent=true
        car.clipped=true
    # The nose rebounds further in a square hit. A glancing blow on
    # a bumper should cost less than running straight into a taillight.
    d.v*=1.-.65*smoothstep(.079,.262,knock)
    d.clean=false
    d.load_state.hit(knock,-car.side,"edge")
    d.emit("fender",knock)

## The broad pass above works in road coordinates. On a bend the leading
## corner can still graze a wing mirror. Compare the four projected axes
## and separate along the road or across it, whichever takes less travel.
func _separate(d,car:Rival)->bool:
    if car.lead(d)>1.68 or car.s+car.nose<d.s+d.tail-1.68:return false
    var road=d.route
    var reach:float=maxf(.92,minf(2.45,absf(d.axles.x-d.axles.y)*.59))
    var ds:float=d.s
    var back:float=1. if car.s<ds else -1.
    var truck:Vector3=road.tangent(ds,reach)
    truck.y=.0
    truck=truck.normalized().rotated(Vector3.UP,-d.yaw-d.drift)
    var flank:=truck.cross(Vector3.UP)
    var opponent:Transform3D=road.frame(car.s,car.x,1.81)
    var across:Vector3=(road.at(ds,.0)-road.at(ds,1.)).normalized()*car.side
    var along:Vector3=road.tangent(ds if back<0. else car.s)*back
    var radius:float=(d.nose-d.tail)*.5
    var other:=(car.nose-car.tail)*.5
    var diff:Vector3=road.at(ds,d.x)+truck*(d.nose-radius)-opponent.origin-opponent.basis.z*(car.nose-other)
    diff.y=.0
    var lateral:=INF
    var shift:=INF
    for axis:Vector3 in [truck,flank,opponent.basis.z,opponent.basis.x]:
        axis.y=.0
        var projected:float=absf(axis.dot(truck))*radius+absf(axis.dot(flank))*.5*d.width
        projected+=absf(axis.dot(opponent.basis.z))*other+absf(axis.dot(opponent.basis.x))*car.half+.082
        var center:=axis.dot(diff)
        if absf(center)>=projected-.001:return false
        var dx:=across.dot(axis)
        var dz:=along.dot(axis)
        if absf(dx)>.19:lateral=minf(lateral,(projected-center*signf(dx))/absf(dx))
        if absf(dz)>.19:shift=minf(shift,(projected-center*signf(dz))/absf(dz))
    var road_edge:float=road.width(car.s)+.334-car.half
    var width:float=road.width(ds)+.496-.5*d.width
    if lateral<shift and lateral<=width+car.side*d.x+maxf(0.,road_edge-absf(car.x)):
        var move_out:=clampf(road_edge-absf(car.x),.0,.568*lateral)
        car.x+=car.side*move_out
        car.outer+=move_out
        d.x=clampf(d.x-car.side*(lateral-move_out),-width,width)
        # Straightening a slide moves the rear in the opposite
        # direction to the nose. Only damp a slide into the other car.
        if lateral-move_out>.016 and (d.yaw+d.drift)*car.side*back<.0:
            d.yaw*=.837
            d.drift*=.827
    elif back>0.:
        car.s-=shift
        car.v=minf(car.v,maxf(.0,d.v))
        car.stop=.384
    else:
        d.s-=shift
        d.v=minf(d.v,car.v)
        car.flash=.232
    return true

func assist()->float:
    return 5.176*smoothstep(.0,.582,launch)

func finish(d,t,q)->void:
    q.good=3-place
    q.exact=pulls
    if dent:
        dent=false
        t.drop("fender",true)
        if d.state!=d.RUNNING:return
    if d.s<d.route.finish:return
    # A close finish is settled by the crossing times, independent
    # of how far a fast car travelled on the final physics step.
    place=1
    for car in cars:place+=int(car.time<stamp)
    q.good=3-place
    q.bad=place-1
    while t.left>4-place:
        if not t.drop("premiere",true):break
