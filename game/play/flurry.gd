## Every swing of the truck winds the clockwork under the glass.
## A full swing takes the globe across the centre of the road. After
## each click, the wheels have to turn before the ratchet can catch again.
extends RefCounted
const TARGET:=12
var travel:=20.75
var edge:=.0
var first:=.0
var last:=.0
var side:=1.
var touch:=false
var latched:=false
var caught_at:=.0
var power:=0.
var click:=-10.
var slipped:=-10.
var best:=0
var spinning:=0.
var rocking:=0.

func reset(d,tuning:float)->void:
    first=d.route.start
    travel=clampf(20.75+(tuning-1.)*6.2,15.,24.8)
    if d.steering_assist==d.TRAINING:travel*=.917
    last=first-travel+3.5
    side=1.
    touch=false
    latched=false
    caught_at=.0
    power=0.
    click=-10.
    slipped=-10.
    best=0
    spinning=0.
    rocking=0.
    edge=clampf(.773*tuning,.51,1.49)
    if d.steering_assist==d.TRAINING:edge*=.81

func trail(at:float)->float:
    return 1.318*sin((at-first)*TAU/53.)

func reach(d)->float:
    # A tall van on the plank bridge should never have to touch the rail.
    return clampf(edge,.28,maxf(.28,(d.route.width(d.s)-d.width*.49)*.62))

func step(d,t,q,dt:float)->void:
    power=move_toward(power,.0,dt*.717)
    spinning+=dt*(.46+power*7.64)
    rocking=lerpf(rocking,clampf(d.lateral*.059,-.52,.52),1.-exp(-dt*6.))
    if q.good>=TARGET:
        q.progress=1.
        q.risk=.0
        return
    # A hard hit skips a tooth. The first flake and the finished set
    # are safe. Winding it back earns the flake but never a second tip.
    if q.good>1 and d.time-slipped>1.384:
        for event in d.requests:
            if event[0]=="edge" and event[1]>.48:
                q.good-=1
                q.bad+=1
                slipped=d.time
                d.emit("lost_flake")
                break
    var lateral:=reach(d)
    var back:=maxf(.0,d.route.finish-d.s)
    q.risk=1.-smoothstep(0.,58.,back-(TARGET-q.good-1)*travel)
    var wind:=clampf((d.s-last)/travel,.0,1.)
    if d.s<=last or d.v<1. or d.airborne:return
    # Either side can start it off. Only a steering input can cock
    # the spring. Camber and an unattended accelerator won't do it.
    if not latched:
        if q.good==0 and absf(d.input_axis)>.17 and not touch:
            side=signf(d.input_axis)
        if d.input_axis*side>.17:touch=true
        var swing:=clampf(.5+.5*d.x*side/lateral,.0,1.)
        if touch and swing>=1.:
            # The driver can come off the wheel as soon as the spring
            # catches. Keep what they earned while the next tooth turns.
            latched=true
            caught_at=d.x
            power=.83
        q.progress=minf(wind,swing)
    if not latched:return
    q.progress=wind
    if wind<1.:return
    click=d.time
    last=d.s
    power=1.
    q.good+=1
    d.emit("flurry",side)
    if q.good>best:
        best=q.good
        q.exact+=int(absf(d.lateral)>3.3)
        t.pay(4.5+q.good*.427,"Snow day!" if q.good==TARGET else "Snowflake")
    side=-side
    touch=false
    latched=false
    q.progress=1. if q.good==TARGET else .0
