## A little blue mantel clock on the tailgate. A flake jumps out of
## the glass every time the pawl clicks, leaving a brass pip on the dial.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Spring:=preload("res://play/flurry.gd")
const Motion:=preload("res://inspection/motion.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SKY:=Color("74dffb")
const ICE:=Color("c8f4ff")
const DUSK:=Color("223268")
const ROSE:=Color("ef4f3a")
var rack:Node3D
var hand:MeshInstance3D
var lamp:MeshInstance3D
var flower:MeshInstance3D
var loose:Array[MeshInstance3D]=[]
var beads:MultiMesh
var hinge:=Vector3.INF

func crystal(style:int)->ArrayMesh:
    var t:=Tin.new()
    t.star(O,.234,DUSK,6,.112)
    t.ring(Z*.06,.192,.081,.065,SKY,6)
    for k in 6:
        var b:=Basis(Z,TAU*k/6.)
        var stem:=b*Y
        var radius:=1. if style!=1 or k%2 else .777
        t.rod(O,stem*radius,.087,Tin.BLUE,5,.069)
        t.rod(Z*.031,stem*radius+Z*.042,.064,Tin.WHITE,5,.052)
        if style==2:
            t.block(stem*.654+Z*.043,Vector3(.314,.314,.104),ICE,b*Basis(Z,.785))
        else:
            var base:=stem*(.451*radius)
            for s:float in [-1.,1.]:
                var tip:=base+b*Vector3(s*.269,.234,.0)
                t.rod(base,tip,.066,Tin.BLUE,5)
                t.rod(base+Z*.035,tip+Z*.035,.052,ICE,5)
        t.bulb(stem*radius+Z*.02,.092,SKY if k%2 else Tin.HONEY)
    t.rod(Z*.071,Z*.122,.17,ICE,6)
    t.bulb(Z*.133,.128,Tin.HONEY)
    return t.mesh()

func _ready()->void:
    name="Snowmaker"
    rack=Node3D.new()
    add_child(rack)
    var t:=Tin.new()
    for s:float in [-1.,1.]:
        t.rod(Vector3(.567*s,.016,-.448),Vector3(.478*s,.0,.006),.08,Tin.BRASS,6)
        t.rod(Vector3(.562*s,.099,-.364),Vector3(.562*s,-.163,-.364),.091,Tin.BLUE,8)
    t.rod(-Z*.103,Z*.037,.568,DUSK,24)
    t.ring(Z*.022,.592,.04,.134,Tin.HONEY,24)
    t.ring(Z*.027,.402,.029,.078,SKY,24)
    var base:=Vector3(.0,.469,.034)
    var pip:=Tin.new()
    pip.bulb(O,.065,Tin.HONEY)
    var mm:=MultiMeshInstance3D.new()
    beads=MultiMesh.new()
    beads.transform_format=MultiMesh.TRANSFORM_3D
    beads.mesh=pip.mesh()
    beads.instance_count=Spring.TARGET
    for k in Spring.TARGET:
        var p:=base.rotated(Z,-TAU*k/Spring.TARGET)
        t.bulb(p,.067,Tin.BLUE)
        beads.set_instance_transform(k,Transform3D(Basis.IDENTITY,p+Z*.045))
    mm.multimesh=beads
    mm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    rack.add_child(mm)
    t.fit(rack,"Brass case")
    var arm:=Tin.new()
    for s:float in [-1.,1.]:
        arm.rod(X*-.102+Y*.207*s,X*.146,.076,Tin.WHITE,7)
    hand=arm.fit(rack,"Pawl",Z*.098)
    var lit:=Tin.new()
    lit.rod(Z*.039,Z*.061,.348,Tin.PINE,24)
    lamp=lit.fit(rack,"Light")
    for k in 3:
        var flake:=MeshInstance3D.new()
        flake.mesh=crystal(k)
        flake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(flake)
        loose.append(flake)
    flower=MeshInstance3D.new()
    flower.mesh=loose[0].mesh
    flower.position=Z*.147
    flower.scale=Vector3.ONE*.327
    rack.add_child(flower)
    hide()

func draw(d,rig,driving:bool)->void:
    visible=driving and is_instance_valid(rig.cargo)
    if not visible:return
    var q=d.twist.errand
    var f:Spring=q.globe
    Motion.pose(rig.cargo,rig.item,"Snowfall",rad_to_deg(f.spinning))
    var carrier:Node3D=rig.trailer if rig.trailer else rig.vehicle
    if not hinge.is_finite():
        var rear:float=rig.db.assets[rig.carrier_id].minimum[2] if rig.trailer else rig.rear
        var sill:float=carrier.to_local(rig.cargo.global_position).y
        hinge=Vector3(.0,clampf(sill+.401,1.247,2.36),rear-.32)
    var axis:=Basis(Y,PI)
    rack.global_transform=carrier.global_transform*Transform3D(axis.scaled_local(Vector3.ONE*.773),hinge)
    var done:bool=q.good>=q.due
    beads.visible_instance_count=q.good
    lamp.visible=done or f.latched
    flower.visible=done or f.latched
    flower.rotation.z=f.spinning*.56
    hand.visible=not flower.visible
    hand.rotation.z=(.0 if f.side>.0 else PI)-.44*f.rocking
    hand.position.x=(.043*sin(d.time*5.2)+.03)*f.side
    var carrier_height:float=carrier.to_local(rig.cargo.global_position).y
    var hub:=Vector3(.0,carrier_height+1.133,carrier.to_local(rig.cargo.global_position).z)
    var turn:Basis=carrier.global_basis*axis
    var dt:float=d.time-f.click
    for k in loose.size():
        var card:=loose[k]
        var u:=(dt-.06*k)/1.138
        card.visible=u>=.0 and u<1.
        if not card.visible:continue
        var size:float=(.423 if k==0 else .233)*smoothstep(.0,.21,u)*(1.-smoothstep(.65,1.,u))
        var offset:=Vector3(-f.side*lerpf(.0,2.271-.59*k,u),u*(1.-u)*(4.72-.61*k),u*(1.482+.402*k))
        var face:=turn*Basis(Z,TAU*u*(.62+k*.18)*f.side)*Basis(Y,.45*sin(u*6.27))
        card.global_transform=Transform3D(face.scaled_local(Vector3.ONE*maxf(.001,size)),carrier.to_global(hub)+turn*offset)
