## The garage signs follow the bench, the board and the road as the
## camera pans. The two lower panels leave room for the pickup.
extends "res://ui/paper.gd"
const Station:=preload("res://play/barn.gd")
var ledger_open:=false

# Give the truck and its driver more room between the job cards on
# tablets, keeping the same minimum touch area as the phone.
func _page_scale(size:Vector2) -> float:
    var standard:=super(size)
    if view!="garage" or size.y<=.0:return standard
    var width:=lerpf(1620.,1450.,smoothstep(1.35,1.765,size.aspect()))
    return minf(standard,maxf(size.x/width,44./MIN_TARGET))

func _garage_pin(tag:String,label:String,glyph:String,anchor:String,offset:Vector2) -> void:
    var room:Station=host.barn
    var aim:=to_page(room.camera.unproject_position(room.point(anchor)))+offset
    var primary:=tag=="go"
    var p:=aim
    var size:=Vector2(279.,76.)
    # The tags follow the room. Even while the camera is still coming
    # round from the bench, each one stays on its own side of the truck.
    if primary:
        size=Vector2(305.,89.)
        p=p.clamp(Vector2(w*.46,140.),Vector2(w*.57,219.))
    elif tag=="shop":p=p.clamp(Vector2(166.,179.),Vector2(minf(w*.275,w*.46-325.),314.))
    else:p=p.clamp(Vector2(maxf(w*.73,w*.57+325.),181.),Vector2(w-166.,314.))
    var zone:=Rect2(p-size*.5,size)
    var lit:=register(tag,zone.grow(11.))
    var motion:=float(host.profile.prefs.shake)
    var cycle:=tm*2.1+float(tag.length())
    var bob:=1.9*sin(cycle)*motion
    var angle:=.011*cos(cycle)*motion
    var rise:=5. if down==tag else (-3. if lit else 0.)
    var face:=Color("ffcb40") if primary else (Color("1e645f") if tag=="shop" else Color("993f35"))
    if lit:face=face.lightened(.21)
    var trim0:=Color("a55226") if primary else Color("f6c678")
    var ink:=TARMAC if primary else IVORY
    var top:=p.y-size.y*.5
    if tag=="jobs" and host.profile.all_letters():
        room.roost(to_screen(Vector2(p.x,top+rise+bob)),minf(44.,(top-13.)*.37)*ui_scale,lit)
    var mount:=size.x*.5-33.
    for s:float in [-1.,1.]:
        var hook:=Vector2(p.x+mount*s,top-33.)
        var screw:=Vector2(p.x+mount*s,top+12.+rise+bob)
        line(hook,screw,TARMAC,8.,true)
        line(hook-Vector2.RIGHT,screw-Vector2.RIGHT,CRUST,3.,true)
        dot(hook,7.,TARMAC)
        dot(hook,3.,EDGE)
    turn(p+Vector2(.0,rise+bob),angle+.016*(1. if primary else -1.))
    var sx:=size.x*.5
    var sy:=size.y*.5
    var edge:=PackedVector2Array([Vector2(14.-sx,-sy),Vector2(sx-14.,-sy),
        Vector2(sx,14.-sy),Vector2(sx,sy-14.),Vector2(sx-14.,sy),Vector2(14.-sx,sy),
        Vector2(-sx,sy-14.),Vector2(-sx,14.-sy)])
    if primary:
        edge[1].x-=22.
        edge[4].x-=22.
        edge[2]=Vector2(sx,-5.)
        edge[3]=Vector2(sx,5.)
    poly(edge,face)
    edge.append(edge[0])
    draw_polyline(edge,Color("121e29"),7.,true)
    for i in edge.size():edge[i]*=Vector2(.945,.83)
    draw_polyline(edge,trim0,2.6,true)
    var badge0:=Vector2(48.-sx,.0)
    dot(badge0,24.,RED if primary else FOAM)
    symbol(glyph,badge0,16. if primary else 17.,IVORY if primary else face,face if primary else FOAM)
    text_at(label,Vector2(18. if primary else 26.,.0),36 if primary else 30,ink,.5,size.x-105.)
    for s:float in [-1.,1.]:
        var screw:=Vector2(mount*s,-sy+8.)
        dot(screw,5.,TARMAC)
        dot(screw-Vector2(.0,1.),3.,BISCUIT)
    begin_print()

func _wallet(player:Profile) -> void:
    var start:=Vector2(28.,24.)
    var slot:=Rect2(start,Vector2(315.,68.))
    soft(slot.grow(3.),11.,Color("653724"))
    soft(slot,9.,Color("c88f49"))
    soft(slot.grow(-4.),7.,TARMAC)
    coin(start+Vector2(36.,34.),24.)
    text_at(number(player.coins),start+Vector2(114.,32.),32,IVORY,.5,108.)
    line(start+Vector2(181.,13.),start+Vector2(181.,53.),CRUST,2.)
    print_tile(Tile.WON,start+Vector2(215.,33.),23.)
    text_at(str(player.stars()),start+Vector2(270.,32.),32,IVORY,.5,63.)

func _outbox(p:Vector2)->void:
    var area:=Rect2(p-Vector2(110.,36.),Vector2(220.,72.))
    var active:=register("letters",area)
    turn(p,-.054 if active else -.016)
    var note:=Rect2(-110.,-36.,220.,72.)
    shadow(note,4.)
    soft(note,5.,BUTTER if active else FOAM)
    for i in 9:
        var x:=-101.+23.*i
        for s:float in [-1.,1.]:
            line(Vector2(x,s*30.),Vector2(x+12.,s*30.),RED if i%2 else SEA,5.)
    symbol("mail",Vector2(-77.,0.),20.,RED)
    text_at("Nell’s post",Vector2(24.,.0),26,INK,.5,141.)
    begin_print()

func _garage_truck() -> void:
    if host.barn.appear<=.2:return
    var p:=to_page(host.barn.camera.unproject_position(host.barn.vehicle.position+Vector3.UP*1.28))
    p=p.clamp(Vector2(664.,cy-9.),Vector2(w-616.,h-238.))
    var area:=Rect2(p-Vector2(151.,117.),Vector2(302.,249.))
    if register("cab",area):
        badge(p-Vector2(0.,92.),"Choose a vehicle","truck",252.,TARMAC,IVORY,24)
        arc(p,145.,-1.15,1.15,IVORY,4.)
        arc(p,145.,PI-1.15,PI+1.15,IVORY,4.)

func _drawer(p:Vector2,tag:String,glyph:String,label:String) -> void:
    var size:=Vector2(103.,100.)
    var area:=Rect2(p-size*.5,size)
    var lit:=register(tag,area.grow(5.))
    var rise:=3. if down==tag else (-3. if lit else 0.)
    var face:=BUTTER if lit else TARMAC
    var ink:=TARMAC if lit else IVORY
    p.y+=rise
    if lit:pill(p,size,16.,BUTTER)
    symbol(glyph,p-Vector2(0.,15.),24.,ink,face)
    text_at(label,p+Vector2(0.,26.),25,ink,.5,94.)

func nearest_cat()->int:
    var pets:Station.Kittens=host.barn.cats
    if via_keys:
        for i in range(1,4):
            var n:=posmod(pets.last+i,3)
            if n in pets.cats:return n
    var nearest:=-1
    var distance:=INF
    for n:int in pets.feet:
        var p:=to_page(host.barn.camera.unproject_position(pets.feet[n].position+Vector3.UP*.47))
        var d2:=point.distance_squared_to(p)
        if d2<distance:
            nearest=n
            distance=d2
    return nearest

func _pet_the_cat() -> void:
    var room:Station=host.barn
    var pets:=room.cats
    if not pets or not pets.visible or room.arrival<.3:return
    var span:=Rect2()
    for foot:MeshInstance3D in pets.feet.values():
        var pos:=to_page(room.camera.unproject_position(foot.position+Vector3.UP*.461))
        var target:=Rect2(pos-Vector2(64.,70.),Vector2(128.,140.))
        span=span.merge(target) if span.has_area() else target
    var edge:=Vector2(511.,buttons.cab.end.y+3. if buttons.has("cab") else cy)
    var limit:=Vector2(w-454.,h-6.)
    if limit.y-edge.y<MIN_TARGET:return
    span.size=span.size.min(limit-edge)
    span.position=span.position.clamp(edge,limit-span.size)
    var show_name:=register("cats",span)
    var pet:=pets.last if pets.since<1.18 else (nearest_cat() if show_name else -1)
    if pet<0:return
    var center:=to_page(room.camera.unproject_position(pets.feet[pet].position+Vector3.UP*1.143))
    var heart:=pets.last==pet and pets.since<1.18
    if heart:center.y-=sin(PI*pets.since/1.18)*37.
    var label:String=Station.Kittens.Milk.NAMES[pet]
    var width:=48.+label.length()*14.
    pill(center,Vector2(width,43.),15.,TARMAC)
    text_at(label,center,27,IVORY,.5,width-12.)
    if heart:
        var size:=1.+.21*sin(pets.since*13.)*exp(-pets.since*2.)
        var at:=center-Vector2(.0,37.)
        var ink:=Color("ef4550")
        for s:float in [-1.,1.]:dot(at+Vector2(8.*s,-4.)*size,10.*size,ink)
        poly(PackedVector2Array([at+Vector2(-16.3,1.)*size,at+Vector2(16.3,1.)*size,at+Vector2(.0,17.)*size]),ink)

func _garage() -> void:
    if not is_instance_valid(host.barn):return
    var player:Profile=host.profile
    fade(true,.17,.32)
    fade(false,.26,.38)
    _garage_truck()
    _pet_the_cat()
    _garage_pin("shop","Workshop","work","work",Vector2(0.,-63.))
    _garage_pin("jobs","Job board","mail","board",Vector2(-33.,-23.))
    _garage_pin("go","Drive now","play","road",Vector2(-21.,-45.))
    _wallet(player)
    _outbox(Vector2(492.,59.))
    round_button("help",Vector2(w-182.,62.),"help","Driving school",33.)
    round_button("settings",Vector2(w-64.,62.),"config","Options",35.)
    var y:=h-82.
    var rail:=Rect2(26.,y-55.,472.,110.)
    shadow(rail,9.)
    soft(rail.grow(6.),13.,Color("683926"))
    soft(rail.grow(3.),10.,Color("b77a45"))
    soft(rail,7.,TARMAC)
    for i in 3:
        var x0:=143.+i*120.
        line(Vector2(x0,y-33.),Vector2(x0,y+33.),NUT,2.)
    _drawer(Vector2(82.,y),"fleet","truck","Fleet")
    _drawer(Vector2(202.,y),"collection","cube","Toy box")
    _drawer(Vector2(322.,y),"shelf","cup","Prizes")
    _drawer(Vector2(442.,y),"album","photo","Album")
    var x:=w-444.
    if player.medals(0)>0:
        _garage_goals(Vector2(27.,h-402.))
        _order_card("rush",Vector2(x,h-360.),host.board.all[Profile.rush_order()])
        _order_card("daily",Vector2(x,h-246.),host.board.all[Profile.daily_order()])
    _order_card("ticket",Vector2(x,h-132.),host.board.all[host.order_id])
    if host.is_pad() and not hover:
        hint_line("D-pad   Choose     A   Select",Vector2(mid+24.,h-55.))

func _order_card(tag:String,pos:Vector2,job:Dictionary) -> void:
    var player:Profile=host.profile
    var daily:=tag=="daily"
    var rush:=tag=="rush"
    var done:=daily and player.daily_done()
    var box:=Rect2(pos,Vector2(414.,102.))
    var lit:=register(tag,box.grow(4.))
    var rise:=4. if down==tag else (-3. if lit else 0.)
    var face:=FOAM
    if rush:face=TARMAC
    elif daily:face=PINE if done else RUST
    var ink:=IVORY if daily or rush else TARMAC
    var subhead:=BUTTER if rush else (IVORY if daily else UMBER)
    box.position.y+=rise
    pos.y+=rise
    var stripe:=GOLD if not (daily or rush) else BISCUIT
    shadow(box,4.)
    soft(box.grow(3.),7.,TARMAC)
    felt(box,5.,face.lightened(.18) if lit else face)
    if lit:draw_rect(box.grow(3.),BUTTER,false,5.)
    for edge:float in [6.,96.]:
        line(pos+Vector2(4.,edge),pos+Vector2(410.,edge),trim(stripe,.82),2.)
    dash(pos+Vector2(328.,10.),pos+Vector2(328.,92.),stripe,2.,6.)
    dot(pos+Vector2(328.,.0),8.,TARMAC)
    dot(pos+Vector2(328.,102.),8.,TARMAC)
    var title:=str(job.title)
    var header:="Next job" if player.medals(job.key)==0 else "Deliver again"
    var clock:=pos+Vector2(370.,51.)
    var room:=221.
    if rush:
        title="Rush hour"
        header="Today %d    •    Best %d"%[player.rush_today(),player.rush.best]
        _forever(clock)
    elif daily:
        header="Daily    •    Day %d"%player.daily_streak()
        if done:
            title="Delivered"
            symbol("check",clock,24.,IVORY,PINE)
        else:
            coin(clock-Vector2(2.,17.),19.)
            text_at("+%d"%player.daily_bonus(),clock+Vector2(0.,19.),25,IVORY,.5,79.)
    else:
        dot(clock,27.,BUTTER)
        symbol("right",clock,18.,TARMAC,BUTTER)
    stamp(job.cargo,pos+Vector2(53.,49.),Vector2(93.,83.))
    text_at(header,pos+Vector2(107.,29.),21,subhead,.0,room,true)
    text_at(title,pos+Vector2(107.,66.),31,ink,.0,room)

func _garage_goals(pos:Vector2) -> void:
    var m=host.profile.missions
    var width:=470.
    var goals:Array=m.current()
    if not ledger_open:pos.y+=154.
    var top:=Rect2(pos,Vector2(width,83.))
    var active:=register("ledger",top)
    var pad:=Rect2(pos,Vector2(width,237. if ledger_open else 83.))
    shadow(pad,6.)
    soft(pad.grow(4.),9.,Color("612f26"))
    felt(pad,6.,Color("fff1cb") if active else Color("f5dfb0"))
    draw_rect(Rect2(pos+Vector2(21.,.0),Vector2(3.,pad.size.y)),Color("c88465"))
    text_at("Courier rank %d"%(m.rank+1),pos+Vector2(40.,26.),30,TARMAC,.0,225.)
    text_at("Tips x%.1f"%m.multiplier(),pos+Vector2(386.,26.),24,PINE,1.,130.)
    text_at("Goals",pos+Vector2(40.,58.),22,UMBER,.0,99.,true)
    for i in 3:
        var x:=pos+Vector2(149.+82.*i,58.)
        var mark:bool=m.got[i]>=goals[i][2]
        soft(Rect2(x-Vector2(36.,6.),Vector2(73.,12.)),3.,PINE if mark else Color("d9b987"))
    line(pos+Vector2(400.,12.),pos+Vector2(400.,71.),CRUST,2.)
    symbol("down" if ledger_open else "up",pos+Vector2(435.,41.),20.,INK)
    if not ledger_open:return
    dash(pos+Vector2(35.,83.),pos+Vector2(width-18.,83.),CRUST,2.,6.)
    for i in 3:
        var at:=pos+Vector2(41.,106.+49.*i)
        var have:int=m.got[i]
        var target:int=goals[i][2]
        var finished:=have>=target
        text_at(goals[i][1],at,24,PINE if finished else TARMAC,.0,width-156.)
        if finished:symbol("check",at+Vector2(width-87.,0.),15.,PINE,FOAM)
        else:text_at("%d/%d"%[have,target],at+Vector2(width-64.,0.),23,UMBER,1.,84.)
        bar(Rect2(at+Vector2(0.,17.),Vector2(width-64.,8.)),float(have)/target,PINE if finished else BUTTER,BISCUIT,CRUST)

func _forever(p:Vector2) -> void:
    var loop:=PackedVector2Array()
    for i in 33:
        var angle:=i*TAU/32.
        loop.append(p+Vector2(sin(angle)*24.,sin(angle*2.)*13.))
    draw_polyline(loop,BUTTER,6.,true)

# Each camera fits within the same clear area on a tablet, a phone
# with a cutout and a window. The cutout is outside page coordinates.
func _viewport_slot(top:Vector2,lower:Vector2) -> Rect2:
    if lower.x<=top.x or lower.y<=top.y:return Rect2(.16,.16,.68,.60)
    var page:=get_viewport_rect().size.max(Vector2.ONE)
    var start:=to_screen(top)/page
    return Rect2(start,to_screen(lower)/page-start)

func _docket() -> Rect2:
    return Rect2(Vector2(maxf(40.,w*.056),cy-305.),Vector2(554.,670.))

func _room_frame() -> void:
    if not is_instance_valid(host.barn):return
    match view:
        "garage":
            host.barn.garage_window=_viewport_slot(Vector2(516.,272.),Vector2(w-458.,h-122.))
        "ticket":
            var top:=Vector2(_docket().end.x+24.,183.)
            var bottom:=h-(216. if host.ticket_from=="wildlife" else 155.)
            host.barn.ticket_window=_viewport_slot(top,Vector2(w-24.,bottom))
        "shop","fleet":
            var fleet:=view=="fleet"
            var stats:=fleet or bool(host.profile.prefs.guide)
            var right:=w-31.
            if host.part in ["spring","engine","assist","strap"] and host.part_id:
                var focus_right:=to_page(get_viewport_rect().size*Station.Service.PART_CENTER)
                right=focus_right.x-_display_radius(host.part)-15.
            var top:=Vector2(294. if stats else 34.,131. if fleet else 119.)
            host.barn.bench_window=_viewport_slot(top,Vector2(right,h-322.))

func _display_radius(key:String) -> float:
    return get_viewport_rect().size.y*Station.Service.display_radius(key)/ui_scale
