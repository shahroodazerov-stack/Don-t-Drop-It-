## A little removable bracket bolted to the end of the truck bed.
## Job indicators have a fixed home, including on cargo that tips over.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const O:=Vector3.ZERO
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const RIM:=Color("f3be58")
const STEEL:=Color("345065")
const OXIDE:=Color("943128")
const BLACK:=Color("261d2a")
var rest:=Transform3D.IDENTITY

func mount(rig)->void:
    var spot:=seat()
    var at:=Vector3(-spot.x*rig.width,clampf(.72+.14*(rig.width-2.),.647,1.096),rig.rear-.183)
    var size:=clampf(rig.width*.465,.82,1.46)*spot.y
    rest=Transform3D(Basis(Y,PI).scaled(Vector3.ONE*size),at)
    var rack:=Tin.new()
    var reach:=.84
    for sign0:float in [-1.,1.]:
        var p:=Vector3(reach*sign0,.0,.0)
        rack.rod(p-Z*.497,p+Z*.079,.052,STEEL)
        rack.rod(p-Y*.177-Z*.382,p,.05,Tin.INK)
        rack.rod(p-Z*.139,p+Z*.104,.078,Tin.HONEY,8)
        rack.rod(p+Z*.094,p+Z*.133,.041,BLACK,6)
    rack.rod(-X*.906,X*.906,.045,STEEL,10)
    rack.rod(-X*.674,X*.674,.065,Tin.WOOD,10)
    rack.fit(self,"Clamps")
    assemble()
    place(rig)

func seat()->Vector2:
    return Vector2(0.,1.)

func assemble()->void:
    pass

func place(rig)->void:
    global_transform=rig.global_transform*rest

func tick(_d,_rig,_clock:float)->void:
    pass

func last(d)->Dictionary:
    var q=d.twist.errand
    return {} if q.index<1 else q.stops[q.index-1]

func age(d)->float:
    var previous:=last(d)
    return d.time-previous.time if previous else INF

func puff(time:float,rate:=4.)->float:
    if time<.0 or time>1.97:return .0
    return sin(time*12.4)*exp(-time*rate)

func eyes(t:Tin,origin:Vector3,r:float)->void:
    t.oval(origin,Vector3(r,r*1.21,r*.742),Tin.WHITE,10)
    t.oval(origin+Z*(r*.51),Vector3(r*.612,r*.857,r*.452),BLACK,10)
    t.bulb(origin+Vector3(-.133,.292,.931)*r,r*.221,Tin.WHITE)

func drum(t:Tin,r:float,h:float)->void:
    var lo:=-Y*(h*.5)
    var hi:=Y*(h*.5)
    t.rod(lo,hi,r,Tin.RED,18)
    t.rod(lo,lo+Y*.041,r+.012,Tin.HONEY,16)
    t.rod(hi-Y*.036,hi,r+.012,Tin.HONEY,16)
    t.rod(hi,hi+Y*.013,r,Tin.CREAM,16)
    for i in 12:
        var a:=Basis(Y,TAU*i/12.)
        var b:=Basis(Y,TAU*(i+.5)/12.)
        var c:=Basis(Y,TAU*(i+1.)/12.)
        var p:=lo+a.z*(r+.006)
        var q:=hi+b.z*(r+.006)
        t.rod(p,q,.009,Tin.CREAM,5)
        t.rod(q,lo+c.z*(r+.006),.009,Tin.CREAM,5)
        t.bulb(q,.018,Tin.HONEY)
