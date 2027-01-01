## Seven notes tucked behind seven wind-up toys.
extends "res://ui/receipt.gd"
const Theatre:=preload("res://play/theatre.gd")
const NOTES:=[
    ["The Honey Wheel","Ada, ride operator",[
        "The newlyweds are still up there.",
        "They paid for one turn in the",
        "blue cup. Then she put her head",
        "on his shoulder and fell asleep.",
        "I’ve let them have another six."
    ]],
    ["The late cuckoo","Kip, clock maker",[
        "The bird was thirteen minutes",
        "late again. Found him asleep",
        "with one foot on the bell.",
        "I’ve taken the hands off the",
        "clock till we sort this out."
    ]],
    ["Three silver fish","Pia, sail loft",[
        "These were Dad’s best shirts.",
        "He’d say I’d spoiled them, but",
        "I know him. He’d sit out on",
        "the sea wall all afternoon to",
        "watch those cuffs swim."
    ]],
    ["The hat trick","Mo, magician’s assistant",[
        "Please send a bigger hat.",
        "The rabbit had babies last",
        "night. I counted five before",
        "she pulled the lining back",
        "over them."
    ]],
    ["The barrel band","Sol, night shift",[
        "Every time he hits that drum",
        "the quail lays an egg.",
        "If you’re passing tomorrow,",
        "bring a bit of bread. I’ll have",
        "breakfast on the shovel."
    ]],
    ["The last show","Kit, projection room",[
        "We ran out of film halfway",
        "through the chase. Everybody",
        "went outside to watch the cat.",
        "You should’ve heard the boos",
        "when I switched the sign off."
    ]],
    ["The little orbit","June, observatory",[
        "My brother went round the sun",
        "today. Twice. He waved at me",
        "both times.",
        "He’s promised to swap places",
        "after tea."
    ]]
]
var theatre:Theatre

func _put_away()->void:
    if theatre:
        theatre.queue_free()
        theatre=null

func _take_out()->void:
    theatre=Theatre.new()
    add_child(theatre)
    theatre.install(int(host.profile.prefs.graphics),float(host.profile.prefs.shake))
    theatre.show_letter(host.letter_id,host.profile.has_letter(host.letter_id))

# Hand-cut slots and diagonal airmail tape. The cancellation stripes cross
# the stamp and the paper, so the date ring stays with the open letter.
func _tape(p:Vector2,n:int,size:float)->void:
    for i in n:
        var a:=p+Vector2(size*i,.0)
        poly(PackedVector2Array([a,a+Vector2(size*.53,0.),a+Vector2(size*.77,-11.),a+Vector2(size*.24,-11.)]),RED if i%2 else SEA)

func _cancel(p:Vector2,id:int)->void:
    var ink:=trim(INK,.69)
    turn(p,-.147)
    for i in 4:
        var path:=PackedVector2Array()
        for j in 32:path.append(Vector2(45.+3.5*j,12.*(i-1.5)+4.*sin(.32*j)))
        draw_polyline(path,ink,2.7,true)
    arc(Vector2.ZERO,47.,.0,PI*1.98,ink,3.6)
    arc(Vector2.ZERO,40.,.09,PI*1.93,ink,1.8)
    text_at("POST",Vector2(.0,-12.),22,ink,.5,72.)
    line(Vector2(-31.,1.),Vector2(31.,1.),ink,2.)
    text_at("%02d"%[id+1],Vector2(.0,16.),22,ink)
    begin_print()

func _page(p:Vector2,id:int,opened:bool)->void:
    var r:=Rect2(-328.,-271.,656.,542.)
    var dye:Color=Theatre.DYES[id]
    var region:=str(Board.REGIONS[id])
    var heading:=region if not opened else str(NOTES[id][0])
    turn(p,.037)
    shadow(r,4.)
    felt(r,5.,Color("d5af7b"))
    begin_print()
    shadow(Rect2(p+r.position,r.size),5.)
    felt(Rect2(p+r.position,r.size),5.,Color("fff2d6"))
    _tape(p+Vector2(-314.,-247.),21,30.)
    _tape(p+Vector2(-314.,254.),21,30.)
    var start:=p+Vector2(-283.,-171.)
    text_at(heading,start,52,INK,.0,364.)
    text_at(region if opened else "Letter %d"%[id+1],start+Vector2(.0,47.),27,dye,.0,346.,true)
    if opened:
        turn(p+Vector2(249.,-169.),.092,.86)
        district_ink(id)
        begin_print()
        _cancel(p+Vector2(132.,-156.),id)
    else:
        dot(p+Vector2(236.,-161.),49.,dye)
        symbol("mail",p+Vector2(236.,-161.),29.,IVORY,dye)
    draw_rect(Rect2(p+Vector2(-321.,55.),Vector2(644.,5.)),Color("f1d7af"))
    for row in 6:
        var y:=p.y-49.+row*45.
        line(Vector2(p.x-295.,y),Vector2(p.x+288.,y),Color("dcc7ac"),1.45)
    var lines:Array=NOTES[id][2] if opened else [
        "Find Nell on a delivery in",
        region+". When she flies",
        "alongside, ease off both",
        "pedals and let the truck roll.",
        "Get your cargo home to keep",
        "her letter and the toy inside."
    ]
    for i in lines.size():
        text_at(lines[i],p+Vector2(-284.,-69.+45.*i),30,INK,.0,570.,true)
    if opened:
        var signature:=str(NOTES[id][1])
        turn(p+Vector2(271.,191.),-.068)
        text_at(signature,Vector2.ZERO,34,dye,1.,407.)
        var length:=minf(398.,measure(signature,34))
        line(Vector2(-length-11.,27.),Vector2(9.,19.),trim(dye,.72),3.,true)
        begin_print()
    else:
        text_at("Still on the wing",p+Vector2(267.,196.),32,dye,1.,407.)

func _letters()->void:
    if not theatre:return
    var id:=theatre.district
    var dye:Color=Theatre.DYES[id]
    var origin:=home-Vector2(0.,51.)
    var stage:=origin-Vector2(334.,13.)
    var opened:=theatre.opened
    felt(whole().grow(4.),3.,Color("193e45"))
    fade(true,.48,.37)
    fade(false,.34,.46)
    var light:=dye.lerp(Color("dbc486"),.23)
    var r:=268.
    draw_circle(stage,r+9.,Color("162f39"))
    draw_circle(stage,r+5.,Color("c18f50"))
    draw_circle(stage,r+1.,Color("142236"))
    draw_circle(stage,r-5.,light.darkened(.42))
    for i in 28:
        var a:=TAU*i/28.
        poly(PackedVector2Array([stage,stage+Vector2.from_angle(a)*(r-6.),stage+Vector2.from_angle(a+.111)*(r-6.)]),trim(light,.27))
    for i in 48:
        var a:=TAU*i/48.
        dot(stage+Vector2.from_angle(a)*(r-17.),4.3,Color("ffdd93"))
    var show:=Rect2(stage-Vector2.ONE*290.,Vector2.ONE*580.)
    draw_texture_rect(theatre.get_texture(),show,false)
    var twist:="Wind the key" if opened else "Call Nell"
    var lit:=register("wind",Rect2(show.position+Vector2(-35.,40.),Vector2(621.,550.)))
    var control:=stage+Vector2(-214.,256.)
    # Tie the invitation to the left of the key. The knob itself can turn.
    var hole:=control+Vector2(99.,.0)
    var knob3d:=theatre.handle.global_position
    var key:=show.position+theatre.camera.unproject_position(knob3d)*show.size/Vector2(theatre.size)
    var thread:=PackedVector2Array()
    for i in 13:
        var u:=float(i)/12.
        thread.append(hole.lerp(key,u)+Vector2.DOWN*18.*sin(u*PI))
    draw_polyline(thread,TARMAC,6.,true)
    draw_polyline(thread,BISCUIT,3.,true)
    turn(control,-.066+.084*theatre.push*theatre.motion)
    var tag:=PackedVector2Array([Vector2(-105.,-33.),Vector2(87.,-33.),Vector2(119.,-7.),
        Vector2(119.,7.),Vector2(87.,33.),Vector2(-105.,33.)])
    poly(tag,BUTTER if lit else FOAM)
    tag.append(tag[0])
    draw_polyline(tag,TARMAC,5.,true)
    dot(Vector2(96.,.0),9.,GOLD)
    dot(Vector2(96.,.0),6.,INK)
    text_at(twist,Vector2(-8.,.0),28,INK,.5,174.)
    begin_print()
    var bow:=1.-smoothstep(.0,.4,theatre.age)
    _page(origin+Vector2(303.,-1.+bow*18.*theatre.motion),id,opened)
    back()
    var total:=0
    for zone in 7:
        if host.profile.has_letter(zone):total+=1
    text_at("Nell’s post",Vector2(mid-286.,cy-365.),43,IVORY)
    if host.profile.all_letters():
        text_at("7 of 7   •   Nell can join your photos",Vector2(mid+616.,cy-364.),29,BUTTER,1.,577.,true)
    else:
        text_at("%d of 7 letters"%total,Vector2(mid+616.,cy-364.),30,IVORY,1.,265.,true)
    var drawer:=Vector2(mid,cy+324.)
    var rack:=Rect2(drawer-Vector2(579.,68.),Vector2(1158.,136.))
    soft(rack.grow(4.),12.,Color("102631"))
    felt(rack,10.,Color("8c472f"))
    soft(rack.grow(-11.),5.,Color("442530"))
    for i in 7:
        var p:=drawer+Vector2((i-3.)*157.,.0)
        var is_open:bool=host.profile.has_letter(i)
        var target:=Rect2(p-Vector2(72.,62.),Vector2(144.,124.))
        var focus_slot:=register("show_letter."+str(i),target,Board.REGIONS[i])
        if i==id or focus_slot:
            p.y-=11.
            soft(Rect2(p-Vector2(71.,64.),Vector2(142.,128.)),8.,BUTTER if i==id else FOAM)
        turn(p,.047*cos(i*4.1))
        var face:Color=Theatre.DYES[i]
        var sleeve:=Rect2(-64.,-54.,128.,108.)
        soft(sleeve,4.,PAGE if is_open else Color("c2a689"))
        if not is_open:
            line(Vector2(-61.,-53.),Vector2(.0,.0),UMBER,2.)
            line(Vector2(61.,-53.),Vector2(.0,.0),UMBER,2.)
            dot(Vector2.ZERO,25.,face)
            text_at("%d"%(i+1),Vector2.ZERO,27,IVORY)
        else:
            begin_print()
            turn(p,.047*cos(i*4.1),.79)
            district_ink(i)
        begin_print()
