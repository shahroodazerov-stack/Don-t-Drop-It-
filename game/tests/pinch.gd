## Send real finger IDs and page coordinates through the menu and photo input.
## The same grip must never pop a button or carry over to the next screen.
extends "res://tests/thumbs.gd"

func zoom() -> float:
    if game.view=="studio":return exp(game.gallery._zoom)
    if game.view=="photo":return game.journey.camera.orbit_radius
    return game.barn.distance

func yaw() -> float:
    if game.view=="studio":return game.gallery._angle.x
    if game.view=="photo":return game.journey.camera.orbit_angle
    return game.barn.yaw

func gesture(sheet:String) -> void:
    advance(.8)
    await draw()
    if not expect(game.view==sheet,"open "+sheet):return
    var p:=game.ui.home-Vector2(95.,0.)
    var span:=Vector2(190.,0.)
    var angle:=yaw()
    var scale:=zoom()
    if not expect(not game.ui.target_at(p) and not game.ui.target_at(p+span),"two free points"):return
    finger(7,p,true)
    finger(3,p+span,true)
    glide(3,p+span*1.25)
    expect(is_equal_approx(zoom(),scale/1.25),"spread to enlarge")
    glide(7,p+span*.25)
    expect(is_equal_approx(zoom(),scale),"same distance, same size")
    finger(4,p+span*.5,true)
    glide(4,p)
    finger(4,p,false)
    glide(3,p+span)
    expect(is_equal_approx(zoom(),scale/.75),"pinch to pull back")
    expect(is_equal_approx(yaw(),angle),"zoom without turning")
    finger(7,p+span*.25,false)
    glide(3,p+span+Vector2(20.,0.))
    expect(is_equal_approx(yaw(),wrapf(angle-.12,-PI,PI)),"orbit continues under the remaining thumb")
    finger(3,game.ui.home,false)
    expect(game.touch_owner==-1 and game.view==sheet,"release without activating anything")
    finger(5,p,true)
    finger(1,p+span,true)
    glide(1,p)
    expect(is_finite(zoom()),"touches can cross")
    finger(1,p,false,true)
    var held:=yaw()
    glide(5,p+span)
    finger(5,p+span,false)
    expect(is_equal_approx(yaw(),held) and game.touch_owner==-1,"cancellation drops both contacts")
    finger(5,p,true)
    finger(1,p+span,true)
    game._resized()
    var before:=zoom()
    glide(5,p+span*.3)
    glide(1,p+span*1.1)
    expect(is_equal_approx(before,zoom()) and game.touch_owner==-1,"rotation cancels the old coordinates")
    finger(1,p,false)
    finger(5,p,false)

func run() -> void:
    if not "--qa" in OS.get_cmdline_user_args():
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    if not renderer:
        root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
        root.content_scale_size=Vector2i(1730,800)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for n in 20:
        await draw()
        if game.view!="splash":break
    game.home()
    game.command("shop")
    await gesture("shop")
    game.home()
    game.command("fleet")
    await gesture("fleet")
    game.home()
    game.catalogue("collection")
    game.exhibit(210)
    await gesture("studio")
    game.home()
    game.activate_order(0,"jobs")
    await gesture("ticket")
    game.command("drive")
    advance(.8)
    game.command("skip")
    game.command("photo")
    var paused:=game.journey.d.time
    await gesture("photo")
    if game.view=="photo":
        expect(is_equal_approx(paused,game.journey.d.time),"no hidden driving during the photo")
        var back:Vector2=game.ui.buttons.get("back",Rect2()).get_center()
        var stage:=game.ui.home
        finger(2,stage,true)
        finger(8,stage+Vector2(120.,0.),true)
        finger(8,back,false)
        finger(2,back,false)
        expect(game.view=="photo","end a pinch over Back without leaving the shot")
        tap(4,back)
        expect(game.view=="drive","the next tap works")
    print("Pinch: %d checks, %d issues."%[checks,errors])
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(int(errors>0))
