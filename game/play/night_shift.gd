## Six battery-powered members of the night shift. The eyes and elbows
## wake first. The head comes up on a bellows, then the boots leave the pad.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Slew:=preload("res://play/slew.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const INK:=Color("202237")
const TRIM:=Color("ffbd35")
const CHROME:=Color("cedad7")
const LIVE:=Color(1.,.912,.443,.17)
const CYAN:=Color(.47,.942,1.,.14)
const SUITS:=[Tin.RED,Tin.BLUE,Color("b34672"),Tin.PINE,Color("793a66"),Color("dd5c1b")]
const BADGE:=Vector3(.0,1.135,.458)
const EYE:=Vector3(.0,.098,.568)
const CABLE:=[Vector3.ZERO,Vector3(.02,.1,.357),Vector3(-.066,-.064,.414),Vector3(.049,-.047,.72),Vector3(-.055,.115,.818),Vector3.BACK]
var part:int
var paint:Color
var mark:Dictionary
var mask:MeshInstance3D
var belly:MeshInstance3D
var arms:Array[MeshInstance3D]=[]
var lamps:MeshInstance3D
var pupils:MeshInstance3D
var jumper:MeshInstance3D
var beacon:MeshInstance3D
var ground:=.584

func install(d,station:Dictionary)->void:
    mark=station
    part=station.n
    name="Duty"+str(part)
    paint=SUITS[part]
    # Face down the lane toward the approaching driver.
    var f:Transform3D=d.route.frame(mark.s,mark.side*(d.route.width(mark.s)+2.415))
    transform=Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z)*Basis(Y,-mark.side*.502),f.origin)
    _pad()
    var skin:=Tin.new()
    _battery(skin)
    belly=skin.fit(self,"Accumulator",Y*ground)
    for s:float in [-1.,1.]:arms.append(_wrench(s))
    var tin:=Tin.new()
    _head(tin)
    _cap(tin)
    mask=tin.fit(belly,"Helmet")
    var eyes:=Tin.new()
    for s:float in [-1.,1.]:
        var pos:=X*s*.313
        eyes.oval(pos,Vector3(.157,.218,.074),LIVE)
        eyes.oval(pos+Vector3(-.04,.044,.039),Vector3(.059,.063,.042),Tin.WHITE,6,4)
    pupils=eyes.fit(mask,"Wake",EYE)
    var pulse:=Tin.new()
    pulse.heart(O,.275,Tin.RED)
    pulse.heart(Z*.054,.185,LIVE)
    lamps=pulse.fit(belly,"Cell",BADGE)
    var wire:=Tin.new()
    for i in range(1,CABLE.size()):
        wire.rod(CABLE[i-1],CABLE[i],.049,CYAN,6)
        wire.rod(CABLE[i-1]+Z*.025,CABLE[i]+Z*.025,.03,Tin.WHITE,5)
    jumper=wire.fit(self,"Arc")
    jumper.hide()
    tick(d,.0)
    hide()

func _pad()->void:
    var base:=Tin.new()
    base.rod(-Y*1.171,Y*.166,1.374,INK,14)
    base.rod(Y*.135,Y*.47,1.38,paint,14)
    base.rod(Y*.47,Y*ground,1.451,TRIM,14)
    var rim:=Tin.new()
    for i in 7:
        var a:=(i-3)*.41
        var p:=Vector3(sin(a)*1.372,.322,cos(a)*1.372)
        base.bulb(p,.134,INK)
        rim.bulb(p*1.031,.122,LIVE)
    for s:float in [-1.,1.]:
        var socket:=Vector3(s*.98,.729,-.555)
        base.rod(socket-Y*.237,socket+Y*.779,.122,INK)
        for i in 4:
            base.rod(socket+Y*i*.161,socket+Y*(i*.161+.094),.191,Tin.BRASS,8)
        base.bulb(socket+Y*.791,.213,TRIM)
        rim.bulb(socket+Y*.791,.225,CYAN)
    base.fit(self,"Charger")
    beacon=rim.fit(self,"Contact")

func _battery(g:Tin)->void:
    for s:float in [-1.,1.]:
        var ankle:=X*.365*s
        g.rod(ankle+Y*.177,ankle+Y*.834,.152,CHROME)
        g.block(ankle+Vector3(.0,.138,.092),Vector3(.553,.277,.817),INK)
        g.oval(ankle+Vector3(.0,.228,.17),Vector3(.29,.209,.387),paint)
        g.rod(ankle+Y*.372,ankle+Y*.527,.227,TRIM)
    g.block(Y*.992,Vector3(1.228,.857,.786),paint)
    g.block(Y*.641,Vector3(1.302,.144,.828),INK)
    g.block(Vector3(.0,.656,.444),Vector3(.262,.198,.08),TRIM)
    g.rod(BADGE-Z*.124,BADGE,.345,INK,12)
    g.rod(BADGE,BADGE+Z*.017,.31,CHROME,12)
    g.rod(Y*1.296,Y*1.853,.305,INK)
    for i in 3:g.rod(Y*(1.417+.137*i),Y*(1.5+.137*i),.414,CHROME,12)
    for i in 2:
        var pin:=X*(.46 if i else -.46)
        g.rod(pin+Y*.853+Z*.391,pin+Y*.853+Z*.469,.049,TRIM)

func _wrench(sign0:float)->MeshInstance3D:
    var g:=Tin.new()
    g.bulb(O,.269,TRIM)
    g.rod(O,-Y*.596,.144,INK)
    for j in 4:
        var here:=-Y*(.223+.093*j)
        g.rod(here,here-Y*.05,.162,CHROME)
    g.rod(-Y*.531,-Y*.753,.196,paint)
    # An open spanner for a hand.
    g.block(-Y*.815,Vector3(.441,.181,.234),INK)
    for s:float in [-1.,1.]:
        g.block(Vector3(s*.171,-.924,.0),Vector3(.126,.292,.237),INK,Basis(Z,s*.21))
    return g.fit(belly,"Wrench",Vector3(.736*sign0,1.246,.0))

func _head(g:Tin)->void:
    g.block(O,Vector3(1.682,1.037,1.012),paint)
    g.block(EYE-Z*.052,Vector3(1.428,.562,.093),INK)
    g.block(Vector3(.0,-.35,.534),Vector3(.638,.163,.094),Tin.CREAM)
    for i in 4:
        g.block(Vector3((i-1.5)*.138,-.35,.589),Vector3(.027,.109,.031),INK)
    for s:float in [-1.,1.]:
        var ear:=X*.833*s
        g.rod(ear,ear+X*s*.194,.285,INK,10)
        g.rod(ear+X*s*.194,ear+X*s*.273,.233,TRIM,10)
        g.block(EYE+X*s*.313,Vector3(.362,.067,.034),CHROME)
        g.rod(Vector3(s*.647,-.356,.475),Vector3(s*.647,-.356,.542),.052,CHROME)
    # A flexible stem with a bright pickup tip.
    var pole:=Vector3(.973,.0,-.024)
    g.rod(pole,pole+Vector3(.173,.934,.0),.045,INK)
    g.bulb(pole+Vector3(.173,.934,.0),.141,TRIM)

func _cap(g:Tin)->void:
    var p:=Y*.524
    match part:
        0: # Engine driver
            g.oval(p+Y*.141,Vector3(.77,.321,.702),Tin.BLUE)
            g.block(p+Z*.377,Vector3(1.41,.086,.857),INK)
            g.block(p+Vector3(.0,.25,.586),Vector3(.573,.172,.053),CHROME)
        1: # Cook
            g.rod(p,p+Y*.281,.512,Tin.WHITE,12,.621)
            for j in 3:g.bulb(p+Vector3(.44*(j-1),.307+.151*(j%2),.0),.383,Tin.WHITE)
        2: # Radio desk
            for k in 7:
                var a:=k*PI/7.
                var b:=(k+1)*PI/7.
                g.rod(Vector3(.966*cos(a),.819*sin(a),.0),Vector3(.966*cos(b),.819*sin(b),.0),.068,TRIM)
            g.rod(Vector3(-.971,.0,.117),Vector3(-.853,-.335,.736),.043,INK)
            g.rod(Vector3(-.853,-.335,.736),Vector3(-.471,-.335,.87),.045,INK)
            g.bulb(Vector3(-.471,-.335,.87),.117,INK)
        3: # Tank farm
            g.oval(p,Vector3(.853,.516,.65),TRIM)
            g.block(p,Vector3(1.812,.113,1.37),TRIM)
            g.rod(p+Y*.286+Z*.393,p+Y*.286+Z*.679,.193,INK,10)
            g.rod(p+Y*.286+Z*.679,p+Y*.286+Z*.723,.146,Tin.WHITE,10)
        4: # Flight school
            g.oval(p,Vector3(.86,.49,.623),Tin.RED)
            g.rod(p+Y*.417,p+Y*.68,.071,TRIM)
            g.oval(p+Y*.681,Vector3(.912,.076,.151),CHROME,10,4,Basis(Z,.134))
        5: # Launch control
            g.rod(p,p+Y*.335,.649,Tin.WHITE,14,.821)
            g.rod(p+Y*.342,p+Y*.477,.826,INK,14,.759)
            g.oval(p+Z*.267,Vector3(.666,.083,.555),INK)
            g.star(p+Y*.278+Z*.77,.211,TRIM)

func tick(d,clock:float)->void:
    var gap:float=mark.s-d.s
    visible=gap<92. and gap> -24.
    if not visible:return
    var q=d.twist.errand
    var motor:Slew=q.motor
    var age:float=d.time-mark.time if mark.success else -.1
    var hot:bool=motor.locked and q.index==part and motor.ready(q)
    var powered:=age>=.0
    var warming:float=q.progress if hot else .0
    var target:=smoothstep(-.036,.253,age)+warming*.417
    var surprise:=sin(21.3*age)*exp(-age*4.27) if powered else .0
    var breath:=sin((1.692+part*.178)*clock+part*.783)
    var awake:=clampf(target,.0,1.)
    var hop:=.0
    if powered:
        var f:float=clampf((age-.129)/.69,.0,1.)
        hop=4.*f*(1.-f)*1.164
    belly.position.y=ground+hop
    belly.rotation.z=mark.side*(.122*(1.-awake)+.156*surprise+.103*awake*breath)
    var nod:=1.-awake
    mask.position=Vector3(.0,1.958+awake*.239+.106*surprise+.073*breath,.0)
    mask.rotation=Vector3(.474*nod-.324*surprise,-.113*mark.side,-mark.side*(.212*nod-.187*surprise))
    var wave:=.221*sin(16.2*age) if powered else .0
    for k in 2:
        var side:=2.*k-1.
        var lift:=2.348 if side==mark.side else 1.71
        arms[k].rotation.z=side*(.184+lift*awake+surprise*.436+wave)
    lamps.visible=powered or hot and warming>.0
    pupils.visible=powered or warming>.271
    pupils.scale.y=maxf(.067,.08+.92*smoothstep(-.07,.165,age)) if powered else .428
    beacon.visible=powered or hot or q.index==part and sin(clock*8.17)>.0

func arc(d,rig)->void:
    var q=d.twist.errand
    var age:float=d.time-mark.time
    jumper.visible=visible and (mark.success and age<.265 or q.index==part and q.progress>.0 and q.cue() and q.motor.locked)
    if not jumper.visible:return
    var start:=to_local(rig.cargo.to_global(rig.cargo_center))
    var delta:=to_local(lamps.global_position)-start
    if delta.length()<.1:
        jumper.hide()
        return
    var aim:=Basis.looking_at(-delta.normalized(),Y)*Basis(Z,sin(floorf(d.time*31.)*8.143)*2.71)
    jumper.transform=Transform3D(aim.scaled_local(Vector3(.917,1.274,delta.length())),start)
