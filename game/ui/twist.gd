## Handmade jobs: three things to keep, one tip to beat, one button to go again.
extends "res://ui/signals.gd"
const Rules:=preload("res://play/twist.gd")
const BRIEF_TIME:=1.75
const GOAL_TIME:=2.6
const LAUNCH_DISTANCE:=10.
## What the three things look like. Drawn, so they read at thumb size.
var lost_time:=9.
var tip_note:=""
var tip_time:=.0
var tip_shown:=.0
var coin_time:=.0
var blaze:=.0
var charge_age:=9.
var brief_time:=.0
var clear_road:=.0
var next_goals:Array[String]=[]
var goal_note:=""
var goal_time:=9.
var rank_time:=9.
var rank_bonus:=0
var lap_time:=9.
var note_text:=""
var note_safe:=true
var note_time:=9.

func _rules() -> Rules:
    var j:Journey=host.journey
    return j.d.twist if j and j.d else null

func new_sheet(key:String,primary:="") -> void:
    if key=="packing":_clear_run()
    super(key,primary)

func _clear_run() -> void:
    tip_shown=.0
    tip_time=.0
    signal_time=.0
    incident=.0
    camera_time=.0
    stamp_time=.0
    coin_time=.0
    blaze=.0
    note_time=9.
    lost_time=9.
    charge_age=9.
    brief_time=.0
    clear_road=.0
    next_goals.clear()
    goal_time=9.
    lap_time=9.

func delivery_notice(what:String,details) -> void:
    if not _rules():
        super(what,details)
        return
    match what:
        "lose":
            lost_time=.0
            incident=.396
            say(details[1],RUST,2.1)
            if details[3]>0:_note("Lost %d in tips"%details[3],false)
        "tip":
            tip_note=details[1]
            tip_time=1.5
        "coin":coin_time=.16
        "bank":
            _note("Banked  +%d"%details[0],true)
            coin_time=.22
        "lost_flake":_note("Bump!   −1 snowflake",false)
        "bust":_note("Lost combo   -%d"%details,false)
        "regain":coin_time=.16
        "lap":lap_time=.0
        "charged":charge_age=.0
        "boost":
            blaze=1.
            tip_time=.0
        # The combo already calls out saves and catches. Retire any old
        # instruction instead of repeating the score beside the wheel.
        "saved","catch","leap":signal_time=.0
        "served":
            signal_time=.0
        "saucer":
            signal_time=.0
        "passed":
            if _rules().kind=="relay":say("Cart left empty",RUST,1.25)
            elif _rules().kind in Duties.CALLS:say("Missed one",RUST,1.25)
        "goose":say("HONK" if _rules().d.job.pest==1029 else "Here comes the %s!"%_rules().d.job.pest_name,RUST,1.6)
        "shoo":say("That did it",PINE,1.3)
        "calm":say("All quiet",PINE,1.2)
        "greeting":
            var t:=_rules()
            if not t.rush and (not host.touch() or t.kind=="eggs"):
                say("Crew tip  +%d"%int(details),PINE,1.6)
        "collision","edge","gate":incident=.3
        "failure":incident=.46
        "stamp":stamp_time=.39
        "rescue":_clear_run()

func _note(words:String,safe:bool) -> void:
    note_text=words
    note_safe=safe
    note_time=.0

## One of the three goals was just finished.
func goal(words:String) -> void:
    if goal_time<GOAL_TIME:
        next_goals.append(words)
        return
    goal_note=words
    goal_time=.0

func gauges(dt:float) -> void:
    super(dt)
    if view in ["paid","crash"]:rank_time+=dt
    if view!="drive":return
    lap_time+=dt
    charge_age+=dt
    lost_time+=dt
    note_time+=dt
    tip_time=maxf(.0,tip_time-dt)
    coin_time=maxf(.0,coin_time-dt)
    blaze=maxf(.0,blaze-dt*.8)
    var t:=_rules()
    if not t:return
    _start_briefing(t.d,t,dt)
    # Give a catch, a closed crossing or a lost piece the driver's full
    # attention. Leave a beat before restoring the clock and queued goals.
    if t.danger()>.0 or t.leap or t.d.hint.get("wait",.0)>.0 or t.d.load_state.shiver>.0 or lost_time<.7:
        clear_road=.42
    else:clear_road=maxf(.0,clear_road-dt)
    tip_shown=lerpf(tip_shown,t.tip,1.-exp(-9.*dt))
    # A mission can finish under another notice. Give each earned goal
    # its own turn on screen, including after a trip to the camera.
    if goal_time>=GOAL_TIME or host.ui.toast or brief_time<BRIEF_TIME or clear_road>.0:return
    if _mail_due(host.journey):return
    goal_time+=dt
    if goal_time>=GOAL_TIME and next_goals:
        goal_note=next_goals.pop_front()
        goal_time=.0

## A missing piece is a dark socket and a strike, so a drop is legible
## even on a bright road or when colour cues aren't useful.
const LOAD_MARKS:={"strap":Tile.STRAP,"fish":Tile.FISH,"ice":Tile.ICE,"fuse":Tile.FUSE}

func _thing(kind:String,index:int,p:Vector2,r:float,have:bool) -> void:
    var job:Dictionary=host.journey.job
    if not have:
        dot(p,r*.81,Color("405365"))
        line(p+Vector2(-.34,.34)*r,p+Vector2(.34,-.34)*r,Color("a8b8c6"),4.2,true)
    elif kind in WORK_INK:job_pin(kind,p,r)
    elif kind=="cake":
        print_tile(Tile.HEART if index==2 else Tile.CAKE,p,r)
    elif kind=="eggs" and job.cargo==264:print_tile(Tile.EGG,p,r)
    elif kind=="glass" and job.cargo==263:print_tile(Tile.MILK,p,r)
    elif kind=="piano" and job.cargo==230:symbol("musical",p,r,IVORY)
    elif kind=="bear" and job.cargo==1021:text_at("Z",p,roundi(r*(1.2+.18*index)),SKY)
    elif LOAD_MARKS.has(kind):print_tile(LOAD_MARKS[kind],p,r)
    else:stamp(job.cargo,p,Vector2.ONE*r*2.65,Color.WHITE,false)

func _things(t:Rules,p:Vector2,r:float,step:float,kept:int) -> void:
    for i in Rules.FULL:
        var at:=p+Vector2(step*i,0.)
        if i==kept and lost_time<.7:
            at.x+=sin(lost_time*44.)*7.*(1.-lost_time/.7)*float(host.profile.prefs.shake)
        _thing(t.kind,i,at,r,i<kept)

func _driving() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var j:Journey=host.journey
    var d:=j.d
    var fear:=t.danger()
    if incident>.0:
        fade(true,.24,incident*.47)
        fade(false,.21,incident*.66)
    if fear>.0:
        var edge:=fear*(.33+.13*sin(age*8.))*float(host.profile.prefs.shake)
        fade(false,.24,edge)
    _instruction(t)
    _load_gauge(t,d,fear)
    _pile(t)
    _road_line(d,t)
    _speedometer(d,t.boost>.0)
    _dash_switch("view",Vector2(w-176.,57.),"eye","Change view")
    _dash_switch("pause",Vector2(w-60.,57.),"pause","Pause")
    _wild_shot(j,d)
    if camera_time>.0:
        var label:String=["Chase camera","High camera","Cargo camera"][j.camera.mode]
        badge(Vector2(w-155.,133.),label,"eye",245.,TARMAC,IVORY,25)
    if host.touch():_pads(t)
    _booster(t)
    _nudge(d,t)
    # Training and save notices get the same space as the job prompt.
    if host.ui.toast:return
    if _mail_due(j):return
    if clear_road>.0:return
    if brief_time<BRIEF_TIME:_briefing(t,brief_time)
    elif goal_time<GOAL_TIME:_goal_card()
    elif t.rush:_laps(t)
    elif j.rival_progress>=.0 and is_finite(j.split) and d.time>2.:
        var ahead:=j.split<=.0
        var gap:="%.1f s %s"%[absf(j.split),"ahead" if ahead else "behind"]
        var even:=absf(j.split)<.05
        if even:gap="Dead even"
        badge(Vector2(mid,126.),gap,"clock",216.,STEEL if even else (PINE if ahead else RUST),IVORY,24)

# Brass rim, painted steel and black rubber throughout the cab.
const METAL:=Color("da9a56")
const LIP:=Color("ffe2a3")
const SHAFT:=Color("0d2030")
const PANEL:=Color("183443")

func _dial_case(box:Rect2,face:=PANEL,warning:=false)->void:
    var edge:=Color("f46242") if warning else METAL
    soft(box.grow(3.),16.,SHAFT)
    soft(box,13.,edge)
    soft(box.grow(-3.),10.,face)
    var inset:=box.position+Vector2(13.,1.5)
    line(inset,inset+Vector2(box.size.x-26.,.0),LIP,2.)

func _dash_switch(tag:String,p:Vector2,icon:String,tip:String)->void:
    var active:=register(tag,Rect2(p-Vector2.ONE*41.,Vector2.ONE*82.),tip)
    draw_circle(p,39.,SHAFT)
    draw_circle(p,36.,METAL)
    draw_circle(p,32.,SHAFT)
    p.y+=2. if down==tag else -2.
    var face:=BUTTER if active else FOAM
    draw_circle(p,29.,face)
    arc(p,27.,PI,TAU,IVORY,2.)
    symbol(icon,p,19.,SHAFT,face)

func _load_gauge(t:Rules,d:Drive,fear:float) -> void:
    var cargo:=Rect2(24.,22.,187.,70.)
    var used:=-1.
    match t.kind:
        "bear":used=d.load_state.heat
        "ice":used=fposmod(t.melt*Rules.FULL,1.)
        "fuse":used=minf(t.melt,1.)
    _dial_case(cargo,PANEL,lost_time<.7 or fear>.0)
    if t.errand:_instrument(t,cargo.get_center())
    else:_things(t,Vector2(61.,57. if used<.0 else 50.),23. if used<.0 else 19.,56.,t.left)
    if used>=.0:
        var space:=Rect2(44.,75.,147.,8.)
        soft(space,4.,STEEL)
        space.size.x*=clampf(1.-used,.0,1.)
        soft(space,4.,SKY if used<.6 else FLAME)
    var purse:=Rect2(223.,22.,154.,70.)
    var motion:=1.+float(host.profile.prefs.shake)*coin_time
    _dial_case(purse)
    coin(Vector2(257.,57.),24.*motion)
    text_at(number(roundi(tip_shown)),Vector2(324.,56.),35,BUTTER if coin_time>.0 else IVORY,.5,86.)

# Reserve the skyline for the road. While Nell flies, the route gauge
# carries her envelope and the distance to the finish in the same row.
func _mail_due(j:Journey)->bool:
    if not j or not j.courier:return false
    var f:=j.courier
    return f.flying() and f.elapsed>=.31 and (f.released<.0 or f.caught)

func _mail_caption(j:Journey,t:Rules)->String:
    var f:=j.courier
    if f.caught:return "Letter aboard!"
    # A closed crossing or an airborne fish can demand the opposite
    # pedal. Keep the countdown but drop the optional instruction.
    if j.d.hint.get("wait",.0)>.0 or t.leap:return "Nell’s mail"
    if j.d.v<=1.:return "Keep rolling"
    if f.braking:return "Ease off the brake"
    if f.together>.125:return "Keep coasting"
    return "Let go for mail" if host.touch() else "Coast for mail"

func _flying_post(j:Journey,t:Rules,p:Vector2)->void:
    var f:=j.courier
    var label:=_mail_caption(j,t)
    var paper:=Rect2(p-Vector2(171.,34.),Vector2(342.,68.))
    soft(paper.grow(4.),11.,TARMAC)
    soft(paper,8.,FOAM)
    var left:=minf((f.DEADLINE-f.elapsed)/(f.DEADLINE-.31),
            (f.station-j.d.s-f.EXIT)/(f.APPROACH-f.EXIT))
    for i in 12:
        var a:=paper.position+Vector2(8.+i*28.,7.)
        var dye:=RED if i%2 else BLUE
        if not f.caught and i>=ceili(12.*left):dye=BISCUIT
        line(a,a+Vector2(14.,.0),dye,6.)
    symbol("mail",p-Vector2(140.,.0),19.,SEA if f.caught else INK)
    text_at(label,p+Vector2(22.,.0),30,PINE if f.caught else INK,.5,274.)
    var amount:=clampf(f.together/f.HOLD,.0,1.)
    var a:=paper.position+Vector2(9.,59.)
    line(a,a+Vector2(324.,.0),BISCUIT,7.)
    if amount>.0:line(a,a+Vector2(324.*amount,.0),PINE,8.)

func _speedometer(d:Drive,boosting:bool) -> void:
    var mph:bool=host.profile.prefs.unit==1
    var speed:=roundi(absf(d.v)*(2.23694 if mph else 3.6))
    var p:=Vector2(w-303.,57.)
    var face:=Color("ffd447") if boosting else FOAM
    var bottom:=p+Vector2(.0,19.)
    _dial_case(Rect2(p-Vector2(79.,38.),Vector2(158.,76.)),face)
    var roll:=clampf(absf(d.v)*3.6/95.,.0,1.)
    for n in 13:
        var u:=float(n)/12.
        var q:=Vector2(p.x-60.+u*120.,p.y-25.+11.*pow(2.*u-1.,2.))
        var len0:=9. if n%3==0 else 5.
        line(q,q+Vector2((.5-u)*len0*.73,len0),RED if n>9 else SHAFT,3.)
    if d.job.twist in ["relay","stars"]:
        var work:=d.twist.errand
        var cart:=work.next()
        var sky:=work.rule=="stars" and work.good<work.due
        if sky or cart and work.gap()<35.:
            var target:float=(work.sight() if sky else cart.speed)*3.6/95.
            var margin:float=(work.aperture() if sky else work.margin())*3.6/95.
            var aligned:=absf(roll-target)<=margin
            var paint:=PINE if aligned else Color("bf7521")
            for i in 8:
                var u:=target+margin*(.25*i-1.)
                var a:=Vector2(p.x-60.+u*120.,p.y-25.+11.*pow(2.*u-1.,2.))
                var b:=u+margin*.25
                line(a,Vector2(p.x-60.+b*120.,p.y-25.+11.*pow(2.*b-1.,2.)),paint,10.,true)
    var pointer:=Vector2(p.x-60.+roll*120.,p.y-28.+11.*pow(2.*roll-1.,2.))
    poly(PackedVector2Array([pointer+Vector2(-6.,.0),pointer+Vector2(6.,.0),pointer+Vector2(.0,13.)]),RED)
    var unit:="mph" if mph else "km/h"
    var offset:=(measure(str(speed),34)-measure(unit,22))*.5
    text_at(str(speed),bottom+Vector2(offset-3.,-9.),34,SHAFT,1.,68.)
    text_at(unit,bottom+Vector2(offset+3.,-5.),22,SHAFT,.0,60.)

## The first row is money already in the tip. This row is a live combo
## until a bank or spill. A score never crosses the road sightline.
func _pile(t:Rules) -> void:
    var zone:=Rect2(24.,103.,353.,56.)
    if note_time<1.5 and (note_time<.6 or not note_safe or not t.chain):
        var u:=1.-smoothstep(1.22,1.5,note_time)
        var p:=zone.get_center()-Vector2(15.*(1.-u)*float(host.profile.prefs.shake),0.)
        soft(Rect2(p-zone.size*.5,zone.size),8.,trim(PINE if note_safe else RUST,u))
        text_at(note_text,p,27,trim(IVORY,u),.5,zone.size.x-25.)
        if note_safe and note_time<.5 and host.profile.prefs.shake>.0:
            var flight:=smoothstep(.0,.5,note_time)
            var at:=Vector2(339.,130.).lerp(Vector2(257.,57.),flight)
            at.x+=42.*sin(flight*PI)
            coin(at,lerpf(14.,24.,flight))
        return
    if t.chain<1 or t.worth()<1:return
    var width:=zone.size.x-24.
    var tint:=BUTTER if t.chain<Rules.TOP else Color("ff9249")
    var pop:=smoothstep(1.18,1.5,tip_time)*float(host.profile.prefs.shake)
    soft(zone,8.,PANEL)
    var p:=zone.position+Vector2(.0,23.)
    text_at("x%d"%t.chain,p+Vector2(37.,0.),roundi(29.+6.*pop),tint,.5,54.)
    text_at(tip_note if tip_time>.0 else "Combo",p+Vector2(151.,0.),26,IVORY,.5,159.)
    text_at("+%s"%number(t.worth()),p+Vector2(337.,0.),29,BUTTER,1.,102.)
    var strip:=Rect2(zone.position+Vector2(12.,44.),Vector2(width,6.))
    soft(strip,3.,STEEL)
    strip.size.x*=clampf(t.chain_left/Rules.CHAIN_TIME,.0,1.)
    soft(strip,3.,tint)

func _little_truck(p:Vector2)->void:
    var wheel:=Vector2(12.,13.)
    soft(Rect2(p-Vector2(23.,7.),Vector2(44.,18.)),4.,GOLD)
    soft(Rect2(p-Vector2(22.,11.),Vector2(24.,17.)),2.,BUTTER)
    soft(Rect2(p+Vector2(3.,-17.),Vector2(15.,26.)),4.,BUTTER)
    soft(Rect2(p+Vector2(6.,-14.),Vector2(11.,11.)),1.,SKY)
    draw_rect(Rect2(p+Vector2(18.,1.),Vector2(5.,5.)),IVORY)
    for i in 2:
        var at:=p+Vector2(wheel.x*(1. if i else -1.),wheel.y)
        draw_circle(at,7.,SHAFT)
        draw_circle(at,3.7,IVORY)

## A gold truck travels the whole route. A blue marker is the best saved
## drive at this time. In its absence, a pennant marks the furthest retry.
func _road_line(d:Drive,t:Rules) -> void:
    var j:Journey=host.journey
    var width:=clampf(w-816.,468.,572.)
    var face:=Rect2(mid-width*.5,26.,width,62.)
    var a:=Vector2(face.position.x+33.,57.)
    var b:=Vector2(face.end.x-157.,57.)
    _dial_case(face)
    if t.kind=="coil" and t.errand.in_use():
        _coil_dial(t.errand,a,b)
    elif instruction and t.kind=="crane" and t.errand.motor.gap(t.errand)<=Duties.Slew.LEAD:
        _arm_dial(t.errand,a,b)
    elif instruction and t.kind=="sling" and t.errand.lunch.armed:
        _spring_dial(t.errand.lunch,a,b)
    elif instruction and t.kind=="colt":
        _pony_pace(t.errand,a,b)
    elif instruction:
        _signal_strip((a+b)*.5,b.x-a.x+35.)
    elif _mail_due(j) and not host.ui.toast:
        _flying_post(j,t,Vector2(mid-76.,57.))
    else:
        _road_progress(j,d,t,face,a,b)
    print_tile(Tile.FLAG,b+Vector2(39.,0.),18.,IVORY)
    var distance:=ceili(maxf(.0,d.route.finish-d.s))
    text_at("%d m"%distance,Vector2(face.end.x-57.,56.),28,IVORY,.5,80.)

# Actual following distance on top. The strip beneath fills for each shoe.
# Leave the moving marker visible when the driver turns off hints.
func _pony_pace(q:Duties,a:Vector2,b:Vector2)->void:
    var f:=q.foal
    var radius:=minf(166.,(b.x-a.x)*.59)
    var start:=a-Vector2(16.,5.)
    var tip:=start+Vector2(radius,.0)
    var half:=radius*f.buffer/(f.WATCH*2.)
    var middle:=(start+tip)*.5
    line(start,tip,RUST,19.,true)
    line(middle-Vector2(half,.0),middle+Vector2(half,.0),Color("33cc88"),19.,true)
    var center:=start.lerp(tip,clampf(f.gap/(f.WATCH*2.),.0,1.))
    line(center-Vector2(0.,14.),center+Vector2(0.,14.),INK,13.,true)
    line(center-Vector2(0.,13.),center+Vector2(0.,13.),IVORY,7.,true)
    start.y+=24.
    tip.y+=24.
    line(start,tip,STEEL,6.,true)
    line(start,start.lerp(tip,clampf(q.progress,.0,1.)),BUTTER,6.,true)
    var room:=b.x-tip.x+7.
    text_at(instruction,Vector2(b.x+15.-room*.5,a.y),27,BUTTER if go_ahead else IVORY,.5,room)

func _polarity_mark(p:Vector2,r:float,plus:bool,stroke:Color)->void:
    var color:=Duties.Polarity.RED if plus else Duties.Polarity.AQUA
    dot(p,r,stroke)
    dot(p,r-2.7,color)
    symbol("plus" if plus else "minus",p,r*.796,IVORY,color)

func _coil_dial(q:Duties,a:Vector2,b:Vector2)->void:
    # Current charge, then a pair of rails with the incoming signs.
    var field:=q.field
    var pos:=a+Vector2(3.,.0)
    var cur:=field.value()
    var active:=not field.switching() and not q.cue()
    _polarity_mark(pos,23.,cur>.0,BUTTER if active else IVORY)
    if field.switching():
        arc(pos,25.,-PI*.5,TAU*field.elapsed/field.duration-PI*.5,BUTTER,4.)
    var label:=instruction if instruction else ("Set" if active else "Flip")
    text_at(label,pos+Vector2(86.,.0),28,BUTTER if q.cue() else IVORY,.5,102.)
    var start:=a+Vector2(165.,.0)
    line(start+Vector2(-15.,-13.),start,IVORY,5.,true)
    line(start+Vector2(-15.,13.),start,IVORY,5.,true)
    var origin:=start+Vector2(32.,.0)
    var reach:=minf(98.,b.x+7.-origin.x)
    for i in mini(3,q.stops.size()-q.index):
        var next_sign:=q.stops[q.index+i]
        var here:=origin+Vector2(.5*i*reach,.0)
        var r:=24. if not i else (16. if i==1 else 12.)
        _polarity_mark(here,r,next_sign.side>.0,BUTTER if not i and active else (IVORY if not i else STEEL))

func _arm_dial(q:Duties,a:Vector2,b:Vector2)->void:
    var left:=a-Vector2(14.,.0)
    var reach:=b-Vector2(139.,.0)
    var side:float=q.next().side
    var zone:=left.lerp(reach,.5+.5*q.motor.needed*side)
    var tip:=left.lerp(reach,.5+.5*q.motor.arm)
    line(left,reach,STEEL,21.,true)
    line(zone,reach if side>.0 else left,Color("31d498"),21.,true)
    line(tip-Vector2(0.,17.),tip+Vector2(0.,17.),INK,14.,true)
    line(tip-Vector2(0.,16.),tip+Vector2(0.,16.),BUTTER if q.motor.locked else IVORY,8.,true)
    text_at(instruction,b-Vector2(55.,1.),27,BUTTER if go_ahead else IVORY,.5,131.)

func _spring_dial(cat:Duties.Lunch,a:Vector2,b:Vector2)->void:
    var left:=a-Vector2(14.,.0)
    var right:=b-Vector2(98.,.0)
    var length:=right.x-left.x
    line(left,right,STEEL,24.,true)
    var begin:=clampf((cat.target-cat.radius)/cat.START,.0,1.)
    var end:=clampf((cat.target+cat.radius)/cat.START,.0,1.)
    if begin<end:
        line(left+Vector2(length*begin,.0),left+Vector2(length*end,.0),Color("22cb77"),24.,true)
    var pointer:=left.lerp(right,cat.reach/cat.START)
    dot(pointer,14.1,INK)
    dot(pointer,10.2,BUTTER if cat.ready() else IVORY)
    if cat.ready():soft(Rect2(b-Vector2(83.,22.),Vector2(104.,44.)),7.,PINE)
    text_at(instruction,b-Vector2(31.,.0),27,IVORY,.5,99.)

func _road_progress(j:Journey,d:Drive,t:Rules,face:Rect2,a:Vector2,b:Vector2)->void:
    for end in [face.position.x+11.,face.end.x-11.]:
        dot(Vector2(end,57.),4.,METAL)
    var u:=clampf(d.progress(),.0,1.)
    var pos:=a.lerp(b,u)
    soft(Rect2(a-Vector2(0.,6.),Vector2(b.x-a.x,12.)),6.,STEEL)
    # Centre dashes stop at the truck, leaving the travelled section solid.
    var stripe:=a.x+12.
    while stripe<b.x-9.:
        if stripe>pos.x+19.:soft(Rect2(stripe-6.,a.y-1.5,12.,3.),1.5,Color("b5c7c7"))
        stripe+=23.
    soft(Rect2(a-Vector2(0.,6.),Vector2(pos.x-a.x,12.)),6.,BUTTER)
    if t.tries>0 and j.rival_progress<.0 and not t.rush:
        var best:=clampf((t.best_s-d.route.start)/d.route.distance,.0,1.)
        var stop:=a.lerp(b,best)
        line(stop,stop-Vector2(0.,19.),IVORY,3.)
        poly(PackedVector2Array([stop-Vector2(0.,20.),stop-Vector2(-13.,14.),stop-Vector2(0.,8.)]),FLAME)
    if t.errand and t.kind!="slosh":
        for mark in t.errand.stops:
            var point:=a.lerp(b,(mark.s-d.route.start)/d.route.distance)
            dot(point,9.,PANEL)
            if mark.hit:symbol("check" if mark.success else "close",point,8.,BUTTER if mark.success else FLAME)
            else:dot(point,5.5,IVORY)
    if t.goose>-INF:
        var goose:=a.lerp(b,clampf((t.goose-d.route.start)/d.route.distance,.0,1.))
        dot(goose,9.,Color("ff6745"))
    dot(pos,23.,PANEL)
    _little_truck(pos)
    if j.rival_progress>=.0:
        var rival:=a.lerp(b,j.rival_progress)
        var nose:=rival+Vector2(18.,14.)
        var fold:=rival+Vector2(-6.,24.)
        poly(PackedVector2Array([nose,fold,rival+Vector2(-16.,14.)]),IVORY)
        poly(PackedVector2Array([nose,fold,rival+Vector2(-9.,33.)]),SKY)

func _laps(t:Rules) -> void:
    var best:int=host.profile.rush.best
    var score:="New best!" if t.laps>best else "Best %d"%best
    var text:="Drop %d    •    %s"%[t.laps+1,score]
    var live:=lap_time<1.8
    if live:text="%d delivered!   Faster!"%t.laps
    badge(Vector2(mid,126.),text,"",288.,PINE if live else TARMAC,IVORY,25)

func _goal_card() -> void:
    var motion:=float(host.profile.prefs.shake)
    var rise:=smoothstep(.0,.22,goal_time)-smoothstep(GOAL_TIME-.3,GOAL_TIME,goal_time)
    var width:=clampf(measure(goal_note,24)+176.,330.,500.)
    var p:=Vector2(mid,128.-12.*(1.-rise)*motion)
    var zone:=Rect2(p-Vector2(width*.5,25.),Vector2(width,50.))
    var tint:=Color("245847")
    soft(zone,17.,tint)
    symbol("check",p+Vector2(29.-width*.5,0.),16.,IVORY,tint)
    text_at(goal_note,p+Vector2(57.-width*.5,0.),24,IVORY,.0,width-167.)
    coin(p+Vector2(width*.5-84.,0.),16.)
    text_at("+%d"%Profile.Missions.FEE,p+Vector2(width*.5-17.,0.),25,BUTTER,1.,49.)

## A brush of either pedal starts the clock. A new driver still needs
## the destination and steering lesson when the truck finally moves.
func _start_briefing(d:Drive,t:Rules,dt:float) -> void:
    if not host.journey.started:brief_time=.0
    elif t.tries>0 or t.rush:brief_time=BRIEF_TIME
    elif d.job.key==0 and host.profile.prefs.guide and host.profile.medals(0)==0:
        # Begin the half-second fade on movement and finish it even if
        # the driver comes to a stop partway through.
        if d.distance_moved>=6.:
            brief_time=minf(BRIEF_TIME,maxf(BRIEF_TIME-.5,brief_time)+dt)
    else:brief_time=d.time

func _needs_gas(d:Drive,t:Rules) -> bool:
    if not host.journey.started:return true
    if d.job.key!=0 or t.rush or d.distance_moved>=LAUNCH_DISTANCE:return false
    if d.time<.35 or d.throttle>.05 or d.braking or absf(d.v)>.75:return false
    return host.profile.prefs.guide and host.profile.medals(0)==0

func _briefing(t:Rules,seconds:float) -> void:
    var motion:=float(host.profile.prefs.shake)
    var u:=1.-smoothstep(BRIEF_TIME-.5,BRIEF_TIME,seconds)
    var rise:=(1.-smoothstep(.0,.24,age))*motion
    var center:=Vector2(mid,142.-15.*rise)
    var title:=t.text("goal")
    var side:=maxf(_caption_width(),288. if "wild_shot" in buttons else .0)
    var room:=minf(740.,w-2.*(side+48.))
    text_at(title,center,39,trim(IVORY,u),.5,room,false,10,trim(TARMAC,u))
    if not host.profile.prefs.guide:return
    var desc:=_driving_tip(t.d.job)
    if host.journey.plane and host.profile.prefs.ghost:
        desc="Race the paper plane · "+race_time(host.journey.comparison[-1])
    var p:=center+Vector2(0.,58.)
    var width:=clampf(measure(desc,26,true)+52.,240.,room)
    pill(p,Vector2(width,51.),19.,trim(TARMAC,u))
    text_at(desc,p,26,trim(IVORY,u),.5,width-38.,true)

## New drivers get one prompt at a time. The first trip teaches steering.
## The first repeat introduces a brake tap as the bend comes into view.
func _lesson(d:Drive,t:Rules) -> String:
    if d.job.key!=0 or t.rush:return ""
    var first:bool=host.profile.medals(0)==0
    var touch:bool=host.touch() and not host.is_pad()
    if first and t.tries==0:
        if d.distance_moved<.5 or d.distance_moved>=30. or d.v<1.:return ""
        if touch:return "Drag or tap to steer"
        return "Steer with %s and %s"%[host.key_name("left"),host.key_name("right")]
    var again:bool=first and t.tries==1
    if not first and t.tries==0:again=host.profile.scores[0].get("runs",0)==1
    var along:=d.s-d.route.start
    if again and along>=11. and along<=30. and t.slide<=.0:
        return "Tap %s in a turn to slide"%host.key_name("brake")
    return ""

func _hold_pedal() -> void:
    var bob:=sin(tm*4.)*3.*float(host.profile.prefs.shake)
    var p:=Vector2(w-91.,h-278.+bob)
    var zone:=Rect2(p-Vector2(64.,25.),Vector2(128.,50.))
    soft(zone.grow(4.),22.,TARMAC)
    poly(PackedVector2Array([p+Vector2(-18.,22.),p+Vector2(18.,22.),p+Vector2(0.,42.)]),TARMAC)
    soft(zone,18.,BUTTER)
    text_at("Hold Go",p,30,TARMAC)

func _caption_width() -> float:
    if not host.profile.prefs.captions or not host.journey.audio.caption:return .0
    return clampf(measure(host.journey.audio.caption,23,true)+38.,164.,382.)

func _captions() -> void:
    var width:=_caption_width()
    if width<=.0:return
    var text:String=host.journey.audio.caption
    var y:=190. if camera_time>.0 else 135.
    if "wild_shot" in buttons:y=244.
    var pos:=Vector2(w-24.-width*.5,y)
    pill(pos,Vector2(width,44.),14.,TARMAC)
    text_at(text,pos,23,IVORY,.5,width-27.,true)

## The guide and the collision share the same wheel position. For the
## long rig, the first pair of pools can be hit from the centre lane.
## Teach the early lane change, then only intervene as the fuse heats.
func _lane_arrow(t:Rules) -> String:
    var d:Drive=t.d
    var spot:=t.next_spot()
    if not spot or t.spot_gap(spot)>26.:return ""
    var off:=t.spot_offset(spot)
    match t.kind:
        "fuse":
            if t.wide_fuse:
                if d.progress()>.22 and t.melt<.45:return ""
                if absf(off)<d.axles.z+Rules.POOL_RADIUS:return ""
            elif t.melt<.5 or absf(off)<1.2:return ""
        "glass":
            if t.milk and t.milk.next(t):
                if not t.milk.loaded(t) or absf(off)<.71:return ""
                return "right" if off>.0 else "back"
            if d.v<=Rules.GLASS_SPEED or d.airborne:return ""
            var clearance:=t.front_track()+t.hole_reach()
            if absf(off)>clearance+.12:return ""
            # Leave a margin at both the cone and the verge. A truck on
            # the outside of a hole may only fit on the inside.
            var safe:=minf(d.route.width(d.s),d.route.width(spot.s))-d.width*.48
            var side:=-signf(off) if off!=.0 else (-1. if spot.x>=.0 else 1.)
            if side*spot.x+clearance+.15>safe:
                if absf(off)>=clearance:return ""
                side=-side
            var room:=safe-side*d.x
            var drift:=(d.v*sin(d.yaw)+d.side_speed)*side
            var seconds:=t.spot_gap(spot)/d.v
            if side*spot.x+clearance+.15>safe or room<=maxf(.0,drift)*.24 or seconds<.28:
                return "down" if absf(off)<clearance else ""
            off=side
        "piano":
            if d.v<=13. or absf(off)<=d.width*.5+.4:return ""
    return "right" if off>.0 else "back"

## Crossing the fish's lane isn't enough. Aim for the point where
## it will land, leaving some room for the driver to react.
func _fish_arrow(t:Rules) -> String:
    var d:Drive=t.d
    var across:float=t.leap.x-d.x
    if absf(across)>=Rules.CATCH.x:return "right" if across>.0 else "back"
    var landing:float=d.s+d.v*(Rules.FLIGHT-t.leap.t)
    var along:float=t.leap.s-landing
    if absf(along)>Rules.CATCH.y*.75:return "up" if along>.0 else "down"
    return "check"

## Both the words and the illuminated pedal must agree. Don't coach a
## driver into a fence when a recovery has used up the last of the verge.
func _catch_cue(d:Drive) -> String:
    var load_state:=d.load_state
    var sway:=load_state.sway
    if not load_state.feel or sway.length()<=.6:return ""
    if absf(sway.y)>absf(sway.x):return "down" if sway.y<.0 else "up"
    var side:=-signf(sway.x)
    var drift:=(d.v*sin(d.yaw)+d.side_speed)*side
    var room:=d.route.width(d.s)-d.width*.48-d.x*side
    if room<=maxf(.0,drift)*.24:
        return "release" if d.input_axis*side>.05 else ""
    return "back" if side<.0 else "right"

## A metre across the shade is worth almost three along the road.
## Guide the larger correction first, using the same ellipse as the ice.
func _shade_arrow(t:Rules) -> String:
    if t.shaded or t.boost>.0:return ""
    var gap:=(t.cloud-Vector2(t.d.s,t.d.x))/Vector2(t.canopy().y,t.canopy().x)
    if absf(gap.y)>absf(gap.x):return "right" if gap.y>.0 else "back"
    return "up" if gap.x>.0 else "down"

func _nudge(d:Drive,t:Rules) -> void:
    _captions()
    var touch:bool=host.touch()
    var l:=d.load_state
    var cue:=_catch_cue(d)
    var words:=""
    var tone:=RUST
    var icon:="warning"
    var sliding:=t.slide>.18 and t.boost<=.0
    if _needs_gas(d,t):
        if touch and not host.is_pad():
            _hold_pedal()
            return
        words="Hold %s to start"%host.key_name("gas")
        tone=PINE
        icon="up"
    elif not host.profile.prefs.guide:
        if sliding:_slide(t)
        return
    elif d.hint.has("wait") and d.hint.wait>.0:
        words="Brake for the gate" if d.v>1.5 else "Gate opens in %d s"%ceili(d.hint.wait)
        if t.kind=="piano":words="Gate ahead"
        icon="clock" if d.v<1.5 else "down"
    elif t.milk and t.milk.next(t):
        var stop:=t.milk.next(t)
        tone=SEA
        icon="sound"
        if t.milk.loaded(t):
            icon=_lane_arrow(t)
            if not icon:icon="check"
            words="Hit the blue cone"
            tone=PINE
        elif t.milk.ready(t,stop):
            words="Tap Feed, then bump" if touch else "%s then bump"%host.key_name("horn")
        else:
            words="Dodge or feed "+Rules.Milk.NAMES[stop.kitten]
    elif instruction or t.boost>.0:return
    elif not t.leap.is_empty():
        icon=_fish_arrow(t)
        match icon:
            "up":words="More gas!"
            "down":words="Ease off"
            "check":
                words="Stay under it!"
                tone=PINE
            _:words="Catch the fish!"
    elif d.job.kind=="haunt" and l.shiver>.0:
        icon="sound"
        words="Honk to settle it" if touch else "%s to settle it"%host.key_name("horn")
    elif cue:
        icon=cue
        match cue:
            "up":words="Ease off the brake"
            "down":words="Ease off the gas"
            "back":words="Steer left to catch it"
            "right":words="Steer right to catch it"
            "release":
                icon="road"
                words="Release the turn"
    elif t.kind=="bear" and d.throttle>.1 and l.heat>.6:
        words="Let go of the gas"
        icon="quiet"
    elif t.kind=="ice" and not t.shaded:
        icon=_shade_arrow(t)
        match icon:
            "up":words="Catch the cloud"
            "down":words="Slow for shade"
            _:words="Steer into shade"
    elif t.kind=="eggs" and t.goose>-INF and d.s+d.tail-t.goose<4. and t.full<=.0 and t.fright<=.0:
        words="Faster!"
        if t.honk_wait<=.0:words="Honk now!" if touch else "Honk with %s!"%host.key_name("horn")
        icon="sound"
    elif t.kind in ["glass","fuse","piano"]:
        icon=_lane_arrow(t)
        if icon:
            match t.kind:
                "fuse":words="Aim for the pool" if t.wide_fuse else "Into the puddle"
                "glass":words="Brake to "+_pothole_speed() if icon=="down" else "Pothole!"
                "piano":words="Aim for the hay"
    if sliding and not words:
        _slide(t)
        return
    if not words:
        if signal_time>.0:
            words=pass_message
            tone=pass_color
            icon="warning" if tone==RUST else "check"
        elif brief_time<BRIEF_TIME or clear_road>.0:return
        elif not touch and _can_greet(t):
            words="%s to say hi"%host.key_name("horn")
            tone=SEA
            icon="sound"
        elif host.journey.courier and host.journey.courier.flying():return
        elif t.charged and not t.wanted and t.boosts==0 and charge_age<3.1:
            if t.kind=="colt":
                words="Carrot to settle him" if touch else "%s for a carrot"%host.key_name("brace")
            elif t.kind=="stars":
                words="Focus steadies the lens" if touch else "%s to focus"%host.key_name("brace")
            else:words="Boost to bank your combo" if touch else "%s to boost and bank"%host.key_name("brace")
            tone=PINE
            icon="flame"
        else:
            words=_lesson(d,t)
            tone=INK
            icon="road"
    if not words:return
    var width:=clampf(measure(words,28)+78.,194.,400.)
    var center:=Vector2(maxf(170.,24.+width*.5),h-(264. if touch else 70.))
    var zone:=Rect2(center-Vector2(width*.5,28.),Vector2(width,56.))
    soft(zone.grow(3.),22.,TARMAC)
    soft(zone,19.,tone)
    symbol(icon,zone.position+Vector2(31.,28.),18.,IVORY,tone)
    text_at(words,center+Vector2(17.,0.),28,IVORY,.5,width-67.)

## Rush has no paid handoff. During a chase, leave the animal's horn
## and its cooldown alone. The site itself checks for noise-sensitive loads.
func _can_greet(t:Rules) -> bool:
    return not t.rush and t.kind not in ["eggs","bear"] and not (t.errand and t.errand.in_use()) and host.journey.earth.turnout.nearby(t.d.s)

## On a hybrid screen a finger can arrive between a keyboard launch and
## the first frame showing the pads. Share the exact same hit boxes.
func layout_pedals() -> void:
    var t:=_rules()
    if not t:return
    drive_buttons["left"]=Rect2(30.,h-184.,132.,146.)
    drive_buttons["right"]=Rect2(178.,h-184.,132.,146.)
    drive_buttons["gas"]=Rect2(w-156.,h-230.,130.,194.)
    if t.kind!="piano":drive_buttons["brake"]=Rect2(w-297.,h-184.,126.,148.)
    var rattling:bool=t.d.job.kind=="haunt" and t.d.load_state.shiver>.0
    if t.kind=="eggs" or rattling or t.errand and t.errand.in_use() or t.milk and t.milk.next(t) or _can_greet(t):
        drive_buttons["horn"]=Rect2(w-297.,h-309.,126.,108.)
    else:drive_buttons.erase("horn")
    if t.charged and t.boost<=.0 and not t.wanted:
        drive_buttons["brace"]=Rect2(w-461.,h-182.,144.,144.)

## Touch surfaces stay put under the thumbs. The inset face presses in
## while the steering cursor above the rocker shows light and full turns.
func _pedal(tag:String,hue:Color,glyph:String,label:="",cue:=false) -> void:
    var held:bool=host.touch_held(tag)
    var box:Rect2=drive_buttons[tag]
    var size:=box.size
    var travel:=7. if held else .0
    var face:=Rect2(box.position+Vector2(6.,4.+travel),box.size-Vector2(12.,18.))
    var p:=face.get_center()
    var show:bool=held or host.profile.prefs.contrast
    var base:=trim(SHAFT,1. if show else .81)
    var fill:=hue.lightened(.12) if held else hue
    var border:=BUTTER if cue and not held else (LIP if held else Color("adb9ae"))
    var steering:=label.is_empty()
    if cue and not held:soft(box.grow(4.),27.,BUTTER)
    soft(box,23.,base)
    soft(face,18.,border)
    soft(face.grow(-4.),14.,fill)
    # Moulded ribs remain visible above and below the thumb.
    var ridges:=3 if tag=="gas" else 2
    if tag!="horn":
        for side:float in [-1.,1.]:
            for j in ridges:
                var at:=p+Vector2(.0,side*(face.size.y*.5-15.-j*8.))
                var run:=Vector2((face.size.x-41.)*.5,.0)
                line(at-run,at+run,trim(SHAFT,.51),4.,true)
                line(at-run-Vector2.DOWN*2.,at+run-Vector2.DOWN*2.,trim(IVORY,.38),2.,true)
    if steering:
        var s:=1. if tag=="right" else -1.
        for i in 2:
            var a:=p+Vector2((22.-21.*i)*s,.0)
            var weight:=11. if i==0 else 6.
            for y:float in [-1.,1.]:
                line(a,a+Vector2(-21.*s,23.*y),IVORY,weight,true)
        return
    var icon:=p-Vector2(0.,17.)
    if glyph in ["up","down"]:
        turn(icon,-TURN if glyph=="up" else TURN)
        print_tile(Tile.NEXT,Vector2.ZERO,31.,IVORY)
        begin_print()
    else:symbol(glyph,icon,21.,IVORY,fill)
    text_at(label,p+Vector2(0.,19.),27,IVORY,.5,size.x-22.)

func _pads(t:Rules) -> void:
    layout_pedals()
    var d:Drive=t.d
    var center:=Vector2(170.,h-111.)
    var assist:bool=host.profile.prefs.guide and t.boost<=.0
    var cue:=""
    var road:=""
    if assist and not _needs_gas(d,t) and d.hint.get("wait",.0)<=.0 and d.load_state.shiver<=.0:
        cue=_catch_cue(d) if t.leap.is_empty() else _fish_arrow(t)
        if not cue and t.kind in ["ice","glass","piano","fuse"]:
            road=_shade_arrow(t) if t.kind=="ice" else _lane_arrow(t)
            cue=road
    if host.profile.prefs.guide and instruction:
        cue=lamp
        road="" if t.kind=="hop" else cue
    _pedal("left",STEEL,"prev","",cue=="back")
    _pedal("right",STEEL,"next","",cue=="right")
    var axis:=clampf(d.input_axis,-1.,1.)
    var lane:=center-Vector2(0.,96.)
    if absf(axis)>.01:
        var reach:=Vector2(74.,0.)
        pill(lane,Vector2(168.,17.),9.,TARMAC)
        pill(lane,Vector2(148.,5.),3.,STEEL)
        if absf(axis)>.06:line(lane,lane+reach*axis,SKY,6.)
        dot(lane+reach*axis,11.,TARMAC)
        dot(lane+reach*axis,7.5,IVORY)
    if t.kind=="eggs":
        var ready:=t.honk_wait<=.0
        var close:=ready and t.goose>-INF and d.s+d.tail-t.goose<4. and t.full<=.0 and t.fright<=.0
        var p:=Vector2(w-234.,h-255.)
        var label:="Honk" if ready else "%d s"%ceili(t.honk_wait)
        _pedal("horn",SEA if ready else INK,"sound" if ready else "clock",label,close)
        if not ready:
            var strip:=Rect2(p+Vector2(-40.,34.),Vector2(80.,4.))
            strip.size.x*=clampf(1.-t.honk_wait/Rules.HORN_COOLDOWN,.0,1.)
            soft(strip,2.,BUTTER)
    elif t.kind=="coil" and t.errand.in_use():
        var field:=t.errand.field
        var plus:=field.sign0<0
        var lit:=t.errand.cue()
        if field.switching():
            _pedal("horn",INK,"clock","Wait")
        else:
            var fill:=Duties.Polarity.RED if plus else Duties.Polarity.AQUA
            _pedal("horn",fill,"plus" if plus else "minus","Flip",lit and host.profile.prefs.guide)
    elif t.kind=="crane" and t.errand.in_use():
        var live:=t.errand.motor.gap(t.errand)<=Duties.Slew.LEAD
        var brake:=t.errand.motor.locked or t.errand.motor.release
        var steady:=t.errand.cue() and not t.errand.motor.release
        _pedal("horn",PINE if steady else (RUST if brake else (SEA if live else INK)),
            "check" if steady else "clock",("Hold" if steady else "Let go") if brake else "Lock",steady and not brake)
    elif t.kind=="sling" and t.errand.in_use():
        var cat:=t.errand.lunch
        var now:=cat.ready()
        var call:=t.errand.gap()<39.87 and not cat.armed and not cat.flying
        if cat.flying:_pedal("horn",INK,"clock","Wait")
        else:
            _pedal("horn",PINE if now else (RUST if cat.armed else SEA),
                "check" if now else "up","Let go" if now else ("Hold" if cat.armed else "Pull"),now or call)
    elif t.errand and t.errand.in_use():
        var cooling:bool=t.kind=="salvage" and t.errand.pulse>0.
        var label:String=BUTTON_NAMES[t.kind] if not cooling else "%d s"%ceili(t.errand.pulse)
        var butter:bool=t.kind=="kettle" and t.errand.progress>=t.errand.butter()
        var lit:bool=t.errand.cue() and (host.profile.prefs.guide or t.kind in ["band","kettle"])
        _pedal("horn",RUST if butter else (INK if cooling else SEA),
            "clock" if cooling else "sound","Double" if butter else label,lit)
    elif t.milk and t.milk.next(t):
        var fed:=t.milk.loaded(t)
        var open:=t.milk.ready(t,t.milk.next(t))
        _pedal("horn",PINE if fed else (SEA if open else INK),"check" if fed else "sound","Bump" if fed else "Feed",open and not fed)
    elif drive_buttons.has("horn"):
        var haunted:bool=d.job.kind=="haunt"
        _pedal("horn",SEA,"sound","Honk" if haunted else "Say hi",haunted and assist)
    elif not t.rush:
        _crew_tip()
    if t.kind!="piano":
        var stop:bool=assist and (d.hint.get("wait",.0)>.0 or road=="down") and d.v>1.5
        _pedal("brake",Color("ad4035"),"down","Brake",stop)
    var start:=_needs_gas(d,t) or road=="up"
    _pedal("gas",Color("147854"),"up","Go",start)

## Replace the horn with the crew's reply. It must remain legible even
## while an urgent steering cue occupies the other side of the screen.
func _crew_tip() -> void:
    var j:Journey=host.journey
    var site:=j.earth.turnout
    if not site.responding:return
    var elapsed:=j.day-site.reaction
    if elapsed>1.45:return
    var rise:=smoothstep(.0,.42,elapsed)*float(host.profile.prefs.shake)
    var alpha:=1.-smoothstep(1.18,1.45,elapsed)
    var p:=Vector2(w-234.,h-255.-50.*rise)
    pill(p,Vector2(126.,60.),25.,trim(TARMAC,alpha))
    coin(p-Vector2(34.,0.),21.*alpha)
    text_at("+%d"%site.score,p+Vector2(20.,.0),34,trim(BUTTER,alpha),.5,75.)

## The steering pad charges a short kick, then a longer one. Show it
## outside the thumb and keep a keyboard driver's cue in the same corner.
func _slide(t:Rules) -> void:
    var p:=Vector2(170.,h-(264. if host.touch() else 74.))
    var long:=t.slide>=Rules.LONG
    var ready:=t.slide>=Rules.SHORT
    var ink:=Color("ff8549") if long else BUTTER
    var label:="Big kick!" if long else ("Release to kick" if ready else "Sliding")
    pill(p,Vector2(226.,59.),17.,TARMAC)
    text_at(label,p-Vector2(0.,6.),27,ink if ready else IVORY)
    var meter:=Rect2(p+Vector2(-96.,15.),Vector2(192.,7.))
    soft(meter,3.,STEEL)
    meter.size.x*=minf(1.,t.slide/Rules.LONG)
    soft(meter,3.,ink)

## Five tricks fill the ring. Only a full ring is interactive. The icon
## becomes the countdown while boosting, keeping the centre of the road clear.
func _booster(t:Rules) -> void:
    var touch:=host.touch() as bool
    var p:=Vector2(w-389.,h-110.) if touch else Vector2(w-103.,h-98.)
    var name0:="Focus" if t.kind=="stars" else ("Carrot" if t.kind=="colt" else "Boost")
    var glyph:="star" if t.kind=="stars" else "flame"
    var active:=t.boost>.0
    var full:=t.charged and not active
    var charged:=full and not t.wanted
    var motion:=float(host.profile.prefs.shake)
    var r:=61. if touch else 52.
    var live:=BUTTER if full else (Color("f2792c") if active else INK)
    if charged:
        var glow:=.55+.45*sin(age*6.)
        dot(p,r+8.+4.*glow*motion,IVORY)
    if active and blaze>.0:dot(p,r+8.+14.*blaze*motion,trim(BUTTER,blaze))
    draw_circle(p,r+7.,SHAFT)
    draw_circle(p,r+4.,METAL)
    draw_circle(p,r,live)
    if not full:
        for i in Rules.CHAIN:
            var a:=-TURN+TAU*(i+.07)/Rules.CHAIN
            var fill:=t.boost/Rules.BOOST_TIME*Rules.CHAIN if active else float(t.fuel)
            var amount:=clampf(fill-i,.0,1.)
            var color:=STEEL if not active else Color("ab461f")
            if amount<1.:arc(p,r-6.,a,a+TAU*.86/Rules.CHAIN,color,8.)
            if amount>.0:arc(p,r-6.,a,a+TAU*.86/Rules.CHAIN*amount,BUTTER if not active else IVORY,8.)
    if active:
        text_at("%.1f"%t.boost,p-Vector2(0.,10.),32,TARMAC)
        text_at(name0,p+Vector2(0.,18.),23,TARMAC)
    elif full:
        if t.kind=="colt" and not t.wanted:_carrot(p-Vector2(0.,13.),27.,true)
        else:symbol("clock" if t.wanted else glyph,p-Vector2(0.,13.),27.,TARMAC,BUTTER)
        text_at("Queued" if t.wanted else name0,p+Vector2(0.,21.),24,TARMAC,.5,r*1.55)
        if not touch and charged:badge(p-Vector2(0.,r+38.),host.key_name("brace"),"",124.,TARMAC,BUTTER,24)
    elif t.kind=="colt":_carrot(p,r*.56,false)
    else:symbol(glyph,p,r*.56,IVORY if t.fuel else Color("91a5b8"),INK)

func _carrot(p:Vector2,r:float,lit:bool)->void:
    var a:=p+Vector2(.29,-.25)*r
    for i:float in [-1.,0.,1.]:
        line(a,a+Vector2(.61,-.61).rotated(i*.707)*r,PINE if lit else Color("78ca8c"),r*.29,true)
    var n:=Vector2(.29,.29)*r
    var body:=Color("cc4325") if lit else Color("fe9b31")
    poly(PackedVector2Array([p+Vector2(-.9,.96)*r,a-n,a+n]),body)
    dot(a,.406*r,body)
    line(a-n*.87,a+n*.2,IVORY,.08*r,true)
    line(p+Vector2(-.089,.416)*r,p+Vector2(-.296,.218)*r,IVORY,.08*r,true)
