## godot --headless --path game -s res://tests/squares.gd -- all
## Walk the rims rather than checking the placement query against itself.
extends "res://tests/journey.gd"

const Squares:=preload("res://play/squares.gd")
const Y:=Vector3.UP
var low:=INF
var high:=-INF
var tram:=INF
var road:=INF

func test_one(id:int)->void:
    var job:Dictionary=board.all[id]
    if job.zone!=5:return
    sim=Journey.new()
    root.add_child(sim)
    sim.ticket(prefs,job,depot.resolve(job,prefs.build,true),mix)
    for i in 5:expect(sim.prepare(),"stage "+str(i))
    var yards:=sim.houses.squares
    var r:=sim.houses.r
    var ground:=sim.houses.valley
    var points:=PackedVector3Array()
    var counts:={}
    for lot in yards.sites:
        var p:Vector3=lot.pose.origin
        expect(lot.pose.is_finite() and is_equal_approx(lot.pose.basis.determinant(),1.),"courtyard basis")
        expect((r.at(lot.s)-p).normalized().dot(lot.pose.basis.z)>.72,"faces street")
        for point in points:
            expect((point-p).slide(Y).length()>2.*Squares.EDGE,"plots overlap")
        points.append(p)
        counts[lot.type]=1
        for k in 24:
            var rim:=p+Vector3.RIGHT.rotated(Y,k*TAU/24.)*Squares.EDGE
            var rise:=rim.y-ground.elevation(rim)
            low=minf(low,rise)
            high=maxf(high,rise)
            expect(rise>-.01 and rise<.876,"rim "+str(rise)+" at "+str(p))
            expect(not ground.submerged(rim),"flooded rim")
        for seg in r.stretches:
            if seg.id!=694:continue
            var dx:=absf((p-r.at(seg.x)).dot(r.tangent(seg.x)))
            tram=minf(tram,dx-Squares.EDGE)
            expect(dx-Squares.EDGE>1.87,"tram at "+str(dx))
        for s in range(0,ceili(r.total),2):
            var distance:=(p-r.at(s)).slide(Y).length()-r.width(s)-Squares.EDGE
            road=minf(road,distance)
            expect(distance>1.37,"street at "+str(s))
    expect(counts.size()==Squares.COUNT,"variety")
    expect(yards.visits>=2,"customers")
    for part in yards.moving:
        var pos:Vector3=yards.sites[part.get_meta("site")].pose.origin
        yards.tick(.3,pos,.0)
        var still:=part.transform
        yards.tick(.3,pos,1.)
        expect(part.transform!=still and part.transform.is_finite(),"horn")
    print("City ",id," plots ",points.size()," guests ",yards.visits," rim ",low," to ",high," clear ",road," rail ",tram)
    sim.free()
