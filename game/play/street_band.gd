## Riverton's brass section rehearse on the night shift. The tuba
## drops out of sight between phrases to let the kettle take a solo.
extends "res://play/workshop.gd"
const SPANS:={"Street repairs":Vector2(9.191,4.888)}
const COPPER:=Color("c56739")
const BRASS:=Color("ffb72c")
const PALE:=Color("ffeaad")
const GREEN:=Color("1e6f69")
const NIGHT:=Color("382b43")
const TAR:=Color("423e4d")
const PLUM:=Color("a72a39")
const LIGHT:=Color(.998,.571,.167,.18)
const HOLE:=Vector3(-.912,.063,1.027)
const KETTLE:=Vector3(5.764,.018,-1.216)
const AIR:=Vector3(5.573,2.674,-1.449)
var lid:Dictionary
var pan:Dictionary
var trailer:Dictionary
var drain:Dictionary
var pipes:Node3D
var solo:Actor
var leader:Actor
var snare:Actor
var arm:Node3D
var mallet:Array[Node3D]=[]
var lights:Array[Node3D]=[]
var puff:MultiMesh
var gleam:Node3D
var cheer:=-9.
var parade:Node3D

func dress()->void:
    dye=Color("7e756f")
    path(-2.968,1.498)
    # A second strip of setts follows the closed lane.
    for i in 14:
        var at:=Vector3(-8.522+i*1.316,.023,-.695)
        g.block(at,Vector3(1.287,.047,6.473),TAR.lightened(.025*(i%4)))
        if i%2:g.block(at+Z*2.461+Y*.031,Vector3(.841,.043,.133),PAPER)
        g.block(at-Z*3.276+Y*.018,Vector3(1.298,.234,.507),IRON)
    trailer=put(1267,-6.732,-1.696,1.143,.037,.126)
    trailer.driven=true
    pan=anchor(1268,KETTLE,1.164,-.169)
    pan.driven=true
    # Put the lip of the sleeve level with the paving, not its base.
    lid=put(1266,HOLE.x,HOLE.z,1.421,HOLE.y-.752*1.421)
    lid.driven=true
    var hole:=HOLE+Y*.031
    g.rod(hole-Y*.139,hole,.949,NIGHT,21)
    put(722,-6.478,1.734,1.013,.02,.089)
    put(1448,6.064,2.432,1.152,.0,.326)
    drain=put(897,2.468,2.699,1.252,-.361,-.076)
    drain.attached=true
    # The city train office and its lit double clock.
    extra(905,1.872,-3.473,.892,.02,.138)
    extra(906,-3.488,-3.186,.974,.049,.126)
    for j in 9:
        var x:=-5.261+1.148*j
        var p:=Vector3(x,3.809+.026*pow(j-4,2),-2.836)
        var q:=Vector3(x+1.148,3.809+.026*pow(j-3,2),-2.836)
        if j==0 or j==8:
            g.rod(p,p-Y*p.y,.127,GREEN)
            g.bulb(p,.163,BRASS)
        if j==8:break
        g.rod(p,q,.037,NIGHT,6)
        var at:=p.lerp(q,.5)
        g.rod(at,at-Y*.193,.076,NIGHT)
        g.bulb(at-Y*.27,.147,BRASS)
        var dot:=Tin.new()
        dot.bulb(O,.153,LIGHT)
        lights.append(dot.fit(lot,"Filament",at-Y*.281))
    for k in 3:
        _cone(Vector3(7.363+.68*k,.0,3.612-.85*k))
        _cone(Vector3(-8.327+1.182*k,.0,3.185+.193*sin(5.233*k)))
    _cone(Vector3(-3.831,.0,2.912))
    _cone(Vector3(.747,.0,2.954))
    var cloud:=Tin.new()
    cloud.oval(O,Vector3(.951,1.121,.851),Color("c6bcba"),8,5)
    puff=_many(cloud,"Steam",11)
    _tuba()
    _beat()

func _cone(p:Vector3)->void:
    g.block(p+Y*.058,Vector3(.642,.106,.622),NIGHT)
    g.rod(p+Y*.084,p+Y*.919,.231,COPPER,8,.069)
    g.rod(p+Y*.429,p+Y*.642,.177,PALE,8,.139)

func _tuba()->void:
    solo=helper(1109,HOLE.x,HOLE.z,-.127,"hold",-1.833,1.243)
    staff[-1].call=""
    solo.reach("_L",Vector3(-.344,.936,.427))
    solo.reach("_R",Vector3(.213,1.076,.469))
    var d:=Tin.new()
    var tube:=[Vector3(.0,1.242,.122),Vector3(.0,1.224,.381),
        Vector3(-.418,1.117,.438),Vector3(-.536,.858,.432),Vector3(-.451,.653,.421),
        Vector3(-.241,.598,.406),Vector3(.198,.598,.389),Vector3(.437,.641,.398),
        Vector3(.601,.933,.427),Vector3(.583,1.467,.373)]
    for k in tube.size()-1:
        var r:=.043+.009*k
        d.rod(tube[k],tube[k+1],r,BRASS,8,r+.011)
        d.bulb(tube[k+1],r+.011,BRASS)
    for k in 3:
        var valve:=Vector3(.177*k-.166,.697,.442)
        d.rod(valve,valve+Y*.309,.063,COPPER)
        d.rod(valve+Y*.307,valve+Y*.379,.029,IRON)
        d.rod(valve+Y*.379,valve+Y*.427,.057,PALE)
    var stem:=Vector3(.583,1.469,.373)
    var tip:=Vector3(.868,1.992,.839)
    var axis:=(tip-stem).normalized()
    var neck:=stem.lerp(tip,.527)
    d.rod(stem,neck,.134,BRASS,10,.247)
    d.rod(neck,tip,.247,BRASS,15,.563)
    d.rod(tip-axis*.045,tip+axis*.037,.585,PALE,15)
    d.rod(tip+axis*.039,tip+axis*.053,.499,COPPER,15)
    d.rod(tip+axis*.056,tip+axis*.071,.292,NIGHT,15)
    pipes=d.fit(lot,"Brass")
    var light:=Tin.new()
    light.star(O,.313,Tin.LIGHT,4,.051)
    gleam=light.fit(pipes,"Polish",tip+X*.451)

func _beat()->void:
    snare=helper(1101,2.361,.226,-.257,"hold",.065,1.121)
    staff[-1].call=""
    for k in 2:
        var s:=1. if k else -1.
        var at:=snare.transform*Vector3(s*.342,.0,.778)
        g.rod(at-Y*.061,at+Y*.737,.347,PLUM if k else GREEN,11)
        for h0:float in [.103,.527,.729]:
            g.rod(at+Y*h0,at+Y*(h0+.061),.377,NIGHT,11)
        g.rod(at+Y*.781,at+Y*.797,.332,PALE,11)
        var d:=Tin.new()
        d.rod(-Z*.064,Z*.471,.036,REED)
        d.bulb(Z*.489,.081,BRASS)
        mallet.append(d.fit(lot,"Stick"))
    leader=helper(1093,-3.523,.794,.95,"flag",.056,1.271)
    staff[-1].call=""
    var d:=Tin.new()
    d.rod(-Y*.104,Y*.177,.053,NIGHT)
    d.rod(Y*.148,Y*.848,.043,PALE,6,.016)
    d.bulb(Y*.904,.076,BRASS)
    arm=d.fit(lot,"Baton")
    parade=animal(1060,Vector3(-3.581,3.113,-3.141),.446,1.644)

func move(t:float,hail:bool,_view:Vector3)->void:
    if hail:cheer=t
    var extra_beat:=1.-smoothstep(.219,1.116,t-cheer)
    var phrase:=fposmod(t,5.738)
    var open:=smoothstep(.0,.58,phrase)*(1.-smoothstep(5.046,5.719,phrase))
    var stand:=smoothstep(.515,1.226,phrase)*(1.-smoothstep(4.15,5.001,phrase))
    var step:=TAU*8./5.738*t
    var strike:=.5+.5*sin(step)
    if lid.has("node"):Motion.pose(lid.node,town.db.assets[1266],"Cover",lerpf(23.,-64.,open))
    if pan.has("node"):
        Motion.pose(pan.node,town.db.assets[1268],"Lid",4.+strike*(75.-48.*stand))
        Motion.pose(pan.node,town.db.assets[1268],"Valve",-97.-41.*sin(step*.239))
    if trailer.has("node"):Motion.pose(trailer.node,town.db.assets[1267],"Sign",31.*sin(step*.25))
    if drain.has("node"):Motion.pose(drain.node,town.db.assets[897],"Grate",-18.*strike)
    solo.visible=solo.visible and stand>.088
    solo.position.y=-2.288+stand*(1.771+.071*strike)
    solo.rotation.y=.321*cos(step*.278)-.267
    pipes.visible=solo.visible and stand>.155
    pipes.transform=solo.transform*Transform3D(Basis(Z,.05*sin(step)),Y*(.046*strike))
    var glint:=.21+.77*pow(strike,4.)+.338*extra_beat
    gleam.scale=Vector3.ONE*glint
    gleam.rotation.z=step*.928
    for k in 2:
        var f:=1.-strike if k else strike
        var here:=Vector3(.342 if k else -.342,.834+.061*f,.357)
        var axes:=Basis(X,.149-.914*f)
        snare.reach("_R" if k else "_L",here)
        mallet[k].visible=snare.visible
        mallet[k].transform=snare.transform*Transform3D(axes,here)
    var lead:=Vector3(.346,.954+.489*strike,.352)
    leader.reach("_R",lead)
    arm.visible=leader.visible
    arm.transform=leader.transform*Transform3D(Basis(X,1.186-1.223*strike),lead)
    leader.mood="Grin"
    for k in lights.size():
        lights[k].visible=extra_beat>.056 or posmod(k-floori(step/PI),4)<2
    town.wildlife.cycle(parade,fposmod(.812*t,1.))
    parade.position.y=3.013+.242*pow(strike,3.)
    for k in puff.instance_count:
        var u:=fposmod(t*.682+.168*k,1.)
        var r:float=(.196+u*.253)*(1.-.34*stand)*sin(u*PI)
        var p:=AIR+Vector3(.55*u+.311*sin(6.113*u+k),2.217*u,.286*cos(k*4.411))
        puff.set_instance_transform(k,Transform3D(Basis(Y,u*4.911).scaled(Vector3.ONE*r),p))
