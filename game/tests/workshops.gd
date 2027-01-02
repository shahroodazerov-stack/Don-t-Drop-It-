## Run every roadside shop from road level, sound the horn and go back
## after a retry. Include all job types to catch both sides of the road.
## godot --headless --path game -s res://tests/workshops.gd -- all
extends "res://tests/journey.gd"

const Plots:=preload("res://play/corners.gd")
const TIMES:=[.0,.071,.247,.578,1.879,2.142,4.116,7.62,9.41,12.964,173.64,.02]
var seen:={}
var stations:=0
var actors:=0

func run()->void:
    await super()
    if args.is_empty() or args[0]!="all":return
    for district in Plots.SETS:
        for stall in district:
            expect(seen.has(stall[0]),"No driver passes "+str(stall[0]))
    for bonus in ["Flower stall","Rose nursery","Garden party"]:
        expect(seen.has(bonus),"No driver passes "+bonus)
    print("Visited ",stations," sites with ",actors," people and ",seen.size()," different scenes. ",checks," checks, ",error_count," issues.")
    quit(1 if error_count else 0)

func test_one(id:int)->void:
    sim=Journey.new()
    root.add_child(sim)
    var job:Dictionary=board.all[id]
    sim.ticket(prefs,job,depot.resolve(job,prefs.build,true))
    for step in 4:
        if not sim.prepare():
            expect(false,"Could not prepare stage "+str(step))
            sim.free()
            return
    var world:Plots=sim.earth.corners
    expect(world.patches.size()==world.corners.size(),"Shop without an interior")
    for workshop in world.corners:
        var p:Plots.Patch=workshop.site
        var label:=p.title
        stations+=1
        actors+=workshop.staff.size()
        for row in p.rows:
            for part in row:
                expect(part.has("floor"),"%s still has %d in the catalogue layout"%[label,part.id])
                if part.get("attached",false) or part.get("driven",false):
                    expect(part.has("node") and is_instance_valid(part.node),"Unattached machine in "+label)
        var nodes:=workshop.lot.find_children("*","Node3D",true,false)
        var near:=p.center+p.frame.z*(p.half.y+6.)+Vector3.UP*2.4
        # Check all poses once per orientation. Still visit every shop.
        var side:=1 if p.side>0. else 2
        var first:bool=not(int(seen.get(label,0))&side)
        seen[label]=int(seen.get(label,0))|side
        var opening:=[]
        for t in TIMES if first else [.0,3.64]:
            sim.houses.crowd.horn=.73 if t>=.247 and t<=.578 or t==3.64 else .0
            workshop.tick(t,near)
            expect(is_equal_approx(workshop.last,t),"Failed to wake "+label)
            if t==.0:
                for who in workshop.staff:opening.append(who.actor.visible)
            for node:Node3D in nodes:
                expect(node.transform.is_finite(),"%s invalid pose %s"%[label,node.name])
        workshop.tick(187.,near+p.frame.z*98.)
        for who in workshop.staff:
            expect(not who.actor.visible,"Distant performer in "+label)
        sim.houses.crowd.horn=.0
        workshop.tick(.0,near)
        # The rescuers in Avalanche school deliberately duck out of view.
        for i in workshop.staff.size():
            expect(workshop.staff[i].actor.visible==opening[i],"Visibility changed after retry in "+label)
    print("Yard ",id," ",world.corners.size()," ",seen.size())
    sim.free()
