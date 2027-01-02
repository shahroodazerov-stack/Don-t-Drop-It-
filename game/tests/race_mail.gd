## --qa [capture prefix]  Two deliveries against a link, one saved personal best.
extends "res://tests/interface.gd"
const Mail:=preload("res://play/race_mail.gd")

func protocol() -> Dictionary:
    var example:=PackedFloat32Array()
    for i in 186:example.append(i*.22)
    example.append(40.75)
    var link:=Mail.link(0,3,example,556.,3.)
    print("Challenge ",link)
    var fragment:=link.trim_prefix(Mail.SITE)
    var invite:=Mail.read(fragment,game.board)
    if not expect(not invite.is_empty(),"read a shared trip"):return {}
    var ghost:=Mail.trace(invite.times,556.,3.)
    expect(ghost.size()==example.size() and ghost[-1]==40.75,"short final segment")
    expect(ghost[0]==0. and ghost[50]>10. and ghost[50]<12.,"matches intermediate splits")
    for malformed in ["",fragment+"A",fragment.left(-1),fragment.left(-1)+"!",Mail.PREFIX+"A".repeat(48)]:
        expect(Mail.read(malformed,game.board).is_empty(),"ignore broken mail")
    expect(Mail.link(8,3,example,556.,3.).is_empty(),"no locked story job")
    for key in game.board.all:
        if not Mail.open_to_all(key):continue
        var encoded:=Mail.link(key,2,example,556.,3.)
        expect(Mail.read(encoded.trim_prefix(Mail.SITE),game.board).get("id",-1)==key,"job "+str(key))
    return invite

func trial() -> void:
    var invite:=protocol()
    if not invite:return
    game.profile.prefs.ghost=false
    game.invitation=invite
    advance(2.)
    await draw()
    await capture("letter")
    tap("start")
    advance(2.)
    if game.view=="loading":game.command("skip")
    await draw()
    if not expect(game.view=="drive","launch from invitation"):return
    var before:=game.profile.coins
    var j:=game.journey
    expect(j.invitation==invite and j.comparison[-1]==40.75,"shared splits")
    expect(not j.courier,"no delivery prompt during a shared race")
    expect(game.profile.pace.is_empty(),"no imported records")
    game.pilot=Hand.new("sharp",0)
    for frame in 1200:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
        if frame==32:
            expect(j.rival_progress>0. and not game.profile.prefs.ghost,"challenge without changing solo settings")
            await capture("plane")
    game.pilot=null
    if not expect(j.phase==Journey.PARK,"reach the orchard"):return
    var personal:PackedFloat32Array=game.profile.pace[j._key]
    expect(personal[-1]<40.75 and j.comparison[-1]==40.75,"finish is personal")
    expect(game.profile.coins==before+game.ui._take_home(j.earnings),"no added pay")
    var letter:=Mail.read(j.race_link.trim_prefix(Mail.SITE),game.board)
    if expect(not letter.is_empty(),"share this actual finish"):
        expect(absf(letter.times[-1]-j.d.time)<.006,"time accurate to hundredths")
        expect(letter.stars==j.stats.stars,"star count")
        print("Finish ",j.race_link)
    j.skip()
    j.skip()
    advance(1.5)
    await draw()
    expect("copy_race" in game.ui.buttons,"offer a return challenge beside the receipt")
    await capture("result")
    tap("payout")
    await draw()
    expect("copy_race" in game.ui.buttons,"copy action inside slip")
    await capture("slip")
    tap("retry")
    advance(2.)
    if game.view=="loading":game.command("skip")
    await draw()
    j=game.journey
    expect(j.comparison[-1]==40.75 and j.personal_time==personal[-1],"retry keeps targets separate")
    game.pilot=Hand.new("sharp",0)
    for frame in 1200:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
    game.pilot=null
    if expect(j.phase==Journey.PARK,"repeat finish"):
        expect(game.profile.pace[j._key][-1]<=personal[-1],"slower trip cannot replace a record")
    game.home()
    game.activate_order(0,"garage",true)
    advance(2.)
    expect(is_instance_valid(game.journey.courier),"unclaimed letter returns on a solo trip")
    expect(game.journey.invitation.is_empty() and not game.journey.showing_rival(),"back to solo settings")

func run() -> void:
    args=OS.get_cmdline_user_args()
    if "--qa" not in args:quit(2);return
    renderer=DisplayServer.get_name()!="headless"
    if args.size()>1:prefix=args[1]
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for n in 24:
        await draw()
        if game.view!="splash":break
    await trial()
    print("Race mail ",checks," checks, ",errors," failures")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(int(errors>0))
