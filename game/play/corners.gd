## Little scenes beside the road: a barn raising, a salvage yard, a railway halt.
## Between them they give every working model in the catalogue a place to stand.
## Each stands on its own levelled patch, surveyed before the ground is laid.
extends RefCounted
const Course:=preload("res://play/course.gd")
const Library:=preload("res://inspection/library.gd")
const Weather:=preload("res://play/weather.gd")
const Machines:=preload("res://inspection/hazards.gd")
const RUG:=preload("res://play/rug.gdshader")
const Handmade:=preload("res://inspection/handmade.gd")
const DYES:=["c98c6c","7f9a84","d9ae5c","8fa3b8","a8876f"]
## Everything here is a toy on a workbench, so a loose screwdriver is as tall as
## the courier. Nothing in a scene is smaller than this many metres.
const LEAST:=1.75
const LANES:=[625,626,627,628,629,630,632,634,636,637,643,646,647]
## Per district: [name, back row, front row]. A row reads from left to right as
## seen from the road. An entry is an id, or [id, quarter turns, scale].
const SETS:=[
    [
        ["Barn raising",[395,[396,0,.8],595],[440,399,398,101,394]],
        ["Rose garden",[623,771,928,772],[770,931,615,787,624]],
        ["Village fete",[1013,929,1015],[1016,1012,1017]],
        ["Tractor spares",[148,153,144,147],[29,104,105,98,33]],
        ["Railway halt",[[697,1]],[[1214,1],1215]],
        ["Wedding morning",[613,1500],[1010,1467,1498]],
        ["Threshing day",[1241,149,1230],[35,150,410,159,446]],
        ["Kitchen garden",[617,602],[954,958,957,785,798]],
    ],[
        ["Sawmill",[1229,1237,103],[34,113,109,105,424]],
        ["Storm damage",[1236,1243],[1460,1465,1462,1458]],
        ["Forest line",[[692,1]],[[1205,1]]],
        ["Tree house",[618,397],[609,622,436,426]],
        ["Winch school",[1494,97],[107,112,110,111,116,121]],
        ["Old workings",[704,1231],[125,119,118,192]],
        ["Camp kitchen",[1497,96],[448,434,455,986,452]],
        ["Rope works",[1218,1223],[124,143,102,100]],
    ],[
        ["Boatyard",[186,158,960,962],[961,1249,1248]],
        ["Seafront balconies",[607,606,616],[610,614,608]],
        ["Chandlery",[965,969],[39,36,449,433,156]],
        ["Puncture club",[1450,1499],[1444,1445,1446,1447]],
        ["Lily pond",[794,857,805],[855,856,858,801,806]],
        ["Marina works",[1245,719],[868,898,110,1448]],
        ["Diving school",[720,715],[188,191,183,859]],
        ["Quay repairs",[1221,722],[1455,1451,1449]],
    ],[
        ["Ski jump",[702,713],[971,866,157]],
        ["Snow works",[1251,1250],[44,171,161,1466]],
        ["Ice fall",[854,852],[851,850,1253]],
        ["Avalanche school",[978,1253],[170,167,155]],
        ["Mountain tunnel",[[698,1],[1211,1]],[695,981,984]],
        ["Sledge doctor",[1228,99],[49,50,52,53,54]],
        ["Snowed-in garage",[401,414],[443,442,444,466,450]],
        ["Lost property",[1461,712],[1463,1454,1452]],
    ],[
        ["Mine head",[1232,1225],[37,999,808,813,814]],
        ["Rockfall",[1240,708],[811,819,839,865]],
        ["Salvage yard",[1227,1226],[1453,1454,1452,468]],
        ["Wild west",[998,941],[997,1259,480]],
        ["Goods line",[[693,1]],[[1209,1],699,991]],
        ["Mason's yard",[709,710],[127,128,126,131]],
        ["Water station",[1233,714],[130,129,139,872]],
        ["Dust-up",[1234,711],[132,133,138,137]],
    ],[
        ["Builders' merchant",[611,612],[605,621,600]],
        ["Roof yard",[596,599,601],[598,603,604]],
        ["Street repairs",[1267,1268],[1266,722,897,1448]],
        ["Fairground",[1257,1256],[1255,1258,1260]],
        ["Furniture sale",[404,458,402],[453,454,452,460,461,462]],
        ["Crash corner",[1464,620],[1456,1457,1459]],
        ["Signal box",[[696,1]],[884,885,[1212,1]]],
        ["Playground",[925,922],[923,924,862,861]],
    ],[
        ["Test bench",[184,181,180],[182,185,187,190]],
        ["Weigh station",[1493,1220],[151,145,152,146]],
        ["Tool museum",[437,439],[419,421,428,429,431,435,464]],
        ["Radar works",[1264,891],[177,176,469,472,189]],
        ["Storm chasers",[1496,597],[194,193,463,467]],
        ["Magnet lab",[1261,729],[134,135,136,154]],
        ["Branch line",[[691,1]],[[1213,1],168,142,447]],
        ["Pit stop",[400,441],[688,689,871,687]],
    ],
]
## Scenes that move, and how fast.
const TURNS:=.11
const SLOPE:=4.4

class Patch:
    var title:=""
    var rows:=[]
    var station:=0.
    var side:=1.
    var center:=Vector3.ZERO
    var frame:=Basis.IDENTITY ## x along the road as the driver reads it, z towards the road
    var half:=Vector2.ZERO
    var flat:=0.
    var pool:MeshInstance3D

var patches:Array[Patch]=[]
var machines:Machines
var moving:Array[Node3D]=[]
var floats:Array[Dictionary]=[]

static func item(entry) -> Dictionary:
    return {"id":int(entry[0]),"turn":int(entry[1]),"size":float(entry[2]) if entry.size()>2 else 1.} if entry is Array else {"id":int(entry),"turn":0,"size":1.}

## Rows with every model's place worked out from its measured footprint.
func _set_out(db:Library,scene:Array) -> Patch:
    var patch:=Patch.new()
    patch.title=scene[0]
    var deep:=[0.,0.]
    var wide:=0.
    for n in 2:
        var row:=[]
        var x:=0.
        for entry in scene[n+1]:
            var it:=item(entry)
            var size:=Library.vector(db.assets[it.id].size)
            it.size*=maxf(1.,LEAST/maxf(size.x,maxf(size.y,size.z)))
            if it.turn%2:size=Vector3(size.z,size.y,size.x)
            size*=it.size
            it.x=x+size.x*.5
            it.depth=size.z
            x+=size.x+.55
            deep[n]=maxf(deep[n],size.z)
            row.append(it)
        x-=.55
        for it in row:it.x-=x*.5
        wide=maxf(wide,x)
        patch.rows.append(row)
    patch.half=Vector2(wide*.5+.7,(deep[0]+deep[1]+.6)*.5+.6)
    # The front row lines up along its front, the back row stands clear behind it.
    var line:=patch.half.y-.6
    for it in patch.rows[1]:it.z=line-deep[1]*.5
    for it in patch.rows[0]:it.z=line-deep[1]-.6-float(it.depth)*.5
    return patch

func plan(r:Course,waters:Array[Dictionary],turnout) -> void:
    patches.clear()
    var zone:=int(r.job.zone)
    var key:=int(r.job.key)
    var list:Array=SETS[zone]
    var start:=key%8 if key<56 else key*5+int(r.job.cargo)
    if key==0:
        # The first bend runs between the nursery and its flower stall.
        # Party music and a picnic under the flags lead up to the reception.
        list=[
            ["Rose nursery",[770,760,771,760,770],[765,787,928,787,765]],
            ["Flower stall",[760,760],[934,930,934]],
            list[1],list[2],
            ["Garden party",[[1011,0,.85]],[933,1014,937]]
        ]
    for n in list.size():
        if patches.size()>=5:break
        var patch:=_set_out(r.db,list[(start+n)%list.size()])
        if _place(r,patch,waters,turnout):patches.append(patch)

func _place(r:Course,patch:Patch,waters:Array[Dictionary],turnout) -> bool:
    var want:float=[.30,.56,.80,.17,.68][patches.size()]
    if r.job.key==0:want=[.14,.17,.70,.77,.87][patches.size()]
    var best:=INF
    var reach:=Vector2(patch.half.x,patch.half.y).length()
    var s:=r.start+26.+patch.half.x
    while s<r.finish-26.-patch.half.x:
        var here:=s
        s+=5.
        var cost:=absf((here-r.start)/r.distance-want)
        if cost>best:continue
        if absf(r.grade(here))>.05 or absf(r.at(here+patch.half.x).y-r.at(here-patch.half.x).y)>.9:continue
        var clear:=true
        for part in r.stretches:
            if part.b<here-patch.half.x-2. or part.a>here+patch.half.x+2.:continue
            if part.id not in LANES:clear=false
        for e in r.events:
            if absf(e.s-here)<patch.half.x+7.:clear=false
        for w in waters:
            if absf(w.at-here)<patch.half.x+float(w.length)*.5+7.:clear=false
        if not clear:continue
        var dir:=r.tangent(here,patch.half.x*.6)
        dir.y=0.
        dir=dir.normalized()
        for side:float in [-1.,1.]:
            if r.job.zone==2 and side>0.:continue
            if r.beside_bay(here,side,patch.half.x):continue
            var out:=dir.cross(Vector3.UP)*side
            # Read left to right from the road.
            var frame:=Basis(-dir*side,Vector3.UP,-out)
            var center:=r.at(here)+out*(maxf(3.4*r.span,3.6)+1.5+patch.half.y)
            var gap:=INF
            for k in r.points.size():
                var p:=r.points[k]-center
                if absf(p.x)>reach+9. or absf(p.z)>reach+9.:continue
                var u:=maxf(0.,absf(p.dot(frame.x))-patch.half.x)
                var v:=maxf(0.,absf(p.dot(frame.z))-patch.half.y)
                gap=minf(gap,Vector2(u,v).length()-r.across[k].length())
            if gap<.9:continue
            if turnout.id and center.distance_to(turnout.center)<reach+Vector2(turnout.half,turnout.length).length()+2.:continue
            var free:=true
            for other in patches:
                if center.distance_to(other.center)<reach+other.half.length()+2.:free=false
            if not free:continue
            best=cost
            patch.station=here
            patch.side=side
            patch.frame=frame
            patch.center=center
    if best==INF:return false
    patch.center.y=r.at(patch.station).y-.07
    patch.flat=patch.center.y-.10
    return true

func overlapping(center:Vector2,radius:float) -> Array[Patch]:
    var near:Array[Patch]=[]
    for patch in patches:
        var reach:=radius+(patch.half+Vector2.ONE*SLOPE).length()
        if center.distance_to(Vector2(patch.center.x,patch.center.z))<=reach:near.append(patch)
    return near

func level(p:Vector3,d:float,y:float,span:float,sites:Array[Patch]) -> float:
    for patch in sites:
        var off:=p-patch.center
        var edge:=maxf(absf(off.dot(patch.frame.x))-patch.half.x,absf(off.dot(patch.frame.z))-patch.half.y)
        if edge<SLOPE:y=lerpf(y,patch.flat,(1.-smoothstep(.5,SLOPE,edge))*smoothstep(2.96*span,3.72*span,d))
    return y

func inside(p:Vector3,radius:float) -> bool:
    for patch in patches:
        var off:=p-patch.center
        if absf(off.dot(patch.frame.x))<patch.half.x+radius and absf(off.dot(patch.frame.z))<patch.half.y+radius:return true
    return false

func install(town) -> void:
    if patches.is_empty():return
    machines=Machines.new(town.db)
    for patch in patches:
        var mat:=ShaderMaterial.new()
        mat.shader=RUG
        town.ground_shade.layers.append(mat)
        var slot:=patches.find(patch)
        var dye:String=DYES[(int(town.job.key)+slot*2)%DYES.size()]
        if town.job.key==0:dye=["74965e","a9946a","769556","b98863","a7b35d"][slot]
        if patch.title in ["Boatyard","Lily pond"]:
            dye="648889" if patch.title=="Lily pond" else "af8052"
            _pool(town,patch)
        mat.set_shader_parameter("dye",Color(dye))
        mat.set_shader_parameter("felt",Handmade.shade("felt"))
        mat.set_shader_parameter("extent",patch.half)
        var slab:=MeshInstance3D.new()
        var box:=BoxMesh.new()
        box.size=Vector3(patch.half.x*2.,.55,patch.half.y*2.)
        slab.mesh=box
        slab.material_override=mat
        slab.transform=Transform3D(patch.frame,patch.center+Vector3.DOWN*.275)
        slab.visibility_range_end=150.
        slab.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        town.add_child(slab)
        for n in 2:
            for it in patch.rows[n]:_stand(town,patch,it,n)

# The lantern buoys, the skiff and the water lilies sit at their
# waterlines. Keep the shore equipment on the dry side of the slip.
func _pool(town,patch:Patch) -> void:
    var depth:=2.*patch.half.y-1.1
    var center:=.0
    if patch.title=="Boatyard":
        var back:=patch.half.y
        for it in patch.rows[1]:back=minf(back,float(it.z)-it.depth*.5)
        depth=patch.half.y-back-.23
        center=patch.half.y-.44-depth*.5
    var floor_mesh:=PlaneMesh.new()
    floor_mesh.size=Vector2(patch.half.x*2.-1.1,depth)
    floor_mesh.subdivide_depth=ceili(depth)
    floor_mesh.material=town.valley.sky.stream
    var pool:=MeshInstance3D.new()
    pool.mesh=floor_mesh
    pool.transform=Transform3D(patch.frame,patch.center+patch.frame*Vector3(.0,.058,center))
    pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pool.visibility_range_end=150.
    town.add_child(pool)
    patch.pool=pool

func _stand(town,patch:Patch,it:Dictionary,row:int) -> void:
    var entry:Dictionary=town.db.assets[it.id]
    var size:=Library.vector(entry.size)
    var middle:=Library.vector(entry.minimum)+size*.5
    middle.y=0.
    var lean:=sin(it.id*2.4)*(.10 if it.turn%2==0 else 0.)
    var turn:=Basis(Vector3.UP,it.turn*PI*.5+lean).scaled_local(Vector3.ONE*it.size)
    # Flat things lie propped up to be seen, and roofs stand on the ground they hang over.
    var low:=float(entry.minimum[1])
    var lift:float=(-low*it.size if (low>0. or low<-.12) and it.id not in [400,704,720,1218,1220,1266] else 0.)
    var afloat:=patch.pool!=null and int(it.id) in [961,1248,1249,855,856,858]
    if afloat:lift=.048
    var node:Node3D=town._single(it.id,patch.center+patch.frame*(Vector3(it.x,lift+.01,it.z)-turn*middle),patch.frame*turn,118. if row==0 else 96.)
    var seat:=patch.center+patch.frame*Vector3(it.x,0.,it.z)
    town.ground_shade.oval(seat,patch.frame*turn,Vector2(size.x,size.z)*.71+Vector2.ONE*.28,.91)
    if node and machines.bind(node,it.id):moving.append(node)
    if node and afloat:
        var roll:=.014 if it.id<900 else .034 if it.id==1249 else .084
        floats.append({"body":node,"rest":node.transform,"phase":it.x*.87,"roll":roll,"surface":patch.pool})

func tick(seconds:float,eye:Vector3) -> void:
    for node in moving:
        if eye.distance_squared_to(node.position)<4900.:machines.cycle(node,fposmod(seconds*TURNS,1.))
    for item in floats:
        var rest:Transform3D=item.rest
        if eye.distance_squared_to(rest.origin)>67.*67.:continue
        var surface:MeshInstance3D=item.surface
        var wave:=Weather.stream_level(surface,rest.origin,seconds)
        rest.origin.y=surface.position.y+wave.x
        rest.basis=Basis(surface.basis.x,-atan(wave.y))*rest.basis
        rest.basis*=Basis(Vector3.BACK,item.roll*cos(seconds*1.54+item.phase))
        item.body.transform=rest
