## The garage signs follow the bench, the board and the road as the
## camera pans. The two lower panels leave room for the pickup.
extends "res://ui/paper.gd"
const Station:=preload("res://play/barn.gd")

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
    var hue:=BUTTER if primary else Color("284858")
    if lit:hue=hue.lightened(.12)
    var side:=Color("d56323") if primary else Color("132e3e")
    var ink:=TARMAC if primary else IVORY
    var top:=p.y-size.y*.5
    var mount:=size.x*.5-20.
    for s in [-1.,1.]:
        var hook:=Vector2(p.x+(mount-3.)*s,top-21.)
        var screw:=Vector2(p.x+mount*s,top+16.)
        line(hook,screw,TARMAC,7.,true)
        line(hook-Vector2.RIGHT,screw-Vector2.RIGHT,CRUST,3.,true)
        dot(hook,7.,TARMAC)
        dot(hook,4.,EDGE)
    p.y+=rise+bob
    turn(p,angle)
    zone.position=-zone.size*.5
    enamel(zone,16.,hue,side,7.-rise,4.,lit)
    symbol(glyph,Vector2(53.-size.x*.5,0.),24. if primary else 22.,ink,hue)
    text_at(label,Vector2(22.,0.),37 if primary else 30,ink,.5,size.x-111.)
    for s in [-1.,1.]:
        var screw:=Vector2(mount*s,-size.y*.5+17.)
        dot(screw,6.,side)
        dot(screw-Vector2(0.,1.5),4.,CRUST if primary else BISCUIT)
    begin_print()

func _wallet(player:Profile) -> void:
    var start:=Vector2(28.,24.)
    soft(Rect2(start,Vector2(315.,66.)),24.,TARMAC)
    coin(start+Vector2(34.,33.),26.)
    text_at(number(player.coins),start+Vector2(114.,32.),32,IVORY,.5,108.)
    line(start+Vector2(181.,13.),start+Vector2(181.,53.),STEEL,2.)
    print_tile(Tile.WON,start+Vector2(215.,33.),24.)
    text_at(str(player.stars()),start+Vector2(270.,32.),32,IVORY,.5,63.)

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

func _garage() -> void:
    if not is_instance_valid(host.barn):return
    var player:Profile=host.profile
    fade(true,.17,.32)
    fade(false,.26,.38)
    _garage_truck()
    _garage_pin("shop","Workshop","work","work",Vector2(0.,-63.))
    _garage_pin("jobs","Job board","mail","board",Vector2(-33.,-23.))
    _garage_pin("go","Drive now","play","road",Vector2(-21.,-45.))
    _wallet(player)
    round_button("help",Vector2(w-182.,62.),"help","Driving school",33.)
    round_button("settings",Vector2(w-64.,62.),"config","Options",35.)
    var y:=h-82.
    board(Rect2(23.,y-57.,478.,115.),24.,TARMAC,STEEL,5.)
    for i in 3:
        var x0:=143.+i*120.
        line(Vector2(x0,y-33.),Vector2(x0,y+33.),STEEL,2.)
    _drawer(Vector2(82.,y),"fleet","truck","Fleet")
    _drawer(Vector2(202.,y),"collection","cube","Toy box")
    _drawer(Vector2(322.,y),"shelf","cup","Prizes")
    _drawer(Vector2(442.,y),"album","photo","Album")
    var x:=w-444.
    if player.medals(0)>0:
        _garage_goals(Vector2(25.,h-408.))
        _order_card("rush",Vector2(x,h-388.),host.board.all[Profile.rush_order()])
        _order_card("daily",Vector2(x,h-260.),host.board.all[Profile.daily_order()])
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
    enamel(box,23.,face,face.darkened(.4) if rush or daily else CRUST,6.-rise,3.5,lit)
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
    var width:=473.
    board(Rect2(pos,Vector2(width,246.)),24.,FOAM,CRUST)
    text_at("Courier rank %d"%(m.rank+1),pos+Vector2(23.,32.),30,TARMAC,.0,width-174.)
    text_at("Tips x%.1f"%m.multiplier(),pos+Vector2(width-23.,32.),24,PINE,1.,131.)
    dash(pos+Vector2(22.,55.),pos+Vector2(width-22.,55.),CRUST,2.,6.)
    var goals:Array=m.current()
    for i in 3:
        var at:=pos+Vector2(23.,80.+53.*i)
        var have:int=m.got[i]
        var target:int=goals[i][2]
        var finished:=have>=target
        text_at(goals[i][1],at,24,PINE if finished else TARMAC,.0,width-139.)
        if finished:symbol("check",at+Vector2(width-65.,0.),15.,PINE,FOAM)
        else:text_at("%d/%d"%[have,target],at+Vector2(width-46.,0.),23,UMBER,1.,84.)
        bar(Rect2(at+Vector2(0.,18.),Vector2(width-46.,11.)),float(have)/target,PINE if finished else BUTTER,BISCUIT,CRUST)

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
