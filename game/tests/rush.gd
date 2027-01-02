## A rush must loop cleanly, get harder until it ends, and pay a practised driver more
## than a beginner. Goals and the order of the day must count, reward and save once.
## godot --headless --path game -s res://tests/rush.gd
extends "res://tests/handmade.gd"
const Profile:=preload("res://play/profile.gd")
const LIMIT:=600.

func expect(ok:bool,text:String) -> int:
    if not ok:print("BAD ",text)
    return int(not ok)

func rush(d:Drive,style:String,seed0:int) -> int:
    var hand:=Player.new(style,seed0)
    while d.state==Drive.RUNNING and d.time<LIMIT:
        hand.read(d,DT)
        d.tick(DT,hand.gas,hand.brake,hand.steer,hand.fire,hand.horn)
        d.requests.clear()
    return d.twist.laps

## Winnings are only safe once they are banked.
func stakes() -> int:
    var bad:=0
    var d:=make(board.all[54])
    var t=d.twist
    for i in 4:t.pay(5.,"Test")
    bad+=expect(t.worth()==80 and t.tip==0. and not t.charged,"four tricks multiply the pile and nothing is safe yet")
    t.bank()
    bad+=expect(t.tip==80. and t.worth()==0,"banked")
    for i in 3:t.pay(5.,"Test")
    bad+=expect(t.charged,"five tricks fill the boost, across banks")
    t._bust()
    bad+=expect(t.tip==80. and t.worth()==0 and t.charged and t.spilled.size()==t.SPILL,"a crash spills the pile and nothing else")
    var back:=0
    for coin in t.spilled:back+=coin.value
    bad+=expect(back>0 and back<45,"some of it can be caught again")
    t.pay(5.,"Test")
    t.button(true)
    t._boost(DT)
    bad+=expect(t.boost>0. and t.tip==85. and not t.charged,"the button lights it and banks")
    t.boost=0.
    d.grace=0.
    for i in 6:t.pay(5.,"Test")
    t.button(false)
    t.drop("lean")
    t.button(true)
    t._boost(DT)
    bad+=expect(t.left==2 and t.worth()==0 and t.tip==63.75 and t.boost<=0.,"a drop takes the pile, a quarter of the tip and the boost")
    t.pay(5.,"Test")
    t.arrive()
    bad+=expect(t.tip==73.75 and t.finale==10,"the door pays double")
    d.again()
    t.drop("lean")
    d.grace=.0
    t.drop("lean")
    t.drop("lean")
    bad+=expect(t.left==1 and d.state==Drive.RUNNING,"one jolt cannot take the last two straps")
    d.grace=.0
    t.drop("lean")
    bad+=expect(d.state==Drive.FAILED,"the next jolt can take the last strap")
    for key:int in [0,54]:
        var load_job:=make(board.all[key])
        var fixed:float=load_job.load_state.feel[4]
        var prior:=fixed
        for i in 2:
            load_job.grace=.0
            load_job.twist.drop("lean")
            var now:float=load_job.load_state.feel[4]
            bad+=expect(now>prior if key==0 else now<prior,"losing a tier lowers the centre of mass, a strap loosens the load")
            prior=now
        load_job.twist.lap()
        var after:float=load_job.load_state.feel[4]
        bad+=expect(is_equal_approx(prior/fixed,after*load_job.twist.level),"next lap keeps the missing cargo")
        load_job.twist.rush=true
        load_job.again()
        bad+=expect(is_equal_approx(load_job.load_state.feel[4],fixed),"full load on retry")
    return bad

func _init() -> void:
    var bad:=stakes()
    for key:int in Profile.RUSH:
        var d:=make(board.all[key])
        d.twist.rush=true
        var row:={}
        for style in ["casual","sharp"]:
            var got:=[]
            for k in 5:
                d.again()
                bad+=expect(d.twist.laps==0 and d.speed_limit==d.twist.top and d.twist.level==d.twist.gentle,"a new rush starts gentle")
                got.append(rush(d,style,k+7))
                bad+=expect(d.state==Drive.FAILED,"rush %d never ends"%key)
            row[style]=got
        print("rush %d %s  casual %s  sharp %s"%[key,d.twist.kind,row.casual,row.sharp])
        bad+=expect(row.sharp.max()>=2,"rush %d is over too soon"%key)
    var profile:=Profile.new(depot,"")
    var m:=profile.missions
    for i in 3:
        var goal:Array=m.current()[i]
        bad+=expect(m.count(goal[0],goal[2])==goal[1],"goal %s finishes"%goal[0])
        bad+=expect(m.count(goal[0],goal[2])=="","goal %s pays once"%goal[0])
    bad+=expect(m.cleared(),"all three")
    m.promote()
    bad+=expect(m.rank==1 and m.multiplier()>1. and not m.cleared(),"next rank")
    m.count(m.current()[0][0],1)
    var twin:=Profile.Missions.new()
    twin.restore(m.saved())
    bad+=expect(twin.saved()==m.saved(),"goals survive a save")
    twin.restore({"rank":"x","got":[1]})
    bad+=expect(twin.rank==0,"a broken save starts over")
    for rank in 40:
        m.rank=rank
        for goal in m.current():bad+=expect(goal[2]>0 and "%" not in goal[1],"goal words")
    var order:Dictionary=board.all[Profile.daily_order()]
    var sheet:={"stars":3,"time":30.,"distance":300.,"chain":3,"picked":5,"health":1.,"tip":100}
    profile.daily={"day":Profile.today()-1,"streak":2}
    bad+=expect(profile.record(order,sheet).daily==250 and profile.daily.streak==3,"third day in a row")
    bad+=expect(profile.record(order,sheet).daily==0,"once a day")
    for day in 400:bad+=expect(board.all.has(Profile.daily_order(day)) and board.all.has(Profile.rush_order(day)),"an order every day")
    print("rush: ",bad," problems")
    quit(bad)
