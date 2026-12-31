## Exercise the input map, window notifications and real bus output at runtime.
## Run with the Dummy audio driver. The argument --qa keeps all saves in memory.
extends SceneTree
const Game:=preload("res://play/game.gd")
const Start:=preload("res://main.tscn")
const Mixer:=preload("res://audio/mixer.gd")
var game:Game
var failed:=0
var checks:=0
var watched:={}
var peaks:={}
var output:=""
var sound:=PackedVector2Array()
var old_accumulated:bool

func _initialize() -> void:
    call_deferred("run")

func verify(result:bool,code:String) -> void:
    checks+=1
    if result:return
    failed+=1
    push_error("Input test — "+code)

func send(code:Key,down:bool) -> void:
    var input:=InputEventKey.new()
    input.keycode=code
    input.physical_keycode=code
    input.pressed=down
    Input.parse_input_event(input)
    Input.flush_buffered_events()

func press(code:Key) -> void:
    send(code,true)
    send(code,false)

func capture() -> void:
    for key in watched:
        var tap:AudioEffectCapture=watched[key]
        var count:=tap.get_frames_available()
        if count<=0:continue
        var x:=tap.get_buffer(count)
        if key==&"Master" and output:sound.append_array(x)
        var largest:float=peaks[key]
        for pair in x:
            largest=maxf(largest,maxf(absf(pair.x),absf(pair.y)))
        peaks[key]=largest

func wait_for(screen:String) -> bool:
    var deadline:=Time.get_ticks_msec()+30000
    while game.view!=screen and Time.get_ticks_msec()<deadline:
        await process_frame
        capture()
    verify(game.view==screen,"expected %s, got %s"%[screen,game.view])
    return game.view==screen

func play_for(seconds:float) -> void:
    var deadline:=Time.get_ticks_msec()+int(seconds*1000.)
    while Time.get_ticks_msec()<deadline:
        await process_frame
        capture()

func run() -> void:
    var args:=OS.get_cmdline_user_args()
    if "--qa" not in args:
        quit(2)
        return
    if args.size()>1:output=args[1]
    old_accumulated=Input.use_accumulated_input
    Input.use_accumulated_input=false
    for key in Mixer.FADERS:
        var tap:=AudioEffectCapture.new()
        tap.buffer_length=2.
        var i:=AudioServer.get_bus_index(key)
        verify(i>=0,"bus "+key)
        AudioServer.add_bus_effect(i,tap)
        watched[key]=tap
        peaks[key]=0.
    game=Start.instantiate()
    root.add_child(game)
    if await wait_for("opening"):
        await play_for(.57)
        press(KEY_ENTER)
        verify(game.view=="packing","first launch drives")
        game.home()
        if await wait_for("garage"):
            await play_for(.5)
            press(KEY_ENTER)
            if await wait_for("loading"):
                await play_for(.68)
                press(KEY_ENTER)
                if await wait_for("drive"):await drive()
    print("Master and five buses peak levels ",peaks)
    for key in Mixer.FADERS:
        var i:=AudioServer.get_bus_index(key)
        AudioServer.remove_bus_effect(i,AudioServer.get_bus_effect_count(i)-1)
        verify(peaks[key]>.0001 and is_finite(peaks[key]),"audible "+key)
    verify(peaks[&"Master"]<1.,"unclipped output")
    if output and sound.size()>0:
        var data:=PackedByteArray()
        data.resize(sound.size()*4)
        for n in sound.size():
            data.encode_s16(4*n,roundi(clampf(sound[n].x,-1.,1.)*32767.))
            data.encode_s16(4*n+2,roundi(clampf(sound[n].y,-1.,1.)*32767.))
        var wav:=AudioStreamWAV.new()
        wav.format=AudioStreamWAV.FORMAT_16_BITS
        wav.mix_rate=roundi(AudioServer.get_mix_rate())
        wav.stereo=true
        wav.data=data
        verify(wav.save_to_wav(output)==OK,"save mix")
    Input.use_accumulated_input=old_accumulated
    print("Live input and audio ",checks," checks, ",failed," issues.")
    if failed:
        game.mix.stop_all()
        await play_for(.1)
        quit(1)
    else:game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func drive() -> void:
    var d:=game.journey.d
    verify(game.profile.path.is_empty(),"test isolation")
    await play_for(.67)
    verify(d.time==.0,"start clock waits for driver")
    send(KEY_W,true)
    await play_for(.97)
    verify(game.bindings.held("gas") and d.v>1.7,"hold gas")
    send(KEY_D,true)
    await play_for(.203)
    verify(game.bindings.steer()>.8 and absf(d.steering)>.005,"steering")
    send(KEY_D,false)
    send(KEY_LEFT,true)
    await play_for(.133)
    verify(game.bindings.steer()<-.8,"arrow steering")
    send(KEY_LEFT,false)
    d.twist.pay(3.,"Test")
    d.twist.charged=true
    send(KEY_SPACE,true)
    await play_for(.35)
    verify(d.twist.boosts==1 and d.twist.tip>=3.,"boost banks the pile")
    send(KEY_SPACE,false)
    send(KEY_H,true)
    await play_for(.391)
    send(KEY_H,false)
    await play_for(.51)
    press(KEY_P)
    var before:=d.time
    await play_for(.28)
    verify(game.view=="photo" and d.time==before,"photo stops clock")
    press(KEY_P)
    var v:=d.v
    send(KEY_W,false)
    send(KEY_S,true)
    await play_for(.55)
    verify(d.v<v,"brake")
    send(KEY_S,false)
    press(KEY_ESCAPE)
    before=d.time
    await play_for(.31)
    verify(game.view=="pause" and d.time==before,"pause")
    press(KEY_ESCAPE)
    send(KEY_UP,true)
    await play_for(.69)
    verify(game.view=="drive" and d.time>before+.34,"resume with arrows")
    send(KEY_UP,false)
    game.bindings.remap("gas",KEY_Z)
    send(KEY_Z,true)
    await play_for(.186)
    verify(game.bindings.strength("gas")>.99,"physical key after remap")
    send(KEY_Z,false)
    await play_for(.17)
    verify(game.bindings.strength("gas")<.01,"physical key up")
