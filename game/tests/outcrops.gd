## Inspect the accepted outcrop footprints independently of the placement test.
## On the glacier route a summit once grew through the station clock.
## godot --headless --path game -s res://tests/outcrops.gd -- 31
extends "res://tests/journey.gd"

## The headless renderer cannot read MultiMesh transforms. Inspect
## the instance lists just before they would go to the GPU.
class Record extends "res://play/dressing.gd":
    func _scatter()->void:
        pass

func test_one(id:int)->void:
    sim=Journey.new()
    root.add_child(sim)
    var job:Dictionary=board.all[id]
    sim.ticket(prefs,job,depot.resolve(job,prefs.build,true))
    for step in 2:
        if not sim.prepare():
            expect(false,"World build step "+str(step))
            sim.free()
            return
    var ground:=Record.new()
    sim.add_child(ground)
    sim.houses=ground
    ground.install(sim.earth)
    var checked:=0
    var plots:=[]
    for p in sim.earth.corners.patches:
        var outline:=PackedVector2Array()
        for edge:Vector2 in [Vector2(-1.,-1.),Vector2(1.,-1.),Vector2(1.,1.),Vector2(-1.,1.)]:
            var point:Vector3=p.center+p.frame.x*edge.x*p.half.x+p.frame.z*edge.y*p.half.y
            outline.append(Vector2(point.x,point.z))
        plots.append([p.title,outline,Rect2(outline[0],Vector2.ZERO).expand(outline[1]).expand(outline[2]).expand(outline[3])])
    var rocks:=0
    for key:Vector3i in ground.pots:
        var asset:=key.y
        if asset<800 or asset>839:continue
        var row:Dictionary=db.assets[asset]
        var bounds:=AABB(Library.vector(row.minimum),Library.vector(row.size))
        for world:Transform3D in ground.pots[key]:
            var cover:=world*bounds
            var dest:=Rect2(cover.position.x,cover.position.z,cover.size.x,cover.size.z)
            var hull:=PackedVector2Array()
            rocks+=1
            for plot in plots:
                checked+=1
                if not dest.intersects(plot[2]):continue
                if hull.is_empty():
                    var cloud:=PackedVector2Array()
                    for v in 8:
                        var at:=world*bounds.get_endpoint(v)
                        cloud.append(Vector2(at.x,at.z))
                    hull=Geometry2D.convex_hull(cloud)
                expect(Geometry2D.intersect_polygons(hull,plot[1]).is_empty(),"%s overlaps %s at %s"%[asset,plot[0],world.origin])
    if id==31:
        expect(rocks>0,"No outcrops scanned")
        expect(plots.any(func(q:Array)->bool:return q[0]=="Lost property"),"Station site missing")
    print("Map ",id," ",plots.size()," ",rocks," ",checked)
    sim.free()
