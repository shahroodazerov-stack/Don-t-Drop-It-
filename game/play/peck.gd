## Two tin woodpeckers trade drum strokes. The player gets the third.
extends "res://play/perch.gd"
const CHEST:=Color("ffd991")
const AZURE:=Color("148895")
const TANGERINE:=Color("cb3e1e")
var pairs:Array[Node3D]=[]
var wings:Array[MeshInstance3D]=[]
var snare:Node3D
var accent:MeshInstance3D

func seat()->Vector2:
    return Vector2(.0,.785)

func assemble()->void:
    name="Woodpeckers"
    var base:=Tin.new()
    base.rod(Y*.018,Y*.436,.077,STEEL)
    for i in 2:
        var sign0:=1. if i else -1.
        var at:=X*.772*sign0
        base.rod(at,at+Y*.374,.044,RIM)
        base.bulb(at+Y*.335,.076,Tin.WOOD)
        for j:float in [-1.,1.]:
            base.rod(at+Z*.126+j*.066*X,at+Z*.126+j*.066*X+Y*.227,.037,Tin.BRASS)
            base.oval(at+Z*.14+j*.052*X,Vector3(.079,.041,.08),RIM)
    base.fit(self,"Stand")
    base=Tin.new()
    drum(base,.261,.267)
    snare=base.fit(self,"Snare",Y*.451)
    base=Tin.new()
    base.star(O,.211,Tin.LIGHT,6,.033)
    accent=base.fit(self,"Cue")
    for i in 2:_bird(i)

func _bird(i:int)->void:
    var sign0:=1. if i else -1.
    var tint:=AZURE if i else TANGERINE
    var plum:=Tin.DEEP if i else Tin.INK
    var coif:=Tin.HONEY if i else Tin.RED
    var bird:=Node3D.new()
    add_child(bird)
    pairs.append(bird)
    var t:=Tin.new()
    t.oval(Y*.223,Vector3(.244,.293,.219),plum,12,8)
    t.oval(Vector3(-sign0*.08,.218,.083),Vector3(.192,.242,.171),CHEST,10)
    t.oval(Vector3(sign0*.283,.091,.0),Vector3(.166,.071,.069),plum,9,5,Basis(Z,-sign0*.383))
    t.bulb(Vector3(-sign0*.036,.499,.0),.24,tint)
    t.oval(Vector3(-sign0*.127,.496,.105),Vector3(.211,.143,.116),Tin.CREAM)
    for j in 3:
        var p:=Vector3(sign0*(.023+j*.048),.646-j*.028,.0)
        t.rod(p,p+Vector3(sign0*(.144+j*.033),.216-j*.031,.0),.092,coif,9,.009)
    eyes(t,Vector3(-sign0*.116,.543,.196),.093)
    t.rod(Vector3(-sign0*.228,.453,.049),Vector3(-sign0*.552,.416,.064),.097,Tin.BRASS,8,.017)
    t.rod(Vector3(-sign0*.239,.483,.076),Vector3(-sign0*.567,.452,.072),.074,RIM,8,.015)
    t.rod(.312*Y,.377*Y,.231,coif,12)
    t.fit(bird,"Breast")
    var wing:=Tin.new()
    for j in 3:
        var offset:=Vector3(sign0*(.068+j*.032),-.113+j*.052,.0)
        wing.oval(offset,Vector3(.077,.186,.05),tint.lightened(.081*j),9,5,Basis(Z,sign0*(.431+.214*j)))
    wings.append(wing.fit(bird,"Wing",Vector3(sign0*.108,.291,.163)))

func tick(d,rig,clock:float)->void:
    place(rig)
    var q=d.twist.errand
    var stop:Dictionary=q.next()
    var u:=age(d)
    var pop:=puff(u)
    var good:bool=u<1.6 and last(d).success
    var missed:bool=u<.813 and not good
    var pulse:=.0
    var call:=.0
    if q.clock>=.0 and stop:
        var delta:float=q.clock-stop.tempo*2.
        call=1.-smoothstep(.019,q.tolerance()+.11,absf(delta))
    for i in 2:
        var delay:=INF
        var sign0:=1. if i else -1.
        if q.clock>=.0 and stop:delay=q.clock-i*stop.tempo
        elif q.gap()<9.:delay=-q.gap()/maxf(1.,d.v)-float(i)
        var bow:=1.-smoothstep(.009,.193,absf(delay))
        var raise0:=1.-smoothstep(.01,.163,absf(delay+.151))
        var bob:=sin(clock*5.1+i*1.313)
        var jump:=.0
        if good:jump=absf(sin(12.*u))*exp(-u*2.8)
        var bird:=pairs[i]
        bird.position=Vector3(.745*sign0,.18+.228*jump+.016*bob,.0)
        bird.rotation=Vector3(.421 if missed else -.044*bob,
            -sign0*(.213+.112*bob),sign0*(-.145+.349*bow-.306*raise0+.143*jump+.033*bob))
        wings[i].rotation.z=sign0*(raise0*.451+(.6+.426*sin(clock*21.))*jump+.135*bob)
        pulse=maxf(pulse,bow)
    snare.position.y=.435-.066*pulse-.102*pop
    snare.scale=Vector3(1.+pulse*.091,1.-pulse*.167,1.+pulse*.091)
    accent.visible=call>.02 or good and u<.41
    accent.position=Vector3(.0,.855+pop*.264,.079)
    accent.rotation.z=(u*7.8 if good else -.206)
    accent.scale=Vector3.ONE*(maxf(.01,1.-u*2.44) if good else maxf(.001,call))
