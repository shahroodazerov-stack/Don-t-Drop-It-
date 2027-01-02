## The Cold Feet Club train on the lip of the hill and skate in pairs
## on the pond. The jumper's run follows the same parabola as route 702.
extends "res://play/workshop.gd"
const SPANS:={"Ski jump":Vector2(10.41,5.136),"Ice fall":Vector2(9.36,6.241)}
const WHITE:=Color("fffcde")
const RIME:=Color("cbdfea")
const FIR:=Color("163f48")
const SCARLET:=Color("ce2e30")
const BLUE:=Color("269ca3")
const ICE:=Color("82bfca")
const GOLD:=Color("ffb425")
const ROSE:=Color("f36750")
const START:=-8.634
const HALF:=6.7355
const SIZE:=.679
const SPAN:=2.*HALF*SIZE
const UP:=3.786*SIZE
const END:=START+SPAN
const LANE:=-.528
const LAUNCH:=5.254
const LIFT:=LAUNCH*2.*UP/SPAN
const LAND:=.765
const AIR:=(LIFT+sqrt(LIFT*LIFT+19.62*(UP-LAND)))/9.81
const END_X:=END+LAUNCH*AIR
const RUN:=1.619
const GAP:=2.166
const STEP:=.018
var athletes:Array[Node3D]=[]
var ends:Array[Node3D]=[]
var mounts:Array[Node3D]=[]
var spray:Array[MultiMesh]=[]
var umpire:Actor
var scores:Array[Node3D]=[]
var cheers:=-80.
var salute:=false
var seal:Node3D

func dress()->void:
    dye=Color("90afb9")
    if site.title=="Ski jump":_jump()
    else:_pond()

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:cheers=t
    if site.title=="Ski jump":_takeoff(t)
    else:_skate(t)

## Each cap and scarf stays on its own joint when a bird looks around.
func _member(color:Color,scale0:float,skis:bool)->Node3D:
    var pivot:=Node3D.new()
    lot.add_child(pivot)
    var bird:=animal(1042,O,.0,scale0)
    bird.reparent(pivot,false)
    var cap:=Tin.new()
    cap.oval(Y*.179,Vector3(.178,.127,.163),color,12,6)
    cap.rod(Y*.137,Y*.188,.182,color,12,.176)
    cap.rod(Y*.156,Y*.172,.184,WHITE,12,.182)
    cap.bulb(Y*.321-Z*.029,.064,WHITE)
    cap.fit(bird.find_child("Head",true,false),"Bobble")
    var kit:=Tin.new()
    kit.rod(Y*.471,Y*.543,.194,color,11,.181)
    kit.rod(Y*.523,Y*.539,.19,WHITE,11,.184)
    kit.bulb(Y*.491-Z*.197,.071,color)
    for s:float in [-1.,1.]:
        var base:=X*(s*.104)-Y*.029
        kit.block(base,Vector3(.131,.054,.277),color)
        if skis:
            kit.block(base-Z*.04,Vector3(.125,.047,1.134),FIR)
            kit.block(base+Y*.019-Z*.04,Vector3(.117,.021,1.141),color)
            kit.block(base+Z*.607+Y*.043,Vector3(.121,.053,.231),color,Basis(X,-.47))
            kit.block(base+Z*.496+Y*.018,Vector3(.121,.037,.048),WHITE)
            kit.block(base-Z*.509+Y*.018,Vector3(.121,.037,.064),WHITE)
        else:
            kit.block(base-Y*.038+Z*.017,Vector3(.037,.098,.283),FIR)
            kit.rod(base-Y*.089-Z*.144,base-Y*.089+Z*.212,.02,WHITE)
    kit.fit(bird,"ClubColours")
    var billow:=Tin.new()
    for i in 7:
        var v:=Vector3((i%2)*.014,.028*sin(i*.82),-.037-i*.082)
        billow.block(v,Vector3(.106,.032,.106),WHITE if i==5 else color,Basis(X,.267*cos(.82*i)))
    for k in 4:
        var v:=Vector3((k-1.5)*.028,-.025,-.551)
        billow.rod(v,v-Z*(.054+(k%2)*.034),.011,color,5)
    ends.append(billow.fit(bird,"Tassels",Y*.509-Z*.197))
    athletes.append(bird)
    mounts.append(pivot)
    return pivot

func _pose(k:int,at:Vector3,axes:Basis,look:float,spread:float,swing:float,t:float)->void:
    mounts[k].transform=Transform3D(axes,at)
    var bird:=athletes[k]
    var row:Dictionary=town.db.assets[1042]
    Motion.pose(bird,row,"Head",look)
    Motion.pose(bird,row,"Flipper_L",-spread+swing)
    Motion.pose(bird,row,"Flipper_R",spread+swing)
    ends[k].rotation=Vector3(.245*sin(17.4*t+k)-.095,.242*cos(7.612*t),.17*sin(8.7*t))

func _jump()->void:
    anchor(702,Vector3((END+START)*.5,STEP,LANE),SIZE,-PI*.5)
    put(713,3.893,-3.396,1.104,-.179,.082)
    put(971,-7.811,LANE,1.228,.113,PI*.5)
    put(866,-9.178,3.829,.91,.0,.19)
    put(157,-6.991,2.949,.919,.317,.316)
    bench(-7.041,2.916,2.362,1.843,.315,SCARLET)
    path(-5.473,1.441)
    for s:float in [-1.,1.]:
        var stop:=Vector3(-9.016,0.,LANE+s*1.541)
        g.block(stop+Y*1.546,Vector3(.333,3.127,.402),FIR)
        g.block(stop+Y*3.142,Vector3(.44,.231,.54),GOLD)
        g.oval(stop+Y*3.251,Vector3(.312,.144,.376),WHITE)
    # Timing house, rail, landing pad and the two hand-painted snow bars.
    g.block(Vector3(-9.392,1.227,LANE-2.051),Vector3(1.579,2.487,1.343),SCARLET)
    g.block(Vector3(-9.281,2.656,LANE),Vector3(1.717,.294,3.834),FIR)
    g.block(Vector3(-9.281,2.864,LANE),Vector3(1.804,.192,3.922),WHITE)
    for i in 3:
        var at:=Vector3(-8.392,1.264+.348*i,LANE-1.86)
        g.bulb(at,.139,[Tin.RED,GOLD,LIME][i])
    var dest:=Vector3(7.736,-.434,LANE)
    g.oval(dest,Vector3(3.683,1.574,2.842),WHITE,16,8)
    for j in 5:
        var bank:=Vector3(8.384+sin(j*1.73),.196,LANE-2.513+1.25*j)
        g.oval(bank,Vector3(1.274,1.259,.979),RIME,10,6)
        g.oval(bank+Y*.387,Vector3(1.141,1.064,.906),WHITE,10,6)
    for i in 2:
        var pole:=Vector3(END_X,.0,LANE+(1.536 if i else -1.536))
        g.rod(pole,pole+Y*2.66,.092,SCARLET)
        for n in 3:g.rod(pole+Y*(.504*n+1.172),pole+Y*(.504*n+1.367),.097,WHITE)
        g.bulb(pole+Y*2.687,.152,GOLD)
        var at:=pole+Y*2.582
        g.panel(at,at+X*.889-Y*.312,at-Y*.688,at-Y*.352,SCARLET)
    for i in 9:
        var foot:=Vector3(-4.429+1.724*i,.0,3.149)
        g.rod(foot,foot+Y*1.064,.083,FIR)
        g.bulb(foot+Y*1.119,.124,WHITE)
        if i<8:g.rod(foot+Y*.816,foot+Y*.816+X*1.724,.056,Tin.HONEY)
    umpire=helper(1077,1.465,2.262,.0,"hold",.0,1.17)
    staff[-1].call=""
    helper(1099,-2.248,2.346,.47,"clap")
    helper(1089,4.494,2.447,-.56,"flag",.0,.994)
    helper(1113,-3.854,2.417,.714,"cheer",.0,.942)
    for j in 2:
        var blade:=Tin.new()
        blade.rod(-Y*.139,Y*.746,.049,FIR)
        blade.rod(Y*.618+Z*.071,Y*.618+Z*.183,.479,SCARLET if j else FIR,16)
        blade.star(Y*.618+Z*.227,.334,GOLD if j else WHITE,5,.07)
        scores.append(blade.fit(lot,"JudgesMark"))
    for k in 2:
        _member([SCARLET,BLUE][k],2.163,true)
        var flake:=Tin.new()
        flake.bulb(O,1.,WHITE)
        spray.append(_many(flake,"Powder",21))

func _takeoff(t:float)->void:
    var mark:=.0
    for k in 2:
        var at:=fposmod(t+GAP*k,2.*GAP)
        var air:=at-RUN
        var down:=air-AIR
        var spot:Vector3
        var angle:float
        var open:=.0
        mounts[k].visible=down<.572
        # A single takeoff velocity joins the surveyed curve to the
        # flight. Rotate about the centre of mass during a somersault.
        if air<.0:
            if k==0:salute=t-cheers<2.416
            var h0:=at/RUN
            var dv:=SPAN-LAUNCH*RUN
            var f:float=h0+(dv/SPAN)*h0*(1.-h0)
            spot=Vector3(START+SPAN*f,STEP+UP*f*f+.156,LANE)
            angle=atan(2.*UP*f/SPAN)
            open=smoothstep(-.809,.0,air)
        elif down<0.:
            spot=Vector3(END+LAUNCH*air,STEP+UP+.156+air*(LIFT-4.905*air),LANE)
            angle=atan((LIFT-9.81*air)/LAUNCH)
            var spin:=smoothstep(.051,AIR-.095,air)
            var flip:=k==1 or salute
            if flip:angle-=TAU*spin
            var axle:=Vector3(.0,.825,.0)
            spot+=(axle-Basis(Z,angle)*axle)*sin(PI*spin)
            open=1.
        else:
            var push:=1.-pow(1.-minf(1.,down/.462),2.)
            spot=Vector3(END_X+1.413*push,STEP+LAND+.156-.66*push,LANE)
            angle=lerpf(-.899,-1.571,smoothstep(.0,.416,down))
            open=1.-push
        var swing:=6.*sin(t*9.)
        var show:=Basis(Z,angle)*Basis(Y,PI*.5)
        _pose(k,spot,show,-32.+9.*sin(4.52*t),17.+42.*open,swing,t)
        for j in spray[k].instance_count:
            var u:=clampf(down-.018*(j%7),.0,.792)
            var radius:float=(.153+.042*(j%4))*smoothstep(.0,.092,u)*(1.-smoothstep(.482,.781,u))
            var speed:=2.73+.653*(j%6)
            var p:=Vector3(END_X+.38,.918,LANE)+Vector3(-1.717*cos(4.*j),speed-6.11*u,2.954*sin(j*.73))*u
            spray[k].set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*radius),p))
        if air>.0:mark=maxf(mark,smoothstep(.0,.421,air)*(1.-smoothstep(.27,.849,down)))
    umpire.mood="Grin" if mark>.56 else "Smile"
    for i in 2:
        var s:=1. if i else -1.
        var grip:=Vector3(s*(.524-.076*mark),.893+.596*mark,.277)
        umpire.reach("_R" if i else "_L",grip)
        scores[i].visible=umpire.visible
        scores[i].position=umpire.transform*grip
        scores[i].rotation.z=-s*lerpf(1.346,.511,mark)

const CENTRE:=Vector3(-1.412,.578,1.408)
const SCALE:=1.938
const BANK:=.139
const TRACK:=44
const CUT:=Color("f2766e")
const TRACE:=Color("edcdc0")
var stamps:Array[MultiMesh]=[]
var rose:Node3D
var peak:Dictionary

func _pond()->void:
    put(854,-4.557,-3.372,.736,-.866,.247)
    put(852,4.287,-3.517,.868,-.731,-.147)
    put(850,6.722,1.834,.561,-.077,.165)
    peak=put(1253,4.467,-3.274,.976,2.142,-.169)
    peak.driven=true
    put(851,4.812,-1.356,1.143,1.169,-.128)
    path(6.645,1.697)
    # The pool has a raised lip, deep blue walls and two shallow
    # grooves. A fresh cut in the ice catches the light on each pass.
    var pond:=Basis(X,BANK)
    var base:=CENTRE+X*.389
    g.pose=Transform3D(pond,base)
    g.oval(-Y*.483,Vector3(7.643,.361,3.915),BLUE,30,6)
    g.oval(-Y*.477,Vector3(7.949,.308,4.166),RIME,31,6)
    var u:=Vector3(7.436,0.,3.708)
    for j in 34:
        var a:=j*TAU/34.
        var b:=(j+1)*TAU/34.
        var p:=Vector3(cos(a),.0,sin(a))*u
        var q:=Vector3(cos(b),.0,sin(b))*u
        var face:=p*.21
        g.panel(p,q,O,face,ICE)
        g.panel(p,p-Y*.627,q-Y*.627,q,Color("5395ac"))
        g.rod(p,q,.077,Tin.WHITE,6)
        if j%4==1 or p.z< -2.8:
            g.oval(p+Y*.124,Vector3(.522,.311,.526),RIME)
            g.oval(p+Y*.233,Vector3(.493,.241,.508),WHITE)
    g.pose=Transform3D.IDENTITY
    # The seal sits on the centre of the floe where the top is level.
    seal=animal(1057,Vector3(6.683,.513,1.973),-.943,1.641)
    helper(1085,-7.674,2.713,.922,"clap",.284)
    helper(1077,7.414,3.977,-.941,"cheer",.098)
    for k in 2:
        var s:float=1. if k==1 else -1.
        _member(BLUE if k else ROSE,SCALE,false)
        var shave:=Tin.new()
        shave.rod(O,Z,.07,CUT,6)
        var line:=_many(shave,"Blade",TRACK)
        stamps.append(line)
        for j in TRACK:
            var from:=_curve(s,j*PI/TRACK)
            var to:=_curve(s,(j+1)*PI/TRACK)
            var axis:=Basis.looking_at((to-from).normalized(),Y,true)
            var f:=axis.scaled_local(Vector3(1.,1.,from.distance_to(to)+.037))
            line.set_instance_transform(j,Transform3D(f,from))
            g.rod(from,to,.059,TRACE,6)
    var d:=Tin.new()
    d.heart(O,.778,Tin.RED,.112)
    d.heart(Z*.092,.624,Tin.PINK,.103)
    d.heart(Z*.166,.5,SCARLET,.098)
    d.bulb(Vector3(.282,.26,.236),.112,Tin.LIGHT)
    rose=d.fit(lot,"Lovebirds")

## One mirrored arc for each skater, with enough room for a bow at
## either end. Both blades rest in the local plane of the ice.
func _curve(side:float,a:float)->Vector3:
    var x:=.711+4.078*pow(maxf(.0,sin(a)),3.)
    var z:=13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a)
    return CENTRE+Basis(X,BANK)*Vector3(side*x,.035,-.146*z)

func _skate(t:float)->void:
    var phase:=fposmod(t*.814,TAU)
    var u:=phase if phase<PI else TAU-phase
    var near:=smoothstep(2.429,3.092,u)
    var bow:=1.-smoothstep(.163,.637,u)
    var along:=1. if phase<PI else -1.
    var hand:=smoothstep(1.267,1.55,u)*(1.-smoothstep(1.899,2.362,u))
    var spin:=smoothstep(1.27,2.247,u)
    var plane:=Basis(X,BANK)
    var gain:=1.-smoothstep(.42,1.35,t-cheers)
    for k in 2:
        var s:float=1. if k else -1.
        stamps[k].visible_instance_count=clampi(roundi(TRACK*u/PI),0,TRACK)
        var pt:=_curve(s,u)
        var heading:=plane.transposed()*((_curve(s,u+.01)-_curve(s,u-.01))*along)
        var yaw:=atan2(heading.x,heading.z)
        if u<PI*.5:yaw=lerp_angle(yaw,-s*.911,bow)
        else:yaw=lerp_angle(yaw,-s*1.376,near)
        var angle:=yaw+TAU*spin*s
        var axes:=plane*Basis(Y,angle)*Basis(Z,s*.248*sin(2.*u))*Basis(X,.119*near)
        var hop:=(.149+.436*gain)*hand
        _pose(k,pt+plane.y*(.197+hop),axes,-s*23.,(35.+26.*hand)*(1.-near),s*8.*sin(t*6.),t)
    var kiss:=smoothstep(.0,.91,near)
    rose.visible=kiss>.01
    if rose.visible:
        rose.position=CENTRE+Vector3(.0,1.537+1.294*kiss,2.477)
        rose.scale=Vector3.ONE*kiss*(.91+.11*cos(t*13.6))
        rose.rotation.y=sin(t*5.69)*.188
    Motion.pose(seal,town.db.assets[1057],"Head",sin(t*1.633)*23.)
    Motion.pose(seal,town.db.assets[1057],"Fin_L",-6.-5.*sin(t*9.)-5.*kiss)
    Motion.pose(seal,town.db.assets[1057],"Fin_R",6.+5.*sin(t*9.)+5.*kiss)
    if peak.has("node"):Motion.pose(peak.node,town.db.assets[1253],"Lip",1.36*sin(t)+2.)
