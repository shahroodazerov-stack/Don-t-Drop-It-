## Exercise the 18 photo assignments with a disposable profile and album.
## -- --qa [screenshot prefix] [all|animal IDs] [high|low]
extends "res://tests/postcards.gd"

func test_album()->void:
    var guide:=game.profile.safari
    var total:=guide.MARKERS.size()
    var cache:Dictionary={}
    if "low" in args:game.profile.prefs.graphics=0
    if "high" in args:game.profile.prefs.graphics=2
    game._settings()
    game.home()
    advance(.94)
    await visit("album")
    if not expect(game.view=="album","album"):return
    await visit("wildlife")
    if not expect(game.view=="wildlife","open notes"):return
    await capture("start")
    key(KEY_BRACKETRIGHT)
    expect(guide.page==1,"next")
    await capture("shore")
    pad(JOY_BUTTON_RIGHT_SHOULDER)
    expect(guide.page==2,"third")
    await capture("set")
    await visit("trail.1040")
    expect(game.view=="wildlife","protected ticket")
    await visit("back")
    expect(game.view=="album","back")
    game.home()
    # Unlock the story regions and use the normal loaner and route planner.
    # The photo button stays hidden until the first job is done.
    game.profile.scores[0]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    for zone in 6:
        for n in range(1,5):
            game.profile.scores[zone*8+n]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    for id:int in guide.MARKERS:
        if "all" not in args and str(id) not in args:continue
        var key0:=int(guide.MARKERS[id][0])
        if not cache.has(key0):cache[key0]=[]
        cache[key0].append(id)
    if not expect(not cache.is_empty(),"requested targets"):return
    var n_shots:=0
    for route_id:int in cache:
        var look:Array=cache[route_id].duplicate()
        game.open_safari()
        game.command("trail."+str(look[0]))
        if not expect(game.view=="ticket" and game.order_id==route_id and game.spec.loan,"valid loaner "+str(route_id)):return
        if route_id==0:
            advance(.8)
            await capture("loaner")
        game.command("drive")
        for tick in 56:
            if game.view!="packing":break
            game._process(.05)
        if not expect(game.view=="loading","pickup"):return
        game.journey.skip()
        if not expect(game.journey.phase==Journey.DRIVING,"road"):return
        game.pilot=Hand.new("sharp")
        var j:=game.journey
        var list:=j.houses.shore.exhibits
        for tick in 2400:
            game._process(.05)
            if j.phase!=Journey.DRIVING:break
            var d:=j.d
            var candidate:=guide.closest(list,d.s,false)
            if not candidate or not candidate in look:continue
            if not list.any(func(e):return e.id==candidate and e.s-d.s<=12.):continue
            var start:=d.time
            var cockpit:=j.camera.transform
            if n_shots==0:
                await capture("hint")
                await visit("wild_shot")
                expect(guide.subject()>0,"auto focus")
                game.command("center")
                expect(guide.subject()==0,"camera reset")
                key(KEY_BRACKETRIGHT)
            else:
                key(KEY_P)
                pad(JOY_BUTTON_DPAD_RIGHT)
            if not expect(game.view=="photo" and guide.nearby,"ready"):return
            if n_shots==0:
                expect(guide.subject()>0,"keyboard")
                game.orbit(Vector2(.0,.0),.0,5.)
                expect(guide.framed(j.camera,j.earth)==0,"miss")
                game.command("center")
                game.command("catch")
            for step in guide.nearby.size()+1:
                var id:=guide.subject()
                if id in look:
                    look.erase(id)
                    var focus:=guide.framed(j.camera,j.earth)
                    expect(focus==id,"framing %d, got %d"%[id,focus])
                    print("Found ",id," on ",route_id," at ",roundi(d.s-j.route.start),"m")
                    if renderer:
                        advance(.36)
                        await capture("%04d"%id)
                        var total0:=game.profile.coins
                        var total1:=total0+guide.FEE+(guide.BONUS if n_shots==total-1 else 0)
                        if not await snap("job-%04d-"%route_id):return
                        expect(guide.seen.has(id) and game.profile.coins==total1,"paid "+str(id))
                        if n_shots==0 or n_shots==total-1:
                            advance(.57)
                            await capture("paid"+str(n_shots))
                            if not await snap("job-%04d-"%route_id):return
                            expect(game.profile.coins==total1,"no double pay")
                    else:
                        var name:="job-%04d-2026-08-12T04-12-09-s%04d.png"%[route_id,id]
                        expect(guide.collect(id,name)>=guide.FEE,"first")
                        expect(guide.collect(id,name)==0,"repeat")
                    n_shots+=1
                if not look:break
                game.change_focus(1)
            expect(d.time-start<.05,"time stopped")
            game.go_back()
            expect(game.view=="drive","drive again")
            expect(j.camera.transform.origin.distance_to(cockpit.origin)<1.,"same view")
            if not look:break
        expect(look.is_empty(),"hidden subjects "+str(look))
        game.pilot=null
        game.home()
        await process_frame
    expect(n_shots>0,"photographed")
    if "all" in args:expect(n_shots==total,"full set")
    expect(game.profile.save(),"persist")
    var p:=Profile.new(game.depot,game.profile.path)
    p.read()
    expect(p.safari.seen==guide.seen and n_shots==p.safari.seen.size(),"restored")
    p.safari.restore({1056:"../job-no.png","1029":5})
    expect(p.safari.seen.is_empty(),"ignore damaged data")
    if renderer:
        game.open_album()
        advance(1.)
        await capture("album")
        for card in game.album.entries:
            expect(card.wildlife in guide.seen and card.title==game.board.label(card.wildlife),"labelled")
        expect(game.album.entries.size()==created.size(),"indexed")
        await visit("wildlife")
        await capture("filled")
    print("Photographed ",n_shots," subjects on ",cache.size()," routes")
