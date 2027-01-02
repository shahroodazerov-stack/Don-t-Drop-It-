## A run of coiled copper drives a lighting circuit. Each bulb closes a
## sixth of the way to the target. The last one lights up the road itself.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const CORD:=Color("253034")
const BAKELITE:=Color("624436")
const BLUE:=Color("40656f")
const PEAR:=Color(.986,.973,.628,.035)
const STRAW:=Color(1.,.625,.192,.025)

var stop:Dictionary
var half:=3.
var height:=4.
var sag:=.65
var bulbs:Array[MeshInstance3D]=[]
var star:MeshInstance3D
var spot:OmniLight3D

func _cord(x:float)->Vector3:
    return Vector3(x,(height-sag)+sag*x*x/(half*half),0.)

func build(d,rig,site:Dictionary)->void:
    stop=site
    var q=d.twist.errand
    name="Swag"+str(stop.n)
    var r=d.route
    var station:float=stop.s+q.STRIP
    var bed:Transform3D=r.frame(station,.0)
    transform=Transform3D(Basis(-bed.basis.x,bed.basis.y,-bed.basis.z),bed.origin)
    half=r.width(station)+.407
    height=maxf(4.51,rig.height+1.77)
    sag=minf(.82,.17*half)
    if r.road(station).id in r.TUNNELS:
        sag=.187
        height=rig.height+1.278
    var rigging:=Tin.new()
    for side:float in [-1.,1.]:
        var x:=side*half
        var base:=X*x
        var top:=base+Y*height
        rigging.rod(base-Y*1.6,top+.231*Y,.109,Tin.PINE,8,.088)
        rigging.rod(base-Y*.66,base+Y*.366,.188,CORD,10)
        rigging.rod(top-.302*Y,top+.222*Y,.136,BAKELITE,8)
        rigging.bulb(top+.27*Y,.119,Tin.HONEY)
        for h in [.45,.61,1.13,height-.42]:
            rigging.rod(base+Y*h,base+Y*(h+.084),.124,Tin.HONEY,8)
        # Ribbed white ceramic insulators.
        for k in 4:
            rigging.rod(top+Y*(.102*k-.209),top+Y*(.102*k-.169),.178,Tin.CREAM,9)
        rigging.block(base+Y*.791+Z*.132,Vector3(.43,.553,.23),Tin.BLUE)
        rigging.block(base+Y*.791+Z*.252,Vector3(.362,.471,.064),CORD)
        rigging.cut(PackedVector2Array([Vector2(.029,.194),Vector2(.129,.02),Vector2(.029,.02),
            Vector2(-.084,-.196),Vector2(-.089,.0),Vector2(-.146,.0)]),base+Y*.791+Z*.302,1.,.052,Tin.HONEY)
    for k in 20:
        var a:=_cord(half*(k*.1-1.))
        var b:=_cord(half*((k+1)*.1-1.))
        rigging.rod(a,b,.029,CORD,6)
        rigging.rod(a+Y*.14,b+Y*.14,.019,Tin.WOOD,5)
    # Light from the end nearest the charger, finishing at the other pole.
    for i in 6:
        var offset:=float(i)-2.5
        var x:float=-site.side*(offset+signf(offset)*.51)*half*.281
        var socket:=_cord(x)
        rigging.rod(socket+Y*.14,socket-Y*.194,.057,BAKELITE,7)
        rigging.rod(socket-Y*.095,socket-Y*.203,.134,Tin.BRASS,8)
        var p:=socket-Y*.346
        rigging.oval(p,Vector3(.186,.223,.186),BLUE,11)
        var bulb:=Tin.new()
        var lamp:=STRAW if i%2 else PEAR
        bulb.oval(O,Vector3(.202,.239,.202),lamp,11,8)
        bulb.oval(Vector3(-.057,.116,.175),Vector3(.053,.069,.038),Tin.LIGHT,7,5)
        var new_bulb:=bulb.fit(self,"Pear",p)
        new_bulb.hide()
        bulbs.append(new_bulb)
    var mid:=_cord(.0)-Y*.261
    rigging.rod(mid-Z*.116,mid+Z*.082,.448,Tin.DEEP,16)
    rigging.ring(mid+Z*.091,.427,.072,.041,Tin.HONEY,21)
    rigging.star(mid+Z*.093,.36,BLUE,5,.055)
    rigging.fit(self,"Cable")
    var center:=Tin.new()
    center.star(Z*.039,.42,Tin.LIGHT,5,.082)
    center.bulb(Z*.11,.107,Tin.WHITE)
    star=center.fit(self,"Lit",mid+Z*.105)
    star.hide()
    spot=OmniLight3D.new()
    spot.position=mid-Y*.47
    spot.light_color=Color("ffb550")
    spot.omni_range=height+3.
    spot.light_energy=.0
    spot.hide()
    add_child(spot)

func tick(d,clock:float)->void:
    var gap:float=stop.s-d.s
    visible=gap<83. and gap> -39.
    if not visible:return
    var q=d.twist.errand
    var charge:=.0
    if stop.success:charge=1.
    elif q.index==stop.n:charge=clampf(q.progress/q.copper(),.0,1.)
    for i in bulbs.size():
        var u:=charge*bulbs.size()-i
        bulbs[i].visible=u>=1.
        if u>=1.:
            var swell:=1.+.23*(1.-smoothstep(1.,1.84,u))
            bulbs[i].scale=Vector3.ONE*swell
    star.visible=charge>=1.
    spot.visible=star.visible and gap> -26.
    if not star.visible:return
    star.rotation.z=clock*.526
    var flash:=.0
    if stop.success:flash=exp(-maxf(.0,d.time-stop.time)*4.)
    star.scale=Vector3.ONE*(1.+flash*.42+.044*sin(clock*6.14))
    spot.light_energy=(1.28+flash*2.12)*smoothstep(-26.,-18.,gap)
