## Own a single save, a single persistent audio mixer and one active 3D world.
## Transitions are explicit so going back never opens a second delivery.
extends Node
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
const Profile:=preload("res://play/profile.gd")
const Bindings:=preload("res://play/bindings.gd")
const Room:=preload("res://play/barn.gd")
const Rig:=preload("res://play/rig.gd")
const Course:=preload("res://play/course.gd")
const Encounter:=preload("res://play/encounters.gd")
const Journey:=preload("res://play/journey.gd")
const Gallery:=preload("res://play/gallery.gd")
const Mixer:=preload("res://audio/mixer.gd")
const Bank:=preload("res://audio/bank.gd")
const Border:=preload("res://play/print_border.gd")
const Paper:=preload("res://ui/interface.gd")
const STEP:=1./60.
const PAUSED:=["settings","pause","help","photo","stamps","letters","confirm","credits","licenses"]
const PLAYING:=["drive","loading","crash","paid"]
const MODES:=["garage","opening","ticket","jobs","freight","shop","fleet","shelf","collection"]
const CATEGORIES:=["Any cargo","The big four","Animals","Edible","Furniture","Fragile","Farm",
    "Construction","Industrial","Liquids","Hazardous","Oversized","Valuables","Science","Strange","Oddities","Milestones"]
var sharpness:=preload("res://play/sharpness.gd").new()
var db:Assets
var depot:Depot
var profile:Profile
var board:Board
var bindings:Bindings
var mix:=Mixer.new()
var overlay:=CanvasLayer.new()
var ui:=Paper.new()
var barn:Room
var gallery:Gallery
var journey:Journey
var scene:Node3D
var view:="splash"
var qa:=false
var touch_mode:=false
var phone_upright:=false
# The browser page has already brought the truck four fifths of the way.
var boot_start:=.8 if OS.has_feature("web") else .0
var boot_progress:=boot_start
var boot_stage:=0
var card_since:=0
var original_3d_disabled:=false
var timestamp:=.0
var current_order:Dictionary={}
var order_id:=0
var loan:=false
var spec:Dictionary
var route:Course
var expected:=0
var can_switch:=false
var load_ratio:=.0
var route_pack:JavaScriptObject
var packing_start:=.0
var ticket_from:="garage"
var ledger:=preload("res://play/ledger.gd").new()
var calls:Array[int]=[]
var bench_from:="garage"
var stack:=[]
var zone:=0
var filter:=0
var choosing_drive:=false
var drive_style:=""
var query:=""
var page:=0
var typing:=false
var freight_done:=0
var matches:=[]
var showing:=1
var new_only:=false
var slots:=[]
var parts:=[]
var part:="spring"
var part_page:=0
var part_id:=45
var saved_slot:="spring"
var pack:Dictionary={}
var rotating:=false
var drag:=false
var tip_extra:=""
var hold_step:=.0
var ready_to_drive:=false
var pressed_tag:=""
var touch_owner:=-1
var pinch_owner:=-1
var stars_given:=0
var post_delay:=.0
var settings_tab:=0
var lesson:=0
var capture_key:=""
var confirm_for:=""
var resume_screen:=""
var framed_print:=false
var border:Border
var hide_ui:=false:
    set(value):
        hide_ui=value
        if value and framed_print and view=="photo":
            _print_frame(profile.safari.framed(journey.camera,journey.earth))
        elif not value:_clear_frame()
var shutter:=false
var letter_id:=0
var album:=preload("res://play/postcards.gd").new()
var radio_last:=&"first_light"
var license_page:=0
var licenses:Array=[]
var pilot
var touch_active:=false
var menu_music:=&"first_light"
var closed:=false
var armed:=false
var replay:=false
var rush:=false
var rush_pay:Dictionary={}
var real_time:=.0
const RaceMail:=preload("res://play/race_mail.gd")
var invitation:={}
var copying:=false

func _ready() -> void:
    qa="--qa" in OS.get_cmdline_user_args()
    if qa:album.directory="user://qa-%d/postcards/"%OS.get_process_id()
    # A browser already waits for the screen. A second limit makes fast screens stutter.
    Engine.max_fps=0 if OS.has_feature("web") else 90
    name="DontDropIt"
    add_child(mix)
    overlay.name="Interface"
    overlay.layer=5
    add_child(overlay)
    overlay.add_child(ui)
    ui.setup(self)
    ui.new_sheet("splash")
    original_3d_disabled=get_viewport().disable_3d
    _cover()
    if DisplayServer.get_name()!="headless":
        if not OS.has_feature("web") and not OS.has_feature("mobile"):
            get_window().min_size=Vector2i(768,432)
        get_window().grab_focus()
    get_tree().auto_accept_quit=false
    get_window().size_changed.connect(_resized)
    _resized()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    _boot_options()

func _print_frame(creature:int) -> void:
    if view!="photo" or not framed_print or border:return
    border=Border.new()
    overlay.add_child(border)
    border.compose(self,creature)

func _clear_frame() -> void:
    if border:
        border.free()
        border=null

func _boot_options() -> void:
    touch_mode=DisplayServer.is_touchscreen_available() and (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"))
    if OS.has_feature("web") and not touch_mode:
        var browser:=JavaScriptBridge.get_interface("window")
        if browser:touch_mode=browser.matchMedia("(pointer: coarse)").matches
    var prefs:=ConfigFile.new()
    if qa or prefs.load(Profile.FILE)!=OK:return
    for bus:StringName in Mixer.FADERS:
        var level=prefs.get_value("options",bus,1.)
        if level is float and is_finite(level):mix.volume(bus,level)
    if prefs.get_value("options","fullscreen",false) and DisplayServer.get_name()!="headless":
        get_window().mode=Window.MODE_FULLSCREEN

## Both loading cards completely cover the camera. Avoid rendering the
## half-built world underneath on every frame. Shaders and model loading
## still count toward the minimum time someone has to read the card.
func _cover() -> void:
    card_since=Time.get_ticks_msec()
    get_viewport().disable_3d=true

func _reading(seconds:float) -> bool:
    return not qa and maxf(timestamp,(Time.get_ticks_msec()-card_since)*.001)<seconds

func _boot() -> void:
    match boot_stage:
        0:
            if ui.shown_frames<1 and DisplayServer.get_name()!="headless":return
            mix.music(&"first_light")
            mix.environment(&"garage",&"uplands")
        1:
            db=Assets.new()
            if db.assets.size()!=1500:
                problem("The model index is incomplete. Open the project with the whole game folder included.")
                return
            depot=Depot.new(db)
            board=Board.new(db,depot)
        2:
            profile=Profile.new(depot,"" if qa else Profile.FILE)
            profile.read()
            if OS.has_feature("web"):
                invitation=RaceMail.read(str(JavaScriptBridge.get_interface("window").location.hash),board)
            if not qa:profile.counter.connect_phone()
            bindings=Bindings.new(profile)
            _settings()
            order_id=profile.selected if board.all.has(profile.selected) and profile.available(board.all[profile.selected]) else profile.next_order()
            zone=Board.page(order_id)
        3:
            if not _new_home():return
        4:
            if _reading(.86):return
            screen("opening","start")
            ui.veil=.72
    boot_stage+=1
    boot_progress=lerpf(boot_start,1.,minf(1.,boot_stage/4.))

func _resized() -> void:
    # Distances measured before a rotation no longer map to this page.
    if rotating and touch_owner>=0:press_reset()
    if OS.has_feature("web"):
        # A phone can rotate while a route loads, or mid-corner. Check the
        # actual hint in our web page so a plain Godot export still works.
        var turn=JavaScriptBridge.get_interface("document").getElementById("turn")
        phone_upright=turn!=null and turn.offsetHeight>0
        if phone_upright:
            press_reset()
            if bindings:bindings.stop()
    if profile:sharpness.start(get_viewport(),int(profile.prefs.graphics),view=="photo")

func _settings() -> void:
    if not profile:return
    var prefs:=profile.prefs
    for bus:StringName in Mixer.FADERS:mix.volume(bus,prefs[bus])
    var root:=get_viewport()
    var quality:=int(prefs.graphics)
    root.mesh_lod_threshold=[3.9,1.95,1.23][quality]
    if journey:sharpness.apply(root,quality,view=="photo")
    else:sharpness.start(root,quality)
    root.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
    if barn:
        barn.sky.configure(quality)
        barn.sky.env.fog_enabled=prefs.mist
    if journey and journey.camera:journey.options()
    if DisplayServer.get_name()!="headless" and not qa:
        var full:bool=get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
        if prefs.fullscreen!=full:
            get_window().mode=Window.MODE_FULLSCREEN if prefs.fullscreen else Window.MODE_WINDOWED

func _new_home() -> bool:
    if barn:return true
    _free_scene()
    db.trim()
    barn=Room.new()
    scene=barn
    add_child(barn)
    if not barn.install(profile,view=="splash"):
        _free_scene()
        problem("The garage could not be assembled. Check the model import log.")
        return false
    _settings()
    _ambience()
    return true

func _free_scene() -> void:
    # Keep in-flight progress on a manual restart or a return to the garage.
    if journey and journey.phase==Journey.DRIVING and journey.started:
        profile.save()
    if is_instance_valid(scene):scene.free()
    scene=null
    journey=null
    barn=null
    gallery=null
    mix.paused=false
    mix.park()

func _ambience() -> void:
    mix.music(menu_music)
    mix.environment(&"garage",&"uplands")

func problem(message:String) -> void:
    push_error(message)
    ui.render_error=message
    screen("error","home")

func screen(key:String,primary:="") -> void:
    var prev:=view
    if prev in ["album","print"] and key not in ["album","print","stamps","letters"]:album.release()
    if prev=="drive" and key in ["pause","photo"] and journey and journey.d.twist and journey.d.twist.kind=="sling":
        var order:=journey.d.twist.errand
        order.lunch.relax(order)
    view=key
    if key=="packing":_cover()
    elif prev=="packing" or prev=="splash":get_viewport().disable_3d=original_3d_disabled
    if journey and (key=="photo" or prev=="photo"):
        sharpness.apply(get_viewport(),int(profile.prefs.graphics),key=="photo")
    if barn and barn.nell and key not in ["opening","garage"]:barn.nell.hide()
    ui.new_sheet(key,primary)
    ui.signal_time=.0 if key!="drive" else ui.signal_time
    ui.hint=""
    ui.toast=""
    timestamp=.0
    if key=="paid" and prev not in ["photo","letters"]:
        post_delay=.0
        stars_given=0
    capture_key=""
    press_reset()
    hide_ui=false
    typing=false
    ui.visible=true
    if key=="paid" and prev not in ["photo","paid","letters"]:
        profile.counter.delivered(real_time)
    if key!=prev:Input.set_default_cursor_shape(Input.CURSOR_ARROW)
    mix.paused=key in PAUSED and journey!=null
    if bindings:
        bindings.stop()
        if bindings.gamepad:ui.via_keys=true
    if key=="drive" and prev!="photo":ui.incident=.0

func press_reset() -> void:
    touch_owner=-1
    pinch_owner=-1
    drag=false
    rotating=false
    ui.down=""
    pressed_tag=""

func popup(key:String,primary:="back") -> void:
    stack.append([view,ui.focus_default()])
    screen(key,primary)

func pop() -> void:
    if stack.is_empty():
        home()
        return
    var last:Array=stack.pop_back()
    screen(last[0],last[1])

func home() -> void:
    stack.clear()
    if gallery or journey:ui.veil=.83
    if not _new_home():return
    if not profile.available(board.all.get(order_id,board.orders[0])) or order_id>=1000 and order_id<3000:order_id=profile.selected
    barn.rebuild(profile.build)
    barn.display_prize()
    barn.goto(Room.HOME)
    zone=Board.page(order_id)
    _ambience()
    screen("garage","go")
    if not profile.save_problem.is_empty():ui.notice(profile.save_problem,Paper.RUST,4.1)

func confirm(what:String) -> void:
    confirm_for=what
    popup("confirm","cancel")

func _notification(event:int) -> void:
    if event==NOTIFICATION_WM_CLOSE_REQUEST:
        quit_now()
    if event in [NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
        if qa:return
        if profile:profile.save()
        press_reset()
        if bindings:bindings.stop()
        if view in ["drive","loading"] and journey:pause_game()

func quit_now() -> void:
    if closed:return
    closed=true
    if profile:profile.save()
    if bindings:bindings.stop()
    if mix:mix.stop_all()
    # Allow the audio server to release decoder references on its mix thread.
    var tree:=get_tree()
    await tree.create_timer(.073,true,false,true).timeout
    tree.quit()

func is_pad() -> bool:
    return bindings!=null and bindings.gamepad

func touch() -> bool:
    return touch_mode or touch_active or (profile and profile.prefs.touch)

func touch_held(tag:String) -> bool:
    return bindings.touch_held(tag)

func key_name(tag:String,physical:=false) -> String:
    if touch() and not physical and not is_pad():
        return {"gas":"Go","brake":"Brake","horn":"Horn","brace":"Boost"}.get(tag,"Button")
    return bindings.key_name(tag,physical)

func jobs() -> void:
    if not _new_home():return
    stack.clear()
    barn.rebuild(profile.build)
    barn.goto(Room.BOARD)
    if not profile.open(zone):zone=Board.page(profile.selected)
    var job:Dictionary=board.all.get(order_id,board.orders[0])
    var key:=int(job.key) if Board.page(order_id)==zone and (order_id<56 or order_id>=3000) else (3000 if zone==Board.SPECIAL_PAGE else zone*8)
    screen("jobs","job."+str(key))
    mix.varied(&"page",-8.)

func turn_ticket(id:int)->void:
    if view!="ticket" or id not in calls or id==order_id:return
    if not profile.available(board.all[id]):return
    _select_ticket(board.all[id],ticket_from,false)

func activate_order(id:int,source:="garage",direct:=false,after:=-1) -> void:
    if not board.all.has(id):return
    var job:Dictionary=board.all[id]
    if not profile.available(job):
        var count:=profile.count(job.zone if profile.open(job.zone) else job.zone-1)
        var what:String=Board.REGIONS[job.zone if profile.open(job.zone) else job.zone-1]
        deny("Complete %d more in %s"%[4-count,what])
        return
    if not direct and not _new_home():return
    calls.clear()
    if not direct and profile.medals(0)>0 and (after>=0 or source=="garage") and (id<56 or id>=3000):
        calls=profile.other_calls(board,id,after)
    _select_ticket(job,source,direct)

func _select_ticket(job:Dictionary,source:String,direct:bool)->void:
    var id:=int(job.key)
    ticket_from=source
    rush=false
    order_id=id
    zone=Board.page(id) if id<56 or id>=3000 else int(job.zone)
    current_order=job
    if source!="ledger" and (id<56 or (id>=3000 and profile.count()==56)):
        profile.selected=id
        profile.save()
    loan=source in ["wildlife","ledger"]
    _order()
    if direct:
        start_route()
    else:
        _show_ticket()

func _order() -> void:
    if ticket_from=="wildlife":loan=true
    spec=depot.resolve(current_order,profile.build,loan)
    can_switch=not bool(depot.resolve(current_order,profile.build,false).loan) and int(current_order.vehicle)!=int(profile.build.truck)
    route=Course.new(db,current_order,spec)
    expected=mini(6,Encounter.new(route).tools) if current_order.cargo==314 else 0
    tip_extra=""
    if spec.loan and not can_switch:tip_extra="A fitted loaner is included for this delivery."
    if ticket_from=="wildlife":
        can_switch=false
        tip_extra="Photo safari   •   Loaner route   •   Look for the camera"

func _show_ticket() -> void:
    if not barn.rebuild(spec,current_order.cargo):
        problem("The chosen truck and load could not be fitted. Try a different vehicle.")
        return
    barn.goto(Room.TICKET)
    screen("ticket","drive")
    mix.varied(&"card",-7.)

## Today's rush: no counter, no ticket, just go.
func start_rush() -> void:
    rush=true
    ticket_from="rush"
    current_order=board.all[Profile.rush_order()]
    loan=false
    _order()
    start_route()

func start_route() -> void:
    # A repeat starts at the wheel. Keep the scenery if its survey still
    # matches, but always give the driver a fresh truck and a new receipt.
    replay=view in ["paid","confirm"] and journey!=null and int(journey.job.key)==int(current_order.key)
    var next:=Journey.new()
    if replay and journey.detail==int(profile.prefs.graphics) and journey.spec==spec:
        next.take_scenery(journey)
    stack.clear()
    _free_scene()
    if not replay:db.trim()
    hold_step=.0
    ready_to_drive=replay
    route_pack=null
    packing_start=.0
    if OS.has_feature("web") and current_order.key==0 and not replay:
        route_pack=JavaScriptBridge.get_interface("DeliveryPack")
    load_ratio=.027
    screen("packing")
    journey=next
    journey.rush=rush
    scene=journey
    add_child(journey)
    profile.goal_fees=0
    journey.ticket(profile,current_order,spec,mix)
    if ticket_from=="race" and invitation.get("id",-1)==current_order.key:
        journey.invitation=invitation
    journey.event_sent.connect(_event)
    journey.changed.connect(_state)
    mix.varied(&"close",-7.)
    ui.veil=.0

func _loading() -> void:
    if not ready_to_drive:
        ready_to_drive=true
        return
    if route_pack:
        var part:float=route_pack.cakeProgress()
        if part<1.:
            packing_start=.69
            load_ratio=lerpf(.027,packing_start,part)
            return
        route_pack=null
    if journey.ready_stage<5:
        if not journey.prepare():
            problem("Couldn’t assemble this route. The job is still on the board.")
            return
        # On a repeat, retain the models until the new truck and stops
        # have claimed them. The cache still enforces its hard limit.
        if replay and journey.ready_stage==5:db.trim()
        load_ratio=lerpf(packing_start,1.,clampf(journey.ready_stage*.196+.018,0.,1.))
        return
    if _reading(.18 if replay else .58):return
    sharpness.start(get_viewport(),int(profile.prefs.graphics))
    journey.reveal()
    screen("loading","skip")
    ui.veil=.92
    if replay:journey.skip()

## Goals count the moment they happen, so a trip that ends badly still helps.
func _tally(key:String,amount:=1) -> void:
    var words:=profile.count_goal(key,amount)
    if not words:return
    ui.goal(words)
    mix.play(&"award",-6.)

func _rank(pay:Dictionary) -> void:
    ui.rank_bonus=pay.rank_bonus
    ui.rank_time=.0
    if ui.rank_bonus:mix.play(&"unlock",-5.)
    elif pay.goal_at_finish:mix.play(&"award",-6.)

func _event(key:String,data) -> void:
    ui.delivery_notice(key,data)
    match key:
        "coin":_tally("coins")
        "boost":_tally("boosts")
        "ramp":_tally("ramps")
        "lap":_tally("home")
        "tip":
            _tally(Profile.Missions.TRICKS.get(data[1],""))
            _tally("combo",int(data[2]))
        "served":
            for goal in Profile.Missions.STOPS.get(current_order.twist,[]):_tally(goal)
    match key:
        "impact","collision","gate":bindings.rumble(.71,.226)
        "knock":
            if data<2:bindings.rumble(.25+.09*data,.09)
        "wake","spring":bindings.rumble(.32,.119)
        "watch","reverse_poles","repelled":bindings.rumble(.4,.108)
        "almost":bindings.rumble(.18,.042)
        "served","exposure":bindings.rumble(.28,.069)
        "popcorn":bindings.rumble(.51,.137)
        "rattle_pan":bindings.rumble(.17,.046)
        "lamp":
            if data==5:bindings.rumble(.23,.087)
        "slop":bindings.rumble(.17,.068)
        "rut":
            if data>.2:bindings.rumble(.12,.045)
        "sway":bindings.rumble(.16,.11)
        "saved":bindings.rumble(.3,.09)
        "bust","lose":bindings.rumble(.8,.25)
        "chatter","fender":bindings.rumble(.448,.123)
        "kick","whoosh","charged","tow":bindings.rumble(.28,.08)
        "bank":bindings.rumble(.2,.06)
        "slide_ready":bindings.rumble(.16 if data==1 else .22,.052 if data==1 else .078)
        "stamp":bindings.rumble(.18,.041)
        "coin":bindings.rumble(.07,.02)
        "ramp","smash":bindings.rumble(.5,.12)
        "boost":bindings.rumble(.6,.3)
        "land","bump":bindings.rumble(clampf(data*.44,.0,.54),.105)

func _state(state:int) -> void:
    match state:
        Journey.DRIVING:screen("drive","pause")
        Journey.PARK,Journey.HANDOFF:screen("loading","skip")
        Journey.SPILL:
            if journey.rush:
                rush_pay=profile.record_rush(journey.d.twist.laps,roundi(journey.d.twist.tip))
                journey.earnings=rush_pay
            else:journey.earnings=profile.record_spill()
            screen("loading","skip")
        Journey.RECOVER:
            armed=false
            _rank(journey.earnings)
            screen("crash","again" if journey.d.twist else "rescue")
            if not profile.save_problem.is_empty():ui.notice(profile.save_problem,Paper.RUST)
        Journey.PAID:
            if current_order.key<56 or current_order.key>=3000:order_id=profile.selected
            _rank(journey.earnings)
            screen("paid","next")
            if not profile.save_problem.is_empty():ui.notice(profile.save_problem,Paper.RUST)

func pause_game() -> void:
    if view not in ["drive","loading"]:return
    AudioServer.playback_speed_scale=1.
    resume_screen=view
    mix.play(&"back",-8.)
    screen("pause","resume")

func resume() -> void:
    stack.clear()
    screen(resume_screen,"pause" if resume_screen=="drive" else "skip")
    mix.play(&"confirm",-9.)

func rescue() -> void:
    if not journey:return
    stack.clear()
    mix.paused=false
    journey.rescue()
    bindings.stop()

func deny(message:String) -> void:
    mix.play(&"denied",-7.)
    ui.notice(message,Paper.RUST)

func _flight(dt:float) -> void:
    var j:=journey
    j.pace(minf(.17,dt))
    hold_step+=minf(.17,dt)*j.tempo
    var gas:=bindings.strength("gas")
    var foot:=bindings.strength("brake")
    var steer:=bindings.steer()
    var grip:=bindings.held("brace")
    var honk:=bindings.held("horn")
    var park:=bindings.held("park")
    var back:=bindings.held("backview")
    if view=="crash" and j.d.twist and not (qa and pilot):
        # Lift off the gas, press it again and the truck is back at the start.
        if gas<.1:armed=true
        elif armed and ui.age>.2:
            rescue()
            return
    var capped:=0
    while hold_step>=STEP and capped<10:
        hold_step-=STEP
        capped+=1
        if qa and pilot and j.phase==Journey.DRIVING:
            pilot.counter+=1
            if pilot.counter%5==1:pilot.read(j.d)
            j.advance(STEP,pilot.gas,pilot.brake,pilot.steer,pilot.grip,pilot.horn)
        else:
            j.advance(STEP,1. if bindings.tapped("gas") else gas,1. if bindings.tapped("brake") else foot,
                steer if steer else bindings.tapped_axis(),grip or bindings.tapped("brace"),honk or bindings.tapped("horn"),park,back)
        if capped==1:bindings.sampled()
    # Draw between the last two ticks, so motion stays even at any refresh rate.
    j.present(clampf(dt*j.tempo,.0004,.15),clampf(hold_step/STEP,.0,1.))
    if view=="paid":
        if stars_given<j.stats.stars and ui.age>.29+stars_given*.21:
            mix.play(&"award",-10.,1.+float(stars_given)*.123)
            var position:=Vector2(maxf(ui.w*.052,46.)+225.+(stars_given-1)*99.,ui.cy-165.)
            if profile.prefs.shake>.25:ui.twinkle(position,4)
            stars_given+=1
        if ui.age>.87 and post_delay==.0:
            post_delay=1.
            mix.play(&"coin",-9.)

func orbit(pan:Vector2,step:float,raise_by:=.0) -> void:
    var movement:=pan*float([.73,1.,1.49][profile.prefs.swivel])
    if profile.prefs.invert:movement.y*=-1.
    if view=="photo" and journey:
        journey.camera.orbit(movement,step,raise_by*3.9)
        journey.houses.scenery.focus(journey.camera.position,journey.camera)
    elif gallery:gallery.tick(.0,movement,step,raise_by)
    elif barn:barn.orbit(movement,step)

func build_licenses() -> void:
    var sections:=[["Godot Engine",Engine.get_license_text()],
        ["Grandstander",FileAccess.get_file_as_string("res://lettering/Grandstander-OFL.txt")],
        ["Londrina Solid",FileAccess.get_file_as_string("res://lettering/LondrinaSolid-OFL.txt")]]
    var notices:Dictionary=Engine.get_license_info()
    var included:={}
    for library:Dictionary in Engine.get_copyright_info():
        for notice:Dictionary in library.parts:
            var tag:=str(notice.license)
            if not included.has(tag):included[tag]=[]
            included[tag].append(str(library.name)+"  "+", ".join(notice.copyright))
    for tag:String in included:
        var description:="\n".join(included[tag])
        sections.append([tag,description])
    for key:String in notices:sections.append([key,notices[key]])
    for chapter_entry in sections:
        var lines:=PackedStringArray()
        for paragraph in str(chapter_entry[1]).split("\n"):
            var t:=""
            for word in paragraph.strip_edges().split(" "):
                if t.length()+word.length()>=111:
                    lines.append(t)
                    t=word
                else:
                    t+=((" " if t else "")+word)
            if t!="" or (lines and not lines[-1].is_empty()):lines.append(t)
        for block in ceili(float(lines.size())/21.):
            licenses.append([chapter_entry[0],lines.slice(block*21,(block+1)*21)])

func _process(dt:float) -> void:
    if closed:return
    # Never run a delivery behind the rotation hint. Wait for an explicit
    # Resume after landscape is restored, as we do after losing focus.
    if phone_upright and journey and view in ["drive","loading"]:pause_game()
    var cap:=clampf(dt,.0,.164)
    real_time+=cap
    if copying:
        var mail:=JavaScriptBridge.get_interface("CourierMail")
        if mail and not mail.pending:
            copying=false
            if mail.copied and view=="paid":ui.notice("Race link copied")
    if profile and profile.counter.directory and (profile.counter.busy or view not in ["drive","loading","packing"]):
        var shop:=profile.counter
        var watching:=shop.busy=="ad"
        shop.poll(cap,profile,real_time)
        if watching and not shop.busy:mix.paused=view in PAUSED and journey!=null
        if shop.changed:
            shop.changed=false
            if view=="garage" and barn:barn.rebuild(profile.build)
        if shop.notice and view not in ["drive","loading","packing","splash","photo"]:
            ui.notice(shop.notice)
            shop.notice=""
    timestamp+=cap
    if view=="splash":
        _boot()
    elif view=="packing":
        _loading()
    else:
        if barn:
            barn.dragging=drag
            barn.tick(cap)
        if gallery and view=="studio":gallery.tick(cap)
        if view=="album":album.fill_page()
        if journey and view in PLAYING:_flight(dt)
        if view=="drive" and not qa and sharpness.watch(dt):sharpness.apply(get_viewport(),int(profile.prefs.graphics))
        if bindings and not typing and not capture_key:
            var motion_axis:=Vector2(bindings.axis(JOY_AXIS_RIGHT_X),bindings.axis(JOY_AXIS_RIGHT_Y))
            if view in ["studio","ticket","shop","fleet","photo"]:
                if motion_axis.length()>.076:orbit(motion_axis*cap*1.94,.0)
            if view not in ["drive","loading","photo"]:
                var v:=bindings.navigation(cap)
                if v!=Vector2.ZERO:ui.navigate(v)
    ui.veil=move_toward(ui.veil,.0,cap*3.1)
    ui.tick(cap)
