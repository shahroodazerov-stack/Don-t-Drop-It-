## Port Limone's working waterfront. Each shop uses a real catalogue
## part as the hinge, spindle, or gate of a larger activity.
extends "res://play/basin.gd"
const SPANS:={"Chandlery":Vector2(8.715,5.328),"Puncture club":Vector2(8.817,5.362),"Quay repairs":Vector2(9.457,6.478)}
const STONE:=Color("af8b79")
const OIL:=Color("172e4a")
const CORAL:=Color("d56748")
const MINT:=Color("69ac96")
var operator0:Actor
var dog:Node3D
var cat:Node3D
var boot:Node3D
var rod:Node3D
var tackle:Node3D
var tyre:Node3D
var spare:Node3D
var tug:Node3D
var rollers:Array[Node3D]=[]
var shutter:Dictionary
var signals:Dictionary
var paddle:Dictionary
var bubbles:MultiMesh

func dress() -> void:
    match site.title:
        "Chandlery":_tackle()
        "Puncture club":_tyreshop()
        "Quay repairs":_wash()

func move(t:float,hail:bool,_view:Vector3) -> void:
    match site.title:
        "Chandlery":_line(t,hail)
        "Puncture club":_chase(t,hail)
        "Quay repairs":_polish(t,hail)

const GRIP:=Vector3(.466,1.895,1.391)
const BOOT:=Vector3(4.514,.143,1.544)
func _tackle() -> void:
    dye=Color("638d91")
    pool(Vector3(4.76,.0,.142),6.567,8.543)
    path(-1.685,1.733)
    # The pump and the chandlery share a working slip. The till
    # window opens onto the jetty.
    anchor(969,Vector3(4.651,-.124,-2.726))
    house(-2.531,-1.376,9.539,3.47,4.632,Color("cc6943"),SALT)
    for i in 3:
        window(Vector3(-5.684+3.07*i,3.35,-1.258),1.453,1.138,FOAM,i==1,true)
    g.block(Vector3(-2.527,4.695,-3.127),Vector3(10.13,.256,4.152),TARP)
    for i in 25:
        var p:=Vector3(-7.347+.398*i,4.842,-3.127)
        g.rod(p+Z*2.119,p-Z*2.086,.145,JADE,6)
    window(Vector3(-5.261,1.35,-1.264),2.312,.937,TARP,true)
    door(Vector3(-2.22,.0,-1.278),1.271,2.241,TARP,true)
    window(Vector3(.245,1.252,-1.256),1.424,1.183,PAPER)
    put(449,1.587,-.887,1.482,1.271)
    for i in 11:
        var p:=Vector3(-7.016+i*.371,2.446,-.453)
        var fabric:=TARP if i%2 else FOAM
        g.block(p,Vector3(.373,.1,1.989),fabric,Basis(X,.217))
        g.rod(p+Vector3(-.187,-.306,.938),p+Vector3(.187,-.306,.938),.267,fabric,7)
    put(965,-5.246,.192,1.,.0,PI*.5)
    paddle=put(39,-6.151,3.473,1.517,.728,.22)
    paddle.attached=true
    put(36,-4.076,2.072,1.431,.0,.398)
    put(433,-4.55,2.31,1.123)
    put(156,-7.657,2.372,1.223)
    for side in [-1.,1.]:
        var p:Vector3=Vector3(-6.151,.0,3.473)+X*side*.613
        g.block(p+Y*.68,Vector3(.172,1.451,.271),TARP)
        g.block(p+Y*.139,Vector3(.192,.169,.968),BARK)
    # A wooden fish over the door, carved scales picked out in gold.
    var sign0:=Vector3(-2.361,4.743,-.436)
    g.rod(sign0,sign0-Z*1.237,.086,BARK)
    g.oval(sign0,Vector3(1.368,.639,.204),TARP,13,6)
    g.oval(sign0+Z*.043,Vector3(1.235,.51,.182),JADE)
    g.cut(PackedVector2Array([Vector2(-1.662,.518),Vector2(-.915,.0),Vector2(-1.61,-.574)]),sign0,.971,.219,TARP)
    g.bulb(sign0+Vector3(.741,.118,.206),.174,LEMON)
    g.bulb(sign0+Vector3(.795,.131,.351),.067,OIL)
    for j in 3:
        g.oval(sign0+Vector3(-.713+j*.356,.0,.192),Vector3(.098,.294,.041),PAPER)
    # A high stool overlooks the water.
    jetty(.433,1.378,2.238,1.997,.733)
    crate(Vector3(-.311,.732,1.511),.923)
    operator0=seated(1095,Vector3(-.074,1.554,1.518),PI*.5,1.034)
    for i in [-1.,1.]:
        operator0.reach("_L" if i<.0 else "_R",Vector3(i*.129,.82,.46),1.)
    cat=animal(1059,Vector3(.863,.736,2.02),1.317,1.259)
    var stick:=Tin.new()
    stick.rod(-X*.31,X*4.124,.081,BARK,8,.019)
    stick.rod(-X*.246,X*.318,.096,TWINE)
    stick.rod(Vector3(.233,-.141,-.087),Vector3(.233,-.141,.163),.168,TARP)
    stick.bulb(Vector3(.23,-.141,.168),.073,LEMON)
    rod=stick.fit(lot,"Rod",GRIP)
    var string:=Tin.new()
    string.rod(O,-Y,.019,RUBBER,4)
    tackle=string.fit(lot,"Line")
    var bait:=Tin.new()
    bait.rod(-Y*.211,-Y*1.221,.247,LEMON,9,.232)
    bait.rod(-Y*.179,-Y*.32,.291,TARP)
    bait.oval(Vector3(.189,-1.108,.0),Vector3(.49,.266,.269),LEMON)
    bait.block(Vector3(.173,-1.29,.0),Vector3(.976,.153,.523),BARK)
    bait.ring(Vector3(.0,-.152,.0),.173,.038,.058,IRON,13)
    bait.bulb(Y*.255,.142,FLAG)
    bait.rod(Y*.19,Y*.244,.149,FOAM)
    boot=bait.fit(lot,"A left boot")
    drops(12)
    rings(2)

const TWINE:=Color("ec9d45")
func _line(t:float,hail:bool) -> void:
    var u:=fposmod(.226*t,1.)
    var pull:=smoothstep(.248,.413,u)-smoothstep(.668,.953,u)
    var angle:=.017+.659*pull+.049*sin(14.*t)*pull
    rod.rotation.z=angle
    var tip:=GRIP+rod.basis.x*4.124
    var end:=Vector3(tip.x,LEVEL-.195+3.171*pull,tip.z)
    var swing:=.176*sin(7.*t)
    end+=X*swing*pull
    var strand:=Basis(Quaternion(-Y,tip.direction_to(end))).scaled_local(Vector3(1.,end.distance_to(tip),1.))
    tackle.transform=Transform3D(strand,tip)
    boot.transform=Transform3D(Basis(Z,swing),end)
    operator0.mood="Gasp" if pull>.679 else "Smile"
    if paddle.has("node"):Motion.pose(paddle.node,town.db.assets[39],"Spin",fposmod(t*194.,360.))
    var launch:=clampf((u-.279)*5.657,.0,1.)
    var drop:=clampf(fposmod(u-.787,1.)*5.536,.0,1.)
    var wet:=launch if u>.263 and u<.743 else drop
    var hit:=BOOT-X*(.33 if u<.743 else .0)
    splash(0,12,hit,wet,1.231)
    for j in 2:ripple(j,hit,(1.114+j*.316)*sin(wet*PI),t)
    town.wildlife.cycle(cat,fposmod(t*.767,1.))
    cat.position.y=.736+sin(PI*launch)*(.506 if hail else .335)

const BEND:=2.311
const LENGTH:=8.669
const CIRCUIT:=2.*(LENGTH+PI*BEND)
const MIDDLE:=Vector3(.227,.0,1.629)
func _tyreshop() -> void:
    dye=Color("846553")
    path(7.373,1.381)
    put(1450,.138,-3.368,.938,.0,-.376)
    signals=anchor(1499,Vector3(-5.993,.0,-3.284))
    signals.attached=true
    put(1444,-3.539,-3.216,1.076,.0,.298)
    put(1445,-3.634,-2.138,.813,.0,-.461)
    put(1446,1.612,1.337,1.223,1.046)
    put(1447,5.139,-2.669,.837,.0,-.791)
    # A pair of club bikes share a rack next to the call box.
    for i in 2:
        var p:=Vector3(4.577+i*2.487,.0,-4.097)
        g.block(p+Y*.235,Vector3(.194,.492,1.169),IRON)
        g.rod(p,p+Y*1.829,.066,TARP)
        g.rod(p+Y*1.727,p+Y*1.727+Z*.497,.081,TARP)
        extra(1192+i,p.x,p.z+.319,1.198,.559,-PI*.5)
    # The repair stand doubles as a bandstand for the club's time trial.
    house(3.841,-4.671,8.752,.562,3.542,Color("ef9d53"),TARP)
    for i in 2:
        window(Vector3(4.582+2.437*i,2.573,-4.618),1.376,1.137,PAPER,i==1)
    for i in 17:
        var p:=Vector3(-.256+.539*i,3.638,-3.714)
        var fabric:=FOAM if i%2 else Color("db5538")
        g.block(p,Vector3(.542,.115,2.841),fabric,Basis(X,.193))
        g.rod(p+Vector3(-.273,-.276,1.36),p+Vector3(.273,-.276,1.36),.193,fabric,8)
    for x in [3.312,5.899,8.31]:
        var p:=Vector3(x,.0,-2.792)
        g.rod(p,p+Y*3.432,.065,TARP)
    g.block(Vector3(5.831,.493,-3.737),Vector3(5.384,.151,.391),REED)
    g.block(Vector3(5.831,.284,-3.781),Vector3(5.176,.491,.233),TARP)
    g.ring(Vector3(.972,3.922,-2.978),.898,.251,.342,RUBBER,24)
    g.ring(Vector3(.972,3.922,-2.978),.672,.094,.359,LEMON,24)
    g.star(Vector3(.972,3.922,-2.978),.436,FOAM)
    g.rod(Vector3(.972,3.922,-3.112),Vector3(.972,3.922,-3.052),.694,FLAG,24)
    extra(441,-2.496,1.467,1.07,.0,PI*.481)
    bench(2.061,1.527,2.942,1.119,1.023,TARP)
    extra(422,2.542,1.647,1.237,1.041,.473)
    extra(424,2.999,1.586,1.139,1.033)
    helper(1066,.19,1.927,.326,"worry")
    helper(1071,2.513,-3.369,-.366,"laugh")
    operator0=helper(1072,-1.186,1.609,-1.466,"hold")
    # A checkered pennant on a pair of vertical struts.
    for side in [-1.,1.]:
        var foot:=Vector3(-.399+side*3.238,.0,1.33)
        g.rod(foot,foot+Y*3.788,.072,REED)
        g.rod(foot+Y*2.939,foot+Y*3.719,.078,MILK_WHITE)
        g.bulb(foot+Y*3.907,.134,LEMON)
    for i in 26:
        var p:=Vector3(-3.51+.249*i,3.366-.192*sin(i*PI/25.),1.332)
        for j in 2:g.block(p+Y*.231*j,Vector3(.256,.237,.079),OIL if (i+j)%2 else MILK_WHITE)
    # Two faded streaks show the path of the escaping spare on the yard.
    for i in 66:
        var p:=_lap(i*CIRCUIT/66.)
        var q:=_lap((i+.824)*CIRCUIT/66.)
        g.rod(p+Y*.013,q+Y*.013,.021,RUBBER,5)
        if i%2:g.rod(p+Y*.012-Z*.123,q+Y*.012-Z*.123,.014,STONE,4)
    tyre=_wheel(1.,FLAG)
    spare=_wheel(.732,LEMON)
    spare.position=Vector3(-2.552,1.774,1.476)
    dog=animal(1058,O,.0,1.473)

const MILK_WHITE:=Color("fff5d8")
func _wheel(scale0:float,col:Color) -> Node3D:
    var ring:=Tin.new()
    ring.pose=Transform3D(Basis(Y,PI*.5),O)
    ring.ring(O,.732,.268,.282,RUBBER,24)
    ring.ring(O,.586,.089,.339,MILK_WHITE,24)
    ring.ring(O,.462,.087,.266,col,24)
    ring.rod(-Z*.218,Z*.218,.129,IRON,9)
    for i in 12:
        var turn:=Basis(Z,i*TAU/12.)
        ring.rod(O,turn*X*.442,.041,col,5)
        if i%3==0:ring.block(turn*X*.612,Vector3(.167,.093,.318),col,turn)
    var wheel:=ring.fit(lot,"Tyre")
    wheel.scale=Vector3.ONE*scale0
    return wheel

func _lap(distance:float) -> Vector3:
    var s:=fposmod(distance,CIRCUIT)
    var radius:=X*LENGTH*.5
    if s<LENGTH:return MIDDLE-radius+X*s+Z*BEND
    s-=LENGTH
    if s<PI*BEND:return MIDDLE+radius+Basis(Y,s/BEND)*Z*BEND
    s-=PI*BEND
    if s<LENGTH:return MIDDLE+radius-X*s-Z*BEND
    return MIDDLE-radius-Basis(Y,(s-LENGTH)/BEND)*Z*BEND

func _chase(t:float,hail:bool) -> void:
    var s:=4.231*t
    var p:=_lap(s)
    var tangent:=_lap(s-.085).direction_to(_lap(s+.085))
    var turn:=Basis.looking_at(tangent,Y,true)
    var twist:=smoothstep(LENGTH*.5-.628,LENGTH*.5+.936,absf(p.x-MIDDLE.x))
    var lean:=Basis(Z,-.543*twist)
    tyre.transform=Transform3D(turn*lean*Basis(X,s/.732),p+turn*lean*Y*.732)
    var track:=s-2.096+.624*sin(t*3.187)
    var paws:=_lap(track)
    var nose:=_lap(track-.118).direction_to(_lap(track+.121))
    dog.transform=Transform3D((Basis.looking_at(nose,Y,true)*Basis(Z,-twist*.109)).scaled(Vector3.ONE*1.473),paws+Y*.051)
    town.wildlife.walk(dog,track/1.473)
    spare.rotation.x=fposmod(3.226*t,TAU)
    if signals.has("node"):Motion.pose(signals.node,town.db.assets[1499],"Beacon",fposmod(t*247.,360.))
    if not hail:operator0.mood="Gasp" if paws.z>2.94 else "Smile"

const SLIP:=Vector3(-1.677,.0,-.274)
func _wash() -> void:
    dye=Color("847979")
    path(6.827,2.062)
    shutter=anchor(1221,SLIP)
    shutter.driven=true
    put(722,6.744,-4.791,1.097,.0,.132)
    put(1455,5.844,2.161,1.,.0,-.453)
    put(1451,7.793,.613,1.,.0,-.427)
    put(1449,-7.557,2.666,1.,.0,-.633)
    for side in [-1.,1.]:
        var p:Vector3=SLIP+X*4.451*side
        g.block(p+Y*3.034-Z*2.924,Vector3(.652,6.161,5.875),CORAL)
        g.block(p+Y*6.114-Z*2.918,Vector3(.847,.244,5.904),BUFF)
        g.block(p+Y*.351-Z*2.916,Vector3(.839,.708,6.192),STONE)
        g.block(p+Y*4.482+Z*.618,Vector3(.857,.357,1.331),FOAM)
        g.bulb(p+Y*4.474+Z*1.241,.197,BULB)
    g.block(SLIP-Z*5.676+Y*3.041,Vector3(8.394,6.136,.417),OIL)
    g.block(SLIP-Z*2.934+Y*6.138,Vector3(9.531,.24,5.581),TARP)
    for j in 21:
        var p:=SLIP+Vector3(-4.567+j*.457,6.229,-2.979)
        g.rod(p+Z*2.717,p-Z*2.81,.178,TARP,7)
    # A roller cradle runs all the way from the shed to the stop.
    for i in 23:
        var p:=SLIP+Z*(5.643-i*.501)+Y*.314
        g.rod(p-X*1.413,p+X*1.413,.174,IRON,9)
        for k in [-1.,1.]:
            g.rod(p+X*1.3*k,p+X*1.376*k,.24,LEMON)
    g.block(SLIP+Y*.106,Vector3(2.837,.213,11.583),BARK)
    g.block(SLIP+Y*.692+Z*5.755,Vector3(3.027,.452,.246),FLAG)

    for side in [-1.,1.]:
        var p:=SLIP+Vector3(side*1.872,.115,2.115)
        g.rod(p,p+Y*3.647,.112,IRON)
        g.rod(p+Y*3.524,p+Y*3.854,.33,OIL)
        g.rod(p+Y*3.789,p+Y*3.916,.284,LEMON)
        var wool:=Tin.new()
        for i in 13:
            var at:=Y*(.155+i*.221)
            var col:Color=[MINT,SALT,TARP,JADE][i%4]
            wool.rod(at,at+Y*.216,.82,col,9,.877)
            for k in 3:
                var turn:=Basis(Y,.274*i+k*TAU/3.)
                wool.block(at+turn*Z*.565+Y*.139,Vector3(.214,.232,.801),col,turn)
        rollers.append(wool.fit(lot,"Brush",p))
    var vessel:Node3D=town.db.instance(1196)
    tug=Node3D.new()
    lot.add_child(tug)
    tug.add_child(vessel)
    vessel.position=Y*.55
    town._cull(tug,80.)
    var dolly:=Tin.new()
    for z in [-1.734,.0,1.366]:
        dolly.block(Z*z,Vector3(1.93,.199,.37),BARK)
        for i in [-1.,1.]:
            dolly.block(Vector3(.724*i,.178,z),Vector3(.372,.251,.357),TILE,Basis(Z,.573*i))
    dolly.block(-Z*.131,Vector3(1.551,.122,4.192),REED)
    dolly.fit(tug,"Sled")
    operator0=helper(1066,3.824,1.071,-.854,"flag")
    helper(1096,-6.616,1.277,.634,"worry")
    house(6.072,-.719,4.659,3.114,4.265,Color("72b99c"),PAPER)
    door(Vector3(7.252,.0,-.659),1.093,2.37,TILE)
    window(Vector3(5.052,2.27,-.601),1.247,2.018,FOAM,true)
    buoy(Vector3(6.724,3.416,-.381),1.132,.0)
    var soap:=Tin.new()
    soap.oval(O,Vector3.ONE*.157,Color("8ad9d0"),8,4)
    soap.bulb(Vector3(-.031,.083,.113),.058,FOAM)
    bubbles=_many(soap,"Suds",37)

func _polish(t:float,hail:bool) -> void:
    var u:=fposmod(.15*t,1.)
    var raised:=smoothstep(.011,.183,u)-smoothstep(.79,.98,u)
    if shutter.has("node"):shutter.machines.passage(shutter.node,raised)
    var slide:=smoothstep(.149,.409,u)-smoothstep(.563,.799,u)
    tug.position=SLIP+Vector3(.0,.607,-2.614+5.418*slide)
    for i in 2:
        var brush:=rollers[i]
        var sign0:=2.*i-1.
        brush.rotation.y=t*5.817*sign0
        brush.position.x=SLIP.x+sign0*(2.391-.573*slide)
    if not hail:operator0.mood="Smile" if raised>.57 else "Gasp"
    for i in bubbles.instance_count:
        var spin:=fposmod(t*.716+i*.137,1.)
        var r:=sin(spin*PI)*(.854+.072*(i%8))*slide
        var side:=1. if i%2 else -1.
        var p:=SLIP+Vector3(side*(1.494+spin*sin(i*11.)*1.132),.727+spin*(2.197+.193*(i%9)),2.472+.148*(i%10)+.819*spin)
        bubbles.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),p))
