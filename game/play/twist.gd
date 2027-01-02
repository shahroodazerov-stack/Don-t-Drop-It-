## One rule per handmade job. Three things ride on the truck and every one that
## arrives is a star. Losing one never stops the run, losing the last one does.
## Belongs to the simulation: no scene nodes and no input polling.
extends RefCounted
const Errands:=preload("res://play/errands.gd")
const Rounds:=preload("res://play/rounds.gd")
const Customers := preload("res://play/customers.gd")
## goal and how are read before the first metre. lost is said as each one goes.
const TEXT := {
    "cake":{"goal":"Get the wedding cake to the party","how":"Cake leaning? Steer the same way",
        "lost":["There goes the happy couple!","The middle tier jumped ship!","No cake, no wedding"],
        "said":["They'll eat the board.","It was a tall cake once.","Nobody will notice. Probably.","The happy couple are speechless."]},
    "bear":{"goal":"Take Maple home without waking her","how":"The engine wakes her. Let go and coast",
        "lost":["She opened one eye","She's sitting up...","Good morning, Maple"],
        "said":["","She growled the whole way.","She only stirred once.","She never heard a thing."]},
    "fish":{"goal":"Three fish go in. Three fish come out","how":"They jump! Drive under the ring to catch them",
        "lost":["Man overboard!","One lonely fish left","It's just a tank now"],
        "said":["","He says he likes the space.","We don't talk about the third one.","All three, and a cracking show."]},
    "eggs":{"goal":"Get away with the eggs","how":"Mother Goose is coming. Honk to scare her",
        "lost":["She took a tray back!","One tray left. Run!","She got them all back"],
        "said":["","Omelette for one, then.","She drives a hard bargain.","Don't look behind you."]},
    "piano":{"goal":"The brakes are gone. Save the piano","how":"Hit the hay to slow down",
        "lost":["A string snapped!","That was the middle C!","That's a flat note"],
        "said":["","It plays one song now.","Slightly out of tune.","Note perfect."]},
    "ice":{"goal":"Get the swan there before it melts","how":"Stay in the shade of the cloud",
        "lost":["It's dripping!","Is that still a swan?","That's a puddle"],
        "said":["","It's more of a duck.","A little slimmer. It suits it.","Cold as the day it was carved."]}}
## Loads without a joke of their own. %s is the load, or the animal that is after it.
const PLAIN := {
    "strap":{"goal":"Get the %s there in one piece","how":"Load leaning? Steer the same way",
        "lost":["A strap snapped!","Hanging by one strap!","Well, that's all over the road"],
        "said":["","Sign here. Don't look inside.","One careful owner.","Not a scratch on it."]},
    "eggs":{"goal":"Keep the %s away from your load","how":"It's right behind you. Honk to scare it",
        "lost":["The %s got a bite!","The %s is back for more!","The %s ate the lot"],
        "said":["","There's some left. Look.","A few teeth marks. Hardly notice.","The %s went home hungry."]},
    "piano":{"goal":"The brakes are gone. Save the %s","how":"Hit the hay to slow down",
        "lost":["That took a knock!","It won't take another!","So much for the %s"],
        "said":["","It arrived. Mostly.","A few dents add character.","Smooth as you like."]},
    "fuse":{"goal":"Don't let the %s blow up","how":"Splash through the puddles to cool it",
        "lost":["That was a warning shot!","One more and it goes!","Three, two, one..."],
        "said":["","Mostly smoke by now.","A bit singed. Still counts.","Cool as you like."]},
    "glass":{"goal":"Not one crack in the %s","how":"Every pothole counts. Weave between them",
        "lost":["Crack!","It is holding by a splinter!","That was the sound of money"],
        "said":["","It has character now.","Turn that side to the wall.","You could sell it as new."]},
    "ice":{"goal":"Get the %s there before it melts","how":"Stay in the shade of the cloud",
        "lost":["It's dripping!","Is it meant to be that small?","That's a puddle"],
        "said":["","Bring a straw.","A little slimmer. It suits it.","Still frosty."]},
    "bear":{"goal":"Keep the %s nice and calm","how":"The engine upsets it. Let go and coast",
        "lost":["Easy now!","Not happy at all...","That's quite enough of that"],
        "said":["","We'll walk next time.","Only a little fuss.","Calm as anything."]}}
## What the customer wrote on a freight order.
const Freight:=preload("res://play/freight.gd")

## Career jobs with a rule other than the straps, and the animal in a chase.
const RULES := {1:["glass"],3:["eggs",1029],5:["piano"],8:["bear"],9:["eggs",1033],12:["fuse"],14:["bear"],16:["fish"],17:["glass"],19:["ice"],25:["ice"],
    27:["glass"],28:["eggs",1025],30:["bear"],31:["strap"],
    44:["strap"],46:["bear"],48:["fuse"],50:["bear"]}
## Jobs that borrow a rule but not its words.
const OWN := {
    1:{"goal":"Don't spill the milk","how":"Every pothole spills some. Weave between them",
        "lost":["There goes a pint!","The cats are following us!","No use crying over it"]},
    55:{"goal":"Keep the rocket cool to the pad","how":"Run the front wheels through the blue pools",
        "lost":["First fuse gone!","One fuse left!","Launch scrubbed!"]}}
const PESTS := [1023,1033,1061,1025,1049,1058,1035]
const FULL := 3
const LANE := 1.6 ## how far from the middle a ring, a bale or the shade can sit
const POOL_RADIUS := .95
const GLASS_SPEED := 5. ## m/s, safe crossing speed for a pothole
## Glass Sheets. The line around the first hole leads to the ramp.
## Two on the left, two on the right, then a switch at the last bend.
## Give the driver room to straighten out as the opening corner
## unwinds. The coins use these same measured offsets.
const FIRST_HOLE:={24:-1.658,45:1.512}
const GLASS_SHEETS := [1.2,-.7,-.9,1.1,1.1,-.9]
## Move these potholes toward the outside of the bends. A second
## dodge immediately after landing is particularly hard on a long bed.
const KILN:={
    1250:{1:1.23,3:-1.52,5:1.187,6:1.495,7:-1.372},
    1253:{3:-.798,6:-1.482,7:1.594,8:.73,9:-1.266},
    1348:{0:1.434,1:-1.526,2:1.124,4:1.361,5:-1.151}
}

## The launch road and four hazardous freight runs. Break up the long
## one-sided runs and change the rhythm on the far bank of a bridge.
const SPLASHES:={
    52:[1.47,-1.51,1.58,-1.46,1.46,-1.53,-1.72,1.55,-1.64],
    1320:[-1.31,1.68,-1.65,1.72,-1.67,1.77,1.35,-1.72,1.62,1.77,-1.51],
    1322:[-1.48,1.54,1.69,-1.7,1.61,-1.56,1.62,1.63,-1.62,1.74,-1.42,-1.45,1.6],
    1366:[-1.56,1.71,-1.46,1.77,-1.73,1.67,-1.62],
    1379:[1.68,-1.72,1.5,-1.56,1.74,-1.52,-1.61,1.64,-1.62,1.69]
}
const FLIGHT := 1.35 ## seconds a fish is in the air
const CATCH := Vector2(.92,2.4) ## how near the tank must be, across and along
const SHADE := Vector2(1.42,4.2)
## Coins lie in lines along the way worth driving. Taking a whole line is a trick, and
## every coin keeps the chain alive, so a good line links one trick to the next.
const COIN_GAP := 2.3
const LINE := 8 ## coins in a line
## Trampolines: the launch speed, and how near the middle the truck has to be.
const LAUNCH := 5.8
const PAD := .95
## Every fifth trick fills the boost. The player lights it: it banks the pile, and nothing
## can go wrong while it burns.
const BOOST_TIME := 3.6
const EASE := .8 ## the last part of it slows down again
## Drive owns these rules. A strong link back would retain the whole route,
## its encounters and its coins after every trip to the garage.
var _driver:WeakRef
var d:
    get:return _driver.get_ref()
var kind := ""
var errand:Rounds
var left := FULL
var last_loss:=""
var tip := 0.
var best_s := 0. ## furthest point of any attempt, for the flag
var tries := 0
var leaps: Array[float] = []
var next_leap := 0
var leap := {}
const Milk:=preload("res://play/milk.gd")
var milk:Milk
var hay: Array[Dictionary] = []
var wide_fuse := false
var axle_glass:=false
var goose := -INF
var full := 0. ## the goose is busy with what she took
var fright := 0.
const HORN_COOLDOWN := 7.
var honk_wait := 0.
var spray:=27.
var melt := 0.
var cloud := Vector2.ZERO ## distance along, offset across
var shaded := true
var air := 0.
var knock := 0.
## Tricks pile up winnings that are not safe yet, and each trick in a row multiplies the
## whole pile. Easing off, a boost or the door banks it. A drop or a crash spills it.
const CHAIN := 5 ## tricks to fill a boost
const TOP := 10 ## and the highest the multiplier goes
const CHAIN_TIME := 3.
const SPILL := 8 ## coins that roll down the road after a spill, worth a part of it
const NEAR := .8 ## metres between the truck and something it just missed
var pile := 0.
var fuel := 0
var wanted := false ## the button was pressed, but the road ahead is shut
var pressed := false
var spilled: Array[Dictionary] = []
var brushed := {}
var kick := 0. ## push out of a slide, in seconds
var at_stake := 0. ## everything that was on board when the last one went
var finale := 0
var level := 1.
var chain := 0
var chain_left := 0.
var coins: Array[Dictionary] = []
var lines: Array[int] = [] ## coins still to take in each line, 0 when it is complete
var streak := 0 ## coins in a row, for the pitch
var next_coin := 0
var pads: Array[Dictionary] = []
var boost := 0.
var charged := false ## full, and waiting for the button
var boosts := 0
## Rush: the finish leads straight back to the start and every drop is harder.
var rush := false
var laps := 0
var gentle := 1. ## the level of the first drop
var top := 0. ## and its top speed
var slide := 0.
const SHORT := .65 ## seconds until straightening up earns a kick
const LONG := 1.2 ## seconds of sliding for the big kick
var shave := 0.
var rng := RandomNumberGenerator.new()

func _init(drive) -> void:
    _driver=weakref(drive)
    kind=d.job.twist
    wide_fuse=kind=="fuse" and d.route.wide
    axle_glass=kind=="glass" and (d.route.wide or d.setup.truck==23)
    level=preload("res://play/levels.gd").LEVEL.get(int(d.job.key),1.)
    if kind in Errands.TEXT:
        errand=Rounds.new(drive)
    gentle=level
    top=d.speed_limit
    if kind in ["strap","cake"]:
        d.load_state.feel=d.load_state.feel.duplicate()
    var a:float=d.route.start+34.
    var b:float=d.route.finish-34.
    if kind=="fish":
        while a<b:
            leaps.append(a)
            a+=42.
    elif kind=="piano":
        a-=4.
        while a<b+14.:
            # On the outside of the bend ahead, where a truck without brakes ends up.
            var turn:float=d.route.bend(a+10.)
            var side:=-signf(turn) if absf(turn)>.02 else (1. if hay.size()%2 else -1.)
            hay.append({"s":a,"x":LANE*.7*side,"hit":false})
            a+=21.
    elif kind in ["fuse","glass"]:
        # Puddles to drive through, or holes to drive around. Never twice in the same place.
        rng.seed=int(d.job.seed)
        var side:=1. if rng.randf()<.5 else -1.
        # Leave a last cooling pass near the pad. The tractor's front
        # axle gets there several metres before its centre crosses the line.
        var until:=b+(16. if wide_fuse else 10.)
        while a<until:
            if not (kind=="glass" and absf(d.route.bend(a))>.035 or d.route.is_bridge(a) or d.route.road(a).id in d.Course.TUNNELS):
                var x:=_pool_lane(hay.size()) if wide_fuse else side*rng.randf_range(.75 if kind=="fuse" else .4,1.)*LANE
                # Keep the seeded distances and leave a line through each hairpin.
                if d.job.key==1257 and hay.size()<GLASS_SHEETS.size():x=GLASS_SHEETS[hay.size()]
                if d.job.key in KILN:x=KILN[d.job.key].get(hay.size(),x)
                if d.job.key in SPLASHES and hay.size()<SPLASHES[d.job.key].size():x=SPLASHES[d.job.key][hay.size()]
                if hay.is_empty() and d.job.key in FIRST_HOLE:x=FIRST_HOLE[d.job.key]
                # The pit still belongs to its lane on the wider quarry road.
                if axle_glass:x*=minf(d.route.span,front_track()/1.155)
                hay.append({"s":a,"x":x,"hit":false})
            if rng.randf()<.72:side=-side
            a+=27. if kind=="fuse" else rng.randf_range(24.,31.)
    if d.job.key==1:
        milk=Milk.new()
        milk.install(hay)
    if kind=="fuse":
        # The spray stays on the radiator through a tunnel or bridge.
        # Remember the dry run to the next pool, or the finishing line.
        var end:float=d.route.finish+(d.axles.x if wide_fuse else d.nose)
        for i in range(hay.size()-1,-1,-1):
            hay[i].run=maxf(27.,end-hay[i].s)
            end=hay[i].s
    if not errand or kind in ["salvage","span"] or d.job.key==1351:_trampolines()
    _coins()
    reset()

## On the launch road the driver learns four pairs, then four quick
## lane changes. Bring the first pair within reach of the centre line.
func _pool_lane(i:int) -> float:
    var left:=i%4<2 if i%12<8 else i%2==0
    var lane:=1.5 if i<2 else (2.25 if i<10 else 2.69 if i<20 else 3.062)
    return -lane if left else lane

## One big jump every so often, on straight road with nothing else going on.
func _trampolines() -> void:
    if kind in ["bear","fish"] or d.route.wide or d.tune.articulated or int(d.setup.trailer)>0 or d.setup.truck in [13,24]:return
    # Research Rover shares the road with two passing cars. Launch
    # after each encounter so drivers can see and clear the other lane.
    var rover:bool=d.job.key==1351
    var a:float=d.route.start+(96. if rover else 62.)
    while a<d.route.finish-45.:
        if _open_road(a-6.,a+20.) and _approach(a):
            pads.append({"s":a,"x":LANE*.55*(1. if rover or pads.size()%2 else -1.),"hit":false})
            a+=105. if rover else 85.
        else:a+=3.

## Give a fast truck room to land after a steep crest. Otherwise it
## sails right over the board even when the driver is on its line.
func _approach(s:float) -> bool:
    for i in 5:
        if d.route.grade(s-i*3.)<-.32:return false
    return true

func _open_road(from:float,to:float) -> bool:
    for stop in d.route.stops:
        if stop.s>from-6. and stop.s<to+22.:return false
    for e in d.world.obstacles:
        if e.type in ["park","animal","rolling"] and e.s>from-6. and e.s<to+8.:return false
    for spot in hay:
        if spot.s>from and spot.s<to:return false
    var at:=from
    while at<=to:
        var part:Dictionary=d.route.road(at)
        if d.route.is_bridge(at) or part.id in d.Course.TUNNELS or part.id>=1205 or absf(d.route.bend(at))>.022:return false
        at+=2.
    return true

## Where a good driver would be. The coins follow it.
func _line(at:float) -> float:
    if errand and kind in ["round","local","span","dynamo","relay","shoal"]:return errand.line(at)
    match kind:
        "flurry":return errand.globe.trail(at)
        "colt":return errand.foal.line(at)
        "premiere":
            var run:float=at-d.route.start
            return 1.31*(smoothstep(14.,33.,run)-2.*smoothstep(102.,143.,run)+smoothstep(289.,325.,run))
        "ice":return LANE*.8*sin((at-d.route.start)*.062)
    var marks:Array=hay if kind in ["fuse","piano","glass"] and hay else d.route.stamps
    for i in range(marks.size()-1,-1,-1):
        if marks[i].s>at:continue
        var from:=_aim(marks[i])
        if i+1>=marks.size():return from
        return lerpf(from,_aim(marks[i+1]),smoothstep(marks[i].s,marks[i+1].s,at))
    return 0.

func _aim(mark:Dictionary) -> float:
    # Around a pothole, not through it.
    if kind=="glass":
        var side:=1. if mark.x>0. else -1.
        var wish:float=front_track()+.7
        if axle_glass or d.setup.truck==24:
            # A coin trail must never steer the deck beyond the barrier.
            var room:=maxf(.0,d.route.width(mark.s)-d.width*.5-.201)
            return -side*clampf(wish-absf(mark.x),.0,room)
        return mark.x-side*wish
    if wide_fuse:return mark.x
    return clampf(mark.x,-LANE,LANE)

func _coins() -> void:
    var at:float=d.route.start+15.
    var k:=0
    while at<d.route.finish-COIN_GAP*LINE-4.:
        var over:={}
        for pad in pads:
            if pad.s>at-4. and pad.s<at+COIN_GAP*LINE+4.:over=pad
        if over:at=over.s-3.*COIN_GAP
        var row:=[]
        for i in LINE:
            var s:=at+i*COIN_GAP
            var x:float=over.x if over else _line(s)
            # The last coins of a jump hang in the air.
            var up:=0.
            if over and s>over.s:
                var t:float=(s-over.s)/12.
                up=maxf(0.,LAUNCH*t-.5*d.GRAVITY*t*t)
            if _blocked(s,x):break
            row.append({"s":s,"x":x,"up":up,"line":lines.size(),"hit":false})
        if row.size()>4:
            coins.append_array(row)
            lines.append(row.size())
        k+=1
        at+=COIN_GAP*LINE+(9. if k%3 else 17.)

func _blocked(s:float,x:float) -> bool:
    for e in d.world.obstacles:
        if e.type in ["park","break"] and absf(e.s-s)<e.l+2. and absf(e.x-x)<e.w+.7:return true
    for stop in d.route.stops:
        if s>stop.s-3. and s<stop.clear+1.:return true
    return false

func reset() -> void:
    if errand:errand.reset(level)
    left=FULL
    last_loss=""
    if rush:
        laps=0
        level=gentle
        d.speed_limit=top
    _balance_load()
    tip=0.
    pile=0.
    fuel=0
    charged=false
    wanted=false
    pressed=false
    at_stake=0.
    kick=0.
    finale=0
    spilled.clear()
    brushed.clear()
    leap={}
    full=0.
    fright=0.
    honk_wait=0.
    melt=0.
    shaded=true
    air=0.
    knock=0.
    _unchain()
    slide=0.
    shave=0.
    goose=-INF
    cloud=Vector2(d.route.start+1.,0.)
    rng.seed=int(d.job.seed)+tries
    _restock()
    boost=0.
    boosts=0

## Everything that was taken or hit is back on the road.
func _restock() -> void:
    spray=27.
    if milk:milk.reset()
    for bale in hay:bale.hit=false
    for pad in pads:pad.hit=false
    brushed.clear()
    spilled.clear()
    lines.fill(0)
    for coin in coins:
        coin.hit=false
        lines[coin.line]+=1
    next_coin=0
    next_leap=0
    streak=0

## Over the line and straight back to the first metre, a little faster every time.
func lap() -> void:
    laps+=1
    level=gentle*(1.+.07*laps+.012*laps*laps)
    d.speed_limit=top*minf(1.+.03*laps,1.4)
    _balance_load()
    _restock()
    leap={}
    goose-=d.route.distance
    cloud.x-=d.route.distance
    var bonus:=25*laps
    tip+=bonus
    d.emit("lap",[laps,bonus])

static func rule(job:Dictionary) -> Array:
    var which:=Errands.job_rule(job)
    if which:return [which]
    if RULES.has(int(job.key)):return RULES[int(job.key)]
    match int(job.cargo):
        210:return ["cake"]
        303:return ["fish"]
        264:return ["eggs"]
    match str(job.kind):
        "bear","live":return ["bear"]
        "cold":return ["ice"]
        "hot":return ["fuse"]
        "glass":return ["glass"]
    if int(job.key)>=1000 and job.family=="edible":return ["eggs",PESTS[job.zone]]
    return ["strap"]

## Every line a job can say. Maple, the goose and the cake have their own.
static func words(job:Dictionary,key:String):
    if key!="said" and job.twist in Errands.TEXT:return Errands.TEXT[job.twist][key]
    if key=="how" and job.get("kind","")=="haunt":return "Honk when the spirit shakes your load"
    if key=="said" and job.get("event","")=="freight":
        return Freight.NOTES[job.cargo]
    if key=="said" and Customers.REPLIES.has(job.key):
        return Customers.REPLIES[job.key]
    var own:bool=job.cargo in {"cake":[210],"bear":[1021],"fish":[303],"eggs":[264],"piano":[230],"ice":[337]}.get(job.twist,[])
    if OWN.has(int(job.key)):return OWN[int(job.key)][key]
    if own:return TEXT[job.twist][key]
    var name0:String=job.pest_name if job.twist=="eggs" else job.load_name
    var line=PLAIN[job.twist][key]
    if line is Array:return line.map(func(t:String)->String:return t.replace("%s",name0))
    return line.replace("%s",name0)

func text(key:String) -> String:
    return words(d.job,key)

func pay(amount:float,why:String) -> void:
    chain=mini(chain+1,TOP)
    chain_left=CHAIN_TIME
    pile+=amount
    d.emit("tip",[ceili(amount),why,chain])
    if boost>0. or charged:return
    fuel+=1
    if fuel>=CHAIN:
        charged=true
        d.emit("charged")

func _unchain() -> void:
    chain=0
    chain_left=0.
    pile=0.

func worth() -> int:
    return roundi(pile*maxi(1,chain))

## The pile is safe from here on.
func bank(times:=1) -> void:
    var gain:=worth()*times
    if gain>0:
        tip+=gain
        d.emit("bank",[gain,chain,times])
    _unchain()

## The pile is all over the road, and some of it can be caught again.
func _spill(lost:int) -> void:
    # A crash or a drop kills the charge. No kick on the rebound.
    d.sliding=0.
    slide=0.
    kick=0.
    _unchain()
    spilled.clear()
    if lost<SPILL:return
    var side:=1. if rng.randf()<.5 else -1.
    for i in SPILL:
        spilled.append({"s":d.s+d.nose+9.+2.4*i,"x":side*LANE*.75*cos(i*.8),"value":ceili(lost*.6/SPILL),"hit":false})

func _bust() -> void:
    var lost:=worth()
    _spill(lost)
    if lost>0:d.emit("bust",lost)

## Whatever is still riding when the truck gets there counts twice.
func arrive() -> void:
    finale=worth()*2
    bank(2)

## Space, or the big button. Lights a full boost as soon as the road allows it.
func button(down:bool) -> void:
    if down and not pressed and charged:wanted=true
    pressed=down

func _balance_load() -> void:
    # Snapped lashings make the next save harder. With the cake
    # it's the other way round. Each tier lost lowers its centre of mass.
    if kind=="strap":
        d.load_state.frayed=left<FULL
        d.load_state.feel[4]=(1.-.041*(FULL-left))/level
    elif kind=="cake":d.load_state.feel[4]=[1.,1.136,1.376][FULL-left]/level

## Called when the load has gone too far. False means that it was the last one.
func drop(why:="",short_order:=false) -> bool:
    # Give a driver the same recovery time on the last lashing as on
    # the first. A missed delivery still counts during that second.
    if not short_order and (boost>0. or d.grace>0.):return true
    last_loss=why
    left-=1
    var lost:=worth()+roundi(tip*.25)
    at_stake=tip+worth()
    tip*=.75
    fuel=0
    charged=false
    wanted=false
    _spill(lost)
    d.clean=false
    if left<=0:
        d.fail("Load came loose" if errand and why=="lean" else words(d.job,"lost")[2])
        return false
    d.grace=1.1
    if kind=="strap":d.load_state.reseat=1.86
    _balance_load()
    var message:String=words(d.job,"lost")[FULL-left-1]
    if why=="fender":message="Broken bulb" if left==2 else "Last bulb"
    if errand and why=="lean":message="Lashing slipped" if left==2 else "One lashing left"
    d.emit("lose",[FULL-left,message,why,lost])
    return true

## The truck's own rules bend for some jobs. x is throttle, y is the brake.
func pedals(gas:float,foot:float) -> Vector2:
    if kind=="piano":return Vector2(maxf(gas,.3),0.)
    if errand and foot>.08 and d.v<=.18 and d.v>=-.18 and errand.hold_brake():
        return Vector2.ZERO
    return Vector2(gas,foot)

## Extra push along the road, in m/s².
func push() -> float:
    # The telescope spends the charge on the lens stabiliser.
    if kind in ["stars","colt"]:return .0
    if kind=="coil" and boost<=0. and kick<=.0:return errand.field.thrust(d)
    if kind=="premiere" and boost<=0. and errand.race.launch>.0:return errand.race.assist()
    if boost<=0. and kick>0.:return 9.
    if boost>EASE:return 9.
    # Hand the truck back at a speed the next bend can take.
    if boost>0.:return -16. if d.v>minf(d.speed_limit,d.hint_limit) else 0.
    if kind=="bear" and d.throttle<.1:return .7 # a loaded truck rolls well
    return 1.45*level if kind=="piano" else 0.

## Start behind the load even on a long trailer. Leave enough room
## to see the animal coming and to use the horn before it reaches us.
func _chase_lead() -> float:
    return maxf(13.,10.-d.tail)

func horn() -> void:
    if kind!="eggs" or honk_wait>0. or full>0. or d.s-goose>=_chase_lead()+3.:return
    honk_wait=HORN_COOLDOWN
    fright=.9
    d.emit("shoo")

func step(dt:float) -> void:
    var l=d.load_state
    l.health=1.
    _boost(dt)
    knock=maxf(0.,knock-dt)
    tip+=maxf(0.,d.v-6.)*dt*.9
    for e in d.requests:
        if e[0]=="stamp":pay(1.5,"Stamp")
        elif e[0] in ["collision","gate"] or e[0]=="edge" and e[1]>.25:_bust()
        elif e[0]=="saved":
            if e[1]>1.02:pay(8.,"Miracle save")
            else:pay(4.,"Nice save")
    if d.airborne:air+=dt
    else:
        if air>.3:pay(3.,"Big air")
        air=0.
    _bounce()
    _brush()
    _collect()
    _regain()
    _tricks(dt)
    match kind:
        "bear":_bear(l,dt)
        "fish":_fish(dt)
        "eggs":_eggs(dt)
        "piano":_piano()
        "ice":_ice(dt)
        "fuse":_fuse(dt)
        "glass":_glass()
        _:
            if errand:errand.step(self,dt)
    if d.state==d.RUNNING and l.lost:
        l.settle()
        if kind=="piano":
            # Three strings can snap. The piano itself only falls once.
            left=1
            d.grace=0.
        drop("lean")

func _bounce() -> void:
    for pad in pads:
        if pad.hit or d.s<pad.s-.3:continue
        pad.hit=true
        if absf(d.x-pad.x)>PAD+d.width*.25 or d.v<4. or d.airborne:continue
        d.launch(LAUNCH,pad.x)
        d.emit("ramp",pad)

func _collect() -> void:
    var half:float=d.axles.z+.5 if wide_fuse else d.width*.5
    var reach:float=half+(1.7 if boost>0. else .2)
    while next_coin<coins.size():
        var coin:=coins[next_coin]
        if coin.s>d.s+.8:return
        next_coin+=1
        # A coin in the air needs the truck in the air.
        if absf(coin.x-d.x)>reach or coin.up>.35 and d.lift<.12 and boost<=0.:
            streak=0
            continue
        coin.hit=true
        streak+=1
        if chain:pile+=.5 if boost>0. else .25
        else:tip+=1.
        if chain:chain_left=maxf(chain_left,1.1)
        d.emit("coin",[next_coin-1,streak])
        lines[coin.line]-=1
        if lines[coin.line]==0:pay(2.,"Full line")

## Coins that fell off are worth going after.
func _regain() -> void:
    for i in spilled.size():
        var coin:=spilled[i]
        if coin.hit or d.s+d.nose<coin.s:continue
        coin.hit=true
        if absf(coin.x-d.x)>d.width*.5+.35 or d.airborne:continue
        tip+=coin.value
        d.emit("regain",[i,coin.value])

## Things that very nearly went wrong. The faster and the closer, the better.
func _brush() -> void:
    for i in d.world.obstacles.size():
        var e:Dictionary=d.world.obstacles[i]
        if e.hit or brushed.has(i) or e.type not in ["traffic","park","break","rolling","animal"]:continue
        if e.s>d.s or e.s<d.s-6.:continue
        brushed[i]=true
        var gap:float=absf(e.x-d.x)-e.w-d.width*.5
        if d.v<7.5 or gap>NEAR or boost>0. and e.type=="break":continue
        d.emit("whoosh",e)
        pay(6. if e.type=="traffic" else 3.,"Near miss")

## Never into a closed gate: it waits for that, then goes.
func _boost(dt:float) -> void:
    var l=d.load_state
    if boost>0.:
        boost-=dt
        chain_left=CHAIN_TIME
        d.grace=maxf(d.grace,.7)
        # The load sits as if it were glued on.
        l.sway*=exp(-6.*dt)
        l.spin*=exp(-6.*dt)
        l.heat*=exp(-1.5*dt)
        if boost<=0.:
            boost=0.
            d.emit("boost_end")
        return
    if not wanted or not leap.is_empty() or errand and errand.wait_for_clear():return
    for g in d.world.gates:
        if not g.passed and g.value<.99 and g.s>d.s and g.s<d.s+85.:return
    charged=false
    wanted=false
    fuel=0
    bank()
    boost=BOOST_TIME
    boosts+=1
    d.emit("boost")

## Showing off. Hold a slide, or run along the edge without touching it.
func _tricks(dt:float) -> void:
    if not d.airborne:chain_left-=dt
    if chain and chain_left<=0.:bank()
    kick=maxf(0.,kick-dt)
    if d.sliding and not d.airborne:
        var before:=slide
        slide+=dt
        if before<SHORT and slide>=SHORT:d.emit("slide_ready",1)
        if before<LONG and slide>=LONG:d.emit("slide_ready",2)
    else:
        # Straightening up lets the wound-up wheels go.
        if slide>=SHORT and d.slide_exit and not d.airborne:
            var long:=slide>=LONG
            kick=.6 if long else .3
            pay(7. if long else 3.,"Long slide" if long else "Nice slide")
            d.emit("kick",2 if long else 1)
        slide=0.
    var edge:float=d.route.width(d.s)-absf(d.x)-d.width*.5
    if edge<.18 and d.v>9. and d.time-d.last_touch>1.:
        shave+=dt
        if shave>=.4 and shave-dt<.4:pay(3.,"Close shave")
    elif edge>.9:shave=0.

## How close the next one is to going, 0 to 1. The screen, the sound and the camera use it.
func danger() -> float:
    if boost>0. or d.state!=d.RUNNING:return 0.
    var l=d.load_state
    var worst:=smoothstep(.6,1.05,l.sway.length()) if l.feel else 0.
    if errand:worst=maxf(worst,errand.risk)
    match kind:
        "bear":worst=maxf(worst,smoothstep(.62,.95,l.heat))
        "eggs":
            if goose>-INF and full<=0. and fright<=0.:worst=maxf(worst,1.-smoothstep(.8,4.,d.s+d.tail-goose))
        "fuse":worst=maxf(worst,smoothstep(.68,.95,melt))
        "ice":
            if not shaded:worst=maxf(worst,smoothstep(.45,.95,fposmod(melt*FULL,1.)))
    return worst

func _bear(l,dt:float) -> void:
    if boost>0.:return
    # Three seconds of gas is a lot. Two seconds of coasting settles her again.
    if d.throttle>.1:
        l.heat=minf(1.,l.heat+dt*.42*level*d.throttle)
        l.noise=maxf(l.noise,.7*d.throttle)
    else:l.heat=maxf(0.,l.heat-dt*.2)

func _fish(dt:float) -> void:
    # Advance each marker once, including those passed under a boost.
    # On a bend the route distance can differ from speed times the step.
    var crossed:=false
    while next_leap<leaps.size() and d.s>=leaps[next_leap]:
        next_leap+=1
        crossed=true
    if leap.is_empty():
        if not crossed or boost>0. or d.v<=1.:return
        var way:=-1. if d.x>.35 else (1. if d.x< -.35 else (1. if rng.randf()>.5 else -1.))
        var land:float=clampf(d.x+way*rng.randf_range(1.35,1.9),-LANE,LANE)
        leap={"who":left-1,"s0":d.s,"x0":d.x,"s":d.s+maxf(d.v,5.)*FLIGHT,"x":land,"t":0.}
        d.emit("leap",leap)
        return
    leap.t+=dt
    # At the rim for the last two simulation ticks. A fish touching
    # the tank then still lands inside as the truck steers away.
    if leap.t>=FLIGHT-.04 and absf(d.x-leap.x)<CATCH.x and absf(d.s-leap.s)<CATCH.y:
        leap.rim=true
    if leap.t<FLIGHT:return
    var was:=leap
    leap={}
    if was.get("rim",false):
        pay(5.,"Caught!")
        d.emit("catch",was)
    else:
        d.emit("miss_fish",was)
        d.grace=0.
        drop("fish")

func _eggs(dt:float) -> void:
    full=maxf(0.,full-dt)
    fright=maxf(0.,fright-dt)
    honk_wait=maxf(0.,honk_wait-dt)
    if goose==-INF:
        if d.s>d.route.start+16.:
            goose=d.s-_chase_lead()
            d.emit("goose")
        return
    var gap:float=d.s+d.tail-goose
    # Faster the longer it goes on, and never far enough behind to forget.
    var pace:float=14.1+2.5*d.progress()+.3*maxf(0.,gap-7.)
    # A tractor needs a chance to get away between honks.
    pace*=level*clampf(top/17.,.73,1.)
    # Match Training's speed limiter without rewarding a slow driver.
    # Use the original top speed so Rush still gets harder on every lap.
    if d.steering_assist==d.TRAINING:pace*=clampf(d.assisted_speed()/top,.84,1.)
    # At top speed the animal sprints too. Keep the gain below
    # one so accelerating still helps. Boost leaves it behind.
    if boost<=0.:pace+=clampf(.95*(d.v-16.),0.,3.4)
    if full>0.:pace=5.
    if fright>0.:pace=5.
    goose+=pace*dt
    if gap<.5 and full<=0. and fright<=0.:
        full=3.2
        d.grace=0.
        d.emit("peck")
        drop("goose")

func _piano() -> void:
    var bumper:float=d.s+d.nose
    for bale in hay:
        if bale.hit or bumper<bale.s-.5 or d.s+d.tail>bale.s:continue
        if absf(d.x-bale.x)>d.width*.5+.55:continue
        bale.hit=true
        d.v*=.58
        d.pitch_rate-=.5
        pay(2.,"Bullseye")
        d.emit("hay",bale)
    if knock>0.:return
    for e in d.requests:
        var hard:bool=e[0]=="collision" or e[0]=="gate" or e[0]=="edge" and e[1]>.5
        if hard:
            knock=1.2
            d.grace=0.
            drop("knock")
            return

## The HUD and the marker over the road point to the same target.
## A missed bale can still be clipped by the back of the truck.
func next_spot() -> Dictionary:
    for spot in hay:
        if spot.hit or kind=="piano" and spot.s<d.s+d.nose:continue
        return spot
    return {}

func spot_gap(spot:Dictionary) -> float:
    var front:float=d.axles.x*cos(d.yaw+d.drift) if wide_fuse or axle_glass else d.nose
    return spot.s-(d.s+front)

func spot_offset(spot:Dictionary) -> float:
    # The wings overhang the lane. Only the front tyres throw up water.
    var x:float=d.x
    if wide_fuse or axle_glass:x+=d.axles.x*sin(d.yaw+d.drift)
    return spot.x-x

## A puddle or a pothole counts once, even when the driver misses it.
func _reached(reach:float) -> Dictionary:
    var spot:=next_spot()
    if not spot or spot_gap(spot)>0.:return {}
    spot.hit=true
    var half:float=d.width*.5+reach
    if kind=="glass":half=front_track()+reach
    elif wide_fuse:half=d.axles.z+POOL_RADIUS
    spot["on"]=absf(spot_offset(spot))<half and not d.airborne
    return spot

func _fuse(dt:float) -> void:
    # It is lit in sight of the first puddle, so nobody loses one before they can do anything.
    var school:bool=d.steering_assist==d.TRAINING
    if boost<=0. and (not hay or d.s>hay[0].s-23.):
        var heat:=.17*level*(27./spray)
        melt+=dt*heat*(.818 if school else 1.)
    var pool:=_reached(.45)
    if pool:spray=27.
    if pool and pool.on:
        var water:=.5
        spray=pool.run
        if not wide_fuse:
            # Clipping the edge is useful. Splitting a puddle cools
            # the whole grille and buys time for the next corner.
            var wide:float=d.width*.5+.45
            water=lerpf(.734,.322,smoothstep(.146,wide*.831,absf(spot_offset(pool))))
        else:
            # A shallow splash still helps. Heading through the middle
            # buys enough cooling to reach the next pair at cruising speed.
            var off:=absf(spot_offset(pool))
            water=lerpf(.813,.575,smoothstep(.52,d.axles.z+POOL_RADIUS,off))
        melt=maxf(0.,melt-water)
        pay(2.,"Splash")
        d.emit("puddle",pool)
    if melt>=1.:
        melt=.25
        d.grace=0.
        drop("bang")

## The low-loader deck and the dump body's edges are wider than the
## front tyres. On the hover truck the central skid follows the ruts.
func front_track()->float:
    if axle_glass:return d.axles.z+.174
    if d.setup.truck==24:return 1.424
    return d.width*.5

func hole_reach() -> float:
    # Training lets the outer tread skim the crumbling rim.
    var edge:float=-.4+.3*level
    if d.steering_assist==d.TRAINING:
        edge=minf(edge,maxf(-.472*front_track(),edge*.583-.38))
    return edge

func _glass() -> void:
    var hole:=_reached(hole_reach())
    if not hole:return
    if milk and milk.splash(self,hole):return
    if not hole.on:
        pay(2.,"Dodged")
        return
    d.emit("pothole",hole)
    d.pitch_rate-=.45
    if d.v>GLASS_SPEED:drop("crack")

func canopy() -> Vector2:
    return Vector2(1.817,5.124) if d.steering_assist==d.TRAINING else SHADE

func _ice(dt:float) -> void:
    if d.v>.5 or cloud.x>d.route.start+2.:
        # It drifts at its own speed, but waits for a slow truck.
        var ahead:float=cloud.x-d.s
        var pace:float=9.6+2.6*sin(cloud.x*.043)-clampf(ahead-2.,-6.,9.)*.75
        # and it does not run off while the truck is still getting going.
        cloud.x+=clampf(pace,0.,d.v+1.5)*dt
        if boost>0.:cloud.x=maxf(cloud.x,d.s)
        var weather:float=cloud.x-d.route.start
        cloud.y=LANE*.8*sin(weather*.062)
        if d.route.wide:
            # Over the salt flats the shade has further to travel. The
            # low-loader can match the long sweeps at a measured pace.
            cloud.y=2.73*sin(weather*.057)+.593*sin(weather*.116)
    var off:=Vector2(d.x-cloud.y,d.s-cloud.x)/canopy()
    shaded=off.length()<1. or d.route.road(d.s).id in d.Course.TUNNELS
    if shaded or boost>0.:return
    melt+=dt*.14*level*(.67 if d.steering_assist==d.TRAINING else 1.)
    if melt>=float(FULL-left+1)/FULL:
        d.grace=0.
        drop("melt")

func result() -> Dictionary:
    var score:={"stars":clampi(left,1,FULL),"tip":roundi(tip),"finale":finale,"line":words(d.job,"said")[clampi(left,1,FULL)]}
    if milk:
        score.kittens=milk.count
        score.litter=milk.mask()
        if milk.count:score.line=milk.answer()
    if errand:score.errand={"good":errand.good,"bad":errand.bad,"exact":errand.exact,"total":errand.due if errand.due else errand.stops.size()}
    if kind=="premiere":
        score.errand.total=errand.race.cars.size()
        score.errand.place=errand.race.place
        if score.stars!=4-score.errand.place:
            score.line="Split the tickets and the repairs?"
            if score.errand.place==1:
                score.line="You won! I’ll pay for the bulb." if score.stars==2 else "You won! I’ll pay for the bulbs."
    return score
