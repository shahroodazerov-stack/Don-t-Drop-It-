## Continuous hills around the road. A common grid avoids pinching the inside
## of a switchback. Placed scenery reads the exact same triangles it stands on.
extends Node3D
const Course := preload("res://play/course.gd")
const Weather := preload("res://play/weather.gd")
const WATER_LEVEL := {
    650:-5.4,651:-2.04,652:-3.91,653:-3.13,654:-2.55,655:-1.33,
    656:-4.86,657:-1.12,658:-10.7,659:-3.6,660:-7.,661:-3.63,
    1216:-3.,1217:-2.3,1218:-1.45,1219:-2.63,1254:-.396
}
const UNIT := 1.132
const TILES := 16
const HALO := 3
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
var corners:=preload("res://play/corners.gd").new()
var q := 2
var chunks: Array = []
var knots := PackedVector3Array()
var lateral := PackedVector3Array()
var station := PackedFloat32Array()
var strata := PackedInt32Array()
var floor_value := PackedFloat32Array()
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
var rng := RandomNumberGenerator.new()

func prepare(road:Course, sky_light:Weather) -> void:
    name="Landscape"
    r=road
    sky=sky_light
    zone=r.job.zone
    span=r.span
    q=sky.quality
    rng.seed=r.job.seed+765
    _setup(land, .044,3,1)
    _setup(hills,.009,3,5)
    _setup(cut,.096,3,11)
    margin=52. if q else 39.
    for end in [r.start,r.finish]:
        var center := r.at(end)
        platforms.append({"point":center,"length":34. if r.wide else (30. if end==r.finish or int(r.job.origin)<1480 else 18.4),"rise":center.y})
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
    # Midpoint refinement plus uniform cells, bounded by the distance to the
    # previous closest sample per row. Importantly the route may turn back.
    var radius := (HALO+1)*TILES+1
    var column := PackedFloat32Array()
    column.resize(radius*2+1)
    for i in knots.size():
        var p := knots[i]
        var nx := p.x/UNIT
        var nz := p.z/UNIT
        var px := floori(nx)-base.x
        var pz := floori(nz)-base.y
        var fx := nx-floorf(nx)
        var fz := nz-floorf(nz)
        for a in range(-radius,radius+1): column[a+radius]=(a-fx)*(a-fx)
        var idx := (pz-radius)*stride+px-radius
        for a in range(-radius,radius+1):
            var dy2 := (a-fz)*(a-fz)
            var stop := idx+radius*2+1
            var c := 0
            while idx < stop:
                var dist := dy2+column[c]
                if distances[idx]>dist:
                    nearest[idx]=i
                    distances[idx]=dist
                c+=1
                idx+=1
            idx+=stride-2*radius-1

func _vertex(point:Vector2i,index:int) -> void:
    var at := nearest[index]
    if at<0: return
    var p := Vector3(point.x*UNIT,0,point.y*UNIT)
    var diff := p-knots[at]
    var direction := (knots[mini(knots.size()-1,at+1)]-knots[maxi(0,at-1)]).normalized()
    diff.y=0.
    var s := station[at]+diff.dot(direction)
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
    for pad in platforms:
        var flat_edge:float = (p.x-pad.point.x)*(p.x-pad.point.x)+(p.z-pad.point.z)*(p.z-pad.point.z)
        clip_height = minf(clip_height,smoothstep(pad.length*pad.length,pow(float(pad.length)+6.1,2.),flat_edge))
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
    var rough := .23*grass+.115*slope
    var h := ground+build*clip_height*(increase*minf(29.,depth)+rough*sqrt(depth))
    if zone==5 or (r.job.cargo==314 and s<r.start+117.): h=lerpf(ground,h,smoothstep(12.,22.,d) if zone!=5 else smoothstep(17.,30.,d))
    if d>17.:
        h+=smoothstep(17.,54.,d)*(crown*5.6+1.3*(1.+slope))*clip_height
    if id in [644,645,675,676,677,678,679]: tint=build
    var drop := maxf(.0,d-5.6)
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
        tint=maxf(tint,blend*.93)
    var dark := .996 - .119*(1.-smoothstep(.1,1.21,edge))
    tint=maxf(tint,smoothstep(14.,21.,absf(h)-crown*7.))
    if turnout.id and d>2.96*span and absf(s-turnout.station)<18.:
        h=turnout.level(p,d,h,span)
    if corners.patches: h=corners.level(p,d,h,span)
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
        if laid<-199.: _vertex(cell,k)
        h=floor_value[k]
        floor_value[k]=laid
    return [best,h,(p-knots[at]).dot(lateral[at])]

func paint() -> void:
    for k:Vector2i in tiles.keys():
        _tile(k*TILES)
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
        for key in ["seconds","deep","shallows"]:
            var value=sky.stream.get_shader_parameter(key)
            if value!=null:pool_material.set_shader_parameter(key,value)
        pool_material.set_shader_parameter("swimmer",at)
    for surface in ponds:
        surface.material_override=pool_material if clear_surface else sky.stream

func _tile(corner:Vector2i) -> void:
    var u := TILES+1
    var face := PackedInt32Array()
    var verts := PackedVector3Array()
    var hues := PackedColorArray()
    var hems := PackedVector2Array()
    var normals := PackedVector3Array()
    for j in u:
        var p := corner+Vector2i(0,j)
        var idx := _index(p)
        for i in u:
            if floor_value[idx]<-199.: _vertex(p,idx)
            var h := floor_value[idx]
            verts.append(Vector3(p.x*UNIT,h,p.y*UNIT))
            hues.append(colors[idx])
            hems.append(hem[idx])
            if i<TILES and j<TILES:
                var a := j*u+i
                face.append_array(PackedInt32Array([a,a+1,a+u,a+1,a+u+1,a+u]))
            idx+=1
            p.x+=1
    for j in u:
        for i in u:
            var a := j*u+i
            var dx := (verts[a+int(i<TILES)]-verts[a-int(i>0)])
            var dz := (verts[a+int(j<TILES)*u]-verts[a-int(j>0)*u])
            normals.append(dz.cross(dx).normalized())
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
