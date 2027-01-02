## The trip ends with a delivery docket or a spill. Keep the stage visible
## for photos, with the same Next and instant retry actions on every route.
extends "res://ui/twist.gd"

var itemized:=false

func new_sheet(key:String,primary:="") -> void:
    itemized=false
    super(key,primary)

## Goal fees and rank pay are banked outside the price of the job.
func _take_home(pay:Dictionary) -> int:
    return int(pay.cash)+int(pay.goal_bonus)+int(pay.rank_bonus)

func _promotion(where:Vector2,bonus:int) -> void:
    var m=host.profile.missions
    var rise:=(1.-smoothstep(.0,.32,rank_time))*32.*float(host.profile.prefs.shake)
    var p:=where+Vector2(0.,rise)
    var box:=Rect2(p-Vector2(0.,48.),Vector2(372.,96.))
    board(box,23.,TARMAC,STEEL,5.)
    print_tile(Tile.WON,p+Vector2(50.,0.),36.)
    text_at("Courier rank %d!"%(m.rank+1),p+Vector2(95.,-19.),31,IVORY,.0,255.)
    var detail:="Every tip x%.1f"%m.multiplier() if view=="paid" else "Tips x%.1f    +%d coins"%[m.multiplier(),bonus]
    text_at(detail,p+Vector2(95.,18.),24,BUTTER,.0,255.)

func _after_drive() -> void:
    round_button("photo",Vector2(w-64.,65.),"photo","Photo mode",36.)
    chip("home",Vector2(w-222.,65.),Vector2(185.,66.),"Garage","home",FOAM,COCOA,28)

func _crash() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var d:Drive=host.journey.d
    fade(true,.31,.49)
    fade(false,.44,.73)
    var said:=d.load_state.broken
    if not said:said=Rules.words(d.job,"lost")[2]
    var peak:=float(host.profile.prefs.shake)
    var pop:=1.+.09*(1.-smoothstep(.0,.21,age))*peak
    ribbon(Vector2(mid,136.),clampf(measure(said,40)*pop+126.,370.,758.),said,RUST,roundi(40.*pop))
    _road_line(d,t)
    _after_drive()
    var pay:Dictionary=host.journey.earnings
    var note:=""
    if t.rush:
        var record:="New best!" if pay.beaten else "Best %d"%host.profile.rush.best
        var drops:="1 delivery" if t.laps==1 else "%d deliveries"%t.laps
        note=drops+"    •    "+record
        if _take_home(pay)>0:note+="    •    +%s coins"%number(_take_home(pay))
    else:
        if t.tries>0 and d.lost_at>t.best_s+1.:note="New best!"
        var tips:=roundi(t.at_stake) if t.left<=0 else roundi(t.tip)+t.worth()
        if tips:
            if note:note+="    •    "
            note+="Lost %s in tips"%number(tips)
        if int(pay.goal_bonus)>0:
            if note:note+="    •    "
            note+="Goals   +%d"%pay.goal_bonus
    if note:text_at(note,Vector2(mid,197.),28,IVORY,.5,782.,false,6,TARMAC)
    var p:=Vector2(mid,h-97.)
    var help:bool=t.tries>=2 and not t.rush and not host.journey.training and d.steering_assist!=Drive.TRAINING
    var advice:="Ease off before the bend" if d.fell else _driving_tip(t.d.job)
    text_at(advice,p-Vector2(0.,94.),33,IVORY,.5,831.,false,7,TARMAC)
    if help:
        chip("guidance",p-Vector2(171.,0.),Vector2(306.,78.),"Try Training","shield",FOAM,COCOA,31,
            "Lower speed and steering help this run")
        p.x+=160.
    chip("again",p,Vector2(305.,84.),"Go again","again",BUTTER,COCOA,37)
    if not host.touch():
        var hint:="Press %s"%host.key_name("gas")
        text_at(hint,p+Vector2(0.,72.),23,IVORY,.5,294.,true,4,TARMAC)
    if rank_bonus>0:_promotion(Vector2(35.,h-328.),rank_bonus)

## A pop lands with each award note in the delivery scene.
func _receipt_stars(t:Rules,count:int,p:Vector2,motion:float) -> void:
    for i in 3:
        var center:=p+Vector2((i-1)*99.,0.)
        var radius:=48. if i==1 else 43.
        var u:=clampf((age-.185-.21*i)/.24,.0,1.) if motion>0. else 1.
        if i>=count or u<.42:print_tile(Tile.EMPTY,center,radius)
        if i<count and u>0.:
            var size:=radius*smoothstep(.0,.44,u)*(1.+.17*sin(u*PI)*motion)
            print_tile(Tile.WON,center,size)
    pill(p+Vector2(0.,78.),Vector2(297.,57.),18.,TARMAC)
    _things(t,p+Vector2(-99.,78.),21.,99.,count)

func _receipt_value(p:Vector2,label:String,value:String,record:bool,hint:="") -> void:
    text_at(label,p-Vector2(0.,29.),22,UMBER,.5,180.,true)
    text_at(value,p+Vector2(0.,8.),37,TARMAC,.5,184.)
    if hint:text_at(hint,p+Vector2(0.,45.),22,PINE if record else UMBER,.5,177.)

func _time_note(previous:float,current:float) -> String:
    if not is_finite(previous):return ""
    var gain:=previous-current
    if gain>.0:
        if gain<.01:return "New best!"
        return "%.2f s faster"%gain
    if gain==.0:return "Matched best"
    return "Best  "+race_time(previous)

## Choosing a just-won trophy equips it immediately without closing the
## receipt. A delivery can earn one job award and one lifetime star award.
func _prize_case(prizes:Array) -> void:
    var count:=mini(2,prizes.size())
    var pos:=Vector2(w-474.,h-229.)
    var box:=Rect2(pos,Vector2(440.,198.))
    board(box,24.,TARMAC,STEEL,5.)
    symbol("cup",pos+Vector2(39.,28.),17.,BUTTER,TARMAC)
    text_at("Display in the garage",pos+Vector2(229.,28.),27,IVORY,.5,328.)
    for i in count:
        var id:=int(prizes[i])
        var mark:bool=host.profile.podium==id
        var size:=Vector2(406. if count==1 else 194.,119.)
        var slot:=Rect2(pos+Vector2(17.+i*212.,56.),size)
        var p:=slot.get_center()
        var tag:="prize."+str(id)
        var lit:=register(tag,slot.grow(4.))
        var rise:=3. if down==tag else (-2. if lit else 0.)
        p.y+=rise
        slot.position.y+=rise
        var edge:=PINE if mark else CRUST
        enamel(slot,16.,FOAM if mark or lit else PAGE,edge,5.-rise,2.4,lit)
        var label:String=host.board.label(id)
        if count==2:
            stamp(id,p-Vector2(0.,17.),Vector2(112.,79.))
            text_at(label,p+Vector2(0.,37.),23,TARMAC,.5,178.)
        else:
            stamp(id,p-Vector2(122.,0.),Vector2(130.,97.))
            text_at("New keepsake",p+Vector2(53.,-22.),22,PINE,.5,199.)
            text_at(label,p+Vector2(53.,13.),29,TARMAC,.5,231.)
        if mark:
            var pin:=slot.position+Vector2(slot.size.x-18.,17.)
            dot(pin,16.,PINE)
            symbol("check",pin,11.,IVORY,PINE)

## Keep just one next goal beside a repeat delivery.
func _next_goal(p:Vector2) -> void:
    var m=host.profile.missions
    var goals:Array=m.current()
    var goal:=0
    var most:=-1.
    for i in goals.size():
        var progress:=float(m.got[i])/int(goals[i][2])
        if progress<1. and progress>most:
            most=progress
            goal=i
    var box:=Rect2(p-Vector2(0.,51.),Vector2(372.,102.))
    board(box,22.,FOAM,CRUST,5.)
    text_at("Courier rank %d"%(m.rank+1),p+Vector2(19.,-27.),23,PINE,.0,222.)
    text_at("%d/%d"%[m.got[goal],goals[goal][2]],p+Vector2(352.,-27.),23,UMBER,1.,110.)
    text_at(goals[goal][1],p+Vector2(19.,4.),24,TARMAC,.0,333.)
    bar(Rect2(p+Vector2(19.,27.),Vector2(334.,12.)),most,PINE,BISCUIT,CRUST)

# Keep the rocket and the launchpad clear until the astronaut returns.
# The same clock drives the three pings, the animation and this sign.
func _countdown() -> bool:
    var j:Journey=host.journey
    if not j.launch:return false
    var t:=j.seconds-FlightPad.IGNITION
    if j.seconds>=FlightPad.RETURN:return false
    if t>=1.67:return true
    var at:=Vector2(w-158.,h-87.)
    var size:=Vector2(242.,86.)
    pill(at,size,30.,TARMAC)
    if t<.0:
        var n:=mini(6,ceili(-t))
        var pop:=(1.-smoothstep(.0,.21,t+n))*float(host.profile.prefs.shake) if n<=3 else .0
        var p:=at+Vector2(76.,0.)
        dot(p,32.+4.*pop,BUTTER if n<=3 else IVORY)
        text_at(str(n),p,roundi(43.+4.*pop),TARMAC)
        text_at("Launch in",at-Vector2(33.,0.),32,IVORY,.5,141.)
    else:
        symbol("up",at-Vector2(81.,0.),25.,BUTTER,TARMAC)
        text_at("Liftoff!",at+Vector2(20.,0.),43,BUTTER,.5,157.)
    return true

func _extras(purse:Dictionary) -> void:
    var p:=Vector2(w-406.,h-85.)
    if purse.prizes:_prize_case(purse.prizes)
    elif purse.rank_bonus<=0:_next_goal(p)
    if purse.rank_bonus>0:
        if purse.prizes:p.y=185.
        _promotion(p,purse.rank_bonus)
    if purse.opened>=0:
        var y:=285. if purse.prizes and purse.rank_bonus>0 else 152.
        badge(Vector2(p.x+186.,y),Board.REGIONS[purse.opened]+" is open","flag",372.,PINE,IVORY,25)

func _pay_lines(purse:Dictionary) -> Dictionary:
    var rows:={"Delivery fee" if purse.first else "Repeat fee":purse.fee}
    if purse.stars_pay:rows["New stars"]=purse.stars_pay
    rows["Tip x%.1f"%purse.rate if purse.rate>1. else "Tip"]=purse.gratuity
    if purse.crew:rows["Road crew"]=purse.crew
    if purse.daily:rows["Daily delivery"]=purse.daily
    if purse.goal_bonus:rows["Goals"]=purse.goal_bonus
    if purse.rank_bonus:rows["Promotion"]=purse.rank_bonus
    return rows

func _breakdown(p:Vector2,purse:Dictionary) -> void:
    var rows:=_pay_lines(purse)
    var step:=minf(54.,298./rows.size())
    var y:=p.y+292.-step*(rows.size()-1)*.5
    dash(p+Vector2(-196.,122.),p+Vector2(196.,122.),CRUST,2.8,7.)
    for key:String in rows:
        text_at(key,Vector2(p.x-181.,y),27,COCOA,.0,227.)
        text_at(number(rows[key]),Vector2(p.x+181.,y),28,TARMAC,1.,127.)
        y+=step

func _bonus_note(purse:Dictionary) -> String:
    var bonuses:=PackedStringArray()
    if purse.goal_bonus:bonuses.append("Goals +%d"%purse.goal_bonus)
    if purse.rank_bonus:bonuses.append("Rank +%d"%purse.rank_bonus)
    if purse.daily:bonuses.append("Daily +%d"%purse.daily)
    if purse.crew:bonuses.append("Crew +%d"%purse.crew)
    if bonuses.size()>2:
        var sum:=int(purse.goal_bonus)+int(purse.rank_bonus)+int(purse.daily)+int(purse.crew)
        return "%d bonuses  +%s"%[bonuses.size(),number(sum)]
    return "     ".join(bonuses)

func _receipt_total(purse:Dictionary,center:Vector2,motion:float) -> void:
    var note:="" if itemized else _bonus_note(purse)
    var p:=center
    var area:=Rect2(center-Vector2(199.,42.),Vector2(398.,84.))
    var lit:=register("payout",area,"Hide details" if itemized else "See details")
    selected(area,19.,lit)
    var fill:=PINE if itemized else TARMAC
    soft(area,19.,fill)
    if note:
        text_at(note,center+Vector2(0.,23.),23,IVORY,.5,371.)
        p.y-=14.
    var bounce:=1.-smoothstep(.0,.22,absf(age-.88))
    coin(p-Vector2(163.,0.),23.+4.*bounce*motion)
    text_at("Total pay",p-Vector2(129.,0.),28,IVORY,.0,137.)
    text_at("+"+number(_take_home(purse)),p+Vector2(134.,0.),38,BUTTER,1.,122.)
    symbol("down" if itemized else "up",p+Vector2(165.,0.),17.,IVORY,fill)

func _summary(p:Vector2,t:Rules,result:Dictionary,purse:Dictionary,motion:float) -> void:
    _receipt_stars(t,result.stars,p+Vector2(0.,167.),motion)
    var line1:="“"+str(result.line)+"”"
    paragraph(line1,p+Vector2(0.,309.),390.,23,COCOA,.5,1.17,true,true)
    line(p+Vector2(0.,373.),p+Vector2(0.,458.),BISCUIT,2.)
    var old:=int(purse.old_tip)
    var tipped:bool=not purse.first and result.tip>old
    var best_tip:="Best  "+number(old) if not purse.first else ""
    if tipped:best_tip="Best by "+number(result.tip-old)
    var best_stamp:=_time_note(purse.old_time,result.time)
    var race:Dictionary=host.journey.invitation
    if race:
        var gap:=roundi(result.time*100.)-roundi(race.times[-1]*100.)
        best_stamp="Tied the plane" if gap==0 else "%.2f s %s"%[absf(gap)*.01,"ahead" if gap<0 else "behind"]
    if not race and purse.first and result.finale>0:
        best_tip="x2 combo  +%s"%number(result.finale)
        best_stamp="First finish"
    var row:=p+Vector2(0.,413. if not best_tip else 400.)
    _receipt_value(row-Vector2(104.,0.),"Tip",number(result.tip),tipped,best_tip)
    _receipt_value(row+Vector2(104.,0.),"Time",race_time(result.time),purse.best,best_stamp)

func _payment() -> void:
    var t:=_rules()
    if not t:
        super()
        return
    var j:Journey=host.journey
    var result:=j.stats
    var purse:=j.earnings
    var motion:=float(host.profile.prefs.shake)
    fade(true,.18,.39)
    fade(false,.20,.40)
    var left:=maxf(46.,w*.052)
    var top:=cy-332.
    var p:=Vector2(left+225.,top)
    waybill(Rect2(left,top,450.,668.),457. if itemized else 350.,PINE)
    ribbon(p+Vector2(0.,42.),399.,"Pay slip" if itemized else "Delivered!",PINE,39)
    text_at(j.job.title,p+Vector2(0.,95.),25,UMBER,.5,382.)
    if itemized:_breakdown(p,purse)
    else:_summary(p,t,result,purse,motion)
    _receipt_total(purse,p+Vector2(0.,510.),motion)
    var label:="Next job"
    if int(j.job.key)==55:label="Credits"
    elif int(j.job.key)>=1000 and int(j.job.key)<3000 and host.ticket_from not in ["garage","ledger"]:label="Freight"
    chip("retry",p+Vector2(-119.,608.),Vector2(166.,75.),"Again","again",FOAM,COCOA,29)
    chip("next",p+Vector2(96.,608.),Vector2(213.,75.),label,"right",BUTTER,COCOA,30)
    _after_drive()
    var free:=w-343.-(left+465.)
    if purse.get("letter",-1)>=0:
        var dim:=minf(238.,free)
        chip("letters",Vector2(w-343.-dim*.5,65.),Vector2(dim,68.),"Read letter","mail",BUTTER,TARMAC,28)
    elif j.visits.attraction and not itemized and free>=184.:
        var note:String=j.visits.SHOWS[j.visits.attraction]
        var dim:=minf(free,maxf(222.,measure(note,28)+79.))
        chip("visit",Vector2(w-343.-dim*.5,65.),Vector2(dim,67.),note,"play",FOAM,TARMAC,28,"Wind the key in photo mode")
    if not _countdown():
        var shop=host.profile.counter
        var slot:=Vector2(w-202.,165.)
        if not itemized or not j.race_link:_extras(purse)
        var clear:bool=purse.opened<0 and not (purse.rank_bonus and purse.prizes)
        var souvenir:int=purse.get("district_stamp",-1)
        if not itemized and souvenir>=0 and clear:
            var at:=slot-Vector2(28.,.0)
            chip("stamp_photo."+str(souvenir),at,Vector2(383.,86.),"Use stamp","photo",BUTTER,TARMAC,29)
            turn(at+Vector2(156.,.0),.12,.61)
            district_ink(souvenir)
            begin_print()
        elif not itemized and shop.can_offer(j.job.key,purse):
            shop.displayed_offer()
            chip("ad_tip",slot,Vector2(330.,78.),"Watch ad   +75 coins","coin",FOAM,COCOA,27)
        elif j.race_link and (itemized or clear):
            chip("copy_race",slot,Vector2(330.,78.),"Copy race link","mail",FOAM,COCOA,29)
