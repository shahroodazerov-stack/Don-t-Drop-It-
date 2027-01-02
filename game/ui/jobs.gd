## Districts, job cards, delivery ticket and route loading screen.
extends "res://ui/garage.gd"
const Road:=preload("res://play/course.gd")
const Twists:=preload("res://play/twist.gd")
const BRIDE:=preload("res://stamps/bride.png")
const WEATHER_NAMES:=["Daylight","Rain","After dark","Night rain","Snow"]
## Tickets and route cards name the shop or yard. The toy box keeps
## the catalogue name of each loading mechanism.
const ADDRESSES:={
    517:"Valley Bakery",549:"Farmers’ Co-op",565:"Fisherman’s Shack",
    1280:"Canopy Ranger Hut",1290:"Dry Dock",1293:"Gelato Parlour",
    1305:"Springhead Pump House",1322:"Capsule Visitor Centre",
    1480:"Wedding Bakery",1481:"Ranger Station",1482:"Aquarium Shop",
    1483:"Orchard Packing Shed",1484:"Dairy Farm",1485:"Timber Yard",
    1486:"Sorting Office",1487:"Piano Loft",1488:"Brick Yard",1489:"Harbour Quay",
    1490:"Crane Yard",1491:"Ice Studio",1492:"Salvage Yard",1495:"Recovery Yard"}
var preview_focus:=Vector2.ZERO

## The dial rounds to the nearest whole number. Aim one tick inside
## the safe range so the top of the displayed band is still safe.
func _pothole_speed()->String:
    var mph:bool=host.profile.prefs.unit==1
    var target:=floori(Twists.GLASS_SPEED*(2.23694 if mph else 3.6)-.5)
    return "%d %s"%[target,"mph" if mph else "km/h"]

func _driving_tip(job:Dictionary)->String:
    if job.twist=="glass" and job.kind!="haunt":
        return "Dodge potholes or slow to "+_pothole_speed()
    return Twists.words(job,"how")

func _address(id:int) -> String:
    if ADDRESSES.has(id):return ADDRESSES[id]
    return host.board.label(id)

func _station_sign(center:Vector2,zone:int,hue:Color)->void:
    turn(center)
    var gold:=Color("f4c677")
    var edge:=PackedVector2Array([Vector2(-313.,-36.),Vector2(-294.,-54.),
        Vector2(294.,-54.),Vector2(313.,-36.),Vector2(313.,36.),
        Vector2(294.,54.),Vector2(-294.,54.),Vector2(-313.,36.)])
    var trim0:=PackedVector2Array()
    for point in edge:trim0.append(point+Vector2(.0,8.))
    draw_colored_polygon(trim0,COCOA)
    draw_colored_polygon(edge,hue)
    edge.append(edge[0])
    draw_polyline(edge,COCOA,5.,true)
    for i in edge.size():edge[i]*=Vector2(.972,.85)
    draw_polyline(edge,gold,2.6,true)
    var plate:=Rect2(-280.,-36.,90.,72.)
    draw_rect(plate.grow(4.),hue.darkened(.44))
    draw_rect(plate.grow(2.),gold)
    if zone!=Board.SPECIAL_PAGE:vignette(zone,plate)
    else:
        draw_rect(plate,hue.darkened(.4))
        print_tile(Tile.WON,plate.get_center(),32.)
    text_at(Board.REGIONS[zone],Vector2(47.,-15.),44,IVORY,.5,430.)
    text_at(Chapters[zone],Vector2(47.,23.),22,IVORY,.5,437.,true)
    for side:float in [-1.,1.]:
        button_pin(Vector2(294.*side,.0),7.,BISCUIT)
    begin_print()

func _weather_print(job:Dictionary,index:int,ink:Color)->void:
    var at:=Vector2(81.,-57.)
    if index==7:return # the finale has a gilt star here
    if job.night:
        dot(at,15.,IVORY)
        dot(at+Vector2(-5.,-4.),12.,ink)
        for star0 in [Vector2(-13.,-16.),Vector2(-19.,.0),Vector2(18.,16.)]:
            dot(at+star0,2.,IVORY)
    elif job.rain or index in [2,5]:
        var shade:=Color("8999ab") if job.rain else IVORY
        dot(at+Vector2(-11.,1.),8.,shade)
        dot(at+Vector2(.0,-3.),12.,shade)
        dot(at+Vector2(11.,.0),9.,shade)
        line(at+Vector2(-15.,5.),at+Vector2(15.,5.),shade,7.)
        if job.rain:
            for k in 3:
                var a:=at+Vector2(k*11.-7.,13.)
                line(a,a+Vector2(-4.,7.),STEEL,2.)
    elif index in [1,4]:
        for k in 2:
            var p:=at+Vector2(14.*k-7.,13.*k-5.)
            for dir:float in [-1.,1.]:
                line(p,p+Vector2(7.*dir,-5.),STEEL,2.5,true)
    elif index in [3,6]:
        var string:=PackedVector2Array([at,at+Vector2(-5.,15.),at+Vector2(-2.,22.),at+Vector2(-12.,31.)])
        draw_polyline(string,STEEL,1.8,true)
        for dir:float in [-1.,1.]:
            poly(PackedVector2Array([at-Vector2(.0,16.),at+Vector2(12.*dir,-6.),at+Vector2(.0,11.)]),RED if dir<.0 else BUTTER)
    else:
        dot(at,15.,Color("ffe28b"))

# A cut-paper horizon in each photograph. The district determines
# the inks. Keep the darkest value for the cargo on the stage.
func _backcloth(job:Dictionary,index:int,open:bool)->void:
    var zone:=int(job.zone)
    var col:=Color(["76bfcf","e7a66f","7bc4d8","a6bddb","e49a73","ca93a4","ab98ce"][zone]) if open else Color("b59981")
    var paint:=col.lerp(IVORY,.54)
    if job.night:paint=Color("777f9f") if open else Color("9e8c81")
    inset(Rect2(-113.,-88.,226.,111.),7.,paint)
    _weather_print(job,index,paint)
    var hill:=PackedVector2Array([Vector2(-112.,.0)])
    var peak:=zone in [1,3,4]
    for i in 12:
        var v:=.5+.5*sin(3.6*i+index*5.4)
        var top:=-21.-v*(22. if peak else 9.)
        var x:=-112.+224.*i/11.
        if zone in [4,5,6]:
            hill.append(Vector2(x-8. if i else x,top))
            hill.append(Vector2(x+8. if i<11 else x,top))
        else:hill.append(Vector2(x,top))
    hill.append(Vector2(112.,.0))
    draw_colored_polygon(hill,col.lerp(IVORY,.23))
    draw_rect(Rect2(-112.,-6.,224.,23.),col.lerp(PAGE,.49))
    draw_rect(Rect2(-108.,16.,216.,5.),col.lerp(PAGE,.49))
    line(Vector2(-111.,-6.),Vector2(111.,-6.),IVORY,2.)
    var contact:=PackedVector2Array()
    for j in 16:
        contact.append(Vector2(49.,7.)*Vector2.from_angle(j*TAU/16.)+Vector2(.0,13.))
    draw_colored_polygon(contact,trim(COCOA,.166))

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
    _station_sign(sign,zone,hue)
    for side in [-1.,1.]:
        var tag:="zone-1" if side<0. else "zone+1"
        var hint:="Previous district" if side<0. else "Next district"
        round_button(tag,sign+Vector2(373.*side,0.),"prev" if side<0. else "next",hint,36.)
    var open:=player.open(zone)
    var special:=zone==Board.SPECIAL_PAGE
    var cards:Array=[host.board.orders[0]]+host.board.specials if special else host.board.orders.slice(zone*8,zone*8+8)
    var arriving:=_leaf(zone,Board.REGIONS.size())*17.
    for i in cards.size():
        var col:=i%(3 if special else 4)
        var row:=i/(3 if special else 4)
        var x:=(col-1.)*332. if special else (col-1.5)*274.
        var center:=home+Vector2(x,-107.+row*225.)
        _order_photo(cards[i],i,center+arriving,hue,open,special)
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
    _backcloth(job,index,can)
    stamp(job.cargo,Vector2(0.,-33.),Vector2(162.,111.),Color.WHITE if can else Color(.68,.57,.51,.83))
    soft(Rect2(-107.,-81.,44.,32.),8.,hue if can else UMBER)
    text_at("%02d"%(index+1),Vector2(-85.,-66.),21,IVORY)
    text_at(job.title,Vector2(0.,45.),26,TARMAC,.5,218.)
    var wins:=player.medals(key)
    if not can:
        dot(Vector2(-85.,-20.),19.,TARMAC)
        symbol("lock",Vector2(-85.,-20.),12.,FOAM,TARMAC)
        text_at("Finish 4 here" if open else _address(int(job.end)),Vector2(0.,77.),21,COCOA,.5,216.,true)
    elif wins:stars(Vector2(0.,76.),wins,15.,5.)
    else:
        coin(Vector2(-34.,76.),14.)
        text_at(str(job.pay)+"+",Vector2(-11.,76.),23,COCOA,.0,89.)
    if key==1 and can:_cat_pins(player.litter())
    if index==7 and not special:print_tile(Tile.WON,Vector2(89.,-57.),19.)
    if can and job.twist:
        var style:=Vector2(91.,-8.)
        dot(style,23.,IVORY)
        job_pin(job.twist,style,20.)
    button_pin(Vector2(79.,-95.),11.,[RED,BLUE,LEAF,GOLD][index%4])
    begin_print()

func _cat_pins(mask:int) -> void:
    for i in 3:
        var home_cats:bool=bool(mask & (1<<i))
        var p:=Vector2(-87.,-30.+i*21.)
        var fur:Color=Station.Kittens.COAT[i] if home_cats else Color("ae9478")
        var ears:PackedVector2Array=[p+Vector2(-12.,-11.),p+Vector2(.0,-4.),p+Vector2(12.,-11.),p+Vector2(10.,4.),p+Vector2(-10.,4.)]
        dot(p,13.,FOAM)
        poly(ears,fur)
        dot(p+Vector2(0.,1.),10.,fur)
        if home_cats:
            for s:float in [-1.,1.]:
                dot(p+Vector2(5.*s,.0),2.2,GOLD if i==2 else INK)
            dot(p+Vector2(.0,3.),2.,FOAM)
            line(p+Vector2(-6.,9.),p+Vector2(6.,9.),Twists.Milk.CLOTH[i],4.)
        else:line(p+Vector2(-4.,1.),p+Vector2(4.,1.),FOAM,2.)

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
        # Equal radii keep the touch boundary halfway between the two pins.
        round_button("region."+str(i),center,icon,"",35.,
            BUTTER if selected_zone else FOAM,TARMAC)
        if not icon:text_at(str(i+1),center,28,TARMAC)
    chip("freight",p+Vector2(wing,0.),Vector2(242.,69.),"Freight board","cube",PINE,IVORY,26)
    chip("random",p-Vector2(wing,0.),Vector2(242.,69.),"Surprise me","star",FOAM,COCOA,26)

func _tag_line(job:Dictionary) -> String:
    if job.zone==3 and job.night and not job.rain:return "Aurora"
    if job.get("hour")==&"dawn":return "First light"
    if job.get("hour")==&"evening":return "Sundown"
    var hour:=2 if job.night else 0
    var icon:=hour+int(bool(job.rain))
    if job.zone==3 and not job.night:icon=4
    return WEATHER_NAMES[icon]

## Two spare slips share the top margin with Back. Either comes to
## the front with one tap. The other two stay in the same stack.
func _other_slips(p:Vector2)->void:
    var n:=0
    for key:int in host.calls:
        if key==host.order_id:continue
        var job:Dictionary=host.board.all[key]
        var center:=p+Vector2(277.+182.*n,-41.)
        var tag:="call."+str(key)
        var lit:=register(tag,Rect2(center-Vector2(88.,45.),Vector2(176.,88.)))
        var rise:=5. if down==tag else (-6. if lit else .0)
        turn(center+Vector2(.0,rise),.026 if n else -.027)
        var slip:=Rect2(-86.,-36.,172.,101.)
        shadow(slip,6.)
        board(slip,9.,BUTTER if lit else Color("f0dab3"),INK,3.)
        var ink:Color=SWATCHES[int(job.zone)]
        soft(Rect2(-81.,-32.,162.,8.),4.,ink)
        stamp(job.cargo,Vector2(-53.,7.),Vector2(59.,55.))
        var word:String=job.title
        paragraph(word,Vector2(27.,7.),104.,20,TARMAC,.5,.995,false,true)
        begin_print()
        n+=1

func _ticket() -> void:
    var job:Dictionary=host.current_order
    var spec:Dictionary=host.spec
    var route:Road=host.route
    var player:Profile=host.profile
    var hue:Color=SWATCHES[job.zone]
    var docket:=_docket()
    var p:=docket.position
    var center:=Vector2(docket.get_center().x,p.y)
    var key:=int(job.key)
    var daily:=key==Profile.daily_order() and not player.daily_done()
    var medals:=player.medals(key)
    fade(true,.2,.47)
    fade(false,.2,.51)
    back("Back",Vector2(p.x+85.,60.))
    round_button("help",Vector2(w-58.,58.),"help","Driving school",35.)
    _other_slips(p)
    waybill(docket,554.,hue)
    var band:=Rect2(p+Vector2(12.,12.),Vector2(530.,114.))
    soft(band,7.,hue)
    draw_rect(band.grow(-6.),trim(BISCUIT,.87),false,2.)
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
    var message:String=job.note
    if key==1:
        var feed:String="Tap Feed" if host.touch() else "Press "+host.key_name("horn")
        message=message.replace("Honk",feed)
    paragraph("“"+message+"”",p+Vector2(132.,190.),392.,22,COCOA,0.,1.14,true,true)
    dash(p+Vector2(24.,253.),p+Vector2(530.,253.),CRUST,2.3,8.)
    var head:=p+Vector2(45.,287.)
    dash(head+Vector2(0.,17.),head+Vector2(0.,29.),NUT,2.,3.)
    for k in 2:
        var at:=head+Vector2(0.,k*48.)
        var name0:=_address(int(job.origin if k==0 else job.end))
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
        var at:=post-Vector2(228.,.0)
        dot(at,24.,BISCUIT)
        job_pin(job.twist,at,21.)
        text_at(Twists.words(job,"goal"),center+Vector2(0.,460.),34,TARMAC,.5,501.)
        var how:String=_driving_tip(job)
        text_at(how,center+Vector2(0.,507.),23,PINE,.5,502.,true)
    else:
        var target:="Catch %d tools"%int(host.expected) if job.cargo==314 else "Collect %d stamps"%ceili(route.stamps.size()*.54)
        for k in 3:
            var at:=p+Vector2(53.,448.+35.*k)
            print_tile(Tile.WON,at,15.)
            var test:String=["Reach the finish","Keep at least 84% intact",target+" by "+timer(route.par)][k]
            text_at(test,at+Vector2(27.,0.),22,TARMAC,.0,434.,true)
    var amount:=int(job.pay) if not medals else roundi(float(job.pay)*.37)
    var foot:=p+Vector2(56.,608.)
    coin(foot,27.)
    text_at("%d + tips"%amount,foot+Vector2(42.,0.),31,TARMAC,.0,192.)
    if job.reward:
        stamp(job.reward,p+Vector2(477.,606.),Vector2(92.,79.))
        text_at("Earned" if medals else "Prize",p+Vector2(416.,607.),25,UMBER,1.,104.)
    elif daily:
        if player.collected<Profile.DISTRICTS:
            badge(p+Vector2(348.,608.),"Daily +%d"%player.daily_bonus(),"",165.,PINE,IVORY,25)
            turn(p+Vector2(485.,607.),.083,.56)
            district_ink(player.collected)
            begin_print()
        else:badge(p+Vector2(420.,608.),"Daily +%d"%player.daily_bonus(),"",191.,PINE,IVORY,27)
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
    var sender:=_address(job.origin)
    var receiver:=_address(job.end)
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
    var tip:String=_driving_tip(job) if job.get("twist","") else Board.tip(job.kind)
    text_at(tip,anchor+Vector2(0.,285.),27,IVORY,.5,w-183.,true,4,hue.darkened(.48))
