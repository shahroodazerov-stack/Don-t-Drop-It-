## Drive through the touch bindings with the stand-in driver's two thumbs.
## A spill is a driving result. A lost input, stall or payment mismatch is a failure.
## -- --qa [all | 0,4,1257] [24,30,40,60]
extends "res://tests/thumbs.gd"
const Driver:=preload("res://tests/player.gd")
const SAMPLE:=[0,4,19,25,47,55,3000,3001,3002,3003,3004,1257,1360]
var held:=["",""]
var where:=[Vector2.ZERO,Vector2.ZERO]
var runs:=0
var finished:=0
var perfect:=0

func move_thumb(id:int,action:String) -> void:
    var before:String=held[id]
    if before==action:return
    if not action:
        finger(id,where[id],false)
    else:
        var buttons:=game.ui.drive_buttons
        if not expect(buttons.has(action),"missing "+action):return
        where[id]=buttons[action].get_center()
        if before:glide(id,where[id])
        else:finger(id,where[id],true)
        expect(game.bindings.touch_held(action),"missed "+action+" after "+before)
    held[id]=action

func pedal(driver:Driver) -> String:
    var buttons:=game.ui.drive_buttons
    var d:=game.journey.d
    if buttons.has("horn"):
        if d.twist.kind!="eggs" or (driver.horn and d.twist.honk_wait<=0.):return "horn"
    if driver.fire and buttons.has("brace"):return "brace"
    if driver.gas>.1:return "gas"
    if driver.brake>.1 and buttons.has("brake"):return "brake"
    return ""

func drive_job(id:int,rate:int) -> void:
    game.home()
    game.activate_order(id,"freight" if id>=1000 and id<3000 else "jobs",true)
    advance(1.)
    if game.view=="loading":game.command("skip")
    await draw()
    if not expect(game.view=="drive","start job %d"%id):return
    runs+=1
    var before:=game.profile.coins
    var j:=game.journey
    var hand:=Driver.new("sharp",id)
    var dt:=1./rate
    for tick in 120*rate:
        hand.read(j.d,dt)
        # A headless frame doesn't draw the HUD. Rebuild the same live areas.
        game.ui.drive_buttons.clear()
        game.ui.layout_pedals()
        move_thumb(0,"left" if hand.steer<0. else ("right" if hand.steer>0. else ""))
        move_thumb(1,pedal(hand))
        game._process(dt)
        if j.phase!=Journey.DRIVING:break
    move_thumb(0,"")
    move_thumb(1,"")
    expect(game.bindings.touches.is_empty(),"no thumb carried into handoff")
    var stars:=0
    if j.phase==Journey.PARK:
        finished+=1
        stars=j.stats.stars
        if stars==3:perfect+=1
        var total:=0
        for value in game.ui._pay_lines(j.earnings).values():total+=value
        expect(game.profile.coins==before+total,"wallet on job %d"%id)
        j.skip()
        j.skip()
        advance(.6)
        expect(game.view=="paid","receipt on job %d"%id)
    else:
        expect(j.phase in [Journey.SPILL,Journey.RECOVER],"stalled on job %d"%id)
    print("Touch ",id," at ",rate," Hz, ",stars," stars, ",roundi(j.d.time)," s")

func run() -> void:
    args=OS.get_cmdline_user_args()
    if args.is_empty() or args[0]!="--qa":
        quit(2)
        return
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for n in 20:
        await draw()
        if game.view!="splash":break
    game.profile.prefs.touch=true
    game.profile.prefs.guide=true
    game._settings()
    for id in 56:
        game.profile.scores[id]={"stars":3,"time":66.,"tip":100,"runs":1,"best":1.,"stamps":3}
    var jobs:Array=SAMPLE
    if args.size()>1:
        jobs=game.board.all.keys() if args[1]=="all" else Array(args[1].split(",",false))
    var rates:=args[2].split(",",false) if args.size()>2 else PackedStringArray()
    for id in jobs:
        if rates:
            for rate in rates:
                if expect(int(rate) in range(15,121),"invalid rate"):
                    await drive_job(int(id),int(rate))
        else:await drive_job(int(id),[24,30,40,60][runs%4])
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    print("Touch routes ",finished,"/",runs," delivered, ",perfect," perfect, ",checks," checks, ",errors," issues.")
    quit(1 if errors else 0)
