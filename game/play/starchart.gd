## The drive cable tips the barrel and raises the brass eyepiece.
## The stars and the links in this pocket chart share their positions
## with the constellation that appears above Hoodoo Outlook.
extends "res://play/perch.gd"
const Motion:=preload("res://inspection/motion.gd")
const SPACE:=Color("18214a")
const BLUE:=Color("35487c")
const WHITE:=Color(.765,.934,1.,.12)
const JADE:=Color(.147,.933,.583,.297)
const FALL:=Color("e14b2d")
const PLOT:=Vector3(-.382,.563,.141)
const RAIL:=Vector3(.631,.126,.083)
const PATH:=[
    Vector3(-.528,-.26,.0),Vector3(-.127,.142,.0),Vector3(-.479,.096,.0),
    Vector3(.31,.088,.0),Vector3(.528,-.182,.0),Vector3(.027,.452,.0)
]
const LINKS:=[0,0,1,1,3,3]
var dots:Array[Node3D]=[]
var target:Node3D
var finder:Node3D
var locked:Node3D
var band:Node3D
var rule:Node3D
var glass:Node3D

func seat()->Vector2:
    return Vector2(.0,.958)

func assemble()->void:
    var t:=Tin.new()
    var start:=PLOT-Z*.142
    t.rod(start-Y*.604-Z*.069,start-Z*.069,.091,STEEL)
    t.rod(start,start+Z*.072,.625,SPACE,36)
    t.ring(start+Z*.091,.663,.054,.119,RIM,36)
    t.ring(start+Z*.108,.596,.015,.026,BLUE,36)
    for i in 16:
        var axis:=X.rotated(Z,TAU*i/16.)
        t.rod(PLOT+axis*.536,PLOT+axis*.578,.012,RIM,5,.007)
    for i in PATH.size():
        var pt:Vector3=PLOT+PATH[i]*.926
        t.rod(pt-Z*.074,pt,.057,BLUE,9)
        var star:=Tin.new()
        if i>0:
            var from:Vector3=PLOT+PATH[LINKS[i]]*.926
            t.rod(from-Z*.035,pt-Z*.035,.012,BLUE)
            star.rod(from-pt,O,.011,WHITE,6)
        star.star(Z*.016,.097,Tin.LIGHT,4,.021)
        dots.append(star.fit(self,"Point",pt+Z*.021))
    var beam:=RAIL-Z*.101
    for side:float in [-1.,1.]:
        var at:=beam+X*(side*.26)
        t.rod(at-Y*.135,at+Y*1.426,.033,RIM)
        t.bulb(at+Y*1.431,.061,Tin.RED)
    t.block(beam+Y*.644,Vector3(.526,1.55,.098),SPACE)
    t.block(beam+Y*1.431,Vector3(.52,.054,.124),STEEL)
    t.block(beam-Y*.127,Vector3(.514,.067,.154),STEEL)
    for n in 11:
        var p:=beam+Y*(.026+.131*n)+Z*.051
        t.rod(p-X*.24,p-X*(.178 if n%2 else .113),.011,Tin.CREAM)
    t.fit(self,"Sky chart")
    t=Tin.new()
    t.block(O,Vector3(.382,2.,.024),Tin.PINE)
    band=t.fit(self,"Field",RAIL)
    t=Tin.new()
    t.star(O,.174,Tin.LIGHT,5,.038)
    target=t.fit(self,"Bearing",RAIL)
    t=Tin.new()
    t.ring(O,.244,.042,.05,Tin.CREAM,18)
    t.rod(-X*.348,-X*.18,.035,FALL)
    t.rod(X*.348,X*.18,.035,FALL)
    finder=t.fit(self,"Rangefinder",RAIL)
    t=Tin.new()
    t.ring(O,.261,.063,.054,JADE,18)
    locked=t.fit(finder,"Sharp",Z*.041)
    t=Tin.new()
    t.rod(O,X*1.16,.047,JADE,8)
    rule=t.fit(self,"Plate",PLOT+Vector3(-.58,-.606,.097))
    t=Tin.new()
    t.ring(O,.699,.03,.067,WHITE,36)
    glass=t.fit(self,"Lens",PLOT)

func height(v:float)->float:
    return .046+.094*clampf(v-2.32,.0,14.1)

func tick(d,rig,t:float)->void:
    place(rig)
    var q=d.twist.errand
    var tilt:=clampf((d.v-2.65)*.0746,.0,1.)
    Motion.pose(rig.cargo,rig.item,"Tube",26.-tilt*43.)
    var since:float=d.time-q.snapped
    for i in dots.size():
        dots[i].visible=i<q.good
        if dots[i].visible:
            var blink:=maxf(.0,puff(since)) if i==q.good-1 else .0
            dots[i].scale=Vector3.ONE*(1.+.06*blink)
    glass.visible=d.twist.boost>0. or q.good>=q.due
    target.visible=q.good<q.due
    band.visible=target.visible
    finder.visible=target.visible
    rule.visible=target.visible
    if not target.visible:return
    target.position=RAIL+Y*height(q.sight())+Z*.061
    target.rotation.z=sin(t*2.2)*.423
    band.position=target.position-Z*.08
    band.scale.y=q.aperture()*.094
    finder.position=RAIL+Y*height(d.v)+Z*.122
    locked.visible=q.still()
    rule.scale.x=maxf(.001,q.progress/q.expose())
