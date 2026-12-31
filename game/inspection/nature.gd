## Vegetation, rock, waterline and cliff assembly in metres.
## The regular instances keep their anchors and detachable parts.
## batch() draws a group of interchangeable copies with one MultiMesh per mesh.
class_name DeliveryNature
extends RefCounted

const Transfer := preload("res://inspection/transfer.gd")
const Library := preload("res://inspection/library.gd")
const Handmade := preload("res://inspection/handmade.gd")
const Motion := preload("res://inspection/motion.gd")
const Routes := preload("res://inspection/routes.gd")
const Wind := preload("res://inspection/breeze.gdshader")
const WindMixed := preload("res://inspection/breeze_mixed.gdshader")

var library: Library
var routes: Routes
var shape_cache := {}

func _init(source: Library) -> void:
    library = source
    routes = Routes.new(source)

func record(model: Node3D) -> Dictionary:
    return library.assets.get(model.get_meta("nature_id", 0), {}) if model else {}

func plant(id: int, collision := false) -> Node3D:
    if library.assets.get(id, {}).get("book") != "nature":
        return null
    var model := library.instance(id)
    if model:
        model.set_meta("nature_id", id)
        if collision:
            solid(model)
    return model

static func point(record_data: Dictionary, marker: String) -> Vector3:
    return Library.vector(record_data.anchors[marker])

## Connect siblings. The ends of the cornfield and the wheel ruts use different
## local axes. The bend in the cliff has an explicit outward tangent per end.
func join(first: Node3D, next: Node3D) -> bool:
    var a := record(first)
    var b := record(next)
    if first == next or a.is_empty() or b.is_empty() or first.get_parent() != next.get_parent():
        return false
    var target: Vector3
    var start: Vector3
    var from: Vector3
    var to: Vector3
    if a.anchors.has("EdgeOut") and b.anchors.has("EdgeIn"):
        target = point(a, "EdgeOut")
        start = point(b, "EdgeIn")
        from = point(b, "EdgeInAxis") - start
        to = point(a, "EdgeOutAxis") - target
    elif a.has("spacing") and b.has("spacing") and a.id == b.id:
        target = point(a, "RowEnd")
        start = point(b, "RowStart")
        from = point(b, "RowEnd") - start
        to = target - point(a, "RowStart")
    else:
        return false
    var alignment := Basis(Vector3.UP, from.signed_angle_to(to, Vector3.UP))
    next.transform = first.transform * Transform3D(alignment, target - alignment * start)
    return true

func waterline(model: Node3D, height: float) -> bool:
    var row := record(model)
    if not row.get("anchors", {}).has("Waterline"):
        return false
    model.position.y += height - (model.transform * point(row,"Waterline")).y
    return true

func seat_road(model: Node3D, collision := false) -> Node3D:
    var row := record(model)
    if not row.has("road_seat"):
        return null
    var existing := model.get_node_or_null("Road") as Node3D
    if existing:
        if collision:
            routes.surfaces(existing)
        return existing
    var road := routes.segment(int(row.road_seat[0]), collision)
    if not road:
        return null
    road.name = "Road"
    var marker := "Shelf" if row.anchors.has("Shelf") else "Passage"
    road.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(row.road_seat[1]))), point(row, marker))
    model.add_child(road)
    return road

## Position the rolling silhouette on the floor. Travel is intentionally separate.
func roll(model: Node3D, degrees: float) -> bool:
    var row := record(model)
    if not row.has("tread") or not Motion.pose(model, row, "Roll", degrees):
        return false
    var c := cos(deg_to_rad(degrees))
    var s := sin(deg_to_rad(degrees))
    var dy := INF
    for v in row.tread:
        dy = minf(dy, float(v[0])*c - float(v[1])*s)
    var part := model.find_child("Roll", true, false) as Node3D
    part.position.y = -dy
    return true

## Take a ripe fruit, a dandelion seed or the top snowball.
func take(model: Node3D, basket: Node3D) -> Node3D:
    var row := record(model)
    for kind in ["harvest", "seed", "snowball"]:
        if row.has(kind):
            return Transfer.take(model,row[kind].node,basket)
    return null

func restore(model: Node3D) -> bool:
    return Transfer.restore(model)

static func _relief(data: Dictionary) -> ConcavePolygonShape3D:
    var v := PackedVector3Array()
    for p in data.vertices:
        v.append(Library.vector(p))
    var faces := PackedVector3Array()
    var w := int(data.width)
    for i in range(int(v.size() / w) - 1):
        for j in range(w - 1):
            var a := i*w+j
            var b := a+1
            var d := a+w
            var e := d+1
            # Blender CCW to Godot CW, including the overhang on the snowbank.
            var indices := [a,e,b, a,d,e] if (i+j)%2 else [a,d,b, b,d,e]
            for k in indices:
                faces.append(v[k])
    var shape := ConcavePolygonShape3D.new()
    shape.set_faces(faces)
    shape.backface_collision = true
    return shape

func _shapes(row: Dictionary) -> Array:
    if shape_cache.has(row.id):
        return shape_cache[row.id]
    var items := []
    for limb in row.get("limbs", []):
        var a := Library.vector(limb[0])
        var b := Library.vector(limb[1])
        var cylinder := CylinderShape3D.new()
        cylinder.height = a.distance_to(b)
        cylinder.radius = float(limb[2])
        var basis := Basis(Quaternion(Vector3.UP, (b-a).normalized()))
        items.append([cylinder, Transform3D(basis, (a+b)/2.0)])
    for hull in row.get("solids", []):
        var points := PackedVector3Array()
        for p in hull:
            points.append(Library.vector(p))
        var shape := ConvexPolygonShape3D.new()
        shape.points = points
        shape.margin = 0.001
        items.append([shape, Transform3D.IDENTITY])
    for sphere in row.get("spheres", []):
        var round_shape := SphereShape3D.new()
        round_shape.radius = float(sphere[1])
        items.append([round_shape, Transform3D(Basis.IDENTITY, Library.vector(sphere[0]))])
    if row.has("relief"):
        items.append([_relief(row.relief), Transform3D.IDENTITY])
    shape_cache[row.id] = items
    return items

func _body(parent: Node3D, row: Dictionary, poses: Array) -> StaticBody3D:
    var shapes := _shapes(row)
    if shapes.is_empty():
        return null
    var body := StaticBody3D.new()
    body.name = "Terrain"
    parent.add_child(body)
    for pose: Transform3D in poses:
        for item in shapes:
            var child := CollisionShape3D.new()
            child.shape = item[0]
            child.transform = pose * (item[1] as Transform3D)
            body.add_child(child)
    return body

## Optional static bodies. Decorative grass, leaves and fruit stay nonblocking.
func solid(model: Node3D) -> StaticBody3D:
    var row := record(model)
    if row.is_empty():
        return null
    var body := model.get_node_or_null("Terrain") as StaticBody3D
    return body if body else _body(model, row, [Transform3D.IDENTITY])


## Put one species in a batch. Transforms are relative to the returned root.
## The original model is never edited. All twigs on a copy share the same gust.
func batch(id: int, poses: Array, collision := false, flexible := false, seed_value := 0) -> Node3D:
    if poses.is_empty():
        return null
    for pose in poses:
        if not pose is Transform3D or not pose.is_finite() or pose.basis.determinant() <= 0.00001:
            return null
    var source := plant(id)
    if not source:
        return null
    var row := record(source)
    var group := Node3D.new()
    group.name = row.name.to_pascal_case() + "Patch"
    group.set_meta("batch_id", id)
    var bend := flexible and row.has("foliage")
    var fields: Array[ShaderMaterial] = []
    var rng := RandomNumberGenerator.new()
    rng.seed = seed_value
    var tints := PackedColorArray()
    if bend:
        var variation := float(row.foliage.variation)
        for i in poses.size():
            tints.append(Color(rng.randf_range(0.0,TAU), rng.randf_range(1.0-variation,1.0+variation),0,1))
    var max_scale := 0.0
    for pose: Transform3D in poses:
        max_scale = maxf(max_scale, pose.basis.get_scale().length())
    for item: MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
        var local := Motion.transform_in_asset(source,item)
        var cloud := MultiMesh.new()
        cloud.transform_format = MultiMesh.TRANSFORM_3D
        cloud.use_custom_data = bend
        cloud.use_colors = bend
        var display := MultiMeshInstance3D.new()
        display.name = item.name
        if bend:
            var flex: Dictionary = row.foliage
            var changed := item.mesh.duplicate() as ArrayMesh
            for slot in changed.get_surface_count():
                var material := bend_material(item.get_active_material(slot), flex, local.origin.y)
                if not material: continue
                changed.surface_set_material(slot, material)
                fields.append(material)
            cloud.mesh = changed
            display.extra_cull_margin = max_scale * float(flex.sway)
        else:
            cloud.mesh = item.mesh
        cloud.instance_count = poses.size()
        for i in poses.size():
            cloud.set_instance_transform(i, poses[i] * local)
            if bend:
                cloud.set_instance_color(i,Color.WHITE)
                cloud.set_instance_custom_data(i, tints[i])
        display.multimesh = cloud
        group.add_child(display)
    group.set_meta("fields", fields)
    source.free()
    if collision:
        _body(group, row, poses)
    return group

## Static wind study or externally sampled phase. Zero vector returns to rest.
static func wind(group: Node3D, horizontal: Vector2, phase := 0.0) -> int:
    if not group or not group.has_meta("fields"):
        return 0
    var materials: Array = group.get_meta("fields")
    var w := horizontal.limit_length(1.0)
    for material in materials:
        material.set_shader_parameter("wind", Vector3(w.x, phase, w.y))
    return materials.size()

## The surface, moving in the wind. Null for glass and lamps, which stay as they are.
static func bend_material(source: Material, flex: Dictionary, height: float) -> ShaderMaterial:
    var surface := source as BaseMaterial3D
    var material := ShaderMaterial.new()
    if source == Handmade.MIXED:
        material.shader = WindMixed
        for map in ["stuffs_shade","stuffs_normal"]:
            material.set_shader_parameter(map, Handmade.MIXED.get_shader_parameter(map))
    elif surface and not surface.transparency and not surface.emission_enabled:
        material.shader = Wind
        Handmade.lay(material, surface)
        if surface.albedo_texture:
            material.set_shader_parameter("grain", surface.albedo_texture)
            material.set_shader_parameter("printed", true)
        material.set_shader_parameter("paint", surface.albedo_color)
        material.set_shader_parameter("finish", surface.roughness)
        material.set_shader_parameter("metal", surface.metallic)
    else:
        return null
    material.set_shader_parameter("height_curve", Vector3(flex.base,flex.tip,flex.sway))
    material.set_shader_parameter("origin_height", height)
    return material
