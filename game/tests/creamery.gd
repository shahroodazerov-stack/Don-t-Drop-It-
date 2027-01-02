## Feed on purpose. Leaving the horn down never fills three bowls.
## godot --headless --path game -s res://tests/creamery.gd
extends "res://tests/handmade.gd"
const Milk:=preload("res://play/milk.gd")
var errors:=0
var checks:=0
var trips:=0

func expect(ok:bool,clue:String)->void:
    checks+=1
    if ok:return
    errors+=1
    if errors<20:push_error(clue)

func run(d:Drive,seed0:int,style:String,policy:String)->int:
    trips+=1
    var hand:=Player.new(style,seed0)
    hand.feed=true
    var milk:=d.twist.milk
    var recorded:=0
    var witness:=0
    var margin:=0
    while d.state==Drive.RUNNING and d.time<90.:
        hand.read(d,DT)
        var horn:=hand.horn
        var next:=milk.next(d.twist)
        match policy:
            "hold":horn=true
            "early":horn=not next.is_empty() and milk.primed<0
            "mute":horn=false
            "one":horn=horn and not next.is_empty() and next.kitten==seed0%3
        if next and milk.ready(d.twist,next):margin+=1
        d.tick(DT,hand.gas,hand.brake,hand.steer,hand.fire,horn)
        for event in d.requests:
            if event[0]!="saucer":continue
            var id:int=event[1].kitten
            expect(not (recorded & (1<<id)) and not d.airborne,"One splash per crossing")
            recorded|=1<<id
            witness+=1
        d.requests.clear()
    var result:=d.result()
    expect(recorded==milk.mask() and recorded==result.litter,"The receipt records the right cats")
    expect(result.kittens==witness,"Splash count")
    if witness==1:
        expect(Milk.NAMES[[1,2,4].find(recorded)] in result.line,"A single passenger gets a name")
    if policy in ["hold","mute"]:expect(recorded==0,"A fresh tap opens the spout")
    if policy=="one":expect(recorded==(1<<int(seed0%3)),"Only the selected saucer")
    if d.twist.rush:expect(recorded==0 and margin==0,"Rush keeps ordinary holes")
    var full:=d.state==Drive.ARRIVED and recorded==7
    d.again()
    expect(milk.mask()==0 and milk.primed<0 and not milk.down,"No carry over")
    return int(full)

func _init()->void:
    var job:Dictionary=board.all[1]
    var spec:=depot.resolve(job,Depot.Factory)
    for mode:int in [Drive.CLASSIC,Drive.TRAINING]:
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),mode)
        for style in ["sharp","casual"]:
            var all_three:=0
            for k in range(1,33):
                all_three+=run(d,k,style,"tap")
            print("Assist ",mode," ",style," all three ",all_three,"/32")
            expect(all_three>=(28 if style=="sharp" else 10),"Three bowls by "+style)
        for key in ["hold","mute","one","early"]:
            var winners:=0
            for k in range(1,10):winners+=run(d,k,"sharp",key)
            if key=="early":expect(winners>=8,"First frame tap")
        d.twist.rush=true
        run(d,2,"sharp","tap")
    print(trips," milk runs, ",checks," checks, ",errors," issues")
    quit(int(errors>0))
