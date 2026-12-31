## A cold launch through the real scene. A loading card must never draw
## the room or road behind it, or strand the next screen without a camera.
extends "res://tests/game.gd"

func run() -> void:
    if not "--qa" in OS.get_cmdline_user_args():
        quit(2)
        return
    var before:=root.disable_3d
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    for tick in 20:
        if game.view!="splash":break
        expect(root.disable_3d,"No hidden scene at startup")
        game._process(.03)
        if game.boot_stage==0:await draw()
    expect(game.view=="opening" and root.disable_3d==before,"The first tap has a live picture")
    expect(game.licenses.is_empty(),"No typesetting legal pages at launch")
    if "trace" in OS.get_cmdline_user_args():
        # authoring/web.py needs one launch with a real renderer to find
        # materials the headless tests never use.
        expect(DisplayServer.get_name()!="headless","Use a rendering driver for the title trace")
        if not errors:print("Title ready")
        game.free()
        for t in 4:await process_frame
        quit(int(errors>0))
        return
    game.command("start")
    expect(game.view=="packing","The first tap packs the cake")
    for tick in 20:
        if game.view!="packing":break
        expect(root.disable_3d,"No half-built road under the packing slip")
        game._process(.03)
    expect(game.view=="loading" and root.disable_3d==before,"Reveal pickup")
    game.command("skip")
    advance(.5)
    expect(game.view=="drive" and game.journey.rig.cargo.is_visible_in_tree(),"Enter the road")
    game.home()
    game.command("licenses")
    expect(game.view=="licenses" and game.licenses.size()>1,"Legal notices available")
    var pages:=game.licenses.size()
    game.command("back")
    game.command("licenses")
    expect(game.licenses.size()==pages,"No duplicate pages")
    game.command("back")
    game.start_rush()
    expect(root.disable_3d,"Rush covered")
    game.free()
    expect(root.disable_3d==before,"Removing a game mid-load restores the viewport")
    for t in 4:await process_frame
    print("Startup ",checks-errors,"/",checks)
    quit(1 if errors else 0)
