## Live home screen. World pins use the same measured marks as the room.
## The service lift and the truck are separate so a preview never edits a save.
extends Node3D
const Assets := preload("res://play/assets.gd")
const Rig := preload("res://play/rig.gd")
const Depot := preload("res://play/depot.gd")
const Profile := preload("res://play/profile.gd")
const Rooms := preload("res://inspection/rooms.gd")
const Motion := preload("res://inspection/motion.gd")
const Weather := preload("res://play/weather.gd")
const Camera := preload("res://play/camera.gd")
const Yard := preload("res://play/yard.gd")
const Service := preload("res://play/service.gd")
const Contact := preload("res://play/contact.gd")
const Actor := preload("res://play/actor.gd")
## The courier's round of the garage: clip, seconds, face.
const CHORES:=[["wave",2.1,"Grin"],["polish",4.8,"Happy"],["stretch",3.4,"Blink"],["tap",4.8,"Basis"],["polish",3.6,"Basis"],["floss",3.6,"Cheer"],["idle",4.,"Smile"]]
const HOME:=0
const WORK:=1
const BOARD:=2
const FLEET:=3
const BOOK:=4
const TICKET:=5
const TICKET_FOV:=40.2
const TITLE:=6
const ICONS:={
    "road":Vector3(0,3.09,-4.53),"work":Vector3(-4.612,2.21,-.57),
    "board":Vector3(4.014,2.973,-3.934),"fleet":Vector3(.07,1.65,.02),
    "studio":Vector3(3.92,1.856,1.347)}
var profile:Profile
var depot:Depot
var db:Assets
var camera:=Camera.new()
var sky:=Weather.new()
var yard:Yard
var door:=.0
var footfall:MeshInstance3D
var room:Node3D
var clock:Node3D
var shells:Rooms
var lift:Node3D
var vehicle:Rig
var contact:Contact
var trinket:Node3D
var hero:Actor
var chore:=-1
var chore_left:=.0
var service:=Service.new()
var dragging:=false
var model:Node3D
var mode:=HOME
var target:=Vector3.ZERO
var eye:=Vector3.ZERO
var distance:=1.
var aperture:=39.
var yaw:=.0
var pitch:=.0
var day:=.0
var last_tick:=-15.
var power:=.0
var appear:=.0
var preview:Dictionary={}
var cargo:=0
var front:=.0
var side:=.0
var height:=.0
var rear:=.0
var size_hint:=Vector3.ZERO
var preview_center:=Vector3.ZERO
## Each menu supplies a clear slot in normalised screen coordinates.
## Use a provisional frame until the first page draw.
var on_apron:=false
var garage_window:=Rect2(.33,.27,.34,.56)
var bench_window:=Rect2(.20,.15,.52,.45)
var ticket_window:=Rect2(.46,.20,.51,.61)
var tune:=.0
var arrival:=.0
const Swallow:=preload("res://play/swallow.gd")
var nell:Swallow
const Kittens:=preload("res://play/kittens.gd")
var cats:Kittens
var old_podium:=-1
var snap:=true
var lights:=[]

func install(save:Profile,opening:=false) -> bool:
    name="ButtercupMotors"
    profile=save
    depot=save.depot
    db=depot.db
    add_child(sky)
    sky.install(0,false,false,profile.prefs.graphics,true)
    shells=Rooms.new(db)
    shells.layouts.barn.erase("Pickup")
    room=shells.assemble("barn",true)
    if not room: return false
    add_child(room)
    clock=Rooms.item(room,"Clock")
    model=Rooms.item(room,"Barn")
    lift=db.instance(438)
    room.add_child(lift)
    lift.rotation.y=PI
    lift.hide()
    _dress()
    _lighting()
    add_child(service)
    add_child(camera)
    camera.current=true
    display_prize()
    hero=Actor.make("courier",3)
    add_child(hero)
    footfall=Contact.footprint(Vector2(1.1,.62),.4)
    add_child(footfall)
    if opening:
        # The box art is the first job, even if a returning player has a
        # different truck in the shop. Keep their paint on the Bluebell.
        var truck:=Depot.Factory.duplicate()
        if save.build.truck==1:truck.paint=save.build.paint
        if not rebuild(truck,210):return false
        vehicle.handmade=true
        var turn:=Basis(Vector3.UP,.71)
        for i in vehicle.toppers.size():
            var doll:=vehicle.toppers[i]
            doll.position=turn*Vector3(-.165 if i==0 else .165,0.,0.)
            doll.basis=turn.scaled(Vector3.ONE*.34)
        nell=Swallow.new()
        add_child(nell)
        nell.assemble()
        for part:MeshInstance3D in nell.find_children("*","MeshInstance3D",true,false):
            part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        nell.hide()
        goto(TITLE,true)
    else:
        if not rebuild(profile.build):return false
        goto(HOME,true)
    tick(.0)
    return true

func _put(id:int,p:Vector3,turn:=.0,factor:=1.) -> Node3D:
    var item:=db.instance(id)
    if not item: return null
    item.transform=Transform3D(Basis(Vector3.UP,turn).scaled(Vector3.ONE*factor),p)
    room.add_child(item)
    return item

func _dress() -> void:
    _put(481,Vector3(-4.55,1.001,2.313),1.13,1.21)
    _put(477,Vector3(-5.316,2.311,-1.235),.87,.72)
    _put(465,Vector3(2.731,.003,-3.237),.93,1.11)
    _put(415,Vector3(5.98*.581,.001,-2.981),.331,1.387)
    _put(481,Vector3(5.27,.002,-2.908),.67,1.323)
    _put(465,Vector3(4.68,.002,-2.919),.9,.84)
    _put(465,Vector3(-4.931,.002,3.63),.51,1.23)
    _put(481,Vector3(-4.179,.0,3.451),.21,1.33)
    _put(477,Vector3(-3.922,2.622,-4.007),.179,1.)
    _put(465,Vector3(2.522,.002,3.852),.627,.95)
    _put(415,Vector3(3.487,.003,3.693),-.98,1.039)
    for label in ["LampEast","LampWest"]:
        var lamp:=Rooms.item(room,label)
        var bulb:=lamp.find_child("Filament",true,false) as Light3D
        if bulb:
            bulb.light_energy*=.55
            lights.append(bulb)
    var cal:=Rooms.item(room,"Cal")
    Rooms.mark_day(cal,db.assets[483],int(Time.get_date_dict_from_system().day))

func _light(pos:Vector3,energy:float,radius:float,hue:Color) -> void:
    var bulb:=OmniLight3D.new()
    bulb.position=pos
    bulb.light_color=hue
    bulb.omni_range=radius
    bulb.omni_attenuation=1.56
    bulb.light_energy=energy
    bulb.light_specular=.39
    add_child(bulb)

func _lighting() -> void:
    _light(Vector3(0.,2.3,-4.),.53,8.,Color("fff1bb"))
    _light(Vector3(-2.48,3.38,3.48),.41,6.,Color("ffd093"))
    _light(Vector3(4.1,2.91,-2.76),.25,3.9,Color("ffd884"))
    sky.env.fog_density=.0046
    sky.env.ambient_light_energy=.713
    sky.env.adjustment_saturation=1.147
    sky.env.adjustment_contrast=1.057
    sky.env.tonemap_exposure=.951
    _light(Vector3(.21,3.96,1.07),.71,7.16,Color("ffeabc"))
    _light(Vector3(2.68,2.41,4.45),.34,5.61,Color("fff2cf"))
    _light(Vector3(-3.136,2.09,-.91),.44,3.3,Color("ffde9d"))

func display_prize() -> void:
    if profile.podium==old_podium: return
    old_podium=profile.podium
    if is_instance_valid(trinket): trinket.free()
    if not profile.podium: return
    var record:Dictionary=db.assets[profile.podium]
    var factor:=clampf(.57/float(record.size.max()),.1,4.9)
    var center:=Vector3(.0,record.minimum[1],.0)*factor
    trinket=_put(profile.podium,Vector3(3.93,.914,2.112)-center,-.613,factor)

func rebuild(pack:Dictionary,load_id:=0) -> bool:
    var parts:=pack.duplicate()
    var truck:=int(parts.truck)
    if not load_id:
        if truck!=1:
            parts.trailer=0
            parts.plaque=0
            parts.top=0
            parts.charm=0
        if truck==1 and parts.trailer: parts.rim=0
        if truck==140 or not depot.shop.can_swap(truck,int(parts.rim)):parts.rim=0
    if mode!=TITLE and preview==parts and cargo==load_id and is_instance_valid(vehicle): return true
    var test:=Rig.new()
    add_child(test)
    if not test.build(depot,parts,load_id,false):
        test.free()
        return false
    service.reset()
    if is_instance_valid(contact): contact.free()
    if is_instance_valid(vehicle): vehicle.free()
    vehicle=test
    preview=parts
    cargo=load_id
    front=vehicle.front
    rear=vehicle.rear
    side=vehicle.width
    height=vehicle.height
    _measure_preview()
    contact=Contact.new()
    add_child(contact)
    contact.install(vehicle)
    appear=0.
    yaw=0.
    pitch=0.
    distance=1.
    _pose()
    return true

func goto(place:int,immediate:=false) -> void:
    service.reset()
    if mode==TITLE and place!=TITLE:
        if nell:nell.hide()
        hero.turn=Vector2.ZERO
        chore_left=.0
    mode=place
    if mode==HOME and profile.litter():
        if not cats:
            cats=Kittens.new()
            add_child(cats)
        cats.welcome(db,profile.litter())
    if cats:cats.visible=mode==HOME
    if mode==TITLE:
        _doors(1.)
    elif not yard:
        # The meadow costs a village of models. The closed barn shields it
        # on the title screen, so build it only on a trip to the garage.
        yard=Yard.new()
        add_child(yard)
        yard.install(db,sky)
    if immediate:snap=true
    yaw=.0
    pitch=.0
    distance=1.
    tune=.0
    arrival=.0
    if immediate: power=_desired()
    for key in ["Trolley","Oiler","Battery","Tray","Unit"]:
        Rooms.item(room,key).visible=mode not in [WORK,FLEET,TICKET]
    _pose()

## The catalogue size excludes bolt-on roofs and custom work decks.
## Include their actual bounds once per rebuild, before the player can
## rotate the preview or remove a wheel for inspection.
func _measure_preview() -> void:
    var box:=AABB(Vector3(-side*.5,0.,rear),Vector3(side,height,front-rear))
    var local:=vehicle.global_transform.affine_inverse()
    for piece:MeshInstance3D in vehicle.find_children("*","MeshInstance3D",true,false):
        if not piece.mesh or not piece.is_visible_in_tree():continue
        box=box.merge((local*piece.global_transform)*piece.get_aabb())
    # Leave room for the hovercraft's upward motion at idle.
    if vehicle.vehicle_id==24:box.size.y+=.108
    size_hint=box.size
    preview_center=box.get_center()

func _large_rig() -> bool:
    return bool(preview.trailer) or size_hint.z>6.3 or size_hint.y>3.48 or size_hint.x>3.65

func _desired() -> float:
    if mode!=WORK or _large_rig(): return .0
    if preview.truck in [2,15,20,21,24]: return .0
    return 1.

func orbit(pan:Vector2,zoom:float) -> void:
    if mode not in [WORK,FLEET,TICKET]: return
    yaw=wrapf(yaw-pan.x,-PI,PI)
    pitch=clampf(pitch+pan.y,-.196,.369)
    distance=clampf(distance*exp(zoom),.67,1.41)

## Keep the cake clear of the lettering and the driver clear of the lower
## edge in both tablet and phone landscape. Pan the shot on very wide screens.
func _cover() -> void:
    var aspect:=get_viewport().get_visible_rect().size.aspect()
    var ratio:=clampf(aspect,1.3,2.4)
    var breath:=sin(day*.47)*.133*float(profile.prefs.shake)
    vehicle.rotation.y=2.29+breath*.16
    vehicle.position=Vector3(1.52,.008,.61)
    contact.place()
    var extra:=maxf(0.,ratio-1.78)
    target=Vector3(-.78-extra*1.14,1.22,-.09)
    eye=Vector3(.75+breath,2.45+breath*.37,8.02)
    aperture=rad_to_deg(2.*atan(tan(deg_to_rad(21.))*maxf(1.,1.78/ratio)))

## Fit the fully assembled rig between the on-screen controls. Each
## edge of the preview gives a plane in truck coordinates. Opposing
## planes determine how close the lens can get and where to centre it.
func _preview_fit(aspect:float,axes:Basis,camera_axes:Basis,slot:Rect2) -> Vector3:
    var slope:=tan(deg_to_rad(aperture)*.5)
    var a:=(slot.position.x*2.-1.)*aspect*slope
    var b:=(slot.end.x*2.-1.)*aspect*slope
    var c:=(1.-slot.end.y*2.)*slope
    var d:=(1.-slot.position.y*2.)*slope
    var view:=axes.transposed()*camera_axes
    var half:=size_hint*.5
    var left:=(view.x+view.z*a).abs().dot(half)
    var right:=(view.x+view.z*b).abs().dot(half)
    var lower:=(view.y+view.z*c).abs().dot(half)
    var upper:=(view.y+view.z*d).abs().dot(half)
    if mode==HOME:
        var driver:=_standing()+Vector3.UP*1.05-preview_center
        var reach:=Vector3(.59,1.05,.43)
        var edge:=view.x+view.z*a
        left=maxf(left,edge.abs().dot(reach)-driver.dot(edge))
        edge=view.x+view.z*b
        right=maxf(right,edge.abs().dot(reach)+driver.dot(edge))
    var minimum:=maxf(6.15,size_hint.length()*.98+1.1)
    var depth:=maxf(minimum,maxf((left+right)/(b-a),(lower+upper)/(d-c)))*distance
    var x:=(right-left-depth*(a+b))*.5
    var y:=(upper-lower-depth*(c+d))*.5
    return Vector3(x,y,depth)

func _inspection(center:Vector3,axes:Basis,aspect:float,huge:float) -> void:
    var slot:=bench_window
    var angle:=.126
    var elevation:=.151 if on_apron else .174+huge*.065
    var lens:=41.4
    match mode:
        FLEET:
            angle=.055
            elevation=.143 if on_apron else .207
            lens=42.6
        TICKET:
            angle=.08 if on_apron else -.127
            elevation=.112 if on_apron else .207+huge*.065
            lens=TICKET_FOV
            slot=ticket_window
        HOME:
            angle=.072
            elevation=.205
            lens=43.86+huge*3.2
            slot=garage_window
    elevation=maxf(.106 if mode in [WORK,FLEET] else .015,elevation+pitch)
    aperture=_field(lens,aspect)
    var back:=Vector3(sin(angle)*cos(elevation),sin(elevation),cos(angle)*cos(elevation))
    var right:=Vector3(back.z,0.,-back.x).normalized()
    var up:=back.cross(right)
    var fit:=_preview_fit(aspect,axes,Basis(right,up,back),slot)
    target=center+right*fit.x+up*fit.y
    eye=target+back*fit.z

func _field(degrees:float,aspect:float) -> float:
    return minf(74.,degrees*pow(1.49/aspect,.671)) if aspect<1.49 else degrees

func _pose() -> void:
    var oversized:=_large_rig()
    var outside:=oversized and mode in [WORK,FLEET,TICKET,HOME]
    if yard and on_apron!=outside:
        # Cut between bays. A pan would pass straight through the new truck.
        on_apron=outside
        yard.stage(outside)
        snap=true
        sky.env.fog_density=.0014 if outside else .0046
    if mode==TITLE:
        _cover()
        return
    var h:=.0 if oversized else .6775*smoothstep(.0,1.,power)
    var turn:=PI-.188
    match mode:
        WORK:turn=-1.105+yaw
        FLEET:turn=-1.051+yaw
        TICKET:turn=(-1.135 if outside else 2.1)+yaw
        HOME:
            if outside:turn=.453
    var axes:=Basis(Vector3.UP,turn)
    var offset:=Vector3(.0,.004+h,.0)
    if oversized:
        # Pivot the entire load over the parking lines, including its hitch.
        offset+=Yard.APRON-axes.z*preview_center.z
    vehicle.transform=Transform3D(axes,offset)
    lift.basis=axes
    lift.visible=power>.05 and not oversized
    if lift.visible:
        var travel:=maxf(-.441,h-.6775)
        Motion.pose(lift,db.assets[438],"Platform",travel)
        lift.position.y=minf(.00032,h-.2365)
    contact.place(.0,h)
    var aspect:=get_viewport().get_visible_rect().size.aspect()
    var huge:=clampf((front-rear-4.9)*.18,.0,1.)
    if outside or mode in [WORK,FLEET,TICKET]:
        _inspection(vehicle.transform*preview_center,axes,aspect,huge)
        return
    match mode:
        BOARD:
            eye=Vector3(3.552,2.14,-1.157)
            target=Vector3(3.995,2.027,-4.39)
            aperture=41.5
        BOOK:
            eye=Vector3(-1.554,2.4,2.192)
            target=Vector3(-4.906,1.18,-.126)
            aperture=42.
        _:
            var pulse:=sin(day*.371)*.026*float(profile.prefs.shake)
            var addback:=maxf(.0,(front-rear-4.83)*.449)
            eye=Vector3(.93+pulse*2.43,2.982+.51*huge+pulse,7.875+addback)
            target=Vector3(-.44+pulse,1.455+.22*huge,-.713)
            aperture=43.86+huge*3.2
            if cats and mode==HOME:
                target.y-=.355
                eye.z+=.782
    aperture=_field(aperture,aspect)

    if mode==HOME and profile.medals(0)>0:_home_fit(aspect)

func _standing() -> Vector3:
    return Vector3(-side*.5-.46,.0,front*.44 if on_apron else rear*.32)

## The back wall fixes our distance inside the barn. Fit the near tyre
## and the waving hand between the two trays by widening the lens and
## sliding sideways. A wide phone already has space for both.
func _home_fit(aspect:float) -> void:
    var a:=(garage_window.position.x*2.-1.)*aspect
    var b:=(garage_window.end.x*2.-1.)*aspect
    if a>=.0 or b<=.0:return
    var back:=(eye-target).normalized()
    var right:=Vector3(back.z,.0,-back.x).normalized()
    var tail:=vehicle.transform*Vector3(side*.5,.85,rear)-eye
    var driver:=vehicle.transform*_standing()+Vector3.UP*1.28-eye
    var x0:=tail.dot(right)-.04
    var x1:=driver.dot(right)+.66
    var z0:=-tail.dot(back)
    var z1:=-driver.dot(back)
    var slope:=maxf(tan(deg_to_rad(aperture)*.5),(x1-x0)/(b*z1-a*z0))
    var slide:=right*clampf(.0,x1-b*z1*slope,x0-a*z0*slope)
    eye+=slide
    target+=slide
    aperture=rad_to_deg(2.*atan(slope))

func tick(dt:float) -> void:
    day+=dt
    arrival+=dt
    appear+=dt
    tune=maxf(.0,tune-dt)
    if yard:
        yard.tick(day)
        if door>0. and mode!=TITLE:
            var duration:=.74*float(profile.prefs.shake)
            _doors(move_toward(door,.0,dt/duration) if duration>.0 else .0)
    sky.tick(day)
    power=move_toward(power,_desired(),dt*1.93) if profile.prefs.shake>0. else _desired()
    _pose()
    var dt_scale:=1.-exp(-dt*9.8)
    var aim:=target
    var from:=eye
    var angle:=aperture
    if not snap and profile.prefs.shake>0.:
        from=camera.position.lerp(eye,dt_scale)
        aim=camera.target.lerp(target,dt_scale)
        angle=lerpf(camera.fov,aperture,dt_scale)
    camera.set_shot(from,aim,angle)
    service.tick(dt,camera,dragging,profile.prefs.shake,_desired()==.0)
    snap=false
    _work(dt)
    if cats and cats.visible:cats.show_cats(self,dt)
    footfall.visible=hero.visible
    if hero.visible:footfall.position=hero.position+Vector3.UP*.013
    if day-last_tick>.035:
        last_tick=day
        if trinket: trinket.rotation.y=-.71+sin(day*.711)*.23
        Motion.pose(clock,db.assets[478],"Pendulum",sin(day*3.)*11.)
        var swing:=profile.prefs.shake as float
        for label in ["LampWest","LampEast"]:
            var item:=Rooms.item(room,label)
            if item:Motion.pose(item,db.assets[445],"Bell",swing*sin(day*.865+item.position.x)*2.)
        if mode!=TITLE:
            vehicle.roll(.0,.0,day,sin(appear*17.)*exp(-appear*7.)*.044)
            vehicle.pose(Vector2.ZERO,Vector2.ZERO,day,.0)

func _doors(closed:float) -> void:
    door=closed
    var travel:=smoothstep(.0,1.,door)*2.455
    Motion.pose(model,db.assets[390],"Slide_A",travel)
    Motion.pose(model,db.assets[390],"Slide_B",-travel)

## The courier's small jobs around the truck, one after another.
func _work(dt:float) -> void:
    if mode==TITLE:
        _welcome(dt)
        return
    if mode==TICKET and vehicle.toppers:vehicle.animate(dt,.0)
    hero.visible=mode==HOME
    if not hero.visible:return
    chore_left-=dt
    if chore_left<=0.:
        chore=(chore+1)%CHORES.size()
        var next:Array=CHORES[chore]
        hero.play(next[0],.25)
        hero.mood=next[2]
        chore_left=next[1]
    beside(dt)
    hero.advance(dt)

## A wave, a near miss and a sigh of relief. The three tiers follow at
## different times, just as they do on the road. The board stays on the bed.
## The first letter of the title is a perch. Nell loses her footing
## when the cake lurches and flaps until the top tier settles again.
func perch(at:Vector2,em:float)->void:
    if not nell or mode!=TITLE or not camera.is_inside_tree():return
    var motion:=float(profile.prefs.shake)
    var u:=fmod(day,8.)
    var startled:=smoothstep(1.35,1.61,u)*(1.-smoothstep(2.59,3.26,u))*motion
    var turn:=smoothstep(4.65,5.15,u)*(1.-smoothstep(6.56,6.91,u))*motion
    var lift:=1.34*startled+.18*turn
    var contact_point:=camera.project_position(at,3.8)
    var unit:=contact_point.distance_to(camera.project_position(at+Vector2(em,0.),3.8))
    nell.position=contact_point+camera.basis*Vector3(.54*startled+.19*turn,.779+lift,.0)*unit
    nell.basis=camera.basis*Basis(Vector3.UP,.49+.16*startled-.43*turn)*Basis(Vector3.BACK,-.064+.083*startled)
    nell.scale=Vector3.ONE*unit
    nell.pose(day*16.,startled*.81,.09,1.-startled,Vector2(-.27+.47*turn,.095*sin(day*3.)*motion),.34*startled)
    nell.show()

## The workshop sign has two brass hooks. After the last delivery in
## the set, Nell helps herself to the space between them.
func roost(at:Vector2,em:float,hovered:bool)->void:
    if mode!=HOME or not camera.is_inside_tree() or not profile.all_letters():return
    if not nell:
        nell=Swallow.new()
        add_child(nell)
        nell.assemble()
    if not nell.has_node("Rosette"):nell.rosette()
    var t:=fmod(day,7.)
    var motion:=float(profile.prefs.shake)
    var hop:=sin(PI*smoothstep(.0,.48,t-2.11))*motion
    var lean:=smoothstep(.91,1.57,t)*(1.-smoothstep(4.31,4.87,t))*motion
    var foot:=camera.project_position(at,3.8)
    var unit:=foot.distance_to(camera.project_position(at+Vector2.RIGHT*em,3.8))
    nell.position=foot+camera.basis.y*(.745+.43*hop)*unit
    nell.basis=camera.basis*Basis(Vector3.UP,-.26+lean*.63)*Basis(Vector3.BACK,-.076*lean)
    nell.scale=Vector3.ONE*unit
    nell.pose(day*9.,.36*hop,.0,1.-.49*hop,Vector2(-.29+lean*.62,-.28 if hovered else .09),.47 if hovered else .0)
    nell.show()

func _welcome(dt:float) -> void:
    var t:=fmod(day,8.)
    var amount:=minf(1.,float(profile.prefs.shake)*1.5)
    var wobble:=maxf(0.,t-1.52)
    var lean:=amount*(.18*sin(day*2.1)+.93*sin(wobble*5.8)*exp(-wobble*1.7))
    var late:=maxf(0.,wobble-.09)
    vehicle.whip=Vector2(amount*(.22*sin(day*2.1-.25)+1.3*sin(late*5.8)*exp(-late*1.7)),0.)
    vehicle.roll(.0,.0,day,.016*lean,.0,-.063*lean)
    vehicle.pose(Vector2(lean,.0),Vector2.ZERO,day,absf(lean))
    vehicle.animate(dt,absf(lean))
    var look:=smoothstep(1.52,1.77,t)*(1.-smoothstep(2.94,3.47,t))*amount
    hero.visible=true
    hero.position=vehicle.transform*Vector3(-1.61,0.,-.58)
    hero.rotation.y=-.16-look*1.05
    hero.turn=Vector2(-.59,-.49)*look
    hero.mood="Gasp" if look>.42 else ("Grin" if t<1.5 else ("Happy" if t<4. else "Smile"))
    hero.play("wave" if t<1.52 else ("gasp" if look>.32 else "idle"),.18)
    hero.advance(dt)

## By the tailgate, turned to the bodywork for the polishing and to you for the rest.
func beside(dt:float) -> void:
    var axes:=vehicle.basis
    var spot:=vehicle.transform*_standing()
    spot.y=.004
    var out:=camera.position-spot
    var goal:=atan2(axes.x.x,axes.x.z) if hero.player.assigned_animation=="polish" else atan2(out.x,out.z)
    hero.position=spot
    hero.rotation.y=lerp_angle(hero.rotation.y,goal,1.-exp(-6.*dt)) if dt>0. else goal

func point(tag:String) -> Vector3:
    return ICONS.get(tag,Vector3.ZERO)
