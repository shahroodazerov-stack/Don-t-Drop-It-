## A sandwich goes up to the chair on the release, never on the pull.
## Pull and target are in metres so the gauge stays honest when the van
## speeds up. A higher cable calls for more tension in the bands.
extends RefCounted
const MINIMUM:=4.48
const MAXIMUM:=36.
const WINDUP:=1.48
const START:=46.
const FIRST:=.163
const RISE:=[.0,.96,.45,1.34]
const SPEED:=[1.,.943,1.113,1.217]
const MARGIN:=[6.91,5.76,5.5,5.31]
var armed:=false
var flying:=false
var fair:=false
var grade:=.0
var elapsed:=.0
var reach:=MINIMUM
var target:=START
var radius:=.0
var speed:=.0
var fired:=-INF
var short:=false

func reset()->void:
    armed=false
    flying=false
    fair=false
    grade=.0
    elapsed=.0
    reach=MINIMUM
    target=START
    radius=.0
    speed=.0
    fired=-INF
    short=false

func ready()->bool:
    return armed and elapsed>=FIRST and absf(target-reach)<=radius

# A screen change cancels the touch under the pause panel. Drop the
# tension without firing. Sandwiches already in flight finish normally.
func relax(q)->void:
    if not armed:return
    armed=false
    elapsed=.0
    reach=MINIMUM
    q.progress=.0
    q.pressed=false

func _survey(d,q,stop:Dictionary)->void:
    var k:int=stop.n
    target=q.gap()+RISE[k]*2.288
    var extra:float=1.88 if d.twist.boost>.0 else .0
    radius=MARGIN[k]/q.difficulty()+extra
    speed=(MAXIMUM-MINIMUM)/WINDUP*SPEED[k]
    reach=minf(MAXIMUM,MINIMUM+elapsed*speed)
    q.progress=(reach-MINIMUM)/(MAXIMUM-MINIMUM)

func step(d,q,stop:Dictionary,dt:float)->void:
    if flying:
        if d.time-fired>=stop.flight:
            flying=false
            q._settle(d.twist,fair,"In the lap!" if grade>=.9 else "Caught!",grade)
        return
    if q.pressed and q.gap()<=START:armed=true
    if armed and q.pressed:elapsed+=dt
    _survey(d,q,stop)
    if armed and not q.pressed and elapsed>=FIRST:
        short=reach<target
        fired=d.time
        fair=ready() and q.gap()>1.63
        grade=1.-absf(target-reach)/radius*.34
        flying=true
        var duration:=clampf(.438+.0095*q.gap(),.476,.845)
        stop.flight=minf(duration,maxf(.296,q.gap()*.62/maxf(4.,d.v)))
        stop.throw_at=d.time
        stop.thrown=reach-target
        d.emit("catapult",[stop.n,reach])
        armed=false
        elapsed=.0
        q.progress=.0
    elif q.gap()<=1.63:
        armed=false
        elapsed=.0
        q._settle(d.twist,false,"")
    elif armed and not q.pressed:relax(q)
