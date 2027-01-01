## The daily delivery is the only way to add a district to the book.
extends "res://tests/postcards.gd"

func test_album() -> void:
    game.touch_mode=true
    var p:Profile=game.profile
    var order:Dictionary=game.board.all[Profile.daily_order()]
    var delivery:={"stars":2,"time":32.,"distance":320.,"chain":3,"picked":4,"health":.8,"tip":109}
    game.home()
    game.activate_order(order.key,"garage")
    advance(1.)
    await capture("ticket")
    game.home()
    await visit("album")
    await capture("album")
    await visit("stamps")
    expect(game.view=="stamps" and p.collected==0,"new stamp book")
    expect(not p.choose_stamp(0) and not p.choose_stamp(-2),"no shortcuts")
    await capture("blank")
    game.go_back()
    expect(game.view=="album","back to empty album")
    for i in 8:
        p.daily.day=Profile.today()-3
        var result:=p.record(order,delivery)
        expect(result.district_stamp==(i if i<7 else -1) and result.daily==150,"daily stamp after a gap")
        expect(p.record(order,delivery).district_stamp==-1,"one stamp per day")
        expect(p.collected==mini(7,i+1),"permanent collection")
        if i==2:
            await visit("stamps")
            await capture("partial")
            await visit("postage.2")
            expect(game.view=="album" and p.postage==2,"selection returns to book")
    var recovered:=Profile.new(game.depot,p.path)
    recovered.read()
    expect(recovered.collected==7 and recovered.postage==2 and not recovered.choose_stamp(7),"only valid stamps survive")
    game.home()
    game.activate_order(0,"garage",true)
    advance(2.)
    var j:=game.journey
    if game.view=="loading":j.skip()
    game.pilot=Hand.new("sharp",0)
    advance(4.)
    game.pilot=null
    game.command("photo")
    advance(.5)
    await visit("frame_photo")
    await capture("controls")
    await visit("stamps")
    await capture("book")
    var when:=j.d.time
    await visit("postage.6")
    expect(game.view=="photo" and game.framed_print and p.postage==6,"choose commemorative")
    game.command("hide")
    await draw()
    expect(game.border and game.border.choice==6,"on the actual print")
    await capture("print")
    key(KEY_ENTER)
    if renderer:await snap("job-0000")
    await visit("stamps")
    await visit("postage.auto")
    expect(p.postage==-1 and j.d.time==when,"restore automatic stamp and preserve paused trip")
    game.go_back()
    expect(game.view=="drive","return to road")
    p.collected=0
    game.pilot=Hand.new("sharp",0)
    for frame in 1100:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
    game.pilot=null
    if not expect(j.phase==Journey.PARK,"finish test trip"):return
    # Stand in for today's order to keep this visual check independent of the calendar.
    j.earnings.district_stamp=0
    j.earnings.daily=150
    j.earnings.cash+=150
    p.coins+=150
    p.collected=1
    j.skip()
    j.skip()
    advance(1.5)
    await draw()
    await capture("receipt")
    await visit("stamp_photo.0")
    expect(game.view=="photo" and game.border and game.border.choice==0,"preview from receipt")
    key(KEY_ENTER)
    game.go_back()
    expect(game.view=="paid","back to receipt")
