## A moving boat and its wake. The water stays level as the hull rolls.
extends Node3D
const Traffic:=preload("res://inspection/traffic.gd")
const Puffer:=preload("res://play/puffer.gd")
const WAKE:=preload("res://play/wake.gdshader")
const Y:=Vector3.UP
const Z:=Vector3.BACK
var port:Traffic
var id:=0
var skiff:Node3D
var foam:=ShaderMaterial.new()
var crest:MeshInstance3D
var phase:=.0

func launch(library,which:int,night:bool,offset:float)->void:
    id=which
    port=Traffic.new(library)
    phase=offset
    if id==0:
        skiff=Puffer.new()
        add_child(skiff)
        skiff.assemble()
    else:
        skiff=port.spawn(id)
        add_child(skiff)
        if id==1196:port.ride(skiff,"Ride")
        if night:port.lights(skiff)
    var patch:=PlaneMesh.new()
    patch.size=Vector2(9.6,14.)
    patch.subdivide_width=6
    patch.subdivide_depth=12
    crest=MeshInstance3D.new()
    crest.name="Foam"
    crest.mesh=patch
    crest.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    foam.shader=WAKE
    crest.material_override=foam
    add_child(crest)

func move(p:Vector3,direction:Vector3,t:float,distance:float,thrust:float)->void:
    position=p
    var k:=t*2.342+phase
    var axis:=Basis.looking_at(direction,Y,true)
    skiff.position=Y*(.051*sin(k)+.032*sin(.631*k))
    skiff.basis=axis*Basis(Vector3.RIGHT,.017*sin(1.13*k)-.023*thrust)*Basis(Z,.044*cos(.636*k))
    if id==0:skiff.pull(t,distance,thrust>.85)
    else:port.drive(skiff,distance,.07*sin(.71*k),t)
    crest.visible=thrust>.069
    if not crest.visible:return
    var size:=1.08 if id==1198 else (.75 if id==0 else .88)
    crest.transform=Transform3D(axis.scaled(Vector3.ONE*size),-axis.z*(6.914*size)+Y*.059)
    foam.set_shader_parameter("clock",t+.23*phase)
    foam.set_shader_parameter("speed",thrust)
