## Listen for a crossing of the workshop clock. Keep the noise with the
## object, including in a mirror view. Never replay an old strike on seek.
extends RefCounted
const Drive:=preload("res://play/drive.gd")
const Ski:=preload("res://play/ski_club.gd")
const Fair:=preload("res://play/hurrah.gd")
const Patrol:=preload("res://play/patrol.gd")
const Pit:=preload("res://play/stopping_distance.gd")

# Set, recording, cycle, contact, location in the set, playback rate.
# An impact is emitted on the same animation tick that shows contact.
const CONTACT:={
    "Barn raising":[&"joinery",TAU/6.149,PI/6.149,Vector3(4.47,3.87,.32),1.],
    "Village fete":[&"twin_mallets",TAU/7.122,PI*.5/7.122,Vector3(.0,1.39,2.16),1.],
    "Sawmill":[&"heartwood",1./.562,.392/.562,Vector3(-.74,1.3,-1.47),1.],
    "Diving school":[&"belly_flop",.5/.157,.433/.157,Vector3(.0,.45,.5),1.08],
    "Boatyard":[&"belly_flop",1./.232,.862/.232,Vector3(-1.5,.6,.0),.817],
    "Ski jump":[&"ski_tips",Ski.GAP,Ski.RUN+Ski.AIR,Vector3(Ski.END_X,Ski.LAND,Ski.LANE),1.],
    "Snow works":[&"ski_tips",Patrol.PERIOD,Patrol.FLIGHT,Patrol.TARGET+Vector3.UP*1.8,.796],
    "Avalanche school":[&"bark",Patrol.LEGS,Patrol.DASH+.69,Vector3(.0,.92,2.569),.81],
    "Lost property":[&"hatbox",5.468,.712,Vector3(-.673,2.8,1.863),1.144],
    "Wild west":[&"clapper",3.741,.807,Vector3(.0,1.6,2.),1.],
    "Dust-up":[&"clapper",3.741,.807,Vector3(.0,1.6,2.),.927],
    "Street repairs":[&"manhole",5.738,1.383,Vector3(-.91,1.27,1.03),1.],
    "Fairground":[&"trampoline",Fair.END+Fair.DROP,Fair.FIRST,Fair.PAD+Vector3.UP*1.2,1.],
    "Playground":[&"seesaw",PI/2.618,.267/2.618,Vector3(.0,.44,1.),.991],
    "Pit stop":[&"bumper",Pit.BEAT,Pit.IMPACT,Vector3(Pit.LIMIT,1.27,1.117),1.],
    "Test bench":[&"trampoline",5.043,3.742,Vector3(.0,1.1,.0),.829],
    "Magnet lab":[&"solenoid",6.731,.493,Vector3(.0,1.7,1.),.964],
}

# Heard once on approach, when the camera is close enough to pick out
# the place. The sound dies on its own before the next work site.
const PASS:={
    "Tractor spares":[&"capstan",.813],
    "Threshing day":[&"heartwood",1.21],
    "Kitchen garden":[&"millrace",1.16],
    "Camp kitchen":[&"mess_tin",.98],
    "Rope works":[&"capstan",1.191],
    "Winch school":[&"capstan",.91],
    "Old workings":[&"stonecut",.871],
    "Marina works":[&"packet",.877],
    "Lily pond":[&"lily_pad",1.],
    "Quay repairs":[&"joinery",.918],
    "Chandlery":[&"packet",1.114],
    "Ice fall":[&"skates",1.],
    "Sledge doctor":[&"joinery",1.179],
    "Snowed-in garage":[&"capstan",1.093],
    "Mine head":[&"capstan",.734],
    "Mason's yard":[&"stonecut",.936],
    "Water station":[&"millrace",1.331],
    "Salvage yard":[&"mess_tin",.698],
    "Builders' merchant":[&"joinery",.774],
    "Roof yard":[&"stonecut",1.16],
    "Crash corner":[&"bumper",.879],
    "Storm chasers":[&"raincloud",1.],
    "Radar works":[&"solenoid",1.181],
    "Weigh station":[&"mess_tin",.773],
}

const DESCRIPTIONS:={
    &"bark":"Dog barks", &"hatbox":"Hat pops up",
    &"joinery":"Hammer taps", &"twin_mallets":"Drumsticks", &"heartwood":"Wood clunks",
    &"belly_flop":"Splash", &"ski_tips":"Snow crunches", &"skates":"Blades on ice",
    &"clapper":"Clapperboard snaps", &"manhole":"Tuba and tin lids",
    &"trampoline":"Spring twangs", &"seesaw":"Seesaw squeaks", &"bumper":"Rubber bounces",
    &"solenoid":"Coil buzzes", &"capstan":"Winch turns", &"millrace":"Water rushes",
    &"mess_tin":"Metal clinks", &"stonecut":"Chisel strikes stone", &"lily_pad":"Frogs croak",
    &"packet":"Boat bell", &"raincloud":"Thunder", &"strike":"Reel spins",
}

var source:=Vector3.ZERO
var pitch:=1.
var volume:=-6.
var heard:={}
var last:=-10.
var quiet_until:=-10.
var toot:=-10.
var returned:=true

func reset()->void:
    heard.clear()
    last=-10.
    quiet_until=-10.
    toot=-10.
    returned=true

func horn()->void:
    toot=last
    returned=false

static func strike(before:float,after:float,period:float,offset:float)->bool:
    return floori((after-offset)/period)>floori((before-offset)/period)

func next(town,d:Drive)->StringName:
    var clock:float=town.last_tick
    if clock==last:return &""
    if clock<last:reset()
    var before:=last
    last=clock
    if clock-before>.234 or clock<quiet_until or d.load_state.risk>.55:return &""
    if absf(d.v)<.65 and clock-toot>1.46:return &""
    var boats=town.traffic
    var dock=boats.wharf
    if not returned and clock-toot>.37 and clock-toot<1.45:
        if dock and dock.fisher and absf(d.s-dock.station)<24. and dock.horn>=toot:
            returned=true
            return _emit(&"strike",dock.catch.global_position,1.,-2.1)
        for plan in boats.trips:
            if absf(plan.station-d.s)<18. and plan.craft.visible:
                returned=true
                return _emit(&"packet",plan.craft.position+Vector3.UP,.94+town.zone*.036,-1.3)
    for shop in town.valley.corners.corners:
        var p=shop.site
        if d.s<p.station-19. or d.s>p.station+5. or heard.has(p.title):continue
        var progress:float=p.station-d.s
        if CONTACT.has(p.title):
            var row:Array=CONTACT[p.title]
            if strike(before+shop.moment,clock+shop.moment,row[1],row[2]):
                heard[p.title]=true
                return _emit(row[0],shop.lot.transform*row[3],row[4],-4.76)
        elif PASS.has(p.title) and progress<11.2:
            heard[p.title]=true
            var row:Array=PASS[p.title]
            return _emit(row[0],p.center+p.frame.z*p.half.y*.647+Vector3.UP*1.65,row[1],-6.24)
    if dock and dock.milling and d.s>dock.station-8. and d.s<dock.station+1. and not heard.has("Wheel"):
        heard.Wheel=true
        return _emit(&"millrace",dock.spinner.global_position,.968,-4.61)
    return &""

func _emit(key:StringName,where:Vector3,rate:float,level:float)->StringName:
    quiet_until=last+1.32
    pitch=rate
    volume=level
    source=where
    return key
