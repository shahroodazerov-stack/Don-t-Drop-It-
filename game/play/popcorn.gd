## An enamel popper bolted to the tailgate, belt driven from the crank
## on the cart. The hot part of the scale follows the actual ticket.
extends "res://play/perch.gd"
const Motion:=preload("res://inspection/motion.gd")
const AXLE:=Vector3(.423,.668,.04)
const TUB:=Vector3(-.54,.133,.04)
const SCALE:=3.976
const SHOT:=32
var hand:MeshInstance3D
var sign0:MeshInstance3D
var rim:MeshInstance3D
var kernels:MultiMeshInstance3D
var soot:MultiMeshInstance3D
var serve:MultiMeshInstance3D
var salt:PackedVector3Array=[]
var hot_mark:=.61
var extra:=.81

func assemble()->void:
    var d:=Tin.new()
    d.rod(AXLE-Y*.676-Z*.034,AXLE,.087,STEEL)
    d.rod(AXLE-Z*.126,AXLE,.523,Tin.RED,32)
    d.rod(AXLE-Z*.005,AXLE+Z*.075,.498,BLACK,32)
    d.ring(AXLE+Z*.066,.511,.049,.064,RIM,32)
    d.rod(AXLE+Z*.072,AXLE+Z*.077,.452,Tin.CREAM,36)
    for i in 46:
        var p:=AXLE+Z*.081
        var a:=Y.rotated(Z,SCALE*(.5-float(i)/46.))
        var b:=Y.rotated(Z,SCALE*(.5-float(i+1)/46.))
        var f:=(i+.5)/46.
        var ink:=STEEL
        if f>=extra:ink=Tin.HONEY
        elif f>=hot_mark:ink=Tin.PINE
        d.panel(p+a*.433,p+b*.433,p+b*.232,p+a*.232,ink)
        if i%4==0:d.rod(p+a*.163,p+a*.228,.014,OXIDE,6)
    d.star(AXLE-Y*.203+Z*.088,.108,Tin.RED,5,.017)
    d.rod(TUB-Y*.142,TUB,.227,STEEL,9)
    # Striped paper cone, open at the top. The first six scoops
    # sit just below the rim. The last two spill over the top.
    for i in 18:
        var a:=Z.rotated(Y,TAU*i/18.)
        var b:=Z.rotated(Y,TAU*(i+1)/18.)
        d.panel(TUB+a*.257,TUB+b*.257,TUB+b*.443+Y*.699,TUB+a*.443+Y*.699,
            Tin.RED if i%2 else Tin.WHITE)
        d.rod(TUB+a*.439+Y*.699,TUB+b*.439+Y*.699,.033,Tin.CREAM,6)
    d.rod(TUB+Y*.505,TUB+Y*.543,.377,OXIDE,18)
    d.fit(self,"Kettle and pail")
    d=Tin.new()
    d.rod(-Y*.088,Y*.428,.064,Tin.CHERRY,7,.018)
    d.rod(-Z*.044,Z*.033,.107,BLACK,12)
    d.rod(Z*.031,Z*.069,.073,Tin.HONEY,10)
    hand=d.fit(self,"Pressure",AXLE+Z*.134)
    d=Tin.new()
    d.star(O,.157,Tin.LIGHT,5,.042)
    sign0=d.fit(self,"Butter",AXLE+Vector3(.339,.518,.037))
    d=Tin.new()
    d.ring(O,.554,.037,.037,Tin.SEA,32)
    rim=d.fit(self,"Ready",AXLE+Z*.019)
    d=Tin.new()
    d.oval(O,Vector3(.083,.078,.082),Tin.HONEY,6,4)
    d.bulb(Vector3(.04,.063,.0),.078,Tin.WHITE)
    d.bulb(Vector3(-.043,.008,-.059),.066,Tin.CREAM)
    d.bulb(Vector3(-.045,-.033,.05),.079,Tin.WHITE)
    var piece:=d.mesh()
    kernels=_tray("Popping",piece)
    serve=_tray("First row",piece)
    for i in SHOT:
        var a:=2.4*i
        var r:=.279*sqrt(fposmod(i*.6141,1.))
        var position0:=TUB+Vector3(r*cos(a),.559+.345*i/SHOT-.09*(r/.28),r*sin(a))
        serve.multimesh.set_instance_transform(i,Transform3D(Basis(Y,a),position0))
        salt.append(Vector3((1.13+cos(i*1.117)*.609)*signf(cos(a)),3.27+1.359*cos(i*1.193),.99+sin(i*.621)*.653))
    d=Tin.new()
    d.oval(O,Vector3(.11,.128,.119),Color("57494c"),7,5)
    d.bulb(Y*.12,.091,Color("7f7271"))
    soot=_tray("Burnt",d.mesh())

func _tray(title:String,model:Mesh)->MultiMeshInstance3D:
    var node:=MultiMeshInstance3D.new()
    node.name=title
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.mesh=model
    mm.instance_count=SHOT
    mm.visible_instance_count=0
    node.multimesh=mm
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(node)
    return node

func tick(d,rig,t:float)->void:
    place(rig)
    var q=d.twist.errand
    var points:float=q.progress
    var since:float=d.time-q.cooked
    var kick:=.0
    if since<=.72:
        kick=sin(since/.72*PI)
        points=maxf(points,1.-smoothstep(.0,.297,since))
    hand.rotation.z=SCALE*(.5-points)
    rim.visible=q.cue()
    sign0.visible=q.progress>=extra
    if sign0.visible:sign0.rotation.z=sin(13.*t)*.223
    serve.multimesh.visible_instance_count=mini(SHOT,4*q.good)
    Motion.pose(rig.cargo,rig.item,"Crank",d.trip*39.)
    Motion.pose(rig.cargo,rig.item,"Kettle",clampf(kick*46.+(sin(t*24.)+1.)*q.risk*5.,.0,48.))
    kernels.visible=false
    soot.visible=false
    if since>1.307:return
    var burnt:bool=q.batch==0
    var tray:=soot if burnt else kernels
    tray.visible=true
    var total:=SHOT if q.batch==2 else 16
    # The red striped canopy stays on the cart. Throw through its
    # open sides, starting just outside the two pairs of uprights.
    var head:=to_local(rig.cargo.global_transform*Vector3(.0,1.335,-.051))
    var count:=0
    for i in total:
        var age0:=since-.012*i
        if age0<.0:break
        var from:=head+Vector3(signf(salt[i].x)*.613,.0,.116*sin(i))
        var at:=from+salt[i]*age0
        var scale0:=.76+fposmod(i*.183, .62)
        if burnt:
            at=from+Vector3(sin(i*2.11)*(.23+age0*.29),age0*1.63,age0+.31*cos(i))
            scale0*=.5+age0*1.683
        else:
            at.y-=5.82*age0*age0
            at.z+=age0*age0*(1.24+.074*maxf(.0,d.v))
        if at.y<.0:continue
        scale0*=smoothstep(.0,.05,age0)*(1.-smoothstep(.576,.878,age0))
        if scale0<.01:continue
        var rotate:=Basis(Y,i+age0*5.)*Basis(Z,age0*7.).scaled(Vector3.ONE*scale0)
        tray.multimesh.set_instance_transform(count,Transform3D(rotate,at))
        count+=1
    tray.multimesh.visible_instance_count=count
