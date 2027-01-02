## Runtime entry point. Use pointer coordinates in the same canvas units as
## the drawn buttons. Touch steering and pedals can be pressed at once.
extends "res://play/actions.gd"
const ORBIT_SCREENS:=["shop","fleet","ticket","studio","photo"]
const BOOK_SCREENS:=["jobs","help","collection","freight","shelf","wildlife","licenses","album","print"]
const MOUSE:=-2 # -1 means no contact owns the menu
var pointer_position:=Vector2.ZERO
var pinch_position:=Vector2.ZERO
var swipe_armed:=false

func _input(event:InputEvent) -> void:
    if not bindings or closed or phone_upright or shutter or view in ["splash","packing"]:return
    # The same contact must never arrive again as a virtual click.
    if event.device==InputEvent.DEVICE_ID_EMULATION and (event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag):return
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
        var p:Vector2=ui.to_page(event.position)
        if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
            var step:=-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1
            if view in ORBIT_SCREENS:
                orbit(Vector2.ZERO,step*.108)
            else:navigate_book(step)
        elif event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            _touch(MOUSE,p,event.pressed,event.canceled,event.button_index==MOUSE_BUTTON_RIGHT)
    elif event is InputEventMouseMotion:
        var p:Vector2=ui.to_page(event.position)
        if MOUSE in bindings.touches:_control(MOUSE,p)
        elif touch_owner<0:_move(p)
    elif event is InputEventScreenTouch:
        touch_active=true
        if view=="drive" and event.pressed and ui.drive_buttons.is_empty():
            ui.layout_pedals()
        _touch(event.index,ui.to_page(event.position),event.pressed,event.canceled)
    elif event is InputEventScreenDrag:
        var p:Vector2=ui.to_page(event.position)
        if pinch_owner>=0 and event.index in [touch_owner,pinch_owner]:_pinch(event.index,p)
        elif event.index==touch_owner:_move(p)
        elif event.index in bindings.touches:_control(event.index,p)
    elif event is InputEventMagnifyGesture and view in ORBIT_SCREENS and pinch_owner<0:
        orbit(Vector2.ZERO,-log(maxf(.01,event.factor)))

## Raw touchscreens report each finger separately. Change the lens by
## the ratio of their spans, without orbiting when both move together.
func _pinch(index:int,p:Vector2) -> void:
    var before:=maxf(56.,pointer_position.distance_to(pinch_position))
    if index==touch_owner:pointer_position=p
    else:pinch_position=p
    var after:=maxf(56.,pointer_position.distance_to(pinch_position))
    if before!=after:orbit(Vector2.ZERO,log(before/after))

## Treat the arrows as one continuous pad. The middle is neutral, the inner
## edge feathers the wheel and the body of either arrow gives full lock.
## Pedals keep their hold through a small slip, but roll straight to a neighbour.
func _control(index:int,p:Vector2) -> bool:
    var pads:=ui.drive_buttons
    var old:String=bindings.touches.get(index,"")
    var action:=""
    var nearest:=14.*14.
    for tag:String in pads:
        var r:Rect2=pads[tag]
        if r.has_point(p):
            action=tag
            break
        var gap:=p.distance_squared_to(p.clamp(r.position,r.end))
        if tag==old and gap<32.*32.:
            action=tag
            nearest=.0
        elif gap<nearest:
            action=tag
            nearest=gap
    if action in ["left","right"] and pads.has("left") and pads.has("right"):
        var x0:float=pads.left.get_center().x
        var x1:float=pads.right.get_center().x
        var amount:=inverse_lerp(x0,x1,p.x)*2.-1.
        var strength:=smoothstep(.08,.73,absf(amount))
        action="left" if amount<0. else "right"
        bindings.contact(index,action if strength>0. else "",strength)
        return true
    if not action and not bindings.touches.has(index):return false
    bindings.contact(index,action)
    return true

func _touch(index:int,p:Vector2,pressed:bool,canceled:bool,secondary:=false) -> void:
    if not pressed or canceled:
        if index in bindings.touches:
            bindings.release(index,canceled)
            return
        if pinch_owner>=0 and index in [touch_owner,pinch_owner]:
            if canceled:
                press_reset()
                return
            # Either thumb can keep orbiting from where it was, without
            # jumping the camera or tapping whatever was underneath.
            if index==touch_owner:
                touch_owner=pinch_owner
                pointer_position=pinch_position
            pinch_owner=-1
            return
        if index==touch_owner:
            if canceled:press_reset()
            else:_pointer(p,false)
        return
    if view=="drive" and not secondary and _control(index,p):return
    if touch_owner==-1:
        touch_owner=index
        _pointer(p,true,secondary)
    elif rotating and pinch_owner<0 and index>=0 and touch_owner>=0 and index!=touch_owner:
        if not ui.target_at(p):
            pinch_owner=index
            pinch_position=p
    elif index>=0 and touch_owner>=0 and view in BOOK_SCREENS:
        # A second finger cancels the page turn and the card underneath.
        press_reset()

## Cards and the paper around them both turn a page. Keep the edges
## clear for system gestures and leave buttons and search to their taps.
func _can_swipe(p:Vector2,tag:String) -> bool:
    if touch_owner<0 or view not in BOOK_SCREENS or typing:return false
    if tag and tag.get_slice(".",0) not in ["job","show","prize","trail","enlarge"]:return false
    if p.x<56. or p.x>ui.w-56. or p.y<44. or p.y>ui.h-76.:return false
    match view:
        "collection","freight","shelf":return matches.size()>capacity()
        "album":return album.pages()>1
        "print":return album.entries.size()>1
        "licenses":return licenses.size()>1
    return true

## Once a finger leaves the tap area it cannot open a card, even if
## it comes back over the same one. A vertical drag stays cancelled.
func _book_drag(p:Vector2) -> bool:
    if touch_owner<0 or view not in BOOK_SCREENS:return false
    if drag:return true
    var travel:=p-ui.press_at
    if travel.length_squared()<30.*30.:return false
    if absf(travel.y)>absf(travel.x):swipe_armed=false
    drag=true
    pressed_tag=""
    ui.down=""
    ui.hover=""
    ui.queue_redraw()
    return true

func _pointer(p:Vector2,pressed:bool,secondary:=false) -> void:
    if not pressed and _book_drag(p):
        var travel:=p-ui.press_at
        var horizontal:=absf(travel.x)>maxf(106.,ui.w*.075) and absf(travel.x)>1.6*absf(travel.y)
        press_reset()
        if swipe_armed and horizontal:navigate_book(1 if travel.x<0. else -1)
        return
    ui.pointer(p)
    var target:=ui.target_at(p)
    if pressed:
        swipe_armed=_can_swipe(p,target)
        if typing and target!="search":edit_search(false)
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
    press_reset()
    if was_orbiting or (tag=="wind" and moved):return
    if tag.begins_with("slider."):
        slider(tag,p.x,true)
        return
    if tag.begins_with("preview.") or tag.begins_with("preview_part."):
        if moved and Rect2(ui.preview_focus-Vector2(67.,62.),Vector2(134.,124.)).has_point(p):
            if part_id!=profile.build[part]:fit()
        return
    if tag and target==tag:command(tag)

func _move(p:Vector2) -> void:
    if _book_drag(p):return
    ui.pointer(p)
    if pressed_tag.begins_with("slider."):slider(pressed_tag,p.x)
    if view=="shop" and pressed_tag.begins_with("preview") and (p-ui.press_at).length()>22.:drag=true
    if pressed_tag=="wind" and view=="letters":
        if (p-ui.press_at).length_squared()>100.:drag=true
        if drag:ui.theatre.drag(p.x-pointer_position.x)
    if rotating:
        orbit((p-pointer_position)*.006,.0)
    pointer_position=p
    var shape:=Input.CURSOR_DRAG if drag else (Input.CURSOR_POINTING_HAND if ui.hover else Input.CURSOR_ARROW)
    if Input.get_current_cursor_shape()!=shape:Input.set_default_cursor_shape(shape)

func _driving_action(action:String) -> void:
    match action:
        "pause":pause_game()
        "gas","brake","left","right","brace","horn":
            if view=="drive":bindings.press(action)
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
    elif view=="photo" and action=="horn" and journey.visits.shop:
        if not event.echo:command("clockwork")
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
        JOY_BUTTON_RIGHT_STICK:
            if view=="photo":command("clockwork")
        JOY_BUTTON_Y:
            if view in ["photo","studio","ticket","shop","fleet"]:center_camera()
        _:
            if button in Bindings.D_PAD:_direction(Bindings.D_PAD[button])

func _process(dt:float) -> void:
    super(dt)
    if view!="photo" or shutter or closed:return
    journey.visits.run(clampf(dt,.0,.12),journey.camera.position,mix)
    var pan:=Vector2.ZERO
    for code in Bindings.MENU:
        if Input.is_physical_key_pressed(code):pan+=Bindings.MENU[code]
    var up:=int(Input.is_physical_key_pressed(KEY_E))-int(Input.is_physical_key_pressed(KEY_Q))
    var zoom_delta:=bindings.axis(JOY_AXIS_TRIGGER_LEFT)-bindings.axis(JOY_AXIS_TRIGGER_RIGHT)
    if pan or up or zoom_delta:orbit(pan.limit_length()*dt*2.,zoom_delta*dt,up*dt)
    if journey.picture_side:journey.sitter.sit_for_picture(journey.camera,journey.picture_side,framed_print)

func _exit_tree() -> void:
    get_viewport().disable_3d=original_3d_disabled
    if is_instance_valid(mix):mix.stop_all()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    Input.set_default_cursor_shape(Input.CURSOR_ARROW)
