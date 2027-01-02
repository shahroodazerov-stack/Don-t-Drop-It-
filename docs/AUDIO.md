# Sound of the valley

[Music](../game/audio/music) · [Ambient beds](../game/audio/ambience) · [Cue directory](../game/audio/bank.gd) · [Mixer](../game/audio/mixer.gd) · [Audio source and editing recipes](../authoring/audio)

Every cut used here starts with original audio generated with Sound for this project. The source folder contains 98 lossless FLAC files. Editors can change the cuts, layers, instrument balance between cues, crossfades and pitch without re-recording. The score is mixed stereo material. Separate instrument tracks are unavailable.

The 162 runtime files use 48 kHz Ogg Vorbis with import settings stored beside each file. Godot loops 40 of them. The other 122 play once per trigger. The installer and game only need the files under `game`.

## Roadside shows

The seven mechanical replies share their recordings with the rest of the town. The cuckoo borrows a wooden gate and a latch. A gull, two cloth snaps and a pair of wooden knocks give the pelican his laugh. [The edit list](../authoring/audio/midway.py) specifies every cut. Each mix is mono. On the road, the reply comes from the side of the show after the horn or letter handoff. Turning the brass key in the garage plays a close version on the Effects bus.

### The Milk Round

[The three cats](../authoring/audio/creamery.py) borrow the lamb’s voice and the chapel bells. Each mew has a separate tape speed curve. Stroke a cat in the garage and hear the Bluebell’s idling engine mixed with a snore, fluttering at about 23 pulses per second.

### The roadside workshops

[Workdays](../authoring/audio/workdays.py) cuts another 20 mono effects from the same recordings. The two strikes of the drum at the village fête are 441 ms apart, matching the motion of the two mallets. The thump from the mill press lands as the wooden heart separates from the board. The passing truck can sound the horn at an angler to wake the fishing reel.

[Location sound](../game/play/foley.gd) checks which contacts the animation has crossed since the last frame. A passing sound can play once per workshop on a run. It waits for a fresh contact after a jump in time. It gives way to a slipping load or a more urgent caption. The close animal calls come from the animal's position or the bed of the truck. All of these sounds use the Effects fader.

Run `godot --headless --path game -s res://tests/location_sound.gd` to check contacts, duplicate triggers, warning priority, resets and the boat's answer to the horn.

## Instrumental score

| Title | Cue | Metre | Tempo | Length |
|---|---|---|---:|---:|
| [First Light](../game/audio/music/first_light.ogg) | Workshop | 4/4 | 106 | 1:10 |
| [Six Little Hairpins](../game/audio/music/switchback.ogg) | Uplands | 4/4 | 140 | 1:22 |
| [Tiptoe over Timber](../game/audio/music/hairpins.ogg) | Bear country | 4/4 | 120 | 1:20 |
| [Salt on the Mirrors](../game/audio/music/brine.ogg) | Coast | 4/4 | 114 | 1:03 |
| [Loose Change](../game/audio/music/iron.ogg) | Magnetic cargo | 4/4 | 144 | 1:07 |
| [The Last Cattle Grid](../game/audio/music/arroyo.ogg) | Canyon | 4/4 | 120 | 1:04 |
| [Powder Blue](../game/audio/music/drifts.ogg) | Snow | 3/4 | 128 | 1:29 |
| [Lamps at Eleven](../game/audio/music/lanterns.ogg) | Night | 4/4 | 98 | 1:18 |
| [Right of Parade](../game/audio/music/fete.ogg) | Festival | 4/4 | 144 | 0:53 |
| [Air Mail](../game/audio/music/orbit.ogg) | Launch site | 4/4 | 120 | 1:04 |

The 10 loops total 710.59 seconds. Each is cut on a bar grid with a separate crossfade length in [loops.json](../authoring/audio/loops.json). The columns are start time in seconds, number of bars and overlap in seconds. [music.json](../authoring/audio/music.json) holds beats per minute, beats per bar, title and the intended setting. The editor writes a short repeat across each seam to the scratch directory for listening checks.

## Mixer

Keep one mixer alive across scene changes. The master hard limiter has a ceiling of −1 dB. Five independent buses feed it. The three short result cues temporarily lower the music.

```gdscript
const Mixer := preload("res://audio/mixer.gd")
var mix := Mixer.new()

func _ready() -> void:
    add_child(mix)
    mix.music(&"switchback")
    mix.environment(&"uplands", &"stream")
    mix.engine(1)
    mix.play(&"start")

func _physics_process(delta: float) -> void:
    mix.drive(delta, 7.5, .6, &"gravel", true, false)
```

* **Vehicle** — Feed speed in metres per second, throttle, surface key, wheel contact and braking to `drive`. Three overlapping petrol recordings follow revs. The diesel, electric and motorcycle voices use a continuous pitch curve. Tyre rumble, wind and skids follow ground contact and speed. Call `park()` to release the motor, road and cargo.
* **Effects** — Call `sustain` for a snore, a magnetic field or a crossing bell. Use a linear level and a playback speed. Call `release` to fade one out. For short events `play`, `varied` and `spatial` use dB. Positional events use world-space coordinates. A gap in seconds prevents impact chatter.
* **Environment** — Supply a primary and optional secondary bed. The final argument layers in rain from 0 to 1. Woodshop, meadow, conifers, running water, quay, canyon, snow, dusk, market, hangar and weather have distinct mixes.
* **Interface** — Paper, stamps, tools, the lift, coins and latches have separate triggers. The result stings are `winner`, `flop` and `unlock`.
* **Music** — Use the file stem as a key. `music(&"")` fades out. Set `paused` to soften the score and ambience and freeze continuous vehicle sounds.

## Rebuild from the repository root

Use Python 3 with NumPy, SciPy, soundfile and pyloudnorm. Install FFmpeg with libvorbis and libmp3lame. Godot 4.8 reads the checked-in imports directly.

```sh
set -e
export OPENBLAS_NUM_THREADS=1
for script in master score-mix audiofx ambience cargofx worldfx passing uifx midway workdays creamery voices
do
    python "authoring/audio/$script.py"
done
godot4.8 --headless --path game --import
python authoring/audio/audioimport.py
godot4.8 --headless --path game --import
godot4.8 --headless --path game -s audio/check_mix.gd
```

The rebuild replaces the game Ogg files and cue index. Edited 24-bit WAVs go into `.scratch/audio-mix` and listening MP3s into `.scratch/album`. Vorbis stream serial numbers may differ on each export. Compare decoded samples for identical toolchains. A fresh rebuild from the FLACs produced identical decoded audio in all 124 cues during the first release.
