## Three farm cats. Lend the same fur, bell and neckerchief to the milk
## stands, their ride back and the warm patch by the garage door.
extends Node3D
const Milk:=preload("res://play/milk.gd")
const Tin:=preload("res://play/tin.gd")
const Animals:=preload("res://inspection/animals.gd")
const Motion:=preload("res://inspection/motion.gd")
const Contact:=preload("res://play/contact.gd")
const COAT:=[Color("e5812b"),Color("999da3"),Color("303146")]
const STRIPE:=[Color("9d3919"),Color("43445c"),Color("181428")]
const CREAM:=Color("fff5cd")
const YOLK:=Color("ffb831")
const Y:=Vector3.UP
var cats:Dictionary[int,Node3D]={}
var feet:Dictionary[int,MeshInstance3D]={}
var life:Animals
var wag:=[0.,0.,0.]
var last:=-1
var since:=0.

static func make(animals:Animals,n:int)->Node3D:
    var cat:=animals.animal(1059)
    cat.name=Milk.NAMES[n]
    if n:
        var maps:={}
        for part:MeshInstance3D in cat.find_children("*","MeshInstance3D",true,false):
            for i in part.mesh.get_surface_count():
                var paint:=part.mesh.surface_get_material(i) as BaseMaterial3D
                if not paint or not paint.albedo_texture:continue
                var tex:=paint.albedo_texture
                if not maps.has(tex):
                    var dye:=ShaderMaterial.new()
                    dye.shader=preload("res://play/tabby.gdshader")
                    dye.set_shader_parameter("cloth",tex)
                    dye.set_shader_parameter("felt",preload("res://materials/felt_shade.png"))
                    dye.set_shader_parameter("wool",COAT[n])
                    dye.set_shader_parameter("stripe",STRIPE[n])
                    maps[tex]=dye
                part.set_surface_override_material(i,maps[tex])
    var g:=Tin.new()
    var fabric:Color=Milk.CLOTH[n]
    g.rod(Vector3(.0,.324,.054),Vector3(.0,.398,.093),.183,fabric,9,.167)
    if n==0:
        # Red kerchief with a wee knot.
        g.bulb(Vector3(.088,.351,.216),.059,fabric)
        g.rod(Vector3(.114,.36,.218),Vector3(.163,.247,.23),.042,fabric,5,.063)
    elif n==1:
        for i in 3:
            var center:=Vector3(.088*(i-1),.356,.22-.016*abs(i-1))
            g.bulb(center,.023,CREAM)
    else:
        for s:float in [-1.,1.]:
            g.rod(Vector3(.0,.339,.241),Vector3(.121*s,.33,.234),.024,fabric,6,.073)
    g.bulb(Vector3(.0,.3,.23),.039,YOLK)
    g.fit(cat,"Neckerchief")
    return cat

func welcome(db,mask:int)->void:
    if not life:life=Animals.new(db)
    for i in 3:
        if not (mask & (1<<i)) or cats.has(i):continue
        var p:=make(life,i)
        add_child(p)
        cats[i]=p
        var shadow:=Contact.footprint(Vector2(1.124,.874),.884)
        add_child(shadow)
        feet[i]=shadow

func scratch(i:int)->void:
    if not cats.has(i):return
    wag[i]=1.01
    since=.0
    last=i

func show_cats(barn,dt:float)->void:
    var t:float=barn.day
    var at:Vector3=barn.vehicle.transform*Vector3(-.699,.0,barn.rear-.61)
    var eye:Vector3=barn.eye
    if barn.on_apron:
        # A long trailer moves the camera a long way from the front wheel.
        # Pick a patch of ground in the clear gap between the two trays.
        var view:Rect2=barn.garage_window
        var area:Vector2=barn.get_viewport().get_visible_rect().size
        var ray:=Basis.looking_at(barn.target-eye)
        var slope:=tan(deg_to_rad(barn.aperture*.5))
        var aim:=Vector3((view.get_center().x*2.-1.)*area.aspect()*slope,(1.-2.*view.end.y)*slope,-1.)
        var line:=ray*aim
        at=eye-line*(eye.y/line.y)
    var towards:=Vector3(eye.x-at.x,0.,eye.z-at.z).normalized()
    var right:=Y.cross(towards)
    var focus:int=last if since<3. else -1
    since+=dt
    var slot:=.5*float(1-cats.size())
    for n:int in cats:
        var p:=cats[n]
        var offset:=slot*.771
        slot+=1.
        var spot:=at+right*offset+towards*(.112 if n==1 else .0)
        spot.y=.019
        var time:=t*1.77+.97*n
        wag[n]=maxf(.0,wag[n]-dt)
        var x:=1.01-float(wag[n])
        var purr:=1.-smoothstep(.47,1.01,x)
        var lift:=maxf(.0,1.-pow((x-.281)*5.,2.))*(.283 if n!=1 else .529)
        var stretch:=1.+.022*sin(time*1.91)+purr*(.224*sin(16.7*x-1.278)-.066)
        var narrow:=sqrt(1./stretch)
        var turn:=sin(time*.37)*11.
        if focus>=0 and focus!=n:
            turn=31.*signf(focus-n)
        var yaw:=atan2(towards.x,towards.z)-.37*offset+.146*sin(.53*time)
        var angles:=Basis(Y,yaw)*Basis(Vector3.BACK,sin(time)*.032+purr*.197*sin(18.*x))
        p.transform=Transform3D(angles.scaled_local(Vector3(narrow,stretch,narrow)*[1.272,1.168,1.332][n]),spot+Y*lift)
        feet[n].position=spot
        feet[n].scale=Vector3.ONE*(1.+lift*.672)
        life.cycle(p,fposmod(time*.37,1.))
        Motion.pose(p,life.record(p),"Head",turn+purr*8.*sin(18.*x))
        life.blink(p,maxf(1.-absf(fposmod(time,5.71)-2.)*7.8,purr*.962))
