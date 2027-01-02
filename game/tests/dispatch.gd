extends SceneTree
const Depot := preload("res://play/depot.gd")
const Orders := preload("res://play/dispatch.gd")
const Library := preload("res://inspection/library.gd")
var errors := 0

func test(ok: bool, message: String) -> void:
    if not ok:
        push_error(message)
        errors += 1

func _init() -> void:
    var library := Library.new()
    var garage := Depot.new(library)
    var board := Orders.new(library, garage)
    var served := {}
    var senders:={}
    var customers:={}
    var all_trucks := {}
    var unique := {}
    var checks := 0
    var unseen := []
    for job in board.all.values():
        test(job.vehicle > 0, job.title)
        test(job.zone >= 0 and job.zone < 7, job.title)
        test(job.origin != job.end, "self delivery " + str(job.cargo))
        test(library.assets.has(int(job.end)) and library.assets.has(int(job.origin)), "venue " + str(job.cargo))
        test(library.assets[job.origin].book in ["logistics","buildings","landmarks"],"bad sender "+str(job.key))
        test(job.npc>=1067 and job.npc<=1114,"who signs "+str(job.key))
        if job.event=="freight":
            senders[job.origin]=true
            customers[job.npc]=true
            test(job.note==Orders.Twist.Freight.NOTES[job.cargo][0],"wrong ticket "+str(job.key))
        served[job.cargo] = true
        all_trucks[job.vehicle] = true
        if job.key < 1000:
            test(not unique.has(job.reward),"prize duplicate")
            unique[job.reward] = true
            var result := garage.resolve(job,Depot.Factory,true)
            test(result.truck == job.vehicle,"preferred rig %d for %s changed to %d" % [job.vehicle,job.title,result.truck])
        for truck in Orders.STOCK:
            var requested := Depot.Factory.duplicate()
            requested.truck = truck
            var actual := garage.resolve(job, requested)
            var tune := garage.tune(job,actual)
            test(garage.can_load(actual.carrier,job.cargo), "fit %d %d" % [actual.carrier,job.cargo])
            test(tune.speed > 1. and tune.balance >= .7, job.title)
            checks += 1
    test(board.extra.size()==Orders.Twist.Freight.ADDRESSES.size(),"one manifest per load")
    test(senders.size()>60 and customers.size()>30,"recognisable customers and shops")
    for site in range(1270,1325):
        var cargo:int=library.assets[site].get("receive",{}).get("default",0)
        if cargo and board.all.has(1000+cargo):
            test(board.all[1000+cargo].end==site,"slot for "+str(cargo))
    test(board.all.size() == 243+Orders.SPECIALS.size(), "order count")
    for truck in Orders.STOCK:
        if not all_trucks.has(truck): unseen.append(truck)
    test(unseen.is_empty(), "unused truck " + str(unseen))
    print(board.orders.size(), " named routes, ",board.extra.size()," extras, ",unique.size()," prizes, ",served.size()," different payloads, ",checks," fits, ",errors," errors")
    quit(1 if errors else 0)
