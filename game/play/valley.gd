## Continuous hills around the road. A common grid avoids pinching the inside
## of a switchback. Placed scenery reads the exact same triangles it stands on.
extends Node3D
const Course := preload("res://play/course.gd")
const Weather := preload("res://play/weather.gd")
const Corners := preload("res://play/corners.gd")
const WATER_LEVEL := {
    650:-5.4,651:-2.04,652:-3.91,653:-3.13,654:-2.55,655:-1.33,
    656:-4.86,657:-1.12,658:-10.7,659:-3.6,660:-7.,661:-3.63,
    1216:-3.,1217:-2.3,1218:-1.45,1219:-2.63,1254:-.396
}
const UNIT := 1.132
const TILES := 16
const HALO := 3
const PLATFORM_EDGE := 6.1
const NEAR := 7.
const Far := preload("res://play/distance_view.gd")
var r: Course
var sky: Weather
var zone := 0
var tiles := {}
var records := {}
var step := 0
var span := 0.
var land := FastNoiseLite.new()
var hills := FastNoiseLite.new()
var cut := FastNoiseLite.new()
var river := {}
const POOL:=preload("res://play/pool.gdshader")
var ponds:Array[MeshInstance3D]=[]
var pool_material:ShaderMaterial
var platforms: Array[Dictionary] = []
var horizon := Node3D.new()
var waters: Array[Dictionary] = []
var turnout:=preload("res://play/turnout.gd").new()
var corners:=Corners.new()
var q := 2
var chunks: Array = []
var knots := PackedVector3Array()
var lateral := PackedVector3Array()
var directions := PackedVector3Array()
var station := PackedFloat32Array()
var strata := PackedInt32Array()
var floor_value := PackedFloat32Array()
var contour := PackedFloat32Array()
var colors := PackedColorArray()
var flat := PackedFloat32Array()
var hem := PackedVector2Array() ## metres along the road, metres out from its edge
var types := PackedInt32Array()
var clear := PackedFloat32Array()
var nearest := PackedInt32Array()
var distances := PackedFloat32Array()
var base := Vector2i()
var count := Vector2i()
var stride := 0
var spacing := 2.94
var margin := 0.
var height_min := 999.
var lake_height := -3.2
var cape:=false
var rng := RandomNumberGenerator.new()

func prepare(road:Course, sky_light:Weather) -> void:
    name="Landscape"
    r=road
    cape=r.waterfront()
    sky=sky_light
    zone=r.job.zone
    span=r.span
    q=sky.quality
    rng.seed=r.job.seed+765
    _setup(land, .044,3,1)
    _setup(hills,.009,3,5)
    _setup(cut,.096,3,11)
    margin=52. if q else 39.
    for end:float in [r.start,r.finish]:
        var center:=r.at(end)
        var radius:=34. if r.wide else (30. if end==r.finish or int(r.job.origin)<1480 else 18.4)
        platforms.append({"point":center,"length":radius,"rise":center.y})
        # A hangar behind a long trailer can extend well beyond the usual
        # loading yard. Level its side of the road without widening the
        # whole clearing, especially on the final launch.
        var site:=int(r.job.end if end==r.finish else r.job.origin)
        var size:=Course.Library.vector(r.db.assets[site].size)
        var rear:=9.6 if r.wide else 3.2
        var setback:=11.9 if r.wide else 7.9
        if Vector2(setback+size.z,rear+.5*size.x).length()>radius-1.5:
            var side:=r.apron(end==r.finish)
            var offset:=r.frame(end,.0)*Vector3(-side*(setback+.5*size.z),.0,-rear)
            var depth:=.5*Vector2(size.x,size.z).length()+5.5
            platforms.append({"point":offset,"length":depth,"rise":center.y,"warehouse":true})
    for g in r.stretches:
        if g.id in WATER_LEVEL:
            var high := r.at(g.a).y
            var value := float(WATER_LEVEL[g.id])
            var bed := float(high)+value
            var dir := (r.at(g.b)-r.at(g.a)).normalized()
            var stream := {"at":g.x,"level":bed,"s":float(g.a),"e":float(g.b),"depth":-value,
                "center":r.at(g.x),"length":g.b-g.a,"direction":dir, "id":g.id}
            # Channel offset from the bridge centre, measured along the road.
            if g.id in [1216,1217,1219]:
                stream["lane"]={1216:2.17,1217:4.58,1219:.0}[int(g.id)]*span
                stream["across"]=dir.cross(Vector3.UP)
            river[g.index]=stream
            waters.append(stream)
    for part in r.stretches:
        if part.id in Course.JUNCTIONS:
            var size:Array=r.db.assets[part.id].size
            var center:Vector3=part.pose*Course.Library.vector(r.db.assets[part.id].minimum).lerp(Course.Library.vector(r.db.assets[part.id].maximum),.5)
            var road_side:=r.at(part.x)
            # Side roads lie level with ours for as far as they go.
            platforms.append({"point":Vector3(center.x,road_side.y,center.z),"length":maxf(size[0],size[2])*.5,"rise":road_side.y})
    if r.job.twist in ["round","local","relay","shoal"]:
        for bay in r.bays:
            var curb:=r.at(bay.x,bay.y*(r.width(bay.x)+1.6))
            platforms.append({"point":curb,"length":3.85 if r.job.twist=="relay" else 3.2,"rise":curb.y})
    turnout.plan(r,waters)
    corners.plan(r,waters,turnout)
    _survey()
    add_child(horizon)
    horizon.name="HighCountry"

func _setup(which:FastNoiseLite,freq:float,octaves:int,n:int) -> void:
    which.seed=int(r.job.seed)+n
    which.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    which.frequency=freq
    which.fractal_type=FastNoiseLite.FRACTAL_FBM
    which.fractal_octaves=octaves

func _survey() -> void:
    var low := Vector2i(100000,100000)
    var high := -low
    var samples := ceili(r.total/spacing)
    for i in range(-2,samples+4):
        var s := spacing*i
        var pt := r.at(s)
        var key := Vector2i(floori(pt.x/UNIT),floori(pt.z/UNIT))
        height_min=minf(height_min,pt.y)
        knots.append(pt)
        lateral.append((r.at(s,1.)-pt).normalized())
        station.append(s)
        strata.append(r.road(s).index)
        low=low.min(key)
        high=high.max(key)
        var square := Vector2i(floori(pt.x/(UNIT*TILES)),floori(pt.z/(UNIT*TILES)))
        for y in range(-HALO,HALO+1):
            for x in range(-HALO,HALO+1):
                var tile := square+Vector2i(x,y)
                if not tiles.has(tile) and x*x+y*y<=HALO*HALO+2:
                    tiles[tile]=true
    var rim := Vector2i.ONE*((HALO+1)*TILES+3)
    base=low-rim
    count=high-low+2*rim+Vector2i.ONE
    stride=count.x
    var n := count.x*count.y
    contour.resize(n)
    contour.fill(-200.)
    floor_value.resize(n)
    floor_value.fill(-200.)
    nearest.resize(n)
    nearest.fill(-1)
    distances.resize(n)
    distances.fill(1.e7)
    colors.resize(n)
    hem.resize(n)
    clear.resize(n)
    clear.fill(INF)
    lake_height=height_min-(1.832 if zone==2 else 6.7)
    # Each knot only owns ground on its side of both neighbouring
    # perpendicular bisectors. Clip each scan line to this strip, then
    # compare the surviving samples as usual (the road may double back).
    var radius := (HALO+1)*TILES+1
    var column := PackedFloat32Array()
    column.resize(radius*2+1)
    for i in knots.size():
        directions.append((knots[mini(knots.size()-1,i+1)]-knots[maxi(0,i-1)]).normalized())
        var p := knots[i]
        var nx := p.x/UNIT
        var nz := p.z/UNIT
        var px := floori(nx)-base.x
        var pz := floori(nz)-base.y
        var fx := nx-floorf(nx)
        var fz := nz-floorf(nz)
        var planes := PackedVector4Array()
        for j in [i-1,i+1]:
            if j<0 or j>=knots.size(): continue
            var x := (knots[j].x-p.x)/UNIT
            var z := (knots[j].z-p.z)/UNIT
            planes.append(Vector4(x,z,.5*(x*x+z*z),floorf(knots[j].z/UNIT)-floorf(nz)))
        for a in range(-radius,radius+1): column[a+radius]=(a-fx)*(a-fx)
        for a in range(-radius,radius+1):
            var dy := a-fz
            var left := -radius
            var right := radius
            # (sample - p) dot (neighbour - p) <= |neighbour - p|²/2
            # Round outwards so neither precision nor ties leave a crack.
            for plane in planes:
                # Only a knot covering this part of our square can win it.
                if absf(a-plane.w)>radius: continue
                var reach := plane.z-dy*plane.y
                if plane.x==0.:
                    if reach<-.0001: right=-radius-1
                    continue
                var edge := clampf(fx+reach/plane.x,-radius-1.,radius+1.)
                if plane.x>0.:
                    var first := ceili(plane.x)-radius
                    right=mini(right,maxi(ceili(edge),first-1))
                else:
                    var last := floori(plane.x)+radius
                    left=maxi(left,mini(floori(edge),last+1))
            if left>right: continue
            var idx := (pz+a)*stride+px+left
            var stop := idx+right-left+1
            var c := left+radius
            var dy2 := dy*dy
            while idx < stop:
                var dist := dy2+column[c]
                if distances[idx]>dist:
                    nearest[idx]=i
                    distances[idx]=dist
                c+=1
                idx+=1

func _vertex(point:Vector2i,index:int,platforms_here:Array[Dictionary],sites:Array[Corners.Patch]) -> void:
    var at := nearest[index]
    if at<0: return
    var p := Vector3(point.x*UNIT,0,point.y*UNIT)
    var diff := p-knots[at]
    diff.y=0.
    var s := station[at]+diff.dot(directions[at])
    var x := diff.dot(lateral[at])
    var d := sqrt(distances[index])*UNIT
    clear[index]=d
    var section := strata[at]
    var lane: Dictionary=r.stretches[section]
    var id := int(lane.id)
    var base_y := knots[at].y
    var ground := base_y-.101
    var verge := d-3.38*span
    var edge := absf(x)-3.38*span
    var tint := .0
    if d<11. or absf(x)<6.:
        ground = r.at(s).y-.105
        if id in [640,641,642,639,638,644,645,1238,1242,1269]:
            ground-= (.29 if id not in [640,1269] else .64)*(1.-smoothstep(2.61,4.4,absf(x)))
    if id==694 and absf(s-float(lane.x))<2.85: ground=base_y-.187
    var grass := land.get_noise_2d(p.x,p.z)
    var crown := hills.get_noise_2d(p.x,p.z)
    var slope := cut.get_noise_2d(p.x,p.z)
    var bowl := .551+.71*crown+.34*grass
    var uphill := (x<0.) if zone not in [1,3,6] else (x>0.)
    if zone==2 and x>0.: uphill=false
    var clip_height := 1.
    var depth := maxf(.0,verge)
    var build := smoothstep(.08,4.6,verge)
    var flowing := 1.-smoothstep(4.,22.,absf(s-r.start))
    flowing = maxf(flowing,1.-smoothstep(4.,22.,absf(s-r.finish)))
    clip_height *= 1.-flowing
    for pad in platforms_here:
        var delta_x:float=p.x-pad.point.x
        var delta_z:float=p.z-pad.point.z
        var flat_edge:=delta_x*delta_x+delta_z*delta_z
        clip_height = minf(clip_height,smoothstep(pad.length*pad.length,pow(float(pad.length)+PLATFORM_EDGE,2.),flat_edge))
    if id==694:
        clip_height *= smoothstep(3.,7.,absf(s-lane.x))
    var increase := (.132+.38*bowl) if uphill else (.158*crown+.108*grass-.088)
    if zone==0 and x>0.: increase-=.12
    if zone==2 and x>0.: increase = -.41+.07*grass
    if zone==4: increase = (.44 if uphill else -.14) + crown*.73
    if zone==5: increase = .052+crown*.19
    if zone==6: increase = .14+crown*.31
    if id==644: increase= .71 if x<0. else -1.46
    if id==645: increase= .31 if x<0. else -.78
    if id in Course.TUNNELS and id!=654:
        increase+=.678
    # Beyond either end the nearest knot is fixed. Without this turn the
    # transition from the high bank to the low one is a vertical knife edge.
    if zone<5 and (at==0 or at==knots.size()-1):
        var beyond:=minf(38.,absf(s-station[at]))
        if beyond>2. and absf(x)<beyond:
            var saddle:=(-.14+.07*grass) if zone==2 else (.14+.24*crown+.08*grass)
            increase=lerpf(saddle,increase,smoothstep(.0,beyond,absf(x)))
    var rough := .23*grass+.115*slope
    var h := ground+build*clip_height*(increase*minf(29.,depth)+rough*sqrt(depth))
    if zone==5 or (r.job.cargo==314 and s<r.start+117.): h=lerpf(ground,h,smoothstep(12.,22.,d) if zone!=5 else smoothstep(17.,30.,d))
    if d>17.:
        h+=smoothstep(17.,54.,d)*(crown*5.6+1.3*(1.+slope))*clip_height
    if id in [644,645,675,676,677,678,679]: tint=build
    var drop := maxf(.0,d-5.6)
    var waterline:=ground
    for w in waters:
        # Cut the banks to fit the marked channel. Preserve nearby roads.
        if w.has("lane"):
            var delta:Vector3=p-w.center
            var side:=absf(delta.dot(w.across))
            var along_lane:=absf(delta.dot(w.direction)-float(w.lane))
            if side<42. and along_lane<5.8:
                var width:=1.13 if w.id==1217 else 2.44
                var mix_in:=(1.-smoothstep(width+.32,width+1.64,along_lane))*(1.-smoothstep(38.,42.,side))
                if absf(s-w.at)>w.length*.5+2.:
                    mix_in*=smoothstep(2.1*span,3.4*span,d)
                h=lerpf(h,minf(h,float(w.level)-1.86),mix_in)
                if mix_in>.0:waterline=minf(waterline,float(w.level)-1.86)
        if absf(s-w.at)>w.length*.5+8.+drop*.73: continue
        var v := p.distance_squared_to(w.center)
        if v > pow(57.+w.length,2.): continue
        var dir: Vector3=w.direction
        var along := absf((p-w.center).dot(dir)+grass*minf(2.4,drop*.3))
        var half := float(w.length)*.5
        var shore := half-along
        var blend := smoothstep(-.62, minf(4.5,half*.74), shore)
        if blend<=0.: continue
        var y := float(w.level)-1.26+grass*.64
        h=lerpf(h,minf(h,y),blend)
        waterline=minf(waterline,y)
        tint=maxf(tint,blend*.93)
    var dark := .996 - .119*(1.-smoothstep(.1,1.21,edge))
    tint=maxf(tint,smoothstep(14.,21.,absf(h)-crown*7.))
    var slope_y:=h
    if cape and x>14. and absf(s-r.finish)<47.:
        # A narrow headland for the light, with the harbour below. Smooth
        # the far side too, or the breakwater cuts a square hole in the sea.
        var seaward:=smoothstep(14.8,23.4,x-1.22*slope)
        var width:=1.-smoothstep(34.,47.,absf(s-r.finish))
        h=lerpf(h,lake_height-1.341,seaward*width)
    if turnout.id and d>2.96*span and absf(s-turnout.station)<18.:
        h=turnout.level(p,d,h,span)
    if sites: h=corners.level(p,d,h,span,sites)
    # Keep the loading yards, footings, bridge channels and road intact.
    if not contour.is_empty():
        var fixed:=d<5.*span or clip_height<.06
        if not is_equal_approx(slope_y,h):
            fixed=fixed or turnout.inside(p,.45) or corners.inside(p,.5)
        contour[index]=h if fixed else (waterline if h<ground else ground)
    floor_value[index]=h
    hem[index]=Vector2(s,minf(verge,99.))
    colors[index]=Color(tint,1.-smoothstep(-.02,1.27,verge),dark)

func _index(p:Vector2i) -> int:
    return (p.y-base.y)*stride+p.x-base.x

func elevation(p:Vector3) -> float:
    var x := p.x/UNIT
    var z := p.z/UNIT
    var cell := Vector2i(floori(x),floori(z))
    var i := _index(cell)
    if i<0 or i+stride+1>=floor_value.size() or floor_value[i]<-199.: return -100.
    var u := x-cell.x
    var v := z-cell.y
    if u+v<1.0: return floor_value[i]*(1.-u-v)+floor_value[i+1]*u+floor_value[i+stride]*v
    return floor_value[i+1]*(1.-v)+floor_value[i+stride]*(1.-u)+floor_value[i+stride+1]*(u+v-1.)

## Water in the bridge cuts can stand metres above the distant lake.
## Use the same extent and axes as the river plane below.
func submerged(p:Vector3)->bool:
    if p.y<lake_height:return true
    for w in waters:
        if p.y>float(w.level)+.065:continue
        var delta:=p-Vector3(w.center.x,w.level,w.center.z)
        var along:Vector3=w.direction
        if absf(delta.dot(along))>float(w.length)*.5+1.05:continue
        if absf(delta.dot(along.cross(Vector3.UP).normalized()))<=43.5:return true
    return false

func ground(s:float,x:float) -> Vector3:
    var pos := r.at(s,x)
    pos.y=elevation(pos)
    return pos

func from_path(p:Vector3) -> float:
    var a := _index(Vector2i(roundi(p.x/UNIT),roundi(p.z/UNIT)))
    if a<0 or a>=clear.size(): return INF
    return clear[a]

## Floor plan of the road.
func plan() -> Rect2:
    var area := Rect2(knots[0].x,knots[0].z,0.,0.)
    for p in knots: area=area.expand(Vector2(p.x,p.z))
    return area

## For the far country: [metres from the road, height of the ground there or
## where the near ground ends, side of the road].
func brink(p:Vector3) -> Array:
    var best := INF
    var at := 0
    for i in range(0,knots.size(),4):
        var d := Vector2(knots[i].x-p.x,knots[i].z-p.z).length_squared()
        if d<best:
            best=d
            at=i
    best=sqrt(best)
    var q := p if best<Far.EDGE else knots[at]+(p-knots[at])*Vector3(1.,0.,1.)*(Far.EDGE/best)
    var cell := Vector2i(roundi(q.x/UNIT),roundi(q.z/UNIT))
    var k := _index(cell)
    var h := knots[at].y
    if k>=0 and k<nearest.size() and nearest[k]>=0:
        # Only laid tiles count as ground for the scenery, so leave no trace.
        var laid := floor_value[k]
        if laid<-199.: _vertex(cell,k,platforms,corners.patches)
        h=floor_value[k]
        floor_value[k]=laid
    return [best,h,(p-knots[at]).dot(lateral[at])]

## A ridge can belong to a tunnel on one side of a grid line and to
## low pasture on the other. Cut back those faces before meshing so the
## trees, shadows, river banks and ground all agree. Two sweeps propagate
## the fall in both directions without a blur across the road.
func _talus()->void:
    const FALL:=1.18*UNIT
    for direction:int in [1,-1]:
        var row:=direction*stride
        var first:=stride if direction>0 else floor_value.size()-stride-1
        var end:=floor_value.size()-stride if direction>0 else stride-1
        for i in range(first,end,direction):
            var h:=floor_value[i]
            var mid:=contour[i]
            if absf(h-mid)<.56:continue
            var a:=floor_value[i-direction]
            var b:=floor_value[i-row]
            if h>mid:
                var bound:=minf(a if a> -199. else h,b if b> -199. else h)+FALL
                if h>bound:floor_value[i]=maxf(mid,bound)
            elif h<maxf(a,b)-FALL:
                floor_value[i]=minf(mid,maxf(a,b)-FALL)

func paint() -> void:
    # Fill the height field first. A border vertex needs its neighbours
    # from the next tile as well, even if it belongs to another draw call.
    var groups:={}
    for k:Vector2i in tiles:
        var corner:=k*TILES
        groups.get_or_add(Vector2i(k.x>>1,k.y>>1),[]).append(corner)
        # Only nearby cuttings can level ground in this tile.
        var center:=(Vector2(corner)+Vector2.ONE*TILES*.5)*UNIT
        var radius:=TILES*UNIT*sqrt(.5)
        var pads:Array[Dictionary]=[]
        for pad in platforms:
            var p:=Vector2(pad.point.x,pad.point.z)
            if p.distance_to(center)<=pad.length+PLATFORM_EDGE+radius:pads.append(pad)
        var sites:=corners.overlapping(center,radius)
        for j in TILES+1:
            var point:=corner+Vector2i(0,j)
            var idx:=_index(point)
            for i in TILES+1:
                if floor_value[idx]<-199.:_vertex(point,idx,pads,sites)
                idx+=1
                point.x+=1
    _talus()
    contour.clear()
    var faces:=_patterns()
    for batch:Array in groups.values():
        _tile(batch,faces[batch.size()-1])
    for w in waters:
        var glint := MeshInstance3D.new()
        var patch := PlaneMesh.new()
        patch.subdivide_width=48
        patch.subdivide_depth=16
        patch.size=Vector2(87.,float(w.length)+2.1)
        glint.mesh=patch
        glint.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        glint.material_override=sky.stream
        var along:Vector3=w.direction
        glint.basis=Basis.looking_at(along)
        glint.position=w.center
        glint.position.y=w.level
        glint.name="River"
        add_child(glint)
        preload("res://play/weir.gd").new().fit(self,glint,w.at)
        ponds.append(glint)
    var lake := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size=Vector2(1700.,1700.)
    plane.subdivide_width=42
    plane.subdivide_depth=42
    lake.mesh=plane
    lake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    lake.material_override=sky.stream
    lake.position.y=lake_height
    add_child(lake)
    ponds.append(lake)

# Reserve alpha blending for photo mode so water can write ordinary depth
# during the drive. Both surfaces use the same clock and river colours.
func portrait(at:Vector3,clear_surface:bool)->void:
    if clear_surface:
        if not pool_material:
            pool_material=ShaderMaterial.new()
            pool_material.shader=POOL
        for key in ["seconds","deep","shallows","cloth"]:
            var value=sky.stream.get_shader_parameter(key)
            if value!=null:pool_material.set_shader_parameter(key,value)
        pool_material.set_shader_parameter("swimmer",at)
    for surface in ponds:
        surface.material_override=pool_material if clear_surface else sky.stream

# Join up to four neighbouring tiles. Retain local culling bounds and
# draw an identical surface, reusing the same four index lists throughout.
func _patterns() -> Array[PackedInt32Array]:
    var patterns:Array[PackedInt32Array]=[]
    var faces:=PackedInt32Array()
    var u:=TILES+1
    for n in 4:
        for j in TILES:
            for i in TILES:
                var a:=n*u*u+j*u+i
                faces.append_array(PackedInt32Array([a,a+1,a+u,a+1,a+u+1,a+u]))
        patterns.append(faces.duplicate())
    return patterns

func _tile(batch:Array,face:PackedInt32Array) -> void:
    var u:=TILES+1
    var size:=u*u*batch.size()
    var verts:=PackedVector3Array()
    var hues:=PackedColorArray()
    var hems:=PackedVector2Array()
    var normals:=PackedVector3Array()
    verts.resize(size)
    hues.resize(size)
    hems.resize(size)
    normals.resize(size)
    var n:=0
    for corner:Vector2i in batch:
        for j in u:
            var idx:=_index(corner+Vector2i(0,j))
            for i in u:
                var h:=floor_value[idx]
                verts[n]=Vector3((corner.x+i)*UNIT,h,(corner.y+j)*UNIT)
                hues[n]=colors[idx]
                hems[n]=hem[idx]
                # Central differences on the shared grid, one-sided at the perimeter.
                var west:=floor_value[idx-1]
                var east:=floor_value[idx+1]
                var north:=floor_value[idx-stride]
                var south:=floor_value[idx+stride]
                if west< -199.:west=2.*h-east
                if east< -199.:east=2.*h-west
                if north< -199.:north=2.*h-south
                if south< -199.:south=2.*h-north
                normals[n]=Vector3(west-east,2.*UNIT,north-south).normalized()
                idx+=1
                n+=1
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=verts
    arrays[Mesh.ARRAY_NORMAL]=normals
    arrays[Mesh.ARRAY_COLOR]=hues
    arrays[Mesh.ARRAY_TEX_UV]=hems
    arrays[Mesh.ARRAY_INDEX]=face
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    var tile := MeshInstance3D.new()
    tile.mesh=mesh
    tile.material_override=sky.soil
    tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    tile.visibility_range_end=167.
    add_child(tile)
