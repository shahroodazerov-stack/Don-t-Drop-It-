## Tubs under a mill, a pair of barn doors and the forecourt at Bolt's.
extends "res://play/workshop.gd"
const SPANS:={
    "Barn raising":Vector2(10.396,6.73),
    "Tractor spares":Vector2(8.818,5.26),
    "Threshing day":Vector2(8.23,5.14)
}
const PLUM:=Color("602b37")
const SOIL:=Color("86432b")
const TEAL:=Color("16656b")
const STEEL:=Color("8ca39f")
var flock:Array[Node3D]=[]
var carpenter:Actor
var hammer:Node3D
var doors:Dictionary
var grab:Dictionary
var carriage:Node3D
var line:Node3D
var test:Dictionary
var mill:Dictionary
var pulley:Dictionary
var sifter:Node3D
var grain:MultiMesh
var surge:=.0

func dress() -> void:
    match site.title:
        "Barn raising":barn()
        "Tractor spares":spares()
        "Threshing day":mill_house()

func barn() -> void:
    dye=Color("b49268")
    var shell:=Vector3(-2.191,.0,-1.652)
    var face:=shell+Z*4.147
    var hunt:=Color("a53232")
    anchor(595,shell+Y*4.529)
    var tri:=PackedVector2Array([Vector2(-4.1,0.),Vector2(.0,3.24),Vector2(4.1,.0)])
    # The barn is hollow. The chickens need the width of the opening.
    g.block(shell-Z*4.07+Y*2.228,Vector3(8.1,4.457,.207),PLUM)
    g.cut(tri,shell+Y*4.389-Z*4.059,1.,.19,hunt)
    g.cut(tri,face+Y*4.377,1.,.19,TILE)
    g.block(face+Y*4.016,Vector3(8.181,.813,.235),hunt)
    g.block(face+Y*3.621,Vector3(7.935,.194,.389),Tin.CREAM)
    anchor(396,face+Vector3(.0,4.341,.073),.669)
    g.ring(face+Y*5.758+Z*.199,.628,.147,.262,PUTTY,18)
    g.rod(face+Y*5.758+Z*.247,face+Y*5.758+Z*.277,.491,BARK,18)
    g.heart(face+Y*5.758+Z*.291,.331,Tin.CREAM)
    for side:float in [-1.,1.]:
        var post:=shell+X*side*4.016
        g.block(post+Y*2.246,Vector3(.204,4.494,8.281),hunt)
        for j in 14:
            var p:=post+X*side*.099+Z*(j-6.5)*.578
            g.block(p+Y*2.14,Vector3(.118,4.232,.551),hunt.lightened(.032*(j%3)))
        for n in 3:
            g.pose=Transform3D(Basis(Y,side*PI*.5),post+Vector3(.152*side,2.576,2.62*(n-1.)))
            window(O,1.323,1.308,Tin.CREAM,n%2==0 and town.job.night)
        g.pose=Transform3D.IDENTITY
        for s:float in [-1.,1.]:
            g.block(post+Vector3(.0,2.14,4.084*s),Vector3(.407,4.28,.377),PAPER)
        g.block(face+Vector3(side*3.241,1.833,.0),Vector3(1.598,3.67,.247),hunt)
        g.block(face+Vector3(side*2.543,1.879,.047),Vector3(.191,3.748,.354),PAPER)
        window(face+Vector3(side*3.242,2.147,.145),.744,.941,PAPER,town.job.night)
    g.block(face+Y*.048-Z*.944,Vector3(5.12,.096,3.14),BARK)
    doors=put(394,face.x,face.z+.243)
    doors.attached=true
    for i in 3:flock.append(animal(1024,O,.0,1.286-.129*i))
    # The joiner is fitting a beam across the extension. The stone
    # sill sits at the end of the job, ready for its first window.
    put(395,6.586,-2.527,.796)
    extra(395,3.22,-2.527,.796)
    put(399,6.969,-2.014)
    g.block(Vector3(4.889,3.28,-2.556),Vector3(6.41,.28,.48),REED)
    bench(4.925,-.741,5.621,2.614,2.563,BARK)
    anchor(398,Vector3(6.704,.0,2.214))
    g.block(Vector3(3.446,3.492,.159),Vector3(.299,1.896,.281),REED)
    g.block(Vector3(4.412,3.681,.155),Vector3(2.034,.226,.298),PAPER)
    g.rod(Vector3(3.472,3.061,.162),Vector3(4.41,3.628,.163),.111,BARK,6)
    g.rod(Vector3(3.991,3.57,.279),Vector3(3.991,3.87,.279),.044,IRON,6)
    var tool:=Tin.new()
    tool.rod(O,-X*.473,.049,BARK)
    tool.block(-X*.493,Vector3(.196,.336,.139),IRON)
    tool.block(-X*.493-Y*.16,Vector3(.176,.064,.142),STEEL)
    hammer=tool.fit(lot,"Hammer")
    carpenter=helper(1093,4.926,.063,-.942,"hold",2.57,1.023)
    staff[-1].call=""
    put(101,3.854,3.641,1.,.0,-.521)
    put(440,5.693,4.423,1.049,.0,-.94)
    for i in 4:
        g.block(Vector3(-8.393,.13+i*.261,1.966),Vector3(1.571,.24,5.624),REED.lightened(.068*i),Basis(Y,.041*i))
    crate(Vector3(8.496,.0,2.363),1.3,IVY)
    path(face.x,3.506)

func _work(t:float) -> void:
    var strike:=smoothstep(.0,.4,sin(6.149*t))
    var grip:=Vector3(4.483,4.067+.136*strike,.279)
    hammer.transform=Transform3D(Basis(Z,-.982*strike),grip)
    carpenter.reach("_R",carpenter.transform.affine_inverse()*grip)
    carpenter.turn=Vector2(.012,.37)
    var room:=maxf(.84+.081*cos(t*.864),surge)
    var fold:=town.db.assets[394] as Dictionary
    for key:String in fold.motion:Motion.pose(doors.node,fold,key,float(fold.motion[key].range[0 if key in ["Leaf_0","Leaf_2"] else 1])*room)
    for i in flock.size():
        var a:=t*1.297+i*.562
        var u:=sin(a)
        var p:Node3D=flock[i]
        var phase:=1. if i==1 else -1.
        # Turn at the end of the run. The horn brings the flock closer.
        var z:=3.583+1.394*u+surge*.76
        var turn:=smoothstep(-.406,.406,-cos(a))
        p.position=Vector3(-2.191+(i-1.)*(.611+maxf(.0,z-3.23)*.638),.097*(1.-smoothstep(2.917,3.138,z)),z)
        p.rotation.y=lerpf(.211*(i-1.),PI*phase-.269*(i-1.),turn)
        town.wildlife.walk(p,t*1.27+i*.16)
        Motion.pose(p,town.db.assets[1024],"Head",22.*sin(5.*a))

func spares() -> void:
    dye=Color("947465")
    # Lifting beam in front of the spares rack. Its footings stay on
    # the dry side of the oil gutter.
    house(-2.225,-3.805,11.162,1.155,5.671,TEAL,PUTTY)
    g.block(Vector3(-2.23,5.728,-2.978),Vector3(11.646,.244,4.391),Tin.RED)
    g.block(Vector3(-2.23,5.482,-.821),Vector3(11.688,.294,.179),PAPER)
    for i in 7:
        var x:float=-7.199+1.618*i
        g.block(Vector3(x,5.372,-1.941),Vector3(.141,.134,2.49),BARK)
        if i%2==0:
            g.rod(Vector3(x,5.31,-1.626),Vector3(x,4.951,-1.626),.041,IRON)
            g.rod(Vector3(x,4.913,-1.626),Vector3(x,4.593,-1.626),.139,TILE,9,.438)
            g.bulb(Vector3(x,4.568,-1.626),.151,Tin.LIGHT)
    # Full-sized bins up on the shelf, loader heads parked underneath.
    bench(-2.413,-2.421,10.531,2.325,2.241,IRON)
    for spec in [[148,-6.318],[153,-3.973],[144,-1.326],[147,1.438]]:
        put(spec[0],spec[1],-2.453,1.,2.253)
    put(104,-6.024,-2.184)
    put(98,-3.612,-2.222)
    test=put(29,-1.451,-2.274,1.116,.0,-PI*.5)
    test.attached=true
    crate(Vector3(1.629,.0,-2.394),1.502)
    for i in 2:
        var x0:float=1.791-8.953*i
        g.block(Vector3(x0,2.34,1.671),Vector3(.323,4.68,.381),IRON)
        g.block(Vector3(x0,.273,1.671),Vector3(.713,.546,.777),STEEL)
        for k in 4:
            g.block(Vector3(x0,.671+.314*k,1.671),Vector3(.368,.151,.406),Tin.HONEY)
    g.block(Vector3(-2.68,4.737,1.671),Vector3(9.823,.489,.424),Tin.HONEY)
    g.block(Vector3(-2.68,4.71,1.669),Vector3(9.932,.174,.446),SOIL)
    var tram:=Tin.new()
    tram.block(O,Vector3(1.081,.852,.721),TILE)
    for s:float in [-1.,1.]:
        tram.ring(Vector3(s*.276,.05,.366),.207,.082,.126,IRON,12)
        tram.bulb(Vector3(s*.276,.05,.391),.086,REED)
    tram.rod(-Y*.271,-Y*.613,.181,IRON)
    carriage=tram.fit(lot,"Travelling block")
    var cord:=Tin.new()
    for s:float in [-1.,1.]:cord.rod(X*s*.094,X*s*.094-Y,.032,IRON,6)
    line=cord.fit(lot,"Falls")
    grab=put(105,-4.319,1.671,1.,.1)
    grab.attached=true
    put(33,-5.718,3.813,1.188,.0,-.642)
    extra(33,-6.569,3.694,1.188,.0,-.272)
    put(1498,5.921,-.348,1.208,.0,-.144)
    helper(1066,.477,3.391,-.731,"lookout",.0,1.173)
    path(5.771,3.318)

func _hoist(t:float) -> void:
    var s:=t*1.231
    var at:=.5+.5*sin(s)
    var lift:=smoothstep(.433,.892,absf(sin(s)))
    var x:=lerpf(-5.346,-.35,smoothstep(.09,.91,at))
    var reach:=1.928-1.839*lift
    var body:Node3D=grab.node
    body.position=lot.transform*Vector3(x,reach,1.671)
    carriage.position=Vector3(x,4.726,1.671)
    line.transform=Transform3D(Basis.from_scale(Vector3(1.,2.527-reach,1.)),carriage.position-Y*.591)
    var jaws:=47.*smoothstep(.578,.966,lift)
    Motion.pose(body,town.db.assets[105],"Claw_A",-jaws)
    Motion.pose(body,town.db.assets[105],"Claw_B",jaws)
    Motion.pose(test.node,town.db.assets[29],"Spin",fposmod(t*92.,360.))

func mill_house() -> void:
    dye=Color("a67f50")
    house(-3.842,-1.287,6.932,3.68,5.484,Color("bc6845"),PAPER)
    for side:float in [-1.,1.]:
        window(Vector3(-3.86+side*1.91,4.087,-1.239),1.464,1.375,PAPER,town.job.night)
    g.block(Vector3(-3.837,5.537,-3.003),Vector3(7.212,.382,4.111),PLUM)
    g.block(Vector3(-3.837,5.987,-3.003),Vector3(6.834,.649,3.637),TILE)
    # The upright wheel drives the feed roller through a leather belt.
    mill=put(1230,3.916,-2.377,1.,.014,-PI*.5)
    mill.driven=true
    put(1241,4.634,2.685,.939).driven=true
    put(149,-6.246,.053,1.111)
    put(150,-.847,2.839,1.232)
    bench(-3.254,.182,3.29,1.682,1.234,TEAL)
    put(410,-4.028,.213,1.217,1.247)
    put(446,-2.349,.164,1.19,1.244)
    anchor(35,Vector3(-5.247,.544,1.861),1.073,-PI*.5)
    g.block(Vector3(-5.266,.817,1.748),Vector3(1.184,.388,.273),BARK)
    var base:=Vector3(-1.168,2.792,-.872)
    g.block(base-Y*.186,Vector3(1.483,1.519,1.104),TEAL)
    pulley=anchor(159,base+Z*.534,1.294)
    pulley.attached=true
    for side:float in [-1.,1.]:
        g.rod(base+Vector3(.0,side*.596,.68),Vector3(3.91,2.793+.357*side,-.117),.056,BARK)
    g.rod(Vector3(3.91,2.788,-.623),Vector3(3.91,2.788,-.014),.373,IRON,10)
    g.rod(Vector3(3.91,2.788,-.037),Vector3(3.91,2.788,.056),.328,REED,10)
    var tray:=Tin.new()
    tray.block(O,Vector3(.913,.086,2.542),REED)
    for side:float in [-1.,1.]:
        tray.block(X*side*.439+Y*.089,Vector3(.093,.208,2.561),BARK)
    sifter=tray.fit(lot,"Bolter",Vector3(-1.128,1.853,.987))
    var oat:=Tin.new()
    oat.oval(O,Vector3(.061,.049,.112),Tin.HONEY,5,3)
    grain=_many(oat,"Corn",36)
    helper(1087,-2.328,2.22,.961,"polish")
    path(-3.348,1.849)

func _mill(t:float) -> void:
    var turns:=t*.214
    mill.machines.cycle(mill.node,-turns)
    Motion.pose(pulley.node,town.db.assets[159],"RotatingMass",fposmod(-turns*360.*.357/.596,360.))
    sifter.transform=Transform3D(Basis(X,.233),Vector3(-1.128+.061*cos(t*18.),1.853,.987))
    for i in grain.instance_count:
        var u:=fposmod(t*1.21+i*.413,1.)
        var a:=minf(u/.735,1.)
        var p:=sifter.transform*Vector3(.295*sin(i*2.61),.118+.072*absf(cos(t*23.+i)),lerpf(-1.24,1.242,a))
        if u>.735:
            var b:=(u-.735)/.265
            p+=Vector3(.126*b,-.774*b*b,b*.697)
        grain.set_instance_transform(i,Transform3D(Basis(X,a*12.),p))

func move(t:float,hail:bool,_view:Vector3) -> void:
    surge=move_toward(surge,1. if hail else .0,.167 if hail else .076)
    if doors and doors.has("node"):_work(t)
    if grab and grab.has("node"):_hoist(t)
    if mill and mill.has("node"):_mill(t)
