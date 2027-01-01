## Children of the road scene, in metres. No placement RNG is shared with the
## town. Check the full moving footprint against the same bed used by the river
## mesh and reserve the surrounding space before trees and fences are placed.
extends RefCounted

const Fleet:=preload("res://inspection/traffic.gd")
const Library:=preload("res://inspection/library.gd")
const Animals:=preload("res://inspection/animals.gd")
const People:=preload("res://inspection/people.gd")
const Motion:=preload("res://inspection/motion.gd")
const Valley:=preload("res://play/valley.gd")
const Course:=preload("res://play/course.gd")
const Weather:=preload("res://play/weather.gd")
const WAKE:=preload("res://play/wake.gdshader")
# ID, distance along the job, preferred bank, pose in degrees.
const VISITORS:={
    8:[[1039,.48,1.,61.]],
    9:[[1043,.56,1.,53.]],
    11:[[1035,.34,-1.,55.]],
    14:[[1114,.72,1.,63.]],
    18:[[1055,.55,1.,65.]],
    25:[[1035,.44,-1.,61.]],
    31:[[1035,.37,1.,32.]],
    35:[[1040,.31,1.,37.],[1046,.58,-1.,59.],[1041,.67,-1.,44.]],
    38:[[1046,.55,1.,33.]],
    39:[[1041,.59,-1.,56.]],
    1213:[[1055,.57,1.,68.]],
    1265:[[1043,.63,1.,49.]],
    1306:[[1040,.62,1.,72.],[1046,.68,1.,48.]],
    1328:[[1041,.44,-1.,39.]],
    1363:[[1114,.52,-1.,26.]],
    2021:[[1043,.45,1.,45.]]
}
# Each selection goes into a non-opening span. Empty entries represent
# ordinary channels. Accept the first site that meets all clearance tests.
const POOLS:={
    0:[1028,1028],1:[1028,1029],3:[1028,1028],5:[1029],
    8:[1028],9:[1028],11:[1029,1028],13:[1028],
    16:[1056,1053],17:[1057,1052],22:[1197,1028,1028],
    24:[1042],25:[1057],27:[1042,1042],28:[1042],30:[1057],
    35:[1045],41:[1197],43:[1197],45:[1197,1028],46:[1197],47:[1029],
    1213:[1051,1053],1220:[1056,1056],1234:[1052,1057],1269:[1051],
    1276:[1052],1283:[1056],1290:[1053],1305:[1052,1053],1318:[1051],
    1328:[1045],1346:[1052],1370:[1045],2022:[1028,1028]
}
const SWAN:=1197
const WIZARD:=1114
const HAT:=1125
var exhibits:Array[Dictionary]=[]
var pool:Array[Dictionary]=[]
var banks:Array[Dictionary]=[]
var wildlife:Animals
var people:People
var fleet:Fleet
var ground:Valley
var r:Course

func install(town)->void:
    r=town.r
    ground=town.valley
    wildlife=town.wildlife
    people=town.citizens
    var key:=int(r.job.key)
    for visitor:Array in VISITORS.get(key,[]):
        _bank(town,visitor[0],visitor[1],visitor[2],visitor[3])
    for id:int in POOLS.get(key,[]):
        _pond(town,id)
    update(.0,Vector3.ZERO,true)

func _bank(town,id:int,fraction:float,side:float,turn:float)->void:
    var size:=Library.vector(r.db.assets[id].size)
    var radius:=.52*Vector2(size.x,size.z).length()
    var best:=INF
    var anchor:=Vector3.ZERO
    var pose:=Basis()
    var metres:=0.
    var verge:=side
    for i in 43:
        var s:=r.start+r.distance*fraction+(3.24*ceili(i/2.)*(1. if i%2 else -1.))
        if s<r.start+40. or s>r.finish-45. or r.is_bridge(s) or r.road(s).id in Course.TUNNELS:continue
        for j in 6:
            var sign_x:=side if j<3 else -side
            var x:=sign_x*(5.32*r.span+radius+(j%3)*1.93)
            var p:=ground.ground(s,x)
            if not town.space(p,radius+.31) or p.y<=ground.lake_height+.07:continue
            var delta:=p.y-r.at(s).y
            if delta<-.84 or delta>3.4:continue
            var dir:Basis=town._face(s,-sign_x*deg_to_rad(turn))
            var slope:=.0
            var floor_y:=p.y
            for a:float in [-.34,.34]:
                for b:float in [-.35,.24]:
                    var h:=ground.elevation(p+dir*Vector3(a*size.x,.0,b*size.z))
                    slope=maxf(slope,absf(h-p.y))
                    floor_y=minf(h,floor_y)
            if slope>.27 or floor_y<ground.lake_height:continue
            var cost:=slope*33.+float(i)*.32+float(j)*.481+absf(delta-.47)
            if cost>=best:continue
            best=cost
            metres=s
            anchor=p-Vector3.UP*.022
            verge=sign_x
            pose=dir
    if is_inf(best):return
    var model:Node3D
    if id==WIZARD:
        model=people.person(id)
        people.dress(model,HAT)
    else:
        model=wildlife.animal(id)
    var entry:={"id":id,"node":model,"s":metres,"point":anchor,"side":verge,
        "size":size,"radius":radius,"water":false}
    town.add_child(model)
    model.transform=Transform3D(pose,anchor)
    town._cull(model,86.)
    town.used(anchor,radius+1.19)
    _shade(town,entry)
    _clear_view(town,anchor,metres)
    banks.append(entry)
    exhibits.append(entry)

# Project a footprint onto this patch of ground. A flat quad would hover
# above a bank or disappear into the slope under the rear feet.
func _shade(town,entry:Dictionary)->void:
    var shade:=MeshInstance3D.new()
    var mesh:=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    var size:Vector3=entry.size
    var width:=clampf(size.x*1.92,1.3,3.9)
    var length:=clampf(size.z*1.21,1.22,4.1)
    var placed:=entry.node as Node3D
    for x in 7:
        for z in 7:
            for delta:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE, Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
                var uv:=(Vector2(x,z)+delta)/7.
                var p:=placed.transform*Vector3((uv.x-.5)*width,0.,(uv.y-.5)*length)
                p.y=ground.elevation(p)+.021
                mesh.set_uv(uv)
                mesh.add_vertex(p-entry.point)
    mesh.index()
    shade.mesh=mesh.commit()
    shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    shade.position=entry.point
    shade.visibility_range_end=54.
    var mat:=ShaderMaterial.new()
    mat.shader=preload("res://play/contact.gdshader")
    mat.set_shader_parameter("strength",.39)
    shade.material_override=mat
    town.add_child(shade)

func _clear_view(town,anchor:Vector3,metres:float)->void:
    var eye:=r.at(metres-14.)+Vector3.UP*1.22
    for i in range(1,8):
        town.used(anchor.lerp(eye,i/8.),1.45)

func _pond(town,id:int)->void:
    var size:=Library.vector(r.db.assets[id].size)
    var padding:=.5*Vector2(size.x,size.z).length()+.16
    var circle:=clampf(size.z*.74,.66,2.82)
    if id==SWAN:circle=3.12
    if id==1052:circle=.34
    var line:=float(r.db.assets[id].get("waterline",.212))
    var draft:=line-float(r.db.assets[id].minimum[1])+.21
    var radius:=padding+circle
    for i in ground.waters.size():
        var w:Dictionary=ground.waters[i]
        if w.has("lane") or int(w.id)==1254:continue
        var h:=maxf(w.level,ground.lake_height)
        var forward:Vector3=w.direction
        forward.y=.0
        forward=forward.normalized()
        var across:=forward.cross(Vector3.UP)
        var half:=float(w.length)*.5
        if half<radius+.48:continue
        var mid:Vector3=w.center
        mid.y=h
        for side:float in [1.,-1.]:
            for out:float in [1.6,4.47,8.83,12.16]:
                for f:float in [-.63,.0,.61]:
                    var at:=f*(half-radius)
                    var p:=mid+across*side*(3.67*r.span+radius+out)+forward*at
                    if not town.space(p,radius+.14) or not _clear_water(p,radius,draft):continue
                    _install(town,id,{"point":p,"s":float(w.at)+at,"side":side,"size":size,
                        "forward":forward,"across":across,"radius":radius,"circle":circle,
                        "draft":draft,"line":line,"id":id,"water":true,
                        "surface":ground.ponds[i if w.level>=ground.lake_height else -1]})
                    return

func _clear_water(p:Vector3,radius:float,draft:float)->bool:
    var n:=ceili(radius/.66)
    for i in range(-n,n+1):
        for j in range(-n,n+1):
            if i*i+j*j>n*n:continue
            var spot:=p+Vector3(i,0.,j)*radius/n
            var level:=ground.elevation(spot)
            if level<-80. or level>p.y-draft:return false
    return true

func _install(town,id:int,entry:Dictionary)->void:
    var actor:Node3D
    if id==SWAN:
        fleet=Fleet.new(r.db)
        actor=fleet.spawn(SWAN)
        entry.riders=[fleet.ride(actor,"Seat_L"),fleet.ride(actor,"Seat_R")]
        var mesh:=PlaneMesh.new()
        mesh.size=Vector2(9.6,14.)
        mesh.subdivide_width=7
        mesh.subdivide_depth=12
        var wake:=MeshInstance3D.new()
        wake.mesh=mesh
        wake.scale=Vector3(.341,1.,.246)
        wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var material:=ShaderMaterial.new()
        material.shader=WAKE
        material.set_shader_parameter("speed",.53)
        wake.material_override=material
        town.add_child(wake)
        entry.wake=wake
    else:
        actor=wildlife.animal(id)
        wildlife.waterline(actor,entry.point.y)
        if id in [1028,1029,1042,1045,1057]:_bow_wave(town,entry)
    entry.node=actor
    entry.beat=pool.size()*2.11+.57
    town.add_child(actor)
    town._cull(actor,95.)
    town.used(entry.point,entry.radius+.16)
    _clear_view(town,entry.point,entry.s)
    pool.append(entry)
    exhibits.append(entry)

# Bow waves for the surface swimmers. The hull in the animal record spans the
# body, excluding the head, tail, feet and any outstretched flippers.
func _bow_wave(town,entry:Dictionary)->void:
    var hull:Dictionary=r.db.assets[entry.id].bodies[0]
    var size:=Library.vector(hull.size)
    # Flippers ride low and the crocodile carries its snout at the surface.
    match int(entry.id):
        1028,1029:size.x*=1.17
        1042:size.x*=1.48
        1045:size.z*=1.82
        1057:size.x*=1.26
    var shade:=MeshInstance3D.new()
    var patch:=PlaneMesh.new()
    patch.size=Vector2(size.x*2.98,size.z*2.64)
    shade.mesh=patch
    var wet:=ShaderMaterial.new()
    wet.shader=preload("res://play/contact.gdshader")
    wet.set_shader_parameter("ink",Color("103448"))
    wet.set_shader_parameter("strength",.85)
    shade.material_override=wet
    shade.visibility_range_end=33.
    shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    town.add_child(shade)
    var edge:=MeshInstance3D.new()
    var tool:=SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    # Taper both ends of the crest into the trailing wake. Break the
    # second, finer line in two where the breast is cutting the current.
    var leading:=0
    for arc in [[-1.,1.,.0],[-.93,-.45,.19],[.22,.77,.17]]:
        var first:=float(arc[0])
        var last:=float(arc[1])
        var shift:=float(arc[2])
        var steps:=ceili((last-first)*23.)
        for i in steps+1:
            var t:=float(i)/steps
            var a:=lerpf(first,last,t)
            var angle:=a*1.72
            var tip:=sqrt(maxf(.0,sin(t*PI)))
            var width:=.053*tip*(1.+sin(16.*a+.3)*.23)*(1.-shift*2.4)
            for side in [-1.,1.]:
                var u:=.722+shift+sin(14.*a)*.011+width*float(side)
                var x:=(u+.23*a*a)*sin(angle)
                var z:=u*cos(angle)-1.15*a*a
                tool.set_uv(Vector2(.5,.5+.44*float(side)))
                tool.set_color(Color(1.,1.,1.,tip*(.9+.09*cos(24.*a)-shift*1.8)))
                tool.add_vertex(Vector3(x*size.x,.0,z*size.z))
            if i:
                for k:int in [0,2,3,0,3,1]:tool.add_index(leading-2+k)
            leading+=2
    edge.mesh=tool.commit()
    var foam:=ShaderMaterial.new()
    foam.shader=wet.shader
    foam.render_priority=1
    foam.set_shader_parameter("ink",Color("d8ffff"))
    foam.set_shader_parameter("strength",.84)
    edge.material_override=foam
    edge.visibility_range_end=33.
    edge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    shade.add_child(edge)
    entry.shade=shade
    entry.crest=edge
    entry.center=float(hull.p[2])

func update(seconds:float,eye:Vector3,force:=false)->void:
    for entry in banks:
        var actor:Node3D=entry.node
        if not force and eye.distance_squared_to(entry.point)>4032.:continue
        if entry.id==WIZARD:
            people.gesture(actor,seconds*.57)
            people.blink(actor,maxf(.0,1.-absf(fmod(seconds,4.8)-2.36)*12.))
        else:
            if not wildlife.cycle(actor,seconds*.24):
                var row:Dictionary=r.db.assets[entry.id]
                if row.motion.has("Tail"):Motion.pose(actor,row,"Tail",sin(seconds*2.62)*13.)
                if row.motion.has("Head"):Motion.pose(actor,row,"Head",sin(seconds*1.34)*6.)
            wildlife.blink(actor,maxf(.0,1.-absf(fmod(seconds,3.65)-2.56)*11.))
    for entry in pool:
        var boat:bool=entry.id==SWAN
        if not force and eye.distance_squared_to(entry.point)>11150.:continue
        var actor:Node3D=entry.node
        var speed:=.886 if boat else 1.63 if entry.id in [1056,1051] else .38
        var theta:=float(entry.beat)+seconds*speed/float(entry.circle)
        var offset:Vector3=entry.across*sin(theta)+entry.forward*cos(theta)
        var face:Vector3=entry.across*cos(theta)-entry.forward*sin(theta)
        var p:Vector3=entry.point+offset*float(entry.circle)
        var phase:=seconds*(.93 if speed>1. else .48)+float(entry.beat)
        var up:=sin(phase*4.11)
        var tilt:=.0
        if entry.id==1056:
            var t:=fmod(phase*.28,1.)
            var arc:=sin(PI*clampf((t-.27)/.55,0.,1.))
            p.y+=.943*arc*arc
            tilt=-.66*sin(TAU*clampf((t-.27)/.55,0.,1.))
        var frame:=Basis.looking_at(face,Vector3.UP,true)
        var rise:=up*.044
        if entry.has("crest"):
            var surface:MeshInstance3D=entry.surface
            var level:=Weather.stream_level(surface,p,seconds)
            p.y+=level.x
            rise=up*.012-.016
            var plane:=frame
            plane.x.y=level.y*plane.x.dot(surface.basis.z)
            plane.z.y=level.y*plane.z.dot(surface.basis.z)
            var center:=p+plane.z*float(entry.center)+Vector3.UP*.009
            entry.shade.transform=Transform3D(plane,center)
            entry.crest.scale=Vector3(1.+up*.063,1.,1.+up*.031)
        actor.transform=Transform3D(frame*Basis(Vector3.RIGHT,tilt+up*.024),
            p+Vector3.UP*(rise-float(entry.line)))
        if boat:
            fleet.drive(actor,seconds*speed,.0,seconds)
            for rider:Node3D in entry.riders:
                if rider:people.blink(rider,maxf(.0,1.-absf(fmod(seconds,4.28)-2.97)*10.))
            entry.wake.transform=Transform3D(frame.scaled_local(Vector3(.341,1.,.246)),p-face*2.6+Vector3.UP*.051)
            entry.wake.material_override.set_shader_parameter("clock",seconds*.52)
        else:
            if not wildlife.cycle(actor,phase) and r.db.assets[entry.id].motion.has("Head"):
                Motion.pose(actor,r.db.assets[entry.id],"Head",sin(phase*3.15)*6.)

func in_view(p:Vector3,margin:float)->bool:
    for item in banks:
        if p.distance_squared_to(item.point)<pow(float(item.radius)+margin+1.83,2.):return true
    return false
