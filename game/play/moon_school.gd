## Robot pilot school. A drop tower puts a packing job to the test.
## At the other end of the range a magnet makes a very expensive mess.
extends "res://play/workshop.gd"

const SPANS:={
    "Test bench":Vector2(7.862,4.12),
    "Magnet lab":Vector2(7.961,4.291)
}
const CERAMIC:=Color("e6e6cf")
const OXIDE:=Color("cf4235")
const STORM:=Color("37587b")
const SEA:=Color("21968b")
const SUN:=Color("ffb62f")
const DEEP:=Color("19243e")
const ICE:=Color(.18,.93,1.,.17)
const JUMP:=Vector3(-1.365,.0,-1.183)
const HEIGHT:=2.433
const LAUNCH:=1.246
const MAGNET:=Vector3(1.872,.0,-1.148)
const SCALE:=1.244
const DESK:=Vector3(-4.547,1.019,1.256)
var child:Node3D
var patient:Actor
var crown:Node3D
var face:Node3D
var tubes:MultiMesh
var screws:MultiMesh
var tools:Array[Dictionary]=[]
var shock:Node3D
var burst:=-5.
var chute:Dictionary
var spring:Dictionary
var deck:Dictionary
var wheel:Dictionary
var switch:Dictionary
var balloons:Dictionary
var magnet:Dictionary

func dress() -> void:
    dye=Color("51566a")
    if site.title=="Test bench":_tower()
    else:_lab()
    child=extra(352,.0,.0,1.,1.)
    # Paint a pair of outsize earphones and a knitted cap, with an
    # aeroplane cockade on either side. The pompom has its own spring.
    var cap:=Tin.new()
    cap.oval(Y*.624,Vector3(.518,.323,.429),OXIDE)
    cap.rod(Y*.551,Y*.654,.539,CERAMIC,14)
    cap.star(Vector3(.0,.687,.435),.131,SUN)
    for s:float in [-1.,1.]:
        cap.rod(X*(s*.395)+Y*.383,X*(s*.587)+Y*.383,.244,STORM,14)
        cap.rod(X*(s*.587)+Y*.383,X*(s*.622)+Y*.383,.196,CERAMIC,14)
        cap.rod(X*(s*.622)+Y*.383,X*(s*.634)+Y*.383,.132,OXIDE,14)
    face=child.find_child("Head",true,false) as Node3D
    cap.fit(face,"FoldOver")
    var tip:=Tin.new()
    tip.rod(O,Y*.137,.067,OXIDE)
    tip.bulb(Y*.183,.158,SUN)
    crown=tip.fit(face,"Pompom",Y*.873)
    for s:float in [-1.,1.]:
        var p:=Vector3(s*(w-.431),.015,-h+.427)
        g.block(p+Vector3(-s*(w-.431),.0,.0),Vector3((w-.431)*2.,.02,.069),CERAMIC)
        g.block(Vector3(p.x,.015,.0),Vector3(.069,.022,(h-.427)*2.),CERAMIC)
        for i in 3:
            var post:=p+Z*(h-.427)*i
            g.rod(post,post+Y*.803,.084,STORM)
            g.rod(post+Y*.533,post+Y*.728,.091,OXIDE)
            g.bulb(post+Y*.82,.131,ICE)

func _tower()->void:
    path(-4.603)
    # Measuring rule with a sliding pointer. This corresponds to the
    # real height of the robot rather than the outside of the chute.
    var p:=JUMP+X*1.995-Z*.986
    g.rod(p,p+Y*4.986,.201,STORM)
    g.rod(p+Y*4.972,p+Y*5.307,.183,SUN)
    g.bulb(p+Y*5.338,.208,Tin.LIGHT)
    for i in 8:
        var mark:=p+Y*(i*.576+.349)
        g.block(mark,Vector3(.567,.579,.162),OXIDE if i%2 else CERAMIC)
        for j in 4:
            var width:=.32 if not j else .13
            g.block(mark+Vector3(.283-width*.5,.144*j-.25,.213),Vector3(width,.031,.041),DEEP)
    for i in 3:
        var edge:=p+Y*(i*1.733+.614)
        g.star(edge+Z*.212,.207,SUN,5,.075)
    var pointer:=Tin.new()
    pointer.cut(PackedVector2Array([Vector2(-.529,0.),Vector2(.116,.248),Vector2(.116,-.248)]),Z*.328,.842,.103,SUN)
    pointer.block(Vector3(.149,.0,.0),Vector3(.228,.084,.694),STORM)
    pointer.rod(-Y*.093,Y*.093,.34,STORM)
    var pin:=pointer.fit(lot,"HighWater",p)
    var bolt:=Tin.new()
    bolt.bulb(O,.178,Tin.LIGHT)
    tubes=_many(bolt,"Up",10)
    # Drive spring, a test stand for the pack, and the three-axis rig.
    for pos:Vector3 in [JUMP,Vector3(4.799,.0,-1.497)]:
        g.rod(pos-Y*.011,pos+Y*.119,1.915,DEEP,24)
        g.rod(pos+Y*.116,pos+Y*.128,1.751,OXIDE,24)
        g.rod(pos+Y*.122,pos+Y*.164,1.67,STORM,24)
        for j in 18:
            var ring:=pos+Basis(Y,TAU*j/18.)*Vector3(1.795,.14,.0)
            g.rod(ring,ring+Y*.031,.043,SUN)
    spring=anchor(182,JUMP+Y*.164,LAUNCH)
    spring.attached=true
    spring.pin=pin
    chute=anchor(184,JUMP+Y*3.6)
    chute.attached=true
    var base:=Vector3(4.799,.171,-1.497)
    deck=anchor(190,base,2.224)
    deck.attached=true
    wheel=anchor(187,base+Y*.536,1.627)
    wheel.attached=true
    var pack:=Vector3(-5.631,.0,-1.192)
    g.block(pack+Y*.452,Vector3(2.54,.901,1.925),STORM)
    g.block(pack+Y*.851,Vector3(2.554,.12,1.944),SUN)
    g.block(pack+Y*.964,Vector3(2.418,.148,1.813),DEEP)
    put(181,pack.x,pack.z,1.287,1.041,PI*.5)
    for side:float in [-1.,1.]:
        g.rod(pack+Y*1.258+Z*.506*side,pack+Y*2.516,.061,SUN)
        g.block(pack+Y*1.161+Z*.406*side,Vector3(1.823,.233,.234),CERAMIC)
        g.block(pack+Y*.475+X*.732*side+Z*.973,Vector3(.86,.165,.039),ICE)
    for i in 2:
        var p0:=Vector3(3.556,.012,3.116+i*.267)
        g.block(p0,Vector3(6.026,.021,.081),SUN)
        for j in 3:
            g.block(Vector3(-2.743-j*.676,.012,3.074+i*.315),Vector3(.477,.02,.108),CERAMIC,Basis(Y,(-1.+i*2.)*.762))
    balloons=anchor(180,pack+Y*2.315,1.256)
    balloons.attached=true
    patient=helper(1106,-3.438,1.415,.66,"lookout",.0,1.11)
    helper(1105,4.317,2.201,-.719,"polish")
    bench(2.472,1.595,2.21,1.091,.952,SEA)
    switch=put(185,2.327,1.603,1.323,.956,-.19)
    switch.attached=true

func _test(t:float,hail:bool)->void:
    # Compression, ballistic release, reef the canopy open, then float.
    var clock:=fposmod(t,5.043)
    var lift:=clampf(clock/1.072,.0,1.)
    var fall:=clampf((clock-1.072)/2.634,.0,1.)
    var pop:=smoothstep(.614,1.147,clock)*(1.-smoothstep(3.741,4.481,clock))
    var hit:=sin(PI*smoothstep(3.619,4.196,clock))
    var pull:=smoothstep(4.37,4.913,clock)-smoothstep(.0,.063,clock)+1.
    var compression:=.126*sin(PI*clampf(clock/.209,.0,1.))-.18*(hit+pull)
    var rise:=HEIGHT*lift*(2.-lift)*(1.-fall*(1.24-.24*fall))
    var base:=.178+LAUNCH*1.137
    var height:=base+rise+LAUNCH*(compression if compression<=.0 else .0)
    var pitch:=.219*sin(t*6.846)*pop+.113*hit
    var open:=.138+.914*pop
    var n:=(height-base)/HEIGHT
    var at:=JUMP+Vector3(.231*pop*sin(t*4.1),height,.206*pop)
    var spin:=Basis(Z,pitch)*Basis(Y,.189*sin(t*3.453))
    child.transform=lot.transform*Transform3D(spin.scaled(Vector3.ONE*1.004),at)
    _robot(t,hail,n,sin(t*5.291))
    patient.turn=Vector2(.52,.473*n)
    patient.mood="Gasp" if hit>.23 else "Grin"
    spring.pin.position.y=height
    tubes.visible_instance_count=clampi(roundi(n*10.),0,10)
    for i in tubes.visible_instance_count:
        var pos:=JUMP+Vector3(2.519,base+.258*i,-1.172)
        tubes.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
    if not chute.has("node"):return
    var turn:=spin*Basis(X,PI*.5)
    var fix:=at+spin*Vector3(.0,.956,-.326)
    var scale0:=Vector3(open,open,.174+.553*pop)
    chute.node.transform=lot.transform*Transform3D(turn.scaled_local(scale0),fix-turn*(Vector3(.0,.94,.0)*scale0))
    chute.node.visible=pop>.012
    Motion.pose(spring.node,town.db.assets[182],"Launch",compression)
    Motion.pose(balloons.node,town.db.assets[180],"Bunch",17.*sin(t*2.721))
    Motion.pose(switch.node,town.db.assets[185],"Switch",-60.*pull)
    Motion.pose(deck.node,town.db.assets[190],"Turn",t*93.1)
    wheel.node.basis=site.frame*Basis(Y,t*1.625).scaled(Vector3.ONE*1.627)
    Motion.pose(wheel.node,town.db.assets[187],"Gimbal",t*124.)
    Motion.pose(wheel.node,town.db.assets[187],"Inner",t*210.)
    Motion.pose(wheel.node,town.db.assets[187],"Rotor",t*339.)

func _robot(t:float,hail:bool,fright:float,lean:float)->void:
    Motion.pose(child,town.db.assets[352],"Head",32.*lean if not hail else 11.*cos(t*8.67))
    crown.basis=Basis(Z,.275*sin(t*6.481)+.259*lean-.369*fright)
    for s:float in [-1.,1.]:
        var lift:=.47*fright+.426+sin(s*PI*.5+t*11.)*(.182+.33*fright)
        if hail:lift=1. if s>0. else sin(t*13.)*.5+.5
        Motion.pose(child,town.db.assets[352],"Arm_L" if s<0. else "Arm_R",24.-87.*lift)

func move(t:float,hail:bool,_view:Vector3)->void:
    if site.title=="Test bench":_test(t,hail)
    else:_bounce(t,hail)

func _lab()->void:
    path(-.871,1.341)
    var door0:=Vector3(-5.708,.0,-2.258)
    put(729,door0.x,door0.z,.916)
    bench(DESK.x,DESK.z,4.994,1.172,DESK.y,STORM)
    for i in 4:
        var part:=put([134,135,136,154][i],DESK.x+(i-1.5)*1.116,DESK.z,1.218,DESK.y+.021,(-1.+i)*.281)
        part.attached=true
        tools.append(part)
    # Follow the motion with a lighted U tube on the floor.
    magnet=anchor(1261,MAGNET,SCALE)
    magnet.driven=true
    magnet.attached=true
    for k in 2:
        var sign0:=-1.+2.*k
        var pos:=MAGNET+X*sign0*3.527
        var color:=OXIDE if k==0 else SEA
        g.block(pos-Y*.09,Vector3(2.717,.229,4.238),DEEP)
        for j in 7:
            var t:=j*.35
            g.block(pos+Vector3(-1.072+t,.036,1.956),Vector3(.214,.02,.293),color,Basis(Y,.291))
        for j in 2:
            var at:=pos+Z*(-.367+.753*j)+X*(2.106*sign0)
            g.rod(at,at+Y*4.016,.102,STORM)
            g.rod(at+Y*4.016,at+Y*4.32,.132,ICE)
            g.bulb(at+Y*4.412,.193,SUN)
            for i in 6:
                var edge:=at+Y*(i*.587+.301)
                g.rod(edge,edge+Y*.246,.146,color)
        var plate:=MAGNET+X*(2.682*sign0)+Y*.026+Z*3.694
        g.block(plate,Vector3(3.188,.031,.679),DEEP)
        for j in 3:
            var p:=plate+X*(-1.+j)
            g.block(p+Y*.021,Vector3(.521,.021,.092),CERAMIC)
            if k:g.block(p+Y*.021,Vector3(.092,.019,.52),CERAMIC)
    var bolt:=Tin.new()
    bolt.rod(-Y*.172,Y*.155,.061,Tin.BRASS,6)
    bolt.rod(Y*.127,Y*.227,.133,SUN,6)
    bolt.rod(-Y*.118,Y*.031,.098,CERAMIC,6)
    screws=_many(bolt,"Washers",39)
    var tube:=Tin.new()
    tube.rod(-X*.109,X*.109,.043,ICE,4)
    tubes=_many(tube,"Field",54)
    var stripe:=Tin.new()
    for i in 13:
        var dir:=Basis(Z,TAU*i/13.)
        stripe.pose=Transform3D(dir,O)
        var pts:=PackedVector2Array([Vector2(-.145,1.649),Vector2(.177,1.975),Vector2(.047,2.022),
            Vector2(.374,2.614),Vector2(-.147,2.),Vector2(-.013,1.963)])
        stripe.cut(pts,Z*.734,1.,.039,Tin.LIGHT if i%2 else SUN)
    shock=stripe.fit(lot,"Ouch")
    patient=helper(1107,-5.321,2.653,1.31,"gasp",.0,1.14)
    helper(1066,6.141,1.756,-1.024,"worry")
    extra(146,-6.279,-.016,.941,.0,.083)

func _bounce(t:float,hail:bool)->void:
    var clock:=t*1.815
    if hail:burst=t
    var beat:=fposmod(t,6.731)
    var field:=smoothstep(.38,1.,beat)*(1.-smoothstep(4.621,5.694,beat))
    var push:=1.-smoothstep(.0,.756,t-burst)
    var tilt:=sin(clock)
    var jump:=absf(cos(clock))
    var side:=clampf(tilt*1.262,-1.,1.)
    var center:=MAGNET+Vector3(.943*side,1.213+.231*tilt+.508*jump+.67*push,.236*sin(.631*clock))
    var frame:=Basis(Z,.356*side)*Basis(Y,.31*sin(t*3.31))
    child.transform=lot.transform*Transform3D(frame.scaled(Vector3.ONE*1.161),center)
    _robot(t,hail,1.,-side)
    shock.visible=absf(tilt)>.877 or push>.123
    if shock.visible:
        var pos:=center+frame.y*1.079
        var s:=maxf(push,smoothstep(.884,.964,absf(tilt)))
        shock.transform=Transform3D(Basis(Z,.173*sin(14.*clock)).scaled(Vector3.ONE*(.294+.404*s)),pos)
    patient.turn=Vector2(.364,.164+.077*tilt)
    if not magnet.has("node"):return
    for i in 4:
        Motion.pose(magnet.node,town.db.assets[1261],"Pole"+str(i),t*(-192. if i%2 else 181.))
        var part:=tools[i]
        var box:Dictionary=town.db.assets[part.id]
        var offset:=Library.vector(box.minimum)+Library.vector(box.size)*Vector3(.5,.0,.5)
        var base:=Vector3(part.x,part.floor+.009,part.z)
        var up:=pow(field,.788+.381*i)
        var to:=MAGNET+Vector3(cos(t*2.+i*PI*.5)*1.612,2.092+1.483*sin(t*2.+i*PI*.5),1.629)
        var go:=base.lerp(to,up)+Y*3.061*sin(up*PI)
        var basis:=Basis(Z,beat*2.733*up)*Basis(Y,part.angle+up*i)
        var axes:=basis.scaled(Vector3.ONE*part.size)
        part.node.transform=lot.transform*Transform3D(axes,go-axes*offset)
    for i in 39:
        var turn:=t*(1.743+.292*(i%5))+i*2.499
        var radial:=2.061+.844*sin(5.713*i)+push*1.92
        var aim:=Vector3(radial*cos(turn),1.902+radial*.607*sin(turn),1.33*cos(i*5.676))
        var rest:=Vector3((i-19)*.171,.084,3.122+sin(i*5.361)*.31)
        var at:=MAGNET+rest.lerp(aim,field)+Y*(2.791*sin(field*PI)+push)
        screws.set_instance_transform(i,Transform3D(Basis(Z,PI*.5+(beat*2.633+sin(i))*field)*Basis(Y,turn),at))
    for i in 54:
        var row:=i/18
        var a:=(fposmod(float(i%18)+t*8.616,18.)/18.)*PI
        var up:=.431+.679*row
        var pos:=MAGNET+Vector3(cos(a)*2.731,2.093+sin(a)*up,.871-row*.984)
        var b:=-atan2(cos(a)*up,sin(a)*2.731)
        tubes.set_instance_transform(i,Transform3D(Basis(Z,b),pos))
