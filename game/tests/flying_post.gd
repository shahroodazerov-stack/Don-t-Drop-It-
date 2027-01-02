## Mail, replies, a complete delivery and persistence across page changes.
## Use the disposable camera profile from the album tests.
extends "res://tests/postcards.gd"
const Courier:=preload("res://play/courier.gd")

class Collector extends Hand:
    var post:Courier
    func read(d,dt:=5./60.) -> void:
        super(d,dt)
        if post.flying() and post.released<.0:
            grip=false
            if post.elapsed>.62 and d.v>1.:
                gas=.0
                brake=.0

func _window()->void:
    var post:=Courier.new()
    post.station=231.
    for step in [.008,.016667,.05]:
        for rule in 7:
            post.reset()
            var cues:=[]
            var t:=.0
            while t<4.8:
                var s:=post.station-(132. if rule==0 else (9. if rule==1 else 77.))
                var held:=rule==3 or (rule==6 and t<2.73)
                var cue:=post.step(step,s,0. if rule==2 else 14.,t,float(held),float(rule==5))
                if cue:cues.append(cue)
                t+=step
            expect(post.caught==(rule==4),"only coasting, once, in range")
            expect(cues.count(&"stamp")==int(rule==4),"a single handoff cue")
            expect(cues.count(&"bird")==int(rule>=3),"only one approach")
    post.reset()
    post.minimum=201.
    expect(not post.step(.05,171.,12.,.0,.0,.0) and not post.flying(),"no prompt on the opening hill")
    post.free()

func _read_all()->void:
    var p:=game.profile
    var result:={"stars":2,"time":28.,"distance":320.,"chain":3,"picked":3,"health":.81,"tip":89,"mail":true}
    for i in 7:
        var id:=i*8
        var job:Dictionary=game.board.all[id]
        var count:=p.letters
        var pay:=p.record(job,result)
        expect(pay.letter==(-1 if i==0 else i),"one letter per district")
        expect(p.has_letter(i),"letter acquired")
        expect(p.letters==(count|(1<<i)),"earlier letters kept")
        expect(p.record(job,result).letter<0,"cannot acquire twice")
    var old:=Profile.new(game.depot,p.path)
    old.read()
    expect(old.letters==127 and not old.has_letter(7) and not old.has_letter(-1),"valid set survives reload")
    await visit("album")
    await visit("letters")
    expect(game.view=="letters","album shortcut")
    for i in 7:
        await visit("show_letter."+str(i))
        var stage:=game.ui.theatre
        if not expect(stage and stage.district==i and stage.opened,"open toy "+str(i)):return
        var start:=stage.winding
        await visit("wind")
        expect(stage.winding>start,"wind the key")
        stage.drag(75.)
        expect(stage.spin>.45,"turn the model")
        await capture("stage%d"%i)
    await visit("back")
    expect(game.view=="album" and not game.ui.theatre,"close the theatre")

func _river()->void:
    var field:=preload("res://play/valley.gd").new()
    field.add_child(field.horizon)
    field.lake_height=-8.
    field.waters.append({"direction":Vector3.RIGHT,"level":-2.,"length":38.,"center":Vector3.ZERO})
    expect(field.submerged(Vector3(17.,-3.,29.)),"tree in river above lake")
    expect(not field.submerged(Vector3(17.,-1.,29.)),"high bank")
    expect(not field.submerged(Vector3(21.,-3.,1.)),"outside the bridge cut")
    expect(not field.submerged(Vector3(1.,-3.,45.)),"off the end of the water mesh")
    field.free()

func test_album()->void:
    _window()
    _river()
    game.home()
    advance(.9)
    await visit("letters")
    if not expect(game.view=="letters","post drawer"):return
    expect(not game.ui.theatre.opened and is_instance_valid(game.ui.theatre.guest),"unopened letter")
    await capture("locked")
    await visit("back")
    game.activate_order(0,"garage",true)
    advance(2.)
    if game.view=="loading":game.journey.skip()
    var j:=game.journey
    if not expect(is_instance_valid(j.courier),"first delivery"):return
    j.toggle_photo()
    j.invite(true)
    expect(not j.sitter and j.picture_side==0,"collect the set before inviting")
    j.toggle_photo()
    var show:=j.houses.fair
    show.honk(2.,show.station-75.)
    expect(not show.answer(2.3),"no reply from a distant stage")
    show.honk(3.,show.station-36.)
    expect(not show.answer(3.12) and show.answer(3.25) and not show.answer(3.27),"one reply after horn")
    show.honk(4.7,show.station-11.)
    show.reset()
    expect(not show.answer(5.),"clear pending sound on retry")
    var party:=j.end.reception
    if not expect(party and party.family.size()==5,"wedding party"):return
    party.pose(.62,.0,1.)
    expect(party.family[1].mood=="Gasp","Gran sees the stumble")
    party.pose(.939,.0,1.)
    expect(party.glint.visible,"picture before the receipt")
    party.pose(.939,.0,.0)
    expect(not party.glint.visible,"no glint with motion off")
    party.pose(.0,.0,1.)
    var driver:=Collector.new("sharp",0)
    driver.post=j.courier
    game.pilot=driver
    var first_prompt:=true
    for i in 1600:
        game._process(.05)
        if first_prompt and j.courier.together>.39:
            first_prompt=false
            var hint:=j.d.hint
            var rules:=j.d.twist
            expect(game.ui._mail_caption(j,rules)=="Keep coasting","clear road")
            j.d.hint={"wait":1.}
            expect(game.ui._mail_caption(j,rules)=="Nell’s mail","gate takes priority")
            j.d.hint=hint
            rules.leap={"t":.1}
            expect(game.ui._mail_caption(j,rules)=="Nell’s mail","fish takes priority")
            rules.leap.clear()
            await capture("coast")
        if j.courier.caught or j.phase!=Journey.DRIVING:break
    expect(j.courier.caught and not game.profile.letters,"nothing saved before the finish")
    await capture("slip")
    j.again()
    expect(not j.courier.caught and not j.courier.flying(),"retry clears loose mail")
    driver=Collector.new("sharp",0)
    driver.post=j.courier
    game.pilot=driver
    for i in 1600:
        game._process(.05)
        if game.view in ["paid","crash"]:break
    game.pilot=null
    if not expect(game.view=="paid" and game.profile.letters==1,"letter banked at finish"):return
    advance(1.6)
    await capture("award")
    var coins:=game.profile.coins
    var before:=game.profile.counter.counts.duplicate()
    for i in 2:
        await visit("letters")
        if not expect(game.view=="letters" and game.ui.theatre.opened,"read from receipt"):return
        await visit("back")
        expect(game.view=="paid" and game.profile.coins==coins,"no second payout")
        expect(game.profile.counter.counts==before,"no double counting on return")
    game.home()
    await _older_save()
    await _read_all()
    await _company()

func _older_save()->void:
    # Simulate a profile which had already completed this road before
    # Nell arrived. Deliver again without erasing any times or stars.
    game.profile.letters=0
    game.activate_order(0,"garage",true)
    advance(2.)
    if game.view=="loading":game.journey.skip()
    var j:=game.journey
    if not expect(j.courier and j.plane,"an old personal best and an unopened letter"):return
    var driver:=Collector.new("sharp",0)
    driver.post=j.courier
    game.pilot=driver
    for i in 1600:
        game._process(.05)
        if game.view in ["paid","crash"]:break
    game.pilot=null
    expect(game.view=="paid" and game.profile.letters==1,"collect on a replay")
    game.home()

func _company()->void:
    game.home()
    advance(1.4)
    await draw()
    if renderer:expect(game.barn.nell and game.barn.nell.visible,"Nell on the job board")
    await capture("home")
    game.activate_order(0,"jobs")
    game.command("drive")
    advance(1.)
    var j:=game.journey
    j.skip()
    advance(.3)
    expect(not j.courier,"no duplicate letter")
    game.command("photo")
    var clock:=j.d.time
    await visit("invite")
    if not expect(j.picture_side==1 and j.sitter and j.sitter.visible,"Nell in plain photo"):return
    await capture("portrait")
    if renderer and not await snap("job-0000"):return
    await visit("frame_photo")
    await visit("invite")
    expect(j.picture_side==2 and j.sitter.visible,"switch sides")
    game.orbit(Vector2(.41,-.03),-.12)
    await draw()
    if renderer:
        if not await snap("job-0000"):return
        var framed:=Image.load_from_file(directory+created[-1])
        if prefix and prefix!="-":framed.save_png(prefix+"-rosette.png")
        expect(j.camera.unproject_position(j.sitter.global_position).x>root.size.x*.5,"perch follows the portrait")
    await visit("invite")
    expect(j.picture_side==0 and not j.sitter.visible,"send her off")
    await visit("invite")
    game.command("back")
    expect(not j.photo and not j.sitter.visible and j.picture_side==0,"return to the road alone")
    expect(j.d.time==clock,"no time lost posing")
