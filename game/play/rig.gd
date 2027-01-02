## Live truck, fitted drive train, courier, trailer and the single transferable cargo.
## Root's +Z is forward. Screen-right for the chase camera is local -X.
extends Node3D

const Spring := preload("res://play/spring.gd")
const Library := preload("res://inspection/library.gd")
const Motion := preload("res://inspection/motion.gd")
const Handmade := preload("res://inspection/handmade.gd")
const Cab := preload("res://inspection/cab.gd")
const Animals := preload("res://inspection/animals.gd")
const Residents := preload("res://inspection/people.gd")
const Traffic := preload("res://inspection/traffic.gd")
const Street := preload("res://inspection/street.gd")
const Liquid := preload("res://inspection/liquid.gd")
const BOWL:=preload("res://play/bowl.gdshader")
const Depot := preload("res://play/depot.gd")
const PAINTS := ["Factory","Tangerine","Spruce","Butter","Bluebird","Raspberry","Plum","Mint",
    "Air mail","Checker","Ripples","Clover","Hairpin","Pit crew","Club racer","Sunset","Sea glass","Sardine"]
const HUES := [Color.WHITE, Color("e36037"), Color("287767"), Color("efba4c"), Color("378bd2"), Color("b8304f"),Color("795783"), Color("69cabe"),
    Color("fff1cc"),Color("efb52c"),Color("1a527a"),Color("157954"),
    Color("b52c23"),Color("242638"),Color("157570"),Color("652b52"),Color("1e747b"),Color("2864a0")]
# Belt height, longitudinal centre of the roundel, and roundel scale.
# Preserve painted orchard seals and mail logos on the branded doors.
const SIGNWRITING:={
    1:Vector3(.91,.18,1.), 2:Vector3(.86,0.,0.), 3:Vector3(1.01,.72,.77),
    4:Vector3(.91,0.,0.), 5:Vector3(1.06,.71,.75), 6:Vector3(.91,.18,1.),
    7:Vector3(1.64,.18,1.), 8:Vector3(1.19,0.,0.),
    9:Vector3(1.53,1.28,.86), 10:Vector3(1.53,1.28,.86),
    11:Vector3(1.53,1.28,.86), 12:Vector3(1.53,1.28,.86),
    13:Vector3(1.53,1.28,.86), 14:Vector3(1.53,1.28,.86),
    15:Vector3(1.26,0.,0.), 16:Vector3(1.38,0.,0.), 17:Vector3(.72,0.,0.),
    18:Vector3(1.01,0.,0.), 19:Vector3(1.44,0.,0.), 20:Vector3(.69,0.,0.),
    21:Vector3(.47,0.,0.), 22:Vector3(1.53,2.98,.86), 23:Vector3(2.67,0.,0.),
    24:Vector3(.89,0.,0.), 140:Vector3(.28,0.,.79)
}
const ACCENT:=[Color("c92c25"),Color("221e2a"),Color("86ece4"),Color("d4ed71"),
    Color("ffdc78"),Color("f34419"),Color("fff9e8"),Color("ffb534"),Color("97efc9"),Color("ffe799")]
# Factory body colours embedded in the speciality vehicles' shared paint
# surface. Tint only matching hues, preserving tyres, glass and trim.
const COACHWORK:={1:"3c96c8",2:"db6047",3:"83c797",4:"c93e31",5:"fff0c8",6:"378889",
    7:"376749",8:"638648",9:"217c7a",10:"f4aa2d",11:"e45d39",12:"b7362e",13:"326aa0",
    14:"a6dde5",22:"bf4031"}
const BODY := {15:"21707a",16:"98312a",17:"d95636",18:"70ba90",19:"842f31",20:"ebb02f",
    21:"60a781",23:"d68f23",24:"334c84",140:"23534c"}
const STRAP_DYE := {114:Color("f78521"),117:Color("41bbb2"),122:Color("da4956"),120:Color("425681")}

var db: Library
var depot: Depot
var wildlife: Animals
var fleet: Traffic
var courier: Cab
const Actor := preload("res://play/actor.gd")
var handmade := false
const WINDOWS := [1,4,6,7]
var toppers: Array[Node3D] = []
var scared := 0.
var _clinging := false
var _cheer := 0.
var _topper_time := 0.
var _delivered := 0.
const OPEN := [2,8,17,20,21] ## nothing overhead, so arms can go up
var flex := 0. ## stretch above zero, squash below
var flex_rate := 0.
var buck := 0. ## nose up (negative) or down, on top of the real suspension
var buck_rate := 0.
var chug := 0. ## the engine shaking the body at a standstill
var _act := ""
var _act_time := 0.
var _act_left := 0.
var _jolt := 0.
var _out := 0.
var _wheel_turn := 0.
var _throw := Vector3.ZERO
var _throw_rate := Vector3.ZERO
## Secondary motion from the balance: the trailing top, the hop and the squash.
var whip := Vector2.ZERO
var hop := 0.
var squash := 0.
var setup: Dictionary
var vehicle: Node3D
var cargo: Node3D
var bed: Node3D
var trailer: Node3D
var item: Dictionary
var chassis := {}
var factory: Node3D
var cargo_home := Transform3D()
var cargo_center := Vector3.ZERO
var tow_home := Transform3D()
var torsion := .0
var hitch := Vector3.ZERO
var vehicle_id := 1
var carrier_id := 1
var id := 0
var height := 0.0
var body_center := 0.
var rear := 0.
var front := 0.
var width := 0.
var wheel_base := 2.56
var axle_front := 1.30
var axle_back := -1.26
var track := .84
var wheel_groups: Array[Dictionary] = []
var fish: Array[Node3D] = []
var springs: Array[Dictionary] = []
var accessory := {}
var reveal: Array[Node3D] = []
var charms
var ornament: Node3D
var plates: Array[Node3D] = []
var tilt_carriage: Node3D
var batten: Node3D
var brake_lights: Array[MeshInstance3D] = []
var brake_glow: StandardMaterial3D
var headlights: Array[SpotLight3D] = []
var last_brake := false
var running_lights := false
var elapsed := 0.
var tint := 0
var vehicle_home := Vector3.ZERO
var cargo_twist := .0
var render_sway := .0
var initial_setup := false

func build(garage: Depot, specs: Dictionary, cargo_id: int, driver := true) -> bool:
    depot = garage
    db = depot.db
    wildlife = Animals.new(db)
    setup = specs.duplicate()
    vehicle_id = int(specs.truck)
    carrier_id = int(setup.get("carrier",vehicle_id))
    id = cargo_id
    item = db.assets.get(id,{})
    var data: Dictionary = db.assets[vehicle_id]
    front = float(data.maximum[2])
    rear = float(data.minimum[2])
    width = float(data.size[0])
    height = float(data.size[1])
    name = "Courier"
    if vehicle_id == 140:
        chassis = depot.shop.build(setup.tire,setup.engine,setup.bed,false)
        if chassis.is_empty(): return false
        vehicle = chassis.root
        bed = chassis.bed
        carrier_id = setup.bed
        height = 2.315
        width = 2.28
        rear -= .5*(float(db.assets[carrier_id].base_length)-1.628)
    else:
        vehicle = db.instance(vehicle_id)
        bed = vehicle
    if not vehicle: return false
    add_child(vehicle)
    if int(setup.get("paint",0)):
        paint(int(setup.paint))
    if vehicle_id == 1:
        for key in ["top","plaque"]:
            var chosen := int(setup[key])
            if chosen:
                var add_on := depot.shop.install(vehicle,1,chosen)
                if not add_on: return false
                accessory[chosen] = add_on
                if chosen == 165: Motion.pose(add_on,db.assets[165],"Blade",.153)
        if setup.charm and ResourceLoader.exists("res://inspection/keepsakes.gd"):
            charms = load("res://inspection/keepsakes.gd").new(db)
            ornament = charms.fit_cab(vehicle,1,setup.charm)
    if setup.rim and not setup.trailer and vehicle_id != 140:
        factory = depot.shop.swap(vehicle,vehicle_id,setup.rim)
        if not factory: return false
    vehicle_home = vehicle.position
    if driver:
        courier = Cab.new(Residents.new(db))
        if vehicle_id == 140:
            # The ladder frame has a different, open steering column.
            if not courier.board(chassis.cab,3): return false
        elif not courier.board(vehicle,vehicle_id):
            return false
        # Shadows from the enclosed cab already cover the courier.
        for piece:MeshInstance3D in courier.actor.find_children("*","MeshInstance3D",true,false):
            piece.lod_bias=.54
            if vehicle_id in [1,4,6,7,9,10,11,12,13,14,22]:
                piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _wheels()
    if vehicle_id in [1,140]: _suspension()
    _lights()
    if setup.trailer:
        if not _hitch(int(setup.trailer)): return false
    if cargo_id:
        if not _load(): return false
        bind_payload(cargo)
    elif vehicle_id == 10:
        Motion.pose(vehicle,data,"Crane_Boom",9.)
    body_center = (rear + front)*.5
    initial_setup = true
    return true

func _hitch(tid: int) -> bool:
    var spec: Dictionary = db.assets[tid]
    if vehicle_id == 8 and tid == 944:
        var port := vehicle.find_child("Mount_Hitch",true,false) as Node3D
        trailer = db.instance(tid)
        if not trailer or not port: return false
        port.add_child(trailer)
        var offset := float(db.assets[8].anchors.Hitch[1]) - float(spec.anchors.Tow[1])
        trailer.position = -Library.vector(spec.anchors.Tow)-Vector3(0,offset,.36)
        var link := cylinder(port,Vector3(0,0,0),Vector3(0,-offset,-.36),.047,Color("575151"))
        link.name = "DropReceiver"
    else:
        trailer = depot.shop.couple(vehicle,vehicle_id,tid)
    if not trailer: return false
    carrier_id = tid
    bed = trailer
    tow_home = trailer.transform
    hitch = Motion.position_in_asset(self, trailer.get_parent())
    var pos := Motion.position_in_asset(self,trailer)
    rear = minf(rear,pos.z+float(spec.minimum[2]))
    width = maxf(width,float(spec.size[0]))
    height = maxf(height,pos.y+float(spec.maximum[1]))
    for key: String in spec.pivots:
        if key.begins_with("Wheel_") or key in ["FrontL","FrontR","RearL","RearR"]:
            var anchor := Library.vector(spec.pivots[key])
            _wheel(trailer.find_child(key,true,false),anchor.y,false,1.,true)
    return true

func _load() -> bool:
    if not depot.can_load(carrier_id,id): return false
    if id >= 1020 and id <= 1064:
        cargo = wildlife.carry(bed,carrier_id,id)
        return cargo != null
    if carrier_id == 944:
        var stock := Street.new(db)
        if not stock.stock(bed,id): return false
        cargo = bed.find_child("FarmCargo",true,false)
        return cargo != null
    if carrier_id == 10:
        return _tow_car()
    cargo = db.instance(id)
    if not cargo: return false
    if vehicle_id == 20:
        var anchor := vehicle.find_child("Mount_PalletRoot",true,false) as Node3D
        anchor.add_child(cargo)
        cargo.position.y = .0006
        if item.get("fork_axis","")=="x":
            cargo.rotation.y = -PI*.5
        Motion.pose(vehicle,db.assets[20],"Lift",.31)
        return true
    if vehicle_id == 22:
        # Standing up, the loading ramps hide the load from the driver's view.
        for key in ["Ramp_L","Ramp_R"]:
            var plank := vehicle.find_child(key,true,false) as Node3D
            if plank: plank.hide()
    if vehicle_id == 11:
        return _hook()
    if not depot.loads.mount(bed,carrier_id,cargo,item):
        cargo.free()
        return false
    if id==334:
        # Face the hinged jaw toward the tailgate. The skull sits
        # slightly off-centre on the plinth. Keep the fitted box fixed.
        var center:=(Library.vector(item.minimum)+Library.vector(item.maximum))*.5
        var place:=cargo.transform*center
        cargo.rotate_object_local(Vector3.UP,PI)
        cargo.position=place-cargo.basis*center
    if id == 263 and carrier_id == 1:
        batten = depot.shop.secure_milk(vehicle)
    return true

func _tow_car() -> bool:
    fleet = Traffic.new(db)
    cargo = fleet.spawn(1150)
    if not cargo: return false
    Motion.pose(vehicle,db.assets[10],"Crane_Boom",18.)
    var shoe := vehicle.find_child("Mount_Shoe_R",true,false) as Node3D
    tilt_carriage = Node3D.new()
    var origin := Motion.position_in_asset(vehicle,shoe)
    origin.x = 0.
    origin.z -= .467
    tilt_carriage.position = origin
    vehicle.add_child(tilt_carriage)
    # Tip about the trailing wheels. Keep the rear tyre patches on the road.
    var a := Library.vector(item.pivots.Wheel_L1)
    var b := Library.vector(item.pivots.Wheel_L2)
    var z := a.z-b.z
    var alpha := asin((origin.y-.18)/z)
    cargo.rotation.x = -alpha
    cargo.position = -(cargo.basis * Vector3(0,b.y,b.z)) + Vector3(0,b.y-origin.y,-cos(alpha)*z)
    tilt_carriage.add_child(cargo)
    for side in [-1.,1.]:
        var foot := Vector3(a.x * side, -.183,.0)
        cylinder(tilt_carriage,foot,foot + Vector3(0,0,.56),.051,Color("76554b"))
        cylinder(tilt_carriage,foot+Vector3(-.18,0,0),foot+Vector3(.18,0,0),.085,Color("d69333"))
    rear = -8.05
    return true

func swing_crane(degrees:float)->void:
    # pose() hangs the sling vertically again after the turntable moves.
    Motion.pose(vehicle,db.assets[11],"Crane_Slew",degrees)

func _hook() -> bool:
    var row: Dictionary = db.assets[11]
    Motion.pose(vehicle,row,"Crane_Extension",-1.12)
    Motion.pose(vehicle,row,"Crane_Boom",24.)
    Motion.pose(vehicle,row,"Crane_Hook",-.49)
    var hook := vehicle.find_child("Mount_Crane_Lift",true,false) as Node3D
    tilt_carriage = Node3D.new()
    hook.add_child(tilt_carriage)
    tilt_carriage.basis = Motion.transform_in_asset(self,hook).basis.inverse()
    var bottom := minf(1.07,float(item.size[1])*.65)
    var h := float(item.size[1])
    cargo.position = Vector3(0,-.41-h-float(item.minimum[1]),0)
    tilt_carriage.add_child(cargo)
    var pos := Motion.position_in_asset(self,tilt_carriage)
    var clearance := pos.y - h - .41
    if clearance < .25:
        Motion.pose(vehicle,row,"Crane_Hook",-.49+.26-clearance)
    var x := float(item.size[0])*.525
    var z := float(item.size[2])*.36
    for end in [-z,z]:
        for side in [-x,x]:
            cylinder(tilt_carriage,Vector3.ZERO,Vector3(side,-.41,end),.023,Color("dc7a31"))
            cylinder(tilt_carriage,Vector3(side,-.41,end),Vector3(side,-.41-h,end),.026,Color("ec943e"))
        cylinder(tilt_carriage,Vector3(-x,-.41-h,end),Vector3(x,-.41-h,end),.025,Color("ec943e"))
    rear = minf(rear, pos.z-z-.5)
    height = maxf(height,pos.y+bottom+.4)
    return true

static func cylinder(parent: Node3D, a: Vector3, b: Vector3, radius: float, hue: Color) -> MeshInstance3D:
    var link := MeshInstance3D.new()
    var shape := CylinderMesh.new()
    shape.top_radius = radius
    shape.bottom_radius = radius
    shape.height = a.distance_to(b)
    shape.radial_segments = 8
    shape.rings = 1
    var mat := StandardMaterial3D.new()
    mat.albedo_color = hue
    shape.material = mat
    link.mesh = shape
    link.position = (a+b)*.5
    link.basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))
    parent.add_child(link)
    return link

func bind_payload(payload: Node3D) -> void:
    cargo = payload
    cargo_home = cargo.transform
    var lo := Library.vector(item.minimum)
    var hi := Library.vector(item.maximum)
    cargo_center = (lo+hi)*.5
    cargo_center.y = lo.y
    var box := Motion.transform_in_asset(self,cargo) * AABB(lo,hi-lo)
    front = maxf(front,box.end.z)
    rear = minf(rear,box.position.z)
    height = maxf(height,box.end.y)
    width = maxf(width,box.size.x)
    var clamp_node := cargo.find_child("Harness",true,false)
    if clamp_node and setup.strap != 114:
        _strap(clamp_node,STRAP_DYE[setup.strap])
    if id == 210: toppers = couple(cargo.find_child("Topper",true,false))
    fish.clear()
    if id==310:
        var bowl:=cargo.find_child("Hull",true,false) as MeshInstance3D
        for i in bowl.mesh.get_surface_count():
            # Only the thin shell. The clear foot, the gravel and the
            # moving liquid keep their separate surface treatments.
            var glass:=bowl.get_active_material(i) as BaseMaterial3D
            if glass and glass.albedo_color.a<.12:
                var glaze:=ShaderMaterial.new()
                glaze.shader=BOWL
                glaze.render_priority=2
                bowl.set_surface_override_material(i,glaze)
    if id == 303:
        for i in range(1,4):
            var f := wildlife.stock(cargo,i)
            if f: fish.append(f)
    if id == 314:
        for child in ["Skillet","Spoon"]:
            var bit := cargo.find_child(child,true,false)
            if bit:
                bit.visible = false
                plates.append(bit)

## The sugar couple are small residents, so they can hold on, panic and dance.
static func couple(stand: MeshInstance3D) -> Array[Node3D]:
    var pair: Array[Node3D] = []
    stand.mesh = null
    for who in ["groom","bride"]:
        var doll := Actor.make(who,pair.size()+11)
        stand.add_child(doll)
        doll.scale = Vector3.ONE*.285
        doll.position = Vector3(-.135 if who=="groom" else .135,0.,0.)
        pair.append(doll)
    return pair

## Faces and small bodies, once per presented frame. risk 1 is a lost load.
func animate(dt: float, risk: float, d = null) -> void:
    # The whole truck is a soft toy: it stretches in the air and squashes on landing.
    var tall := clampf(d.lift*.12,0.,.05) if d else 0.
    var up := Spring.response(dt,240.,13.)*Vector2(flex-tall,flex_rate)
    flex = clampf(tall+up.x,-.10,.08)
    flex_rate = up.y
    var back := Spring.response(dt,95.,7.5)*Vector2(buck,buck_rate)
    buck = clampf(back.x,-.17,.10)
    buck_rate = back.y
    chug = .007*(1.-smoothstep(.5,5.,absf(d.v))) if d else 0.
    scared = lerpf(scared,risk,1.-exp(-7.*dt))
    if toppers: _couple(dt)
    if courier and is_instance_valid(courier.actor) and courier.row==Cab.SKIN: _drive_along(dt,d)

## One animation decision per figure, even after the icing breaks away.
## The two react at different speeds and glance back at one another between
## bumps. Hysteresis keeps small steering corrections from restarting a clip.
func _couple(dt: float) -> void:
    _topper_time += dt
    _cheer = maxf(0.,_cheer-dt)
    _clinging = scared > (.27 if _clinging else .41)
    if not is_instance_valid(cargo): _delivered += dt
    for index in toppers.size():
        var doll := toppers[index] as Actor
        if not is_instance_valid(doll): continue
        var side := 1. if index==0 else -1.
        var ahead := .86 if index==0 else 1.06
        if is_instance_valid(cargo) and not cargo.is_ancestor_of(doll):
            doll.turn = Vector2(side*.34,.24)
            doll.play("worry",.1,ahead*1.32)
            doll.mood = "Gasp"
        elif _delivered>0.:
            # Echo the dance of the full-size couple at the bandstand.
            doll.turn = Vector2(side*.5,-.05)
            doll.play("sway" if _delivered>3.8 else ("cheer" if index else "clap"),.2,ahead)
            doll.mood = "Smile" if _delivered>3.8 else "Grin"
        elif _clinging:
            doll.turn = Vector2(clampf(whip.x*.34,-.5,.5),.3)
            doll.play("cling" if index else "worry",.13,ahead*lerpf(.98,1.56,scared))
            doll.mood = "Gasp" if scared>.62 else "Worry"
        elif _cheer>0.:
            doll.turn = Vector2(side*.28,-.16)
            doll.play("cheer" if index else "clap",.14,ahead*1.1)
            doll.mood = "Grin"
        else:
            var glance := smoothstep(.32,.86,sin(_topper_time*1.4-.4*index))
            doll.turn = Vector2(side*glance*.73,.08+.07*glance)
            doll.play("idle",.26,ahead)
            doll.mood = "Smile"
        doll.advance(dt)

## The same truck is reused on retry. A crash reaction can last several
## seconds, long enough to hide the next save or horn wave.
func reset_motion() -> void:
    scared = 0.
    _clinging = false
    _cheer = 0.
    _topper_time = 0.
    _delivered = 0.
    flex = 0.
    flex_rate = 0.
    buck = 0.
    buck_rate = 0.
    _act = ""
    _act_left = 0.
    _act_time = 0.
    _jolt = 0.
    _out = 0.
    _throw = Vector3.ZERO
    _throw_rate = Vector3.ZERO
    for doll: Actor in toppers:
        if is_instance_valid(doll): doll.settle()
    if courier and is_instance_valid(courier.actor) and courier.row==Cab.SKIN:
        courier.actor.settle()

## Something worth a gesture happened on the road.
func cue(key: String) -> void:
    if toppers and key in ["boost","saved","arrived","horn"]: _cheer = 1.3
    match key:
        "tip","saved","greeting","bank": _gesture("fist",.95)
        "bust": _gesture("aghast",1.3)
        "kick":
            _gesture("whoop",.9)
            buck_rate -= .9
        "ramp","boost":
            _gesture("whoop",1.5)
            # Up on the back wheels for a moment.
            buck_rate -= 2.1 if key=="boost" else .8
        "horn": _gesture("wave",1.3)
        "lose": _gesture("aghast",1.25)
        "failure": _gesture("aghast",9.)
        "land":
            flex_rate -= 1.77
            buck_rate += .7
        "rut": flex_rate -= .28
        "collision","hay","gate","edge":
            flex_rate -= 1.2
            buck_rate += .9
            _jolt = 1.

func _gesture(what: String, seconds: float) -> void:
    if _act=="aghast" and what!="aghast" and _act_left>0.: return
    if _act!=what: _act_time = 0.
    _act = what
    _act_left = seconds

## The driver is a passenger of the truck's own motion: thrown against bends, off the
## seat over crests and into the wheel under braking. The rest is acting.
func _drive_along(dt: float, d) -> void:
    var pilot := courier.actor
    _act_left -= dt
    _act_time += dt
    if _act_left<=0.: _act = ""
    _jolt = move_toward(_jolt,0.,dt*2.6)
    var side := signf(courier.seat.position.x) if vehicle_id in WINDOWS else 0.
    var free := side!=0. or vehicle_id in OPEN
    if d:
        var load := Vector3(clampf(d.lateral*.028,-.30,.30),clampf(d.lift*.5,0.,.16)+clampf(-d.bounce*1.1,-.05,.08),clampf(-d.longitudinal*.022,-.14,.16))
        # A loose spring, so the body arrives late and rocks back.
        var loose := Spring.response(dt,95.,9.)
        var offset := _throw-load
        _throw = load+loose.x.x*offset+loose.y.x*_throw_rate
        _throw_rate = loose.x.y*offset+loose.y.y*_throw_rate
    var show_off := 1. if _act else 0.
    var goal := maxf(smoothstep(.35,.62,scared),show_off*.75)
    _out = lerpf(_out,goal,1.-exp(-dt*8.))
    pilot.mood = "Cheer" if _act in ["fist","whoop","wave"] else ("Gasp" if scared>.8 or _act=="aghast" or _jolt>.5 else ("Grit" if scared>.5 else ("Happy" if _act_time<.4 else "Basis")))
    if not pilot.has_meta("home"): pilot.set_meta("home",pilot.transform)
    var home: Transform3D = pilot.get_meta("home")
    # Hips stay on the seat. At a window the head is always out in the wind.
    var tip := Basis(Vector3.BACK,-side*lerpf(.44,.62,_out)+_throw.x)*Basis(Vector3.RIGHT,_throw.z+.16*_jolt)
    var hip := home*Vector3(0,.42,0)
    var shift := Vector3(side*lerpf(.19,.32,_out),absf(side)*lerpf(.05,.06,_out)+_throw.y*(1. if free else .3),0.)
    # Bigger out of the window than in the seat, or nobody behind the truck would see it.
    var grow := 1.+absf(side)*lerpf(.12,.42,_out)
    pilot.transform = Transform3D(tip*home.basis*grow,hip+tip*((home.origin-hip)*grow)+shift)
    # Eyes on the bend, then on the load as it starts to go.
    var worry := smoothstep(.35,.62,scared) if _act in ["","aghast"] else 0.
    var bend := clampf(-d.steering*1.6,-.55,.55) if d else 0.
    pilot.turn = Vector2(lerpf(bend,side*2.1 if side!=0. else -1.15,worry),clampf(-_throw.y*1.6,-.25,.1))
    # The hands need the updated seat transform on every presented frame,
    # including frames between two simulation ticks. A gesture blends from
    # the actual wheel, never from the last raised-hand pose.
    courier.steer(_wheel_turn)
    if free and _act: _arms(pilot,side)
    pilot.advance(dt)

func _arms(pilot: Actor, side: float) -> void:
    var up := smoothstep(0.,.16,_act_time)*smoothstep(0.,.22,_act_left)
    var beat := sin(_act_time*15.)
    for hand: float in [-1.,1.]:
        if side!=0. and hand!=side: continue # the other mitten steers
        if side==0. and hand<0. and _act in ["fist","wave"]: continue
        var tag := "_R" if hand>0. else "_L"
        var at := Vector3(hand*.40,1.78+.13*beat,.12)
        match _act:
            "wave": at = Vector3(hand*(.58+.20*beat),1.70-.05*absf(beat),.10)
            "whoop": at = Vector3(hand*(.50+.06*beat),1.86+.05*sin(_act_time*22.),-.02)
            "aghast": at = Vector3(hand*.24,1.56,.16)
        var wheel: Vector3 = pilot.reaches[tag][0]
        pilot.reach(tag,wheel.lerp(at,up))

func unbind() -> Node3D:
    var old := cargo
    cargo = null
    if is_instance_valid(batten): batten.hide()
    if is_instance_valid(tilt_carriage):
        for bar in tilt_carriage.get_children():
            if bar is MeshInstance3D: bar.hide()
    fish.clear()
    plates.clear()
    return old

func _wheel(mesh: Node3D, radius: float, steered: bool, sign_spin := 1., follower := false) -> void:
    if mesh:
        wheel_groups.append({"node":mesh,"radius":maxf(radius,.05),"steered":steered,"rest":mesh.transform,
            "sign":sign_spin,"tow":follower,"center":Motion.position_in_asset(self,mesh)})

func _wheels() -> void:
    var data: Dictionary = db.assets[vehicle_id]
    if vehicle_id == 140:
        for key: String in chassis.tires:
            var rim := chassis.tires[key] as Node3D
            _wheel(rim.find_child("Spin",true,false),db.assets[setup.tire].radius_m,key.ends_with("1"),-1. if key.begins_with("L") else 1.)
    elif factory:
        for rim: Node3D in factory.get_children():
            _wheel(rim.find_child("Spin",true,false),db.assets[setup.rim].radius_m,str(rim.name).ends_with("1"),-1. if str(rim.name).contains("_L") else 1.)
    else:
        for key: String in data.pivots:
            if not key.begins_with("Wheel_") and key not in ["Steer_L","Steer_R"]: continue
            var p := Library.vector(data.pivots[key])
            var front_axle := p.z > 0. and vehicle_id != 2
            _wheel(vehicle.find_child(key,true,false),p.y,front_axle)
    if not wheel_groups.is_empty():
        axle_front = -10.
        axle_back = 10.
        track = 0.
        for wheel in wheel_groups:
            axle_front = maxf(axle_front,wheel.center.z)
            axle_back = minf(axle_back,wheel.center.z)
            track = maxf(track,absf(wheel.center.x))
    else:
        axle_front = front*.52
        axle_back = rear*.52
        track = width*.38
    wheel_base = maxf(.9,axle_front-axle_back)

## The pickup uses the inner axle and the workshop chassis has four link
## sockets. Fit the ordered strut to that spacing, then compress it with
## the wheel. Motion.pose keeps the coils, seats and bellows joined.
func _suspension() -> void:
    var strut:=int(setup.spring)
    var row:Dictionary=db.assets[strut]
    var lo:=Library.vector(row.anchors.Link)
    var hi:=Library.vector(row.anchors.Chassis)
    for k in ["L1","R1","L2","R2"]:
        var side:=1 if k.begins_with("R") else -1
        var seat:Vector3
        var stand:Node3D
        var travel:=.56
        if vehicle_id==140:
            var old:Node3D=chassis.shocks[k]
            var node:=old.get_parent_node_3d()
            old.free()
            stand=db.instance(strut)
            node.add_child(stand)
            chassis.shocks[k]=stand
        else:
            var axle:=Library.vector(db.assets[1].anchors["Axle_"+k])
            seat=axle-Vector3.RIGHT*float(side)*.29
            seat.y-=.154
            travel=.53
            stand=db.instance(strut)
            vehicle.add_child(stand)
        var size:=clampf(travel/(hi.y-lo.y),.46,1.1)
        var axes:=Basis(Vector3.UP,PI if side>0 else .0).scaled(Vector3.ONE*size)
        stand.transform=Transform3D(axes,seat-axes*lo)
        var position_in_rig:=Motion.position_in_asset(self,stand)
        springs.append({"unit":stand,"row":row,"origin":stand.position,"center":position_in_rig,
            "scale":size,"low":float(row.motion.Stroke.range[0]),"high":float(row.motion.Stroke.range[1])})

# The standard two-colour lamp has no sockets in the older trucks.
# Use its authored housing centre and scale from coachwork, haulage and
# specialist. The red lens in motors.tail_light sits below the indicator.
const TAIL_HOUSING:={
    2:Vector4(.565,.486,1.695,1.), 3:Vector4(.6525,.535,1.995,.764),
    4:Vector4(.787,.704,2.137,.838), 5:Vector4(.814,.535,2.604,1.),
    6:Vector4(.759,.622,2.726,.886), 7:Vector4(.786,1.231,2.104,1.),
    9:Vector4(.932,.737,3.108,.962), 10:Vector4(.932,.737,2.661,.962),
    11:Vector4(.932,.737,3.25,.962), 12:Vector4(.932,.737,3.852,.962),
    13:Vector4(.932,.737,3.117,.962), 14:Vector4(.932,.737,3.172,.962),
    15:Vector4(.746,.816,2.201,.729), 16:Vector4(1.016,.964,2.109,1.),
    17:Vector4(.482,.865,1.604,.783), 18:Vector4(.686,.631,1.781,1.),
    21:Vector4(.428,.445,1.412,.612), 23:Vector4(.919,1.502,3.249,1.537)
}

func _lights() -> void:
    var row: Dictionary = db.assets[vehicle_id]
    brake_glow = StandardMaterial3D.new()
    brake_glow.albedo_color = Color("982725")
    brake_glow.emission_enabled = true
    brake_glow.emission = Color("ff2c16")
    brake_glow.emission_energy_multiplier = .0
    var bulb := SphereMesh.new()
    bulb.radius = .084
    bulb.height = .154
    bulb.rings = 4
    bulb.radial_segments = 12
    bulb.material = brake_glow
    for side in [-1,1]:
        var mark := "_L" if side < 0 else "_R"
        var l := SpotLight3D.new()
        l.light_color = Color("ffda95")
        l.spot_range = 28.
        l.spot_angle = 25.
        l.light_energy = 4.1
        l.light_specular = .32
        l.rotation = Vector3(-.14,PI,0)
        l.position = Vector3(width*.28*side,.82,front)
        if row.anchors.has("Headlight"+mark):
            l.position = Library.vector(row.anchors["Headlight"+mark])
        l.position.z += .078
        l.visible = false
        vehicle.add_child(l)
        headlights.append(l)
        var m := MeshInstance3D.new()
        if row.anchors.has("Brake"+mark):
            m.position = Library.vector(row.anchors["Brake"+mark])
            m.position.z -= .02
            m.scale.z = .25
        elif TAIL_HOUSING.has(vehicle_id):
            var h:Vector4=TAIL_HOUSING[vehicle_id]
            m.position=Vector3(side*h.x,h.y-.044*h.w,-h.z-.075*h.w)
            m.scale=Vector3(.98,.68,.1)*h.w
        else:
            m.free()
            continue
        m.mesh=bulb
        m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        m.visible=false
        vehicle.add_child(m)
        brake_lights.append(m)

func night(enabled: bool) -> void:
    for lamp in headlights: lamp.visible = enabled
    running_lights=enabled
    _tail_lamps()

func brake(enabled: bool) -> void:
    if last_brake == enabled: return
    last_brake = enabled
    _tail_lamps()

func _tail_lamps() -> void:
    for lamp in brake_lights:lamp.visible=last_brake or running_lights
    brake_glow.emission_energy_multiplier=2.65 if last_brake else (.48 if running_lights else .0)

func paint(index: int) -> void:
    tint = index
    var special:bool=BODY.has(vehicle_id)
    var paint_root:Node3D=chassis.cab if vehicle_id==140 else vehicle
    if vehicle_id==140:
        var door:=paint_root.get_node_or_null("NumberBoards") as MeshInstance3D
        if not door and index:
            door=preload("res://play/door_plate.gd").new()
            paint_root.add_child(door)
        if door:
            door.visible=index>0
            if index:
                var coat:=ShaderMaterial.new()
                coat.shader=preload("res://play/enamel.gdshader")
                Handmade.lay(coat,StandardMaterial3D.new())
                coat.set_shader_parameter("paint",HUES[index])
                coat.set_shader_parameter("original",Color.WHITE)
                coat.set_shader_parameter("belt",SIGNWRITING[140])
                if index>=8:
                    coat.set_shader_parameter("design",index-7)
                    coat.set_shader_parameter("ink",ACCENT[index-8])
                door.material_override=coat
    for shape: MeshInstance3D in paint_root.find_children("*","MeshInstance3D",true,false):
        if not is_instance_valid(shape.mesh): continue
        if shape.is_in_group("untinted"): continue
        for surface in shape.mesh.get_surface_count():
            var source := shape.mesh.surface_get_material(surface) as BaseMaterial3D
            if not source or not source.vertex_color_use_as_albedo: continue
            var finish:="Gouache" if special else "Enamel"
            if not source.resource_name.ends_with(finish):continue
            if index == 0:
                shape.set_surface_override_material(surface,null)
                continue
            var refinish := ShaderMaterial.new()
            refinish.shader = preload("res://play/enamel.gdshader")
            Handmade.lay(refinish,source)
            refinish.set_shader_parameter("paint",HUES[index])
            if index>=8:
                var spec:Vector3=SIGNWRITING[vehicle_id]
                if shape.name!="Hull":spec.z=0.
                refinish.set_shader_parameter("belt",spec)
                refinish.set_shader_parameter("design",index-7)
                refinish.set_shader_parameter("ink",ACCENT[index-8])
            if special:
                refinish.set_shader_parameter("original",Color(BODY[vehicle_id]))
                refinish.set_shader_parameter("preserve_trim",true)
            else:
                refinish.set_shader_parameter("original",Color(COACHWORK[vehicle_id]))
                refinish.set_shader_parameter("coachwork",source.albedo_texture)
            shape.set_surface_override_material(surface,refinish)

func _strap(belt: Node3D, hue: Color) -> void:
    var targets := belt.find_children("*","MeshInstance3D",true,false)
    if belt is MeshInstance3D: targets.push_back(belt)
    for mesh in targets:
        for s in mesh.mesh.get_surface_count():
            var source := mesh.mesh.surface_get_material(s) as BaseMaterial3D
            if source and source.resource_name.ends_with("canvas"):
                var dyed := source.duplicate() as BaseMaterial3D
                dyed.vertex_color_use_as_albedo = false
                dyed.albedo_color = hue
                mesh.set_surface_override_material(s,dyed)

## Absolute distance keeps spinning wheels stable at both low and high frame rates.
func roll(trip: float, steering: float, clock: float, bounce := 0., pitch := 0., lean := 0., joint := 0., trailer_pitch := 0.) -> void:
    elapsed = clock
    var r: Dictionary = db.assets[vehicle_id]
    var angle := -steering * .39
    # Read from behind at speed, the real angles are too polite. Short trucks show more.
    var show := lerpf(1.15,1.55,clampf(3./maxf(.9,wheel_base)-.4,0.,1.)) if not trailer else 1.
    lean *= show
    pitch = pitch*show+(buck if not trailer else 0.)
    bounce += chug*sin(clock*46.)
    vehicle.basis = Basis(Vector3.BACK,lean)*Basis(Vector3.RIGHT,pitch)*Basis.from_scale(Vector3(1.-flex*.5,1.+flex,1.-flex*.5))
    vehicle.position = vehicle_home+Vector3(0,bounce,0)
    if vehicle_id == 24:
        vehicle.position.y += .06+.048*sin(3.*clock)
    for wheel: Dictionary in wheel_groups:
        var t: Transform3D = wheel.rest
        var spin := Basis(Vector3.RIGHT, fmod(trip*float(wheel.sign)/float(wheel.radius),TAU))
        var turn := Basis(Vector3.UP, angle) if wheel.steered else Basis.IDENTITY
        t.basis = turn*t.basis*spin
        if not wheel.tow:
            # Let each tyre follow the road while the body springs move above it.
            var p: Vector3 = wheel.center
            t.origin.y += clampf(-bounce-lean*p.x+pitch*p.z, -.112,.148)
        wheel.node.transform = t
    for shock in springs:
        var p:Vector3=shock.center
        var amount:=clampf((bounce+lean*p.x-pitch*p.z)/shock.scale,shock.low,shock.high)
        var unit:Node3D=shock.unit
        unit.position=shock.origin-Vector3.UP*amount*float(shock.scale)
        Motion.pose(unit,shock.row,"Stroke",amount)
    _wheel_turn = steering
    if courier and courier.row!=Cab.SKIN: courier.steer(steering)
    match vehicle_id:
        2:
            Motion.pose(vehicle,r,"Steerer",rad_to_deg(angle))
            Motion.pose(vehicle,r,"Pennant",sin(clock*6.1)*16.)
        14:
            for side in ["L","R"]: Motion.pose(vehicle,r,"Condenser_"+side,clock*521.)
        15:
            for side in ["A","B"]: Motion.pose(vehicle,r,"Propeller_"+side,trip*35.)
        24:
            for k in ["Jet_L1","Jet_R1","Jet_L2","Jet_R2"]:
                Motion.pose(vehicle,r,k,clock*610.)
        140:
            var engine: Dictionary = db.assets[setup.engine]
            if engine.get("motion",{}).has("Crank"): Motion.pose(chassis.power,engine,"Crank",trip*68.+clock*117.)
    if trailer:
        var tx := Basis(Vector3.UP,clampf(joint,-.66,.66))*Basis(Vector3.RIGHT,trailer_pitch-pitch)
        trailer.transform = Transform3D(tx*tow_home.basis,tx*tow_home.origin-Vector3(0,bounce,0))
    if is_instance_valid(ornament): charms.animate(ornament,clock,steering)
    if accessory.has(200): Motion.pose(accessory[200],db.assets[200],"Bob",sin(clock*9.)*8.-lean*92.)
    if accessory.has(208):
        var keys: Array = db.assets[208].motion.keys()
        if keys: Motion.pose(accessory[208],db.assets[208],keys[0],trip*81.)
    if accessory.has(209): Motion.pose(accessory[209],db.assets[209],"Heading",steering*39.+sin(clock*4.)*6.)
    if cargo and is_instance_valid(tilt_carriage) and vehicle_id==10:
        tilt_carriage.rotation.y = joint
        fleet.drive(cargo,trip,.0,clock)

## 'sway' is normalized. Positive X tips the payload toward local +X.
func pose(sway: Vector2, wave: Vector2, clock: float, stress: float, held := false) -> void:
    # A loose load still belongs to this rig for instant retry, but its new
    # parent simulates the fall. A late truck pose must not yank it back.
    if not is_instance_valid(cargo) or not is_ancestor_of(cargo): return
    var a := clampf(sway.x,-2.1,2.1)
    var b := clampf(sway.y,-2.1,2.1)
    var top := clampf(whip.x,-2.4,2.4) if whip!=Vector2.ZERO else a
    if id == 1150: return
    if id == 1021:
        wildlife.sleep_cycle(cargo,clock*(.25+.21*stress))
        if handmade:
            # She rolls over as she comes round. The truck feels every kilo of it.
            var stir := smoothstep(.35,1.,stress)
            var turn := Basis(Vector3.BACK,sin(clock*5.3)*.16*stir)*Basis(Vector3.RIGHT,-.1*stir)
            var pad := cargo_home*cargo_center
            cargo.transform = Transform3D(turn*cargo_home.basis,pad-turn*cargo_home.basis*cargo_center+Vector3.UP*(hop+absf(sin(clock*5.3))*.09*stir))
        return
    if id in Depot.Orders.LIVESTOCK:
        wildlife.cycle(cargo,clock*.21)
        wildlife.blink(cargo, maxf(.0,1.-absf(fmod(clock,3.75)-2.6)*9.))
        return
    var heft := clampf(1.41/float(item.size[1]),.48,1.42)
    # Handmade loads lean far enough to make you wince.
    var drama := 1.65 if handmade else 1.
    var axis := Basis(Vector3.BACK, -lerpf(a,top,.35)*.15*heft*drama)*Basis(Vector3.RIGHT,b*.13*heft*drama)
    if id == 210:
        var dir := signf(cargo_home.basis.x.x)
        var pulse := sin(clock*12.) * minf(1.,absf(a)+stress*.1)
        Motion.pose(cargo,item,"Tier_1",-a*dir*2.)
        Motion.pose(cargo,item,"Tier_2",-a*dir*4.)
        Motion.pose(cargo,item,"Tier_3",(-a*5.7+pulse)*dir)
        Motion.pose(cargo,item,"Topper",(-a*5.7+pulse*2.)*dir)
        axis = Basis(Vector3.BACK,-a*.076)*Basis(Vector3.RIGHT,b*.059)
        if handmade:
            # Each tier lags the one below, so the lean travels up the cake.
            var flex := -rad_to_deg(a)*dir*drama
            var late := -rad_to_deg(top)*dir*drama
            Motion.pose(cargo,item,"Tier_1",flex*.035)
            Motion.pose(cargo,item,"Tier_2",lerpf(flex,late,.6)*.065+pulse*.6*dir)
            Motion.pose(cargo,item,"Tier_3",late*.09+pulse*1.2*dir)
            Motion.pose(cargo,item,"Topper",(late*1.8-flex*.8)*.06)
            axis = Basis(Vector3.BACK,-a*.115*drama)*Basis(Vector3.RIGHT,b*.10*drama)
    elif id == 214:
        Motion.pose(cargo,item,"Pudding",a*4.)
    elif id in [303,304,310]:
        var grade := cargo_home.basis.inverse()*Vector3(wave.x,0,wave.y)
        Liquid.tilt(cargo,item,Vector2(grade.x,grade.z))
        if id==310:
            Motion.pose(cargo,item,"Tail_1",sin(clock*10.16)*16.)
            Motion.pose(cargo,item,"Goldfish_1",cos(clock*2.26)*22.)
        for i in fish.size(): wildlife.tank_pose(fish[i],sin(clock*2.17+i)*11.,clock*.94+.333*i)
        axis = Basis(Vector3.BACK,-a*.035)*Basis(Vector3.RIGHT,b*.036)
    elif id == 365:
        Motion.pose(cargo,item,"Jaws",-(stress*34.+4.)*(.5+.5*sin(clock*6.)))
    elif id == 381:
        Motion.pose(cargo,item,"Clapper",-b*19.)
        Motion.pose(cargo,item,"Bell",b*14.)
    if vehicle_id == 11 and tilt_carriage:
        tilt_carriage.basis = Motion.transform_in_asset(self,tilt_carriage.get_parent()).basis.inverse()*Basis(Vector3.BACK,a*.37)*Basis(Vector3.RIGHT,-b*.37)
        return
    if vehicle_id == 20 or setup.trailer == 87 or vehicle_id in [5,9,14,18] or setup.trailer in [83,86,91]:
        axis = Basis.IDENTITY.slerp(axis,.17)
        # Nobody can see inside, so the whole truck shows how the load is leaning.
        if handmade: vehicle.basis = Basis(Vector3.BACK,-a*.085)*Basis(Vector3.RIGHT,b*.04)*vehicle.basis
    if held: axis = Basis.IDENTITY.slerp(axis,.73)
    var shift := cargo_home*cargo_center
    var orient := axis*cargo_home.basis
    var lift := minf(.075,(absf(a)+absf(b))*.058)
    if item.get("travel_part","") == "Harness": lift *= .21
    cargo.transform = Transform3D(orient,shift-orient*cargo_center+Vector3.UP*(lift+hop))
    if absf(squash)>.001:
        # Squash from the deck up and keep the volume.
        var size := Vector3(1.+squash*.5,1.-squash,1.+squash*.5)
        var foot := Vector3(cargo_center.x,float(item.minimum[1]),cargo_center.z)
        cargo.transform *= Transform3D(Basis.from_scale(size),foot-foot*size)

func metal(count: int) -> void:
    for i in plates.size(): plates[i].visible = i < count
