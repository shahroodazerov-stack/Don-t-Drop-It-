## Single-tick contracts that a successful drive alone cannot prove.
## godot --headless --path game -s res://tests/handling.gd
extends "res://tests/handmade.gd"
var issues:=0
var checks:=0

func expect(ok:bool,why:String) -> void:
    checks+=1
    if not ok:
        push_error(why)
        issues+=1

func retired() -> WeakRef:
    var d:=make(board.orders[0])
    d.tick(DT,1.,.0,.0)
    return weakref(d.route)

func reset() -> void:
    var d:=make(board.orders[0])
    for i in 118:
        d.tick(DT,1.,0.,0.)
        d.requests.clear()
    d.tick(DT,0.,1.,1.,true)
    d.twist.pay(8.,"Test")
    d.twist.drop()
    d.again()
    expect(not d.braking and not d.sliding and not d.brake_hold and not d.input_axis,"no pedal or wheel carried into a retry")
    expect(not d.twist.pressed and not d.twist.at_stake,"fresh booster and risk on a retry")
    expect(d.load_state.tilt_peak==0. and d.load_state.saves==0,"a fresh load")
    var first:=make(board.orders[0])
    for i in 180:
        var steer:=.6 if i>100 else .0
        for run:Drive in [d,first]:
            run.requests.clear()
            run.tick(DT,1.,0.,steer)
    expect(d.frame.is_equal_approx(first.frame),"a retry follows the same line")
    expect(d.load_state.sway.is_equal_approx(first.load_state.sway),"a retry balances the same way")

## Approach the first right bend from just left of the centre line.
func bend() -> Drive:
    var d:=make(board.orders[0])
    d.s=d.route.start+28.
    d.v=11.5
    d.x=-.55
    d._pose(DT,true)
    return d

func steer(d:Drive,ticks:int,foot:=.0,axis:=1.) -> void:
    for n in ticks:
        d.requests.clear()
        d.tick(DT,.0,foot,axis)

func slides() -> void:
    var fast:=bend()
    fast.drift=.35
    for n in 90:fast.twist._tricks(DT)
    fast.drift=.0
    fast.twist._tricks(DT)
    expect(not fast.twist.kick and not fast.twist.chain,"automatic tail swing cannot earn a slide")
    fast.steering_assist=Drive.TRAINING
    fast.v=16.
    for n in 4:
        fast.requests.clear()
        fast.tick(DT,1.,.0,1.)
    expect(fast.braking and not fast.sliding and not fast.brake_hold,"a speed assist cannot arm a slide")

    var stop:=bend()
    steer(stop,22,1.)
    expect(stop.v<9.5 and not stop.sliding,"holding the brake gives full stopping power in a turn")
    steer(stop,1)
    expect(not stop.sliding,"releasing after a long press is safe")

    var d:=bend()
    steer(d,6,1.)
    var ready:=[]
    for n in 75:
        steer(d,1)
        for e in d.requests:
            if e[0]=="slide_ready":ready.append(e[1])
    expect(ready==[1,2],"each kick gives one cue as it becomes available")
    expect(d.sliding and d.twist.slide>d.twist.LONG,"a long slide fits the first bend at full lock")
    steer(d,1,.0,.0)
    expect(d.twist.kick>.5 and not d.sliding,"straightening up releases the long kick immediately")
    var speed:=d.v
    steer(d,6,.0,.0)
    expect(d.v>speed and d.twist.left==3,"the kick accelerates the truck with the load intact")

    # Ride the assisted opening at full throttle. Its speed limiter can be
    # applying brake when the driver countersteers. The kick is still theirs.
    var guided:=make(board.orders[0])
    guided.induction=true
    for n in 230:
        var brake:=n>=177 and n<183
        var steer_axis:=0. if n<177 else (1. if n<229 else -1.)
        guided.requests.clear()
        guided.tick(DT,0. if brake else 1.,1. if brake else .0,steer_axis)
    expect(guided.twist.kick>0. and guided.twist.kick<=.3,"countersteering releases a short kick even with speed assist")
    guided.twist.drop()
    expect(not guided.twist.kick,"a drop costs the rest of the kick")

    var crash:=bend()
    steer(crash,6,1.)
    steer(crash,44)
    expect(crash.twist.slide>crash.twist.SHORT,"a short tap starts a slide")
    crash.twist._bust()
    steer(crash,1,.0,.0)
    expect(not crash.twist.kick and not crash.twist.slide,"a crash cancels a wound-up slide")

func at_board() -> Drive:
    var d:=make(board.orders[0])
    var pad:=d.twist.pads[0]
    d.steering_assist=Drive.MANUAL
    d.s=pad.s-.55
    d.x=pad.x
    d.v=15.
    d._pose(DT,true)
    for n in 4:
        d.requests.clear()
        d.tick(DT,1.,.0,.0)
        if d.jumping:break
    return d

func flights() -> void:
    var left:=at_board()
    var right:=at_board()
    expect(left.jumping and right.jumping,"the first board launches both trucks")
    steer(left,7,.0,-1.)
    steer(right,7)
    expect(right.frame.basis.z.y>.07 and right.lift>.4,"the nose rises on takeoff")
    steer(left,15,.0,-1.)
    steer(right,15)
    expect(right.lift>.9 and left.drift<-.04 and right.drift>.04,"turn in the air to set up the landing")
    steer(left,15,.0,.0)
    steer(right,15,.0,.0)
    expect(right.frame.basis.z.y<-.07 and right.lift>.3,"the nose comes down before landing")
    expect(absf(left.x-right.x)<.01 and absf(left.s-right.s)<.01,"steering in the air preserves the flight path")
    expect(absf(left.lateral)<.05 and absf(right.lateral)<.05,"airborne tyres cannot tip the cargo")
    for n in 15:
        if not right.airborne:break
        steer(left,1,.0,.0)
        steer(right,1,.0,.0)
    expect(not right.airborne and not right.jumping and right.air_time>.65,"touch down once, with the wheels on the road")
    expect(left.yaw<-.04 and right.yaw>.04,"the tyres take the prepared line on landing")

    # The second board used to lie directly under a truck clearing this hill.
    var crest:=make(board.orders[0])
    var pads:=crest.twist.pads
    expect(pads.size()>=2,"two boards on the cake route")
    if pads.size()<2:return
    pads[0].hit=true
    crest.s=crest.route.start+125.
    crest.v=17.
    crest.x=pads[1].x
    crest._pose(DT,true)
    var cleared:=false
    var launched:=false
    for n in 180:
        crest.requests.clear()
        crest.tick(DT,1.,.0,.0)
        if crest.lift>.4 and not pads[1].hit:cleared=true
        if pads[1].hit:
            launched=crest.jumping
            break
    expect(cleared and launched,"clear the hill and still hit the second board")
    crest.again()
    expect(not crest.airborne and not crest.jumping,"no launch carried into a retry")

    # Give each passing car time to clear the truck before takeoff.
    var rover:=make(board.all[1351])
    var cars:=rover.world.moving.filter(func(e:Dictionary)->bool:return e.type=="traffic")
    var ramps:=rover.twist.pads
    expect(ramps.size()==2 and cars.size()==2,"two passing manoeuvres with a jump after each")
    for pad in ramps:
        for strip in rover.twist.errand.stops:
            expect(strip.s+rover.twist.errand.STRIP<pad.s-6. or strip.s>pad.s+28.,"land before the next copper strip")
    for i in mini(ramps.size(),cars.size()):
        while rover.s<ramps[i].s and rover.s<rover.route.finish:
            rover.world.advance(DT,rover.s,16.)
            rover.s+=16.*DT
        expect(rover.s+rover.tail>cars[i].s+cars[i].l,"clear the other lane before launching")

func fish() -> void:
    var d:=make(board.orders[16])
    var t:=d.twist
    var marker:=t.leaps[0]
    d.v=10.
    d.s=marker+.18
    d.delta_s=.2
    t._fish(DT)
    expect(not t.leap.is_empty(),"a fish leaps even on the inside of a bend")
    t.leap={}
    d.s=marker-.04
    d.v=-2.
    t._fish(DT)
    d.s=marker+.02
    d.v=4.
    t._fish(DT)
    expect(t.leap.is_empty(),"backing up cannot earn a second catch")
    d.again()
    d.s=marker+.02
    d.v=4.
    t.boost=.5
    t._fish(DT)
    expect(t.leap.is_empty(),"a boost protects the fish")
    t.boost=0.
    t._fish(DT)
    expect(t.leap.is_empty(),"no delayed leap when the boost ends")
    d.again()
    d.s=marker+.02
    d.v=4.
    t._fish(DT)
    expect(not t.leap.is_empty(),"the same fish can leap on a retry")
    d.s=t.leap.s-.35
    d.x=t.leap.x-t.CATCH.x+.01
    t.leap.t=t.FLIGHT-DT*3.
    t._fish(DT)
    expect(t.left==3 and t.leap,"a brush with the rim does not change the flight time")
    for i in 3:
        d.x-=.03
        d.s+=.16
        t._fish(DT)
    expect(t.left==3 and not t.leap,"catch a fish as it touches the rim")
    d.again()
    d.v=11.
    d.s=marker+.02
    t._fish(DT)
    d.s=t.leap.s-.8
    d.x=t.leap.x
    t.leap.t=t.FLIGHT-.11
    t._fish(DT)
    d.x=t.leap.x+t.CATCH.x+.02
    for i in 6:
        d.s+=.15
        t._fish(DT)
    expect(t.left==2 and not t.leap,"driving under the fish too early still misses")

func markers() -> void:
    var d:=make(board.orders[5])
    var hay:=d.twist
    var bale:=hay.next_spot()
    d.s=bale.s-d.nose+.04
    expect(hay.next_spot()==hay.hay[1],"guide the driver to the next bale after passing one")
    d.x=bale.x
    hay._piano()
    expect(bale.hit,"a corner of the truck can still clip the bale")

    var milk:=make(board.orders[1])
    var glass:=milk.twist
    var hole:=glass.next_spot()
    milk.s=hole.s-milk.nose-.04
    glass._glass()
    expect(glass.spot_gap(hole)>0. and not hole.hit,"the approaching pothole stays marked")
    milk.s+=.08
    milk.x=hole.x
    milk.v=5.
    glass._glass()
    expect(hole.hit and glass.next_spot()!=hole,"mark the next pothole after contact")
    expect(hole.on and glass.left==3,"crawl over a pothole at 18 km/h without a crack")
    var next:=glass.next_spot()
    milk.s=next.s-milk.nose+.04
    milk.x=next.x
    milk.v=9.
    glass._glass()
    expect(next.on and glass.left==2,"crossing the next pothole at speed costs a piece")
    for spot in glass.hay:spot.hit=true
    expect(glass.next_spot().is_empty(),"no markers after the last one")

    var sheets:=make(board.all[1257])
    var t:=sheets.twist
    expect(t.hay.size()==6 and t.pads.size()==1 and t.pads[0].s>t.hay[0].s and t.pads[0].s<t.hay[1].s
        and absf(t._line(t.hay[0].s)-t.pads[0].x)<.5,"the opening dodge leads to the ramp")
    sheets.v=12.
    for pit in t.hay:
        sheets.s=pit.s-sheets.nose+.04
        sheets.x=t._line(pit.s)
        t._glass()
    expect(t.next_spot().is_empty() and t.left==3,"the coin line clears the Glass Sheets potholes")

func deck_width()->void:
    var job:Dictionary=board.orders[1]
    for id in [13,23,24]:
        var settings:=Depot.Factory.duplicate()
        settings.truck=id
        var spec:=depot.resolve(job,settings)
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec))
        var t:=d.twist
        var spot:=t.next_spot()
        var edge:=t.front_track()+t.hole_reach()
        expect(spec.truck==id and edge<d.width*.5,"Front axle is narrower than the deck")
        d.s=spot.s-d.nose+.01
        d.v=12.
        if t.axle_glass:
            t._glass()
            expect(not spot.hit,"Bumper overhang does not crack a bottle")
            d.s=spot.s-d.axles.x+.014
        var direction:float=signf(spot.x)
        d.x=spot.x-direction*(edge+.04)
        t._glass()
        expect(spot.hit and not spot.on and t.left==3,"A clear line under the wheels")
        d.again()
        d.x=spot.x-direction*(edge-.04)
        d.s=spot.s-(d.axles.x if t.axle_glass else d.nose)+.014
        d.v=12.
        t._glass()
        expect(spot.hit and spot.on and t.left==2,"Pit catches the tread")
        for pit in t.hay:
            var line:=t._line(pit.s)
            expect(absf(line-pit.x)>edge,"Coins lead round the dip")
            expect(absf(line)+d.width*.5<d.route.width(pit.s),"Keep both wings on the road")

func rocket() -> void:
    var d:=make(board.orders[55])
    var t:=d.twist
    # Two puddles let a newcomer learn the timing before the first switch.
    var pool:=t.hay[2]
    t.hay[0].hit=true
    t.hay[1].hit=true
    d.s=pool.s-d.nose+.1
    expect(t._reached(.45).is_empty() and t.next_spot()==pool,"the water marker waits for the tyres")
    d.s=pool.s-d.axles.x+.01
    var dry:=t._reached(.45)
    expect(dry==pool and not dry.on,"a wing can pass over the water without cooling the load")
    expect(is_equal_approx(t._line(pool.s),pool.x),"coins lead to the cooling pools")
    d.again()
    t.hay[0].hit=true
    t.hay[1].hit=true
    var straight:=t.spot_offset(pool)
    d.yaw=.24
    d.s=pool.s-d.axles.x*cos(d.yaw)+.01
    expect(t.spot_offset(pool)>0. and t.spot_offset(pool)<straight,"steering toward the pool narrows the guide offset")
    var wet:=t._reached(.45)
    expect(wet==pool and wet.on,"turn the front wheel into the pool for a splash")
    d.again()
    expect(trip(d,"gas")<3,"the final delivery requires steering")

func backroads() -> void:
    var sling:=make(board.orders[54])
    sling.twist.drop("lean")
    var cargo:=sling.load_state
    expect(cargo.frayed and cargo.reseat>1.,"slack taken up by the remaining slings")
    var spins:=[]
    for direction in [-1.,1.]:
        cargo.helm=direction
        cargo.sway=Vector2(.93,.0)
        cargo.spin=Vector2(1.,.0)
        cargo._balance(DT,.0,.0,.0,11.,.0,.0,.0)
        spins.append(cargo.spin.x)
    expect(spins[0]<spins[1],"steer under a hanging load before the front tyres bite")
    sling.again()
    expect(not cargo.frayed and cargo.reseat==.0,"new slings on a retry")

    var cold:=make(board.orders[19])
    var width:=cold.twist.canopy().x
    cold.steering_assist=Drive.TRAINING
    expect(cold.twist.canopy().x>width,"wider shade in Training")
    cold.steering_assist=Drive.CLASSIC
    expect(cold.twist.canopy().x==width,"shade resets on changing assist")

    var run:=make(board.all[1366])
    var t:=run.twist
    var pool:=t.hay[3]
    for i in 3:t.hay[i].hit=true
    run.x=pool.x
    run.s=pool.s-run.nose+.043
    t.melt=.84
    t._fuse(DT)
    expect(pool.on and t.melt<.19 and t.spray>90.,"a full splash carries over the long dry section")
    var remaining:=t.melt
    var metres:float=t.hay[4].s-pool.s
    t._fuse(metres/12.)
    expect(t.melt>remaining and t.melt<1. and t.left==3,"no death from missing water in the tunnel")
    run.again()
    expect(t.spray==27. and t.melt==.0,"start dry")
    for i in 3:t.hay[i].hit=true
    run.x=pool.x-.96*float(run.width*.5+.45)
    run.s=pool.s-run.nose+.043
    t.melt=.84
    t._fuse(DT)
    expect(pool.on and t.melt>remaining,"a glancing splash cools less")

    # A low-loader used to boil at the far end of the 108 m tunnel,
    # even after splitting every preceding pool down the middle.
    var stage:Dictionary=board.all[1366]
    var build:=Depot.Factory.duplicate()
    build.truck=13
    var spec:=depot.resolve(stage,build)
    var tractor:=Drive.new(Course.new(db,stage,spec),depot.tune(stage,spec))
    var hot:=tractor.twist
    var tunnel:Dictionary={}
    for mark in hot.hay:
        if mark.run>100.:
            tunnel=mark
            break
        mark.hit=true
    expect(hot.wide_fuse and not tunnel.is_empty(),"Bottled Storm on the long bed")
    if tunnel:
        tractor.s=tunnel.s-tractor.axles.x+.04
        tractor.x=tunnel.x
        hot.melt=.77
        hot._fuse(DT)
        expect(tunnel.on and hot.spray>100.,"spray reaches the tractor's grille")
        hot._fuse(float(tunnel.run)/14.)
        expect(hot.left==3 and hot.melt<1.,"can carry on to the next puddle")
        var next:=hot.next_spot()
        tractor.s=next.s-tractor.axles.x+.04
        tractor.x=next.x-3.58
        hot._fuse(DT)
        expect(next.hit and not next.on and hot.spray==27.,"a missed pool ends the cooling")

func assistance() -> void:
    var first:=make(board.orders[0])
    first.induction=true
    first.hint_limit=11.
    first.s=first.route.start+76.
    var guided:=first.assisted_speed()
    first.s+=18.
    var halfway:=first.assisted_speed()
    first.s+=20.
    expect(guided<halfway and halfway<first.assisted_speed(),"gradual handover on the first straight")
    first.induction=false
    first.s=first.route.start+76.
    expect(first.assisted_speed()>first.speed_limit,"no throttle limit for a returning Classic driver")

    var d:=make(board.specials[2])
    var t:=d.twist
    d.s=d.route.start+28.
    var start:=d.s+d.tail-4.
    t.goose=start
    t._eggs(DT)
    var normal:=t.goose-start
    d.v=19.
    t.goose=start
    t._eggs(DT)
    var sprint:=t.goose-start
    expect(normal<sprint and sprint<normal+(d.v-16.)*DT,"the chase speeds up but going faster still helps")
    t.boost=1.
    t.goose=start
    t._eggs(DT)
    expect(is_equal_approx(normal,t.goose-start),"a boost leaves the chase behind")
    t.boost=0.
    d.v=0.
    d.steering_assist=Drive.TRAINING
    t.goose=start
    t._eggs(DT)
    var trained:=t.goose-start
    expect(trained<normal,"the goose respects Training's speed limiter")
    t.rush=true
    t.lap()
    t.goose=start
    t._eggs(DT)
    expect(t.goose-start>trained,"the chase gets harder on the next lap")

    # On an owned prime mover the trailer extends past the old spawn.
    var job:=board.specials[2]
    var owned:=Depot.Factory.duplicate()
    owned.truck=13
    var spec:=depot.resolve(job,owned)
    var tow:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC)
    tow.s+=16.5
    tow.twist._eggs(DT)
    expect(tow.tail< -13. and tow.s+tow.tail-tow.twist.goose>9.,"leave room behind the long trailer")
    for i in 24:
        tow.s+=11.*DT
        tow.twist._eggs(DT)
    tow.twist.horn()
    expect(tow.twist.left==3 and tow.twist.fright>0.,"the driver has time to honk before the first peck")

func rules() -> void:
    var chase:=make(board.orders[3])
    chase.twist.horn()
    expect(chase.twist.honk_wait==0.,"honking on the driveway cannot waste the first defence")
    chase.twist.goose=chase.s-8.
    chase.twist.horn()
    expect(chase.twist.fright>0. and chase.twist.honk_wait>0.,"a successful scare starts the cooldown")
    var parked:=make(board.orders[5])
    var runaway:=make(board.orders[5])
    for i in 90:
        parked.tick(DT,1.,1.,0.,false,false,true)
        runaway.tick(DT,1.,.0,.0)
    expect(parked.v==runaway.v and parked.v>3.,"neither brake works on a runaway delivery")
    var final:=make(board.orders[0])
    var t:=final.twist
    for n in t.CHAIN:t.pay(1.,"Test")
    t.button(true)
    var gate:={"s":final.s+25.,"passed":false,"value":0.}
    final.world.gates.append(gate)
    t._boost(DT)
    expect(t.wanted and not t.boost,"the boost waits for a closed gate")
    gate.passed=true
    final.s=final.route.finish-10.
    t._boost(DT)
    expect(t.boost>0. and not t.wanted,"the boost can save the last few metres")

func _init() -> void:
    expect(retired().get_ref()==null,"leaving a delivery must release its route")
    reset()
    slides()
    flights()
    fish()
    markers()
    deck_width()
    rocket()
    backroads()
    assistance()
    rules()
    print("Handling ",checks," checks, ",issues," failures.")
    quit(1 if issues else 0)
