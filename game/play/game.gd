## Runtime entry point. Use pointer coordinates in the same canvas units as
## the drawn buttons. Touch steering and pedals can be pressed at once.
extends "res://play/actions.gd"
const ORBIT_SCREENS:=["shop","fleet","ticket","studio","photo"]
var touch_owner:=-1
var pointer_position:=Vector2.ZERO

func _input(event:InputEvent) -> void:
    if not bindings or closed or shutter or view in ["splash","packing"]:return
    bindings.note(event)
    if hide_ui:
        if event.is_pressed():
            Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
            hide_ui=false
        return
    if event is InputEventKey:
        if event.pressed:_key(event)
    elif event is InputEventJoypadButton and event.pressed:
        _pad_button(event.button_index)
    elif event is InputEventMouseButton:
        if event.device==InputEvent.DEVICE_ID_EMULATION:return
        var p:Vector2=ui.to_page(event.position)
        if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
            var step:=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
            if view in ORBIT_SCREENS:
                orbit(Vector2.ZERO,step*.108)
            else:navigate_book(step)
        elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            _pointer(p,event.pressed,event.button_index==MOUSE_BUTTON_RIGHT)
    elif event is InputEventMouseMotion:
        if event.device==InputEvent.DEVICE_ID_EMULATION:return
        _move(ui.to_page(event.position))
    elif event is InputEventScreenTouch:
        if event.device==InputEvent.DEVICE_ID_EMULATION:return
        touch_active=true
        _touch(event.index,ui.to_page(event.position),event.pressed,event.canceled)
    elif event is InputEventScreenDrag:
        if event.device==InputEvent.DEVICE_ID_EMULATION:return
        var p:Vector2=ui.to_page(event.position)
        if event.index==touch_owner:_move(p)
        elif event.index in bindings.touches:bindings.touches[event.index]=_drive_button(p)
    elif event is InputEventMagnifyGesture and view in ORBIT_SCREENS:
        orbit(Vector2.ZERO,-log(maxf(.01,event.factor)))

func _drive_button(p:Vector2) -> String:
    for tag:String in ui.drive_buttons:
        var r:Rect2=ui.drive_buttons[tag]
        if r.has_point(p):return tag
    return ""

func _touch(index:int,p:Vector2,pressed:bool,canceled:bool) -> void:
    if not pressed:
        bindings.touches.erase(index)
        if index==touch_owner:
            if canceled:press_reset()
            else:_pointer(p,false)
            touch_owner=-1
        return
    if view=="drive":
        var control:=_drive_button(p)
        if control:
            bindings.touches[index]=control
            return
    if touch_owner==-1:
        touch_owner=index
        _pointer(p,true)

func _pointer(p:Vector2,pressed:bool,secondary:=false) -> void:
    ui.pointer(p)
    var target:=ui.target_at(p)
    if pressed:
        if typing and target!="search":edit_search(false)
        if view=="drive":
            bindings.mouse_drive=_drive_button(p)
            if bindings.mouse_drive:return
        if secondary:target=""
        ui.down=target
        pressed_tag=target
        ui.press_at=p
        pointer_position=p
        if target.begins_with("slider."):slider(target,p.x)
        if target.begins_with("preview.") and (int(target.get_slice(".",1))!=part_id or
            (part in ["spring","engine","strap","assist"] and not barn.service.pointer)):
            preview(int(target.get_slice(".",1)))
        rotating=not target and view in ORBIT_SCREENS
        return
    var tag:=pressed_tag
    var moved:=drag
    var was_orbiting:=rotating
    bindings.mouse_drive=""
    press_reset()
    if was_orbiting:return
    if tag.begins_with("slider."):
        slider(tag,p.x,true)
        return
    if tag.begins_with("preview.") or tag.begins_with("preview_part."):
        if moved and Rect2(ui.preview_focus-Vector2(67.,62.),Vector2(134.,124.)).has_point(p):
            if part_id!=profile.build[part]:fit()
        return
    if tag and target==tag:command(tag)

func _move(p:Vector2) -> void:
    ui.pointer(p)
    if bindings.mouse_drive:bindings.mouse_drive=_drive_button(p)
    if pressed_tag.begins_with("slider."):slider(pressed_tag,p.x)
    if view=="shop" and pressed_tag.begins_with("preview") and (p-ui.press_at).length()>22.:drag=true
    if rotating:
        orbit((p-pointer_position)*.006,.0)
    pointer_position=p
    var shape:=Input.CURSOR_DRAG if drag else (Input.CURSOR_POINTING_HAND if ui.hover else Input.CURSOR_ARROW)
    if Input.get_current_cursor_shape()!=shape:Input.set_default_cursor_shape(shape)

func _driving_action(action:String) -> void:
    match action:
        "pause":pause_game()
        "camera":
            if view=="drive":command("view")
        "photo":toggle_photo()
        "recover":
            if view=="drive":rescue()

func _key(event:InputEventKey) -> void:
    var code:=int(event.physical_keycode if event.physical_keycode!=KEY_NONE else event.keycode)
    if typing:
        if code in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER,KEY_TAB]:
            edit_search(false)
            get_viewport().set_input_as_handled()
        return
    if capture_key:
        if event.echo:return
        if code==KEY_ESCAPE and capture_key!="pause":
            capture_key=""
            return
        if bindings.remap(capture_key,code):
            var changed:=capture_key
            capture_key=""
            ui.focus_item("bind."+changed)
            mix.varied(&"write",-8.)
        else:deny("That key is reserved. Try another.")
        return
    if code==KEY_F11 and not event.echo:
        adjust("fullscreen",1)
        return
    if code==KEY_F3 and not event.echo:
        ui.debug=not ui.debug
        return
    if code==KEY_F1 and not event.echo:
        if view=="help":go_back()
        elif view in ["garage","jobs","ticket","opening","drive","loading","pause"]:
            if view in ["drive","loading"]:pause_game()
            command("help")
        return
    if code==KEY_ESCAPE:
        if not event.echo:go_back()
        return
    var action:=str(bindings.actions.get(code,""))
    if view in ["drive","loading"]:
        if event.echo:return
        if view=="loading" and code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:command("skip")
        else:_driving_action(action)
        return
    if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
        if not event.echo:command(ui.focus_default())
        return
    if code==KEY_TAB:
        ui.navigate(Vector2.LEFT if event.shift_pressed else Vector2.RIGHT,true)
    elif view in ["freight","collection"] and (code==KEY_SLASH or (code==KEY_F and event.ctrl_pressed)):
        command("search")
        get_viewport().set_input_as_handled()
    elif view=="pause" and action=="pause":
        if not event.echo:resume()
    elif view in ["photo","paid","crash","pause","studio"] and action=="photo":
        if not event.echo:toggle_photo()
    elif view=="crash" and action=="recover":
        if not event.echo:rescue()
    elif code in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:
        navigate_book(-1 if code in [KEY_PAGEUP,KEY_BRACKETLEFT] else 1)
    elif view in ORBIT_SCREENS and code in [KEY_PLUS,KEY_EQUAL,KEY_MINUS,KEY_KP_ADD,KEY_KP_SUBTRACT]:
        command("minus" if code in [KEY_MINUS,KEY_KP_SUBTRACT] else "plus")
    elif view=="print" and code in [KEY_LEFT,KEY_RIGHT]:
        navigate_book(-1 if code==KEY_LEFT else 1)
    elif view=="print" and code==KEY_F:
        command("hide")
    elif view=="photo" and code in Bindings.MENU:return
    elif view in ORBIT_SCREENS and event.shift_pressed and code in Bindings.MENU:
        orbit(Bindings.MENU[code]*.19,.0)
    elif code in Bindings.MENU:
        _direction(Bindings.MENU[code])

func _direction(axis:Vector2) -> void:
    var focus:=ui.focus_default()
    if view=="photo" and axis.x and profile.safari.nearby:
        change_focus(int(axis.x))
        return
    if axis.x and focus.begins_with("slider."):
        adjust(focus.get_slice(".",1),int(axis.x))
    else:ui.navigate(axis)

func _pad_button(button:int) -> void:
    if capture_key:
        if button==JOY_BUTTON_B:capture_key=""
        return
    if typing:
        edit_search(false)
        return
    if view in ["drive","loading"]:
        if view=="loading" and button==JOY_BUTTON_A:command("skip")
        else:_driving_action(Bindings.PAD_PRESS.get(button,""))
        return
    match button:
        JOY_BUTTON_A:command(ui.focus_default())
        JOY_BUTTON_START:
            if view=="pause":resume()
            else:command(ui.focus_default())
        JOY_BUTTON_B:go_back()
        JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER:
            var n:=-1 if button==JOY_BUTTON_LEFT_SHOULDER else 1
            if view=="photo":command("plus" if n>0 else "minus")
            else:navigate_book(n)
        JOY_BUTTON_X:
            if view in ["shop","fleet"]:command("fit")
            elif view=="studio":command("demo")
            elif view=="photo":command("hide")
        JOY_BUTTON_Y:
            if view in ["photo","studio","ticket","shop","fleet"]:center_camera()
        _:
            if button in Bindings.D_PAD:_direction(Bindings.D_PAD[button])

func _process(dt:float) -> void:
    super(dt)
    if view!="photo" or shutter or closed:return
    var pan:=Vector2.ZERO
    for code in Bindings.MENU:
        if Input.is_physical_key_pressed(code):pan+=Bindings.MENU[code]
    var up:=int(Input.is_physical_key_pressed(KEY_E))-int(Input.is_physical_key_pressed(KEY_Q))
    var zoom_delta:=bindings.axis(JOY_AXIS_TRIGGER_LEFT)-bindings.axis(JOY_AXIS_TRIGGER_RIGHT)
    if pan or up or zoom_delta:orbit(pan.limit_length()*dt*2.,zoom_delta*dt,up*dt)

func _exit_tree() -> void:
    if is_instance_valid(mix):mix.stop_all()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)
