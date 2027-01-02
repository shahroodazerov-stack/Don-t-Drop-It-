## An individual run's sound cues. Camera, UI and players share one mixer.
extends RefCounted
const Foley:=preload("res://play/foley.gd")
const Mixer:=preload("res://audio/mixer.gd")
const Drive:=preload("res://play/drive.gd")
const Dispatch:=preload("res://play/dispatch.gd")
const Course:=preload("res://play/course.gd")
const CHIME := [&"ping1",&"ping2",&"ping3",&"ping4"]
const SLOSH := [&"slosh1",&"slosh2",&"slosh3",&"slosh4"]
## Coins climb a scale, so a whole line plays a little tune.
const SCALE := [0,2,4,7,9,12,14,16,19,21,24]
const HARDWARE := ["glass","quiet","cold","stack","roll"]
const CALLS := {1020:&"sheep",1022:&"cow",1025:&"lamb",1058:&"bark",1061:&"surf_air"}
var d:Drive
var bus:Mixer
var voices:Array=[]
var chime:=0
var slosh:=0
var elapsed:=.0
var next_sound:=.0
var caution:=false
var stop:=false
var beat:=.0
var hold:=false
var splash:=.0
var heavy:=false
var first:=true
var shore:=false
var waterfall:=-9999.
var caption:=""
var ttl:=.0
var severity:=0
var rng := RandomNumberGenerator.new()
var foley:=Foley.new()

func install(mixer:Mixer,drive:Drive) -> void:
    d=drive
    bus=mixer
    heavy=d.setup.truck in Mixer.DIESELS
    if not bus: return
    rng.seed=d.job.seed
    bus.warm(d.setup.truck)
    bus.park()
    bus.music(d.job.song)
    var bed: StringName=Dispatch.BEDS[d.job.zone]
    bus.environment(bed,&"dusk" if d.job.night else &"",.79 if d.job.rain else .0)
    next_sound=rng.randf_range(3.,8.)
    bus.play(&"open",-9.)

func ready() -> void:
    foley.reset()
    hold=false
    stop=false
    caution=false
    if not bus: return
    bus.engine(d.setup.truck)
    bus.play(&"ignition" if bus.motor!=&"electric" else &"start",-7.)
    bus.play(&"go",-9.)
    say("Engine starts",1)

func say(text:String,priority:=1,seconds:=1.52) -> void:
    if ttl>.0 and priority<severity: return
    caption=text
    ttl=seconds
    severity=priority

## The flock changes sides, the animals in the bed stay with the truck.
## If the road really is quiet, let the weather bed carry the sound.
func _nearby(town,eye:Vector3)->void:
    if elapsed<next_sound or foley.quiet_until>town.last_tick or ttl>.0:return
    next_sound=elapsed+rng.randf_range(5.3,10.8)
    var p:=d.frame.origin
    var source:=p
    var pitch:=rng.randf_range(.924,1.095)
    var cue:StringName=&""
    var reach:=32.*32.
    var id:=int(d.job.cargo)
    if town.belfry.distance_squared_to(p)<43.*43. and not foley.heard.has("Chapel"):
        cue=&"chapel"
        source=town.belfry
        foley.heard.Chapel=true
    elif id in CALLS or id==1021 and rng.randf()>.5:
        cue=CALLS.get(id,&"sniff")
        source+=Vector3.UP*1.72
    else:
        for pair in town.sheep:
            if not CALLS.has(pair[3]) or not pair[0].visible:continue
            var dist:=p.distance_squared_to(pair[1])
            if dist>=reach:continue
            reach=dist
            source=pair[1]+Vector3.UP*.82
            cue=CALLS[pair[3]]
        for trail in town.birds:
            if not trail.bird.visible or trail.species==4:continue
            var dist:=p.distance_squared_to(trail.bird.position)
            if dist>=reach:continue
            reach=dist
            source=trail.bird.position
            cue=&"surf_air" if trail.species==1 else &"bird"
            if trail.species==2:pitch*=.627
    if cue:
        bus.spatial(cue,eye+(source-eye).limit_length(16.),-8.6,pitch)
    else:
        next_sound=elapsed+1.47

func road(dt:float) -> void:
    if not bus: return
    elapsed+=dt
    ttl=maxf(0.,ttl-dt)
    if ttl<=0.: caption=""

    var pace:=absf(d.v)
    var l:=d.load_state
    bus.drive(dt,d.v,d.throttle,d.surface,not d.airborne,d.braking)
    if d.braking and not stop and pace>4.:
        bus.varied(&"brake",-11.,.044,1.5)
    stop=d.braking
    if l.holding!=hold:
        bus.varied(&"tighten" if l.holding else &"twang",-12.,.057,.38)
        if l.holding: say("Strap tightens")
    hold=l.holding
    if l.risk>.73 and not caution:
        bus.play(&"warn",-10.,1.,1.5)
        say("Load slipping",3)
        caution=true
    if l.risk<.54: caution=false
    if d.twist:
        # A heartbeat that quickens as the load goes.
        var fear:=d.twist.danger()
        beat-=dt*(1.6+2.2*fear)
        if fear>.25 and beat<=.0:
            beat=1.
            bus.play(&"thump",-15.+11.*fear,.62)
    if l.kind=="bear": bus.sustain(&"snore",.41*(1.-l.heat*.64),.92+l.heat*.32)
    if l.kind=="fish": bus.sustain(&"bubbles",.216+l.risk*.127,1.+l.risk*.22)
    if l.kind=="magnet": bus.sustain(&"magnet",.21+l.heat*.25,.76+l.heat*.64)
    var falls:=1.-smoothstep(5.,48.,absf(d.s-waterfall))
    if d.route.is_bridge(d.s) or falls>.03:
        shore=true
        var foam:=maxf(.39 if d.route.is_bridge(d.s) else .0,falls*.68)
        bus.sustain(&"stream",foam,1.-.12*falls,2.6)
    elif shore:
        shore=false
        bus.release(&"stream",1.2)
    bus.sustain(&"fan",smoothstep(.68,3.,absf(d.wind))*.49,1.,3.)
    var warning:=.0
    var rail:=.0
    var lift:=.0
    for gate in d.world.gates:
        if gate.passed or not gate.running or gate.value>.995: continue
        if int(gate.id)==694:
            warning=.39
            var level:=.24 if gate.get("streetcar",false) else .48
            rail=level*smoothstep(.07,.83,gate.meter)*(1.-smoothstep(3.78,5.21,gate.meter))
        else: lift=.29
    bus.sustain(&"bridge",lift,.84)
    bus.sustain(&"crossing",warning)
    bus.sustain(&"rail",rail,1.+pace*.012)
    if pace>6. and d.impact>.094:
        bus.varied(&"pebbles" if d.surface==&"gravel" else &"rattle",-16.,.084,.78)

const TOY_SOUNDS:=[
    "Teacups clinking", "Cuckoo calling", "Pelican laughing", "Hat pops open",
    "Drum rattling", "Projector clicking", "Rocket hissing"
]

func passing(town,eye:Vector3)->void:
    if not bus:return
    var key:=foley.next(town,d)
    if key==&"":
        _nearby(town,eye)
        return
    if severity>=2 and ttl>.0:return
    var point:=eye+(foley.source-eye).limit_length(15.)
    bus.spatial(key,point,foley.volume,foley.pitch)
    next_sound=maxf(next_sound,elapsed+1.73)
    say(Foley.DESCRIPTIONS[key],0,1.05)

func reply(eye:Vector3,source:Vector3)->void:
    if not bus:return
    # Pan towards the moving stage. Compress distance like the hand-built
    # scenery so even the far end of the pier is audible over the motor.
    var zone:int=d.job.zone
    foley.quiet_until=foley.last+1.96
    foley.returned=true
    bus.windup(zone,eye+(source-eye).limit_length(21.))
    say(TOY_SOUNDS[zone],1,1.24)

func event(key:String,data) -> void:
    if not bus: return
    var kind:String=d.job.kind
    match key:
        "saucer":
            bus.play(&"slosh3",-4.17,1.38)
            bus.play(preload("res://play/milk.gd").VOICES[data.kitten],-5.)
            say("Splash and mew",1,.87)
        "greeting":
            bus.spatial(&"cheer",data,-6.)
            say("Crew cheering",2,1.5)
        "knock":
            # Only two actual drum strokes. A third click would play
            # the player's part for them.
            if data<2:
                bus.play(&"knock",-2.,.83 if data==0 else 1.32,.0)
                bus.play(&"clack",-9.,1.36 if data==0 else .93,.0)
                say("One knock" if data==0 else "Two knocks",3,.48)
        "wake":
            bus.play(&"creak",-5.,1.48)
            bus.play(&"warn",-9.,.81)
            say("Wings rustling",3,.94)
        "watch":
            bus.play(&"snap",-5.,.81)
            say("Eyes open",3,.88)
        "spring":
            bus.play(&"twang",-6.,1.22)
            bus.play(&"flop",-9.,1.13)
            say("Spring releases",2,.69)
        "slop":
            bus.play(SLOSH[slosh%4],-5.,1.08,.22)
            slosh+=1
            say("Liquid spilling",2,.66)
        "lamp":
            bus.play(&"socket",-10.,1.+.07*data,.052)
            if data==5:
                bus.play(&"ding",-6.,1.4)
                say("Lights on",2,.82)
        "perched":
            bus.play(&"bird",-11.,.913+data*.082,.478)
            say("Pigeon lands",1,.457)
        "chatter":
            bus.play(&"rattle",-7.,1.073,.117)
            bus.play(&"close",-9.,1.235+data*.071)
            say("Jaws snap",2,.61)
        "tooth":
            bus.varied(&"twang",-8.,.109,.159)
            say("Tooth stolen",2,.96)
        "fender":
            bus.varied(&"thump",-6.,.157)
            say("Bumpers touch",2)
        "passed_car":
            bus.play(&"beep" if data==1154 else &"horn",-9.,1.251)
            say("Overtake",2)
        "rattle_pan":
            bus.play(&"rattle",-10.,1.55)
        "butter":
            bus.play(&"ding",-8.,1.823)
        "popcorn":
            if data:
                bus.play(&"confetti",-8.,1.25)
                say("Double pop!" if data==2 else "Popcorn",2,.78)
            else:
                bus.play(&"gust",-6.,1.83)
                bus.play(&"denied",-8.,.77)
                say("Kettle hissing",2,.78)
        "reverse_poles":
            bus.play(&"lift",-8.,1.68)
            say("Magnet reversed",2,.93)
        "repelled":
            bus.play(&"scrap",-7.,1.61)
            bus.play(&"swipe",-6.,1.23)
            say("Metal rattles away",2,1.1)
        "passed":
            match d.twist.kind:
                "span","hop":
                    bus.varied(&"clack",-5.,.15)
                    bus.varied(&"splinter",-8.,.12)
                    say("Barrier rattles",3)
                "band":
                    bus.play(&"twang",-5.,.56)
                    say("Out of time",2)
                "lookout":
                    bus.play(&"rattle",-4.,.72)
                    say("Spotted",2)
                "sail":
                    bus.play(&"snap",-5.,.87)
                    say("Rope snaps",2)
                _:
                    bus.play(&"denied",-8.,.93)
                    say("Missed stop",2)
        "served":
            match d.twist.kind:
                "span":bus.varied(&"latch",-7.,.13)
                "lookout":
                    bus.varied(&"snore",-6.,.11)
                    say("Snoring",2,.94)
                "band":bus.play(&"rattle",-11.,1.6)
                "sail":bus.play(&"tighten",-10.,1.08)
        "almost":bus.play(&"tick",-6.,.7)
        "horn":
            if d.twist and d.twist.errand and d.twist.errand.in_use() and d.twist.kind!="band":
                return
            var cue:=&"airhorn" if heavy else (&"beep" if d.setup.truck in [2,20,21] else &"horn")
            if not d.twist or d.twist.kind!="band":foley.horn()
            bus.varied(cue,-6.)
            say("Horn",2 if d.twist and d.twist.kind=="band" else 1,.77)
        "bump","land":
            var level:=clampf(data,.0,1.)
            bus.varied(&"knock" if key=="bump" else &"thump",-14.+level*7.,.095,.25)
            if level>.34: bus.varied(&"rattle",-13.,.12,.52)
        "rut":bus.varied(&"knock",-25.+data*28.,.14,.18)
        "coin":bus.play(&"ping1",-13.,.62*pow(2.,SCALE[mini(data[1]-1,SCALE.size()-1)]/12.),0.)
        "boost":say("Focus" if d.twist.kind=="stars" else ("Carrot" if d.twist.kind=="colt" else "Boost"),2)
        "catapult":say("Twang",1,.486)
        "hoof":say("Lucky shoe",1,.626)
        "exposure":
            bus.play(&"snap",-9.,.846)
            bus.play(&"ding",-6.,1.+.087*data)
            say("Shutter",1,.843)
        "charged":say("Carrot ready" if d.twist.kind=="colt" else ("Focus ready" if d.twist.kind=="stars" else "Boost ready"),2)
        "slide_ready":
            # A wooden click at the first notch, a firmer one at full charge.
            # Reserve the whoosh for actually releasing the steering.
            bus.play(&"tick" if data==1 else &"confirm",-8. if data==1 else -6.,1.18 if data==1 else 1.46)
            say("Kick ready" if data==1 else "Big kick ready",2,.62)
        "bust":say("Coins spilling",3)
        "whoosh":say("Near miss",1)
        "ramp":say("Trampoline",1)
        "tip":
            if data[1]!="Stamp":bus.play(CHIME[mini(3,data[2]-1)],-8.,.94+.07*data[2])
        "sway":
            bus.varied(&"wobble" if kind=="cake" else &"creak",-10.,.091,1.14)
        "saved":
            bus.play(&"cheer",-9.,1.12)
            say("Phew",1)
        "wave":
            bus.varied(SLOSH[slosh%4],-11.,.038,.39)
            slosh+=1
        "hurt":
            if data>.036:
                bus.varied(&"clack" if kind in HARDWARE else &"buckle",-11.,.083,.7)
        "spill":
            bus.varied(&"spill",-8.,.051,.67)
            say("Water spilling",2)
        "noise":
            bus.varied(&"growl" if kind=="bear" else CALLS.get(d.job.cargo,&"creak"),-8.,.02,1.52)
            say("Maple stirs" if kind=="bear" else "Restless cargo",2)
        "haunt","calm":
            bus.varied(&"creak" if key=="haunt" else &"ding",-6.,.13)
            say("Load rattling" if key=="haunt" else "All quiet")
        "checkpoint": bus.play(&"stamp",-5.)
        "edge": bus.varied(&"scrape",-10.,.073,.51)
        "gate","collision":
            var impact:=&"smash" if key=="gate" else (&"splinter" if data.type=="break" else &"crumple")
            bus.varied(impact,-5.,.068,.24)
            say("Barrier rattles" if key=="gate" else "Impact",3)
        "magnet":
            bus.varied(&"scrap" if data.type=="iron" else &"pull",-6.)
            say("Heavy metal" if data.type=="iron" else "Tool caught",1)
        "approach":
            var where:=d.route.at(data.s,data.x)
            match data.type:
                "rolling":
                    bus.spatial(&"tumble",where,-4.)
                    say("Rumbling",2)
                "animal":
                    bus.spatial(CALLS.get(data.id,&"lamb"),where,-1.,1.,.9)
                    say("Animal crossing",2)
                "wind":
                    bus.spatial(&"gust",where,-3.)
                    say("Crosswind",2)
                "traffic":
                    bus.spatial(&"beep",where,-6.)
                    say("Approaching traffic",2)
        "near":
            bus.varied(&"brake",-4.)
            bus.varied(&"sheep" if data.id==1020 else &"lamb",-7.)
        "splash": bus.varied(&"splash",-6.)
        "stamp":
            bus.play(CHIME[mini(3,maxi(0,d.chain-1))],-7.,1.+clampf((d.chain-4)*.037,0.,.36))
            if d.route.stamps[data].gold: bus.play(&"coin",-11.)
        "signal":
            var track:bool=data.id==694
            if data.id in [1216,1217,1219]:
                bus.spatial(&"ferry",d.route.at(data.s),-.5,1.17 if data.id==1217 else .91)
                say("Boat horn • bridge open",3)
            elif bool(data.get("streetcar",false)):
                bus.spatial(&"trolley",d.route.at(data.s),-.8)
                say("Streetcar bell",3)
            else:
                bus.spatial(&"whistle" if track else &"gate",d.route.at(data.s),-2.)
                say("Train whistle" if track else "Gate ahead",3)
        "rotor","biplane":
            bus.play(key,-7.8 if key=="rotor" else -8.6)
            say("Helicopter overhead" if key=="rotor" else "Mail plane overhead",1,2.)
        "liftcable":
            bus.spatial(&"liftcable",data,-2.5)
            say("Lift cable",1)
        "wheels":
            bus.spatial(&"tramcar",d.route.at(data.s),-1.,1.)
        "clear":
            bus.play(&"ding",-7.)
            say("All clear",2)
        "rescue":
            bus.play(&"lift",-7.)
            say("Back on the road")
        "failure":
            bus.park()
            bus.varied(&"twang",-6.)
        "arrived":
            bus.park()
            bus.play(&"cheer",-5.)
            bus.play(&"confetti",-6.)
            if d.job.cargo==210: bus.play(&"chapel",-8.)

func impact() -> void:
    if not bus: return
    var key:=&"thump"
    match d.job.kind:
        "fish","liquid": key=&"splash"
        "glass": key=&"shards"
        "cake": key=&"cake"
        "stack","roll","quiet": key=&"crumple"
        "live","bear": key=&"growl" if d.job.cargo==1021 else &"sniff"
        "magnet": key=&"scrap"
        "hot","cold": key=&"splat"
        "tow","heavy": key=&"bust"
        _: key=&"smash"
    bus.varied(key,-4.,.05)
    if d.job.kind=="fish": bus.varied(&"spill",-5.)
    bus.release(&"stream")

func transfer(progress:float,arriving:bool) -> void:
    if not bus: return
    if progress<.07:
        bus.play(&"strap" if arriving else &"latch",-6.)
    elif progress<.7:
        bus.play(&"lift",-9.)
    else:
        bus.play(&"latch" if arriving else &"buckle",-4.)
