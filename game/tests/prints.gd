## Render the same frozen delivery as a plain photo and a souvenir. The
## album, assignment credit and keyboard controls must work for both.
##   godot --path game -s res://tests/prints.gd -- --qa [prefix] [touch] [low]
extends "res://tests/postcards.gd"

func preview(id:int,tag:String) -> void:
    game.command("hide")
    var plate:=game.border
    if expect(plate and game.hide_ui,"Postcard preview"):
        expect(plate.subject==id and plate.district==0,"Subject and district match")
        await draw()
        expect(game.ui.buttons.is_empty(),"No controls on the print")
        await capture(tag)
    key(KEY_ENTER)
    expect(not game.hide_ui and not game.border,"One press dismisses the preview")

func test_album() -> void:
    if "touch" in args:game.profile.prefs.touch=true
    if "low" in args:game.profile.prefs.graphics=0
    game._settings()
    game.profile.scores[0]={"stars":1,"runs":1,"time":99.,"best":1.,"stamps":1}
    game.home()
    game.activate_order(0,"jobs")
    game.command("drive")
    advance(.65)
    var j:=game.journey
    if not expect(game.view=="loading","Start the cake"):return
    j.skip()
    game.pilot=Hand.new("sharp")
    advance(4.)
    game.command("photo")
    advance(.5)
    if not expect(game.view=="photo" and not game.framed_print,"Plain default"):return
    game.command("hide")
    expect(game.hide_ui and not game.border,"Clean view")
    key(KEY_ENTER)
    await draw()
    if renderer:
        if not await snap("job-0000"):return
        await visit("frame_photo")
    else:game.command("frame_photo")
    var frozen:=j.d.time
    expect(game.framed_print,"Postcard selected")
    await capture("controls")
    await preview(210,"preview")
    if renderer:
        if not await snap("job-0000"):return
        var raw:=Image.load_from_file(directory+created[0])
        var framed:=Image.load_from_file(directory+created[1])
        if not expect(raw and framed and raw.get_size()==framed.get_size(),"Same resolution"):return
        var paper:=framed.get_pixel(2,2)
        expect(paper.r>.8 and paper.g>.75 and paper.b>.60,"Cream border in PNG")
        expect(paper!=raw.get_pixel(2,2),"The frame makes it to disk")
        var mid:=framed.get_size()/2
        expect(raw.get_pixelv(mid).is_equal_approx(framed.get_pixelv(mid)),"Unchanged centre")
        if prefix and prefix!="-":framed.save_png(prefix+"-souvenir.png")
    expect(not game.shutter and game.ui.visible and not game.border and j.d.time==frozen,"Shutter leaves the truck frozen")
    game.command("back")
    if not expect(game.view=="drive" and not game.border,"Back to road"):return
    var guide:=game.profile.safari
    for i in 1200:
        game._process(.05)
        if guide.closest(j.houses.shore.exhibits,j.d.s)==1028:
            game.command("wild_shot")
            break
    if not expect(game.view=="photo" and guide.subject()==1028,"Camera found the animal"):return
    advance(.5)
    await preview(1028,"wildlife")
    if renderer:
        var before:=game.profile.coins
        if not await snap("job-0000"):return
        expect(guide.seen.has(1028) and game.profile.coins==before+guide.FEE,"Framed wildlife still earns credit")
        game.album.scan(game.board,game.db,game.profile.photos)
        expect(game.album.total==3 and game.album.entries.any(func(item):return item.wildlife==1028),"Wildlife and ordinary prints in album")
        game.album.release()
    game.command("frame_photo")
    expect(not game.framed_print,"Switch back to plain")
    game.command("back")
    game.command("frame_photo")
    expect(not game.framed_print,"Frame setting only in photo mode")
