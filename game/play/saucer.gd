## Rocket Ridge tracking station. Somebody is eating holes in the moon.
## The dish follows the saucer. A honk gets a very definite answer.
extends "res://play/workshop.gd"
const SPANS:={"Radar works":Vector2(8.416,4.349)}
const BOOM:=Vector3(-4.827,.0,-1.053)
const RACK:=Vector3(3.823,.0,-1.83)
const PALE:=Color("feefb9")
const BEET:=Color("bd3e44")
const INK:=Color("212643")
const FLARE:=Color("ec8239")
const EGG:=Color("419994")
const GLINT:=Color(.244,.984,.84,.312)
const MOUSE:=Color("ab6653")
var dish:Dictionary
var fan:Dictionary
var arm:Dictionary
var ship:Node3D
var guest:Node3D
var paw:Node3D
var cap:Node3D
var meter:MultiMesh
var radio:MultiMesh
var tin:MultiMesh
var technician:Actor
var heard:=-10.

func dress()->void:
    dye=Color("524754")
    path(2.741)
    dish=anchor(1264,BOOM,1.191)
    dish.driven=true
    dish.attached=true
    put(891,6.827,-3.298,.803,.0,-.166)
    g.rod(BOOM-Y*.05,BOOM+Y*.123,1.934,INK,20)
    g.rod(BOOM+Y*.118,BOOM+Y*.151,1.741,FLARE,20)
    for i in 11:
        var p:=BOOM+Vector3(2.189*cos(i*.287),.027,2.189*sin(i*.287))
        g.block(p,Vector3(.294,.044,.352),PALE,Basis(Y,-i*.287))
    # An enormous cathode ray oscilloscope, with a pulley and a cooling fan.
    g.block(RACK+Y*.289,Vector3(5.613,.551,2.39),INK)
    g.block(RACK+Y*1.45,Vector3(5.31,2.631,2.156),EGG)
    g.block(RACK+Y*2.751,Vector3(5.483,.104,2.213),PALE)
    var screen:=RACK+Vector3(-.743,1.772,1.107)
    g.block(screen,Vector3(3.329,1.463,.072),INK)
    g.block(screen+Z*.046,Vector3(3.166,1.309,.041),Tin.PINE)
    for i in 12:
        g.block(screen+Vector3((i-5.5)*.263,.0,.093),Vector3(.011,1.309,.013),SEA_GRID)
    for j in 5:
        g.block(screen+Vector3(.0,(j-2)*.265,.093),Vector3(3.166,.011,.014),SEA_GRID)
    for i in 9:
        var p:=screen+Vector3((i-4)*.356,-1.023,.0)
        g.rod(p,p+Z*.131,.128,INK)
        g.rod(p+Z*.129,p+Z*.182,.076,FLARE if i%2 else Tin.LIGHT)
    var line:=Tin.new()
    line.block(O,Vector3(.108,.114,.073),GLINT)
    meter=_many(line,"Scope",31)
    var hull:=RACK+Vector3(1.746,1.568,1.214)
    g.rod(hull-Z*.187,hull+Z*.057,.86,INK,18)
    for i in 9:
        var edge:=hull+Z*.513
        var end:=Basis(Z,(i*TAU)/18.)*X*.842
        g.rod(edge-end,edge+end,.021,PALE)
    g.ring(hull+Z*.514,.849,.071,.111,FLARE,18)
    fan=anchor(472,hull-Y*.777+Z*.275,2.479)
    fan.attached=true
    anchor(469,RACK+Vector3(1.73,2.822,.059),1.439)
    put(177,-6.437,2.595,1.724,.834,.278)
    put(176,-5.103,2.595,2.035,.834,-.168)
    bench(-5.994,2.618,3.316,1.279,.822,BEET)
    var peg:=Vector3(-.738,.0,-.309)
    g.rod(peg,peg+Y*.358,1.057,INK,18)
    g.rod(peg+Y*.341,peg+Y*.539,.917,PALE,18)
    arm=anchor(189,peg+Y*.539,2.102,-PI*.786)
    arm.attached=true
    technician=helper(1107,.549,2.324,-.191,"lookout",.0,1.199)
    staff[-1].call="gasp"
    helper(1105,5.699,1.621,-1.403,"flag",.0,1.243)
    _visitor()
    var d:=Tin.new()
    d.ring(O,.726,.081,.091,GLINT,21)
    radio=_many(d,"Over",3)
    d=Tin.new()
    d.star(O,.154,Tin.LIGHT,5,.037)
    tin=_many(d,"Message",11)

const SEA_GRID:=Color("31887c")

func _visitor()->void:
    var d:=Tin.new()
    d.rod(-Y*.086,Y*.033,1.611,INK,24,1.592)
    d.rod(-Y*.509,-Y*.083,.791,BEET,24,1.633)
    d.rod(Y*.022,Y*.296,1.626,EGG,24,1.014)
    d.rod(-Y*.614,-Y*.498,.417,Tin.LIGHT,16,.794)
    d.rod(Y*.279,Y*.409,.966,PALE,18,.864)
    d.rod(Y*.393,Y*.421,.793,INK,18)
    for i in 18:
        var a:=TAU*i/18.
        var p:=Vector3(cos(a)*1.611,-.043,sin(a)*1.611)
        d.bulb(p,.109,GLINT if i%3 else Tin.LIGHT)
    ship=d.fit(lot,"Contact")
    d=Tin.new()
    var helm:=Vector3(.0,.808,.0)
    d.oval(Y*.245,Vector3(.424,.477,.349),FLARE)
    d.rod(Y*.324,Y*.445,.462,PALE,12)
    for s:float in [-1.,1.]:
        var ear:=helm+Vector3(.469*s,.323,-.071)
        d.oval(ear,Vector3(.359,.371,.184),MOUSE)
        d.oval(ear+Z*.086,Vector3(.271,.279,.116),Tin.PINK)
        d.rod(ear-Y*.331,ear+Y*.462,.044,PALE)
        d.bulb(ear+Y*.486,.104,GLINT)
    d.oval(helm,Vector3(.533,.504,.418),MOUSE,14,8)
    for s:float in [-1.,1.]:
        var eye:=helm+Vector3(.192*s,.016,.374)
        d.oval(eye,Vector3(.132,.163,.091),PALE)
        d.oval(eye+Z*.068,Vector3(.076,.091,.078),INK)
        d.bulb(eye+Vector3(.014,.044,.133),.026,Tin.WHITE)
        d.oval(helm+Vector3(.133*s,-.166,.366),Vector3(.221,.171,.182),PALE)
        for q:float in [-1.,1.]:
            var root:=helm+Vector3(.156*s,-.179,.508)
            d.rod(root,root+Vector3(.356*s,.09*q,.061),.022,INK,5,.009)
    d.bulb(helm+Vector3(.0,-.116,.549),.111,INK)
    d.bulb(helm+Vector3(.044,-.076,.623),.032,Tin.WHITE)
    d.bulb(Vector3(-.364,.232,.374),.153,PALE)
    guest=d.fit(ship,"Stowaway",Y*.361)
    d=Tin.new()
    d.rod(O,.507*X,.122,FLARE,7,.086)
    d.bulb(.538*X,.169,PALE)
    paw=d.fit(guest,"Hello",Vector3(.313,.303,.163))
    d=Tin.new()
    # The second moon is Swiss cheese.
    var edge:=PackedVector2Array([Vector2(-.43,.0),Vector2(.347,.0),Vector2(.347,.453)])
    d.cut(edge,O,1.,.366,Tin.HONEY,FLARE)
    for p:Vector3 in [Vector3(.229,.314,.189),Vector3(.067,.125,.189),Vector3(.27,.063,.189)]:
        d.rod(p,p+Z*.016,.052,Tin.BRASS)
    cap=d.fit(guest,"Rations",helm+Y*.464)

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:heard=t
    var answer:=1.-smoothstep(.711,1.732,t-heard)
    var cruise:=t*1.313
    var point:=Vector3(2.863+2.937*sin(cruise),3.837+.257*cos(t*2.662),2.154-.58*sin(cruise)+.243*cos(cruise))
    ship.transform=Transform3D(Basis(Z,-.219*cos(cruise))*Basis(X,.136*cos(t*1.371)).scaled(Vector3.ONE*.893),point)
    paw.basis=Basis(Z,.471+.483*cos(t*6.)+answer*(.336+.416*sin(t*13.)))
    guest.transform=Transform3D(Basis(Y,-.427*cos(t*.966)),Y*(.303+.171*answer))
    cap.basis=Basis(Z,.173*sin(t*2.112))
    cap.position.y=1.299+answer*.296
    var spot:=BOOM+Y*3.957
    var difference:=point-spot
    var angle:=clampf(atan2(difference.x,difference.z),.127,1.377)
    var elevation:=-atan2(difference.y,Vector2(difference.x,difference.z).length())
    if dish.has("node"):
        Motion.pose(dish.node,town.db.assets[1264],"Mount",rad_to_deg(angle))
        Motion.pose(dish.node,town.db.assets[1264],"Mirror",rad_to_deg(elevation))
        Motion.pose(fan.node,town.db.assets[472],"Blades",t*595.)
        Motion.pose(arm.node,town.db.assets[189],"Yaw",28.*cos(cruise))
        Motion.pose(arm.node,town.db.assets[189],"Elbow",13.+18.*sin(t*3.776))
        Motion.pose(arm.node,town.db.assets[189],"Jaw_L",.06*answer)
        Motion.pose(arm.node,town.db.assets[189],"Jaw_R",-.06*answer)
    technician.turn=Vector2(.296+.391*sin(cruise),.479)
    var screen:=RACK+Vector3(-.743,1.772,1.261)
    var x:=.0
    for i in 31:
        var phase:=t*9.1+i*.43
        var y:=.34*sin(phase)*cos(phase*1.33)+.21*cos(phase*1.923)
        var middle:=.5*(x+y)
        var height:=absf(y-x)*9.8+.86
        x=y
        var at:=screen+Vector3((i-15)*.099,middle,.0)
        meter.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(1.,height,1.)),at))
    var pulse:=Basis(Y,angle)*Basis(X,elevation)
    for i in 3:
        var u:=fposmod(t*1.442+i/3.,1.)
        var at:=spot+1.177*pulse.z
        var size0:=sin(PI*u)*(.884+.17*answer)
        radio.set_instance_transform(i,Transform3D(pulse.scaled(Vector3.ONE*size0),at.lerp(point,u)))
    tin.visible_instance_count=11 if answer>.0 else 0
    if answer<=.0:return
    for i in 11:
        var spin:=Basis(Z,i*TAU/11.+cruise)
        var at:=point+spin.x*(1.56+1.09*answer)
        tin.set_instance_transform(i,Transform3D(spin.scaled(Vector3.ONE*answer),at))
