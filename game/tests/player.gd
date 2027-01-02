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
var feed:=false
var fire:=false
var calm:=false
var target:=-1
var tempo:=0.
var notice:=0.
var pace:=0.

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
                if feed and spot.has("kitten"):
                    aim=spot.x
                    horn=t.spot_gap(spot)<maxf(3.1,d.v*(.5 if sharp else .39))
                    break
                var margin:float=t.front_track()+.5
                aim=spot.x if t.kind=="fuse" else (0. if absf(spot.x)>margin else clampf(spot.x-signf(spot.x)*margin,-1.9,1.9))
                break
        "piano":
            for bale in t.hay:
                if bale.s>d.s+1. and not bale.hit:
                    if d.v>9.:aim=bale.x
                    break
    var coasting:=false
    var stopping:=false
    var snap:=false
    var work=t.errand
    if work and style!="regular":
        var stop=work.next()
        var gap:float=work.gap()
        var turn:int=work.index
        if t.kind=="kettle":turn=work.exact+work.bad
        elif t.kind=="colt":turn=work.foal.at
        elif t.kind=="roost":turn=work.good+work.bad
        elif t.kind in ["stars","premiere","flurry"]:turn=work.good
        if target!=turn:
            target=turn
            tempo=rng.randfn(0.,.067 if sharp else .216)
            notice=rng.randfn(.0,.87 if sharp else 2.65)
            pace=rng.randfn(.0,.16 if sharp else .51)
        var wanted:float=clampf(stop.x+pace,-2.9,2.9) if stop else 0.
        match t.kind:
            "coil":
                if stop:
                    # Read the next sign as it comes up. A practised
                    # driver reads ahead on the dash through the crest.
                    var read_at:float=(34. if sharp else 19.)+notice-d.v*tempo
                    if work.field.cue(work) and gap<read_at:horn=true
                    if sharp and gap<15. and (horn or work.field.switching()):top=minf(top,11.)
            "crane":
                if stop:
                    var motor=work.motor
                    var error:=tempo*1.17+pace*.212
                    var dist:float=motor.gap(work)
                    if not motor.release and dist<34.+notice and dist<=motor.LEAD:
                        if motor.locked and motor.ready(work):horn=true
                        elif motor.arm*stop.side>=clampf(motor.needed+.098+error,.12,1.014):horn=true
                        elif dist<10.5+notice and sharp:top=7.
            "sling":
                if stop:
                    var cat=work.lunch
                    if cat.flying:horn=false
                    elif cat.armed:
                        var relative:float=cat.speed+d.v
                        horn=cat.elapsed<cat.FIRST or cat.target-cat.reach>relative*(.5*wait-tempo)
                    elif gap<34.87+notice and gap>3.24:horn=true
                    if horn:coasting=true
            "round":
                if gap<(26. if sharp else 22.)+notice:aim=wanted
                if gap<10.5+notice and gap>.24 and stop and d.x*stop.side>.0:horn=true
            "local":
                if gap<31.+notice:
                    aim=wanted
                    var distance:=maxf(0.,gap-notice)
                    top=minf(top,sqrt(distance*maxf(6.,d.tune.brakes*d.tire_slip*1.28))+.52)
                    if distance<3.3 or (d.v<3. and distance<6.):
                        stopping=true
                        if (gap>=work.bay_length() or not work.on_side()) and d.v<1.7:
                            stopping=false
                            top=2.
                        if gap< -work.bay_length()+.45 and work.slow<=0.:stopping=false;top=7.
            "shoal":
                if gap<27.+notice:
                    aim=wanted
                    var pace0:float=work.to_hoop(stop)
                    top=clampf(pace0+pace*1.07-.85,1.2,16.)
            "relay":
                if gap<26.+notice:
                    aim=wanted
                    var lead:float=work.trolley(stop)-d.s
                    var chase:float=clampf(lead*.67,-5.,4.) if stop.release>=0. else maxf(0.,gap-7.-notice)*.42
                    top=stop.speed+chase+pace*1.63-.84
            "band":
                if stop and work.beat>0 and work.clock>=2.*stop.tempo+tempo-wait*.4:horn=true
            "span":
                if gap<(28. if sharp else 22.)+notice:aim=wanted
            "hop":
                if gap/maxf(3.5,d.v)<.54+tempo*.78 and d.v>3.:horn=true
            "sail":
                if stop and gap<7.+notice and gap> -work.GUST+4.:
                    aim=clampf(-stop.side*d.route.span*(1.26+pace),-2.,2.)
            "slosh":
                # Smooth speed changes. Don't try to countersteer a returning wave.
                top=minf(top,10. if sharp else 11.9)
                if d.v>top-.4 and d.v<top+3.:coasting=true
            "lookout":
                stopping=work.clock>=maxf(.05,.24+tempo) and work.clock<work.opening_time()+work.SHUT
            "dynamo":
                if gap<23.+notice:
                    aim=work.wire(stop,ahead-gap)+pace
                    coasting=gap<2.7+notice and d.v>3.
            "flurry":
                if work.good<work.due:
                    var side:float=work.globe.side
                    aim=.0 if work.globe.latched else side*(work.globe.reach(d)+.785+pace*.79)
                    top=minf(top,11.82 if sharp else 13.)
            "colt":
                var foal=work.foal
                aim=foal.line(d.s+ahead)+pace*.636
                var margin:float=foal.gap-foal.WATCH
                var urge:=.822 if sharp else .579
                top=clampf(foal.speed+margin*urge+pace*2.631-.652,1.38,17.416)
                if margin< -4.:top=minf(top,foal.desired)
            "roost":
                var birds=work.roost
                if birds.count:
                    var enough:float=clampf((.467 if sharp else .641)+tempo*.96,.214,.943)
                    snap=not birds.waiting and not birds.slow and (birds.warning>=enough or birds.count>=3)
                    if not snap:
                        top=maxf(top,birds.speed+.87)
                        coasting=d.v>top and d.v<top+2.85
            "premiere":
                var race=work.race
                var car=race.leader
                if car:
                    var free:float=car.lead(d)
                    var width:float=maxf(.0,d.width-2.45)
                    var pullout:float=clampf((d.v-car.v)*.91,3.62,9.2)+notice+width*1.46
                    var draft:bool=not car.spent and not car.ready and car.id!=1154
                    if not draft or free<maxf(2.82,pullout) or free<12. and d.x*car.side< -1.1:
                        aim=-car.side*(minf(1.46*d.route.span,d.route.width(d.s)-d.width*.458)+pace*.357)
                    elif free<25.:aim=car.side*.919*d.route.span
                elif d.route.finish-d.s<50.:top=16.
            "stars":
                if work.good<work.due:
                    top=work.sight()+pace*1.26-(.34 if sharp else .61)
                    coasting=d.v>top and d.v<top+1.92
            "kettle":
                # Aim for a double. Take a single at the end of the drive.
                var at:float=work.butter()+(.02 if sharp else -.017)+tempo*.453
                if d.route.finish-d.s<4.:at=work.popping()
                horn=work.progress>=at
            "salvage":
                var part=work.scrap()
                if part and part.type=="iron" and work.pulse<=.0:horn=part.s-d.s<d.v*(.65+tempo)
                if part and part.s-d.s<(12. if sharp else 10.):
                    aim=signf(part.x)*(-.8 if part.type=="iron" else 1.38)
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
    if coasting and room>24.:
        gas=0.
        brake=0.
    if snap:
        gas=0.
        brake=1.
        fire=false
    if stopping:
        gas=0.
        brake=1. if d.v>.18 else 0.
        fire=false
