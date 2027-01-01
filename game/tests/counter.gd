## Drive a real save and the phone mailbox with disposable StoreKit responses.
extends SceneTree
const Profile:=preload("res://play/profile.gd")
const Depot:=preload("res://play/depot.gd")
const Library:=preload("res://inspection/library.gd")
const Counter:=preload("res://play/counter.gd")
var errors:=0
var checks:=0
var folder:="user://shop-test-"+str(OS.get_process_id())
var depot:=Depot.new(Library.new())
var player:Profile
var shop:Counter

func check(ok:bool,what:String) -> void:
    checks+=1
    if not ok:
        push_error(what)
        errors+=1

func load_player() -> void:
    player=Profile.new(depot,folder+"/player.cfg")
    player.read()
    shop=player.counter
    shop.directory=ProjectSettings.globalize_path(folder)

func answer(seq:int,result:="",owned:=[],reward:="",done:=-1) -> void:
    var state:={"sequence":seq,"owned":owned,"prices":{"rally":"€2,99","coast":"¥400"},
        "ads":reward.is_empty(),"result":result,"reward":reward,"done":shop.serial if done<0 else done}
    check(shop._publish("state",JSON.stringify(state)),"publish result")
    shop.poll(10.,player,15.)

func _init() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    load_player()
    var balance:=player.coins
    for i in range(-1,20):
        check(player.purchase("paint",i)==(i>=0 and i<12),"default access "+str(i))
    check(not shop.send("buy",13) and not shop.send("ad"),"phone absent")
    answer(1)
    check(not shop.send("buy",11) and not shop.send("buy",18),"invalid pay requests")
    check(shop.send("buy",13) and not shop.send("buy",14),"one outstanding order")
    check(JSON.parse_string(FileAccess.get_file_as_string(folder+"/order")).pack=="rally","product mapping")
    answer(2,"cancelled",[],"",0)
    check(shop.busy=="buy","unrelated update")
    answer(3,"cancelled")
    check(not player.purchase("paint",13) and not shop.busy,"cancel leaves no paint")
    check(shop.send("buy",13),"retry")
    answer(4,"pending")
    check(not shop.allows(13),"no provisional access")
    answer(5,"",["rally"])
    check(shop.allows(12) and shop.allows(14) and not shop.allows(15),"pack boundary")
    check(player.purchase("paint",14) and not shop.send("buy",12),"owned pack cannot be rebought")
    load_player()
    check(player.build.paint==0 and player.preferred==14,"wait for verified rights")
    check(player.save(),"save while waiting")
    load_player()
    answer(1)
    check(shop.send("restore"),"restore")
    answer(2,"restored",["rally"])
    check(player.build.paint==14,"remember the equipped design")
    answer(3)
    check(player.build.paint==0,"refund")
    check(player.purchase("paint",9),"free respray")
    answer(4,"",["rally"])
    check(player.build.paint==9 and player.coins==balance,"never overwrite new choice")
    check(not shop.send("ad"),"no ad before finishing")
    var pay:={"daily":0,"opened":-1,"rank_bonus":0,"prizes":[1325]}
    check(not shop.can_offer(8,pay),"no offer before delivery")
    shop.delivered(12.)
    for job in [0,7,8,54,55,1352]:
        check(shop.can_offer(job,pay)==(job in [8,54]),"keepsake on job "+str(job))
    for event in ["daily","opened","rank_bonus"]:
        var event_pay:=pay.duplicate()
        event_pay[event]=1
        check(not shop.can_offer(8,event_pay),"leave room for "+event)
    pay.prizes.append(1326)
    check(not shop.can_offer(8,pay),"double prize")
    pay.prizes.clear()
    check(shop.can_offer(0,pay) and not shop.can_offer(55,pay),"regular replay and finale")
    check(shop.send("ad") and not shop.send("ad"),"only one video")
    answer(5,"skipped")
    check(player.coins==balance and shop.offered,"no reward for closing")
    check(shop.send("ad"),"retry after skipping")
    answer(6,"earned",[],"receipt-1")
    check(player.coins==balance+75,"exact bonus")
    check(FileAccess.get_file_as_string(folder+"/ack")=="receipt-1","acknowledge after saving")
    answer(7,"earned",[],"receipt-1")
    answer(8)
    shop.delivered(35.)
    check(not shop.offered and player.coins==balance+75,"no double payment or back-to-back ad")
    load_player()
    answer(1,"",[],"receipt-1")
    check(player.coins==balance+75,"duplicate after restart")
    answer(2)
    var valid:=player.path
    player.path=folder+"/missing/failed.cfg"
    answer(3,"earned",[],"receipt-2")
    check(FileAccess.get_file_as_string(folder+"/ack")=="receipt-1","never acknowledge a failed write")
    player.path=valid
    answer(3,"earned",[],"receipt-2")
    load_player()
    check(player.coins==balance+150 and player.last_reward=="receipt-2","retry exact payment after disk error")
    answer(4)
    shop.delivered(500.)
    check(shop.send("ad"),"load another video")
    var showing:={"sequence":5,"presenting":shop.serial}
    check(shop._publish("state",JSON.stringify(showing)),"publish consent")
    shop.poll(23.,player,523.)
    shop.cancel_ad()
    check(shop.busy=="ad" and shop.presenting,"keep consent active")
    answer(6,"",[],"",0)
    check(not shop.presenting and shop.waiting==.0,"resume load after consent")
    shop.poll(21.,player,550.)
    check(not shop.busy and not shop.offered,"stop a stalled load")
    shop.delivered(600.)
    check(shop.send("ad"),"retry after timeout")
    showing={"sequence":7,"presenting":shop.serial}
    check(shop._publish("state",JSON.stringify(showing)),"publish playback")
    shop.poll(40.,player,640.)
    check(shop.presenting and shop.busy=="ad","long video is not a stalled load")
    answer(8,"earned",[],"receipt-3")
    check(not shop.busy and not shop.presenting and player.coins==balance+225,"long video paid once")
    print("Shop ",checks," checks, ",errors," errors")
    quit(int(errors>0))
