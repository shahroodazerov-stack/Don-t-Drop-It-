## Verify glTF scenes without an editor or import cache. Use --packed after import
## to check the ResourceLoader path as well. Example from game/
## godot --headless --script check.gd -- 01_vehicles
extends SceneTree

var problems: Array[String] = []
var checked := 0
var triangles := 0
var verbose := false
var packed := false
var names: Dictionary = {}
var entries: Dictionary = {}

func fail(path: String, why: String) -> void:
    problems.append(path + " " + why)

func verify(path: String) -> void:
    var scene: Node
    var slug := path.get_file().get_basename()
    if names.has(slug.left(4)):
        fail(path, "duplicate ID")
    names[slug.left(4)] = true
    if packed:
        var data = load(path)
        if not data is PackedScene:
            fail(path, "missing PackedScene")
            return
        scene = data.instantiate()
    else:
        var doc := GLTFDocument.new()
        var state := GLTFState.new()
        if doc.append_from_file(path, state) != OK:
            fail(path, "invalid GLB")
            return
        scene = doc.generate_scene(state)
    if scene == null:
        fail(path, "empty root")
        return
    var meshes := scene.find_children("*", "MeshInstance3D", true, false)
    if scene is MeshInstance3D:
        meshes.append(scene)
    if not meshes.size():
        fail(path, "no meshes")
    var faces := 0
    for node in meshes:
        var mesh: Mesh = node.mesh
        if mesh == null or mesh.get_surface_count() == 0 or not mesh.get_aabb().is_finite():
            fail(path, "empty mesh or nonfinite bounds")
            continue
        for i in mesh.get_surface_count():
            if not mesh.surface_get_material(i):
                fail(path, "missing material")
            var arrays := mesh.surface_get_arrays(i)
            for channel in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
                var paint := mesh.surface_get_material(i) as BaseMaterial3D
                if channel==Mesh.ARRAY_COLOR and paint and (paint.albedo_texture or paint.albedo_color!=Color.WHITE): continue # painted by its material instead
                if arrays[channel] == null or arrays[channel].is_empty():
                    fail(path, "missing channel %d" % channel)
            var count = arrays[Mesh.ARRAY_INDEX].size() if arrays[Mesh.ARRAY_INDEX] != null else arrays[Mesh.ARRAY_VERTEX].size()
            if count < 3 or count % 3 != 0:
                fail(path, "non-triangular geometry")
            faces += int(count / 3)
    if entries.has(path):
        var record: Dictionary = entries[path]
        if not packed and faces != int(record.triangles):
            fail(path, "triangle count %d vs %d" % [faces, record.triangles])
        for group in ["anchors", "pivots"]:
            for key in record[group]:
                var actual = ("Mount_" if group == "anchors" else "") + key
                var item := scene.find_child(actual, true, false) as Node3D
                if not item:
                    fail(path, "missing node " + actual)
                    continue
                var xyz: Array = record[group][key]
                var position := Vector3.ZERO
                while item != scene and item:
                    position = item.transform * position
                    item = item.get_parent() as Node3D
                if not item or position.distance_to(Vector3(xyz[0],xyz[1],xyz[2])) > 0.0001:
                    fail(path, "offset node " + actual + " " + str(position))
    if verbose:
        print(slug, " ", faces, " triangles")
        scene.print_tree_pretty()
    triangles += faces
    checked += 1
    scene.free()

func scan(dir: String) -> void:
    for sub in DirAccess.get_directories_at(dir):
        scan(dir.path_join(sub))
    for file in DirAccess.get_files_at(dir):
        if file.ends_with(".glb"):
            verify(dir.path_join(file))

func _initialize() -> void:
    var folder := "res://art"
    var expected := 0
    for arg in OS.get_cmdline_user_args():
        if arg == "--verbose": verbose = true
        elif arg == "--packed": packed = true
        elif arg.is_valid_int(): expected = int(arg)
        else: folder = folder.path_join(arg)
    if DirAccess.dir_exists_absolute("res://catalog"):
        for file in DirAccess.get_files_at("res://catalog"):
            if not file.ends_with(".json"): continue
            for entry in JSON.parse_string(FileAccess.get_file_as_string("res://catalog/" + file)):
                entries["res://" + entry.file.trim_prefix("game/")] = entry
    scan(folder)
    if checked == 0 or expected > 0 and checked != expected:
        fail(folder, "wrong file count %d" % checked)
    for msg in problems:
        printerr(msg)
    print("CHECKED ",checked," MODELS | ",triangles," TRIANGLES | ",problems.size()," ERRORS")
    quit(0 if problems.is_empty() else 1)
