## The latched switch turns the actual three moving pieces of the core.
## A charged ring ejects a little glass bead. Each one takes a separate
## place in the orbit until it gets to the receiving station.
extends Node3D
const Motion:=preload("res://inspection/motion.gd")
const Tin:=preload("res://play/tin.gd")
const Coil:=preload("res://play/coil.gd")
const Field:=preload("res://play/polarity.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const FOCUS:=Y*.907
var loops:Array[Coil]=[]
var beads:Array[MeshInstance3D]=[]
var cells:Array[MeshInstance3D]=[]
var signboard:Node3D
var shoe:=Vector3.INF
var bracket:Node3D

func build(d)->void:
    var glass:Array[ArrayMesh]=[]
    var mount:=Tin.new()
    mount.block(Z*-.378,Vector3(.469,.213,.137),Coil.STEEL)
    # A carrier can have a projecting bumper and a recessed tailboard.
    mount.rod(Z*(-.65),Z*(-.308),.081,Tin.BRASS)
    for s:float in [-1.,1.]:
        var tip:=Y*s*.347
        mount.rod(Z*(-.362),tip-Z*.356,.041,Tin.BRASS)
        mount.rod(tip-Z*.356,tip,.041,Tin.BRASS)
        mount.bulb(tip,.063,Tin.HONEY)
    bracket=mount.fit(self,"Tailboard")
    signboard=Node3D.new()
    bracket.add_child(signboard)
    for k in 2:
        var tint:Color=Coil.SHINE[k]
        var paint:=Coil.POS if k else Coil.NEG
        var marble:=Tin.new()
        marble.bulb(O,.161,paint)
        marble.rod(-Y*.049,Y*.049,.182,tint)
        marble.bulb(Y*.087+Z*.07-X*.071,.065,Coil.BULB)
        glass.append(marble.mesh())
        var g:=Tin.new()
        g.rod(-Z*.059,Z*.065,.417,Coil.STEEL,14)
        g.rod(Z*.046,Z*.081,.373,Coil.BONE,14)
        g.rod(Z*.075,Z*.098,.339,paint,14)
        g.block(Z*.112,Vector3(.519,.122,.051),Coil.BULB)
        if k:g.block(Z*.115,Vector3(.122,.519,.051),Coil.BULB)
        cells.append(g.fit(signboard,"Switch"))
    for mark in d.twist.errand.stops:
        var portal:=Coil.new()
        add_child(portal)
        portal.install(d,mark)
        loops.append(portal)
        var globe:=MeshInstance3D.new()
        globe.mesh=glass[int(mark.side>.0)]
        globe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(globe)
        beads.append(globe)
    reset()

func reset()->void:
    for bead in beads:bead.hide()
    bracket.hide()

func draw(d,rig,clock:float,driving:bool)->void:
    for loop in loops:loop.tick(d,clock)
    if not driving:
        reset()
        return
    var q=d.twist.errand
    var field:Field=q.field
    var turn:=field.value()
    var spin:=rad_to_deg(field.spin)
    Motion.pose(rig.cargo,rig.item,"Gimbal",turn*106.+21.*sin(field.spin))
    Motion.pose(rig.cargo,rig.item,"Rotor",spin)
    Motion.pose(rig.cargo,rig.item,"Heart",-2.*spin)
    var center:Vector3=rig.cargo.to_global(FOCUS)
    var up:Vector3=rig.global_basis.y
    var across:Vector3=-rig.global_basis.x
    var back:Vector3=-rig.global_basis.z
    var face:=Basis(across,up,back)
    # The disc belongs to the tailboard, even on the articulated lorry.
    # A long deck can put it five metres behind the rotor.
    var carrier:Node3D=rig.trailer if rig.trailer else rig.vehicle
    if not shoe.is_finite():
        var rear:float=rig.db.assets[rig.carrier_id].minimum[2] if rig.trailer else rig.rear
        var sill:float=carrier.to_local(rig.cargo.global_position).y
        shoe=Vector3(.0,clampf(sill+.254,1.062,2.494),rear-.413)
    bracket.visible=true
    bracket.global_transform=carrier.global_transform*Transform3D(Basis(Y,PI),shoe)
    signboard.basis=Basis(Y,(1.-absf(turn))*1.56).scaled_local(Vector3.ONE*.779)
    cells[0].visible=turn<.0
    cells[1].visible=turn>=.0
    var order:=0
    for loop in loops:
        var mark:=loop.stop
        var bead:=beads[mark.n]
        bead.visible=mark.success
        if not bead.visible:continue
        var off:=float(order%5)*TAU/5.
        var axis:=1. if order<5 else -1.
        var phase:=field.spin+off
        var radius:=1.236+axis*.087
        var orbit:=Vector3(cos(phase)*radius,sin(phase)*.447*axis,sin(phase)*radius)
        var elapsed:float=d.time-mark.time
        var flight:=smoothstep(.0,.478,elapsed)
        var start:=loop.to_global(Vector3(-mark.side*Coil.R,2.11,.774))
        var point:=start.lerp(center+face*orbit,flight)+up*(3.47*flight*(1.-flight))
        bead.global_transform=Transform3D(face*Basis(X,2.7*elapsed),point)
        order+=1
