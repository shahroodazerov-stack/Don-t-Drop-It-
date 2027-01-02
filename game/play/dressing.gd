## The near scene uses the same surveyed edge as the simulations. Reserve
## footprints for buildings, rail crossings, bend signs and animated actors.
extends Node3D
const Scenery := preload("res://play/scenery.gd")
var scenery:Scenery
const GroundShade:=preload("res://play/ground_shade.gd")
var ground_shade:GroundShade
const Skyline:=preload("res://play/high_line.gd")
var overhead:Skyline
const Cascade:=preload("res://play/cascade.gd")
var springs:Array[Cascade]=[]
var acts:=preload("res://play/acts.gd").new()
const Habitat:=preload("res://play/habitat.gd")
var shore:=Habitat.new()
var traffic:=preload("res://play/reaches.gd").new()
var stonework:=ShaderMaterial.new()
const RETAINING:=preload("res://play/masonry.gdshader")
const FACINGS:=["ae8d72","93816d","cfb596","9f9cb1","bd785b","ba8d76","8b8895"]
const Valley := preload("res://play/valley.gd")
const Course := preload("res://play/course.gd")
const Library := preload("res://inspection/library.gd")
const Motion := preload("res://inspection/motion.gd")
const Street := preload("res://inspection/street.gd")
const Animals := preload("res://inspection/animals.gd")
const Cast := preload("res://inspection/people.gd")
const Sights := preload("res://inspection/landmarks.gd")
const RangeView := preload("res://play/distance_view.gd")
const Nature := preload("res://inspection/nature.gd")
const Architecture := preload("res://inspection/architecture.gd")
const WOODS := [
    [730,731,732,737,742,741,745,746,738,744], [730,731,732,733,736,745,744], [748,749,750,751,752,769,750,758],
    [734,734,733,755,732,735],[840,840,843,756,757,844,758],[753,741,746,750,747,742],[754,733,756,753,735,750]
]
const LEAVES := [
    [775,786,777,788,767,790,791,776,780,793], [782,783,784,775,768,797,790,762,763,833,834,836],
    [765,764,769,779,775,796,791,766,787,795], [789,773,848,849,781,797,732],
    [842,843,844,841,846,774,792,845], [778,779,765,760,775,791,746,787,761],[778,844,846,764,791,792,800,845]
]
const STONE := [[802,803,804,816],[802,803,804,816,838],[800,807,802,804],[802,830,817,848],[812,817,815,804,847],[802,816,803,800],[803,810,809,818]]
const VILLAGE := [
    [485,486,487,489,496,505,506,509,511,520,502,593,493,494,498,499,510,512,513,514,515,543],
    [490,491,497,500,578,576,577,531,579,580,538,533],
    [501,523,524,518,519,525,568,569,570,572,574,567,548,560,565,566,571,573],
    [490,581,576,554,577,582,502,495,581],
    [503,506,507,509,521,527,528,530,534,542,545,532],
    [521,522,523,524,526,504,555,556,557,561,562,559,593,592,594,590,547,561,564,558,563,591],
    [529,551,583,584,585,586,587,588,552,540,542]
]
const HIGH := [[1270,1273,1274,1276,1277],[1281,1284,1279,1280,577,1283,1285],[1286,1287,1292,1293],[1294,1295,1297,1299,1296],[1303,1304,1307,1306,1308],[1314,1316,1310,1312],[1319,1321,1323,1324]]
const PROPS := [
    [912,932,940,943,944,945,948,950,951,953,949,955,878,920],
    [980,981,982,983,985,987,989,832,837,815,988,990,759,820],
    [901,909,910,938,963,964,966,967,968,935,903,939],
    [970,972,973,974,975,977,979,853,980,982,988],
    [991,992,993,994,995,996,948,947,956,915,799],
    [894,899,900,902,903,904,905,906,907,908,909,913,915,918,919,921,926,934,936,876,879,619],
    [1000,1001,1002,1003,1004,1005,1006,1007,995,892,895,896]
]
const HERD := [[1020,1020,1022,1023,1024,1026,1030],[1031,1032,1034,1037,1038,1039],[1029,1054,1059,1061],[1042,1025,1031,1036],[1048,1047,1049,1027],[1059,1060,1058],[1030,1058,1044,1033]]
const FLY := [1060,1062,1061,1060,1063,1060,1064]
const RAILS := [680,680,684,686,683,681,682]
const BOULDERS := [0,831,828,831,827,0,826]
var valley: Valley
var db: Library
var r: Course
var sky: RangeView
var wildlife: Animals
var citizens: Cast
var villages: Sights
var street: Street
var woods: Nature
var zone := 0
var rng := RandomNumberGenerator.new()
var job: Dictionary
var pots: Dictionary = {}
var each: Dictionary = {}
var reserved: Array[Vector3] = []
var aprons:=Vector2i()
var radii := PackedFloat32Array()
var sheep: Array = []
const FlightPath:=preload("res://play/flight_path.gd")
var birds:Array[FlightPath]=[]
var skins:=preload("res://play/wildlife_skin.gd").new()
var animated: Array = []
var lamps: Array[Dictionary] = []
const Actor := preload("res://play/actor.gd")
var guests: Array[Node3D] = []
var guest_time := 0.
const Crowd := preload("res://play/crowd.gd")
var crowd := Crowd.new()
var count := 0
var amount := 0
var buildings := 0
var belfry:=Vector3.INF
var quality := 0
var last_tick := -5.
var dealt := {}
var span := 1.
var sentry := false
var bridges := []
const Salute:=preload("res://play/salute.gd")
var banner:Salute
var verges := []
const Fair:=preload("res://play/fair.gd")
var fair:Fair
const Bank:=preload("res://play/bank.gd")
var bank:Bank
const Doorstep:=preload("res://play/doorstep.gd")
const Kitchen:=preload("res://play/kitchen_bed.gd")
const Forts:=preload("res://play/forts.gd")
const FirstShift:=preload("res://play/first_shift.gd")
var doorstep:Doorstep
const Hedge:=preload("res://play/hedgerow.gd")
var hedge:Hedge
const Squares:=preload("res://play/squares.gd")
var squares:Squares
const Crumbs:=preload("res://play/crumbs.gd")
var pigeons:Crumbs
var near_batch := {}
var templates := {}
var limits := {}
var breeze: Array[ShaderMaterial] = []
var panes := {}
var lamplight := ShaderMaterial.new()

func install(floor_field:Valley) -> void:
    name="County"
    valley=floor_field
    r=valley.r
    db=r.db
    zone=r.job.zone
    job=r.job
    span=r.span
    quality=valley.q
    scenery=Scenery.new(db,quality)
    stonework.shader=RETAINING
    stonework.set_shader_parameter("face",Color(FACINGS[zone]))
    stonework.set_shader_parameter("cover",.0 if zone in [3,4,6] else .51)
    if zone in [3,4,6]:
        stonework.set_shader_parameter("vine",Color(["fff2ce","e8b185","8c878a"][[3,4,6].find(zone)]))
    rng.seed=int(job.seed)+145
    wildlife=Animals.new(db)
    citizens=Cast.new(db)
    villages=Sights.new(db)
    street=Street.new(db)
    woods=Nature.new(db)
    sky=RangeView.new()
    add_child(sky)
    var plan:=valley.plan()
    ground_shade=GroundShade.new(plan)
    if job.key==0:
        # The trees frame the pavilion. Keep the field behind the couple open.
        var field:=r.at(r.finish,-62.)
        sky.glade=Vector2(field.x,field.z)
    sky.setup(zone,rng.seed,scenery,valley.sky.soil,plan,valley.brink,valley.lake_height,int(job.key))
    overhead=Skyline.new()
    add_child(overhead)
    _reserve()
    _post()
    _falls()
    overhead.build(valley,self)
    valley.turnout.install(self)
    valley.corners.install(self)
    fair=Fair.new()
    add_child(fair)
    fair.install(self)
    acts.picking(self)
    _town()
    if zone==5:preload("res://play/neighbours.gd").new().build(self)
    _encounters()
    shore.install(self)
    traffic.install(self,shore)
    preload("res://play/promenade.gd").new().install(self,fair)
    _wildlife()
    if zone in [2,4]:_cables()
    _markers()
    crowd.install(self)
    acts.build(self)
    if zone==5:
        squares=Squares.new()
        add_child(squares)
        squares.fill(self)
    _forest()
    _grass()
    bank=Bank.new()
    add_child(bank)
    bank.install(self)
    _peaks()
    if job.key==0:_orchard()
    if zone==5:
        acts.forecourt()
        pigeons=Crumbs.new()
        add_child(pigeons)
        pigeons.install(self)
    # Scan after the trees and gates, before the shadow sheet is painted.
    if zone in [0,1]:
        doorstep=Kitchen.new()
    elif zone in [2,3]:doorstep=Forts.new()
    else:doorstep=FirstShift.new()
    if doorstep:
        if doorstep.survey(self):
            add_child(doorstep)
            doorstep.open(self)
        else:
            doorstep.free()
            doorstep=null
    hedge=Hedge.new()
    add_child(hedge)
    hedge.plant(self)
    _scatter()
    ground_shade.apply(valley.sky.soil)

func _pick(sources:Array) -> int:
    return int(sources[rng.randi_range(0,sources.size()-1)])

## Deal through a list before repeating anything. Each job starts further down it.
func _deal(sources:Array) -> int:
    var turn:int=dealt.get(sources,int(job.key)*5)
    dealt[sources]=turn+1
    return int(sources[turn%sources.size()])

func _coin() -> float:
    return 1. if rng.randf()>.5 else -1.

func _face(s:float,yaw:float=.0) -> Basis:
    var dir := r.tangent(s)
    dir.y=.0
    return Basis.looking_at(dir.normalized())*Basis(Vector3.UP,yaw)

func _hill(s:float,x:float,weight:=1.) -> Basis:
    var a := valley.ground(s+.33,x)
    var b := valley.ground(s-.33,x)
    var across := valley.ground(s,x+.33)-valley.ground(s,x-.33)
    var up := (a-b).cross(-across).normalized()
    if up.y<.0: up=-up
    var y := Vector3.UP.slerp(up,weight)
    return Basis.looking_at((a-b).normalized(),y)

func _reserve() -> void:
    for bay in r.bays:
        used(r.at(bay.x,(r.width(bay.x)+1.6)*bay.y),3.1)
    for rec in r.stretches:
        if rec.id==694:
            for axis in range(-5,6):
                used(r.at(rec.x,axis*5.5),3.55)
        if rec.id in Course.JUNCTIONS:
            var reach:=.5*maxf(db.assets[rec.id].size[0],db.assets[rec.id].size[2])
            for u:float in [-.7,0.,.7]:
                for v:float in [-.7,0.,.7]: used(rec.pose*Vector3(u*reach,0.,v*reach),reach*.36)
        if rec.id in Course.TUNNELS and rec.id!=654: used(r.at(rec.x),6.)
    aprons.x=reserved.size()
    for s in [r.start,r.finish]:
        var apron := r.apron(s==r.finish)
        var length := 18. if s==r.finish or int(job.origin)<1480 else 10.5
        used(r.at(s,apron*length*.77),length+3.)
        if s==r.start: used(r.at(s,-apron*6.),7.)
    aprons.y=reserved.size()
    for pad in valley.platforms:
        if pad.has("warehouse"):used(pad.point,pad.length-1.6)
    for entry in r.events:
        if int(entry.id): used(r.at(entry.s),8.)
        if entry.tag in ["flock","stag","goat","snow","rock","dust","donut","bale"]:
            used(r.at(entry.s,6.),5.)
            used(r.at(entry.s,-6.),5.)

    # Reserve the runway across the river, including enough room on both
    # sides for the hull, mast and wake. Avoid an outbuilding in the channel.
    for w in valley.waters:
        if not w.has("lane"):continue
        var anchor:Vector3=w.center+w.direction*float(w.lane)
        for t in range(-7,8):
            var p:Vector3=anchor+w.across*t*5.
            p.y=maxf(w.level,valley.lake_height)
            used(p,4.47)
            used(p+Vector3.UP*5.4,4.47)

func used(point:Vector3,radius:float) -> void:
    reserved.append(point)
    radii.append(radius)

func _taken(p:Vector3,radius:float) -> bool:
    return valley.turnout.inside(p,radius) or valley.corners.inside(p,radius)

func space(point:Vector3,radius:float,buffer:float=.0,beside_yard:=false) -> bool:
    if point.y<-50. or _taken(point,radius) or overhead.corridor(point,radius): return false
    if valley.from_path(point)<(3.17*span+radius+buffer): return false
    for k in reserved.size():
        if beside_yard and k>=aprons.x and k<aprons.y:continue
        var p := reserved[k]
        var r2 := radius+radii[k]
        if absf(p.x-point.x)<r2 and absf(p.z-point.z)<r2 and point.distance_squared_to(p)<r2*r2: return false
    return true

func _stamp(id:int,t:Transform3D,far_at:=108.,block:=0.,featured:=false) -> void:
    if t.origin.y< -40.: return
    if block>0.: used(t.origin,block)
    if id>=730 and id<800 and valley.submerged(t.origin):return
    if id>=800 and id<=839:
        var half:=Library.vector(db.assets[id].size)*.5
        var center:=t*(Library.vector(db.assets[id].minimum)+half)
        if valley.corners.overlaps(center,t.basis,half):return
    if not featured and (id>=730 and id<760 or id in [840,843]):
        var crown:=float(db.assets[id].size[0])*.384*t.basis.x.length()
        if valley.corners.in_view(t.origin,crown):return
    var chunk := Vector2i(floori(t.origin.x/34.),floori(t.origin.z/34.))
    var key := Vector3i(chunk.x,id,chunk.y)
    if not pots.has(key): pots[key]=[]
    pots[key].append(t)
    limits[key]=far_at
    amount+=1

func _single(id:int,p:Vector3,basis:Basis,end:=115.) -> Node3D:
    var model:Node3D
    if id>=1270 and id<=1324:
        model=villages.site(id,false)
        if not model: return null
        animated.append([model,p])
    elif id>=860 and id<=1019:
        model=street.prop(id)
        if job.night and id in [880,881,882,883,886,887,888,889,905]:
            street.lights(model,"On",true)
    else:
        model=db.instance(id)
    if not model: return null
    model.transform=Transform3D(basis,p)
    _cull(model,end)
    add_child(model)
    if id>=932 and id<=937:scenery.watch(id,model,27.,end)
    count+=1
    return model

func _cull(model:Node3D,reach:float) -> void:
    for piece:GeometryInstance3D in model.find_children("*","GeometryInstance3D",true,false):
        piece.visibility_range_end=reach
        piece.visibility_range_end_margin=3.
        piece.lod_bias=.69
        if quality<1: piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Beyond the pavilion, cut a group of openings through the orchard. The
# cake lands against a low border of lavender, between two flowering trees.
func _orchard() -> void:
    var setting:=r.goal_pose.translated_local(Vector3.RIGHT*(span-1.)*3.4)
    var fence:=setting.basis*Basis(Vector3.UP,-PI*.5)
    for place in [
        [738,23.,-14.,1.13,.3],[737,24.5,-9.,1.23,.0],
        [737,22.5,6.6,1.02,.5],[738,24.,11.,1.2,.82],[747,21.,16.6,.95,1.4],
        [770,18.8,-12.3,.85,.0],[770,18.8,10.3,.85,.0],
        [771,18.7,-8.,1.,.0],[771,18.7,6.,1.,.0],
    ]:
        var p:=setting*Vector3(place[1],0.,place[2])
        p.y=valley.elevation(p)
        var pose:Basis=fence*Basis(Vector3.UP,place[4])
        _stamp(place[0],Transform3D(pose.scaled_local(Vector3.ONE*float(place[3])),p),92.)
    for i in 7:
        var p:=setting*Vector3(17.4,0.,-11.1+i*3.35)
        p.y=valley.elevation(p)
        _stamp(765,Transform3D(fence,p),71.)

func _post() -> void:
    # Planning flags, spectators and the final arch sit on both sides of a
    # generous rolling gate. The taller freight gets extra headroom.
    var articulated := int(r.config.get("trailer",0))!=0 or int(r.config.truck)==10 or r.wide
    var last := r.finish-(10.5 if articulated else .0)
    var doorway := maxf(1.,span)
    var arch_pos := r.at(last-8.5)
    var tall := float(db.assets[job.cargo].size[1])
    var scale_arch := maxf(1.,(tall+2.6)/5.3)
    if job.cargo==210:
        _stamp(1008,Transform3D(_face(last-8.5).scaled_local(Vector3(1.42,1.16,1.2)),arch_pos),176.)
        # The lane ends at a garden gate behind the reception.
        var far := r.finish+19.
        _stamp(685,Transform3D(_face(far,PI*.5),r.at(far)),176.)
        for side in [-1.,1.]:
            _stamp(760,Transform3D(_face(far),valley.ground(far,side*5.4)),176.)
            _stamp(934,Transform3D(_face(far-1.6,side*.5),valley.ground(far-1.6,side*4.6)),120.)
    else:
        var cloth:=_single(1019,arch_pos,_face(last-8.5).scaled_local(Vector3(doorway,scale_arch,1.)),176.)
        banner=Salute.new()
        add_child(banner)
        banner.build(zone,last-8.5,cloth)
        _cull(banner,155.)
    for n in [-1.,1.]:
        var side := float(n)
        for j in 3:
            var stop := last-12.6-j*3.16
            var x := (3.87+.23*float(j%2))*span*side
            var pt := valley.ground(stop,x)
            var heading := _face(stop,-side*.91)
            if j==0:
                # A high balloon would cover the marshals at cab height.
                _single(1014,pt,heading.scaled_local(Vector3.ONE*.782) if banner else heading)
                continue
            if job.cargo==210:
                _guest(["gran","guest","guest","gran"][j-1+int(side+1.)],pt,heading,j)
                continue
            var pid := int([1066,1070,1080,1087,1091,1106,1111][(j+job.zone*2+int(side*.5+.5)*3)%7])
            crowd.add(self,pid,pt,stop)
            used(pt,.45)
        for n2 in range(3):
            var stop := last-22.5-n2*4.
            var x := 3.86*span*side
            var mark := valley.ground(stop,x)
            # Each bank of confetti tubes is 3.7 m wide. Stand it along
            # the kerb to keep the ends out of the traffic.
            var turn:=.0 if job.night else side*PI*.5
            _stamp(887 if job.night else 1018,Transform3D(_face(stop,turn),mark),84.)
    if job.event=="vows":
        for z in [39.,46.]:
            if r.road(last-z).kind!="lane": continue
            var hook := r.at(last-z)
            _stamp(1011,Transform3D(_face(last-z),hook),117.)
    if job.night:
        for n in floori(r.distance/31.):
            var s := r.start+19.+n*31.
            if r.is_bridge(s) or r.road(s).id in Course.TUNNELS or r.road(s).id==694: continue
            var x := (4.13*span if n%2 else -4.13*span)
            var point := valley.ground(s,x)
            if space(point,.3):
                var id := int([880,888,881,882,883,882,886][zone])
                var model := _single(id,point,_face(s,-signf(x)*PI*.5))
                used(point,.45)
                lamps.append({"body":model,"s":s})

func _guest(who:String,p:Vector3,b:Basis,n:int) -> void:
    var actor := Actor.make(who,guests.size()+21)
    add_child(actor)
    actor.transform=Transform3D(b*Basis(Vector3.UP,PI),p)
    actor.mood="Cheer"
    actor.play("cheer" if n%2 else "clap",0.)
    _cull(actor,64.)
    guests.append(actor)
    used(p,.45)

# A building's origin can sit well behind its entrance. Treat the whole
# footprint as a rectangle and test the actual road strip, including bends.
func building_gap(center:Vector3,dir:Basis,half:Vector3)->float:
    var inverse:=dir.transposed()
    var limit:=Vector2(half.x,half.z).length()+6.*span
    var gap:=INF
    for i in r.points.size():
        var diff:=r.points[i]-center
        if absf(diff.x)>limit or absf(diff.z)>limit:continue
        var p:=inverse*diff
        var u:=maxf(.0,absf(p.x)-half.x)
        var v:=maxf(.0,absf(p.z)-half.z)
        var width:=maxf(3.18*span,r.across[i].length())
        gap=minf(gap,sqrt(u*u+v*v)-width)
    return gap

## Whether a rectangle is clear of the road by some margin and of everything placed so far.
func fits(center:Vector3,dir:Basis,half:Vector3,margin:float) -> bool:
    if valley.corners.overlaps(center,dir,half):return false
    if _taken(center,minf(half.x,half.z)) or overhead.corridor(center,maxf(half.x,half.z)): return false
    for u:float in [-1.,1.]:
        for v:float in [-1.,1.]:
            if _taken(center+dir*Vector3(half.x*u,0.,half.z*v),.2): return false
    var inverse:=dir.transposed()
    var reach:=Vector2(half.x,half.z).length()
    for k in reserved.size():
        var off:=reserved[k]-center
        if absf(off.x)>reach+radii[k] or absf(off.z)>reach+radii[k] or absf(off.y)>9.: continue
        off=inverse*off
        if Vector2(maxf(0.,absf(off.x)-half.x),maxf(0.,absf(off.z)-half.z)).length()<radii[k]: return false
    return building_gap(center,dir,half)>=margin

## Fill a rectangle with small circles, so its neighbours may stand close.
func claim(center:Vector3,dir:Basis,half:Vector3) -> void:
    var small:=minf(half.x,half.z)
    for n in ceili(maxf(half.x,half.z)/small):
        var off:=(-1.+(2.*n+1.)/ceilf(maxf(half.x,half.z)/small))
        used(center+dir*(Vector3(off*half.x,0.,0.) if half.x>half.z else Vector3(0.,0.,off*half.z)),small*.96)

## A building on the edge of the pavement, square to the road.
func lot(id:int,s:float,side:float,size:float) -> bool:
    var half:=Library.vector(db.assets[id].size)*size*.5
    var center:=valley.ground(s,side*(3.4*span+2.7+half.z))
    var dir:=_face(s,-side*PI*.5)
    if fair.obscured(center,half.length()*.64) or not fits(center,dir,half,2.1): return false
    if not _raise(id,center,dir,size,half.x+half.z): return false
    claim(center,dir,half)
    return true

func _house(id:int,s:float,x:float,size:float,constrained:=true) -> bool:
    var extent := Library.vector(db.assets[id].size)
    var radius := maxf(extent.x,extent.z)*size*.52
    var half:=extent*size*.5
    x=signf(x)*maxf(absf(x),3.34*span+radius+1.27)
    var center := valley.ground(s,x)
    if center.y<valley.lake_height+.28: return false
    if not space(center, radius,.22): return false
    var dir := _face(s,-signf(x)*PI*.5 + rng.randf_range(-.083,.083))
    var clearance:=building_gap(center,dir,half)
    if clearance<1.:
        x+=signf(x)*(1.68-clearance)
        center=valley.ground(s,x)
        if center.y<valley.lake_height+.28 or not space(center,radius,.22):return false
        if building_gap(center,dir,half)<1.:return false
    if overhead.flight_id==1202 and overhead.corridor(center,Vector2(half.x,half.z).length()):return false
    if fair.obscured(center,radius):return false
    if not _raise(id,center,dir,size,radius*(.67 if constrained else .91)): return false
    used(center,radius+.54)
    return true

func _raise(id:int,center:Vector3,dir:Basis,size:float,most:float) -> bool:
    var extent := Library.vector(db.assets[id].size)
    var half:=extent*size*.5
    if valley.corners.in_view(center,minf(half.z,half.x)*.523):return false
    if valley.corners.overlaps(center,dir,half):return false
    var offset:=(Library.vector(db.assets[id].minimum)+.5*extent)*size
    offset.y=.0
    var gap := .0
    var top := center.y
    var bottom := top
    for u in [-.49,.0,.49]:
        for v in [-.49,.0,.49]:
            var y := valley.elevation(center+dir*Vector3(u*extent.x,0,v*extent.z)*size)
            top=maxf(top,y)
            bottom=minf(bottom,y)
    if top-bottom>most: return false
    if bottom< -30.: return false
    gap=(top-bottom)*.54
    # Flatten the base of the shop front, keeping a continuous plinth
    # beneath recessed doors, bay windows and the bottom step.
    center.y=maxf(center.y,(top+bottom)*.5+.17*gap)-.015
    # The artificial cuts at bridges can be several metres above the
    # outer lake. A pier may stand in the water, never a shop threshold.
    for u in [-.94,.0,.94]:
        for v in [-.94,.0,.94]:
            var sill:=center+dir*Vector3(half.x*u,-.263,half.z*v)
            if valley.submerged(sill):return false
    if gap>.035:
        var foundation := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size=Vector3(extent.x*size*.995,center.y-bottom+.79,extent.z*size*.995)
        mesh.material=stonework
        foundation.mesh=mesh
        foundation.position=center+Vector3.UP*(.014-.5*mesh.size.y)
        foundation.basis=dir
        foundation.visibility_range_end=175.
        add_child(foundation)
    var pose := dir.scaled_local(Vector3.ONE*size)
    if id in [592,1314,1310] and gap>.3:
        _steps(center,dir,half)
    var building:=_single(id,center-dir*offset,pose,184.)
    ground_shade.oval(center,dir,Vector2(half.x,half.z)*1.54+Vector2.ONE,.84)
    building.set_meta("frontage",id)
    if id==1270:belfry=center+Vector3.UP*(extent.y*size*.79)
    if job.night: _windows(id,building)
    buildings+=1
    scenery.watch(id,building,64. if id>=1270 else (27. if zone==5 else 45.),184.)
    # The plain far model throws the shadow for the detailed near one.
    var cheap:=scenery.get_shape(id)
    if cheap and scenery.quality:
        for m:MeshInstance3D in building.find_children("*","MeshInstance3D",true,false):
            m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var shade:=MeshInstance3D.new()
        shade.mesh=cheap
        shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
        building.add_child(shade)
    return true

## The glass of a building as one lit sheet. It stays when the far model takes over.
func _windows(id:int,building:Node3D) -> void:
    if not panes.has(id):
        panes[id]=preload("res://play/windows.gd").collect(building)
    if not panes[id]: return
    if not lamplight.shader:
        lamplight.shader=preload("res://play/window_light.gdshader")
        lamplight.set_shader_parameter("riverton",zone==5)
        lamplight.set_shader_parameter("laboratory",1. if zone==6 else .0)
    var sheet:=MeshInstance3D.new()
    sheet.mesh=panes[id]
    sheet.material_override=lamplight
    sheet.transform=building.transform
    sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    sheet.visibility_range_end=184.
    add_child(sheet)

func _steps(base:Vector3,dir:Basis,half:Vector3) -> void:
    # Low steps extend from the civic terrace to the actual pavement.
    var width:=minf(half.x*.71,4.14)
    for i in 12:
        var p:=base+dir.z*(half.z+.138+.307*i)
        if valley.from_path(p)<3.33*span+.83:break
        var top:=base.y-.137*(i+1)
        var low:=minf(valley.elevation(p),minf(valley.elevation(p+dir.x*width),valley.elevation(p-dir.x*width)))
        if low>=top or low< -30.:break
        var mesh:=BoxMesh.new()
        mesh.size=Vector3(width*2.,top-low+.34,.322)
        mesh.material=stonework
        var stair:=MeshInstance3D.new()
        stair.mesh=mesh
        stair.position=Vector3(p.x,top-mesh.size.y*.5,p.z)
        stair.basis=dir
        stair.visibility_range_end=84.
        add_child(stair)

func _falls() -> void:
    if zone not in [0,1,2]:return
    if job.event not in ["vows","reef","nap"]:return
    for w in valley.waters:
        if w.id not in [650,651]:continue
        var spring:=Cascade.new()
        var level:=maxf(w.level,valley.lake_height)
        spring.build(w,level,zone,quality,job.seed,span)
        add_child(spring)
        springs.append(spring)
        used(spring.position,12.5)
        used(spring.transform*Vector3(0.,5.,-4.),14.)
        for n in spring.sprouts.size():
            var id:=int([750,751,750][n%3]) if zone==2 else int([730,732,730 if zone==0 else 733,732][n%4])
            _stamp(id,spring.transform*spring.sprouts[n],138.)
        break

func _town() -> void:
    # The chapel should be visible above the first bend. Give it first choice
    # of the plots before the houses on either side of the orchard move in.
    if job.event=="vows":
        for offset in [118.,109.,125.,102.]:
            if _house(1270,r.start+offset,-24.,1.14,false):break
        _house(485,r.start+116.,-12.,.78,false)
    if zone==5: acts.street(self,VILLAGE[5]+[517,519,520,518])
    var stride := 13. if zone in [2,5] or job.cargo==314 else (19. if zone in [0,6] else 32.)
    var size := maxi(1,floori((r.distance-46.)/stride))
    var begin := r.start+28.
    for k in size:
        var s := begin+stride*k
        if r.is_bridge(s) or r.road(s).id in [644,645,694]: continue
        var cluster:bool = zone in [5,2] or job.cargo==314
        var side := _coin()
        if zone==2: side = -1.
        if zone==5 and k%3: continue
        if zone==0 and s<r.start+84. and job.event!="iron": continue
        if s<r.start+25. or s>r.finish-23.: continue
        var x := ((rng.randf_range(11.,14.) if cluster else rng.randf_range(13.,27.))+3.*(span-1.))*side
        var near_street:bool = cluster or k%6==0
        var id := _deal(VILLAGE[zone])
        if _house(id,s,x, (.97 if cluster else rng.randf_range(.66,.97)),not cluster):
            if near_street:
                var p := valley.ground(s-1.3,side*5.5*span)
                if space(p,.59):
                    crowd.add(self,1077+(k+int(job.key)*3)%36,p,s)
                    used(p,.45)
        if cluster and k%3!=0:
            _house(_deal(VILLAGE[zone]),s+3.,-side*(12.+3.*(span-1.)),.91,false)
    # Give each route a recognisable distant destination as the driver crests a hill.
    for mark in [.24,.53,.78]:
        var s := r.start+float(mark)*r.distance
        var side := _coin()
        var id := _pick(HIGH[zone])
        if id in [job.end,job.origin]: continue
        if not _house(id,s,side*(25.+5.*span),.916,false):
            _house(id,s+7.,-side*24.,.825,false)
    # A quarry road or a deep pass can lose every large lot to a slope,
    # cableway or road bend. Try short frontages along the walkable bank.
    if buildings<2:_outpost()

func _outpost() -> void:
    var plots:Array=[[516,485,513],[579,497,496],[569,566,518],[579,497,509],
        [1303,503,509],[518,503,515],[566,579,509]][zone]
    for id:int in plots:
        var placed:=false
        for k in range(15,88,3):
            var s:=r.start+.01*k*r.distance
            if r.is_bridge(s) or r.road(s).id in [644,645,694]:continue
            for x:float in [-10.,11.5,-17.,18.]:
                if _house(id,s,x*span,.86,false):
                    placed=true
                    break
            if placed:break
        if buildings>=2:return

func _encounters() -> void:
    for e in r.events:
        var s := float(e.s)
        var id := int(e.id)
        if id in Course.LANES.values():
            var door := _single(id,r.at(s)-.04*Vector3.UP,_face(s).scaled_local(Vector3(span,1.,1.)))
            villages.gate(door,1.)
        if e.has("side"): _house(int(e.side),s,18.*_coin(),.92,false)
        match e.tag:
            "pasture":
                for n in 5:
                    var x := -(6.+float(n%2)*3.5)*span
                    var k := s+3.77*n-8.
                    _animal(1020 if n!=3 else 1022,k,x)
            "tree","den":
                for side in [-1.,1.]:
                    for n in 6:
                        var x:float = (8.+float(n%2)*4.4)*side
                        var p := valley.ground(s-9.+n*3.85,x)
                        if space(p,1.14): _stamp(731,Transform3D(Basis(Vector3.UP,n),p),136.,1.13)
            "market","fair","metal":
                for side in [-1.,1.]:
                    for n in 3:
                        var at := s-7.+n*6.
                        var p := valley.ground(at,side*6.53*span)
                        if space(p,1.56):
                            _single(_pick([932,933,934,935,936,937]),p,_face(at,-side*.5*PI))
                            used(p,2.)
                if r.config.truck!=23 and not r.wide: _stamp(1011,Transform3D(_face(s),r.at(s)),110.)
            "gulls":
                _house(1286,s,18.,.72,false)
            "mill":
                _house(1273,s,-14.,1.,false)
            "comms":
                _house(1324,s,-21.,1.,false)
            "garland":
                _stamp(1011,Transform3D(_face(s).scaled_local(Vector3(span,1.,1.)),r.at(s)),122.)
            "yeti","goat","snow":
                var y := valley.ground(s,-6.3)
                if space(y,.83): _single(974,y,_face(s,.88))
            "flock":
                _stamp(867,Transform3D(_face(s-18.),valley.ground(s-18.,4.01*span)),83.)
            "rock","dust":
                _stamp(865,Transform3D(_face(s-12.),valley.ground(s-12.,3.95*span)),83.)

func _animal(id:int,s:float,x:float) -> bool:
    var p := valley.ground(s,x)
    if not space(p,.57) or p.y<valley.lake_height: return false
    if p.y<r.at(s).y-2.4:return false
    # Both pairs of feet should be on dry, reasonably level ground.
    var size:=Library.vector(db.assets[id].size)
    var step:=minf(1.,.43*maxf(size.x,size.z))
    var up:=Vector3.UP
    for axis:Vector3 in [Vector3.RIGHT,Vector3.BACK]:
        var ahead:=valley.elevation(p+axis*step)
        var behind:=valley.elevation(p-axis*step)
        if maxf(absf(ahead-p.y),absf(behind-p.y))>.36*step:return false
        up+=axis*((behind-ahead)/(2.*step))
    for w in valley.waters:
        if absf(s-w.at)<w.length*.5+2.:return false
    var node := wildlife.animal(id)
    if not node: return false
    var face := _face(s,-signf(x)*rng.randf_range(.41,1.96))
    face=Basis(Quaternion(Vector3.UP,up.normalized()))*face
    # Stand on the slope. Where two field triangles meet, bed the lowest
    # hoof into the felt as well instead of balancing on a single point.
    var anchors:Dictionary=db.assets[id].anchors
    var rest:=.0
    for key:String in anchors:
        if key.begins_with("Foot"):
            var toe:=p+face*Library.vector(anchors[key])
            rest=minf(rest,valley.elevation(toe)-toe.y)
    p.y+=maxf(-.12,rest)-.009
    node.transform=Transform3D(face,p)
    add_child(node)
    if id==1020:skins.dress(node,db.assets[id])
    _cull(node,57.)
    scenery.watch(id,node,20.,57.)
    ground_shade.oval(p,face,Vector2(size.x,size.z)*.61+Vector2.ONE*.36,1.)
    sheep.append([node,p,rng.randf(),id])
    used(p,.96)
    return true

func _wildlife() -> void:
    if job.key==0:
        _animal(1020,r.start+17.,-5.56)
        _animal(1020,r.start+21.,-6.87)
        _animal(1020,r.start+17.7,6.03)
        _animal(1020,r.start+49.,-7.93)
        _animal(1020,r.start+52.5,-11.93)
    if job.cargo==1021:
        _animal(1020,r.start+15.,5.36)
    for n in floori(r.distance/31.):
        var s := rng.randf_range(17.,r.distance-13.)+r.start
        if r.is_bridge(s) or r.road(s).id in Course.TUNNELS: continue
        var id := _pick(HERD[zone])
        _animal(id,s, (rng.randf_range(5.7,9.7)+3.*(span-1.))*_coin())
    var bird_id := 1064 if job.night else int(FLY[zone])
    for n in 3 if not job.night else 2:
        for i in (4 if n%2 and zone in [0,2] else 2):
            var s := r.start+r.distance*(.133+n*.288)+i*1.71
            var bird := wildlife.animal(bird_id)
            if not bird: continue
            add_child(bird)
            skins.dress(bird,db.assets[bird_id])
            _cull(bird,94.)
            birds.append(FlightPath.new(bird,bird_id,r.at(s),_face(s),n,i,rng))
            var close:bool=job.key==0 and n==0
            scenery.watch(bird_id,bird,43. if close else 19.,94.,true)

# A string of lamps on the harbour road, a run of telephone wire in the
# desert. Find room along the shoulder for both supports and their span.
func _cables() -> void:
    var lights:=zone==2
    var half:=4. if lights else 9.
    var steps:=floori((r.distance-78.)/11.)
    for i in steps:
        var s:=r.start+38.+float((int(job.key)*3+i)%steps)*11.
        if absf(r.bend(s,half*2.))>.015:continue
        if r.is_bridge(s) or r.road(s).id in Course.TUNNELS:continue
        for side:float in [-1.,1.]:
            var x:=side*(3.5*span+(2.39 if lights else 4.26))
            var a:=valley.ground(s-half,x)
            var b:=valley.ground(s+half,x)
            var mid:=(a+b)*.5
            if absf(a.y-b.y)>1.32 or minf(a.y,b.y)<valley.lake_height+.21:continue
            if absf(valley.elevation(mid)-mid.y)>.97:continue
            if not space(a,.9) or not space(b,.9) or not space(mid,.96):continue
            var line:=b-a
            line.y=.0
            var dir:=Basis.looking_at((Vector3.UP.cross(line) if lights else line).normalized())
            var start:=_single(880 if lights else 890,a,dir,112.)
            var end:=_single(880 if lights else 891,b,dir,112.)
            var cables:Node3D
            if lights:
                var eyes:Dictionary=db.assets[880].anchors
                cables=street.festoon(start.transform*Library.vector(eyes.EyeR),end.transform*Library.vector(eyes.EyeL))
                if job.night and cables:
                    street.lights(cables,"On",false)
                    lamps.append({"body":start,"s":s-half})
                    lamps.append({"body":end,"s":s+half})
            else:cables=street.wires(start,end)
            if cables:
                add_child(cables)
                _cull(cables,112.)
            used(a,.9)
            used(b,.9)
            used(mid,1.14)
            return

func _advance_sign(id:int,s:float,side:float) -> void:
    # From the driving seat a little sign immediately before a stop can
    # hide a whole person. Put that warning across the road or further back.
    for back:float in [.0,4.8,9.]:
        for switch:float in [side,-side]:
            var at:=s-back
            if at<r.start or r.beside_bay(at+2.6,switch,4.12):continue
            var pt:=valley.ground(at,switch*3.98*span)
            if not space(pt,.54):continue
            _stamp(id,Transform3D(_face(at,-.224*switch),pt),88.,.75)
            return

func _markers() -> void:
    for part in r.stretches:
        var s := float(part.x)
        if part.id in Course.JUNCTIONS: _junction(part)
        if part.id in Course.BRIDGES or part.id in Course.TUNNELS:
            var id := 870 if part.id in Course.BRIDGES else 873
            var before := float(part.a)-8.4
            _advance_sign(id,before,1.)
        if part.id in [632,633,634,638,639,640,641,643,644]:
            var before := float(part.a)-5.28
            _advance_sign(864 if part.id<638 else 863,before,-1.)
        if s<r.start+12. or s>r.finish-21.: continue
        if part.id in [694,644,645] or part.kind!="lane": continue
        if rng.randf()<.64:
            var id := _deal(PROPS[zone])
            var side := _coin()
            var width := maxf(.44,float(db.assets[id].size[0])*.48)
            var x := side*(rng.randf_range(4.27,6.95)*span+width)
            var dir:=_face(s,-side*1.36)
            var pt:=verge(id,s,x,dir,.47)
            if space(pt,width) and pt.y>r.at(s).y-.61:
                _stamp(id,Transform3D(dir,pt),82.,width)
        var rails := int(RAILS[zone])
        var side := _coin()
        if part.id in [625,626,627,628,629,630]:
            if zone==0: side=1.
            if zone in [0,1] and rng.randf()<.24: side=-1.
            if s<r.start+23. or rng.randf()<.49:
                _fence(rails,part.a+3.*span,side*3.97*span)
                _fence(rails,part.a+9.*span,side*3.97*span)

## Side roads end at a barrier, and the lay-bys have somebody waiting in them.
func _junction(part:Dictionary) -> void:
    var row:Dictionary=db.assets[part.id]
    for key:String in row.anchors:
        var at:Vector3=part.pose*Library.vector(row.anchors[key])
        if key.ends_with("Axis") or at.distance_to(r.at(part.a))<1. or at.distance_to(r.at(part.b))<1.: continue
        if key in ["Stop","Wait","Slot_1"]:
            var parked:int={"Stop":1166,"Wait":1180,"Slot_1":1179}[key]
            _single(parked,at-(part.pose.basis*Vector3.UP)*float(db.assets[parked].minimum[1]),part.pose.basis,96.)
        elif row.links.has(key):
            var back:Vector3=(part.pose.basis*Library.vector(row.links[key].normal)).normalized()
            var facing:=Basis.looking_at(-back,Vector3.UP)
            _stamp(722,Transform3D(facing,at+back*.8),110.)
            _stamp([861,862,876,871][int(part.index)%4],Transform3D(facing,at+back*2.2+facing.x*3.3),90.)

func _fence(id:int,s:float,x:float) -> void:
    if id==686:x+=signf(x)*.37
    var p := valley.ground(s,x)
    if p.y<r.at(s).y-.47: return
    if not space(p,.19) or valley.corners.inside(p,3.2): return
    var a := valley.ground(s-2.98*span,x)
    var b := valley.ground(s+2.98*span,x)
    if minf(a.y,b.y)<p.y-.68 or _taken(a,.43) or _taken(b,.43): return
    var tr := Basis.looking_at((b-a).normalized()).scaled_local(Vector3(1.,.88 if id==680 else 1.,span))
    _stamp(id,Transform3D(tr,p),86.,.19)
    if job.key==0 and id==680 and x>.0 and s<r.start+22. and birds.size()>=2:
        # These are the two middle post caps on the timber rail.
        for i in 2:
            var post:=p+tr*Vector3(.0,1.141,.96-1.92*i)
            birds[i].perch(post,tr.orthonormalized(),r.start_pose.origin,i)

func _forest() -> void:
    var species: Array = WOODS[zone]
    var thick := zone in [1,3]
    var step := 3.21 if thick else (7.1 if zone==5 else 5.19)
    var repetitions := 2 if quality==0 else 3
    var density := .83 if thick else (.54 if zone in [0,2] else .31)
    for side_sign in [-1,1]:
        var side := float(side_sign)
        for n in ceili(r.total/step):
            var s := float(n)*step+rng.randf_range(-1.8,1.8)
            var index := int(r.road(s).id)
            if index in [694,644,645]: continue
            if absf(s-r.start)<19. or absf(s-r.finish)<26.: continue
            if s<r.start+35. and side>0. and zone==0: continue
            for band in repetitions:
                if rng.randf()>density+.116*band: continue
                var gap := rng.randf_range(2.12,6.28) if band==0 else rng.randf_range(6.18+band*5.,12.96+band*11.5)
                var x := side*(gap+3.28*span)
                if gap>31. and rng.randf()<.48: continue
                if zone==2 and side>0. and gap>6. and job.cargo!=314: continue
                var depth := s+rng.randf_range(-2.13,2.13)
                var p := valley.ground(depth,x)
                if p.y<valley.lake_height-.1 or p.y<r.at(s).y-5.: continue
                var id := _pick(species)
                if zone==0 and rng.randf()<.53: id=730 if band else 732
                if zone==3 and gap>9.: id=734
                if band==0 and zone in [1,3] and n%3==0: id=730 if zone==1 else 734
                if index in Course.BRIDGES and band==0: continue
                if p.distance_to(r.start_pose.origin)<17. or p.distance_to(r.goal_pose.origin)<21.: continue
                if valley.from_path(p)<3.8*span+.7: continue
                var scale_factor := rng.randf_range(.68,1.14)
                if band==0 and zone in [5,2]: scale_factor*=.81
                if band==2: scale_factor*=1.41
                var radius := clampf(float(db.assets[id].size[0])*.22*scale_factor,.57,2.38)
                if fair.obscured(p,radius*1.74) or not space(p,radius): continue
                # The camera rides low behind the truck, so leaves may not reach over the lane.
                if valley.from_path(p)<float(db.assets[id].size[0])*.5*scale_factor+3.6*span: continue
                var posture := Basis(Vector3.UP,rng.randf()*TAU)
                var taper := rng.randf_range(.86,1.13)
                posture=posture.scaled_local(Vector3(taper,rng.randf_range(.95,1.17),taper)*scale_factor)
                if band==0:
                    var edged:=verge(id,depth,x,posture,.68)
                    if edged.distance_squared_to(p)>.01:
                        if not space(edged,radius) or edged.y<valley.lake_height:continue
                        p=edged
                p.y-=minf(.35,radius*.16)
                # Leave the first avenue in pairs, free of a second tree
                # right behind the camera as the truck goes over the crest.
                if job.key==0 and id==746 and depth<r.start+85.:
                    used(p,radius)
                    continue
                # Keep an open sightline from the approaching bend to the water.
                if side>0. and springs and depth>springs[0].station-42. and depth<springs[0].station+5.:
                    used(p,radius)
                    continue
                _stamp(id,Transform3D(posture,p),154.,radius)
            if rng.randf()<.83:
                var x := side*(rng.randf_range(4.65,8.84)+3.*(span-1.))
                var p := valley.ground(s,x)
                var radius := rng.randf_range(.13,.53)
                if not space(p,radius*1.38): continue
                if p.y<=valley.lake_height: continue
                var id := _pick(STONE[zone])
                var size := Library.vector(db.assets[id].size)
                var rock_scale := radius*3.53/maxf(size.x,size.z)
                var tr := Basis(Vector3.UP,n*3.816).scaled_local(Vector3.ONE*rock_scale)
                _stamp(id,Transform3D(tr,p-Vector3.UP*radius*(.29 if id not in [809,818] else .85)),87.,radius)

## Project the real (sometimes off-centre) footprint towards the road.
## A long windblown branch or snowbank may reach several metres past its pivot.
func verge(id:int,s:float,x:float,dir:Basis,margin:=.21) -> Vector3:
    var side:=signf(x)
    var axis:=r.at(s,side)-r.at(s)
    axis.y=.0
    var local:=dir.transposed()*axis.normalized()
    var half:=Library.vector(db.assets[id].size)*.5
    var middle:=Library.vector(db.assets[id].minimum)+half
    var reach:=local.abs().dot(half)-local.dot(middle)
    # An end knot can inherit the narrow bridge that plugs into it.
    # Keep the whole plant outside the full-width lane on either side.
    var edge:=maxf(3.*span,r.width(s))
    return valley.ground(s,side*maxf(absf(x),edge+margin+reach))

# Paired tufts frame the first sheep and pick up the buttercup-yellow
# stitching on the approach sign. Keep the loading apron free on the left.
func _buttercups() -> void:
    # Station from the start, offset from centre, little or full bloom.
    for bunch in [[2.8,4.23,.73],[7.3,-4.57,.93],[9.75,5.13,.89],[13.37,-5.46,1.17],[16.2,4.79,1.04]]:
        var s:=r.start+float(bunch[0])
        var x:=float(bunch[1])
        var side:=signf(x)
        var scale_factor:=float(bunch[2])
        for plant in [[791,.05,-.16,.61,1.42],[790,.67,.15,.76,-.15],[775,.31,-.09,.79,.38],[780,-.52,.33,.88,-1.22]]:
            var id:=int(plant[0])
            var at:=s+float(plant[1])
            var posture:=_face(at,side*float(plant[4])).scaled_local(Vector3.ONE*float(plant[3])*scale_factor)
            var pos:=verge(id,at,x+side*float(plant[2]),posture)
            _stamp(id,Transform3D(posture,pos-Vector3.UP*.018),39.)

func _grass() -> void:
    if job.key==0:_buttercups()
    var gap:=1.79 if quality>0 else 3.1
    if zone in [4,6]:gap*=1.42
    var count_row:=ceili(r.total/gap)
    for sign_row in [-1.,1.]:
        var side:=float(sign_row)
        for n in count_row:
            var s:=(n+rng.randf()*.46)*gap
            var part:=r.road(s)
            if part.kind!="lane" or part.id in [694,1238,1269] or s>r.finish+21.:continue
            # Leave both the soft shoulder and the trailer's transfer arc clear.
            if absf(s-r.start)<13. or absf(s-r.finish)<17. or zone==5:continue
            var flag:=797 if zone==3 else 792 if zone==4 else 790
            if zone==0 and n%3==1:flag=791
            var limb:=n%4==0
            var angle:=rng.randf_range(.0,TAU)
            var x:=side*(3.47*span+rng.randf_range(.18,1.16))
            var posture:=_face(s,.5*PI) if flag==791 else Basis(Vector3.UP,angle)
            var scale_factor:=rng.randf_range(.69,1.21)*(.72 if flag in [791,792] else 1.)
            posture=posture.scaled_local(Vector3.ONE*scale_factor)
            var p:=verge(flag,s,x,posture)
            var d:=r.at(s).y
            if p.y<d-1. or p.y>d+.78 or valley.from_path(p)<3.21*span:continue
            if _taken(p,.4) or shore.in_view(p,.35):continue
            var planted:bool=job.key==0 and s<r.start+18.9
            if not planted:_stamp(flag,Transform3D(posture,p),38.)
            if quality==0 and not limb:continue
            if rng.randf()<.74 or limb:
                var id:=_pick(LEAVES[zone])
                if zone==0 and limb:id=775
                var box:=Library.vector(db.assets[id].size)
                var large:=maxf(box.x,box.z)>2.35
                for bunch in (3 if limb and not large else 1):
                    var sx:=s+rng.randf_range(-.8,.8)
                    var dx:=side*(3.51*span+rng.randf_range(.27,3.1))
                    if id==732 and absf(dx)<4.63:continue
                    var tint:=rng.randf_range(.45,1.07)*(.68 if id in [732,848,849,765] else 1.)
                    var yaw:=rng.randf()*TAU
                    var tr:=Basis(Vector3.UP,yaw)
                    if id in [765,791,848,849]:
                        # Lay a long tuft or drift along the verge, following the road.
                        tr=_face(sx,(.5*PI if box.x>box.z else .0)+.1*sin(yaw))
                    tr=tr.scaled_local(Vector3.ONE*tint)
                    var pos:=verge(id,sx,dx,tr,.36 if large else .19)
                    if pos.y<d-1.13 or pos.y>d+1.72 or valley.from_path(pos)<3.32*span:continue
                    if _taken(pos,.68) or shore.in_view(pos,1.):continue
                    if planted:continue
                    if (large or box.y>1.56) and not space(pos,.64*tint):continue
                    _stamp(id,Transform3D(tr,pos-Vector3.UP*.029),45. if id<800 else 62.)
    for w in valley.waters:
        var id := 817 if zone==3 else (804 if zone in [4,6] else 803)
        for j in range(11 if quality>0 else 6):
            var at:float=w.s+(.45 if j%2 else w.length-.68)
            var side:=(.86*j+3.46*span)*_coin()
            var factor :=rng.randf_range(.227,.55)
            var tr:=Basis(Vector3.UP,j).scaled_local(Vector3.ONE*factor)
            var point:=verge(id,at,side,tr,.42)
            if point.y<w.level or shore.in_view(point,1.15):continue
            _stamp(id,Transform3D(tr,point-Vector3.UP*.26),106.)

func _peaks() -> void:
    var id := int(BOULDERS[zone])
    if not id: return
    for k in ceili(r.total/27.):
        var s := k*27.
        var side := -1. if zone in [0,2,4] else _coin()
        if k%3==1: continue
        if k%4==0: side=-side
        var p := valley.ground(s,side*rng.randf_range(35.,49.))
        if valley.from_path(p)<29. or p.y< -31. or overhead.corridor(p,13.): continue
        var scale_value := rng.randf_range(.43,.92)
        var basis := Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(1.25,rng.randf_range(.72,1.28),1.33)*scale_value)
        # Keep the skyline behind the workshops. Move an obstructing
        # peak away from the camera along the grade it came from.
        var half:=Library.vector(db.assets[id].size)*.5
        var offset:=Library.vector(db.assets[id].minimum)+half
        var dir:=r.at(s,side)-r.at(s)
        dir.y=0.
        dir=dir.normalized()
        for attempt in 6:
            var rise:=Vector3.UP*half.y*.864*scale_value
            var mark:=Transform3D(basis,p-rise)
            var center:=mark*offset
            if not valley.corners.overlaps(center,basis,half,1.1) and building_gap(center,basis.orthonormalized(),half*basis.get_scale())>2.:
                _stamp(id,mark,208.)
                break
            p+=dir*3.892
            var base:=valley.elevation(p)
            if base< -35.:break
            p.y=clampf(base,p.y-3.5,p.y+1.73)

func _scatter() -> void:
    # Each chunk owns a small local AABB and a LOD distance. Sharing a single
    # MultiMesh for a kilometre of flowers would draw the whole road at once.
    for key:Vector3i in pots:
        var id := key.y
        var poses: Array=pots[key]
        ground_shade.props(id,db.assets[id],poses)
        if not templates.has(id):
            var source := db.instance(id)
            var parts := []
            if source:
                for m:MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
                    if m.mesh==null or not m.visible: continue
                    var pose := Motion.transform_in_asset(source,m)
                    var shape:Mesh=m.mesh
                    if m.name=="Hull" and shape is ArrayMesh:shape=scenery.treetop(id,shape)
                    if id>=730 and id<800 and quality>0 and db.assets[id].has("foliage"):
                        shape=_moving(shape,pose,id)
                    parts.append([shape,pose])
                source.free()
            templates[id]=parts
        var at := Vector3(key.x*34.+17.,poses[0].origin.y,key.z*34.+17.)
        for part in templates[id]:
            var group := MultiMesh.new()
            group.mesh=part[0]
            group.transform_format=MultiMesh.TRANSFORM_3D
            var bend:bool = quality>0 and id>=730 and id<800 and db.assets[id].has("foliage")
            group.use_colors=bend
            group.use_custom_data=bend
            group.instance_count=poses.size()
            for n in poses.size():
                var tx:Transform3D=poses[n]*part[1]
                tx.origin-=at
                group.set_instance_transform(n,tx)
                if bend:
                    group.set_instance_color(n,Color.WHITE)
                    group.set_instance_custom_data(n,Color(rng.randf()*TAU,rng.randf_range(.86,1.09),0.,0.))
            var piece := MultiMeshInstance3D.new()
            piece.multimesh=group
            piece.position=at
            piece.lod_bias=.23 if quality>1 else .156
            # The birches have particularly thin branches. Keep their crowns
            # attached to the trunks, even at the lower graphics level.
            if id in [730,731,734,736,746] or id>=800:piece.lod_bias=.35 if quality else .22
            if id==732:piece.lod_bias=.56 if quality else .42
            if id==745:piece.lod_bias=.72 if quality else .49
            if id in [737,738,741,742,743,744,747,751,752,753,755,756,757]:
                piece.lod_bias=.37 if quality else .28
            if id==747:piece.lod_bias=.47 if quality else .39
            if id==739:piece.lod_bias=1.21 if quality else .91
            if id in [740,758]:piece.lod_bias=.73 if quality else .55
            if id in [748,749,750,769]:piece.lod_bias=.67 if quality else .51
            if id in [900,902,907,909]:piece.lod_bias=.64 if quality else .48
            piece.visibility_range_end=float(limits[key])*(.78 if not quality else 1.)
            piece.visibility_range_end_margin=3.41
            if not quality or (id>=775 and id<=800) or id==831:
                piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            elif id in Scenery.LAST_BRANCH and templates[id].size()==1:
                # A leafy crown can otherwise be submitted three times
                # (colour and two sun cascades). Cast its distant silhouette
                # at full size. The visible tree still bends in the wind.
                var profile:=scenery.get_shape(id)
                if profile:
                    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                    var shadow:=Scenery.batch([profile,Transform3D.IDENTITY],poses)
                    shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
                    shadow.visibility_range_end=piece.visibility_range_end
                    shadow.visibility_range_end_margin=piece.visibility_range_end_margin
                    add_child(shadow)
            add_child(piece)
    templates.clear()
    pots.clear()
    limits.clear()

func _moving(mesh:ArrayMesh,pose:Transform3D,id:int) -> ArrayMesh:
    var flexible := mesh.duplicate() as ArrayMesh
    var flex:Dictionary = db.assets[id].foliage
    for k in mesh.get_surface_count():
        var mat := Nature.bend_material(mesh.surface_get_material(k),flex,pose.origin.y)
        if not mat: continue
        flexible.surface_set_material(k,mat)
        breeze.append(mat)
    return flexible

func tick(seconds:float,origin:Vector3,gust:float=.0) -> void:
    if squares:squares.tick(seconds,origin,crowd.horn)
    if last_tick<.0:scenery.reset_focus()
    if doorstep:doorstep.tick(seconds,origin,crowd.horn>1.267)
    for spring in springs:spring.tick(seconds)
    if pigeons and lamplight.shader:lamplight.set_shader_parameter("clock",seconds)
    var gusts := Vector3(.24+gust*.24,seconds*2.3,.17)
    for material in breeze: material.set_shader_parameter("wind",gusts)
    for path in birds:
        path.tick(wildlife,seconds,origin)
        skins.pose(path.bird)
    for actor in guests:
        if origin.distance_squared_to(actor.position)<3600.: actor.advance(clampf(seconds-guest_time,0.,.1))
    guest_time=seconds
    if absf(seconds-last_tick)<.041: return
    last_tick=seconds
    valley.turnout.animate(self,seconds,origin)
    valley.corners.tick(seconds,origin)
    acts.tick(seconds,origin)
    shore.update(seconds,origin)
    traffic.tick(seconds,origin,crowd.horn>.24)
    for entry in animated:
        if entry[0].visible and origin.distance_squared_to(entry[1])<7600.: villages.animate(entry[0],seconds)
    for entry in sheep:
        var anchor:Vector3=entry[1]
        if entry[0].visible and origin.distance_squared_to(anchor)<1730.:
            var phase := seconds*.188+float(entry[2])
            if not wildlife.cycle(entry[0],phase):
                _watch_truck(entry[0],db.assets[entry[3]],origin,phase*TAU)
            wildlife.blink(entry[0],maxf(.0,1.-absf(fmod(phase*5.6,3.797)-2.86)*11.))
            skins.pose(entry[0])
    for l in lamps:
        for bulb:Light3D in l.body.find_children("*","Light3D",true,false):
            bulb.visible=origin.distance_squared_to(l.body.position)<1600.

# In the near view the flock turns to follow a passing truck. Those with
# authored cycles keep their own motion instead.
func _watch_truck(model:Node3D,row:Dictionary,driver:Vector3,t:float) -> void:
    var local:=model.basis.transposed()*(driver-model.position)
    var glance:=(1.-smoothstep(6.,18.,local.length()))*smoothstep(-.78,.04,local.normalized().z)
    var aim:=clampf(rad_to_deg(atan2(local.x,absf(local.z)+1.2)),-23.,23.)
    var rest:=8.5*sin(t+.47*sin(2.*t))
    if row.motion.has("Head"):Motion.pose(model,row,"Head",lerpf(rest,aim,glance))
    if row.motion.has("Ear_L"):
        Motion.pose(model,row,"Ear_L",-15.*smoothstep(.94,1.,cos(t*2.1)))
        Motion.pose(model,row,"Ear_R", 13.*smoothstep(.95,1.,cos(t*2.1-.38)))
    if row.motion.has("Tail"):
        Motion.pose(model,row,"Tail",sin(t*5.)*smoothstep(-.4,.45,cos(t*.91))*16.)
