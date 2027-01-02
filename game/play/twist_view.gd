## Everything a handmade job adds to the road: pieces that really fall, a goose,
## a cloud, jumping fish and hay. Reads the rules in twist.gd, never changes them.
extends Node3D
const Drive := preload("res://play/drive.gd")
const Twist := preload("res://play/twist.gd")
const Rig := preload("res://play/rig.gd")
const Valley := preload("res://play/valley.gd")
const Effects := preload("res://play/effects.gd")
const Mixer := preload("res://audio/mixer.gd")
const Actor := preload("res://play/actor.gd")
const Animals := preload("res://inspection/animals.gd")
const Coin := preload("res://play/coin.gd")
const Contact := preload("res://play/contact.gd")
const Spring := preload("res://play/spring.gd")
const Chalk:=preload("res://play/chalk.gd")
const Crossing:=preload("res://play/crossing.gd")
var crossings:Array[Crossing]=[]
const Carp:=preload("res://play/carp.gd")
var socks:Array[Carp]=[]
const Garland:=preload("res://play/garland.gd")
var strings:Array[Garland]=[]
const Market:=preload("res://play/market.gd")
var markets:Array[Market]=[]
const Saucers:=preload("res://play/saucers.gd")
var saucers:Saucers
const Pony:=preload("res://play/pony.gd")
var pony:Pony
const Snowmaker:=preload("res://play/snowmaker.gd")
var globe:Snowmaker
const Chute:=preload("res://play/chutes.gd")
var carts:Array[Chute]=[]
const Floe:=preload("res://play/floe.gd")
var floes:Array[Floe]=[]
const Armature:=preload("res://play/armature.gd")
var core:Armature
const Night:=preload("res://play/night_shift.gd")
var crew:Array[Night]=[]
const Press:=preload("res://play/sandwich.gd")
const Chair:=preload("res://play/chairlift.gd")
var seats:Array[Chair]=[]
var sling:Press
const Perch:=preload("res://play/perch.gd")
const Motorcade:=preload("res://play/motorcade.gd")
const StarChart:=preload("res://play/starchart.gd")
const Popcorn:=preload("res://play/popcorn.gd")
const Peck:=preload("res://play/peck.gd")
const Maestro:=preload("res://play/maestro.gd")
const Dozer:=preload("res://play/dozer.gd")
const SpiritLevel:=preload("res://play/spirit_level.gd")
var perch:Perch
const Filings:=preload("res://play/filings.gd")
var filings:Filings
const PeckingOrder:=preload("res://play/pecking_order.gd")
var pecking:PeckingOrder
const Rattle:=preload("res://play/rattle.gd")
const Parasol:=preload("res://play/parasol.gd")
const GRAVITY := 13.
const JET_DROPS := 32
const SPLASH_DROPS := 6 ## at each end of the jet
const CLOSED := [5,9,14,18,83,91]
const ICING := [Color("fff5e4"),Color("f79bb0"),Color("fff5e4"),Color("f3d293")]
const YOLKS := [Color("ffc93c"),Color("fff3d6"),Color("ffb52e")]
var d:Drive
var t:Twist
var rig:Rig
var earth:Valley
var effects:Effects
var mixer:Mixer
var wildlife:Animals
## Loose pieces. Each is a box with mass, spin and eight corners that can hit the road.
var loose:Array[Dictionary]=[]
var homes:={} ## where every borrowed node goes when the run starts again
var mess:Array[Node3D]=[]
var tank_offset:=Vector3.ZERO
var homes_fish:Array[Node3D]=[]
var goose:Node3D
var goose_x:=0.
var bulk:=1.
var goose_run:=0.
var cloud:Parasol
var spirit:Rattle
var ring:Node3D
var shower:MultiMesh
var bales:Array[Node3D]=[]
var cones:Array[Node3D]=[] ## one beside each pothole, seen long before the hole is
var flag:Node3D
var coins:MultiMesh
var coin_shade:MultiMesh
var coin_ground:Array[Transform3D]=[]
var coin_home:Array[Transform3D]=[]
var grabbed:Array[Vector2]=[] ## coin and the moment it was taken
var first_coin:=0
var pads:Array[Node3D]=[]
var sprung:Array[float]=[]
var loose_coins:MultiMesh ## winnings rolling down the road
var spill_from:=Vector3.ZERO
var spill_time:=9.
var regained:={} ## coin and the moment it was taken
var burn:=0. ## how bright the boost is, for the eye
var streaks:MultiMesh
var gusts:=PackedVector3Array()
var hero:Node3D
var shadow:MeshInstance3D
var eyes:Array[Node3D]=[] ## Maple opens one, then the other
var awake:=0. ## and then lifts her head
var focus:=Vector3.ZERO
var hero_home:=Transform3D()
var hero_time:=0.
var clock:=0.
var rng:=RandomNumberGenerator.new()

func install(drive:Drive,vehicle:Rig,floor_mesh:Valley,fx:Effects,sound:Mixer) -> void:
    name="Twist"
    d=drive
    t=d.twist
    rig=vehicle
    earth=floor_mesh
    effects=fx
    mixer=sound
    wildlife=Animals.new(d.route.db)
    rng.seed=77
    if t.kind in ["round","local","span","hop","dynamo","sail","relay"]:
        for stop in t.errand.stops:
            Chalk.new().paint_stop(d.route,t.errand,stop,self)
    match t.kind:
        "roost":
            pecking=PeckingOrder.new()
            add_child(pecking)
            pecking.build()
        "premiere":
            perch=Motorcade.new()
            perch.install(self,d,rig)
        "salvage":
            filings=Filings.new()
            add_child(filings)
            filings.build()
            filings.hide()
        "band","lookout","slosh","kettle","stars":
            match t.kind:
                "band":perch=Maestro.new() if d.job.cargo==346 else Peck.new()
                "stars":perch=StarChart.new()
                "kettle":
                    perch=Popcorn.new()
                    perch.hot_mark=t.errand.popping()
                    perch.extra=t.errand.butter()
                "lookout":perch=Dozer.new()
                "slosh":perch=SpiritLevel.new()
            add_child(perch)
            perch.mount(rig)
        "coil":
            core=Armature.new()
            add_child(core)
            core.build(d)
        "crane":
            for stop in t.errand.stops:
                var worker:=Night.new()
                add_child(worker)
                worker.install(d,stop)
                crew.append(worker)
        "sling":
            sling=Press.new()
            add_child(sling)
            sling.install(rig)
            for stop in t.errand.stops:
                var seat:=Chair.new()
                add_child(seat)
                seat.install(d,rig,stop,sling)
                seats.append(seat)
        "flurry":
            globe=Snowmaker.new()
            add_child(globe)
        "colt":
            pony=Pony.new()
            add_child(pony)
            pony.install(wildlife)
        "shoal":
            for stop in t.errand.stops:
                var hole:=Floe.new()
                add_child(hole)
                hole.build(d,rig,wildlife,stop)
                floes.append(hole)
        "relay":
            for stop in t.errand.stops:
                var cart:=Chute.new()
                add_child(cart)
                cart.build(d,stop)
                carts.append(cart)
        "dynamo":
            for stop in t.errand.stops:
                var lights:=Garland.new()
                add_child(lights)
                lights.build(d,rig,stop)
                strings.append(lights)
        "sail":
            for stop in t.errand.stops:
                var sock:=Carp.new()
                add_child(sock)
                sock.build(d,rig,stop)
                socks.append(sock)
        "span","hop":
            for stop in t.errand.stops:
                var post:=Crossing.new()
                add_child(post)
                post.build(d,stop)
                crossings.append(post)
        "round","local":
            for stop in t.errand.stops:
                var stall:=Market.new()
                add_child(stall)
                stall.open(d,stop,earth)
                markets.append(stall)
        "eggs":
            goose=wildlife.animal(d.job.pest)
            add_child(goose)
            # Everyone in a chase is about as big as an angry goose.
            bulk=clampf(1.35/float(d.route.db.assets[d.job.pest].size[1]),.8,2.2)
            goose.scale=Vector3.ONE*bulk
            goose.hide()
        "bear" when d.job.cargo==1021:
            for lid:Transform3D in [Transform3D(Basis(Vector3.UP,.42),Vector3(.309,.078,.45)),Transform3D(Basis(Vector3.UP,-.12),Vector3(-.036,.145,.525))]:
                eyes.append(_eye(lid))
        "ice":
            cloud=Parasol.new(t.canopy())
            add_child(cloud)
        "fish":
            # Include the hitch and trailer deck in the flight path.
            tank_offset=rig.to_local(rig.cargo.to_global(rig.cargo_center))
            ring=_ring(.78,.12,Color("ffe04d"))
            ring.hide()
        "fuse":
            if t.wide_fuse:
                ring=_ring(1.53,.21,Color("98edff"))
                _make_shower()
            else:ring=_ring(1.15,.09,Color("7fe3ff"))
            for pool in t.hay:
                var water:=_splat(Twist.POOL_RADIUS,Color("3d9cc6"))
                (water.material_override as StandardMaterial3D).roughness=.06
                water.transform=d.route.frame(pool.s,pool.x).scaled_local(Vector3(1.,.14,1.2))
                bales.append(water)
        "glass":
            if t.milk and not t.rush:
                saucers=Saucers.new()
                add_child(saucers)
                saucers.install(d,rig,wildlife,earth)
            for hole in t.hay:
                var pit:=_disc(.6,Color("2b211d"),.02)
                var rim:=_ring(.74,.2,Color("8a6a4e"))
                (rim.mesh as TorusMesh).material=_flat(Color("8a6a4e"))
                rim.reparent(pit)
                rim.scale=Vector3(1.,.45,1.)
                pit.transform=d.route.frame(hole.s,hole.x).translated_local(Vector3.UP*.02).scaled_local(Vector3(1.,1.,1.25))
                bales.append(pit)
                if saucers and hole.has("kitten"):
                    cones.append(null)
                    continue
                var cone:=_cone()
                cone.transform=d.route.frame(hole.s+.5,hole.x).rotated_local(Vector3.UP,hole.s)
                cones.append(cone)
        "piano":
            ring=_ring(1.05,.1,Color("ffe04d"))
            for bale in t.hay:
                var model:=d.route.db.instance(262)
                add_child(model)
                model.transform=d.route.frame(bale.s,bale.x)
                bales.append(model)
    if d.job.kind=="haunt":
        spirit=Rattle.new()
        add_child(spirit)
    _treasure()
    flag=Node3D.new()
    add_child(flag)
    Rig.cylinder(flag,Vector3.ZERO,Vector3.UP*1.7,.035,Color("fff5dc"))
    var cloth:=MeshInstance3D.new()
    var prism:=PrismMesh.new()
    prism.size=Vector3(.46,.72,.03)
    prism.material=_flat(Color("e5473e"))
    cloth.mesh=prism
    cloth.position=Vector3(0.,1.45,-.38)
    cloth.basis=Basis(Vector3.UP,PI*.5)*Basis(Vector3.BACK,PI*.5)
    flag.add_child(cloth)
    flag.hide()

## All the coins are one mesh drawn many times. A few near ones move each frame.
func _treasure() -> void:
    var token:=Coin.mesh()
    coins=_many(token,t.coins.size())
    loose_coins=_many(token,Twist.SPILL)
    loose_coins.visible_instance_count=0
    var oval:=PlaneMesh.new()
    oval.size=Vector2(1.02,.72)
    var ink:=ShaderMaterial.new()
    ink.shader=Contact.Shade
    ink.set_shader_parameter("strength",.34)
    oval.material=ink
    coin_shade=_many(oval,t.coins.size())
    for coin in t.coins:
        var at:=d.route.frame(coin.s,coin.x)
        at.origin.y=d.route.height(coin.s,coin.x)
        coin_home.append(at)
        at.origin+=at.basis.y*.022
        coin_ground.append(at)
    _tokens()
    for pad in t.pads:
        var model:=d.route.db.instance(377)
        add_child(model)
        model.transform=d.route.frame(pad.s,pad.x).scaled_local(Vector3(1.05,.62,1.05))
        pads.append(model)
        sprung.append(9.)
    # Lines of wind that only show in a boost.
    var dash:=QuadMesh.new()
    dash.size=Vector2(.035,1.)
    dash.orientation=PlaneMesh.FACE_Y
    var glow:=_flat(Color(1.,.97,.8,.55))
    glow.cull_mode=BaseMaterial3D.CULL_DISABLED
    dash.material=glow
    streaks=_many(dash,28)
    streaks.visible_instance_count=1 # one stays drawn, so its shader is ready before the first boost
    for i in streaks.instance_count:
        var side:=1. if i%2 else -1.
        var width:=rng.randf_range(1.93,4.48)+maxf(.0,rig.width-2.1)*.53
        gusts.append(Vector3(width*side,rng.randf_range(.47,3.26),i+rng.randf()))

func _many(mesh:Mesh,count:int,colours:=false) -> MultiMesh:
    var item:=MultiMeshInstance3D.new()
    var batch:=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_colors=colours
    batch.mesh=mesh
    batch.instance_count=count
    item.multimesh=batch
    item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(item)
    return batch

## At a roll the star lingers face-on, then turns quickly through the edge.
func _token(i:int,collected:=-1.) -> Transform3D:
    var coin:Dictionary=t.coins[i]
    var pose:=coin_home[i]
    var spin:=clock*3.16-float(coin.s)*.32
    var yaw:=spin-.33*sin(2.*spin)
    var bob:=sin(clock*3.+float(coin.s)*.5)
    var size:=1.
    pose.origin.y+=.74+coin.up+.064*bob
    var gap:=float(coin.s)-d.s
    var across:=float(coin.x)-d.x
    var reachable:=i>=t.next_coin or collected>=0.
    if t.boost>0. and reachable and gap<5.6 and absf(across)<=d.width*.5+1.7:
        # Only the boost can pull a coin off its line. Keep a little air
        # under it until it reaches the cab, even over a jump.
        var pull:=1.-smoothstep(.8,5.6,gap)
        var near:=d.frame*Vector3(-across*.28,1.28,maxf(.8,gap))
        pose.origin=pose.origin.lerp(near,pull)
        pose.origin.y+=sin(PI*pull)*.41
    if collected>=0.:
        size=(1.+.29*sin(collected*PI))*(1.-smoothstep(.41,1.,collected))
        pose.origin.y+=1.62*collected
        yaw+=collected*PI
    pose.basis=pose.basis*Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,.1*bob)
    pose.basis=pose.basis.scaled_local(Vector3.ONE*maxf(.001,size))
    return pose

## Pack the visible section into the front of the same multimesh. Distant
## coins, missed rows and expired pickups cost no geometry. The window can
## slide backwards as well as forwards, including on a new lap.
func _tokens() -> void:
    if hero:
        coins.visible_instance_count=0
        coin_shade.visible_instance_count=0
        return
    var far:=d.s+float([68.,90.,118.][effects.level])
    # Conker kicks coins out of the dirt. Keep the strip ahead of his
    # ears completely clear, even if the trailer stops in a bend.
    if pony:far=t.errand.foal.s-.982
    var near:=d.s-(82. if effects.camera.glance>0. else 15.)
    while first_coin>0 and t.coins[first_coin-1].s>=near:first_coin-=1
    while first_coin<t.coins.size() and t.coins[first_coin].s<near:first_coin+=1
    var i:=first_coin
    var visible_count:=0
    var spots:=0
    while i<t.coins.size() and t.coins[i].s<far:
        if not t.coins[i].hit:
            var pose:=_token(i)
            var reveal:=smoothstep(.0,1.872 if pony else 12.,far-float(t.coins[i].s))
            if pony:pose.origin.y-=.602-.348*reveal-.337*sin(PI*reveal)
            if reveal<1.:pose.basis=pose.basis.scaled_local(Vector3.ONE*maxf(.001,reveal))
            coins.set_instance_transform(visible_count,pose)
            visible_count+=1
            # A short oval gives the eye a ground reference for airborne rows.
            var distance:=absf(float(t.coins[i].s)-d.s)
            if distance<38.:
                var ground:=coin_ground[i]
                var scale_by:=(1.-smoothstep(26.,38.,distance))*(1.-.48*smoothstep(.9,2.6,pose.origin.y-ground.origin.y))
                ground.origin=Plane(ground.basis.y,ground.origin).project(pose.origin)
                ground.basis=ground.basis.scaled_local(Vector3.ONE*maxf(.001,scale_by))
                if pony:ground.basis=ground.basis.scaled_local(Vector3.ONE*maxf(.001,reveal))
                coin_shade.set_instance_transform(spots,ground)
                spots+=1
        i+=1
    for k in range(grabbed.size()-1,-1,-1):
        var u:=(clock-grabbed[k].y)/.23
        if u>=1.:
            grabbed.remove_at(k)
            continue
        coins.set_instance_transform(visible_count,_token(int(grabbed[k].x),maxf(.0,u)))
        visible_count+=1
    coins.visible_instance_count=visible_count
    coin_shade.visible_instance_count=spots

func _shine(dt:float,driving:bool) -> void:
    _tokens()
    for p in pads.size():
        if sprung[p]>1.:continue
        sprung[p]+=dt
        # Pushed flat, then a wobble back to rest.
        var give:=-.55*exp(-5.*sprung[p])*cos(sprung[p]*30.)
        pads[p].transform=d.route.frame(t.pads[p].s,t.pads[p].x).scaled_local(Vector3(1.05-give*.2,.62*(1.+give),1.05-give*.2))
    # The simulation holds its finish-line state during the handoff. Let
    # the last wind streaks die away and keep the parked exhaust quiet.
    var lit:=driving and t.boost>0. and t.kind not in ["stars","colt"]
    burn=move_toward(burn,1. if lit else 0.,dt*(7. if lit else 2.5))
    var motion:=effects.camera.comfort
    var gust_count:=int(gusts.size()*burn*lerpf(.35,1.,motion)) if motion>0. else 0
    streaks.visible_instance_count=maxi(1,gust_count)
    if not gust_count:
        streaks.set_instance_transform(0,Transform3D(Basis.from_scale(Vector3.ONE*.002),d.frame*Vector3(0.,.5,0.)))
    # Travel in the truck's local frame, with a clean entrance and exit.
    # The GPU never has to read last frame's matrices back to the CPU.
    for k in gust_count:
        var local:=gusts[k]
        local.z=wrapf(local.z-d.trip-clock*7.,-9.,19.)
        var size:=burn*smoothstep(-9.,-4.8,local.z)*(1.-smoothstep(9.,19.,local.z))
        var axes:=d.frame.basis*Basis(Vector3.BACK,signf(local.x)*.45)
        streaks.set_instance_transform(k,Transform3D(axes.scaled_local(Vector3(size,1.,2.35*size)),d.frame*local))
    if lit:
        var count:=effects.pulses(dt,76. if effects.level==0 else 120.)
        for n in count:_flame(1.,dt*float(n)/count)

func _flame(size:=1.,age:=.0) -> void:
    var side:=1. if rng.randf()<.5 else -1.
    effects._bit(d.frame*Vector3(side*rig.width*.32,.42,rig.rear-d.v*age*.45),d.frame.basis.z*(d.v*.55)+Vector3(rng.randf_range(-.6,.6),rng.randf_range(.2,1.1),rng.randf_range(-.6,.6))*size,
        rng.randf_range(.3,.55)*size,Color("ff7a1a").lerp(Color("ffe14d"),rng.randf()),1 if rng.randf()<.55 else 0,rng.randf_range(.2,.42),-1.,-99.)

## The rear wheels throw blue sparks, turning gold and then orange.
func _sparks(dt:float) -> void:
    if t.slide<.35 or d.airborne:return
    var hue:=Color("ff8a24") if t.slide>=Twist.LONG else (Color("ffe36b") if t.slide>=Twist.SHORT else Color("7fdcff"))
    var count:=effects.pulses(dt,32. if effects.level==0 else 52.)
    for n in count:
        var back:=d.v*dt*float(n)/count*.55
        for side in [-1.,1.]:
            effects._bit(d.frame*Vector3(side*d.axles.z,.12,d.axles.y-back),d.frame.basis*Vector3(-signf(d.drift)*rng.randf_range(-1.,3.5),rng.randf_range(1.,3.4),d.v*.45),
                rng.randf_range(.12,.26)*(1.4 if t.slide>=Twist.LONG else 1.),hue.lightened(rng.randf()*.35),1,rng.randf_range(.18,.4),7.,-99.)

func _scatter() -> void:
    spill_from=_tank()
    spill_time=0.
    regained.clear()

## Out of the back in an arc, a bounce, and then they wait to be picked up again.
func _spilt(dt:float) -> void:
    if t.spilled.is_empty():
        loose_coins.visible_instance_count=0
        return
    spill_time+=dt
    var shown:=0
    for i in t.spilled.size():
        var coin:=t.spilled[i]
        var size:=.546 if pony else .82
        if coin.hit:
            if not regained.has(i):continue
            size*=1.-(clock-float(regained[i]))/.16
            if size<=.001:continue
        var home:=d.route.frame(coin.s,coin.x)
        var u:=clampf(spill_time/(.42+.03*i),0.,1.)
        var pose:=Transform3D(home.basis*Basis(Vector3.UP,clock*5.+i),spill_from.lerp(home.origin+Vector3.UP*.62,u)+Vector3.UP*(sin(u*PI)*2.6))
        if pony:pose.origin.y-=.413*u+1.379*sin(u*PI)
        var after:=spill_time-.42-.03*i
        if after>0.:pose.origin.y+=absf(sin(after*9.))*.55*exp(-3.*after)
        pose.basis=pose.basis*Basis.from_scale(Vector3.ONE*size)
        loose_coins.set_instance_transform(shown,pose)
        shown+=1
    loose_coins.visible_instance_count=shown

static func _flat(hue:Color) -> StandardMaterial3D:
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=hue
    mat.roughness=.8
    if hue.a<1.:
        mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    return mat

func _disc(radius:float,hue:Color,height:=.012) -> MeshInstance3D:
    var disc:=MeshInstance3D.new()
    var mesh:=CylinderMesh.new()
    mesh.top_radius=radius
    mesh.bottom_radius=radius
    mesh.height=height
    mesh.radial_segments=28
    mesh.rings=1
    mesh.material=_flat(hue)
    disc.mesh=mesh
    disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(disc)
    return disc

## A dollop: a low dome with a ragged edge and a few drops thrown clear of it.
func _cone() -> Node3D:
    var cone:=Node3D.new()
    add_child(cone)
    for ring0:Array in [[.33,.33,.07,.035,"e4572e"],[.23,.165,.36,.25,"f4692f"],[.165,.115,.26,.56,"fff5dc"],[.115,.04,.3,.84,"f4692f"]]:
        var part:=MeshInstance3D.new()
        var shape:=CylinderMesh.new()
        shape.bottom_radius=ring0[0]
        shape.top_radius=ring0[1]
        shape.height=ring0[2]
        shape.radial_segments=20
        shape.rings=1
        shape.material=_flat(Color(ring0[4]))
        part.mesh=shape
        part.position.y=ring0[3]
        cone.add_child(part)
    return cone

func _splat(radius:float,hue:Color) -> MeshInstance3D:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for drop in 1+rng.randi_range(2,4):
        var a:=rng.randf()*TAU
        var size:=radius if drop==0 else radius*rng.randf_range(.12,.28)
        var at:=Vector3.ZERO if drop==0 else Vector3(cos(a),0.,sin(a))*radius*rng.randf_range(1.25,1.8)
        var wave:=rng.randf()*TAU
        var rows:=[]
        for ring_at:Vector2 in [Vector2(0.,1.),Vector2(.5,.86),Vector2(.85,.45),Vector2(1.,0.)]:
            var row:=PackedVector3Array()
            for k in 25:
                var turn:=TAU*k/24.
                var rag:=1.+(.2*sin(turn*3.+wave)+.12*sin(turn*7.+wave*2.))*ring_at.x
                row.append(at+Vector3(cos(turn)*ring_at.x*rag*size,ring_at.y*size*.2+.012,sin(turn)*ring_at.x*rag*size))
            rows.append(row)
        for r0 in 3:
            for k in 24:
                for corner:Vector2i in [Vector2i(r0,k),Vector2i(r0,k+1),Vector2i(r0+1,k),Vector2i(r0,k+1),Vector2i(r0+1,k+1),Vector2i(r0+1,k)]:
                    st.add_vertex(rows[corner.x][corner.y])
    st.index()
    st.generate_normals()
    var item:=MeshInstance3D.new()
    item.mesh=st.commit()
    var clay:=_flat(hue)
    clay.roughness=.45
    clay.cull_mode=BaseMaterial3D.CULL_DISABLED
    item.material_override=clay
    add_child(item)
    return item

func _ring(radius:float,thick:float,hue:Color) -> MeshInstance3D:
    var item:=MeshInstance3D.new()
    var mesh:=TorusMesh.new()
    mesh.inner_radius=radius-thick
    mesh.outer_radius=radius
    mesh.rings=32
    mesh.ring_segments=8
    var mat:=_flat(hue)
    mat.emission_enabled=true
    mat.emission=hue
    mat.emission_energy_multiplier=.6
    mesh.material=mat
    item.mesh=mesh
    item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(item)
    return item

## A cooling jet rises high enough to see over the rocket. One batch
## serves the whole route, always over the currently marked pool.
func _make_shower() -> void:
    var drop:=SphereMesh.new()
    drop.radius=1.
    drop.height=2.
    drop.radial_segments=7
    drop.rings=4
    var tint:=_flat(Color.WHITE)
    tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    tint.vertex_color_use_as_albedo=true
    drop.material=tint
    shower=_many(drop,JET_DROPS+2*SPLASH_DROPS,true)
    for i in shower.instance_count:
        var foam:=i%5==0 if i<JET_DROPS else i%2==0
        shower.set_instance_color(i,Color("edffff") if foam else Color("3bd6fa"))

## Stretch each drop along its velocity. The same gravity shapes
## the continuous arch and the shorter splashes at the waterline.
func _droplet(i:int,start:Vector3,reach:Vector3,life:float,phase:float,radius:float) -> void:
    var u:=fposmod(clock/life+phase,1.)
    var rise:=.5*GRAVITY*life*life
    var pos:=start+reach*u+Vector3.UP*rise*u*(1.-u)
    var flow:=reach+Vector3.UP*rise*(1.-2.*u)
    var size:=Vector3(radius,radius,radius+.021*flow.length())
    var basis:=Basis.looking_at(flow,Vector3.BACK,true).scaled_local(size)
    shower.set_instance_transform(i,ring.transform*Transform3D(basis,pos))

func _spray() -> void:
    shower.visible_instance_count=shower.instance_count if ring.visible else 0
    if not ring.visible:return
    var source:=Vector3(-1.45,0.,0.)
    for i in JET_DROPS:
        var foam:=i%5==0
        var offset:=Vector3(.11 if i%2 else -.11,.16,.11) if foam else Vector3.ZERO
        _droplet(i,source+offset,-2.*source,1.35,float(i)/JET_DROPS,.10 if foam else .155)
    for i in SPLASH_DROPS:
        var phase:=float(i)/SPLASH_DROPS
        var reach:=Vector3(.56 if i%2 else -.56,.0,.64 if i%3==0 else -.84)
        _droplet(JET_DROPS+i,source,reach,.54,phase,.125)
        _droplet(JET_DROPS+SPLASH_DROPS+i,-source,-reach,.63,phase+.25,.14)

## Smoke first, then sparks, then a rattle.
func _smoulder(dt:float) -> void:
    if not is_instance_valid(rig.cargo):return
    var top:=rig.cargo.global_transform*Vector3(rig.cargo_center.x,float(rig.item.minimum[1])+float(rig.item.size[1])*.9,rig.cargo_center.z)
    for n in effects.pulses(dt,35.):
        if rng.randf()>(5.+30.*t.melt)/35.:continue
        effects._bit(top+Vector3(rng.randf_range(-.4,.4),0.,rng.randf_range(-.4,.4)),d.frame.basis.z*d.v*.55+Vector3.UP*rng.randf_range(.8,2.),
            rng.randf_range(.16,.3)*(1.+t.melt),Color("f4ede4").lerp(Color("5a4a4c"),t.melt),0,1.1,-.6,-99.)
    for n in effects.pulses(dt,36.):
        if t.melt<=.45 or rng.randf()>(t.melt-.4)/.6:continue
        effects._bit(top,d.frame.basis.z*d.v*.9+Vector3(rng.randf_range(-2.,2.),rng.randf_range(1.5,4.),rng.randf_range(-2.,2.)),
            rng.randf_range(.08,.16),Color("ffb52e"),1,.6,9.,d.frame.origin.y)

func _sound(key:StringName,db:=-5.,pitch:=1.) -> void:
    if mixer:mixer.play(key,db,pitch)

## ---------------------------------------------------------------- losing things

func event(key:String,data) -> void:
    match key:
        "tow":
            _sound(&"swipe",-4.,.966)
            effects.spark(d.frame*Vector3(.0,.53,rig.rear),12)
        "fender":
            effects.thud(d.frame*Vector3(.0,.56,rig.front),data,8)
        "repelled":
            effects.spark(d.route.at(data.s,data.x)+Vector3.UP*.64,13)
        "slop":
            if perch is SpiritLevel:perch.spill(rig,data,effects)
        "flip":
            _sound(&"splash",-7.,1.18)
            _sound(&"swipe",-6.,.81)
        "pulley":
            _sound(&"latch",-6.,.82)
            _sound(&"creak",-9.,1.64)
        "lost_flake":_sound(&"snap",-4.,1.18)
        "flurry":
            _sound(&"clack",-10.,1.34)
            _sound(&"ping2" if data>0. else &"ping3",-5.,.839+t.errand.good*.039)
            effects.fling(_tank(),true,14)
        "ratchet":_sound(&"clack",-4.,1.02+data*.25)
        "pole":
            _sound(&"clack",-7.,1. if data>0 else .74)
            _sound(&"swipe",-9.,1.619 if data>0 else .917)
        "detent":
            _sound(&"clack",-5.,1.16 if data else .809)
        "served":
            if core:
                effects.spark(rig.cargo.to_global(Armature.FOCUS),12)
                _sound(&"ping3" if data.side>.0 else &"ping1",-4.,.89+minf(9.,t.errand.streak)*.067)
                _sound(&"lift_off",-11.,2.14)
            if crew:
                var worker:=crew[data.n]
                effects.spark(worker.lamps.global_position,19)
                _sound(&"ping2",-4.,1.+data.n*.055)
                _sound(&"twang",-7.,.851+data.n*.092)
            if carts:
                carts[data.n].send(rig)
                _sound(&"twang",-9.,.77)
            if markets:
                markets[data.n].arrive(rig)
                _sound(&"swipe",-8.,1.34 if t.kind=="round" else .8)
        "lap":
            _refill()
            _sound(&"winner",-9.,1.1)
            effects.celebrate(d.frame*Vector3(0.,1.2,rig.front+3.),1.1,40)
        "coin":
            grabbed.append(Vector2(data[0],clock))
            var coin:Dictionary=t.coins[data[0]]
            effects.spark(d.route.at(coin.s,coin.x)+Vector3.UP*(.9+coin.up),2)
        "ramp":
            sprung[t.pads.find(data)]=0.
            _sound(&"twang",-3.,.62)
            _sound(&"swipe",-6.,1.15)
            effects.thud(d.frame.origin,.7,10)
        "smash":
            _sound(&"splinter",-3.,1.1)
            _crumbs(d.route.frame(data.s,data.x).origin+Vector3.UP*.5,d.frame.basis.z*4.+Vector3.UP,26)
        "catapult":
            if sling:
                seats[data[0]].launch(sling.roll.global_position)
                _sound(&"twang",-5.,.821+.017*data[1])
                _sound(&"swipe",-7.,.88+.013*data[1])
        "hoof":
            effects.spark(pony.horse.global_position+Vector3.UP*1.62,8)
            _sound(&"ding",-7.,.933+.067*data)
        "boost":
            if t.kind=="colt":
                _sound(&"twang",-6.,1.31)
                return
            if t.kind=="stars":
                _sound(&"lift",-7.,1.23)
                return
            _sound(&"lift_off",-7.,1.7)
            _sound(&"airhorn",-7.,1.25)
            effects.celebrate(d.frame*Vector3(0.,1.6,rig.front),.8,30)
        "boost_end":
            if t.kind not in ["stars","colt"]:_sound(&"gust",-8.,.8)
        "bank":
            _sound(&"coin",-5.,1.+.04*data[1])
            if data[2]>1:_sound(&"winner",-6.,1.15)
            effects.spark(d.frame*Vector3(0.,rig.height+.3,0.),6+data[1]*2)
        "bust":
            _sound(&"scrap",-8.,1.5)
            _scatter()
        "regain":
            regained[data[0]]=clock
            _sound(&"coin",-9.,1.25)
            effects.spark(d.frame*Vector3(0.,.8,rig.front),4)
        "charged":_sound(&"ping4",-5.,1.5)
        "whoosh":
            _sound(&"swipe",-3.,1.35)
            _sound(&"gust",-10.,1.9)
        "kick":
            _sound(&"lift_off",-13.+3.*data,2.1)
            _sound(&"gust",-9.,1.5)
            for i in 10*data:_flame(1.3)
        "saved":
            if data>1.02:
                _sound(&"award",-4.,1.1)
                effects.celebrate(_tank(),.7,24)
        "lose","failure":
            var gone:int=Twist.FULL if key=="failure" else data[0]
            if key=="lose":_scatter()
            _lose(gone)
        "leap":
            effects.fling(rig.fish[data.who].global_position,true,9)
            _sound(&"slosh2",-3.,1.2)
            _sound(&"twang",-12.,1.6)
        "catch":
            _sound(&"splash",-4.,1.15)
            _sound(&"award",-7.,1.2)
            effects.fling(_tank(),true,16)
        "miss_fish":
            var fish:Node3D=rig.fish.pop_back()
            homes_fish.append(fish)
            _throw(fish,Vector3.UP*2.,Vector3(3.,2.,6.),"fish")
            _sound(&"splat",-4.)
        "goose":_sound(&"growl",-6.,1.7 if d.job.pest==1029 else 1.35)
        "shoo":_sound(&"gust",-6.,1.4)
        "peck":
            _sound(&"growl",-3.,1.9)
            _sound(&"snap",-4.)
        "puddle":
            _sound(&"splash",-3.,rng.randf_range(.9,1.15))
            _sound(&"gust",-9.,1.8)
            var pool:Transform3D=d.route.frame(data.s,data.x)
            for i in 40:
                var out:=1. if i%2 else -1.
                effects._bit(pool*Vector3(rng.randf_range(-.8,.8),.1,rng.randf_range(-.6,.6)),
                    d.frame.basis*Vector3(out*rng.randf_range(1.2,4.5),rng.randf_range(2.,5.5),rng.randf_range(-.5,2.5)+d.v*.45),
                    rng.randf_range(.06,.17),Color("8fdcf2").lightened(rng.randf()*.4),2,rng.randf_range(.5,1.),12.,d.frame.origin.y+.02)
        "pothole":
            _sound(&"thump",-2.,.8)
            _crumbs(d.route.frame(data.s,data.x).origin+Vector3.UP*.2,Vector3.UP,12,Color("7a6250"))
            var cone:=cones[t.hay.find(data)]
            if cone:_throw(cone,d.frame.basis*Vector3(signf(data.x-d.x)*3.2,6.,2.),Vector3(5.,2.,7.),"couple")
        "hay":
            _sound(&"flop",-5.,.8)
            _sound(&"thump",-6.)
            var at:Transform3D=d.route.frame(data.s,data.x)
            for i in 34:
                var dir:=Vector3(rng.randf_range(-3.,3.),rng.randf_range(1.5,5.5),rng.randf_range(-1.,3.))
                effects._bit(at*Vector3(rng.randf_range(-.6,.6),rng.randf_range(.2,1.),0.),d.frame.basis*dir+d.frame.basis.z*d.v*.5,
                    rng.randf_range(.05,.16),Color("f2c94f").lightened(rng.randf()*.35),2,rng.randf_range(.6,1.2),11.,d.frame.origin.y+.02)

## The way the load was leaning is the way it goes.
func _heading() -> Vector3:
    var l:=d.load_state
    var lean:=Vector3(l.sway.x,0.,l.sway.y*.5)
    if lean.length()<.2:lean=Vector3(-signf(d.lateral) if absf(d.lateral)>.5 else 1.,0.,0.)
    return d.frame.basis*lean.normalized()

func _lose(gone:int) -> void:
    if not is_instance_valid(rig.cargo):return
    var out:=_heading()
    if t.errand:
        if t.kind=="slosh":
            _sound(&"splash",-6.)
            effects.fling(_tank(),true,23)
        elif t.kind=="salvage":
            _sound(&"pull",-6.,.75)
            effects.spark(_tank(),13)
        elif t.last_loss=="lean" or t.kind in ["span","hop","sail"]:
            _sound(&"buckle",-7.,.87+gone*.08)
            _crumbs(_tank(),out,9,Color("f5b431"))
        if gone>=Twist.FULL:
            # Missed calls end with the driver looking at the unserved
            # cargo. Only a physical loss should hurl it into the street.
            if d.fell or t.last_loss=="lean" or t.kind in ["span","hop","sail"]:
                _tip(out)
            else:_sound(&"close",-6.,.66)
        return
    match t.kind:
        "cake":
            # The top tier takes the couple along. After that, whatever is highest.
            if gone==1 or not homes.has(_part("Tier_3")) and gone==Twist.FULL:
                _throw(_part("Topper"),out*2.2+Vector3.UP*3.6,_tumble(out,6.),"couple")
                _throw(_part("Tier_3"),out*2.6+Vector3.UP*1.7,_tumble(out,3.4),"icing")
            if gone>=2:_throw(_part("Tier_2"),out*2.8+Vector3.UP*1.8,_tumble(out,3.),"icing")
            if gone>=3:_throw(_part("Tier_1"),out*2.8+Vector3.UP*2.,_tumble(out,2.4),"icing")
            _sound(&"cake",-4.)
        "eggs":
            var back:=d.frame.basis.z*-1.5
            if d.job.cargo==264:
                for i in range(1,gone+1):
                    _throw(_part("Tray_%d"%(Twist.FULL+1-i)),out*2.2+back+Vector3.UP*2.4,_tumble(out,4.),"egg")
            else:
                _crumbs(_tank(),back,26)
                if gone>=Twist.FULL:_tip(out)
            _sound(&"splinter",-6.)
        "strap":
            _sound(&"twang",-2.,.85+.2*gone)
            _sound(&"snap",-5.)
            _crumbs(_tank(),Vector3.UP,10,Color("f78521"))
            if gone>=Twist.FULL:_tip(out)
        "piano":
            if gone>=Twist.FULL:
                _tip(out)
                if d.job.cargo==230:_chord()
            elif d.job.cargo!=230:
                _sound(&"buckle",-3.)
                _crumbs(_tank(),Vector3.UP,14)
            else:
                _sound(&"twang",-1.,.8+.3*gone)
                _sound(&"ping%d"%(gone+1),-3.,.7)
        "bear":
            if d.job.cargo==1021:_sound(&"growl",-1.+gone,1.15-.12*gone)
            elif d.job.kind=="live":_sound({1022:&"cow",1020:&"sheep",1025:&"lamb"}.get(d.job.cargo,&"sniff"),-1.)
            else:_sound(&"clack",-2.,.6+.2*gone)
        "fuse":
            _sound(&"smash",-3.,.7)
            _sound(&"flop",-2.,.6)
            _crumbs(_tank(),Vector3.UP*3.,30,Color("ff9a2e"))
            for i in 12:
                effects._bit(_tank()+Vector3(rng.randf_range(-.7,.7),.3,rng.randf_range(-.7,.7)),d.frame.basis.z*d.v*.8+Vector3(rng.randf_range(-2.,2.),rng.randf_range(1.,3.),rng.randf_range(-2.,2.)),
                    rng.randf_range(.4,.8),Color("6b5b5a").lightened(rng.randf()*.3),0,1.4,-.5,-99.)
            if gone>=Twist.FULL:_tip(out+Vector3.UP*.6)
        "glass":
            if t.milk:
                _sound(&"slosh%d"%(gone+1),-2.,1.3)
                _crumbs(_tank(),Vector3.UP,26,Color("fffee7"))
            else:
                _sound(&"snap",-2.,1.5)
                _sound(&"ping%d"%(gone+1),-4.,1.5)
                _crumbs(_tank(),Vector3.UP,18,Color("cfeef5"))
            if gone>=Twist.FULL:
                _sound(&"smash",-1.,1.2)
                _tip(out)
        "ice":
            _sound(&"slosh%d"%(gone+1),-3.)
            effects.fling(rig.cargo.global_position+Vector3.UP,true,20)

## The whole load goes over the side. A closed van keeps the mess to itself.
func _tip(out:Vector3) -> void:
    if rig.carrier_id in CLOSED:
        _crumbs(d.frame*Vector3(0.,1.,rig.rear),d.frame.basis.z*-3.,40)
        _sound(&"smash",-3.)
        return
    var lift:=clampf(6./maxf(1.,rig.item.size[1]),1.6,3.2)
    _throw(rig.cargo,out*(2.2+rig.width*.45)+Vector3.UP*lift,_tumble(out,clampf(4./float(rig.item.size[1]),.7,3.)),
        "piano" if d.job.cargo==230 else "load")

func _crumbs(at:Vector3,way:Vector3,many:int,hue:=Color("e9c48b")) -> void:
    for i in many:
        effects._bit(at+Vector3(rng.randf_range(-.6,.6),rng.randf_range(-.2,.5),rng.randf_range(-.6,.6)),
            way+Vector3(rng.randf_range(-2.4,2.4),rng.randf_range(1.2,4.6),rng.randf_range(-2.,2.))+d.frame.basis.z*d.v*.6,
            rng.randf_range(.05,.15),hue.lightened(rng.randf_range(-.2,.35)),2,rng.randf_range(.6,1.3),12.,d.frame.origin.y+.02)

func _chord() -> void:
    for note in 4:_sound(&"ping%d"%(note+1),-2.,[.5,.53,.42,.47][note])
    _sound(&"smash",-3.,.8)

func _part(key:String) -> Node3D:
    for node:Node3D in homes:
        if is_instance_valid(node) and node.name==key:return node
    return rig.cargo.find_child(key,true,false) as Node3D

func _tumble(out:Vector3,amount:float) -> Vector3:
    return Vector3.UP.cross(out)*amount+Vector3.UP*rng.randf_range(-1.5,1.5)

## Hand a node over to the physics, moving exactly as fast as the truck was.
func _throw(node:Node3D,kick:Vector3,spin:Vector3,stuff:String) -> void:
    if not is_instance_valid(node) or homes.has(node):return
    homes[node]=[node.get_parent(),node.transform,node.visible]
    node.reparent(self)
    var box:=_box(node)
    # Children that already left have their own box.
    var pose:=node.global_transform
    var middle:=pose*box.get_center()
    var half:=box.size*.5*pose.basis.get_scale().abs()
    if stuff in ["icing","couple"]:half*=.94
    var radius:=clampf(half.length()*.93,.32,2.1)
    var patch:=Contact.footprint(Vector2.ONE*radius*2.6,.0)
    add_child(patch)
    patch.hide()
    loose.append({"node":node,"patch":patch,"radius":radius,"p":middle,"b":pose.basis.orthonormalized(),"scale":pose.basis.get_scale(),
        "center":box.get_center(),"half":half,"v":d.frame.basis.z*d.v*.86+kick,"w":spin,
        "s":d.s,"stuff":stuff,"still":0.,"age":0.,"hit":false,"give":0.,"rate":0.,"slump":0.})

func _box(node:Node3D) -> AABB:
    var out:=AABB()
    var first:=true
    var all:=node.find_children("*","MeshInstance3D",true,false)
    if node is MeshInstance3D:all.append(node)
    for part:MeshInstance3D in all:
        if not part.mesh:continue
        var into:=node.global_transform.affine_inverse()*part.global_transform
        var box:=into*part.get_aabb()
        out=box if first else out.merge(box)
        first=false
    return out if not first else AABB(Vector3.ONE*-.15,Vector3.ONE*.3)

## Project onto the surveyed road in plan view. Height must not push a
## flying parcel farther up a hill or out over the edge of a banked corner.
func _floor(b:Dictionary) -> Plane:
    var route:=d.route
    var spot:Vector3=b.p
    for i in 2:
        var along:=route.tangent(b.s).slide(Vector3.UP)
        var advance:=(spot-route.at(b.s)).dot(along)/maxf(.1,along.length_squared())
        b.s=clampf(b.s+advance,1.,route.total-1.)
        if absf(advance)<.005:break
    var center:=route.at(b.s)
    var across:=route.at(b.s,1.)-center
    var side:=across.slide(Vector3.UP)
    var x:=(spot-center).dot(side)/maxf(.1,side.length_squared())
    if absf(x)>route.width(b.s):
        var aside:=side.normalized()*signf(x)
        var off:float=(b.v as Vector3).dot(aside)
        if off>0.:b.v-=aside*off*1.35
        if earth and not route.is_bridge(b.s):
            var y:=earth.elevation(spot)
            if y> -90.:
                var dx:=earth.elevation(spot+Vector3.RIGHT*.25)-earth.elevation(spot-Vector3.RIGHT*.25)
                var dz:=earth.elevation(spot+Vector3.BACK*.25)-earth.elevation(spot-Vector3.BACK*.25)
                if absf(dx)+absf(dz)<1.:
                    return Plane(Vector3(-dx,.5,-dz).normalized(),Vector3(spot.x,y,spot.z))
                return Plane(Vector3.UP,y)
    var forward:=route.tangent(b.s)
    var on_road:=route.at(b.s,x)
    if route.road(b.s).id in [1238,1242,1254]:
        # Moving and corrugated sections have a deck above the centreline.
        forward=route.at(b.s+.4,x)-route.at(b.s-.4,x)
        forward.y=route.height(b.s+.4,x)-route.height(b.s-.4,x)
        on_road.y=route.height(b.s,x)
    return Plane(across.cross(forward).normalized(),on_road)

## A box on rough ground: gravity, eight corners, bounce and friction.
func _bounce(b:Dictionary,dt:float) -> void:
    b.age+=dt
    if b.still>.35:return
    var half:Vector3=b.half
    b.v.y-=GRAVITY*dt
    b.p+=b.v*dt
    var deck:=_floor(b)
    var up:=deck.normal
    var w:Vector3=b.w
    if w.length()>.001:b.b=(Basis(w.normalized(),w.length()*dt)*(b.b as Basis)).orthonormalized()
    var inertia:=maxf(.002,half.length_squared()*.62)
    var soft:bool=b.stuff in ["icing","egg"]
    var deep:=0.
    var nearest:=INF
    var hardest:=0.
    for i in 8:
        var arm:Vector3=b.b*(half*Vector3(1. if i&1 else -1.,1. if i&2 else -1.,1. if i&4 else -1.))
        var under:=-deck.distance_to(b.p+arm)
        nearest=minf(nearest,-under)
        if under<=0.:continue
        deep=maxf(deep,under)
        var speed:Vector3=b.v+(b.w as Vector3).cross(arm)
        var approach:=-speed.dot(up)
        if approach<=0.:continue
        hardest=maxf(hardest,approach)
        var lever:=arm.cross(up)
        var rebound:=(.12 if soft else .34) if approach>1.2 else .0
        var hit:=approach*(1.+rebound)/(1.+lever.length_squared()/inertia)*.5
        var grip:=speed.slide(up).limit_length(hit*(.75 if soft else .55))
        var push:=up*hit-grip
        b.v+=push
        b.w+=arm.cross(push)/inertia
    b.p+=up*deep
    if deep>0.:
        b.w*=exp(-2.2*dt)
        if hardest>2.4:
            _land(b,hardest,deck)
            if soft:
                b.rate=minf(hardest*1.5,9.)
                b.slump=minf(b.slump+hardest*.035,.38)
        if b.v.length()<.45 and b.w.length()<.7:
            # Static friction once an entire face has landed. Let edges
            # keep tipping until the next face touches.
            var normal:Vector3=(b.b as Basis).transposed()*up
            if up.y>.84 and normal.abs()[normal.abs().max_axis_index()]>.998:
                b.v=Vector3.ZERO
                b.w=Vector3.ZERO
            b.still+=dt
        else:b.still=0.
    var basis0:=(b.b as Basis)*Basis.from_scale(b.scale)
    var pose:=Transform3D(basis0,b.p-basis0*b.center)
    if soft and b.hit:
        # The icing gives along the surface normal, keeping its foot planted.
        var give:=Spring.response(dt,210.,11.)*Vector2(b.give-b.slump,b.rate)
        b.give=clampf(b.slump+give.x,-.18,.55)
        b.rate=give.y
        var local:=Basis(Quaternion(Vector3.UP,up))
        var squash:=local*Basis.from_scale(Vector3(1.+b.give*.55,1.-b.give,1.+b.give*.55))*local.transposed()
        var foot:=deck.project(b.p)
        pose=Transform3D(squash,foot-squash*foot)*pose
    (b.node as Node3D).global_transform=pose
    # A soft contact patch anchors a dropped load even without sun shadows.
    var shade_amount:=1.-smoothstep(.02,b.radius*1.3,nearest)
    var patch:MeshInstance3D=b.patch
    patch.visible=shade_amount>.01
    if patch.visible:
        patch.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,up)),deck.project(b.p)+up*.014)
        (patch.material_override as ShaderMaterial).set_shader_parameter("strength",shade_amount*.39)

func _land(b:Dictionary,speed:float,deck:Plane) -> void:
    var spot:=deck.project(b.p)
    var hues:=[]
    match b.stuff:
        "icing":hues=ICING
        "egg":hues=YOLKS
        "piano":
            if b.age-float(b.get("rang",-1.))>.25:
                b.rang=b.age
                _sound(&"ping%d"%rng.randi_range(1,4),-5.,rng.randf_range(.4,.7))
                _sound(&"crumple",-6.,.8)
                effects.thud(spot,1.,12)
        "load":
            if b.age-float(b.get("rang",-1.))>.22:
                b.rang=b.age
                var kind:String=d.job.kind
                _sound({"glass":&"shards","stack":&"crumple","heavy":&"bust","magnet":&"scrap","hot":&"scrap"}.get(kind,&"smash"),-4.,rng.randf_range(.8,1.1))
                effects.thud(spot,1.,14)
                _crumbs(spot+Vector3.UP*.3,Vector3.ZERO,int(clampf(speed*3.,6.,22.)),Color("bfe9f2") if kind=="glass" else Color("c99a62"))
        "couple","fish":
            if not b.hit:_sound(&"splat" if b.stuff=="fish" else &"clack",-8.,1.3)
    if hues:
        var many:=int(clampf(speed*2.6,5.,24.))
        for i in many:
            var a:=rng.randf()*TAU
            effects._bit(spot+Vector3.UP*.08,Vector3(cos(a),0.,sin(a))*rng.randf_range(.8,speed*.6)+Vector3.UP*rng.randf_range(1.,speed*.7)+b.v*.3,
                rng.randf_range(.05,.15),hues[rng.randi()%hues.size()],2,rng.randf_range(.5,1.1),12.,spot.y+.02)
        if mess.size()<40:
            var blot:=_splat(rng.randf_range(.2,.4)*(1.+speed*.05),hues[rng.randi()%hues.size()])
            var way:=Basis(Quaternion(Vector3.UP,deck.normal))
            blot.transform=Transform3D(way*Basis(Vector3.UP,rng.randf()*TAU),spot)
            mess.append(blot)
        if not b.hit or speed>4.5:_sound(&"splat",-6.,rng.randf_range(.85,1.15))
    b.hit=true

## ---------------------------------------------------------------- every tick

func step(dt:float) -> void:
    for b in loose:_bounce(b,dt)

## Once per drawn frame.
func draw(dt:float,driving:bool) -> void:
    clock+=dt
    for hole in floes:hole.tick(d,rig,effects,mixer,clock,dt if driving else .0)
    for cart in carts:cart.tick(d,rig,effects,mixer,clock)
    for market in markets:market.tick(d,rig,effects,mixer,dt,clock)
    if core:core.draw(d,rig,clock,driving)
    if globe:globe.draw(d,rig,driving)
    for worker in crew:
        worker.tick(d,clock)
        worker.arc(d,rig)
    if sling:
        sling.draw(d,rig,driving)
        for seat in seats:seat.tick(d,effects,mixer,clock,dt)
    if saucers:saucers.update(d,dt)
    if pony:
        pony.visible=driving
        if driving:pony.tick(d,mixer)
    for post in crossings:post.tick(d,clock)
    for sock in socks:sock.tick(d,clock)
    for lights in strings:lights.tick(d,clock)
    if pecking:
        pecking.visible=driving
        if driving:pecking.tick(d,rig)
    if filings:
        if driving:filings.tick(d,rig,clock)
        else:filings.hide()
    if perch:
        perch.visible=driving
        if driving or perch is Motorcade:perch.tick(d,rig,clock)
    _shine(dt,driving)
    _spilt(dt)
    if driving:_sparks(dt)
    for b in loose:
        if b.stuff=="fish" and b.age<9.:
            # It is not happy about this.
            if b.still>.3 and fmod(b.age,.7)<dt:
                b.still=0.
                b.v=Vector3(rng.randf_range(-.6,.6),2.1,rng.randf_range(-.6,.6))
                b.w=Vector3(rng.randf_range(-4.,4.),rng.randf_range(-3.,3.),rng.randf_range(-6.,6.))
    if goose:_goose(dt)
    if eyes and is_instance_valid(rig.cargo):_waking(dt)
    if spirit:
        if driving:spirit.follow(rig,d.load_state.shiver,dt,clock)
        else:spirit.reset()
    if cloud:
        cloud.follow(d.route,t.cloud,clock,t.canopy())
        var size:=1.-.62*t.melt
        if is_instance_valid(rig.cargo):
            rig.cargo.scale=Vector3(lerpf(1.12,1.,size),size,lerpf(1.12,1.,size))
            for n in (effects.pulses(dt,26.) if driving and not t.shaded and t.boost<=.0 else 0):
                effects._bit(rig.cargo.global_transform*Vector3(rng.randf_range(-.8,.8),rng.randf_range(.3,1.7),rng.randf_range(-.9,.9)),
                    d.frame.basis.z*d.v*.8,rng.randf_range(.06,.13),Color("bdeeff"),2,.7,12.,d.frame.origin.y+.02)
    if t.kind=="piano":
        for i in bales.size():bales[i].visible=not t.hay[i].hit
    if t.kind=="fuse" and driving:_smoulder(dt)
    if ring and t.kind=="fish":_fish(dt if driving else .0)
    elif ring:
        # Straw on a dirt road is hard to see, so the next bale is ringed.
        var spot:=t.next_spot()
        ring.visible=not spot.is_empty()
        if ring.visible:ring.transform=d.route.frame(spot.s,spot.x).translated_local(Vector3.UP*.1)
        if shower:_spray()
    flag.visible=t.tries>0 and not t.rush and t.best_s>d.route.start+12.
    if flag.visible:
        flag.transform=d.route.frame(t.best_s,d.route.width(t.best_s)-.25)
        flag.rotate_object_local(Vector3.UP,sin(clock*3.)*.12)
    if hero:
        hero_time+=dt
        # Out of the cab in one hop.
        var u:=clampf(hero_time/.42,0.,1.)
        hero.transform=hero_home
        hero.position=(d.frame*Vector3(signf((d.frame.affine_inverse()*hero_home.origin).x)*rig.width*.36,.55,rig.front*.3)).lerp(hero_home.origin,u)+Vector3.UP*sin(u*PI)*.75
        var land:=clampf((hero_time-.42)/.3,0.,1.)
        var dip:=sin(land*PI)*(1.-land)*.34
        hero.scale=Vector3(1.+dip*.5,1.-dip,1.+dip*.5)
        (shadow.material_override as ShaderMaterial).set_shader_parameter("strength",.49*smoothstep(.64,1.,u))
        hero.advance(dt)
        if loose and hero.position.distance_to(loose[-1].p)<9.:
            focus=focus.lerp(hero.position.lerp(loose[-1].p,.5)+Vector3.UP*.9,1.-exp(-4.*dt))

func _tank() -> Vector3:
    return rig.cargo.global_transform*(rig.cargo_center+Vector3.UP*1.1) if is_instance_valid(rig.cargo) else d.frame.origin

func _fish(dt:=.0) -> void:
    ring.visible=not t.leap.is_empty()
    if not ring.visible:return
    var u:float=clampf(t.leap.t/Twist.FLIGHT,0.,1.)
    var s:=lerpf(t.leap.s0,t.leap.s,u)
    var x:=lerpf(t.leap.x0,t.leap.x,smoothstep(0.,.85,u))
    var close:=1.+(1.-u)*1.1
    # The target follows the bed, even when the hitch is several metres back.
    ring.transform=d.route.frame(s+tank_offset.z,t.leap.x-tank_offset.x).translated_local(Vector3.UP*.1).scaled_local(Vector3(close,1.,close))
    var fish:Node3D=rig.fish[t.leap.who]
    # Rig.pose restores the swimming pose before every draw. Ease out of
    # that slot and back into it only when the truck can make the catch.
    var swim:=fish.global_transform
    var flight:=d.route.frame(s,x)
    var spot:=flight*tank_offset+Vector3.UP*.68
    var launch:=1.-smoothstep(.0,.22,u)
    var projected:float=d.s+d.v*(Twist.FLIGHT-t.leap.t)
    var reach:=maxf(absf(d.x-t.leap.x)/Twist.CATCH.x,absf(projected-t.leap.s)/Twist.CATCH.y)
    var capture:=1. if t.leap.get("rim",false) else 1.-smoothstep(.85,1.25,reach)
    var dock:=launch+smoothstep(.74,1.,u)*capture
    spot=spot.lerp(swim.origin,dock)+Vector3.UP*2.3*4.*u*(1.-u)
    # Turn broadside on the way over. Seen from the chase camera the
    # orange flank reads against the buildings better than the tail.
    var side:=signf(t.leap.x0-t.leap.x)
    var yaw:=side*.94*sin(PI*u)
    var turn:=flight.basis*Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,lerpf(-1.1,1.2,u))*Basis(Vector3.BACK,sin(u*22.)*.4)
    var size:=(Vector3.ONE*1.9).lerp(swim.basis.get_scale(),dock)
    var pose:=turn.slerp(swim.basis.orthonormalized(),dock).scaled(size)
    fish.global_transform=Transform3D(pose,spot)
    wildlife.cycle(fish,u*5.)
    if dt<=.0 or u<.09 or u>.87:return
    # Water leaves the tail with a fraction of its forward momentum.
    var speed:float=(t.leap.s-t.leap.s0)/Twist.FLIGHT
    var velocity:=flight.basis.z*speed*.62+Vector3.UP*(1.-2.*u)*3.4
    var tail:=spot-pose.z*.24
    for n in effects.pulses(dt,22.):
        var spread:=flight.basis.x*sin(u*67.+n)*1.1
        effects._bit(tail,velocity+spread,.095,Color("b2eeff"),2,.31,10.)
    for n in effects.pulses(dt,6.):
        effects._bit(tail,velocity,.16,Color("fffbd2"),1,.28,7.)

func _eye(at:Transform3D) -> Node3D:
    var eye:=Node3D.new()
    _part("Head").add_child(eye)
    eye.transform=at
    for spec:Array in [[.088,Vector3.ZERO,Color("fff8e6")],[.05,Vector3(0.,0.,.052),Color("2a1a16")]]:
        var ball:=MeshInstance3D.new()
        var mesh:=SphereMesh.new()
        mesh.radius=spec[0]
        mesh.height=spec[0]*2.
        mesh.material=_flat(spec[2])
        ball.mesh=mesh
        ball.position=spec[1]
        eye.add_child(ball)
    eye.hide()
    return eye

func _waking(dt:float) -> void:
    var up:bool=t.left<=0
    awake=move_toward(awake,1.,dt*2.4) if up else 0.
    for i in eyes.size():eyes[i].visible=up or (Twist.FULL-t.left>i and (d.grace>0. or d.load_state.heat>.4))
    if not up:return
    var head:=_part("Head")
    var rest:Transform3D=head.get_meta("library_rest",head.transform)
    var u:=1.-pow(1.-awake,3.)*cos(awake*7.)
    head.transform=rest.translated(Vector3(0.,.24,.05)*u).rotated_local(Vector3.RIGHT,-.3*u)

func _goose(dt:float) -> void:
    goose.visible=t.goose>-INF
    if not goose.visible:return
    var gap:=d.s+d.tail-t.goose
    goose_x=lerpf(goose_x,d.x+sin(clock*3.1)*.35,1.-exp(-3.*dt))
    var way:=d.route.frame(t.goose-.7,goose_x)
    var angry:=clampf(1.4-gap/9.,.25,1.)
    var hop:=absf(sin(clock*(9.+5.*angry)))*.13
    goose.global_transform=way.translated_local(Vector3.UP*hop).scaled_local(Vector3.ONE*bulk)
    goose.rotate_object_local(Vector3.BACK,sin(clock*(9.+5.*angry))*.12)
    if t.fright>0.:goose.rotate_object_local(Vector3.RIGHT,-.35)
    goose_run+=dt*(4.+7.*angry)
    wildlife.walk(goose,goose_run)
    for side in ["Wing_L","Wing_R"]:
        var wing:=goose.find_child(side,true,false) as Node3D
        if not wing:continue
        if not wing.has_meta("fold"):wing.set_meta("fold",wing.transform)
        var out:=(-1. if side=="Wing_L" else 1.)*(1.05+.45*sin(clock*21.))*angry
        wing.transform=(wing.get_meta("fold") as Transform3D).rotated_local(Vector3.BACK,out)

## ---------------------------------------------------------------- after the last one

## The courier gets out to look at it.
func mourn() -> void:
    if is_instance_valid(hero):hero.free()
    if is_instance_valid(shadow):shadow.free()
    hero=Actor.make("courier",3)
    add_child(hero)
    var far:Vector3=loose[-1].p if loose else rig.cargo.global_position
    # Beyond the mess as the camera sees it, so neither hides the other.
    var spot:Vector3=d.frame.affine_inverse()*far
    var side:=1. if spot.x>0. else -1.
    var at:=d.frame*Vector3(side*(rig.width*.5+.75),0.,clampf(spot.z+2.7,-3.,d.nose))
    var deck:=_floor({"p":at,"s":d.s,"v":Vector3.ZERO})
    at.y-=deck.distance_to(at)/maxf(deck.normal.y,.1)
    var look:=(far-at).slide(Vector3.UP)
    if look.length()<.3:look=-d.frame.basis.z
    hero.global_transform=Transform3D(Basis.looking_at(look.normalized(),Vector3.UP,true),at)
    hero_home=hero.transform
    shadow=Contact.footprint(Vector2(1.26,.84),.0)
    add_child(shadow)
    shadow.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,deck.normal))*hero.global_basis,at+deck.normal*.016)
    hero_time=0.
    hero.mood="Gasp"
    hero.play(["drop","rage","kneel"].pick_random(),0.)
    focus=at.lerp(far,.5) if at.distance_to(far)<9. else at
    focus.y=d.frame.origin.y+(.9 if loose else 1.3)

func _refill() -> void:
    first_coin=0
    grabbed.clear()
    _tokens()

## Put every piece back. The mess stays where it fell.
func reset() -> void:
    if core:core.reset()
    if crew:rig.swing_crane(.0)
    for seat in seats:seat.reset()
    for market in markets:market.close()
    if pecking and is_instance_valid(rig.cargo):rig.Motion.pose(rig.cargo,rig.item,"Jaw",.0)
    if t.kind=="local" and d.job.cargo==336 and is_instance_valid(rig.cargo):
        for key in ["End_1","End_2"]:rig.Motion.pose(rig.cargo,rig.item,key,0.)
    if spirit:spirit.reset()
    burn=0.
    for b in loose:(b.patch as MeshInstance3D).free()
    loose.clear()
    var order:=homes.keys()
    order.reverse() # parents were taken last
    for node:Node3D in order:
        if not is_instance_valid(node):continue
        var home:Array=homes[node]
        node.reparent(home[0],false)
        node.transform=home[1]
        node.visible=home[2]
    homes.clear()
    while homes_fish:rig.fish.append(homes_fish.pop_back())
    if is_instance_valid(hero):hero.free()
    hero=null
    if is_instance_valid(shadow):shadow.free()
    shadow=null
    goose_run=0.
    _refill()
