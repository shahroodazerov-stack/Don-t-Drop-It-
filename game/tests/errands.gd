## Exercise both sides of every new rule, without a renderer, a pilot
## or a save file. Run with --headless --path game -s res://tests/errands.gd
extends "res://tests/handmade.gd"
const Work:=preload("res://play/errands.gd")
const Duties:=preload("res://play/rounds.gd")
var checks:=0
var failures:=0

func check(ok:bool,text:String)->void:
    checks+=1
    if ok:return
    failures+=1
    print("ISSUE ",text)

func _init()->void:
    survey()
    roadworks()
    baskets()
    basket_lanes()
    halts()
    handoffs()
    ice_fishing()
    rhythm()
    barriers()
    jump()
    gusts()
    coast()
    glass()
    watch()
    kettle()
    stargazing()
    picture_race()
    chatterbox()
    iron()
    print("Errands: ",checks," checks, ",failures," issues")
    quit(int(failures>0))

func survey()->void:
    var catalog:={}
    for start in range(0,board.display.size(),12):
        var variety:={}
        var places:={}
        var page:=board.display.slice(start,start+12)
        for card in page:
            check(not catalog.has(card.key) and card in board.extra,"one card per order")
            catalog[card.key]=true
            variety[card.twist]=true
            places[card.zone]=true
        check(variety.size()>=mini(page.size(),11),"mix of jobs on page "+str(start))
        check(places.size()==7,"all districts on page "+str(start))
    check(catalog.size()==board.extra.size(),"entire freight catalog")
    var jobs:={}
    var seen:={}
    var busiest:=0
    var label:Dictionary={}
    for k in Work.TRAYS:
        check(Work.label(k)!="" and not label.has(Work.label(k)),"distinct freight drawer label "+k)
        label[Work.label(k)]=1
    for rule in Work.FREIGHT:
        for cargo in Work.FREIGHT[rule]:
            check(cargo not in seen,"two jobs on the same ticket "+str(cargo))
            seen[cargo]=1
    for job in board.all.values():
        var k:String=job.twist
        if job.key>=1000 and job.key<3000:
            jobs[k]=jobs.get(k,0)+1
            busiest=maxi(busiest,jobs[k])
            check(k in Work.TRAYS,"searchable freight "+str(job.key))
            if job.key in [1360,1362,1367]:
                check(k=="strap" and job.kind=="haunt","rattling cargo "+str(job.key))
        if k not in Work.TEXT:continue
        var d:=make(job)
        var q:Duties=d.twist.errand
        var r:=d.route
        check(q!=null and q.rule==k,"rule "+str(job.key))
        if k=="flurry":
            check(q.globe and q.stops.is_empty() and q.due==12 and r.bays.is_empty(),"snow globe")
            continue
        if k=="colt":
            check(q.foal and q.stops.is_empty() and q.due==8 and r.bays.is_empty(),"pinewood escort")
            continue
        if k=="roost":
            check(q.roost and q.stops.is_empty() and q.due==11 and r.bays.is_empty(),"museum delivery")
            continue
        if k=="premiere":
            check(q.race and q.race.cars.size()==2 and q.stops.is_empty() and r.bays.is_empty(),"cinema grid")
            continue
        if k=="stars":
            check(q.due==6 and q.stops.is_empty() and q.sight()>0.,"six points, no stops")
            continue
        if k=="kettle":
            check(q.due==8 and q.stops.is_empty() and r.bays.is_empty(),"heat from wheels, no stops")
            continue
        if k=="salvage":
            check(q.due>0 and q.due<=d.world.tools,"available tools")
            continue
        check(q.stops.size()>=3 and q.stops.size()<=10,"site count "+str(job.key))
        if k in Duties.CALLS:check(q.stops.size()==4,"three chances and one spare")
        var prev:float=r.start
        var locations:=[]
        for i in q.stops.size():
            var point:=q.stops[i]
            check(point.n==i and point.s>prev+12. and point.s<r.finish-15.,"station spacing "+str(job.key))
            prev=point.s
            locations.append(point.s)
            check(absf(point.side)==1. and absf(point.x)<r.width(point.s),"valid lane "+str(job.key))
            if k=="sail":
                for piece in r.stretches:
                    if piece.id in [644,645,1254,651,653,657]:
                        check(point.s+q.GUST+16.<piece.a or point.s>piece.b+7.,"unguarded gust "+str(job.key))
            if k=="span":
                check(q.opening()<r.width(point.s)-d.width*.48,"gate admits the loaner "+str(job.key))
        d.again()
        for i in q.stops.size():
            check(locations[i]==q.stops[i].s and not q.stops[i].hit,"same street on retry")
    check(jobs.size()==Work.TRAYS.size() and busiest*6<board.extra.size(),"variety across freight")

## Look at the built roads. A timetable in the road book is easy to
## lose when another rule clears a run for a jump or a speed test.
func roadworks()->void:
    for key in [1269,1290,1295,1300]:
        var d:=make(board.all[key])
        var expected:int={1269:694,1290:1222,1295:694,1300:1224}[key]
        var found:=false
        for gate in d.world.gates:
            if gate.id!=expected:continue
            found=true
            var s:=float(gate.s)
            check(s-d.route.start>46. and d.route.finish-s>36.,"space around crossing "+str(key))
            d.world.advance(DT,s-48.,16.)
            check(not gate.running,"idle crossing")
            d.world.advance(DT,s-42.,16.)
            check(gate.running and gate.value==.0,"warning before opening")
            for frame in ceili(gate.duration/DT):d.world.advance(DT,s-6.,.0)
            check(gate.value>=.999 and not gate.passed,"gate opens for stopped driver")
            d.world.advance(DT,gate.clear+4.,6.)
            check(gate.passed,"gate behind the load")
            d.again()
            check(not gate.passed and not gate.running and gate.value==.0,"gate resets for retry")
        check(found,"missing crossing "+str(key))
    for key in [1293,1328]:
        var d:=make(board.all[key])
        var found:=false
        for item in d.world.obstacles:
            if item.id!=(1265 if key==1293 else 1246):continue
            found=true
            check(item.type==("park" if key==1293 else "puddle"),"mill or water main")
            check(item.s>d.route.start+45. and item.s<d.route.finish-39.,"work area outside depots")
        check(found,"missing roadworks "+str(key))

func approach(d:Drive,gap:float)->void:
    var q:Duties=d.twist.errand
    d.s=q.next().s-gap
    d.x=q.next().x
    d.time+=DT
    q.input(false)

func handoffs()->void:
    for key in [11,33]:
        var d:=make(board.all[key])
        var t=d.twist
        var q:Duties=t.errand
        var cart:=q.next()
        approach(d,6.)
        d.time+=7.
        q.step(t,DT)
        check(cart.release<0. and q.trolley(cart)==cart.s,"cart waits on latch")
        approach(d,q.STARTER-.05)
        q.step(t,DT)
        check(q.wait_for_clear() and cart.release>=0.,"approach starts cable before the truck is alongside")
        d.v=cart.speed+3.
        check(q.direction(cart)=="down","no call to speed up while ahead of the starting pawl")
        d.time+=.64
        check(is_equal_approx(q.trolley(cart)-cart.s,.32*cart.speed),"trolley acceleration")
        d.s=q.trolley(cart)
        d.v=cart.speed
        d.x=-cart.x
        q.step(t,DT)
        check(q.progress==0. and q.direction(cart)==("right" if cart.side>0. else "back"),"pull up on the cart side")
        d.x=cart.x
        d.v=cart.speed+q.margin()+.26
        q.step(t,DT)
        check(q.progress==0. and q.pedal(cart)<0,"running ahead")
        d.v=cart.speed-q.margin()-.26
        q.step(t,DT)
        check(q.progress==0. and q.pedal(cart)>0,"lagging behind")
        d.v=cart.speed
        for k in 20:
            d.time+=DT
            d.s=q.trolley(cart)
            q.step(t,DT)
        var starting:=q.progress
        d.x=-cart.x
        for k in 3:
            d.time+=DT
            q.step(t,DT)
        check(starting>.25 and q.progress==starting,"small correction doesn't empty the cart")
        d.x=cart.x
        for k in 60:
            d.time+=DT
            d.s=q.trolley(cart)
            q.step(t,DT)
        check(q.index==1 and q.good==1 and q.exact==1 and cart.success,"one smooth exchange")
        check(q.trolley(cart)>cart.from+1.,"skip rolls with the load")
        for k in 2:
            cart=q.next()
            approach(d,3.)
            d.v=.0
            q.step(t,DT)
            d.time+=8.
            q.step(t,DT)
            check(cart.hit and not cart.success and t.left==3-k,"unused cart runs out of track")
        d.again()
        cart=q.next()
        check(q.index==0 and cart.release<0. and q.progress==0.,"all pulleys latched again")
        approach(d,-q.RAIL-1.)
        q.step(t,DT)
        check(q.bad==1 and q.index==1,"blast past the trolley")

func ice_fishing()->void:
    var d:=make(board.all[26])
    var t=d.twist
    var q:Duties=t.errand
    var offsets:=[Vector2(.0,.0),Vector2(1.05,.0),Vector2(.0,1.01),Vector2(-.85,.92)]
    var lengths:={}
    for i in 4:
        var stop:=q.next()
        approach(d,q.CAST+1.)
        q.step(t,DT)
        check(stop.release<0. and q.splash_in(stop)==stop.tempo,"wait for truck")
        check(d.route.road(stop.s).id==629,"clear banks on both sides")
        lengths[q.to_hoop(stop)]=true
        d.v=q.to_hoop(stop)
        approach(d,q.CAST)
        q.step(t,DT)
        check(stop.release==d.time and q.wait_for_clear(),"seal flips at the mark")
        d.time+=stop.tempo-DT*.56
        q.step(t,DT)
        check(not stop.hit,"wait for the bottom of the arc")
        d.time+=DT
        var pos:Vector2=offsets[i]*q.net()
        d.x=stop.x+pos.x
        d.s=stop.s+pos.y+d.v*DT*.44
        q.step(t,DT)
        check(stop.hit and stop.success==(i==0 or i==3),"one catch at the waterline")
    check(lengths.size()==4 and q.good==2 and t.left==2,"four throws, two returns")
    d.again()
    check(q.next().release<0. and q.index==0 and q.bad==0,"seals back on station")

func baskets()->void:
    var d:=make(board.all[2])
    var t=d.twist
    var q:Duties=t.errand
    approach(d,8.)
    d.x*=-1.
    q.input(true)
    q.step(t,DT)
    check(q.good==0 and q.late>0.,"off side")
    d.x*=-1.
    for k in 56:
        q.input(true)
        q.step(t,DT)
    check(q.good==0,"held horn cannot spam deliveries")
    q.input(false)
    q.input(true)
    q.step(t,DT)
    check(q.good==1 and q.stops[0].success,"release and throw")
    for n in 3:
        approach(d,.0)
        t.boost=2.
        q.step(t,DT)
    check(q.bad==3 and t.left==1 and d.state==Drive.RUNNING,"speed alone earns no baskets")
    d.again()
    check(q.index==0 and q.good==0 and q.bad==0 and not q.pressed,"clean basket retry")
    for n in 4:
        approach(d,-.1)
        q.step(t,DT)
        if n==0:check(t.left==3,"first miss has a spare")
    check(t.left==0 and d.state==Drive.FAILED,"empty route cannot pass")

# Aim for the chalk, tap once. Even the hover truck must be able to
# throw without hanging over the shoulder. The trailer has to get there
# in one approach, without steering the hitch into the hedge.
func basket_lanes()->void:
    var seen:=0
    for job in board.all.values():
        if job.twist!="round":continue
        for truck in Board.STOCK:
            var plan:=Depot.Factory.duplicate()
            plan.truck=truck
            var spec:=depot.resolve(job,plan)
            if spec.truck!=truck:continue
            var road:=Course.new(db,job,spec)
            var d:=Drive.new(road,depot.tune(job,spec),Drive.CLASSIC)
            var q:Duties=d.twist.errand
            for stop in q.stops:
                var at:=float(stop.s)-8.
                var ink:=q.edge(stop)
                var label:="%d/%d/%d"%[job.key,truck,stop.n]
                check(ink<=absf(stop.x)-.159 and ink+.219<=road.width(at)-d.width*.5,"room to throw "+label)
                if road.wide:check(ink<1.39,"inside tractor turning radius "+label)
                d.s=at
                d.x=stop.side*(ink-.01)
                check(is_equal_approx(q.edge(),ink) and not q.cue(),"wait at the paint "+label)
                d.x+=stop.side*.02
                check(q.cue(),"throw at the paint "+label)
                q.input(true)
                q.step(d.twist,DT)
                q.input(false)
                seen+=1
    check(seen>800,"include alternate trucks")

func halts()->void:
    var d:=make(board.all[47])
    var t=d.twist
    var q:Duties=t.errand
    approach(d,.0)
    d.v=8.
    for i in 24:q.step(t,DT)
    check(q.good==0,"passing at speed")
    d.v=.0
    for i in 7:q.step(t,DT)
    check(q.good==0 and t.pedals(.0,1.)==Vector2.ZERO,"stay to load without reversing")
    for i in 11:q.step(t,DT)
    check(q.good==1 and t.pedals(.0,1.)==Vector2.DOWN,"release reverse after pickup")
    approach(d,.0)
    d.x*=-1.
    for i in 26:q.step(t,DT)
    check(q.good==1,"cannot collect from another lane")

func rhythm()->void:
    var d:=make(board.all[13])
    var t=d.twist
    var q:Duties=t.errand
    approach(d,.0)
    var interval:float=q.next().tempo
    var cues:=[]
    for i in 120:
        q.input(q.clock+DT>=2.*interval)
        q.step(t,DT)
        for note in d.requests:
            if note[0]=="knock":cues.append(note[1])
        d.requests.clear()
        if q.index>0:break
    check(q.good==1 and q.exact==1 and cues==[0,1,2],"answer the two knocks on beat three")
    approach(d,.0)
    for i in 160:
        q.input(true)
        q.step(t,DT)
    check(q.bad==1,"continuous honk misses the beat")

func barriers()->void:
    var d:=make(board.all[7])
    var q:Duties=d.twist.errand
    approach(d,.0)
    d.x=q.next().side*(q.opening()+.1)
    q.step(d.twist,DT)
    check(q.good==1,"clear the arm")
    approach(d,.0)
    d.x=-q.next().side
    d.v=10.
    q.step(d.twist,DT)
    check(d.v<9. and q.bad==1 and d.twist.left==2,"gate takes speed and a star")

func jump()->void:
    var d:=make(board.all[22])
    var q:Duties=d.twist.errand
    approach(d,6.)
    d.v=12.
    q.input(true)
    q.step(d.twist,DT)
    check(d.zrate>0. and d.jumping,"new press launches truck")
    d.lift=q.jump_height()+.05
    approach(d,.0)
    q.step(d.twist,DT)
    check(q.good==1,"clear the hurdle")
    d.lift=.0
    approach(d,.0)
    q.step(d.twist,DT)
    check(q.bad==1 and d.twist.left==2,"both wheels on the ground")

func gusts()->void:
    var d:=make(board.all[18])
    var q:Duties=d.twist.errand
    var t=d.twist
    approach(d,2.)
    check(q.wind()==0.,"still air on approach")
    for k in 2:
        var station:float=q.next().s
        var side:float=q.next().side
        for i in 51:
            d.s=station+.5*i
            d.x=2.42*k
            if i==23:check(q.wind()*side>0.,"streamer points downwind")
            q.step(t,DT)
    check(q.good==1 and q.bad==1 and q.strain==.0,"stay centered for the entire gust")

func coast()->void:
    var d:=make(board.all[41])
    var q:Duties=d.twist.errand
    var t=d.twist
    approach(d,1.)
    q.step(t,DT)
    var at:float=q.next().s
    d.throttle=1.
    d.s=at+2.
    q.step(t,DT)
    check(q.progress==.0,"power needs freewheeling")
    d.throttle=.0
    d.s=at+4.
    q.step(t,DT)
    var once:=q.progress
    for k in 4:
        d.s=at+1.
        q.step(t,DT)
        d.s=at+4.
        q.step(t,DT)
    check(once>0. and q.progress==once,"no charge for backing up")
    d.x*=-1.
    d.s=at+16.
    q.step(t,DT)
    check(q.bad==1,"missed the winding")
    approach(d,1.)
    q.step(t,DT)
    for i in 97:
        d.s+=.18
        q.step(t,DT)
    check(q.good==1,"full contact")

func glass()->void:
    var d:=make(board.all[21])
    var q:Duties=d.twist.errand
    var t=d.twist
    d.lateral=15.
    d.v=9.
    d.throttle=1.
    for i in 47:
        d.time+=DT
        q.step(t,DT)
    check(q.wave.x>.0 and q.strain>0.,"real overflow")
    d.lateral=.0
    d.throttle=.0
    var strain:=q.strain
    for i in 224:
        d.time+=DT
        q.step(t,DT)
    check(q.wave.length()<.03 and q.strain<strain,"damping returns with coasting")
    d.again()
    check(q.wave==Vector2.ZERO and q.strain==.0 and q.dip()==.0,"a clean glass")
    t.drop("slosh")
    var first:=q.dip()
    d.grace=.0
    t.drop("slosh")
    check(q.dip()>first and first>.0,"each spill leaves more room below the lip")
    d.again()
    check(q.dip()==.0,"refill on retry")

func watch()->void:
    var d:=make(board.all[14])
    var q:Duties=d.twist.errand
    for k in 2:
        approach(d,.0)
        d.v=2.*k
        for i in 260:
            q.step(d.twist,DT)
            if q.index!=k:break
    check(q.good==1 and q.bad==1,"only motion with open eyes counts")

func iron()->void:
    var d:=make(board.all[32])
    var q:Duties=d.twist.errand
    var t=d.twist
    q.input(true)
    check(q.repel(),"repel")
    d.emit("repelled",{})
    q.step(t,DT)
    d.requests.clear()
    check(t.left==3,"repelled iron doesn't hurt")
    d.emit("magnet",{"type":"iron"})
    q.step(t,DT)
    d.requests.clear()
    check(t.left==2 and q.iron==1,"bicycle caught")
    d.again()
    check(not q.repel() and q.iron==0,"discharge on retry")
    d.s=d.route.finish
    q.step(t,DT)
    check(t.left==0 and d.state==Drive.FAILED,"empty magnet cannot pass")
    for delivered in range(1,q.due+2):
        d.again()
        d.s=d.route.finish
        q.good=delivered
        q.step(t,DT)
        check((t.left==3)==(delivered>=q.due),"only a full counter pays three stars")

func kettle()->void:
    var d:=make(board.all[36])
    var q:Duties=d.twist.errand
    var t=d.twist
    q.input(true)
    q.step(t,DT)
    check(q.good==0 and q.progress==0. and not q.cue(),"cold tap")
    d.s+=q.PAN[0]*.776
    q.input(true)
    q.step(t,DT)
    check(q.good==0 and q.cue(),"no automatic serving from a held button")
    var heat:=q.progress
    d.s-=10.
    q.input(false)
    q.step(t,DT)
    d.s+=10.
    q.step(t,DT)
    check(is_equal_approx(q.progress,heat),"reverse cannot fill the tub")
    q.input(true)
    q.step(t,DT)
    check(q.good==1 and q.batch==1 and q.servings()==1,"one on green")
    q.input(false)
    d.s+=q.PAN[1]*.936
    q.step(t,DT)
    q.input(true)
    q.step(t,DT)
    check(q.good==3 and q.batch==2 and q.exact==2,"two in butter")
    d.s+=q.PAN[2]+.1
    q.step(t,DT)
    check(q.good==3 and q.batch==0 and q.bad==1 and q.progress==.0,"a scorched batch costs time")
    d.again()
    check(q.progress==.0 and q.batch==-1 and q.bad==0 and q.exact==0,"wipe down the kettle")
    for count in range(10):
        d.again()
        q.good=count
        d.s=d.route.finish
        q.step(t,DT)
        var limit:=3 if count>=8 else (2 if count>=4 else int(count>0))
        check(t.left==limit and (count==0)==(d.state==Drive.FAILED),"seats served %d"%count)

func stargazing()->void:
    var d:=make(board.all[37])
    var t=d.twist
    var q:Duties=t.errand
    var opening:=q.aperture()
    d.v=q.sight()
    d.s+=7.
    q.step(t,DT)
    check(q.still() and q.progress==7.,"in focus")
    d.s-=4.
    q.step(t,DT)
    d.s+=4.
    q.step(t,DT)
    check(q.progress==7.,"winding back cannot fill a plate")
    d.v+=opening+.1
    d.s+=3.
    q.step(t,DT)
    check(not q.still() and q.progress<7. and q.progress>2.,"a little blur")
    var soft:=q.progress
    t.boost=2.
    d.s+=7.
    q.step(t,DT)
    check(q.still() and t.push()==.0 and q.progress>soft+7.,"focus widens the field and shortens the exposure")
    d.again()
    check(q.progress==.0 and q.snapped==-INF and q.good==0,"fresh plate")
    for k in q.due:
        d.v=q.sight()
        check(q.still(),"aim at star %d"%k)
        d.s+=q.expose()+.04
        q.step(t,DT)
        check(q.good==k+1 and q.exact==q.good,"advance one star %d"%k)
        if k==0:check(q.aperture()<opening,"wider first field")
    check(not q.still() and q.servings()==3,"six exposures complete the chart")
    d.s=d.route.finish
    q.step(t,DT)
    check(q.good==q.due and t.result().errand.total==6,"stars cannot be milked for tips")
    d.again()
    d.s=d.route.finish
    q.step(t,DT)
    check(t.left==0 and d.state==Drive.FAILED,"no stars found")

func picture_race()->void:
    var d:=make(board.all[42])
    var t:=d.twist
    var q:Duties=t.errand
    var race:=q.race
    check(race.place==3 and race.cars[0].x<0. and race.cars[1].x>0.,"opposite lanes")
    for manual in [false,true]:
        d.again()
        var cab:=race.cars[0]
        check(race.launch==0. and race.pulls==0 and cab.s==cab.origin and not cab.ready,"grid on retry")
        d.x=cab.x
        for k in 62:
            d.v=cab.v+6.
            d.s=cab.s+cab.tail-d.nose-8.
            d.time+=DT
            race.advance(d,d.s-DT*d.v,DT)
        check(race.behind and cab.ready and race.launch==0.,"tow stored")
        d.x=1.67
        d.input_axis=1. if manual else .0
        race.advance(d,d.s,DT)
        check((race.assist()>0.)==manual and cab.spent==manual,"driver chooses when to pull out")
        d.input_axis=0.
        for k in 110:race.advance(d,d.s,DT)
        check(race.assist()==0. and race.pulls==int(manual),"one tug per car")
    # Meet on the line at unequal speeds. The faster of two vehicles
    # at the end of a simulation step need not be the first across.
    for delay:float in [.2,.8]:
        d.again()
        var cab:=race.cars[0]
        cab.s=d.route.finish-delay*DT*15.
        cab.v=15.
        d.time=23.
        d.v=9.
        d.x=1.72
        d.s=d.route.finish+DT*4.5
        race.advance(d,d.s-DT*d.v,DT)
        race.finish(d,t,q)
        check(is_equal_approx(race.stamp,23.-DT*.5) and cab.time<23.,"fractional crossing times")
        check(race.place==(2 if delay<.5 else 1) and t.left==4-race.place,"finish by time")
    d.again()
    var first:=race.cars[0]
    first.v=4.
    d.v=17.
    d.x=first.x
    d.s=first.s+first.tail-d.nose-.146
    race.advance(d,d.s-d.v*DT,DT)
    race.finish(d,t,q)
    check(t.left==2 and first.clipped and d.v<4.,"broken bulb and loss of speed")
    d.again()
    check(t.left==3 and race.brushes==0 and not is_finite(race.stamp),"fresh bulbs")

func chatterbox()->void:
    var d:=make(board.all[43])
    var t:=d.twist
    var q:Duties=t.errand
    var flock:=q.roost
    check(flock.birds.size()==13 and flock.speed>0. and not flock.waiting,"no stowaways")
    d.v=4.
    d.s=flock.birds[1].s
    flock.pedal(d,1.,false)
    flock.step(d,t,q)
    check(q.good==0 and flock.count==2,"a slow stop cannot shake the roost")
    d.v=13.
    flock.pedal(d,1.,false)
    flock.step(d,t,q)
    check(q.good==0,"held brake cannot fire twice")
    flock.pedal(d,.0,false)
    flock.pedal(d,.0,true)
    flock.step(d,t,q)
    check(q.good==2 and q.exact==1 and flock.count==0,"a pair on the handbrake")
    d.time+=3.
    flock.step(d,t,q)
    check(flock.clear>0.,"the spring winds by distance")
    d.s=flock.birds[4].s
    flock.pedal(d,.0,false)
    flock.step(d,t,q)
    check(flock.count==3 and flock.clear==0.,"three birds over the bridge")
    d.time+=3.
    flock.step(d,t,q)
    check(q.good==2 and q.bad==3 and t.left==2,"third stolen tooth costs a star")
    d.again()
    check(t.left==3 and q.good==0 and q.bad==0 and flock.clear==0.,"refit the teeth")
    d.v=13.
    for i in [1,4,6,7,9,12]:
        d.s=flock.birds[i].s
        flock.pedal(d,0.,false)
        flock.step(d,t,q)
        d.time+=.196
        flock.pedal(d,1.,false)
        flock.step(d,t,q)
    check(q.good==13 and q.exact==5 and t.left==3,"clear every perch in six snaps")
