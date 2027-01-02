## Drive through the touch bindings with the stand-in driver's two thumbs.
## A spill is a driving result. A lost input, stall or payment mismatch is a failure.
## -- --qa [all | 0,4,1257] [24,30,40,60 | uneven] [classic | training] [seed count]
extends "res://tests/thumbs.gd"
const Driver:=preload("res://tests/player.gd")
const SAMPLE:=[0,4,19,25,47,55,3000,3001,3002,3003,3004,1257,1360]
var held:=["",""]
var where:=[Vector2.ZERO,Vector2.ZERO]
var runs:=0
var finished:=0
var perfect:=0
var pauses:=0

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
        if d.twist.milk and d.twist.milk.next(d.twist):
            if driver.horn:return "horn"
        elif d.twist.errand and d.twist.errand.in_use():
            if driver.horn:return "horn"
        elif d.twist.kind!="eggs" or (driver.horn and d.twist.honk_wait<=0.):return "horn"
    if driver.fire and buttons.has("brace"):return "brace"
    if driver.gas>.1:return "gas"
    if driver.brake>.1 and buttons.has("brake"):return "brake"
    return ""

func interrupt_trip() -> void:
    var d:=game.journey.d
    var at:=d.s
    var elapsed:=d.time
    # The QA profile ignores native focus events. Use the normal pause command.
    game.pause_game()
    move_thumb(0,"")
    move_thumb(1,"")
    advance(.86)
    expect(game.view=="pause" and d.s==at and d.time==elapsed,"paused distance and time")
    game.resume()
    expect(game.view=="drive" and game.bindings.touches.is_empty() and not game.bindings.held("gas"),"resume neutral")
    pauses+=1

func drive_job(id:int,rate:int,trial:int) -> void:
    game.home()
    game.activate_order(id,"freight" if id>=1000 and id<3000 else "jobs",true)
    advance(1.)
    if game.view=="loading":game.command("skip")
    await draw()
    if not expect(game.view=="drive","start job %d"%id):return
    runs+=1
    var before:=game.profile.coins
    var j:=game.journey
    var hand:=Driver.new("sharp",id+trial)
    var uneven:=rate==0
    var dt:=1./60. if uneven else 1./rate
    var pause_at:=.23
    var limit:=9000 if uneven else 120*rate
    for tick in limit:
        if uneven:
            dt=1./[60.,90.,30.,60.][(tick/144)%4]
            if tick>0 and tick%271==0:dt=.13
            if j.d.progress()>=pause_at and (held[0] or held[1]):
                interrupt_trip()
                pause_at+=.5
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
    print("Touch ",id," at ","uneven" if uneven else str(rate)+" Hz",", ",stars," stars, ",roundi(j.d.time)," s, seed ",id+trial)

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
    var handling:=args[3] if args.size()>3 else "classic"
    var count:=int(args[4]) if args.size()>4 else 1
    if not expect(handling in ["classic","training"] and count>0,"invalid assist or seed count"):
        quit(2)
        return
    game.profile.prefs.assist=0 if handling=="training" else 1
    game._settings()
    for id in 56:
        game.profile.scores[id]={"stars":3,"time":66.,"tip":100,"runs":1,"best":1.,"stamps":3}
    var jobs:Array=SAMPLE
    if args.size()>1:
        jobs=game.board.all.keys() if args[1]=="all" else Array(args[1].split(",",false))
    var rates:=args[2].split(",",false) if args.size()>2 else PackedStringArray()
    for raw in jobs:
        if not expect(str(raw).is_valid_int() and game.board.all.has(int(raw)),"invalid job "+str(raw)):continue
        for trial in count:
            if rates.is_empty():
                await drive_job(int(raw),[24,30,40,60][runs%4],trial)
                continue
            for rate in rates:
                if rate=="uneven":await drive_job(int(raw),0,trial)
                elif expect(rate.is_valid_int() and int(rate) in range(15,121),"invalid rate "+rate):
                    await drive_job(int(raw),int(rate),trial)
    expect(runs>0,"no jobs selected")
    if "uneven" in rates:expect(pauses>0,"interruption test never paused")
    game.mix.stop_all()
    game.free()
    for n in 4:await process_frame
    print(handling," ",pauses," pauses")
    print("Touch routes ",finished,"/",runs," delivered, ",perfect," perfect, ",checks," checks, ",errors," issues.")
    quit(1 if errors else 0)
