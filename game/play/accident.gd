## Loss of a delivery. The simulation freezes as soon as a failure is called.
## Only the presentation moves here. All paths use absolute time from begin().
extends Node3D

const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Library := preload("res://inspection/library.gd")
const Motion := preload("res://inspection/motion.gd")
const Liquid := preload("res://inspection/liquid.gd")
const Wreckage := preload("res://inspection/wreckage.gd")
const DOORS := ["Tailgate", "Tailboard", "Door_L", "Door_R", "ColdDoor_L", "ColdDoor_R", "RollerDoor", "Ramp_L", "Ramp_R"]
const CLOSED := [5, 9, 14, 18, 83, 91]
const END := 2.0
const START := 0.09

## Camera / sound cues in world units and seconds from the initial jolt.
var landing := Transform3D.IDENTITY
var impact_time := 0.0
var wreck: Node3D
var flight: Node3D
var attached := false

var _rig: Rig
var _helper: Wreckage
var _home := {}
var _visibility := {}
var _new_joints: Array[Node3D] = []
var _gates: Array[String] = []
var _wheels: Array[Dictionary] = []
var _trim: Array[Node3D] = []
var _bits: Array[Dictionary] = []
var _cake: Array[Dictionary] = []
var _wave := Vector2.ZERO
var _kind := ""
var _load := 0
var _push := 1.0
var _force := 1.0
var _start := Transform3D.IDENTITY
var _release := Vector3.ZERO
var _aim := Vector3.ZERO
var _towards := Vector3.ZERO
var _middle := Vector3.ZERO
var _bottom := Vector3.ZERO
var _origin := Vector3.ZERO
var _wet := false
var _gated := false
var _driver: Node3D
var _cap: Node3D
var _hat: Node3D
var _hat_start := Transform3D.IDENTITY
var _hat_end := Transform3D.IDENTITY
var _companions: Array[Node3D] = []
var _loose: Node3D
var _start_pose := {}
var _live_pivots := {}
const Actor := preload("res://play/actor.gd")
const REGRETS := ["drop", "rage", "kneel"]
var _blame := 0
## The courier climbs down to look at the damage.
var hero: Node3D
var _walk: Array[Vector3] = []
var _regret := Vector3.ZERO
var _hero_time := 0.0
var _dolls: Array[Node3D] = []

func begin(d: Drive, rig: Rig) -> void:
    restore()
    if not is_instance_valid(rig) or not is_instance_valid(rig.cargo):
        return
    _rig = rig
    _helper = Wreckage.new(rig.db)
    _kind = d.load_state.kind
    _load = rig.id
    _wave = d.load_state.wave
    _push = signf(d.load_state.sway.x)
    if absf(d.load_state.sway.x) < 0.15:
        _push = signf(d.side_speed) if absf(d.side_speed) > 0.5 else (-1.0 if d.x < 0.0 else 1.0)
    _force = clampf(0.65 + absf(d.v) * 0.021 + d.load_state.shock * 0.45 + float(d.fell) * 0.22, 0.64, 1.33)
    _start = rig.cargo.global_transform
    _gated = rig.carrier_id in CLOSED
    _wet = rig.item.has("liquid")
    _middle = (Library.vector(rig.item.minimum) + Library.vector(rig.item.maximum)) * 0.5
    _bottom = _middle
    _bottom.y = float(rig.item.minimum[1])
    _origin = _start * _bottom
    _aim = _start * _middle
    _towards = _aim
    attached = rig.item.book in ["animals", "people"]
    _remember(rig.vehicle)
    _remember(rig.cargo)
    for wheel: Dictionary in rig.wheel_groups:
        if not wheel.tow and _remember(wheel.node):
            _wheels.append(wheel)
    if rig.courier:
        _driver = rig.courier.actor
        if is_instance_valid(_driver):
            _remember(_driver.find_child("Head", true, false))
            _cap = _driver.find_child("Headwear", true, false) as Node3D
            _remember(_cap)
    if attached:
        # The animals stay secured on their cushion or inside the float.
        landing = _start
        impact_time = 0.24
        for key in ["Head", "Tail", "Ear_L", "Ear_R", "Breathing", "Paw_L", "Paw_R"]:
            var node := rig.cargo.find_child(key, true, false) as Node3D
            if _remember(node):
                _live_pivots[key] = node
    else:
        _doors()
        _copy_cargo()
        _locate(d)
        _details(d)
        _particles(d)
    if rig.handmade and wreck:
        if _load == 210: _fallen_couple()
        _climb_down(d)
    _wind(d)
    sample(0.0)

func _fallen_couple() -> void:
    var stand := wreck.find_child("Topper", true, false) as MeshInstance3D
    _dolls = Rig.couple(stand)
    for piece in _cake:
        if piece.node != stand: continue
        for doll in _dolls:
            doll.basis = (piece.neutral as Basis).inverse() * doll.basis
            doll.mood = "Gasp"
            doll.play("worry", 0.0)

func _climb_down(d: Drive) -> void:
    var into := d.frame.affine_inverse()
    var spot := into * landing.origin
    # Stand on the far side of the mess. The camera takes the near side.
    var side := -1.0 if spot.x > 0.0 else 1.0
    var reach := minf(d.route.width(d.s + spot.z) + 0.4, 2.9)
    var x := clampf(d.x - spot.x - side * 1.5, -reach, reach)
    var door := d.x - side * (_rig.width * 0.5 + 0.42)
    _walk = [_surface(d, d.s + 0.35, door).origin, _surface(d, d.s + spot.z + 0.55, x).origin]
    _regret = (landing.origin + d.frame.basis * Vector3(-side * 1.1, 0.0, -1.5) - _walk[1]).slide(Vector3.UP)
    hero = Actor.make("courier", 3)
    _blame = randi() % REGRETS.size()
    add_child(hero)
    _hero_time = 0.0

func _run_back(t: float) -> void:
    var u := clampf((t - 0.14) / 1.28, 0.0, 1.0)
    var way := _walk[1] - _walk[0]
    hero.visible = t > 0.1
    var face := way.slide(Vector3.UP).normalized().slerp(_regret.normalized(), smoothstep(0.86, 1.0, u))
    hero.global_transform = Transform3D(Basis.looking_at(face, Vector3.UP, true), _walk[0] + way * u)
    if u < 1.0: hero.play("walk", 0.1, 2.3)
    else: hero.play(REGRETS[_blame], 0.12)

## Runs on presented time, so the courier keeps moving behind the recovery menu.
func animate(dt: float) -> void:
    if not is_instance_valid(hero): return
    _hero_time += dt
    hero.mood = "Gasp" if _hero_time < 2.7 else "Worry"
    hero.advance(dt)
    for doll in _dolls:
        if is_instance_valid(doll): doll.advance(dt)

func _remember(node: Node3D) -> bool:
    if not is_instance_valid(node):
        return false
    _home[node] = node.transform
    _visibility[node] = node.visible
    if not node.has_meta("library_rest"):
        _new_joints.append(node)
    return true

func _doors() -> void:
    var carrier: Dictionary = _rig.db.assets[_rig.carrier_id]
    for nameplate: String in DOORS:
        if not carrier.get("motion", {}).has(nameplate):
            continue
        var joint := _rig.bed.find_child(nameplate, true, false) as Node3D
        if not _remember(joint):
            continue
        _gates.append(nameplate)
        if nameplate == "RollerDoor":
            for slat in joint.get_children():
                if slat is Node3D:
                    _remember(slat)
    if _remember(_rig.batten):
        _trim.append(_rig.batten)
    if is_instance_valid(_rig.tilt_carriage):
        for link in _rig.tilt_carriage.get_children():
            if link is MeshInstance3D and _remember(link):
                _trim.append(link)

func _copy_cargo() -> void:
    # Copy the actual loaded instance, including workshop colours, harness
    # state, the three stocked fish and any metal picked up on this trip.
    flight = _rig.cargo.duplicate(0) as Node3D
    flight.name = "Spill"
    add_child(flight)
    flight.global_transform = _start
    for child: Node3D in flight.find_children("*", "Node3D", true, false):
        _start_pose[child] = child.transform
        if child.has_meta("liquid_materials") and child is MeshInstance3D:
            # The liquid shader belongs to the original load too. Give the
            # moving surface its own grade uniform before applying any waves.
            for i in child.mesh.get_surface_count():
                var mat: Material = child.get_surface_override_material(i)
                if mat:
                    child.set_surface_override_material(i, mat.duplicate())
    wreck = _helper.spawn(_load)
    if wreck:
        add_child(wreck)
        wreck.hide()
        if _load == 303:
            # Keep the stocked comet models, at the lower water line.
            for i in _rig.fish.size():
                var host := wreck.find_child("Goldfish_%d" % (i + 1), true, false) as Node3D
                if not host:
                    continue
                var fish := _rig.fish[i].duplicate(0) as Node3D
                host.hide()
                wreck.add_child(fish)
                fish.set_meta("original", host)
                _companions.append(fish)
        if _load == 314:
            _match_pickups()

## 1468 combines the horseshoe and both utensils into one posed mesh.
## Discard triangles only for utensils not collected on this trip. Match
## positions in the baked frame in curios15.py, independently of material
## order, welding or reindexing when Godot imported the mesh.
func _match_pickups() -> void:
    var magnet := wreck.find_child("Magnet", true, false) as MeshInstance3D
    if not magnet:
        return
    var pins := {}
    var lay := Basis(Vector3.UP, -0.804) * Basis(Vector3.FORWARD, -0.062) * Basis(Vector3.RIGHT, -1.353)
    var socket := Vector3(0.061, 0.370147, 0.493) - magnet.position - lay * Vector3.UP * 0.912
    var frame := Transform3D(lay, socket)
    for utensil in _rig.plates:
        if utensil.visible or not utensil is MeshInstance3D:
            continue
        var tool := (utensil as MeshInstance3D).mesh
        var placement := frame * utensil.transform
        for i in tool.get_surface_count():
            var points: PackedVector3Array = tool.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
            for point in points:
                # Four-millimetre cells with an extra half cell for compression.
                var base := Vector3i(((placement * point) * 250.0 - Vector3.ONE * 0.5).floor())
                for j in 8:
                    pins[base + Vector3i(j & 1, (j >> 1) & 1, (j >> 2) & 1)] = true
    if pins.is_empty():
        return
    var mesh := ArrayMesh.new()
    for i in magnet.mesh.get_surface_count():
        var arrays := magnet.mesh.surface_get_arrays(i)
        var faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
        var pts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var visible_faces := PackedInt32Array()
        for j in range(0, faces.size(), 3):
            if not pins.has(Vector3i((pts[faces[j]] * 250.0).floor())):
                visible_faces.append(faces[j])
                visible_faces.append(faces[j+1])
                visible_faces.append(faces[j+2])
        if visible_faces.is_empty():
            continue
        arrays[Mesh.ARRAY_INDEX] = visible_faces
        mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        mesh.surface_set_material(mesh.get_surface_count()-1, magnet.get_active_material(i))
    magnet.mesh = mesh

## Route.at() measures road offset toward local -X. Use the surveyed strip,
## including grade and crossfall, even if the truck is briefly airborne.
func _surface(d: Drive, s: float, x: float) -> Transform3D:
    var road := d.route.frame(s, x, 0.54)
    road.origin.y = d.route.height(s, x)
    var a := d.route.at(s + 0.48, x) - d.route.at(s - 0.48, x)
    a.y = d.route.height(s + 0.48, x) - d.route.height(s - 0.48, x)
    var b := d.route.at(s, x - 0.41) - d.route.at(s, x + 0.41)
    b.y = d.route.height(s, x - 0.41) - d.route.height(s, x + 0.41)
    if a.cross(b).length_squared() > 0.001:
        road.basis = Basis.looking_at(a.normalized(), a.cross(b).normalized(), true)
    return road

func _locate(d: Drive) -> void:
    var fork := _rig.vehicle_id == 20
    var way := 1.0 if fork else -1.0
    var result: Dictionary = _helper.record(wreck) if wreck else _rig.item
    var size := Library.vector(result.size)
    var base := Library.vector(result.minimum) + size * 0.5
    base.y = float(result.minimum[1])
    var clearance := 0.22
    for key in _gates:
        if key in ["Door_L", "Door_R", "ColdDoor_L", "ColdDoor_R", "RollerDoor"]:
            clearance = 1.37
        elif key == "Tailgate" or key == "Tailboard":
            clearance = 0.65
        elif key.begins_with("Ramp_"):
            clearance = 1.87
    var exit_z: float = _rig.front if fork else _rig.rear
    if _kind == "tow":
        # Start with the wheel cradle, not the full length of the trailing car.
        exit_z = (_rig.global_transform.affine_inverse() * _origin).z + size.z * 0.5 - 0.64
    var bay := _rig.global_transform.affine_inverse() * _origin
    var limit := d.route.width(d.s + exit_z)
    var turn := d.route.frame(d.s, d.x).basis.inverse() * _start.basis
    var yaw := snappedf(atan2(turn.z.x, turn.z.z), PI * 0.5)
    if wreck and _load in [210, 303, 314, 226, 361, 343]:
        yaw = PI
    elif _kind == "tow":
        yaw = 0.0
    var rotated := Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO) * AABB(-size * 0.5, size)
    if rotated.size.x > 1.94 * limit and rotated.size.z < rotated.size.x:
        yaw += PI * 0.5
        rotated = Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO) * AABB(-size * 0.5, size)
    var half := rotated.size * 0.5
    # The opposite edge of the load must clear the gate. On sharp bends the
    # lane may turn under a long articulated deck. Measure from its actual end.
    var gate := _rig.global_transform * Vector3(bay.x, 0.0, exit_z)
    var chain := d.s + exit_z
    for i in 3:
        var tangent := d.route.tangent(chain)
        chain += clampf((gate - d.route.at(chain)).dot(tangent), -2.0, 2.0)
    var contact_s := chain + way * (clearance + half.z)
    var contact_x := (gate - d.route.at(chain)).dot(-d.route.frame(chain, 0.0).basis.x)
    var road_edge := maxf(0.0, minf(limit, d.route.width(contact_s)) - half.x - 0.16)
    var bias := (_push * 0.61 if not _gated and _kind != "tow" else 0.0)
    var centre := clampf(contact_x - bias, -road_edge, road_edge)
    # Pick the least obstructed of three in-lane resting positions.
    var best := INF
    var hit := _surface(d, contact_s, centre)
    for x: float in [centre, -road_edge, road_edge]:
        var penalty := 0.4 * absf(x - centre)
        for obj in d.world.obstacles:
            if obj.vanish or obj.done or obj.type in ["puddle", "wind", "tool"]:
                continue
            if absf(obj.s - contact_s) < half.z + float(obj.l):
                penalty += maxf(0.0, half.x + float(obj.w) - absf(obj.x - x)) * 2.1
        if penalty < best:
            best = penalty
            hit = _surface(d, contact_s, x)
    var roll := Basis(Vector3.UP, yaw)
    landing = Transform3D(hit.basis * roll, hit.origin + hit.basis.y * 0.008)
    landing.origin -= landing.basis * base
    _towards = landing * (base + Vector3.UP * minf(1.72, size.y * 0.51))
    if wreck:
        wreck.global_transform = landing
    # Keep the original load level while it slides through a covered van.
    # A flatbed can kick up more sharply as the straps let go.
    var source := _rig.global_transform.affine_inverse() * _start
    var lengthwise := source * AABB(Library.vector(_rig.item.minimum), Library.vector(_rig.item.size))
    var rise := 0.047 if _gated else minf(0.41, 0.15 + 0.12 * _force)
    _release = _rig.global_transform * Vector3(bay.x, bay.y + rise,
        exit_z + way * (minf(clearance, 0.58) + 0.19 * lengthwise.size.z))
    if _kind == "tow":
        _release = _origin.lerp(landing * base, 0.57)
        _release.y = _origin.y
    impact_time = clampf(0.57 + 0.055 * _origin.distance_to(landing * base) + 0.097 * sqrt(absf(_origin.y - _towards.y)), 0.65, 0.96)

func _details(d: Drive) -> void:
    if not wreck:
        return
    if _load == 210:
        # Record the signed rotations used when baking the crown, topper and
        # sliding tier in patisserie15.py (Blender XYZ mapped to Godot X,-Z,Y).
        var rotations := {
            "SlidingTier": Vector3(-0.056, 0.204, 0.25),
            "TippedCrown": Vector3(0.479, 1.08, 0.272),
            "Topper": Vector3(0.135, -0.223, -0.116)
        }
        var lift := {"SlidingTier": 0.24, "TippedCrown": 0.85, "Topper": 1.42}
        for key: String in rotations:
            var a: Vector3 = rotations[key]
            var baked := Basis(Vector3.UP, a.z) * Basis(Vector3.FORWARD, a.y) * Basis(Vector3.RIGHT, a.x)
            var piece := wreck.find_child(key, true, false) as Node3D
            _cake.append({"node":piece, "home":piece.transform, "neutral":baked.inverse(), "lift":lift[key]})
    elif _load == 314 and d.picked == 0:
        # No extra pick-ups appear in the air if the route collected none.
        _force *= 0.94

## The cap can escape from an open side. In a sealed cab it just hops
## against the headliner. The original is never reparented.
func _wind(d: Drive) -> void:
    if not is_instance_valid(_cap) or not _cap.visible or _rig.vehicle_id not in [8, 17, 20, 21]:
        return
    _hat = _cap.duplicate(0) as Node3D
    add_child(_hat)
    _hat.name = "CaughtByWind"
    _hat_start = _cap.global_transform
    var side := -1.0 if d.x > 0.0 else 1.0
    var x := clampf(d.x + side * (_rig.width * 0.5 + 0.49), -2.68, 2.68)
    _hat_end = _surface(d, d.s - 1.05, x)
    _hat_end.basis = (_hat_end.basis * Basis(Vector3.UP, 0.75 * side)).scaled(_hat_start.basis.get_scale())
    if _hat is MeshInstance3D:
        var box := (_hat as MeshInstance3D).get_aabb()
        _hat_end.origin += _hat_end.basis.y.normalized() * (0.008 - box.position.y * _hat_end.basis.y.length())

func _particles(d: Drive) -> void:
    # One shared mesh per material family. The random stream is independent
    # of both the road generator and the drive simulation.
    var rng := RandomNumberGenerator.new()
    rng.seed = int(d.job.seed) * 31 + _load
    var paint := ["e4bc80", "a66f42", "f6d898"]
    var droplet := false
    var spark := false
    match _kind:
        "cake":
            paint = ["fff5dc", "fff5dc", "f27692", "f9a891", "f3d293"]
            droplet = true
        "fish", "liquid":
            paint = ["a7eafb", "50b9db", "efffff"]
            if _load == 263: paint = ["fff6d3", "fff9e8", "fffcf7"]
            if _load == 309: paint = ["d43e29", "f9af29", "426dba"]
            if _load == 305: paint = ["ffea88", "ecbb21", "ffea88"]
            if _load in [224, 308, 307]: paint = ["883a27", "bb5933", "f59439"]
            if _load == 321: paint = ["bb4982", "76c944", "ec88b9"]
            droplet = true
        "magnet", "tow":
            paint = ["7b8190", "b7c5cf", "e0a139"]
        "hot":
            paint = ["ffb729", "ffe594", "ff742f"]
            spark = true
        "glass", "cold":
            paint = ["dffbff", "91c6e1", "6aaaad"]
        "haunt":
            paint = ["a0ffce", "774096", "eb86bf"]
            spark = true
        _:
            if _rig.item.family == "edible":
                paint = ["f1af5b", "d65b38", "fff1c5"]
                droplet = true
            elif _rig.item.family in ["industrial", "science"]:
                paint = ["505773", "929fab", "c2d6db"]
            elif _rig.item.family == "farm":
                paint = ["ef9a35", "ffca58", "c3803a"]
            elif _load == 273:
                paint = ["bd4a34", "ed825d", "b65031"]
    var pop := 64 if droplet else (30 if spark else 34)
    var layer := MultiMeshInstance3D.new()
    layer.name = "Spindrift" if droplet else "Fragments"
    var bank := MultiMesh.new()
    var base: Mesh
    if droplet:
        var drop := SphereMesh.new()
        drop.radius = 0.5
        drop.height = 1.0
        drop.radial_segments = 8
        drop.rings = 4
        base = drop
    else:
        base = _chip()
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 0.21 if droplet else 0.69
    if spark:
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    if base is PrimitiveMesh:
        base.material = material
    else:
        base.surface_set_material(0, material)
    bank.mesh = base
    bank.transform_format = MultiMesh.TRANSFORM_3D
    bank.use_colors = true
    bank.instance_count = pop
    layer.multimesh = bank
    add_child(layer)
    layer.global_transform = landing
    layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _loose = layer
    var radius := clampf(float(_rig.item.size[0]) * 0.43, 0.43, 1.32)
    for i in pop:
        var a := fposmod(i * 2.39996 + rng.randf_range(-0.19, 0.19), TAU)
        var radial := Vector3(cos(a), 0.0, sin(a))
        var r := rng.randf_range(0.45, 2.1) * radius
        var h := rng.randf_range(0.2, 1.35) * _force
        var size := rng.randf_range(0.04, 0.17) * sqrt(radius)
        var scale3 := Vector3(0.85, 1.42, 0.85) if droplet else Vector3(0.39, 1.82, 0.52)
        var shade := Color(paint[rng.randi_range(0, paint.size()-1)])
        bank.set_instance_color(i, shade)
        var from := radial * radius * 0.58 + Vector3.UP * rng.randf_range(0.06, 0.23)
        if _load == 210: from.x += 0.48
        if _load == 303: from = Vector3(0.51, 0.89, 0.38)
        var end := from + radial * r + Vector3(0.0, 0.0, rng.randf_range(0.09, 0.48))
        end.y = size * 0.75
        if _load == 303: end.z = 0.59 + absf(end.z) * 0.63
        _bits.append({"from": from, "end": end, "h": h, "size": scale3 * size,
            "axis": Vector3(sin(a), 0.35, -cos(a)).normalized(),
            "spin": rng.randf_range(2.4, 7.21),
            "delay": rng.randf_range(-0.017, 0.092), "span": rng.randf_range(0.42, 0.81)})

func _chip() -> ArrayMesh:
    # A slanted break face at each end of a triangular wood or glass sliver.
    var pts := PackedVector3Array([
        Vector3(-0.44,-0.5,-0.29), Vector3(0.41,-0.49,-0.34), Vector3(-0.31,-0.34,0.47),
        Vector3(-0.32,0.41,-0.31), Vector3(0.29,0.17,-0.26), Vector3(-0.23,0.5,0.21)])
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for face in [[0,1,2],[3,5,4],[0,3,1],[1,3,4],[1,4,2],[2,4,5],[0,2,3],[2,5,3]]:
        var a := pts[face[0]]
        var b := pts[face[1]]
        var c := pts[face[2]]
        if (b-a).cross(c-a).dot(a+b+c) > 0.0:
            face.reverse()
        st.set_smooth_group(-1)
        for index in face:
            st.add_vertex(pts[index])
    st.generate_normals()
    return st.commit()

func _debris(time: float) -> void:
    if not is_instance_valid(_loose):
        return
    _loose.visible = time >= -0.017
    if not _loose.visible:
        return
    var bank := (_loose as MultiMeshInstance3D).multimesh
    var soft := _loose.name == &"Spindrift"
    for i in _bits.size():
        var bit := _bits[i]
        var u := maxf(0.0, (time - float(bit.delay)) / float(bit.span))
        var home: Vector3 = bit.end
        var from: Vector3 = bit.from
        var p := from.lerp(home, minf(u, 1.0))
        var scale3: Vector3 = bit.size * smoothstep(0.0, 0.09, u)
        var roll := minf(u, 1.0)
        if u < 1.0:
            p.y += bit.h * 4.0 * u * (1.0 - u)
        elif soft:
            # Icing, juice and jam land with a splat and stay there.
            var flat := smoothstep(1.0, 1.12, u)
            var wide: float = scale3.x * lerpf(1.0, 2.1, flat)
            p.y = lerpf(home.y, 0.012, flat)
            bank.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(wide, scale3.x * lerpf(1.0, 0.3, flat), wide)), p))
            continue
        else:
            # Hard pieces skip twice more, each hop shorter than the last, then lie still.
            var out := (home - from).slide(Vector3.UP)
            var hop := _hop(u, 1.0, 1.55) * 0.3 + _hop(u, 1.55, 1.85) * 0.08
            var rest := clampf((u - 1.0) / 0.85, 0.0, 1.0)
            p = home + out * 0.42 * (1.0 - (1.0 - rest) * (1.0 - rest)) + Vector3.UP * hop * float(bit.h)
            roll += 0.7 * rest
        bank.set_instance_transform(i, Transform3D(Basis(bit.axis, roll * bit.spin) * Basis.from_scale(scale3), p))

## Sample in either order. No physics, scene tree tweens or one-shot timers.
func sample(seconds: float) -> void:
    if not is_instance_valid(_rig) or not is_finite(seconds):
        return
    var t := clampf(seconds, 0.0, END)
    _shudder(t)
    if is_instance_valid(hero): _run_back(t)
    if attached:
        _passenger(t)
        _aim = _rig.cargo.global_transform * _middle
        return
    var age := t - impact_time
    var u := clampf((t - START) / (impact_time - START), 0.0, 1.0)
    var intact := age < 0.0 or not wreck
    _rig.cargo.visible = t <= START and _visibility[_rig.cargo]
    flight.visible = t > START and intact
    for part in _trim:
        part.visible = t < START + 0.094 and _visibility[part]
    if wreck:
        wreck.visible = not intact
    var before := minf(t, impact_time) if wreck else t
    _travel(before, u)
    _bend(before, u)
    if wreck:
        var after := maxf(0.0, age)
        _helper.pose(wreck, after)
        if _load == 210:
            _icing(after)
        for i in _companions.size():
            _rig.wildlife.tank_pose(_companions[i], sin(after * 4.0 + i) * 6.0, after + i * 0.31)
    _debris(age)
    var follow := flight.global_transform * _middle if intact else _towards
    var begin_at := _start * _middle
    var v := smoothstep(0.0, impact_time + 0.31, t)
    _aim = begin_at.lerp(_towards, v)
    _aim += (follow - _aim).limit_length(0.31) * (1.0 - v)
    _aim = _aim.lerp(_origin, v * 0.094)

func _shudder(t: float) -> void:
    var wave := sin(26.0 * t) * exp(-6.32 * t) * (1.0 - smoothstep(0.51, 0.99, t))
    var r := _force * wave
    var suspension := -0.083 * r
    var lean := -0.043 * _push * r
    var pitch := 0.032 * r
    var home: Transform3D = _home[_rig.vehicle]
    _rig.vehicle.transform = home.translated(Vector3.UP * suspension).rotated_local(Vector3.RIGHT, pitch).rotated_local(Vector3.BACK, lean)
    for wheel in _wheels:
        var rest: Transform3D = _home[wheel.node]
        var p: Vector3 = wheel.center
        var compensation := pitch * p.z - lean * p.x - suspension
        wheel.node.transform = rest.translated(Vector3.UP * clampf(compensation, -0.085, 0.147))
    var amount := smoothstep(0.008, 0.24 if _gated else 0.171, t)
    for key in _gates:
        var entry: Dictionary = _rig.db.assets[_rig.carrier_id]
        var limits: Array = entry.motion[key].range
        var end := float(limits[0] if absf(limits[0]) > absf(limits[1]) else limits[1])
        Motion.pose(_rig.bed, entry, key, end * amount)
    if is_instance_valid(_driver):
        var head := _driver.find_child("Head", true, false) as Node3D
        if head and _home.has(head):
            var start: Transform3D = _home[head]
            var glance := _push * 0.23 * smoothstep(0.074, 0.54, t)
            head.transform = start.rotated_local(Vector3.UP, glance).rotated_local(Vector3.RIGHT, -0.185 * wave)
    if not is_instance_valid(_cap):
        return
    if is_instance_valid(_hat):
        var u := clampf((t - 0.091) / 1.14, 0.0, 1.0)
        _cap.visible = u <= 0.0
        _hat.visible = u > 0.0
        var offset := _hat_start.origin.lerp(_hat_end.origin, 1.0 - pow(1.0 - u, 1.38))
        offset.y = lerpf(_hat_start.origin.y, _hat_end.origin.y, u * u)
        offset.y += 0.71 * 4.0 * u * (1.0 - u)
        offset.y += 0.062 * _hop(t, 1.231, 1.521)
        var turn := _hat_start.basis.orthonormalized().slerp(_hat_end.basis.orthonormalized(), u)
        var spin := Basis(Vector3.RIGHT, TAU * u) * Basis.from_scale(_hat_start.basis.get_scale())
        _hat.global_transform = Transform3D(turn * spin, offset)
    else:
        var brim: Transform3D = _home[_cap]
        _cap.transform = brim.translated(Vector3.UP * 0.032 * _hop(t, 0.04, 0.41)).rotated_local(Vector3.BACK, 0.091 * wave)

func _hop(t: float, a: float, b: float) -> float:
    var u := clampf((t - a) / (b - a), 0.0, 1.0)
    return 4.0 * u * (1.0 - u)

## From the suspension to the lip of the bed, then a ballistic arc. Hold
## the lowest point fixed as the load pitches. In a box van the doors must
## clear the parcel before the first slide and before the first roll.
func _travel(t: float, u: float) -> void:
    var from := _rig.cargo.global_transform.interpolate_with(_start, smoothstep(0.0, 0.35, u))
    var lip := 0.52 if _gated else 0.43
    var slide := smoothstep(0.09 if _gated else 0.0, lip, u)
    var air := clampf((u - lip) / (1.0 - lip), 0.0, 1.0)
    var goal := landing * _bottom
    var path := goal - _release
    var point := (from * _bottom).lerp(_release, slide)
    # Share the outgoing horizontal velocity at the lip, so the load does
    # not appear to stop there. The first segment follows the truck's yaw.
    if u < lip:
        var q := clampf((u - (0.09 if _gated else 0.0)) / (lip - (0.09 if _gated else 0.0)), 0.0, 1.0)
        var tangent := (_release - _origin).slide(Vector3.UP)
        var outgoing := minf(tangent.length(), path.slide(Vector3.UP).length())
        point -= tangent.normalized() * outgoing * (q * q * (1.0 - q))
    else:
        point = _release + path * air
        point.y = lerpf(_release.y, goal.y, air * air)
        if _kind != "tow":
            point.y += 0.38 * air * (1.0 - air)
    var align := smoothstep(lip if _gated else 0.09, 1.0, u)
    var turn := from.basis.orthonormalized().slerp(landing.basis, align)
    var age := maxf(0.0, t - impact_time)
    var rebound := _hop(age, 0.0, 0.32)
    var second := _hop(age, 0.32, 0.51)
    var tip := _hop(u, lip if _gated else 0.25, 1.0) * _force
    var mass := clampf(1.63 / float(_rig.item.size[1]), 0.42, 1.18)
    if _kind == "tow": mass = 0.16
    if _wet: mass *= 0.38
    if _kind == "heavy": mass *= 0.56
    var roll := _push * mass * (-0.17 * tip + 0.104 * rebound - 0.051 * second)
    var pitch := mass * (0.113 * tip - 0.071 * rebound + 0.047 * second)
    turn = turn * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, pitch)
    if age > 0.0:
        # Rock around the touching edge, clear of the sloped road.
        var half := Library.vector(_rig.item.size) * 0.5
        var lift := absf(turn.x.dot(landing.basis.y)) * half.x + absf(turn.z.dot(landing.basis.y)) * half.z
        lift += mass * (0.101 * rebound + 0.026 * second)
        point += landing.basis.y * lift
    flight.global_transform = Transform3D(turn, point - turn * _bottom)

func _bend(t: float, u: float) -> void:
    var age := maxf(0.0, t - impact_time)
    var flutter := 1.0 - smoothstep(0.0, 0.85, age)
    var wobble := sin(17.3 * (t - START)) * flutter * smoothstep(0.0, 0.21, u)
    var toss := _hop(u, 0.29 if _gated else 0.17, 1.16) * flutter
    if _wet:
        var grade := _rig.cargo_home.basis.inverse() * Vector3(_wave.x, 0.0, _wave.y)
        var wave := Vector2(grade.x, grade.z) * (1.0 - smoothstep(0.0, 0.4, u))
        wave += Vector2(_push * wobble * 0.85, sin(t * 11.6) * flutter * smoothstep(0.0, 0.31, u))
        Liquid.tilt(flight, _rig.item, wave)
    match _load:
        210:
            # Loosen each layer at a different beat. The topper starts
            # moving with the crown, then gets its own arc after impact.
            var tier := 0
            for key in ["Tier_1", "Tier_2", "Tier_3", "Topper"]:
                var node := flight.find_child(key, true, false) as Node3D
                if not node:
                    continue
                var rest: Transform3D = _start_pose[node]
                var shifted := smoothstep(0.39 + 0.054 * tier, 1.04, u)
                var slip := Vector3([0.0, 0.061, 0.157, 0.056][tier], -0.021, 0.0) * shifted
                var lean := -tier * (0.015 * wobble + 0.032 * shifted)
                node.transform = rest.translated(slip).rotated_local(Vector3.BACK, lean)
                tier += 1
        211: Motion.pose(flight, _rig.item, "Sample", 0.24 * toss)
        214: Motion.pose(flight, _rig.item, "Pudding", 4.0 * wobble)
        226: Motion.pose(flight, _rig.item, "Lid", 33.0 * toss)
        227: Motion.pose(flight, _rig.item, "Bail", 12.0 * wobble)
        235: Motion.pose(flight, _rig.item, "Pendulum", 5.0 * wobble)
        263:
            for i in 6:
                Motion.pose(flight, _rig.item, "Lid_%02d" % (i+1), 0.149 * _hop(u, 0.21 + i * 0.057, 1.14))
        310:
            Motion.pose(flight, _rig.item, "Goldfish_1", 17.0 * wobble)
            Motion.pose(flight, _rig.item, "Tail_1", 16.0 * sin(t * 26.0) * flutter)
        322:
            Motion.pose(flight, _rig.item, "Rotor", 480.0 * u)
            Motion.pose(flight, _rig.item, "Gimbal", -164.0 * u)
        326, 380: Motion.pose(flight, _rig.item, "Door", -53.0 * toss)
        334: Motion.pose(flight, _rig.item, "Jaw", 9.4 * toss)
        350: Motion.pose(flight, _rig.item, "Tube", 16.0 * wobble)
        361: Motion.pose(flight, _rig.item, "Cap", 0.142 * toss)
        365: Motion.pose(flight, _rig.item, "Jaws", -17.0 * (wobble + flutter))
        381:
            Motion.pose(flight, _rig.item, "Bell", 17.0 * wobble)
            Motion.pose(flight, _rig.item, "Clapper", -21.0 * wobble)

func _icing(age: float) -> void:
    # Gravity sends the lower tier straight down. The top tier rolls off
    # its edge and the little couple lands on the pad of spilled icing.
    for i in _cake.size():
        var piece := _cake[i]
        var node: Node3D = piece.node
        var home: Transform3D = piece.home
        var span := 0.265 + i * 0.151
        var u := clampf(age / span, 0.0, 1.0)
        var kick := _hop(age, span, span + 0.198)
        var neutral: Basis = piece.neutral
        var turn := neutral.slerp(Basis.IDENTITY, smoothstep(0.0, 1.0, u))
        var start := Vector3([0.047, 0.292, 0.484][i], home.origin.y + piece.lift, 0.0)
        var point := start.lerp(home.origin, u * (1.55 - 0.55 * u))
        point.y = lerpf(start.y, home.origin.y, u * u)
        point.y += 0.31 * i * u * (1.0 - u) + 0.037 * i * kick
        node.transform = Transform3D(turn * Basis(Vector3.FORWARD, 0.091 * kick), point)

func _passenger(t: float) -> void:
    var startle := smoothstep(0.0, 0.27, t)
    var settle := 1.0 - smoothstep(0.33, 1.85, t)
    var flick := startle * settle * sin(t * 17.0)
    var glance := _push * startle * (0.49 + 0.41 * settle)
    for key: String in _live_pivots:
        var node: Node3D = _live_pivots[key]
        if not _rig.item.get("motion", {}).has(key):
            continue
        var entry: Dictionary = _rig.item.motion[key]
        var amount := glance
        match key:
            "Tail": amount = flick
            "Ear_L", "Paw_L": amount = -flick
            "Ear_R", "Paw_R": amount = flick
            "Breathing": amount = startle * (0.37 + 0.53 * settle)
        var end := float(entry.range[0] if amount < 0.0 else entry.range[1])
        var base: Transform3D = _home[node]
        var neutral: Transform3D = node.get_meta("library_rest", base)
        var axis := Motion.direction(entry)
        var goal := neutral.rotated_local(axis, deg_to_rad(absf(amount) * end))
        if entry.action == "slide":
            goal = neutral.translated_local(axis * absf(amount) * end)
        node.transform = base.interpolate_with(goal, startle)

func focus() -> Vector3:
    return _aim

func _put_back() -> void:
    for node in _home:
        if is_instance_valid(node):
            node.transform = _home[node]
            node.visible = _visibility[node]
    for node in _new_joints:
        if is_instance_valid(node) and node.has_meta("library_rest"):
            node.remove_meta("library_rest")
    _home.clear()
    _visibility.clear()
    _new_joints.clear()

func _exit_tree() -> void:
    _put_back()

## Reversible both before and after impact. Release only our own instances.
func restore() -> void:
    _put_back()
    if _wet and is_instance_valid(flight):
        Liquid.reset(flight)
    for node in [flight, wreck, _hat, _loose, hero]:
        if is_instance_valid(node):
            node.free()
    _wheels.clear()
    _gates.clear()
    _trim.clear()
    _start_pose.clear()
    _live_pivots.clear()
    _companions.clear()
    _cake.clear()
    _bits.clear()
    _dolls.clear()
    hero = null
    _rig = null
    _helper = null
    _cap = null
    _hat = null
    _driver = null
    _loose = null
    flight = null
    wreck = null
    attached = false
    _aim = Vector3.ZERO
    impact_time = 0.0
    landing = Transform3D.IDENTITY
