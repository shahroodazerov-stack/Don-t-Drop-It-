## Painted faces on the two posts at the end of the road. Each has
## a loose piece on a pin. The reverse of the heads is rounded too.
extends "res://play/tin.gd"
const Tool:=preload("res://play/tin.gd")
const GINGER:=Color("d76b31")
const BONE:=Color("f4dbad")
const VELVET:=Color("592f4e")
const STEEL:=Color("5c87ab")
const SLATE:=Color("294b6a")
const MINT:=Color("8ccdb9")
const FUR:=Color("b36737")
const RUFF:=[BLUE,PINE,RED,BLUE,SEA,CHERRY,SLATE]
static var pairs:={}

func _button(p:Vector3,r:float,back:=WHITE)->void:
    rod(p-Z*.061,p,r*1.33,back,12)
    rod(p,p+Z*.054,r,INK,10)
    bulb(p+Vector3(-.34,.38,.64)*r,r*.32,WHITE)

func _eyes(base:Vector3,space:float,r:float,back:=WHITE)->void:
    for side:float in [-1.,1.]:
        _button(base+side*X*space,r,back)

func _freckles(p:Vector3)->void:
    for i in 3:
        var v:=Vector3(float(i-1)*.076,.072 if i==1 else .0,.0)
        bulb(p+v,.031,CREAM)

func make(zone:int)->Array:
    if pairs.has(zone):return pairs[zone]
    var hinge:=Tool.new()
    var pin:=O
    # Replaceable painted collars cover the spring.
    rod(Y*-.986,Y*-.492,.38,RUFF[zone],12,.459)
    rod(Y*-.861,Y*-.742,.417,HONEY,12)
    for s:float in [-1.,1.]:
        oval(Vector3(s*.243,-.702,.4),Vector3(.227,.163,.109),RED,8,5,Basis(Z,s*.28))
    bulb(Vector3(.0,-.72,.42),.136,HONEY)
    match zone:
        0:pin=_goose(hinge)
        1:pin=_stag(hinge)
        2:pin=_crab(hinge)
        3:pin=_seal(hinge)
        4:pin=_coyote(hinge)
        5:pin=_bowler(hinge)
        6:pin=_aerial(hinge)
    pairs[zone]=[mesh(),hinge.mesh(),pin]
    return pairs[zone]

func _goose(jaw:Tool)->Vector3:
    oval(Y*.016,Vector3(.717,.747,.631),WHITE,14,9)
    for s:float in [-1.,1.]:
        oval(Vector3(s*.519,-.136,.39),Vector3(.22,.176,.136),PINK,8,5)
        _freckles(Vector3(s*.519,-.129,.519))
    _eyes(Vector3(.0,.139,.587),.278,.131,CREAM)
    # Straw boater with a ribbon and a sprig of wheat.
    pose=Transform3D(Basis(Z,-.152),Vector3(.09,.604,.0))
    rod(-Y*.061,Y*.039,.848,HONEY,18)
    rod(Y*.039,Y*.357,.528,CREAM,14,.473)
    rod(Y*.041,Y*.192,.537,BLUE,14,.512)
    rod(Vector3(.46,.06,.19),Vector3(.84,.493,.1),.026,BRASS)
    for j in 3:
        oval(Vector3(.64+j*.091,.237+j*.114,.154),Vector3(.069,.154,.068),HONEY,7,4,Basis(Z,-.85))
    pose=Transform3D.IDENTITY
    var bill:=Vector3(0.,-.179,.474)
    oval(bill+Y*.019+Z*.292,Vector3(.524,.137,.416),GINGER,12,6)
    oval(bill+Y*.064+Z*.253,Vector3(.478,.13,.393),HONEY,12,6)
    for s:float in [-1.,1.]:bulb(bill+Vector3(s*.121,.15,.49),.042,WOOD)
    jaw.oval(Vector3(0.,-.162,.258),Vector3(.461,.105,.384),GINGER,12,5)
    jaw.oval(Vector3(.0,-.094,.339),Vector3(.397,.063,.29),CHERRY,10,5)
    return bill

func _stag(ears:Tool)->Vector3:
    oval(O,Vector3(.653,.745,.567),FUR,12,8)
    for s:float in [-1.,1.]:
        var root:=Vector3(s*.335,.31,-.143)
        var tip:=Vector3(s*.894,1.219,-.313)
        var fork:=Vector3(s*.854,.764,-.226)
        rod(root,fork,.117,BRASS,9,.127)
        rod(fork,tip,.127,HONEY,8,.073)
        bulb(tip,.074,HONEY)
        for i in 2:
            var prong:=Vector3(s*(1.108-.574*i),.99+.134*i,-.275)
            rod(fork.lerp(root,.45*i),prong,.1,HONEY,8,.067)
            bulb(prong,.071,HONEY)
        oval(Vector3(s*.288,.037,.439),Vector3(.244,.31,.134),BONE,9,6)
        ears.oval(Vector3(s*.763,.219,.0),Vector3(.171,.357,.15),WOOD,8,5,Basis(Z,-s*1.066))
        ears.oval(Vector3(s*.767,.217,.098),Vector3(.094,.267,.088),PINK,8,5,Basis(Z,-s*1.066))
    _eyes(Vector3(.0,.094,.587),.261,.122,BONE)
    oval(Vector3(.0,-.309,.466),Vector3(.448,.327,.374),CREAM)
    oval(Vector3(.0,-.227,.801),Vector3(.274,.196,.153),CHERRY)
    bulb(Vector3(-.09,-.149,.913),.051,PINK)
    for i in 3:bulb(Vector3(.0,.315+i*.098,.481-i*.05),.041,BONE)
    return Y*.052

func _crab(pincer:Tool)->Vector3:
    oval(Y*-.106,Vector3(.819,.571,.584),RED,12,7)
    for s:float in [-1.,1.]:
        var stalk:=Vector3(s*.31,.556,.137)
        rod(Vector3(s*.191,.137,.083),stalk,.084,CHERRY)
        bulb(stalk,.239,WHITE)
        _button(stalk+Z*.212,.123)
        for i in 2:
            var toe:=Vector3(s*(.852-i*.142),-.333-i*.186,.0)
            rod(-Y*.21,toe,.073,CHERRY)
            rod(toe,toe+Vector3(s*.115,-.134,.0),.074,RED,7,.045)
        rod(Vector3(s*.57,-.036,.14),Vector3(s*.886,.182,.087),.101,CHERRY)
        # Each open claw has a shorter thumb.
        pincer.oval(Vector3(s*.909,.266,.1),Vector3(.199,.228,.198),GINGER)
        pincer.oval(Vector3(s*1.011,.431,.121),Vector3(.12,.26,.14),RED,8,5,Basis(Z,.46*s))
        pincer.oval(Vector3(s*.781,.434,.101),Vector3(.09,.142,.109),RED,8,5,Basis(Z,-.223*s))
    oval(Vector3(.0,-.198,.531),Vector3(.292,.169,.074),CHERRY,10,5)
    oval(Vector3(.0,-.1,.547),Vector3(.337,.152,.077),RED,10,5)
    for s:float in [-1.,1.]:_freckles(Vector3(s*.415,-.104,.501))
    return O

func _seal(ball:Tool)->Vector3:
    oval(-Y*.09,Vector3(.739,.667,.68),MINT,14,8)
    oval(Vector3(0.,-.058,.163),Vector3(.698,.674,.577),WHITE,14,8)
    _eyes(Vector3(.0,.029,.697),.305,.109)
    for s:float in [-1.,1.]:
        oval(Vector3(s*.201,-.25,.665),Vector3(.279,.189,.132),BONE,10,6)
        for k in 3:
            var hair:=Vector3(s*.3,-.191-k*.057,.759)
            rod(hair,hair+Vector3(s*.462,.105-.129*k,.011),.012,DEEP,5)
    oval(Vector3(0.,-.138,.811),Vector3(.132,.086,.071),INK)
    # A peppermint ball on the seal's forehead.
    ball.bulb(O,.433,RED)
    ball.rod(Z*-.077,Z*.077,.442,WHITE,14)
    ball.rod(Z*.323,Z*.427,.19,CHERRY,10)
    ball.star(Z*.437,.136,LIGHT)
    ball.block(Y*.046+Z*.405,Vector3(.039,.331,.074),HONEY)
    return Vector3(.0,1.015,.112)

func _coyote(jaw:Tool)->Vector3:
    oval(O,Vector3(.719,.658,.504),GINGER,12,8)
    for s:float in [-1.,1.]:
        pose=Transform3D(Basis(Z,-s*.388),Vector3(s*.463,.4,.0))
        rod(-Y*.24,Y*.762,.33,WOOD,8,.051)
        rod(-Y*.105+Z*.061,Y*.675+Z*.09,.285,GINGER,8,.065)
        rod(Y*.078+Z*.221,Y*.583+Z*.136,.141,VELVET,7,.036)
        pose=Transform3D.IDENTITY
        oval(Vector3(s*.438,-.23,.187),Vector3(.396,.216,.208),CREAM,9,6,Basis(Z,.342*s))
        oval(Vector3(s*.297,.093,.392),Vector3(.193,.237,.132),WHITE)
        oval(Vector3(s*.317,.334,.457),Vector3(.163,.048,.073),WOOD,8,5,Basis(Z,.158*s))
        rod(Vector3(s*.286,-.371,.69),Vector3(s*.272,-.493,.724),.053,WHITE,7,.012)
    _eyes(Z*.534+Y*.077,.236,.095)
    var muzzle:=Vector3(0.,-.195,.461)
    oval(muzzle+Z*.228,Vector3(.397,.206,.407),BONE,11)
    oval(muzzle+Z*.558+Y*.105,Vector3(.205,.152,.129),INK)
    jaw.oval(Vector3(.0,-.256,.152),Vector3(.361,.104,.36),CREAM)
    jaw.oval(Vector3(.0,-.199,.283),Vector3(.306,.104,.222),CHERRY)
    jaw.oval(Vector3(.0,-.201,.445),Vector3(.14,.071,.208),PINK)
    return muzzle

func _bowler(hat:Tool)->Vector3:
    oval(O,Vector3(.757,.655,.53),DEEP,12,7)
    for s:float in [-1.,1.]:
        var tip:=Vector3(s*.68,.76,-.089)
        rod(Vector3(s*.411,.228,.016),tip,.285,DEEP,7,.035)
        rod(Vector3(s*.485,.25,.135),tip+Vector3(-s*.01,-.162,.108),.134,PINK,6,.04)
        oval(Vector3(s*.283,.029,.47),Vector3(.207,.246,.128),HONEY)
        oval(Vector3(s*.239,.013,.592),Vector3(.067,.157,.047),INK)
        bulb(Vector3(s*.237,.068,.628),.038,WHITE)
        oval(Vector3(s*.158,-.271,.412),Vector3(.226,.16,.191),WHITE)
        for i in 3:
            var w:=Vector3(s*.283,-.204-.057*i,.585)
            rod(w,w+Vector3(.564*s,.083-.12*i,.0),.017,CREAM,5)
    bulb(Vector3(.0,-.168,.598),.089,PINK)
    ring(Vector3(.274,.036,.657),.278,.037,.08,BRASS,24)
    for i in 5:bulb(Vector3(.532,.0,.636).lerp(Vector3(.272,-.742,.384),i*.22),.034,HONEY)
    hat.rod(-Y*.043,Y*.034,.641,INK,16)
    hat.oval(Y*.102,Vector3(.463,.371,.43),INK,12,8)
    hat.rod(Y*.048,Y*.157,.468,RED,14)
    hat.bulb(X*.316+Z*.376+Y*.088,.098,HONEY)
    return Vector3(-.068,.512,.066)

func _aerial(rotor:Tool)->Vector3:
    block(O,Vector3(1.3,1.118,1.),STEEL)
    block(Y*.195,Vector3(1.331,.624,1.081),MINT)
    block(Z*.51+Y*.118,Vector3(1.248,.573,.121),SLATE)
    for s:float in [-1.,1.]:
        rod(s*.552*X,s*.804*X,.38,DEEP,10)
        rod(s*.8*X,s*.906*X,.289,RED,10,.227)
        rod(Vector3(s*.279,.121,.558),Vector3(s*.279,.121,.595),.184,HONEY,12)
        bulb(Vector3(s*.279,.121,.595),.129,LIGHT)
        for h:float in [-.44,.456]:bulb(Vector3(s*.536,h,.499),.054,CREAM)
    block(Vector3(.0,-.345,.513),Vector3(.721,.171,.103),INK)
    for i in 5:block(Vector3(.113*(i-2),-.345,.58),Vector3(.047,.106,.061),LIGHT)
    rod(Y*.495,Y*.918,.092,BRASS)
    rod(Y*.52,Y*.61,.189,DEEP)
    rotor.bulb(O,.19,HONEY)
    for s:float in [-1.,1.]:
        rotor.oval(X*s*.384,Vector3(.437,.089,.184),RED,9,5,Basis(X,1.13*s))
        rotor.bulb(X*s*.744,.103,LIGHT)
    return Y*.926
