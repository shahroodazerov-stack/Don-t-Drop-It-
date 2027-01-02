## A guidance strip shares the brass case with the odometer. It replaces
## the distance bar during a manoeuvre. Nothing is drawn across the windscreen.
extends "res://ui/logbook.gd"
const Duties:=preload("res://play/rounds.gd")
const BUTTON_NAMES:={"round":"Throw","band":"Honk","hop":"Jump","salvage":"Push"}
var instruction:=""
var lamp:=""
var go_ahead:=false
var countdown:=-1.
var beats:=0

func _instrument(t,point:Vector2)->void:
    var q:Duties=t.errand
    if q.rule=="salvage":
        job_pin("salvage",point-Vector2(48.,.0),24.)
        text_at("%d / %d"%[q.good,q.due],point+Vector2(32.,-4.),29,BUTTER if q.good>=q.due else IVORY,.5,92.)
        for i in 3:
            var p:=point+Vector2(8.+24.*i,18.)
            pill(p,Vector2(20.,7.),3.,BUTTER if i<t.left else STEEL)
    elif q.rule in Duties.CALLS:
        # Ink the empty sockets as the three fares are earned. The slash
        # always means a star that can no longer be reached.
        var paid:=mini(q.good,t.left)
        for i in 3:
            var p:=point+Vector2((i-1)*55.,0.)
            if i>=t.left:
                dot(p,18.,STEEL)
                line(p+Vector2(-9.,9.),p+Vector2(9.,-9.),SKY,4.,true)
            else:
                dot(p,23.,BUTTER if i<paid else STEEL)
                job_pin(q.rule,p,20.5,i<paid)
                if i<paid:
                    dot(p+Vector2(14.,13.),10.5,IVORY)
                    symbol("check",p+Vector2(14.,13.),9.,PINE,IVORY)
    else:
        for i in 3:
            var p:=point+Vector2((i-1)*55.,-6. if q.rule=="slosh" else .0)
            job_pin(t.kind,p,21.,i<t.left)
            if i>=t.left:
                line(p+Vector2(-14.,14.),p+Vector2(14.,-14.),IVORY,3.2,true)
        if q.rule=="slosh":
            var start:=point+Vector2(-70.,22.)
            line(start,start+Vector2(140.,0.),STEEL,8.,true)
            line(start,start+Vector2(140.*clampf(1.-q.strain,.0,1.),0.),SKY if q.strain<.65 else FLAME,7.,true)

func _call(word:String,key:String,clear:=false,remaining:=-1.)->void:
    instruction=word
    lamp=key
    go_ahead=clear
    countdown=remaining

func _instruction(t)->void:
    _call("","")
    beats=0
    var q:Duties=t.errand
    if not q or not host.journey.started:return
    var d=t.d
    var guided:bool=host.profile.prefs.guide
    if d.hint.get("wait",0.)>0.:return
    if not guided and t.kind not in ["band","lookout"]:return
    var stop:=q.next()
    var side:float=stop.get("side",0.)
    var turn_to:="back" if side<0. else "right"
    var gap:=q.gap()
    var time:=gap/maxf(d.v,4.)
    var near:=gap<clampf(d.v*1.8,18.,36.)
    var touch:bool=host.touch() and not host.is_pad()
    var button:String=BUTTON_NAMES.get(q.rule,"")
    if button and not touch:button=host.key_name("horn")
    match q.rule:
        "round":
            if q.cue():_call("Throw!" if touch else button+" to throw","sound",true,gap/14.)
            elif gap<27.:
                if q.on_side():_call("Basket ahead","pin",true)
                else:_call("To the basket",turn_to)
        "local":
            var stopping:=q.stopping_distance()
            var line_up:=gap<=stopping+maxf(3.,d.v*.41)
            if q.in_bay() and d.v<=2.7/q.difficulty():_call("Hold here","down",true,q.slow/.28)
            elif gap< -q.bay_length()+.35:_call("Pull ahead","up")
            elif line_up and d.v>=1.6:_call("Brake for pickup","down")
            elif gap>q.bay_length() and gap<12. and d.v<1.6 and q.on_side():_call("Roll forward","up",true)
            elif gap<maxf(25.,stopping+13.) and not q.on_side():_call("Into the bay",turn_to)
            elif gap<maxf(25.,stopping+8.):_call("Pickup ahead","pin",true)
        "band":
            if q.clock<0.:return
            beats=q.beat+1
            var beat_time:float=stop.tempo
            var where:=clampf(q.clock/(beat_time*2.),0.,1.)
            if q.cue():_call("Honk!" if touch else button+" to play","sound",true,where)
            else:_call("One" if beats==1 else "Two","musical",false,where)
        "lookout":
            if q.clock>=0.:
                if q.clock>=q.opening_time():_call("Stay still","eye",absf(d.v)<1.,1.-(q.clock-q.opening_time())/q.SHUT)
                else:_call("Brake!","down",false,1.-q.clock/q.opening_time())
        "hop":
            if q.cue():_call("Jump!" if touch else button+" to jump","up",true,time/.73)
            elif d.jumping:return
            elif near:
                if d.v<3.:_call("Get moving","up")
                else:_call("Hurdle ahead","clock",true)
        "span":
            if not near:return
            if d.x*side>=q.opening()+.045:_call("Keep this line","check",true)
            else:_call("Through the gap",turn_to)
        "sail":
            if gap<16. and gap> -q.GUST+4.:
                var icon:="right" if side<0. else "back"
                if gap>.0:_call("Gust ahead",icon)
                elif d.x*side< -q.wind_limit()*.54:_call("Ease up","road",true)
                else:_call("Into the wind",icon,false,1.+gap/q.GUST)
        "slosh":
            if q.risk>.26 and d.v>5.:_call("Let go and coast","quiet")
        "dynamo":
            if not near:return
            if q.progress>=q.copper():_call("Charged","check",true,1.)
            elif gap>2.8 and not q.contact():_call("Line up",turn_to)
            elif gap>2.8:_call("Copper ahead","road",true)
            elif d.v<3.:_call("Get moving","up")
            elif not q.contact():_call("Back on the strip","back" if d.x>q.wire(stop,-gap) else "right",false,q.progress/q.copper())
            elif d.throttle>.05 or d.braking:_call("Let go to charge","quiet",false,q.progress/q.copper())
            elif stop.turn!=.0 and gap<2.:_call("Follow the bend","back" if stop.turn<0. else "right",true,q.progress/q.copper())
            else:_call("Keep coasting","quiet",true,q.progress/q.copper())
        "salvage":
            var object:=q.scrap()
            if not object or object.s-d.s>24.:return
            if q.repel() and object.type=="iron":_call("Pushing away","check",true)
            elif q.cue():_call("Push!" if touch else button+" to repel","sound")
            elif object.type=="iron":_call("Bike ahead","back" if object.x>0. else "right")
            else:_call("Get the tool","back" if object.x<0. else "right",true)

func _signal_strip(p:Vector2,width:float)->void:
    var fill:=PINE if go_ahead else RUST
    var icon_x:=p.x-width*.5+31.
    soft(Rect2(p-Vector2(width*.5,24.),Vector2(width,48.)),7.,fill)
    var y:=p.y-3. if countdown>=0. else p.y
    if beats:
        for i in 3:
            var center:=Vector2(icon_x+i*31.,y)
            var lit:=i<beats or i==2 and go_ahead
            dot(center,13.,BUTTER if lit else INK)
            if i<2:text_at(str(i+1),center,21,INK if lit else IVORY)
            else:symbol("sound",center,11.,TARMAC if lit else IVORY)
    else:
        symbol(lamp,Vector2(icon_x,y),18.,IVORY,fill)
    var room:=width-(129. if beats else 62.)
    text_at(instruction,Vector2(p.x+(53. if beats else 21.),y),29,IVORY,.5,room)
    if countdown>=0.:
        var a:=p+Vector2(10.-width*.5,18.)
        line(a,a+Vector2(width-20.,.0),INK,5.,true)
        var amount:=clampf(countdown,.0,1.)
        if amount>0.:line(a,a+Vector2((width-20.)*amount,.0),BUTTER,5.,true)
