## A long trailer used to send most drivers round the same four bends.
## Compare actual centre lines, including the bypasses for tall freight.
## godot --headless --path game -s res://tests/itineraries.gd
extends "res://tests/handmade.gd"

var fits:=0
var samples:=0
var failures:=0
var through:=0

func _init()->void:
    for truck in [0]+Board.STOCK:
        survey(truck)
    if through!=board.all.size():failures+=1
    print("Itineraries ",through," assigned, ",fits," additional fits, ",samples," points, ",failures," issues")
    quit(int(failures>0))

func footprint(road:Course)->String:
    # Ignore labels, scenery, traffic, material and the ID of a straight.
    # Two trips taking the same path should collide even on different soil.
    var points:=PackedInt32Array()
    for i in floori(road.distance/5.):
        var p:=road.at(road.start+i*5.)
        points.append(roundi(p.x*10.))
        points.append(roundi(p.y*10.))
        points.append(roundi(p.z*10.))
        samples+=1
    return str(points)

func survey(id:int)->void:
    var selection:=Depot.Factory.duplicate()
    if id:selection.truck=id
    var found:={}
    for job in board.all.values():
        var spec:=depot.resolve(job,selection,id==0)
        if id and spec.truck!=id:continue
        var r:=Course.new(db,job,spec)
        if id:fits+=1
        else:through+=1
        var key:=footprint(r)
        if key in found:
            push_error("Truck %d repeats road on jobs %d and %d"%[id,found[key],job.key])
            failures+=1
        found[key]=job.key
    print(str(id) if id else "Loaners"," | ",found.size()," distinct roads")
