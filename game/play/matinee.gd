## Sundown Drive-In. Little tin silhouettes on the original printed
## sunset. When the truck clears the ravine the bird gets the popcorn.
extends Node3D

const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const BLACK:=Color("241834")
const RUST:=Color("ac3640")
const PEACH:=Color("ffa252")
const SODA:=Color("7ee0d1")
const BUTTER:=Color(1.,.812,.27,.27)
const SWEET:=Color(1.,.919,.781,.49)
const BLUE:=Color(.104,.497,.732,.74)
const SILL:=7.37
const LIP:=2.558
const START:=1.724
const SPEED:=4.652
const FLY:=1.708
const JUMP:=7.89/SPEED
const DROP:=JUMP+.278
const MEAL:=-3.212
var signs:Array[Node3D]=[]
var truck:Node3D
var wheels:Array[Node3D]=[]
var legs:Array[Node3D]=[]
var runner:Node3D
var neck:Node3D
var carton:Node3D
var crumbs:Array[Node3D]=[]
var smile:Node3D
var lamp:OmniLight3D

func rig(stop)->void:
    name="DoubleFeature"
    stop.model.add_child(self)
    _cars()
    _gully()
    _driver()
    _bird()
    _snack()
    lamp=OmniLight3D.new()
    lamp.position=Vector3(.0,8.916,5.41)
    lamp.omni_range=15.5
    lamp.light_color=Color("ffcda9")
    lamp.light_specular=.061
    add_child(lamp)
    showtime(stop,.0)

func _cars()->void:
    var d:=Tin.new()
    for i in 8:
        var side:=-1. if i<4 else 1.
        var x:float=side*(3.65+1.177*(i%4))
        var at:=Vector3(x,3.487,.484)
        var paint:Color=[Tin.RED,Tin.BLUE,Tin.PINE,Tin.HONEY][(i+int(i>3))%4]
        d.block(at+Y*.344,Vector3(.042,.627,.116),BLACK)
        d.block(at,Vector3(1.147,.766,.126),BLACK)
        d.block(at-Y*.043,Vector3(.96,.306,.176),paint)
        d.block(at+Y*.146,Vector3(.712,.194,.17),paint)
        d.block(at+Y*.146+Z*.079,Vector3(.605,.131,.032),BLACK)
        d.block(at-Y*.171+Z*.113,Vector3(.916,.052,.048),SODA)
        var lamps:=Tin.new()
        lamps.block(Y*.146,Vector3(.581,.124,.063),BUTTER)
        for s:float in [-1.,1.]:
            var p:=X*(s*.337)
            d.block(at+p-Y*.249,Vector3(.173,.193,.202),BLACK)
            d.rod(at+p,at+p+Z*.103,.097,SODA,9)
            lamps.bulb(p,.078,SWEET)
        signs.append(lamps.fit(self,"Headlights",at+Z*.135))
    d.fit(self,"Eight cars")

func _gully()->void:
    var d:=Tin.new()
    for side in [-1.,1.]:
        var rim:=Vector3(side*LIP,SILL,.43)
        var shore:=Vector3(side*7.816,_road(7.816),.43)
        d.cut(PackedVector2Array([Vector2(rim.x,rim.y),Vector2(shore.x,shore.y),
            Vector2(shore.x,5.84),Vector2(side*5.69,5.773),Vector2(side*4.361,5.521),
            Vector2(side*3.922,5.863),Vector2(side*3.271,6.017),Vector2(side*3.243,6.381),
            Vector2(side*2.867,6.769)]),Z*.415,1.,.069,BLACK,BLACK)
        d.rod(rim+Z*.058,shore+Z*.058,.055,PEACH)
        for i in 6:
            var a:=rim.lerp(shore,(i+.7)/6.)+Z*.087-Y*.189
            d.rod(a,a+Vector3(.419*side,-.09,0.),.033,RUST)
    d.fit(self,"Deadman's Gulch")

func _road(x:float)->float:
    return SILL-.211*(absf(x)-LIP)

func _driver()->void:
    var d:=Tin.new()
    d.cut(PackedVector2Array([Vector2(-1.262,.206),Vector2(-1.288,.787),
        Vector2(-.058,.787),Vector2(-.018,1.408),Vector2(.702,1.408),
        Vector2(.871,.827),Vector2(1.271,.773),Vector2(1.292,.194)]),O,1.,.06,BLUE,BLACK)
    d.cut(PackedVector2Array([Vector2(.095,.823),Vector2(.091,1.282),
        Vector2(.613,1.282),Vector2(.753,.823)]),Z*.05,1.,.032,SODA,BLACK)
    d.rod(Vector3(-.097,1.42,.047),Vector3(.838,1.42,.047),.049,BLACK)
    d.rod(Vector3(-1.262,.331,.037),Vector3(1.235,.331,.037),.086,BLACK)
    d.block(Vector3(1.209,.588,.062),Vector3(.185,.159,.06),SWEET)
    d.block(Vector3(-1.209,.561,.056),Vector3(.13,.151,.061),Tin.RED)
    d.block(Vector3(-.623,.738,.04),Vector3(1.344,.081,.098),Tin.WHITE)
    d.star(Vector3(.354,.603,.062),.167,BUTTER,5,.039)
    truck=d.fit(self,"Bluebell")
    for side in [-1.,1.]:
        d=Tin.new()
        d.rod(O,Z*.071,.33,BLACK,15)
        d.rod(Z*.063,Z*.104,.175,PEACH,10)
        d.block(Z*.109,Vector3(.199,.057,.037),Tin.RED)
        wheels.append(d.fit(truck,"Whitewall",Vector3(side*.823,.322,.08)))

func _bird()->void:
    var d:=Tin.new()
    d.oval(O,Vector3(.614,.386,.046),BLACK,13,7,Basis(Z,-.181))
    for i in 3:
        var p:=Vector3(-.668-i*.054,.201+i*.154,.002)
        d.oval(p,Vector3(.359,.129,.039),BLACK,11,5,Basis(Z,-.223-.236*i))
    d.oval(Vector3(-.206,.052,.064),Vector3(.454,.164,.035),RUST,10,6,Basis(Z,-.201))
    runner=d.fit(self,"Miss Legs")
    d=Tin.new()
    d.rod(O,Vector3(.241,.562,.0),.116,BLACK)
    var head:=Vector3(.51,1.148,.018)
    d.rod(Vector3(.214,.491,.0),head,.096,BLACK)
    d.oval(head,Vector3(.279,.255,.055),BLACK)
    d.rod(head+X*.175,head+X*.603-Y*.014,.119,PEACH,5,.043)
    d.oval(head+Z*.051,Vector3(.147,.178,.032),SWEET)
    d.bulb(head+Vector3(.056,-.019,.084),.089,BLACK)
    # Same bandanna and ten-gallon hat as the bird on the backlot.
    var brim:=head+Y*.209+Z*.112
    d.oval(brim,Vector3(.483,.068,.047),PEACH,11,5,Basis(Z,-.071))
    d.rod(brim,brim+Y*.313,.232,PEACH,9,.171)
    d.rod(brim+Y*.029,brim+Y*.111,.243,Tin.RED,10,.223)
    d.rod(O,Vector3(-.322,.266,.023),.08,Tin.RED)
    d.rod(O,Vector3(-.271,.101,.043),.061,RUST)
    neck=d.fit(runner,"Scarf",Vector3(.293,.083,.051))
    for side in [-1.,1.]:
        d=Tin.new()
        d.rod(O,-Y*.884,.064,PEACH)
        d.rod(-Y*.874,X*.323-Y*.857,.093,PEACH,6,.023)
        legs.append(d.fit(runner,"Foot",Vector3(.115*side,-.112,-.047)))
    d=Tin.new()
    d.heart(O,.417,Tin.RED,.063)
    smile=d.fit(runner,"Thanks",Vector3(.746,1.57,.156))

func _snack()->void:
    var d:=Tin.new()
    d.cut(PackedVector2Array([Vector2(-.317,0.),Vector2(.317,0.),Vector2(.421,.771),
        Vector2(-.421,.771)]),O,1.,.096,Tin.RED,RUST)
    for i in [-1.,0.,1.]:
        d.rod(Vector3(.217*i,.026,.056),Vector3(i*.275,.759,.056),.063,SWEET,6,.08)
    for j in 5:
        d.bulb(Vector3((j-2)*.164,.823+.096*(j%2),.0),.146,SWEET if j%2 else BUTTER)
    carton=d.fit(self,"Box")
    for i in 7:
        d=Tin.new()
        d.bulb(O,.082,BUTTER)
        d.bulb(Vector3(.046,.043,.014),.067,SWEET)
        crumbs.append(d.fit(self,"Kernel"))

func _drive(t:float)->void:
    var x:=SPEED*t-7.89
    truck.visible=absf(x)<7.891
    if not truck.visible:return
    var k:=x/LIP
    var y:=SILL+FLY*(1.-k*k) if absf(k)<1. else _road(x)
    truck.position=Vector3(x,y,.639)
    var angle:=-signf(x)*(.198+.22*(1.-smoothstep(1.,1.52,absf(k))))
    if absf(k)<1.:angle=-.418*k
    truck.rotation.z=angle
    truck.scale=Vector3.ONE*maxf(.01,1.-smoothstep(6.383,7.911,absf(x)))
    for w in wheels:w.rotation.z=-x*3.05

func _share(t:float)->void:
    var dash:=minf(1.,maxf(.0,(t-.5)/1.67))
    var x:=lerpf(-8.,MEAL-1.013,dash)+smoothstep(4.74,5.622,t)*1.881
    var jumping:=smoothstep(4.635,5.321,t)*(1.-smoothstep(5.31,5.96,t))
    var leaving:=hopped(t)
    x-=4.816*leaving
    var speed:=1.-smoothstep(.877,1.,dash)+leaving
    var hop:=absf(sin(13.*t))*.251*speed
    var y:=_road(x)+.96+hop+1.11*jumping
    runner.position=Vector3(x,y,.939)
    var scale0:=1.-smoothstep(6.48,8.01,absf(x))
    runner.visible=scale0>.001
    var facing:=cos(smoothstep(4.715,5.081,t)*PI)
    runner.basis=Basis.from_scale(Vector3(facing,1.,1.)*maxf(.01,scale0))
    for i in 2:legs[i].rotation.z=.78*sin(t*13.+i*PI)*speed-.2+i*.398
    var snack:=t-DROP
    var early:=smoothstep(-1.,-.148,snack)
    var nibble:=smoothstep(.0,.313,snack)*(1.-smoothstep(4.064,4.41,t))
    neck.rotation.z=.087*sin(t*16.)-.26*speed+.437*early*(1.-nibble)-nibble*(1.317+.251*sin(18.*t))
    smile.visible=t>=4.003 and t<4.812
    if smile.visible:smile.scale=Vector3.ONE*maxf(.012,sin((t-4.003)*PI/.809))
    carton.visible=truck.visible or t>JUMP and t<4.917
    if not carton.visible:return
    var from:=Vector3(-.679, SILL+FLY+.757,.837)
    var finish:=Vector3(MEAL,_road(MEAL),.86)
    if t<JUMP:
        carton.transform=truck.transform*Transform3D(Basis.IDENTITY,Vector3(-.663,.796,.166))
    else:
        var u:=smoothstep(JUMP,DROP+.261,t)
        var where:=from.lerp(finish,u)+Y*(3.73*u*(1.-u))
        var size:=maxf(.01,1.-smoothstep(DROP+.773,4.917,t))
        carton.transform=Transform3D(Basis(Z,TAU*u).scaled(Vector3.ONE*size),where)
    for i in crumbs.size():
        var age0:=snack-.392-i*.202
        var seed0:=crumbs[i]
        seed0.visible=age0>.0 and age0<.692
        if not seed0.visible:continue
        seed0.position=finish+Vector3(.771*sin(i*8.7)*age0,.659+age0*(5.146-8.98*age0),.155)

func hopped(t:float)->float:
    return maxf(.0,(t-5.14)*.737)

func showtime(stop,time:float)->void:
    var t:=floorf(fposmod(time-START,7.485)*16.)/16.
    var first:int=mini(8,stop._drive.twist.errand.good)
    for i in signs.size():signs[i].visible=i<first and time>.942+i*.179
    lamp.light_energy=3.813*smoothstep(.45,1.8,time)*(.987+.034*sin(t*30.))
    Motion.pose(stop.model,stop._row,"Screen",.914*smoothstep(.104,.821,time))
    _drive(t)
    _share(t)
