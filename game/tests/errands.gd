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
    baskets()
    halts()
    rhythm()
    barriers()
    jump()
    gusts()
    coast()
    glass()
    watch()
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
        if k not in Work.TEXT:continue
        var d:=make(job)
        var q:Duties=d.twist.errand
        var r:=d.route
        check(q!=null and q.rule==k,"rule "+str(job.key))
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

func approach(d:Drive,gap:float)->void:
    var q:Duties=d.twist.errand
    d.s=q.next().s-gap
    d.x=q.next().x
    d.time+=DT
    q.input(false)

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
