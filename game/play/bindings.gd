## User-configurable physical keys. Driving also supports the arrow keys
## unless the player has explicitly assigned them to another action.
extends RefCounted
const Profile:=preload("res://play/profile.gd")
const DEFAULT:= {"gas":KEY_W,"brake":KEY_S,"left":KEY_A,"right":KEY_D,
    "brace":KEY_SPACE,"horn":KEY_H,"park":KEY_SHIFT,"backview":KEY_B,
    "camera":KEY_C,"photo":KEY_P,"recover":KEY_R,"pause":KEY_ESCAPE}
const ARROWS:= {"gas":KEY_UP,"brake":KEY_DOWN,"left":KEY_LEFT,"right":KEY_RIGHT}
const PAD:= {"gas":"RT","brake":"LT","left":"Stick L","right":"Stick R","brace":"A",
    "horn":"X","park":"B","backview":"LB","camera":"Y","photo":"D-pad up","recover":"D-pad down","pause":"Start"}
const PAD_PRESS:={JOY_BUTTON_START:"pause",JOY_BUTTON_Y:"camera",JOY_BUTTON_DPAD_UP:"photo",JOY_BUTTON_DPAD_DOWN:"recover",
    JOY_BUTTON_A:"brace",JOY_BUTTON_X:"horn"}
const PAD_HOLD:={"brace":JOY_BUTTON_A,"horn":JOY_BUTTON_X,"park":JOY_BUTTON_B,"backview":JOY_BUTTON_LEFT_SHOULDER}
const MENU:={KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,
    KEY_W:Vector2.UP,KEY_S:Vector2.DOWN,KEY_A:Vector2.LEFT,KEY_D:Vector2.RIGHT}
const D_PAD:={JOY_BUTTON_DPAD_LEFT:Vector2.LEFT,JOY_BUTTON_DPAD_RIGHT:Vector2.RIGHT,
    JOY_BUTTON_DPAD_UP:Vector2.UP,JOY_BUTTON_DPAD_DOWN:Vector2.DOWN}
var save:Profile
var gamepad:=false
var last_device:=-1
var axis_time:=.0
var stick_dir:=Vector2.ZERO
var assigned:={}
var touches:={}
var _pressure:={}
## A tap can start and end in one rendered frame, especially on the web.
## Keep it until the simulation has actually seen it. A cancelled touch never fires.
var _unsampled:={}
var _taps:={}
var _pulse_until:=0
var _pulse_strength:=.0
var actions:={}

func _init(profile:Profile) -> void:
    save=profile
    var devices:=Input.get_connected_joypads()
    if devices:last_device=int(devices[0])
    # A hand-edited or interrupted key swap must not strand a driving action.
    # Invalid mappings roll back as a set, keeping the rest of the profile.
    var used:={}
    for action:String in DEFAULT:
        var key=save.keys.get(action,DEFAULT[action])
        if not key is int or not valid(action,key) or used.has(key):
            save.keys.clear()
            break
        used[key]=true
    _map()

static func valid(key:String,code:int) -> bool:
    if not DEFAULT.has(key) or code<=KEY_NONE or code>=KEY_UNKNOWN:return false
    if code in [KEY_F1,KEY_F3,KEY_F11,KEY_F12,KEY_TAB]:return false
    return code!=KEY_ESCAPE or key=="pause"

func _map() -> void:
    assigned.clear()
    actions.clear()
    for tag in DEFAULT:
        var key:=int(save.keys.get(tag,DEFAULT[tag]))
        assigned[tag]=key
        actions[key]=tag
    for tag in ARROWS:
        if not actions.has(ARROWS[tag]):actions[ARROWS[tag]]=tag

func remap(key:String,code:int) -> bool:
    if not valid(key,code):return false
    var other:=str(actions.get(code,""))
    if other and assigned[other]==code:
        if not valid(other,assigned[key]):return false
        save.keys[other]=assigned[key]
    save.keys[key]=code
    _map()
    save.save()
    return true

func reset() -> void:
    save.keys.clear()
    _map()
    save.save()

func key_name(action:String,real_key:=false) -> String:
    if gamepad and not real_key:return PAD.get(action,"A")
    var code:=int(assigned.get(action,KEY_UNKNOWN))
    if code==KEY_ESCAPE:return "Esc"
    if code==KEY_SHIFT:return "Shift"
    if code==KEY_SPACE:return "Space"
    if DisplayServer.get_name() in ["headless","web"]:return OS.get_keycode_string(code)
    var local:=DisplayServer.keyboard_get_keycode_from_physical(code)
    return OS.get_keycode_string(local if local!=KEY_NONE else code)

func note(event:InputEvent) -> void:
    if event is InputEventJoypadMotion:
        if absf(event.axis_value)<.22:return
        last_device=event.device
        gamepad=true
    elif event is InputEventJoypadButton:
        last_device=event.device
        gamepad=true
    elif event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
        gamepad=false
    elif event is InputEventMouseMotion and event.relative.length()>=2.:gamepad=false

func axis(index:JoyAxis) -> float:
    if last_device<0:return .0
    var amount:=Input.get_joy_axis(last_device,index)
    var epsilon:=.062 if index>=JOY_AXIS_TRIGGER_LEFT else .167
    return signf(amount)*maxf(0.,absf(amount)-epsilon)/(1.-epsilon)

func navigation(dt:float) -> Vector2:
    axis_time=maxf(.0,axis_time-dt)
    var input:=Vector2(axis(JOY_AXIS_LEFT_X),axis(JOY_AXIS_LEFT_Y))
    var aim:=Vector2.ZERO
    if input.length()>.48:
        aim=Vector2(signf(input.x),0.) if absf(input.x)>absf(input.y) else Vector2(.0,signf(input.y))
    if aim!=stick_dir:
        stick_dir=aim
        axis_time=.343
        return aim
    if axis_time<=.0:
        axis_time=.152
        return aim
    return Vector2.ZERO

func _digital(action:String) -> bool:
    if last_device>=0 and PAD_HOLD.has(action) and Input.is_joy_button_pressed(last_device,PAD_HOLD[action]):return true
    for key in actions:
        if actions[key]==action and Input.is_physical_key_pressed(key):return true
    return false

func held(action:String) -> bool:
    return touch_held(action) or _digital(action)

func steer() -> float:
    var right:=float(_digital("right"))
    var left:=float(_digital("left"))
    for finger in touches:
        match touches[finger]:
            "left":left=maxf(left,_pressure.get(finger,1.))
            "right":right=maxf(right,_pressure.get(finger,1.))
    return clampf(axis(JOY_AXIS_LEFT_X)+right-left,-1.,1.)

func strength(action:String) -> float:
    if held(action):return 1.
    var trigger:=JOY_AXIS_TRIGGER_RIGHT if action=="gas" else JOY_AXIS_TRIGGER_LEFT
    return maxf(.0,axis(trigger))

## Starting a vibration replaces the current one. A coin or a rut must
## never cut off a jump, a rescue or a collision.
func _pulse(amount:float,ms:int,now:int) -> bool:
    if now<_pulse_until and amount<=_pulse_strength:return false
    _pulse_strength=amount
    _pulse_until=now+ms
    return true

func rumble(amount:float,seconds:=.134) -> void:
    if not save.prefs.rumble:return
    var now:=Time.get_ticks_msec()
    if OS.has_feature("mobile") and (not gamepad or last_device<0):
        # Keep road texture and individual coins on the gamepad. A handset
        # is best saved for the cues a driver needs to feel through a thumb.
        if amount<.15 or not _pulse(amount,maxi(100,roundi(seconds*600.)),now):return
        Input.vibrate_handheld(roundi(seconds*300.),clampf(amount,.1,1.))
    elif last_device>=0 and _pulse(amount,roundi(seconds*1000.),now):
        Input.start_joy_vibration(last_device,amount*.69,amount,seconds)

func touch_held(key:String) -> bool:
    for finger in touches:
        if touches[finger]==key:return true
    return false

func contact(index:int,action:String,pressure:=1.) -> void:
    if touches.get(index,"")!=action:
        if action:_unsampled[index]=action
        else:_unsampled.erase(index)
    touches[index]=action
    _pressure[index]=pressure

func release(index:int,canceled:bool) -> void:
    if not canceled and _unsampled.has(index):press(_unsampled[index])
    _unsampled.erase(index)
    touches.erase(index)
    _pressure.erase(index)

func press(action:String) -> void:
    _taps[action]=true

func tapped(action:String) -> bool:
    return _taps.has(action)

func tapped_axis() -> float:
    return float(tapped("right"))-float(tapped("left"))

func sampled() -> void:
    _unsampled.clear()
    _taps.clear()

func stop() -> void:
    touches.clear()
    _pressure.clear()
    sampled()
    stick_dir=Vector2.ZERO
    axis_time=0.
    _pulse_until=0
    if last_device>=0:Input.stop_joy_vibration(last_device)
