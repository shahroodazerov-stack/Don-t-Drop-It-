## Handmade jobs: three things to keep, one tip to beat, one button to go again.
extends "res://ui/logbook.gd"
const Rules:=preload("res://play/twist.gd")
## What the three things look like. Drawn, so they read at thumb size.
var lost_time:=9.
var tip_note:=""
var tip_time:=.0
var tip_shown:=.0
var coin_time:=.0
var blaze:=.0
var charge_age:=9.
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
    coin_time=.0
    blaze=.0
    note_time=9.
    lost_time=9.
    charge_age=9.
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
        "bust":_note("Lost combo   -%d"%details,false)
        "regain":coin_time=.16
        "lap":lap_time=.0
        "charged":charge_age=.0
        "boost":
            blaze=1.
            tip_time=.0
        "catch":say("Got it!",PINE,1.1)
        "saved":say("Nice save!",PINE,1.)
        "leap":say("Jump!",SEA,1.1)
        "goose":say("HONK" if _rules().d.job.pest==1029 else "Here comes the %s!"%_rules().d.job.pest_name,RUST,1.6)
        "shoo":say("That did it",PINE,1.3)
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
    goal_note=words
    goal_time=.0

func gauges(dt:float) -> void:
    super(dt)
    goal_time+=dt
    lap_time+=dt
    charge_age+=dt
    rank_time+=dt
    lost_time+=dt
    note_time+=dt
    tip_time=maxf(.0,tip_time-dt)
    coin_time=maxf(.0,coin_time-dt)
    blaze=maxf(.0,blaze-dt*.8)
    var t:=_rules()
    if t:tip_shown=lerpf(tip_shown,t.tip,1.-exp(-9.*dt))

## A missing piece is a dark socket and a strike, so a drop is legible
## even on a bright road or when colour cues aren't useful.
const LOAD_MARKS:={"strap":Tile.STRAP,"fish":Tile.FISH,"ice":Tile.ICE,"fuse":Tile.FUSE}

func _thing(kind:String,index:int,p:Vector2,r:float,have:bool) -> void:
    var job:Dictionary=host.journey.job
    if not have:
        dot(p,r*.81,Color("405365"))
        line(p+Vector2(-.34,.34)*r,p+Vector2(.34,-.34)*r,Color("a8b8c6"),4.2,true)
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
    _load_gauge(t,d,fear)
    _pile(t)
    _road_line(d,t)
    _speedometer(d,t.boost>.0)
    round_button("view",Vector2(w-161.,57.),"eye","Change view",33.)
    round_button("pause",Vector2(w-60.,57.),"pause","Pause",35.)
    if host.loan:_wild_shot(j,d)
    elif camera_time>.0:
        var label:String=["Chase camera","High camera","Cargo camera"][j.camera.mode]
        badge(Vector2(w-155.,133.),label,"eye",245.,TARMAC,IVORY,25)
    if host.touch():_pads(t)
    _booster(t)
    _nudge(d,t)
    if not j.started or (d.time<1.75 and t.tries==0 and not t.rush):
        _briefing(t,d.time)
    elif goal_time<2.6:_goal_card()
    elif t.rush:_laps(t)
    elif j.rival_progress>=.0 and is_finite(j.split) and d.time>2.:
        var ahead:=j.split<=.0
        var gap:="%.1f s %s"%[absf(j.split),"ahead" if ahead else "behind"]
        badge(Vector2(mid,126.),gap,"clock",216.,PINE if ahead else RUST,IVORY,24)

func _load_gauge(t:Rules,d:Drive,fear:float) -> void:
    var cargo:=Rect2(24.,22.,187.,70.)
    var used:=-1.
    match t.kind:
        "bear":used=d.load_state.heat
        "ice":used=fposmod(t.melt*Rules.FULL,1.)
        "fuse":used=minf(t.melt,1.)
    if lost_time<.7 or fear>.0:
        soft(cargo.grow(4.),25.,Color("ff6745"))
    soft(cargo,21.,TARMAC)
    _things(t,Vector2(61.,57. if used<.0 else 50.),23. if used<.0 else 19.,56.,t.left)
    if used>=.0:
        var space:=Rect2(44.,75.,147.,8.)
        soft(space,4.,STEEL)
        space.size.x*=clampf(1.-used,.0,1.)
        soft(space,4.,SKY if used<.6 else FLAME)
    var purse:=Rect2(223.,22.,154.,70.)
    var motion:=1.+float(host.profile.prefs.shake)*coin_time
    soft(purse,21.,TARMAC)
    coin(Vector2(257.,57.),24.*motion)
    text_at(number(roundi(tip_shown)),Vector2(324.,56.),35,BUTTER if coin_time>.0 else IVORY,.5,86.)

func _speedometer(d:Drive,boosting:bool) -> void:
    var mph:bool=host.profile.prefs.unit==1
    var speed:=roundi(absf(d.v)*(2.23694 if mph else 3.6))
    var p:=Vector2(w-288.,57.)
    var tone:=BUTTER if boosting else TARMAC
    var ink:=TARMAC if boosting else IVORY
    pill(p,Vector2(155.,66.),22.,tone)
    var unit:="mph" if mph else "km/h"
    var offset:=(measure(str(speed),36)-measure(unit,24))*.5
    text_at(str(speed),p+Vector2(offset-3.,-1.),36,ink,1.,68.)
    text_at(unit,p+Vector2(offset+3.,3.),24,ink,.0,60.)

## The first row is money already in the tip. This row is a live combo
## until a bank or spill. A score never crosses the road sightline.
func _pile(t:Rules) -> void:
    var zone:=Rect2(24.,103.,353.,56.)
    if note_time<1.5 and (note_time<.6 or not note_safe or not t.chain):
        var u:=1.-smoothstep(1.22,1.5,note_time)
        var p:=zone.get_center()-Vector2(15.*(1.-u)*float(host.profile.prefs.shake),0.)
        pill(p,zone.size,18.,trim(PINE if note_safe else RUST,u))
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
    soft(zone,18.,TARMAC)
    var p:=zone.position+Vector2(.0,23.)
    text_at("x%d"%t.chain,p+Vector2(37.,0.),roundi(29.+6.*pop),tint,.5,54.)
    text_at(tip_note if tip_time>.0 else "Combo",p+Vector2(151.,0.),26,IVORY,.5,159.)
    text_at("+%s"%number(t.worth()),p+Vector2(337.,0.),29,BUTTER,1.,102.)
    var strip:=Rect2(zone.position+Vector2(12.,44.),Vector2(width,6.))
    soft(strip,3.,STEEL)
    strip.size.x*=clampf(t.chain_left/Rules.CHAIN_TIME,.0,1.)
    soft(strip,3.,tint)

## A gold truck travels the whole route. A blue marker is the best saved
## drive at this time. In its absence, a pennant marks the furthest retry.
func _road_line(d:Drive,t:Rules) -> void:
    var j:Journey=host.journey
    var width:=clampf(w-816.,468.,572.)
    var face:=Rect2(mid-width*.5,26.,width,62.)
    var a:=Vector2(face.position.x+33.,57.)
    var b:=Vector2(face.end.x-157.,57.)
    soft(face,24.,TARMAC)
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
    if t.goose>-INF:
        var goose:=a.lerp(b,clampf((t.goose-d.route.start)/d.route.distance,.0,1.))
        dot(goose,9.,Color("ff6745"))
    dot(pos,23.,TARMAC)
    print_tile(Tile.TRUCK,pos,21.,BUTTER)
    if j.rival_progress>=.0:
        var rival:=a.lerp(b,j.rival_progress)
        poly(PackedVector2Array([rival+Vector2(-10.,24.),rival+Vector2(10.,24.),rival+Vector2(0.,12.)]),SKY)
    print_tile(Tile.FLAG,b+Vector2(39.,0.),18.,IVORY)
    var distance:=ceili(maxf(.0,d.route.finish-d.s))
    text_at("%d m"%distance,Vector2(face.end.x-57.,56.),28,IVORY,.5,80.)

func _laps(t:Rules) -> void:
    var best:int=host.profile.rush.best
    var score:="New best!" if t.laps>best else "Best %d"%best
    var text:="Drop %d    •    %s"%[t.laps+1,score]
    var live:=lap_time<1.8
    if live:text="%d delivered!   Faster!"%t.laps
    badge(Vector2(mid,126.),text,"",288.,PINE if live else TARMAC,IVORY,25)

func _goal_card() -> void:
    var motion:=float(host.profile.prefs.shake)
    var rise:=smoothstep(.0,.22,goal_time)-smoothstep(2.3,2.6,goal_time)
    var width:=clampf(measure(goal_note,24)+150.,300.,480.)
    var p:=Vector2(mid,128.-12.*(1.-rise)*motion)
    var zone:=Rect2(p-Vector2(width*.5,25.),Vector2(width,50.))
    soft(zone,17.,PINE)
    symbol("check",p+Vector2(29.-width*.5,0.),16.,IVORY,PINE)
    text_at(goal_note,p+Vector2(57.-width*.5,0.),24,IVORY,.0,width-140.)
    text_at("+%d"%Profile.Missions.FEE,p+Vector2(width*.5-22.,0.),24,BUTTER,1.,70.)

func _rank_up() -> void:
    if rank_bonus<=0 or rank_time>3.6:return
    var u:=smoothstep(.0,.25,rank_time)-smoothstep(3.3,3.6,rank_time)
    var p:=Vector2(mid,h*.5)
    shade(.45*u)
    turn(p,-.035,maxf(.01,u*(1.+.25*maxf(.0,1.-rank_time*3.))))
    star(Vector2(0.,-122.),74.,SUN,Color("e08a21"),.07)
    ribbon(Vector2(0.,-30.),430.,"Rank %d!"%(host.profile.missions.rank+1),RED,46)
    text_at("Every tip x%.1f   •   +%d coins"%[host.profile.missions.multiplier(),rank_bonus],Vector2(0.,46.),29,IVORY,.5,600.,false,9,COCOA)
    begin_print()

func _briefing(t:Rules,seconds:float) -> void:
    var motion:=float(host.profile.prefs.shake)
    var u:=1.-smoothstep(1.25,1.75,seconds)
    var rise:=(1.-smoothstep(.0,.24,age))*motion
    var center:=Vector2(mid,142.-15.*rise)
    var title:=t.text("goal")
    text_at(title,center,39,trim(IVORY,u),.5,740.,false,10,trim(TARMAC,u))
    if not host.profile.prefs.guide:return
    var desc:=t.text("how")
    var p:=center+Vector2(0.,58.)
    var width:=clampf(measure(desc,26,true)+52.,240.,765.)
    pill(p,Vector2(width,51.),19.,trim(TARMAC,u))
    text_at(desc,p,26,trim(IVORY,u),.5,width-38.,true)

## New drivers get one prompt at a time. The first trip teaches steering.
## The first repeat introduces a brake tap as the bend comes into view.
func _lesson(d:Drive,t:Rules) -> String:
    if d.job.key!=0 or t.rush:return ""
    var first:bool=host.profile.medals(0)==0
    var touch:bool=host.touch() and not host.is_pad()
    if first and t.tries==0:
        if d.time>=3.5:return ""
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

func _captions() -> void:
    if not host.profile.prefs.captions or not host.journey.audio.caption:return
    var text:String=host.journey.audio.caption
    var width:=clampf(measure(text,23,true)+38.,164.,382.)
    var pos:=Vector2(w-24.-width*.5,190. if host.loan or camera_time>.0 else 135.)
    pill(pos,Vector2(width,44.),14.,TARMAC)
    text_at(text,pos,23,IVORY,.5,width-27.,true)

func _nudge(d:Drive,t:Rules) -> void:
    _captions()
    var touch:bool=host.touch()
    var l:=d.load_state
    var words:=""
    var tone:=RUST
    var icon:="warning"
    var sliding:=t.slide>.18 and t.boost<=.0
    if not host.journey.started:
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
    elif t.boost>.0:return
    elif not t.leap.is_empty():
        var gap:float=t.leap.x-d.x
        var aligned:=absf(gap)<Rules.CATCH.x
        words="Stay under it!" if aligned else "Catch the fish!"
        tone=PINE if aligned else RUST
        icon="check" if aligned else ("right" if gap>.0 else "back")
    elif l.feel and l.sway.length()>.6 and absf(l.sway.y)>absf(l.sway.x):
        words="Ease off the gas" if l.sway.y<.0 else "Ease off the brake"
        icon="down" if l.sway.y<.0 else "up"
    elif l.feel and l.sway.length()>.6:
        words="Steer left to catch it" if l.sway.x>.0 else "Steer right to catch it"
        icon="back" if l.sway.x>.0 else "right"
    elif t.kind=="bear" and d.throttle>.1 and l.heat>.6:
        words="Let go of the gas"
        icon="quiet"
    elif t.kind=="ice" and not t.shaded:
        var gap:=t.cloud-Vector2(d.s,d.x)
        words="Back into the shade"
        icon="up" if gap.x>Rules.SHADE.y*.6 else ("down" if gap.x< -Rules.SHADE.y*.6 else ("right" if gap.y>.0 else "back"))
    elif t.kind=="eggs" and t.goose>-INF and d.s+d.tail-t.goose<4. and t.full<=.0 and t.fright<=.0:
        words="Faster!"
        if t.honk_wait<=.0:words="Honk now!" if touch else "Honk with %s!"%host.key_name("horn")
        icon="sound"
    elif t.kind=="fuse" and t.melt>.5 or t.kind=="glass":
        for spot in t.hay:
            var gap:float=spot.s-d.s-d.nose
            if spot.hit or gap<0.:continue
            var off:float=spot.x-d.x
            if gap>26. or t.kind=="fuse" and absf(off)<1.2 or t.kind=="glass" and absf(off)>d.width*.5+.2:break
            words="Into the puddle" if t.kind=="fuse" else "Pothole!"
            icon="right" if (off>0.)==(t.kind=="fuse") else "back"
            break
    if sliding and not words:
        _slide(t)
        return
    if not words:
        if signal_time>.0:
            words=pass_message
            tone=pass_color
            icon="warning" if tone==RUST else "check"
        elif t.charged and not t.wanted and t.boosts==0 and charge_age<3.1:
            words="Boost to bank your combo" if touch else "%s to boost and bank"%host.key_name("brace")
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

## Touch surfaces stay put under the thumbs. The inset face presses in
## while the steering cursor above the rocker shows light and full turns.
func _pedal(tag:String,p:Vector2,size:Vector2,hue:Color,glyph:String,label:="",cue:=false) -> void:
    var held:bool=host.touch_held(tag)
    var box:=Rect2(p-size*.5,size)
    drive_buttons[tag]=box
    var offset:=Vector2(5.,10. if held else 4.)
    var face:=Rect2(box.position+offset,box.size-Vector2(10.,17.))
    p=face.get_center()
    var brighter:=cue and not held
    var show:bool=held or host.profile.prefs.contrast
    var fill:=hue.lightened(.15) if held else hue
    if brighter:soft(box.grow(4.),36.,BUTTER)
    soft(box,32.,trim(TARMAC,1. if show else .68))
    soft(face,27.,trim(fill,1. if show else .84))
    var shine:=trim(IVORY,.41 if held else .24)
    soft(Rect2(face.position+Vector2(20.,5.),Vector2(face.size.x-40.,4.)),2.,shine)
    if label:
        var icon:=p-Vector2(0.,17.)
        if glyph in ["up","down"]:
            turn(icon,-TURN if glyph=="up" else TURN)
            print_tile(Tile.NEXT,Vector2.ZERO,33.,IVORY)
            begin_print()
        else:symbol(glyph,icon,23.,IVORY,fill)
        text_at(label,p+Vector2(0.,21.),27,IVORY,.5,size.x-22.)
    else:symbol(glyph,p,51.,IVORY,fill)

func _pads(t:Rules) -> void:
    var d:Drive=t.d
    var center:=Vector2(170.,h-111.)
    var sway:=d.load_state.sway
    var assist:bool=host.profile.prefs.guide and t.boost<=.0
    var catch_it:bool=assist and d.load_state.feel and sway.length()>.6 and absf(sway.x)>absf(sway.y)
    _pedal("left",center-Vector2(74.,0.),Vector2(132.,146.),STEEL,"prev","",catch_it and sway.x>.0)
    _pedal("right",center+Vector2(74.,0.),Vector2(132.,146.),STEEL,"next","",catch_it and sway.x<.0)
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
        _pedal("horn",p,Vector2(126.,108.),SEA if ready else INK,"sound" if ready else "clock",label,close)
        if not ready:
            var strip:=Rect2(p+Vector2(-40.,34.),Vector2(80.,4.))
            strip.size.x*=clampf(1.-t.honk_wait/Rules.HORN_COOLDOWN,.0,1.)
            soft(strip,2.,BUTTER)
    if t.kind!="piano":
        var stop:bool=assist and d.hint.get("wait",.0)>.0 and d.v>1.5
        _pedal("brake",Vector2(w-234.,h-110.),Vector2(126.,148.),Color("ad4035"),"down","Brake",stop)
    var start:bool=not host.journey.started
    _pedal("gas",Vector2(w-91.,h-133.),Vector2(130.,194.),Color("147854"),"up","Go",start)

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
    var active:=t.boost>.0
    var full:=t.charged and not active
    var charged:=full and not t.wanted
    var motion:=float(host.profile.prefs.shake)
    var r:=61. if touch else 52.
    var live:=BUTTER if full else (Color("f2792c") if active else INK)
    if charged:
        var glow:=.55+.45*sin(age*6.)
        dot(p,r+8.+4.*glow*motion,IVORY)
        if touch:drive_buttons["brace"]=Rect2(p-Vector2(72.,72.),Vector2(144.,144.))
    if active and blaze>.0:dot(p,r+8.+14.*blaze*motion,trim(BUTTER,blaze))
    dot(p,r+6.,TARMAC)
    dot(p,r,live)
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
        text_at("Boost",p+Vector2(0.,18.),23,TARMAC)
    elif full:
        symbol("clock" if t.wanted else "flame",p-Vector2(0.,13.),27.,TARMAC,BUTTER)
        text_at("Queued" if t.wanted else "Boost",p+Vector2(0.,21.),24,TARMAC,.5,r*1.55)
        if not touch and charged:badge(p-Vector2(0.,r+38.),host.key_name("brace"),"",124.,TARMAC,BUTTER,24)
    else:symbol("flame",p,r*.56,IVORY if t.fuel else Color("91a5b8"),INK)

func _crash() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var d:Drive=host.journey.d
    # Anywhere on the screen goes again, so the thumb never has to look for it.
    register("again",whole())
    fade(true,.28,.41)
    fade(false,.33,.6)
    var said:=d.load_state.broken
    if not said:said=Rules.words(d.job,"lost")[2]
    var pop:=1.+.12*(1.-smoothstep(.0,.22,age))
    ribbon(Vector2(mid,124.),minf(820.,measure(said,42)*pop+130.),said,RUST,roundi(42.*pop))
    var short:=maxi(1,roundi(d.route.finish-d.lost_at))
    var record:=t.tries==0 or d.lost_at>t.best_s+1.
    var line1:="%d m from the door"%short
    if t.at_stake>=20. and not t.rush:line1+="   •   %d coins gone"%roundi(t.at_stake)
    if t.rush:
        record=host.rush_pay.beaten
        line1="%s   •   best %d   •   +%d coins"%["1 drop" if t.laps==1 else "%d drops"%t.laps,host.profile.rush.best,host.rush_pay.cash]
        _goals(Vector2(28.,h-240.),290.)
    if record and (t.tries>0 or t.rush):line1="New best!  "+line1
    text_at(line1,Vector2(mid,h-190.),36,SUN if line1.begins_with("New") else IVORY,.5,w-80.,false,7,COCOA)
    _road_line(d,t)
    var beat:=1.+.03*sin(age*6.)*float(host.profile.prefs.shake)
    var p:=Vector2(mid,h-104.)
    var size:=Vector2(330.,84.)*beat
    board(Rect2(p-size*.5,size),26.,YOLK,GOLD,6.)
    symbol("again",p-Vector2(108.,1.),24.,COCOA,YOLK)
    text_at("Go again",p+Vector2(24.,0.),38,COCOA,.5,220.)
    if not host.touch():text_at(host.key_name("gas"),p+Vector2(0.,58.),19,IVORY,.5,200.,true,4,COCOA)
    round_button("home",Vector2(w-57.,59.),"home","Garage",29.)
    _rank_up()

func _payment() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var j:Journey=host.journey
    var result:=j.stats
    var purse:=j.earnings
    var peak:=float(host.profile.prefs.shake)
    fade(true,.132,.32)
    fade(false,.168,.47)
    var size:=Vector2(451.,560.)
    var pos:=Vector2(maxf(w*.052,46.)-(1.-smoothstep(.0,.36,age))*117.*peak,cy-size.y*.5)
    var center:=pos+Vector2(size.x*.5,0.)
    board(Rect2(pos,size),25.,FOAM,CRUST,7.)
    ribbon(center+Vector2(0.,24.),402.,"Delivered!",PINE,36)
    for i in 3:
        var u:=clampf((age-.19-.202*i)/.25,.0,1.)
        var p:=center+Vector2((i-1)*112.,132.)
        var radius:=52. if i==1 else 45.
        star(p,radius,BISCUIT,CRUST,.091)
        if i<int(result.stars) and u>.0:
            radius*=smoothstep(.0,.48,u)*(1.+.18*sin(u*PI)*peak)
            star(p+Vector2(.0,4.),radius,GOLD,UMBER,.074)
            star(p,radius,SUN,Color("e08a21"),.063)
    var plate:=Rect2(center+Vector2(-150.,200.),Vector2(300.,66.))
    soft(plate,20.,COCOA)
    _things(t,plate.position+Vector2(64.,33.),19.,86.,t.left)
    paragraph("“"+str(result.line)+"”",center+Vector2(0.,298.),390.,24,UMBER,.5)
    dash(pos+Vector2(27.,352.),pos+Vector2(424.,352.),CRUST,2.,7.)
    var old:=int(purse.old_tip)
    var beaten:=int(result.tip)>old
    coin(pos+Vector2(72.,404.),26.)
    text_at("Tip",pos+Vector2(112.,386.),18,UMBER,.0,90.,true)
    text_at(str(roundi(int(result.tip)*smoothstep(.5,1.3,age))),pos+Vector2(112.,414.),40,COCOA,.0,140.)
    if old==0:text_at("Beat it next time",pos+Vector2(408.,404.),21,PINE,1.,190.,true)
    elif beaten:badge(pos+Vector2(330.,404.),"New best","star",160.,PINE)
    else:text_at("Best  %d"%old,pos+Vector2(408.,404.),26,UMBER,1.,190.)
    # Whatever is left undone gets the big button.
    var perfect:=int(result.stars)==3
    chip("retry",pos+Vector2(118.,500.),Vector2(182.,70.),"Again","again",FOAM if perfect else YOLK,COCOA,28)
    chip("next",pos+Vector2(320.,500.),Vector2(202.,70.),"Next job","right",YOLK if perfect else FOAM,COCOA,28)
    round_button("photo",Vector2(w-57.,59.),"photo","Photo mode")
    chip("home",Vector2(w-110.,h-59.),Vector2(172.,55.),"Garage","home",FOAM,COCOA,25)
    if age>.9 and rank_bonus<=0:_goals(Vector2(w-346.+(1.-smoothstep(.9,1.15,age))*380.*peak,h-318.))
    if int(result.get("finale",0))>=20:badge(Vector2(w-185.,128.),"Big finish x2   +%d"%result.finale,"star",290.,FLAME)
    if purse.get("daily",0)>0:badge(Vector2(w-185.,h-342.),"Daily order  +%d"%purse.daily,"star",270.,RUST)
    _rank_up()
