## The road is staged in acts. Every fifty metres or so the scenery closes in on the
## truck or opens up again, so no stretch is bare hillside and no two follow alike.
extends RefCounted
const Library:=preload("res://inspection/library.gd")
## wall: great rocks shoulder to shoulder. lane: tall trees in step, close to the road.
## rows: low planting in long rows up the hill. grid: trees or machines set out in ranks.
## Each entry is [kind, model ids, scale].
const PLAY:=[
    [["lane",[746],1.],["grid",[738,737],.85],["rows",[793,952],1.],["lane",[745],.95],["rows",[761,765],1.],["wall",[822],.62]],
    [["lane",[733],1.15],["wall",[822,810],.72],["lane",[745],1.],["rows",[762,763],1.],["wall",[803,804,822],.9]],
    [["lane",[750],1.],["terrace",[760,765,739],1.],["grid",[740,752],.9],["lane",[748],.85],["wall",[807,803],1.3]],
    [["wall",[830,822],.62],["lane",[733],1.2],["wall",[822,804],.7],["grid",[734],.6]],
    [["wall",[826,829,827],.72],["lane",[840],1.15],["wall",[822,827],.8],["rows",[843,842],1.],["wall",[811,827,826],.8]],
    [],
    [["wall",[810,822],.8],["grid",[1000],1.5],["lane",[735],1.1],["wall",[810,810,811,810,804,810,803],1.07],["grid",[1003],1.2],["rows",[846,844],1.1]],
]
const LENGTH:=46.
const REST:=9.
var town
const Harvest:=preload("res://play/harvest.gd")
var harvests:Array[Harvest]=[]

func tick(seconds:float,viewer:Vector3) -> void:
    for picking in harvests:picking.tick(seconds,viewer)

func build(where) -> void:
    town=where
    var list:Array=PLAY[town.zone]
    if list.is_empty():return
    var r=town.r
    var n:=int(town.job.key)
    var s:float=r.start+30.
    while s+LENGTH*.5<r.finish-24.:
        var till:=minf(s+LENGTH,r.finish-24.)
        for side:float in [-1.,1.]:
            # The far side plays a different act. Lanes stand on both sides.
            var act:Array=list[n%list.size()]
            if side>0. and act[0]!="lane":act=list[(n+2)%list.size()]
            if town.zone==2 and side>0.:
                if act[0]!="lane":continue
            call("_"+String(act[0]),act[1],float(act[2]),s,till,side)
        s=till+REST
        n+=1

func _open(s:float) -> bool:
    var id:=int(town.r.road(s).id)
    return not town.r.is_bridge(s) and id not in town.Course.TUNNELS and id not in town.Course.JUNCTIONS and id not in [644,645,694]

## Which way the road bends here. Positive to the right.
func _bend(s:float) -> float:
    return town.r.tangent(s-9.).cross(town.r.tangent(s+13.)).y*-1.

func _wall(ids:Array,size:float,s:float,till:float,side:float) -> void:
    var claims:=[]
    var n:=0
    while s<till:
        var id:int=ids[n%ids.size()]
        var ext:=Library.vector(town.db.assets[id].size)
        var f:float=size*town.rng.randf_range(.88,1.12)
        # Face the broad side toward the road. Give the basalt a broken
        # profile of low ledges and occasional tilted slate fins.
        var turned:=ext.z>ext.x
        var wide:=(ext.z if turned else ext.x)*f
        var deep:=(ext.x if turned else ext.z)*f
        var stone:=id in [810,811]
        var lean:=.0
        var scale_by:=Vector3.ONE*f
        if stone:
            var fan:=1.54 if id==811 else 1.1
            wide*=fan
            if turned:scale_by.z*=fan
            else:scale_by.x*=fan
            scale_by.y*=(.59 if id==811 else .84)+.21*sin(s*.17+side)
            lean=(.29 if id==811 else .12)*sin(s*.34+side)
        var at:=s+wide*.5
        s+=wide*(.69 if stone else .86)
        n+=1
        # Never hide the inside of a bend.
        if not _open(at) or _bend(at)*side>.09:continue
        var x:float=side*(3.4*town.span+1.6+deep*.5+(1.7 if n%3==0 else 0.))
        var p:Vector3=town.valley.ground(at,x)
        if p.y<town.r.at(at).y-2.6 or p.y<town.valley.lake_height+.2:continue
        var along:Basis=town._face(at)
        var yaw:float=(.0 if turned else PI*.5)+(PI if n%2 else .0)+town.rng.randf_range(-.12,.12)
        var dir:=Basis(along.x,lean)*along*Basis(Vector3.UP,yaw)
        var height:=ext.y*scale_by.y
        var half:=Vector3(deep*.5,height*.5,wide*.5+absf(sin(lean))*height)
        if not town.fits(p,along,half*.92,1.2):continue
        var offset:=(Library.vector(town.db.assets[id].minimum)+.5*ext)*scale_by
        offset.y=float(town.db.assets[id].minimum[1])*scale_by.y
        var low:float=p.y
        for u:float in [-.4,.4]:
            for v:float in [-.4,.4]:low=minf(low,town.valley.elevation(p+along*Vector3(u*deep,0.,v*wide)))
        p.y=maxf(low,p.y-height*.3)-maxf(.25,height*.095)
        town._stamp(id,Transform3D(dir.scaled_local(scale_by),p-dir*offset),170.)
        claims.append([p,along,half])
    # Neighbours in one wall may touch, so the ground is claimed at the end.
    for c in claims:town.claim(c[0],c[1],c[2])

func _lane(ids:Array,size:float,s:float,till:float,side:float) -> void:
    var vows:bool=town.job.event=="vows"
    var n:=int(side>0.)
    while s<till:
        # The avenue opens on the inside of bends. Stagger the two sides
        # and leave space for a view of the chapel between the cherry trees.
        var id:int=747 if vows and n%3==0 else ids[0]
        var scale_by:=size*(.73 if vows else .86 if id==746 else 1.)
        var ext:=Library.vector(town.db.assets[id].size)
        var crown:=maxf(ext.x,ext.z)*.5*scale_by
        var at:=s
        s+=clampf(crown*2.72,6.2,10.3)+town.rng.randf_range(-.38,.94)
        n+=1
        if not _open(at) or _bend(at)*side>.12:continue
        var f:float=scale_by*town.rng.randf_range(.87,1.12)
        if vows and id==746:f*=.83
        var dir:=Basis(Vector3.UP,town.rng.randf()*TAU).scaled_local(Vector3.ONE*f)
        var x:float=side*(4.52*town.span+crown+.9)
        var p:Vector3=town.verge(id,at,x,dir,2.07)
        var radius:=clampf(crown*.8,.64,2.15)
        if p.y<town.r.at(at).y-2.6 or p.y<town.valley.lake_height+.2 or not town.space(p,radius):continue
        if town.fair.obscured(p,crown):continue
        town._stamp(id,Transform3D(dir,p-Vector3.UP*.12),154.,radius)

func _rows(ids:Array,size:float,s:float,till:float,side:float) -> void:
    for row in 5:
        var id:int=ids[row%ids.size()]
        var ext:=Library.vector(town.db.assets[id].size)
        var turned:=ext.x>ext.z
        var step:=maxf(ext.x,ext.z)*size*1.04
        var x:float=side*(3.4*town.span+3.4+row*3.1)
        var at:=s
        while at<till:
            var here:=at
            at+=step
            if not _open(here):continue
            var p:Vector3=town.valley.ground(here,x)
            if p.y<town.r.at(here).y-3. or p.y<town.valley.lake_height+.2 or not town.space(p,.8):continue
            town._stamp(id,Transform3D((town._hill(here,x,.8)*Basis(Vector3.UP,PI*.5 if turned else 0.)).scaled_local(Vector3.ONE*size),p-Vector3.UP*.06),96. if row<2 else 120.)
        # One claim per stride keeps trees out of the rows, not the rows out of each other.
    for k in floori((till-s)/5.):
        for x:float in [6.5,12.]:town.used(town.valley.ground(s+k*5.,side*(3.4*town.span+x)),2.6)

# Clipped edge, two trellises of lemon trees and a strip of lavender.
# Follow the chord of the actual bank so the posts meet the ground.
func _terrace(ids:Array,size:float,s:float,till:float,side:float) -> void:
    for row in 4:
        var id:int=ids[[0,2,1,2][row]]
        var entry:Dictionary=town.db.assets[id]
        var citrus:=id==739
        var width:=5.024 if citrus else float(entry.anchors.RowEnd[0])-float(entry.anchors.RowStart[0])
        var f:float=size*[.79,.86,.91,.83][row]
        var unit:=f*width
        var step:=unit+(1.3 if citrus else .0)
        var x:float=side*(3.44*town.span+3.39+row*3.)
        var at:=s+unit*.5+(2.31 if row==3 else .0)
        while at<till-unit*.5:
            var here:=at
            at+=step
            if not _open(here):continue
            var a:Vector3=town.valley.ground(here-unit*.5,x)
            var b:Vector3=town.valley.ground(here+unit*.5,x)
            var p:=(a+b)*.5
            var across:=b-a
            var length:=across.length()
            if length<unit*.66 or length>unit*1.4:continue
            if p.y<town.valley.lake_height+.22 or not town.space(p,1.):continue
            if absf(p.y-town.valley.elevation(p))>.22:continue
            across/=length
            if absf(across.y)>(.16 if citrus else .32):continue
            var front:=across.cross(Vector3.UP).normalized()
            var frame:=Basis(across,front.cross(across),front)
            var scale_by:=Vector3((length+.042)/width,f*(.71 if id==760 else 1.),f)
            town._stamp(id,Transform3D(frame.scaled_local(scale_by),p-Vector3.UP*.088),108.)
        for k in floori((till-s)/4.):
            town.used(town.valley.ground(s+k*4.,x),1.68)

func _grid(ids:Array,size:float,s:float,till:float,side:float) -> void:
    if town.zone in [0,2]:
        _grove(size,s,till,side)
        return
    var id:int=ids[int(town.job.key)%ids.size()]
    var ext:=Library.vector(town.db.assets[id].size)
    var gap:=maxf(ext.x,ext.z)*size*1.32
    var radius:=clampf(maxf(ext.x,ext.z)*size*.4,.6,2.4)
    for row in 4:
        for k in floori((till-s)/gap):
            var at:=s+(k+.5)*gap
            if not _open(at):continue
            var x:float=side*(3.5*town.span+radius+1.6+row*gap*.94)
            var p:Vector3=town.valley.ground(at,x)
            if p.y<town.r.at(at).y-4. or p.y<town.valley.lake_height+.2 or not town.space(p,radius):continue
            if town.fair.obscured(p,radius):continue
            var dir:Basis=town._face(at,-side*.6) if id>=860 else Basis(Vector3.UP,town.rng.randf()*TAU)
            town._stamp(id,Transform3D(dir.scaled_local(Vector3.ONE*size),p-Vector3.UP*.08),150.,radius)

## One packing stand can work a whole orchard. Give it a clear view
## across the verge and build up a retaining wall to the highest corner.
func picking(where) -> void:
    town=where
    if not town.zone in [0,2]:return
    var r=town.r
    var lime:bool=town.zone==2
    var key:int=town.job.key
    if key<56 and key not in [0,2,4,7,16,18,21,22]:return
    if key>=56 and key%3==0:return
    var want:float=r.start+(.217+.165*(key%4))*r.distance
    var best:=INF
    var patch:={}
    for n in range(42,int(r.distance)-36,5):
        var s:float=r.start+n
        var cost0:=absf(s-want)*.061
        if cost0>best or not _open(s) or absf(r.grade(s))>.093:continue
        for side:float in [-1.] if lime else [1.,-1.]:
            for distance:float in [4.74,6.88,9.21]:
                var x:float=side*(3.41*town.span+distance)
                var p:Vector3=town.valley.ground(s,x)
                var lane:float=r.at(s).y
                if p.y<lane-1.32 or p.y>lane+2.48 or town.valley.submerged(p-Vector3.UP*.69):continue
                if not town.space(p,3.33) or town.fair.obscured(p,3.369):continue
                var frame:Basis=town._face(s,-side*PI*.5)
                var high:=p.y
                var low:=p.y
                for a in [-2.71,.0,2.71]:
                    for b in [-1.908,.0,1.908]:
                        var y:float=town.valley.elevation(p+frame*Vector3(a,.0,b))
                        high=maxf(y,high)
                        low=minf(y,low)
                if high-low>1.195:continue
                var price:=cost0+(1.52 if distance>7. else .0)+.48*distance+4.13*(high-low)
                if price>=best:continue
                best=price
                p.y=high+.164
                patch={"title":"Picking","center":p,"station":s,"frame":frame,"rows":[],"half":Vector2(3.,2.2)}
    if patch.is_empty():return
    var place:=Harvest.new()
    place.open(town,patch,Color("ec8524") if lime else Color("b92a36"))
    harvests.append(place)
    town.used(patch.center,3.661)
    town.used(patch.center+patch.frame.z*3.04,2.616)
    var tree:Vector3=patch.center+patch.frame*Vector3(-1.101,-.882 if lime else -.041,-.524)
    town._stamp(740 if lime else 737,Transform3D(patch.frame,tree),151.,.0,true)

## Follow the fall of the bank, stepping the rows sideways. A steep bank
## is better for cypresses than a row of identical tubs balanced on an edge.
func _grove(f:float,s:float,till:float,side:float) -> void:
    var lime:bool=town.zone==2
    var salt:=roundi(s/5.)+int(town.job.seed)%233
    for row in 4:
        var step:=6.48+row*.721
        for i in floori((till-s)/step):
            var seed0:=salt+17*i+67*row
            var at:=s+(i+.444)*step+sin(seed0*.432)*1.381+row*.562
            if not _open(at):continue
            var x:float=(7.72+3.54*(town.span-1.)+5.731*row+.87*cos(seed0*2.13))*side
            var p:Vector3=town.valley.ground(at,x)
            if p.y<town.r.at(at).y-3.2 or p.y<town.valley.lake_height+1.13:continue
            if town.fair.obscured(p,2.371):continue
            var dir:Basis=town._face(at,-side*PI*.5)
            var slope:=.0
            for v:Vector3 in [dir.x,-dir.x,dir.z,-dir.z]:
                slope=maxf(slope,absf(town.valley.elevation(p+v*1.569)-p.y))
            var grade_ok:=slope<.681
            var n:=posmod(seed0,11)
            var id:=740 if lime else (737 if n<7 else 738)
            if lime and (not grade_ok or n in [0,2,5,10]):
                id=750 if n%3==0 or row==0 else (752 if n%2 else 751)
            if row>1 and n in [3,9]:continue
            var span:=f*(1.07+.182*cos(seed0)+.121*sin(seed0*.72))
            var radius:=clampf(float(town.db.assets[id].size[0])*.427*span,.673,3.081)
            if not town.space(p,radius):continue
            var posture:=Basis(Vector3.UP,seed0*.739).scaled_local(Vector3(span,span*(1.055+.104*cos(seed0*1.961)),span))
            var depth:=(.117 if id!=740 else .873)+minf(.23,slope*.67)
            town._stamp(id,Transform3D(posture,p-Vector3.UP*depth*posture.y.length()),152.,radius)

## Riverton: shop fronts edge to edge along a pavement, with a gap here and there.
func street(where,ids:Array) -> void:
    town=where
    var r=town.r
    for side:float in [-1.,1.]:
        var s:float=r.start+27.
        var n:=0
        while s<r.finish-22.:
            var id:int=town._deal(ids)
            var ext:=Library.vector(town.db.assets[id].size)
            var f:=.94
            var half:=ext*f*.5
            var at:=s+half.x
            if at+half.x>r.finish-20.:break
            if not _open(at) or not town.lot(id,at,side,f):
                s+=3.
                continue
            n+=1
            s=at+half.x+(5.2 if n%4==0 else .7)
    # Street furniture in step, lamps on one side and trees on the other.
    for k in floori((r.distance-50.)/7.):
        var at:float=r.start+26.+k*7.
        if not _open(at):continue
        for side:float in [-1.,1.]:
            var id:int=[882,926,900,753,916,913,753,909][(k*2+int(side>0.)*3)%8]
            if id==882 and town.job.night:continue
            var x:float=side*(4.75 if id!=753 else 5.2)*town.span
            var p:Vector3=town.valley.ground(at,x)
            var radius:=.75 if id!=882 else .4
            if not town.space(p,radius,-.15):continue
            town._stamp(id,Transform3D(town._face(at,-side*PI*.5).scaled_local(Vector3.ONE*(.8 if id==753 else 1.)),p),95. if id in [753,882] else 52.,radius)

# Between the freight yard and the first shops there is a small square.
# Fill the free side of the pavement, clear of the loading platform.
func forecourt() -> void:
    var out:=1. if int(town.job.key)%2==0 else -1.
    match town.job.event:
        "clock","tram","robot":
            # Last departure. Leave room for a passenger at the timetable.
            var stop:=_canopy(902,out)
            _pavement(904,stop-3.77,out,1.86)
            _pavement(903,stop+3.46,out,1.24)
            _pavement(916,stop+5.27,out,1.81)
        "neon","chime":
            var stand:=_canopy(907,out)
            _pavement(909,stand-6.08,out,1.61)
            _pavement(910,stand-3.35,out,1.27)
            _pavement(915,stand+3.11,out,1.41)
        _:
            _pavement(926,12.85,out,1.89)
            _pavement(901,16.32,out,1.79)
            _pavement(911,20.61,out,1.81)
    _pavement(900,22.41,-out,1.98)
    _pavement(916,24.27,-out,1.53)

func _canopy(id:int,out:float) -> float:
    for s:float in [17.6,19.1,16.1,21.]:
        for x:float in [2.44,3.06]:
            if _pavement(id,s,out,x):return s
    return 17.6

func _pavement(id:int,metres:float,side:float,back:float) -> bool:
    var at:float=town.r.start+metres
    if not _open(at):return false
    var row:Dictionary=town.db.assets[id]
    var half:=Library.vector(row.size)*.5
    var p:Vector3=town.valley.ground(at,side*(3.28*town.span+back))
    var facing:Basis=town._face(at,-side*(1.01 if id in [903,904,910] else PI*.5))
    if not town.fits(p,facing,half,.71):return false
    # Keep the step flush with the pavement. A bay that needs more
    # levelling than the curb can hide stays open.
    var floor_y:=p.y
    var top:=p.y
    for x:float in [-half.x,half.x]:
        for z:float in [-half.z,half.z]:
            var q:=p+facing*Vector3(x,.0,z)
            var h:float=town.valley.elevation(q)
            floor_y=minf(floor_y,h)
            top=maxf(top,h)
            if town.valley.from_path(q)<3.28*town.span+.27:return false
    if top-floor_y>.18 or floor_y<=town.valley.lake_height:return false
    p.y=floor_y-.016
    var foot:=Library.vector(row.minimum)+Vector3(half.x,.0,half.z)
    var place:=Transform3D(facing,p-facing*foot)
    if town.job.night and id in [902,907]:
        var model:Node3D=town._single(id,place.origin,facing,67.)
        town.street.lights(model,"On",true)
        town.lamps.append({"body":model,"s":at})
        town.ground_shade.props(id,row,[place])
    else:town._stamp(id,place,67.)
    town.claim(p,facing,half)
    return true
