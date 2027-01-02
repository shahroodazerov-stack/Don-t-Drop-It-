## Damped two-axis cargo. Each load can lose condition in a different way.
## Values are normalized, 1 means loss of restraint and 0 is the centreline.
extends RefCounted
var kind := "cargo"
var load_id := 210
var sway := Vector2.ZERO
var wave := Vector2.ZERO
var spin := Vector2.ZERO
var flow := Vector2.ZERO
var risk := .0
var heat := .0
var health := 1.
var brace := 1.
var holding := false
var noise := .0
var lost := false
var shock := .0
var timer := .0
var bell := .0
var shiver := .0
var hush := .0
var polarity := .0
var tilt_peak := .0
var last_peak := .0
var scraped := false
var broken := ""
var requests: Array = []
var events: Array = []
var last_event := -5.
var steady := .0
var decay := 1.
var tune: Dictionary
var assist := 1
var deadline := 1.
var excess := .0
var splash_timer := .0
var stretch := .0
var strain := .0
var next_wobble := .0
var left_lean := .0
var rank := 1
## Tippable loads balance like a broom on a palm: it leans slowly, tips
## by itself past TIP, and comes back when the truck is steered under it.
const TIP := .62
const FALL := 1.2
## How each load answers the road: [pace, drag, jolt, give, hold]. Pace is how quickly
## it leans, drag how soon it stops rocking, jolt how much a bump matters, give how far
## it squashes and hold how firmly it sits. Loads that spill, wake or splash keep their
## own rules below.
const FEEL := {"cake":[7.4,2.7,1.,1.,1.], "stack":[6.4,2.,1.1,.45,1.6], "glass":[9.4,3.4,1.5,.08,1.5],
    "roll":[7.,1.7,.8,.2,1.75], "gust":[6.2,2.5,.8,.35,1.4], "heavy":[5.,2.3,.55,.16,1.55], "cargo":[8.2,2.9,1.,.3,1.35],
    "tow":[5.,2.2,.5,.1,1.5], "magnet":[8.,2.6,.9,.1,1.4], "hot":[8.6,3.,1.,.16,1.3], "cold":[8.2,2.9,1.,.2,1.4],
    "haunt":[7.6,2.3,1.,.5,1.45]}
var feel: Array = []
var scare := 0.
var saves := 0
## Secondary motion, for show only. The top trails the base, the load hops when the
## truck drops away, and lands with a squash.
var whip := Vector2.ZERO
var whip_rate := Vector2.ZERO
var hop := 0.
var hop_rate := 0.
var squash := 0.
var squash_rate := 0.
var thump := 0.
var helm := 0.
var frayed:=false
var reseat:=0. ## seconds of give while the remaining sling takes the weight

func _init(order: Dictionary, stats: Dictionary, par: float, ease: int) -> void:
    kind = order.kind
    load_id = order.cargo
    tune = stats
    rank = order.rank
    feel = FEEL.get(kind,[])
    assist = ease
    deadline = par*1.66 + 9.
    next_wobble = 7.4

func restart(fresh_trip:=false) -> void:
    frayed=false
    reseat=.0
    if fresh_trip:
        timer = 0.
        saves = 0
        tilt_peak = 0.
        scraped = false
    sway = Vector2.ZERO
    wave = Vector2.ZERO
    spin = Vector2.ZERO
    flow = Vector2.ZERO
    brace = 1.
    heat = 0.
    risk = 0.
    shock = 0.
    noise = 0.
    bell = 0.
    broken = ""
    lost = false
    last_event = -5. if fresh_trip else timer
    steady = .0
    excess = .0
    shiver = 0.
    hush = 0.
    polarity = 0.
    splash_timer = 0.
    last_peak = 0.
    holding = false
    strain = 0.
    scare = 0.
    stretch = 0.
    whip = Vector2.ZERO
    whip_rate = Vector2.ZERO
    hop = 0.
    hop_rate = 0.
    squash = 0.
    squash_rate = 0.
    helm = 0.
    thump = 0.
    next_wobble = 7.4 if fresh_trip else timer+7.
    events.clear()

func emit(key: String, strength:=1.) -> void:
    events.append([key,strength])

func fail(reason: String) -> void:
    if lost: return
    lost = true
    broken = reason
    emit("lost")

func horn() -> void:
    if kind in ["quiet","live","bear"]:
        heat += .45 if kind == "bear" else .32
        noise = 1.
        emit("noise")
    if kind=="haunt":
        if shiver>0.:emit("calm")
        hush = 3.1
        shiver = 0.
        next_wobble = timer+8.

func damage(amount: float, signal_name: String) -> void:
    if lost: return
    health = maxf(0.,health-amount)
    if amount > .046:
        emit(signal_name,amount)
    if health <= .001: fail(reason())

func reason() -> String:
    match kind:
        "cake": return "The top tier slipped"
        "quiet": return "Too much rattling"
        "glass": return "The load cracked"
        "bear": return "Maple woke up"
        "live": return "Your passenger needs a rest"
        "fish","liquid": return "Too much spilled"
        "magnet": return "The magnet came loose"
        "hot": return "The load overheated"
        "cold": return "The ice pack melted"
        "haunt": return "The spirits got loose"
        "tow": return "The tow bar came free"
        _: return "The load came loose"

func hit(severity: float, side: float, why := "impact") -> void:
    if lost or severity<.014: return
    var amount := severity*float([.57,.86,1.][assist])
    shock = maxf(shock,amount)
    # A crash throws a balanced load wide, but a quick driver can still catch it.
    spin += Vector2(side,-.52)*amount*(3.1 if feel else 5.3)
    flow += Vector2(side,-.39)*amount*4.4
    if kind in ["bear","quiet","hot","live"]:
        heat += amount*.46
    if kind in ["fish","liquid"]: emit("spill",amount)
    if why == "edge": scraped = true
    damage(amount*(.87 if kind=="glass" else .52),"hurt")

func magnet(side: float, mass: float) -> void:
    polarity += side * mass
    spin.x += side*mass*2.1
    heat = clampf(heat + mass*.22,0.,1.)

## lateral is rightward vehicle acceleration, so inertia moves the load
## toward its local +X. Forward acceleration pulls a payload toward -Z.
func update(dt: float, lateral: float, forward: float, impact: float, speed: float, road: String, grip: bool, bank: float, pitch: float, gust: float) -> void:
    if lost: return
    timer += dt
    hush = maxf(hush-dt,0.)
    shock = move_toward(shock,0.,dt*2.65)
    polarity *= exp(-1.7*dt)
    if grip and brace>.002 and (holding or brace>.1):
        holding = true
        brace = maxf(0.,brace-dt*.303)
    else:
        holding = false
        if not grip: brace = minf(1.,brace+dt*.196*float(tune.rewind))
    secondary(dt,impact+thump)
    if feel:
        _balance(dt,lateral,forward,impact,speed,bank,pitch,gust)
        return
    var protection := (1.65 if holding else 1.)*float(tune.balance)*float([1.42,1.09,.96][assist])
    var impulse := impact*float(tune.cushion)/(1.59 if holding else 1.)
    var softness := .65 if kind in ["fish","liquid"] else .95
    var omega := 6.23
    var effective := Vector2(lateral*.076+gust*.057+bank*.81+polarity*.29, -forward*.078-pitch*.61)
    var target := effective * softness/protection
    var damping := float(tune.damping)*.56
    if holding: damping += .23
    spin += ((target-sway)*omega*omega-spin*2.*damping*omega)*dt
    if impulse>.001:
        spin += Vector2(sin(timer*15.),cos(timer*7.5)*.7-.24)*impulse*4.6
    spin = spin.limit_length(11.)
    sway += spin*dt
    sway = sway.limit_length(1.68)
    var tip := maxf(absf(sway.x),absf(sway.y)*.9)+shock*.32
    if kind == "fish" or kind == "liquid":
        var goal := effective * 1.15/protection
        flow += ((goal-wave)*23.8 - flow*(2.12 if not holding else 4.8))*dt
        if impulse>.01:
            flow += Vector2(sin(timer*13.),-1.)*impulse*3.18
        flow = flow.limit_length(9.)
        wave = (wave+flow*dt).limit_length(1.74)
        var crest := absf(wave.x)+absf(wave.y)*.83
        var overflow := maxf(.0,crest-.878)
        if overflow>0.:
            damage(overflow*dt*.41,"spill")
            if timer > splash_timer:
                splash_timer = timer+.64
                emit("spill",overflow)
        if crest>.39 and flow.length()>1. and timer-last_event>.62:
            last_event = timer
            emit("wave",crest)
        risk = maxf(tip*.5,crest*.88)
    elif kind in ["bear","quiet","live"]:
        var on_wood := road in ["timber","wood"]
        var clatter := .018
        if on_wood: clatter = .088
        if road in ["cobbles","mud","dirt","sand"]: clatter = .049
        noise = maxf(noise-dt*1.32,clampf((speed*clatter+maxf(.0,speed-9.)*.073 + absf(forward)*.046+absf(lateral)*.031+impulse*2.73)*float(tune.quiet)*(.58 if holding else 1.),0.,1.47))
        var loudness := (maxf(.0,noise-.62)*.71-maxf(.0,.61-noise)*.39)
        heat = maxf(0.,heat + dt*loudness*float([.62,1.,1.13][assist]))
        if heat>.62 and timer-last_event>2.6:
            last_event = timer
            emit("noise",heat)
        if heat>=1.: fail(reason())
        risk = maxf(heat,noise*.52)
    if kind in ["quiet","live","bear"] and impulse>.31:
        damage((impulse-.31)*.32,"hurt")
    if tip>1.02: damage(dt*(tip-1.02)*.94,"hurt")
    if tip>1.13:
        excess += dt*(1.+(tip-1.13)*2.)
    else:
        excess = maxf(0.,excess-dt*1.9)
    if excess > .39: fail(reason())
    tilt_peak = maxf(tilt_peak,tip)
    last_peak = tip
    risk = clampf(maxf(risk,shock*.85),.0,1.14)
    steady = steady+dt if risk<.59 and speed>4. else 0.
    strain = minf(1.,maxf(risk-.15,0.)*1.27)
    stretch = move_toward(stretch,strain,dt*3.)

## One lean, one rule. The player reads it on the cargo and answers with the wheel.
func _balance(dt: float, lateral: float, forward: float, impact: float, speed: float, bank: float, pitch: float, gust: float) -> void:
    var ease := float([1.3,1.,.88][assist])*float(tune.balance)*float(feel[4])*(1.5 if holding else 1.)
    if reseat>0.:
        reseat=maxf(.0,reseat-dt)
        ease*=1.+.641*smoothstep(.0,1.86,reseat)
    var push := Vector2(lateral*.076+gust*.057+bank*.7,(-forward*.06-pitch*.5)*.8)/ease
    if kind=="gust": push.x += gust*.112/ease
    push.x += polarity*.29/ease
    if kind=="haunt":
        if timer>=next_wobble and hush<=0.:
            shiver = 1.
            next_wobble = timer+7.8
            emit("haunt")
        push.x += shiver*sin(timer*5.)*.5
        shiver = maxf(.0,shiver-.28*dt)
    # Steering under a falling load bites harder the further it has gone, and holds it
    # up while it does. That is the window for a save.
    var brink := smoothstep(TIP*.8,TIP*1.5,sway.length())
    # Turning the wheel the right way counts at once, before the truck has come round.
    var under := push.dot(sway)<0.
    var catching := under or helm*sway.x< -.05
    if under: push *= 1.+2.2*brink
    # A quick steer under a hanging load catches it on the taut side
    # of the sling, even while the front wheels are still coming round.
    if frayed and helm*sway.x<-.05:
        var bite:=smoothstep(.52,.96,absf(sway.x))
        push.x+=helm*.909*bite
        if spin.x*sway.x>0.:spin.x*=exp(-dt*12.71*bite)
    # Inside TIP the load settles by itself. Past it, gravity slowly wins.
    var lean := sway.length()
    var grip_on := 1.-smoothstep(TIP*.7,FALL,lean)*(1.45 if not holding else 1.05)
    var pace := float(feel[0])
    var drag := float(feel[1])*float(tune.damping)*(1.7 if holding else 1.)
    if catching and spin.dot(sway)>0.: drag *= 1.+2.5*brink
    spin += ((push-sway*grip_on)*pace-spin*drag)*dt
    var jolt := impact*float(tune.cushion)*float(feel[2])/ease
    if jolt>.001:
        # A bump makes the present lean worse. It never picks a random side.
        spin.x += (signf(sway.x) if absf(sway.x)>.06 else signf(lateral))*jolt*1.5
        spin.y -= jolt*.5
    spin = spin.limit_length(4.)
    sway += spin*dt
    lean = sway.length()
    var tip := lean/FALL+shock*.2
    if lean>.98: damage(dt*(lean-.98)*.42,"hurt")
    scare = maxf(scare,lean)
    if scare>.8 and lean<.42:
        saves += 1
        emit("saved",scare)
        scare = 0.
    elif lean<.3: scare = 0.
    if lean>TIP and last_peak<=TIP and timer-last_event>.58:
        last_event = timer
        emit("sway",lean)
    last_peak = lean
    tilt_peak = maxf(tilt_peak,lean)
    if load_id in [304,310]: wave = whip*.8
    risk = tip
    if kind=="hot":
        heat = clampf(heat+dt*(maxf(0.,lean-.42)*.55-.105+.042*maxf(speed-13.,0.))+jolt*.143,0.,1.)
        risk = maxf(risk,heat)
    elif kind=="cold":
        heat += dt/deadline*float(tune.cold)*(1. if assist else .65)
        risk = maxf(risk,heat)
    elif kind=="magnet": heat = maxf(0.,heat-.119*dt)
    if kind in ["hot","glass"] and jolt>.31: damage((jolt-.31)*.32,"hurt")
    if kind in ["hot","cold"] and heat>=1.: fail(reason())
    risk = clampf(risk,0.,1.14)
    steady = steady+dt if risk<.5 and speed>4. else 0.
    strain = clampf((risk-.15)*1.27,0.,1.)
    stretch = move_toward(stretch,strain,dt*3.)
    if lean>=FALL: fail(reason())

## One piece has gone. What is left rocks back upright and carries on.
func settle() -> void:
    lost = false
    broken = ""
    excess = 0.
    sway *= -.22
    spin = Vector2.ZERO
    wave *= .3
    flow = Vector2.ZERO
    heat = .3 if kind in ["bear","quiet","live"] else 0.
    scare = 0.
    shock = 0.
    health = 1.

func give() -> float:
    return float(feel[3]) if feel else .25

func secondary(dt: float, impact: float) -> void:
    whip_rate += ((sway-whip)*130.-whip_rate*6.6)*dt
    whip += whip_rate*dt
    if impact>.05:
        # The bed kicks the load up. A second kick in the air does nothing.
        if hop<=0.: hop_rate = maxf(hop_rate,minf(impact*3.4,1.9))
        whip_rate += (sway.normalized() if sway.length()>.05 else Vector2(0.,-1.))*impact*5.
    if hop>0. or hop_rate>0.:
        hop_rate -= 13.*dt
        hop += hop_rate*dt
        if hop<=0.:
            squash_rate -= hop_rate*1.9
            hop_rate = -hop_rate*.28 if hop_rate< -.6 else 0.
            hop = 0.
    squash_rate -= (squash*300.+squash_rate*8.5)*dt
    squash = clampf(squash+squash_rate*dt,-.16,.2)

## Past saving. Gravity speeds the lean up until the load leaves the bed.
func topple(dt: float) -> void:
    timer += dt
    secondary(dt,0.)
    if feel:
        # A load that was knocked off while upright goes the way it was moving.
        if sway.length()<.3: sway += (spin if spin.length()>.1 else Vector2(1.,0.)).normalized()*dt*2.
        spin += sway*11.*dt
        sway = (sway+spin*dt).limit_length(2.1)
