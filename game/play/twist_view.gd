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
const GRAVITY := 13.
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
var homes_fish:Array[Node3D]=[]
var goose:Node3D
var goose_x:=0.
var goose_run:=0.
var cloud:Node3D
var shade:Node3D
var ring:Node3D
var bales:Array[Node3D]=[]
var flag:Node3D
var hero:Node3D
var eyes:Array[Node3D]=[] ## Maple opens one, then the other
var awake:=0. ## and then lifts her head
var focus:=Vector3.ZERO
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
    match t.kind:
        "eggs":
            goose=wildlife.animal(1029)
            add_child(goose)
            goose.scale=Vector3.ONE*1.25
            goose.hide()
        "bear":
            for lid:Transform3D in [Transform3D(Basis(Vector3.UP,.42),Vector3(.309,.078,.45)),Transform3D(Basis(Vector3.UP,-.12),Vector3(-.036,.145,.525))]:
                eyes.append(_eye(lid))
        "ice":
            cloud=_cloud()
            shade=_disc(1.,Color(.13,.13,.27,.46))
            shade.scale=Vector3(Twist.SHADE.x*1.25,1.,Twist.SHADE.y*1.1)
        "fish":
            ring=_ring(.78,.12,Color("ffe04d"))
            ring.hide()
        "piano":
            ring=_ring(1.05,.1,Color("ffe04d"))
            for bale in t.hay:
                var model:=d.route.db.instance(262)
                add_child(model)
                model.transform=d.route.frame(bale.s,bale.x)
                bales.append(model)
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

func _cloud() -> Node3D:
    var puff:=Node3D.new()
    add_child(puff)
    var mat:=_flat(Color("fdfbff"))
    mat.emission_enabled=true
    mat.emission=Color("b9c6e6")
    mat.emission_energy_multiplier=.35
    for spot:Vector4 in [Vector4(0.,0.,0.,1.25),Vector4(1.1,-.15,.3,.9),Vector4(-1.15,-.2,-.2,.95),Vector4(.45,.45,-.5,.85),Vector4(-.4,.35,.7,.8),Vector4(.2,-.2,1.5,.75),Vector4(-.2,-.2,-1.5,.7)]:
        var ball:=MeshInstance3D.new()
        var mesh:=SphereMesh.new()
        mesh.radius=spot.w
        mesh.height=spot.w*1.5
        mesh.radial_segments=20
        mesh.rings=10
        mesh.material=mat
        ball.mesh=mesh
        ball.position=Vector3(spot.x,spot.y,spot.z)
        ball.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        puff.add_child(ball)
    return puff

func _sound(key:StringName,db:=-5.,pitch:=1.) -> void:
    if mixer:mixer.play(key,db,pitch)

## ---------------------------------------------------------------- losing things

func event(key:String,data) -> void:
    match key:
        "lose","failure":
            var gone:int=Twist.FULL if key=="failure" else data[0]
            _lose(gone)
        "leap":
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
        "goose":_sound(&"growl",-6.,1.7)
        "shoo":_sound(&"gust",-6.,1.4)
        "peck":
            _sound(&"growl",-3.,1.9)
            _sound(&"snap",-4.)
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
            for i in range(1,gone+1):
                _throw(_part("Tray_%d"%(Twist.FULL+1-i)),out*2.2+back+Vector3.UP*2.4,_tumble(out,4.),"egg")
            _sound(&"splinter",-6.)
        "piano":
            if gone>=Twist.FULL:
                _throw(rig.cargo,out*3.2+Vector3.UP*2.2,_tumble(out,2.1),"piano")
                _chord()
            else:
                _sound(&"twang",-1.,.8+.3*gone)
                _sound(&"ping%d"%(gone+1),-3.,.7)
        "bear":
            _sound(&"growl",-1.+gone,1.15-.12*gone)
        "ice":
            _sound(&"slosh%d"%(gone+1),-3.)
            effects.fling(rig.cargo.global_position+Vector3.UP,true,20)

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
    var scale0:=node.global_basis.get_scale().x
    var pose:=node.global_transform
    var middle:=pose*box.get_center()
    var half:=box.size*.5*scale0
    if stuff in ["icing","couple"]:half*=.94
    loose.append({"node":node,"p":middle,"b":pose.basis.orthonormalized(),"scale":pose.basis.get_scale(),
        "center":box.get_center(),"half":half,"v":d.frame.basis.z*d.v*.86+kick,"w":spin,
        "s":d.s,"stuff":stuff,"still":0.,"age":0.,"hit":false})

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

func _floor(b:Dictionary) -> float:
    var route:=d.route
    var spot:Vector3=b.p
    for i in 2:
        b.s=clampf(b.s+(spot-route.at(b.s)).dot(route.tangent(b.s)),1.,route.total-1.)
    var x:=(spot-route.at(b.s)).dot((route.at(b.s,1.)-route.at(b.s)).normalized())
    if absf(x)<route.width(b.s):return route.height(b.s,x)
    # Nothing rolls out of the picture: the verge pushes it back.
    var aside:Vector3=(route.at(b.s,1.)-route.at(b.s)).normalized()*signf(x)
    var off:float=(b.v as Vector3).dot(aside)
    if off>0.:b.v-=aside*off*1.35
    var land:=earth.elevation(spot)
    return land if land>-90. else route.at(b.s).y

## A box on rough ground: gravity, eight corners, bounce and friction.
func _bounce(b:Dictionary,dt:float) -> void:
    b.age+=dt
    if b.still>.35:return
    var half:Vector3=b.half
    var level:=_floor(b)
    b.v.y-=GRAVITY*dt
    b.p+=b.v*dt
    var w:Vector3=b.w
    if w.length()>.001:b.b=(Basis(w.normalized(),w.length()*dt)*(b.b as Basis)).orthonormalized()
    var inertia:=(half.length_squared())*.62
    var soft:bool=b.stuff in ["icing","egg"]
    var deep:=0.
    var hardest:=0.
    for i in 8:
        var arm:Vector3=b.b*(half*Vector3(1. if i&1 else -1.,1. if i&2 else -1.,1. if i&4 else -1.))
        var under:float=level-(b.p.y+arm.y)
        if under<=0.:continue
        deep=maxf(deep,under)
        var speed:Vector3=b.v+(b.w as Vector3).cross(arm)
        if speed.y>=0.:continue
        hardest=maxf(hardest,-speed.y)
        var lever:=arm.cross(Vector3.UP)
        var hit:=-speed.y*(1.+(.12 if soft else .34) if speed.y< -1.2 else 1.)/(1.+lever.length_squared()/inertia)*.5
        var flat:=Vector3(speed.x,0.,speed.z)
        var grip:=flat.limit_length(hit*(.75 if soft else .55))
        var push:=Vector3.UP*hit-grip
        b.v+=push
        b.w+=arm.cross(push)/inertia
    b.p.y+=deep
    if deep>0.:
        b.w*=exp(-2.2*dt)
        if hardest>2.4:_land(b,hardest,level)
        if b.v.length()<.45 and b.w.length()<.7:b.still+=dt
        else:b.still=0.
    var basis0:=(b.b as Basis)*Basis.from_scale(b.scale)
    (b.node as Node3D).global_transform=Transform3D(basis0,b.p-basis0*b.center)

func _land(b:Dictionary,speed:float,level:float) -> void:
    var spot:=Vector3(b.p.x,level,b.p.z)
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
        "couple","fish":
            if not b.hit:_sound(&"splat" if b.stuff=="fish" else &"clack",-8.,1.3)
    if hues:
        var many:=int(clampf(speed*2.6,5.,24.))
        for i in many:
            var a:=rng.randf()*TAU
            effects._bit(spot+Vector3.UP*.08,Vector3(cos(a),0.,sin(a))*rng.randf_range(.8,speed*.6)+Vector3.UP*rng.randf_range(1.,speed*.7)+b.v*.3,
                rng.randf_range(.05,.15),hues[rng.randi()%hues.size()],2,rng.randf_range(.5,1.1),12.,level+.02)
        if mess.size()<40:
            var blot:=_disc(rng.randf_range(.16,.34)*(1.+speed*.05),hues[rng.randi()%hues.size()],.02)
            var way:=d.route.frame(b.s,0.)
            blot.transform=Transform3D(way.basis*Basis(Vector3.UP,rng.randf()*TAU)*Basis.from_scale(Vector3(1.,1.,rng.randf_range(1.1,1.9))),spot+Vector3.UP*.012)
            mess.append(blot)
        if not b.hit or speed>4.5:_sound(&"splat",-6.,rng.randf_range(.85,1.15))
    b.hit=true

## ---------------------------------------------------------------- every tick

func step(dt:float) -> void:
    for b in loose:_bounce(b,dt)

## Once per drawn frame.
func draw(dt:float,driving:bool) -> void:
    clock+=dt
    for b in loose:
        if b.stuff=="fish" and b.age<9.:
            # It is not happy about this.
            if b.still>.3 and fmod(b.age,.7)<dt:
                b.still=0.
                b.v=Vector3(rng.randf_range(-.6,.6),2.1,rng.randf_range(-.6,.6))
                b.w=Vector3(rng.randf_range(-4.,4.),rng.randf_range(-3.,3.),rng.randf_range(-6.,6.))
        elif b.stuff=="couple":
            for doll in rig.toppers:
                if not is_instance_valid(doll):continue
                doll.mood="Gasp"
                doll.play("worry",.1,1.6)
    if goose:_goose(dt)
    if eyes and is_instance_valid(rig.cargo):_waking(dt)
    if cloud:
        var over:=d.route.frame(t.cloud.x,t.cloud.y)
        shade.transform=over.translated_local(Vector3.UP*.03)*Transform3D(Basis.from_scale(shade.scale))
        cloud.position=over.origin+Vector3.UP*(5.9+.15*sin(clock*1.3))
        cloud.basis=over.basis
        var size:=1.-.62*t.melt
        if is_instance_valid(rig.cargo):
            rig.cargo.scale=Vector3(lerpf(1.12,1.,size),size,lerpf(1.12,1.,size))
            if driving and not t.shaded and rng.randf()<dt*26.:
                effects._bit(rig.cargo.global_transform*Vector3(rng.randf_range(-.8,.8),rng.randf_range(.3,1.7),rng.randf_range(-.9,.9)),
                    d.frame.basis.z*d.v*.8,rng.randf_range(.06,.13),Color("bdeeff"),2,.7,12.,d.frame.origin.y+.02)
    for i in bales.size():bales[i].visible=not t.hay[i].hit
    if ring and t.kind=="fish":_fish()
    elif ring:
        # Straw on a dirt road is hard to see, so the next bale is ringed.
        ring.visible=false
        for bale in t.hay:
            if bale.hit or bale.s<d.s+d.nose:continue
            ring.visible=true
            ring.transform=d.route.frame(bale.s,bale.x).translated_local(Vector3.UP*.1)
            break
    flag.visible=t.tries>0 and t.best_s>d.route.start+12.
    if flag.visible:
        flag.transform=d.route.frame(t.best_s,d.route.width(t.best_s)-.25)
        flag.rotate_object_local(Vector3.UP,sin(clock*3.)*.12)
    if hero:
        hero.advance(dt)
        if loose and hero.position.distance_to(loose[-1].p)<9.:
            focus=focus.lerp(hero.position.lerp(loose[-1].p,.5)+Vector3.UP*.9,1.-exp(-4.*dt))

func _tank() -> Vector3:
    return rig.cargo.global_transform*(rig.cargo_center+Vector3.UP*1.1) if is_instance_valid(rig.cargo) else d.frame.origin

func _fish() -> void:
    ring.visible=not t.leap.is_empty()
    if not ring.visible:return
    var u:float=clampf(t.leap.t/Twist.FLIGHT,0.,1.)
    var land:=d.route.frame(t.leap.s+rig.cargo_home.origin.z,t.leap.x)
    var from:=d.route.frame(t.leap.s0+rig.cargo_home.origin.z,t.leap.x0)
    var close:=1.+(1.-u)*1.1
    # The ring travels with the shadow and closes as the fish comes down.
    ring.transform=d.route.frame(lerpf(t.leap.s0,t.leap.s,u)+rig.cargo_home.origin.z,t.leap.x).translated_local(Vector3.UP*.1).scaled_local(Vector3(close,1.,close))
    var fish:Node3D=rig.fish[t.leap.who]
    var spot:=d.route.at(lerpf(t.leap.s0,t.leap.s,u)+rig.cargo_home.origin.z,lerpf(t.leap.x0,t.leap.x,smoothstep(0.,.85,u)))
    spot.y=lerpf(from.origin.y,land.origin.y,u)+1.9+3.6*4.*u*(1.-u)*.62
    fish.global_transform=Transform3D(land.basis*Basis(Vector3.RIGHT,lerpf(-1.1,1.2,u))*Basis(Vector3.BACK,sin(u*22.)*.4)*Basis.from_scale(Vector3.ONE*1.9),spot)
    wildlife.cycle(fish,u*5.)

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
    goose.global_transform=way.translated_local(Vector3.UP*hop).scaled_local(Vector3.ONE*1.25)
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
    hero=Actor.make("courier",3)
    add_child(hero)
    var far:Vector3=loose[-1].p if loose else rig.cargo.global_position
    # Beyond the mess as the camera sees it, so neither hides the other.
    var spot:Vector3=d.frame.affine_inverse()*far
    var side:=1. if spot.x>0. else -1.
    var at:=d.frame*Vector3(side*(rig.width*.5+.75),0.,clampf(spot.z+1.9,-3.,d.nose))
    var look:=(far-at).slide(Vector3.UP)
    if look.length()<.3:look=-d.frame.basis.z
    hero.global_transform=Transform3D(Basis.looking_at(look.normalized(),Vector3.UP,true),at)
    hero.mood="Gasp"
    hero.play("drop",0.)
    focus=at.lerp(far,.5) if at.distance_to(far)<9. else at
    focus.y=d.frame.origin.y+(.9 if loose else 1.3)

## Put every piece back. The mess stays where it fell.
func reset() -> void:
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
    goose_run=0.
