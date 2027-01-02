## Placement and motion in the driver's coordinate system. The simulation
## advances these same records that the road crew and the AI can see.
extends RefCounted
const Course := preload("res://play/course.gd")
const ANIMALS := {"flock":[1020,1020,1020],"goat":[1025,1025],"stag":[1031]}
const ROLLING := {"rock":1235,"dust":1244,"snow":1252,"donut":1259,"bale":1241}
const TRAFFIC := [
    [1150,1151,1156,1157,1161,1162,1180],
    [1158,1151,1150,1163,1180],
    [1152,1156,1157,1154,1162,1165,1161],
    [1158,1154,1150,1160,1163],
    [1150,1158,1153,1163,1160],
    [1154,1157,1155,1150,1161,1162,1160,1165],
    [1150,1153,1157,1160,1165,1155]
]
const METAL := [417,418,422,423,425,432,465,471,470,930,1192,1193]
const JUNK := [860,880,890,894,900,902,912,916,932,946,974,1008]
var run: Course
var obstacles: Array[Dictionary] = []
var moving: Array[Dictionary] = []
var gates: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var held := 0.
var heading := 0.
var tools := 0
var traffic_speed := 0.
var metal := 0
var fresh := 0

func _init(course: Course) -> void:
    run = course
    rng.seed = int(run.job.seed)+83
    for gate in run.stops:
        var g := gate.duplicate()
        g["meter"] = -1.
        g["value"] = 0.
        g["duration"] = 5.8 if int(g.id)==694 else (4.6 if g.id in [1216,1217,1219] else 3.65)
        # A steady driver meets these just as they open. Only a hasty one has to stop.
        if run.job.twist: g["duration"] *= .75
        g["running"] = false
        g["passed"] = false
        g["touched"] = false
        gates.append(g)
    for event in run.events:
        var tag: String = event.tag
        var s := float(event.s)
        if tag in ANIMALS:
            for i in ANIMALS[tag].size():
                add(ANIMALS[tag][i],"animal",s+(i-1)*2.8,-6.-i*1.74,.73,.58,1.69+i*.06)
        if tag in ROLLING:
            var direction := (1 if rng.randf()>.5 else -1)
            var obj := add(ROLLING[tag],"rolling",s,5.7*direction,1.1,1.3,2.87*direction)
            if tag == "bale": obj.w = 1.7
        match tag:
            "fan","field":
                var side := 1. if rng.randf() > .5 else -1.
                add(1262 if tag=="fan" else 1263,"wind",s,side*(4.9*run.span if tag=="fan" else .0),0,0,side*3.2)
            "tug":
                # A service truck beside the launch road on each side.
                var side:=-1. if s<run.total*.64 else 1.
                add(1187,"park",s,side*3.71,1.07,1.93)
            "crew":
                add(1265,"park",s,-2.9*run.span,1.39,2.25)
            "log":
                add(835,"park",s,2.05*run.span,1.14,1.26)
            "cutter":
                add(1251,"park",s,-2.83,1.67,2.1)
            "apple":
                add(1239,"park",s,2.91,1.4,1.94)
            "jet":
                add(1246,"puddle",s,-1.73,2.4,1.36)
            "fountain":
                add(920,"park",s,-5.35,1.49,1.45)
            "market":
                add(934,"park",s,-3.65*run.span,1.36,1.45)
            "net":
                add(1247,"park",s,4.16,1.21,1.11)
            "tram":
                # The service lane widens with the road for oversized freight.
                _oncoming(1154,s+10.,-4.48)
    if run.job.cargo==314:_scrap()
    _roadside()

## A tool train on one side of the road, a bike to send away, then a
## clean crossing to the other side. Signed metres from the post office.
## The first round practises pairs. The second cuts back on the driver.
const CANYON:=[42,56,72,-93,-106,-124,156,170,186,-205,-219,-234,252,265,-308,-321,-337]
const SCRUB:=[-39,-52,-68,88,102,117,-141,158,173,-204,-221,-236,253,-276,-293,331,346,364]
func _scrap() -> void:
    var story:bool=run.job.key==32
    var plan:=CANYON if story else SCRUB
    var scale0:=run.distance/(356. if story else 380.)
    var bikes:=0
    for spot in plan.size():
        var meter:float=plan[spot]
        var large:=spot%3==2 if not story else spot in [2,5,8,11,16]
        var kind:=int(METAL[9+bikes%3] if large else METAL[tools%9])
        var along:=run.start+absf(meter)*scale0
        var across:=signf(meter)*(3.2 if large else 3.02)*minf(run.span,1.39)
        var m:=add(kind,"iron" if large else "tool",along,across,.2,.4)
        m.seed=rng.randf()*TAU
        if large:bikes+=1
        else:tools+=1

func _roadside() -> void:
    var count := 0
    for data in run.stretches:
        var d := float(data.x)
        if data.id not in [625,626,627,628,629,630] or d<run.start+30. or d>run.finish-21.: continue
        var occupied := false
        for e in run.events:
            if d >= e.a-3. and d<=e.b+3.: occupied = true
        if run.job.cargo==314:
            for object in obstacles:
                if absf(d-object.s)<4.:occupied=true
        if occupied or rng.randf()>.44: continue
        var id := 0
        var choices: Array = [[912,946,916],[912,860,946],[894,880,900],[974,860],[890,916],[894,880,916],[860,894,890]][run.job.zone]
        id = choices[rng.randi_range(0,choices.size()-1)]
        # No stop signs among the spectators on the final approach.
        if id==860 and d>run.finish-58.:id=912 if run.job.zone==1 else 894
        var side := (1. if count%2==0 else -1.)
        var w := float(run.db.assets[id].size[0])*.41
        add(id,"break",d,side*(3.58*run.span+w*.48),w, .42)
        count += 1
    # Somebody coming the other way is the thing to miss by a hair. Jobs where the player
    # has to look elsewhere have less of it, or none.
    # The two small service cars pass the research rover on the
    # straight approaches to the jumps, never on the diagonal strips.
    if run.job.key==1351 and run.job.twist=="dynamo":
        _oncoming(1157,run.start+99.,-6.25)
        _oncoming(1150,run.start+206.,-6.25)
        return
    if run.job.twist not in ["strap","cake","eggs","fuse","bear"] or run.job.key==0 or run.wide or run.job.cargo==314 or run.config.truck in [23,24,16,11]: return
    var gap := 0.
    var frequency := 1 if run.job.twist!="strap" else (4 if int(run.job.rank)==3 else 3)
    for k in frequency:
        var sample := lerpf(run.start,run.finish,(k+1.)/(frequency+1.))
        for entry in run.stretches:
            if entry.a < sample or entry.a<gap or entry.b>run.finish-23.: continue
            if entry.id not in [625,626,627,629,630,634]: continue
            var clear := true
            for o in obstacles:
                if absf(float(o.s)-float(entry.x))<24. and o.type!="break":
                    clear = false
            for gate in gates:
                if absf(float(gate.s)-float(entry.x))<36.: clear = false
            if not clear: continue
            var values: Array = TRAFFIC[run.job.zone]
            var ident := int(values[rng.randi_range(0,values.size()-1)])
            # Leave room for mirrors on narrower routes, and avoid sending
            # a high shuttle round a tight bend beside a loading platform.
            var approach:=float(entry.x)+10.
            if ident>=1160:
                var body:Dictionary=run.db.assets[ident]
                for m in range(-49,5,2):
                    var curve:=approach+float(m)
                    if run.width(curve)<float(body.size[0])+.18 or absf(run.bend(curve))>.082:
                        ident=1150
                        break
            _oncoming(ident,approach,-5.48 if ident>=1160 else -6.25)
            gap = float(entry.x)+86.
            break

func _oncoming(id:int,s:float,v:float) -> Dictionary:
    var row:Dictionary=run.db.assets[id]
    # The V4 widths include the wing mirrors. Keep them forgiving while
    # matching the body and bumper lengths of the individual vehicles.
    var body:=float(row.size[0])*.441
    var end:=maxf(-float(row.minimum[2]),float(row.maximum[2]))-.083
    return add(id,"traffic",s,-1.66*run.span,body,end,v)

func add(id: int, type: String, s: float,x: float,w: float,l: float, v:=.0) -> Dictionary:
    var e := {"id":id, "type":type, "s":s, "x":x, "s0":s, "x0":x, "w":w, "l":l, "speed":v, "hit":false,
        "vanish":false,"time":.0,"started":false,"warned":false,"done":false,"hit_time":-1.}
    obstacles.append(e)
    if v or type=="puddle": moving.append(e)
    return e

func reset(s: float) -> void:
    for gate in gates:
        if gate.clear > s:
            gate.value = 0.
            gate.touched = false
            gate.running = false
            gate.meter = -1.
            gate.passed = false
    for item in obstacles:
        if item.s0 < s: continue
        if item.type in ["iron","tool","break"] and item.hit: continue
        item.hit = false
        item.hit_time = -1.
        item.done = false
        item.started = false
        item.vanish = false
        item.warned = false
        item.time = .0
        item.s = item.s0
        item.x = item.x0

## During approach, start a deterministic crossing. Once a lane becomes
## clear it stays clear, including when a long trailer backs up on the deck.
func advance(dt: float, s: float, v: float) -> void:
    for g in gates:
        if g.passed: continue
        if not g.running:
            var lead := clampf(8.+maxf(v,0.)*3.1,24.,46.)
            if s<g.s-lead: continue
            g.running = true
            g.meter = .0
        g.meter += dt
        g.value = smoothstep(float(g.duration)-1.34,float(g.duration),g.meter)
        if s>g.clear+3.: g.passed = true
    for e in moving:
        if e.done: continue
        if not e.started and float(e.s0)-s<clampf(absf(v)*3.15+7.,22.,48.): e.started = true
        if not e.started: continue
        e.time += dt
        match e.type:
            "animal":
                e.x = float(e.x0)+float(e.time)*float(e.speed)
                if e.x > 7.: e.done=true
            "rolling":
                e.x = float(e.x0)-float(e.time)*float(e.speed)
                if absf(e.x)>8.: e.done=true
            "traffic":
                e.s = float(e.s0)+float(e.time)*float(e.speed)
                if s-e.s > 25. or e.s<11.: e.done=true
            "wind","puddle":
                if s-e.s > 20.: e.done=true
        if e.done: e.vanish = true

func approaching(s: float, ahead: float) -> Dictionary:
    for g in gates:
        if not g.passed and g.s < s+ahead and g.s>s and g.value<.999: return g
    return {}

func crosswind(s: float, time: float) -> float:
    var force := .0
    if run.job.kind == "gust":
        force = sin(time*1.5)*1.25
    if run.job.rain: force += sin(time*.84)*.62
    for wind in moving:
        if wind.type=="wind":
            force += float(wind.speed)*(1.-smoothstep(2.,11.,absf(s-wind.s)))
    return force
