## The mouse on the cello cart conducts with the counterweight of a
## clockwork metronome. The pegs show which taps have actually sounded.
extends "res://play/perch.gd"
const SUIT:=Color("244567")
const MOUSE:=Color("ab6653")
const BOW:=Color("df3b34")
const IVORY:=Color("ffeab4")
var pendulum:MeshInstance3D
var mouse:MeshInstance3D
var baton:MeshInstance3D
var pegs:Array[MeshInstance3D]=[]
var button:MeshInstance3D
var glint:MeshInstance3D

func seat()->Vector2:
    return Vector2(.0,.924)

func assemble()->void:
    name="CountIn"
    var g:=Tin.new()
    g.block(O,Vector3(1.821,.178,.448),OXIDE)
    g.block(Z*.223-Y*.047,Vector3(1.866,.047,.074),RIM)
    for i in 3:
        var p:=Vector3(.257*i-.036,.064,.232)
        g.rod(p,p+Z*.071,.121,BLACK,12)
        var lamp:=Tin.new()
        lamp.bulb(O,.092,Color(.223,.976,.796,.039) if i==2 else Tin.LIGHT)
        pegs.append(lamp.fit(self,"Note",p+Z*.099))
    var side:=Vector3(.49,.0,.0)
    var trapezoid:=PackedVector2Array([Vector2(-.38,.0),Vector2(.38,.0),
        Vector2(.192,1.075),Vector2(-.192,1.075)])
    g.cut(trapezoid,side,.99,.32,Tin.WOOD,OXIDE)
    g.cut(trapezoid,side+Z*.166+Y*.064,.875,.052,Tin.HONEY)
    g.cut(trapezoid,side+Z*.197+Y*.089,.789,.023,IVORY,Tin.BRASS)
    for i in 7:
        g.block(side+Z*.225+Y*(.395+.074*i),Vector3(.254 if i%2 else .341,.019,.021),BLACK)
    var hinge:=side+Y*.288+Z*.258
    g.rod(hinge,hinge+Z*.146,.104,STEEL,10)
    g.rod(hinge+Z*.14,hinge+Z*.184,.059,Tin.HONEY,8)
    g.fit(self,"Metronome")
    g=Tin.new()
    g.rod(O,Y*1.096,.043,SUIT,7)
    g.block(Y*.521,Vector3(.216,.166,.135),BOW)
    g.block(Y*.54+Z*.065,Vector3(.194,.044,.044),RIM)
    g.bulb(Y*1.127,.135,Tin.RED)
    pendulum=g.fit(self,"Tick",hinge+Z*.081)
    g=Tin.new()
    g.bulb(O,.158,Tin.LIGHT)
    button=g.fit(pendulum,"Count",Y*1.127)
    _mouse()

func _mouse()->void:
    var g:=Tin.new()
    var crown:=Vector3(.0,.674,.0)
    for s:float in [-1.,1.]:
        g.oval(X*s*.201+Y*.047,Vector3(.174,.093,.222),BLACK)
        var p:=crown+Vector3(s*.276,.205,-.078)
        g.oval(p,Vector3(.221,.238,.118),MOUSE,11)
        g.oval(p+Z*.054,Vector3(.171,.187,.089),Tin.PINK,10)
    g.oval(Y*.256,Vector3(.279,.273,.219),SUIT)
    g.oval(Y*.368+Z*.119,Vector3(.189,.186,.124),IVORY)
    g.oval(crown,Vector3(.324,.319,.267),MOUSE,13,8)
    for s:float in [-1.,1.]:
        eyes(g,crown+Vector3(.119*s,.02,.224),.086)
        g.oval(crown+Vector3(.087*s,-.107,.247),Vector3(.134,.11,.111),IVORY)
        g.oval(Vector3(.083*s,.393,.239),Vector3(.091,.076,.048),BOW,8)
        for r:float in [-1.,1.]:
            var root:=crown+Vector3(.14*s,-.108,.312)
            g.rod(root,root+Vector3(.189*s,.048*r,.02),.011,BLACK,5,.006)
    g.bulb(crown+Vector3(.0,-.073,.347),.08,BLACK)
    g.bulb(crown+Vector3(-.014,-.052,.412),.018,Tin.WHITE)
    var hat:=crown+Y*.274+X*.062
    g.rod(hat,hat+Y*.064,.234,SUIT,10)
    g.rod(hat,hat+Y*.213,.164,SUIT,12,.195)
    g.rod(hat+Y*.071,hat+Y*.113,.191,RIM,11)
    g.rod(Vector3(-.171,.303,.059),Vector3(-.342,.44,.091),.076,SUIT)
    g.bulb(Vector3(-.366,.469,.119),.099,IVORY)
    mouse=g.fit(self,"Concert coat")
    g=Tin.new()
    g.rod(O,X*.238,.076,SUIT,8)
    g.bulb(X*.277,.096,IVORY)
    g.rod(X*.271-Y*.075+Z*.056,Vector3(.416,.371,.066),.03,IVORY,6,.015)
    baton=g.fit(mouse,"Baton",Vector3(.127,.338,.131))
    g=Tin.new()
    g.star(O,.188,Tin.LIGHT,5,.045)
    glint=g.fit(mouse,"Bravo",Vector3(-.418,1.238,.074))

func tick(d,rig,t:float)->void:
    place(rig)
    var q=d.twist.errand
    var stop:Dictionary=q.next()
    var after:=age(d)
    var answered:bool=after<1.14 and last(d).success
    var playing:bool=q.clock>=.0 and stop
    var at:float=q.clock/stop.tempo if playing else .0
    var lead:float=1.-smoothstep(2.,12.,q.gap())
    var swing:=.0
    if playing:swing=-.556*cos(at*PI)
    elif lead>0.:swing=-.556*lead
    elif after<.934:swing=-.556*cos(7.6*after)*exp(-after*3.1)
    pendulum.rotation.z=swing
    var bounce:=absf(sin(t*4.))*.038
    var stroke:=.0
    if playing:stroke=1.-smoothstep(.02,.413,absf(at-roundf(at)))
    if answered:bounce+=.352*absf(sin(after*11.4))*exp(-2.634*after)
    mouse.position=Vector3(-.521,.137+bounce-.057*stroke,-.027)
    mouse.rotation.z=-.094*sin(t*3.3)+.063*stroke
    mouse.rotation.x=.17*stroke-.118*bounce
    baton.rotation.z=.714+.114*sin(t*3.04)-.861*stroke+.47*bounce
    button.visible=playing and q.cue()
    glint.visible=answered
    glint.rotation.z=t*2.91
    for i in pegs.size():
        pegs[i].visible=answered or playing and i<2 and i<=q.beat or i==2 and button.visible
