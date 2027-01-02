## A guidance strip shares the brass case with the odometer. It replaces
## the distance bar during a manoeuvre. Nothing is drawn across the windscreen.
extends "res://ui/logbook.gd"
const Duties:=preload("res://play/rounds.gd")
const BUTTON_NAMES:={"round":"Throw","band":"Honk","hop":"Jump","salvage":"Push","kettle":"Pop","sling":"Pull","crane":"Lock","coil":"Flip"}
var instruction:=""
var lamp:=""
var go_ahead:=false
var countdown:=-1.
var beats:=0

func _instrument(t,point:Vector2)->void:
    var q:Duties=t.errand
    if q.race:
        var first:=q.race.place==1
        job_pin(q.rule,point-Vector2(51.,.0),24.)
        text_at(["","1st","2nd","3rd"][q.race.place],point+Vector2(27.,-5.),33,BUTTER if first else IVORY,.5,91.)
        for i in 3:
            dot(point+Vector2(3.+24.*i,18.),5.,BUTTER if i<t.left else STEEL)
    elif q.due>0:
        job_pin(q.rule,point-Vector2(48.,.0),24.)
        text_at("%d / %d"%[q.good,q.due],point+Vector2(32.,-4.),29,BUTTER if q.good>=q.due else IVORY,.5,92.)
        var stars:int=mini(t.left,q.servings()) if q.rule!="salvage" else t.left
        for i in 3:
            var p:=point+Vector2(8.+24.*i,18.)
            pill(p,Vector2(20.,7.),3.,BUTTER if i<stars else STEEL)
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
    if not guided and t.kind not in ["band","lookout","kettle","stars","roost","colt","sling","crane","coil"]:return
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
        "coil":
            if not stop:return
            if q.field.switching():_call("Turning","clock",false,q.field.elapsed/q.field.duration)
            elif q.cue():_call(button,"sound")
            else:_call("Set","check",true)
        "crane":
            if not stop:return
            if q.motor.gap(q)>q.motor.LEAD:
                if q.index>0 and d.time-q.stops[q.index-1].time<.94 and q.stops[q.index-1].success:
                    _call("Awake!","star",true)
                return
            if q.motor.release:_call("Let go","up")
            elif q.motor.locked:
                if q.cue():
                    var approach:=ceili(q.motor.gap(q)-Duties.Slew.THROUGH*.5)
                    _call("Hold %d m"%approach if approach>0 else "Charging","check",true,q.progress)
                else:_call("Let go","up")
            elif q.cue():_call("Hold "+button,"check",true)
            elif q.motor.gap(q)<13.:_call("Brake","down")
            else:_call("Watch","clock")
        "sling":
            var cat:=q.lunch
            if cat.flying:return
            if q.index>0 and d.time-q.stops[q.index-1].time<1.08:
                if q.stops[q.index-1].success:_call("Caught!","check",true)
                elif is_finite(q.stops[q.index-1].throw_at):_call("Too short" if cat.short else "Too far","clock")
                else:_call("Missed the lift","clock")
            elif cat.armed:
                if cat.ready():_call("Let go!","up",true)
                elif cat.target<cat.reach and cat.elapsed>=cat.FIRST:_call("Too far","clock")
                else:_call("Hold","clock")
            elif gap<39.87:_call("Hold "+button,"sound",true)
            elif guided and gap<55.:_call("Lift ahead","road")
        "flurry":
            if d.time-q.globe.click<.26:_call("Snow!","star",true,1.)
            elif q.globe.latched:_call("Steady","check",true,q.progress)
            elif guided and q.good<q.due:
                if q.globe.side<0.:_call("Steer left","back",false,q.progress)
                else:_call("Steer right","right",false,q.progress)
        "colt":
            var f:=q.foal
            if q.good==q.due:return
            if f.calm>.0:_call("Carrot!","star",true,q.progress)
            elif f.fright>.0:_call("Give him room","down",false,q.progress)
            elif guided and f.cue(d)<0:_call("Ease off","down",false,q.progress)
            elif guided and f.cue(d)>0:_call("Catch up","up",false,q.progress)
            elif f.happy>.23:_call("Good boy!","star",true,q.progress)
            else:_call("Good pace" if f.open else "Match his pace","road",f.open,q.progress)
        "roost":
            var flock:=q.roost
            if flock.count>0:
                if flock.slow:_call("Pick up speed","up",false,flock.warning)
                elif flock.waiting:_call("Off the brake","up",false,flock.warning)
                elif flock.warning>.54:_call("Brake now!","down",true,flock.warning)
                elif guided:_call("Tap Brake","down",true,flock.warning)
            elif d.time-flock.snapped<.687:
                _call(["","Shoo!","Two at once!","Three at once!","Whole flock!"][mini(4,flock.taken)],"star",true)
            elif d.time-flock.nipped<.84:_call("Stole a tooth!","clock")
        "premiere":
            var rival:=q.race.leader
            if not rival:
                if q.race.watch>.0:_call("In the lead","star",true)
                return
            var rival_name:="cab" if rival.id==1154 else "coupe"
            var out:="right" if rival.side<.0 else "back"
            if q.race.launch>.0:_call("Slipstream!","up",true,q.race.launch/q.race.OUT)
            elif rival.lead(d)<.0:_call("Hold your line","road",true)
            elif rival.ready:_call("Pull out",out,true)
            elif rival.lead(d)<5. and d.x*rival.side>-.98:_call("Pass the "+rival_name,out)
            elif q.race.behind:_call("Keep close","road",true,q.race.charge/q.race.SLIP)
            elif rival.lead(d)<19.:_call("Overtake",out,true)
            else:_call("Catch the "+rival_name,"up")
        "stars":
            if d.time-q.snapped<.746:
                _call("The Hare!" if q.good>=q.due else "Got one!","star",true,1.)
                return
            if q.good>=q.due:return
            var mph:bool=host.profile.prefs.unit==1
            var pace:="%d %s"%[roundi(q.sight()*(2.23694 if mph else 3.6)),"mph" if mph else "km/h"]
            var exposure:=q.progress/q.expose()
            if q.still():_call("Hold "+pace,"star",true,exposure)
            elif d.v<q.sight():_call("Up to "+pace,"up",false,exposure)
            else:_call("Slow to "+pace,"down",false,exposure)
        "kettle":
            if d.time-q.cooked<.92:
                _call(["Scorched!","One bag","Double batch!"][q.batch],"check" if q.batch else "clock",q.batch>0)
            elif q.progress>=q.butter():_call("Pop two!" if touch else button+" for two!","star",true,q.progress)
            elif q.cue():_call("Pop!" if touch else button+" to pop","sound",true,q.progress)
            elif guided and q.good<q.due:_call("Drive to heat" if q.progress<.38 else "Wait for green","clock",false,q.progress)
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
        "shoal":
            if gap>31.:return
            var remaining:=q.splash_in(stop)
            var wait:float=1.-remaining/stop.tempo
            var behind:float=gap-d.v*remaining
            var limit:=q.net().y*.73
            if not q.under_ring(stop) and (remaining>.85 or absf(behind)<limit):
                _call("Into the ring","back" if d.x>stop.x else "right",false,wait)
            elif stop.release<0.:_call("Watch the fish","eye",true)
            elif behind>limit:_call("Speed up","up",false,wait)
            elif behind< -limit:_call("Slow down","down",false,wait)
            else:_call("On course","check",true,wait)
        "relay":
            if not near:return
            var mph:bool=host.profile.prefs.unit==1
            var pace:="%d %s"%[roundi(stop.speed*(2.23694 if mph else 3.6)),"mph" if mph else "km/h"]
            var load:=q.progress/q.transfer()
            var direction:=q.direction(stop)
            var apart:=q.under_way(stop) and absf(q.trolley(stop)-d.s)>q.reach()
            match direction:
                "check":_call("Hold steady","check",true,load)
                "right","back":_call("Beside the cart",direction,false,load)
                "down":_call("Let it catch up" if apart else "Slow to "+pace,"down",false,load)
                "up":_call("Catch up" if apart else "Up to "+pace,"up",false,load)
                "road":_call("Keep rolling" if apart else "Hold "+pace,"road",true,load)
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
