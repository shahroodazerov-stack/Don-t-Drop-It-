## In a wicker ring behind the brow, what looks like a museum egg.
## Everything rides on the actual display, right from the stockroom.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const JADE:=Color("1ba47c")
const CELERY:=Color("9ccc68")
const BELLY:=Color("ffe1a0")
const BLOOM:=Color("fc6953")
const LAKE:=Color("188578")
const MILK:=Color("fff4dc")
const YOLK:=Color("ffaf28")
const BLUE:=Color("83c8b0")
const WIDTH:=.473
const HEIGHT:=.575
var egg:Node3D
var hat:Node3D
var body:Node3D
var skull:Node3D
var jaw:Node3D
var hands:Array[Node3D]=[]
var eyes:Array[Node3D]=[]

func lay(item:Node3D)->void:
    name="SmallFry"
    item.add_child(self)
    position=Vector3(.0,2.607,-.922)
    var d:=Tin.new()
    for band in 4:
        var rad:=.556-.037*band
        var paint:Color=[Tin.WOOD,Tin.BRASS,Tin.HONEY,Tin.BRASS][band]
        var ring:=Y*(band*.057+.023)
        for i in 18:
            var a:=TAU*float(i)/18.
            var from:=Vector3(cos(a),.087*cos(5.*a),sin(a))
            var b:=a+TAU/18.
            var to:=Vector3(cos(b),.087*cos(5.*b),sin(b))
            d.rod(ring+from*rad,ring+to*rad,.054,paint,5)
    for i in 12:
        var a:=i*PI/6.
        var at:=Vector3(sin(a),.0,cos(a))
        d.rod(at*.573,at*.471+Y*.229,.04,Tin.WOOD,6)
    d.fit(self,"Wicker")
    egg=Node3D.new()
    add_child(egg)
    egg.position=Y*.457
    _porcelain(false)
    _porcelain(true)
    _kit()
    body.hide()

func _porcelain(top:bool)->void:
    # The teeth on the two rims share the same coordinates.
    var d:=Tin.new()
    var sense:=1. if top else -1.
    for n in 16:
        var a:=sense*PI*n/8.
        var b:=a+sense*PI/8.
        var from:=Vector3(sin(a),.0,cos(a))
        var to:=Vector3(sin(b),.0,cos(b))
        var zig:=1. if n%2==0 else -1.
        var x:=from*WIDTH+Y*(zig*.095)
        var y:=to*WIDTH-Y*(zig*.095)
        for k in 5:
            var angle:=PI*.1*float(k+1)
            var radius:=WIDTH*cos(angle)*(1.-.176*sin(angle)*sense)
            var level:=Y*(sense*HEIGHT*sin(angle))
            var u:=from*radius+level
            var v:=to*radius+level
            d.panel(x,u,v,y,MILK)
            d.panel(y,v,u,x,BELLY)
            x=u
            y=v
        if n%3!=0:continue
        var spot:=from*.363+Y*sense*.279
        d.oval(spot,Vector3(.094,.117,.046),BLUE,7,4,Basis(Y,a)*Basis(X,-sense*.619))
    var half:=d.fit(egg,"Lid" if top else "Cup")
    if top:hat=half

func _kit()->void:
    var d:=Tin.new()
    d.oval(O,Vector3(.319,.374,.283),JADE)
    d.oval(Z*.192,Vector3(.246,.297,.137),BELLY)
    body=d.fit(egg,"Pip")
    for s:float in [-1.,1.]:
        d=Tin.new()
        d.rod(O,Vector3(s*.158,-.123,.171),.083,LAKE,8,.071)
        var palm:=Vector3(s*.172,-.104,.218)
        d.bulb(palm,.104,JADE)
        for i in 2:d.rod(palm+X*s*(.071*i),palm+Vector3(s*(.12*i-.066),.03,.149),.032,MILK,6,.012)
        hands.append(d.fit(body,"Paw",Vector3(.183*s,.0,.055)))
    d=Tin.new()
    d.oval(Y*.247,Vector3(.467,.41,.431),JADE,14,9)
    d.oval(Y*.186+Z*.293,Vector3(.387,.216,.38),CELERY,12,7)
    d.oval(Z*.369,Vector3(.33,.047,.278),Tin.CHERRY)
    for s:float in [-1.,1.]:
        d.oval(Vector3(.172*s,.277,.591),Vector3(.037,.059,.038),LAKE,8,4)
        d.oval(Vector3(.39*s,.168,.173),Vector3(.069,.071,.112),Tin.PINK)
        d.oval(Vector3(.329*s,.099,-.156),Vector3(.237,.059,.102),JADE,8,4,Basis(Z,.39*s))
        d.oval(Vector3(.314*s,.361,.109),Vector3(.178,.236,.195),LAKE)
        d.oval(Vector3(.332*s,.591,.125),Vector3(.157,.046,.087),LAKE,8,4,Basis(Z,-s*.36))
    for i in 3:
        var tip:=Vector3(.0,.638-.023*i*i,.044-.198*i)
        d.oval(tip,Vector3(.088,.183,.143),BLOOM,8,5,Basis(X,-.239*i))
    skull=d.fit(body,"Button",Vector3(.0,.293,.029))
    for s:float in [-1.,1.]:
        d=Tin.new()
        d.oval(O,Vector3(.163,.199,.179),MILK)
        d.oval(Z*.125+X*s*.047,Vector3(.09,.122,.071),Tin.INK)
        d.bulb(Vector3(.03*s,.051,.189),.037,Tin.WHITE)
        eyes.append(d.fit(skull,"Eye",Vector3(.389*s,.394,.188)))
    d=Tin.new()
    d.oval(Z*.213,Vector3(.317,.11,.327),JADE)
    d.oval(Y*.059+Z*.249,Vector3(.274,.064,.265),Tin.CHERRY)
    d.oval(Y*.089+Z*.341,Vector3(.172,.055,.149),BLOOM)
    d.rod(Vector3(.15,.057,.444),Vector3(.16,.234,.491),.068,MILK,8,.012)
    jaw=d.fit(skull,"Tooth",Vector3(.0,-.047,.06))

func hatch(stop,time:float,comfort:float)->void:
    var settle:=smoothstep(.462,2.168,time)
    var first:=smoothstep(1.729,2.094,time)
    var lift:=smoothstep(2.023,2.377,time)
    var hatch0:=smoothstep(2.331,2.778,time)
    var land:=smoothstep(2.778,3.014,time)
    var t:=maxf(.0,time-2.726)
    var squeak:=smoothstep(.443,.7,t)*(1.-smoothstep(.894,1.184,t))
    var answer:=smoothstep(1.38,1.61,t)*(1.-smoothstep(1.862,2.079,t))
    var second:=smoothstep(2.194,2.333,t)*(1.-smoothstep(2.712,2.931,t))
    var excited:=squeak+second
    var walk:=sin(t*3.415)
    Motion.pose(stop.model,stop._row,"Exhibit",35.*settle+4.*sin(.73*t)*comfort)
    Motion.pose(stop.item,stop._rig.item,"Jaw",1.49+8.5*answer)
    var rock:=.112*sin(19.1*time)*smoothstep(.36,1.16,time)*(1.-first)
    egg.rotation.z=rock+.057*walk
    var pop:=clampf((time-2.182)/.937,.0,1.)
    var top:=.057*first+.294*lift
    hat.rotation=Vector3(-.114*first-.413*lift-2.619*pop,.0,.158*first-.453*pop)
    hat.position=Vector3(-.47*pop,top+1.236*4.*pop*(1.-pop)-2.185*pop,-.313*lift-1.531*pop)
    hat.visible=pop<1.
    body.visible=time>2.33
    var stretch:=smoothstep(2.314,2.686,time)
    body.scale=Vector3.ONE*lerpf(.409,1.,stretch)
    body.position=Y*(-.38+.604*hatch0-.161*land+.027*walk+.074*excited)
    body.rotation=Vector3(.016*sin(t*3.833),-.423+.237*sin(2.082*t),.114*walk)
    skull.rotation=Vector3(-.216*excited+.256*answer,.128*walk,-.344*answer-.092*walk)
    jaw.rotation.x=.104+.859*excited+.093*cos(3.762*t)
    for i in 2:
        var sign0:=1. if i else -1.
        hands[i].rotation.z=sign0*(.469+.844*excited+.197*sin(t*12.+i))
        var close:=1.-smoothstep(.012,.055,absf(fmod(t+.432,2.69)-1.684))
        eyes[i].scale.y=maxf(.028,1.-close-.354*excited)

## The palaeobotany wing spills out onto the terrace.
func garden(model:Node3D,db)->void:
    var d:=Tin.new()
    var fern:=Node3D.new()
    model.add_child(fern)
    fern.name="FossilGarden"
    for bed in [[749,9.841,2.903,.971],[769,12.264,4.377,1.044],[769,9.157,5.489,.802],
        [768,10.726,6.613,.663],[768,7.578,4.933,.755]]:
        var p:=Vector3(bed[1],.0,bed[2])
        var size:float=bed[3]
        var lip:=p+Y*size*1.355
        d.rod(p-Y*1.97,lip,.716*size,LAKE,10,1.116*size)
        d.rod(lip-Y*.134,lip+Y*.022,1.19*size,YOLK,10)
        d.rod(lip-Y*.339,lip-Y*.267,1.177*size,BELLY,10)
        d.rod(lip,lip+Y*.049,.977*size,Tin.WOOD,10)
        var plant:Node3D=db.instance(bed[0])
        fern.add_child(plant)
        plant.transform=Transform3D(Basis(Y,p.x*2.49),lip).scaled_local(Vector3.ONE*size)
    d.fit(fern,"Pots")
