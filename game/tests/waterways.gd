## Verify the wet envelope over a complete turn for every river service.
## godot --headless --path game -s res://tests/waterways.gd -- all
extends "res://tests/journey.gd"
const Reaches:=preload("res://play/reaches.gd")
# Extent below the gunwale in each boat's coordinates. Include the end
# grain on the log raft, but not the flag, pilot, oar or curling wake.
const WIDTH:=[.981,1.437,1.292,2.021,1.614,1.122,1.127]
const LENGTH:=[1.977,2.211,2.621,2.021,1.614,2.414,2.23]
var coverage:={}
var eligible:=0
var docks:=0
var turns:=0
var piers:={}
var minimum:=INF

func run()->void:
    await super()
    print(eligible," jobs with fixed spans, ",docks," circuits, ",turns," poses. ",coverage," Least water ",minimum)
    if not args.is_empty() and args[0]=="all":
        for i in 7:expect(coverage.has(i),"No running boat for district "+str(i))
        for i in [0,1,2,3,5]:expect(piers.has(i),"No landing in district "+str(i))
        print("Landings ",piers)
    print(checks," checks, ",error_count," problems")
    quit(1 if error_count else 0)

func test_one(id:int)->void:
    sim=Journey.new()
    root.add_child(sim)
    var job:Dictionary=board.all[id]
    sim.ticket(prefs,job,depot.resolve(job,prefs.build,true))
    for step in 4:
        if not sim.prepare():
            expect(false,"Setup "+str(step))
            sim.free()
            return
    var traffic:Reaches=sim.houses.traffic
    var ground:=sim.earth
    var count:=0
    for w in ground.waters:
        if not w.has("lane") and w.id!=1254:count+=1
    if count:eligible+=1
    var dock:=traffic.wharf
    if dock:
        piers[job.zone]=piers.get(job.zone,0)+1
        expect(dock.transform.is_finite(),"Bad dock")
        for i in 5:
            var foot:=dock.transform*Vector3((i-2)*2.541,.0,1.604)
            expect(ground.elevation(foot)<foot.y+.23,"Dry pilings")
            expect(ground.from_path(foot)>3.19*sim.houses.span,"Quay inside bridge")
        if dock.treads:
            expect(ground.elevation(dock.bank)>dock.position.y+.853,"Stairs end in water")
        for t:float in [.0,.376,2.672,8.5,.0]:
            dock.animate(t,t==0.)
            if dock.fisher:
                var eye:=dock.pole.transform*(Vector3.BACK*dock.ROD)
                var bob:=dock.cord.transform*Vector3.DOWN
                expect(eye.distance_to(dock.cord.position)<.001,"Loose line")
                expect(bob.distance_to(dock.catch.position)<.001 and bob.y>.05,"Broken float")
        expect(dock.horn==.0,"Did not reset on retry")
    for plan in traffic.trips:
        var zone:=int(job.zone)
        coverage[zone]=int(coverage.get(zone,0))+1
        var w:Dictionary=ground.waters[plan.index]
        expect(not w.has("lane") and w.id!=1254,"Occupied shipping lane")
        expect(plan.surface!=null,"Missing water")
        docks+=1
        var tip:=Vector3.ZERO
        var prior:=Vector3.ZERO
        for i in 65:
            var t:=TAU*i/64./float(plan.rate)
            var pose:=Reaches.cruise(plan,t)
            turns+=1
            expect(pose.is_finite() and pose.basis.determinant()>.1,"Bad transform")
            if i>0:
                var direction:=(pose.origin-prior).normalized()
                expect(direction.dot(pose.basis.z.normalized())>.97,"Course and bow disagree")
            prior=pose.origin
            var half:=Vector2(WIDTH[zone],LENGTH[zone])
            for j in 12:
                var a:=j*TAU/12.
                tip=pose*Vector3(sin(a)*half.x,.0,cos(a)*half.y)
                if dock:
                    var q:Vector3=dock.to_local(tip)
                    expect(absf(q.x)>5.613 or absf(q.z)>2.426,"Boat and pier overlap")
                var y:=ground.elevation(tip)
                minimum=minf(minimum,plan.origin.y-y)
                expect(y>-80. and y<plan.origin.y-.205*plan.scale,"Grounded at "+str(tip))
                expect(ground.from_path(tip)>3.236*sim.houses.span,"In the bridge supports at "+str(tip))
                var local:Vector3=plan.surface.to_local(tip)
                var size0:Vector2=plan.surface.mesh.size
                expect(absf(local.x)<size0.x*.5 and absf(local.z)<size0.y*.5,"Sailed off the water")
        traffic.tick(.1,plan.origin,true)
        expect(plan.craft.visible,"Missing after approach")
        traffic.tick(.27,plan.origin+Vector3.UP*139.,false)
        expect(not plan.craft.visible,"Boat active out of range")
        traffic.tick(.0,plan.origin,false)
        expect(plan.craft.visible,"Missing on return")
    print("Water ",id," ",job.zone," ",count," ",traffic.trips.size())
    sim.free()
