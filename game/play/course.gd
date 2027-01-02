## A continuous road from Blender survey points, including grade and camber.
## Controls and lane coordinates use the driver's view. Positive is screen right.
extends RefCounted
const Library := preload("res://inspection/library.gd")
const Roadbook := preload("res://play/roadbook.gd")
const Machinery := preload("res://inspection/hazards.gd")
const BRIDGES := [650,651,652,653,654,655,656,657,658,659,660,661,1216,1217,1218,1219,1254]
const TUNNELS := [654,672,673,674,675,676,677,678,679]
## Which way through a junction.
const THROUGH := {694:"Road",646:"Right",662:"Out_In",663:"Out_In",664:"Arm_0_Arm_2",665:"Arm_0_Arm_1",666:"Arm_0_Arm_2",669:"Out_In"}
const JUNCTIONS := [662,663,664,665,666,667,668,669,670,671]
const NARROW := [631,664,724]
const WAIT := [694,1216,1217,1219]
const ZONE_MUSIC := ["meadow","forest","sea","snow","canyon","city","lab"]
const RUBBER := {"dirt":&"gravel","gravel":&"gravel","asphalt":&"blacktop","cobbles":&"cobbles","timber":&"planks","wood":&"planks","packed_snow":&"ice","ice":&"ice","sand":&"gravel","mud":&"gravel","steel":&"planks","rubber":&"planks"}
const LANES := {"den":1282,"tree":1281,"maze":1275,"yeti":1298,"bones":1307,"glasshouse":1315}
const GATES := {"chain":1224,"posts":1222,"gate":1250}
var db: Library
var job: Dictionary
var config: Dictionary
var total := 0.
var start := 21.
var finish := 0.
var distance := 0.
var par := 0.
var points := PackedVector3Array()
var across := PackedVector3Array()
var chainage := PackedFloat32Array()
var layer := PackedInt32Array()
var stretches: Array[Dictionary] = []
var events: Array[Dictionary] = []
var stamps: Array[Dictionary] = []
## (distance, side) of a stop on the shoulder. Reserve its footprint before
## placing stalls, fences, trees and the parked service vehicle.
var bays:Array[Vector2]=[]
var stops: Array[Dictionary] = []
var scenery: Array[Dictionary] = []
var bridge_sites: Array[Dictionary] = []
var radar := PackedVector2Array()
var wide := false
var span := 1.
var factor := 1.
var joins := 0.
var step_max := 0.
var base := 626
var rng := RandomNumberGenerator.new()
var ids: Array[int] = []
var turned := false
var start_pose := Transform3D()
var goal_pose := Transform3D()
var checkpoint := 0.
var last_point := Vector3.ZERO
var heading := Vector3.FORWARD

func _init(library: Library, route: Dictionary, settings: Dictionary) -> void:
    db = library
    job = route
    config = settings
    rng.seed = int(job.seed)
    var truck := int(config.truck)
    var trailer := int(config.get("trailer",0))
    wide = truck == 13 or trailer == 90
    span = 2.17 if wide else (1.43 if truck == 23 else 1.)
    factor = span
    base = Roadbook.BASE[int(job.zone)]
    var parts: Array = Roadbook.route(job,config)
    for part in parts:
        if part is String:
            _marker(part)
        else:
            append(int(part))
    start = 21. * factor
    finish = total - 42.*factor
    if wide:
        start = 28.
        finish = total - 62.
    checkpoint = start
    distance = finish-start
    start_pose = frame(start,0)
    goal_pose = frame(finish,0)
    _journey()
    var target_speed := 7.8+float(job.rank)*.83
    if truck == 20: target_speed = 6.4
    if truck in [8,10,11,19] or wide: target_speed -= 1.25
    if job.kind in ["quiet","bear","fish","glass","live"]: target_speed *= .9
    par = ceilf(distance/target_speed + 5. + stops.size()*3.25)
    for n in ceili(total/2.):
        var pt := at(n*2.)
        radar.append(Vector2(pt.x, pt.z))

func _marker(token: String) -> void:
    var before := total
    var length := (2 if token in ["metal","pasture","flock","comms","fan","gulls","log","fair","market","snow","apple","tram","goat","stag","rock"] or token in LANES else 1)
    for n in length: append(base)
    var mid := .5*(before+total)
    var gate := int(GATES.get(token,0))
    var arch := int(LANES.get(token,0))
    var special := {"tag":token,"s":mid,"a":before,"b":total,"id":gate if gate else arch}
    events.append(special)
    if gate: stops.append({"s":mid-1.25,"clear":mid+2.7,"id":gate,"tag":token})
    if arch:
        if config.truck in [23,22,12] or config.trailer==90 or float(db.assets.get(job.cargo,{}).get("size",[0,0,0])[1])>2.6:
            special.id = 0
            special.tag = "landmark"
            special.side = arch
    if token == "metal" and job.cargo != 314: special.tag = "market"

func append(command: int) -> void:
    var id := absi(command)
    var backwards := command<0
    var truck := int(config.truck)
    var big := truck in [9,10,11,12,13,14,16,22,23,24] or int(config.trailer)!=0 or float(db.assets.get(job.cargo,{}).get("size",[0.,0.,0.])[1])>2.29
    if big and id in TUNNELS:
        id = 650 if id==654 else base
    if (big or truck == 20) and id in [653,655,657,1218]:
        id = 651
    if big and id==633: id = 632
    if big and id in NARROW: id = base
    if span>1.01 and id in JUNCTIONS+[646,725,728]: id = base
    if id==694 and span>1.01: id = 625
    var row: Dictionary = db.assets[id]
    var path: Dictionary = row.courses[THROUGH.get(id,"Main")]
    var entry: String = path.end if backwards else path.start
    var exit_port: String = path.start if backwards else path.end
    var link := Library.vector(row.links[entry].normal)
    var port := Library.vector(row.anchors[entry])
    var next := Library.vector(row.anchors[exit_port])
    var section := Basis(Vector3.UP,link.signed_angle_to(heading,Vector3.UP)).scaled(Vector3(span,1.,factor))
    var transform := Transform3D(section,last_point-section*port)
    var index := stretches.size()
    var desc := {"id":id, "pose":transform, "a":total, "b":total, "surface":path.surface,
        "voice":RUBBER[path.surface], "kind":"bridge" if id in BRIDGES else ("tunnel" if id in TUNNELS else "lane"),
        "reverse":backwards, "x":0., "model":null, "index":index}
    var from := total
    ids.append(id)
    var strip: Array = path.strip
    for i in strip.size():
        var pair: Array = strip[strip.size()-1-i] if backwards else strip[i]
        var left := transform * Library.vector(pair[1 if backwards else 0])
        var right := transform * Library.vector(pair[0 if backwards else 1])
        var p := (left+right)*.5
        var normal := (right-left)*.5
        if points.size()>0:
            var gap := p.distance_to(points[-1])
            if i==0:
                joins = maxf(joins,gap)
                if normal.length()<across[-1].length(): across[-1] = normal
                layer[-1] = index
                continue
            if gap < .0001: continue
            step_max = maxf(step_max,gap)
            total += gap
        points.append(p)
        chainage.append(total)
        across.append(normal)
        layer.append(index)
    last_point = transform*next
    heading = -(section*Library.vector(row.links[exit_port].normal)).normalized()
    desc.b = total
    desc.x = (from+total)*.5
    desc.half = float(row.links[entry].width)*.5*span
    stretches.append(desc)
    if id in BRIDGES: bridge_sites.append(desc)
    if id in WAIT:
        stops.append({"id":id,"tag":"train" if id==694 else "span",
            "s":from+(2.4 if id==694 else -.9),"clear":total+1.,"index":index})

func _journey() -> void:
    var count := clampi(floori(distance/28),6,19)
    var avoid := .0
    for i in count:
        var s := lerpf(start+19.,finish-24.,float(i)/maxi(1,count-1))
        var roadside := (1. if (i+int(job.key))%4<2 else -1.)
        var x := 0. if i==0 or i==count-1 else roadside * minf(1.47*span,.55*width(s))
        var near_stop := false
        for stop in stops:
            if s>stop.s-7. and s<stop.clear+2.:
                near_stop = true
        if near_stop or s<avoid: continue
        if is_bridge(s) or road(s).id in TUNNELS: x *= .36
        if not wide and road(s).id in [625,626,627,629,630] and i%4 == 2:
            x = -.86
        stamps.append({"s":s, "x":x, "picked":false,"gold":i%5==4})
        avoid = s+8.

func beside_bay(s:float,side:float,extra:float)->bool:
    for p in bays:
        if signf(side)==p.y and absf(s-p.x)<3.1+extra:return true
    return false

func locate(s: float) -> int:
    return clampi(chainage.bsearch(s,false)-1,0,points.size()-2)

func at(s: float,x := 0.0) -> Vector3:
    var i := locate(s)
    var f := (s-chainage[i])/(chainage[i+1]-chainage[i])
    var center := points[i].lerp(points[i+1],f)
    if x == 0.: return center
    return center+across[i].lerp(across[i+1],clampf(f,0.,1.)).normalized()*x

func width(s: float) -> float:
    var i := locate(s)
    var f := (s-chainage[i])/(chainage[i+1]-chainage[i])
    return lerpf(across[i].length(),across[i+1].length(),clampf(f,0.,1.))

func road(s: float) -> Dictionary:
    return stretches[layer[locate(s)]]

## The doors of Cape Swallow face inland. The keeper must stand on
## the same shoulder as the tower, clear of the harbour cut.
func waterfront()->bool:
    return job.zone==2 and job.get("end",0)==1286

func apron(arrival:bool)->float:
    return 1. if int(job.key)%2 or (arrival and waterfront()) else -1.

func is_bridge(s: float) -> bool:
    return road(s).id in BRIDGES

func tangent(s: float, sample := .92) -> Vector3:
    return (at(s+sample)-at(s-sample)).normalized()

func frame(s: float,x: float, smooth := 1.0) -> Transform3D:
    var forward := tangent(s,smooth)
    var left := (at(s,0.)-at(s,1.)).normalized()
    var up := forward.cross(left).normalized()
    return Transform3D(Basis(up.cross(forward),up,forward),at(s,x))

func height(s: float,x: float) -> float:
    var part := road(s)
    if part.id == 1238 or part.id == 1242:
        var grid: Dictionary = db.assets[part.id].hazard.road
        return at(s,x).y + Machinery._surface(grid,(s-float(part.a))/factor,x/span).origin.y
    if part.id == 1254:
        return at(s,x).y + .036*sin((s-part.a)*6.)
    return at(s,x).y

func bend(s: float, spread := 1.8) -> float:
    var a := at(s)
    var v := a - at(s-spread)
    var u := at(s+spread)-a
    return Vector2(v.x,v.z).angle_to(Vector2(u.x,u.z))/spread

func grade(s: float) -> float:
    return (at(s+1.7).y - at(s-1.7).y)/3.4

func next_stop(s: float) -> Dictionary:
    for stop in stops:
        if float(stop.clear) > s: return stop
    return {}

func brake_hint(s: float) -> float:
    var top := 30.
    for n in [3.,9.,17.,25.]:
        var side := absf(bend(s+n,4.4))
        top = minf(top,sqrt(6.35/maxf(side,.004))+.116*n)
    return top
