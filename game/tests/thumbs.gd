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
    finger(0,gas,true)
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
    print("Thumbs ",checks," checks, ",errors," failures.")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(1 if errors else 0)
