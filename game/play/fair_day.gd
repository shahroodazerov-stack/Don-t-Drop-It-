## Buttercup runs a silent picture show on the morning of each wedding.
## Two swallows try to kiss behind the usher's back. The band is outside.
extends "res://play/workshop.gd"
const SPANS:={
    "Wedding morning":Vector2(8.12,5.72),
    "Village fete":Vector2(7.27,6.416),
    "Garden party":Vector2(5.75,3.506)
}
const MAROON:=Color("772837")
var birds:Array[Node3D]=[]
var spark:MeshInstance3D
var marshal:Actor
var drum:Dictionary
var dancers:Array[Actor]=[]
var kite:Dictionary
var thread:Node3D
var booth:Dictionary
var fruit:Array[Node3D]=[]

func dress() -> void:
    match site.title:
        "Wedding morning":picture_house()
        "Village fete":fete()
        "Garden party":jugglers()
    path(-3.821 if site.title=="Wedding morning" else .0,1.41 if spark else 2.546)

func picture_house() -> void:
    dye=Color("b48a63")
    var c:=Vector3(-3.84,.0,-2.193)
    house(c.x,c.z,7.04,2.998,5.31,MAROON,Tin.CREAM)
    anchor(613,c+Y*4.61)
    g.block(c+Vector3(.0,.36,1.),Vector3(6.91,.68,2.1),MAROON.darkened(.28))
    for i in 3:
        var p:=c+Vector3(.0,.124+i*.18,2.08-i*.03)
        g.block(p,Vector3(6.94,.043,.092),Tin.HONEY)
    var gold:=Color(1.,.752,.319,.504)
    g.block(c+Y*2.301+Z*.147,Vector3(5.808,3.14,.19),BARK)
    g.block(c+Y*2.298+Z*.27,Vector3(5.589,2.975,.089),gold)
    for side:float in [-1.,1.]:
        for i in 4:
            var p:=c+Vector3((3.244-i*.179)*side,2.39,.361+.093*(i%2))
            var col:=Tin.RED if i%2 else Tin.CHERRY
            g.oval(p,Vector3(.246,2.145,.226),col,8,6,Basis(Z,side*(.194-.011*i)))
            g.oval(p+Y*.821,Vector3(.271,1.203,.22),col,8,6,Basis(Z,.99*side))
        g.oval(c+Vector3(side*2.94,2.,.664),Vector3(.473,.165,.151),Tin.HONEY)
        birds.append(swallow(side))
    var line:=Tin.new()
    line.heart(O,.416,Tin.RED)
    spark=line.fit(lot,"Coda",c+Vector3(.0,3.08,1.))
    for row in 3:
        var z:=1.226+row*1.626
        for side:float in [-1.,1.]:
            if row==0 and side<0:put(1010,c.x-1.61,z,1.,.0,PI)
            else:extra(1010,c.x+side*1.61,z,1.,.0,PI)
    for patron in [[1090,-2.667,1.173],[1087,-1.256,2.761],[1072,.561,2.761],[1094,1.962,2.761]]:
        seated(patron[0],Vector3(c.x+patron[1],.493,patron[2]),PI,.903)
    put(1500,3.794,-2.905)
    put(1467,3.799,1.681,.967)
    helper(1078,6.506,4.28,-2.456,"lookout")
    helper(1079,4.647,-.204,.105,"worry")
    marshal=helper(1083,-.075,2.16,.0,"gasp")
    staff[-1].call="clap"
    planter(Vector3(1.704,.0,4.592),2.6,Tin.PINK)

func swallow(side:float) -> Node3D:
    var cut:=Tin.new()
    var dark:=Color("38243d")
    cut.oval(O,Vector3(.494,.313,.067),dark,12,5,Basis(Z,-.28*side))
    cut.oval(Vector3(-.338*side,.234,.0),Vector3(.318,.308,.068),dark)
    cut.oval(Vector3(-.419*side,.268,.083),Vector3(.076,.077,.035),PAPER)
    cut.oval(Vector3(-.438*side,.265,.119),Vector3(.046,.049,.019),dark)
    cut.cut(PackedVector2Array([Vector2(-.85*side,.108),Vector2(-.555*side,.239),
        Vector2(-.548*side,.05)]),Z*.01,1.,.06,dark,dark)
    cut.cut(PackedVector2Array([Vector2(.23*side,.089),Vector2(.975*side,-.097),
        Vector2(.701*side,-.253),Vector2(.863*side,-.534),Vector2(.176*side,-.207)]),O,1.,.061,dark,dark)
    cut.oval(Vector3(.189*side,.298,.086),Vector3(.5,.19,.046),dark,8,5,Basis(Z,.799*side))
    cut.oval(Vector3(.14*side,.162,.154),Vector3(.254,.112,.025),Tin.BLUE if side<0. else Tin.CHERRY,8,4,Basis(Z,.51*side))
    cut.rod(-Y*.213,-Y*1.981,.046,dark)
    return cut.fit(lot,"Puppet")

func fete() -> void:
    dye=Color("7fa175")
    put(929,.0,-2.676,.98)
    drum=put(1016,.0,-.819,.805,.698,PI)
    drum.attached=true
    marshal=helper(1110,.0,-1.823,.0,"clap",.685,1.103)
    staff[-1].call="cheer"
    put(1015,4.057,-1.837,.87,.0,-.319)
    extra(1015,-4.074,-1.807,.87,.0,.381)
    booth=put(1013,-5.456,1.668,.96,.0,.411)
    booth.attached=true
    put(1012,.0,2.939,.89)
    dancers.append(helper(1113,-.94,2.65,.94,"sway",.246))
    dancers.append(helper(1102,.94,2.81,-.94,"disco",.246))
    staff[-2].call="floss"
    staff[-1].call="floss"
    kite=put(1017,4.58,1.48,1.,4.73)
    kite.attached=true
    var twine:=Tin.new()
    twine.rod(O,Y,.024,Tin.CREAM,5)
    thread=twine.fit(lot,"Bridle",Vector3(4.02,1.208,3.501))
    var pilot:=helper(1104,4.192,3.817,-2.75,"hold")
    pilot.reach("_R",pilot.transform.affine_inverse()*thread.position)
    staff[-1].call=""
    var sitter:=Vector3(-5.456,.627,1.668)+Basis(Y,.411)*Vector3(-.592,.0,-.037)
    seated(1089,sitter,PI*.5+.411,.831)
    planter(Vector3(-4.688,.0,4.608),2.987,Tin.RED)
    planter(Vector3(5.569,.0,-.609),2.052,Tin.HONEY)

func jugglers() -> void:
    dye=Color("a1ac5f")
    put(1011,.0,-2.357,1.)
    put(933,-3.052,.037,1.084,.0,.261)
    put(937,3.124,-.394,1.078,.0,-.073)
    put(1014,-1.338,-1.459,.789)
    helper(1080,-4.142,1.784,.828,"clap")
    marshal=helper(1111,.0,1.628,.0,"hold",.0,1.173)
    staff[-1].call=""
    helper(1081,1.897,1.41,-.891,"laugh")
    for i in 3:
        var p:=Tin.new()
        p.oval(O,Vector3(.226,.233,.225),[Tin.RED,Tin.HONEY,Tin.SEA][i],10,6)
        p.ring(O,.231,.218,.063,Tin.CREAM,12)
        p.star(Z*.223,.119,Tin.WHITE,5,.018)
        fruit.append(p.fit(lot,"Ball"))
    planter(Vector3(3.971,.0,2.559),2.703,Tin.HONEY)
    bench(-.26,-.803,2.016,.744,.867)
    for i in 5:
        g.rod(Vector3(.37-.297*i,.875,-.789),Vector3(.37-.297*i,1.13,-.789),.078,Tin.CREAM,7,.12)

func move(t:float,hail:bool,_view:Vector3) -> void:
    if spark:
        var kiss:=smoothstep(.01,.72,sin(t*1.74))
        spark.scale=Vector3.ONE*(.05+kiss*(.99+.13*cos(t*13.)))
        for i in 2:
            var side:float=2.*i-1.
            var p:Node3D=birds[i]
            p.position=Vector3(-3.84+side*(1.44-kiss*.595),2.083+.074*cos(6.*t)-.09*kiss,-1.484)
            p.rotation.z=side*(.172*sin(t*5.2)*(1.-kiss)-.045)
        marshal.rotation.y=-.613-1.142*smoothstep(-.887,.829,cos(t*1.74)) if not hail else .0
    if kite and kite.has("node"):
        var swing:=t*3.561
        for i in 2:
            var side:float=2.*i-1.
            var strike:=pow(maxf(.0,sin(swing*2.)*side),1.6)
            Motion.pose(drum.node,town.db.assets[1016],"MalletL" if i else "MalletR",12.-32.*strike)
            var step:=t*1.842
            var body:Actor=dancers[i]
            body.rotation.y=atan2(-cos(step)*side,sin(step)*side)+.424*sin(step*2.01)
            body.position=Vector3(.923*side*cos(step),.266+(absf(sin(swing))*.317 if hail else .037*absf(sin(swing))),2.632-.923*side*sin(step))
        var end:=Vector3(5.217+.762*sin(t*1.602),6.691+.879*cos(t*1.921),.07-.598*sin(t))
        var aim:=Basis(Y,-.286)*Basis(Z,.235*sin(t*3.))
        town.street.place_kite(kite.node,lot.transform*end,site.frame*aim)
        town.street.curtain(booth.node,smoothstep(-.418,.4,cos(t*1.73)))
        var d:=end-thread.position
        thread.basis=Basis(Quaternion(Y,d.normalized())).scaled_local(Vector3(1.,d.length(),1.))
    if not fruit.is_empty():
        # Each ball is in flight for 2.5 beats, the last half-beat is a
        # scoop across the juggler's palm. Hands meet on alternating beats.
        var beat:=t*2.841
        var height:float=2.523+.876*maxf(.0,sin(beat*.467))
        for i in 3:
            var lap:=fposmod(beat+i*2.,6.)
            var side:=1. if lap<3. else -1.
            var u:=fposmod(lap,3.)
            var a:=minf(1.,u/2.5)
            var b:=maxf(.0,2.*u-5.)
            var x:=side*(lerpf(-.352,.671,a)-.319*b)
            var p:Node3D=fruit[i]
            p.position=Vector3(x,1.609+4.*height*a*(1.-a)-.214*sin(b*PI),2.137)
            p.rotation.z=side*u*3.47
        for sign0:float in [-1.,1.]:
            var v:=fposmod(beat-(.5 if sign0>.0 else 1.5),2.)
            var grip:=Vector3(.671,1.394,2.137)
            if v<.5:
                grip.x-=.638*v
                grip.y-=.214*sin(v*TAU)
            else:
                grip.x-=.319*(1.-smoothstep(.5,2.,v))
                grip.y+=.188*sin((v-.5)*PI/1.5)
            grip.x*=sign0
            marshal.reach("_L" if sign0<.0 else "_R",marshal.transform.affine_inverse()*grip)
