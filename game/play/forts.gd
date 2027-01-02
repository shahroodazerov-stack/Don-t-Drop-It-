## A coronation at low tide and a snowman with no nose.
extends "res://play/doorstep.gd"
const WHITE:=Color("fff9e8")
const SHADE:=Color("afcddd")
const SAND:=Color("efa84e")
const SUN:=Color("ffe097")
const MOAT:=Color("cc6f39")
var guest:Node3D
var ball:Node3D
var bouncing:Node3D
var pennon:Node3D
var hat:Node3D

func dress()->void:
    if zone==2:_castle()
    else:_snow()

func _tower(p:Vector3,h:float,r:float)->void:
    var cap:=p+Y*h
    base.rod(p-Y*.11,cap,r,SAND,10,r*.72)
    base.rod(cap-Y*.092,cap+Y*.082,r*.821,SUN,10)
    base.rod(cap-Y*.154,cap-Y*.068,r*.79,MOAT,10)
    for i in 7:
        var a:=Basis(Y,i*TAU/7.)
        base.block(cap+a.z*r*.588+Y*.137,Vector3(.338,.235,.222)*r*1.62,SUN,a)
    for i in 4:
        var a:=Basis(Y,.129+i*PI*.5)
        var at:=cap+a.z*r*.744-Y*.422
        base.rod(at-Y*.136,at+Y*.073,.084,Tin.WOOD,6)
        base.bulb(at+Y*.062,.084,Tin.WOOD)

func _castle()->void:
    base.oval(-Y*.141,Vector3(3.06,.517,1.954),SAND,15,6)
    base.oval(-Y*.007,Vector3(2.53,.491,1.624),SUN,15,6)
    var keep:=Vector3(-.727*side,.257,-.471)
    _tower(keep,1.837,.722)
    for n:float in [-1.,1.]:
        _tower(keep+X*.94*n+Z*.152,1.001,.541)
        _tower(Vector3(n*1.92,.23,.159),.666,.367)
    base.rod(keep+Y*1.761,keep+Y*2.926,.044,BARK)
    base.bulb(keep+Y*2.926,.093,GOLD)
    var flag:=Tin.new()
    flag.panel(O,X*.263+Y*.1,X*.929,Y*.445,Tin.RED)
    flag.panel(O,X*.926+Y*.027,X*.863+Y*.468,Y*.475,dye)
    flag.star(Vector3(.333,.233,.022),.168,Tin.CREAM)
    pennon=flag.fit(self,"Pennant",keep+Y*2.356)
    guest=animal(1054,.0,.395,.737,.047,1.861)
    var crown:=Tin.new()
    crown.rod(O,Y*.222,.193,GOLD,9,.321)
    crown.rod(O,Y*.041,.241,Tin.RED,9)
    for i in 6:
        var a:=Basis(Y,TAU*i/6.)
        crown.rod(a.z*.195+Y*.126,a.z*.354+Y*.384,.161,GOLD,5,.017)
        crown.bulb(a.z*.354+Y*.384,.065,Tin.RED if i%2 else WHITE)
    hat=crown.fit(self,"A crown")
    # A striped beach ball and the upturned pail that left the keep.
    var ball0:=Tin.new()
    ball0.bulb(O,.318,WHITE)
    for j in 3:
        var a:=Basis(X,.9*j)
        ball0.oval(O,Vector3(.328,.105,.33),[Tin.RED,Tin.BLUE,GOLD][j],10,5,a)
    ball=ball0.fit(self,"Beach ball")
    var pail:=Vector3(1.291*side,.325,-.682)
    base.rod(pail,pail+Y*.896,.536,Tin.SEA,10,.353)
    base.rod(pail,pail+Y*.167,.572,Tin.BLUE,10)
    base.rod(pail+Y*.793,pail+Y*.921,.381,Tin.CREAM,10)
    for a:float in [-1.,1.]:
        for j in 3:
            tuft(Vector3(a*(2.43+.275*sin(j)),.059,j*.459-.621),1.152-j*.078)

func _coronation(t:float,salute:float)->void:
    var pace:=1.286*t
    var x:=sin(pace)*.712
    guest.position.x=x
    guest.rotation.y=.12*side+.143*cos(pace)
    life.walk(guest,2.34*x)
    life.cycle(guest,t*1.116)
    var toss:=maxf(salute,maxf(.0,sin(t*3.71)))
    var lift:=sin(PI*toss)
    hat.position=guest.position+Y*(.593+lift*.951+.077*toss)
    hat.rotation=Vector3(.047*cos(t),t+toss*3.9,.146*sin(t))
    pennon.rotation.y=side*(-.53+.311*cos(t*7.16))
    var u:=t*3.031
    ball.position=Vector3(side*(1.63+.418*cos(u)),.493+absf(sin(u))*.782,.826)
    ball.rotation.x=t*4.38

func _snow()->void:
    for i in 4:
        var p:=Vector3((i-1.5)*1.201,-.123,-.404+.372*cos(i*3.1))
        base.oval(p,Vector3(1.329,.626,1.021),SHADE,10,5)
        base.oval(p+Y*.187,Vector3(1.138,.534,1.023),WHITE,10,5)
    var man:=Vector3(-.846*side,.0,.08)
    base.bulb(man+Y*.802,.773,WHITE)
    base.bulb(man+Y*1.673,.574,WHITE)
    base.rod(man+Y*1.221,man+Y*1.42,.673,dye,12,.638)
    base.block(man+Vector3(-side*.396,1.126,.481),Vector3(.251,.674,.179),dye,Basis(X,-.287))
    base.block(man+Vector3(-side*.396,.882,.566),Vector3(.255,.096,.168),GOLD)
    base.rod(man+Y*2.029,man+Y*2.169,.683,Tin.DEEP,12)
    base.rod(man+Y*2.157,man+Y*2.616,.368,Tin.DEEP,12,.426)
    base.rod(man+Y*2.155,man+Y*2.316,.399,Tin.RED,12)
    for s:float in [-1.,1.]:
        var arm:=man+X*s*.536+Y*1.089
        base.rod(arm,arm+Vector3(s*.728,.419,.0),.077,BARK)
        base.rod(arm+Vector3(s*.439,.268,.0),arm+Vector3(s*.54,.632,.0),.045,BARK)
        base.bulb(man+Vector3(.201*s,1.811,.517),.062,Tin.DEEP)
    for j in 5:
        base.bulb(man+Vector3((j-2.)*.106,1.472+(j-2.)*(j-2.)*.021,.527),.028,BARK)
    for j in 3:base.bulb(man+Y*(.88+.145*j)+Z*.734,.075,Tin.DEEP)
    guest=animal(1042,1.191,.416,.041,-.71,1.682)
    var p:=Vector3(1.202*side,.213,.131)
    base.oval(p,Vector3(.864,.307,.928),SHADE)
    base.oval(p+Y*.135,Vector3(.762,.201,.826),WHITE)
    var cap:=Tin.new()
    cap.oval(O,Vector3(.23,.234,.213),Tin.RED)
    cap.rod(-Y*.054,Y*.038,.254,Tin.CREAM,10)
    cap.bulb(Y*.266,.096,GOLD)
    hat=cap.fit(guest.find_child("Head",true,false),"Pom-pom",Y*.356)
    var carrot:=Tin.new()
    carrot.rod(-Z*.086,Z*.751,.153,PUMPKIN,8,.011)
    carrot.rod(-Z*.083,Z*.016,.157,Tin.RED,8)
    ball=carrot.fit(self,"Carrot nose")
    var powder:=Tin.new()
    powder.bulb(O,.145,WHITE)
    bouncing=powder.fit(self,"Snowball")
    for j in 5:
        base.bulb(Vector3(1.388*side+cos(j*1.41)*.36,.311,.931+.167*sin(j)),.265,WHITE)
    for s:float in [-1.,1.]:
        var tree:=X*s*2.236-Z*.626
        for n in 3:
            var p0:=tree+Y*(n*.498)
            base.rod(p0,p0+Y*.911,.652-.112*n,Tin.PINE,8,.036)
            base.rod(p0+Y*.182,p0+Y*.964,.532-.102*n,WHITE,8,.036)

func _thief(t:float,greet:float)->void:
    var u:=fposmod(t*.327,1.)
    var steal:=smoothstep(.0,.361,u)*(1.-smoothstep(.573,.982,u))
    var catch0:=sin(PI*steal)
    var jump:=maxf(.0,sin(6.078*t))*greet
    life.cycle(guest,t*1.914)
    pose(guest,"Head",-side*32.*(1.-steal))
    guest.position.y=.528+.272*catch0+.436*jump
    var mouth:=guest.transform*((guest.find_child("Head",true,false) as Node3D).transform*Vector3(.0,.052,.242))
    ball.position=Vector3(-.846*side,1.659,.583).lerp(mouth,steal)+Y*.997*catch0
    ball.rotation.y=-.721*side*steal
    ball.rotation.x=TAU*steal
    var hit:=smoothstep(.23,.75,u)
    bouncing.visible=hit>.01 and hit<.996
    bouncing.position=Vector3(-1.761*side,1.397,.398).lerp(guest.position+Y*.783+Z*.382,hit)+Y*1.358*sin(PI*hit)

func act(t:float,bump:float,_eye:Vector3)->void:
    if zone==2:_coronation(t,bump)
    else:_thief(t,bump)
