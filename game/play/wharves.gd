## Stages at the far side of the river, facing the approaching truck.
## Reserve the piles after launching boats, before planting the bank.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const INK:=Color("222843")
const SEA:=Color("0b7376")
const SHINGLE:=Color("274e5d")
const TREE:=Color("77382d")
const CUT:=Color("be7645")
const GOLD:=Color("ffad20")
const OXIDE:=Color("ab3036")
const MILK:=Color("fff9e9")
const PASTE:=Color("ffe0a1")
const POPPY:=Color("ed5439")
const FIRED:=Color(.988,.371,.138,.325)
const LIME:=Color("8bce76")
const AQUA:=Color(.259,.981,.916,.211)
const SUN:=Color(.994,.724,.37,.276)
const PINK:=Color(1.,.271,.389,.322)
const DECK:=1.053
const HALF:=Vector3(5.542,2.791,2.39)
var spinner:Node3D
var streaks:MultiMesh
var ticker:Node3D
var line:Array[Vector3]=[]
var moment:=.0
var milling:=false
var g:=Tin.new()
var zone:int
var station:=.0
var last:=-10.
var horn:=-10.
var heard:=false

static func berth(town,index:int,side:float)->Transform3D:
    var ground=town.valley
    var water:Dictionary=ground.waters[index]
    var mid:Vector3=water.center
    mid.y=maxf(water.level,ground.lake_height)
    var depth:=float(water.length)*.5
    var forward:Vector3=water.direction
    forward.y=.0
    forward=forward.normalized()
    var right:=forward.cross(Y)
    var frame:=Basis(right,Y,-forward)
    for x:float in [11.124,14.663,18.259,22.117]:
        for gap:float in [4.706,5.766,3.953]:
            var center:Vector3=mid+right*(side*(x+3.31*(town.span-1.)))+forward*(depth-gap)
            if not town.fits(center+Y*2.1,frame,HALF,1.612):continue
            var works:=true
            # Front row of piles in the water. Keep the cabin above the
            # waterline but close enough to fit a gangway to the bank.
            for n:float in [-4.739,-2.371,.0,2.371,4.739]:
                var p:=center+right*n
                var y:float=ground.elevation(p+frame.z*1.236)-center.y
                var bank:float=ground.elevation(p-frame.z*1.519)-center.y
                if y< -4.76 or y>-.148 or bank>.991:
                    works=false
                    break
            if works:return Transform3D(frame,center)
    return Transform3D.IDENTITY

func fit(town,index:int,pose:Transform3D)->void:
    name="Landing"
    transform=pose
    zone=town.zone
    station=town.valley.waters[index].at
    moment=fposmod(float(town.job.seed)*.23782,TAU)
    town.claim(position+Y*1.693,basis,HALF)
    _wharf(town)
    if zone==5 or zone==2:
        _case(zone==5)
    elif zone==3:
        _chalet(true)
    else:
        _chalet(false)
    if zone in [0,1,3]:
        _reel(town)
    var stage:=g.fit(self,"LowWater")
    town._cull(self,95.)
    stage.visibility_range_end=138.
    stage.lod_bias=.582
    g=null
    animate(.0,false)

func _wharf(town)->void:
    for i in 26:
        var plank:=Vector3((i-12.5)*.405,DECK-.122,.0)
        g.block(plank,Vector3(.399,.224,3.211),CUT if i%3 else Color("c48254"))
    g.block(Vector3(.0,DECK-.254,1.582),Vector3(10.567,.426,.211),TREE)
    g.block(Vector3(.0,DECK-.147,1.692),Vector3(10.587,.096,.081),PASTE)
    for i in 5:
        for s:float in [-1.,1.]:
            var p:=Vector3((i-2)*2.541,.0,s*1.604)
            var high:=1.339 if i in [1,2,3] else 1.987
            var floor0:=minf(-.5,town.valley.elevation(transform*p)-position.y-.264)
            g.rod(p+Y*floor0,p+Y*high,.152,TREE,9)
            g.rod(p+Y*(high-.276),p+Y*high,.159,OXIDE,9)
            g.rod(p+Y*(high-.069),p+Y*(high+.045),.181,PASTE,9)
            if s<0. or i!=4 and i!=0:continue
            g.bulb(p+Y*(high+.171),.154,Tin.LIGHT)
    for i in 2:
        var b:=Vector3(-4.438+i*8.875,.637,1.944)
        g.ring(b,.458,.18,.198,INK,15)
        g.rod(b+Y*.426,b+Y*.642-Z*.394,.037,CUT)
    var x:=-3.651 if zone==5 else 3.687
    for s:float in [-1.,1.]:
        var q:=Vector3(x+.29*s,-.176,1.864)
        g.rod(q,q+Y*1.637,.042,GOLD)
        g.rod(q+Y*1.637,q+Y*1.232-Z*.573,.051,GOLD)
    for i in 5:
        var q:=Vector3(x,-.084+i*.273,1.861)
        g.rod(q-X*.264,q+X*.264,.047,PASTE)
    _footway(town,x)
    var rear:=Vector3(-x,DECK,.297)
    for i in 3:
        var k:=rear+Vector3(((i%2)-.5)*1.062,.0,-.87+.877*(i/2))
        var rim:=.527 if i==0 else .361
        g.rod(k,k+Y*rim*2.,rim*.76,RED_BARREL,11)
        for q:float in [.117,.819]:
            g.rod(k+Y*rim*2.*q,k+Y*rim*2.*(q+.082),rim*.81,INK,11)
        if i>0:continue
        g.rod(k+Y*rim*2.001,k+Y*rim*2.071,rim*.663,TREE,10)

const RED_BARREL:=Color("9f5039")

func _glass(p:Vector3,width:float,height:float,dye:Color)->void:
    g.block(p,Vector3(width+.091,height+.086,.067),INK)
    g.block(p+Z*.053,Vector3(width,height,.087),dye)
    g.block(p+Z*.123,Vector3(.087,height,.082),OXIDE)
    g.block(p+Z*.112,Vector3(width,.063,.074),TREE)
    g.block(p-Y*(height*.5)+Z*.117,Vector3(width+.114,.102,.229),PASTE)

func _post(p:Vector3,up:float)->Vector3:
    g.rod(p,p+Y*up,.09,INK)
    g.rod(p,p+Y*.406,.149,SEA)
    var light:=p+Y*up
    g.rod(light-Y*.14,light,.243,INK)
    g.rod(light,light+Y*.446,.216,Tin.LIGHT,9,.333)
    g.rod(light+Y*.451,light+Y*.748,.424,INK,9,.063)
    return light+Y*.064

func _case(city:bool)->void:
    var paint:=SEA if city else Color("458a9b")
    var trim:=POPPY if city else GOLD
    var start:=Vector3(.0,DECK,-.716)
    _ends(start,2.745,.817,2.464,INK)
    g.block(start+Y*1.214,Vector3(5.467,2.47,1.617),paint)
    g.block(start+Y*2.641,Vector3(5.936,.451,1.948),INK)
    g.block(start+Y*2.839,Vector3(6.067,.12,2.122),trim)
    for i in 3:
        _glass(start+Vector3((i-1)*1.639,1.558,.884),1.401,1.347,FIRED if i%2 else SUN)
    g.block(start+Vector3(.0,.846,1.152),Vector3(5.214,.133,.647),GOLD)
    g.block(start+Vector3(.0,.287,.846),Vector3(5.43,.143,.112),MILK)
    for i in 14:
        var shade:=trim if i%2 else PASTE
        var pt:=start+Vector3((i-6.5)*.418,2.403,1.343)
        g.block(pt,Vector3(.421,.087,1.306),shade,Basis(X,.253))
        g.oval(pt+Vector3(.0,-.147,.593),Vector3(.213,.194,.081),shade,8,4)
    var lamps:=[]
    for s:float in [-1.,1.]:lamps.append(_post(Vector3(s*4.91,DECK,.816),3.236))
    var prev:Vector3=lamps[0]
    for i in 16:
        var q:=float(i+1)/16.
        var p:Vector3=lamps[0].lerp(lamps[1],q)-Y*2.051*q*(1.-q)
        g.rod(prev,p,.028,INK,5)
        if i<15:g.bulb(p-Y*.104,.137,Tin.LIGHT if i%2 else trim)
        prev=p
    var at:=start+Vector3(.0,3.878,-.083)
    for s:float in [-1.,1.]:
        g.rod(at+X*s*.816-Y*1.166,at+X*s*.816,.083,INK)
    g.oval(at,Vector3(2.19,1.135,.25),INK,22,7)
    g.oval(at+Z*.089,Vector3(2.051,1.012,.231),paint,22,7)
    var d:=Tin.new()
    if city:
        # The sign of the flying fish. One small school follows the comet.
        var shape:=PackedVector2Array([Vector2(-1.441,-.621),Vector2(-.791,-.233),
            Vector2(-.233,-.469),Vector2(.443,-.421),Vector2(.991,-.19),Vector2(1.252,.0),
            Vector2(.723,.354),Vector2(.0,.464),Vector2(-.853,.147),Vector2(-1.441,.571)])
        d.cut(shape,O,.924,.092,AQUA)
        d.bulb(Vector3(.627,.087,.044),.141,INK)
        d.bulb(Vector3(.669,.13,.167),.043,Tin.LIGHT)
        d.rod(Vector3(.253,.236,.069),Vector3(.084,-.209,.069),.051,INK)
    else:
        d.oval(O,Vector3(.896,.643,.167),GOLD)
        for s:float in [-1.,1.]:
            d.oval(Vector3(s*.826,.291,.0),Vector3(.457,.196,.078),LIME,9,5,Basis(Z,s*.776))
        d.bulb(Vector3(-.31,.203,.158),.147,SUN)
    ticker=d.fit(self,"Fresh",at+Z*.341)
    for i in 4:
        var p:=Vector3((i-1.5)*2.946,.0,2.121)
        line.append(p)
    _glitter(AQUA if city else SUN)

func _chalet(snow:bool)->void:
    var wall:=Vector3(.0,DECK,-.58)
    var siding:=Color("a34333") if snow else Color("e7c496")
    var trim:=MILK if snow else TREE
    g.block(wall+Y*1.731,Vector3(5.501,3.456,1.93),siding)
    _ends(wall,2.773,.981,3.314,trim)
    var face:=wall+Z*.991
    if not snow:
        for i in 6:
            g.block(face+Vector3(1.058*i-2.645,1.74,.0),Vector3(.141,3.456,.126),TREE)
        g.block(face+Y*2.417,Vector3(5.591,.133,.181),TREE)
    else:
        for i in 9:
            g.rod(face-Y*.096+X*2.762+Y*(.39+i*.372),face-Y*.096-X*2.762+Y*(.39+i*.372),.212,OXIDE,7)
    var roof:=face+Y*3.433
    for s:float in [-1.,1.]:
        _glass(face+Vector3(1.581*s,1.42,.227),1.001,1.452,SUN)
        g.block(roof-Y*.816+X*s*2.634,Vector3(.16,1.66,.17),trim)
        var d:=roof+Vector3(s*1.515,.783,-.926)
        g.block(d,Vector3(3.817,.303,2.728),SHINGLE,Basis(Z,-s*.589))
        g.block(d+Y*.189,Vector3(3.969,.162,2.822),MILK if snow else SEA,Basis(Z,-s*.589))
        if snow:
            for i in 9:
                var x:=3.13-i*.375
                var p:=roof+Vector3(x*s,1.461-x*.64,.392)
                var v:=.193+.811*absf(sin(i*4.034))
                g.rod(p,p-Y*v,.13,Color("addeec"),6,.014)
    g.block(face+Vector3(.0,1.126,.21),Vector3(1.033,2.263,.258),TREE)
    g.bulb(face+Vector3(.34,1.121,.354),.092,GOLD)
    g.panel(roof+X*2.741,roof-X*2.741,roof+Y*1.827,roof+Y*1.838,siding)
    g.panel(roof+X*2.741,roof+Y*1.827,roof-X*2.741,roof-X*2.741,siding)
    var ridge:=roof-Z*1.966
    g.panel(ridge+X*2.741,ridge+Y*1.827,ridge-X*2.741,ridge-X*2.741,siding)
    g.rod(ridge+Y*.513-Z*.07,ridge+Y*.513-Z*.207,.416,trim,12)
    g.rod(ridge+Y*.513-Z*.207,ridge+Y*.513-Z*.234,.283,SUN,12)
    g.block(roof,Vector3(5.732,.152,.367),trim)
    g.rod(roof+Y*.513+Z*.07,roof+Y*.513+Z*.207,.496,trim,12)
    g.rod(roof+Y*.513+Z*.207,roof+Y*.513+Z*.234,.358,SUN,12)
    _post(Vector3(4.876,DECK,.47),2.411)
    if not snow:_wheel()
    else:_star(roof+Y*.513+Z*.278)
    line.append(Vector3(1.521,.0,1.817))
    line.append(Vector3(-1.521,.0,1.817))
    line.append(Vector3(4.811,.0,1.817))
    _glitter(SUN)

func _star(at:Vector3)->void:
    var d:=Tin.new()
    for i in 6:
        d.pose=Transform3D(Basis(Z,i*PI/3.),O)
        d.rod(O,Y*.738,.058,MILK)
        for s:float in [-1.,1.]:
            d.rod(Y*.397,Y*.637+X*s*.193,.048,MILK,5)
    spinner=d.fit(self,"Flurry",at)

func _wheel()->void:
    var hub:=Vector3(-1.516,1.635,2.021)
    g.rod(hub-Z*1.498,hub+Z*.416,.167,INK)
    g.rod(hub+Z*.379,hub+Z*.58,.237,GOLD)
    var spoke:=Tin.new()
    for z:float in [-.291,.291]:
        spoke.ring(Z*z,1.518,.161,.126,TREE,20)
        spoke.ring(Z*z,1.323,.088,.093,CUT,20)
    for i in 10:
        spoke.pose=Transform3D(Basis(Z,TAU*i/10.),O)
        spoke.block(Y*.866,Vector3(.142,1.48,.412),OXIDE)
        spoke.block(Y*1.514,Vector3(.136,.448,.784),CUT)
        spoke.bulb(Y*1.426+Z*.38,.084,GOLD)
    spinner=spoke.fit(self,"Paddles",hub)
    milling=true

func _glitter(hue:Color)->void:
    var patch:=Tin.new()
    patch.block(O,Vector3(.651,.018,.104),hue)
    streaks=MultiMesh.new()
    streaks.transform_format=MultiMesh.TRANSFORM_3D
    streaks.mesh=patch.mesh()
    streaks.instance_count=7*line.size()
    streaks.custom_aabb=AABB(Vector3(-6.,-.116,1.5),Vector3(12.,.4,3.63))
    var view:=MultiMeshInstance3D.new()
    view.multimesh=streaks
    view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(view)

func animate(time:float,hail:bool)->void:
    if time<last:
        horn=-10.
        heard=false
    if hail and not heard:horn=time
    heard=hail
    if time>=last and time-last<.052:return
    var dt:=clampf(time-last,.0,.11)
    last=time
    var t:=time+moment
    var response:=smoothstep(.0,.28,time-horn)*(1.-smoothstep(.776,1.596,time-horn))
    if fisher:_cast(t,response,dt)
    if spinner:
        spinner.rotation.z=t*(.93 if milling else .321)+response*.334
    if ticker:
        ticker.rotation.z=.123*sin(t*2.21)+response*.31
        ticker.scale=Vector3.ONE*(1.+.353*response)
    for k in line.size():
        for i in 7:
            var v:=float(i+1)/8.
            var a:=t*2.961+2.76*i+2.31*k
            var pt:=line[k]+Vector3(.212*cos(a),.051+.018*sin(t*1.82+i),2.79*v)
            var size0:=Vector3((.911-.471*v)*(.846+.488*cos(a)),.9,.899+.307*cos(3.481*a))
            streaks.set_instance_transform(k*7+i,Transform3D(Basis.IDENTITY.scaled(size0),pt))

## Find the first tread supported by land. Out at sea the counter is
## reached by boat, so there is no flight of stairs into open water.
var treads:=0
var bank:=O

func _footway(town,x:float)->void:
    var end:=DECK
    for i in 10:
        var p:=Vector3(x,.0,-1.763-i*.316)
        var at:=transform*(p-Z*.146)
        var height:float=town.valley.elevation(at)-position.y
        if height<DECK-.192:continue
        treads=i+1
        end=height+.021
        bank=at
        break
    if treads==0:
        for s:float in [-1.,1.]:
            for y:float in [1.537,1.866]:
                g.block(Vector3(s*3.918,y,-1.512),Vector3(2.378,.078,.086),TREE)
        return
    var low:=DECK-.12
    for i in treads:
        var p:=Vector3(x,.0,-1.763-i*.316)
        var step:=lerpf(DECK,end,(i+1.)/treads)
        var reach:=maxf(.22,step-low+.09)
        g.block(p+Y*(step-reach*.5),Vector3(1.324,reach,.329),CUT)
        g.block(p+Y*step+Z*.124,Vector3(1.341,.047,.081),PASTE)
        low=step-.124
        if i%3==0 or i+1==treads:
            for s:float in [-1.,1.]:
                var post:=p+X*s*.705
                var foot:float=town.valley.elevation(transform*post)-position.y
                g.rod(post+Y*(minf(foot,step)-.28),post+Y*(step+.79),.071,TREE,6)
                if i>0:
                    var prior:=i%3 if i%3 else 3
                    var h:=lerpf(DECK,end,(i+1.-prior)/treads)
                    g.rod(post+Y*(step+.79),post+Y*(h+.79)+Z*(prior*.316),.066,OXIDE,6)

func _ends(origin:Vector3,u:float,v:float,height:float,trim:Color)->void:
    for s:float in [-1.,1.]:
        g.pose=Transform3D(Basis(Y,s*PI*.5),origin+X*(u*s))
        for end0:float in [-1.,1.]:
            g.block(Vector3(end0*(v-.063),height*.5,.0),Vector3(.126,height,.153),trim)
        for high:float in [.293,height-.299]:
            g.block(Vector3(.0,high,.0),Vector3(v*2.,.162,.124),trim)
        _glass(Y*height*.544+Z*.045,.851,1.051,SUN)
        g.pose=Transform3D(Basis(Y,PI),origin-Z*v)
        _glass(X*s*1.437+Y*height*.544,.985,1.114,FIRED)
    g.block(Y*.278,Vector3(5.485,.286,.133),trim)
    g.block(Y*height,Vector3(5.459,.146,.133),trim)
    g.block(Y*1.125,Vector3(.987,2.204,.123),trim)
    g.block(Y*1.125+Z*.051,Vector3(.783,2.047,.124),TREE)
    g.bulb(Vector3(.253,1.086,.152),.089,GOLD)
    g.pose=Transform3D.IDENTITY

## No fish today. A toot yanks the surprise above the reeds.
const Actor:=preload("res://play/actor.gd")
const ROD:=3.074
const GRIP:=Vector3(1.429,DECK+1.045,1.655)
var fisher:Actor
var pole:Node3D
var catch:Node3D
var cord:Node3D

func _reel(town)->void:
    var size:=1.076
    fisher=Actor.make(str(1085 if zone==0 else 1096 if zone==1 else 1099),town.job.seed)
    add_child(fisher)
    fisher.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),Vector3(1.403,DECK,1.134))
    fisher.play("hold",.0)
    fisher.on_foot()
    var t:=Tin.new()
    t.rod(-Z*.198,Z*.236,.087,TREE)
    t.rod(Z*.22,Z*ROD,.051,Tin.BRASS,7,.027)
    for i in 5:
        t.rod(Z*(.218+i*.688),Z*(.299+i*.688),.063,POPPY,6)
    var axle:=Z*.322-Y*.114
    t.rod(axle-X*.144,axle+X*.144,.16,INK)
    t.rod(axle-X*.167,axle+X*.167,.093,GOLD)
    pole=t.fit(self,"Bamboo",GRIP)
    t=Tin.new()
    t.rod(O,-Y,.014,MILK,4)
    cord=t.fit(self,"Line")
    var rubber:=GOLD if zone==0 else POPPY if zone==1 else SEA
    t=Tin.new()
    t.rod(Y*.067,Y*.42,.036,INK,6)
    t.oval(O,Vector3(.143,.192,.143),MILK)
    t.rod(Y*.044,-Y*.046,.153,POPPY)
    t.rod(-Y*.178,-Y*.471,.031,INK,5)
    # A welly with a thick sole, fleece lining and a pull loop at the back.
    t.rod(-Y*.43,-Y*.965,.244,rubber,8,.174)
    t.rod(-Y*.412,-Y*.508,.262,OXIDE if zone==0 else PASTE)
    t.rod(-Y*.39,-Y*.42,.204,INK)
    t.rod(Vector3(-.19,-.45,.0),Vector3(-.23,-.299,.0),.038,INK)
    var toe:=Vector3(.201,-.958,.0)
    t.oval(toe,Vector3(.431,.199,.245),rubber)
    t.oval(toe-Y*.124,Vector3(.464,.101,.256),INK)
    for i in 5:
        t.block(toe+Vector3((i-2)*.163,-.196,.0),Vector3(.128,.072,.273),INK)
    catch=t.fit(self,"TheCatch",GRIP)
    g.rod(Vector3(2.091,DECK,.819),Vector3(2.091,DECK+.389,.819),.186,INK,8,.229)
    g.rod(Vector3(2.091,DECK+.354,.819),Vector3(2.091,DECK+.413,.819),.247,GOLD)

func _cast(t:float,tug:float,dt:float)->void:
    var beat:=fposmod(t,6.492)
    var up:=smoothstep(2.127,2.846,beat)*(1.-smoothstep(4.08,5.228,beat))
    up=maxf(up,.956*tug)
    var angle:=.121+up*.901+.041*sin(t*4.209)+.068*up*sin(t*11.1)
    pole.basis=Basis(X,-angle)
    var end:=GRIP+pole.basis.z*ROD
    var hang:=Basis(X,.283*sin(t*6.17)*up)*Basis(Z,.146*cos(t*3.47)*up)
    var length:=minf(2.381,end.y-.12)
    cord.transform=Transform3D(hang.scaled_local(Vector3(1.,length,1.)),end)
    catch.transform=Transform3D(hang*Basis(Y,.62*sin(t*4.112)),end-hang.y*length)
    var frame:=fisher.transform.affine_inverse()
    fisher.reach("_L",frame*(GRIP-pole.basis.z*.134-X*.06))
    fisher.reach("_R",frame*(GRIP+pole.basis.z*.192+X*.06))
    fisher.turn=Vector2(.121*sin(t*2.176),-.317+up*.353)
    fisher.mood="Gasp" if up>.81 else "Smile"
    fisher.advance(dt)
