## Run reports, driver settings, help and credits.
extends "res://ui/gauges.gd"
const FlightPad:=preload("res://play/launch_pad.gd")
const SETTINGS:=[
    [["assist","Steering"],["guide","Driving tips"],["camera","Camera"],["unit","Speed in"],
        ["ghost","Race your best time"],["touch","On-screen pedals"],["rumble","Vibration"],["invert","Invert orbit"]],
    [["Master","Overall volume"],["Music","Music"],["Vehicle","Vehicle"],["Effects","Cargo & effects"],
        ["Environment","Environment"],["Interface","Menu sounds"],["captions","Sound captions"]],
    [["graphics","Detail"],["fullscreen","Full screen"],["shake","Camera motion"],["mist","Valley haze"],
        ["contrast","High contrast"],["swivel","Orbit speed"]]
]
const TITLES:=["Driving","Sound","Display","Controls"]
const LABELS:={
    "graphics":["Low","Standard","High"],"assist":["Training","Classic","Manual"],"camera":["Chase","High","Cargo"],
    "unit":["km/h","mph"],"swivel":["Slow","Normal","Fast"]}
const DRIVING:=[
    "Training slows for tight turns. You still steer and brake for traffic.",
    "Classic helps you follow bends. Brake early and steer towards stamps.",
    "Manual leaves every turn to you. Small steering inputs work best."]
const THUMBS:=[
    ["next","Steer","Left thumb. Two arrows, one for each way. Short presses keep the load calmer than long ones."],
    ["up","Go","Right thumb. Let go to roll. Most loads would rather roll through a bend than be driven through it."],
    ["down","Brake","Just beside it. Brake before the bend, not in it."]]
## Settings that only make sense at a desk.
const DESK:=["touch","fullscreen"]
const COURSE_NOTES:=[
    ["Three things","Every job has three things that can go wrong, and each one you save is a star. Lose the last and the trip is over. Going again is instant."],
    ["Keep it upright","When the load leans, steer the same way to get back under it. Slow down before a bend and drive off gently."],
    ["Tricks pay","Tricks pile up coins, and each one in a row multiplies the whole pile. Take a breather and it is safe. Drop something or crash first and it is all over the road."],
    ["Slide and boost","Tap the brake in a bend to slide. Straighten up for a kick of speed. Five tricks fill the boost: it saves the pile, and nothing falls while it burns."],
    ["A truck that fits","Try parts on the lift before buying. If a job needs a different truck, you can borrow one for free. Your own build stays in the garage."],
    ["Find more work","Finish four jobs in a district to unlock the next one. The freight board lets you drive any cargo right away, including the bear, fish and magnet."]]

func _payment() -> void:
    var j:Journey=host.journey
    var result:=j.stats
    var cash_in:=j.earnings
    var pos:=Vector2(maxf(w*.052,46.),cy-329.)
    var rect:=Rect2(pos,Vector2(451.,657.))
    var center:=pos+Vector2(rect.size.x*.5,0.)
    fade(true,.132,.32)
    fade(false,.168,.47)
    var rematch:=bool(cash_in.best)
    var launch:=int(j.job.key)==55
    var peak:=float(host.profile.prefs.shake)
    var s:=smoothstep(.0,.364,age)
    rect.position.x-=((1.-s)*117.*peak)
    pos=rect.position
    center.x=rect.get_center().x
    board(rect,25.,FOAM,CRUST,7.)
    ribbon(center+Vector2(0,24.),402.,"Delivered!",PINE,36)
    text_at(j.job.title,center+Vector2(0,83.),32,COCOA,.5,406.)
    for i in 3:
        var glow:=i<int(result.stars)
        var u:=clampf((age-.19-.202*i)/.25,.0,1.)
        var p:=center+Vector2((i-1)*99.,169. if i!=1 else 155.)
        var radius:=43. if i!=1 else 50.
        star(p,radius,BISCUIT,CRUST,.091)
        if glow and u>.001:
            radius*=smoothstep(.0,.48,u)*(1.+.18*sin(u*PI)*peak)
            star(p+Vector2(.0,4.),radius,GOLD,UMBER,.074)
            star(p,radius,SUN,Color("e08a21"),.063)
            line(p+Vector2(-.17,-.326)*radius,p+Vector2(-.033,-.689)*radius,IVORY,4.*u,true)
            if u<1.:
                for n in 7:
                    var spot:=p+Vector2.from_angle(n*.897+4.)*(radius+u*37.)
                    dot(spot,(1.-u)*8.,YOLK)
    var target:=("%d tools  •  goal %d"%[result.tools,result.needed] if j.job.cargo==314 else "%d stamps  •  goal %d"%[result.picked,result.goal])
    var rows:=[["clock","Time",timer(result.time,true)+"  /  "+timer(j.route.par),result.fast],
        ["cube","Condition","%d%%"%roundi(float(result.health)*100.),result.safe],
        ["mail","Collected",target,result.enough]]
    for i in rows.size():
        var at:=pos+Vector2(50.,253.+43.*i)
        var row:Array=rows[i]
        var tint:=PINE if row[3] else RUST
        symbol(row[0],at,16.,tint,FOAM)
        text_at(row[1],at+Vector2(30.,.0),21,UMBER,.0,119.,true)
        text_at(row[2],at+Vector2(359.,.0),23,tint,1.,195.)
    var award:int=cash_in.cash
    dash(pos+Vector2(27,374),pos+Vector2(424,374),CRUST,2.,7.)
    coin(pos+Vector2(61.,421.),25.)
    var shown:=roundi(award*smoothstep(.52,1.19,age))
    text_at("+"+number(shown),pos+Vector2(98.,417.),39,COCOA,.0,155.)
    if result.get("greeting",0):
        text_at("Includes crew tip   +%d"%result.greeting,pos+Vector2(96.,449.),17,PINE,.0,161.,true)
    text_at("Total",pos+Vector2(267.,404.),18,UMBER,.0,103.,true)
    text_at(number(host.profile.coins),pos+Vector2(268.,431.),26,COCOA,.0,145.)
    var hi:=pos+Vector2(225.,505.)
    var badges:Array=cash_in.prizes
    if not badges.is_empty():
        var idx:=floori(age/2.37)%badges.size()
        var prize:=int(badges[idx])
        inset(Rect2(hi-Vector2(196.,38.),Vector2(392.,76.)),15.,Color("f5d9a6"))
        stamp(prize,hi-Vector2(149.,2.),Vector2(84,79))
        text_at("New keepsake",hi-Vector2(90.,14.),18,UMBER,.0,235.,true)
        text_at(host.board.label(prize),hi-Vector2(90.,-13.),24,COCOA,.0,252.)
        register("prize."+str(prize),Rect2(hi-Vector2(196.,38.),Vector2(392.,76.)),"Display in the garage")
    elif rematch:badge(hi,"Personal best","clock",267.,PINE)
    elif result.rescues:badge(hi,"%d recoveries"%result.rescues if result.rescues>1 else "One recovery","work",262.,NUT)
    else:badge(hi,"Chain of %d"%result.chain,"mail",242.,SEA)
    round_button("retry",pos+Vector2(65.,597.),"again","Try again")
    round_button("home",pos+Vector2(140.,597.),"home","Return to the garage")
    var text:="Credits" if launch else ("More freight" if j.job.key>=1000 else "Next job")
    chip("next",pos+Vector2(302.,595.),Vector2(228.,65.),text,"right",YOLK,COCOA,28)
    var focus:=Vector2(w*.714,66.)
    if cash_in.opened>=0:
        badge(focus,"Unlocked   "+Board.REGIONS[cash_in.opened],"star",402.,PINE,IVORY,25)
    elif launch:
        var ttl:=FlightPad.IGNITION-j.seconds
        var phase:="Fitting the stage" if ttl>3. else ("Lift-off!" if ttl<=.0 else "T − %d"%ceili(ttl))
        if j.seconds>=FlightPad.RETURN:phase="Flight confirmed!"
        badge(focus,phase,"star",310.,SEA,IVORY,28)
    else:
        var dest:=host.board.label(j.job.end) as String
        text_at(dest,focus,34,IVORY,.5,w*.372,false,6,COCOA)
    round_button("photo",Vector2(w-57.,59.),"photo","Photo mode")
    chip("jobs",Vector2(w-148.,h-69.),Vector2(223.,55.),"Job board","mail",FOAM,COCOA,25)

func _crash() -> void:
    var j:Journey=host.journey
    var d:=j.d
    fade(true,.28,.41)
    fade(false,.379,.55)
    var lost:=d.load_state.broken
    if not lost:lost="Cargo slipped"
    ribbon(Vector2(mid,93.),minf(788.,measure(lost,40)+124.),lost,RUST,40)
    hint_line(Board.tip(d.job.kind),Vector2(mid,163.))
    var free:=d.used<int(d.tune.recoveries)
    var what:="Free recovery" if free else "Recover  +6 s"
    var p:=Vector2(mid,h-102.)
    if d.first_checkpoint:hint_line("Restart at the last checkpoint",p-Vector2(0.,79.))
    if d.steering_assist!=Drive.TRAINING:
        var offer:="Recover in Training" if free else "Recover in Training   +6 s"
        chip("guidance",p-Vector2(.0,145. if d.first_checkpoint else 91.),Vector2(368.,54.),offer,"shield",SEA,IVORY,23,"Slower turns and steadier cargo on this run")
    chip("rescue",p,Vector2(291.,74.),what,"work",YOLK,COCOA,30)
    chip("retry",p-Vector2(283,0),Vector2(224.,64.),"Retry","again",FOAM,COCOA,26)
    chip("home",p+Vector2(285,0),Vector2(223.,64.),"Garage","home",FOAM,COCOA,26)
    round_button("photo",Vector2(w-59.,61.),"photo","Photo mode",30.)

func _pause() -> void:
    shade(.53)
    var j:Journey=host.journey
    var run:=j.phase==Journey.DRIVING
    var p:=home
    board(Rect2(p-Vector2(311.,285.),Vector2(622.,570.)),31.,FOAM)
    ribbon(p-Vector2(0,266),343.,"Paused",SEA,38)
    text_at(j.job.title,p-Vector2(.0,183.),38,COCOA,.5,543.)
    var distance_text:="%d m of %d m   •   %s"%[roundi(j.progress*j.route.distance),roundi(j.route.distance),timer(j.d.time,true)]
    text_at(distance_text,p-Vector2(0.,132.),21,UMBER,.5,461.,true)
    chip("resume",p-Vector2(0.,59.),Vector2(461.,64.),"Resume","play",YOLK,COCOA,28)
    if run:chip("retry",p+Vector2(0.,25.),Vector2(454.,56.),"Start again","again",FOAM,COCOA,23)
    else:
        chip("retry",p+Vector2(-121.,25.),Vector2(212.,56.),"Retry","again",FOAM,COCOA,23)
        chip("skip",p+Vector2(121.,25.),Vector2(212.,56.),"Skip","next",FOAM,COCOA,23)
    chip("help",p+Vector2(-121.,108.),Vector2(212.,57.),"How to play","help",FOAM,COCOA,23)
    chip("settings",p+Vector2(121.,108.),Vector2(212.,57.),"Options","config",FOAM,COCOA,23)
    chip("leave",p+Vector2(0.,200.),Vector2(461.,59.),"Leave for the garage","home",SEA,IVORY,25)
    if run:
        round_button("photo",Vector2(w-75.,72.),"camera","Photo mode",32.)

func _options() -> void:
    shade(.62)
    back()
    section("Options")
    var tab:int=host.settings_tab
    var prefs:Dictionary=host.profile.prefs
    var guided:bool=is_instance_valid(host.journey) and host.journey.training
    if guided:
        prefs=prefs.duplicate()
        prefs.assist=Drive.TRAINING
    var p:=home+Vector2(.0,18.)
    board(Rect2(p-Vector2(439.,304.),Vector2(878.,608.)),26.,FOAM)
    var phone:=OS.has_feature("mobile")
    var tabs:=3 if phone else 4 # no keys to rebind on a phone
    for i in tabs:
        chip("tab."+str(i),p+Vector2((i-(tabs-1)*.5)*207.,-313.),Vector2(194.,57.),TITLES[i],"",SUN if i==tab else PAGE,COCOA,25)
    if tab==3:
        _bindings(p)
    else:
        var items:Array=SETTINGS[tab].filter(func(row:Array)->bool:return not phone or row[0] not in DESK)
        for i in items.size():
            var row:Array=items[i]
            var key:String=row[0]
            var value=prefs[key]
            var where:=p+Vector2(-366.,-236.+60.*i)
            text_at(row[1],where,25,COCOA,.0,322.)
            var center:=where+Vector2(553.,0.)
            if value is bool:
                chip("opt."+key,center,Vector2(165.,43.),"On" if value else "Off","check" if value else "",PINE if value else PAGE,IVORY if value else UMBER,22)
            else:
                round_button("less."+key,center-Vector2(161.,0.),"prev","",20.)
                round_button("more."+key,center+Vector2(161.,0.),"next","",20.)
                if value is int:
                    var label:String=LABELS[key][value]
                    chip("opt."+key,center,Vector2(235.,43.),label,"",PAGE,COCOA,21)
                else:
                    var pos:=center-Vector2(122.,0.)
                    var rect:=Rect2(pos-Vector2(0.,9.),Vector2(183.,18.))
                    var live:=register("slider."+key,rect.grow(9.))
                    bar(rect,value,PINE if live else SEA,BISCUIT,EDGE)
                    text_at("%d%%"%roundi(value*100.),center+Vector2(121.,0.),19,UMBER,1.,53.)
                    dot(Vector2(rect.position.x+float(value)*rect.size.x,center.y),11.,COCOA)
                    dot(Vector2(rect.position.x+float(value)*rect.size.x,center.y),9.,YOLK)
        var note:String=[DRIVING[prefs.assist],"Volume changes apply immediately. Set any channel to zero to mute it.",
            "Lower detail shortens shadow range and reduces scenery."][tab]
        if tab==0 and guided:note="Training is active until you finish this run or change steering."
        text_at(note,p+Vector2(.0,245.),20,UMBER,.5,789.,true)
    if not is_instance_valid(host.journey):
        chip("credits",p+Vector2(-321.,353.),Vector2(211.,51.),"Credits","star",FOAM,COCOA,23)
        if not phone:chip("quit",p+Vector2(321.,353.),Vector2(211.,51.),"Quit","close",FOAM,COCOA,23)
    chip("apply",p+Vector2(0.,353.),Vector2(228.,54.),"Done","check",YOLK,COCOA,25)

func _bindings(p:Vector2) -> void:
    var keys:=Controls.keys()
    for n in keys.size():
        var key:String=keys[n]
        var col:=floori(n/6.)
        var at:=p+Vector2(-397.+col*414.,-231.+70.*(n%6))
        var key_name:String=host.key_name(key,true)
        text_at(Controls[key],at,21,COCOA,0.,191.,true)
        chip("bind."+key,at+Vector2(284.,0.),Vector2(177.,45.),key_name,"",PAGE,COCOA,21)
        text_at(host.bindings.PAD[key],at+Vector2(338.,34.),14,UMBER,1.,126.,true)
    chip("defaults",p+Vector2(0.,193.),Vector2(213.,48.),"Reset keys","undo",PAGE,COCOA,20)
    text_at("Select a key to change it. The controller binding sits below.",p+Vector2(0.,258.),20,UMBER,.5,743.,true)
    var active:String=host.capture_key
    if active:
        shade(.68)
        buttons.clear()
        board(Rect2(home-Vector2(323.,96.),Vector2(646.,192.)),20.,FOAM)
        text_at("Press a key for "+Controls[active],home-Vector2(0.,31.),32,COCOA,.5,609.)
        chip("cancel",home+Vector2(.0,38.),Vector2(178.,46.),"Cancel","back",PAGE,COCOA,21)

func _help() -> void:
    shade(.63)
    back()
    section("Driving school","Get it there in one piece. Or three.")
    var page:int=host.lesson
    var p:=home
    var box:=Rect2(p-Vector2(533.,269.),Vector2(1066.,547.))
    board(box,26.,FOAM)
    if page==0 and host.touch() and not host.is_pad():
        for k in 3:
            var item:Array=THUMBS[k]
            var at:=p+Vector2(-406.,-165.+167.*k)
            var hue:Color=[INK,PINE,RUST][k]
            board(Rect2(at-Vector2(52.,58.),Vector2(104.,116.)),18.,hue,hue.darkened(.33),4.)
            symbol(item[0],at,27.,IVORY,hue)
            text_at(item[1],at+Vector2(127.,-46.),30,COCOA,.0,634.)
            paragraph(item[2],at+Vector2(127.,-2.),735.,22,UMBER,0.,1.17,true)
    elif page==0:
        var keys:=Controls.keys()
        for n in keys.size():
            var key:String=keys[n]
            var at:=p+Vector2(-489.+floori(n/6.)*513.,-164.+70.*(n%6))
            text_at(Controls[key],at,24,COCOA,.0,224.)
            var screen:String=host.key_name(key,true)
            var pad:String=host.bindings.PAD[key]
            pill(at+Vector2(286.,0.),Vector2(115.,41.),12.,BISCUIT)
            text_at(screen,at+Vector2(286.,0.),20,COCOA,.5,102.)
            text_at(pad,at+Vector2(410.,0.),18,UMBER,.5,112.,true)
        for i in 2:
            text_at("Keyboard   /   Controller",p+Vector2(-138.+i*513.,-223.),18,UMBER,.5,340.,true)
    else:
        for k in 3:
            var idx:=(page-1)*3+k
            var item:Array=COURSE_NOTES[idx]
            var at:=p+Vector2(-406.,-165.+167.*k)
            var id:int=[1,210,1020,1326,46,1021][idx]
            stamp(id,at+Vector2(0,9.),Vector2(157.,134.))
            text_at(item[0],at+Vector2(127.,-46.),30,COCOA,.0,634.)
            paragraph(item[1],at+Vector2(127.,-2.),735.,22,UMBER,0.,1.17,true)
    page_controls(p+Vector2(.0,344.),196.,page,3,"lesson")
    chip("settings",p+Vector2(-377.,341.),Vector2(255.,56.),"Options","config",FOAM,COCOA,24)
    chip("apply",p+Vector2(377.,341.),Vector2(255.,56.),"Got it","check",YOLK,COCOA,26)

func _credits() -> void:
    shade(.57)
    var p:=home
    var flight:bool=host.profile.finished
    board(Rect2(p-Vector2(401.,323.),Vector2(802.,646.)),28.,PAGE)
    ribbon(p-Vector2(0.,311.),489.,"Don’t Drop It!",RED,42)
    text_at("All the way to the stars" if flight else "The valley delivery service",p-Vector2(0.,237.),37,COCOA)
    stamp(1317 if flight else 1,p-Vector2(197.,81.),Vector2(304.,231.))
    var profile:Profile=host.profile
    var totals:=[["Jobs finished",str(profile.scores.size())+" / 248"],["Career stars",str(profile.stars())+" / 168"],
        ["Distance","%.1f km"%profile.km],["Best chain",str(profile.best_chain)],["Keepsakes",str(profile.prizes.size())+" / 65"]]
    for k in totals.size():
        var at:=p+Vector2(0.,-166.+44.*k)
        text_at(totals[k][0],at,22,UMBER,.0,180.,true)
        text_at(totals[k][1],at+Vector2(327.,0.),25,COCOA,1.,131.)
    dash(p+Vector2(-346.,88.),p+Vector2(346.,88.),NUT,2.1,7.)
    text_at("Sazeri02   •   Made with Godot and Blender",p+Vector2(0.,131.),25,COCOA)
    text_at("Londrina Solid and Grandstander   /   SIL Open Font License",p+Vector2(0.,171.),18,UMBER,.5,715.,true)
    text_at("Listen to the score",p+Vector2(0.,220.),18,UMBER,.5,640.,true)
    var track:=host.mix.song as StringName
    var track_title:String=SENSE.SONGS.get(track,"First Light")
    round_button("song-1",p+Vector2(-223.,264.),"prev","Previous track",22.)
    round_button("song+1",p+Vector2(223.,264.),"next","Next track",22.)
    badge(p+Vector2(.0,264.),track_title,"musical",373.,PINE,IVORY,24)
    chip("licenses",p+Vector2(-195.,371.),Vector2(296.,54.),"Licences","list",FOAM,COCOA,23)
    chip("back",p+Vector2(195.,371.),Vector2(296.,54.),"Back","back",YOLK,COCOA,24)

func _licenses() -> void:
    shade(.72)
    back()
    section("Licences")
    var p:=home
    var box:=Rect2(p-Vector2(562.,311.),Vector2(1124.,618.))
    board(box,26.,FOAM)
    var pages:Array=host.licenses
    if not pages:return
    var page:int=host.license_page
    text_at(pages[page][0],p-Vector2(.0,265.),29,COCOA,.5,1021.)
    var lines:PackedStringArray=pages[page][1]
    var i:=0
    for glyphs in lines:
        text_at(glyphs,box.position+Vector2(42.,95.+24.*i),18,COCOA,0.,1039.,true)
        i+=1
    page_controls(p+Vector2(.0,366.),180.,page,pages.size(),"license")

func _confirm() -> void:
    shade(.68)
    var p:=home
    board(Rect2(p-Vector2(344.,147.),Vector2(688.,294.)),27.,FOAM)
    var leaving:bool=host.confirm_for=="home"
    var retry:bool=host.confirm_for=="retry"
    var title:="Leave this job?" if leaving else ("Retry from the start?" if retry else "Close the garage?")
    var copy:="This run’s progress will be lost." if leaving or retry else "Your career and garage are saved."
    text_at(title,p-Vector2(0.,78.),39,COCOA)
    text_at(copy,p-Vector2(.0,9.),23,UMBER,.5,609.,true)
    chip("cancel",p+Vector2(-145.,75.),Vector2(235.,59.),"Go back","back",PAGE,COCOA,26)
    var label:="Leave" if leaving else ("Retry" if retry else "Quit")
    chip("confirm",p+Vector2(145.,75.),Vector2(235.,59.),label,"check",YOLK,COCOA,26)

const Prints:=preload("res://play/postcards.gd")

func _print_photo(pic:Texture2D,frame:Rect2,crop:=true) -> void:
    if not pic:return
    var size:=pic.get_size()
    var f:=frame.size/size
    if crop:
        var region:=frame.size/maxf(f.x,f.y)
        draw_texture_rect_region(pic,frame,Rect2((size-region)*.5,region))
    else:
        size*=minf(f.x,f.y)
        draw_texture_rect(pic,Rect2(frame.get_center()-size*.5,size),false)

func _album() -> void:
    var book:Prints=host.album
    shade(.52,COCOA)
    section("Postcard album","%d favourites"%book.entries.size() if book.favorites_only else "Your pictures from the road")
    back("Garage")
    if own_window:chip("folder",Vector2(w-137.,54.),Vector2(218.,56.),"Open folder","mail",PAGE,COCOA,24)
    var tally:int=host.profile.safari.seen.size()
    chip("wildlife",Vector2(w-178.,h-52.),Vector2(304.,55.),"Photo safari    %d / 18"%tally,"photo",YOLK,COCOA,23)
    if not book.entries:
        var empty:=Rect2(home-Vector2(316.,189.),Vector2(632.,378.))
        board(empty,16.,PAGE)
        inset(empty.grow(-22.),11.,FOAM)
        symbol("camera",home-Vector2(0.,116.),36.,RUST,FOAM)
        text_at("Send yourself a postcard",home-Vector2(0.,52.),38,COCOA)
        paragraph("During a delivery or from the toy box, pick the camera to save a picture. Your postcards will appear here.",home+Vector2(0.,15.),534.,24,UMBER,.5)
        chip("collection",home+Vector2(0.,117.),Vector2(275.,58.),"Toy box","cube",YOLK)
        return
    var width:=minf(415.,(w-110.)/3.)
    var height:=minf(286.,(h-228.)*.5)
    var dim:=Vector2(width,height)
    for i in range(book.first,mini(book.first+book.PER_PAGE,book.entries.size())):
        var card:Dictionary=book.entries[i]
        var rel:=i-book.first
        var tag:="enlarge."+str(i)
        var pos:=home+Vector2((rel%3-1)*(width+24.),(floorf(rel/3.)-.5)*(height+23.)+9.)
        var rect:=Rect2(pos-dim*.5,dim)
        var hover_print:=register(tag,rect,card.title)
        if hover_print:rect.position.y-=5.
        board(rect,9.,SUN if hover_print else FOAM,COCOA,4.)
        if hover_print:selected(rect,10.)
        var inset_pic:=Rect2(rect.position+Vector2(11.,11.),dim-Vector2(22.,65.))
        draw_rect(inset_pic,COCOA)
        var tex:Texture2D=book.thumbs.get(i)
        if tex:_print_photo(tex,inset_pic)
        elif book.thumbs.has(i):text_at("Picture unavailable",inset_pic.get_center(),25,FOAM)
        else:symbol("camera",inset_pic.get_center(),24.,PAGE,COCOA)
        var footer:=Vector2(rect.position.x+16.,rect.end.y-27.)
        text_at(card.title,footer,25,COCOA,.0,width-157.)
        text_at(card.date,footer+Vector2(width-31.,1.),19,UMBER,1.,113.,true)
        button_pin(Vector2(pos.x,rect.position.y+4.),8.,[RUST,BLUE,PINE][i%3])
        if host.profile.photos.get(card.name,false)==true:
            star(inset_pic.position+Vector2(24.,24.),18.,SUN,COCOA)
    page_controls(Vector2(mid,h-52.),236.,floori(book.first/float(book.PER_PAGE)),book.pages(),"album_page")
    chip("favorites",Vector2(147.,h-52.),Vector2(233.,55.),"Show all" if book.favorites_only else "Favourites","star",YOLK if book.favorites_only else FOAM,COCOA,24)

func _safari()->void:
    var guide=host.profile.safari
    var tally:int=guide.seen.size()
    var total:int=guide.MARKERS.size()
    var title:String=guide.TITLES[guide.page]
    shade(.61,COCOA)
    section("Photo safari",title+"    •    "+str(tally)+" of "+str(total)+" found")
    back("Album")
    cash(Vector2(w-211.,30.),host.profile.coins)
    var width:=minf(415.,(w-106.)/3.)
    var height:=minf(243.,(h-291.)*.5)
    var origin:=home-Vector2(.0,19.)
    var page_ids:Array=guide.MARKERS.keys()
    for i in guide.PER_PAGE:
        var id:int=page_ids[i+guide.page*guide.PER_PAGE]
        var record:Array=guide.MARKERS[id]
        var order:Dictionary=host.board.all[record[0]]
        var done:bool=guide.seen.has(id)
        var available:bool=host.profile.available(order)
        var panel:=origin+Vector2((i%3-1)*(width+24.),(floorf(i/3.)-.5)*(height+18.))
        var dim:=Vector2(width,height)
        var rect:=Rect2(panel-dim*.5,dim)
        var tag:="trail."+str(id)
        var lit:=register(tag,rect,"Open ticket" if available else "Unlock "+Board.REGIONS[order.zone]+" on the job board")
        if lit:
            rect.position.y-=4.
            panel.y-=4.
        var dye:=PINE if done else BLUE if available else STEEL
        board(rect,16.,FOAM if not lit else Color("fff4bf"),COCOA,4.)
        if lit:selected(rect,16.)
        var tint:=Color("ceebd1") if done else Color("c6e6e9") if available else Color("e3dcd0")
        var center:=panel-Vector2(.0,27.)
        soft(Rect2(rect.position+Vector2(9.,9.),dim-Vector2(18.,74.)),12.,tint)
        stamp(id,center,Vector2(width*.63,height-81.),Color.WHITE if available or done else Color(.5,.47,.49,.86))
        var corner:=rect.position+Vector2(34.,34.)
        dot(corner,18.,dye)
        if done:symbol("check",corner,12.,IVORY,PINE)
        elif not available:symbol("lock",corner,11.,IVORY,STEEL)
        else:symbol("photo",corner,12.,IVORY,BLUE)
        var job:String="Job %02d"%(int(order.key)+1) if order.key<56 else "Freight"
        badge(Vector2(rect.end.x-65.,corner.y),job,"",95.,dye,FOAM,18)
        var caption:String=host.board.label(id)
        text_at(caption,Vector2(panel.x,rect.end.y-44.),26,COCOA,.5,width-25.)
        var hint:String=record[1] if available else Board.REGIONS[order.zone]
        if done:hint="Photographed"
        text_at(hint,Vector2(panel.x,rect.end.y-18.),19,dye,.5,width-25.,true)
    var tip:="Choose a subject to open its job. When the gold camera appears, tap it or press %s and use [ ] to switch."%host.key_name("photo")
    if host.is_pad():tip="Choose a subject to open its job. At the gold camera, enter photo mode and use the D-pad to switch."
    if host.touch():tip="Choose a subject to start. Tap its gold camera while driving, then save your photo."
    hint_line(tip,Vector2(mid,h-122.))
    badge(Vector2(174.,h-51.),"+%d per new photo"%guide.FEE,"coin",274.,COCOA,FOAM,22)
    page_controls(Vector2(mid,h-51.),232.,guide.page,guide.TITLES.size(),"wild_page")
    badge(Vector2(w-177.,h-51.),"Set complete!" if tally==total else "+%d for the set"%guide.BONUS,"star",284.,PINE if tally==total else COCOA,IVORY,22)

func _enlargement() -> void:
    var book:Prints=host.album
    var i:=book.selected
    if i<0:return
    var card:Dictionary=book.entries[i]
    shade(1.,BLACK)
    if book.full:
        _print_photo(book.full,whole(),false)
    else:text_at("Picture unavailable",home,38,FOAM)
    if host.hide_ui:return
    fade(true,.23,.68)
    fade(false,.21,.69)
    back("Album")
    text_at(card.title,Vector2(mid,41.),37,IVORY,.5,w-599.,false,5,BLACK)
    text_at(card.date+"    "+card.time,Vector2(mid,80.),21,FOAM,.5,420.,true,3,BLACK)
    var pinned:bool=host.profile.photos.get(card.name,false)==true
    round_button("keep",Vector2(w-142.,53.),"star","Remove from favourites" if pinned else "Add to favourites",31.,YOLK if pinned else FOAM,COCOA)
    round_button("hide",Vector2(w-57.,53.),"eye","Hide controls",31.)
    if book.entries.size()>1:
        round_button("postcard-1",Vector2(54.,cy),"prev","Previous picture",30.)
        round_button("postcard+1",Vector2(w-54.,cy),"next","Next picture",30.)
        badge(Vector2(mid,h-48.),"%d / %d"%[i+1,book.entries.size()],"",164.,COCOA,FOAM,23)
    var corner:=Vector2(147.,h-52.)
    var size:=Vector2(230.,56.)
    if OS.has_feature("web"):
        if book.full:chip("download_print",corner,size,"Save PNG","mail",PAGE,COCOA,24)
    elif OS.has_feature("ios"):
        chip("find_print",corner,size,"Where saved?","mail",PAGE,COCOA,24)
    elif own_window:
        chip("folder",corner,size,"Open folder","mail",PAGE,COCOA,24)
    if card.known:
        var target:=Vector2(w-161.,h-52.)
        chip("subject",target,Vector2(264.,57.),"See model" if card.model else "View delivery","cube" if card.model else "road",YOLK,COCOA,25)
