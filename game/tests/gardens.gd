## Survey every start, stop, retry and wind bank.
## godot --headless --path game -s res://tests/gardens.gd -- all high
extends "res://tests/journey.gd"

var total:=0
var patches:=0
var busiest:=0
var furthest:=.0
var found:=PackedInt32Array([0,0,0,0,0,0,0])

func run()->void:
    await super()
    if "all" in args:
        expect(total==board.all.size(),"One entrance per delivery")
        for n in found:expect(n>0,"Every district has its own entrance")
    print("Entrances ",total,", ",patches," roots, max per route ",busiest,", most distant ",furthest," m, ",found,", ",checks," checks, ",error_count," issues")
    quit(int(error_count>0))

func test_one(id:int)->void:
    sim=Journey.new()
    root.add_child(sim)
    var job:Dictionary=board.all[id]
    sim.ticket(prefs,job,depot.resolve(job,prefs.build,true))
    for step in 4:
        if not sim.prepare():
            expect(false,"World build step "+str(step))
            sim.free()
            return
    var town:=sim.houses
    var gate:=town.doorstep
    if not gate:
        expect(false,"No start found")
        sim.free()
        return
    total+=1
    found[job.zone]+=1
    var route:=town.r
    var off:=gate.along-route.start
    furthest=maxf(furthest,off)
    expect(off>6. and off<26.99 and gate.side==-route.apron(false),"Keep the loading ramp clear")
    var approach:=route.at(route.start)
    var nodes:=gate.find_children("*","Node3D",true,false)
    gate.tick(.0,approach,false)
    var rest:=[]
    for node:Node3D in nodes:rest.append(node.transform)
    var moving:=0
    for t:float in [.234,.416,.5,1.741,4.523,15.442]:
        gate.tick(t,approach,t==.416)
        expect(gate.visible and (t!=.416 or gate.wave>.99),"Horn response")
        for i in nodes.size():
            var node:Node3D=nodes[i]
            if not node.transform.is_equal_approx(rest[i]):moving+=1
            expect(node.transform.is_finite() and node.transform.basis.determinant()>.00001,"Invalid pose in "+str(node.name))
    expect(moving>4,"No movement")
    gate.tick(24.,route.at(route.finish),false)
    expect(not gate.visible,"Out of sight")
    gate.tick(.0,approach,false)
    for i in nodes.size():
        var node:Node3D=nodes[i]
        expect(node.transform.is_equal_approx(rest[i]),"Changed at retry "+str(node.name))
    var hedge:=town.hedge
    patches+=hedge.count
    busiest=maxi(busiest,hedge.count)
    expect(hedge.count>0,"No growth")
    var observed:=0
    for group:MultiMeshInstance3D in hedge.get_children():
        var mesh:=group.multimesh
        expect(mesh.mesh and mesh.instance_count>0 and mesh.use_custom_data,"Bad batch")
        observed+=mesh.instance_count
        # MultiMesh transforms are GPU data. A headless dummy driver
        # can only check the instance counts.
        if DisplayServer.get_name()=="headless":continue
        for i in mesh.instance_count:
            var pose:=group.global_transform*mesh.get_instance_transform(i)
            var at:=pose.origin+Vector3.UP*.036
            expect(absf(at.y-town.valley.elevation(at))<.006,"Floating shrub")
            expect(not town.valley.submerged(at),"Wet feet")
            expect(town.valley.from_path(at)>3.428*town.span+.42,"On the pavement")
    expect(hedge.count==observed,"Missing planting")
    print("Garden ",id," ",off," ",hedge.count," ",checks)
    sim.free()
