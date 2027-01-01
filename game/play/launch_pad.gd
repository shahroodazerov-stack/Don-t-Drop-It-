## Assemble the flight hardware only for the final career delivery.
## The ordinary landmark and gallery keep their authored fairing and motion limits.
## All distances are metres in the local frame of number 1317.
extends RefCounted
const Contact:=preload("res://play/contact.gd")
const Yard:=preload("res://inspection/architecture.gd")
const Residents:=preload("res://inspection/people.gd")
const IGNITION:=6.25
const RETURN:=15.2
const HINGE:=Vector3(-4.793,33.2,-.487)
const BARE:=19.798
const CRADLE:=Vector3(0,1.474,0)
const RED:=Color("c44332")
const PALE:=Color("ffdca1")
const IRON:=Color("38445b")
const GOLD:=Color("f7aa29")
const BLUE:=Color("175380")
const WHITE:=Color("ecece5")
var base:Node3D
var stack:MeshInstance3D
var root:Vector3
var stage:MeshInstance3D
var cradle:Node3D
var arm:=Node3D.new()
var pulley:=Node3D.new()
var pin:=Node3D.new()
var cables:Array[Node3D]=[]
var collar:Node3D
var low_lamp:=OmniLight3D.new()
var watch:=Vector3(4.61,0,13.98)
var people:Residents
var pilot:Node3D
var display:=StandardMaterial3D.new()
var buttons:Array[StandardMaterial3D]=[]
var switch:MeshInstance3D
var _lit:=-1
var field:=Transform3D.IDENTITY
var connected:=false
var payload:=Vector3.ZERO
var focus:=Vector3.ZERO

func _slab(owner:Node3D,p:Vector3,s:Vector3,color:Color,title:="Section") -> MeshInstance3D:
    return Yard.slab(owner,title,p,s,color)

func _beam(owner:Node3D,a:Vector3,b:Vector3,edge:float,color:Color,title:="Strut") -> MeshInstance3D:
    var v:=b-a
    var node:=_slab(owner,(a+b)*.5,Vector3(edge,v.length(),edge),color,title)
    node.basis=Basis(Quaternion(Vector3.UP,v.normalized()))
    return node

func _ring(owner:Node3D,p:Vector3,wide:float,narrow:float,height:float,color:Color) -> MeshInstance3D:
    var node:=MeshInstance3D.new()
    var shape:=CylinderMesh.new()
    shape.top_radius=narrow
    shape.bottom_radius=wide
    shape.height=height
    shape.radial_segments=28
    shape.rings=1
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=color
    mat.roughness=.42
    shape.material=mat
    node.mesh=shape
    node.position=p
    owner.add_child(node)
    return node

## Remove the closed nose of the exhibit version. The retaining flange and
## reducer cover the cut. The source mesh is shared across the asset gallery.
func _open_socket() -> void:
    var source:=stack.mesh
    var frame:=ArrayMesh.new()
    for i in source.get_surface_count():
        var buf:=source.surface_get_arrays(i)
        var pos:PackedVector3Array=buf[Mesh.ARRAY_VERTEX]
        var src:PackedInt32Array=buf[Mesh.ARRAY_INDEX]
        var keep:=PackedInt32Array()
        for j in range(0,src.size(),3):
            var a:=src[j]
            var b:=src[j+1]
            var c:=src[j+2]
            if maxf(pos[a].y,maxf(pos[b].y,pos[c].y))<BARE+.017:
                keep.push_back(a)
                keep.push_back(b)
                keep.push_back(c)
        if keep.is_empty():continue
        buf[Mesh.ARRAY_INDEX]=keep
        frame.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buf)
        frame.surface_set_material(frame.get_surface_count()-1,source.surface_get_material(i))
    stack.mesh=frame
    _ring(stack,Vector3.UP*19.48,1.67,1.68,.73,RED)
    _ring(stack,Vector3.UP*20.25,1.66,1.09,.86,WHITE)
    _ring(stack,Vector3.UP*20.69,1.125,1.125,.248,BLUE)
    _ring(stack,Vector3.UP*20.818,1.122,1.122,.064,PALE)
    _ring(stack,Vector3.UP*20.859,.889,.889,.025,IRON)

func install(site:Node3D,db,client:int) -> void:
    base=site
    stack=site.find_child("LaunchStack",true,false) as MeshInstance3D
    root=stack.position
    _open_socket()
    people=Residents.new(db)
    pilot=people.person(client)
    _lookout()
    _crane()
    # The boom waits clear of the delivery lane until the truck has stopped.
    collar.hide()
    _hoist(Vector3(.0,8.66,10.936),.0,1.)

func _lookout() -> void:
    var shelter:=Node3D.new()
    base.add_child(shelter)
    shelter.position=watch
    _slab(shelter,Vector3(0,-.25,0),Vector3(3.9,.57,3.18),IRON)
    _slab(shelter,Vector3(0,.075,0),Vector3(3.92,.14,3.2),GOLD)
    _slab(shelter,Vector3(0,.141,0),Vector3(3.86,.045,3.17),Color("677d88"))
    for z:float in [-1.49,1.49]:
        for y in [.5,1.1]:
            _slab(shelter,Vector3(0,y,z),Vector3(3.67,.058,.058),GOLD)
        for x in [-1.809,0.,1.809]:
            _slab(shelter,Vector3(x,.616,z),Vector3(.065,1.09,.065),GOLD)
    if pilot:
        shelter.add_child(pilot)
        pilot.position=Vector3(0,.164,0)
        pilot.rotation.y=1.817
        var sole:=Contact.footprint(Vector2(.86,.66),.69)
        sole.position=Vector3(.05,.169,.0)
        shelter.add_child(sole)
    # Countdown console, red mushroom switch, two guarded toggles and a lamp.
    var desk:=Vector3(-.03,.165,-.883)
    _slab(shelter,desk+Vector3.UP*.386,Vector3(.905,.77,.41),BLUE)
    _slab(shelter,desk+Vector3.UP*.805,Vector3(1.12,.153,.591),IRON)
    _console(shelter,desk)
    for x in [-.32,-.158,.004]:
        var lamp:=_slab(shelter,desk+Vector3(x,.904,.199),Vector3(.108,.067,.091),IRON,"Ready")
        buttons.append(lamp.mesh.material)
    _ring(shelter,desk+Vector3(.34,.893,.062),.143,.143,.037,IRON)
    switch=_ring(shelter,desk+Vector3(.34,.938,.062),.112,.108,.089,RED)
    _signal(.0)
    shelter.add_child(low_lamp)
    low_lamp.position=Vector3(1.67,2.69,-1.14)
    low_lamp.omni_range=6.52
    low_lamp.light_energy=3.3
    low_lamp.light_color=Color("ffdea4")

## Two tiny frames on the console. A rocket during countdown, a message
## from orbit when it makes it. One opaque draw, even on the close-up.
func _console(shelter:Node3D,desk:Vector3) -> void:
    var art:=[["....W....","...WWW...","...WRW...","...WWW...","..WWWWW..","..WRWRW..","..W.G.W..","....G....","....R...."],
        [".RR...RR.","RRRR.RRRR","RWWRRRRRR","RWRRRRRRR","RRRRRRRRR",".RRRRRRR.","..RRRRR..","...RRR...","....R...."]]
    var colors:={"R":Color("ff525c"),"W":Color("fffaec"),"G":Color("ffce44")}
    var image:=Image.create(46,13,false,Image.FORMAT_RGB8)
    image.fill(Color("103943"))
    for frame in 2:
        for y in 9:
            for x in 9:
                var c:String=art[frame][y][x]
                if c!=".":image.set_pixel(frame*23+7+x,y+2,colors[c])
        for point:Vector2i in [Vector2i(3,4),Vector2i(19,8)]:
            point.x+=23*frame
            for k in range(-1,2):
                image.set_pixel(point.x+k,point.y,Color("8af1da"))
                image.set_pixel(point.x,point.y+k,Color("8af1da"))
        image.set_pixel(23*frame+4,10,GOLD)
        image.set_pixel(23*frame+17,2,PALE)
    display.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    display.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    display.albedo_texture=ImageTexture.create_from_image(image)
    display.uv1_scale=Vector3(.5,1.,1.)
    var panel:=_slab(shelter,desk+Vector3(-.116,1.124,-.123),Vector3(.761,.481,.081),IRON,"Receiver")
    panel.basis=Basis(Vector3.UP,.766)*Basis(Vector3.RIGHT,-.213)
    var face:=MeshInstance3D.new()
    var glass:=QuadMesh.new()
    glass.size=Vector2(.688,.389)
    glass.material=display
    face.mesh=glass
    face.position.z=.043
    face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    panel.add_child(face)

func _signal(time:float) -> void:
    var count:=clampi(floori(time-IGNITION)+4,0,4)
    if count==_lit:return
    _lit=count
    for i in buttons.size():
        var mat:=buttons[i]
        mat.emission_enabled=i<count
        mat.emission=Color("54ffbe") if count==4 else GOLD
        mat.albedo_color=mat.emission if i<count else Color("445869")
    switch.position.y=1.074 if count==4 else 1.103
    display.uv1_offset=Vector3(.5 if count==4 else .0,.0,.0)

func _crane() -> void:
    var frame:=Node3D.new()
    frame.name="TransferCrane"
    base.add_child(frame)
    for dx in [-.75,.75]:
        for dz in [-.75,.75]:
            _slab(frame,Vector3(HINGE.x+dx,28.93,HINGE.z+dz),Vector3(.183,8.18,.183),RED)
            for i in 3:
                var a:=Vector3(HINGE.x+dx,25.+i*2.597,HINGE.z+dz)
                var b:=a+Vector3(-dx*2.,2.597,0) if dx==dz else a+Vector3(0,2.597,-dz*2.)
                _beam(frame,a,b,.093,PALE)
    _ring(frame,HINGE-Vector3.UP*.29,1.3,1.3,.522,IRON)
    frame.add_child(arm)
    arm.position=HINGE
    _slab(arm,Vector3(0,.182,-1.87),Vector3(1.355,.69,3.67),IRON)
    _slab(arm,Vector3(0,.34,-3.94),Vector3(1.45,1.86,1.81),GOLD)
    for k in [-.4,.4]:
        for y in [.0,1.02]:
            _slab(arm,Vector3(k,y,6.85),Vector3(.159,.159,14.05),RED)
        for i in 14:
            var off:=float(i%2)*1.02
            _beam(arm,Vector3(k,off,i),Vector3(k,1.02-off,i+1),.104,PALE)
    _slab(arm,Vector3(0,1.281,0),Vector3(.226,4.82,.226),GOLD)
    for z in [-3.2,3.6,9.1,13.76]:
        _beam(arm,Vector3(0,3.62,0),Vector3(0,.98,z),.076,IRON)
    arm.add_child(pulley)
    _slab(pulley,Vector3(0,-.171,0),Vector3(1.2,.46,.766),GOLD)
    for k in [-.4,.4]:
        cables.append(_slab(pulley,Vector3.ZERO,Vector3(.065,1.,.065),IRON,"Rope"))
    pulley.add_child(pin)
    _slab(pin,Vector3.ZERO,Vector3(1.154,.354,.61),GOLD)
    for k in [-.4,0.,.4]:
        _slab(pin,Vector3(k,.0,.0),Vector3(.15,.36,.64),IRON).rotation.z=.42
    for k in [-1.,1.]:
        cables.append(_slab(base,Vector3.ZERO,Vector3(.067,1.,.067),RED,"Sling"))
    collar=Node3D.new()
    base.add_child(collar)
    _ring(collar,Vector3.ZERO,1.088,1.088,.189,GOLD)

func arm_stage(item:Node3D) -> void:
    if connected:return
    connected=true
    stage=item.find_child("Hull",true,false) as MeshInstance3D
    cradle=item.find_child("Cradle",true,false) as Node3D
    field=base.global_transform.affine_inverse()*stage.global_transform
    seek(.0)

func _hoist(grab:Vector3,clear:float,approach:float) -> void:
    var v:=grab-HINGE
    var turn:=atan2(v.x,v.z)
    # Park diagonally. Swinging the jib completely away would put the
    # counterweight back inside the flight path of the side boosters.
    arm.rotation.y=lerpf(turn,-.52,clear)
    pulley.position.z=lerpf(Vector2(v.x,v.z).length(),2.84,clear)
    var length:=lerpf(maxf(.47,-v.y-1.99),.7,maxf(approach,clear))
    pin.position.y=-length
    for k in 2:
        cables[k].position=Vector3(k*.8-.4,-length*.5,0)
        cables[k].scale.y=length
    for k in 2:
        var a:=base.to_local(pin.global_position)
        var b:=grab+collar.basis.x*(k*2.-1.)
        var line:=cables[k+2]
        line.visible=collar.visible
        if line.visible:
            line.position=(a+b)*.5
            line.basis=Basis(Quaternion(Vector3.UP,(a-b).normalized())).scaled_local(Vector3(1.,a.distance_to(b),1.))

static func altitude(time:float) -> float:
    var u:=clampf(time-IGNITION,.0,11.)
    return u*u*(1.046+.149*u)

func seek(time:float) -> void:
    if not connected:return
    var lift:=smoothstep(.45,2.94,time)
    var swing:=smoothstep(2.534,3.84,time)
    var lock:=smoothstep(3.85,4.38,time)
    var clear:=smoothstep(4.87,6.42,time)
    var rise:=altitude(time)
    stack.position=root+Vector3.UP*rise
    stack.visible=time<RETURN+.45
    var seat:=root.y+20.849+2.732
    var pos:=field*CRADLE
    pos.y=lerpf(pos.y,seat+1.36,lift)-1.36*lock+rise
    pos.x=lerpf(pos.x,0.,swing)
    pos.z=lerpf(pos.z,0.,swing)
    var swivel:=smoothstep(.98,2.254,time)
    var vertical:=Basis(Vector3.RIGHT,-PI*.5)
    var rot:=field.basis.slerp(vertical,swivel)
    var g:=Transform3D(rot,pos-rot*CRADLE)
    payload=pos
    stage.visible=stack.visible
    stage.global_transform=base.global_transform*g
    cradle.visible=time<.45
    collar.visible=time<4.468 and time>=.24
    collar.transform=Transform3D(rot*Basis(Vector3.RIGHT,PI*.5),pos+rot.z*1.26)
    _hoist(collar.position,clear,1.-smoothstep(.0,.28,time))
    _signal(time)
    if pilot:
        people.gesture(pilot,time*.472)
        pilot.rotation.y=lerp_angle(-2.89,1.497,smoothstep(RETURN-.99,RETURN+.21,time))
    var flare:=smoothstep(IGNITION,IGNITION+.48,time)*(1.-smoothstep(IGNITION+1.,IGNITION+2.9,time))
    low_lamp.light_energy=2.35+4.48*flare
    focus=base.to_global(payload)
