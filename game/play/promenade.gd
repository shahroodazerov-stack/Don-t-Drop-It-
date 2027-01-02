## Join the entrance to a walkable kerb. A curved strip cut to the ground
## carries the carpet, aisle lights, ticket booth and a little audience.
extends RefCounted
const Course:=preload("res://play/course.gd")
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const AISLE:=[Color("ae4432"),Color("874f39"),Color("b88142"),Color("5485ac"),Color("bc7853"),Color("ba2343"),Color("2e5e68")]
const STALL:=[Color("df4433"),Color("23745e"),Color("0b8196"),Color("28628d"),Color("d95422"),Color("a62d45"),Color("59387c")]
var zone:=0
var apron:=Tin.new()
var dye:Color
var rail:Color
var rows:Array[Transform3D]=[]
var width:=1.13
var lamps:=0

func _rise(town,p:Vector3)->Vector3:
    p.y=town.valley.elevation(p)+.058
    return p

func _walk(town,fair,offset:float)->bool:
    rows.clear()
    var route:Course=town.r
    var landing:float=fair.station-offset
    if route.is_bridge(landing) or route.road(landing).id in Course.TUNNELS:return false
    var half:Vector3=fair.footprint
    var turn:Basis=fair.basis.orthonormalized()
    var side:float=fair.site_side
    var entry:Vector3=fair.position+turn.z*half.z*.76
    var door:Vector3=route.at(landing,side*(route.width(landing)+(.94 if zone==5 else 1.55)))
    door=_rise(town,door)
    var length:=Vector2(entry.x-door.x,entry.z-door.z).length()
    if length<2.7 or length>31. or absf(entry.y-door.y)>length*.45:return false
    var a:=entry+turn.z*minf(length*.43,4.71)
    var b:=door+side*(route.at(landing,1.)-route.at(landing))*minf(length*.29,4.5)
    var steps:=ceili(length/.65)
    var last_height:=entry.y
    for n in steps+1:
        var u:=float(n)/steps
        var p:=entry.bezier_interpolate(a,b,door,u)
        var tangent:=entry.bezier_derivative(a,b,door,u)
        tangent.y=.0
        if tangent.length_squared()<.01:return false
        var dir:=Basis.looking_at(-tangent.normalized())
        p=_rise(town,p)
        p.y=maxf(p.y,lerpf(entry.y,p.y,smoothstep(.0,minf(.83,3.5/length),u)))
        if p.y<town.valley.lake_height+.14 or absf(p.y-last_height)>.51:return false
        if town._taken(p,width) or town.shore.in_view(p,.67):return false
        if n>1 and n<steps-1 and town.valley.from_path(p)<3.47*town.span:return false
        for s:float in [-1.,1.]:
            var edge:=p+dir.x*s*width
            if town.valley.from_path(edge)<2.96*town.span:return false
            if absf(_rise(town,edge).y-p.y)>.614 and n>steps*.38:return false
        rows.append(Transform3D(dir,p))
        last_height=p.y
    return true

func _strip(town,t:Transform3D,x:float)->Vector3:
    var p:=t*Vector3(x,.0,.0)
    var level:=_rise(town,p).y
    p.y=maxf(p.y-.094,level)
    return p

func _carpet(town)->void:
    var lanes:=[-width,-width+.092,-.754,.0,.754,width-.092,width]
    var old:=PackedVector3Array()
    var along:=.0
    for i in rows.size():
        var t:=rows[i]
        var row:=PackedVector3Array()
        for f:float in lanes:row.append(_strip(town,t,f))
        if i==0:
            old=row
            continue
        for j in row.size()-1:
            var floor_color:=dye
            if j in [0,5]:floor_color=Tin.HONEY
            elif j in [1,4]:floor_color=Tin.CREAM if i%2 else rail
            elif zone!=5 and i%2:floor_color=dye.lightened(.083)
            apron.panel(old[j],old[j+1],row[j+1],row[j],floor_color)
        for j in [0,6]:
            var a:=old[j]
            var b:=row[j]
            apron.panel(a,b,b-Y*2.5,a-Y*2.5,Tin.WOOD)
        along+=old[3].distance_to(row[3])
        if along>1.34:
            town.used(t.origin,1.16)
            along=.0
        old=row

func _post(p:Vector3,high:bool)->Vector3:
    var top:=p+Y*(2.77 if high else .91)
    apron.rod(p-Y*.51,top,.076,Tin.DEEP if zone in [2,3,5,6] else Tin.WOOD)
    apron.rod(p-Y*.061,p+Y*.121,.17,rail,8,.115)
    apron.rod(top-Y*.173,top,.141,Tin.BRASS)
    apron.oval(top+Y*.143,Vector3(.159,.244,.159),Tin.LIGHT)
    if high:
        apron.rod(top+Y*.31,top+Y*.51,.255,rail,6,.04)
    return top-Y*.143

func _cord(a:Vector3,b:Vector3,festoon:bool)->void:
    var d:=a.distance_to(b)
    if d<.3 or d>9.:return
    var segments:=maxi(4,ceili(d/.336))
    var last:=a
    var hang:=minf(.18*d,.92 if festoon else .29)
    for i in range(1,segments+1):
        var u:=float(i)/segments
        var q:=a.lerp(b,u)-Y*(4.*u*(1.-u)*hang)
        apron.rod(last,q,.023 if festoon else .048,Tin.DEEP if festoon else rail,5)
        if festoon and i%2:
            apron.rod(q,q-Y*.137,.018,Tin.INK,5)
            apron.bulb(q-Y*.219,.106,Tin.LIGHT if i%4==1 else Tin.HONEY)
        last=q

func _aisle(town)->void:
    var step:=maxi(3,roundi(float(rows.size())/maxi(2,ceili(rows.size()/3.9))))
    for side:float in [-1.,1.]:
        var last:=O
        var overhead:=O
        for n in range(1,rows.size()-1,step):
            var p:=_strip(town,rows[n],width*side)
            if town.valley.from_path(p)<3.88*town.span:continue
            var high:=n==1 or ((n-1)/step)%3==0
            var q:=_post(p,high)
            if high:
                if overhead!=O:_cord(overhead,q,true)
                overhead=q
                lamps+=1
            var end:=p+Y*.746
            if last!=O:_cord(last,end,false)
            last=end

# The ticket window has a striped scallop awning, brass star and a drawer
# of tickets. The little brass button on the outside is the bell.
func _booth(t:Transform3D)->void:
    apron.pose=t
    apron.block(Y*.448,Vector3(1.93,1.222,1.5),rail)
    apron.block(Y*1.071,Vector3(2.13,.175,1.68),Tin.HONEY)
    apron.block(Y*1.72-Z*.656,Vector3(1.82,1.47,.14),Tin.DEEP)
    for x:float in [-.86,.86]:
        apron.rod(X*x+Z*.603+Y,X*x+Z*.603+Y*2.49,.094,Tin.CREAM)
        apron.rod(X*x+Z*.603+Y*1.14,X*x+Z*.603+Y*1.34,.106,Tin.BRASS)
        for n in 3:
            apron.block(Vector3(x*.83,.36+.187*n,.777),Vector3(.291,.074,.071),Tin.CREAM)
    for n in 7:
        var c:=rail if n%2==0 else Tin.CREAM
        var p:=X*.337*(n-3)+Y*2.62
        apron.block(p,Vector3(.335,.171,2.13),c,Basis(X,.193))
        apron.oval(p+Z*1.019-Y*.276,Vector3(.167,.218,.052),c)
    apron.star(Vector3(.0,.587,.803),.411,Tin.HONEY)
    apron.block(Vector3(.0,1.717,-.2),Vector3(.88,1.19,.085),Tin.CREAM)
    apron.star(Vector3(.0,1.772,-.08),.308,rail,6)
    apron.bulb(Vector3(.549,1.21,.54),.131,Tin.HONEY)
    apron.pose=Transform3D.IDENTITY

func install(town,fair)->void:
    if not fair.act or fair.offshore:return
    zone=town.zone
    rail=STALL[zone]
    dye=AISLE[zone]
    var done:=false
    for offset:float in [12.,8.,16.,5.,20.]:
        if _walk(town,fair,offset):
            done=true
            break
    if not done:
        rows.clear()
        return
    _carpet(town)
    _aisle(town)
    var people:=0
    var kiosk:=false
    for i in range(2,rows.size()-2,3):
        var side:float=fair.site_side*(-1. if i%2 else 1.)
        var dir:=rows[i].basis
        var place:=rows[i].origin
        if not kiosk:
            var at:=_rise(town,place+dir.x*side*2.75)
            var face:=Basis.looking_at(dir.x*side-dir.z*.76)
            if town.space(at,1.43) and absf(at.y-place.y)<.331 and town.fits(at,face,Vector3(1.19,1.461,1.02),1.3):
                _booth(Transform3D(face,at-Y*.05))
                town.used(at,1.56)
                town.ground_shade.oval(at,face,Vector2(1.61,1.41),.87)
                kiosk=true
                continue
        if people>=2:continue
        var seat:=_rise(town,place-dir.x*side*1.995)
        if absf(seat.y-place.y)>.26 or not town.space(seat,.58):continue
        var cast:Array=town.crowd.LOCALS[zone]
        var person:int=cast[(fair.key+people*3)%cast.size()]
        town.crowd.add(town,person,seat,fair.station)
        town.used(seat,.67)
        people+=1
    var piece:=apron.fit(town,"Promenade")
    piece.visibility_range_end=103.
    if town.quality<1:piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
