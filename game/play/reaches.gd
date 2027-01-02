## The short runs beside fixed spans. Leave the approaches to opening
## bridges clear for Shipping. The little services here never pass under
## anything, even when the water rises almost level with the road.
extends RefCounted
const Boat:=preload("res://play/river_service.gd")
const Stages:=preload("res://play/wharves.gd")
const Weather:=preload("res://play/weather.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const SIZES:=[2.36,2.838,3.057,2.512,2.521,2.834,2.675]
const SPEEDS:=[1.423,1.324,2.328,1.093,1.71,1.823,2.028]
var trips:Array[Dictionary]=[]
var wharf:Stages
var previous:=-2.

func install(town,shore)->void:
    var grade:int=town.zone
    var which:=int(town.job.seed)%8
    var spans:=[]
    for i in town.valley.waters.size():
        var stream:Dictionary=town.valley.waters[i]
        if stream.has("lane") or stream.id==1254:continue
        # A small craft is hard to see from the top of the canyon viaduct.
        # Try crossings nearest the water first. On ties, favour a wide view.
        var height:=float(stream.center.y)-maxf(stream.level,town.valley.lake_height)
        spans.append([i,height-.04*float(stream.length)+(5. if stream.id==654 else .0)])
    spans.sort_custom(func(a:Array,b:Array)->bool:return a[1]<b[1])
    for entry in spans:
        var i:=int(entry[0])
        if not trips.is_empty():break
        var side:=1. if (i+which)%2 else -1.
        if int(town.job.key)==47:side=-1. # the tram stop occupies the other bank
        var plan:=berth(town,shore,i,side,float(SIZES[grade]),grade)
        if plan.is_empty():continue
        plan.rate=minf(SPEEDS[grade]/plan.radius,.861)
        plan.start=fposmod(which*1.173+i*.84,TAU)
        plan.course=1. if plan.sign>0. else -1.
        var craft:=Boat.new()
        town.add_child(craft)
        craft.name="Crossing"
        craft.build(grade,town,which)
        plan.craft=craft
        trips.append(plan)
        town._cull(craft,89.)
        town.used(plan.origin,plan.clearance+.216)
        shore._clear_view(town,plan.origin,plan.station)
    # Town, coast and mill country have deliveries to the water.
    if grade in [0,1,2,3,5]:
        for entry in spans:
            var index:=int(entry[0])
            var w:Dictionary=town.valley.waters[index]
            if w.length<14.31 or entry[1]>6.9:continue
            var prefer:float=-trips[0].sign if trips else 1.
            for side:float in [prefer,-prefer]:
                var spot:=Stages.berth(town,index,side)
                if spot==Transform3D.IDENTITY:continue
                wharf=Stages.new()
                town.add_child(wharf)
                wharf.fit(town,index,spot)
                break
            if wharf:break
    tick(.0,Vector3.ZERO,false,true)

## Inscribe a complete circuit in navigable water. The +Z axis of a boat
## is its bow. In a turn the end of the vessel swings *out* past the rail.
## Allow for a rectangular hull, the paddle and the outboard oar.
func berth(town,shore,i:int,prefer:float,reach:float,grade:int)->Dictionary:
    var water:Dictionary=town.valley.waters[i]
    var h:=maxf(water.level,town.valley.lake_height)
    var span:=float(water.length)*.5
    var f:Vector3=water.direction
    f.y=.0
    f=f.normalized()
    var right:=f.cross(Y)
    var mid:Vector3=water.center
    mid.y=h
    var ground=town.valley
    var surface:MeshInstance3D=ground.ponds[i if water.level>=ground.lake_height else -1]
    var speed:=float(SPEEDS[grade])
    for variant in 3:
        var size0:float=[1.063,.857,.729][variant]
        var radius0:=3.214+.4*speed if variant!=2 else 2.684
        var r:=minf(radius0*size0,span-reach*size0-1.082)
        if r<1.94*size0:continue
        var clearance:=r+reach*size0
        var draft:=.341*size0+.099
        for side:float in [prefer,-prefer]:
            for edge:float in [.81,3.168,6.411,10.123]:
                for offset:float in [.0,.51,-.54]:
                    var push:=offset*(span-clearance)
                    var center:Vector3=mid+right*(side*(3.773*town.span+clearance+edge))+f*push
                    if not town.space(center,clearance+.135):continue
                    if not shore._clear_water(center,clearance,draft):continue
                    if absf((center-mid).dot(right))+clearance>41.:continue
                    return {"origin":center,"surface":surface,"axis":Basis(right,Y,-f),"index":i,
                        "station":water.at+push,"sign":side,"radius":r,"scale":size0,
                        "clearance":clearance,"draft":draft}
    return {}

static func cruise(trip:Dictionary,clock:float)->Transform3D:
    var a:float=trip.start+trip.course*clock*trip.rate
    var position0:Vector3=trip.origin+trip.axis*Vector3(sin(a),.0,cos(a))*trip.radius
    var wave:=Weather.stream_level(trip.surface,position0,clock)
    var bob:=.032*sin(2.496*clock+trip.start)
    position0.y+=wave.x+bob
    var yaw:Basis=trip.axis*Basis(Y,a+trip.course*PI*.5)
    var pitch:=.041*sin(clock*1.81)+wave.y*yaw.z.dot(trip.surface.basis.z)
    var roll:float=.059*trip.course+.036*cos(clock*2.35)
    var lean:=Basis(X,pitch)*Basis(Z,roll)
    return Transform3D((yaw*lean).scaled(Vector3.ONE*trip.scale),position0)

func tick(clock:float,eye:Vector3,horn:bool,force:=false)->void:
    var dt:=clampf(clock-previous,.0,.106)
    previous=clock
    if wharf and (force or wharf.position.distance_squared_to(eye)<91.*91.):
        wharf.animate(clock,horn and wharf.position.distance_squared_to(eye)<36.*36.)
    for plan in trips:
        var boat:Boat=plan.craft
        var d:=eye.distance_squared_to(plan.origin)
        if not force and d>96.*96.:
            boat.hide()
            continue
        boat.show()
        boat.transform=cruise(plan,clock)
        var distance:float=plan.radius*plan.rate*clock/plan.scale
        boat.play(clock,distance,horn and d<36.*36.,dt,d<48.*48.)
