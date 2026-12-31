## The pickup is the menu. Pin targets track their 3D anchors while the
## camera eases home. The illustrated dispatch board opens the chapter files.
extends "res://ui/paper.gd"
const Station:=preload("res://play/barn.gd")
const Road:=preload("res://play/course.gd")
const Twists:=preload("res://play/twist.gd")
const BRIDE:=preload("res://stamps/bride.png")
const MARKS:=["I","II","III","IV","V","VI","VII","★"]
const POST:=["BC","PW","PL","FC","RM","RT","RR"]
const WEATHER_NAMES:=["Daylight","Rain","After dark","Night rain","Snow"]
var balloons:={}
var clips:={}
var gift:=""
var progress_color:=GOLD
var warning:=.0
var latest:=""
var preview_focus:=Vector2.ZERO
var ink_color:=COCOA

func _pin(tag:String,t:String,glyph:String,anchor:String,amount:float,show_name:bool,offset:Vector2=Vector2.ZERO) -> void:
    var barn:Station=host.barn
    var origin:=barn.point(anchor)
    var viewport_pos:=to_page(barn.camera.unproject_position(origin))
    var min_x:=98.
    var x:=clampf(viewport_pos.x+offset.x,min_x,w-min_x)
    var y:=clampf(viewport_pos.y+offset.y,146.,h*.63)
    var lift:=float(host.profile.prefs.shake)
    var bob:=3.76*sin(tm*2.636+float(tag.length()))*lift
    var p:=Vector2(x,y+bob)
    var area:=Rect2(p-Vector2(62.,48.),Vector2(124,121))
    var on:=register(tag,area)
    var rr:=amount+((2.41 if on else 0.) if down!=tag else -3.)
    if on:p.y-=5.
    var hue:=FOAM if not on else SUN
    var tip:=p+Vector2(.0,rr+21.)
    poly(PackedVector2Array([tip+Vector2(0,4),tip+Vector2(-16.,-23.),tip+Vector2(16.,-23.)]),SHADE)
    poly(PackedVector2Array([tip,tip+Vector2(-16.,-26.),tip+Vector2(16.,-26.)]),COCOA)
    poly(PackedVector2Array([tip+Vector2(0,-4.),tip+Vector2(-12.,-24.),tip+Vector2(12.,-24.)]),hue)
    board(Rect2(p-Vector2.ONE*rr,Vector2.ONE*rr*2.),rr,hue,COCOA,3.)
    symbol(glyph,p,rr*.62,COCOA,hue)
    if on or show_name:
        var width:=measure(t,24)+26.
        var center:=p-Vector2(.0,rr+22.)
        felt(Rect2(center-Vector2(width+12.,38.)*.5,Vector2(width+12.,38.)),10.,INK)
        text_at(t,center,24,IVORY)
    if tag=="jobs" and host.profile.medals(0)==0:
        dot(p+Vector2(rr*.77,-rr*.61),15.,IVORY)
        dot(p+Vector2(rr*.77,-rr*.61),12.8,RED)
        text_at("!",p+Vector2(rr*.77,-rr*.61),21,IVORY)

func _garage() -> void:
    if not is_instance_valid(host.barn):return
    var courier:Profile=host.profile
    var job:Dictionary=host.board.all[host.order_id]
    fade(true,.154,.30)
    fade(false,.17,.22)
    var labels:bool=courier.prefs.guide and courier.medals(0)==0
    _pin("shop","Workshop","work","work",39.,labels,Vector2(0,-58.))
    _pin("jobs","Job board","mail","board",39.,labels,Vector2(-24.,-15.))
    _pin("go","Hit the road","road","road",43.,labels,Vector2(-19.,-38.))
    if host.barn.appear>.2:
        var p:Vector2=to_page(host.barn.camera.unproject_position(host.barn.vehicle.position+Vector3.UP*1.28))
        p.y=clampf(p.y,cy-10.,h-150.)
        var area:=Rect2(p-Vector2(151,121),Vector2(302,264))
        var lit:=register("cab",area)
        if lit:
            var t:="Choose a vehicle"
            var stamp_at:=p+Vector2(0.,-110.)
            badge(stamp_at,t,"truck",231.,COCOA,IVORY,23)
            arc(p,156.,-1.212,1.212,trim(IVORY,.8),3.31,true)
            arc(p,156.,PI-1.212,PI+1.212,trim(IVORY,.8),3.31,true)
    cash(Vector2(29,26),courier.coins)
    var total:=courier.stars()
    var metric:=Vector2(254,51)
    board(Rect2(metric-Vector2(62,24.5),Vector2(124,49)),22.,FOAM,CRUST,4.)
    star(metric-Vector2(37,1),17.,YOLK,GOLD,.12)
    text_at(str(total),metric+Vector2(14,0),29,COCOA,.5,56)
    round_button("help",Vector2(w-122,52),"help","Driving school",27.)
    round_button("settings",Vector2(w-53,52),"config","Options",29.)
    round_button("collection",Vector2(59,h-60),"cube","Toy box",32.)
    round_button("shelf",Vector2(140,h-60),"cup","Trophy shelf",32.)
    round_button("fleet",Vector2(221,h-60),"truck","Vehicle shed",32.)
    round_button("album",Vector2(302,h-60),"camera","Postcard album",32.)
    if courier.medals(0)>0:
        _goals(Vector2(29.,h-318.),300.)
        _rush(Rect2(w-381.,h-277.,351.,73.))
        _daily(Rect2(w-381.,h-190.,351.,73.))
    var area:=Rect2(w-381.,h-103,351.,73.)
    var hovered:=register("ticket",area.grow(3.))
    if hovered:selected(area,20.)
    board(area,20.,FOAM if not hovered else PAGE)
    stamp(job.cargo,area.position+Vector2(41.,27.),Vector2(80.,85.))
    text_at("NEXT JOB" if courier.medals(job.key)==0 else "DELIVER AGAIN",area.position+Vector2(84,20),16,UMBER,.0,176,true)
    text_at(job.title,area.position+Vector2(84.,46.),26,COCOA,.0,208.)
    var arrow:=area.end-Vector2(33,37)
    dot(arrow,23.,GOLD)
    dot(arrow-Vector2(0.,2.),22.,YOLK)
    symbol("right",arrow-Vector2(0.,2.),17.,COCOA,SUN)
    if host.profile.save_problem:
        hint_line(host.profile.save_problem,Vector2(mid,h-151.))
    if host.is_pad() and not hover:
        hint_line("D-pad   Choose     A   Select     B   Back",Vector2(mid,h-47.))

## One freight order that changes at midnight. Coming back every day pays more.
func _daily(area:Rect2) -> void:
    var courier:Profile=host.profile
    var job:Dictionary=host.board.all[Profile.daily_order()]
    var finished:=courier.daily_done()
    var lit:=register("daily",area.grow(3.))
    if lit:selected(area,20.)
    board(area,20.,RUST if not finished else BISCUIT,RUST.darkened(.35) if not finished else CRUST)
    stamp(job.cargo,area.position+Vector2(41.,33.),Vector2(72.,66.))
    var ink:=IVORY if not finished else UMBER
    text_at("DAILY ORDER   •   DAY %d"%courier.daily_streak(),area.position+Vector2(84.,20.),16,ink,.0,240.,true)
    text_at("Done. Back tomorrow!" if finished else job.title,area.position+Vector2(84.,46.),25,ink,.0,166.)
    if finished:symbol("check",area.end-Vector2(33.,37.),17.,PINE,BISCUIT)
    else:
        coin(area.end-Vector2(84.,27.),13.)
        text_at("+%d"%courier.daily_bonus(),area.end-Vector2(66.,27.),22,SUN,.0,60.)

## One truck, no finish. The road and the load change every day.
func _rush(area:Rect2) -> void:
    var courier:Profile=host.profile
    var lit:=register("rush",area.grow(3.))
    if lit:selected(area,20.)
    board(area,20.,INK,BLACK)
    stamp(host.board.all[Profile.rush_order()].cargo,area.position+Vector2(41.,33.),Vector2(72.,66.))
    text_at("HOW MANY DROPS?",area.position+Vector2(84.,20.),16,IVORY,.0,240.,true)
    text_at("Rush hour",area.position+Vector2(84.,46.),26,SUN,.0,150.)
    text_at("Today %d"%courier.rush_today(),area.end-Vector2(22.,53.),18,IVORY,1.,110.,true)
    text_at("Best %d"%courier.rush.best,area.end-Vector2(22.,27.),24,IVORY,1.,110.)

func _pinned_board() -> void:
    var zone:int=host.zone
    var region_color:Color=SWATCHES[zone]
    var courier:Profile=host.profile
    var shade_strength:=smoothstep(0.,.23,age)*.46
    shade(shade_strength,COCOA)
    back("Garage")
    cash(Vector2(w-174,29),courier.coins)
    var centre:=home+Vector2(0,14.)
    var post:=Rect2(centre-Vector2(571.,284.),Vector2(1142.,568.))
    var cork:=Color("be7845")
    board(post,22.,cork,Color("894526"),9.)
    inset(post.grow(-13.),12.,cork.darkened(.08))
    var mask:=post.grow(-19.)
    soft(mask,7.,cork)
    for i in 43:
        var q:=mask.position+Vector2(fposmod(i*127.84,mask.size.x-6.),fposmod(i*59.24,mask.size.y-6.))
        line(q,q+Vector2(3.,1.),trim(COCOA,.147),1.88,true)
    for side in [-1.,1.]:
        for other in [-1.,1.]:
            var p:=centre+Vector2(548.*float(side),261.*float(other))
            dot(p,6.2,COCOA)
            dot(p-Vector2(.0,.84),5.,BISCUIT)
            line(p-Vector2(3,1),p+Vector2(3,.26),NUT,1.83)
    var p:=Vector2(mid,centre.y-310.)
    board(Rect2(p-Vector2(297.,42.),Vector2(594.,84.)),24.,region_color,region_color.darkened(.39))
    text_at(Board.REGIONS[zone],p-Vector2(0,13),43,IVORY,.5,487.,false,4,region_color.darkened(.36))
    text_at(Chapters[zone],p+Vector2(0,20),19,FOAM,.5,480.,true)
    round_button("zone-1",p-Vector2(343.,0.),"prev","Previous district",29.)
    round_button("zone+1",p+Vector2(343.,0.),"next","Next district",29.)
    var open:=courier.open(zone)
    var special:=zone==Board.SPECIAL_PAGE
    var cards:Array=[host.board.orders[0]]+host.board.specials if special else host.board.orders.slice(zone*8,zone*8+8)
    for idx in cards.size():
        var job:Dictionary=cards[idx]
        var key:=int(job.key)
        var col:=idx%(3 if special else 4)
        var row:=idx/(3 if special else 4)
        var anchor:=centre+Vector2((col-1.)*300. if special else (col-1.5)*264.,-124.+row*231.)
        var spin:=sin(1.11+idx*13.75)*.032
        var area:=Rect2(anchor-Vector2(121.,102.),Vector2(242.,204.))
        var can:=courier.available(job)
        var card:="job."+str(key)
        var focus_card:=register(card,area)
        if focus_card:
            spin=.0
            anchor.y-=5.
        turn(anchor,spin,1.038 if focus_card else 1.)
        var paper:=Rect2(-121,-102,242,204)
        if focus_card or int(host.order_id)==key:selected(paper,13.)
        board(paper,13.,FOAM if can else Color("e4cfae"),NUT,2.4)
        var win:=courier.medals(key)
        var stamp_id:=int(job.cargo)
        var bg:=region_color.lightened(.72) if can else Color("c7b296")
        inset(Rect2(-109,-90,218,114),9.,bg)
        stamp(stamp_id,Vector2(0,-32.),Vector2(158.,118.),Color.WHITE if can else Color(.39,.31,.28,.54))
        soft(Rect2(-102,-82,37,29),7.,region_color if can else NUT)
        text_at("%02d"%(idx+1),Vector2(-83,-68),18,IVORY)
        text_at(job.title,Vector2(0,48.),26,COCOA,.5,218.)
        if not can:
            dot(Vector2(0,-31),25.,trim(COCOA,.887))
            symbol("lock",Vector2(0,-31),16.,PAGE,COCOA)
            text_at("4 local jobs" if open else "District locked",Vector2(0,79),19,UMBER,.5,211.,true)
        elif win:
            stars(Vector2(0,78),win,13.4,3.)
        else:
            coin(Vector2(-31.,77.),12.5)
            text_at(str(job.pay)+"+",Vector2(-10.,77.),21,COCOA,0.)
        if idx==7 and not special:star(Vector2(88,-69),17.8,YOLK,UMBER,.11)
        button_pin(Vector2(0,-96),10.1,[RED,BLUE,LEAF,GOLD][idx%4])
        begin_print()
    var footer:=centre+Vector2(0.,252.)
    var local:=courier.count(zone)
    var meter:="%d of 8 delivered"%local
    if special:
        local=cards.filter(func(c:Dictionary)->bool:return courier.medals(c.key)==3).size()
        meter="%d of %d perfect"%[local,cards.size()]
    elif not open:
        meter="Finish 4 in "+str(Board.REGIONS[zone-1])
    elif local<4:
        meter="%d more to open "%(4-local)+(str(Board.REGIONS[zone+1]) if zone<6 else "the final launch")
    badge(footer,meter,"check" if local>=4 else "flag",457.,COCOA,IVORY,20)
    for k in 8:
        var pt:=centre+Vector2((k-3.5)*53.,337.)
        round_button("region."+str(k),pt,"" if courier.open(k) else "lock","",21.,SUN if k==zone else FOAM,COCOA,k==zone)
        if courier.open(k):text_at(MARKS[k],pt,19)
    chip("freight",centre+Vector2(422.,339.),Vector2(276.,57.),"Freight board","cube",PINE,IVORY,25)
    chip("random",centre+Vector2(-417.,339.),Vector2(270.,57.),"Surprise me","star",YOLK,COCOA,25)

func _tag_line(job:Dictionary) -> String:
    var hour:=2 if job.night else 0
    var icon:=hour+int(bool(job.rain))
    if job.zone==3 and not job.night:icon=4
    return WEATHER_NAMES[icon]

func _manifest() -> void:
    shade(.64)
    var courier:Profile=host.profile
    back("Career")
    cash(Vector2(w-176,29),courier.coins)
    section("Freight board","No unlocks needed. Pick any cargo and take it for a spin.")
    var filter_name:String=host.filter_name()
    var p:=home+Vector2(0,10)
    var span:=1154.
    var box:=Rect2(p-Vector2(span*.5,291.),Vector2(span,582.))
    board(box,26.,PAGE)
    var high:=p-Vector2(0.,251.)
    round_button("filter-1",high-Vector2(189.,0.),"prev","Previous group",21.)
    round_button("filter+1",high+Vector2(189.,0.),"next","Next group",21.)
    text_at(filter_name,high,29,COCOA,.5,311.)
    var search:=Rect2(high+Vector2(255,-23),Vector2(285.,46.))
    _find(search)
    var done:int=host.freight_done
    badge(high-Vector2(400.,0.),"%d of 187"%done,"check",205.,PINE,IVORY,22)
    _grid(4,3,host.matches,host.page,12,box.position+Vector2(21.,78.),Vector2(278.,164.),true)
    page_controls(p+Vector2(0,345),164.,host.page,ceili(host.matches.size()/12.))
    chip("random",p+Vector2(412,345),Vector2(269.,57.),"Surprise me","star",SUN,COCOA,26)
    chip("cleared",p-Vector2(418,-345),Vector2(242.,57.),"New jobs" if not host.new_only else "Show all","check",PINE if host.new_only else FOAM,IVORY if host.new_only else COCOA)

func _find(area:Rect2) -> void:
    var lit:=register("search",area)
    inset(area,19.,FOAM if not lit and not host.typing else IVORY)
    symbol("search",area.position+Vector2(23.,23.),16.,UMBER,FOAM)
    var caption:String=host.query
    if host.typing:
        if fmod(tm,1.)<.5:caption+="|"
    elif caption.is_empty():caption="Search"
    text_at(caption,area.position+Vector2(48.,23.),21,UMBER,.0,area.size.x-111.,true)
    if host.query:
        var x:=area.end-Vector2(24.,23.)
        var active:=register("clear",Rect2(x-Vector2(21.,21.),Vector2(42.,42.)))
        symbol("close",x,15.,RED if active else NUT,FOAM)

func _grid(cols:int,rows:int,items:Array,index:int,span:int,origin:Vector2,cell:Vector2,job_cards:=false) -> void:
    if items.is_empty():
        var center:=origin+cell*Vector2(cols,rows)*.5
        text_at("No matches",center,39)
        text_at("Try a different group or a shorter name.",center+Vector2(0,48),22,UMBER,.5,650.,true)
        return
    for j in span:
        var k:=index*span+j
        if k>=items.size():break
        var top:=origin+cell*Vector2(j%cols,floori(float(j)/cols))
        var box:=Rect2(top+Vector2(6,6),cell-Vector2(12,12))
        var p:=box.get_center()
        var id:=int(items[k])
        var job:Dictionary=host.board.all[id] if job_cards else {}
        var art_id:=int(job.cargo) if job_cards else id
        var tag:=("job." if job_cards else "show.")+str(id)
        var on:=register(tag,box)
        if on:selected(box,15.)
        board(box,15.,IVORY if on else FOAM,CRUST,2.7,false)
        stamp(art_id,p-Vector2(0.,18.),Vector2(cell.x*.713,cell.y-63.))
        var label:String=host.board.label(art_id)
        text_at(label,Vector2(p.x,box.end.y-29.),21,COCOA,.5,box.size.x-17.)
        if job_cards:
            var record:=int(host.profile.medals(id))
            if record:
                stars(box.position+Vector2(40.,20.),record,9.)
            else:
                coin(box.position+Vector2(18,19),10.)
                text_at(str(job.pay),box.position+Vector2(34,20),16,UMBER,0.)
            dot(Vector2(box.end.x-21.,box.position.y+19.),11.,SWATCHES[job.zone])
        else:
            text_at("%04d"%id,box.position+Vector2(11.,15.),15,UMBER,0.,41.,true)
            if id in host.profile.prizes:star(Vector2(box.end.x-18,box.position.y+18),10.)

func _ticket() -> void:
    var job:Dictionary=host.board.all[host.order_id]
    var spec:Dictionary=host.spec
    var route:Road=host.route
    var zone:int=job.zone
    var courier:Profile=host.profile
    var hue:Color=SWATCHES[zone]
    var receipt:=Rect2(Vector2(maxf(49.,mid-672.),cy-331.),Vector2(507.,657.))
    var p:=receipt.position
    var center:=p+Vector2(253.5,0.)
    fade(true,.18,.37)
    fade(false,.17,.42)
    board(receipt,25.,FOAM,CRUST)
    soft(Rect2(p+Vector2(11.,11.),Vector2(485.,120.)),18.,hue)
    var file:="SPECIAL" if job.key>=3000 else "JOB %02d"%(job.key+1) if job.key<1000 else "FREIGHT %04d"%job.cargo
    text_at(file,p+Vector2(30.,39.),19,FOAM,.0,193.,true)
    var medals:=courier.medals(job.key)
    if medals:
        stars(p+Vector2(408.,39.),medals,14.,3.)
    else:
        text_at(Board.REGIONS[zone],p+Vector2(475.,39.),20,FOAM,1.,255.,true)
    text_at(job.title,center+Vector2(0,88.),43,IVORY,.5,449.,false,4,hue.darkened(.31))
    var cut_y:=p.y+253.
    dot(p+Vector2(64.,192.),39.,BISCUIT)
    if job.key==0:
        draw_texture_rect(BRIDE,Rect2(p+Vector2(25.,153.),Vector2(78.,78.)),false)
    else:
        stamp(job.npc,p+Vector2(65.,192.),Vector2(93.,104.))
    paragraph("“"+job.note+"”",p+Vector2(120.,164.),357.,20,COCOA,0.,1.16,true)
    dash(Vector2(p.x+22.,cut_y),Vector2(p.x+485.,cut_y),CRUST,1.9,7.)
    for k in 2:
        var at:=p+Vector2(35.,283.+54.*k)
        var message:=str(host.board.label(int(job.origin if k==0 else job.end)))
        var tag:="From" if k==0 else "To"
        symbol("pin" if k==0 else "flag",at+Vector2(0.,9.),17.,hue,FOAM)
        text_at(tag,at+Vector2(30,-3.),16,UMBER,.0,376.,true)
        text_at(message,at+Vector2(30.,19.),24,COCOA,.0,407.)
    var summary:=p+Vector2(0,409.)
    badge(summary+Vector2(86.,0.),"%d m"%roundi(route.distance),"road",128.,PINE,IVORY,21)
    if not job.get("twist",""):
        badge(summary+Vector2(227.,0.),timer(route.par),"clock",127.,STEEL,IVORY,21)
    badge(summary+Vector2(395.,0.),_tag_line(job),"",174.,hue,IVORY,21)
    var top:=p+Vector2(43.,463.)
    if job.get("twist",""):
        text_at(Twists.words(job,"goal"),center+Vector2(0.,470.),30,COCOA,.5,452.)
        text_at(Twists.words(job,"how"),center+Vector2(0.,514.),21,PINE,.5,452.,true)
    else:
        var target:="Catch %d tools"%int(host.expected) if job.cargo==314 else "Collect %d stamps"%ceili(route.stamps.size()*.54)
        for k in 3:
            var loc:=top+Vector2(0.,33.*k)
            star(loc,12.6,Color("ffca31"),Color("c7782c"),.11)
            var t:String=["Reach the finish","Keep at least 84% intact",target+" by "+timer(route.par)][k]
            text_at(t,loc+Vector2(24.,0),20,COCOA,0.,406.,true)
    dash(p+Vector2(24.,555.),p+Vector2(483.,555.),CRUST,1.7,7.)
    var pay:int=job.pay if not medals else roundi(float(job.pay)*.37)
    coin(p+Vector2(53.,601.),22.)
    text_at("%d + tips"%pay,p+Vector2(86.,601.),26,UMBER,.0,166.)
    if job.reward:
        stamp(job.reward,p+Vector2(447.,596.),Vector2(79.,73.))
        text_at("Earned" if medals else "Prize",p+Vector2(366.,600),22,COCOA,1.,87.)
    else:
        var record:=int(courier.scores.get(job.key,{}).get("tip",0))
        if record:text_at("Best tip %d"%record,p+Vector2(466.,600.),22,PINE,1.,190.)
    var at:=Vector2(lerpf(receipt.end.x,w,.5),79.)
    var right_len:=minf(w-receipt.end.x-52.,690.)
    var cargo_label:String=host.board.label(job.cargo)
    text_at(cargo_label,at,42,IVORY,.5,right_len-26.,false,6,COCOA)
    var cab_name:=str(host.depot.name_of(int(spec.truck)))
    var borrowed:=bool(spec.loan)
    if spec.trailer:cab_name+=" + "+str(host.depot.name_of(int(spec.trailer)))
    var tip:=("Loaner   •   " if borrowed else "Yours   •   ")+cab_name
    var cab_width:=clampf(measure(tip,22)+66.,256.,right_len)
    badge(at+Vector2(0.,53.),tip,"truck",cab_width,PINE if not borrowed else SEA,IVORY,22)
    var bottom:=Vector2(at.x,h-86.)
    var choice:=bool(host.can_switch)
    var swap_at:=bottom-Vector2(205.,1.)
    var launch_at:=bottom+Vector2(83.,0.)
    if choice:
        chip("switch",swap_at,Vector2(200.,63.),"My truck" if borrowed else "Loaner","truck",FOAM,COCOA,25)
    else:
        chip("modify",swap_at,Vector2(191.,64.),"Tune","work",FOAM,COCOA,25,"Visit the workshop")
    chip("drive",launch_at,Vector2(314.,75.),"Start delivery","play",YOLK,COCOA,32)
    if host.tip_extra:
        hint_line(host.tip_extra,Vector2(at.x,h-172.),minf(679.,right_len))
    var x:=receipt.position.x+68.
    chip("back",Vector2(x,cy-373.),Vector2(161,49),"Back","back",FOAM,COCOA,23)
    round_button("help",Vector2(w-49.,48.),"help","Controls",27.)

func _packing() -> void:
    # On a retry or in Rush the selected job can differ from the active one.
    var job:Dictionary=host.current_order
    var hue:Color=SWATCHES[job.zone]
    draw_rect(whole(),hue.darkened(.39))
    for i in 13:
        var y:=fposmod(i*94.-tm*18.,h+94.)-47.
        line(Vector2(-verge,y),Vector2(w+verge,y-280.),trim(IVORY,.036),3.8)
    var anchor:=home-Vector2(0.,11.)
    board(Rect2(anchor-Vector2(395.,220.),Vector2(790.,440.)),28.,FOAM)
    var sender:=host.board.label(job.origin) as String
    var receiver:=host.board.label(job.end) as String
    ribbon(anchor-Vector2(0.,218.),476.,Board.REGIONS[job.zone],hue,34)
    stamp(job.origin,anchor-Vector2(241.,68.),Vector2(202.,154.))
    stamp(job.end,anchor+Vector2(241.,-68.),Vector2(202.,154.))
    dash(anchor+Vector2(-143.,-57.),anchor+Vector2(143.,-57.),CRUST,3.4,7.)
    var fill:=clampf(host.load_ratio,.0,1.)
    var truck:=anchor+Vector2(lerpf(-121.,121.,fill),-81.+2.73*sin(tm*17.))
    # Stamps are photographed nose left. The parcel moves right.
    draw_set_transform_matrix(printing.translated_local(truck).scaled_local(Vector2(-1.,1.)))
    stamp(host.spec.truck,Vector2.ZERO,Vector2(96.,82.))
    draw_set_transform_matrix(printing)
    text_at(sender,anchor+Vector2(-221.,36.),22,UMBER,.5,302.)
    text_at(receiver,anchor+Vector2(221.,36.),22,UMBER,.5,302.)
    text_at(job.title,anchor+Vector2(0.,99.),39,COCOA,.5,690.)
    bar(Rect2(anchor+Vector2(-324.,143.),Vector2(648.,21.)),fill,hue,BISCUIT,CRUST)
    var action:="Packing the truck" if not host.rush else "Packing for today’s Rush"
    text_at(action,anchor+Vector2(0.,188.),21,UMBER,.5,571.,true)
    var tip:String=Twists.words(job,"how") if job.get("twist","") else Board.tip(job.kind)
    text_at(tip,anchor+Vector2(0.,285.),27,IVORY,.5,w-183.,true,4,hue.darkened(.48))
