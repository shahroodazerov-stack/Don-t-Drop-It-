## Three milk stops in Buttercup. The same cat sits on the fence,
## jumps to the lid of a churn and stays with the load through handoff.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Animals:=preload("res://inspection/animals.gd")
const Motion:=preload("res://inspection/motion.gd")
const Milk:=preload("res://play/milk.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SIZE:=1.062
const STREAM:=.387
const LAUNCH:=.486
const TIME:=.711
const MOVES:=[4,6,5]
const Kittens:=preload("res://play/kittens.gd")
const CLOTH:=Milk.CLOTH
const YOLK:=Color("ffb831")
const CREAM:=Color("fff5cd")
const BLUE:=Color("147f9f")
const DARK:=Color("172c45")
const MILK:=Color(1.,.984,.89,.234)
const DROPS:=22
var guests:Array[Kitten]=[]
var life:Animals
var clock:=.0
var stopped:=.0
var escape:=.0

class Kitten:
    var spot:Dictionary
    var n:int
    var post:=Node3D.new()
    var cat:Node3D
    var dish:Node3D
    var pour:MultiMesh
    var lid:Node3D
    var sign:Node3D
    var hand:Node3D
    var flight:=Transform3D.IDENTITY
    var leaving:=false
    var fountain:=Vector3.INF
    var bail:=Transform3D.IDENTITY
    var side:=1.
    var rim:=Vector3.ZERO
    var rest:=Vector3.ZERO

func install(d,rig,animals:Animals,earth)->void:
    life=animals
    name="Dairy"
    for pit in d.twist.hay:
        if not pit.has("kitten"):continue
        var a:=Kitten.new()
        a.n=pit.kitten
        a.spot=pit
        a.side=signf(pit.x)
        a.lid=rig.cargo.find_child("Lid_0"+str(MOVES[a.n]),true,false)
        guests.append(a)
        var place:Transform3D=d.route.frame(pit.s+6.38,a.side*(d.route.width(pit.s+6.38)+1.317))
        var f:=place.basis.z
        f.y=.0
        f=f.normalized()
        place.basis=Basis(-f*a.side,Y,-f.cross(Y)*a.side)
        add_child(a.post)
        a.post.transform=place
        _platform(a,earth)
        _paws(a,d.route.frame(pit.s,pit.x))
        _spray(a)
        a.cat=Kittens.make(life,a.n)
        add_child(a.cat)
    update(d,.0)

func _platform(a:Kitten,earth)->void:
    var g:=Tin.new()
    var dye:Color=CLOTH[a.n]
    var stand:=Vector3(.0,1.396,.0)
    for x:float in [-.971,.971]:
        for z:float in [-.51,.51]:
            var post:=Vector3(x,.0,z)
            var y:float=earth.elevation(a.post.transform*post)-a.post.position.y
            g.block(post+Y*(.5*(y+1.03)),Vector3(.183,1.673-y,.183),Tin.WOOD)
            g.block(stand+post,Vector3(.242,.269,.242),dye)
        g.block(Vector3(x,1.071,.0),Vector3(.223,.184,1.548),Tin.BRASS)
    for i in 4:
        g.block(Vector3(.0,1.211,(i-1.5)*.367),Vector3(2.382,.151,.354),Color("d29a56"))
    g.block(Vector3(.0,.935,.592),Vector3(2.123,.448,.126),dye)
    for i in 8:
        g.block(Vector3((i-3.5)*.252,.943,.67),Vector3(.111,.419,.053),CREAM)
    a.rest=Vector3(-a.side*.369,1.302,-.109)
    var bowl:=Vector3(a.side*.384,1.288,.267)
    g.rod(bowl,bowl+Y*.173,.317,BLUE,16,.431)
    g.rod(bowl+Y*.169,bowl+Y*.226,.449,CREAM,16)
    g.rod(bowl+Y*.222,bowl+Y*.23,.399,DARK,16)
    var white:=Tin.new()
    white.rod(O,Y*.03,.404,MILK,18)
    a.dish=white.fit(a.post,"Cream",bowl+Y*.221)
    a.rim=a.post.transform*(bowl+Y*.248)
    # An old milk sign that swings on a sleeve over the back rail.
    var foot:=Vector3(.0,1.177,-.661)
    g.rod(foot,foot+Y*2.189,.106,Tin.WOOD)
    g.rod(foot+Y*2.064,foot+Y*2.201,.147,YOLK)
    g.fit(a.post,"MilkStand")
    var head:=Tin.new()
    head.rod(-Z*.084,Z*.084,.944,DARK,21)
    head.rod(Z*.085,Z*.142,.893,dye,21)
    head.rod(Z*.144,Z*.169,.777,CREAM,21)
    head.oval(Y*.006+Z*.171,Vector3(.497,.397,.062),DARK,13,6)
    for s:float in [-1.,1.]:
        var ear:=Vector3(.31*s,.204,.186)
        head.rod(ear,ear+Y*.351+X*.15*s,.186,DARK,5,.032)
        head.oval(Vector3(.207*s,.071,.241),Vector3(.098,.095,.047),YOLK)
        head.bulb(Vector3(.195*s,.082,.277),.048,DARK)
        for y:float in [-.028,.049]:
            var whisker:=Vector3(s*.31,y-.089,.232)
            head.rod(whisker,whisker+X*s*.355+Y*(y*1.073),.023,DARK,5)
    head.bulb(Vector3(.0,-.087,.244),.069,Tin.PINK)
    a.sign=head.fit(a.post,"Cat",foot+Y*1.854+Z*.177)

func _paws(a:Kitten,road:Transform3D)->void:
    var paint:=Tin.new()
    paint.pose=Transform3D(Basis(X,-PI*.5),Y*.044)
    paint.ring(O,.836,.137,.024,CREAM,21)
    for i in 3:
        var size:=.817-.149*i
        var center:=Vector3(.0,.064,-1.71-i*1.113)
        paint.pose=Transform3D(Basis(Y,(.113 if i%2 else -.136)),center)
        paint.oval(-Z*.08,Vector3(.299,.023,.201)*size,MILK,9,4)
        for j in 4:
            var toe:=X*(j-1.5)*.231+Z*(.319-.073*absf(j-1.5))
            paint.oval(toe,Vector3(.093,.025,.123)*size,MILK,6,4)
    var ink:=paint.fit(self,"Tracks")
    ink.transform=road
    ink.visibility_range_end=53.
    ink.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var bent:=Tin.new()
    bent.rod(O,Y*.216,.289,BLUE,9,.213)
    bent.rod(Y*.221,Y*.484,.188,CREAM,9,.106)
    bent.rod(Y*.484,Y*.691,.128,BLUE,9,.044)
    var cone:=bent.fit(self,"MilkCone")
    cone.transform=road
    a.hand=cone
    a.hand.visibility_range_end=61.

func _spray(a:Kitten)->void:
    var g:=Tin.new()
    g.oval(O,Vector3(1.,1.,1.62),MILK,7,4)
    a.pour=MultiMesh.new()
    a.pour.transform_format=MultiMesh.TRANSFORM_3D
    a.pour.mesh=g.mesh()
    a.pour.instance_count=DROPS
    a.pour.visible_instance_count=0
    var node:=MultiMeshInstance3D.new()
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.multimesh=a.pour
    add_child(node)

func _spurt(a:Kitten,time:float)->void:
    if time<.0 or time>STREAM+.21 or not a.fountain.is_finite():
        a.pour.visible_instance_count=0
        return
    a.pour.visible_instance_count=DROPS
    var d:=a.rim-a.fountain
    for i in DROPS:
        var phase:=float(i)/DROPS
        var u:=clampf((time-.173*phase)/STREAM,.0,1.)
        var h:=4.*u*(1.-u)
        var rise:=Vector3(.084*sin(i*2.341),1.117+.16*cos(i*6.753),.126*sin(i*3.471))
        var p:=a.fountain+d*u+rise*h
        var size:=(.153-.061*phase)*(1.+.137*cos(i*2.653)) if u>.0 and u<1. else .001
        var angle:=Basis.looking_at(d+4.*rise*(1.-2.*u),Y,true)
        a.pour.set_instance_transform(i,Transform3D(angle.scaled(Vector3.ONE*size),p))

func update(d,dt:float)->void:
    clock+=dt
    stopped=stopped+dt if d.state==d.ARRIVED else .0
    escape=escape+dt if d.state==d.FAILED else .0
    var game:Milk=d.twist.milk
    var spot:=game.next(d.twist)
    for a in guests:
        var approach:float=d.twist.spot_gap(a.spot)
        var fed:=game.times[a.n]>=.0
        var since:float=d.time-game.times[a.n]+stopped if fed else -.1
        a.post.visible=absf(approach)<71.
        a.cat.visible=fed or a.post.visible
        a.hand.visible=not a.spot.hit
        var waiting:bool=spot and spot.kitten==a.n
        var ready:bool=waiting and game.ready(d.twist,spot)
        var full:bool=waiting and game.loaded(d.twist)
        var beat:=clock*4.671+a.n*1.278
        if a.post.visible:
            a.sign.rotation.y=a.side*.758+.117*sin(.77*beat)
            a.sign.rotation.z=.077*sin(1.37*beat)
            var scale0:=1. if not ready else 1.134+.071*sin(beat*3.09)
            a.sign.scale=Vector3.ONE*scale0
            a.dish.visible=since>=STREAM
        if a.hand.visible and approach<38.:
            var rise:float=.5+.5*sin(beat*2.894)
            a.hand.scale=Vector3.ONE*1.09 if not ready else Vector3(1.07,1.+.631*rise,1.07)
            if full:a.hand.scale=Vector3(.81,.331,.81)
        if not fed:
            a.leaving=false
            a.fountain=Vector3.INF
        elif not a.fountain.is_finite():
            a.fountain=a.lid.global_position+Y*.116
        _spurt(a,since)
        if not a.cat.visible:continue
        if escape>.0 and fed:
            if escape<=dt:a.bail=a.cat.global_transform
            # Leave the truck in one long bound before the churns tumble.
            var leap:=minf(1.,escape/.722)
            var away:Vector3=d.route.frame(d.s,.0).basis.x*(9.6 if a.n%2 else -9.6)
            a.cat.global_transform=a.bail.translated(away*leap+Y*leap*(14.-9.*leap))
            a.cat.visible=leap<1.
        else:
            _ride(a,since,beat)

func _ride(a:Kitten,since:float,beat:float)->void:
    var leap:=clampf((since-LAUNCH)/TIME,.0,1.)
    var lapped:=smoothstep(STREAM-.197,LAUNCH,since)
    var post:=a.post.global_transform
    var lift:=.13*pow(maxf(.0,sin(beat)),5.) if since<.0 else .0
    var home:=post.translated_local(a.rest+Y*lift)
    var facing:=a.side*lerpf(.814,1.054,lapped)
    home=home.rotated_local(Y,facing).rotated_local(X,lapped*.514)
    var pose:=home
    var tall:=1.-lapped*.319
    var turn:=a.side*(9.+9.*sin(beat))
    if leap>.0:
        # Aim a little way along the tangent. Correct the remaining distance
        # against the actual moving lid each frame, including over a jump.
        var seat:=a.lid.global_transform.orthonormalized()
        seat=seat.translated_local(Y*.109)
        var yaw:=PI+(.236 if a.n==0 else -.253 if a.n==1 else .0)
        if stopped>.0:
            var camera:=get_viewport().get_camera_3d()
            if camera:
                var look:=seat.basis.inverse()*(camera.global_position-seat.origin)
                var progress:=smoothstep(.261+a.n*.24,.87+a.n*.24,stopped)
                yaw=lerp_angle(yaw,atan2(look.x,look.z),progress)
                seat.origin+=Y*.14*sin(progress*PI)
        var fixed:=seat.rotated_local(Y,yaw)
        if not a.leaving:
            a.leaving=true
            a.flight=home
        var belly:=4.*leap*(1.-leap)
        var advance:=clampf((seat.origin-a.flight.origin).dot(seat.basis.z),-1.94,6.42)
        var cushion:=maxf(.0,since-LAUNCH-TIME)
        pose=a.flight.interpolate_with(fixed,smoothstep(.0,1.,leap))
        pose.origin=a.flight.origin.lerp(fixed.origin,leap)+Y*1.796*belly+seat.basis.z*(advance*.171*belly)
        pose=pose.rotated_local(X,.266*belly*(2.*leap-1.))
        var squeeze:=sin(26.*cushion)*exp(-9.61*cushion)*.194
        tall=lerpf(.681,1.,smoothstep(.0,.174,leap))-.216*belly-squeeze
        turn=lerpf(.0,19.*sin(beat*.503),leap)
    var wide:=sqrt(1./tall)
    a.cat.global_transform=pose.scaled_local(Vector3(wide,tall,wide)*SIZE)
    life.cycle(a.cat,fposmod(clock*.869+a.n*.241,1.))
    Motion.pose(a.cat,life.record(a.cat),"Head",turn)
    life.blink(a.cat,maxf(.0,1.-absf(fposmod(clock+a.n*.713,3.17)-1.76)*13.))
