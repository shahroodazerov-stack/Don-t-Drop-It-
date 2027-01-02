## A boxing match between the scrapper's dummy and its own shadow.
## Further down the canyon the cattlemen also run the car wash.
extends "res://play/workshop.gd"
const SPANS:={"Salvage yard":Vector2(10.247,5.356),"Water station":Vector2(9.933,5.67)}
const RED:=Color("c13a27")
const MUSTARD:=Color("f0a833")
const BLACK:=Color("252439")
const TEAL:=Color("147574")
const PALE:=Color("91d4c1")
const CYAN:=Color("39c4c0")
const CHROME:=Color("9fb1be")
var horn:=-50.

func dress()->void:
    dye=Color("ba744d")
    if site.title=="Salvage yard":_windup()
    else:_wash()

func move(t:float,hail:bool,_eye:Vector3)->void:
    if hail:horn=t
    if site.title=="Salvage yard":_box(t)
    else:_shower(t)

const GANTRY:=Vector3(-2.744,1.657,-.843)
const PUNCH:=Vector3(6.684,.0,-1.617)
const SIZE:=1.084
var magnet:Dictionary
var shear:Dictionary
var heart:Dictionary
var grab:Node3D
var body:Node3D
var face:Node3D
var arms:Array[Node3D]=[]
var legs:Array[Node3D]=[]
var gloves:Array[Node3D]=[]
var lamps:Array[Node3D]=[]
var rivets:MultiMesh
var boxer:Actor

func _windup()->void:
    path(-5.468,2.213)
    magnet=anchor(1226,GANTRY,SIZE)
    magnet.driven=true
    shear=put(1227,PUNCH.x,PUNCH.z,1.243,.0,-.133)
    shear.driven=true
    put(1453,4.943,2.648,1.127,.0,.382)
    put(1452,8.271,1.913,1.337,.0,-.137)
    put(1454,7.137,3.326,1.632,.0,.022)
    # Before the shears get the lot, the scrap man builds a prizefighter.
    heart=put(468,GANTRY.x,GANTRY.z,1.792,.0)
    heart.attached=true
    for side:float in [-1.,1.]:
        var p:=Vector3(GANTRY.x+5.354*side,.0,GANTRY.z)
        g.block(p+Y*.781,Vector3(1.223,1.58,4.073),Tin.WOOD)
        g.block(p+Y*1.503,Vector3(1.367,.309,4.387),BLACK)
        for j in 8:
            var pt:=p+Vector3(.0,.672+.197*(j%2),-1.909+j*.536)
            g.block(pt,Vector3(1.259,.742,.517),MUSTARD if j%2==0 else BLACK)
        g.block(p+Y*1.324,Vector3(1.283,.079,4.147),RED)
        for j in 3:
            var ty:=p+Vector3(side*.386,j*.371+.164,2.996)
            g.pose=Transform3D(Basis(X,PI*.5),ty)
            g.ring(O,.509,.291,.352,BLACK,14)
            g.ring(O,.341,.059,.361,IRON,14)
            g.pose=Transform3D.IDENTITY
    var mat:=Vector3(-2.694,.057,-.513)
    g.block(mat,Vector3(8.91,.143,4.437),TEAL)
    for i in 4:
        var p:=mat+Vector3(-4.333+(i%2)*8.661,.0,2.064 if i>1 else -2.042)
        var st:=p+Y*1.283
        g.rod(p,st,.111,BLACK)
        g.bulb(st,.153,CHROME)
        for j in 3:
            var a:=p+Y*(.39+.368*j)
            if i==0:g.rod(a,a+X*8.661,.046,RED)
            if i<2:g.rod(a,a+Z*4.106,.041,PAPER)
    g.pose=Transform3D(Basis(X,-PI*.5),mat+Y*.079)
    g.ring(O,1.738,.091,.018,PAPER,20)
    g.star(Z*.024,.909,RED,5,.016)
    g.pose=Transform3D.IDENTITY
    _champ()
    boxer=helper(1108,-.349,2.924,-.745,"pump",.0,1.234)
    helper(1066,-6.143,2.876,.848,"clap",.0,1.211)
    helper(1102,6.482,1.557,-1.027,"cheer",.0,1.134)
    var metal:=Tin.new()
    metal.rod(-Z*.23,Z*.23,.58,CHROME,6)
    metal.rod(-Z*.281,Z*.281,.273,BLACK,6)
    rivets=_many(metal,"Bolts",15)

func _champ()->void:
    var d:=Tin.new()
    d.block(-Y*1.428,Vector3(1.361,1.274,.764),TEAL)
    d.block(-Y*1.071,Vector3(1.663,.358,.913),PALE)
    d.block(-Y*2.139,Vector3(1.19,.344,.761),BLACK)
    d.rod(-Y*.995,-Y*.572,.318,BLACK)
    d.rod(-Y*1.563+Z*.349,-Y*1.563+Z*.461,.423,RED,12)
    d.ring(-Y*1.563+Z*.482,.438,.062,.093,MUSTARD,16)
    d.block(Vector3(.0,-2.141,.414),Vector3(.521,.242,.109),MUSTARD)
    d.star(Vector3(.0,-2.14,.476),.172,RED,5,.046)
    body=d.fit(lot,"Jack")
    d=Tin.new()
    d.block(O,Vector3(1.271,.814,.839),MUSTARD)
    d.block(Y*.362,Vector3(1.398,.199,.946),RED)
    d.block(Z*.434+Y*.089,Vector3(1.046,.388,.177),BLACK)
    d.block(Z*.438-Y*.23,Vector3(.674,.128,.073),BLACK)
    for j in 5:d.block(Vector3((j-2)*.117,-.226,.484),Vector3(.081,.089,.042),Tin.CREAM)
    face=d.fit(body,"Radio",-Y*.473)
    for i in 2:
        var s:float=1. if i else -1.
        d=Tin.new()
        d.bulb(O,.126,Tin.LIGHT)
        lamps.append(d.fit(face,"Beam",Vector3(s*.272,.079,.532)))
        d=Tin.new()
        d.rod(O,-Y*.74,.198,IRON,8,.136)
        d.bulb(O,.332,BLACK)
        for k in 3:d.rod(-Y*(.212+.162*k),-Y*(.321+.162*k),.231,CHROME)
        d.bulb(-Y*.789,.23,BLACK)
        arms.append(d.fit(body,"Jab",Vector3(s*.893,-1.121,.0)))
        d=Tin.new()
        d.rod(O,Z*.704,.146,IRON,8,.237)
        d.rod(Z*.489,Z*.721,.312,RED,10)
        d.rod(Z*.607,Z*.662,.323,PAPER,10)
        d.oval(Z*.949,Vector3(.447,.422,.516),RED)
        d.bulb(Z*.86-X*(s*.319),.22,RED)
        gloves.append(d.fit(arms[i],"Glove",-Y*.771))
        d=Tin.new()
        d.rod(O,-Y*.871,.201,IRON)
        for j in 4:d.rod(-Y*(.171+.161*j),-Y*(.263+.161*j),.239,CHROME)
        d.block(Vector3(.0,-1.004,.122),Vector3(.582,.377,.927),BLACK)
        d.block(Vector3(.0,-.974,.307),Vector3(.613,.268,.702),MUSTARD)
        legs.append(d.fit(body,"Shuffle",Vector3(s*.337,-2.117,.0)))

func _box(t:float)->void:
    if not magnet.has("node") or not shear.has("node"):return
    if not grab:grab=magnet.node.find_child("Mount_Grab",true,false)
    var crowd:=1.-smoothstep(.216,1.457,t-horn)
    var beat:=t*4.471
    var swing:=1.476*sin(t*.952)
    var angle:=6.637*sin(2.19*t)+7.916*cos(t*.952)
    var row:Dictionary=town.db.assets[1226]
    Motion.pose(magnet.node,row,"Trolley",swing)
    Motion.pose(magnet.node,row,"Sway",angle)
    Motion.pose(magnet.node,row,"Magnet",16.*cos(t*.937))
    for i in 2:
        var s:float=1. if i else -1.
        var hit:=smoothstep(.297,.965,sin(beat)*s)
        Motion.pose(shear.node,town.db.assets[1227],"Roll"+str(i),s*164.*t)
        arms[i].rotation=Vector3(-.326-.761*hit-.53*crowd,.158*s,s*(.277+.711*crowd))
        gloves[i].rotation.x=-.544+.983*hit
        legs[i].rotation=Vector3(s*.579*sin(beat+.597),.0,s*.173)
        lamps[i].scale.y=.119+.881*smoothstep(.0,.311,absf(sin(t*1.816)))
    body.position=lot.to_local(grab.global_position)
    body.rotation=Vector3(.066*cos(beat),-.143*sin(beat),deg_to_rad(angle)*.684)
    face.rotation.y=.349*sin(beat*.5)
    if heart.has("node"):
        var home:=body.global_transform*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1.792),Vector3(.0,-1.799,.608))
        heart.node.global_transform=home
        Motion.pose(heart.node,town.db.assets[468],"Pulley",302.*t)
    boxer.mood="Gasp" if sin(beat)>.631 else "Grin"
    for i in rivets.instance_count:
        var k:=fposmod(.967*t+i*.621,1.)
        var r:float=(.237+.087*(i%4))*smoothstep(.0,.193,k)*(1.-smoothstep(.771,1.,k))
        var p:=PUNCH+Vector3(1.149*cos(3.114*i),-1.01*k*k+.681,1.495+1.764*k)
        rivets.set_instance_transform(i,Transform3D(Basis(X,i*2.814+k*5.).scaled(Vector3.ONE*r),p))


const SOAP:=Color("fff7da")
const LAGOON:=Color("258eae")
const FOAM:=Color("adeee1")
const WASH:=Vector3(-4.196,.021,-1.816)
const POOL:=Vector3(4.983,.0,-.647)
const STRIDE:=1.412
var camel:Node3D
var puppy:Node3D
var eddies:MultiMesh
var gates:Dictionary
var lever:Dictionary
var piston:Dictionary
var ducks:Array[Node3D]=[]
var froth:MultiMesh
var stream:MultiMesh
var bubbles:MultiMesh
var beard:Node3D
var bather:Actor

func _wash()->void:
    dye=Color("bf8058")
    gates=anchor(1233,WASH)
    gates.driven=true
    anchor(714,Vector3(4.974,.0,-4.241),1.293)
    put(872,8.913,3.628,1.197,.0,.013)
    path(WASH.x,3.667)
    # The animal queue is washed on a blue apron. Thin channels
    # along both sides carry the suds towards the settling tank.
    g.block(WASH+Z*1.288,Vector3(5.658,.114,9.878),TEAL)
    for s:float in [-1.,1.]:
        var mark:=WASH+X*(s*2.226)+Z*1.531
        g.block(mark+Y*.063,Vector3(.411,.041,9.22),LAGOON)
        for j in 19:
            g.block(mark+Vector3(.0,.095,-4.26+.476*j),Vector3(.499,.046,.111),BLACK)
        for i in 6:
            var p:=mark+Vector3(-.721*s,.092,-3.834+1.589*i)
            g.block(p,Vector3(.164,.033,.974),PAPER)
    var drum:=WASH+Vector3(-4.189,.0,-1.213)
    g.rod(drum,drum+Y*3.497,.747,TEAL,15)
    for k in 3:g.rod(drum+Y*(.331+k*1.487),drum+Y*(.509+k*1.487),.831,BLACK,15)
    g.rod(drum+Y*3.481,drum+Y*3.879,.811,MUSTARD,15,.173)
    g.rod(drum+Y*1.784,drum+Y*1.784+Z*1.232,.144,BLACK)
    g.rod(drum+Y*1.784+Z*1.232,drum+Y*1.784+Z*1.232+X*1.167,.144,BLACK)
    var drive:=WASH+Vector3(3.617,.0,2.041)
    for k in 2:
        var v:=drive+Vector3(k*2.019,.0,.0)
        g.rod(v,v+Y*2.192,.141,RED)
        g.bulb(v+Y*2.234,.195,MUSTARD)
        g.rod(v+Y*.184,v+Y*.335,.229,BLACK,10)
    lever=anchor(139,drive+Y*.846,1.431)
    lever.attached=true
    piston=anchor(130,drive+Y*1.723+X*.766,1.198)
    piston.attached=true
    put(129,drive.x+.946,drive.z,1.446,.286)
    camel=animal(1048,WASH,.0,STRIDE)
    var soap:=Tin.new()
    for k in 8:
        var v:=Vector3(.146*sin(k*1.3),.308+.118*absf(sin(5.41*k)),.116*cos(k*3.646)+.036)
        soap.bulb(v,.093+.029*(k%3),SOAP if k%3 else FOAM)
    for i in 5:
        var v:=Vector3(.073*(i-2),-.075+.019*sin(i),.422)
        soap.bulb(v,.073-.013*cos(5.47*i),SOAP)
    beard=soap.fit(camel.find_child("Head",true,false),"Whiskers")
    var droplet:=Tin.new()
    droplet.oval(O,Vector3(1.,1.329,1.),CYAN,6,4)
    stream=_many(droplet,"Spray",54)
    var suds:=Tin.new()
    suds.bulb(O,1.,SOAP)
    suds.bulb(Vector3(.612,-.116,.19),.718,FOAM)
    froth=_many(suds,"Foam",31)
    var film:=Tin.new()
    film.ring(O,.973,.102,.137,FOAM,12)
    film.bulb(Vector3(-.413,.542,.196),.215,Tin.LIGHT)
    film.bulb(Vector3(.441,-.873,.092),.127,Tin.PINK)
    bubbles=_many(film,"Bubbles",17)
    # The smaller bath is never empty.
    g.block(POOL+Y*.371,Vector3(7.821,.754,3.516),TEAL)
    g.block(POOL+Y*.783,Vector3(7.843,.173,3.644),BLACK)
    g.block(POOL+Y*.887,Vector3(7.514,.146,3.267),CYAN)
    for i in 3:
        var pt:=POOL+Vector3(2.936*(i-1),.955,.0)
        g.block(pt+Z*1.729,Vector3(1.543,.142,.184),PAPER)
        ducks.append(animal(1028,pt,.0,1.677))
    for side:float in [-1.,1.]:
        var at:=POOL+X*(3.847*side)+Y*.091
        g.rod(at,at+Y*2.871,.158,RED)
        g.rod(at+Y*2.871,at+Y*2.871-Z*3.473,.145,RED)
        g.rod(at+Y*2.871-Z*3.473,at+Y*2.871-Z*3.473-X*(.389*side),.174,MUSTARD)
        g.rod(at+Y*2.871-Z*3.473-X*(.389*side),at+Y*3.472-Z*3.473-X*(.389*side),.132,RED)
    bather=helper(1096,-7.977,1.765,.983,"laugh",.0,1.264)
    helper(1095,-.878,2.876,-.884,"clap",.0,1.165)
    helper(1089,6.937,2.508,-.729,"flag",.0,1.077)
    var trough:=Vector3(3.381,.0,3.367)
    g.oval(trough,Vector3(2.289,.112,1.679),LAGOON)
    g.oval(trough+Y*.04,Vector3(2.203,.123,1.588),CYAN)
    puppy=animal(1058,trough+Y*.131,-.86,1.43)
    var wave:=Tin.new()
    wave.pose=Transform3D(Basis(X,PI*.5),O)
    wave.ring(O,1.,.057,.017,FOAM,18)
    eddies=_many(wave,"Ripples",5)
    for n in 9:
        var f:=n*TAU/9.
        g.bulb(trough+Vector3(1.986*cos(f),.091,1.424*sin(f)),.119+.107*absf(sin(f*2.52)),SOAP)

func _shower(t:float)->void:
    var brush:=town.db.assets[1233] as Dictionary
    var a:=t*.822
    var going:=.5+.5*sin(a)
    var wet:=smoothstep(.0,.634,going)
    var surprise:=1.-smoothstep(.127,1.075,t-horn)
    var age0:=.5+.5*cos(t*2.431)
    if gates.has("node"):
        Motion.pose(gates.node,brush,"Brush0",306.*t)
        Motion.pose(gates.node,brush,"Brush1",-306.*t)
        Motion.pose(gates.node,brush,"TopBrush",123.*t)
    if lever.has("node"):Motion.pose(lever.node,town.db.assets[139],"Swing",34.*age0-17.)
    if piston.has("node"):Motion.pose(piston.node,town.db.assets[130],"Slide",.363-.726*age0)
    camel.position=WASH+Vector3(.0,.069,3.876*going-1.274)
    town.wildlife.walk(camel,going*3.876/STRIDE)
    town.wildlife.cycle(camel,fposmod(t*.733,1.))
    Motion.pose(camel,town.db.assets[1048],"Head",23.*sin(t*2.131)-17.*surprise)
    beard.visible=wet>.01
    if beard.visible:beard.scale=Vector3.ONE*wet*(1.+.071*sin(17.*t)+.329*surprise)
    for i in stream.instance_count:
        var u:=fposmod(t*1.224+.3779*i,1.)
        var size:float=(.072+.028*(i%3))*sin(PI*u)
        var s:float=1. if i%2 else -1.
        var p:Vector3
        if i<30:
            p=WASH+Vector3(s*(1.912-1.416*u),3.55+.481*u-2.974*u*u,.683+.796*u+.358*sin(i*5.864))
        else:
            p=POOL+Vector3(s*(2.074+sin(i*2.78)*.534),1.494+.252*sin(i*3.88)+u*(.516-1.356*u),-1.747+.946*u)
        stream.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p))
    for i in froth.instance_count:
        var s:float=1. if i%2 else -1.
        var u:=fposmod(t*.265+i*.1321,1.)
        var r:float=(.133+.071*(i%4))*sin(u*PI)
        var p:=WASH+Vector3(s*(1.414+.772*sin(i*5.857)),.147,-.743+u*5.746)
        froth.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),p))
    for i in bubbles.instance_count:
        var f:=fposmod(t*(.359+.01*(i%5))+i*.1429,1.)
        var p:=WASH+Vector3((.719+.394*f)*sin(f*5.+i*1.78),.59+f*4.332,.782+f*1.171)
        p.x+=1.317*signf(sin(i+1.))
        var size:float=(.101+.077*(i%4)+.088*surprise)*smoothstep(.0,.51,f)*(1.-smoothstep(.886,1.,f))
        bubbles.set_instance_transform(i,Transform3D(Basis(Y,.177*cos(i+t)).scaled(Vector3.ONE*size),p))
    for i in 3:
        var f:=a+.871*i
        var bird:=ducks[i]
        var v:=POOL+Vector3(2.034*(i-1)+.378*sin(f),.69+.053*cos(t*4.934+i),.787*cos(f))
        bird.position=v
        bird.rotation=Vector3(.112*cos(t*4.42+i),atan2(cos(f),-1.514*sin(f)),.12*sin(2.446*t+i))
        town.wildlife.cycle(bird,fposmod(t*1.206+.373*i,1.))
        var r:=.53+.149*absf(sin(t*3.46+i))
        eddies.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(r,.92,r*.761)),Vector3(v.x,.978,v.z)))
    for i in 2:
        var u:=.531+1.11*fposmod(t*.811+.5*i,1.)
        var wave:=Basis.IDENTITY.scaled(Vector3(u,.88,u*.763))
        var height0:=.174-.014*u
        eddies.set_instance_transform(i+3,Transform3D(wave,Vector3(3.381,height0,3.367)))
    town.wildlife.cycle(puppy,fposmod(t*1.734,1.))
    puppy.rotation.y=-1.018+sin(t*2.136)*.491+.312*surprise*sin(t*27.)
    bather.mood="Grin" if wet>.5 else "Smile"
