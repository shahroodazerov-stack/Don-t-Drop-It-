## Strike timing is measured in the same seconds as the set, independent
## of the mixer's playback clock, frame rate and slow motion.
## godot --headless --path game -s res://tests/location_sound.gd
extends "res://tests/handmade.gd"
const Foley:=preload("res://play/foley.gd")
const Bank:=preload("res://audio/bank.gd")
const Corners:=preload("res://play/corners.gd")
var checks:=0
var bad:=0

func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:
        bad+=1
        if bad<10:printerr(label)

func _init()->void:
    var d:=make(board.orders[0])
    var mixer:=Foley.new()
    var keys:={}
    var names:=[]
    for series in Corners.SETS:
        for stage in series:names.append(stage[0])
    var plot:=Corners.Patch.new()
    plot.center=Vector3(45.,2.,9.7)
    plot.station=36.2
    plot.half=Vector2(6.,5.)
    plot.frame=Basis(Vector3.UP,1.51)
    var shop:={"moment":2.68,"site":plot,"lot":{"transform":Transform3D(plot.frame,plot.center)}}
    var town:={"last_tick":.0,"traffic":{"trips":[],"wharf":null},"valley":{"corners":{"corners":[shop]}}}
    d.s=29.
    d.v=7.
    for table in [Foley.CONTACT,Foley.PASS]:
        for title in table:
            plot.title=title
            check(title in names,"Unknown workshop "+title)
            var row:Array=table[title]
            check(Bank.FOLDER.get(row[0],&"")==&"world","No sound "+title)
            check(row[0] in Foley.DESCRIPTIONS,"No caption "+title)
            keys[row[0]]=true
            for hz:int in [11,19,24,30,60,120]:
                mixer.reset()
                var count:=0
                var step:=1./hz
                var at:=.0
                var prev:=.0
                for i in hz*12:
                    town.last_tick=i*step
                    var key:=mixer.next(town,d)
                    if key==&"":continue
                    check(key==row[0],"Other cue "+title)
                    count+=1
                    check(mixer.source.distance_to(plot.center)<14.,"Wrong side "+title)
                    check(mixer.pitch>=.6 and mixer.pitch<1.4,"Pitch "+title)
                    check(mixer.next(town,d)==&"","Duplicate frame")
                    if row.size()>2:
                        at=town.last_tick+shop.moment
                        prev=at-step
                        check(fposmod(at-row[2],row[1])<=step+.0001,"Missed contact "+title)
                        check(not Foley.strike(at,at+step,row[1],row[2]),"Double hit")
                        check(Foley.strike(prev-.00001,at,row[1],row[2]),"No crossing")
                check(count==1,"Expected one contact "+title+" got "+str(count))
            d.load_state.risk=.81
            for i in 105:
                town.last_tick=i*.08
                check(mixer.next(town,d)==&"","Drowned out warning")
            d.load_state.risk=.0
    town.valley.corners.corners.clear()
    town.traffic.trips=[{"station":31.,"craft":{"visible":true,"position":Vector3(49.,.0,18.)}}]
    town.zone=0
    mixer.reset()
    town.last_tick=1.
    mixer.next(town,d)
    mixer.horn()
    var reply:=0
    for i in 90:
        town.last_tick=1.+i/30.
        if mixer.next(town,d)==&"packet":
            reply+=1
            check(i in [11,12],"Mistimed reply")
            check(mixer.source==Vector3(49.,1.,18.),"Boat in wrong position")
    check(reply==1,"Boat reply count")
    town.last_tick=.0
    check(mixer.next(town,d)==&"" and mixer.heard.is_empty() and mixer.returned,"Reply after retry")
    print(keys.size()," spot effects, ",checks," checks, ",bad," issues.")
    quit(1 if bad else 0)
