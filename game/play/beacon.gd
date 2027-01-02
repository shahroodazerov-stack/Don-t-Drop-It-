## The harbour keeper switches the lamp on at the handoff. At the
## first sweep the harbour tug turns and leads the fishing boats in.
## The scene is sampled by the receipt clock so skipping to it works too.
extends Node3D
const Cutter:=preload("res://play/cutter.gd")
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const SHAFT:=preload("res://play/lantern.gdshader")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const AMBER:=Color(1.,.79,.36,.0)
const POOL:=Color("ffca72")
const VERMILION:=Color("bc3436")
const TAR:=Color("28364c")
var lamp:Node3D
var glass:Node3D
var pencil:=ShaderMaterial.new()
var glow:OmniLight3D
var beam:SpotLight3D
var crew:Array[Cutter]=[]
var water:=.0
var lights:Array[Node3D]=[]

func rig(stop,earth)->void:
    name="HomeWater"
    water=earth.lake_height-stop.global_position.y
    lamp=stop.model.find_child("Mount_Beam",true,false)
    glass=Node3D.new()
    glass.name="Fresnel"
    lamp.add_child(glass)
    var g:=Tin.new()
    g.rod(-Z*.109,Z*.032,.76,AMBER,24)
    g.oval(Z*.016,Vector3(.644,.644,.269),Tin.LIGHT,18,8)
    for i in 4:
        var r:=.789-.159*i
        g.ring(Z*(.041+.064*i),r,.044,.048,Tin.CREAM,18)
    g.fit(glass,"Bullseye")
    _shaft()
    _quay(stop.model.position)
    var db=stop._db
    for i in 3:
        var boat:=Cutter.new()
        add_child(boat)
        boat.name="Returning"+str(i+1)
        boat.launch(db,[1198,1195,1199][i],true,i*2.472)
        crew.append(boat)
    pose(stop,.0,.0)

func _shaft()->void:
    var body:=CylinderMesh.new()
    body.radial_segments=20
    body.rings=2
    body.top_radius=8.24
    body.bottom_radius=.676
    body.height=1.
    body.cap_top=false
    body.cap_bottom=false
    var cone:=MeshInstance3D.new()
    cone.name="Mist"
    cone.mesh=body
    cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pencil.shader=SHAFT
    cone.material_override=pencil
    glass.add_child(cone)
    var direction:=Basis(X,.149)
    cone.basis=(direction*Basis(X,PI*.5)).scaled_local(Vector3(1.,63.,1.))
    cone.position=direction*Z*31.5
    beam=SpotLight3D.new()
    beam.name="Searchlight"
    beam.basis=Basis(X,.268)*Basis(Y,PI)
    beam.light_color=POOL
    beam.light_specular=.13
    beam.spot_range=68.
    beam.spot_angle=10.6
    beam.spot_attenuation=.74
    glass.add_child(beam)
    glow=OmniLight3D.new()
    glow.omni_range=9.73
    glow.light_color=POOL
    glass.add_child(glow)

func _quay(tower:Vector3)->void:
    # Follow the sea wall with six amber bollards. The lamps nearest
    # the keeper light first and stay lit once the fleet is on its way.
    var g:=Tin.new()
    for k in 16:
        var at:=Vector3(-13.46,.0,tower.z-15.+2.*k)
        g.block(at+Y*.175,Vector3(1.113,.474,1.983),Color("816764"))
        g.block(at+Y*.438,Vector3(1.191,.116,1.988),Color("b99a7c"))
        if k%3==0:
            g.rod(at+Y*.385,at+Y*1.631,.182,TAR,8)
            for n in 3:
                var cap:=at+Y*(.547+n*.365)
                g.rod(cap,cap+Y*.172,.195,Tin.CREAM if n!=1 else VERMILION,8)
            g.rod(at+Y*1.614,at+Y*1.787,.243,Tin.BRASS,8)
            var bulb:=Tin.new()
            bulb.bulb(O,.24,AMBER)
            lights.append(bulb.fit(self,"Mooring",at+Y*1.934))
    # A pair of bright buoys makes the approach through the deep water legible.
    for j in 4:
        var p:=Vector3(-24.36-j%2*16.32,water,(-1. if j<2 else 1.)*7.56)
        var paint:=Tin.RED if j%2 else Tin.PINE
        g.rod(p-Y*.186,p+Y*.483,.581,paint,11,.393)
        g.rod(p+Y*.441,p+Y*.812,.413,Tin.CREAM,11,.273)
        g.rod(p+Y*.789,p+Y*1.507,.298,paint,10,.143)
        g.bulb(p+Y*1.532,.21,AMBER)
    g.fit(self,"Sea wall")

func pose(stop,t:float,comfort:float)->void:
    var power:=smoothstep(.13,.65,t)
    var turn:=maxf(.0,t-.49)
    # Warm up, then turn at the same rate as the little crank inside.
    var angle:=deg_to_rad(-3.+34.*(turn-.4*(1.-exp(-turn*2.5))))
    Motion.pose(stop.model,stop._row,"Lamp",rad_to_deg(angle))
    glass.visible=power>.003
    if glass.visible:
        pencil.set_shader_parameter("strength",power*(.769+.197*comfort))
        beam.light_energy=power*9.28
        glow.light_energy=power*4.65
    for i in lights.size():lights[i].visible=t>.24+.151*absf(i-2.5)
    for i in crew.size():
        var dt:=maxf(.0,t-1.552-.46*i)
        var helm:=smoothstep(.0,1.963,dt)
        var distance:=41.*(1.-exp(-.076*maxf(.0,dt-.407*helm)))
        var z:=19.25+5.21*i-distance
        var x:float=-28.15-5.08*i-1.284*cos(z*.151)
        var origin:=Vector3(x,water,z)
        var yaw:float=PI+(.896-.131*i)*(1.-helm)+sin(z*.151)*.191
        crew[i].move(origin,Basis(Y,yaw)*Z,t,distance,helm*(1.-smoothstep(15.,36.,dt)))
