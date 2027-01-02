## Small amounts of explicit motion help show speed even when the terrain
## fills the screen. A pool is shared by all tyre wakes, loose bits and prizes.
extends Node3D
const Drive := preload("res://play/drive.gd")
const Rig := preload("res://play/rig.gd")
const Camera := preload("res://play/camera.gd")
const Course := preload("res://play/course.gd")
const CLOUD := preload("res://play/puffs.gdshader")
const RAIN := preload("res://play/rain.gdshader")
const DRIFT := preload("res://play/drift.gdshader")
const INK := ["ff7850","ffd447","68efff","ee356d","4dd477","d89bff","fffed5"]
const DUST := ["f4c08c","dcad84","e6af78","ffe5b0"]
var rng := RandomNumberGenerator.new()
var drive:Drive
var rig:Rig
var camera:Camera
var pool:MultiMesh
var drops:MultiMeshInstance3D
var drizzle:ShaderMaterial
var drift:ShaderMaterial
var blown:=Vector3.ZERO
## What the wind carries in each district: petals, leaves, sand, blossom.
const AIR:=[["fff0f4","ffc861"],["d98a35","b9502c"],["ffb3c7","fff6ea"],["ffffff","dcebff"],["f0c07c","cf7f4b"],["f3b13f","d8643c"],["f2d39a","a9c26a"]]
var active:Array[Dictionary]=[]
var clock:=.0
var wheels := []
var cooldown := .0
var skid := .0
var level := 1
var fireworks := 0
var under := .0
var last_flash := -1.
var ink := Color.WHITE
var wet := false
var snow := false
var days := true
## Rubber left on the road, oldest overwritten first.
const MARKS:=360
var marks:MultiMesh
var mark_at:=0
var prints:Array[Transform3D]=[]

func _cloud(limit:int,shader:Shader,custom:=false) -> MultiMeshInstance3D:
    var batch:=MultiMeshInstance3D.new()
    var mat:=ShaderMaterial.new()
    mat.shader=shader
    batch.material_override=mat
    var mesh:=MultiMesh.new()
    mesh.transform_format=MultiMesh.TRANSFORM_3D
    mesh.use_colors=true
    mesh.use_custom_data=true
    mesh.mesh=QuadMesh.new()
    mesh.instance_count=limit
    mesh.visible_instance_count=limit if custom else 0
    batch.multimesh=mesh
    batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    batch.custom_aabb=AABB(Vector3.ONE*-1500.,Vector3.ONE*3000.)
    add_child(batch)
    return batch

func install(d:Drive,vehicle:Rig,cam:Camera,q:int) -> void:
    name="Wake"
    drive=d
    rig=vehicle
    camera=cam
    rng.seed=int(drive.job.seed)+41414
    pool=_cloud(int([156,320,470][q]),CLOUD).multimesh
    level=q
    wet=drive.job.rain
    snow=drive.job.frost
    days=not drive.job.night
    if snow or wet:
        drops=_cloud(int([410,1100,1760][q]),RAIN,true)
        drizzle=drops.material_override
        drizzle.set_shader_parameter("snow",snow)
    else:
        drops=_cloud(int([130,340,520][q]),DRIFT,true)
        drift=drops.material_override
        drift.set_shader_parameter("glow",0. if days else 1.)
        for n in 2:drift.set_shader_parameter(["first","second"][n],Color(AIR[int(drive.job.zone)][n]) if days else Color(["ffe08a","d9ff8f"][n]))
    var mm:=drops.multimesh
    for i in mm.instance_count:
        mm.set_instance_transform(i,Transform3D.IDENTITY)
        mm.set_instance_color(i,Color.WHITE)
        mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()*TAU))
    var strip:=MultiMeshInstance3D.new()
    var ink0:=StandardMaterial3D.new()
    ink0.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ink0.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    ink0.vertex_color_use_as_albedo=true
    var quad:=PlaneMesh.new()
    quad.material=ink0
    marks=MultiMesh.new()
    marks.transform_format=MultiMesh.TRANSFORM_3D
    marks.use_colors=true
    marks.mesh=quad
    marks.instance_count=MARKS
    marks.visible_instance_count=0
    strip.multimesh=marks
    strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    strip.custom_aabb=AABB(Vector3.ONE*-1500.,Vector3.ONE*3000.)
    add_child(strip)
    for wheel in rig.wheel_groups:
        if not wheel.steered and (not wheel.tow or rig.trailer):
            wheels.append(wheel)
    if wheels.is_empty(): wheels.assign(rig.wheel_groups)

func reset() -> void:
    mark_at=0
    prints.clear()
    if marks:marks.visible_instance_count=0
    if pool: pool.visible_instance_count=0
    active.clear()
    skid=.0
    cooldown=.0

func _bit(p:Vector3,v:Vector3,size:float,dye:Color,shape:int,life:float,g:=9.8,deck:=-INF) -> void:
    if active.size()>=pool.instance_count: return
    if not days and shape!=1: dye=dye.darkened(.32)
    active.append({"p":p,"v":v,"size":size,"dye":dye,"kind":shape,"life":life,"t":.0,
        "a":rng.randf()*TAU,"spin":rng.randf_range(-5.,5.),"g":g,"deck":deck})

func fling(origin:Vector3,water:=false,count:=22) -> void:
    var dye:=Color("9bdeff",.87) if water else Color("965f3a")
    for n in count:
        var v:=Vector3(rng.randf_range(-3.3,3.3),rng.randf_range(1.6,5.8),rng.randf_range(-2.,2.))
        _bit(origin,v,rng.randf_range(.034,.123),dye.lightened(rng.randf()*.41),2,rng.randf_range(.5,1.3),12.8,drive.frame.origin.y+.03)

## A ring of dust squeezed out from under something heavy.
func thud(origin:Vector3,force:float,count:=14) -> void:
    var hue:=Color("fffaff") if snow else (Color("c8edff") if wet else Color(DUST[1]))
    hue.a=.9
    for n in count:
        var a:=TAU*(n+rng.randf()*.6)/count
        var out:=Vector3(cos(a),0.,sin(a))
        _bit(origin+out*.7+Vector3.UP*.16,out*rng.randf_range(2.,4.6)*force+Vector3.UP*rng.randf_range(.2,.9),rng.randf_range(.6,1.2)*(.5+.5*force),hue,0,rng.randf_range(.4,.75),-.4)

## A pair of adjoining marks follows each wheel's actual ground contacts.
## A change in yaw or a powerslide must follow the rubber, not the bonnet.
func _skid() -> void:
    var d:=drive
    if d.airborne or d.lift>.09:
        prints.clear()
        return
    var hard:=d.skidding or d.braking and d.longitudinal< -4.6 and d.v>3. or absf(d.lateral)>7.4 or absf(d.drift)>.09
    var shade:=Color(.93,.95,1.,.5) if snow else (Color(.3,.19,.12,.43) if d.surface==&"gravel" or d.offroad else Color(.1,.09,.1,.55))
    for i in wheels.size():
        var wheel:Dictionary=wheels[i]
        var patch:=wheel.contact as MeshInstance3D
        var point:=patch.global_transform
        point.origin+=point.basis.y*.007
        if i==prints.size():
            prints.append(point)
            continue
        var start:=prints[i]
        var path:=point.origin-start.origin
        var span:=path.length()
        if hard and span<.22:continue
        prints[i]=point
        # Do not join two laps, an instant retry or either side of a jump.
        if not hard or span>6.5:continue
        var width:=clampf(float(wheel.radius)*.26,.061,.18)
        var count:=ceili(span/.72)
        var a:=start.origin
        for n in count:
            var t:=float(n+1)/count
            var b:=start.origin+path*t
            var normal:=start.basis.y.lerp(point.basis.y,t)
            _stroke(a,b,normal,width,shade)
            a=b

func _stroke(a:Vector3,b:Vector3,up:Vector3,width:float,shade:Color) -> void:
    var tangent:=(b-a).normalized()
    var side:=up.cross(tangent).normalized()
    if side.length_squared()<.9:return
    var axes:=Basis(side*width,tangent.cross(side),tangent*(.5*a.distance_to(b)+.009))
    marks.set_instance_transform(mark_at,Transform3D(axes,(a+b)*.5))
    marks.set_instance_color(mark_at,shade)
    mark_at=(mark_at+1)%MARKS
    marks.visible_instance_count=maxi(marks.visible_instance_count,mark_at if mark_at else MARKS)

func spark(origin:Vector3,number:=13) -> void:
    for n in number:
        var f:=Vector3(cos(n*2.3999),rng.randf_range(-.47,1.85),sin(n*2.3999))
        var hue:=Color("ffc737") if n%2 else Color("ffffca")
        _bit(origin+.18*f,f*rng.randf_range(1.4,3.3)+rig.basis.z*drive.v*.41,rng.randf_range(.13,.28),hue,1,rng.randf_range(.24,.55),5.)

func celebrate(point:Vector3,force:=1.,count:=48) -> void:
    for n in count:
        var velocity := Vector3(rng.randf_range(-4.,4.),rng.randf_range(3.,7.),rng.randf_range(-2.,2.))*force
        var dye:=Color(INK[rng.randi()%INK.size()])
        # Start already spread along the flight, not as one lump.
        _bit(point+velocity*rng.randf()*.16,velocity,rng.randf_range(.06,.19),dye,3,rng.randf_range(1.17,2.9),7.45)
    spark(point,7)

## Crossings of an emission clock over this frame. Effects use the same
## time source, so a long frame does not swallow the next few sparks.
func pulses(dt:float,rate:float) -> int:
    return clampi(floori((clock+dt)*rate+.0001)-floori(clock*rate+.0001),0,12)

func _road_dust(age:float) -> void:
    var d := drive
    if d.airborne or absf(d.v)<1.2 or d.s+rig.front>=d.target or d.state!=Drive.RUNNING and not d.skidding: return
    var dirt := d.surface==&"gravel" or d.offroad
    # tire_slip is the available grip coefficient. Only a genuine slide,
    # hard stop or locked wheels should throw smoke on a dry paved road.
    var loose := d.skidding or (d.braking and d.longitudinal< -4.6 and absf(d.v)>4.) or absf(d.drift)>.07
    var wetness := wet or snow
    if not (dirt or loose or wetness or d.surface==&"ice"): return
    var behind:Vector3=-d.frame.basis.z*signf(d.v)
    var cross:=d.frame.basis.x
    var count:=minf(1.,absf(d.v)*.086)
    var power:float=clampf(.41+count*.23+(.38 if loose else .0),.1,1.)
    for wheel in wheels:
        if rng.randf()>.64+level*.15: continue
        var foot:Transform3D=wheel.contact.global_transform
        var p:=foot.origin+foot.basis.y*.052+behind*(.158+absf(d.v)*age)
        var v:=behind*rng.randf_range(.51,3.)+cross*signf(wheel.center.x)*rng.randf_range(-.16,.98)+Vector3.UP*rng.randf_range(.37,1.36)
        var hue:=Color(DUST[rng.randi()%4]) if dirt else Color("c9d2d3")
        if wetness: hue=Color("fffaff") if snow else Color("c8edff")
        hue.a=.9 if dirt or snow else .6
        _bit(p,v*.67,rng.randf_range(.3,.62)*power*(1.25 if loose else .8),hue.lightened(rng.randf()*.25),0,rng.randf_range(.34,.7),-.87)
        if rng.randf()<count*.64 and (dirt or wetness):
            var grit:=hue.lightened(.17) if wetness else Color("986042").lightened(rng.randf()*.39)
            var velocity:=v*2.+Vector3.UP*rng.randf()*.81
            _bit(p,velocity,rng.randf_range(.038,.106),grit,2,rng.randf_range(.24,.43),12.)

func tick(dt:float) -> void:
    var samples:=pulses(dt,22. if level==0 else 34.)
    for n in samples:_road_dust(dt*float(n)/samples)
    clock+=dt
    var exposure := 0. if drive.route.road(drive.s).id in Course.TUNNELS else 1.
    under=move_toward(under,exposure,dt*2.2)
    if drizzle:
        if drive.twist and drive.twist.kind=="flurry":
            var q:=drive.twist.errand
            # Each click of the clockwork lets it snow a little harder outside, too.
            var amount:=.06+.94*float(q.good)/q.due
            drops.multimesh.visible_instance_count=roundi(drops.multimesh.instance_count*amount)
        drizzle.set_shader_parameter("focus",camera.position)
        drizzle.set_shader_parameter("time",clock)
        drizzle.set_shader_parameter("intensity",under)
        drizzle.set_shader_parameter("gale",drive.wind*.23+1.3)
    if drift:
        drift.set_shader_parameter("focus",camera.position)
        drift.set_shader_parameter("time",clock)
        drift.set_shader_parameter("intensity",under)
        blown+=dt*(Vector3(-1.5-drive.wind*.23,-.45,.7) if days else Vector3(-.2,0.,.15))
        drift.set_shader_parameter("blown",blown)
    _skid()
    cooldown=maxf(.0,cooldown-dt)
    var length := active.size()
    var i := 0
    while i<length:
        var item:=active[i]
        item.t+=dt
        var u:=float(item.t)/float(item.life)
        if u>=1.:
            length-=1
            active[i]=active[length]
            active.pop_back()
            continue
        var kind:=int(item.kind)
        var p:Vector3=item.p
        var v:Vector3=item.v
        var angle:=float(item.a)+float(item.t)*float(item.spin)
        var previous:=v
        v.y-=float(item.g)*dt
        if kind==3:
            v.x+=dt*2.13*cos(angle)
            v.z+=dt*3.21*sin(angle)
            v.y=maxf(v.y,-2.1)
        p+=(previous+v)*(.5*dt)
        if p.y<float(item.deck) and v.y<0.:
            # Preserve the part of the frame spent travelling away from
            # the floor. Repeated small bounces settle on the surface.
            p.y=item.deck+minf(-v.y*dt,float(item.deck)-p.y)*.42
            v=Vector3(v.x*.62,-v.y*.42 if v.y<-.38 else .0,v.z*.62)
        item.p=p
        item.v=v
        var dye:Color=item.dye
        var size:=float(item.size)
        if kind==0:
            # Wool puffs out, then curls up to nothing.
            size*=(.3+1.1*sqrt(u))*(1.-pow(u,3.))
        elif kind==1:
            size*=.28+sin(PI*pow(u,.85))
        else:
            dye.a*=1.-smoothstep(.7,1.,u)
        var base:=Basis.IDENTITY.scaled(Vector3.ONE*size)
        if kind==3:
            base=Basis.from_euler(Vector3(angle*2.,angle*.27,angle))*Basis.from_scale(Vector3(.59,1.12,1.)*size)
        elif kind==2:
            base=camera.basis*base
        pool.set_instance_transform(i,Transform3D(base,p))
        pool.set_instance_color(i,dye)
        pool.set_instance_custom_data(i,Color(float(kind),angle,0.,0.))
        i+=1
    pool.visible_instance_count=length
