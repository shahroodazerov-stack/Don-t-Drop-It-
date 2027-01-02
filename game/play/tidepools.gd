## A runaway school of fish at the lily pond. At the next inlet the
## lifeguard scores the pair of seals diving in relay.
extends "res://play/basin.gd"
const SPANS:={"Lily pond":Vector2(8.873,6.063),"Diving school":Vector2(9.624,5.976)}
const BASE:=Vector3(-2.862,1.678,-.248)
const FEATHERS:=Color("95b5bd")
const SKY:=Color("547493")
const WING:=Color("2b526b")
const TWINE:=Color("d4813e")
const MOON:=Color("fffed9")
const LAGOON:=Color("425f5a")
var neck:Node3D
var throat:Node3D
var head:Node3D
var beak:Node3D
var catch:Node3D
var ducks:Array[Node3D]=[]
var sleeve:Node3D
var baby:Node3D
var bell:Node3D
var hoop:Node3D
var spring:Node3D
var judge:Actor

func dress() -> void:
    if site.title=="Lily pond":_lilies()
    else:_diving()

func move(t:float,hail:bool,view:Vector3) -> void:
    if site.title=="Lily pond":_swim(t,hail,view)
    else:_jump(t,hail)

func _lilies() -> void:
    dye=Color("5d7751")
    pool(O,w*2.-1.61,h*2.-1.749,false)
    path(-6.386,1.36)
    put(794,-5.167,2.182,1.084,.0,-.377)
    put(857,-5.418,-3.031,.828)
    put(805,3.931,-3.741,.891,.0,-.338)
    put(855,.369,3.418,1.742)
    put(856,-2.788,3.688,1.181)
    put(858,.145,-3.152,1.042)
    put(801,6.135,3.223,1.479,.0,.328)
    put(806,-6.521,.096,1.198,-.13,.037)
    # Roll a mossy bank around the pool. The larger rocks turn in at
    # the corners, with a low foreground to see the heron's reflection.
    for side in [-1.,1.]:
        for i in 26:
            var b:Vector3=Z*(h-.905)*side+X*((w-.975)*(i/12.5-1.))
            b.z+=.187*sin(i*2.361+side)
            _hummock(b,.637+.198*sin(i*3.+side),.535 if side<0. else .251+.113*sin(i*2.313),i+int(side+1.))
        for i in 15:
            var b:Vector3=X*(w-.856)*side+Z*((h-1.)*(i/7.-1.))
            _hummock(b,.716+.199*sin(i*2.+side),.363+.149*cos(i),i)
        for k in [-1.,1.]:
            var p:=Vector3(side*7.168,.0,k*4.483)
            _hummock(p,1.172,.542,39+int(2.*k+side))
    for k in [Vector3(5.319,.0,2.812),Vector3(5.586,.0,-2.598),Vector3(-3.714,.0,-3.01)]:
        _rushes(k)
    for i in 4:
        var p:=Vector3(.944*i-1.433,.06,4.694+.216*sin(i*3.47))
        g.oval(p,Vector3(.673,.193,.44),IVY,8,4)
        if i==3:_rushes(p)
    helper(1107,-6.375,-1.361,.791,"lookout",.461)
    animal(1053,Vector3(6.269,.257,3.261),-.774,.892)
    _wader()
    catch=animal(1050,O,1.04,1.331)
    ducks.append(animal(1028,O,.0,1.482))
    for i in 4:ducks.append(_duckling(i))
    rings(9)
    drops(13)

func _hummock(at:Vector3,r:float,rise:float,i:int) -> void:
    var m:Color=[FIR_MOSS,LAGOON,IRON,IVY,Color("808458")][i%5]
    g.oval(at,Vector3(r,rise,r*.847),m,7,4,Basis(Y,i*1.136))
    if i%4==1:
        var p:=at+Y*rise
        bloom(p+Y*.137,.191,FOAM)
        bloom(p+X*.231+Y*.084,.148,Tin.PINK,.568)

const FIR_MOSS:=Color("578745")
func _rushes(p:Vector3) -> void:
    for i in 8:
        var base:=p+X*.484*sin(i*1.784)+Z*.463*cos(i*.884)
        var tip:=base+Vector3(.241*sin(i),.683+.141*(i%5),.216*cos(i))
        g.rod(base,tip,.018,LIME,5)
        g.rod(tip,tip+(tip-base)*.332,.064,BARK,7,.043)
        g.rod(base,tip+X*.413,.086,IVY,5,.001)

func _duckling(i:int) -> Node3D:
    var m:=Tin.new()
    var down:=Color("f9c44a") if i!=3 else Color("e49a53")
    m.oval(Y*.134,Vector3(.233,.164,.297),down,9,5)
    m.bulb(Y*.334+Z*.183,.188,down)
    m.oval(Y*.301+Z*.361,Vector3(.122,.052,.109),TWINE,8,4)
    for k in [-1.,1.]:
        m.bulb(Vector3(.126*k,.357,.303),.036,Tin.INK)
        m.oval(Vector3(.187*k,.166,-.046),Vector3(.076,.108,.154),PAPER,7,4)
    m.rod(Y*.17-Z*.142,Y*.282-Z*.358,.108,down,7,.012)
    return m.fit(lot,"Duckling")

func _wader() -> void:
    var body:=BASE-X*.458
    for i in [-1.,1.]:
        var hip:Vector3=body+Z*.21*i
        var knee:=hip-Y*.761-X*.112
        g.rod(knee,hip,.057,TWINE)
        g.rod(knee,knee-Y*.9+X*.188,.048,LEMON)
        g.bulb(knee,.083,TWINE)
    g.oval(body,Vector3(.964,.523,.492),FOAM,12,7,Basis(Z,.176))
    g.rod(body-X*.516,body-X*1.672-Y*.156,.353,WING,8,.039)
    for side in [-1.,1.]:
        var wing:Vector3=body+Z*.332*side
        g.oval(wing-X*.21,Vector3(.806,.391,.219),SKY,10,5,Basis(Z,.184))
        for i in 4:
            g.oval(wing+Vector3(-.678+i*.224,.087+.088*i,side*.131),Vector3(.481,.144,.106),FEATHERS,7,4,Basis(Z,.342))
    var arm:=Tin.new()
    arm.rod(O,X,.243,SALT,10,.143)
    neck=arm.fit(lot,"Long reach")
    var upper:=Tin.new()
    upper.bulb(O,.147,SALT)
    upper.rod(O,X,.143,MOON,10,.193)
    throat=upper.fit(lot,"Gullet")
    var brain:=Tin.new()
    brain.oval(O,Vector3(.444,.287,.281),FOAM,11,6)
    brain.oval(Y*.165-X*.089,Vector3(.424,.133,.287),WING)
    for side in [-1.,1.]:
        brain.rod(Vector3(-.177,.224,.101*side),Vector3(-.931,.33,.162*side),.092,WING,6,.003)
        var eye:=Vector3(.157,.061,.228*side)
        brain.bulb(eye,.153,LEMON)
        brain.bulb(eye+Vector3(.071,-.033,.089*side),.076,DARK_EYE)
        brain.bulb(eye+Vector3(.094,.008,.149*side),.023,FOAM)
    head=brain.fit(lot,"Fisher")
    var bill:=Tin.new()
    bill.rod(O,X*1.294,.151,LEMON,8,.025)
    bill.rod(O-Y*.082,X*1.26-Y*.037,.092,TWINE,8,.008)
    beak=bill.fit(lot,"Bill")

const DARK_EYE:=Color("14233e")
func _link(part:Node3D,start:Vector3,end:Vector3) -> void:
    part.transform=Transform3D(Basis(Quaternion(X,start.direction_to(end))).scaled_local(Vector3(start.distance_to(end),1.,1.)),start)

func _swim(t:float,hail:bool,view:Vector3) -> void:
    var u:=fposmod(t*.289,1.)
    var dip:=smoothstep(.274,.408,u)-smoothstep(.431,.615,u)
    var aim:=BASE+Vector3(.677+.61*dip,1.366+.17*sin(5.*t)*(1.-dip)-2.025*dip,.0)
    var middle:=BASE.lerp(aim,.5)
    var length:=BASE.distance_to(aim)
    var arc:=sqrt(maxf(.0,.804*.804-.25*length*length))
    var elbow:=middle+Z.cross(BASE.direction_to(aim))*arc
    _link(neck,BASE,elbow)
    _link(throat,elbow,aim)
    var tilt:=-.194-.663*dip+(.186 if hail else .0)
    var turn:=-.41*(1.-dip)*clampf(1.-view.length()*.046,.0,1.)
    head.transform=Transform3D(Basis(Y,turn)*Basis(Z,tilt*.57),aim)
    beak.transform=Transform3D(Basis(Y,turn)*Basis(Z,tilt),aim+head.basis.x*.238)
    var tip:=Vector3(-.504,.087,-.248)
    var age:=clampf((u-.396)/.221,.0,1.)
    var skip:=clampf((u-.317)/.346,.0,1.)
    var point:=tip+Vector3(1.232-2.741*skip,3.919*skip*(1.-skip)-.307,1.449*skip)
    if catch:
        catch.transform=Transform3D((Basis(Y,-1.091)*Basis(X,2.21*(skip-.5))).scaled(Vector3.ONE*1.351),point)
        town.wildlife.cycle(catch,fposmod(t*2.941,1.))
    splash(0,13,tip,age,.653)
    ripple(0,tip,1.142*sin(PI*age),t)
    for i in 2:ripple(i,BASE-X*.378+Z*(i-.5)*.43,.273+.07*sin(t*2.632+i),t)
    for i in ducks.size():
        var bird:=ducks[i]
        var a:=t*.711-i*.399
        var p:=Vector3(3.027+1.842*sin(a),.0,1.385+1.796*cos(a))
        var aspect:=PI*.5+a
        p.y=height(p,t)-(.186 if i==0 else .047)+.032*sin(i*2.+4.*t)
        var paddle:=.084*sin(t*6.+i)
        if not bird:continue
        if i==0:
            town.wildlife.cycle(bird,fposmod(t*.73,1.))
        elif hail:
            p.y+=.423*maxf(.0,sin(t*8.-i*.825))
        bird.transform=Transform3D((Basis(Y,aspect)*Basis(Z,paddle)).scaled(Vector3.ONE*(1.482 if i==0 else .992)),p)
        ripple(3+i,p,.579 if i==0 else .365,t)
    ripple(8,Vector3(6.19,.0,3.091),.867+.043*sin(t*2.),t)

const ROOT:=Vector3(-5.842,2.321,.874)
const REACH:=3.9
const SCALE_SEAL:=1.186
const AXLE:=Vector3(1.396,3.946,.874)
const ENTER:=Vector3(4.86,.079,.874)

func _diving() -> void:
    dye=Color("7dabb1")
    pool(Vector3(2.162,.0,.0),13.345,10.172)
    path(-6.274,1.892)
    anchor(720,Vector3(-6.228,-.006,1.317),.702)
    put(715,1.407,-4.231,.972)
    for i in 3:
        var p:=Vector3(-1.65+i*2.81,.0,-4.226)
        g.oval(p,Vector3(1.418,.53,.938),IRON,7,4)
    put(859,6.123,-3.454,1.038)
    # Weathered red and ivory panels clip onto the old cliff net,
    # catching the shadow of the seal as it clears the hoop.
    for i in 11:
        var color:=FOAM if i%2==0 else Color("e16744")
        var p:=Vector3(-1.239+i*.537,2.823,-2.837)
        var lift:=.159*sin(i*3.271)
        g.block(p,Vector3(.541,3.913+lift,.174),color)
        g.block(p+Y*1.877+Z*.088,Vector3(.541,.153,.061),TARP)
        g.block(p-Y*1.884+Z*.088,Vector3(.541,.158,.064),TARP)
    for i in 3:
        buoy(Vector3(-.417+i*1.777,5.249,-2.628),1.152,.0)
    put(188,-6.46,-1.907,1.237)
    put(191,-6.487,1.191,1.224)
    put(183,-6.344,1.441,1.028,.924,PI*.5)
    for x in [-7.961,-5.809]:
        for z in [.413,1.39]:
            var p:=Vector3(x,.0,z)
            g.rod(p,p+Y*2.214,.075,TARP)
            g.rod(p+Y*.558,p+Y*2.161-X*.43,.048,SALT)
    g.block(Vector3(-6.958,2.103,.898),Vector3(2.768,.286,1.694),TARP)
    for z in [.224,1.539]:
        for i in [-8.116,-6.891]:
            var top:=Vector3(i,3.139,z)
            g.rod(top,top-Y*.944,.048,FOAM)
        g.rod(Vector3(-8.176,3.139,z),Vector3(-6.831,3.139,z),.047,FOAM)
    # A slope under the springboard brings the seal up from the water.
    var tail:=Vector3(-8.076,2.23,-.031)
    for x in [-8.069,-6.279]:
        g.rod(Vector3(x,2.476,-.07),Vector3(x,.187,-4.378),.123,LEMON)
    g.block(tail+Vector3(.913,-1.082,-2.198),Vector3(1.863,.202,4.941),JADE,Basis(X,-.466))
    var board:=Tin.new()
    board.block(X*REACH*.48,Vector3(REACH+.674,.157,1.431),REED)
    board.block(X*REACH*.48+Y*.109,Vector3(REACH+.646,.103,1.454),FOAM)
    for i in 6:
        board.block(X*(REACH-.23*i)+Y*.161,Vector3(.107,.042,1.419),FLAG)
    spring=board.fit(lot,"Spring",ROOT)
    var ring:=Tin.new()
    ring.pose=Transform3D(Basis(Y,PI*.5),O)
    ring.ring(O,1.564,.128,.135,LEMON,32)
    for i in 12:
        var r:=Basis(Z,TAU*i/12.)
        ring.block(r*Y*1.496,Vector3(.257,.143,.167),FOAM,r)
    hoop=ring.fit(lot,"Brass hoop",AXLE)
    g.rod(AXLE-Z*1.503,AXLE-Z*4.333,.066,IRON)
    g.rod(AXLE-Z*4.331,AXLE-Z*4.331-Y*3.893,.097,IRON)
    g.rod(AXLE-Z*3.011,AXLE-Z*4.343-Y*1.422,.066,IRON)
    buoy(Vector3(-4.171,1.878,2.909),1.176,.271,true)
    jetty(7.606,.621,2.41,4.139)
    var high:=Vector3(7.693,2.283,.588)
    for side in [-1.,1.]:
        g.rod(high+Z*.54*side,high+Y*1.531+Z*.54*side,.054,LEMON)
        for axis in [-1.,1.]:
            var foot:Vector3=high+X*.325*axis+Z*.521*side
            g.rod(foot,foot-Y*1.937+X*.234*axis,.068,FOAM)
    for i in 5:
        var p:=high+Vector3(.437+.052*i,-.403*i,.0)
        g.rod(p-Z*.534,p+Z*.534,.046,FLAG)
    g.block(high,Vector3(1.32,.137,1.31),TARP)
    g.rod(high+Y*1.504,high+Y*2.037,1.202,FLAG,9,.169)
    g.rod(high+Y*1.461,high+Y*1.546,1.224,FOAM,9,1.181)
    judge=seated(1098,high+Y*.096,-1.163,1.04)
    var score:=Tin.new()
    score.rod(O,Y*.836,.043,BARK)
    score.rod(Y*.856-Z*.068,Y*.856+Z*.068,.435,FOAM,14)
    score.star(Y*.856+Z*.101,.351,Tin.RED)
    bell=score.fit(lot,"Score")
    helper(1096,-6.481,3.214,1.181,"clap")
    baby=animal(1057,O,1.54,SCALE_SEAL)
    sleeve=animal(1057,O,.0,1.)
    animal(1061,high+Y*2.042,.957,1.186)
    rings(4)
    drops(23)

func _jump(t:float,hail:bool) -> void:
    var u:=fposmod(.157*t,1.)
    var a:=fposmod(u,.5)
    _springboard(a)
    _leap(baby,t,u,SCALE_SEAL,2)
    _leap(sleeve,t,fposmod(u+.5,1.),1.,3)
    var wet:=clampf((fposmod(u-.433,.5))*5.849,.0,1.)
    ripple(0,ENTER,1.771*sin(PI*wet),t)
    ripple(1,ENTER,1.221*sin(PI*wet),t)
    splash(0,23,ENTER,wet,1.297)
    var v:=clampf((a-.214)/.294,.0,1.)
    hoop.rotation.x=.114*sin(25.*v)*sin(PI*v)
    var moment0:=fposmod(u-.327,.5)
    var up:=smoothstep(.042,.143,moment0)-smoothstep(.259,.368,moment0)
    if hail:up=1.
    var wrist:=Vector3(.414,.719+.589*up,.271)
    judge.reach("_R",wrist,1.)
    bell.transform=Transform3D(Basis(Z,-1.48+up*1.613),judge.transform*wrist)
    bell.visible=up>.209

func _springboard(u:float) -> void:
    var spring0:=smoothstep(.123,.178,u)-smoothstep(.178,.217,u)
    var bend:=-.132*spring0
    if u>.203:bend+=.073*exp(-14.*(u-.203))*sin(117.*(u-.203))
    spring.rotation.z=bend

func _leap(seal:Node3D,t:float,u:float,s:float,i:int) -> void:
    var tilt:=.0
    var yaw:=PI*.5
    var v:=clampf((u-.214)/.294,.0,1.)
    var at:=ROOT+X*REACH+Y*.175
    var p:=at.lerp(ENTER-Y*.849,v)
    var dip:=Vector3(.0,.376*s,.0)
    # Follow the parabola through the hoop. Aim the seal's nose up
    # on take-off and down on entry, rotating about the chest.
    if u<.214:
        var run:=smoothstep(.008,.191,u)
        p=ROOT+spring.basis*Vector3(lerpf(-1.297,REACH,run),.167,.0)
        tilt=spring.rotation.z+smoothstep(.157,.214,u)*.827
        yaw=lerpf(.0,PI*.5,smoothstep(.0,.069,u))
    elif u<.508:
        p.y+=10.738*v*(1.-v)
        tilt=atan2(10.738*(1.-2.*v)-3.241,6.799)
    else:
        var laps:=smoothstep(.544,.913,u)
        p=Vector3(4.861-12.017*laps,-1.23,-1.224)
        var surface:=smoothstep(.509,.573,u)-smoothstep(.711,.817,u)
        p.y+=.817*surface+smoothstep(.816,.917,u)*1.598
        p.z=lerpf(.874,-1.271,smoothstep(.494,.596,u))-2.541*smoothstep(.719,.846,u)
        p.z=lerpf(p.z,ROOT.z,smoothstep(.912,1.,u))
        if u>.916:p.y=lerpf(.298,2.492,(p.z+3.816)/(ROOT.z+3.816))
        yaw=-PI*.5+PI*.5*smoothstep(.762,.932,u)
        tilt=.432*sin(PI*smoothstep(.921,1.,u))
    var lean:=Basis(Z,tilt) if u<.51 else Basis(X,-tilt)
    seal.transform=Transform3D((lean*Basis(Y,yaw)).scaled(Vector3.ONE*s),p+dip-lean*dip)
    town.wildlife.cycle(seal,fposmod(t*1.273+i*.29,1.))
    var trail:=clampf((u-.539)/.208,.0,1.)
    ripple(i,p,.867*sin(PI*trail),t)
