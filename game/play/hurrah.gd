## Bonbon Park. A single popcorn kernel makes the trip across all three
## attractions, bouncing off the two sprung decks into the striped tub.
extends "res://play/workshop.gd"
const SPANS:={"Fairground":Vector2(11.058,6.416)}
const TEAL:=Color("187065")
const DARK:=Color("37233d")
const RED:=Color("c53a41")
const CORN:=Color("ffc73b")
const POP:=Color("fff1b7")
const MILK:=Color("fff7e6")
const BEAM:=Vector3(-5.117,.0,-3.991)
const CAR:=Vector3(5.829,.0,-.147)
const SPIN:=1.047
const LAUNCH:=Vector3(-9.296,.0,1.086)
const TILT:=.214
const SCALE:=1.084
const PAD:=Vector3(-5.137,.0,1.135)
const BONK:=Vector3(-.383,.013,1.377)
const FIRST:=.919
const SECOND:=FIRST+1.282
const THIRD:=SECOND+1.584
const HIT:=.113
const END:=THIRD+2.*HIT
const RADIUS:=.454
const DROP:=1.006
const TUB:=CAR+Vector3(.0,4.561,.0)
var mallet:Dictionary
var sweep:Dictionary
var cannon:Dictionary
var spring:Dictionary
var bumper:Dictionary
var seats:Array[Node3D]=[]
var riders:Array[Actor]=[]
var bucket:Node3D
var kernel:Node3D
var spray:MultiMesh
var flash:Array[Node3D]=[]
var ducks:MultiMesh
var barker:Actor
var horn:=-10.

func dress()->void:
    dye=Color("ad6347")
    path(.126,1.967)
    mallet=anchor(1257,BEAM,1.172)
    mallet.driven=true
    sweep=anchor(1256,CAR,SPIN)
    sweep.driven=true
    cannon=anchor(1255,LAUNCH,SCALE,PI*.5)
    cannon.driven=true
    spring=anchor(1260,PAD,.833)
    spring.driven=true
    bumper=anchor(1258,BONK,.916)
    bumper.driven=true
    # Binding tape around the rotating platform and three armchairs,
    # complete with red bows and a rail across each rider's lap.
    g.rod(CAR-Y*.122,CAR+Y*.044,5.094,TEAL,30)
    g.rod(CAR+Y*.037,CAR+Y*.062,4.813,DARK,30)
    for i in 36:
        var u:=TAU*i/36.
        var pos:=CAR+Vector3(4.947*cos(u),.076,4.947*sin(u))
        g.bulb(pos,.112,POP if i%2 else RED)
    for i in 3:
        var seat:=Tin.new()
        var color:Color=[RED,TEAL,Tin.PINK][i]
        seat.oval(-Y*.141,Vector3(.736,.173,.551),color)
        seat.oval(-Z*.403+Y*.168,Vector3(.722,.568,.177),color)
        seat.block(-Y*.028,Vector3(1.04,.131,.81),CORN)
        for s:float in [-1.,1.]:
            var rise:=Vector3(.444*s,.38,.485)
            seat.rod(rise,-Z*.201+X*s*.437,.054,CORN)
            seat.bulb(rise,.087,POP)
        seat.rod(Vector3(.511,.391,.482),Vector3(-.511,.391,.482),.061,DARK)
        seats.append(seat.fit(lot,"Whirl"))
        var actor:=seated([1074,1081,1104][i],CAR,.0,.971)
        actor.reach("_R",Vector3(.194,.853,.44))
        actor.reach("_L",Vector3(-.194,.853,.44))
        riders.append(actor)
    g.rod(CAR+Y*2.631,CAR+Y*3.451,.348,TEAL,12)
    g.rod(CAR+Y*3.106,CAR+Y*3.273,.465,CORN,12)
    var pail:=Tin.new()
    pail.rod(-Y*1.313,-Y*.186,.739,RED,16,1.097)
    for i in 8:
        var a:=Basis(Y,TAU*i/8.)
        var near:=a*Vector3(.0,-1.307,.748)
        var far:=a*Vector3(.0,-.143,1.131)
        var low:=a.x*.141
        var high:=a.x*.219
        pail.panel(near-low,far-high,far+high,near+low,POP)
    pail.rod(-Y*.272,-Y*.129,1.169,DARK,16)
    pail.rod(-Y*.154,-Y*.082,1.182,CORN,16)
    for i in 20:
        var p:=Vector3(sin(i*2.38),.0,cos(i*2.38))*sqrt(i/20.)
        p.y=.284-.016*i
        pail.bulb(p,.241+.096*cos(4.761*i),MILK if i%3 else POP)
    bucket=pail.fit(lot,"DoubleButter",TUB)
    var twist:=Tin.new()
    twist.bulb(O,.931,POP)
    for k in 4:
        var p:=Vector3(.53*sin(k*1.51),.344*cos(k*4.206),.597*cos(k*1.623))
        twist.bulb(p,.559,MILK if k%2 else CORN)
    kernel=twist.fit(lot,"Pop")
    spray=_many(twist,"Boxful",27)
    for k in 3:
        var d:=Tin.new()
        for j in 6:
            var v:=Vector3(cos(j*PI/3.),sin(j*PI/3.),.0)
            d.rod(v*.811,v*1.336,.099,Tin.LIGHT,5,.037)
        flash.append(d.fit(lot,"Snap"))
    barker=helper(1109,-7.831,3.489,.653,"pump",.0,1.176)
    helper(1081,-3.419,3.693,.284,"cheer",.0,.973)
    helper(1075,3.813,4.962,-.199,"clap",.0,1.052)
    helper(1076,5.369,5.426,.347,"sway",.0,1.163)
    var rail:=Vector3(-9.426,.0,4.644)
    for i in 8:
        var p:=rail+X*(i*1.128)
        g.rod(p,p+Y*.734,.076,TEAL)
        g.bulb(p+Y*.808,.123,CORN)
        if i<7:g.rod(p+Y*.561,p+Y*.561+X*1.128,.041,POP)
    # A row of ducks flees the mallet. A pair of flat, painted
    # mountains turns the whole game into a little shooting gallery.
    var wall:=BEAM-Z*1.872
    g.block(wall+Y*2.952,Vector3(9.962,5.863,.121),Color("18516b"))
    for j in 11:
        var x:=(j-5)*.894
        var rise:=2.555+1.213*cos(j*1.667)
        var d:=wall+Vector3(x,.0,.099)
        g.panel(d-X*1.276,d-X*.29+Y*rise,d+X*.29+Y*rise,d+X*1.276,Color("257884"))
        if j%2==0:g.bulb(d+Y*(rise+.991),.067,Tin.LIGHT)
    for i in 20:
        var p:=wall+X*(i-9.5)*.517
        var cloth:=POP if i%2 else RED
        g.block(p+Z*1.023+Y*6.238,Vector3(.518,.119,2.58),cloth,Basis(X,.096))
        g.oval(p+Z*2.262+Y*6.091,Vector3(.26,.24,.119),cloth)
    for i in 3:
        var high:=wall+Vector3(.0,.277+i*.148,.139+i*.104)
        g.block(high,Vector3(9.613,.485,.122),[Tin.DEEP,TEAL,Tin.SEA][i])
        for j in 17:
            g.oval(high+X*(j-8)*.561+Y*.215,Vector3(.29,.131,.071),[Tin.DEEP,TEAL,Tin.SEA][i],6,3)
    var duck:=Tin.new()
    duck.oval(O,Vector3(.495,.284,.208),CORN)
    duck.bulb(Vector3(.284,.311,.0),.295,CORN)
    duck.oval(Vector3(.001,-.016,.151),Vector3(.314,.182,.126),POP)
    duck.bulb(Vector3(.361,.399,.258),.054,DARK)
    duck.oval(Vector3(.593,.278,.0),Vector3(.173,.078,.164),RED)
    duck.bulb(Vector3(-.471,.122,.0),.114,CORN)
    ducks=_many(duck,"Ducks",7)
    for s:float in [-1.,1.]:
        var at:=BEAM+Vector3(s*4.919,6.612,.0)
        g.rod(at,at+Y*1.726,.058,TEAL)
        g.bulb(at+Y*1.812,.116,CORN)
        for j in 6:
            var p:=at+Vector3(-s*(j*.792+.416),-1.264,.117)
            g.bulb(p,.103,Tin.LIGHT if j%2 else CORN)

func _arc(a:Vector3,b:Vector3,u:float,dt:float) -> Vector3:
    return a.lerp(b,u)+Y*(4.905*dt*dt*u*(1.-u))

func move(t:float,hail:bool,_view:Vector3)->void:
    var clock:=fposmod(t,END+DROP)
    var jump:=sin(clampf((clock-END)/.62,.0,1.)*PI)
    if hail:horn=t
    var answer:=clampf(1.-(t-horn)/1.21,.0,1.)
    for i in 7:
        var n:=float(i)-3.
        var kick:=sin(t*6.7+i)
        var flee:=maxf(answer,.5+.5*sin(2.314*t-2.71*n))
        var p:=BEAM+Vector3(n*1.269+.295*sin(2.314*t),1.174+.108*kick+.576*flee*flee,-1.097)
        ducks.set_instance_transform(i,Transform3D(Basis(Z,.156*kick+.293*flee),p))
    var angle:=t*1.361+.126*sin(t*3.672)
    if sweep.has("node"):
        Motion.pose(sweep.node,town.db.assets[1256],"Sweep",rad_to_deg(angle))
        Motion.pose(mallet.node,town.db.assets[1257],"Mallet",33.*sin(t*2.314))
        var recoil:=sin(clampf(clock/.313,.0,1.)*PI)
        Motion.pose(cannon.node,town.db.assets[1255],"Barrel",rad_to_deg(TILT-.224*recoil))
    bucket.transform=Transform3D(Basis(Y,angle)*Basis(Z,.202*jump*sin(t*31.)),TUB+Y*jump*.186)
    for i in 3:
        var a:=.106+i*TAU/3.+angle
        var pivot:Vector3=CAR+(Basis(Y,a).x*3.49+Y*([.987,1.508,2.092][i]+.5575))*SPIN
        var turn:=Basis(Y,PI+a)
        seats[i].transform=Transform3D(turn,pivot)
        riders[i].transform=Transform3D(turn.scaled(Vector3.ONE*.971),pivot-Y*.406)
        riders[i].mood="Gasp" if jump>.1 or answer>.6 else "Grin"
    var axis:=Vector3(.0,1.23,-.044)
    var rim:=LAUNCH+Basis(Y,PI*.5)*(axis+Basis(X,TILT)*(Vector3(.0,2.92,.99)-axis))*SCALE
    var pad:=PAD+Y*(1.265*.833+RADIUS)
    var cap:=BONK+Y*(1.563*.916+RADIUS)
    var splat:=-.303*sin(clampf((clock-FIRST)/HIT,.0,1.)*PI)
    var bonk:=-.264*sin(clampf((clock-SECOND-HIT)/HIT,.0,1.)*PI)
    if spring.has("node"):
        Motion.pose(spring.node,town.db.assets[1260],"Pad",splat)
        Motion.pose(bumper.node,town.db.assets[1258],"Cap",bonk)
    kernel.visible=clock<=END
    if kernel.visible:
        var at:Vector3
        if clock<FIRST:
            at=_arc(rim,pad,clock/FIRST,FIRST)
        elif clock<FIRST+HIT:
            at=pad+Y*(splat*.833)
        elif clock<SECOND+HIT:
            at=_arc(pad,cap,(clock-FIRST-HIT)/(SECOND-FIRST),SECOND-FIRST)
        elif clock<SECOND+HIT*2.:
            at=cap+Y*(bonk*.916)
        else:
            at=_arc(cap,TUB,(clock-SECOND-2.*HIT)/(THIRD-SECOND),THIRD-SECOND)
        kernel.transform=Transform3D(Basis(Z,-4.44*t).scaled(Vector3.ONE*RADIUS),at)
        barker.turn=Vector2(clampf(atan2(at.x-barker.position.x,1.619)-.653,-.88,.88),.08*(at.y-1.))
    for i in 3:
        var dt:float=clock-[.0,FIRST,SECOND+HIT][i]
        var v:=dt/(.297 if i else .232)
        var f:=flash[i]
        f.visible=v>.0 and v<1.
        if f.visible:
            var point:Vector3=[rim,pad,cap][i]
            f.transform=Transform3D(Basis(Z,.422*v).scaled(Vector3.ONE*.99*sin(PI*v)),point+Z*.206)
    spray.visible_instance_count=27 if clock>END else 0
    if clock<=END:return
    var elapsed:=clock-END
    for i in 27:
        var a:=i*2.414
        var u:=elapsed/DROP
        var v:=Vector3(cos(a),.0,sin(a))*(2.754+1.282*sin(i*4.233))
        var point:=TUB+v*elapsed+Y*(elapsed*(4.02+1.119*cos(1.494*i)-6.994*elapsed))
        var rad:=(.164+.061*sin(a))*(1.-smoothstep(.613,1.,u))
        spray.set_instance_transform(i,Transform3D(Basis(Z,a+t*5.27).scaled(Vector3.ONE*rad),point))
