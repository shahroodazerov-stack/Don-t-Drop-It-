## Exercise the actual touch path, including events that arrive between two simulation ticks.
## godot --headless --path game -s res://tests/thumbs.gd -- --qa
extends "res://tests/game.gd"

func finger(index:int,p:Vector2,down:bool,cancel:=false) -> void:
    var e:=InputEventScreenTouch.new()
    e.index=index
    e.position=game.ui.to_screen(p)
    e.pressed=down
    e.canceled=cancel
    game._input(e)

func glide(index:int,p:Vector2) -> void:
    var e:=InputEventScreenDrag.new()
    e.index=index
    e.position=game.ui.to_screen(p)
    game._input(e)

func tap(index:int,p:Vector2,cancel:=false) -> void:
    finger(index,p,true)
    finger(index,p,false,cancel)

func quick_taps(right:Vector2,horn:Vector2) -> void:
    var d:=game.journey.d
    tap(8,horn,true)
    advance(.05)
    expect(d.last_honk<.0,"a cancelled tap stays cancelled")
    # Neither press is still down by the time the game gets a physics tick.
    game.hold_step=.0
    tap(8,horn)
    tap(8,right)
    game._process(.004)
    expect(d.last_honk<.0 and d.input_axis==.0,"wait for an actual simulation step")
    game._process(.015)
    expect(d.last_honk>.0 and d.input_axis==1.,"two quick taps sharing a touch ID")
    game._process(.02)
    expect(d.input_axis==.0 and not game.bindings.held("horn"),"each tap only lasts one tick")
    advance(.62)
    var before:=d.last_honk
    key(KEY_H)
    advance(.05)
    expect(d.last_honk>before,"short key press")
    advance(.62)
    before=d.last_honk
    pad(JOY_BUTTON_X)
    advance(.05)
    expect(d.last_honk>before,"short controller press")

func pulses() -> void:
    var b:=game.bindings
    b.stop()
    expect(b._pulse(.6,300,1000),"boost starts a vibration")
    expect(not b._pulse(.07,20,1050),"a coin cannot cut it off")
    expect(b._pulse(.8,250,1100),"a stronger collision can interrupt")
    expect(not b._pulse(.12,45,1349) and b._pulse(.12,45,1350),"feel the road again after the impact")
    b.stop()
    expect(b._pulse(.07,20,1351),"a pause clears the vibration")
    b.stop()

func pedals() -> void:
    var pads:=game.ui.drive_buttons
    for key in ["left","right","gas","brake","horn"]:
        if not expect(pads.has(key),key+" control missing"):return
    var b:=game.bindings
    var d:=game.journey.d
    var l:Vector2=pads.left.get_center()
    var r:Vector2=pads.right.get_center()
    var mid:=l.lerp(r,.5)
    var gas:Vector2=pads.gas.get_center()
    var brake:Vector2=pads.brake.get_center()
    var horn:Vector2=pads.horn.get_center()
    finger(5,gas,true)
    finger(2,l,true)
    advance(.2)
    expect(d.v>.5 and d.input_axis==-1.,"gas and left together")
    glide(2,l.lerp(mid,.55))
    expect(b.steer()>-.9 and b.steer()<-.1,"light left")
    glide(2,mid)
    expect(is_zero_approx(b.steer()),"neutral between the arrows")
    glide(2,r.lerp(mid,.55))
    expect(b.steer()>.1 and b.steer()<.9,"light right")
    glide(2,r)
    expect(b.steer()==1. and b.held("gas"),"cross the pad without lifting")
    advance(.12)
    finger(2,r,false,true)
    expect(b.steer()==0. and b.held("gas"),"cancel one thumb independently")
    glide(5,Vector2(gas.x,pads.gas.end.y+9.))
    expect(b.held("gas"),"small drift still holds the pedal")
    glide(5,Vector2(gas.x,pads.gas.position.y-90.))
    expect(not b.held("gas"),"drag away to coast")
    glide(5,brake)
    expect(b.held("brake") and not b.held("gas"),"roll onto brake")
    glide(5,gas)
    expect(b.held("gas") and not b.held("brake"),"roll back onto gas")
    advance(.05)
    quick_taps(r,horn)
    for n in d.twist.CHAIN:d.twist.pay(1.,"Test")
    await draw()
    if not expect(pads.has("brace"),"boost control missing"):return
    var boost:Vector2=pads.brace.get_center()
    game.hold_step=0.
    tap(8,boost)
    game._process(.004)
    expect(d.twist.boosts==0,"wait for a physics tick")
    advance(.05)
    expect(d.twist.boosts==1 and not b.held("brace"),"short boost tap reaches the simulation")
    finger(2,l,true)
    finger(9,game.ui.home,true)
    game.pause_game()
    await draw()
    expect(not b.held("gas") and not b.steer(),"pause clears pedals")
    if expect(game.ui.buttons.has("resume"),"resume control"):
        var resume_at:Vector2=game.ui.buttons.resume.get_center()
        tap(6,resume_at)
        expect(game.view=="drive","a stale thumb cannot block a menu")
        finger(9,resume_at,false)
        finger(2,l,false)
        finger(5,gas,false)
        expect(game.view=="drive" and not b.held("gas") and not b.steer(),"old releases cannot drive the truck")

func opening_slide() -> void:
    var pads:=game.ui.drive_buttons
    if not expect(pads.has("gas") and pads.has("brake") and pads.has("right") and pads.has("left"),"driving controls"):return
    var d:=game.journey.d
    var gas:Vector2=pads.gas.get_center()
    var brake:Vector2=pads.brake.get_center()
    var right:Vector2=pads.right.get_center()
    var left:Vector2=pads.left.get_center()
    game.touch_mode=false
    game.touch_active=false
    game.ui.drive_buttons.clear()
    finger(0,gas,true)
    finger(1,left,true)
    expect(game.bindings.held("gas") and game.bindings.held("left"),"first two contacts before the touch HUD is drawn")
    finger(1,left,false,true)
    game.touch_mode=true
    for n in 85:
        advance(.05)
        if d.s>d.route.start+23.:break
    expect(d.s>d.route.start+23. and d.v>9.,"reach the first bend")
    finger(1,right,true)
    glide(0,brake)
    advance(.1)
    expect(d.braking and not d.sliding and d.input_axis==1.,"brake bites while turning")
    finger(0,brake,false)
    advance(.1)
    expect(d.sliding and d.twist.slide>0.,"tap starts a controlled slide")
    for n in 84:
        game._process(1./60.)
        if d.twist.slide>d.twist.LONG:break
    expect(d.twist.slide>d.twist.LONG,"hold to charge the long kick")
    glide(1,left)
    advance(.05)
    expect(d.input_axis==-1. and not d.sliding and d.twist.kick>.4,"roll the thumb back for a kick")
    finger(1,left,false)
    advance(.35)
    expect(not d.input_axis and d.twist.left==3 and d.clean,"three tiers through the bend")

func books() -> void:
    game.zone=0
    game.command("jobs")
    await draw()
    if not expect(game.view=="jobs" and game.ui.buttons.has("job.0"),"first noticeboard"):return
    var card:Vector2=game.ui.buttons["job.0"].get_center()
    var across:=Vector2(game.ui.w*.19,20.)
    for edge:Vector2 in [Vector2(12.,game.ui.cy),Vector2(game.ui.mid,game.ui.h-8.)]:
        finger(1,edge,true)
        glide(1,edge+across)
        finger(1,edge+across,false)
        expect(game.zone==0 and game.view=="jobs","leave screen edges to the system")
    finger(1,card,true)
    glide(1,card+across)
    finger(1,card,false,true)
    expect(game.zone==0 and game.view=="jobs","cancelled swipe")
    finger(1,card,true)
    glide(1,card+Vector2(0.,72.))
    finger(1,card+across,false)
    expect(game.zone==0 and game.view=="jobs","vertical drag stays cancelled")
    finger(1,card,true)
    glide(1,card+across)
    finger(1,card,false)
    expect(game.zone==0 and game.view=="jobs","dragging back cannot open a card")
    finger(1,card,true)
    finger(2,card+across,true)
    finger(2,card+across,false)
    finger(1,card,false)
    expect(game.zone==0 and game.view=="jobs","two fingers cancel the card")
    finger(1,card,true)
    glide(1,card-across*.6)
    glide(1,card-across)
    expect(game.zone==0 and not game.ui.down,"let go of the card before turning the page")
    finger(1,card-across,false)
    expect(game.zone==1 and game.view=="jobs","turn once on release")
    await draw()
    finger(1,card,true)
    finger(1,card+across,false)
    expect(game.zone==0 and game.view=="jobs","a quick swipe with no intermediate events")
    await draw()
    finger(1,card,true)
    finger(1,card+Vector2(7.,6.),false)
    if not expect(game.view=="ticket","a small slip still opens a ticket"):return
    await draw()
    var middle:=game.ui.home
    var before:=game.barn.yaw
    finger(1,middle,true)
    glide(1,middle-across)
    finger(1,middle-across,false)
    expect(game.view=="ticket" and game.barn.yaw!=before,"dragging a preview still rotates the truck")

func roadside() -> void:
    game.activate_order(1,"garage",true)
    advance(1.)
    game.command("skip")
    await draw()
    var j:=game.journey
    var site:=j.earth.turnout
    if not expect(site.ready and site.allowed,"job 1 crew on duty"):return
    for pit:Dictionary in j.d.twist.hay:
        if not pit.has("kitten"):continue
        var pass_at:float=pit.s-j.d.nose
        expect(pass_at<site.station-site.EARLY-1. or pass_at-27.>site.station+site.LATE+1.,"room for the greeting between kittens")
    var pads:=game.ui.drive_buttons
    expect(not pads.has("horn"),"no extra button at departure")
    j.d.s=site.station-12.
    j.d._pose(.016,true)
    j.d.twist.rush=true
    await draw()
    expect(not pads.has("horn"),"no unpaid crew prompt in Rush")
    j.d.twist.rush=false
    await draw()
    if not expect(pads.has("horn"),"invite the driver to greet a crew"):return
    var before:=game.profile.coins
    var point:Vector2=pads.horn.get_center()
    tap(4,point,true)
    advance(.05)
    expect(not site.responding,"cancelled greeting")
    tap(4,point)
    advance(.1)
    await draw()
    expect(site.responding and site.score==site.TIP,"crew heard one quick toot")
    expect(not pads.has("horn") and j.day-site.reaction<1.45,"acknowledge the greeting once")
    expect(game.profile.coins==before,"no early payout")
    j.again()
    await draw()
    expect(not site.responding and not site.score and not pads.has("horn"),"restart clears the greeting")

func rattles() -> void:
    game.home()
    game.activate_order(1360,"freight",true)
    advance(1.)
    game.command("skip")
    await draw()
    if not expect(game.view=="drive","haunted wardrobe ready"):return
    var j:=game.journey
    var spirit:=j.twist.spirit
    if not expect(is_instance_valid(spirit) and not spirit.visible,"wardrobe is still"):return
    var load_state:=j.d.load_state
    var pads:=game.ui.drive_buttons
    expect(not pads.has("horn"),"no invitation to sound the horn before a shiver")
    load_state.timer=load_state.next_wobble-.12
    finger(1,pads.gas.get_center(),true)
    advance(.45)
    await draw()
    expect(load_state.shiver>.5 and spirit.visible and spirit.global_transform.is_finite(),"first shiver lifts the sheet")
    expect(game.ui.clear_road>.0,"quiet the clock and goals during a shiver")
    if not expect(pads.has("horn"),"the driver can calm the spirits by touch"):return
    tap(4,pads.horn.get_center())
    advance(.36)
    await draw()
    expect(load_state.hush>.0 and not load_state.shiver,"horn settles the load")
    expect(not spirit.visible and not pads.has("horn"),"horn retires when the sheet sinks back in")
    expect(game.ui.clear_road>.0,"keep the acknowledgement clear")
    advance(.2)
    expect(game.ui.clear_road==.0,"restore goals after the horn")
    load_state.hush=.0
    load_state.timer=load_state.next_wobble
    advance(.3)
    expect(spirit.visible,"new shiver after the quiet spell")
    j.twist.draw(.03,false)
    expect(not spirit.visible,"sheet hides at handoff")
    advance(.3)
    expect(spirit.visible,"still shaking before retry")
    finger(1,pads.gas.get_center(),false)
    j.again()
    await draw()
    expect(not spirit.visible and not pads.has("horn"),"no shiver carried through a retry")

func run() -> void:
    if "--qa" not in OS.get_cmdline_user_args():
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for n in 20:
        await draw()
        if game.view!="splash":break
    if expect(game.view=="opening","boot"):
        pulses()
        for key in [0,3]:
            game.activate_order(key,"garage",true)
            advance(1.)
            game.command("skip")
            await draw()
            if not expect(game.view=="drive","start job %d"%key):break
            if key==0:opening_slide()
            else:await pedals()
        await rattles()
        await roadside()
        await books()
    print("Thumbs ",checks," checks, ",errors," failures.")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(1 if errors else 0)
