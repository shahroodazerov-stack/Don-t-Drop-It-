## Driven footage for the project page. Movie mode fixes the clock at 30 fps.
## Uses an isolated QA profile to open all districts. Real engine audio,
## apart from the Music bus, which is scored across cuts in the edit.
## Run from the game directory with --write-movie /absolute/path/take.avi
## --fixed-fps 30 -s res://tests/trailer.gd -- --qa ...
extends "res://tests/game.gd"

const RATE:=30
const DT:=1./RATE
var stamp:=0
var recording:=PackedStringArray()

func frames(n:int) -> void:
    for i in n:
        game._process(DT)
        stamp+=1
        await process_frame

func mark(shot:String) -> void:
    print("CUT ",shot," ",Engine.get_frames_drawn()," ",stamp," ",game.view)
    recording.append(shot)

func setup_job(id:int) -> bool:
    game.pilot=null
    # Only unlock districts for shots beyond the first four deliveries.
    for district in mini(7,(id>>3)+int(id%8==7)):
        if game.profile.open(district+1):continue
        for job in range(1,5):
            game.profile.scores[district*8+job]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    if game.view!="garage":game.home()
    game.activate_order(id,"jobs" if id<1000 else "freight")
    advance(.84)
    return expect(game.view=="ticket","order "+str(id))

func dock() -> bool:
    game.command("drive")
    for s in 32:
        if game.view!="packing":break
        game._process(DT)
    return expect(game.view=="loading","loaded")

func ready_to_go() -> bool:
    for s in 96:
        if game.view!="loading":break
        game._process(.05)
    if not expect(game.view=="drive","road"):return false
    game.pilot=Hand.new("sharp")
    return true

func seek(p:float) -> bool:
    var trip:=game.journey
    for step in 4400:
        if trip.d.progress()>=p and p<1.:return true
        if trip.phase!=Journey.DRIVING:break
        game._process(.05)
    return expect(trip.phase==Journey.PARK and p>=1.,"arrived")

func run() -> void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args or args.size()<2:
        quit(2)
        return
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    renderer=DisplayServer.get_name()!="headless"
    await process_frame
    for tick in 20:
        if game.view!="splash":break
        game._process(.1)
        if game.boot_stage==0:await draw()
    if game.view!="opening":
        quit(1)
        return
    var prefs:=game.profile.prefs
    prefs.graphics=2
    prefs.Music=0.
    game._settings()
    advance(.65)
    await frames(4)
    for shot in args[1].split(","):
        if shot=="title":
            mark("title")
            await frames(76)
        elif shot=="quick":
            mark("quick")
            game.command("start")
            await frames(32)
        elif shot=="test":
            if not setup_job(0) or not dock() or not ready_to_go() or not seek(.24):break
            await frames(6)
            mark("test")
            await frames(32)
        else:
            await shoot(shot)
        if errors:break
    mark("end")
    print("Shots ",recording," errors ",errors)
    game.mix.stop_all()
    game.free()
    for t in 4:await process_frame
    quit(int(errors>0))

func shoot(shot:String) -> void:
    if shot=="garage":
        mark("garage")
        game.command("start")
        await frames(46)
        game.command("shop")
        await frames(24)
        game.command("preview.48")
        await frames(59)
        game.command("fit")
        await frames(37)
        return
    if shot=="board":
        game.home()
        advance(.87)
        mark("board")
        game.jobs()
        await frames(61)
        game.activate_order(0,"jobs")
        await frames(80)
        return
    if shot=="pickup":
        if not setup_job(0) or not dock():return
        mark("pickup")
        await frames(94)
        return
    if shot=="spill":
        if not setup_job(0):return
        game.profile.prefs.assist=2
        if not dock() or not ready_to_go() or not seek(.16):return
        game.pilot=null
        game.bindings.touches[0]="gas"
        game.bindings.touches[1]="right"
        mark("spill")
        for tick in 160:
            if game.journey.phase==Journey.SPILL:break
            await frames(1)
        game.bindings.stop()
        if not expect(game.journey.phase==Journey.SPILL,"crash"):return
        mark("crash")
        await frames(65)
        game.profile.prefs.assist=1
        return
    if shot in ["finish","launch","pilot"]:
        var id:=0 if shot=="finish" else 55
        if not setup_job(id) or not dock() or not ready_to_go():return
        if not seek(.927 if id==0 else 1.):return
        if shot=="launch":advance(4.3)
        elif shot=="pilot":advance(16.35)
        await frames(6)
        mark(shot)
        await frames(236 if shot=="finish" else 307 if shot=="launch" else 93)
        if shot!="finish":expect(game.view=="paid","paid")
        return
    # These values are fractions of road distance, followed by frames.
    var cuts:={
        "cake":[0,.251,150], "bear":[8,.292,126], "fish":[16,.259,130],
        "magnet":[32,.454,121], "tractor":[3,.152,85], "mammoth":[31,.54,82],
        "rain":[12,.24,92], "bot":[41,.24,99], "night":[47,.38,99],
        "snow":[24,.15,113], "rocket":[55,.139,98], "house":[7,.228,96],
        "piano":[13,.29,95], "pumpkin":[5,.21,84], "casino":[33,.31,92]
    }
    if not expect(cuts.has(shot),"Unknown shot "+shot):return
    var clip:Array=cuts[shot]
    if not setup_job(clip[0]) or not dock() or not ready_to_go():return
    if not seek(clip[1]):return
    await frames(6)
    mark(shot)
    await frames(clip[2])
    expect(game.view=="drive","drive "+shot)
