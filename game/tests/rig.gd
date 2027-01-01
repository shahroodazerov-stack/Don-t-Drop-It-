extends SceneTree
const Rig := preload("res://play/rig.gd")
const Depot := preload("res://play/depot.gd")
const Orders := preload("res://play/dispatch.gd")
const Library := preload("res://inspection/library.gd")
var errors := 0
var count := 0
var high := 0.
var db: Library
var depot: Depot
var board: Orders

func expect(ok: bool, what: String) -> void:
    if not ok:
        push_error(what)
        errors += 1

func _init() -> void: call_deferred("run")

func check_lenses() -> void:
    # Verify the centres against both sides of the imported mesh. A material
    # can change intensity even if the model has no bulbs or they sit in air.
    for id in Rig.TAIL_HOUSING:
        var rig:=Rig.new()
        rig.db=db
        rig.vehicle_id=id
        rig.vehicle=db.instance(id)
        rig.add_child(rig.vehicle)
        rig._lights()
        var hull:MeshInstance3D=rig.vehicle.find_child("Hull",true,false)
        expect(rig.brake_lights.size()==2,"paired lamps on %d"%id)
        for lamp in rig.brake_lights:
            var centre:=lamp.position
            var unit:float=Rig.TAIL_HOUSING[id].w
            var left:=false
            var right:=false
            for i in hull.mesh.get_surface_count():
                var surface:=hull.mesh.surface_get_arrays(i)
                for vertex:Vector3 in surface[Mesh.ARRAY_VERTEX]:
                    var offset:Vector3=(hull.transform*vertex-centre)/unit
                    if absf(offset.z)>.004 or absf(offset.y)>.055:continue
                    if absf(absf(offset.x)-.0695)>.006:continue
                    if offset.x<0.:left=true
                    else:right=true
            expect(left and right,"bulb misses lens on %d at %s"%[id,centre])
        rig.free()

func inspect(job: Dictionary, tune: Dictionary, who := true) -> void:
    var rig := Rig.new()
    root.add_child(rig)
    var label := "%d %s %d/%d" % [job.key,job.title,tune.truck,tune.carrier]
    var loaded := rig.build(depot,tune,int(job.cargo),who)
    expect(loaded and is_instance_valid(rig.cargo),label+" mount failed")
    if loaded:
        if tune.truck in [1,23] or Rig.TAIL_HOUSING.has(tune.truck):
            expect(rig.brake_lights.size()==2,label+" rear lights fitted")
        rig.night(true)
        for lamp in rig.brake_lights:expect(lamp.visible,label+" running lights")
        rig.brake(false)
        var tail:=rig.brake_glow.emission_energy_multiplier
        rig.brake(true)
        expect(tail>.0 and rig.brake_glow.emission_energy_multiplier>tail,label+" brake at night")
        rig.brake(false)
        expect(rig.brake_glow.emission_energy_multiplier==tail,label+" release at night")
        rig.night(false)
        for lamp in rig.brake_lights:expect(not lamp.visible,label+" running lights off")
        expect(rig.brake_glow.emission_energy_multiplier==.0,label+" daylight")
        rig.brake(true)
        expect(rig.brake_glow.emission_energy_multiplier>tail,label+" brake by day")
        rig.brake(false)
        preload("res://play/vehicle_shade.gd").fit(rig.vehicle,rig.cargo)
        var shades:=rig.vehicle.find_children("Silhouette","MeshInstance3D",true,false)
        if tune.truck==1:expect(not shades.is_empty(),label+" Bluebell shadows")
        for shade:MeshInstance3D in shades:
            expect(not rig.cargo.is_ancestor_of(shade),label+" leave cargo intact")
            expect(shade.mesh.get_surface_count()==1 and shade.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,label+" one shadow pass")
            expect(shade.get_parent().cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,label+" no double shadows")
        rig.roll(0.,0.,0.)
        var where := rig.cargo.global_position
        var box := rig.cargo.global_transform * AABB(Library.vector(rig.item.minimum),Library.vector(rig.item.size))
        var contact := box.position.y
        if job.cargo==1150:
            # Test the real tyre patches instead of empty bottom corners on a tilted AABB.
            contact = INF
            for m: MeshInstance3D in rig.cargo.find_children("*","MeshInstance3D",true,false):
                var tr := m.global_transform
                for s in m.mesh.get_surface_count():
                    var points: PackedVector3Array = m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
                    for v in points:
                        contact = minf(contact,(tr*v).y)
            expect(contact <= .004,label+" wheels in air "+str(contact))
        expect(contact >= -.005,label+" load below ground "+str(contact))
        expect(absf(where.x)<2.,label+" off center "+str(where))
        expect(rig.height<14.,label+" clearance")
        if job.cargo == 303: expect(rig.fish.size()==3,label+" tank must have fish")
        if tune.truck==140: expect(rig.chassis.tires.size()==4, label+" four tyres")
        if who: expect(is_instance_valid(rig.courier.actor),label+" driver")
        if tune.trailer: expect(is_instance_valid(rig.trailer),label+" trailer")
        high = maxf(high,rig.height)
        for depth in [-1.,-.3,.13,1.]:
            rig.roll(depth*14.,depth,1.+depth,.045*depth,-.019*depth,.06*depth,depth*.54)
            rig.pose(Vector2(depth,depth*.75),Vector2(depth,.1),depth+1.,.9)
            rig.night(depth<0)
            rig.brake(depth>0.)
            expect(rig.cargo.global_transform.is_finite(),label+" movement")
        rig.roll(0.,0.,.0)
        rig.pose(Vector2.ZERO,Vector2.ZERO,0.,0.)
        expect(rig.cargo.global_position.distance_to(where)<.021,label+" drift "+str(rig.cargo.global_position-where))
        count += 1
        if OS.get_cmdline_user_args().has("trace"): print(label," mounted ",where, "  WxH ",rig.width," ",rig.height)
    rig.free()

func run() -> void:
    db = Library.new()
    check_lenses()
    depot = Depot.new(db)
    board = Orders.new(db,depot)
    var params := OS.get_cmdline_user_args()
    for job in board.all.values():
        if params.has("short") and job.key>=1000: break
        var build := depot.resolve(job,Depot.Factory,true)
        inspect(job,build,true)
        if job.key%12 == 0: await process_frame
    for tire: int in Depot.PARTS.tire:
        for engine: int in Depot.PARTS.engine:
            var proposal := Depot.Factory.duplicate()
            proposal.truck = 140
            proposal.tire = tire
            proposal.engine = engine
            inspect(board.orders[0],depot.resolve(board.orders[0],proposal))
        await process_frame
    for cab in depot.shop.fit.swaps:
        for rim in depot.shop.fit.swaps[cab]:
            var request := Depot.Factory.duplicate()
            request.truck = int(cab)
            request.rim = int(rim)
            for job in board.all.values():
                var build := depot.resolve(job,request)
                if build.truck == request.truck and not build.trailer:
                    inspect(job,build)
                    break
    for trailer: int in Depot.PARTS.trailer:
        if trailer in [0,85,89,93,94]: continue
        var matched := false
        for job in board.all.values():
            if depot.can_load(trailer,job.cargo) and not job.cargo in Orders.TRAILERS:
                var request := Depot.Factory.duplicate()
                request.trailer = trailer
                var chosen := depot.resolve(job,request)
                if chosen.trailer != trailer: continue
                inspect(job,chosen)
                matched = true
                break
        if not matched: expect(trailer in [87], "trailer %d" % trailer)
    print(count, " physical assemblies. Tallest ",high,". Errors ",errors)
    quit(1 if errors else 0)
