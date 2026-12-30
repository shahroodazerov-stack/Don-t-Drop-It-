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
## Handmade jobs balance the load like a broom on a palm: it leans slowly, tips
## by itself past TIP, and comes back when the truck is steered under it.
const TIP := .62
const FALL := 1.2
var handmade := false
var scare := 0.
var saves := 0

func _init(order: Dictionary, stats: Dictionary, par: float, ease: int) -> void:
    kind = order.kind
    load_id = order.cargo
    tune = stats
    rank = order.rank
    handmade = order.get("handmade",false)
    assist = ease
    deadline = par*1.66 + 9.
    next_wobble = 7.4

func restart() -> void:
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
    last_event = timer
    steady = .0
    excess = .0
    shiver = 0.
    last_peak = 0.
    holding = false
    strain = 0.
    scare = 0.
    stretch = 0.
    next_wobble = timer+7.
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
        hush = 3.1
        shiver = 0.
        next_wobble = timer+8.
        emit("calm")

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
    spin += Vector2(side,-.52)*amount*5.3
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
    if handmade:
        _balance(dt,lateral,forward,impact,speed,bank,pitch,gust)
        return
    var protection := (1.65 if holding else 1.)*float(tune.balance)*float([1.42,1.09,.96][assist])
    var impulse := impact*float(tune.cushion)/(1.59 if holding else 1.)
    var is_tall := kind in ["cake","stack","roll","gust","heavy"]
    var softness := 1.18 if is_tall else .95
    if kind in ["fish","liquid"]: softness = .65
    var omega := 5.3 if is_tall else 6.23
    if kind=="tow": omega = 4.
    var effective := Vector2(lateral*.076+gust*.057+bank*.81+polarity*.29, -forward*.078-pitch*.61)
    if kind=="gust": effective.x += gust*.112
    if kind=="roll": effective.y *= 1.5
    if kind=="haunt":
        if timer>=next_wobble and hush<=0.:
            shiver = 1.
            next_wobble = timer+7.8
            emit("haunt")
        effective.x += shiver*(sin(timer*5.)*.66)
        shiver = maxf(.0,shiver-.28*dt)
    var target := effective * softness/protection
    var damping := float(tune.damping)*(.48 if is_tall else .56)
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
    elif kind=="hot":
        heat = clampf(heat+dt*(maxf(.0,tip-.38)*.62-.105+.042*maxf(speed-13.,0.))+impulse*.143,0.,1.)
        if heat>=1.: fail(reason())
        risk = maxf(heat,tip*.75)
    elif kind=="cold":
        heat += dt/deadline*float(tune.cold)*(1. if assist else .65)
        if heat>=1.: fail(reason())
        risk = maxf(tip*.84,heat)
    else:
        risk = tip
        if kind=="magnet": heat = maxf(0.,heat-.119*dt)
    if kind in ["hot","glass","quiet","live","bear"] and impulse>.31:
        damage((impulse-.31)*.32,"hurt")
    var cutoff := .92 if kind in ["cake","stack","glass"] else 1.02
    if tip>cutoff: damage(dt*(tip-cutoff)*.94,"hurt")
    if tip>1.13:
        excess += dt*(1.+(tip-1.13)*2.)
    else:
        excess = maxf(0.,excess-dt*1.9)
    if excess > .39: fail(reason())
    tilt_peak = maxf(tilt_peak,tip)
    if tip > .66 and last_peak<.66 and timer-last_event>.58 and kind not in ["fish","liquid","bear","quiet","live"]:
        last_event = timer
        emit("sway",tip)
    last_peak = tip
    risk = clampf(maxf(risk,shock*.85),.0,1.14)
    steady = steady+dt if risk<.59 and speed>4. else 0.
    strain = minf(1.,maxf(risk-.15,0.)*1.27)
    stretch = move_toward(stretch,strain,dt*3.)

## One lean, one rule. The player reads it on the cargo and answers with the wheel.
func _balance(dt: float, lateral: float, forward: float, impact: float, speed: float, bank: float, pitch: float, gust: float) -> void:
    var ease := float([1.3,1.,.88][assist])*float(tune.balance)*(1.5 if holding else 1.)
    var push := Vector2(lateral*.076+gust*.057+bank*.7,(-forward*.06-pitch*.5)*.8)/ease
    # Inside TIP the load settles by itself. Past it, gravity slowly wins.
    var lean := sway.length()
    var grip_on := 1.-smoothstep(TIP*.7,FALL,lean)*(1.45 if not holding else 1.05)
    var pace := 7.4
    var drag := 2.7*float(tune.damping)*(1.7 if holding else 1.)
    spin += ((push-sway*grip_on)*pace-spin*drag)*dt
    var jolt := impact*float(tune.cushion)/ease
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
    risk = clampf(tip,0.,1.14)
    steady = steady+dt if risk<.5 and speed>4. else 0.
    strain = clampf((risk-.15)*1.27,0.,1.)
    stretch = move_toward(stretch,strain,dt*3.)
    if lean>=FALL: fail(reason())
