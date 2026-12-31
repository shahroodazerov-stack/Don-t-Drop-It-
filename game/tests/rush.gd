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
        d.tick(DT,hand.gas,hand.brake,hand.steer,false,hand.horn)
        d.requests.clear()
    return d.twist.laps

func _init() -> void:
    var bad:=0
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
