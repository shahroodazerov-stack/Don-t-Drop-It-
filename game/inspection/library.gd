## Shared metadata and model loader. Does not instantiate a vehicle or start a game.
class_name DeliveryLibrary
extends RefCounted

const Pigment := preload("res://inspection/pigment.gd")
var pigment := Pigment.new()
var match_colors := Pigment.needed()
const PATH := "res://catalog/"
var assets: Dictionary = {}
var books: Array[String] = []
var packed := true

func _init(use_imported := true) -> void:
    packed = use_imported
    var files := DirAccess.get_files_at(PATH)
    files.sort()
    for file in files:
        if not file.ends_with(".json"):
            continue
        books.append(file.get_basename())
        for entry in JSON.parse_string(FileAccess.get_file_as_string(PATH + file)):
            assets[int(entry.id)] = entry

func instance(id: int) -> Node3D:
    var model := _read(id)
    return pigment.apply(model, grain(assets[id])) if model and match_colors else model

## Fingerprints and stitches keep their real size, so a small thing or a person
## shows a finer grain than a house does.
static func grain(entry: Dictionary) -> float:
    if entry.has("avatar_scale") or entry.has("mount"): return 4.0
    return clampf(1.8/maxf(.1,float(entry.size.max())),1.,4.)

func _read(id: int) -> Node3D:
    if not assets.has(id):
        return null
    var file: String = "res://" + assets[id].file.trim_prefix("game/")
    if packed:
        var scene: PackedScene = load(file) as PackedScene
        if not scene:
            return null
        return scene.instantiate() as Node3D
    var doc := GLTFDocument.new()
    var state := GLTFState.new()
    if doc.append_from_file(file, state) != OK:
        return null
    return doc.generate_scene(state) as Node3D

static func vector(values: Array) -> Vector3:
    return Vector3(float(values[0]), float(values[1]), float(values[2]))

