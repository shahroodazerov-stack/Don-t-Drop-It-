## Every model in the catalogue has to turn up somewhere in play. Builds every job
## and adds what the garage, the parts bench, the prize shelf and the spills use.
## godot --headless --path game -s res://tests/usage.gd [-- part parts out.json | -- merge a.json b.json]
extends SceneTree
const Journey:=preload("res://play/journey.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
const Profile:=preload("res://play/profile.gd")
const Actor:=preload("res://play/actor.gd")
const CAST:={"courier":1065,"bride":1075,"groom":1076}
const Wreckage:=preload("res://inspection/wreckage.gd")

class Ledger extends "res://play/assets.gd":
    var seen:={}
    func _read(id:int) -> Node3D:
        seen[id]=int(seen.get(id,0))+1
        return super(id)

func _initialize() -> void:
    var args:=OS.get_cmdline_user_args()
    var db:=Ledger.new()
    if args and args[0]=="merge":
        for path in args.slice(1):
            var part:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
            for id in part:db.seen[int(id)]=1
        _report(db)
        return
    var depot:=Depot.new(db)
    var board:=Board.new(db,depot)
    var profile:=Profile.new(depot,"")
    await process_frame
    db.seen.clear()
    var keys:Array=board.all.keys()
    for i in keys.size():
        if args and i%int(args[1])!=int(args[0]):continue
        var job:Dictionary=board.all[keys[i]]
        var trip:=Journey.new()
        root.add_child(trip)
        trip.ticket(profile,job,depot.resolve(job,Depot.Factory),null)
        for step in 5:trip.prepare()
        # Skinned people come from authoring/crowd.py and authoring/puppets.py, not the catalogue files.
        for person in trip.find_children("*","Node3D",true,false):
            if person is Actor:db.seen[int(CAST.get(person.who,person.who))]=1
        trip.queue_free()
        await process_frame
    var broken:=Wreckage.new(db)
    for id in range(210,390):db.seen[broken.replacement(id)]=1
    for id in range(1325,1390):db.seen[id]=1
    for slot in Depot.PARTS:for id in Depot.PARTS[slot]:db.seen[id]=1
    for truck in depot.shop.fit.swaps:for id in depot.shop.fit.swaps[truck]:db.seen[int(id)]=1
    for id in Board.STOCK:db.seen[id]=1
    var barn=load("res://play/barn.gd").new()
    root.add_child(barn)
    barn.install(profile)
    if args.size()>2:
        FileAccess.open(args[2],FileAccess.WRITE).store_string(JSON.stringify(db.seen))
        quit()
    else:_report(db)

func _report(db:Ledger) -> void:
    var missing:=[]
    for id in db.assets:
        if not db.seen.has(id):missing.append("%d %s"%[id,db.assets[id].name])
    print("%d of %d models appear in play"%[db.assets.size()-missing.size(),db.assets.size()])
    if missing:print("Missing: ",", ".join(missing))
    quit(1 if missing else 0)
