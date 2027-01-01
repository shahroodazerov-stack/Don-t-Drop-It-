## Read the save at the finish line, during the handoff, and after a skip.
## No app-level close handler should be needed to retain a finished delivery.
extends "res://tests/game.gd"
const Profile:=preload("res://play/profile.gd")
var location:="user://qa-settlement-%s.cfg"%OS.get_process_id()

func reopen() -> Profile:
    var saved:=Profile.new(game.depot,location)
    saved.read()
    expect(saved.save_problem=="","Clean save")
    expect(saved.coins==game.profile.coins,"All pay on disk")
    expect(saved.missions.saved()==game.profile.missions.saved(),"All goals on disk")
    return saved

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
    game.profile.path=location
    game.profile.missions.got.assign([79,2,1])
    var start:=game.profile.coins
    game.activate_order(0,"jobs")
    game.command("drive")
    advance(.65)
    var j:=game.journey
    j.skip()
    game.pilot=Hand.new("sharp",0)
    for frame in 1200:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
    if expect(j.phase==Journey.PARK,"Cross finish line"):
        var paid:=reopen()
        expect(paid.scores[0].runs==1 and paid.missions.rank==1,"Promoted before the handoff")
        expect(j.earnings.goal_bonus==2*Profile.Missions.FEE and j.earnings.rank_bonus==200,"Both goals, one rank")
        expect(j.earnings.rate==1. and paid.missions.multiplier()>1.,"Tip uses rank before promotion")
        var rows:=game.ui._pay_lines(j.earnings)
        expect(rows.Tip==j.stats.tip and rows.Promotion==200,"Promotion paid separately")
        expect(paid.coins==start+j.earnings.cash+2*Profile.Missions.FEE+200,"Itemised receipt matches wallet")
        game.pilot=null
        j.skip()
        expect(j.phase==Journey.HANDOFF and reopen().coins==paid.coins,"Handoff preserves pay")
        game.pause_game()
        game.resume()
        j.skip()
        expect(game.view=="paid" and game.ui.rank_bonus==200,"Show promotion once")
        expect(reopen().coins==paid.coins and paid.scores[0].runs==1,"No second payment")
        j.toggle_photo()
        j.toggle_photo()
        expect(game.profile.coins==paid.coins,"Revisiting the receipt leaves pay alone")
    game.pilot=null
    game.home()
    game.start_rush()
    advance(.6)
    j=game.journey
    j.skip()
    j.advance(1./60.,1.)
    start=game.profile.coins
    j.d.twist.tip=250.
    j.d.twist.laps=3
    j.d.fail("Spill")
    j.advance(1./60.)
    var rush:=reopen()
    expect(j.phase==Journey.SPILL and rush.rush.best==3,"Bank Rush before the crash animation")
    expect(rush.coins==start+game.rush_pay.cash,"Rush pays once")
    j.skip()
    expect(game.view=="crash" and reopen().coins==rush.coins,"No second payment on recovery")
    game.rescue()
    expect(game.view=="drive" and game.profile.goal_fees==0,"A fresh attempt starts a new receipt")
    game.mix.stop_all()
    game.free()
    for t in 4:await process_frame
    for suffix in ["",".write",".previous"]:
        if FileAccess.file_exists(location+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(location+suffix))
    print("Settlement ",checks-errors,"/",checks)
    quit(1 if errors else 0)
