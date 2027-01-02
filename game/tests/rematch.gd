## A repeat keeps this valley, never this attempt. Run from the project
## after import with --headless -s res://tests/rematch.gd -- --qa
extends "res://tests/game.gd"

func start(key:int) -> void:
    game.home()
    game.activate_order(key,"jobs",true)
    advance(.72)
    if game.view=="loading":game.command("skip")
    expect(game.view=="drive" and game.journey.job.key==key,"Start "+str(key))

func arrive(j:Journey) -> void:
    # Sample the end of a successful run. Carry one collected stamp,
    # a horn greeting, a saved split and a used pickup into the handoff.
    j.d.s=j.route.finish
    j.d.v=9.
    j.d.time=47.
    j.d._pose(.016,true)
    j._trace()
    j.route.stamps[0].picked=true
    j.d.twist.coins[0].hit=true
    j.earth.turnout.responding=true
    j.earth.turnout.score=j.earth.turnout.TIP
    j._finish()
    j.skip()
    j.skip()
    game._process(.12)
    expect(game.view=="paid" and j.scored,"Receipt for "+str(j.job.key))

func repeat_job(key:int,confirm:=false) -> void:
    var old:=game.journey
    var landscape:=old.earth
    var scenery:=old.houses
    var sky:=old.sky
    var rig:=old.rig
    var track:=old.road
    var course:=old.route
    if confirm:
        game.pause_game()
        game.command("retry")
        expect(game.view=="confirm","Restart asks first")
    else:arrive(old)
    var before:=game.profile.coins
    var paid:int=game.profile.scores.get(key,{}).get("runs",0)
    var clock:=Time.get_ticks_msec()
    game.command("confirm" if confirm else "retry")
    advance(.6)
    var j:=game.journey
    print("Again ",key," in ",Time.get_ticks_msec()-clock," ms")
    if not expect(game.view=="drive" and not j.started,"Back at the wheel"):return
    expect(not is_instance_valid(old) and not is_instance_valid(rig) and not is_instance_valid(track),"Retire old journey, rig and traffic")
    expect(j.earth==landscape and j.houses==scenery and j.sky==sky and j.route==course,"Keep the same survey and terrain")
    expect(j.earth.get_parent()==j and j.houses.get_parent()==j and j.sky.get_parent()==j,"Only the new journey owns the landscape")
    expect(j.d.time==.0 and j.d.s==j.route.start and j.d.twist.left==3,"New clock, distance and lives")
    expect(j.d.twist.tip==.0 and not j.d.twist.coins[0].hit and not j.route.stamps[0].picked,"Fresh pickups")
    expect(j.earth.turnout.score==0 and not j.earth.turnout.responding,"Unclaimed work site greeting")
    expect(not j.scored and j.earnings.is_empty() and j.stats.is_empty() and not j.launch,"No old receipt or launch")
    expect(j.d.world.run==course and j.road.d==j.d and j.road.rig==j.rig,"New hazards and live route agree")
    expect(j.houses.banner==null or j.houses.banner.visible,"Finish line restored")
    expect(is_instance_valid(j.rig.cargo) and j.rig.is_ancestor_of(j.rig.cargo),"Load returned to truck")
    expect(game.profile.coins==before and game.profile.scores.get(key,{}).get("runs",0)==paid,"No extra payment on retry")
    if not confirm:
        expect(not j.comparison.is_empty() and j.comparison[-1]==47.,"Best pace ready before launch")
        expect(not j.d.induction,"First delivery steering help ends after one win")
    j.advance(1./60.,1.)
    j.present(1./60.)
    expect(j.started and j.d.v>0.,"Fresh attempt takes input")

func flight() -> void:
    var j:=game.journey
    if not expect(is_instance_valid(j.plane),"Personal best gets a plane"):return
    j.d.time=2.
    j.rival_progress=10./j.route.distance
    j.present(.0)
    var plane:=j.plane
    expect(plane.visible and plane.global_transform.is_finite(),"Plane takes off above a recorded split")
    var pose:=plane.transform
    j.toggle_photo()
    expect(not plane.visible,"No pace marker on a postcard")
    j.toggle_photo()
    expect(plane.visible and plane.transform.is_equal_approx(pose),"Return to the same split")
    game.profile.prefs.ghost=false
    j.present(.0)
    expect(not plane.visible,"Turning off the rival hides the plane")
    game.profile.prefs.ghost=true
    for value:float in [-1.,0.,.99,1.]:
        j.rival_progress=value
        j.present(.0)
        expect(not plane.visible,"Hide an absent, distant or finished rival")
    j.rival_progress=.05
    j.present(.0)
    j.again()
    j.present(.0)
    expect(not plane.visible,"A restart cannot leave a rival at the old position")

func run() -> void:
    if "--qa" not in OS.get_cmdline_user_args():
        quit(2)
        return
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    advance(1.)
    start(0)
    expect(game.journey.d.induction,"First drive")
    expect(game.journey.plane==null,"No plane without a personal best")
    repeat_job(0)
    expect(is_instance_valid(game.journey.courier),"Missing a letter leaves another chance alongside a personal best")
    flight()
    repeat_job(0,true)
    repeat_job(0)
    expect(game.profile.scores[0].runs==2,"Two trips paid")
    for zone in 7:
        for n in 4:
            if zone*8+n==0:continue
            game.profile.scores[zone*8+n]={"stars":2,"time":120.,"runs":1,"best":.5,"stamps":0}
    for id in [3000,47,55]:
        start(id)
        if id==3000:
            var j:=game.journey
            j.earth.turnout.score=j.earth.turnout.TIP
            j.houses.overhead.departure=55.
            j.houses.overhead.overflight=true
            j.houses.crowd.roar=true
            j.again()
            expect(j.earth.turnout.score==0 and not j.houses.crowd.roar,"No bonus or cheer after a spill")
            expect(j.houses.overhead.departure<.0 and not j.houses.overhead.overflight,"Restage overhead traffic")
        repeat_job(id)
        await process_frame
    # Rebuild on a change of detail, including after a paused restart.
    var field:=game.journey.earth
    game.pause_game()
    game.profile.prefs.graphics=0
    game.command("retry")
    game.command("confirm")
    advance(.7)
    expect(not is_instance_valid(field) and game.journey.earth.q==0,"Respect a new detail setting")
    game.mix.stop_all()
    game.free()
    for t in 4:await process_frame
    print("Rematch: %d checks, %d issues."%[checks,errors])
    quit(int(errors>0))
