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
    var job:Dictionary=host.current_order
    var spec:Dictionary=host.spec
    var route:Road=host.route
    var player:Profile=host.profile
    var hue:Color=SWATCHES[job.zone]
    var docket:=Rect2(Vector2(maxf(40.,w*.056),cy-305.),Vector2(554.,670.))
    var page:=get_viewport_rect().size.max(Vector2.ONE)
    var top:=to_screen(Vector2(docket.end.x+24.,165.))/page
    var lower:=to_screen(Vector2(w-24.,h-(216. if host.ticket_from=="wildlife" else 155.)))/page
    host.barn.ticket_window=Rect2(top,lower-top)
    var p:=docket.position
    var center:=Vector2(docket.get_center().x,p.y)
    var key:=int(job.key)
    var daily:=key==Profile.daily_order() and not player.daily_done()
    var medals:=player.medals(key)
    fade(true,.2,.47)
    fade(false,.2,.51)
    back("Back",Vector2(p.x+85.,60.))
    round_button("help",Vector2(w-58.,58.),"help","Driving school",35.)
    board(docket,25.,FOAM,CRUST,7.)
    var band:=Rect2(p+Vector2(12.,12.),Vector2(530.,114.))
    soft(band,18.,hue)
    var index:="Job %02d"%(key+1)
    if key>=3000:index="House special"
    elif key>=1000:index="Daily" if daily else "Freight %04d"%job.cargo
    var file:=index+"   •   "+str(Board.REGIONS[job.zone])
    text_at(file,p+Vector2(32.,40.),22,IVORY,.0,362. if medals else 482.,true)
    if medals:stars(p+Vector2(462.,40.),medals,16.,5.)
    text_at(job.title,center+Vector2(0.,84.),45,IVORY,.5,486.)
    dot(p+Vector2(69.,191.),43.,BISCUIT)
    if key==0:draw_texture_rect(BRIDE,Rect2(p+Vector2(25.,147.),Vector2(88.,88.)),false)
    else:stamp(job.npc,p+Vector2(69.,191.),Vector2(109.,109.))
    paragraph("“"+job.note+"”",p+Vector2(132.,190.),392.,22,COCOA,0.,1.14,true,true)
    dash(p+Vector2(24.,253.),p+Vector2(530.,253.),CRUST,2.3,8.)
    var head:=p+Vector2(45.,287.)
    dash(head+Vector2(0.,17.),head+Vector2(0.,29.),NUT,2.,3.)
    for k in 2:
        var at:=head+Vector2(0.,k*48.)
        var name0:String=host.board.label(int(job.origin if k==0 else job.end))
        symbol("pin" if k==0 else "flag",at,18.,hue,FOAM)
        text_at("From" if k==0 else "To",at+Vector2(31.,0.),21,UMBER,.0,66.,true)
        text_at(name0,at+Vector2(108.,0.),27,TARMAC,.0,361.)
    var post:=center+Vector2(0.,391.)
    var handmade:=not str(job.get("twist","")).is_empty()
    var gap:=109. if handmade else 176.
    badge(post-Vector2(gap,0.),"%d m"%roundi(route.distance),"road",163.,TARMAC,IVORY,24)
    if not handmade:badge(post,timer(route.par),"clock",157.,STEEL,IVORY,23)
    badge(post+Vector2(gap-9.,0.),_tag_line(job),"",181.,hue,IVORY,24)
    if handmade:
        text_at(Twists.words(job,"goal"),center+Vector2(0.,460.),34,TARMAC,.5,501.)
        var how:String=Twists.words(job,"how")
        text_at(how,center+Vector2(0.,507.),23,PINE,.5,502.,true)
    else:
        var target:="Catch %d tools"%int(host.expected) if job.cargo==314 else "Collect %d stamps"%ceili(route.stamps.size()*.54)
        for k in 3:
            var at:=p+Vector2(53.,448.+35.*k)
            print_tile(Tile.WON,at,15.)
            var test:String=["Reach the finish","Keep at least 84% intact",target+" by "+timer(route.par)][k]
            text_at(test,at+Vector2(27.,0.),22,TARMAC,.0,434.,true)
    dash(p+Vector2(24.,554.),p+Vector2(530.,554.),CRUST,2.3,8.)
    var amount:=int(job.pay) if not medals else roundi(float(job.pay)*.37)
    var foot:=p+Vector2(56.,608.)
    coin(foot,27.)
    text_at("%d + tips"%amount,foot+Vector2(42.,0.),31,TARMAC,.0,192.)
    if job.reward:
        stamp(job.reward,p+Vector2(477.,606.),Vector2(92.,79.))
        text_at("Earned" if medals else "Prize",p+Vector2(416.,607.),25,UMBER,1.,104.)
    elif daily:
        badge(p+Vector2(420.,608.),"Daily +%d"%player.daily_bonus(),"",191.,PINE,IVORY,27)
    else:
        var record:=int(player.scores.get(key,{}).get("tip",0))
        if record:text_at("Best tip %d"%record,p+Vector2(509.,608.),25,PINE,1.,207.)
    _truck_info(job,spec,docket.end.x)

func _truck_info(job:Dictionary,spec:Dictionary,left:float) -> void:
    var available:=w-left
    var at:=Vector2(w-available*.5,75.)
    var cargo:String=host.board.label(job.cargo)
    text_at(cargo,at,47,IVORY,.5,available-241.,false,7,TARMAC)
    var cab:=str(host.depot.name_of(int(spec.truck)))
    var borrowed:=bool(spec.loan)
    if spec.trailer:cab+=" + "+str(host.depot.name_of(int(spec.trailer)))
    var tip:=("Free loaner   •   " if borrowed else "Yours   •   ")+cab
    var width:=clampf(measure(tip,24)+70.,270.,available-100.)
    badge(at+Vector2(0.,57.),tip,"truck",width,TARMAC,IVORY,24)
    var bottom:=Vector2(at.x,h-88.)
    var swap:=bottom-Vector2(201.,0.)
    var choice:=bool(host.can_switch)
    if choice:
        chip("switch",swap,Vector2(223.,78.),"My truck" if borrowed else "Loaner","truck",FOAM,COCOA,29)
    else:
        chip("modify",swap,Vector2(223.,78.),"Workshop","work",FOAM,COCOA,29)
    chip("drive",bottom+Vector2(128.,0.),Vector2(359.,86.),"Start delivery","play",BUTTER,COCOA,36)
    if host.ticket_from=="wildlife" and host.tip_extra:hint_line(host.tip_extra,Vector2(at.x,h-176.),minf(667.,available-57.))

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
