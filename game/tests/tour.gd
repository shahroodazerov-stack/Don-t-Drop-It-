## Shows a browser every kind of surface, so authoring/shaders.py can list the
## graphics programs. shaders.py adds it to a test export as an autoload.
## The address says what to visit: ?tour=quality,job,job,...
extends Node
const Pilot:=preload("res://tests/pilot.gd")
const Player:=preload("res://tests/player.gd")
const Journey:=preload("res://play/journey.gd")
var game

func _ready() -> void:
    var plan:=str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('tour')")).split(",")
    while not game or game.view=="splash":
        await get_tree().process_frame
        game=get_tree().root.get_node_or_null("DontDropIt")
    # Count the real cold start separately from the garage and roads.
    await frames(3)
    JavaScriptBridge.eval("window.Programs.title = window.Programs.pairs.length")
    print("TOUR title")
    game.qa=true # no saving, and no pause when the window loses focus
    game.profile.prefs.graphics=int(plan[0])
    game._settings()
    for district in 7:
        for job in 4:game.profile.scores[district*8+job]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    game.home()
    await frames(3)
    # Let the factory opening finish first. The workshop shader is a
    # background compile, ready when a driver tries their first respray.
    game.profile.build.paint=9
    game.barn.rebuild(game.profile.build)
    await frames(3)
    # The letter tray adds a separate lit viewport for the moving toy.
    game.profile.letters=1
    game.command("letters")
    await frames(3)
    game.command("wind")
    await frames(3)
    game.command("back")
    game.profile.letters=0
    await frames(2)
    for key in plan.slice(1):await visit(int(key))
    print("TOUR done")

func frames(n:int) -> void:
    for i in n:await get_tree().process_frame

func visit(key:int) -> void:
    game.home()
    game.activate_order(key,"jobs")
    await frames(2)
    game.command("drive")
    while game.view=="packing":await frames(1)
    if not game.journey or game.journey.job.key!=key:
        push_error("Wrong route on the shader tour: %d"%key)
        return
    await frames(2)
    game.command("skip")
    var j:Journey=game.journey
    var hand:Variant=Player.new("sharp",key) if j.d.twist else Pilot.new()
    # Drawing is slow without a graphics card. Drive between the stops unseen.
    game.set_process(false)
    for stop in [.12,.27,.42,.57,.72,.87]:
        while j.d.progress()<stop and j.phase==Journey.DRIVING:
            if hand is Player:hand.read(j.d,1./60.)
            else:hand.read(j.d)
            j.advance(1./60.,hand.gas,hand.brake,hand.steer,hand.fire,hand.horn)
        j.present(.016)
        await frames(2)
    if j.phase==Journey.DRIVING:
        j.toggle_photo()
        await frames(2)
        j.toggle_photo()
        # Use a real spill so the normal goals and recovery receipt exist.
        j.d.fail("Spill")
        j.advance(1./60.,1.)
        for i in 72:j.advance(1./60.)
        j.present(.016)
        await frames(2)
    if j.phase in [Journey.RECOVER,Journey.SPILL]:j.rescue()
    if not j.scored:
        j.d.s=j.route.finish
        j.d._pose(.016,true)
        j._finish()
    for i in 5:
        for k in 60:j.advance(1./60.)
        j.present(.016)
        await frames(2)
    if key==55:
        if j.phase==Journey.HANDOFF:j.skip()
        for t in [7.4,9.6,15.9]:
            j.seconds=t
            j.present(.05)
            await frames(2)
    game.set_process(true)
    print("TOUR ",key)
