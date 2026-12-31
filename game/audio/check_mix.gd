## Run with godot --headless --path game -s audio/check_mix.gd after importing.
extends SceneTree
const Mixer := preload("res://audio/mixer.gd")
const Bank := Mixer.Bank
var errors := 0
var checks := 0

func _init() -> void:
    call_deferred("test")

func expect(ok: bool, clue: String) -> void:
    checks += 1
    if not ok:
        push_error(clue)
        errors += 1

func test() -> void:
    var mix := Mixer.new()
    root.add_child(mix)
    mix.set_process(false)
    var total := .0
    var ones := 0
    var loops := 0
    for bus: StringName in Mixer.FADERS:
        var index := AudioServer.get_bus_index(bus)
        expect(index >= 0, str(bus))
        if index >= 0:
            mix.volume(bus, .5)
            expect(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(index)),.5), str(bus))
            mix.volume(bus, 1.)
    expect(AudioServer.get_bus_effect_count(0) > 0, "Master limiter")
    for key: StringName in Bank.FOLDER:
        var clip := mix.stream(key)
        expect(clip != null, str(key))
        if not clip:
            continue
        var length := clip.get_length()
        expect(is_finite(length) and length > .04, str(key) + " length")
        expect(clip.loop == (Bank.FOLDER[key] in Bank.LOOP), str(key) + " loop")
        if Bank.SONGS.has(key):
            expect(clip.get_bpm() > 0 and clip.get_bar_beats() == (3 if key == &"drifts" else 4), str(key) + " pulse")
            total += length
        if clip.loop:
            mix.sustain(key, .6)
            mix._process(.15)
            loops += 1
            expect(mix.active.has(key), str(key) + " play")
            if mix.active.has(key):
                var p: AudioStreamPlayer = mix.active[key].player
                expect(p.playing and p.bus == Bank.bus(key), str(key) + " bus")
            mix.release(key)
            mix._process(2.0)
            expect(not mix.active.has(key), str(key) + " stop")
        else:
            mix.play(key)
            ones += 1
            expect(mix.ones[0].stream == clip and mix.ones[0].playing, str(key) + " one shot")
            mix.ones[0].stop()
    mix.stop_all()
    mix.music(&"switchback")
    mix.environment(&"uplands", &"stream", .2)
    for id in range(1,25):
        mix.engine(id)
        for step in 200:
            var t := step * .01
            var v := 21.0 * sin(t * PI * .5)
            mix.drive(1.0 / 60.0, v, float(t < 1), Mixer.SURFACES[(step / 40) % 5], step != 90, t > 1)
            mix._process(1.0 / 60.0)
            expect(mix.active.size() <= Mixer.MAX_LOOPS, "Loop count")
            for key in mix.active:
                var p:AudioStreamPlayer = mix.active[key].player
                expect(is_finite(p.volume_db) and is_finite(p.pitch_scale) and p.pitch_scale > 0.0, str(key))
        mix.park()
        mix._process(2.0)
    # Small per-frame adjustments at high refresh rates must add up
    # even when individual steps would be too small to hear.
    mix.sustain(&"blacktop", .5, 1.)
    mix._process(3.)
    var wheels: AudioStreamPlayer = mix.active[&"blacktop"].player
    mix.sustain(&"blacktop", .51, 1.002, 2.)
    for frame in 480:
        mix._process(1. / 240.)
    expect(absf(wheels.volume_db - linear_to_db(.51)) < .025, "Gentle fade")
    expect(absf(wheels.pitch_scale - 1.002) < .00015, "Gentle pitch change")
    mix.paused = true
    mix._process(.06)
    expect(wheels.stream_paused, "Tyres silent on pause")
    expect(not mix.active[&"uplands"].player.stream_paused, "Room tone on pause")
    mix.paused = false
    mix._process(.06)
    expect(not wheels.stream_paused, "Tyres resume on the same layer")
    mix.play(&"winner")
    mix._process(.22)
    expect(mix.dynamic_range < .48, "Score under fanfare")
    mix._process(4)
    expect(mix.dynamic_range > .94, "Score recovery")
    mix.spatial(&"bird", Vector3(1,3,8))
    expect(mix.points[0].playing, "Positional sound")
    mix.stop_all()
    expect(mix.active.is_empty(), "Shutdown")
    mix.queue_free()
    await process_frame
    await process_frame
    print("Sound check ", Bank.FOLDER.size(), " imports | ", loops, " loops | ", ones, " one-shots | ", snappedf(total,.01), " seconds of score | ", checks, " checks | ", errors, " errors")
    quit(1 if errors else 0)
