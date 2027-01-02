## Buttercup. The last few stalls on the lane to the reception.
extends "res://play/workshop.gd"
const SPANS:={
    "Rose nursery":Vector2(9.75,3.604),
    "Flower stall":Vector2(5.863,3.24),
    "Rose garden":Vector2(9.26,4.6),
    "Kitchen garden":Vector2(7.637,5.817)
}
const SPRUCE:=Color("235956")
const MILK:=Color("ffe6b4")
const DOGWOOD:=Color("ec6864")
const PURPLE:=Color("573153")
var wings:Array[Dictionary]=[]
var flutter:=.0
var heard:=false
var lift:Dictionary
var grower:Actor
var bill:Node3D
var portrait:Node3D
var brush:Node3D
var painter:Actor
var pets:Array[Node3D]=[]
var hide_at:=-4.

func dress() -> void:
    dye=Color("859751")
    match site.title:
        "Rose nursery":nursery()
        "Flower stall":bouquets()
        "Rose garden":terrace()
        "Kitchen garden":allotment()
    path({"Rose nursery":-2.528,"Kitchen garden":-1.557,"Rose garden":-2.237,"Flower stall":4.666}[site.title],1.776,site.title=="Rose nursery")

func nursery() -> void:
    put(770,-8.654,-.344,1.27)
    put(770,8.526,-.576,1.224)
    put(760,-5.552,-1.387,.977)
    put(760,5.314,-1.992,1.122)
    put(771,-.702,-1.669,1.051,-.191)
    put(765,-6.557,1.342)
    put(765,6.841,1.173)
    put(787,-1.206,2.215,.931)
    put(787,4.199,2.22)
    lift=put(928,1.553,.684,.881)
    lift.attached=true
    # The crank clears the hedge. The gardener stands on a stool.
    var seat:=Vector3(3.43,.0,.67)
    bench(seat.x,seat.z,1.114,1.088,.752,SPRUCE)
    grower=helper(1086,seat.x,seat.z,-PI*.5,"hold",.766,1.239)
    staff[-1].call=""
    var p:=Tin.new()
    p.oval(O,Vector3(.117,.139,.103),Tin.HONEY)
    p.oval(Y*.122+Z*.031,Vector3(.125,.12,.109),Tin.HONEY)
    for side:float in [-1.,1.]:
        p.bulb(Vector3(side*.055,.135,.133),.025,Tin.INK)
    p.oval(Z*.138+Y*.083,Vector3(.088,.031,.077),Tin.RED)
    bill=p.fit(lot,"Duckling")
    # A row of stepping stones up to the arch.
    for i in 5:
        var at:=Vector3(-2.379+.352*i,.02,2.541-i*.917)
        g.oval(at,Vector3(.862,.055,.485),Color("b89e77"),8,4,Basis(Y,.45))
    for i in 2:
        var p0:=Vector3(-4.111+i*1.497,1.937,.497+sin(i))
        butterfly(p0,Tin.WHITE if i else Tin.HONEY,2.6*i,1.41)

func bouquets() -> void:
    dye=Color("b39268")
    put(760,-2.394,-1.935,1.127)
    put(760,2.392,-1.935,1.127)
    put(934,-3.387,.252,1.103,.0,.216)
    put(934,3.328,.219,1.157,.0,-.233)
    put(930,.439,1.792,1.029,.0,-1.292)
    grower=helper(1077,-1.123,1.114,.538,"carry",.0,1.116)
    staff[-1].call="cheer"
    for side:float in [-1.,1.]:
        var p:=Vector3(side*3.197,.0,-.676)
        g.rod(p,p+Y*4.56,.076,PUTTY)
        g.bulb(p+Y*4.622,.145,Tin.HONEY)
        var top:=p+Y*4.527
        for i in 12:
            var turn:=i*PI/6.
            var radial:=Basis(Y,turn)*Z
            var next:=Basis(Y,turn+PI/6.)*Z
            var a:=top+radial*2.374-Y*.878
            var b:=top+next*2.374-Y*.878
            var col:Color=(Tin.CHERRY if side<.0 else SPRUCE) if i%2 else MILK
            g.panel(top,a,b,top,col)
            g.panel(top,b,a,top,col.darkened(.149))
            g.rod(a,b,.043,MILK)
            g.rod(top,a,.049,MILK,6)
            # The valance dips to a point half-way along each rib.
            var dip:=(a+b)*.5-Y*.338
            g.panel(a,b,b-Y*.133,dip,col)
            g.panel(a,dip,b-Y*.133,b,col)
            g.panel(a-Y*.133,a,dip,dip,col)
            g.panel(a,dip,dip,a-Y*.133,col)
            g.rod(a-Y*.133,dip,.018,MILK,5)
            g.rod(dip,b-Y*.133,.018,MILK,5)
        for i in 3:
            var p0:=Vector3(side*(3.757-i*.502),.0,2.092-.241*i)
            var c:Color=[Tin.CHERRY,Tin.WHITE,DOGWOOD][i]
            g.rod(p0,p0+Y*.44,.131,SPRUCE,8,.258)
            for j in 3:
                var b:=p0+Vector3(.18*(j-1.),.71+.182*sin(j*4.+side*i),.092*cos(i+j))
                g.rod(p0+Y*.395,b,.022,IVY,5)
                bloom(b,.175,c,i*.736+j)
    for i in 4:
        butterfly(Vector3((i-1.5)*.826,2.741,1.127),[Tin.HONEY,Tin.WHITE,Tin.SEA,Tin.HONEY][i],i*2.163,1.16+.192*i)

func butterfly(at:Vector3,col:Color,phase:float,size:float) -> void:
    var mount:=Node3D.new()
    lot.add_child(mount)
    var wings0:={"body":mount,"home":at,"phase":phase,"size":size,"flaps":[]}
    var body:=Tin.new()
    body.oval(O,Vector3(.036,.112,.044),PURPLE,7,4)
    for side:float in [-1.,1.]:
        var shape:=Tin.new()
        body.rod(Y*.076,Vector3(side*.064,.183,.043),.011,PURPLE,5,.004)
        var rot:=Basis(Z,-.661*side)
        shape.oval(Vector3(.12*side,.062,.0),Vector3(.114,.197,.032),PURPLE,9,5,rot)
        shape.oval(Vector3(.112*side,.057,.0),Vector3(.102,.153,.034),col,9,5,rot)
        shape.oval(Vector3(.086*side,-.095,.0),Vector3(.096,.082,.034),col.darkened(.172),8,5)
        shape.oval(Vector3(.151*side,.099,.0),Vector3(.043,.041,.04),Tin.WHITE,7,4)
        wings0.flaps.append(shape.fit(mount,"Wing"))
    body.fit(mount,"Thorax")
    wings.append(wings0)
    town._cull(mount,54.)

func _flutter(t:float,hail:bool) -> void:
    if hail and not heard:flutter=t
    var surge:=clampf((t-flutter)/1.767,.0,1.) if flutter>0. else 1.
    var flock:=4.*surge*(1.-surge)
    for moth in wings:
        var u:float=t*1.809+moth.phase
        var line:=Vector3(.912*cos(u),.614*sin(2.*u)+.096*cos(9.*u),.434*cos(u*1.79))
        line+=flock*Vector3(2.019*sin(moth.phase),1.948+.853*cos(moth.phase),1.29)
        var p:Node3D=moth.body
        p.position=moth.home+line
        p.basis=Basis(Y,.71*sin(u))*Basis(Z,.602*sin(u*1.487))*Basis.from_scale(Vector3.ONE*moth.size)
        var angle:=.182+1.007*cos(t*19.1+u+flock*4.2)
        moth.flaps[0].rotation.y=angle
        moth.flaps[1].rotation.y=-angle

func terrace() -> void:
    var wall:=Color("c77f50")
    house(-5.308,-.674,6.67,3.271,7.808,wall,MILK)
    for side:float in [-1.,1.]:
        window(Vector3(-5.311+side*1.697,5.587,-.615),1.543,2.15,MILK,town.job.night,true)
    g.block(Vector3(-5.294,7.99,-2.268),Vector3(6.798,.454,3.634),TILE)
    g.block(Vector3(-5.294,8.314,-2.268),Vector3(6.418,.264,3.24),Tin.CHERRY)
    door(Vector3(-6.714,.0,-.638),1.407,2.714,SPRUCE,town.job.night)
    window(Vector3(-3.879,1.891,-.62),1.785,1.424,MILK)
    anchor(615,Vector3(-5.211,3.946,-.618))
    anchor(624,Vector3(-3.863,1.071,-.618),.906)
    put(770,-8.235,1.091,.874)
    put(772,-.763,-2.071,1.27)
    put(623,-.767,-2.198,1.316)
    put(771,3.38,-2.488,.942)
    put(928,6.942,-.973,1.12)
    put(787,5.988,2.027,1.313)
    put(931,4.119,2.275,.967)
    helper(1091,-5.624,.754,.067,"sway",3.981)
    # Wet canvas on the lawn. The painter adds the final wheel as the
    # driver goes past. A toot gets a heart in the empty corner.
    var p:=Vector3(-.713,.0,2.81)
    for s:float in [-1.,1.]:
        g.rod(p+X*.962*s,p+Y*3.19,.091,BARK)
    g.rod(p-Z*.742,p+Y*2.48,.071,REED)
    g.block(p+Y*1.871+Z*.103,Vector3(2.14,1.858,.102),MILK)
    g.block(p+Y*.94+Z*.062,Vector3(2.471,.154,.431),BARK)
    g.block(p+Y*2.591+Z*.193,Vector3(.227,.658,.107),REED)
    var car:=p+Z*.187+Y*1.654
    g.block(car,Vector3(1.676,.417,.038),Tin.BLUE)
    g.block(car+X*.316+Y*.423,Vector3(.624,.561,.04),Tin.BLUE)
    g.block(car+Vector3(.433,.413,.016),Vector3(.347,.364,.033),MILK)
    g.block(car+Vector3(.791,-.041,.012),Vector3(.122,.177,.041),Tin.HONEY)
    for s:float in [-1.,1.]:
        var tire:=car+Vector3(.494*s,-.254,.038)
        g.rod(tire,tire+Z*.024,.218,Tin.INK,12)
        g.rod(tire+Z*.024,tire+Z*.051,.085,Tin.WHITE,8)
    var plaque:=Tin.new()
    plaque.heart(O,.321,Tin.CHERRY)
    portrait=plaque.fit(lot,"Signature",car+Vector3(-.457,.624,.037))
    var stick:=Tin.new()
    stick.rod(O,Z*.533,.038,Tin.HONEY)
    stick.rod(Z*.486,Z*.63,.06,Tin.PINE,7,.009)
    brush=stick.fit(lot,"Brush")
    painter=helper(1082,.984,3.492,-1.824,"hold",.0,1.23)
    staff[-1].call=""
    planter(Vector3(-5.714,.0,3.796),3.994,DOGWOOD)

func allotment() -> void:
    var wall:=Color("f4b853")
    house(-1.559,-2.759,7.268,2.871,5.325,wall,Tin.CREAM)
    for side:float in [-1.,1.]:
        window(Vector3(-1.559+side*2.42,1.86,-2.684),1.187,1.758,SPRUCE,town.job.night)
    door(Vector3(-1.550,.31,-2.706),1.44,2.364,Tin.RED)
    anchor(617,Vector3(-1.559,.0,-2.662),1.076)
    put(602,-1.561,-4.131,1.114,5.32)
    put(957,-2.811,3.86,1.101)
    put(954,-5.894,2.265,.982)
    put(958,1.193,3.472,1.19)
    put(785,-5.492,4.323,1.92)
    put(798,5.911,2.679,1.023)
    helper(1085,-.491,.491,.173,"lookout",.369)
    # The rabbits dart out in a wave. The horn sends all three home.
    var pen:=Vector3(5.169,.0,-2.931)
    house(pen.x,pen.z+1.157,3.391,2.461,2.158,SPRUCE,MILK)
    g.block(pen+Y*2.18,Vector3(3.662,.3,2.67),TILE)
    for i in 3:
        var at:=pen+Vector3((i-1.)*.978,.621,1.18)
        g.block(at,Vector3(.713,.955,.094),BARK)
        g.oval(at+Y*.44,Vector3(.36,.317,.045),BARK)
        g.oval(at+Vector3(.097,.137,.073),Vector3(.277,.183,.147),Tin.HONEY)
        g.oval(at+Y*.18+Z*.144,Vector3(.141,.183,.12),TILE)
        g.oval(at+Vector3(-.069,.259,.161),Vector3(.094,.142,.033),LIME,6,4,Basis(Z,.516))
        g.block(at-Y*.46+Z*.097,Vector3(.812,.093,.386),REED)
        var rabbit:=animal(1030,at-Y*.389+Z*.311,.16*(i-1.),1.397)
        pets.append(rabbit)
    # Make the gaps between the veg beds look walked on.
    for i in 7:
        var stone:=Vector3(-1.396+1.204*sin((i-2)*.552),.013,1.268+i*.623)
        g.oval(stone,Vector3(.587,.056,.46),Color("cbb086"),7,4,Basis(Y,.37*i))

func move(t:float,hail:bool,_view:Vector3) -> void:
    if not wings.is_empty():_flutter(t,hail)
    if lift and lift.has("node"):
        var value:=.092+1.061*smoothstep(-.881,.471,sin(t*1.793))
        Motion.pose(lift.node,town.db.assets[928],"Bucket",value)
        var up:=.881
        var center:=Vector3(lift.x,.011,lift.z)
        var handle:=center+up*(Vector3(1.552,2.529,.0)+Basis(X,-value/.159)*Vector3(.0,-.31,.0))
        grower.reach("_R",grower.transform.affine_inverse()*handle)
        grower.turn=Vector2(.138,.204-.259*value)
        bill.position=center+Vector3(.0,.893+value+.063*sin(7.156*t),.184)*up
        bill.rotation.y=cos(t*4.6)*.88
    if portrait:
        var on:=smoothstep(.24,.62,sin(t*1.42)+.3)
        portrait.scale=Vector3.ONE*maxf(.012,on if not hail else 1.481)
        var target:=Vector3(-.217+.154*sin(7.1*t),1.451+.137*cos(7.1*t)+.394*on,3.043)
        var hand:=Vector3(.61+.087*sin(7.1*t),1.29+.083*cos(7.1*t)+.223*on,3.394)
        brush.position=hand
        var reach:=target-hand
        brush.basis=Basis(Quaternion(Z,reach.normalized())).scaled_local(Vector3(1.,1.,reach.length()/.628))
        painter.reach("_L",painter.transform.affine_inverse()*hand)
        painter.turn=Vector2(.148,.141-on*.416)
    if not pets.is_empty():
        if hail and not heard:hide_at=t
        for i in pets.size():
            var q:=fposmod(t*.382+.25*i,1.)
            var peek:=smoothstep(.107,.24,q)*(1.-smoothstep(.596,.73,q))
            peek*=smoothstep(.421,.657,t-hide_at-i*.09) if hide_at<t else 1.
            var body:Node3D=pets[i]
            body.position.z=-2.281+1.556*peek
            body.position.y=.261*(1.-peek)+.452*sin(PI*peek)
            Motion.pose(body,town.db.assets[1030],"Head",26.*sin(t*4.631+i))
            town.wildlife.blink(body,maxf(.0,1.-absf(q-.417)*38.))
    heard=hail
