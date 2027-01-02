## Working boats on short stretches of open water. The timber raft,
## floating post office, taxi and research vessel all face local +Z.
extends Node3D
const Actor:=preload("res://play/actor.gd")
const Tin:=preload("res://play/tin.gd")
const Puffer:=preload("res://play/puffer.gd")
const Wake:=preload("res://play/wake.gdshader")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const INK:=Color("1d2a41")
const COAL:=Color("322937")
const WATER:=Color("186666")
const RED:=Color("bb3435")
const CHALK:=Color("ffefc7")
const MILK:=Color("fffaf0")
const BLUE:=Color("177696")
const FROST:=Color("88d1db")
const GOLD:=Color("ffaf26")
const RUST:=Color("db562f")
const CHESTNUT:=Color("a8562c")
const CUT:=Color("e9b967")
const ICE:=Color(.263,.969,.98,.287)
const CRUISE:=[1.549,1.591,2.681,1.612,1.982,2.183,2.418]
var wake:MeshInstance3D
var pilot:Actor
var paddle:Node3D
var pets:Array[Node3D]=[]
var flags:Array[Node3D]=[]
var vessel:Puffer
var zone:int
var shift:int
var call:=-10.
var twirl:Node3D
var fin:Node3D
var eyes:Node3D
var animal
var g:=Tin.new()

func build(ward:int,town,number:int)->void:
    zone=ward
    shift=number
    animal=town.wildlife
    match zone:
        0:_post()
        1:_raft()
        2:_limone()
        3:_skerry()
        4:_gold()
        5:_taxi()
        6:_sub()
    if not g.index.is_empty():g.fit(self,"Hull")
    g=null
    _foam()

func skipper(id:int,p:Vector3,yaw:float,scale0:float,action:="drive")->void:
    pilot=Actor.make(str(id),shift*149)
    add_child(pilot)
    pilot.transform=Transform3D(Basis(Y,yaw).scaled(Vector3.ONE*scale0),p)
    pilot.mood="Smile"
    pilot.play(action,.0)
    pilot.advance(.0)
    if action=="drive":
        pilot.reach("_L",Vector3(-.211,.812,.358))
        pilot.reach("_R",Vector3(.211,.812,.358))

func pet(id:int,p:Vector3,yaw:float,size:float)->void:
    var a:Node3D=animal.animal(id)
    add_child(a)
    a.transform=Transform3D(Basis(Y,yaw).scaled(Vector3.ONE*size),p)
    pets.append(a)

func _foam()->void:
    var plane:=PlaneMesh.new()
    plane.size=Vector2(9.6,14.)
    plane.subdivide_width=6
    plane.subdivide_depth=9
    wake=MeshInstance3D.new()
    wake.mesh=plane
    wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat:=ShaderMaterial.new()
    mat.shader=Wake
    mat.set_shader_parameter("speed",.47 if zone in [0,1,3] else .682)
    wake.material_override=mat
    add_child(wake)

func _stem(length0:float,width0:float,deck:float,gunwale:Color,hull:Color)->void:
    # A hard chine, broad amidships with a pointed bow. Lift both ends.
    for j in 8:
        var t0:=-1.+j*.25
        var t1:=t0+.25
        var a:=Vector3((1.-t0*t0*(.634+.343*t0))*width0,.159*t0*t0,length0*t0)
        var b:=Vector3((1.-t1*t1*(.634+.343*t1))*width0,.159*t1*t1,length0*t1)
        for s:float in [-1.,1.]:
            var u:=a*Vector3(s,1.,1.)
            var v:=b*Vector3(s,1.,1.)
            if s<.0:
                var other:=u
                u=v
                v=other
            var lo:=u-X*u.x*.262-Y*.384
            var next:=v-X*v.x*.262-Y*.384
            var h:=u+Y*deck
            var k:=v+Y*deck
            g.panel(lo,next,k-Y*.133,h-Y*.133,hull)
            g.panel(h-Y*.133,k-Y*.133,k,h,gunwale)
            g.panel(h,k,k-X*k.x,h-X*h.x,CHESTNUT)
            g.rod(h,k,.058,CHALK,6)
            g.panel(h-X*h.x,k-X*k.x,k,h,CHESTNUT)
    for s:float in [-1.,1.]:
        var at:=Z*length0*s+Y*.159
        var half:=width0*(.366-.343*s)
        var low:=X*(s*half*.738)
        var high:=X*s*half
        g.panel(at-low-Y*.384,at+low-Y*.384,at+high+Y*deck,at-high+Y*deck,hull)
        g.panel(at-low-Y*.384,at-high+Y*deck,at+high+Y*deck,at+low-Y*.384,hull)

func _flag(top:Vector3,ink:Color,size0:float)->void:
    var flag:=Tin.new()
    flag.block(Vector3(.0,.0,-.486),Vector3(.057,.562,.943),ink)
    for s:float in [-1.,1.]:
        flag.pose=Transform3D(Basis(Y,s*PI*.5),Vector3(.033*s,.0,-.492))
        flag.star(O,.248,CHALK,5,.029)
    var cloth:=flag.fit(self,"Burgee",top)
    cloth.scale=Vector3.ONE*size0
    flags.append(cloth)

func _controls(at:Vector3,paint:Color)->void:
    g.block(at-Vector3(.0,.442,.513),Vector3(.782,.168,.529),paint)
    g.block(at-Vector3(.0,.609,.513),Vector3(.431,.392,.346),INK)
    g.rod(at+Z*.13-Y*.787,at,.072,INK)
    g.ring(at,.294,.052,.064,INK,13)
    g.rod(at-X*.269,at+X*.269,.036,INK)
    g.bulb(at,.078,GOLD)

func _post()->void:
    _stem(1.977,.977,.528,GOLD,RED)
    var sack:=Vector3(.0,1.018,-1.037)
    g.block(sack,Vector3(1.357,.887,1.147),RED)
    g.block(sack+Y*.476,Vector3(1.449,.144,1.19),GOLD)
    g.block(sack+Y*.567,Vector3(1.332,.122,1.111),INK)
    for s:float in [-1.,1.]:
        g.pose=Transform3D(Basis(Y,s*PI*.5),s*X*.686+sack)
        g.block(O,Vector3(.887,.536,.047),CHALK)
        for a:float in [-1.,1.]:
            g.rod(Vector3(.427*a,.241,.035),Vector3(.0,-.079,.035),.033,RED)
        g.bulb(Z*.046-Y*.066,.073,RED)
        g.pose=Transform3D.IDENTITY
    # A dozen letters, upright in the sorting slot.
    for i in 11:
        var p:=sack+Vector3(.29*cos(i*3.14159),.636+.189*sin(i*2.52),.428-i*.084)
        g.block(p,Vector3(.526,.426,.059),MILK if i%4 else FROST,Basis(Z,.217*cos(i*3.)))
        g.block(p+Y*.146+X*.201+Z*.033,Vector3(.077,.059,.013),RED)
    var edge:=Vector3(.0,.717,1.371)
    g.rod(edge,edge+Y*.451,.428,RED,14)
    g.rod(edge+Y*.342,edge+Y*.478,.447,GOLD,14)
    # Painted duck figurehead with a postman's cap.
    var duck:=Tin.new()
    duck.bulb(O,.441,GOLD)
    duck.oval(Vector3(.0,-.142,.457),Vector3(.301,.082,.221),RUST)
    duck.rod(Y*.262,Y*.36,.487,BLUE,14)
    duck.rod(Y*.36,Y*.548,.357,INK,14,.438)
    duck.rod(Y*.534,Y*.604,.426,BLUE,14)
    duck.bulb(Y*.404+Z*.396,.069,GOLD)
    for s:float in [-1.,1.]:
        var e:=Vector3(.223*s,.02,.373)
        duck.bulb(e,.088,INK)
        duck.bulb(e+Vector3(-.036,.041,.068),.022,MILK)
    twirl=duck.fit(self,"Postmaster",edge+Y*.729)
    g.rod(sack+X*.52,sack+X*.52+Y*1.631,.041,INK)
    _flag(sack+X*.52+Y*1.393,Tin.BLUE,.893)
    skipper(1088,Y*.465+Z*.112,.0,1.172)
    _controls(Vector3(.0,1.407,.537),RED)

func _raft()->void:
    for i in 6:
        var side:=Vector3(.466*(i-2.5),.0,.131*cos(i*3.871))
        var p:=side-Z*2.046
        var q:=side+Z*2.046
        g.rod(p,q,.253,CHESTNUT if i%2 else Tin.WOOD,9)
        for end in [p,q]:
            g.rod(end-Z*.024,end+Z*.024,.221,CUT,10)
            g.rod(end-Z*.029,end+Z*.029,.163,CHESTNUT,10)
            g.rod(end-Z*.033,end+Z*.033,.131,CUT,10)
    for side:float in [-1.,1.]:
        var p:=Y*.284+Z*side*1.431
        g.block(p,Vector3(2.974,.13,.171),Tin.WOOD)
        for j in 4:
            var at:=p+Z*(j-1.5)*.082
            g.rod(at-X*1.26+Y*.092,at+X*1.26+Y*.092,.046,CUT,6)
            for s:float in [-1.,1.]:
                var knot:=at+X*s*1.267+Y*.092
                g.rod(knot,knot+X*s*.224-Y*.393,.047,CUT,6)
    for i in 3:
        var log0:=Vector3(.0,.527+(i/2)*.384,-1.096+(i%2)*.477-(i/2)*.216)
        g.rod(log0-X*1.346,log0+X*1.346,.269,CHESTNUT,9)
        for s:float in [-1.,1.]:
            var end:=log0+X*s*1.346
            g.rod(end,end+X*s*.018,.216,CUT,9)
    skipper(1101,Vector3(.352,.242,.047),.179,1.244,"sway")
    pet(1039,Vector3(-.496,.268,.849),-.571,1.211)
    var d:=Tin.new()
    d.rod(Y*-1.492,Y*2.846,.074,CHESTNUT)
    d.rod(Y*2.571,Y*2.899,.117,RED)
    d.rod(Y*2.733,Y*2.829,.12,CHALK)
    paddle=d.fit(self,"Pike")
    var stem:=Vector3(-.934,.576,-1.117)
    g.rod(stem,stem+Y*2.369,.061,CHESTNUT)
    _flag(stem+Y*2.047,RED,1.165)

func _limone()->void:
    vessel=Puffer.new()
    add_child(vessel)
    vessel.assemble()
    skipper(1095+shift%3,Puffer.PILOT,.0,.964)
    pet(1058 if shift%2 else 1059,Puffer.BENCH,.141,.924 if shift%2 else 1.126)

func _skerry()->void:
    # An ice bandstand with a jump rope run by two little penguins.
    var cold:=Color("b5e7eb")
    g.rod(-Y*.324,Y*.291,1.789,FROST,9,2.032)
    g.rod(Y*.267,Y*.374,2.023,MILK,9,1.952)
    for i in 5:
        var p:=Basis(Y,i*1.322)*Vector3(.0,.279,1.672)
        g.oval(p,Vector3(.482,.186,.483),cold if i%2 else MILK,7,3)
    for s:float in [-1.,1.]:
        pet(1042,Vector3(s*1.286,.376,.0),-s*1.257,1.433)
    pet(1042,Y*.386,.092,1.157)
    var d:=Tin.new()
    for i in 12:
        var a:=-.971+i*.162
        var b:=a+.162
        var p:=Vector3(a,.819*(a*a-1.),.0)
        var q:=Vector3(b,.819*(b*b-1.),.0)
        d.rod(p,q,.044,RED if i%2 else GOLD,5)
    twirl=d.fit(self,"DoubleDutch",Y*1.186)
    var post:=Vector3(.671,.328,-1.486)
    g.rod(post,post+Y*2.134,.062,INK)
    g.bulb(post+Y*2.17,.106,Tin.LIGHT)
    _flag(post+Y*1.884,RED,.949)

func _gold()->void:
    # Coracle with a sieve and a stack of prospecting pans.
    g.rod(-Y*.312,Y*.684,1.228,CHESTNUT,17,1.772)
    g.rod(Y*.446,Y*.573,1.731,INK,17,1.796)
    g.rod(Y*.641,Y*.749,1.801,GOLD,17)
    g.rod(Y*.752,Y*.767,1.564,COAL,17)
    for j in 18:
        var a:=Basis(Y,TAU*j/18.)*X
        g.rod(a*1.217-Y*.285,a*1.76+Y*.689,.041,CUT,6)
    var stack:=Vector3(.128,.783,-.987)
    for i in 5:
        var base:=stack+Y*i*.091
        g.rod(base,base+Y*.128,.412,BLUE if i%2 else WATER,11,.521)
    for j in 9:
        var p:=stack+Vector3(.24*cos(j*2.67),.532+.066*cos(j*1.6),.268*sin(j*2.67))
        g.bulb(p,.158,GOLD if j%4 else Tin.LIGHT)
    skipper(1103,Vector3(.0,.742,.034),.0,1.241,"worry")
    var d:=Tin.new()
    d.rod(-Y*.122,Y*.031,.396,BLUE,12,.506)
    d.rod(Y*.031,Y*.048,.431,CUT,12)
    d.oval(Y*.084,Vector3(.257,.249,.217),GOLD,6,3)
    d.bulb(Vector3(-.15,.191,.082),.141,Tin.LIGHT)
    paddle=d.fit(self,"Discovery")
    var flag:=Vector3(-1.139,.724,-.697)
    g.rod(flag,flag+Y*1.941,.046,CHESTNUT)
    _flag(flag+Y*1.641,Tin.BLUE,.942)
    pet(1062,Vector3(1.096,.781,-.601),.813,1.313)

func _taxi()->void:
    _stem(2.414,1.122,.664,INK,GOLD)
    for s:float in [-1.,1.]:
        for j in 2:
            var p:=Vector3(.823*s,.656,j*1.721-1.181)
            g.rod(p,p+Y*1.802,.073,INK)
        for i in 8:
            g.block(Vector3(s*1.117,.721,-1.264+.287*i),Vector3(.113,.279,.291),CHALK if i%2 else INK)
    g.block(Vector3(.0,2.402,-.361),Vector3(2.329,.153,2.446),INK)
    g.block(Vector3(.0,2.483,-.361),Vector3(2.187,.171,2.274),GOLD)
    g.block(Vector3(.0,2.597,-.361),Vector3(1.204,.197,1.278),RUST)
    g.block(Vector3(.0,2.781,-.361),Vector3(.796,.383,.702),Tin.LIGHT)
    # Three black stitches either side of the little illuminated roof sign.
    for s:float in [-1.,1.]:
        for k in 3:
            g.block(Vector3(s*.403,2.804,-.583+.217*k),Vector3(.031,.196,.094),INK,Basis(X,.391))
    g.block(Vector3(.0,.91,.621),Vector3(1.784,.826,.441),WATER)
    g.block(Vector3(.0,.879,-.944),Vector3(1.726,.351,.742),RED)
    var front:=Vector3(.0,.854,1.878)
    g.rod(front,front+Z*.206,.231,INK,11)
    g.bulb(front+Z*.21,.177,Tin.LIGHT)
    skipper(1097,Vector3(.0,.572,-.033),.0,1.08)
    _controls(Vector3(.0,1.436,.353),WATER)
    pet(1058,Vector3(.0,1.053,-.937),PI+.293,.897)
    pet(1060,Vector3(-.648,2.596,-.548),-.831,1.68)

func _sub()->void:
    # Copper bathyscaphe. The fin on the back of the head flaps just
    # enough to make it look like a fish to anyone watching the bridge.
    g.oval(O,Vector3(1.127,1.132,2.23),RUST,17,8)
    g.ring(-Z*.114,1.147,.096,.151,INK,24)
    g.oval(Y*.747-Z*.294,Vector3(.823,.968,1.069),GOLD)
    g.rod(Y*1.425-Z*.318,Y*1.759-Z*.318,.497,INK,14)
    var tube:=Y*1.679-Z*.318
    g.rod(tube,tube+Y,.144,RUST,10)
    var d:=Tin.new()
    d.bulb(O,.199,RUST)
    d.rod(O,Z*.392,.197,RUST,10,.294)
    d.rod(Z*.391,Z*.463,.302,INK,11)
    d.bulb(Z*.497,.228,ICE)
    twirl=d.fit(self,"Scope",tube+Y)
    d=Tin.new()
    for s:float in [-1.,1.]:
        var side:=Vector3(.807*s,.46,1.288)
        g.bulb(side,.383,INK)
        g.bulb(side+Z*.054,.351,CHALK)
        d.oval(side+Z*.323,Vector3(.174,.209,.109),INK)
        d.bulb(side+Vector3(.054,.068,.419),.043,MILK)
        for i in 2:
            var p:=Vector3(.96*s,.446,-.446-i*.686)
            g.rod(p-X*s*.173,p+X*s*.236,.254,INK,11)
            g.rod(p+X*s*.223,p+X*s*.269,.179,ICE,11)
    eyes=d.fit(self,"Sonar")
    g.rod(Z*1.839+Y*.202,Z*2.296+Y*.238,.271,RED,11,.217)
    g.rod(Z*2.283+Y*.238,Z*2.348+Y*.245,.158,INK,11)
    var tail:=Vector3(.0,.404,-1.747)
    d=Tin.new()
    d.oval(-Z*.437+Y*.542,Vector3(.103,.774,.364),GOLD,9,5,Basis(X,-.407))
    d.oval(-Z*.539+Y*.031,Vector3(.104,.361,.429),GOLD)
    fin=d.fit(self,"Rudder",tail)

func play(t:float,distance:float,hail:bool,dt:float,near:bool)->void:
    if hail:call=t
    var hello:=1.-smoothstep(.463,1.18,t-call)
    var wave:=sin(t*3.781)
    var dt0:=t+shift*.516
    # Cancel roll and pitch in the wake. Foam belongs on the river.
    var flat:=basis.z
    flat.y=.0
    var axes:=Basis.looking_at(flat,Y,true)
    var size0:=float(CRUISE[zone])*basis.get_scale().x
    var mark:=global_position-axes.z*(size0*.963)+Y*.044
    wake.global_transform=Transform3D(axes.scaled_local(Vector3(size0*.171,1.,size0*.108)),mark)
    wake.material_override.set_shader_parameter("clock",t*.764)
    for f in flags:
        f.rotation.y=.127*sin(dt0*8.)+.263*sin(dt0*3.271)
        f.rotation.x=.143*wave
    match zone:
        0:twirl.rotation.y=.575*wave+hello*.74
        1:
            var push:=sin(t*2.467)
            var angle:=Basis(X,push*.696)*Basis(Z,-.403)
            paddle.transform=Transform3D(angle,Vector3(.981,1.173,.427))
            var local:=pilot.transform.affine_inverse()*paddle.transform
            pilot.reach("_R",local*(Y*.179))
            pilot.reach("_L",local*(-Y*.164))
        2:vessel.pull(dt0,distance,hail)
        3:
            var a:=t*3.868
            twirl.rotation.x=a
            pets[2].position.y=.386+.898*pow(maxf(.0,cos(a)),.691)+.181*hello
            pets[2].rotation.z=.131*sin(a)
        4:
            var k:=Basis(X,.139*wave)*Basis(Z,.13*sin(t*4.711))
            paddle.transform=Transform3D(k,Vector3(.123*wave,1.698+.481*hello+.161*wave,.632))
            var local:=pilot.transform.affine_inverse()*paddle.transform
            pilot.reach("_R",local*(X*.363))
            pilot.reach("_L",local*(-X*.363))
        6:
            twirl.rotation.y=1.146*cos(dt0*1.591)+hello*TAU
            fin.rotation.y=.611*sin(t*7.9)
            eyes.position=Vector3(.066*sin(t*3.3),.037*wave+.071*hello,.0)
    if pilot:
        pilot.visible=near
        if near:
            pilot.turn=Vector2(.621*sin(t*1.876),.119*cos(3.641*t)+.243*hello)
            pilot.mood="Grin" if hello>.1 else "Smile"
            if zone in [0,2,5]:
                pilot.play("flag" if hello>.0 else "drive",.2)
                pilot.reach("_R",Vector3(.209,.816,.352),1.-hello)
            pilot.advance(dt)
    if near:
        for i in pets.size():animal.cycle(pets[i],fposmod(t*.661+i*.292,1.))
