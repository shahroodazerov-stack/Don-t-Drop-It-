## Three churns have a second use. A quick toot opens the spout, and
## a wheel over the pothole pumps one saucer of milk up to the ledge.
## Ignore the cats for a safe delivery or take their line for a bigger tip.
extends RefCounted
const PITS:=[1,3,6]
const NAMES:=["Pip","Dot","Mittens"]
const CLOTH:=[Color("de2b35"),Color("007983"),Color("77499f")]
const VOICES:=[&"pip",&"dot",&"mittens"]
const RUNNING:=.82
const REPLIES:=["", "Is that %s on the lid?", "Mind the tails when you put those down.",
    "Pip, Dot, Mittens! Who’s minding the barn?"]
var times:=PackedFloat32Array([-1.,-1.,-1.])
var count:=0
var primed:=-1
var close:=-1.
var down:=false
var last:=-2.

func mask()->int:
    var litter:=0
    for n in 3:
        if times[n]>=.0:litter|=1<<n
    return litter

func answer()->String:
    if count!=1:return REPLIES[count]
    for n in 3:
        if times[n]>=.0:return REPLIES[count]%NAMES[n]
    return ""

func install(pits:Array[Dictionary])->void:
    for i in PITS.size():
        if pits.size()>PITS[i]:pits[PITS[i]].kitten=i

func reset()->void:
    times.fill(-1.)
    count=0
    primed=-1
    last=-2.
    close=-1.
    down=false

func next(t)->Dictionary:
    if t.rush:return {}
    var p:Dictionary=t.next_spot()
    if not p.has("kitten") or t.spot_gap(p)>27.:return {}
    return p

func loaded(t)->bool:
    return primed>=0 and close>=t.d.time

func ready(t,spot:Dictionary)->bool:
    if not spot:return false
    var d=t.d
    var reach:=1.157 if d.steering_assist==d.TRAINING else RUNNING
    return t.spot_gap(spot)<=clampf(d.v*reach+1.61,4.,16.5)

func input(t,held:bool)->void:
    var tap:=held and not down
    down=held
    if not tap or last+.59>t.d.time:return
    var p:=next(t)
    if not p:return
    last=t.d.time
    primed=p.kitten
    # Even the first press as the blue button appears should count.
    # Allow the drive up to the cone plus a little braking time.
    var until_dip:float=t.spot_gap(p)/maxf(6.,t.d.v)
    close=last+maxf(1.084,until_dip+.502)
    if t.d.steering_assist==t.d.TRAINING:close+=.393

func splash(t,pit:Dictionary)->bool:
    if not pit.has("kitten") or t.rush or primed!=pit.kitten:return false
    var k:=primed
    primed=-1
    var d=t.d
    # The arc starts from the near churn. A gentle pass still needs the
    # tyre on the dip, but the edge of the rim is enough on Training.
    if d.time>close or d.v<1.5 or d.airborne or times[k]>=.0:return false
    var reach:=maxf(.951,t.front_track()+t.hole_reach())
    # Training nudges towards the centre as you leave a bend. Count the
    # outer tyre touching the painted rim, even when the hub clears it.
    if d.steering_assist==d.TRAINING:reach=maxf(reach,d.axles.z+.525)
    if absf(t.spot_offset(pit))>reach:return false
    times[k]=d.time
    count+=1
    t.pay(4.+count*1.5,NAMES[k]+" aboard")
    d.pitch_rate-=.233
    d.emit("saucer",pit)
    return true
