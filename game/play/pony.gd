## Conker has two white socks and a rosette in his mother's colours.
## All four legs have their own stroke. The two back legs push off in
## sequence, followed by the forelegs, then a moment of suspension.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Animals:=preload("res://inspection/animals.gd")
const Motion:=preload("res://inspection/motion.gd")
const Contact:=preload("res://play/contact.gd")
const Foal:=preload("res://play/conker.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SIZE:=Vector3(.856,.882,.836)
const STRIKES:=[.34,.51,.0,.14]
const SIDE:=[-1.,1.,-1.,1.]
const CYAN:=Color("0fbfbc")
const SUN:=Color("ffcf3a")
const NAMES:=["Front_L","Front_R","Back_L","Back_R"]
var horse:Node3D
var row:Dictionary
var life:Animals
var ribbons:Array[Node3D]=[]
var shade:Node3D
var step:=-1
var print_index:=0
var marks:Array[Node3D]=[]
var where:=PackedFloat32Array()
var lure:Node3D

func mount(wildlife:Animals)->void:
    life=wildlife
    horse=life.animal(1026)
    row=life.record(horse)
    add_child(horse)
    for key in ["Stirrup_L","Stirrup_R"]:
        horse.find_child(key,true,false).hide()
    shade=Contact.footprint(Vector2(1.64,2.55),.72)
    add_child(shade)
    var g:=Tin.new()
    # Blue felt laid over the saddle and trimmed in sunflower yellow.
    g.oval(Vector3(0.,1.24,.0),Vector3(.457,.232,.542),Tin.BLUE)
    g.oval(Vector3(0.,1.312,.0),Vector3(.438,.192,.507),CYAN)
    for side:float in [-1.,1.]:
        g.pose=Transform3D(Basis(Y,side*PI*.5),Vector3(.399*side,1.176,.0))
        var felt:=PackedVector2Array([Vector2(-.361,.135),Vector2(-.224,.196),
            Vector2(.237,.193),Vector2(.371,.135),Vector2(.357,-.152),Vector2(.297,-.224),
            Vector2(.0,-.333),Vector2(-.303,-.205),Vector2(-.366,-.137)])
        g.cut(felt,O,1.,.067,SUN,Tin.BLUE)
        g.cut(felt,Z*.034,.93,.013,Tin.BLUE,Tin.CREAM)
        g.cut(felt,Z*.041,.846,.013,CYAN,Tin.BLUE)
        g.heart(-Y*.04+Z*.057,.153,Tin.CREAM,.016)
        g.heart(-Y*.04+Z*.068,.118,Tin.RED,.016)
        for j in 5:
            var hem:=Vector3((j-2)*.126,-.296+.046*absf(j-2),.0)
            g.rod(hem,hem-Y*.073,.022,SUN,5,.036)
        g.pose=Transform3D(Basis(Y,side*1.327),Vector3(.244*side,1.531,.418))
        g.star(O,.236,SUN,11,.086)
        g.oval(Z*.064,Vector3(.137,.137,.068),Tin.RED)
        g.star(Z*.135,.094,Tin.CREAM,5,.013)
        g.pose=Transform3D.IDENTITY
        var cloth:=Tin.new()
        cloth.block(-Z*.32,Vector3(.174,.033,.7),CYAN)
        cloth.block(-Z*.32,Vector3(.191,.021,.712),Tin.BLUE)
        cloth.block(-Z*.724,Vector3(.198,.053,.139),SUN)
        for a in [-1.,1.]:
            cloth.block(Vector3(.052*a,.0,-.88),Vector3(.102,.047,.187),CYAN,Basis(Y,-a*.181))
        ribbons.append(cloth.fit(horse,"Prize ribbon",Vector3(.301*side,1.542,.355)))
    g.fit(horse,"Saddle blanket")

func install(wildlife:Animals)->void:
    mount(wildlife)
    var carrot:=Tin.new()
    carrot.rod(-X*.58,X*.18,.033,Tin.BRASS,10,.198)
    carrot.rod(-X*.565,X*.16,.068,Color("ff761e"),10,.226)
    for i in [-1.,0.,1.]:
        carrot.rod(X*.13,X*.613+Y*.281*i,.056,Tin.PINE,6,.125)
        carrot.bulb(X*.585+Y*.267*i,.129,Color("83c934"))
    lure=carrot.fit(self,"A carrot")
    var stamp:=Tin.new()
    for i in 10:
        var a:=.438*i-.402
        var b:=a+.438
        stamp.rod(Vector3(cos(a),.0,sin(a))*.164,Vector3(cos(b),.0,sin(b))*.164,.035,Tin.CREAM,5)
    var print_mesh:=stamp.mesh()
    for i in 12:
        var mark:=MeshInstance3D.new()
        mark.mesh=print_mesh
        mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(mark)
        mark.hide()
        marks.append(mark)
        where.append(-INF)
    lure.hide()

func _pin(name0:String,degrees:float)->void:
    Motion.pose(horse,row,name0,degrees)

func _run(phase:float,drive:float)->float:
    # Sweep forward tucked under the body. Extend before touchdown.
    # Account for the real length of the leg when the joint is flexed.
    var lowest:=1.
    for i in 4:
        var u:=fposmod(phase-STRIKES[i],1.)
        var swing:=smoothstep(.266,.994,u)
        var stretch:=sin(PI*clampf((u-.25)/.665,.0,1.))
        var reach:float=(u-swing-.121)*2.447*drive
        var bend:float=stretch*stretch*(.938 if i<2 else -.89)*drive
        var hip:=reach-.52*bend
        var ankle:=hip+bend
        var key:String=NAMES[i]
        _pin(key,rad_to_deg(hip))
        _pin("Knee_"+key,rad_to_deg(bend))
        _pin("Ankle_"+key,-rad_to_deg(ankle))
        var top:Vector3=Animals.Library.vector(row.pivots[key])
        var shin:Vector3=Animals.Library.vector(row.pivots["Knee_"+key])
        var heel:Vector3=Animals.Library.vector(row.pivots["Ankle_"+key])
        var foot:=top+(shin-top).rotated(X,hip)+(heel-shin).rotated(X,ankle)
        lowest=minf(lowest,foot.y-heel.y)
    return -lowest*SIZE.y

func _listen(t:float,turn:float,fear:float,gait:float)->void:
    _pin("Head",turn)
    _pin("Ear_L",fear*23.+sin(7.*t)*4.)
    _pin("Ear_R",-fear*23.-cos(6.*t)*4.)
    _pin("Tail",sin(t*4.)*17.+7.*gait)
    life.blink(horse,smoothstep(.958,.998,cos(t*2.23)))
    for i in 2:
        var side:float=SIDE[i]
        ribbons[i].rotation=Vector3(-.416+gait*(.581+.271*sin(14.74*t+side)),side*(-.426+.137*sin(8.7*t)),side*.17)

func _track(d,f:Foal,mixer)->void:
    var beat:=floori(f.stride)*4
    var u:=fposmod(f.stride,1.)
    beat+=3 if u>=.51 else (2 if u>=.34 else (1 if u>=.14 else 0))
    if step!=beat:
        step=beat
        var i:=beat%4
        if mixer and f.speed>.8:
            var gain:float=-17.1-.686*(clampf(f.gap,5.,23.)-6.)-(2.8 if i%2 else .0)
            mixer.play(&"knock" if i<2 else &"clack",gain,.885+i*.091+.057*cos(f.stride*5.136),.049)
        var at:=f.s+(.61 if i>=2 else -.39)
        var x:=f.line(at)+(.245 if i%2 else -.245)
        var frame:Transform3D=d.route.frame(at,x)
        frame.origin.y=d.route.height(at,x)+.044
        marks[print_index].transform=frame
        where[print_index]=at
        print_index=(print_index+1)%marks.size()
    for i in marks.size():
        var dist:=f.s-where[i]
        var k:=smoothstep(.0,1.,dist)*(1.-smoothstep(4.,10.4,dist))
        marks[i].visible=k>.044 and where[i]>d.s+.6
        if marks[i].visible:marks[i].scale=Vector3.ONE*k

func tick(d,mixer)->void:
    var f:Foal=d.twist.errand.foal
    var x:=f.line(f.s)
    var base:Transform3D=d.route.frame(f.s,x)
    base.origin.y=d.route.height(f.s,x)+.023
    var leap:=sin(PI*smoothstep(.0,.817,f.happy))
    var shy:=sin(PI*clampf(f.blinking/.472,.0,1.))
    var kick:=maxf(leap,shy)
    var run:=smoothstep(.18,4.7,f.speed)
    var loft:=pow(maxf(.0,sin(TAU*(f.stride+.401))),3.)*run
    var ground:=_run(f.stride,run)
    var look:=smoothstep(18.,24.,f.gap)*(1.-run)
    var yaw:=.5*(f.line(f.s-1.)-f.line(f.s+1.))+.532*look
    var lift:=ground+.116*loft+.529*kick
    var trim:=Basis(Y,yaw)*Basis(X,-.044*run*sin(TAU*f.stride)-.207*kick)
    horse.transform=base*Transform3D(trim.scaled_local(SIZE),Y*lift)
    shade.transform=base.rotated_local(Y,yaw).scaled_local(Vector3.ONE*(1.-.239*kick))
    _listen(d.time,24.*look+sin(d.time*2.8)*8.,f.fright/.761,run)
    lure.visible=f.calm>.0
    if lure.visible:lure.transform=base.translated_local(Y*(2.385+.073*sin(12.*d.time))).rotated_local(Z,.29)
    _track(d,f,mixer)

# The pen is in the mare's frame, +Z into the barn. Wait for her
# hindquarters to clear the ramp before trotting in from the road.
func reunion(mare:Node3D,q:float,time:float)->void:
    var u:=smoothstep(.732,1.,q)
    visible=u>.0
    if not visible:return
    var settle:=smoothstep(.0,1.046,time)
    var touch:=settle*(.73+.27*cos(time*2.84-2.71))
    var turn:=-.353*u-.057*touch
    var across:=1.241-.192*u+.17*sin(PI*u)
    var at:=Vector3(across,.0,-3.635+3.947*u+.083*settle)
    var lift:=_run(u*2.,sin(PI*u))
    at.y+=.063*pow(sin(PI*4.*u),2.)+lift
    horse.transform=Transform3D(Basis(Y,turn).scaled_local(SIZE),at)
    shade.transform=Transform3D(Basis(Y,turn),Vector3(at.x,.018,at.z))
    _listen(time+u,-17.*touch-9.*u,.0,1.-u)
    Motion.pose(mare,row,"Head",19.*u+6.*touch)
    Motion.pose(mare,row,"Ear_L",10.*sin(time*1.53)+6.*touch)
    Motion.pose(mare,row,"Tail",11.*sin(time*2.11))
    life.blink(mare,maxf(smoothstep(.962,.999,cos(2.39*time+2.612)),smoothstep(.894,.973,touch)))
    # Lower her muzzle onto the white blaze between his ears.
    var head:=mare.find_child("Head",true,false) as Node3D
    head.rotate_object_local(X,.287*touch)
