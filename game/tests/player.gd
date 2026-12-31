## A stand-in for somebody on their first go. Two thumbs that are either down or
## up, a fifth of a second to react, a bit of wobble and no knowledge of the road.
## style: "gas" never lifts, "casual" tries, "sharp" has played it a few times.
extends RefCounted
var rng:=RandomNumberGenerator.new()
var style:="casual"
var wait:=0.
var gas:=0.
var brake:=0.
var steer:=0.
var horn:=false
var fire:=false
var calm:=false

func _init(how:="casual",seed0:=1) -> void:
    style=how
    rng.seed=seed0

func read(d,dt:float) -> void:
    if style=="gas":
        gas=1.
        return
    wait-=dt
    if wait>0.:return
    var sharp:=style=="sharp"
    wait=rng.randf_range(.07,.13) if sharp else rng.randf_range(.13,.24)
    var t=d.twist
    var l=d.load_state
    var ahead:=maxf(5.,d.v*(.6 if sharp else .7))
    var aim:=0.
    var top:=minf(14.5 if sharp else 13.,d.hint_limit+(1. if sharp else 1.8))
    horn=false
    match t.kind:
        "fish":
            top=minf(top,11.)
            if t.leap:
                aim=t.leap.x
                top=99. if d.s+d.v*(1.35-t.leap.t)<t.leap.s-.3 else 0.
        "bear":
            if l.heat>(.6 if sharp else .72):calm=true
            elif l.heat<.2:calm=false
            top=0. if calm else 99.
        "eggs":
            var gap:float=d.s+d.tail-t.goose
            if gap<9.:top+=1.5
            horn=gap<4.5
        "ice":
            aim=t.cloud.y
            top=minf(top+1.,d.v+(t.cloud.x-d.s)*1.2)
        "fuse","glass":
            for spot in t.hay:
                if spot.hit or spot.s-d.s-d.nose>24.:continue
                aim=spot.x if t.kind=="fuse" else (0. if absf(spot.x)>d.width*.5+.5 else clampf(spot.x-signf(spot.x)*(d.width*.5+.5),-1.9,1.9))
                break
        "piano":
            for bale in t.hay:
                if bale.s>d.s+1. and not bale.hit:
                    if d.v>9.:aim=bale.x
                    break
    # What anyone would do about a closed gate or a parked van.
    var room:=99.
    for g in d.world.gates:
        if g.value<.99 and not g.passed and g.s>d.s+d.nose-.1:room=minf(room,g.s-d.s-d.nose-1.)
    for e in d.world.obstacles:
        var gap:float=e.s-e.l-d.s-d.nose
        if e.hit or e.done or gap>30. or e.s+e.l<d.s+d.tail:continue
        if e.type in ["park","traffic","break"] and absf(e.x)-e.w<d.width*.5+.3:
            aim=-signf(e.x)*clampf(d.width*.5+e.w+.35-absf(e.x),.3,1.4)
        elif e.type in ["animal","rolling"] and gap>0. and absf(e.x)<4.5:room=minf(room,gap-1.)
    if room<40.:top=minf(top,sqrt(maxf(0.,room)*8.))
    var look:Vector3=d.route.at(d.s+ahead,aim)-d.frame.origin
    var nose:Vector3=d.frame.basis.z.rotated(Vector3.UP,d.drift)
    var angle:=Vector2(nose.x,nose.z).angle_to(Vector2(look.x,look.z))+rng.randf_range(-.03,.03)*(.4 if sharp else 1.)
    steer=signf(angle) if absf(angle)>(.045 if sharp else .06) else 0.
    # A leaning load beats everything else.
    if l.feel and absf(l.sway.x)>(.45 if sharp else .55):steer=-signf(l.sway.x)
    # Beginners light the boost as soon as it is full. Practised hands also keep it for a rescue.
    fire=t.charged and not fire and (not sharp or t.chain>=5 or t.chain<2 or t.danger()>.4)
    gas=1. if d.v<top else 0.
    brake=1. if d.v>top+2. and t.kind!="bear" else 0.
    # Leaning back over the tail: ease off, as the screen says.
    if l.feel and l.sway.y< -(.65 if sharp else .75) and absf(l.sway.x)<.4:gas=0.
    # A brake tap in a bend throws the tail out. Practised hands only do that on purpose.
    if sharp and steer and d.v<top+4.:brake=0.
