## Run with --path game -s res://tests/interface.gd -- --qa
## Set --resolution on a display. Headless Godot has a fixed 64×64 window.
extends "res://tests/game.gd"
const Drive:=preload("res://play/drive.gd")
const Course:=preload("res://play/course.gd")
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
        var unit:int=game.profile.prefs.unit
        game.profile.prefs.unit=0
        expect(game.ui._odometer(16.09344)=="16.1 km","metric odometer")
        game.profile.prefs.unit=1
        expect(game.ui._odometer(16.09344)=="10.0 mi","US odometer")
        game.profile.prefs.unit=unit
        expect(game.ui.race_time(59.998)=="1:00.00","round through a minute")
        expect(game.ui._time_note(INF,22.)=="","no rival on first finish")
        expect(game.ui._time_note(24.,23.97)=="0.03 s faster","show narrow win")
        expect(game.ui._time_note(24.,24.)=="Matched best","tie the record")
        expect(game.ui._time_note(24.,25.)=="Best  0:24.00","show the next target")
        targets()
        lane_hints()
        fish_hints()
        shade_hints()
        catch_hints()
        await options()
        await dispatch(false)
        for key in [0,2,3,4,5,6,1314,1341,1370]:
            await drive(key)
        var prior:=game.profile.scores.duplicate(true)
        for i in 56:game.profile.scores[i]={"stars":2}
        for key in [11,20,26,32,36,37,42,43]:await drive(key)
        game.profile.scores.assign(prior)
        await rewards()
        await dispatch(true)
        await ticket_fit()
        await catalogues()
        await field_guide()
        await workbench()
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
    expect(pads.has("horn")==(kind in ["eggs","round","band","hop","salvage","kettle"]),kind+" horn")
    for key:String in pads:
        var area:Rect2=pads[key]
        expect(active.encloses(area),kind+" off screen "+key)
        expect(area.size.x>=100. and area.size.y>=100.,kind+" small "+key)
        for tag:String in game.ui.buttons:
            expect(not area.intersects(game.ui.buttons[tag]),kind+" overlap "+key+" / "+tag)
        for other:String in pads:
            if key<other:
                expect(not area.grow(7.9).intersects(pads[other]),kind+" gap "+key+" / "+other)
    if id==37:
        game.journey.started=true
        var previous:int=game.profile.prefs.unit
        for unit in 2:
            game.profile.prefs.unit=unit
            game.ui._instruction(d.twist)
            var goal:String=["30 km/h","19 mph"][unit]
            expect(game.ui.instruction.ends_with(goal),"telescope uses the selected unit")
        game.profile.prefs.unit=previous
        game.journey.started=false
    if id==0:await false_start(d)
    if pads.has("gas"):
        touch(0,"gas",true)
        advance(.3)
        touch(0,"gas",false)
        expect(game.journey.started and d.v>.0,kind+" touch launch")
    if id==0:
        await pause_menu()
        await field_trip()
        await recovery()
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
    expect(ui.target_at(Vector2(59.,1.))=="","don't reach across empty space")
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
        await control_pages()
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

## Any empty patch restarts a dropped load. A repeated spill offers a
## lighter assist for this run without taking over the next delivery.
func recovery() -> void:
    var j:=game.journey
    var saved:int=game.profile.prefs.assist
    for i in 4:
        if i:
            await draw()
            touch(0,"gas",true)
            advance(.15)
            touch(0,"gas",false)
        j.d.fail("Broken cake")
        advance(3.4)
        await draw()
        if not expect(game.view=="crash","spill "+str(i)):return
        expect(game.ui.target_at(game.ui.home)=="again","open road retries")
        expect(("guidance" in game.ui.buttons)==(i==2),"offer Training only on the third spill")
        if i==0:
            tap("photo")
            await draw()
            expect(game.view=="photo","inspect the spill")
            tap("back")
            await draw()
            expect(game.view=="crash","return to recovery")
        if i==2:
            game.ui.focus_item("again")
            key(KEY_LEFT)
            expect(game.ui.focus_default()=="guidance","navigate to Training")
            tap("guidance")
            expect(j.training and j.d.steering_assist==j.d.TRAINING,"softer steering on retry")
            expect(game.profile.prefs.assist==saved,"saved steering unchanged")
        else:tap("again")
        if not expect(game.view=="drive" and j.d.twist.left==3,"full load after retry"):return

func rewards() -> void:
    game.activate_order(0,"garage",true)
    advance(.8)
    var j:=game.journey
    var before:=game.profile.coins
    j.skip()
    game.pilot=Hand.new("sharp",0)
    for frame in 1200:
        game._process(.1)
        if j.phase!=Journey.DRIVING:break
    game.pilot=null
    if not expect(j.phase==Journey.PARK,"finish the cake run"):return
    j.skip()
    j.skip()
    advance(1.5)
    await draw()
    if not expect(game.view=="paid" and not j.earnings.prizes.is_empty(),"earned a keepsake"):return
    var earned:=game.profile.coins
    expect(earned-before==game.ui._take_home(j.earnings),"receipt includes all goal fees")
    expect(game.ui.focus_default()=="next","next is still the default")
    tap("payout")
    await draw()
    expect(game.ui.itemized and game.view=="paid","inspect payment without leaving the stage")
    var total:=0
    for amount in game.ui._pay_lines(j.earnings).values():total+=amount
    expect(total==earned-before,"all lines account for actual pay")
    var all:=j.earnings.duplicate()
    all.merge({"crew":25,"daily":375,"goal_bonus":360,"rank_bonus":420,"stars_pay":135,"rate":2.4},true)
    var rows:=game.ui._pay_lines(all)
    expect(rows.size()==7 and rows.has("Tip x2.4") and rows["Road crew"]==25,"maximum receipt still lists every line")
    expect(game.ui._bonus_note(all)=="4 bonuses  +"+game.ui.number(1180),"group crowded bonus line on summary")
    game.go_back()
    await draw()
    expect(not game.ui.itemized and game.view=="paid","back closes only the pay slip")
    tap("payout")
    tap("payout")
    expect(not game.ui.itemized and game.profile.coins==earned,"opening and closing never pays twice")
    var item:=int(j.earnings.prizes.back())
    tap("prize."+str(item))
    expect(game.profile.podium==item,"show the new trophy in the garage")
    expect(game.ui.focus_default()=="next","keep the next delivery one action away")
    tap("photo")
    expect(game.ui.fx.is_empty(),"no receipt effects in a photo")
    await draw()
    tap("back")
    await draw()
    expect(game.view=="paid" and game.ui.age>1.,"the receipt stays open after a photo")
    expect(game.profile.coins==earned,"trophies and photos do not pay twice")
    tap("next")
    expect(game.view=="ticket" and game.order_id==game.profile.selected,"advance to the next job")
    if not expect(game.order_id==1 and game.calls==[1,2,3000],"First three calls after the wedding"):return
    await draw()
    sheet()
    tap("call.3000")
    await draw()
    expect(game.order_id==3000 and game.profile.selected==1,"Keep the milk run while looking at a special")
    expect(game.barn.vehicle.id==303 and game.route.job.key==3000,"Match the new load and road")
    tap("call.2")
    await draw()
    expect(game.order_id==2 and game.barn.vehicle.id==267,"Apple order")
    game.navigate_book(-1)
    await draw()
    expect(game.order_id==1 and game.ui.focus_default()=="drive","Back to the milk run")

## Teach a lane switch before the driver needs it. A bale attracts
## the truck while a hole on the same side must send it away.
func lane_hints() -> void:
    var ui:=game.ui
    var unit:int=game.profile.prefs.unit
    for choice in 2:
        game.profile.prefs.unit=choice
        var target:String=["17 km/h","10 mph"][choice]
        expect(ui._pothole_speed()==target,"brake cue uses the speedometer unit")
        for order in [1,17,27,1253]:
            expect(ui._driving_tip(game.board.all[order]).ends_with(target),"pothole target on ticket "+str(order))
        expect("honk" in ui._driving_tip(game.board.all[6]),"the cello ticket explains the conductor")
        expect(ui._driving_tip(game.board.all[0])==ui.Twists.words(game.board.all[0],"how"),"cake retains the steering lesson")
    game.profile.prefs.unit=unit
    for id in [1,3003,55]:
        var job:Dictionary=game.board.all[id]
        var spec:=game.depot.resolve(job,game.profile.build)
        var road:=Course.new(game.db,job,spec)
        var d:=Drive.new(road,game.depot.tune(job,spec))
        var t:=d.twist
        var spot:=t.next_spot()
        if not expect(not spot.is_empty(),"lane markers on "+job.title):continue
        spot.s=d.s+d.nose+27.
        d.v=16.
        expect(not ui._lane_arrow(t),"no distant warning")
        spot.s=d.s+d.nose+14.
        match t.kind:
            "glass":
                spot.x=d.x+.3
                expect(ui._lane_arrow(t)=="back","veer left around the hole")
                spot.x=d.x-3.
                expect(not ui._lane_arrow(t),"already clear")
                for side in [-1.,1.]:
                    var edge:=minf(road.width(d.s),road.width(spot.s))-d.width*.48
                    d.x=side*(edge-.4)
                    spot.x=d.x-.1*side
                    expect(ui._lane_arrow(t)==("back" if side>.0 else "right"),"pass on the open side")
                spot.x=d.x
                spot.s=d.s+d.nose+2.
                expect(ui._lane_arrow(t)=="down","too late to swerve")
                d.v=t.GLASS_SPEED
                expect(not ui._lane_arrow(t),"safe to cross slowly")
            "piano":
                spot.x=d.x+d.width*.5+.6
                expect(ui._lane_arrow(t)=="right","steer toward hay")
                d.v=9.
                expect(not ui._lane_arrow(t),"slow enough already")
            "fuse":
                d.yaw=.32
                var axle:=d.x+d.axles.x*sin(d.yaw+d.drift)
                var reach:=d.axles.z+t.POOL_RADIUS
                spot.x=axle+reach-.05
                expect(not ui._lane_arrow(t),"tyre on the cooling pool")
                spot.x=axle+reach+.05
                expect(ui._lane_arrow(t)=="right","aim the tyres, ignore the wings")
                d.s=lerpf(road.start,road.finish,.6)
                spot.s=d.s+d.nose+14.
                expect(not ui._lane_arrow(t),"no repeated prompts while cool")
                t.melt=.88
                expect(ui._lane_arrow(t)=="right","warn when hot")

## A visible face must not be claimed by its neighbour's thumb padding,
## even while the workshop camera is still swinging home.
func sheet() -> void:
    var ui:=game.ui
    var page:=Rect2(0.,0.,ui.w,ui.h)
    for tag:String in ui.buttons:
        var area:Rect2=ui.buttons[tag]
        var hit:=page.encloses(area)
        for fx in [.16,.5,.84]:
            for fy in [.16,.5,.84]:
                var p:=area.position+area.size*Vector2(fx,fy)
                hit=hit and ui.target_at(p)==tag
        expect(hit,"unobstructed "+tag)
        if game.view in ["garage","jobs","ticket","freight","collection","shelf","shop","fleet","settings","pause","photo","drive","wildlife","album","studio"]:
            var padded:=true
            var radius:=48. if game.view in ["jobs","shop","fleet"] and ui.w<1452. else 56.
            for x in [-radius,.0,radius]:
                for y in [-radius,.0,radius]:
                    var p:=area.get_center()+Vector2(x,y)
                    padded=padded and page.has_point(p) and ui.target_at(p)==tag
            expect(padded,"44-point thumb area for "+tag)

func dispatch(delivered:bool) -> void:
    game.home()
    advance(1.2)
    await draw()
    if not expect(game.view=="garage","return to the garage"):return
    sheet()
    var ui:=game.ui
    var sign:=ui.buttons
    for tag in ["go","shop","jobs","ticket","help","settings","fleet","cab","collection","shelf","album"]:
        expect(sign.has(tag),"garage "+tag)
    expect(sign.has("daily")==delivered and sign.has("rush")==delivered,"daily routes follow the first delivery")
    expect(ui.focus_default()=="go","drive from the garage")
    if delivered:
        var selected:=game.profile.selected
        tap("daily")
        await draw()
        expect(game.view=="ticket" and game.order_id==game.profile.daily_order(),"today’s job on the ticket")
        expect(game.calls.is_empty(),"No spare slips over the daily order")
        tap("back")
        await draw()
        expect(game.view=="garage" and game.order_id==selected,"keep next career job after preview")
        sheet()
        return
    ui.focus_item("go")
    key(KEY_RIGHT)
    expect(ui.focus_default()=="jobs","right from the road to the board")
    tap("jobs")
    await draw()
    if not expect(game.view=="jobs","open job board"):return
    sheet()
    for i in 8:expect("region."+str(i) in ui.buttons,"district "+str(i+1))
    tap("region.1")
    await draw()
    tap("job.8")
    expect(game.view=="jobs" and ui.toast!="","locked job explains how to open it")
    tap("region.7")
    await draw()
    sheet()
    expect(ui.buttons.has("job.0") and ui.buttons.has("job.3000"),"specials include the cake")
    tap("back")
    await draw()
    sheet()

func catch_hints() -> void:
    var job:Dictionary=game.board.all[0]
    var spec:=game.depot.resolve(job,game.profile.build)
    var d:=Drive.new(Course.new(game.db,job,spec),game.depot.tune(job,spec))
    for side:float in [-1.,1.]:
        d.load_state.sway=Vector2(-.8*side,.0)
        d.x=.0
        d.side_speed=.0
        d.input_axis=.0
        var arrow:="back" if side<.0 else "right"
        expect(game.ui._catch_cue(d)==arrow,"steer towards the falling load")
        d.x=side*(d.route.width(d.s)-d.width*.48-.3)
        d.side_speed=side*2.
        expect(game.ui._catch_cue(d)=="","do not steer towards the fence")
        d.input_axis=side
        expect(game.ui._catch_cue(d)=="release","release an outward turn before contact")
        d.side_speed=-side*2.
        expect(game.ui._catch_cue(d)==arrow,"resume once the truck moves inwards")
    d.load_state.sway=Vector2.ZERO
    expect(game.ui._catch_cue(d)=="","no steering advice while settled")

func shade_hints() -> void:
    var job:Dictionary=game.board.all[19]
    var spec:=game.depot.resolve(job,game.profile.build)
    var d:=Drive.new(Course.new(game.db,job,spec),game.depot.tune(job,spec))
    var t:=d.twist
    for sample in [[1.,.0,""],[5.,.0,"up"],[-6.,.25,"down"],[3.,1.3,"right"],[-3.,-1.3,"back"]]:
        # Leave the cloud on the start line so its drift stays still.
        t.cloud=Vector2(d.route.start+1.,.0)
        d.s=t.cloud.x-sample[0]
        d.x=-sample[1]
        t._ice(.0)
        expect(game.ui._shade_arrow(t)==sample[2],"shade cue "+str(sample))
    t.boost=1.
    expect(game.ui._shade_arrow(t)=="","boost keeps the ice cold")

func fish_hints() -> void:
    var job:Dictionary=game.board.all[3000]
    var spec:=game.depot.resolve(job,game.profile.build)
    var d:=Drive.new(Course.new(game.db,job,spec),game.depot.tune(job,spec))
    var t:=d.twist
    t.leap={"x":.0,"s":d.s+12.,"t":t.FLIGHT-1.}
    for sample in [[-1.1,8.,"right"],[1.1,16.,"back"],[.0,8.,"up"],[.0,16.,"down"],[.0,12.,"check"]]:
        d.x=sample[0]
        d.v=sample[1]
        expect(game.ui._fish_arrow(t)==sample[2],"fish cue "+str(sample))

## Both the long launch trailer and a house on wheels must clear the
## delivery slip and the action row without the player adjusting the view.
func ticket_fit() -> void:
    for key in [1,2,3,40,41,42,43,48,49,50,51]:
        game.profile.scores[key]={"stars":1}
    for id in [7,55]:
        game.activate_order(id,"garage")
        await draw()
        if not expect(game.view=="ticket" and game.order_id==id,"wide load "+str(id)):return
        advance(1.)
        await draw()
        sheet()
        var room:=game.barn
        var area:=room.ticket_window.grow(.008)
        var size:=game.ui.get_viewport_rect().size
        var meshes:=0
        var clear:=true
        for node:MeshInstance3D in room.vehicle.find_children("*","MeshInstance3D",true,false):
            if not node.is_visible_in_tree() or not node.mesh:continue
            meshes+=1
            var box:=node.get_aabb()
            for i in 8:
                var p:=node.to_global(box.get_endpoint(i))
                clear=clear and area.has_point(room.camera.unproject_position(p)/size)
        expect(meshes>0 and clear,"full truck visible on job "+str(id))
        expect(game.ui.focus_default()=="drive","drive from ticket")
        if id==55:
            expect(room.on_apron and not room.lift.visible,"park the launcher outside")
            var pad:=Rect2(-13.5,4.75,27.,25.5)
            var parked:=not room.vehicle.wheel_groups.is_empty()
            for wheel in room.vehicle.wheel_groups:
                var point:Vector3=wheel.node.global_position
                parked=parked and pad.has_point(Vector2(point.x,point.z))
            expect(parked,"every rocket wheel sits on the pad")

## Keep the six-column toy book searchable by catalogue number. The
## clear button owns its hit area even while the text field has focus.
func catalogues() -> void:
    game.home()
    await draw()
    tap("shelf")
    await draw()
    if not expect(game.view=="shelf","open garage prizes"):return
    sheet()
    var old:=game.profile.podium
    for id in game.matches:
        var tag:="prize."+str(id)
        if tag in game.ui.buttons and not id in game.profile.prizes:
            tap(tag)
            expect(game.profile.podium==old and game.ui.toast!="","locked prize shows a hint")
            break
    tap("collection")
    await draw()
    if not expect(game.view=="collection","open toy box from the shelf"):return
    sheet()
    tap("page-1")
    await draw()
    expect(game.page==ceili(float(game.matches.size())/game.capacity())-1,"wrap to the last page")
    tap("search")
    if not expect(game.typing,"start a search"):return
    game.search_input.text_changed.emit("1021")
    await draw()
    expect(game.page==0 and game.matches==[1021] and "show.1021" in game.ui.buttons,"show the matching toy")
    sheet()
    game.search_input.text_changed.emit("A rather long phrase with no toy")
    await draw()
    expect(game.matches.is_empty() and not "surprise" in game.ui.buttons,"no random choice in an empty search")
    tap("clear")
    await draw()
    expect(not game.typing and game.matches.size()==game.db.assets.size(),"clear and dismiss search")
    tap("back")
    await draw()
    tap("jobs")
    await draw()
    tap("freight")
    await draw()
    if not expect(game.view=="freight","freight board"):return
    sheet()
    tap("cleared")
    await draw()
    expect(game.new_only,"show only new cargo")
    tap("filter+1")
    await draw()
    expect(game.filter==1,"pick the next cargo category")
    tap("style")
    await draw()
    if not expect(game.choosing_drive,"choose by the way a drive plays"):return
    sheet()
    tap("back")
    await draw()
    expect(not game.choosing_drive and game.filter==1,"cancel without losing the list")
    var trays:=game.board.Twist.Errands.TRAYS
    var tested:={}
    for n in trays.size():
        tap("style")
        await draw()
        tap("pick_drive."+str(n))
        await draw()
        expect(game.filter==0 and game.page==0 and not game.new_only,"start a fresh search")
        expect(not game.matches.is_empty(),"there are jobs in "+trays[n])
        for k in game.matches:
            expect(game.board.all[k].twist==trays[n] and not tested.has(k),"one drive style per order")
            tested[k]=1
    expect(tested.size()==game.board.extra.size(),"all freight on the board")
    tap("style")
    await draw()
    tap("pick_drive."+str(trays.size()))
    await draw()
    expect(game.drive_style=="" and game.matches.size()==tested.size(),"return to all cargo")

## The tray previews for free. Only the Fit button or a deliberate drop
## in the ring may spend coins. Cancelling a drag always leaves the preview.
func workbench() -> void:
    game.home()
    game.profile.coins=20
    var original:=int(game.profile.build.spring)
    await draw()
    tap("shop")
    advance(1.)
    await draw()
    if not expect(game.view=="shop","workbench"):return
    sheet()
    tap("preview.47")
    advance(1.)
    await draw()
    expect(game.part_id==47 and int(game.profile.build.spring)==original,"spring preview")
    expect(game.cost()==260 and game.profile.coins==20,"preview costs nothing")
    tap("fit")
    expect(game.profile.coins==20 and int(game.profile.build.spring)==original,"no overdraft")
    game.profile.coins=3562
    advance(2.8)
    await draw()
    for cancelled in [true,false]:
        var ui:=game.ui
        if not expect("preview.47" in ui.buttons,"spring still in tray"):return
        var touch:=InputEventScreenTouch.new()
        touch.index=12
        touch.position=ui.to_screen(ui.buttons["preview.47"].get_center())
        touch.pressed=true
        game._input(touch)
        var drag:=InputEventScreenDrag.new()
        drag.index=touch.index
        drag.position=ui.to_screen(ui.preview_focus)
        game._input(drag)
        expect(game.drag,"spring follows a finger")
        touch.pressed=false
        touch.position=drag.position
        touch.canceled=cancelled
        game._input(touch)
        if cancelled:
            expect(game.profile.coins==3562 and int(game.profile.build.spring)==original,"cancel over the socket")
        else:
            expect(game.profile.coins==3302 and int(game.profile.build.spring)==47,"charge once after fitting")
    await draw()
    tap("fleet")
    advance(1.)
    await draw()
    if expect(game.view=="fleet","vehicle shed"):sheet()
    var previous:=int(game.profile.build.trailer)
    game.profile.build.trailer=86
    game.bench(false,"spring")
    advance(1.)
    await draw()
    var service:=game.barn.service
    expect(game.barn.on_apron and service.plate and service.plate.visible,"inspect a spring on the apron")
    expect(service.up and service.stand and service.stand.visible,"support the exposed hub with a jack")
    tap("part.paint")
    advance(.5)
    await draw()
    expect(not service.up and service.stand and not service.stand.visible,"lower the truck before painting")
    game.profile.build.trailer=previous

func control_pages() -> void:
    var tabs:=game.settings_pages()
    var ui:=game.ui
    expect(tabs==(3 if OS.has_feature("mobile") else 4),"platform tab count")
    expect(("quit" in ui.buttons)==ui.own_window,"only desktop windows have Quit")
    expect(("tab.3" in ui.buttons)==(tabs==4),"desktop key bindings")
    expect(("opt.touch" in ui.buttons)==(tabs==4),"keep phone pedals available")
    sheet()
    tap("tab.1")
    await draw()
    sheet()
    var before:=float(game.profile.prefs.Master)
    tap("slider.Master")
    expect(is_equal_approx(game.profile.prefs.Master,.5),"set volume on the middle of the track")
    await draw()
    tap("more.Master")
    expect(is_equal_approx(game.profile.prefs.Master,.55),"raise volume one step")
    var area:Rect2=ui.buttons["slider.Master"].grow(-9.)
    game.slider("slider.Master",area.position.x+area.size.x*before,true)
    tap("tab.2")
    await draw()
    expect(("opt.fullscreen" in ui.buttons)==(tabs==4),"desktop full screen")
    sheet()
    if tabs==4:
        tap("tab.3")
        await draw()
        sheet()
        tap("bind.gas")
        await draw()
        expect(game.capture_key=="gas" and ui.buttons.keys()==["cancel"],"capture only the selected key")
        tap("cancel")
        await draw()
        expect(not game.capture_key,"cancel key capture")
    game.navigate_book(1)
    await draw()
    expect(game.settings_tab==0,"wrap to driving from the last tab")

func false_start(d:Drive) -> void:
    for pedal in ["brake","gas"]:
        touch(1,pedal,true)
        advance(.06,.01)
        touch(1,pedal,false)
        advance(3.7)
        await draw()
        expect(game.journey.started and d.time>3.5,"journey clock started")
        expect(game.ui._needs_gas(d,d.twist),"hold prompt after a brush of "+pedal)
        expect(game.ui.brief_time==.0,"keep the cake instructions")
        expect(not game.ui._lesson(d,d.twist),"steering comes after moving")

func pause_menu() -> void:
    var ui:=game.ui
    ui.goal("Collect 80 coins")
    ui.goal("Save a falling load 2 times")
    ui.delivery_notice("charged",null)
    ui.delivery_notice("bank",[18])
    ui.camera_time=.55
    tap("pause")
    advance(3.)
    await draw()
    if not expect(game.view=="pause","pause by touch"):return
    sheet()
    expect("photo" in game.ui.buttons and "skip" not in game.ui.buttons,"photo during a drive")
    await photo_tools()
    expect(ui.goal_note=="Collect 80 coins" and ui.goal_time==.0,"first mission preserved")
    expect(ui.note_time==.0 and ui.charge_age==.0 and ui.camera_time==.55,"pause all road prompts")
    tap("settings")
    await draw()
    expect(not "credits" in game.ui.buttons and not "quit" in game.ui.buttons,"keep this run in reach")
    tap("apply")
    await draw()
    if not expect(game.view=="pause","return to pause"):return
    tap("resume")
    await draw()
    expect(game.view=="drive","return to the road")
    expect(ui.note_time>.0 and ui.camera_time<.55,"resume all road prompts")
    expect(ui.goal_time==.0,"briefing takes precedence")

func photo_tools() -> void:
    tap("photo")
    await draw()
    if not expect(game.view=="photo","open camera from pause"):return
    sheet()
    expect(not game.framed_print and not game.border,"plain pictures by default")
    tap("frame_photo")
    await draw()
    expect(game.framed_print and not game.border,"save style without covering the controls")
    tap("hide")
    await draw()
    expect(game.hide_ui and game.border and game.ui.buttons.is_empty(),"preview the postcard")
    var event:=InputEventScreenTouch.new()
    event.index=13
    event.position=game.ui.to_screen(game.ui.home)
    for state in [true,false]:
        event.pressed=state
        game._input(event)
    await draw()
    expect(not game.hide_ui and not game.border,"tap back to the camera")
    tap("frame_photo")
    await draw()
    expect(not game.framed_print,"return to plain pictures")
    tap("back")
    await draw()
    expect(game.view=="pause","close the camera and stay paused")

## Approach the first wildlife subject on an ordinary delivery. The
## camera cannot claim a tap intended for the view or pause buttons.
func field_trip() -> void:
    var j:=game.journey
    var guide:=game.profile.safari
    var found:=0
    var guided:=false
    var next_goal:=false
    game.pilot=Hand.new("sharp",0)
    for tick in 500:
        if j.phase!=Journey.DRIVING:break
        found=guide.closest(j.houses.shore.exhibits,j.d.s)
        if found:break
        game._process(.05)
        if game.ui._lesson(j.d,j.d.twist):guided=true
        if game.ui.goal_note=="Save a falling load 2 times" and game.ui.goal_time<2.:next_goal=true
    game.pilot=null
    expect(guided and not game.ui._lesson(j.d,j.d.twist),"steering lesson follows distance")
    expect(not game.ui._needs_gas(j.d,j.d.twist),"start hint retired")
    expect(next_goal,"both completed goals announced")
    if not expect(found>0,"wildlife on the wedding route"):return
    await draw()
    expect("wild_shot" not in game.ui.buttons,"first delivery stays clear")
    game.profile.scores[0]={"stars":1,"runs":1}
    j.rush=true
    await draw()
    expect("wild_shot" not in game.ui.buttons,"no safari detour in Rush")
    j.rush=false
    game.ui.camera_time=.5
    await draw()
    expect("wild_shot" not in game.ui.buttons,"camera label has priority")
    game.ui.camera_time=.0
    await draw()
    sheet()
    if expect(not game.loan and "wild_shot" in game.ui.buttons,"wildlife on a regular job"):
        tap("wild_shot")
        await draw()
        expect(game.view=="photo" and guide.subject()==found,"focus the advertised subject")
        sheet()
        tap("back")
        await draw()
        expect(game.view=="drive","continue the delivery")
        guide.seen[found]="job-0000-photo.png"
        await draw()
        expect("wild_shot" not in game.ui.buttons,"only offer unseen subjects")
        guide.seen.erase(found)
    game.profile.scores.erase(0)

## The empty album links to two places a player can earn their first
## picture. Try both with the same tap path as an ordinary release.
func field_guide() -> void:
    game.home()
    await draw()
    tap("album")
    await draw()
    if not expect(game.view=="album","open album"):return
    sheet()
    tap("wildlife")
    await draw()
    if not expect(game.view=="wildlife","open field guide"):return
    for i in game.profile.safari.TITLES.size():
        sheet()
        expect(game.profile.safari.page==i,"wildlife chapter "+str(i))
        tap("wild_page+1")
        await draw()
    expect(game.profile.safari.page==0,"return to the woods")
    tap("trail.1028")
    await draw()
    if not expect(game.view=="ticket" and game.spec.loan,"wildlife loaner"):return
    tap("back")
    await draw()
    expect(game.view=="wildlife","leave the ticket in the guide")
    tap("back")
    await draw()
    tap("collection")
    await draw()
    if not expect(game.view=="collection","album opens the toy box"):return
    tap("search")
    game.search_input.text_changed.emit("0210")
    await draw()
    tap("show.210")
    advance(.4)
    await draw()
    if not expect(game.view=="studio" and game.showing==210,"photograph the cake"):return
    sheet()
    expect("photo" in game.ui.buttons,"save photo in the studio")
    tap("plus")
    tap("minus")
    tap("center")
    tap("back")
    await draw()
    expect(game.view=="collection","leave the studio")
