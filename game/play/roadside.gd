## Live traffic and signals. Each visual follows the corresponding Encounter.
## No second timer decides when a player has missed the gate.
extends Node3D
const Course := preload("res://play/course.gd")
const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Terrain := preload("res://play/valley.gd")
const Library := preload("res://inspection/library.gd")
const Routes := preload("res://inspection/routes.gd")
const Animals := preload("res://inspection/animals.gd")
const Traffic := preload("res://inspection/traffic.gd")
const Ship:=preload("res://play/shipping.gd")
const Hazards := preload("res://inspection/hazards.gd")
const Damage := preload("res://inspection/wreckage.gd")
const Street := preload("res://inspection/street.gd")
const Motion := preload("res://inspection/motion.gd")
var d:Drive
var rig:Rig
var r:Course
var db:Library
var terrain:Terrain
var road:Routes
var wildlife:Animals
var traffic:Traffic
var machines:Hazards
var debris:Damage
var props:Street
var gates: Array[Dictionary] = []
var actors: Array[Dictionary] = []
var tickets: Array[Dictionary] = []
var broken := {}
var weather := []
var glow := []
var pickups := 0
var clock := .0
var surface_clock := .0
var quality := 2
var events: Array = []

func install(drive:Drive,vehicle:Rig,floor_mesh:Terrain) -> void:
    name="TheRoute"
    d=drive
    r=d.route
    rig=vehicle
    db=r.db
    terrain=floor_mesh
    quality=terrain.q
    road=Routes.new(db)
    machines=Hazards.new(db)
    traffic=Traffic.new(db)
    wildlife=Animals.new(db)
    debris=Damage.new(db)
    props=Street.new(db)
    var apron:ArrayMesh
    for section in r.stretches:
        var id := int(section.id)
        var model:Node3D
        if id>=1205:
            model=machines.apparatus(id,false,r.job.night)
        else:
            model=road.segment(id,false,r.job.night or id in [672,673,674,675,676,677,678,679,694])
        if not model:
            push_error("Missing road "+str(id))
            continue
        if id==r.base and (absf(section.x-r.start)<14.*r.factor or absf(section.x-r.finish)<14.*r.factor):
            var lane:=model.find_child("Hull",true,false) as MeshInstance3D
            if lane and lane.mesh is ArrayMesh:
                if not apron:apron=_sweep(lane.mesh,id)
                lane.mesh=apron
        add_child(model)
        _cull(model,196. if id in Course.BRIDGES or id in Course.TUNNELS else 124.)
        model.transform=section.pose
        section.model=model
        if id==694: _tracks(section)
        if id in [1254,1269,1218]: weather.append(section)
    for g in d.world.gates: _gate(g)
    for e in d.world.obstacles: _actor(e)
    _tickets()
    step(0.,0.)

## Stones, snow stakes and mile posts are part of the lane mesh itself.
## Cut a level crossing to the dock, without changing the shared road or
## its painted wheel tracks. One apron serves both ends of this trip.
static func _sweep(road_mesh:ArrayMesh,id:int) -> ArrayMesh:
    var apron:=ArrayMesh.new()
    for i in road_mesh.get_surface_count():
        var a:=road_mesh.surface_get_arrays(i)
        var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
        var index:PackedInt32Array=a[Mesh.ARRAY_INDEX]
        if id==627:
            # A dropped kerb preserves the joints along the cobbled quay.
            for j in vertices.size():
                var p:=vertices[j]
                if p.y>.016:vertices[j].y=.008+.057*p.y
            a[Mesh.ARRAY_VERTEX]=vertices
        else:
            var keep:=PackedByteArray()
            keep.resize(vertices.size())
            for j in vertices.size():
                var p:=vertices[j]
                keep[j]=int(p.y<=.018 or absf(p.x)<2.48)
            if not index.size():
                for j in vertices.size():index.append(j)
            var count:=0
            for j in range(0,index.size(),3):
                if keep[index[j]] and keep[index[j+1]] and keep[index[j+2]]:
                    index[count]=index[j]
                    index[count+1]=index[j+1]
                    index[count+2]=index[j+2]
                    count+=3
            if not count:continue
            index.resize(count)
            a[Mesh.ARRAY_INDEX]=index
        apron.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
        apron.surface_set_material(apron.get_surface_count()-1,road_mesh.surface_get_material(i))
    return apron

func _cull(model:Node3D,limit:float) -> void:
    for m:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
        m.visibility_range_end=limit
        m.visibility_range_end_margin=.62
        m.lod_bias=.87

func _tracks(part:Dictionary) -> void:
    for side in [-1.,1.]:
        for i in range(1,6):
            var rail := road.segment(690)
            rail.transform=part.pose.translated_local(Vector3(0.,0.,i*12.*side))
            _cull(rail,104.)
            add_child(rail)

func _gate(g:Dictionary) -> void:
    var id := int(g.id)
    var model:Node3D
    if g.has("index"):
        model=r.stretches[g.index].model
    else:
        model=machines.apparatus(id,false,true)
        model.transform=r.frame(float(g.s)+1.25,0.).rotated_local(Vector3.UP,PI)
        model.scale.x=r.span
        model.position.y+=.008
        add_child(model)
        _cull(model,125.)
    var slot := {"data":g,"model":model,"change":-2.,"train":null,"cars":[],"alert":false,"bell":false,"away":false}
    gates.append(slot)
    if id in [1216,1217,1219]:
        var ship:=Ship.new()
        add_child(ship)
        ship.install(traffic,terrain,g)
        _cull(ship,107.)
        slot["ship"]=ship
        return
    if id!=694: return
    var track := Node3D.new()
    track.name="Train"
    model.add_child(track)
    var zone := int(r.job.zone)
    if zone==5 and (r.job.key in [40,47] or r.job.key%4!=1) and rig.height<4.32:
        _tram(slot,track)
        return
    var cars := [1207,1212,1212] if zone in [2,5] else ([1206,1211,1208,1213] if zone in [1,3] else [1205,1208,1209,1213])
    if zone in [4,6]:cars=[1206,1210,1209,1213]
    var front:Node3D
    var length := 0.
    for cid in cars:
        var car := machines.apparatus(cid,false,r.job.night)
        _cull(car,121.)
        track.add_child(car)
        if front: machines.couple(front,car,.041)
        front=car
        length+=float(db.assets[cid].size[2])
        slot.cars.append(car)
    slot["length"]=length
    slot.train=track
    slot.train.position.z=-16.
    slot.train.hide()

func _tram(slot:Dictionary,track:Node3D) -> void:
    var car:=traffic.spawn(1204)
    track.add_child(car)
    traffic.ride(car,"Aisle")
    if r.job.night:traffic.lights(car)
    _cull(car,119.)
    slot.cars.append(car)
    slot["length"]=float(db.assets[1204].size[2])
    slot.data["streetcar"]=true
    slot.train=track
    slot.train.name="Streetcar"
    slot.train.position.z=-21.
    slot.train.hide()
    # The 1.447 m rail gauge and height to the collector are both measured
    # at the original rig sockets. A gantry spans the track on either side.
    var wire:=float(db.assets[1204].anchors.Wire[1])
    var crossing:Node3D=slot.model
    var dark:=Color("2d3641")
    var ochre:=Color("db873f")
    Rig.cylinder(crossing,Vector3(0.,wire,-63.),Vector3(0.,wire,63.),.029,dark)
    for side:float in [-1.,1.]:
        for offset in [8.7,27.,47.]:
            var arm:=Vector3(-3.07,wire+.44,side*float(offset))
            var base:=Vector3(arm.x,-1.3,arm.z)
            Rig.cylinder(crossing,base,arm,.112,dark)
            Rig.cylinder(crossing,Vector3(base.x,.22,base.z),Vector3(base.x,.63,base.z),.135,ochre)
            Rig.cylinder(crossing,arm,arm+Vector3.RIGHT*3.52,.084,ochre)
            Rig.cylinder(crossing,arm+Vector3.DOWN*.89,arm+Vector3.RIGHT*1.42,.048,dark)
            var contact:=Vector3(.0,wire,arm.z)
            Rig.cylinder(crossing,contact,contact+Vector3.UP*.44,.045,dark)

func _actor(e:Dictionary) -> void:
    var id := int(e.id)
    var model:Node3D
    var kind: String = e.type
    if id>=1205 and id<=1269: model=machines.apparatus(id,false,r.job.night)
    elif id>=1150 and id<=1204:
        model=traffic.spawn(id)
        if r.job.night: traffic.lights(model,true)
    elif id>=1020 and id<=1064: model=wildlife.animal(id)
    elif id>=860 and id<=1019: model=props.prop(id)
    else: model=db.instance(id)
    if not model: return
    add_child(model)
    _cull(model,90. if kind!="tool" else 59.)
    var actor := {"model":model,"e":e,"old":false,"offset":0.,"tx":Transform3D.IDENTITY,
        "sunken":false,"metal":-1,"pose":Transform3D.IDENTITY,"done":false,"debris":null,"warned":false,"push":Vector3.ZERO}
    var base := r.frame(e.s,e.x)
    var fix := .0
    var rotation := PI
    var loc := float(e.x)
    if kind=="wind" and id==1263:
        base.basis=base.basis.scaled_local(Vector3(r.span,1.,1.))
        rotation=PI
    elif kind=="wind":
        rotation=-signf(loc)*PI*.5
        base.origin.y=terrain.elevation(base.origin)
    elif kind in ["tool","iron"]:
        var row: Dictionary = db.assets[id]
        var scale_factor := (1. if kind=="iron" else clampf(.89/float(row.size.max()),1.,2.13))
        rotation=PI*1.5+e.seed*.32
        fix=-float(row.minimum[1])*scale_factor
        base.basis=base.basis.scaled_local(Vector3.ONE*scale_factor)
        base.origin.y=maxf(r.at(e.s).y,terrain.elevation(base.origin))+.014
    elif kind=="break":
        fix= -float(db.assets[id].minimum[1])
        base.origin.y=terrain.elevation(base.origin)
        # The local stop sign is for traffic joining the through road.
        rotation=PI*.5*signf(loc) if id in [860,946] else PI+.27*signf(loc)
    elif kind=="park":
        if id==934 or id==920: rotation=signf(loc)*PI*.5
        if id==835: rotation=1.51
        if absf(loc)>3.3*r.span:
            base.origin.y=terrain.elevation(base.origin)
    base=base.rotated_local(Vector3.UP,rotation)
    base.origin.y+=fix+.008
    actor.tx=base
    actor.pose=base
    actor.offset=fix
    actors.append(actor)
    model.transform=base
    if kind in ["tool","iron"]:
        _flyer(actor)

func _flyer(a:Dictionary) -> void:
    var ring := MeshInstance3D.new()
    var mesh := TorusMesh.new()
    var large:bool=a.e.type=="iron"
    mesh.inner_radius=.648 if large else .423
    mesh.outer_radius=mesh.inner_radius+.071
    mesh.rings=26
    mesh.ring_segments=6
    var mat := StandardMaterial3D.new()
    mat.albedo_color=Color("de4031") if large else Color("4ef5f1")
    mat.emission_enabled=true
    mat.emission=mat.albedo_color
    mat.emission_energy_multiplier=.63
    mesh.material=mat
    ring.mesh=mesh
    add_child(ring)
    ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    ring.position=a.tx.origin+Vector3.UP*.067
    a["rim"]=ring

func _tickets() -> void:
    var seals := [token(false),token(true)]
    for a in r.stamps:
        var item := seals[int(a.gold)].duplicate() as Node3D
        add_child(item)
        var t := r.frame(a.s,a.x)
        t.origin.y=r.height(a.s,a.x)+.995
        item.transform=t
        tickets.append({"body":item,"tx":t,"mark":a,"t":-1.})
    for item:Node3D in seals: item.free()

static func _foil(hue:Color,shine:float) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color=hue
    mat.metallic=.19
    mat.roughness=.48
    mat.emission_enabled=true
    mat.emission=hue
    mat.emission_energy_multiplier=shine
    return mat

static func _seal(parent:Node3D,mat:Material,radius:float,h:float) -> void:
    var rim := CylinderMesh.new()
    rim.radial_segments=36
    rim.rings=1
    rim.height=h
    rim.top_radius=radius
    rim.bottom_radius=radius
    rim.material=mat
    var chip := MeshInstance3D.new()
    chip.mesh=rim
    chip.rotation.x=PI*.5
    chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(chip)

static func token(gold:bool) -> Node3D:
    # A round mail token with the same four-point glint as the garage till.
    var body := Node3D.new()
    body.name="Postmark"
    var edge := _foil(Color("ffb72c") if gold else Color("00827d"),.49)
    var core := _foil(Color("ff782a") if gold else Color("21c9bb"),.34)
    var letter := _foil(Color("fff1b3"),.5)
    var radius := .438 if gold else .373
    _seal(body,edge,radius,.076)
    _seal(body,letter,radius*.91,.091)
    _seal(body,core,radius*.835,.114)
    var mesh := BoxMesh.new()
    mesh.size=Vector3(.396,.259,.063)
    mesh.material=letter
    for dir in [-1.,1.]:
        var item := MeshInstance3D.new()
        item.mesh=mesh
        item.position=Vector3(0,0,.067*dir)
        item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        body.add_child(item)
        for hand in [-1.,1.]:
            var link := Rig.cylinder(body,Vector3(0.,-.021,.099*dir),Vector3(.19*hand,.105,.099*dir),.019,Color.WHITE)
            link.material_override=core
            link.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if gold: body.scale=Vector3.ONE*1.14
    return body

func reset() -> void:
    for gate in gates:
        if gate.data.s>=d.s:
            gate.alert=false
            gate.change=-1.
            gate.bell=false
            gate.away=false
    for a in actors:
        if a.e.s0>=d.s and not a.e.hit:
            if a.debris:
                a.debris.free()
                a.debris=null
            a.warned=false
            a.done=false
            a.old=false
            a.model.show()
            a.model.transform=a.tx
    for t in tickets:
        if t.mark.picked: t.t=9.
    step(0.,d.time)

func step(dt:float,seconds:float) -> void:
    clock=seconds
    for a in gates:
        var g:Dictionary=a.data
        var gap := float(g.s)-d.s
        if gap< -54. or gap>140.:
            if a.train: a.train.hide()
            if a.has("ship"):a.ship.hide()
            continue
        if a.has("ship"):a.ship.update_crossing(seconds)
        if a.change!=g.value:
            if int(g.id)==694:
                road.pose(a.model,"Boom_E",(1.-float(g.value))*83.)
            else:
                machines.passage(a.model,g.value)
            a.change=g.value
        if g.running and not a.alert:
            a.alert=true
            events.append(["signal",g])
        if a.alert and not a.bell and g.value>=.999:
            a.bell=true
            events.append(["clear",g])
        if a.train:
            var t := float(g.meter)
            var length := float(a.length)
            a.train.visible=t>=.0 and not g.passed and t<5.5
            if a.train.visible:
                if g.get("streetcar",false):
                    var dist:=11.86*t
                    a.train.position.z=-22.4+dist
                    traffic.drive(a.cars[0],dist,.0,t)
                    if not a.away and t>=.87:
                        events.append(["wheels",g])
                        a.away=true
                else:
                    var dist := (length+34.)*t/4.56
                    a.train.position.z=-18.+dist
                    for car in a.cars:
                        machines.cycle(car,t*.21,dist)
    var detail := seconds-surface_clock>.043 or dt==.0 or seconds<surface_clock
    if detail: surface_clock=seconds
    for a in actors:
        var e:Dictionary=a.e
        var model:Node3D=a.model
        var gap := float(e.s)-d.s
        if e.done or gap< -47. or gap>94.:
            model.hide()
            if a.has("rim"): a.rim.hide()
            if a.debris and gap< -62.: a.debris.hide()
            continue
        if e.hit:
            _hit(a)
            continue
        model.visible=true
        var t := float(e.time)
        match e.type:
            "traffic":
                model.transform=r.frame(e.s,e.x).rotated_local(Vector3.UP,PI)
                model.position.y=r.height(e.s,e.x)+.006
                traffic.drive(model,-float(e.speed)*t,r.bend(e.s)*4.,t)
            "animal","rolling":
                var tx := r.frame(e.s,e.x)
                var side := 1. if e.type=="animal" else -signf(e.speed)
                tx=tx.rotated_local(Vector3.UP,-side*PI*.5)
                var edge := absf(float(e.x))-r.width(e.s)
                tx.origin.y=lerpf(r.height(e.s,e.x),terrain.elevation(tx.origin),smoothstep(.14,.61,edge))+.012
                model.transform=tx
                if e.type=="animal":
                    wildlife.walk(model,absf(e.speed)*t)
                else:
                    machines.cycle(model,t*.68,t*absf(e.speed))
            "iron","tool":
                var tx:Transform3D=a.tx
                tx.origin.y+=maxf(.0,.095+.094*sin(seconds*3.1+e.seed))
                tx=tx.rotated_local(Vector3.UP,.26*sin(seconds*2.+e.seed))
                model.transform=tx
                a.rim.visible=true
            "wind","puddle","park":
                if detail and gap<45. and e.id>=1205: machines.cycle(model,seconds*.31)
    for w in weather:
        if absf(w.x-d.s)>40.: continue
        if w.id==1254: machines.cycle(w.model,seconds*.17)
        if w.id==1218 and d.s>w.a-4. and d.s<w.b+6.:
            machines.pose(w.model,"Deck",clampf((d.s-w.x)*1.54,-5.,5.))
    var index := 0
    for a in tickets:
        var marker:Dictionary=a.mark
        var gate:Node3D=a.body
        var gap := float(marker.s)-d.s
        if marker.picked:
            if a.t<0.: a.t=seconds
            var time := seconds-float(a.t)
            if time>.42 or time<0.:
                gate.hide()
            else:
                var f := clampf(time/.417,.0,1.)
                var tx:Transform3D=a.tx
                tx.origin+=Vector3.UP*(2.3*f)
                gate.transform=tx.rotated_local(Vector3.UP,f*6.7).scaled_local(Vector3.ONE*maxf(.011,1.-f*f))
        elif d.state!=d.RUNNING or gap>57. or gap< -1.5 or gap>15. and r.is_bridge(marker.s) and d.danger_at<28.:
            gate.hide()
        else:
            var tx:Transform3D=a.tx
            var near := smoothstep(-1.9,1.4,gap)*maxf(.02,1.-smoothstep(43.,57.,gap))
            var ripple := seconds*2.85+float(index)
            tx.origin.y+=.14*cos(ripple)
            gate.transform=tx.rotated_local(Vector3.UP,.58*sin(ripple*.96)).scaled_local(Vector3.ONE*near)
            gate.show()
        index+=1

## Height after t seconds, thrown up at v and losing half its speed on each landing.
func _bounce(t:float,v:float) -> float:
    while v>.4:
        var air:=v/7.
        if t<air:return v*t-7.*t*t
        t-=air
        v*=.5
    return .0

func _hit(a:Dictionary) -> void:
    var e:Dictionary=a.e
    var model:Node3D=a.model
    var t := maxf(.0,d.time-float(e.hit_time))
    if not a.old:
        a.old=true
        a.pose=model.transform
        a.push=d.frame.basis.z*maxf(d.v/.62,3.)*.8+d.frame.basis.x*2.4*signf(e.x-d.x)
        if e.type=="break" and debris.replacement(int(e.id)):
            var bits := debris.spawn(int(e.id))
            add_child(bits)
            bits.transform=a.tx
            a.debris=bits
            model.hide()
    if a.debris:
        if not a.done:
            debris.pose(a.debris,t)
            a.done=t>1.3
        return
    match e.type:
        "tool","iron":
            a.rim.hide()
            if e.vanish:
                # Repulsion shunts the bike up the bank. It is still there
                # as the camera passes and on the way back in reverse.
                var away:Vector3=-r.frame(e.s,.0).basis.x*signf(e.x)
                var dist:=1.-exp(-t*4.76)
                var pose:Transform3D=a.pose
                pose.origin+=away*dist*1.74+r.tangent(e.s)*dist*.82
                var ground:float=terrain.elevation(pose.origin)+a.offset+.022
                pose.origin.y=lerpf(pose.origin.y,ground,dist)+_bounce(t,3.41)
                model.transform=pose.rotated_local(Vector3.UP,dist*2.21).rotated_local(Vector3.RIGHT,.19*sin(t*20.7)*exp(-t*3.))
                model.show()
                return
            if not is_instance_valid(rig.cargo) or t>.82:
                model.hide()
                return
            var f := clampf(t/.81,.0,1.)
            var perch := rig.cargo.global_position+Vector3.UP*.77
            var tx:Transform3D = a.pose
            tx.origin=tx.origin.lerp(perch,f)+Vector3.UP*sin(f*PI)*1.45
            tx=tx.rotated_local(Vector3.UP,4.4*f).rotated_local(Vector3.BACK,3.1*f)
            model.transform=tx.scaled_local(Vector3.ONE*(1.-.82*smoothstep(.32,1.,f)))
        "break","rolling":
            if t>2.6:
                model.hide()
                return
            var tx:Transform3D=a.pose
            # Punted down the road by the bumper. It bounces and tumbles away.
            var along:=1.-exp(-1.5*t)
            tx.origin+=(a.push as Vector3)*along
            tx.origin.y+=_bounce(t,4.2+(a.push as Vector3).length()*.12)
            model.transform=tx.rotated_local(Vector3.RIGHT,9.*along)
        "traffic":
            var v := 1.-exp(-4.*t)
            var side := signf(e.x)
            var at := float(e.s)-v*1.28
            var tx := r.frame(at,float(e.x)+side*v*1.1)
            model.transform=tx.rotated_local(Vector3.UP,PI+v*.29*side)
        "puddle": machines.cycle(model,clock*.4)
        _:
            if t<1.2:
                var tr:Transform3D=a.pose
                model.transform=tr.rotated_local(Vector3.BACK,sin(t*18.1)*.19*exp(-t*3.))
