## Runtime sound for the workshop and the road. All event names live in bank.gd.
## Add one mixer under the game root and keep it alive across scene switches.
extends Node

const Bank := preload("res://audio/bank.gd")
const FADERS := [&"Master", &"Music", &"Vehicle", &"Effects", &"Environment", &"Interface"]
const MIN_DB := -67.0
const SILENCE := 0.0005
const VOICES := 24
const SPATIAL := 12
const TOYS := [&"teacup", &"cuckoo", &"skipper", &"hatbox", &"barrel", &"reel", &"planetarium"]
const MAX_LOOPS := 18
const SURFACES := [&"blacktop", &"cobbles", &"gravel", &"ice", &"planks"]
const BEDS := [&"uplands", &"garage", &"pines", &"ridge", &"market", &"canyon", &"dusk", &"harbour", &"stream", &"hangar", &"rain"]
const MOTORS := [&"petrol_idle", &"petrol_mid", &"petrol_top", &"motorbike", &"diesel", &"electric"]
const DIESELS := [8,9,10,11,12,13,14,16,19,22,23]
const ELECTRIC := [18,20,21,24]

class Layer:
    var player: AudioStreamPlayer
    var gain := 0.0
    var target := 0.0
    var speed := 1.0
    var rate := 3.0
    var paused := false
    var pitch := 1.0

var active := {}
var samples := {}
var ones: Array[AudioStreamPlayer] = []
var points: Array[AudioStreamPlayer3D] = []
var cooldown := {}
var now := 0.0
var song := &""
var hush := 0.0
var last_shift := -5.0
var rpm := 0.0
var current_gear := 1
var paused := false
var quiet := false
var road := &""
var motor := &""
var rng := RandomNumberGenerator.new()
var dynamic_range := 1.0

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    rng.randomize()
    for i in VOICES:
        var voice := AudioStreamPlayer.new()
        voice.name = "OneShot%d" % i
        add_child(voice)
        ones.push_back(voice)
    for i in SPATIAL:
        var source := AudioStreamPlayer3D.new()
        source.name = "Location%d" % i
        source.max_distance = 63.0
        source.unit_size = 7.0
        source.max_db = 0.0
        source.panning_strength = 1.45
        source.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
        add_child(source)
        points.push_back(source)

func volume(bus: StringName, value: float) -> void:
    var idx := AudioServer.get_bus_index(bus)
    if idx < 0:
        return
    var level := clampf(value, 0.0, 1.0)
    AudioServer.set_bus_mute(idx, level <= .001)
    AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(.0001, level)))

## 0 is clear, 1 is under a pillow. The music holds its breath with the player.
func muffle(amount: float) -> void:
    var filter := AudioServer.get_bus_effect(AudioServer.get_bus_index(&"Music"), 1) as AudioEffectFilter
    filter.cutoff_hz = 20000. * pow(.03, clampf(amount * 1.7, 0., 1.))

func stream(key: StringName) -> AudioStreamOggVorbis:
    if not samples.has(key):
        var path := Bank.path(key)
        if path.is_empty():
            push_error("Unknown sound " + str(key))
            return null
        var source := load(path) as AudioStreamOggVorbis
        if not source:
            return null
        samples[key] = source
    return samples[key]

func _allow(key: StringName, gap: float) -> bool:
    if quiet or float(cooldown.get(key, -1.0)) > now:
        return false
    if gap > 0.0:
        cooldown[key] = now + gap
    return true

## Gain is in dB, pitch 1 is the source pitch. A gap limits repeated triggers.
func play(key: StringName, db := -4.0, pitch := 1.0, gap := .045) -> void:
    if not _allow(key, gap):
        return
    var clip := stream(key)
    if not clip or clip.loop:
        return
    var selected := ones[0]
    for p in ones:
        if not p.playing:
            selected = p
            break
        if p.volume_db < selected.volume_db:
            selected = p
    selected.stop()
    selected.bus = Bank.bus(key)
    selected.stream = clip
    selected.volume_db = clampf(db, MIN_DB, 0.0)
    selected.pitch_scale = clampf(pitch, .3, 2.5)
    selected.play()
    if Bank.FOLDER[key] == &"jingles":
        hush = maxf(hush, clip.get_length() - .55)

func varied(key: StringName, db := -4.0, variation := .055, gap := .1) -> void:
    play(key, db, 1.0 + rng.randf_range(-variation, variation), gap)

func spatial(key: StringName, location: Vector3, db := -3.0, pitch := 1.0, gap := .15) -> void:
    if not _allow(key, gap):
        return
    var clip := stream(key)
    if not clip or clip.loop:
        return
    for source in points:
        if source.playing:
            continue
        source.bus = Bank.bus(key)
        source.stream = clip
        source.global_position = location
        source.volume_db = db
        source.pitch_scale = pitch
        source.play()
        return

## The same mechanism is near enough to touch in the workshop.
func windup(zone: int, where := Vector3.INF) -> void:
    if zone < 0 or zone >= TOYS.size(): return
    var key: StringName = TOYS[zone]
    if where.is_finite():
        spatial(key, where, -.5, 1., .86)
    else:
        play(key, -8., 1.045, .68)

func release(key: StringName, rate := 6.0) -> void:
    if active.has(key):
        var entry: Layer = active[key]
        entry.target = 0
        entry.rate = rate

## Keep calling with a changing gain or pitch, or call once for a fixed loop.
func sustain(key: StringName, gain: float, pitch := 1.0, rate := 8.0) -> void:
    if gain < SILENCE or quiet:
        release(key, rate)
        return
    if not active.has(key):
        if active.size() >= MAX_LOOPS:
            return
        var clip := stream(key)
        if not clip or not clip.loop:
            return
        var new_layer := Layer.new()
        var p := AudioStreamPlayer.new()
        p.name = "Loop_" + str(key)
        p.stream = clip
        p.bus = Bank.bus(key)
        p.volume_db = MIN_DB
        p.pitch_scale = pitch
        add_child(p)
        p.play()
        new_layer.player = p
        new_layer.pitch = pitch
        active[key] = new_layer
    var entry: Layer = active[key]
    entry.target = clampf(gain, 0, 1)
    entry.rate = maxf(rate, .1)
    entry.speed = clampf(pitch, .35, 2.8)

func music(key: StringName, strength := .74) -> void:
    if key != &"" and not Bank.SONGS.has(key):
        push_error("Unknown score " + str(key))
        return
    if song != key and song != &"":
        release(song, 3.1)
    song = key
    if song != &"":
        sustain(song, strength, 1.0, 2.35)

func environment(primary: StringName, secondary := &"", wet := 0.0) -> void:
    for k: StringName in BEDS:
        var amount := .385 if k == primary else (.236 if k == secondary else .0)
        if k == &"rain":
            amount = maxf(amount, .53 * wet)
        sustain(k, amount, 1.0, 2.3)

func _motor(vehicle: int) -> StringName:
    if vehicle in ELECTRIC:
        return &"electric"
    if vehicle in DIESELS:
        return &"diesel"
    return &"motorbike" if vehicle == 2 else &"petrol"

## Get the sounds of a drive ready while the job loads. A browser unpacks a whole
## clip the first time it plays, and pulling away starts a dozen at once.
func warm(vehicle: int) -> void:
    var own := str(_motor(vehicle))
    for key: StringName in Bank.FOLDER:
        if Bank.FOLDER[key] in [&"road", &"wheel", &"cargo"] or key in MOTORS and str(key).begins_with(own):
            var clip := stream(key)
            if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(clip):
                AudioServer.register_stream_as_sample(clip)

func engine(vehicle: int) -> void:
    motor = _motor(vehicle)
    rpm = 0
    last_shift = now
    current_gear = 1
    for k: StringName in MOTORS:
        release(k)

## Supply speed in metres per second. Road texture and the sound of the
## transmission are independent. The gear bands overlap to prevent hunting.
func drive(delta: float, speed: float, throttle: float, surface: StringName, grounded := true, braking := false) -> void:
    if motor == &"":
        return
    var v := absf(speed)
    var load_factor := clampf(absf(throttle), 0, 1)
    var high := 4.1 + (current_gear - 1) * 3.82
    var low := high - 5.15
    var previous := current_gear
    if now - last_shift >= .4 and motor != &"electric":
        if v > high and current_gear < 5:
            current_gear += 1
        elif v < low and current_gear > 1:
            current_gear -= 1
    if current_gear != previous:
        last_shift = now
        if current_gear > previous:
            varied(&"shift", -13)
    var power := clampf((v - (current_gear - 1) * 3.25) / 6.2 + load_factor * .27, 0, 1)
    if motor == &"electric":
        power = clampf(v * .057 + load_factor * .108, 0, 1)
    if not grounded:
        power = maxf(power, load_factor * .94)
    rpm = lerpf(rpm, power, 1.0 - exp(-delta * 8.6))
    var dip := .78 + .22 * clampf((now - last_shift) * 4.4, 0, 1)
    var volume0 := (.32 + .166 * load_factor - .146 * rpm) * dip
    if motor == &"petrol":
        var low_mix := 1.0 - smoothstep(.11, .56, rpm)
        var high_mix := smoothstep(.46, .937, rpm)
        var mid_mix := maxf(0.0, 1.0 - low_mix - high_mix)
        sustain(&"petrol_idle", volume0 * sqrt(low_mix), .88 + rpm * 1.46, 12)
        sustain(&"petrol_mid", volume0 * sqrt(mid_mix), .638 + rpm * .742, 12)
        sustain(&"petrol_top", volume0 * sqrt(high_mix), .532 + rpm * .62, 12)
    else:
        sustain(motor, volume0 * (.67 if motor == &"electric" else 1.), .734 + rpm * 1.033)
    sustain(&"slipstream", smoothstep(3, 21, v) * .39, .78 + v * .024)
    if surface not in SURFACES:
        surface = &"gravel"
    if road != surface:
        release(road)
        road = surface
    var noise := smoothstep(0.05, 9.0, v) * .436 if grounded else 0.0
    var strength := .57 if surface == &"planks" else 1.
    sustain(surface, noise * strength, clampf(.5 + .062 * v, .5, 1.81))
    if braking and grounded and v > 8.0:
        varied(&"squeal" if surface in [&"cobbles", &"blacktop"] else &"scrape", -8.0, .06, 1.4)

func park() -> void:
    road = &""
    motor = &""
    for k: StringName in active:
        if Bank.FOLDER[k] not in [&"music", &"ambience"]:
            release(k)

func stop_all() -> void:
    for k: StringName in active:
        var entry: Layer = active[k]
        entry.player.stop()
        entry.player.queue_free()
    active.clear()
    for p in ones:
        p.stop()
    for p in points:
        p.stop()
    cooldown.clear()
    motor = &""
    road = &""
    song = &""
    hush = 0.

func _process(delta: float) -> void:
    now += delta
    hush = maxf(0., hush - delta)
    var target := .146 if paused else (1.0 - smoothstep(0., .31, hush) * .74)
    dynamic_range = lerpf(dynamic_range, target, 1.0 - exp(-delta * (16 if hush > 0 else 4)))
    for k: StringName in active.keys():
        var entry: Layer = active[k]
        var p := entry.player
        var w := 1.0 - exp(-delta * entry.rate)
        entry.gain = lerpf(entry.gain, entry.target, w)
        if entry.target == 0 and entry.gain < SILENCE:
            active.erase(k)
            p.stop()
            p.queue_free()
            continue
        var hold := paused and p.bus != &"Music" and p.bus != &"Environment"
        if hold != entry.paused:
            p.stream_paused = hold
            entry.paused = hold
        var gain := entry.gain
        if p.bus == &"Music":
            gain *= dynamic_range
        elif paused:
            gain *= .23
        # Keep integrating the fade even if this particular step is too
        # small to hear. Each volume write replaces an entire bus routing.
        var volume_db := maxf(MIN_DB, linear_to_db(gain)) if not quiet else MIN_DB
        if absf(p.volume_db - volume_db) > .02:
            p.volume_db = volume_db
        entry.pitch = lerpf(entry.pitch, entry.speed, w)
        if absf(p.pitch_scale - entry.pitch) > .0001:
            p.pitch_scale = entry.pitch

    # In Godot 4.8 the audio server retires replaced bus details after two
    # game frames. On a busy CPU or a fast replay a mix callback can outlive
    # both. Let any such callback finish before the next cleanup. Never hold
    # the driver lock while changing a player or loading a sound.
    if not OS.has_feature("web"):
        AudioServer.lock()
        AudioServer.unlock()
