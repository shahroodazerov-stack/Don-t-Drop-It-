## Districts, job cards, delivery ticket and route loading screen.
extends "res://ui/garage.gd"
const Road:=preload("res://play/course.gd")
const Twists:=preload("res://play/twist.gd")
const BRIDE:=preload("res://stamps/bride.png")
const WEATHER_NAMES:=["Daylight","Rain","After dark","Night rain","Snow"]
var preview_focus:=Vector2.ZERO

func _pinned_board() -> void:
    var zone:int=host.zone
    var hue:Color=SWATCHES[zone]
    var player:Profile=host.profile
    shade(.50,COCOA)
    back("Garage")
    cash(Vector2(w-178.,29.),player.coins,151.)
    var post:=Rect2(home-Vector2(584.,264.),Vector2(1168.,550.))
    var cork:=Color("bb7748")
    board(post,22.,Color("cd8650"),Color("7a432a"),9.)
    soft(post.grow(-13.),15.,Color("94502c"))
    felt(post.grow(-17.),11.,cork)
    for s in [-1.,1.]:
        for other in [-1.,1.]:
            var pin:=post.get_center()+Vector2(559.*s,250.*other)
            dot(pin,8.,COCOA)
            dot(pin-Vector2(0.,2.),6.,BISCUIT)
            line(pin-Vector2(4.,0.),pin+Vector2(4.,-2.),NUT,2.)
    var sign:=home-Vector2(0.,307.)
    board(Rect2(sign-Vector2(310.,52.),Vector2(620.,104.)),19.,hue,hue.darkened(.35),7.)
    text_at(Board.REGIONS[zone],sign-Vector2(0.,16.),44,IVORY,.5,531.)
    text_at(Chapters[zone],sign+Vector2(0.,26.),22,IVORY,.5,549.,true)
    for side in [-1.,1.]:
        var tag:="zone-1" if side<0. else "zone+1"
        var hint:="Previous district" if side<0. else "Next district"
        round_button(tag,sign+Vector2(373.*side,0.),"prev" if side<0. else "next",hint,36.)
        button_pin(sign+Vector2(285.*side,0.),9.,BISCUIT)
    var open:=player.open(zone)
    var special:=zone==Board.SPECIAL_PAGE
    var cards:Array=[host.board.orders[0]]+host.board.specials if special else host.board.orders.slice(zone*8,zone*8+8)
    for i in cards.size():
        var col:=i%(3 if special else 4)
        var row:=i/(3 if special else 4)
        var x:=(col-1.)*332. if special else (col-1.5)*274.
        var center:=home+Vector2(x,-107.+row*225.)
        _order_photo(cards[i],i,center,hue,open,special)
    var local:=player.count(zone)
    var meter:="%d of 8 delivered"%local
    if special:
        local=cards.filter(func(c:Dictionary)->bool:return player.medals(c.key)==3).size()
        meter="%d of %d perfect"%[local,cards.size()]
    elif not open:meter="Finish 4 in "+str(Board.REGIONS[zone-1])
    elif local<4:
        meter="%d more to open "%(4-local)+(str(Board.REGIONS[zone+1]) if zone<6 else "the final launch")
    var complete:=local>=cards.size() if special else local>=4
    var glyph:="check" if complete else "flag"
    var aimed:=focus if via_keys else hover
    if aimed.begins_with("region."):
        var at:=int(aimed.get_slice(".",1))
        if at!=zone:
            meter=Board.REGIONS[at]
            complete=false
            glyph="flag" if player.open(at) else "lock"
    if not host.ui.toast:
        var width:=clampf(measure(meter,23)+73.,226.,480.)
        badge(home+Vector2(0.,251.),meter,glyph,width,PINE if complete else TARMAC,IVORY,23)
    _district_picker(home+Vector2(0.,350.),zone)

func _order_photo(job:Dictionary,index:int,center:Vector2,hue:Color,open:bool,special:bool) -> void:
    var player:Profile=host.profile
    var can:=player.available(job)
    var key:=int(job.key)
    var tag:="job."+str(key)
    var size:=Vector2(250.,199.)
    var lit:=register(tag,Rect2(center-size*.5,size))
    var current:=int(host.order_id)==key
    var rise:=3. if down==tag else (-4. if lit else 0.)
    var angle:=.0 if lit else sin(1.11+index*13.75)*.026
    turn(center+Vector2(0.,rise),angle,1.027 if lit else 1.)
    var photo:=Rect2(-size*.5,size)
    if lit or (current and not via_keys and not hover):selected(photo,14.)
    board(photo,14.,FOAM if can else Color("e5cfac"),NUT,3.)
    var mount:=Rect2(-113.,-88.,226.,111.)
    inset(mount,8.,hue.lightened(.786) if can else Color("cbb799"))
    stamp(job.cargo,Vector2(0.,-33.),Vector2(162.,111.),Color.WHITE if can else Color(.47,.38,.32,.62))
    soft(Rect2(-107.,-81.,44.,32.),8.,hue if can else UMBER)
    text_at("%02d"%(index+1),Vector2(-85.,-66.),21,IVORY)
    text_at(job.title,Vector2(0.,45.),26,TARMAC,.5,218.)
    var wins:=player.medals(key)
    if not can:
        dot(Vector2(0.,-31.),26.,TARMAC)
        symbol("lock",Vector2(0.,-31.),17.,FOAM,TARMAC)
        text_at("Finish 4 here" if open else "District locked",Vector2(0.,77.),21,COCOA,.5,216.,true)
    elif wins:stars(Vector2(0.,76.),wins,15.,5.)
    else:
        coin(Vector2(-34.,76.),14.)
        text_at(str(job.pay)+"+",Vector2(-11.,76.),23,COCOA,.0,89.)
    if index==7 and not special:print_tile(Tile.WON,Vector2(89.,-57.),19.)
    button_pin(Vector2(79.,-95.),11.,[RED,BLUE,LEAF,GOLD][index%4])
    begin_print()

func _district_picker(p:Vector2,zone:int) -> void:
    # Give every district its own thumb target and keep both other
    # ways to dispatch a job within reach at the shortest aspect ratio.
    var step:=clampf((w-540.)/8.,100.,114.)
    var wing:=step*4.+127.
    line(p-Vector2(step*3.5,0.),p+Vector2(step*3.5,0.),TARMAC,13.,true)
    dash(p-Vector2(step*3.5,0.),p+Vector2(step*3.5,0.),IVORY,2.4,7.)
    for i in 8:
        var center:=p+Vector2((i-3.5)*step,0.)
        var open:bool=host.profile.open(i)
        var selected_zone:=i==zone
        var icon:="lock" if not open else ("star" if i==Board.SPECIAL_PAGE else "")
        round_button("region."+str(i),center,icon,"",35. if selected_zone else 32.,
            BUTTER if selected_zone else FOAM,TARMAC)
        if not icon:text_at(str(i+1),center,28,TARMAC)
    chip("freight",p+Vector2(wing,0.),Vector2(242.,69.),"Freight board","cube",PINE,IVORY,26)
    chip("random",p-Vector2(wing,0.),Vector2(242.,69.),"Surprise me","star",FOAM,COCOA,26)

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
