## The other end of authoring/ios/check.swift. Use a temporary save so this
## can run on a developer machine with real progress in the default folder.
extends SceneTree
const Profile:=preload("res://play/profile.gd")
const Depot:=preload("res://play/depot.gd")
const Library:=preload("res://inspection/library.gd")
var wallet:Profile
var limit:=Time.get_ticks_msec()+45000
var stage:=0
var balance:=0

func _initialize() -> void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[0]!="--qa":
        quit(2)
        return
    wallet=Profile.new(Depot.new(Library.new()),args[1].path_join("phone.cfg"))
    wallet.read()
    balance=wallet.coins
    wallet.counter.directory=args[1]

func fail() -> bool:
    push_error("Phone handshake stopped at step "+str(stage))
    quit(1)
    return true

func _process(dt:float) -> bool:
    if not wallet:return true
    if Time.get_ticks_msec()>limit:return fail()
    var shop=wallet.counter
    shop.poll(dt,wallet,1.)
    if shop.busy or not shop.active:return false
    match stage:
        0:
            shop.previewed(12)
            shop.previewed(3)
            if shop.prices.get("rally")!="€2,99" or not shop.send("buy",12):return fail()
        1:
            if not wallet.purchase("paint",13) or not shop.send("restore"):return fail()
        2:
            if wallet.build.paint!=0 or wallet.coins!=balance:return fail()
            shop.delivered(1.)
            shop.displayed_offer()
            shop.displayed_offer()
            if not shop.send("ad"):return fail()
        3:
            if not shop.ads:return false
            var saved=Profile.new(wallet.depot,wallet.path)
            saved.read()
            if saved.coins!=balance+75 or not saved.last_reward:return fail()
            print("Godot confirmed the saved grant and refund.")
            quit()
            return true
    stage+=1
    return false
