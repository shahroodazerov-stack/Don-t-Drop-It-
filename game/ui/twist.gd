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

func delivery_notice(what:String,details) -> void:
    if not _rules():
        super(what,details)
        return
    match what:
        "lose":
            lost_time=.0
            incident=.396
            say(details[1],RUST,2.1)
            if details[3]>0:_note("-%d"%details[3],false)
        "tip":
            tip_note="%s  +%d"%[details[1],details[0]]
            tip_time=1.5
        "coin":coin_time=.16
        "bank":_note("+%d"%details[0],true)
        "bust":_note("-%d"%details,false)
        "regain":coin_time=.16
        "lap":lap_time=.0
        "boost":
            blaze=1.
            tip_time=.0
        "catch":say("Got it!",PINE,1.1)
        "leap":say("Jump!",SEA,1.1)
        "goose":say("HONK" if _rules().d.job.pest==1029 else "Here comes the %s!"%_rules().d.job.pest_name,RUST,1.6)
        "shoo":say("That did it",PINE,1.3)
        "collision","edge","gate":incident=.3
        "failure":incident=.46
        "stamp":stamp_time=.39
        "rescue":
            tip_shown=.0
            tip_time=.0
            signal_time=.0
            lost_time=9.
            note_time=9.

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
    rank_time+=dt
    lost_time+=dt
    note_time+=dt
    tip_time=maxf(.0,tip_time-dt)
    coin_time=maxf(.0,coin_time-dt)
    blaze=maxf(.0,blaze-dt*.8)
    var t:=_rules()
    if t:tip_shown=lerpf(tip_shown,t.tip,1.-exp(-9.*dt))

func _thing(kind:String,index:int,p:Vector2,r:float,have:bool) -> void:
    # Only the originals have their own drawings. Everybody else is the load itself.
    var job:Dictionary=host.journey.job
    if kind in ["eggs","piano","ice","bear","fuse","glass"] and job.cargo not in [264,230,337,1021]:
        stamp(job.cargo,p,Vector2.ONE*r*2.7,Color.WHITE if have else Color(.1,.12,.16,.5),false)
        return
    var tint:=IVORY if have else trim(IVORY,.2)
    var trimming:=(BERRY if have else trim(IVORY,.12))
    match kind:
        "cake":
            # Index 0 is the bottom tier.
            var half:=r*(1.-.2*index)
            soft(Rect2(p-Vector2(half,r*.55),Vector2(half*2.,r*1.1)),r*.28,tint)
            soft(Rect2(p-Vector2(half,r*.55),Vector2(half*2.,r*.36)),r*.18,trimming)
        "fish":
            var hue:=FLAME if have else trim(IVORY,.2)
            poly(PackedVector2Array([p+Vector2(-r*.45,0.),p+Vector2(-r*1.15,-r*.6),p+Vector2(-r*1.15,r*.6)]),hue)
            draw_set_transform(to_screen(p),.0,Vector2(1.25,.8)*ui_scale)
            dot(Vector2.ZERO,r*.68,hue)
            begin_print()
            if have:dot(p+Vector2(r*.42,-r*.12),r*.13,COCOA)
        "eggs":
            draw_set_transform(to_screen(p),.0,Vector2(.78,1.)*ui_scale)
            dot(Vector2.ZERO,r*.95,tint)
            begin_print()
        "bear":text_at("Z",p,roundi(r*(1.75+.25*index)),SKY if have else trim(IVORY,.2))
        "piano":symbol("musical",p,r,tint,BLACK)
        "strap":
            # A ratchet strap: webbing through a buckle.
            var web:=FLAME if have else trim(IVORY,.2)
            soft(Rect2(p-Vector2(r*.36,r*1.05),Vector2(r*.72,r*2.1)),3.,web)
            soft(Rect2(p-Vector2(r*.72,r*.46),Vector2(r*1.44,r*.92)),5.,tint)
            soft(Rect2(p-Vector2(r*.36,r*.18),Vector2(r*.72,r*.36)),3.,INK)
        "ice":
            var hue:=SKY if have else trim(IVORY,.2)
            poly(PackedVector2Array([p+Vector2(0.,-r*1.1),p+Vector2(r*.72,r*.2),p+Vector2(-r*.72,r*.2)]),hue)
            dot(p+Vector2(0.,r*.32),r*.74,hue)

func _things(t:Rules,p:Vector2,r:float,step:float,kept:int) -> void:
    for i in Rules.FULL:
        var have:=i<kept
        var at:=p+Vector2(step*i,0.)
        # The one that just left shakes its head.
        if i==kept and lost_time<.7:at.x+=sin(lost_time*44.)*9.*(1.-lost_time/.7)
        _thing(t.kind,i,at,r,have)

func _driving() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var j:Journey=host.journey
    var d:=j.d
    if incident>.0:
        fade(true,.29,incident*.46)
        fade(false,.27,incident*.68)
    var fear:=t.danger()
    if fear>.0:
        # The edges close in with every heartbeat.
        var pulse:=fear*(.55+.45*sin(age*(9.+7.*fear)))*float(host.profile.prefs.shake)
        for top in [true,false]:fade(top,.2+.1*fear,.62*pulse)
    if t.tries==0 and d.time<3.4 and t.boost<=.0:
        _briefing(t)
    # What is left, and what it is worth.
    var card:=Rect2(Vector2(24.,22.),Vector2(196.,66.))
    board(card,15.,INK,BLACK,3.)
    # Maple's sleep and the swan's cold run out in front of the player.
    var used:=d.load_state.heat if t.kind=="bear" else (fposmod(t.melt*Rules.FULL,1.) if t.kind=="ice" else (minf(t.melt,1.) if t.kind=="fuse" else -1.))
    _things(t,card.position+Vector2(42.,33. if used<.0 else 27.),18.,56.,t.left)
    if used>=.0:bar(Rect2(card.position+Vector2(20.,50.),Vector2(156.,9.)),1.-used,SKY if used<.6 else FLAME,BLACK,STEEL)
    var purse:=Vector2(250.,55.)
    var big:=1.+.25*smoothstep(1.1,1.5,tip_time)+1.1*coin_time
    board(Rect2(purse-Vector2(12.,33.),Vector2(132.,66.)),15.,INK,BLACK,3.)
    coin(purse+Vector2(21.,0.),18.+28.*coin_time)
    text_at(str(roundi(tip_shown)),purse+Vector2(48.,0.),roundi(30.*big),SUN if tip_time>.0 else IVORY,.0,70.)
    if tip_time>.0:
        # Beside the truck, where the player is already looking.
        var since:=1.5-tip_time
        var pop:=lerpf(1.35,1.,smoothstep(.0,.16,since))*(.86+.07*t.chain)
        var fade_out:=smoothstep(.0,.35,tip_time)
        text_at(tip_note,Vector2(mid+250.,h*.47-46.*(1.-exp(-3.*since))),roundi(36.*pop),trim(SUN.lerp(FLAME,.09*maxi(t.chain-1,0)),fade_out),.5,360.,false,11,trim(COCOA,fade_out))
    if t.boost>.0:_boosting(t)
    _goal_card()
    if t.rush:_laps(t)
    _road_line(d,t)
    _pile(t,fear)
    _booster(t)
    _corner("pause",Vector2(w-56.,57.),0)
    # On a wildlife trail the animal is the errand, so its button stays.
    if host.loan:_wild_shot(j,d)
    if host.touch():_pads(t)
    _nudge(d,t)

## Rays from the vanishing point, the word and a bar that burns down.
func _boosting(t:Rules) -> void:
    var peak:=float(host.profile.prefs.shake)
    var fade_in:=minf(1.,t.boost*3.)*minf(1.,(Rules.BOOST_TIME-t.boost)*6.)
    var home0:=Vector2(mid,h*.44)
    for i in 26:
        # A new set every few frames, so they flicker like speed and not like a pattern.
        var a:=TAU*(i+.7*sin(i*7.3+floorf(age*18.)*2.1))/26.
        var way:=Vector2(cos(a)*1.25,sin(a))
        var near:=h*(.52+.12*sin(i*3.1+floorf(age*18.)))
        poly(PackedVector2Array([home0+way*near,home0+way.rotated(.016)*h*1.2,home0+way.rotated(-.016)*h*1.2]),trim(IVORY,.34*fade_in*peak))
    var pop:=1.+.5*blaze*blaze+.03*sin(age*30.)*peak
    var p:=Vector2(mid,h*.29)
    turn(p,-.05,pop)
    text_at("BOOST!",Vector2(0.,5.),74,COCOA,.5,500.,false,20,COCOA)
    text_at("BOOST!",Vector2.ZERO,74,SUN.lerp(FLAME,.5+.5*sin(age*16.)),.5,500.,false,9,Color("7a2314"))
    begin_print()
    bar(Rect2(p+Vector2(-120.,48.),Vector2(240.,12.)),t.boost/Rules.BOOST_TIME,FLAME,BLACK,STEEL)

## The winnings that are not safe yet, how far they are multiplied and how long before they
## bank themselves. It reddens and shakes when the load is about to take them along.
func _pile(t:Rules,fear:float) -> void:
    var p:=Vector2(mid,122.)
    if note_time<1.:
        # Safe ones fly to the purse. Lost ones drop off the screen.
        var u:=note_time
        var at:=p.lerp(Vector2(330.,55.),smoothstep(.12,.55,u)) if note_safe else p+Vector2(30.*u,-190.*u+760.*u*u)
        var alpha:=1.-smoothstep(.5,.62,u) if note_safe else 1.-smoothstep(.75,1.,u)
        if not note_safe:turn(at,.5*u)
        text_at(note_text,Vector2.ZERO if not note_safe else at,roundi(56.*(1.+.3*maxf(.0,1.-u*7.)) if not note_safe else lerpf(54.,30.,smoothstep(.12,.55,u))),
            trim(Color("ff5a3c") if not note_safe else SUN,alpha),.5,600.,false,14,trim(COCOA,alpha))
        begin_print()
    if t.chain<1 or t.worth()<1 or note_time<.4:return
    var shake:=float(host.profile.prefs.shake)*fear*Vector2(sin(age*61.),cos(age*53.))*6.
    p+=shake
    var hot:=float(t.chain)/Rules.TOP
    var pop:=1.+.22*smoothstep(1.2,1.5,tip_time)+.12*hot
    var words:=str(t.worth())
    var size:=roundi(50.*pop)
    var hue:=IVORY.lerp(SUN,minf(1.,hot*2.)).lerp(Color("ff5a3c"),fear)
    var width:=measure(words,size)
    text_at(words,p+Vector2(-26.,0.),size,hue,.5,400.,false,13,COCOA)
    var q:=p+Vector2(width*.5+18.,0.)
    var r:=24.+5.*hot
    dot(q,r+5.,INK)
    arc(q,r,-PI*.5,-PI*.5+TAU*clampf(t.chain_left/Rules.CHAIN_TIME,0.,1.),SUN.lerp(FLAME,hot),6.,true)
    text_at("x%d"%t.chain,q,roundi(r*1.02),SUN.lerp(FLAME,hot),.5,60.)

## Five tricks fill it. Then it is the player's to spend: now, or when the load is going.
func _booster(t:Rules) -> void:
    var touch:=host.touch() as bool
    var p:=Vector2(w-346.,h-104.) if touch else Vector2(w-96.,h-104.)
    var r:=54. if touch else 48.
    var full:=t.charged
    if full:r*=1.05+.06*sin(age*9.)
    if touch and full:drive_buttons["brace"]=Rect2(p-Vector2(72.,72.),Vector2(144.,144.))
    dot(p,r+7.,BLACK)
    dot(p,r,FLAME if full else INK)
    if not full:
        for i in Rules.CHAIN:
            var a:=-PI*.5+TAU*(i+.09)/Rules.CHAIN
            arc(p,r-4.,a,a+TAU*.82/Rules.CHAIN,(SUN.lerp(FLAME,float(i)/Rules.CHAIN) if i<t.fuel or t.boost>.0 else STEEL),8.)
    symbol("flame",p-Vector2(0.,3.),r*.55,SUN if full else trim(IVORY,.35),FLAME if full else INK)
    if full:text_at("Boost" if touch else host.key_name("brace"),p+Vector2(0.,-r-20.),28,SUN,.5,200.,false,9,COCOA)

func _laps(t:Rules) -> void:
    var best:int=host.profile.rush.best
    text_at("Drop %d"%(t.laps+1),Vector2(mid-60.,92.),25,IVORY,.5,150.,false,7,COCOA)
    text_at("New best!" if t.laps>best else "Best %d"%best,Vector2(mid+66.,92.),25,SUN if t.laps>best else IVORY,.5,150.,false,7,COCOA)
    if lap_time>1.5:return
    var u:=smoothstep(.0,.14,lap_time)-smoothstep(1.2,1.5,lap_time)
    turn(Vector2(mid,h*.36),-.04,maxf(.01,u*(1.+.3*maxf(.0,1.-lap_time*4.))))
    ribbon(Vector2.ZERO,470.,"%d delivered! Faster!"%t.laps,PINE,44)
    begin_print()

## The whole trip as one line: the truck, the best try so far and the door.
func _road_line(d:Drive,t:Rules) -> void:
    var a:=Vector2(mid-190.,50.)
    var b:=Vector2(mid+190.,50.)
    board(Rect2(a-Vector2(20.,22.),Vector2(b.x-a.x+58.,44.)),13.,INK,BLACK,3.)
    dash(a,b,trim(CHALK,.5),2.4,6.)
    var u:=d.progress()
    line(a,a.lerp(b,u),YOLK,6.,true)
    if t.tries>0 and not t.rush:
        var best:=clampf((t.best_s-d.route.start)/d.route.distance,.0,1.)
        var at:=a.lerp(b,best)
        line(at,at-Vector2(0.,17.),IVORY,2.4,true)
        poly(PackedVector2Array([at-Vector2(0.,18.),at-Vector2(-13.,13.),at-Vector2(0.,8.)]),FLAME)
    if t.goose>-INF:dot(a.lerp(b,clampf((t.goose-d.route.start)/d.route.distance,.0,1.)),7.,IVORY)
    dot(a.lerp(b,u),9.,IVORY)
    symbol("flag",b+Vector2(18.,0.),13.,IVORY,BLACK)

## A card that drops in under the road line, stays long enough to read, and leaves.
func _goal_card() -> void:
    if goal_time>2.6:return
    var slide_in:=smoothstep(.0,.22,goal_time)-smoothstep(2.3,2.6,goal_time)
    var width:=clampf(measure(goal_note,24)+150.,300.,480.)
    var p:=Vector2(mid,lerpf(-50.,190.,slide_in))
    board(Rect2(p-Vector2(width*.5,29.),Vector2(width,58.)),18.,PINE,PINE.darkened(.35),4.)
    symbol("check",p+Vector2(34.-width*.5,0.),16.,IVORY,PINE)
    text_at(goal_note,p+Vector2(62.-width*.5,0.),24,IVORY,.0,width-140.)
    text_at("+%d"%Profile.Missions.FEE,p+Vector2(width*.5-22.,0.),24,SUN,1.,70.)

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

func _briefing(t:Rules) -> void:
    var rise:=1.-smoothstep(.0,.3,age)
    var p:=Vector2(mid,h*.215-20.*rise)
    var title:=t.text("goal")
    var width:=minf(w-60.,measure(title,38)+90.)
    board(Rect2(p-Vector2(width*.5,44.),Vector2(width,88.)),24.,FOAM,CRUST,5.)
    text_at(title,p-Vector2(0.,1.),38,COCOA,.5,width-50.)
    hint_line(t.text("how"),p+Vector2(0.,72.))

func _nudge(d:Drive,t:Rules) -> void:
    var l:=d.load_state
    var text:=""
    var tone:=RUST
    var icon:="warning"
    if not host.journey.started:
        text="Hold the green pedal to go" if host.touch() else "Hold %s to go"%host.key_name("gas")
        tone=PINE
        icon="road"
    elif not t.leap.is_empty():
        var gap:float=t.leap.x-d.x
        text="Under it!" if absf(gap)<Rules.CATCH.x else "Catch it!"
        tone=PINE if absf(gap)<Rules.CATCH.x else RUST
        icon="check" if absf(gap)<Rules.CATCH.x else ("right" if gap>.0 else "back")
    elif l.feel and l.sway.length()>.6 and absf(l.sway.y)>absf(l.sway.x):
        # Steering does nothing for a load that hangs over the tail or the cab.
        text="Ease off the gas" if l.sway.y<.0 else "Ease off the brake"
        icon="down" if l.sway.y<.0 else "up"
    elif l.feel and l.sway.length()>.6:
        text="Steer left to catch it" if l.sway.x>.0 else "Steer right to catch it"
        icon="back" if l.sway.x>.0 else "right"
    elif t.charged and t.boosts==0 and not t.wanted:
        text="Boost: bank it all, nothing falls" if host.touch() else "%s to boost: bank it all, nothing falls"%host.key_name("brace")
        tone=PINE
        icon="flame"
    elif t.kind=="bear" and d.throttle>.1 and l.heat>.6:
        text="Let go of the gas"
        icon="quiet"
    elif t.kind=="ice" and not t.shaded:
        var gap:=t.cloud-Vector2(d.s,d.x)
        text="Back into the shade"
        icon="up" if gap.x>Rules.SHADE.y*.6 else ("down" if gap.x< -Rules.SHADE.y*.6 else ("right" if gap.y>.0 else "back"))
    elif t.kind=="fuse" and t.melt>.5 or t.kind=="glass":
        for spot in t.hay:
            var gap:float=spot.s-d.s-d.nose
            if spot.hit or gap<0.:continue
            var off:float=spot.x-d.x
            if gap>26. or t.kind=="fuse" and absf(off)<1.2 or t.kind=="glass" and absf(off)>d.width*.5+.2:break
            text="Into the puddle" if t.kind=="fuse" else "Pothole!"
            icon="right" if (off>0.)==(t.kind=="fuse") else "back"
            break
    elif t.kind=="eggs" and t.goose>-INF and d.s+d.tail-t.goose<4. and t.full<=.0:
        text="Honk   "+host.key_name("horn") if t.honk_wait<=.0 else "Faster!"
        icon="sound"
    elif signal_time>.0:
        text=pass_message
        tone=pass_color
        icon="warning" if tone==RUST else "check"
    if host.profile.prefs.captions and host.journey.audio.caption:
        hint_line(host.journey.audio.caption,Vector2(mid,h-(172. if host.touch() else 138.)))
    if t.boost>.0:return # nothing to warn about
    # The first word of a trip always shows. The rest are the driving tips from Options.
    if not text or host.journey.started and not host.profile.prefs.guide:return
    var at:=Vector2(mid,h-(112. if host.touch() else 78.))
    var width:=clampf(measure(text,26)+86.,190.,620.)
    var box:=Rect2(at-Vector2(width*.5,27.),Vector2(width,54.))
    board(box,21.,tone,tone.darkened(.33),3.,false)
    symbol(icon,box.position+Vector2(33.,27.),17.,FOAM,tone)
    text_at(text,box.get_center()+Vector2(17.,0.),26,IVORY,.5,width-66.)

## Two thumbs. Only the pedals this job has.
func _pads(t:Rules) -> void:
    _touch_control("left",Vector2(86.,h-96.),Vector2(132.,140.),"","prev",INK)
    _touch_control("right",Vector2(232.,h-96.),Vector2(132.,140.),"","next",INK)
    if t.kind=="eggs":_touch_control("horn",Vector2(w-210.,h-262.),Vector2(130.,108.),"Honk","sound",STEEL)
    if t.kind!="piano":
        _touch_control("brake",Vector2(w-210.,h-102.),Vector2(124.,136.),"Brake","down",RUST)
    # Runaway jobs lose their brakes, but still need a pedal to set off.
    _touch_control("gas",Vector2(w-74.,h-130.),Vector2(116.,192.),"Go","up",PINE)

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
