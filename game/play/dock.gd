## One stop on one route. The scene owns its architecture, never the rig.
## The incoming stop can be built early without moving the truck or its load.
extends Node3D

const LaunchPad := preload("res://play/launch_pad.gd")
const Beacon:=preload("res://play/beacon.gd")
var beacon:Beacon
const Matinee:=preload("res://play/matinee.gd")
var matinee:Matinee
const Orbit:=preload("res://play/orbit.gd")
var orbit:Orbit
const Hatchling:=preload("res://play/hatchling.gd")
var fledgling:Hatchling
const Pony:=preload("res://play/pony.gd")
var pony:Pony
const Asterism:=preload("res://play/asterism.gd")
var nightfall:Asterism
const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Library := preload("res://inspection/library.gd")
const Motion := preload("res://inspection/motion.gd")
const Bays := preload("res://inspection/logistics.gd")
const Sites := preload("res://inspection/landmarks.gd")
const Gates := preload("res://inspection/passages.gd")
const Fit := preload("res://inspection/loadout.gd")
const Yard := preload("res://inspection/architecture.gd")

# Outward normal in quarter turns from +Z, then headroom above the shelf.
# For a side or back entrance the public facade is visible from the approach.
const AISLE := {
    1271:[0,.165],1272:[2,.24],1273:[2,.24],1278:[1,.31],1280:[0,.27],
    1284:[0,1.41],1286:[2,.21],1287:[3,.126],1289:[2,.26],1290:[0,1.17],
    1293:[0,.23],1294:[0,.41],1301:[0,.156],1302:[0,.45],1303:[0,.33],
    1304:[0,1.23],1305:[1,.34],1306:[0,.37],1309:[0,.27],1310:[2,.54],
    1311:[3,.23],1312:[0,.41],1313:[0,.42],1314:[0,.63],1315:[0,.28],
    1316:[0,.21],1317:[1,.36],1318:[0,.37],1319:[2,.73],1320:[0,1.85],
    1321:[0,.41],1322:[1,.49],1323:[1,.27],1324:[0,.49]
}
const CLOSED := [5,9,14,18,21,74,78,83,91]
const COLOR := ["2c8287","366b57","31719a","546daa","bf5b3e","974877","207d89"]
const Carpentry:=preload("res://play/carpentry.gd")
const Contact:=preload("res://play/contact.gd")
const STONES:=["bfa28c","ab9983","c1b4a0","c7c7d6","c78e77","ba9889","a49fb0"]
const ROLL_IN := .154
const SILL := .534 ## how far along a landmark transfer the load waits outside the opening
const TALL := [4,12,22,23,70,72,75,88,92,944] ## stakes to lift over

const Reception:=preload("res://play/reception.gd")
var reception:Reception
const Porter:=preload("res://play/porter.gd")
var porter:Porter
const Greeters:=preload("res://play/greeters.gd")
var greeters:Greeters
const Toss:=preload("res://play/toss.gd")
var toss:Toss
var fish:Array[Node3D]=[]
var joy := 3 ## stars earned, for the people who watch
var thump := 0. ## set once when the load hits something, read and cleared by the journey
var thump_low := true ## on wood or steel, so it raises dust
var _posed := Transform3D() ## the load as sampled, before the wobble is laid on
var _was := Vector3.INF
var _going := Vector3.ZERO
var _tip := Vector2.ZERO
var _tip_rate := Vector2.ZERO
var _squash := 0.
var _squash_rate := 0.
var _sag := 0.
var _sag_rate := 0.
var _seconds := 0.
var final_pad: LaunchPad
var model: Node3D
var item: Node3D
var site_id := 0
var inbound := false
var _drive: Drive
var _rig: Rig
var _db: Library
var _bays: Bays
var _places: Sites
var _row: Dictionary
var _slot: Node3D
var _bed: Node3D
var _home := Transform3D()
var _aboard := Transform3D()
var _unloaded := Transform3D()
var _shelf := Transform3D()
var _size := Vector3.ONE
var _base := Vector3.ZERO
var _view := Vector3.ZERO
var _side := 1.
var _edge := 0.
var _aisle := .0
var _raised := .0
var _bind := false
var _complete := false
var _kind := ""
var _gate := ""
var _shade:MeshInstance3D
var _glass: Node3D
var _rear := false
var _hooked := false
var _at_stop := false

func begin(d: Drive, rig: Rig, arriving: bool) -> bool:
    if _drive or not is_inside_tree() or not d or not rig or not is_instance_valid(rig.cargo):
        return false
    var stop := int(d.job.end if arriving else d.job.origin)
    var row: Dictionary = d.route.db.assets.get(stop,{})
    if row.get("book") not in ["logistics","buildings","landmarks"] or rig.id!=int(d.job.cargo):
        return false
    _drive = d
    _rig = rig
    _db = d.route.db
    _row = row
    _side = d.route.apron(arriving)
    _size = Library.vector(rig.item.size)
    _base = Library.vector(rig.item.minimum) + Vector3(_size.x,0,_size.z)*.5
    site_id = stop
    inbound = arriving
    item = rig.cargo
    name = ("Delivery_" if inbound else "Pickup_")+str(site_id)
    global_transform = d.route.goal_pose if inbound else d.frame
    _rear = rig.carrier_id in CLOSED
    _hooked = rig.vehicle_id == 11
    _edge = maxf(rig.width*.5+.39,3.32*d.route.span+.11)
    var stage := _berth_center()
    if row.book=="logistics":
        _bays = Bays.new(_db)
        model = _bays.station(site_id)
    elif row.book=="landmarks":
        _places = Sites.new(_db)
        model = _places.site(site_id)
    else:
        model = Gates.new(_db).building(site_id,bool(d.job.night))
    if not model:
        return false
    add_child(model)
    if site_id==1495 and rig.id==1150:
        # Face the ramp, rather than the winch headboard, towards the truck.
        _kind = "recovery"
        model.transform = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,-11.866))
        _slot = Bays.marker(model,"VehicleSeat")
        _view = Vector3(0,1.17,-8.54)
    elif _bays and int(row.get("example_load",0))==rig.id and not rig.trailer and (
        int(row.dock.vehicle)==rig.vehicle_id or (site_id==1488 and rig.vehicle_id==20)
        or (site_id==1490 and rig.vehicle_id==11)):
        _kind = "station"
        model.transform = _bays.park_transform(model,rig.vehicle_id).affine_inverse()
        _slot = Bays.marker(model,"Cargo")
        _view = (model.transform*Library.vector(row.anchors.Cargo)).lerp(stage,.5)+Vector3.UP*(_size.y*.46+.23)
        if site_id==1480 and d.job.get("handmade",false):
            model.position.z -= Porter.SETBACK
            porter = Porter.new(self)
            Porter.lamp(self,Vector3(2.6,2.9,-2.7),1.1)
        elif not inbound and not _hooked:
            greeters = Greeters.new(self,0,false)
            greeters.side = -signf((model.basis*preload("res://play/station_view.gd").LOADING[site_id-1480]).x)
            greeters.kerb = _rig.width*.5
            greeters.tail = _rig.rear
    elif _places and _places.accepts(model,rig.id):
        _landmark(stage)
    else:
        _loading_yard(stage)
    if not _slot:
        return false
    if inbound and _kind=="fitted" and site_id==1271 and rig.id==210:
        reception=Reception.new()
        reception.install(model,_db,_side)
        if d.job.get("handmade",false):
            porter = Porter.new(self)
            Porter.lamp(model,Vector3(.4,3.5,2.1),1.9)
    if inbound and d.job.twist=="colt":
        pony=Pony.new()
        _slot.add_child(pony)
        pony.mount(rig.wildlife)
        pony.hide()
    if inbound and site_id==1304 and d.job.twist=="stars":
        nightfall=Asterism.new()
        nightfall.open(self)
    if inbound and site_id==1314 and d.job.twist=="roost":
        fledgling=Hatchling.new()
        fledgling.lay(item)
        fledgling.garden(model,_db)
        _lamp(model.transform*Vector3(5.067,6.231,10.48),Color("ffdfad"),7.626)
    if inbound and site_id==1313 and d.job.twist=="premiere":
        orbit=Orbit.new()
        orbit.open(self)
    if inbound and site_id==1306 and d.job.twist=="kettle":
        matinee=Matinee.new()
        matinee.rig(self)
    if inbound and d.job.key==55:
        final_pad=LaunchPad.new()
        final_pad.install(model,_db,d.job.npc)
    # The actual load is touched only by sample, even at a remote receiver.
    _bind = true
    return true

## The lighthouse overlooks an inlet cut into the finish apron.
func harbour(earth)->void:
    beacon=Beacon.new()
    add_child(beacon)
    beacon.rig(self,earth)

## Lateral sign in the driver's view. Screen right is local -X on the road.
func side() -> float:
    return _side

func focus() -> Vector3:
    return global_transform*_view

func blocks_road() -> bool:
    return _kind=="station" and _rig.vehicle_id==20

func occludes_chase() -> bool:
    return _kind in ["station","recovery"] and not blocks_road()

func _berth_center() -> Vector3:
    if _rig.is_ancestor_of(item):
        var host := item.get_parent() as Node3D
        return Motion.transform_in_asset(_rig,host)*(_rig.cargo_home*_base)
    # A departure may be running as the arrival stop is placed.
    var rack := _rig.bed.find_child("Mount_Deck",true,false) as Node3D
    if rack:
        return Motion.position_in_asset(_rig,rack)
    return Vector3(0,.8,_rig.body_center)

func _slice_z(stage: Vector3) -> float:
    if _rig.carrier_id==86:
        return _rig.rear-4.11
    if _rear:
        return _rig.rear-_size.length()*.52-1.41
    return stage.z

# Rotate the service opening to face the road and align its center with
# the payload. The whole building stays on the verge, even for a wide load.
func _frontage(wall: Basis, edge: float, local: Vector3, z: float) -> void:
    var bounds := Transform3D(wall,Vector3.ZERO)*AABB(Library.vector(_row.minimum),Library.vector(_row.size))
    var nearest := bounds.end.x if _side>0. else -bounds.position.x
    var depth := edge+nearest
    var offset_z := z-(wall*local).z
    model.transform = Transform3D(wall,Vector3(-_side*depth,0.,offset_z))
    if _bays:
        return
    # Bed the building into the shoulder. No new surface extends across the route.
    var seat := model.position+bounds.get_center()
    seat.y = -.27
    var span := Vector3(bounds.size.x+.34,.536,bounds.size.z+.34)
    Carpentry.new().paving(self,seat,span,Color(STONES[_drive.job.zone]))

func _landmark(stage: Vector3) -> void:
    _kind = "fitted"
    var entry: Array = AISLE.get(site_id,[0,.26])
    var opening := Basis(Vector3.UP,(_side-float(entry[0]))*PI*.5)
    var face := str(_row.receive.slot)
    _slot = Bays.marker(model,face)
    var p := Library.vector(_row.anchors[face])
    _raised = float(entry[1])
    if site_id==1316:
        p.y += 1.63
        Motion.pose(model,_row,"Lift",1.63)
    # The conservatory's sealed glazed section is reached from the arcade.
    var entry_point := Vector3.ZERO if site_id==1315 else p
    var room := maxf(_edge,(_rig.width+_size.length())*.5+.97)
    # The posts and drifts on these road pieces extend past the lane.
    # Leave a strip of level ground for the two people at the opening.
    if _drive.route.base==630:
        room=maxf(room,4.89*_drive.route.span+.46)
    elif _drive.route.base==629:
        room=maxf(room,3.86*_drive.route.span+.54)
    _frontage(opening,room,entry_point,_slice_z(stage))
    _aisle = room
    var dest := model.transform*p
    _view = stage.lerp(dest,.5)+Vector3.UP*(_size.y*.47+.21)
    if not (inbound and (site_id==1271 and _rig.id==210 or _drive.job.key==55)):
        # On the pavement, one each side of the opening.
        _hosts(Vector3(-_side*(room-.2),.0,dest.z),Vector3(.5,0.,_size.z+2.*Greeters.ROOM+.4))
        Porter.lamp(self,Vector3(-_side*(room-1.7),3.1,dest.z-.6),.9)
    if site_id==1315:
        _open_sash()
    if site_id==1294:
        _gate = "Gallery"
    elif site_id==1301:
        _gate = "Vestibule"
    if site_id in [1271,1294,1301,1315]:
        _lamp(dest+Vector3(0,_size.y+1.17,0),Color("ffe1b6"),2.9+_size.y)

func _hosts(at: Vector3, span: Vector3) -> void:
    greeters = Greeters.new(self,int(_drive.job.key),true,int(_drive.job.zone),int(_drive.job.npc),inbound)
    greeters.side = _side
    greeters.deck = at
    greeters.span = span
    greeters.kerb = _rig.width*.5

func _loading_yard(stage: Vector3) -> void:
    var yaw := Basis(Vector3.UP,_side*PI*.5)
    var z := _slice_z(stage)
    var opening := Vector3.ZERO
    if _row.anchors.has("Entry"):
        opening = Library.vector(_row.anchors.Entry)
        _gate = "Entry"
    var bay := Vector3(maxf(1.68,_size.x+.52),.0,maxf(1.48,_size.z+.57))
    var height := clampf(stage.y*.64,.247,.72)
    var turn := Basis.IDENTITY
    var pen := _rig.carrier_id==86
    if _rig.is_ancestor_of(item) and not pen and _rig.id!=1150:
        turn = (Motion.transform_in_asset(_rig,item.get_parent())*_rig.cargo_home).basis
        var flat := Transform3D(turn,Vector3.ZERO)*AABB(Vector3.ZERO,_size)
        bay.x = maxf(1.71,flat.size.x+.55)
        bay.z = maxf(1.63,flat.size.z+.53)
    if _bays:
        # An alternative vehicle can be wider than the authored counter.
        # Keep the source in view and stage at a free-standing work table.
        opening = Vector3.ZERO
        _gate = ""
    elif _row.has("berths"):
        var lane := ""
        var depth := INF
        for key: String in _row.berths:
            var key_slot: String = _row.berths[key].stage
            var center := Library.vector(_row.anchors[key_slot])
            if absf(center.x)<depth:
                lane = key
                depth = absf(center.x)
        if lane:
            _gate = lane
            opening = Library.vector(_row.anchors[_row.berths[lane].stage])
    if pen:
        bay = Vector3(3.68,0.,4.18)
        height = .004
        turn = Basis(Vector3.UP,-_side*PI*.5)
    elif _rig.id==1150:
        _kind = "garage"
        bay = Vector3(3.51,0.,5.24)
        height = .003
        z = -10.47
    else:
        _kind = "yard"
    if pen:
        _kind = "pasture"
    if _kind=="yard":
        bay.z += 2.*Greeters.ROOM
    var x := _edge+.5*bay.x+.389
    var edge := x+.5*bay.x+1.33
    _frontage(yaw,edge,opening,z)
    var pad := Node3D.new()
    pad.name = "Yard"
    add_child(pad)
    pad.position = Vector3(-_side*x,0.,z)
    _slot = Node3D.new()
    _slot.name = "Mount_Transfer"
    pad.add_child(_slot)
    _slot.transform = Transform3D(turn,Vector3.UP*height)
    _unloaded = Transform3D(Basis.IDENTITY,-_base+Vector3.UP*.0009)
    if _kind=="garage":
        Carpentry.new().parking(pad,bay)
    elif pen:
        _paddock(pad,bay)
    else:
        _apron(pad,bay,height)
        _hosts(pad.position+Vector3.UP*height,bay)
    _contact(pad,bay,height)
    _view = stage.lerp(pad.position+Vector3.UP*height,.5)+Vector3.UP*(_size.y*.46+.43)

func _lamp(at: Vector3,tint: Color,radius: float) -> void:
    var lamp := OmniLight3D.new()
    lamp.position = at
    lamp.light_color = tint
    lamp.light_energy = 1.11
    lamp.omni_range = radius
    add_child(lamp)

func _paddock(pad: Node3D,span: Vector3) -> void:
    var bed:=Yard.slab(pad,"Straw",Vector3(0,-.12,0),Vector3(span.x,.248,span.z),Color("d4b560"))
    bed.mesh.material.albedo_texture=preload("res://materials/prints/Cut_straw.png")
    bed.mesh.material.uv1_scale=Vector3(2.8,3.1,1.)
    Carpentry.new().corral(pad,span,_side)

func _apron(pad: Node3D,span: Vector3,h: float) -> void:
    Carpentry.new().stage(pad,span,h,Color(COLOR[int(_drive.job.zone)]))
    if _drive.job.night:
        _lamp(pad.position+Vector3(-_side*1.37,2.41,1.02),Color("ffcc91"),5.5)
    # The shoulder lies just over a tenth below the carriageway. Leave
    # this patch on the ground when a heavy delivery rocks the planks.
    var under:=Contact.footprint(Vector2(span.x+.82,span.z+1.42),.54)
    under.position=pad.position-Vector3.UP*.088
    add_child(under)

func _contact(pad:Node3D,span:Vector3,h:float) -> void:
    var base:=_slot.transform*AABB(Vector3.ZERO,_size)
    _shade=Contact.footprint(Vector2(minf(span.x-.08,base.size.x*1.45),minf(span.z,base.size.z*1.39)),.47)
    _shade.name="FreightShadow"
    _shade.position.y=h+.008
    _shade.hide()
    pad.add_child(_shade)

## The load can still be displayed at a different stop when this one is
## constructed. Capture only after the caller has parked at this stop.
func _prepare() -> bool:
    if not _bind or _rig.cargo!=item or not _rig.is_ancestor_of(item):
        return false
    _rig.global_transform = _drive.frame
    _rig.roll(_drive.trip,0.,_drive.time)
    _rig.pose(Vector2.ZERO,Vector2.ZERO,_drive.time,0.)
    item.transform = _rig.cargo_home
    _bed = item.get_parent() as Node3D
    _home = item.transform
    # The springs may still be squashing the body a hair.
    _aboard = (global_transform.affine_inverse()*item.global_transform).orthonormalized()
    if _kind=="fitted":
        # Ask the landmark fitter for its real pose. Nothing gets cloned.
        if _places.receive(model,_rig.id,item)!=item:
            return false
        _unloaded = item.transform
        _attach(_bed,_home)
    elif _kind=="recovery":
        _unloaded = Transform3D(Basis(Vector3.UP,PI),Vector3.UP*.002)
    _shelf = global_transform.affine_inverse()*_slot.global_transform*_unloaded
    if porter:
        porter.home = _aboard
        porter.shelf = _shelf
        porter.stage = model.transform
        porter.ground = float(_row.anchors.get("Dance",[0,0,0])[1])
    if greeters:
        var flat := _shelf*AABB(_base-Vector3(_size.x,0,_size.z)*.5,_size)
        greeters.arm = (flat.size.z if greeters.host else flat.size.x)*.5
        greeters.light = _size.y<2.1 and _size.x*_size.z<4.
        if greeters.host and _kind in ["yard","fitted"] and not _rear and not _hooked:
            toss = Toss.new(greeters,_slot.get_parent() if _kind=="yard" else null)
            toss.open_corner = _kind=="yard" and not greeters.launch and _size.y>1.32
            toss.heavy = not greeters.light or flat.size.z>=2.3 or _rig.carrier_id in TALL
            if _rig.carrier_id in TALL: toss.clear = 1.94
            toss.a = _aboard*_base
            toss.b = _shelf*_base
            toss.rest = toss.b
            toss.truck = _aboard.basis
            toss.stand = _shelf.basis
            toss.half = flat.size.x*.5
            toss.near = flat.size.z*.5
            if _kind=="fitted":
                # Caught on the pavement in front of the opening, then in along the clear way.
                toss.set_path(_way_in)
                toss.b = _transfer(SILL)*_base
                toss.stand = _transfer(SILL).basis
                toss.rest = Vector3(greeters.deck.x,0.,toss.b.z)
                greeters.deck.z = toss.b.z
                greeters.span.z = flat.size.z+1.8
    _at_stop = true
    return true

## Base of the load, from in front of the opening to its place inside.
func _way_in(u: float) -> Transform3D:
    var pose := _transfer(lerpf(SILL,1.,u))
    return Transform3D(pose.basis,pose*_base)

func _greet(q: float, till := 0.) -> void:
    if greeters:
        var base := global_transform.affine_inverse()*item.global_transform*_base
        greeters.pose(base,_size.y,q,till,joy)

func _attach(host: Node3D, pose: Transform3D) -> void:
    if item.get_parent()!=host:
        item.reparent(host,false)
    item.transform = pose

## Sampling is absolute. Completing immediately and advancing frame by
## frame both leave a single copy of the cargo at the correct mount.
func sample(fraction: float) -> void:
    if _complete or not is_finite(fraction) or not _bind:
        return
    if not _at_stop and not _prepare():
        push_error("Dock requires a single cargo instance on a parked rig")
        return
    var t := clampf(fraction,0.,1.)
    var q := t if inbound else 1.-t
    if porter:
        var pose := porter.inside(t*Porter.DROP,_side) if inbound else porter.out(t*Porter.PICKUP)
        if q<=0.: _attach(_bed,_home)
        elif q>=1.: _attach(_slot,_unloaded)
        else: _attach(self,pose)
    elif toss:
        _seconds = t*length()
        _doors(q)
        var pose := toss.inside(_seconds) if inbound else toss.out(_seconds)
        if (t<=0. or _seconds<Toss.POP) if inbound else _seconds>=toss.land(): _attach(_bed,_home)
        elif q>=1.: _attach(_slot,_unloaded)
        else: _attach(self,Transform3D(pose.basis,pose.origin-pose.basis*_base))
    elif _kind=="station":
        _station(q)
    elif _kind=="recovery":
        _recovery(q)
    else:
        _doors(q)
        if q<=0.:
            _attach(_bed,_home)
        elif q>=1.:
            _attach(_slot,_unloaded)
        elif _kind=="pasture":
            _livestock(q)
        elif _kind=="garage":
            _tow_unload(q)
        else:
            _attach(self,_transfer(q))
        if _kind=="pasture" and (q<=0. or q>=1.):
            Motion.reset(item)
    if _shade:
        var p:Vector3=_slot.get_parent().to_local(item.global_transform*_base)
        var away:=Vector2(p.x,p.z).length()
        var contact:=(1.-smoothstep(.08,1.36,p.y-_slot.position.y))*(1.-smoothstep(.09,.75,away))
        _shade.visible=contact>.005
        if _shade.visible:_shade.material_override.set_shader_parameter("strength",.53*contact)
    _secure(q)
    if not toss: _greet(q)
    _posed = item.transform
    if pony:pony.reunion(item,q,.0)
    if reception:reception.pose(t,.0,.77)
    if _rig.id==1021:
        _rig.wildlife.sleep_cycle(item,t*.684)
    if _rig.id==303:
        for i in _rig.fish.size():
            _rig.wildlife.tank_pose(_rig.fish[i],9.*sin(t*TAU+i),t*2.19+.33*i)

func complete() -> void:
    if _complete or not _bind:
        return
    sample(1.)
    if not _at_stop:
        return
    item.transform = _posed
    _rig.global_transform = _drive.frame
    if inbound:
        fish.assign(_rig.fish)
        _rig.unbind()
    else:
        _attach(_bed,_home)
        _rig.roll(_drive.trip,0.,_drive.time)
    _complete = true
    if porter and not inbound: porter.hero.hide()
    if greeters and not inbound: greeters.leave()
    if final_pad: final_pad.arm_stage(item)

func platform_robot() -> bool:
    return site_id==1311 and _kind=="fitted" and _rig.id==352

# Turn on the spot to see the van below. Keep the feet on the platform
# and sample from rest so skipping the delivery gives the same salute.
func _wave(time:float) -> void:
    var turn:=smoothstep(.12,.87,time)
    var pose:=_unloaded.basis*Basis(Vector3.UP,-1.28*turn)
    item.transform=Transform3D(pose,_unloaded*_base-pose*_base)
    var glance:=smoothstep(.0,.47,time)
    var wave:=smoothstep(.64,1.01,time)*(1.-smoothstep(3.04,3.57,time))
    Motion.pose(item,_rig.item,"Head",-49.*glance+32.*turn+4.*sin(2.7*time)*wave)
    Motion.pose(item,_rig.item,"Arm_R",(-46.-17.*cos(8.62*(time-1.01)))*wave if joy==3 else -15.*wave)

# The drive-in gives each rider eight seconds. The motor slows before
# reversing and parks the bull looking out at the next rider.
func _rodeo(time:float) -> void:
    var t:=clampf(time,.0,8.)
    var strength:=joy/3.
    var start:=smoothstep(.0,1.28,t)
    var running:=smoothstep(.0,.66,t)*(1.-smoothstep(6.97,8.,t))
    var sweep:=smoothstep(1.61,3.38,t)-smoothstep(3.72,6.6,t)
    var buck:=sin(5.3*t+.19*t*t)+.22*sin(10.6*t+.38*t*t)
    Motion.pose(item,_rig.item,"Turntable",201.*start-186.*strength*sweep+12.*running*sin(3.1*t))
    Motion.pose(item,_rig.item,"Bull",17.*strength*running*buck)

# The chime recording has a short lead-in before the hammer strikes.
const CHIME_AT:=.34
func _ring(time:float) -> void:
    var t:=minf(time,6.)
    var strength:=(joy+1.)*.25*smoothstep(.0,.43,t)*(1.-smoothstep(4.,6.,t))
    var strike:=t-(CHIME_AT+.16)
    var swing:=strength*exp(-.72*maxf(.0,strike))
    Motion.pose(item,_rig.item,"Bell",20.*swing*cos(3.1*strike))
    Motion.pose(item,_rig.item,"Clapper",-24.*swing*cos(4.14*strike))

func settled(time:float,comfort:float) ->void:
    if not _complete or not inbound:return
    if beacon:beacon.pose(self,time,comfort)
    if fledgling:fledgling.hatch(self,time,comfort)
    if orbit:orbit.lights(self,time,comfort)
    if matinee:matinee.showtime(self,time)
    if nightfall:nightfall.develop(self,time,comfort)
    if porter: porter.settle(time,joy)
    if toss: toss.settle(time,joy)
    else: _greet(1.,time)
    if platform_robot():
        _wave(time)
    elif _rig.id==376:
        _rodeo(time)
    elif _rig.id==381:
        _ring(time)
    elif reception:
        reception.pose(1.,time,comfort)
    elif _rig.id==1021:
        _rig.wildlife.sleep_cycle(item,.684+time*.245)
    elif fish:
        for i in fish.size():
            _rig.wildlife.tank_pose(fish[i],9.*sin(time*1.83+i),2.19+.33*i+time*.863)
    elif pony:pony.reunion(item,1.,time)
    elif _kind=="pasture":
        _rig.wildlife.cycle(item,time*.18)

## Seconds the hand-off takes, once the truck has parked.
func length() -> float:
    if porter: return Porter.DROP if inbound else Porter.PICKUP
    if toss: return toss.length(inbound)
    return 0.

## Weight, laid over the sampled pose: the load leans away from every push and
## squashes when it stops dead, and the truck sinks and rocks on its springs.
func _weigh(dt: float) -> void:
    if _complete or not _at_stop or (_kind in ["station","recovery","pasture","garage"] and not porter) or dt<=0.: return
    dt = minf(dt,.05)
    var aboard := item.get_parent()==_bed
    item.transform = _posed
    var at := global_transform.affine_inverse()*item.global_transform*_base
    if not _was.is_finite():
        _was = at
    var speed := (at-_was)/dt
    if speed.length()>14.: speed = _going # a cut in the picture, not a push
    var push := (speed-_going)/dt
    _was = at
    # Hitting the truck or the deck: a hard stop on the way down.
    if _going.y<-.9 and speed.y>_going.y*.35:
        thump = clampf(-_going.y*.3,.3,1.)
        thump_low = aboard or at.y<(_shelf*_base).y+.3
        _squash_rate += 2.6*thump
        if aboard:
            _sag_rate -= 1.35*thump
            _rig.flex_rate -= 2.2*thump
    _going = _going.lerp(speed,1.-exp(-dt*30.))
    var goal := Vector2(clampf(push.x*.006,-.16,.16),clampf(push.z*.006,-.16,.16))
    _tip_rate += ((goal-_tip)*170.-_tip_rate*9.)*dt
    _tip += _tip_rate*dt
    _squash_rate += (-_squash*420.-_squash_rate*15.)*dt
    _squash = clampf(_squash+_squash_rate*dt,-.10,.16)
    # Before it bucks the load off, the truck sinks right down.
    var crouch := -.15*smoothstep(.06,.30,_seconds) if toss and inbound and aboard else 0.
    _sag_rate += ((crouch-_sag)*210.-_sag_rate*10.)*dt
    _sag = clampf(_sag+_sag_rate*dt,-.17,.13)
    _rig.roll(_drive.trip,0.,_drive.time,_sag+.004*sin(_drive.time*47.),-_sag*.42,-_sag*.16*_side)
    if aboard and inbound: return
    var turn := Basis(Vector3.BACK,_tip.x)*Basis(Vector3.RIGHT,-_tip.y)*Basis.from_scale(Vector3(1.+_squash*.5,1.-_squash,1.+_squash*.5))
    var host := (global_transform.affine_inverse()*(item.get_parent() as Node3D).global_transform).basis
    var local := host.inverse()*turn*host
    var foot := _posed*_base
    item.transform = Transform3D(local*_posed.basis,foot-local*_posed.basis*_base)

## People move with presented time. Their marks on the floor stay absolute.
func animate(dt: float) -> void:
    _weigh(dt)
    if greeters: greeters.advance(dt)
    if porter and porter.hero.visible: porter.animate(dt,item)
    if reception: reception.advance(dt)
    if orbit:orbit.advance(dt)
    if nightfall:nightfall.astronomer.advance(dt)

func _secure(q: float) -> void:
    var aboard := q<.081
    if _rig.batten:
        _rig.batten.visible = aboard
    if _rig.tilt_carriage and not (_kind=="station" and _hooked):
        for bar in _rig.tilt_carriage.get_children():
            if bar is MeshInstance3D:
                bar.visible = aboard
    if _rig.item.get("travel_part")=="Harness":
        Fit.set_stowed(item,["Harness"],not aboard)
    var transport: Dictionary = _rig.item.get("transport",{}).get(str(_rig.carrier_id),{})
    if transport:
        Fit.set_stowed(item,transport.stow,q<.21)

func _station(q: float) -> void:
    # The carrier may itself move. The same logic runs on the interactive
    # inspection scene, including stepping into the pallet and lowering a hook.
    var prep := .22 if site_id not in [1482,1485,1488,1490] else .0
    var u := clampf((1.-q-prep)/(1.-prep),0.,1.)
    if _bays.handoff(model,_rig,u,true,_rig.vehicle_id)!=item:
        push_error("The station could not reach the truck berth")
        return
    if prep>0. and 1.-q<prep:
        var display := 1.-smoothstep(0.,prep,1.-q)
        if site_id in [1480,1500]:
            display *= .5
        _bays.operate(model,display)

func _doors(q: float) -> void:
    var leaf := smoothstep(.006,.126,q)*(1.-smoothstep(.791,.994,q))
    var carrier := _rig.carrier_id
    var deck: Dictionary = _db.assets[carrier]
    if carrier in CLOSED or carrier==86:
        for key in ["Door_L","Door_R","ColdDoor_L","ColdDoor_R","Gate_L","Gate_R","RollerDoor","Ramp","Tailgate"]:
            if deck.get("motion",{}).has(key):
                var limits: Array = deck.motion[key].range
                var turn := float(limits[0]) if float(limits[0])!=0. else float(limits[1])
                Motion.pose(_rig.bed,deck,key,leaf*turn)
    if _gate:
        Gates.aperture(model,_row,_gate,smoothstep(.019,.314,q))
    if _places:
        # Park moving receivers during transfer. Lift and rotate only after
        # the payload is seated, so the item always follows its own socket.
        if site_id==1316:
            Motion.pose(model,_row,"Lift",1.63+1.72*smoothstep(.936,1.,q))
        elif site_id==1303:
            Motion.pose(model,_row,"Skip",.92*smoothstep(.936,1.,q))
        elif site_id==1290:
            Motion.pose(model,_row,"Cradle",.86*smoothstep(.936,1.,q))
        elif site_id==1271:
            Motion.pose(model,_row,"Platter",_side*24.*smoothstep(.936,1.,q))
        elif site_id==1315:
            if _glass:
                _glass.position.z = 2.48*smoothstep(.091,.413,q)

func _transfer(q: float) -> Transform3D:
    # First clear the truck at its own orientation. A closed van backs the
    # cargo through the doors before turning it toward the counter.
    var a := _aboard*_base
    var b := _shelf*_base
    var lift := .75
    if _rig.carrier_id in TALL:
        lift = 1.94
    if _rig.carrier_id in [20,87,90]:
        lift = .55
    if _hooked:
        lift = .0
    var high := maxf(a.y+lift,b.y+.42)
    if _kind=="fitted":
        high = maxf(high,b.y+_raised)
    var off := a
    var exit := .19
    if _rear:
        exit = .386
        off.y += .024
        off.z = _slice_z(a)
        off.y = lerpf(off.y,high,smoothstep(.293,exit,q))
        off.z = lerpf(a.z,off.z,smoothstep(.132,.317,q))
        off.y = lerpf(a.y,off.y,smoothstep(.122,.141,q))
    elif _hooked:
        # Stay below the hook until the sling has slipped free.
        off.y -= minf(.194,a.y*.51)*smoothstep(.017,.149,q)
    else:
        off.y = lerpf(a.y,high,smoothstep(.064,exit,q))
        if _rig.carrier_id==6:
            # Roll the long load off the headboard before its near edge
            # reaches the lip of this cab's overhanging roof.
            off.z -= .194*smoothstep(.035,.102,q)
    var ahead := _shelf.basis
    var turn := _aboard.basis.slerp(ahead,smoothstep(exit+.048,.568,q))
    if _kind=="yard":
        var across := smoothstep(exit,.827,q)
        var here := off.lerp(b,across)
        if _hooked:
            off.y = lerpf(off.y,high,smoothstep(.43,.596,q))
        here.y = lerpf(off.y,b.y,smoothstep(.823,.962,q))
        return Transform3D(turn,here-turn*_base)
    # A clear landing in front of the opening lets the load turn and
    # change elevation before entering a low portal.
    var threshold := b
    var shoulder := _rig.width*.5
    var radius := Vector2(_size.x,_size.z).length()*.5
    threshold.x = -_side*maxf(shoulder+radius+.126,_aisle-radius-.18)
    threshold.y += _raised
    var end := b+Vector3.UP*_raised
    if site_id in [1271,1301]:
        # Carry the cake under the low festoon. The igloo handle projects
        # 49 mm toward the aisle, so offset the snow globe at the jamb.
        threshold.y = 1.031 if site_id==1271 else .746
        if site_id==1301:
            threshold += model.basis.x*.063
    if site_id==1315:
        threshold.z = model.position.z
    var reach := smoothstep(exit,.481,q)
    var point := off.lerp(threshold,reach)
    # Keep the underside high until the inboard corner has cleared
    # the side rail. This also clears tall stanchions on the logging rig.
    var lower := .449 if _rear else .426
    point.y = lerpf(off.y,threshold.y,smoothstep(lower,.534,q))
    var handover := .897
    if site_id in [1271,1301,1315]:
        var way := Vector3(0.,0.,1.83)
        if site_id==1301:
            way = Vector3(.063,0.,3.85)
        elif site_id==1315:
            way = Vector3.ZERO
        var vestibule := model.transform*way
        vestibule.y = threshold.y
        point = point.lerp(vestibule,smoothstep(.476,.681,q))
        point.y = lerpf(point.y,end.y,smoothstep(.679,.732,q))
        point = point.lerp(end,smoothstep(.727,handover,q))
    else:
        point = point.lerp(end,smoothstep(.475,handover,q))
    point.y = lerpf(point.y,b.y,smoothstep(handover,.936,q))
    if q>=.936:
        return global_transform.affine_inverse()*_slot.global_transform*_unloaded
    return Transform3D(turn,point-turn*_base)

func _livestock(q: float) -> void:
    var ramp := _rig.bed.find_child("Ramp",true,false) as Node3D
    var hinge := to_local(ramp.global_position)
    var a := _aboard.origin
    var b := _shelf.origin
    # Back down the ramp before turning toward the corral. Use the animal's
    # own stride length so the walk can be scrubbed in either direction.
    var z := lerpf(a.z,b.z,smoothstep(ROLL_IN,.617,q))
    # Follow the hinge and toe with the animal's wheelbase measured
    # at the hooves. Each hoof pair clears the ramp before the next.
    var front := float(_rig.item.pivots.Ankle_Front_L[2])
    var back := float(_rig.item.pivots.Ankle_Back_L[2])
    var front_y := _ramp(z+front-hinge.z,a.y,b.y)
    var back_y := _ramp(z+back-hinge.z,a.y,b.y)
    var tilt := atan((front_y-back_y)/(front-back))
    var y := lerpf(back_y,front_y,-back/(front-back))
    var across := smoothstep(.659,.936,q)
    var point := Vector3(lerpf(a.x,b.x,across),y,z)
    var swing := _aboard.basis.slerp(_shelf.basis,smoothstep(.553,.729,q))
    swing *= Basis(Vector3.RIGHT,-tilt)
    _attach(self,Transform3D(swing,point))
    _rig.wildlife.walk(item,z-a.z+absf(point.x-a.x))

func _ramp(z: float, deck: float, ground: float) -> float:
    var slope := tan(deg_to_rad(16.5))
    var board := deck+.129+slope*minf(0.,z+.144)
    var top := lerpf(deck,board,1.-smoothstep(.126,.516,z))
    return lerpf(ground,top,smoothstep(-2.391,-2.081,z))

func _recovery(q: float) -> void:
    # Lower the flatbed, then roll the broken car nose first. Both axle
    # contacts are sampled on the ramp so it cannot pivot through the road.
    var tilt := smoothstep(.881,1.,q)
    _bays.operate(model,tilt)
    if q<=.0:
        _attach(_bed,_home)
        _rig.fleet.drive(item,0.,0.,0.)
        return
    if q>=.881:
        _attach(_slot,_unloaded)
        _rig.fleet.drive(item,_shelf.origin.z-_aboard.origin.z,0.,0.)
        return
    var slide := smoothstep(.033,.874,q)
    var a := Library.vector(_rig.item.pivots.Wheel_L1)
    var b := Library.vector(_rig.item.pivots.Wheel_L2)
    var origin := _aboard.origin.lerp(_shelf.origin,slide)
    var z := origin.z+b.z
    var y := _wheel_y(z)
    var front := _wheel_y(origin.z+a.z)
    front += ((_aboard*Vector3(0,a.y,a.z)).y-a.y)*(1.-smoothstep(.213,.326,q))
    var alpha := -asin(clampf((front-y)/(a.z-b.z),-.69,.69))
    var basis_car := Basis(Vector3.RIGHT,alpha)
    origin.y = y+b.y-(basis_car*Vector3(0,b.y,b.z)).y
    origin.z = lerpf(origin.z,_aboard.origin.z,1.-smoothstep(0.,.08,q))
    _attach(self,Transform3D(basis_car,origin))
    _rig.fleet.drive(item,origin.z-_aboard.origin.z,0.,0.)

func _wheel_y(z: float) -> float:
    return .632*smoothstep(7.65,8.97,-z)

func _tow_unload(q: float) -> void:
    var a := _aboard.origin
    var b := _shelf.origin
    var u := smoothstep(.018,.916,q)
    var axis := _aboard.basis.slerp(Basis.IDENTITY,smoothstep(.198,.316,q))
    var slip := lerpf(.0,_side*.592,smoothstep(.23,.534,q))*(1.-smoothstep(.54,.84,q))
    axis = Basis(Vector3.UP,slip)*axis
    var pos := a.lerp(b,u)
    pos.x = lerpf(a.x,b.x,smoothstep(.237,.834,q))
    var tire := Library.vector(_rig.item.pivots.Wheel_L2)
    pos.y = tire.y-(axis*Vector3(0,tire.y,tire.z)).y+b.y*smoothstep(.46,.81,q)
    _attach(self,Transform3D(axis,pos))
    _rig.fleet.drive(item,-a.distance_to(b)*u,-sin(q*TAU)*.27,q)


## The east palm house has a continuous glass wall. Split its inner pane
## at the two existing mullions and slide the center sash along the wall.
## All buffers here are local copies. Other conservatories stay closed.
func _open_sash() -> void:
    var face := model.find_child("Hull",true,false) as MeshInstance3D
    if not face:
        return
    var source := face.mesh
    var fixed := ArrayMesh.new()
    var slider := ArrayMesh.new()
    for i in source.get_surface_count():
        var buffer := source.surface_get_arrays(i)
        var material := source.surface_get_material(i)
        var vertices: PackedVector3Array = buffer[Mesh.ARRAY_VERTEX]
        var indices: PackedInt32Array = buffer[Mesh.ARRAY_INDEX]
        var other := PackedInt32Array()
        var window := PackedInt32Array()
        var glazed := material.resource_name.contains("glazing")
        for j in range(0,indices.size(),3):
            var a := vertices[indices[j]]
            var b := vertices[indices[j+1]]
            var c := vertices[indices[j+2]]
            var lo := a.min(b).min(c)
            var hi := a.max(b).max(c)
            var inside := lo.x>3.014 and hi.x<3.184 and lo.y>.88 and hi.y<4.898
            var rail := maxf(absf(lo.z),absf(hi.z))<.093
            if inside and ((glazed and lo.z>-4.933 and hi.z<4.933) or rail):
                window.append_array(indices.slice(j,j+3))
            else:
                other.append_array(indices.slice(j,j+3))
        if not other.is_empty():
            _surface(fixed,buffer,other,material)
        if window.is_empty():
            continue
        if not glazed:
            _surface(slider,buffer,window,material)
            continue
        # The other two panes remain fixed on either side of the new sash.
        for side_index in [-1,0,1]:
            var pane := vertices.duplicate()
            var half := 1.231
            var factor := (4.907-half)/(2.*4.907) if side_index else half/4.907
            for k in window:
                pane[k].x = vertices[k].x-(.123 if not side_index else .0)
                pane[k].z = vertices[k].z*factor+side_index*(4.907+half)*.5
            buffer[Mesh.ARRAY_VERTEX] = pane
            _surface(fixed if side_index else slider,buffer,window,material)
    if not slider.get_surface_count():
        return
    face.mesh = fixed
    var movable := MeshInstance3D.new()
    movable.name = "ReceivingWindow"
    movable.mesh = slider
    face.add_child(movable)
    _glass = movable

func _surface(target: ArrayMesh,buffer: Array,faces: PackedInt32Array,material: Material) -> void:
    buffer[Mesh.ARRAY_INDEX] = faces
    target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buffer)
    target.surface_set_material(target.get_surface_count()-1,material)
