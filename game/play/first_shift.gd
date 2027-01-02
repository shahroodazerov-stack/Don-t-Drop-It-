## A stolen Stetson, the morning bath and the little prospector.
extends "res://play/doorstep.gd"
const BLUE:=Color("1485ac")
const WATER:=Color("68cbe7")
const IRON:=Color("506075")
const INK:=Color("263543")
var guest:Node3D
var hat:Node3D
var pivot:Node3D
var balls:Array[Node3D]=[]
var path:=Transform3D.IDENTITY

func dress()->void:
    match zone:
        4:_rodeo()
        5:_park()
        6:_claim()

func _agave(p:Vector3,reach:float)->void:
    for j in 9:
        var a:=Basis(Y,j*2.86)
        var tip:=p+(Y*(.41+.678*sin(j*.392))+a.z*(.25+.48*absf(cos(j*.392))))*reach
        var center:=p.lerp(tip,.463)
        var wing:=a.x*.175*reach
        base.panel(p-Y*.213,center+wing,tip,center-Y*.087,Tin.SEA)
        base.panel(p-Y*.213,center-Y*.087,tip,center-wing,Tin.PINE)

func _rodeo()->void:
    for sign0:float in [-1.,1.]:
        var p:=X*sign0*1.887-Z*.917
        base.rod(p-Y*.332,p+Y*1.466,.118,Tin.WOOD,6)
        base.bulb(p+Y*1.469,.151,GOLD)
        for i in 4:
            base.oval(p+Vector3(.249*cos(i),.02,.569*sin(i)),
                Vector3(.536,.357,.411),Color("ad5239") if i%2 else Color("dc8448"),7,4)
        _agave(p+Z*1.443,.87)
    for h:float in [.458,.972,1.283]:
        base.block(Vector3(.0,h,-.94),Vector3(4.818,.131,.099),Color("da814f"))
    # The top rail is for the hat. The middle rail holds a coil of rope.
    var rail:=X*side*1.361-Z*.76
    for i in 4:base.ring(rail+Y*.81+Z*.046*i,.422+i*.018,.052,.062,Color("ffbd69"),14)
    base.block(rail+Y*1.267+Z*.127,Vector3(.123,.276,.345),Tin.WOOD)
    var stand:=Vector3(1.197*side,.0,-.159)
    base.rod(stand-Y*.288,stand+Y*1.984,.123,Tin.WOOD,7)
    base.block(stand+Y*1.353,Vector3(.762,.756,.139),dye,Basis(Z,PI*.25))
    base.star(stand+Y*1.353+Z*.129,.324,GOLD)
    guest=animal(1049,-.373,.031,-.067,.826,.95)
    var felt:=Tin.new()
    felt.oval(O,Vector3(.511,.069,.482),Color("db802f"))
    felt.rod(O,Y*.278,.286,Color("ec9944"),10,.207)
    felt.rod(Y*.013,Y*.129,.281,dye,10,.267)
    felt.star(Vector3(.0,.086,.301),.109,Tin.CREAM)
    for s:float in [-1.,1.]:
        felt.oval(X*.449*s+Y*.081,Vector3(.24,.047,.34),Color("db802f"),9,4,Basis(Z,.467*s))
    hat=felt.fit(self,"Sunday best")
    pivot=guest.find_child("Head",true,false)
    for j in 3:
        var egg:=Tin.new()
        egg.oval(O,Vector3(.199,.306,.201),Tin.CREAM)
        var shell:=egg.fit(self,"Ostrich egg",Vector3(-1.392*side+.287*j,.288,.418+.372*(j%2)))
        balls.append(shell)

func _snatch(t:float,bump:float)->void:
    life.cycle(guest,t*1.076)
    var steal:=maxf(bump,smoothstep(-.53,.645,sin(t*1.915)))
    pose(guest,"Head",side*(29.*steal-22.))
    var a:=Vector3(1.197*side,1.981,-.159)
    var b:Vector3=guest.transform*pivot.transform*Vector3(.0,.293,.17)
    var arc:=sin(PI*steal)
    hat.position=a.lerp(b,steal)+Y*(1.26*arc)
    hat.rotation=Vector3(arc*PI*2.,side*(1.-steal),-.198*steal)
    for j in 3:
        var hop:=pow(maxf(.0,sin(6.48*t-j)),2.)
        balls[j].rotation.z=hop*.264
        balls[j].position.y=.279+.254*hop*bump

func _park()->void:
    for j in 11:
        var p:=Vector3((j-5)*.478,.0,-.874)
        base.block(p,Vector3(.467,.556,.76),Color("98534a"))
        base.block(p+Y*.218,Vector3(.463,.135,.829),Color("ffcf88"))
        base.oval(p+Y*(.378+.1*cos(j)),Vector3(.491,.481,.427),GRASS if j%2 else Tin.PINE)
        base.bulb(p+Vector3(.0,.636,.288),.142,Tin.RED if j%2 else Tin.PINK)
    for i in 3:
        base.block(Vector3(.08,.031+i*.013,.302),Vector3(5.364-i*.343,.109,1.742-i*.185),[IRON,BLUE,WATER][i])
    var p:=Vector3(1.738*side,.0,.052)
    base.rod(p,p+Y*1.257,.324,Tin.RED,10)
    base.rod(p,p+Y*.241,.468,Tin.DEEP,12)
    base.bulb(p+Y*1.267,.396,Tin.RED)
    for y in [.384,1.196,1.382]:
        base.rod(p+Y*y,p+Y*(y+.058),.404,Tin.CREAM,12)
    base.rod(p+Y*1.526,p+Y*1.736,.123,IRON,6)
    base.rod(p+Y*.952-X*side*.51,p+Y*.952+X*side*.54,.182,Tin.RED)
    base.rod(p+Y*.952-X*side*.599,p+Y*.952-X*side*.491,.218,Tin.DEEP)
    var drop:=Tin.new()
    drop.oval(O,Vector3(.108,.181,.121),Tin.WHITE)
    for j in 14:
        var node:=drop.fit(self,"Drip")
        balls.append(node)
    guest=animal(1058,-.477,.119,.341,.831,1.689)
    path=guest.transform
    var ducks:=Tin.new()
    ducks.oval(O,Vector3(.235,.207,.268),GOLD)
    ducks.bulb(Vector3(.0,.212,.166),.165,GOLD)
    ducks.oval(Vector3(.0,.161,.335),Vector3(.123,.036,.087),PUMPKIN)
    for s:float in [-1.,1.]:
        ducks.bulb(Vector3(.103*s,.239,.283),.029,INK)
    hat=ducks.fit(self,"Bath time")

func _spray(t:float,bump:float)->void:
    var power:=.57+.43*bump
    for n in balls.size():
        var u:=fposmod(t*1.319+n/14.,1.)
        var p:=Vector3((1.205-3.419*u*power)*side,.952+.961*sin(PI*u)-.908*u,.056+u*.317)
        balls[n].position=p
        balls[n].scale=Vector3.ONE*(1.105-.739*u)
        balls[n].rotation.z=side*lerpf(.836,2.414,u)
    var leap:=pow(maxf(.0,sin(t*5.421)),1.483)*power
    guest.transform=path.translated(Vector3(sin(t*3.118)*.256,.586*leap,.0)).rotated_local(X,-leap*.269)
    life.walk(guest,t*.374)
    pose(guest,"Tail",38.*sin(t*14.371))
    pose(guest,"Head",side*24.*sin(t*4.121))
    pose(guest,"Ear_R",17.*leap)
    pose(guest,"Ear_L",-17.*leap)
    hat.position=Vector3(side*(-1.831-.367*sin(t*2.72)),.124,.614+.38*cos(2.72*t))
    hat.rotation=Vector3(.16*sin(t*5.12),side*.811,sin(t*3.671)*.215)

func _claim()->void:
    for x:float in [-1.,1.]:
        var socket:=Vector3(x*1.487,.0,-.771)
        base.rod(socket-Y*.26,socket+Y*1.43,.129,IRON,6)
        base.block(socket+Y*1.561,Vector3(1.77,.185,1.411),Tin.CREAM,Basis(X,.314))
        for i in 3:
            for j in 2:
                var off:=Vector3((i-1)*.539,.143,(j-.5)*.63)
                base.block(socket+Y*1.561+off.rotated(X,.314),Vector3(.509,.123,.563),Tin.BLUE,Basis(X,.314))
        for j in 5:
            var p:=Vector3(x*(1.72+.589*cos(j*1.408)),.0,.342+.538*sin(j*2.46))
            var top:=p+Vector3(cos(j*1.408)*.423,.33+.74*absf(cos(j*.91)),.0)
            var vein:=Color("e65164") if j%2 else Color("6bd9e1")
            base.rod(p-Y*.29,top,.151,vein,5,.132)
            base.rod(top,top+(top-p)*.222,.134,Tin.WHITE,5,.0)
            base.oval(p,Vector3(.371,.254,.408),IRON,6,4)
    var tube:=Vector3(.0,.0,.27)
    base.rod(tube-Y*.291,tube+Y*.567,.996,Tin.DEEP,12,.731)
    base.rod(tube+Y*.387,tube+Y*.571,.997,PUMPKIN,12)
    base.rod(tube+Y*.581,tube+Y*.653,.757,INK,12)
    for i in 9:
        var u:=Basis(Y,i*TAU/9.)
        base.block(tube+u.z*.983+Y*.482,Vector3(.342,.192,.064),Tin.CREAM,u*Basis(Z,.368))
    var drill:=Tin.new()
    drill.rod(-Y*1.224,O,.336,IRON)
    for i in 5:drill.rod(-Y*(i*.21+.088),-Y*(i*.21),.399,Tin.CREAM,8)
    drill.oval(O,Vector3(.691,.532,.483),Color("e55733"))
    drill.block(Z*.423,Vector3(.897,.446,.224),INK)
    for i:float in [-1.,1.]:
        drill.bulb(Vector3(.199*i,.0,.552),.129,Color(.15,.934,.864,.23))
        drill.rod(X*.474*i,X*.728*i,.193,GOLD,10)
    drill.rod(Y*.466,Y*.863,.053,GOLD)
    drill.bulb(Y*.89,.123,Tin.RED)
    pivot=drill.fit(self,"Periscope")
    var stone:=Tin.new()
    stone.rod(O,Y*.213,.185,Tin.SEA,5,.226)
    stone.rod(Y*.213,Y*.526,.226,Color("89eddd"),5,.0)
    var mesh:=stone.mesh()
    for j in 4:
        var node:=MeshInstance3D.new()
        node.mesh=mesh
        node.name="Ore"
        add_child(node)
        balls.append(node)

func _drill(t:float,bump:float,eye:Vector3)->void:
    var stretch:=maxf(bump,smoothstep(-.477,.813,cos(t*2.3)))
    var look:=atan2(eye.x,maxf(1.,eye.z))
    pivot.position=Vector3(.0,.926+stretch*.92,.27)
    pivot.rotation=Vector3(.0,.618*(1.-stretch)+.536*look+.33*sin(5.*t),-.093*cos(17.*t))
    for i in 4:
        var u:=t*2.714+TAU*.25*i
        balls[i].position=Vector3(cos(u)*1.04,1.841+.867*stretch+sin(u)*.195,.27+sin(u)*.836)
        balls[i].rotation=Vector3(sin(u)*.289,u,.546*cos(u))

func act(t:float,bump:float,eye:Vector3)->void:
    match zone:
        4:_snatch(t,bump)
        5:_spray(t,bump)
        6:_drill(t,bump,eye)
