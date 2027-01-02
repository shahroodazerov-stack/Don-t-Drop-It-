## A trailer board for the cinema race. The bulbs count the surviving
## lengths of glass. Chase the green arrows to squeeze past, or tuck
## into a draught until the double lamps come on.
extends "res://play/perch.gd"
const Traffic:=preload("res://inspection/traffic.gd")
const Premiere:=preload("res://play/premiere.gd")
const GREEN:=Color(.28,1.,.759,.184)
const RED:=Color(1.,.106,.068,.164)
const FOG:=Color(.405,.785,.925,.344)
var fleet:Traffic
var racers:Array[Node3D]=[]
var brakes:Array[Node3D]=[]
var bursts:Array[Node3D]=[]
var wakes:Array[Array]=[]
var bulbs:Array[Node3D]=[]
var lanes:Array[Node3D]=[]
var straight:Node3D
var crown:Node3D

func install(stage:Node3D,d,rig)->void:
    name="ComingAttractions"
    stage.add_child(self)
    mount(rig)
    fleet=Traffic.new(d.route.db)
    var p:=Tin.new()
    for side:float in [-1.,1.]:
        p.rod(O,X*(side*.483)-Z*.318,.052,FOG,7)
    var ink:=p.mesh()
    for car in d.twist.errand.race.cars:
        var model:=fleet.spawn(car.id)
        stage.add_child(model)
        fleet.lights(model)
        racers.append(model)
        var lamps:=Tin.new()
        var y:=.603 if car.id==1153 else .841
        var rear:float=car.tail/car.scale
        for s:float in [-1.,1.]:
            var center:=Vector3(s*.706,y,rear+.009)
            lamps.rod(center-Z*.061,center+Z*.183,.124,RED,10)
        brakes.append(lamps.fit(model,"BrakeLights"))
        var tongues:=Tin.new()
        for s:float in [-1.,1.]:
            var pipe:=Vector3(s*.578,.346,.0)
            tongues.rod(pipe,pipe-Z*.572,.111,Tin.HONEY,7,.067)
            tongues.rod(pipe-Z*.094,pipe-Z*1.113,.102,Tin.LIGHT,7,.004)
            tongues.rod(pipe-X*.05,pipe-X*.075-Z*.447,.071,GREEN,6,.026)
        bursts.append(tongues.fit(model,"RunHome",Z*(rear+.06)))
        var links:=[]
        for k in 4:
            var tip:=MeshInstance3D.new()
            tip.mesh=ink
            tip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            tip.name="Tailwind"
            stage.add_child(tip)
            links.append(tip)
        wakes.append(links)
    tick(d,rig,.0)

func assemble()->void:
    var y:=.417
    var d:=Tin.new()
    var cutout:=PackedVector2Array([Vector2(-.996,.29),Vector2(-.672,-.015),Vector2(.672,-.015),
        Vector2(.996,.29),Vector2(.631,.628),Vector2(-.631,.628)])
    d.cut(cutout,Y*.162,1.,.088,Tin.RED,OXIDE)
    d.cut(cutout,Y*.177+Z*.054,.914,.073,Tin.DEEP,Tin.HONEY)
    for side:float in [-1.,1.]:
        var on:=Tin.new()
        d.rod(X*(side*.652),Vector3(side*.652,.418,-.094),.061,Tin.WOOD)
        for k in 2:
            var vertex:=Vector3(side*(.814-.207*k),y+.052,.113)
            for sign0:float in [-1.,1.]:
                var end:=vertex+Vector3(-.209*side,sign0*.152,.0)
                d.rod(vertex,end,.038,STEEL)
                on.rod(vertex,end,.039,GREEN)
            on.bulb(vertex,.042,GREEN)
        lanes.append(on.fit(self,"PassHere",Z*.049))
    var arrow:=Tin.new()
    var top:=Vector3(.0,.713,.147)
    arrow.rod(top,top-Y*.361,.041,GREEN)
    for s:float in [-1.,1.]:arrow.rod(top,top+Vector3(.189*s,-.168,.0),.042,GREEN)
    straight=arrow.fit(self,"Ahead")
    var winner:=Tin.new()
    winner.star(O,.213,Tin.LIGHT,5,.058)
    crown=winner.fit(self,"Leader",Vector3(.0,.502,.146))
    for i in 3:
        var cap:=Vector3((i-1)*.257,.162,.133)
        d.rod(cap-Z*.093,cap,.136,BLACK,10)
        d.rod(cap,cap+Z*.027,.108,Tin.BRASS,10)
        var light:=Tin.new()
        light.bulb(O,.098,Tin.LIGHT)
        bulbs.append(light.fit(self,"FairLight",cap+Z*.083))
    d.fit(self,"Tail board")

func tick(d,rig,time:float)->void:
    place(rig)
    var race:Premiere=d.twist.errand.race
    var lead:=race.leader
    var side:=.0
    if lead and lead.lead(d)<28.:side=-lead.side
    crown.visible=not lead
    straight.visible=lead!=null and side==.0
    for i in 2:
        lanes[i].visible=side==(-1. if i==0 else 1.)
        if lanes[i].visible:lanes[i].position.z=.064+.081*float(lead.ready)*absf(sin(time*9.))
    for i in 3:bulbs[i].visible=i<d.twist.left
    for i in 2:
        var car:=race.cars[i]
        var truck:=racers[i]
        truck.visible=visible and absf(car.s-d.s)<124. and car.s<d.route.finish+17.
        for k in 4:
            var mark:MeshInstance3D=wakes[i][k]
            var at:float=car.s+car.tail-1.843-k*2.911+fposmod(car.mileage*.491,1.034)
            mark.visible=truck.visible and car==lead and not car.spent and at>d.s+d.nose+.515 and at<d.route.finish
            if mark.visible:
                var pivot:Transform3D=d.route.frame(at,car.x)
                pivot.origin.y=d.route.height(at,car.x)+.086
                var hot:=1.264 if car.ready else .874
                mark.transform=pivot.scaled_local(Vector3.ONE*hot)
        if not truck.visible:continue
        var base:Transform3D=d.route.frame(car.s,car.x,1.81)
        base.origin.y=d.route.height(car.s,car.x)+.014
        truck.transform=base.scaled_local(Vector3.ONE*car.scale)
        fleet.drive(truck,car.mileage/car.scale,car.wheel,time)
        brakes[i].visible=car.stop>.0 or car.flash>.0
        bursts[i].visible=car.chasing and not brakes[i].visible
        if bursts[i].visible:
            bursts[i].scale.z=.867+.251*sin(36.*time+i)+.13*sin(22.*time)
