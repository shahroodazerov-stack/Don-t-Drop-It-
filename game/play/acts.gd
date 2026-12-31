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
    [["lane",[750],1.],["rows",[760,765],1.],["grid",[740,752],.9],["lane",[748],.85],["wall",[807,803],1.3]],
    [["wall",[830,822],.62],["lane",[733],1.2],["wall",[822,804],.7],["grid",[734],.6]],
    [["wall",[826,829,827],.72],["lane",[840],1.15],["wall",[822,827],.8],["rows",[843,842],1.],["wall",[811,827,826],.8]],
    [],
    [["wall",[810,822],.8],["grid",[1000],1.5],["lane",[735],1.1],["wall",[811,810],1.1],["grid",[1003],1.2],["rows",[846,844],1.1]],
]
const LENGTH:=46.
const REST:=9.
var town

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
        # Broad side to the road.
        var turned:=ext.z>ext.x
        var wide:=(ext.z if turned else ext.x)*f
        var deep:=(ext.x if turned else ext.z)*f
        var at:=s+wide*.5
        s+=wide*.86
        n+=1
        # Never hide the inside of a bend.
        if not _open(at) or _bend(at)*side>.09:continue
        var x:float=side*(3.4*town.span+1.6+deep*.5+(1.7 if n%3==0 else 0.))
        var p:Vector3=town.valley.ground(at,x)
        if p.y<town.r.at(at).y-2.6 or p.y<town.valley.lake_height+.2:continue
        var dir:Basis=town._face(at,(PI*.5 if turned else 0.)+(PI if n%2 else 0.)+town.rng.randf_range(-.12,.12))
        var along:Basis=town._face(at,PI*.5)
        if not town.fits(p,along,Vector3(deep*.5,ext.y*f*.5,wide*.5)*.92,1.2):continue
        var offset:=(Library.vector(town.db.assets[id].minimum)+.5*ext)*f
        offset.y=float(town.db.assets[id].minimum[1])*f
        var low:float=p.y
        for u:float in [-.4,.4]:
            for v:float in [-.4,.4]:low=minf(low,town.valley.elevation(p+along*Vector3(u*deep,0.,v*wide)))
        p.y=maxf(low,p.y-ext.y*f*.3)-.25
        town._stamp(id,Transform3D(dir.scaled_local(Vector3.ONE*f),p-dir*offset),170.)
        claims.append([p,along,Vector3(deep*.5,0.,wide*.5)])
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

func _grid(ids:Array,size:float,s:float,till:float,side:float) -> void:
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
            var dir:Basis=town._face(at,-side*.6) if id>=860 else Basis(Vector3.UP,town.rng.randf()*TAU)
            town._stamp(id,Transform3D(dir.scaled_local(Vector3.ONE*size),p-Vector3.UP*.08),150.,radius)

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
