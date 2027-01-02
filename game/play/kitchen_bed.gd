## A bite from the carrot bed and a squirrel's hand-powered nut chute.
extends "res://play/doorstep.gd"
var thief:Node3D
var child:Node3D
var prop:Node3D
var paddle:Node3D
var rotor:Node3D

func dress()->void:
    if zone==0:_carrot_patch()
    else:_nut_mill()

func _fence()->void:
    var oak:=Color("bd6742")
    for i in 9:
        var x:=i*.602-2.408
        var rise:=.66+.117*sin(x*2.836)
        base.block(Vector3(x,rise*.5-.13,-.973),Vector3(.468,rise+.4,.106),Tin.CREAM)
        base.block(Vector3(x,rise+.072,-.973),Vector3(.331,.331,.102),Tin.CREAM,Basis(Z,PI*.25))
        base.bulb(Vector3(x,.49,-.907),.036,oak)
    base.block(Vector3(.0,.49,-1.095),Vector3(5.35,.196,.177),oak)
    for s:float in [-1.,1.]:
        var p:=Vector3(2.124*s,.0,.046)
        tuft(p+.28*Z,.99)
        tuft(p-.68*Z,.963)
        base.oval(p+.237*Y,Vector3(.548,.498,.592),GRASS)
        for j in 6:
            var bud:=p+Vector3(cos(j)*.37,.41+.163*sin(3.75*j),sin(j)*.39)
            base.bulb(bud,.24,LIME if j%2 else GRASS)
            base.bulb(bud+Y*.256,.118,Tin.RED if j%2 else Tin.PINK)

func _carrot_patch()->void:
    _fence()
    base.block(-Y*.066,Vector3(3.673,.589,1.591),Color("68342c"))
    for stripe in [-1.,1.]:
        base.block(Z*.803*stripe-Y*.039,Vector3(3.927,.593,.107),Tin.WOOD)
        base.block(Z*.817*stripe+Y*.257,Vector3(3.928,.063,.126),Color("de8254"))
        for x:float in [-1.694,-.86,.86,1.694]:
            base.block(Vector3(x,.069,.886*stripe),Vector3(.167,.433,.071),dye)
            base.bulb(Vector3(x,.197,.927*stripe),.042,Tin.CREAM)
    for j in 7:
        var u:=j*.517-1.551
        if absf(u)<.73:continue
        for z:float in [-.261,.33]:
            var p:=Vector3(u,.21,z+.18*cos(u*14.))
            base.oval(p,Vector3(.204,.23,.182),PUMPKIN)
            tuft(p+.193*Y,.54)
    # A striped windmill above the gate. Fast when the truck goes by.
    var center:=X*side*1.908-Y*.17-Z*.555
    base.rod(center,center+Y*2.417,.057,Tin.BLUE)
    var wheel:=Tin.new()
    for j in 6:
        var a:=Basis(Z,j*TAU/6.)
        wheel.panel(O,a.x*.377+a.y*.127,a.x*.655,a.x*.364-a.y*.097, Tin.RED if j%2 else Tin.CREAM)
        wheel.panel(O,a.x*.332-a.y*.134+Z*.092,a.x*.655,a.x*.271+Z*.011,dye if j%2 else Tin.SEA)
    wheel.bulb(.118*Z,.145,GOLD)
    rotor=wheel.fit(self,"Pinwheel",center+Y*2.371+Z*.14)
    thief=animal(1030,.0,.228,-.244,.333,1.977)
    child=animal(1030,-1.877,.007,.882,.716,1.187)
    var root:=Tin.new()
    root.rod(-Y*.687,Y*.115,.045,PUMPKIN,8,.192)
    root.oval(Y*.094,Vector3(.196,.158,.185),Color("ff8a26"))
    for i in 3:
        var smudge:Vector3=Z*(.101+.036*i)+Y*(.197*i-.389)
        root.rod(smudge-X*.082,smudge+X*.04,.017,Tin.CREAM,5)
        var green:=Y*.156
        var tip:=green+Vector3(.287*(i-1),.532-.179*absf(i-1),.077)
        root.rod(green,tip,.035,GRASS,5,.132)
        root.bulb(tip,.132,LIME if i==1 else GRASS)
    prop=root.fit(self,"Stolen carrot")

func _raid(t:float,alert:float)->void:
    var bite:=maxf(alert,smoothstep(.06,.87,sin(2.91*t)))
    var hop:=sin(PI*bite)
    var jump:=maxf(.0,sin(6.64*t-.725))*alert
    var gulp:=sin(t*14.9)*.113
    thief.rotation=Vector3(.391-.514*bite+.073*gulp,side*.247,side*hop*.124)
    thief.position.y=.234+.528*hop+.177*bite
    pose(thief,"Ear_L",bite*21.+3.*sin(8.1*t))
    pose(thief,"Ear_R",-23.*hop)
    pose(thief,"Paw_L",21.*bite)
    pose(thief,"Paw_R",21.*bite)
    child.position.y=.026+.565*jump
    pose(child,"Head",14.*sin(3.*t))
    pose(child,"Ear_L",-17.*sin(7.*t))
    pose(child,"Ear_R",22.*jump)
    prop.position=Vector3(.129*side,.412+bite*.626+hop*.551,.544)
    prop.rotation=Vector3(-.446*bite,.0,side*bite*(1.452+gulp))
    rotor.rotation.z=-2.216*t-4.272*alert

func _toadstool(p:Vector3,size0:float)->void:
    var crown:=p+Y*.64*size0
    base.rod(p-Y*.244,crown,.184*size0,Tin.CREAM,8,.102*size0)
    base.oval(crown,Vector3(.411,.305,.411)*size0,Tin.RED,10,5)
    for i in 6:
        var off:=Vector3(cos(i*1.05)*.274,.199,sin(i*1.05)*.274)
        base.bulb(crown+off*size0,size0*.076,Tin.CREAM)
    base.bulb(crown+Y*.312*size0,size0*.092,Tin.CREAM)

func _nut_mill()->void:
    var oak:=Color("b46436")
    var end:=Color("fbd28f")
    # A squared roof over two birch posts, with the long side cut away.
    for i in 3:
        var p:=Vector3(-2.02*side+side*.457*i,-.249,-.41)
        var stem:Vector3=p+Y*(1.077+i*.28)
        base.rod(p,stem,.367,oak,9)
        base.rod(stem,stem+Y*.047,.291,end,10)
        base.rod(stem,stem+Y*.059,.133,Tin.BRASS,7)
    for x:float in [-.95,1.352]:
        base.rod(Vector3(x*side,-.186,-.746),Vector3(x*side,2.676,-.746),.124,Tin.WOOD)
    for s:float in [-1.,1.]:
        base.block(Vector3(.203*side,2.694,-.562+.407*s),Vector3(3.481,.122,1.052),dye,Basis(X,.468*s))
    base.block(Vector3(.203*side,2.961,-.562),Vector3(3.593,.119,.163),Tin.CREAM)
    var tilt:=Basis(Z,-side*.252)
    for s:float in [-1.,1.]:
        base.block(Vector3(.203*side,1.019,.12+.197*s),Vector3(2.183,.154,.146),oak,tilt)
        base.block(Vector3(.203*side,1.117,.12+.197*s),Vector3(2.183,.063,.157),end,tilt)
    for i in 8:
        var p:=Vector3((i*.286-.802)*side,1.181-i*.073,.131)
        base.rod(p-Z*.217,p+Z*.217,.07,Tin.WOOD,6)
    for n in 3:
        var s:=1. if n%2 else -1.
        var y:=.13 if n==2 else .0
        var p:=Vector3((1.949-.61*y)*s,-.041,.328-n*.296)
        tuft(p+X*.322,.873)
        _toadstool(p-Z*.328+y*Y,1.288 if n==1 else .884)
        _toadstool(p+Z*.301+X*.4,.633)
    var basket:=Vector3(1.663*side,.0,.121)
    base.rod(basket-Y*.122,basket+Y*.412,.41,Tin.WOOD,10,.57)
    base.rod(basket+Y*.391,basket+Y*.515,.612,GOLD,10)
    for j in 4:base.bulb(basket+Vector3(cos(j*1.57)*.221,.455,sin(j*1.57)*.191),.173,oak)
    thief=animal(1034,-1.394,1.226,-.331,.84,1.609)
    child=animal(1034,.557,.038,.785,.829,1.318)
    var nut:=Tin.new()
    nut.oval(O,Vector3(.24,.26,.24),Color("db772a"))
    nut.rod(Y*.105,Y*.249,.259,BARK,9,.203)
    nut.rod(Y*.216,Y*.365+X*.046,.05,BARK,6)
    nut.bulb(X*.179+Y*.04+Z*.118,.055,Tin.CREAM)
    prop=nut.fit(self,"Acorn")
    var mallet:=Tin.new()
    mallet.block(-X*side*.353,Vector3(.856,.074,.252),end)
    mallet.bulb(O,.143,Tin.RED)
    paddle=mallet.fit(self,"Feeder",Vector3(-.939*side,1.332,-.049))

func _shell(t:float,alert:float)->void:
    var f:=fposmod(t*.61+alert*.17,1.)
    var down:=smoothstep(.0,.182,f)
    var roll:=smoothstep(.173,.811,f)
    var fall:=smoothstep(.802,1.,f)
    paddle.rotation.z=side*(-.81*sin(PI*down))
    prop.visible=f>.009 and f<.988
    var a:=lerpf(-1.234,-.842,down)+2.176*roll+.346*fall
    prop.position=Vector3(a*side,1.595-.084*down-.574*roll+.416*sin(PI*down)-.447*fall+.088*sin(PI*fall),.148)
    prop.rotation.z=-a*4.41*side
    life.cycle(thief,t*.964)
    life.cycle(child,t*.893)
    pose(thief,"Head",side*15.*(roll-.5))
    pose(child,"Head",side*lerpf(-17.,17.,roll))
    child.position.y=.021+.561*alert*maxf(.0,sin(t*6.814))

func act(t:float,call:float,_viewer:Vector3)->void:
    if zone==0:_raid(t,call)
    else:_shell(t,call)
