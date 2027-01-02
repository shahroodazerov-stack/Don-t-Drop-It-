## Check mechanical switching, sign recognition and the final four
## close-spaced rings in every permitted truck. A held switch may
## flip the wheel once but may never earn a delivery.
## godot --headless --path game -s res://tests/polarity.gd
extends "res://tests/handmade.gd"
const Rig:=preload("res://play/rig.gd")
const Armature:=preload("res://play/armature.gd")
const Coil:=preload("res://play/coil.gd")
var checked:=0
var failed:=0
var min_gap:=INF
var jobs:=0
var drives:=0
var perfect:=0

func check(ok:bool,label:String)->void:
    checked+=1
    if ok:return
    if failed<8:push_error(label)
    failed+=1

func _init()->void:call_deferred("run")

func _bench(d:Drive,rig:Rig)->void:
    var toy:=Armature.new()
    root.add_child(toy)
    toy.build(d)
    var q:=d.twist.errand
    var f:=q.field
    for loop in toy.loops:
        check(loop.spread*(Coil.R-.684)>d.route.width(loop.stop.s)+.63,"Base clear of road")
    check(q.stops.size()==10 and q.cue() and f.value()==-1.,"Start negative")
    var first:=q.next()
    d.s=first.s-9.
    for i in 181:
        q.input(true)
        q.step(d.twist,DT)
        if i==0:
            check(f.switching() and f.sign0==1 and f.value()==-1.,"Inductance")
            d.s=first.s
        if i==11:
            check(not q.good and not first.hit,"Wait for the switch")
    check(q.good==1 and f.sign0==1 and not f.switching(),"One edge, one reversal")
    toy.draw(d,rig,1.,true)
    check(toy.beads[0].visible and toy.cells[1].visible,"Positive bead")
    d.again()
    toy.reset()
    check(f.sign0==-1 and not f.switching() and f.spin==.0 and f.burst==.0,"Neutral start")
    for bead in toy.beads:check(not bead.visible,"Empty orbit")
    # Under full thrust a mismatch must affect the result.
    d.s=first.s+2.1
    d.twist.boost=1.
    q.step(d.twist,DT)
    check(q.bad==1 and not first.success and q.streak==0 and d.twist.left==2,"A shorted coil")
    toy.free()

func _test(d:Drive,dt:float,seed0:int,keep:bool)->int:
    d.again()
    var q:=d.twist.errand
    var f:=q.field
    var hand:=Player.new("sharp",seed0)
    var signed0:=0
    var received:=0
    var previous:=0
    drives+=1
    while d.state==Drive.RUNNING and d.time<115.:
        hand.read(d,dt)
        var held:=keep or hand.horn
        d.tick(dt,hand.gas,hand.brake,hand.steer,hand.fire,held)
        if f.switching():check(absf(f.value())<=1.,"No overshoot")
        for e in d.requests:
            if e[0]=="pole":
                signed0+=1
                check(held and f.sign0==e[1],"Read the lever")
            if e[0]=="served":
                var part:Dictionary=e[1]
                received+=1
                check(part.hit and part.success and not f.switching() and f.sign0==part.side,"Match on crossing")
                check(d.s-part.s>=.0 and d.s-part.s<2.4 and f.burst>.0,"Chain thrust")
                check(q.streak==previous+1,"Next link")
            elif e[0]=="passed":check(q.streak==0 and f.burst==.0,"Break the chain")
        previous=q.streak
        d.requests.clear()
    check(received==q.good and q.good+q.bad<=10,"One bead per ring")
    if keep:check(signed0==1 and d.state!=Drive.ARRIVED,"Permanent hold")
    if d.state!=Drive.ARRIVED:return 0
    if d.twist.left==3:
        check(received==10 and q.streak==10,"All ten for a clean chain")
        perfect+=1
    return d.twist.left

func run()->void:
    var job:Dictionary=board.all[52]
    for id in Board.STOCK:
        var selection:=Depot.Factory.duplicate()
        selection.truck=id
        var spec:=depot.resolve(job,selection)
        if spec.truck!=id:continue
        var rig:=Rig.new()
        root.add_child(rig)
        check(rig.build(depot,spec,job.cargo,true),"Fit core")
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC,rig)
        min_gap=minf(min_gap,Coil.HUB.y+Coil.R-.267-1.247*1.099-rig.height)
        var finish:float=d.twist.errand.stops[-1].s
        check(finish<d.route.finish-14. and finish>d.route.start+.922*d.route.distance,"Use the whole route")
        _bench(d,rig)
        jobs+=1
        rig.free()
        _test(d,DT,31,true)
        var stars:=0
        for hz:float in [30.,60.,90.]:
            for k in 3:stars+=int(_test(d,1./hz,52+k,false)==3)
        print(id," ",stars," perfect chains / 9")
        check(stars>0,"Can complete the full chain on truck "+str(id))
    check(min_gap>.47 and jobs==16,"Clearance")
    print("Induction ",jobs," trucks, ",drives," drives, ",perfect," perfect, ",min_gap," m, ",checked," checks, ",failed," issues")
    quit(int(failed>0))
