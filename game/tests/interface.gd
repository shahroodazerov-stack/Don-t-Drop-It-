## Run with --path game -s res://tests/interface.gd -- --qa
## Set --resolution on a display. Headless Godot has a fixed 64×64 window.
extends "res://tests/game.gd"
const Page:=preload("res://ui/ink.gd")

func run() -> void:
    args=OS.get_cmdline_user_args()
    if not "--qa" in args:
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    if not renderer:
        root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
        root.content_scale_size=Vector2i(1730,800)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for tick in 20:
        await draw()
        if game.view!="splash":break
    if expect(game.view=="opening","boot"):
        print("Interface at ",root.size," / page ",Vector2(game.ui.w,game.ui.h))
        frames()
        targets()
        await options()
        for key in [0,3,5]:
            await drive(key)
    print("Interface ",checks," checks, ",errors," failures.")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    quit(1 if errors else 0)

func drive(id:int) -> void:
    game.activate_order(id,"garage",true)
    advance(1.)
    if not expect(game.view=="loading","pickup for job "+str(id)):return
    game.command("skip")
    advance(.5)
    await draw()
    if not expect(game.view=="drive","start job "+str(id)):return
    var d:=game.journey.d
    var pads:=game.ui.drive_buttons
    var active:=Rect2(0.,0.,game.ui.w,game.ui.h)
    var kind:=d.twist.kind
    for tag in ["view","pause"]:
        expect(tag in game.ui.buttons,kind+" needs "+tag)
    expect("brace" not in pads,kind+" uncharged boost cannot be pressed")
    for n in d.twist.CHAIN:d.twist.pay(1.,"Drift")
    await draw()
    expect("brace" in pads,kind+" charged boost is live")
    for key in ["left","right","gas"]:expect(key in pads,kind+" needs "+key)
    expect(pads.has("brake")==(kind!="piano"),kind+" brake")
    expect(pads.has("horn")==(kind=="eggs"),kind+" horn")
    for key:String in pads:
        var area:Rect2=pads[key]
        expect(active.encloses(area),kind+" off screen "+key)
        expect(area.size.x>=100. and area.size.y>=100.,kind+" small "+key)
        for tag:String in game.ui.buttons:
            expect(not area.intersects(game.ui.buttons[tag]),kind+" overlap "+key+" / "+tag)
        for other:String in pads:
            if key<other:
                expect(not area.grow(7.9).intersects(pads[other]),kind+" gap "+key+" / "+other)
    if pads.has("gas"):
        touch(0,"gas",true)
        advance(.3)
        touch(0,"gas",false)
        expect(game.journey.started and d.v>.0,kind+" touch launch")
    game.home()

func frames() -> void:
    var canvas:=Vector2(1730.,800.)
    var glass:=Vector2(2556.,1179.)
    var right:=Page.safe_frame(canvas,glass,Rect2(0.,0.,2415.,1116.))
    var left:=Page.safe_frame(canvas,glass,Rect2(141.,0.,2415.,1116.))
    expect(left.is_equal_approx(right),"landscape rotation retains the same safe frame")
    expect(is_equal_approx(left.get_center().x,canvas.x*.5),"centre the page between notches")
    expect(left.end.y<canvas.y and left.position.y==.0,"leave the home indicator clear")
    expect(Page.safe_frame(canvas,glass,Rect2())==Rect2(Vector2.ZERO,canvas),"missing insets")
    expect(Page.safe_frame(canvas,Vector2.ZERO,Rect2())==Rect2(Vector2.ZERO,canvas),"missing screen dimensions")
    var point:=Vector2(125.,528.)
    expect(game.ui.to_page(game.ui.to_screen(point)).is_equal_approx(point),"screen conversion")

func targets() -> void:
    var ui:=game.ui
    var sheet:=ui.buttons
    ui.buttons={"a":Rect2(30.,30.,58.,58.),"b":Rect2(100.,30.,58.,58.)}
    expect(ui.target_at(Vector2(59.,8.))=="a","touch above a small button")
    expect(ui.target_at(Vector2(96.,50.))=="b","empty space chooses the closer button")
    expect(ui.target_at(Vector2(84.,50.))=="a","direct touch beats neighbour padding")
    expect(ui.target_at(Vector2(59.,3.))=="","don't reach across empty space")
    ui.buttons=sheet

func options() -> void:
    await draw()
    click("settings")
    await draw()
    if expect(game.view=="settings","open title settings"):
        var ghost:bool=game.profile.prefs.ghost
        tap("opt.ghost")
        expect(game.profile.prefs.ghost!=ghost,"pace switch off")
        await draw()
        expect(not game.ui.hover,"a finger cannot hover after release")
        click("opt.ghost")
        expect(game.profile.prefs.ghost==ghost,"pace switch on")
        await draw()
        expect(game.ui.hot("opt.ghost"),"a mouse can still hover after a touch")
        click("apply")

func tap(tag:String) -> void:
    if not expect(tag in game.ui.buttons,"missing "+tag):return
    var point:Vector2=game.ui.to_screen(game.ui.buttons[tag].get_center())
    for pressed in [true,false]:
        var event:=InputEventScreenTouch.new()
        event.index=8
        event.position=point
        event.pressed=pressed
        game._input(event)
