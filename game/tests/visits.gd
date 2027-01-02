## The postcard dial must run one workshop without advancing the truck,
## the crew's tip, the race clock, the receipt or the wildlife collection.
## godot --headless --path game -s res://tests/visits.gd -- --qa
extends "res://tests/interface.gd"

const Plots:=preload("res://play/corners.gd")
const Visit:=preload("res://play/visits.gd")

func scenes()->void:
    var places:=["Rose nursery","Flower stall","Garden party"]
    for district in Plots.SETS:
        for patch in district:places.append(patch[0])
    expect(places.size()==Visit.PLATES.size(),"One camera per shop")
    for label in Visit.SHOWS:
        expect(label in places,"Missing show "+label)
        expect(game.ui.measure(Visit.SHOWS[label],28)<237.,"Button text "+label)
    for label in places:
        if not expect(Visit.PLATES.has(label),"Missing camera "+label):continue
        var frame:Array=Visit.PLATES[label]
        var eye:Vector3=frame[1]
        expect(eye.is_finite() and eye.y>1.4 and eye.z>0. and eye.distance_to(frame[0])>2.8,"Eye "+label)
        expect(frame[2]>=36. and frame[2]<66.,"Aperture "+label)
        var row:=Visit.phrase(label)
        if not expect(row.size() in [2,3,5],"Missing sound "+label):continue
        var sound=game.mix.stream(row[0])
        expect(sound!=null and not sound.loop and sound.get_length()>.03,"Whistle "+label)
        expect(row[2]!="" if row.size()==3 else row[0] in Visit.Foley.DESCRIPTIONS,"Caption "+label)

func play_scene()->void:
    var j:=game.journey
    var dial:=j.visits
    var album:=game.profile.safari
    var stamp:=album.seen.duplicate()
    var balance:=game.profile.coins
    var here:=j.d.s
    var clock:=j.d.time
    var pose:=j.camera.transform
    var day:=j.houses.last_tick
    var phase:=j.phase
    var menu:=game.view
    game.toggle_photo()
    await draw()
    if not expect(game.view=="photo" and not album.nearby.is_empty(),"Open the postcard camera"):return
    var count:=0
    for i in album.nearby.size():
        tap("catch")
        await draw()
        if not dial.shop:continue
        if not expect("clockwork" in game.ui.buttons,"Visible key"):return
        sheet()
        var label:String=dial.shop.site.title
        count+=1
        expect(phase!=Journey.DRIVING or absf(dial.shop.site.station-here)<=dial.RANGE,"Nearby on the route")
        expect(album.subject()==0 and not album.framed(j.camera,j.earth),"No wildlife reward for "+label)
        var at:=dial.time
        tap("clockwork")
        advance(.68)
        await draw()
        expect(dial.time>at+.65 and dial.left>0.,"Wind "+label)
        if dial.sound.size()<5:
            expect(dial.caption!="" and dial.ttl>0.,"Caption "+label)
            if not game.mix.quiet:expect(dial.voice!=null,"Local sound "+label)
        key(KEY_H)
        at=dial.time
        advance(.23)
        expect(dial.time==at and not dial.left,"Keyboard stops the key")
        expect(not dial.ttl and (not dial.voice or not dial.voice.playing),"The sound stops")
        if count<=2:await capture(menu+"-"+str(i))
        pad(JOY_BUTTON_RIGHT_STICK)
        expect(dial.left>0.,"Controller starts the key")
        advance(8.,.1)
        expect(not dial.left and is_equal_approx(dial.time-at,dial.TURN),"One turn stops")
        expect(dial.caption!="","Sound during turn "+label)
        game.orbit(Vector2(.41,.2),-.23)
        tap("clockwork")
    expect(count>0,"A workshop to visit")
    if phase==Journey.PAID:expect(count==j.earth.corners.corners.size(),"Full set at the door")
    game.command("center")
    expect(not dial.shop and not dial.left and album.choice<0,"Centre restores the truck")
    game.change_focus(-1)
    expect(dial.shop!=null,"Reverse selects the last scene")
    game.command("clockwork")
    advance(.33)
    game.go_back()
    expect(game.view==menu and j.phase==phase and not j.photo and not dial.shop,"Back mid-turn")
    expect(j.camera.transform.is_equal_approx(pose),"Restore the camera")
    expect(day==j.houses.last_tick and here==j.d.s and clock==j.d.time,"The world stayed still")
    expect(stamp==album.seen and balance==game.profile.coins,"Rewards didn't change")

func run()->void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args:quit(2);return
    renderer=DisplayServer.get_name()!="headless"
    prefix=args[1] if args.size()>1 else ""
    if not renderer:
        root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
        root.content_scale_size=Vector2i(1067,800)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for i in 35:
        await draw()
        if game.view!="splash":break
    if not game.qa or game.profile.path!="":quit(3);return
    game.profile.prefs.touch=true
    game.profile.prefs.captions=true
    game.home()
    scenes()
    game.activate_order(0,"garage",true)
    advance(1.)
    if game.view=="loading":game.command("skip")
    var j:=game.journey
    var stop=j.earth.corners.corners[0].site
    game.pilot=Hand.new("sharp",0)
    for i in 720:
        game._process(.05)
        if j.d.s>=stop.station-8.:break
    if expect(j.phase==Journey.DRIVING,"En route"):await play_scene()
    for i in 1200:
        game._process(.05)
        if j.phase!=Journey.DRIVING:break
    game.pilot=null
    if expect(j.phase==Journey.PARK,"Arrival"):
        j.skip()
        j.skip()
        advance(.87)
        if expect(game.view=="paid","Receipt"):
            await draw()
            var purse:=j.earnings
            var letter:int=purse.get("letter",-1)
            purse.letter=-1
            await draw()
            if expect("visit" in game.ui.buttons and j.visits.attraction=="Garden party","The juggler is visiting today"):
                var before:=game.profile.coins
                sheet()
                await capture("invite")
                tap("visit")
                await draw()
                expect(j.photo and j.visits.shop and j.visits.shop.site.title=="Garden party" and j.visits.left>0.,"Open the performance")
                advance(.63)
                await draw()
                await capture("juggler")
                game.go_back()
                await draw()
                expect(game.view=="paid" and not j.visits.shop and before==game.profile.coins,"No second payment")
                game.profile.scores[0].runs+=1
                j.visits.advertise(j)
                expect(j.visits.attraction=="Village fete","Next act on a second visit")
            purse.letter=0
            await draw()
            expect("letters" in game.ui.buttons and "visit" not in game.ui.buttons,"Letter wins its slot")
            sheet()
            purse.letter=letter
            await play_scene()
    game.mix.stop_all()
    game.free()
    for i in 4:await process_frame
    print("Visits ",checks," checks, ",errors," issues")
    quit(int(errors>0))
