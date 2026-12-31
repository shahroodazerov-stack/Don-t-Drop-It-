## The web shell covers portrait touchscreens. Rotating at any point in
## loading or driving must leave a stationary truck awaiting a fresh input.
extends "res://tests/game.gd"

func run() -> void:
    if not "--qa" in OS.get_cmdline_user_args():
        quit(2)
        return
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    advance(1.)
    game.home()
    game.command("settings")
    game.navigate_book(-1)
    expect(game.settings_tab==(2 if OS.has_feature("mobile") else 3),"Wrap back to the last visible options page")
    game.navigate_book(1)
    expect(game.settings_tab==0,"Wrap forward to the first page")
    game.command("tab.4")
    expect(game.settings_tab==0,"Reject an unavailable tab")
    game.command("back")
    game.activate_order(0,"jobs")
    game.command("drive")
    game.phone_upright=true
    advance(.8)
    expect(game.view=="pause" and game.resume_screen=="loading","Turn before pickup")
    key(KEY_ESCAPE)
    expect(game.view=="pause","Ignore input behind the hint")
    game.phone_upright=false
    advance(.2)
    expect(game.view=="pause","Wait for Resume")
    game.resume()
    var j:=game.journey
    j.skip()
    j.advance(1./60.,1.)
    var distance:=j.d.s
    game.touch_owner=6
    game.bindings.touches[6]="gas"
    game.phone_upright=true
    advance(1.)
    expect(game.view=="pause" and game.resume_screen=="drive","Turn while driving")
    expect(game.touch_owner==-1 and game.bindings.touches.is_empty(),"Release the pedal")
    expect(j.d.s==distance,"No hidden movement")
    game.phone_upright=false
    game.resume()
    expect(game.view=="drive","Back to the road")
    game.quit_now()
    print("Rotation: ",checks," checks, ",errors," issues.")
    quit(int(errors>0))
