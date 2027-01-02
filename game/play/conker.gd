## Chestnut's foal runs ahead. His ears, the trail and the driver's
## gauge all use the same separation, measured from the front bumper.
extends RefCounted
const TOTAL:=8
const MARK:=[.0,26.,42.,62.,79.,108.,144.,159.,178.,201.,222.,235.,259.,282.,315.]
const PACE:=[6.8,15.6,13.7,7.3,6.,15.7,9.1,6.5,14.4,12.7,6.6,9.3,16.1,9.,7.7]
const LIMIT:=3.98
const WATCH:=11.
const SHOE:=31.38
var start:=0.
var s:=0.
var speed:=0.
var desired:=0.
var gap:=WATCH
var buffer:=4.
var at:=0
var streak:=.0
var moved:=.0
var open:=false
var blinking:=.0
var happy:=.0
var stride:=.0
var calm:=.0
var fright:=.0
var home:=false

func reset(d,level:float)->void:
    start=d.route.start
    s=start+d.nose+WATCH
    at=0
    speed=.0
    desired=PACE[0]
    gap=WATCH
    buffer=clampf(4.18/level,2.,6.)+(1.18 if d.steering_assist==d.TRAINING else .0)
    streak=.0
    moved=start
    open=false
    blinking=.0
    happy=.0
    stride=.0
    calm=.0
    fright=.0
    home=false

func line(place:float)->float:
    return 1.164*sin((place-start)*.068)+.31*sin((place-start)*.157)

func cue(d)->int:
    var look:float=gap+.51*(speed-d.v)
    if look<WATCH-buffer+.44:return -1
    if look>WATCH+buffer-.44:return 1
    return 0

func _wish(d)->float:
    var here:=s-start
    while at<MARK.size()-1 and here>MARK[at+1]:at+=1
    var next:=minf(PACE[at],12.08 if d.steering_assist==d.TRAINING else d.speed_limit*.895)
    if home:next=d.speed_limit*.932
    elif calm>.0:
        next=clampf(d.v+(WATCH-gap)*1.64,.0,19.)
    # He waits at the top of a rise. Crowd his heels and he'll gallop
    # out of reach. Even a long boost never lets the bumper through.
    if gap>21.:next*=1.-smoothstep(21.,26.,gap)
    return next

func step(d,t,q,dt:float)->void:
    blinking=maxf(.0,blinking-dt)
    happy=maxf(.0,happy-dt)
    fright=maxf(.0,fright-dt)
    calm=t.boost
    desired=_wish(d)
    var fast:=6.141 if desired>=speed else 5.703
    if calm>.0:fast=14.516
    speed=move_toward(speed,desired,dt*fast)
    s+=speed*dt
    var front:float=d.s+d.nose
    gap=s-front
    if gap<LIMIT:
        s=front+LIMIT
        gap=LIMIT
        speed=maxf(speed,d.v)
        if fright<=.0:blinking=.472
        fright=.761
    # Easy canter at a jog, four beats at full gallop. Keep the footfall
    # phase continuous through both transitions and any wait by the road.
    stride+=minf(1.407+.062*speed,speed/1.94)*dt
    open=calm>.0 or (absf(gap-WATCH)<=buffer and fright<=.0)
    var roll:=maxf(.0,d.s-moved)
    moved=maxf(moved,d.s)
    if not open or q.good>=TOTAL:return
    var following:float=1.-smoothstep(.46,1.541,absf(d.x-line(d.s)))
    streak+=roll*(.923+.121*following)
    q.progress=streak/SHOE
    if streak<SHOE:return
    streak-=SHOE
    happy=.817
    q.good+=1
    home=q.good==TOTAL
    if following>.5:q.exact+=1
    q.progress=streak/SHOE if q.good<TOTAL else 1.
    t.pay(4.6+q.good*.651,"Good pace" if q.good<TOTAL else "Home stretch!")
    d.emit("hoof",q.good)
