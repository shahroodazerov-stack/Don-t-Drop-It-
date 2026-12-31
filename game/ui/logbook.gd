## Run reports, driver settings, help and credits.
extends "res://ui/gauges.gd"
const FlightPad:=preload("res://play/launch_pad.gd")
const SETTINGS:=[
    [["assist","Steering"],["guide","Driving tips"],["camera","Camera"],["unit","Speed units"],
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
    "Training limits your speed and helps you turn. Brake for traffic.",
    "Classic helps you follow bends. Brake early and steer towards the coins.",
    "Manual leaves every turn to you. Small steering inputs work best."]
const THUMBS:=[
    ["Steer","Slide your left thumb between the arrows. Stay near the middle for a gentle turn. Hold an arrow for a tighter one."],
    ["Go","Hold Go with your right thumb. Let go to coast into a bend and steady your load."],
    ["Brake","Hold Brake to slow down. At speed, tap it as you steer into a bend. Hold the arrow until the chime, then let go for a kick."]]
## Settings that only make sense at a desk.
const DESK:=["touch","fullscreen"]
const COURSE_NOTES:=[
    ["Keep all three","Each mark at the top left counts for a star. If you lose the last one, tap the road to try again."],
    ["Follow the lean","If the cake leans left, steer left to get under it. Carrying glass? Dodge potholes or crawl over them."],
    ["Bank your tips","Link tricks to multiply your tips. They’re safe after three seconds without a trick. Drop cargo and you lose the combo."],
    ["Slide and boost","Tap Brake in a bend to slide. Straighten for a kick. Five tricks charge Boost. Use it to bank tips and protect your load."],
    ["A truck that fits","Try parts on the lift before buying. If a job needs a different truck, borrow one for free. Your own build stays in the garage."],
    ["Find more work","Finish four jobs in a district to unlock the next one. The freight board lets you take any cargo right away."]]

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
    var j:Journey=host.journey
    var driving:=j.phase==Journey.DRIVING
    var p:=home
    shade(.58)
    board(Rect2(p-Vector2(344.,327.),Vector2(688.,654.)),32.,FOAM)
    ribbon(p-Vector2(0.,310.),361.,"Paused",SEA,42)
    text_at(j.job.title,p-Vector2(0.,232.),41,TARMAC,.5,599.)
    var distance:="%d m of %d m"%[roundi(j.progress*j.route.distance),roundi(j.route.distance)]
    text_at(distance,p-Vector2(257.,179.),25,UMBER,.0,346.,true)
    text_at(timer(j.d.time,true),p+Vector2(257.,-179.),27,TARMAC,1.,158.)
    bar(Rect2(p-Vector2(260.,153.),Vector2(520.,13.)),j.progress,PINE,BISCUIT,CRUST)
    chip("resume",p-Vector2(0.,79.),Vector2(518.,76.),"Resume","play",BUTTER,TARMAC,35)
    chip("retry",p+Vector2(-137.,36.),Vector2(244.,67.),"Start again","again",FOAM,TARMAC,28)
    if driving:
        chip("photo",p+Vector2(137.,36.),Vector2(244.,67.),"Take a photo","photo",FOAM,TARMAC,28)
    else:
        chip("skip",p+Vector2(137.,36.),Vector2(244.,67.),"Skip intro","next",FOAM,TARMAC,28)
    chip("help",p+Vector2(-137.,151.),Vector2(244.,67.),"How to play","help",FOAM,TARMAC,28)
    chip("settings",p+Vector2(137.,151.),Vector2(244.,67.),"Options","config",FOAM,TARMAC,28)
    chip("leave",p+Vector2(0.,266.),Vector2(518.,68.),"Leave for the garage","home",SEA,IVORY,30)

func _options() -> void:
    var active:String=host.capture_key
    if active:
        shade(.73)
        board(Rect2(home-Vector2(362.,124.),Vector2(724.,248.)),23.,FOAM)
        text_at("Press a key for "+Controls[active],home-Vector2(0.,49.),38,TARMAC,.5,646.)
        chip("cancel",home+Vector2(.0,45.),Vector2(215.,60.),"Cancel","back",PAGE,TARMAC,27)
        return
    var tab:int=host.settings_tab
    var n:int=host.settings_pages()
    var phone:=n==3
    var p:=home+Vector2(.0,9.)
    shade(.66)
    section("Options")
    back()
    board(Rect2(p-Vector2(616.,278.),Vector2(1232.,556.)),28.,FOAM)
    for i in n:
        var at:=p+Vector2((i-float(n-1)*.5)*226.,-299.)
        chip("tab."+str(i),at,Vector2(213.,63.),TITLES[i],"",BUTTER if i==tab else STEEL,TARMAC if i==tab else IVORY,29)
    if not is_instance_valid(host.journey):
        chip("credits",p+Vector2(-418.,338.),Vector2(259.,64.),"Credits","star",FOAM,TARMAC,28)
        if own_window:chip("quit",p+Vector2(418.,338.),Vector2(259.,64.),"Quit","close",FOAM,TARMAC,28)
    chip("apply",p+Vector2(0.,338.),Vector2(294.,72.),"Done","check",BUTTER,TARMAC,32)
    if tab==3:
        _bindings(p)
        return
    var prefs:Dictionary=host.profile.prefs
    var guided:bool=is_instance_valid(host.journey) and host.journey.training
    if guided:
        prefs=prefs.duplicate()
        prefs.assist=Drive.TRAINING
    var total:=0
    for row:Array in SETTINGS[tab]:
        if not phone or row[0] not in DESK:total+=1
    var split:=ceili(total*.5)
    var i:=0
    dash(p-Vector2(0.,220.),p+Vector2(0.,179.),CRUST,2.,8.)
    for row:Array in SETTINGS[tab]:
        var key:String=row[0]
        if phone and key in DESK:continue
        var right:=i>=split
        var x:=300. if right else -300.
        var count:=total-split if right else split
        var y:=-10.+(float(i%split)-float(count-1)*.5)*114.
        var at:=p+Vector2(x,y)
        if i%split>0:line(at-Vector2(256.,57.),at+Vector2(256.,-57.),BISCUIT,2.)
        _setting(key,row[1],prefs[key],at)
        i+=1
    var note:String=[DRIVING[prefs.assist],"Changes take effect right away. Turn any channel down to zero to mute it.",
        "Lower detail draws fewer trees and shorter shadows."][tab]
    if tab==0 and guided:note="Training stays on until you finish this run or change steering."
    text_at(note,p+Vector2(.0,231.),24,UMBER,.5,1144.,true)

func _setting(key:String,label:String,value:Variant,p:Vector2) -> void:
    if value is float:
        _level(key,label,value,p)
        return
    text_at(label,p-Vector2(268.,.0),29,TARMAC,.0,317. if value is bool else 178.)
    if value is bool:
        chip("opt."+key,p+Vector2(151.,0.),Vector2(213.,61.),"On" if value else "Off","check" if value else "",PINE if value else PAGE,IVORY if value else UMBER,26)
    else:
        var center:=p+Vector2(98.,0.)
        round_button("less."+key,center-Vector2(135.,0.),"prev","",30.)
        round_button("more."+key,center+Vector2(135.,0.),"next","",30.)
        chip("opt."+key,center,Vector2(148.,61.),LABELS[key][value],"",PAGE,TARMAC,26)

## The knob sits on the track. The entire channel between the two
## buttons also accepts a drag, so a finger never has to find the knob.
func _level(key:String,label:String,amount:float,p:Vector2) -> void:
    round_button("less."+key,p-Vector2(230.,0.),"prev","",30.)
    round_button("more."+key,p+Vector2(230.,0.),"next","",30.)
    var box:=Rect2(p-Vector2(156.,40.),Vector2(312.,80.))
    var live:=register("slider."+key,box.grow(9.))
    if live:selected(box.grow(8.),16.)
    text_at(label,p-Vector2(156.,20.),26,TARMAC,.0,216.)
    text_at("%d%%"%roundi(amount*100.),p+Vector2(156.,-20.),25,UMBER,1.,81.)
    var rail:=Rect2(p-Vector2(156.,-10.),Vector2(312.,19.))
    var knob:=rail.position+rail.size*Vector2(amount,.5)
    bar(rail,amount,PINE if live else SEA,BISCUIT,EDGE)
    dot(knob,18.,TARMAC)
    dot(knob,15.,GOLD)
    dot(knob-Vector2(0.,3.),14.,BUTTER)
    for x in [-3.,3.]:line(knob+Vector2(x,-8.),knob+Vector2(x,2.),TARMAC,2.)

func _bindings(p:Vector2) -> void:
    var keys:=Controls.keys()
    for i in keys.size():
        var key:String=keys[i]
        var at:=p+Vector2(-394.+394.*floori(i/4.),-181.+114.*(i%4))
        text_at(Controls[key],at-Vector2(174.,16.),26,TARMAC,.0,187.)
        text_at("Pad   "+host.bindings.PAD[key],at-Vector2(174.,-18.),21,UMBER,.0,190.,true)
        chip("bind."+key,at+Vector2(102.,0.),Vector2(142.,62.),host.key_name(key,true),"",PAGE,TARMAC,24)
    for x in [-197.,197.]:dash(p+Vector2(x,-220.),p+Vector2(x,172.),CRUST,2.,8.)
    chip("defaults",p+Vector2(299.,222.),Vector2(208.,51.),"Reset keys","undo",FOAM,TARMAC,26)
    text_at("Select a key to change it. Gamepad controls are fixed.",p+Vector2(-194.,222.),24,UMBER,.5,699.,true)

func _help() -> void:
    var page:int=host.lesson
    var thumbs:bool=host.touch() and not host.is_pad()
    var controls:="Steering and pedals" if thumbs else "Keyboard and gamepad"
    shade(.64)
    section("Driving school",[controls,"Cargo, stars and tips","Boost, trucks and new districts"][page])
    back()
    board(Rect2(home-Vector2(587.,269.),Vector2(1174.,547.)),26.,FOAM)
    var p:=home+_leaf(page,3)*14.
    if page==0 and not thumbs:
        var keys:=Controls.keys()
        for n in keys.size():
            var key:String=keys[n]
            var at:=p+Vector2(-537.+floori(n/6.)*562.,-164.+70.*(n%6))
            text_at(Controls[key],at,26,TARMAC,.0,204.)
            pill(at+Vector2(288.,.0),Vector2(138.,49.),14.,BISCUIT)
            text_at(host.key_name(key,true),at+Vector2(288.,.0),24,TARMAC,.5,125.)
            text_at(host.bindings.PAD[key],at+Vector2(445.,.0),22,UMBER,.5,142.,true)
        for i in 2:
            text_at("Keyboard   /   Controller",p+Vector2(-174.+i*562.,-223.),22,UMBER,.5,340.,true)
    else:
        for k in 3:
            var row:=(page-1)*3+k
            var item:Array=THUMBS[k] if page==0 else COURSE_NOTES[row]
            var at:=p+Vector2(-451.,-165.+167.*k)
            if page==0:_practice(k,at)
            else:_lesson_art(row,at)
            text_at(item[0],at+Vector2(150.,-48.),32,TARMAC,.0,785.)
            paragraph(item[1],at+Vector2(150.,-5.),842.,25,UMBER,0.,1.16,true)
    page_controls(home+Vector2(.0,344.),269.,page,3,"lesson")
    chip("settings",home+Vector2(-424.,344.),Vector2(259.,64.),"Options","config",FOAM,TARMAC,27)
    chip("apply",home+Vector2(424.,344.),Vector2(259.,64.),"Got it","check",BUTTER,TARMAC,29)

func _practice(k:int,p:Vector2) -> void:
    if k==0:
        for side in [-1.,1.]:
            var button:=p+Vector2(45.*side,0.)
            enamel(Rect2(button-Vector2(40.,42.),Vector2(80.,84.)),17.,STEEL,TARMAC,5.,3.)
            symbol("prev" if side<0. else "next",button,30.,IVORY,STEEL)
        return
    var color:=Color("147854") if k==1 else Color("ad4035")
    enamel(Rect2(p-Vector2(51.,58.),Vector2(102.,116.)),22.,color,TARMAC,5.,3.)
    turn(p-Vector2(0.,19.),-TURN if k==1 else TURN)
    print_tile(Tile.NEXT,Vector2.ZERO,30.,IVORY)
    begin_print()
    text_at(THUMBS[k][0],p+Vector2(0.,23.),24,IVORY,.5,86.)

func _lesson_art(row:int,p:Vector2) -> void:
    match row:
        0:
            pill(p-Vector2(.0,17.),Vector2(191.,76.),23.,TARMAC)
            for i in 3:
                var mark:=p+Vector2((i-1)*55.,-17.)
                print_tile(Tile.HEART if i==2 else Tile.CAKE,mark,26.)
                star(mark+Vector2(0.,64.),20.,BUTTER,TARMAC)
        1:
            var angle:=sin(tm*2.31)*.207*float(host.profile.prefs.shake)-.09
            turn(p,angle)
            stamp(210,Vector2.ZERO,Vector2(151.,128.))
            begin_print()
            var left:=angle<.0
            var mark:=p+Vector2(-76. if left else 76.,0.)
            dot(mark,23.,TARMAC)
            symbol("prev" if left else "next",mark,14.,IVORY,TARMAC)
        2:
            coin(p-Vector2(37.,17.),36.)
            coin(p+Vector2(33.,-18.),36.)
            coin(p+Vector2(.0,5.),37.)
            badge(p+Vector2(.0,51.),"x3","",88.,PINE,IVORY,24)
        3:
            dot(p,69.,TARMAC)
            dot(p,62.,BUTTER)
            symbol("flame",p-Vector2(0.,14.),28.,TARMAC,BUTTER)
            text_at("Boost",p+Vector2(.0,23.),25,TARMAC)
        4:
            stamp(1,p-Vector2(25.,.0),Vector2(158.,115.))
            stamp(46,p+Vector2(54.,7.),Vector2(97.,120.))
        5:
            stamp(1021,p-Vector2(.0,16.),Vector2(157.,117.))
            for i in 4:
                var mark:=p+Vector2(40.*i-60.,45.)
                dot(mark,17.,PINE)
                symbol("check",mark,12.,IVORY,PINE)

func _odometer(km:float) -> String:
    if host.profile.prefs.unit==1:return "%.1f mi"%(km/1.609344)
    return "%.1f km"%km

func _credits() -> void:
    shade(.57)
    var p:=home
    var flight:bool=host.profile.finished
    board(Rect2(p-Vector2(409.,323.),Vector2(818.,612.)),28.,PAGE)
    ribbon(p-Vector2(0.,311.),489.,"Don’t Drop It!",RED,42)
    text_at("All the way to the stars" if flight else "The valley delivery service",p-Vector2(0.,237.),37,COCOA)
    stamp(1317 if flight else 1,p-Vector2(197.,81.),Vector2(304.,231.))
    var profile:Profile=host.profile
    var totals:=[["Jobs finished",str(profile.scores.size())+" / 248"],["Career stars",str(profile.stars())+" / 168"],
        ["Distance",_odometer(profile.km)],["Best chain",str(profile.best_chain)],["Keepsakes",str(profile.prizes.size())+" / 65"]]
    for k in totals.size():
        var at:=p+Vector2(0.,-166.+44.*k)
        text_at(totals[k][0],at,22,UMBER,.0,180.,true)
        text_at(totals[k][1],at+Vector2(327.,0.),25,COCOA,1.,131.)
    dash(p+Vector2(-346.,88.),p+Vector2(346.,88.),NUT,2.1,7.)
    text_at("Sazeri02   •   Made with Godot and Blender",p+Vector2(0.,121.),26,TARMAC)
    text_at("Londrina Solid and Grandstander   /   SIL Open Font License",p+Vector2(0.,158.),22,UMBER,.5,715.,true)
    text_at("Listen to the score",p+Vector2(0.,192.),22,UMBER,.5,640.,true)
    var track:=host.mix.song as StringName
    var track_title:String=SENSE.SONGS.get(track,"First Light")
    round_button("song-1",p+Vector2(-261.,230.),"prev","Previous track",30.)
    round_button("song+1",p+Vector2(261.,230.),"next","Next track",30.)
    badge(p+Vector2(.0,230.),track_title,"musical",373.,PINE,IVORY,24)
    chip("licenses",p+Vector2(-195.,349.),Vector2(296.,64.),"Licences","list",FOAM,COCOA,23)
    chip("back",p+Vector2(195.,349.),Vector2(296.,64.),"Back","back",YOLK,COCOA,24)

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
    box.position+=_leaf(page,pages.size())*14.
    text_at(pages[page][0],p-Vector2(.0,265.),29,COCOA,.5,1021.)
    var lines:PackedStringArray=pages[page][1]
    var i:=0
    for glyphs in lines:
        text_at(glyphs,box.position+Vector2(42.,95.+24.*i),18,COCOA,0.,1039.,true)
        i+=1
    page_controls(p+Vector2(.0,349.),274.,page,pages.size(),"license")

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
