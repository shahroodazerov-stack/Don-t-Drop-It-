## The far country. One quilt of hills runs on from the edge of the near ground,
## and everything standing on it is a model from the catalogue.
extends Node3D

const Library := preload("res://inspection/library.gd")
const Scenery := preload("res://play/scenery.gd")
const CELL := 13.
const SECTORS := 9
const REACH := 400. ## how far the hills run past the road
# Coarser levels can drop the window piers and belfry beneath a roof.
const COARSE:=1.86
const STEEPLE:=1.22
# On the far hillside these profiles retain the feet of the trunks and
# their crowns through one more reduction. The others lose entire limbs.
const TREE_CUT:=[730,731,734,737,741,746,750,840,843]
const EDGE := 60. ## the near ground is still whole here
# Per district: how high the hills stand and how broad they roll.
const HILLS := [26.,34.,30.,30.,11.,18.,15.]
const Ridge := preload("res://play/ridgeline.gd")
# Rock halfway up the hills.
const CRAGS := [[821,822,802],[822,821,823,810],[828,823,828],[854,830,852],[827,812,825,847],[802,803],[812,847,824,811]]
const TREES := [[730,730,733,746,737],[733,731,730,735],[750,751,750],[733,734,733],[840,843],[746,730,741],[733,735]]
const THICK := [520,820,300,620,150,260,190]
# Every building that suits the district, used once each before any comes round again.
const HOMES := [
    [485,486,487,489,494,502,505,506,507,508,509,510,511,512,513,514,515,516,543,549,589,492,493,495,499,504],
    [490,497,577,578,575,580,579,538,533,554,491,496,500,536,582,540],
    [501,560,568,572,573,565,566,567,569,570,571,574,523,548,541,518,498,488],
    [576,581,554,582,577,578,579,591,550,496,575,547],
    [503,506,542,545,535,537,527,544,509,501,534,530],
    [558,559,561,562,563,564,556,557,560,555,517,519,520,521,522,524,525,526,590,591,592,593,594,539,553],
    [584,583,585,586,588,587,551,552,528,529,546,532,531]
]
const SIGHTS := [
    [1270,1273,1276,1274,1271,1272,1275,1277],[1281,1280,1284,1278,1279,1282,1283,1285],[1286,1287,1292,1288,1289,1290,1291,1293],
    [1294,1295,1301,1296,1297,1298,1299,1300,1302],[1303,1304,1307,1305,1306,1308],[1316,1309,1314,1274,1310,1311,1312,1313,1315],[1317,1324,1319,1323,1318,1320,1321,1322]
]

## Moored in the bay off Port Limone. The first is the light on the outer rock.
const PIERS := [716,717,718,721]
## Too long for a roadside: the helter-skelter car park, the switchback, the great ramps.
const WORKS := [705,649,635,703,706,700,701,707,823,824,825,829,820,821,822,847,723,726,727]
const FLEET := [1199,1195,1198,1196,1199,718,1199]

var zone := 0
var turn_of := 0
var rng := RandomNumberGenerator.new()
var land := FastNoiseLite.new()
var scenery: Scenery
var brink: Callable ## where a point lies: [metres from the near ground's middle line, height there, side]
var box := Rect2()
var glade:=Vector2.INF
var base := Vector2.ZERO
var wide := 0
var rows := 0
var level := PackedFloat32Array()
var off := PackedFloat32Array()
var pots := {}
var shapes := {}
var indexed := {}

## area is the floor plan of the near ground's middle line.
func setup(district: int, seed_value: int, shed: Scenery, soil: Material, area: Rect2, where: Callable, sea := -INF, turn := 0) -> void:
    name="FarCountry"
    zone=district
    turn_of=turn*2
    rng.seed=seed_value
    scenery=shed
    brink=where
    box=area
    land.seed=seed_value
    land.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    land.frequency=.0062
    land.fractal_octaves=3
    _hills(soil,sea)
    add_child(Ridge.new().build(district,seed_value,area,brink,sea))
    _stand(sea)
    _scatter()

func _hills(soil: Material, sea: float) -> void:
    base=box.position-Vector2.ONE*REACH
    wide=ceili((box.size.x+REACH*2.)/CELL)+1
    rows=ceili((box.size.y+REACH*2.)/CELL)+1
    level.resize(wide*rows)
    off.resize(wide*rows)
    var points := PackedVector3Array()
    var tints := PackedColorArray()
    var marks := PackedVector2Array()
    var normals := PackedVector3Array()
    var faces := PackedInt32Array()
    for j in rows:
        for i in wide:
            var p := Vector3(base.x+i*CELL,0.,base.y+j*CELL)
            var place: Array = brink.call(p)
            var d: float = place[0]
            var n := land.get_noise_2d(p.x,p.z)
            var h: float = place[1]
            if d<EDGE:
                # Lies under the near ground, and shows only where that has been put away.
                h-=lerpf(9.,.45,smoothstep(8.,EDGE-3.,d))
            else:
                var tall: float = HILLS[zone]*(.34+1.25*n+.55*smoothstep(150.,330.,d))
                if zone in [4,6]:
                    # Tables of rock step up out of a flat floor.
                    tall=HILLS[zone]*(.08+.62*smoothstep(.10,.20,n)+.7*smoothstep(.36,.44,n)+.12*n)
                if zone==2 and float(place[2])>0.: tall=sea-h-7.+34.*maxf(0.,n-.42)
                h+=tall*smoothstep(EDGE,EDGE+95.,d)-.45*(1.-smoothstep(EDGE,EDGE+20.,d))
                if i==0 or j==0 or i==wide-1 or j==rows-1: h-=70.
            var k := j*wide+i
            level[k]=h
            off[k]=d
            points.append(Vector3(p.x,h,p.z))
            marks.append(Vector2(0.,99.))
            if i<wide-1 and j<rows-1: faces.append_array(PackedInt32Array([k,k+1,k+wide,k+1,k+wide+1,k+wide]))
    for j in rows:
        for i in wide:
            var k := j*wide+i
            var dx := points[k+int(i<wide-1)]-points[k-int(i>0)]
            var dz := points[k+int(j<rows-1)*wide]-points[k-int(j>0)*wide]
            var up := dz.cross(dx).normalized()
            normals.append(up)
            tints.append(Color(smoothstep(.90,.80,up.y),0.,.99))
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_NORMAL]=normals
    arrays[Mesh.ARRAY_COLOR]=tints
    arrays[Mesh.ARRAY_TEX_UV]=marks
    arrays[Mesh.ARRAY_INDEX]=faces
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    var model := MeshInstance3D.new()
    model.name="Hills"
    model.mesh=mesh
    model.material_override=soil
    model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(model)

## [height, distance out] at a point on the hills.
func _at(p: Vector2) -> Vector2:
    var q := (p-base)/CELL
    var i := clampi(floori(q.x),0,wide-2)
    var j := clampi(floori(q.y),0,rows-2)
    var u := clampf(q.x-i,0.,1.)
    var v := clampf(q.y-j,0.,1.)
    var k := j*wide+i
    var h := level[k]*(1.-u-v)+level[k+1]*u+level[k+wide]*v
    if u+v>1.: h=level[k+1]*(1.-v)+level[k+wide]*(1.-u)+level[k+wide+1]*(u+v-1.)
    return Vector2(h,off[k])

## A point far metres outside the plan, in direction a.
func _out(a: float, far: float) -> Vector2:
    var dir := Vector2(sin(a),cos(a))
    var half := box.size*.5
    var t := minf(half.x/maxf(.001,absf(dir.x)),half.y/maxf(.001,absf(dir.y)))
    return box.get_center()+dir*(t+far)

func _add(id: int, p: Vector2, turn: float, size: Vector3, sink := 0., lean := .0) -> void:
    var face := Basis(Vector3.UP,turn)
    if lean:face*=Basis(Vector3.BACK,lean)
    var pose := Transform3D(face.scaled_local(size),Vector3(p.x,_at(p).x-sink,p.y))
    var away := p-box.get_center()
    var key := Vector2i(id,floori(fposmod(atan2(away.x,away.y),TAU)/TAU*SECTORS))
    if not pots.has(key): pots[key]=[]
    pots[key].append(pose)

func _stand(sea: float) -> void:
    var taken: Array[Vector2] = []
    # A few great rocks, each the head of its own hill.
    for n in 13:
        var p := _out(rng.randf()*TAU,rng.randf_range(80.,215.))
        var here := _at(p)
        if here.y<92.: continue
        var id: int = CRAGS[zone][rng.randi_range(0,CRAGS[zone].size()-1)]
        var wet := here.x<sea+1.
        if wet and id!=828: continue
        var size := rng.randf_range(1.5,2.7)*(1.7 if id==802 else 1.)
        var yaw:=rng.randf()*TAU
        if wet:
            # The narrow stack rises from a spreading fan of shale.
            var along:=Vector2(cos(yaw),-sin(yaw))*size
            var q:=p+along*3.67
            var cliff:=.87+.23*sin(yaw*2.51)
            _add(828,p,yaw,Vector3(1.57,cliff,1.27)*size,here.x-sea+1.75*size,-.42)
            _add(807,q,yaw+.44,Vector3(4.9,1.68,2.48)*size,_at(q).x-sea+.71*size,.13)
            q=p-along*5.32
            _add(807,q,yaw-.55,Vector3(3.66,1.12,2.76)*size,_at(q).x-sea+.51*size,-.15)
        else:_add(id,p,yaw,Vector3.ONE*size,2.2*size)
        taken.append(p)
    # Landmarks all the way round, then the villages under them.
    var turn := rng.randf()*TAU
    var next := turn_of*3
    for n in 7:
        var a := turn+n*TAU/7.+rng.randf_range(-.25,.25)
        var p := _out(a,rng.randf_range(64.,150.))
        for k in 6:
            if _at(p).y>78. and _at(p).x>sea+1.5: break
            p=_out(a+rng.randf_range(-.6,.6),rng.randf_range(70.,190.))
        if _at(p).y<78. or _at(p).x<sea+1.5: continue
        _home(SIGHTS[zone][(turn_of+n)%SIGHTS[zone].size()],p,1.35)
        taken.append(p)
        for h in (3 if zone in [1,3,4,6] else 5):
            var q := p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(19.,52.)
            if _near(taken,q,13.) or _at(q).y<72. or _at(q).x<sea+1.: continue
            _home(HOMES[zone][next%HOMES[zone].size()],q,rng.randf_range(.95,1.25))
            next+=1
            taken.append(q)
    # The big works stand back on the hills, where there is room for them.
    for n in 3:
        for k in 9:
            var p := _out(rng.randf()*TAU,rng.randf_range(78.,150.))
            if _near(taken,p,24.) or _at(p).y<84. or _at(p).x<sea+1.: continue
            _home(WORKS[(turn_of+n)%WORKS.size()],p,1.3)
            taken.append(p)
            break
    if zone==2: _bay(sea)
    if zone==5:
        # Riverton climbs away from the river, street behind street.
        for n in 60:
            var p := _out(rng.randf()*TAU,rng.randf_range(55.,235.))
            if _near(taken,p,17.) or _at(p).y<74. or _at(p).x<sea+1.: continue
            _home(HOMES[5][rng.randi_range(0,HOMES[5].size()-1)],p,rng.randf_range(1.,1.75))
            taken.append(p)
    for n in THICK[zone]:
        var p := _out(rng.randf()*TAU,rng.randf_range(20.,250.))
        var here := _at(p)
        # Woods keep to their own side of the hill and leave the fields open.
        if here.y<66. or here.x<sea+1. or land.get_noise_2d(p.x*2.3+400.,p.y*2.3)<-.05: continue
        if _near(taken,p,11.): continue
        var id: int = TREES[zone][rng.randi_range(0,TREES[zone].size()-1)]
        for k in 3:
            var q := p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(0.,8.)*k
            var yaw:=rng.randf()*TAU
            var size:=rng.randf_range(1.05,1.9)
            if q.distance_squared_to(glade)<14.*14.:continue
            # In the distance a single crown fills out a clump. Break up
            # the thinning line with the height of each neighbouring tree.
            if k>0 and here.y>(130. if k==2 else 184.)+(size-1.46)*53.:continue
            _add(id,q,yaw,Vector3.ONE*size,.3)

## Islands and boats on the open side of the coast road.
func _bay(sea: float) -> void:
    var spots: Array[Vector2] = []
    # Two piers reach out from the shore below the road.
    for n in 2:
        for k in 60:
            var p := _out(rng.randf()*TAU,rng.randf_range(5.,60.))
            var here: Array = brink.call(Vector3(p.x,0.,p.y))
            if float(here[2])<0. or float(here[0])<34. or float(here[0])>62. or _near(spots,p,38.): continue
            spots.append(p)
            var away: Vector2=p-box.get_center()
            var pier:int=PIERS[(turn_of+n)%4]
            _add(pier,p,atan2(away.x,away.y),Vector3.ONE*1.15,_at(p).x-sea+1.15*float(scenery.db.assets[pier].waterline))
            break
    for n in 400:
        if spots.size()>=24: break
        var p := _out(rng.randf()*TAU,rng.randf_range(70.,300.))
        var here: Array = brink.call(Vector3(p.x,0.,p.y))
        if float(here[2])<0. or float(here[0])<66. or _at(p).x>sea-2. or _near(spots,p,38.): continue
        spots.append(p)
        var deep := _at(p).x-sea
        if spots.size()<=9:
            # An island is a few of the big rocks leaning together.
            var size := rng.randf_range(1.5,2.9)
            var reef:=spots.size()%3==0
            for k in 3:
                var q:=p+Vector2.from_angle(rng.randf()*TAU)*k*size*(2.81 if reef else 4.2)
                var yaw:=rng.randf()*TAU
                if reef:
                    # A bent stack, a broken shelf and the remains of a smaller stack.
                    var shape:Vector3=[Vector3(1.34,.92,1.),Vector3(2.97,1.29,2.33),Vector3(.88,.54,.71)][k]
                    _add([828,807,828][k],q,yaw,shape*size,_at(q).x-sea+1.47*size,[-.26,.13,.36][k])
                else:
                    _add([821,823,821][k],q,yaw,Vector3.ONE*size*(1.-.24*k),_at(q).x-sea+2.4*size)
            if spots.size()<3:
                var point:=p+Vector2(0.,4.41*size)
                _add(1286,point,rng.randf()*TAU,Vector3.ONE*1.5,_at(point).x-sea-1.)
        else:
            var boat:int=FLEET[spots.size()%FLEET.size()]
            _add(boat,p,rng.randf()*TAU,Vector3.ONE*1.5,deep+1.5*float(scenery.db.assets[boat].waterline))

func _near(taken: Array[Vector2], p: Vector2, gap: float) -> bool:
    for q in taken:
        if p.distance_squared_to(q)<gap*gap: return true
    return false

## Fronts look down at the road.
func _home(id: int, p: Vector2, size: float) -> void:
    var road := box.get_center()-p
    var foot := INF
    for corner in [Vector2(-6,-6),Vector2(6,-6),Vector2(-6,6),Vector2(6,6)]: foot=minf(foot,_at(p+corner).x)
    _add(id,p,atan2(road.x,road.y)+rng.randf_range(-.5,.5),Vector3.ONE*size,_at(p).x-foot)

## Keep the authored vertex normals and indices. Expanding these into
## loose triangles would feed duplicate positions and paint to the GPU.
func _indexed(id:int) -> Array:
    if indexed.has(id):return indexed[id]
    var shape:=scenery.get_shape(id)
    var out:=[]
    if shape:
        var source:=shape.surface_get_arrays(0)
        var indices:PackedInt32Array=source[Mesh.ARRAY_INDEX]
        var levels:Array=RenderingServer.mesh_get_surface(shape.get_rid(),0).get("lods",[])
        var bytes:=PackedByteArray()
        if id in TREE_CUT and not levels.is_empty():
            bytes=levels[0].index_data
        elif id<730 or id>=860:
            var threshold:=STEEPLE if id>=1270 else COARSE
            for lod:Dictionary in levels:
                if float(lod.edge_length)>threshold:break
                bytes=lod.index_data
        if not bytes.is_empty():indices=Scenery.indices(bytes,source[Mesh.ARRAY_VERTEX].size())
        out=[source[Mesh.ARRAY_VERTEX],source[Mesh.ARRAY_NORMAL],source[Mesh.ARRAY_COLOR],shape.surface_get_material(0),indices]
    indexed[id]=out
    return out

func _scatter() -> void:
    # Everything with a one-surface distant shape is joined into one mesh to a side.
    var sides := {}
    for key: Vector2i in pots.keys():
        var part := _indexed(key.x)
        if not part: continue
        # A stand on a distant ridge should not pull a whole street into
        # the frustum. Keep one surface of each kind per sector.
        var sector:=key.y+SECTORS if key.x>=730 and key.x<860 else key.y
        var side: Array = sides.get_or_add(sector,[PackedVector3Array(),PackedVector3Array(),PackedColorArray(),part[3],PackedInt32Array()])
        for pose: Transform3D in pots[key]:
            var offset:int=side[0].size()
            for index:int in part[4]:side[4].append(index+offset)
            side[0].append_array(pose*part[0])
            side[1].append_array(Transform3D(pose.basis.orthonormalized(),Vector3.ZERO)*part[1])
            side[2].append_array(part[2])
        pots.erase(key)
    for side: Array in sides.values():
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX]=side[0]
        arrays[Mesh.ARRAY_NORMAL]=side[1]
        arrays[Mesh.ARRAY_COLOR]=side[2]
        arrays[Mesh.ARRAY_INDEX]=side[4]
        var town := MeshInstance3D.new()
        town.mesh=ArrayMesh.new()
        town.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        town.mesh.surface_set_material(0,side[3])
        town.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(town)
    indexed.clear()
    for key: Vector2i in pots:
        if not shapes.has(key.x):shapes[key.x]=scenery.parts(key.x)
        for part in shapes[key.x]:
            var piece:=Scenery.batch(part,pots[key])
            piece.lod_bias=.12
            if zone==2:
                if key.x in [807,821,823,828]:piece.lod_bias=.51
                elif key.x in FLEET or key.x in PIERS:piece.lod_bias=.92
            add_child(piece)
    pots.clear()
    shapes.clear()
