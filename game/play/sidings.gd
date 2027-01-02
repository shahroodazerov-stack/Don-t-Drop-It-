## A slow shunt at each of the six working sidings. Keep wheels on the
## steel when the branch curves. Turn the rods by distance travelled.
extends "res://play/workshop.gd"
const EAST:=PI*.5
const WEST:=-PI*.5
const RADIUS:=20.
var train:Dictionary
var rail:=Vector3.ZERO
var rest:=.0
var reach:=.0
var scale0:=1.
var way:=1.
var smoke:MultiMesh
var footboard:MeshInstance3D
var belt:MultiMesh
var sparks:MultiMesh
var repair:Actor
var wrench:Node3D
var engine:=0
var pumpers:Array[Actor]=[]
var handle:Node3D
var cloud_color:=Color("f8e9ca")

func dress() -> void:
    dye=Color("846958")
    match site.title:
        "Railway halt":platform()
        "Forest line":engine_shed()
        "Mountain tunnel":snow_line()
        "Signal box":crossing()
        "Goods line":ore()
        "Branch line":branch()

func shunt(id:int,track:Vector3,start:float,length0:float,size:float,direction:=1.) -> void:
    rail=track
    rest=start
    reach=length0
    engine=id
    way=direction
    scale0=size
    train=anchor(id,rail+X*rest,scale0,EAST*way)
    train.driven=true

func platform() -> void:
    var at:=Vector3(.0,.392,1.061)
    anchor(697,at,1.,EAST)
    shunt(1214,at,.0,5.881,1.)
    put(1215,-3.563,4.774,.817,.0,.0)
    # A short running board at either end leaves room on the outside
    # of the handlebar. The centre is kept clear for the rocking beam.
    var plank:=Tin.new()
    for side in [-1.,1.]:
        for i in 4:
            plank.block(Vector3(.0,.502,side*(1.211+i*.143)),Vector3(1.653,.088,.139),REED.lightened(.071*(i%2)))
        for x in [-.496,.496]:
            plank.block(Vector3(x,.394,side*1.143),Vector3(.121,.135,.943),IRON)
    footboard=plank.fit(lot,"Clogs")
    footboard.visibility_range_end=94.
    for n in 2:
        var actor:=helper(1085 if n==0 else 1088,.0,.0,.0,"pump",.0,.86)
        pumpers.append(actor)
        staff[-1].call=""
    helper(1089,-2.708,-2.171,.12,"flag",1.357)
    helper(1078,4.262,-2.211,-.38,"lookout",1.357)
    # Suitcases on the platform.
    for k in 10:
        g.block(Vector3(3.26+k*.453,.038,3.968),Vector3(.36,.102,2.909),REED if k%2 else Color("dba262"))
    for i in 3:
        var p:=Vector3(.231+1.016*i,1.353,-2.211)
        g.block(p+Y*.333,Vector3(.926,.664,.51),[Tin.CHERRY,Tin.BLUE,Tin.PINE][i])
        for a in [-.284,.284]:
            g.block(p+Vector3(a,.338,.0),Vector3(.079,.698,.533),PUTTY)
        g.ring(p+Y*.681,.147,.029,.048,BARK,11)

func engine_shed() -> void:
    var at:=Vector3(.0,.383,1.192)
    dye=Color("736458")
    anchor(692,at,1.,EAST)
    shunt(1205,at,.0,3.451,1.,site.side)
    # The back road waits under a half-open timber shed.
    for k in 5:
        var center:=Vector3(3.851*(k-2),.0,-3.079)
        for s in [-1.,1.]:
            var p:Vector3=center+Z*s*2.14
            g.block(p+Y*2.577,Vector3(.189,5.153,.19),BARK)
            g.block(p+Y*.379,Vector3(.37,.762,.387),IRON)
            g.rod(p+Y*4.101,p+Y*5.109-Z*s*.976,.116,REED,6)
    for i in [-1.,1.]:
        g.block(Vector3(.0,5.323,-3.06+i*1.267),Vector3(16.682,.213,2.786),IVY,Basis(X,.275*i))
        g.block(Vector3(.0,4.958,-3.06+i*2.493),Vector3(16.756,.313,.167),REED)
    extra(1209,2.936,-2.754,1.,.357,EAST)
    helper(1101,-5.17,4.237,-.472,"flag")
    # Freshly cut logs, notched chocks and a wedge of exposed end grain.
    for k in 6:
        var p:=Vector3(1.841,.271+(1 if k>3 else 0)*.485,4.521+(k%4-1.5)*.638+(.612 if k>3 else .0))
        var a:=p-X*(3.299+.14*sin(k))
        var b:=p+X*(3.252+.272*cos(k))
        g.rod(a,b,.31,BARK,9)
        for pair in [[a,-1.],[b,1.]]:
            var v:Vector3=pair[0]
            g.rod(v,v+X*pair[1]*.054,.261,REED,9)
            g.rod(v,v+X*pair[1]*.073,.136,PUTTY,8)
    _steam()

func _steam() -> void:
    var wool:=Tin.new()
    wool.oval(O,Vector3(.831,.733,.908),cloud_color,8,5)
    wool.oval(Vector3(-.637,.097,.241),Vector3(.597,.518,.616),cloud_color.darkened(.053),7,4)
    wool.oval(Vector3(.53,.174,-.317),Vector3(.638,.657,.611),cloud_color.lightened(.12),7,4)
    smoke=MultiMesh.new()
    smoke.transform_format=MultiMesh.TRANSFORM_3D
    smoke.mesh=wool.mesh()
    smoke.instance_count=7
    smoke.custom_aabb=AABB(Vector3(-12.,.0,-4.),Vector3(24.,15.,9.))
    var s:=MultiMeshInstance3D.new()
    s.multimesh=smoke
    s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    s.visibility_range_end=91.
    lot.add_child(s)

func snow_line() -> void:
    dye=Color("c5d3db")
    # 698 ends at +6 in model space. It and the dead end share a joint.
    var at:=Vector3(.0,.318,.117)
    anchor(698,at+X*5.531,.922,EAST)
    anchor(695,at-X*5.531,.922,EAST)
    shunt(1211,at,2.313,4.056,.922)
    put(981,-.131,6.334)
    put(984,1.639,6.39)
    helper(1101,-1.513,5.814,.841,"clap")
    helper(1099,1.202,5.441,-.912,"laugh")
    g.rod(Vector3(-3.473,.313,4.75),Vector3(3.31,.313,4.75),.31,BARK)
    for i in 4:
        var tree:=Vector3(i*4.413-6.513,.0,-7.42+.43*sin(i*2.))
        _pine(tree,.78+.14*(i*7%3))
    for i in 6:
        var p:=Vector3(-8.21+(i%3)*1.514,.0,5.879+floorf(i/3.)*2.148)
        g.oval(p,Vector3(1.796,.721+.206*cos(i),1.673),Tin.WHITE,9,5)
    _pine(Vector3(-7.191,.0,6.526),.744)
    _pine(Vector3(8.193,.0,7.613),.733)

func _pine(base:Vector3,size:float) -> void:
    g.rod(base,base+Y*size*3.,.217,BARK)
    for i in 5:
        var p:=base+Y*size*(1.193+1.054*i)
        var radius:=size*(1.946-.218*i)
        g.rod(p,p+Y*size*2.32,radius,Tin.PINE,9,.083)
        g.rod(p+Y*size*.28,p+Y*size*2.511,radius*.891,Color("e3f1ff"),9,.061)
        for k in 7:
            var a:=Basis(Y,TAU*(k/7.+i*.345))
            var b:=a*Basis(Z,.13*sin(k+i))
            g.oval(p+a.x*radius*.712+Y*size*(.284+cos(k*2.46)*.125),Vector3(.331,.138,.42)*radius,
                Color("deebf1"),6,3,b)

func crossing() -> void:
    dye=ROAD
    var at:=Vector3(.0,.369,.091)
    anchor(696,at,.907,EAST)
    shunt(1212,at,.0,5.381,.907,-site.side)
    _rails(at,.907,11.791)
    put(884,-9.731,3.144)
    put(885,4.182,-3.782,.951)
    house(-6.33,-2.151,5.836,3.241,5.794,BARK,PUTTY)
    for i in 3:window(Vector3(-8.059+i*1.702,4.237,-2.057),1.236,1.782,PAPER,true)
    door(Vector3(-5.113,.0,-2.059),1.312,2.626,IVY,true)
    var clock:=Vector3(-6.363,5.814,-1.861)
    g.rod(clock-Z*.626,clock,.914,Tin.PINE,19)
    g.rod(clock,clock+Z*.046,.773,Tin.CREAM,19)
    for i in 12:
        var v:=Basis(Z,i*TAU/12.).y
        g.rod(clock+Z*.082+v*.566,clock+Z*.082+v*.685,.033,BARK,5)
    for a in [Vector3(.11,.489,.0),Vector3(-.36,.174,.0)]:
        g.rod(clock+Z*.096,clock+Z*.096+a,.056,GLASS)
    g.bulb(clock+Z*.11,.086,Tin.RED)
    helper(1089,-5.936,3.483,.278,"flag")
    for a in [-1.,1.]:
        var v:=Vector3(a*7.464,.0,4.049)
        g.rod(v,v+Y*.917,.087,IRON)
        g.bulb(v+Y*.972,.148,Tin.HONEY)
    for n in 25:
        var v:=Vector3(-6.964+n*.578,.873,4.049)
        g.block(v,Vector3(.582,.153,.141),Tin.RED if n%2==0 else Tin.WHITE)

func _rails(at:Vector3,size:float,extent:float) -> void:
    var tie:=.678*size
    var start:=6.*size
    for side in [-1.,1.]:
        var center:Vector3=at+X*(extent+start)*.5*side
        for x0 in [-.724,.724]:
            g.block(center+Z*x0*size-Y*.062,Vector3(extent-start,.124,.128),IRON)
        for i in floori((extent-start)/tie):
            g.block(at+X*side*(start+(i+.55)*tie)-Y*.219,Vector3(tie*.478,.221,3.053*size),BARK)

func ore() -> void:
    var at:=Vector3(.0,.257,.146)
    var unit:=.625
    dye=Color("ae7247")
    anchor(693,at-X*3.75,unit,EAST)
    anchor(699,at+X*5.,unit,EAST)
    shunt(1209,at,.0,5.826,unit)
    put(991,-1.35,5.867,.804,.0,-.47)
    var hut:=Vector3(2.314,.0,-4.037)
    house(hut.x,hut.z,6.952,4.435,3.718,BARK,REED)
    door(hut-X*1.431,1.308,2.615,Tin.PINE,true)
    window(hut+X*1.331+Y*2.084,2.318,1.644,PAPER,true)
    for n in 4:
        var p:=Vector3(-5.2+1.015*cos(n),.0,-7.+2.11*sin(n))
        g.oval(p,Vector3(2.041,1.661+n*.39,1.95),BARK.lightened(.161*n),8,6)
    # Sloped conveyor from the pit. The miner receives what rolls off.
    for side in [-1.,1.]:
        g.rod(Vector3(-6.,4.,4.552+side*.467),Vector3(-2.38,1.698,5.54+side*.467),.09,Tin.HONEY)
        g.rod(Vector3(-6.,4.,4.552+side*.467),Vector3(-6.,.0,4.552+side*.467),.146,BARK)
    for i in 10:
        var at0:=Vector3(-6.,4.,4.552).lerp(Vector3(-2.38,1.698,5.54),i/9.)
        g.rod(at0-Z*.451,at0+Z*.451,.178,IRON,7)
    # Crystals roll off the last roller into the mine car.
    var stones:=Tin.new()
    stones.oval(O,Vector3(.376,.283,.329),IRON,7,4)
    stones.oval(Vector3(.096,.154,.091),Vector3(.273,.217,.291),REED,6,4)
    stones.rod(X*.153,Y*.392+X*.361,.117,Tin.HONEY,6,.039)
    belt=_many(stones,"Ore",4)
    var brace:=Vector3(-6.161,.0,4.583)
    g.block(brace+Y*4.397,Vector3(1.316,.856,1.43),IRON)
    g.block(brace+Y*4.818,Vector3(1.581,.162,1.667),Tin.HONEY)
    helper(1103,.283,5.629,-1.14,"pump")
    crate(Vector3(3.222,.0,6.114),1.71)
    crate(Vector3(4.811,.0,6.063),.983)
    crate(Vector3(4.69,.0,7.1),1.093)

func branch() -> void:
    dye=Color("a57463")
    var size:=.894
    var at:=Vector3(7.65367*size,.322,-2.371)
    anchor(691,at,size,EAST+PI/8.)
    shunt(1213,at,.0,3.337*size,size)
    bench(.0,3.872,6.022,2.746,1.082,IRON)
    put(168,-1.41,3.721,.846,1.082)
    put(142,1.268,3.91,.81,1.082)
    put(447,1.212,3.646,1.,3.997)
    for i in [-2.826,2.826]:
        g.block(Vector3(i,2.163,3.116),Vector3(.21,4.33,.216),IRON)
    g.block(Vector3(.0,4.311,3.38),Vector3(6.22,.228,1.12),IRON)
    # Tin offcuts in the basket are being tack-welded into a crash guard.
    helper(1105,-3.747,4.01,1.183,"lookout")
    repair=helper(1072,1.249,2.47,.046,"polish")
    staff[-1].call=""
    var stick:=Tin.new()
    stick.block(O,Vector3(.191,.153,.483),IRON)
    stick.rod(Z*.18,Z*.598,.038,Tin.HONEY,6,.022)
    stick.rod(Z*.585,Z*.628,.081,Tin.LIGHT)
    wrench=stick.fit(lot,"WeldingRod")
    var ember:=Tin.new()
    ember.rod(O,Y*.264,.044,Tin.HONEY,5,.008)
    ember.bulb(O,.053,Tin.LIGHT)
    sparks=_many(ember,"Sparks",14)
    # A slatted rack of wheels and a drum of coiled wire on opposite ends.
    var stack:=Vector3(-5.944,.0,2.74)
    g.block(stack+Y*.256,Vector3(2.871,.512,1.024),IRON)
    for k in 5:
        g.pose=Transform3D(Basis(Y,.931),stack+X*(k-2)*.513+Y*1.019)
        g.ring(O,.57,.124,.193,GLASS,15)
        for i in 4:g.rod(O,Basis(Z,i*PI*.5).y*.461,.042,Tin.BRASS,6)
        g.rod(-Z*.124,Z*.125,.116,Tin.BRASS)
    g.pose=Transform3D.IDENTITY
    var coil:=Vector3(5.432,.872,3.321)
    g.rod(coil-Z*.67,coil+Z*.68,.571,Tin.RED,14)
    for a in [-1.,1.]:
        var disk:Vector3=coil+Z*a*.716
        g.rod(disk,disk+Z*a*.131,.869,REED,14)
        g.rod(disk+Z*a*.137,disk+Z*a*.169,.22,GLASS)
    for k in 11:
        var v:=coil+Z*.112*(k-5)
        g.rod(v,v+Z*.102,.657,Tin.BRASS.lightened(.137*(k%2)),12)

func _tip(t:float) -> void:
    for i in 4:
        var u:=fposmod(t*.357+i*.25,1.)
        var p:=Vector3(-6.12,4.53,4.552).lerp(Vector3(-2.38,2.187,5.54),minf(1.,u/.78))
        var hop:=maxf(.0,(u-.78)/.22)
        p+=Vector3(1.226*hop,.244*hop-1.24*hop*hop,.37*hop)
        var scale1:=1.-smoothstep(.891,1.,u)
        belt.set_instance_transform(i,Transform3D(Basis(Z,-u*10.).scaled(Vector3.ONE*maxf(.01,scale1)),p))

func _weld(t:float,hail:bool) -> void:
    var pos:=Vector3(1.361+cos(t*2.3)*.212,1.483,3.617)
    var clear:=.8 if hail else .0
    wrench.transform=Transform3D(Basis(X,.317-clear),pos-Z*.589+Y*(.16+clear*.58))
    for s in [-1.,1.]:
        var grip:=wrench.transform*Vector3(s*.127,.0,s*.094)
        repair.reach("_L" if s<.0 else "_R",repair.transform.affine_inverse()*grip)
    var hot:=sin(3.17*t)+sin(8.*t)*.26>-.19 and not hail
    sparks.visible_instance_count=14 if hot else 0
    if not hot:return
    for i in 14:
        var angle:=TAU*i/14.
        var u:=fposmod(t*(2.263+i*.126)+i*.385,1.)
        var basis0:=Basis(Y,angle)*Basis(Z,.467+.961*sin(i*1.216))
        var position0:=pos+basis0.y*u*.837-Y*u*u*.681
        sparks.set_instance_transform(i,Transform3D(basis0.scaled(Vector3.ONE*maxf(.008,1.-u)),position0))

func move(t:float,hail:bool,_view:Vector3) -> void:
    var speed:=.82 if engine==1214 else .58
    var x:=rest+reach*sin(t*speed)
    var at:=rail+X*x
    var turn:=EAST*way
    if engine==1213:
        # The mid point of the chord through the two axles, not a
        # point on the curve. Measure the wheelbase at the bogie pins.
        var u:=PI/8.-x/(RADIUS*scale0)
        var half:=float(town.db.assets[engine].pivots.FrontBogie[2])
        var radius:=sqrt(RADIUS*RADIUS-half*half)
        at+=Basis(Y,EAST+PI/8.)*Vector3(RADIUS-radius*cos(u),.0,-radius*sin(u))*scale0-X*x
        turn=EAST+PI/8.-u
    var local:=Transform3D(Basis(Y,turn).scaled(Vector3.ONE*scale0),at)
    var car:Node3D=train.node
    car.transform=lot.transform*local
    train.machines.cycle(car,t*.911,x*way/scale0)
    if smoke:
        for i in 7:
            var f:=fposmod(i/7.+.53*t,1.)
            var past:=rest+reach*sin((t-f/.53)*speed)
            var p:=rail+X*(past+way*(2.643-f*f*2.672+.26*f*sin(t*1.02+i)))+Y*(4.267+f*5.617)+Z*(f*.843)
            var radius:=.286+f*.834
            radius*=1.-smoothstep(.82,1.,f)
            if hail:radius*=1.39
            smoke.set_instance_transform(i,Transform3D(Basis(Z,f*1.537).scaled(Vector3.ONE*maxf(.014,radius)),p))
    if footboard:footboard.transform=local
    if belt:_tip(t)
    if sparks:_weld(t,hail)
    for k in pumpers.size():
        var actor:=pumpers[k]
        var sign0:=1. if k==0 else -1.
        if not handle:handle=car.find_child("Pump",true,false)
        var push:=handle.global_transform
        var grip:=push*Vector3(.0,.0,sign0*1.033)
        var dip:=smoothstep(.46,1.117,grip.y-car.position.y-.54)
        actor.position=at+X*sign0*1.313+Y*.546
        actor.basis=Basis(Y,-sign0*EAST).scaled_local(Vector3(.88,.719+.214*dip,.88))
        var p:=actor.global_transform.affine_inverse()*push
        for n in [-1.,1.]:
            actor.reach("_L" if n<0. else "_R",p*Vector3(-n*.399*sign0,.0,sign0*1.033))
