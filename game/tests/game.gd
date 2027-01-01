## Exercise the real main scene with a throwaway profile.
## -- --qa [screenshot prefix] [career] [0,8,...] [fast] [high]
## No test commands are added to the shipping controls or the save file.
extends SceneTree
const Entry:=preload("res://main.tscn")
const Game:=preload("res://play/game.gd")
const Journey:=preload("res://play/journey.gd")
var game:Game
var args:PackedStringArray
var prefix:=""
var images:=0
var errors:=0
var checks:=0
var renderer:=false
var interval:=.05
var offers:=false
var claims:=0
var shown:=0

func _initialize() -> void:
    call_deferred("run")

func expect(test:bool,text:String) -> bool:
    checks+=1
    if test:return true
    print("ISSUE ",game.view," ",text)
    errors+=1
    return false

func advance(t:float,dt:=.05) -> void:
    for n in ceili(t/dt):game._process(dt)

func capture(tag:String) -> void:
    if not renderer or prefix=="" or prefix=="-":return
    if "only" in args and tag not in args:return
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    expect(img.save_png(prefix+"-"+tag+".png")==OK,"capture "+tag)
    images+=1

func draw() -> void:
    game._process(.005)
    if renderer:await RenderingServer.frame_post_draw
    else:
        await process_frame
        await process_frame

func key(code:Key) -> void:
    var event:=InputEventKey.new()
    event.keycode=code
    event.physical_keycode=code
    event.pressed=true
    game._input(event)
    event.pressed=false
    game._input(event)

func pad(code:JoyButton) -> void:
    var ev:=InputEventJoypadButton.new()
    ev.button_index=code
    ev.pressed=true
    game._input(ev)
    ev.pressed=false
    game._input(ev)

func touch(index:int,tag:String,pressed:bool) -> void:
    if not expect(game.ui.drive_buttons.has(tag),"touch "+tag):return
    var ev:=InputEventScreenTouch.new()
    ev.index=index
    ev.position=game.ui.drive_buttons[tag].get_center()*game.ui.ui_scale
    ev.pressed=pressed
    game._input(ev)

func mouse(p:Vector2,pressed:bool) -> void:
    var ev:=InputEventMouseButton.new()
    ev.button_index=MOUSE_BUTTON_LEFT
    ev.position=p*game.ui.ui_scale
    ev.pressed=pressed
    game._input(ev)

func click(tag:String) -> void:
    if not expect(game.ui.buttons.has(tag),"missing button "+tag):return
    var p:Vector2=game.ui.buttons[tag].get_center()
    if not expect(game.ui.target_at(p)==tag,tag+" occluded by "+game.ui.target_at(p)):return
    mouse(p,true)
    mouse(p,false)

func check_inputs() -> void:
    await draw()
    expect(game.view=="opening","title")
    key(KEY_ENTER)
    expect(game.view=="packing" and game.order_id==0,"first launch drives the cake")
    game.home()
    advance(.87)
    await draw()
    expect(game.view=="garage","opening")
    click("settings")
    await draw()
    click("tab.3")
    await draw()
    click("bind.gas")
    key(KEY_Z)
    expect(game.bindings.assigned.gas==KEY_Z,"remap gas")
    await draw()
    click("defaults")
    expect(game.bindings.assigned.gas==KEY_W,"restore")
    pad(JOY_BUTTON_B)
    expect(game.view=="garage","back")
    await draw()
    click("shop")
    advance(.87)
    await draw()
    expect(game.view=="shop","workshop")
    if not game.ui.buttons.has("preview.47"):
        expect(false,"shop parts")
        return
    var wheel:Vector2=game.ui.buttons["preview.47"].get_center()
    var before:=game.profile.coins
    mouse(wheel,true)
    expect(game.part_id==47 and game.profile.build.spring!=47,"no charge for preview")
    await draw()
    var motion:=InputEventMouseMotion.new()
    motion.position=game.ui.preview_focus*game.ui.ui_scale
    game._input(motion)
    expect(game.drag,"part held")
    await capture("fitting")
    mouse(game.ui.preview_focus,false)
    expect(game.profile.build.spring==47 and game.profile.coins==before-260,"purchase")
    await draw()
    click("preview.45")
    await draw()
    click("fit")
    expect(game.profile.build.spring==45 and game.profile.coins==before-260,"owned part")
    key(KEY_ESCAPE)
    advance(.84)
    await draw()
    click("collection")
    await draw()
    expect(game.matches.size()==1500,"complete index")
    for index in 16:
        game.command("filter+1")
        expect(game.matches.size()>0,"book "+str(index))
    game.command("filter+1")
    game.command("search")
    game.search_input.text_changed.emit("1021")
    key(KEY_ENTER)
    expect(game.matches==[1021],"search")
    await draw()
    click("show.1021")
    await draw()
    expect(game.gallery and game.showing==1021,"studio")
    click("take")
    await draw()
    expect(game.view=="ticket" and game.order_id==2021,"studio delivery")
    key(KEY_ESCAPE)
    expect(game.view=="studio","return to studio")
    key(KEY_ESCAPE)
    expect(game.matches==[1021] and game.query=="1021","return to search")
    key(KEY_ESCAPE)
    await draw()
    click("jobs")
    await draw()
    click("zone+1")
    await draw()
    click("job.8")
    expect(game.view=="jobs" and game.ui.toast!="","locked")
    click("freight")
    expect(game.view=="freight" and game.matches.size()==187,"all freight")
    for index in 16:
        game.command("filter+1")
        expect(game.matches.size()>0,"freight category "+str(index))
        if index==0:expect(game.matches.size()==4,"signature four")
    game.command("back")
    game.command("region.0")
    await draw()
    click("job.0")
    await draw()
    expect(game.view=="ticket","job selection")
    click("modify")
    expect(game.view=="shop","edit build")
    key(KEY_ESCAPE)
    expect(game.view=="ticket","keep ticket")
    await draw()
    pad(JOY_BUTTON_A)
    expect(game.view=="packing","start through gamepad")
    advance(1.)
    await draw()
    expect(game.view=="loading","load cutscene")
    key(KEY_SPACE)
    advance(.5)
    expect(game.view=="drive" and game.journey.d.time==0,"hold before accelerating")
    game.profile.prefs.touch=true
    await draw()
    touch(0,"gas",true)
    touch(1,"right",true)
    expect(game.bindings.strength("gas")==1. and game.bindings.steer()==1.,"touch gas + steer")
    advance(.24)
    touch(0,"gas",false)
    touch(1,"right",false)
    expect(game.journey.d.v>.4 and game.bindings.steer()==0.,"touch released")
    await capture("touch")
    game.profile.prefs.touch=false
    game.touch_active=false
    var time:=game.journey.d.time
    key(KEY_ESCAPE)
    advance(.8)
    await capture("pause")
    expect(game.view=="pause" and game.journey.d.time==time,"paused")
    var d:=game.journey.d
    game.command("settings")
    var prev_assist:=int(game.profile.prefs.assist)
    game.command("less.assist")
    expect(d.steering_assist==posmod(prev_assist-1,3) and d.load_state.assist==d.steering_assist,"cargo and steering change together")
    game.command("more.assist")
    game.command("back")
    expect(game.view=="pause" and d.load_state.assist==prev_assist,"restored assist")
    pad(JOY_BUTTON_START)
    key(KEY_C)
    expect(game.view=="drive" and game.profile.prefs.camera==1,"camera")
    key(KEY_P)
    game.orbit(Vector2(-.79,.10),-.042)
    advance(.71)
    await capture("photo")
    expect(game.view=="photo" and game.journey.d.time==time,"photo")
    if renderer:
        game.command("snap")
        await RenderingServer.frame_post_draw
        await process_frame
        expect(game.postcard_path!="" and FileAccess.file_exists(game.postcard_path),"save photo")
        if game.postcard_path:DirAccess.remove_absolute(game.postcard_path)
    key(KEY_P)
    expect(game.view=="drive" and not game.journey.photo,"resume")
    game.journey.d.fail("Broken cake")
    advance(.74)
    await capture("spill")
    advance(2.7)
    await capture("rescue")
    expect(game.view=="crash","breakdown")
    # A dropped load has its own focus. There is no legacy Accident on this path.
    var after:=game.journey.camera.transform
    var when:=game.journey.seconds
    key(KEY_P)
    expect(game.view=="photo" and game.journey.photo,"photograph the spill")
    expect(game.journey.camera.tripod.is_equal_approx(game.journey.twist.focus),"focus on the dropped load")
    game.orbit(Vector2(.49,-.04),.1)
    advance(.3)
    await capture("spill-photo")
    key(KEY_P)
    expect(game.view=="crash" and game.journey.seconds==when,"spill frozen during photo")
    expect(game.journey.camera.transform.is_equal_approx(after),"restore spill camera")
    await draw()
    # A handmade job starts over at once, with everything back on the truck.
    click("again")
    expect(game.view=="drive" and game.journey.d.time==0. and game.journey.d.twist.tries==1 and game.journey.d.twist.left==3,"go again")
    game.home()
    game.activate_order(1,"jobs")
    advance(1.)
    game.command("drive")
    advance(1.5)
    key(KEY_SPACE)
    advance(.5)
    expect(game.view=="drive" and game.journey.d.job.key==1,"second job")
    d=game.journey.d
    pad(JOY_BUTTON_START)
    await draw()
    click("leave")
    await draw()
    pad(JOY_BUTTON_B)
    expect(game.view=="pause","cancel")
    game.command("leave")
    game.command("confirm")
    expect(game.view=="garage" and not game.profile.scores,"abandon")
    game.profile.prefs.camera=0
    print("Input tests ",checks," checks, issues ",errors)

## The stand-in player behind the interface that the runtime asks for its input.
class Hand extends "res://tests/player.gd":
    var counter:=0
    var grip:=false
    func read(d,dt:=5./60.) -> void:
        super(d,dt)
        grip=fire

# Run once ignoring every offer and again with an instant mock video response.
# Both paths still need the normal receipt controls and the original awards.
func check_offer(id:int,pay:Dictionary) -> void:
    await draw()
    var shop=game.profile.counter
    var visible:bool="ad_tip" in game.ui.buttons
    var expected:bool=shop.offered and id>=8 and id<55 and not pay.daily and not pay.rank_bonus and pay.opened<0 and pay.prizes.size()<=1
    expect(visible==expected,"offer on story job "+str(id))
    expect("next" in game.ui.buttons and "retry" in game.ui.buttons and "home" in game.ui.buttons,"receipt choices")
    if not visible:return
    shown+=1
    print("Offer on job ",id)
    if "claim" not in args:return
    var before:=game.profile.coins
    game.command("ad_tip")
    if not expect(shop.busy=="ad","start on tap"):return
    var reply:={"sequence":id+1,"prices":{},"owned":[],"ads":true,"done":shop.serial,
        "result":"earned","reward":"tip-"+str(id)}
    if not expect(shop._publish("state",JSON.stringify(reply)),"mock reward"):return
    advance(1.1)
    await draw()
    claims+=1
    expect(game.profile.coins==before+75 and "ad_tip" not in game.ui.buttons,"one tip")

func complete(id:int) -> void:
    var key_tag:="%03d"%id
    if not expect(game.profile.available(game.board.all[id]),"unlocked "+key_tag):return
    game.activate_order(id,"jobs" if id<1000 else "freight")
    advance(.78)
    expect(game.view=="ticket","brief "+key_tag)
    await capture(key_tag+"-ticket")
    game.command("drive")
    advance(.4)
    if not expect(game.view=="loading","ready"):return
    advance(1.17)
    await capture(key_tag+"-pickup")
    advance(game.journey.pickup_time-.8)
    if not expect(game.view=="drive","drive"):return
    var j:=game.journey
    var cargo:=j.rig.cargo
    var load_shell:=cargo.find_child("Hull",true,false)
    expect(j.d.time==0.,"stopped clock")
    game.pilot=Hand.new("casual" if j.d.twist.kind=="bear" else "sharp",id)
    var points:=[.03,.16,.34,.54,.75,.92]
    var marks:=[22.,13.,7.,1.]
    var crew:=j.earth.turnout
    var runs:=int(game.profile.scores.get(id,{}).get("runs",0))
    await capture(key_tag+"-ready")
    var tries:=0
    for n in ceili(900./interval):
        if "crew" in args and crew.nearby(j.d.s) and j.d.s>crew.station-15.:
            game.pilot.horn=true
        game._process(interval)
        if "crew" in args and marks and crew.id and j.d.s>crew.station-marks[0]:
            await capture(key_tag+"-crew"+str(int(marks.pop_front())))
        if renderer and points and j.d.progress()>points[0]:
            var mark:=float(points.pop_front())
            await capture(key_tag+"-road%02d"%roundi(mark*100.))
        if j.phase==Journey.RECOVER and tries<8:
            # Anybody can drop it. Anybody can go again.
            tries+=1
            advance(.9)
            game.command("again")
            expect(j.phase==Journey.DRIVING and j.d.twist.left==3,"go again "+key_tag)
        elif j.phase not in [Journey.DRIVING,Journey.SPILL]:break
    game.pilot=null
    if not expect(j.phase==Journey.PARK,"finish "+key_tag+" "+str(j.d.load_state.broken)):return
    advance(1.8)
    await capture(key_tag+"-handoff")
    advance(j.drop_time+1.)
    await capture(key_tag+"-paid")
    if id==55:
        var pad:=j.end.final_pad
        expect(pad.connected and cargo.is_ancestor_of(pad.stage) and pad.stage==load_shell,"stage from the original delivery")
        advance(1.56)
        await capture(key_tag+"-lift")
        advance(1.41)
        await capture(key_tag+"-socket")
        advance(1.08)
        await capture(key_tag+"-count")
        advance(1.49)
        await capture(key_tag+"-liftoff")
        advance(3.4)
        await capture(key_tag+"-flight")
        var see:=pad.base.to_local(pad.stage.global_transform*pad.CRADLE)
        expect(see.y>44. and absf(see.z)<.01 and not pad.cradle.visible,"stage in flight")
        game.command("photo")
        advance(.2)
        expect(see.is_equal_approx(pad.base.to_local(pad.stage.global_transform*pad.CRADLE)),"frozen blastoff")
        await capture(key_tag+"-close")
        game.command("back")
        advance(2.94)
        await capture(key_tag+"-exit")
        advance(2.6)
        await capture(key_tag+"-pilot")
        expect(not pad.stage.visible and not pad.stack.visible and pad.pilot!=null,"home safe")
    expect(j.end.item==cargo and j.end.is_ancestor_of(cargo),"original load")
    expect(game.view=="paid" and game.profile.scores[id].runs==runs+1,"receipt")
    if offers:await check_offer(id,j.earnings)
    var balance:=game.profile.coins
    game.command("photo")
    advance(.3)
    game.command("back")
    expect(game.view=="paid" and game.profile.coins==balance,"single payout")
    game.command("next")
    if id==55:
        expect(game.view=="credits" and game.profile.finished,"career ending")
        game.command("back")
    else:
        expect(game.view==("ticket" if id<56 else "freight"),"followup "+key_tag)
    if game.view!="garage":game.home()
    print("Finished ",key_tag," | ",j_result(id)," stars. ",game.profile.coins," coins. ",game.profile.prizes.size()," prizes.")

func j_result(id:int) -> int:
    return game.profile.medals(id)

func run() -> void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args:
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    if args.size()>1:prefix=args[1]
    if "fast" in args:interval=.15
    offers="offers" in args and "career" in args
    if offers and not renderer:
        root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
        root.content_scale_size=Vector2i(1730,800)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    for tick in 20:
        if game.view!="splash":break
        game._process(.1)
        if game.boot_stage==0:await draw()
    if "high" in args:
        game.profile.prefs.graphics=2
        game._settings()
    if "close" in args:game.profile.prefs.camera=2
    if "debug" in args:game.ui.debug=true
    if "routes" not in args:await check_inputs()
    else:game.home()
    if offers:
        var shop=game.profile.counter
        shop.directory=ProjectSettings.globalize_path("user://study-"+str(OS.get_process_id()))
        DirAccess.make_dir_recursive_absolute(shop.directory)
        shop.active=true
        shop.ads=true
    var list:=[0]
    if "career" in args:list=range(56)
    elif "routes" in args:
        list=[]
        for tag in args[args.find("routes")+1].split(","):list.append(int(tag))
        for district in 7:
            for job in 4:game.profile.scores[district*8+job]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    if not "controls" in args:
        for id:int in list:
            await complete(id)
            await process_frame
            if errors>15:break
    if "career" in args:
        expect(game.profile.finished and game.profile.count()==56,"every district")
        expect(game.profile.prizes.size()>=64,"keepsakes") # the last one wants more stars than one pass earns
    if offers:
        var counts=game.profile.counter.counts
        expect(counts.deliveries==56 and counts.adOffers==shown and shown>0,"count visible offers")
        expect(counts.adFirstTaps==claims and claims==(shown if "claim" in args else 0),"count first taps")
        print("Session ",counts)
    print("Game integration ",checks," checks, ",images," frames, ",errors," failures.")
    game.mix.stop_all()
    game.free()
    for t in 4:await process_frame
    quit(1 if errors else 0)
