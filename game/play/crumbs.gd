## Riverton's sandwich thieves. One flock serves the whole tram line.
## Only the second bird gets the crust. The others follow her off the kerb.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Course:=preload("res://play/course.gd")
const Y:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SLATE:=Color("474975")
const BAND:=Color("30314d")
const JADE:=Color("16b8a0")
const ROSE:=Color("ea5e45")
const LOAF:=Color("f09e39")
const PIGEONS:=[Color("879bba"),Color("f4ecda"),Color("a68c9e")]
const GRIP:=Vector3(.0,.052,.285)
const HEAD:=Vector3(.0,.116,.151)
const ANKLE:=Vector3(.0,.258,.0)
var sites:Array[Dictionary]=[]
var bodies:Array[Node3D]=[]
var heads:Array[Node3D]=[]
var wings:Array[Node3D]=[]
var crust:MeshInstance3D
var current:=-1
var alarm:=-1.

func _pigeon(k:int,loaf:=true)->void:
    var down:Color=PIGEONS[k%PIGEONS.size()]
    var t:=Tin.new()
    t.oval(O,Vector3(.183,.171,.282),down)
    t.oval(Z*.136+Y*.044,Vector3(.165,.154,.145),SLATE,8,5)
    t.oval(Z*.152+Y*.119,Vector3(.142,.115,.142),JADE,8,5)
    for side:float in [-1.,1.]:
        var foot:=X*.082*side-Y*.258
        t.rod(foot,-Y*.108+X*.062*side,.021,ROSE,5)
        for toe:float in [-1.,1.]:
            t.rod(foot,foot+Z*.088+X*.047*toe,.019,ROSE,5,.01)
    for n in 3:
        var b:=Basis(Y,float(n-1)*.31)*Basis(X,.21)
        t.oval(b*(-Z*.314),Vector3(.063,.028,.168),BAND,6,3,b)
        t.oval(b*(-Z*.372),Vector3(.062,.031,.033),down,6,3,b)
    bodies.append(t.fit(self,"Pigeon"))
    t=Tin.new()
    var hat:=Y*.119+Z*.049
    t.oval(hat,Vector3(.132,.129,.141),SLATE if k!=1 else down)
    t.rod(hat+Z*.114,hat+Z*.248-Y*.034,.048,Tin.HONEY,6,.007)
    for side:float in [-1.,1.]:
        var eye:=hat+X*side*.111+Z*.061+Y*.02
        t.bulb(eye,.044,Tin.HONEY)
        t.bulb(eye+X*side*.018+Z*.014,.034,Tin.INK)
        t.bulb(eye+X*side*.039+Z*.026+Y*.013,.011,Tin.WHITE)
    heads.append(t.fit(bodies[k],"Peck",HEAD))
    if k==1 and loaf:
        t=Tin.new()
        t.block(O,Vector3(.317,.091,.078),LOAF)
        t.block(Y*.007,Vector3(.289,.071,.083),Tin.CREAM)
        for i in 3:
            t.block(X*(i-1)*.082+Y*.046,Vector3(.029,.005,.051),Tin.CREAM,Basis(Y,.24))
        crust=t.fit(self,"Crust")
    for side:float in [-1.,1.]:
        t=Tin.new()
        t.oval(X*side*.146,Vector3(.201,.069,.17),down.darkened(.123),8,4)
        for n in 4:
            var b:=Basis(Y,(.22*n+.21)*side)
            var feather:=X*side*.145+b*X*side*.237
            t.oval(feather,Vector3(.222,.032,.079),BAND,6,3,b)
            t.oval(feather-b*X*side*.109,Vector3(.182,.045,.078),down,6,3,b)
        wings.append(t.fit(bodies[k],"Wing",X*side*.114+Y*.053))

func _spot(town,s:float,side:float)->Dictionary:
    var road:Course=town.r
    var segment:=road.road(s)
    if segment.kind!="lane" or segment.id in Course.TUNNELS or road.is_bridge(s):return {}
    var frame:Basis=town._face(s)
    var positions:=PackedVector3Array()
    for k in 3:
        var at:=s+float(k-1)*.887
        var x:=side*(3.23*road.span+(.81 if k==1 else 1.37))
        var p:Vector3=town.valley.ground(at,x)
        if not town.space(p,.416) or absf(p.y-road.at(at).y)>.53:return {}
        positions.append(p)
    return {"s":s,"points":positions,"side":side,"facing":frame}

func install(town)->void:
    name="SandwichThieves"
    var road:Course=town.r
    var side:=1. if int(town.job.key)%2 else -1.
    var s:=road.start+36.
    while s<road.finish-31.:
        var row:=_spot(town,s,side)
        if row.is_empty():row=_spot(town,s,-side)
        if row.is_empty():
            s+=3.
            continue
        sites.append(row)
        side=-row.side
        s+=58.
    if sites:
        for k in 3:_pigeon(k)
    reset()

func reset()->void:
    current=-1
    alarm=-1.
    hide()

func step(clock:float,s:float,horn:bool)->void:
    var slot:=0
    while slot<sites.size() and sites[slot].s<s-14.:slot+=1
    if slot!=current:
        current=slot
        alarm=-1.
    if slot==sites.size():
        hide()
        return
    var site:=sites[slot]
    var gap:float=site.s-s
    if alarm<.0 and (gap<=10.5 or (gap<27. and horn)):alarm=clock
    var flight:=clock-alarm if alarm>=.0 else -.7
    visible=gap<48. and flight<2.6
    if not visible:return
    for k in 3:
        _pose(site,k,clock,gap,flight)

func _pose(site:Dictionary,k:int,clock:float,gap:float,flight:float)->void:
    var side:float=site.side
    var row:Basis=site.facing
    var t:=maxf(.0,flight-[.269,.152,.361][k])
    var up:=smoothstep(.0,.27,t)
    var flap:=sin(32.*t-.38)
    var forward:=smoothstep(.12,.72,t)
    var offset:=Y*(.016+4.9*t+up*(.049*flap+1.67*t))
    offset-=X*side*(.86*up+smoothstep(.63,1.91,t)*(5.+k))
    offset-=Z*(.56*k+1.94)*t*forward
    var yaw:float=[-2.53,-.76,.89][k]*side
    var angle:=lerp_angle(yaw,-1.39*side,up)
    angle=lerp_angle(angle,-2.84*side,forward)
    var watch:=smoothstep(10.,19.,gap)
    var nibble:=pow(maxf(.0,sin(clock*(5.2+.38*k)+2.*k)),3.)
    var dip:=nibble*watch
    if k==1:dip=lerpf(dip,1.,smoothstep(.0,.128,flight))
    var tilt:=lerpf(dip*.58,-.49,up)
    var pose:=Basis(Y,angle)*Basis(X,tilt)
    # Pivot around the feet, keeping both toes on the pavement.
    offset+=pose*ANKLE
    bodies[k].transform=Transform3D(row*pose,site.points[k]+row*offset)
    var glance:=(1.-dip)*(1.-up)
    heads[k].rotation=Vector3(lerpf(.34*dip,.14,up),.33*sin(clock*3.+k)*glance,.29*(1.-watch)*glance)
    for i in 2:
        var mirror:=float(2*i-1)
        wings[2*k+i].basis=Basis(Y,mirror*1.41*(1.-up))*Basis(Z,mirror*lerpf(-.25,flap*1.04,up))
    if k!=1:return
    if flight<.128:
        # Put the bread where the bill touches at full stretch.
        var ground:=row*Basis(Y,yaw)
        var reach:=Basis(X,.58)*(ANKLE+HEAD+Basis(X,.34)*GRIP)
        crust.transform=Transform3D(ground,site.points[1]+ground*(reach+Y*.016))
    else:
        var bill:=bodies[1].transform*heads[1].transform
        crust.transform=Transform3D(bill.basis*Basis(X,-.92*(1.-up)),bill*GRIP)
