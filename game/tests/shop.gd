## --qa [prefix] exercises real touch targets without an Apple account or network.
extends "res://tests/interface.gd"
var shop
var seq:=0

func reply(result:="",owned:=[],reward:="") -> void:
    seq+=1
    var state:={"sequence":seq,"prices":{"rally":"$2.99","coast":"€2,99"},"owned":owned,
        "ads":true,"privacy":true,"done":shop.serial,"result":result,"reward":reward}
    expect(shop._publish("state",JSON.stringify(state)),"native response")
    advance(1.1)
    await draw()

func run() -> void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args:
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    if args.size()>1:prefix=args[1]
    if not renderer:
        root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
        root.content_scale_size=Vector2i(1730,800)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for n in 24:
        await draw()
        if game.view!="splash":break
    game.home()
    game.bench(false,"paint")
    expect(game.parts.size()==12,"free game hides unavailable products")
    shop=game.profile.counter
    shop.directory=ProjectSettings.globalize_path("user://test-"+str(OS.get_process_id()))
    DirAccess.make_dir_recursive_absolute(shop.directory)
    await reply()
    game.bench(false,"paint")
    game.parts_page(-1)
    advance(1.)
    await draw()
    tap("preview.14")
    advance(1.)
    await draw()
    expect(game.barn.vehicle.tint==14 and game.profile.build.paint==0,"preview without spending")
    expect(shop.counts.rallyPreviews==1 and shop.counts.coastPreviews==0,"locked rally preview")
    await capture("preview")
    game.command("fit")
    expect(shop.serial==0,"generic fit cannot order")
    tap("buy_finish.14")
    expect(shop.busy=="buy","explicit purchase")
    await reply("cancelled")
    expect(game.profile.build.paint==0,"cancel keeps original")
    tap("buy_finish.14")
    await reply("owned",["rally"])
    tap("fit")
    advance(3.)
    await draw()
    expect(game.profile.build.paint==14 and game.profile.coins==560,"fit without spending coins")
    await capture("owned")
    tap("restore_paint")
    expect(shop.busy=="restore","restore button")
    await reply("restored",["rally"])
    game.home()
    for attempt in 3:
        game.activate_order(0,"garage",true)
        advance(.9)
        var j:=game.journey
        j.skip()
        expect(j.rig.tint==14,"custom finish reaches the road")
        game.pilot=Hand.new("sharp",0)
        for frame in 1200:
            game._process(.1)
            if j.phase!=Journey.DRIVING:break
            if frame==65:await capture("drive"+str(attempt))
        game.pilot=null
        if not expect(j.phase==Journey.PARK,"delivered"):break
        j.skip()
        j.skip()
        advance(2.)
        await draw()
        if attempt<2:
            expect("ad_tip" not in game.ui.buttons,"keep prize and promotion clear")
            game.home()
            continue
        await draw()
        expect(shop.counts.deliveries==3 and shop.counts.adOffers==1,"only count a visible offer once")
        await capture("pay")
        var paid:=game.profile.coins
        tap("ad_tip")
        await draw()
        expect(shop.counts.adFirstTaps==1,"offer taken")
        expect(shop.busy=="ad" and game.mix.paused,"audio pauses while presenting")
        await capture("wait")
        tap("skip_ad")
        expect(not shop.busy and not game.mix.paused and game.profile.coins==paid,"leave loading with pay intact")
        await reply("cancelled",["rally"])
        shop.delivered(game.real_time)
        await draw()
        tap("ad_tip")
        await reply("earned",["rally"],"video-1")
        expect(game.profile.coins==paid+75 and not game.mix.paused,"bonus after grant")
        expect("ad_tip" not in game.ui.buttons,"retire the offer")
        await capture("bonus")
        tap("retry")
        advance(1.)
        expect(game.view in ["loading","drive"],"replay after rewarded ad")
    print("Workshop and delivery ",checks," checks, ",errors," failures")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(int(errors>0))
