## Seats the Bluebell courier at each vehicle's actual steering wheel.
## Use one Cab per driver. All offsets are relative to Mount_Seat in metres.
class_name DeliveryCab
extends RefCounted
const Residents := preload("res://inspection/people.gd")
const Library := preload("res://inspection/library.gd")
const Wardrobe := preload("res://inspection/wardrobe.gd")
const Motion := preload("res://inspection/motion.gd")
const Actor := preload("res://play/actor.gd")
## The skinned courier's joints, from BONES in authoring/puppets.py.
const SKIN := {"avatar_scale":1.,"anchors":{"Seat":[0.,.505,-.02]}}
const PICKUP := [.592, -.005, .033, Vector3(-.008,.289,.313), .188, -.7258, .05]
const LORRY := [.584, -.023, .453, Vector3(-.017,.095,.82), .23, -.7498, .902]
## Uniform fit, seat rise, seat advance, steering centre, rim radius,
## tangent angle and hand position above the rim equator.
const CABS := {
    1:PICKUP,
    2:[.438,.024,.164,Vector3(0,.197,.326),.275,0.,0.],
    3:[.511,.045,.235,Vector3(-.0031,.209,.487),.176,.858,0.],
    4:PICKUP,
    5:[.511,.045,.258,Vector3(.06696,.209,.487),.176,.858,0.],
    6:PICKUP,
    7:PICKUP,
    8:[.733,-.003,.112,Vector3(0,.314,.515),.26,1.1071,-.192],
    9:LORRY,10:LORRY,11:LORRY,12:LORRY,13:LORRY,14:LORRY,
    15:[.465,.047,.204,Vector3(.0321,.1956,.4398),.16843,.839,0.],
    16:[.546,.051,.384,Vector3(.04473,.22154,.62336),.21648,.95,.0],
    17:[.726,-.003,.171,Vector3(.018,.321,.551),.172,-.6738,.06],
    18:[.511,.045,.235,Vector3(.0253,.209,.487),.176,.858,0.],
    19:[.568,.002,.072,Vector3(0,.167,.353),.159,.452,0.],
    20:[.642,.009,.012,Vector3(-.101,.365,.356),.213,1.043,-.527],
    21:[.701,.016,.187,Vector3(-.036,.321,.551),.172,-.6738,.06],
    22:LORRY,
    23:[.603,.069,.347,Vector3(-.038,.25,.690),.1875,-.8008,.726],
    24:[.352,-.026,.589,Vector3(.038,.037,.714),.188,.33,.0]
}

var cast: Residents
var actor: Node3D
var row:Dictionary
var vehicle_id:=0
var fit:Array
var seat:Node3D
var arms:Array[Dictionary]=[]
var largest_error:=0.0

func _init(people: Residents) -> void:
    cast=people

## Allocate a fresh occupant. The vehicle owns it, including on disposal.
func board(vehicle:Node3D,id:int,courier:=0) -> Node3D:
    if not CABS.has(id) or not vehicle or is_instance_valid(actor):
        return null
    seat=vehicle.find_child("Mount_Seat",true,false) as Node3D
    if not seat:
        return null
    actor=cast.person(courier) if courier else Actor.make()
    if not actor:
        return null
    row=cast.record(actor) if courier else SKIN
    vehicle_id=id
    fit=CABS[id]
    seat.add_child(actor)
    actor.name="Driver"
    var unit:=float(fit[0])/float(row.avatar_scale)
    actor.scale=Vector3.ONE*unit
    var offset:={9:-.017,10:-.017,11:-.017,12:-.017,13:-.017,14:-.017,22:-.017,21:.034,23:-.038,24:.039}
    actor.position=Vector3(offset.get(id,0),fit[1],fit[2])-Library.vector(row.anchors.Seat)*unit
    if not courier:
        actor.play("drive",0.)
        actor.advance(0.)
        steer(0)
        return actor
    for key in ["Backpack","Tool_L","Tool_R","Tray","Cascade","Mantle","Veil","Snare"]:
        var item:=actor.find_child(key,true,false) as Node3D
        if item:
            item.hide()
    # Fully enclosed cabs have solid lower hulls beneath the windows.
    # Retain legs in open vehicles and in the pickup's recessed footwell.
    legs(actor,row,id in [1,4,6,7,8,17,20,21],id in [1,4,6,7,20],id==20)
    for side in [-1,1]:
        var tag:="_L" if side<0 else "_R"
        var slot:="Grip"+tag
        var socket:=actor.find_child("Mount_"+slot,true,false) as Node3D
        var grip:Dictionary=row.grasp[slot]
        Wardrobe.close_grip(actor,socket,grip)
        var shoulder:=Library.vector(row.pivots["Shoulder"+tag])
        var elbow:=Library.vector(row.pivots["Elbow"+tag])
        var hand:=Library.vector(row.pivots["Hand"+tag])
        arms.append({
            "side":side,"tag":tag,"shoulder":shoulder,"upper":elbow-shoulder,
            "lower":hand-elbow,"palm":hand-Library.vector(row.anchors[slot]),
            "wrist":Wardrobe.frame(grip.basis).transposed(),
            "swivel":actor.find_child("Shoulder"+tag,true,false),
            "forearm":actor.find_child("Elbow"+tag,true,false),
            "hand":actor.find_child("Hand"+tag,true,false),
            "socket":socket
        })
    steer(0)
    return actor

static func legs(person:Node3D,r:Dictionary,visible:bool,tuck:=false,raise_knees:=false) -> void:
    for tag0 in ["_L","_R"]:
        var tag:String=tag0
        var thigh:=person.find_child("Thigh"+tag,true,false) as Node3D
        thigh.visible=visible
        if not visible:
            continue
        var a:=Library.vector(r.pivots["Thigh"+tag])
        var b:=Library.vector(r.pivots["Shin"+tag])
        var c:=Library.vector(r.pivots["Foot"+tag])
        var upper:=Vector2(b.y-a.y,b.z-a.z).angle_to(Vector2(.251 if raise_knees else -.036,1))
        var lower:=Vector2(c.y-b.y,c.z-b.z).angle_to(Vector2(-1,1.394 if raise_knees else .864 if tuck else .276))
        Motion.pose(person,r,"Thigh"+tag,rad_to_deg(upper))
        Motion.pose(person,r,"Shin"+tag,rad_to_deg(lower-upper))
        Motion.pose(person,r,"Foot"+tag,rad_to_deg(-lower))

func disembark() -> void:
    if is_instance_valid(actor):
        seat.remove_child(actor)
        actor.free()
    actor=null
    seat=null
    arms.clear()

## Steering is a normalized value from -1 to 1. Turn around the wheel
## normal and solve the elbows from the current position of each grip.
func steer(value:float) -> void:
    if not is_instance_valid(actor):
        return
    var theta:=clampf(value,-1,1)
    var center:Vector3=fit[3]
    var rim:=Basis(Vector3.RIGHT,float(fit[5]))
    largest_error=0
    if row==SKIN:
        _wheel(center,rim,theta)
        return
    for arm:Dictionary in arms:
        var s:=float(arm.side)
        var a:=float(fit[6])*s+theta*(.133 if vehicle_id in [2,8,16,20] else .211)
        var hand:=rim*Basis(Vector3.BACK,a)
        var target:=center+hand.x*(s*float(fit[4]))
        if vehicle_id==2:
            # Grips on the trike are horizontal, with a slight backsweep.
            hand=Basis(Vector3.UP,s*.249)*Basis(Vector3.BACK,-s*1.479)
        elif vehicle_id==24:
            # The hovercraft has a two-handed yoke.
            hand=Basis(Vector3.RIGHT,.45)*Basis(Vector3.BACK,-s*.356)
            target=center+Vector3(.194*s,.052,-.009)
        arm["target"]=target
        reach(arm,target,hand)
    Motion.pose(actor,row,"Head",theta*7.5)

## The clip poses the body. Only the mittens have to find this vehicle's wheel.
func _wheel(center:Vector3,rim:Basis,theta:float) -> void:
    for s:float in [-1.,1.]:
        var a:=float(fit[6])*s+theta*(.133 if vehicle_id in [2,8,16,20] else .211)
        var target:=center+(rim*Basis(Vector3.BACK,a)).x*(s*float(fit[4]))
        if vehicle_id==24:target=center+Vector3(.194*s,.052,-.009)
        actor.reach("_L" if s<0. else "_R",actor.transform.affine_inverse()*target)

func reach(arm:Dictionary,target:Vector3,hand:Basis) -> void:
    var desired:=actor.transform.affine_inverse()*target
    var world_hand:Basis=hand*arm.wrist
    var shoulder:Vector3=arm.shoulder
    var u:Vector3=arm.upper
    var l:Vector3=arm.lower
    var to:Vector3=desired+world_hand*arm.palm-shoulder
    var flare:=.686
    if vehicle_id in [9,10,11,12,13,14,22]:flare=1.21
    if vehicle_id==21:flare=.0
    if vehicle_id==24:flare=.27
    var pole:=Vector3(flare*float(arm.side),-.351 if vehicle_id==24 else -1.,-1.272 if vehicle_id==24 else -.163)
    var dir:=to.normalized()
    var distance:=clampf(to.length(),absf(u.length()-l.length())+.00001,u.length()+l.length()-.00001)
    var d:=(u.length_squared()-l.length_squared()+distance*distance)/(2*distance)
    var joint:=dir*d+pole.slide(dir).normalized()*sqrt(maxf(0.0,u.length_squared()-d*d))
    var top:=Basis(Quaternion(u.normalized(),joint.normalized()))
    var bottom:=Basis(Quaternion(l.normalized(),(dir*distance-joint).normalized()))
    arm.swivel.basis=top
    arm.forearm.basis=top.transposed()*bottom
    arm.hand.basis=bottom.transposed()*world_hand
    largest_error=maxf(largest_error,absf(to.length()-distance)*float(actor.scale.x))
