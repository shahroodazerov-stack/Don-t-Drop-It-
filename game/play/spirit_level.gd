## A sight glass at the back of a tanker, or clipped to the rack on
## smaller loads. The duck floats on the actual side-to-side wave.
extends "res://play/perch.gd"
const Glass:=preload("res://play/spirit_level.gdshader")
const TEAL:=Color("26748d")
const COOL:=Color("57d6e4")
const HOT:=Color("e87333")
const WINE:=Color("e25072")
const DROPS:={214:WINE,223:HOT,224:Color("d28d5a"),263:Color("d7f1f9"),307:WINE,308:HOT,309:TEAL,311:WINE}
var gauge:=ShaderMaterial.new()
var buoy:MeshInstance3D
var alarm:Array[MeshInstance3D]=[]

func seat()->Vector2:
    return Vector2(.0,.938)

func assemble()->void:
    name="SightGlass"
    var t:=Tin.new()
    t.block(Y*.32,Vector3(1.327,.649,.169),STEEL)
    t.block(Y*.32+Z*.099,Vector3(1.208,.576,.049),BLACK)
    for i in 2:
        var side:=1. if i else -1.
        var v:=X*.634*side+Z*.112
        t.rod(v,v+Y*.648,.066,RIM,9)
        for j in 4:
            var p:=X*.59*side+Y*(.146+j*.119)+Z*.172
            t.block(p,Vector3(.214 if j==3 else .135,.022,.036),Tin.WHITE if j!=3 else Tin.RED)
        t.bulb(v+Y*.626,.073,Tin.WOOD)
        var led:=Tin.new()
        led.bulb(O,.075,Color(1.,.278,.095,.01))
        alarm.append(led.fit(self,"Overflow",v+Z*.034+Y*.622))
    t.rod(Vector3(-.611,.61,.119),Vector3(.611,.61,.119),.034,RIM,8)
    t.rod(Vector3(-.629,.04,.129),Vector3(.629,.04,.129),.053,STEEL,9)
    t.fit(self,"Brass")
    t=Tin.new()
    for k in 32:
        var x:=-.61+1.22*k/32.
        var y:=-.61+1.22*(k+1)/32.
        var h:=Y*.874
        t.panel(X*x,X*x+h,X*y+h,X*y,Color.BLACK)
        t.panel(X*x+h,X*x+Y,X*y+Y,X*y+h,Color.WHITE)
    var surface:=t.fit(self,"Level",Z*.144)
    surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    gauge.shader=Glass
    surface.material_override=gauge
    t=Tin.new()
    # A bright cork duck floats on the face. Its orange beak indicates
    # which way the liquid is moving, even with sound off.
    t.oval(O,Vector3(.159,.087,.088),Tin.HONEY)
    t.bulb(Vector3(.062,.122,.0),.103,Tin.HONEY)
    t.rod(Vector3(-.083,.0,.01),Vector3(-.195,.084,.01),.073,Tin.HONEY,7,.009)
    t.oval(Vector3(.16,.098,.0),Vector3(.09,.039,.062),Tin.RED)
    t.oval(Vector3(-.049,.021,.049),Vector3(.088,.043,.049),Tin.LIGHT)
    for side:float in [-1.,1.]:t.bulb(Vector3(.086,.136,side*.088),.025,BLACK)
    buoy=t.fit(self,"Cork")

func mount(rig)->void:
    super.mount(rig)
    gauge.set_shader_parameter("water",DROPS.get(rig.id,COOL))

func tick(d,rig,clock:float)->void:
    place(rig)
    var q=d.twist.errand
    var pressure:Vector2=q.surface().limit_length(1.84)
    gauge.set_shader_parameter("slope",pressure)
    gauge.set_shader_parameter("clock",clock)
    gauge.set_shader_parameter("force",q.risk)
    gauge.set_shader_parameter("dip",q.dip())
    var a:float=clampf(-pressure.x*.369,-.36,.36)
    var water:float=.342-q.dip()-.433*pressure.x*a+.121*pressure.y+.017*sin(a*10.+clock*6.)+.012*cos(a*14.-clock*5.7)
    buoy.position=Vector3(a,clampf(water,.121,.573),.191)
    buoy.rotation.z=-atan(.43*pressure.x)+.073*sin(clock*6.)
    buoy.rotation.y=clampf(q.flow.x*.23,-.711,.711)
    for i in 2:
        var side:=1. if i==1 else -1.
        alarm[i].visible=pressure.length()>.869*(1.+q.dip()/.248) and signf(a)==side or q.strain>.681

func spill(rig,wave:Vector2,fx)->void:
    if not is_instance_valid(rig.cargo):return
    var p:Vector3=rig.cargo_center+Y*float(rig.item.size[1])*.867
    var direction:Vector3=(rig.global_basis*Vector3(wave.x,.0,wave.y)).normalized()
    var start:Vector3=rig.cargo.global_transform*p+direction*float(rig.item.size[0])*.33
    var hue:Color=DROPS.get(rig.id,COOL)
    for i in 14:
        var v:Vector3=direction*(2.+sin(i*8.)*1.45)+Y*(2.7+cos(i*7.1)*1.53)+rig.global_basis.z*fx.drive.v*.44
        fx._bit(start,v,.084+.047*sin(i*2.6),hue.lightened(fposmod(.047*i,.45)),2,1.15,13.,rig.global_position.y+.037)
