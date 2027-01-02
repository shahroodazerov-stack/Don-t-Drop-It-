## The night watch. Eyelids are curved brass shutters. A red flag
## lifts from the crown only while a moving truck can be spotted.
extends "res://play/perch.gd"
const NECK:=Color("8f4939")
const BARK:=Color("603447")
const DUSK:=Color("364164")
const ROSE:=Color("df6946")
const IVORY:=Color("ffefbb")
const GLASS:=Color(.99,.826,.288,.158)
const LID:=Color("c66242")
const ALERT:=Color(1.,.273,.17,.3)
var bird:Node3D
var head:Node3D
var lids:Array[MeshInstance3D]=[]
var wings:Array[MeshInstance3D]=[]
var pupils:Array[MeshInstance3D]=[]
var sign0:MeshInstance3D

func seat()->Vector2:
    return Vector2(.247,.688)

func assemble()->void:
    name="NightWatch"
    bird=Node3D.new()
    bird.name="Clockwork"
    add_child(bird)
    head=Node3D.new()
    head.name="Watch"
    bird.add_child(head)
    var t:=Tin.new()
    t.oval(Y*.348,Vector3(.392,.438,.321),BARK,14,8)
    t.oval(Y*.33+Z*.125,Vector3(.313,.346,.218),IVORY,12,8)
    for i in 2:
        var side:=1. if i else -1.
        t.oval(Vector3(.146*side,.089,.0),Vector3(.126,.084,.109),Tin.BRASS)
        for j in 3:
            var x:=.151*side+(j-1.)*.053
            t.rod(Vector3(x,.106,.049),Vector3(x,.077,.127),.03,Tin.HONEY,6)
            t.rod(Vector3(x,.077,.127),Vector3(x,-.013,.129),.032,Tin.HONEY,7,.023)
        var feathers:=Tin.new()
        for j in 4:
            var p:=Vector3(side*(.09+j*.021),-.264+j*.056,-.014)
            var hue:Color=[DUSK,BARK,NECK,ROSE][j]
            feathers.oval(p,Vector3(.119,.218,.199),hue,10,6,Basis(Z,.3*side))
        wings.append(feathers.fit(bird,"Wing",Vector3(.325*side,.513,.016)))
    for i in 2:
        for k in 3-i:
            var x:=float(k-1+i*.5)*.151
            var spot:=Vector3(x,.37-i*.11,.344-x*x*1.14)
            for side:float in [-1.,1.]:
                t.rod(spot-Y*.035,spot+X*side*.046+Y*.012,.013,NECK,6,.022)
    t.fit(bird,"Bib")
    t=Tin.new()
    t.oval(O,Vector3(.544,.361,.329),NECK,16,10)
    for i in 2:
        var side:=1. if i else -1.
        var p:=X*.218*side
        # Tufts, goggles, cheek and a raised brow.
        t.rod(p+Y*.082,Vector3(.498*side,.418,-.094),.196,BARK,10,.022)
        t.rod(p+Y*.126,Vector3(.396*side,.385,.017),.126,ROSE,8,.011)
        t.oval(p+Z*.163,Vector3(.271,.293,.134),IVORY,12)
        t.ring(p+Z*.254,.217,.061,.166,Tin.WOOD,20)
        t.ring(p+Z*.349,.211,.035,.04,RIM,24)
        t.oval(p+Z*.31,Vector3(.193,.193,.097),GLASS,14)
        t.oval(p+Y*.234+Z*.187,Vector3(.197,.067,.097),DUSK,10,6,Basis(Z,.3*side))
        var pupil:=Tin.new()
        pupil.oval(O,Vector3(.119,.131,.047),BLACK,12,7)
        pupil.bulb(Vector3(-.054,.053,.044),.04,Tin.WHITE)
        pupil.bulb(Vector3(.049,-.028,.042),.021,Tin.CREAM)
        pupils.append(pupil.fit(head,"Pupil",p+Z*.391))
        var lid:=Tin.new()
        lid.oval(O,Vector3(.216,.214,.077),LID,16,7)
        for j in 8:
            var a:=(j-4.)*.038
            var b:=a+.038
            lid.rod(Vector3(a,a*a*2.6-.034,.082),Vector3(b,b*b*2.6-.034,.082),.014,BLACK,6)
        lids.append(lid.fit(head,"Shutter",p+Z*.45))
    t.rod(Vector3(.0,-.12,.304),Vector3(.0,-.259,.431),.084,Tin.BRASS,7,.016)
    t.rod(Vector3(.0,-.124,.35),Vector3(.0,-.193,.477),.076,Tin.HONEY,8,.014)
    t.rod(Y*.266,Y*.353,.068,Tin.BRASS)
    t.fit(head,"Tufts")
    t=Tin.new()
    t.rod(O,Y*.273,.033,RIM)
    t.rod(Y*.249-Z*.036,Y*.249+Z*.036,.179,Tin.CHERRY,17)
    t.rod(Y*.249+Z*.035,Y*.249+Z*.05,.156,ALERT,17)
    t.block(Vector3(.0,.249,.068),Vector3(.23,.076,.039),Tin.LIGHT)
    sign0=t.fit(head,"Stop",Y*.33)

func tick(d,rig,clock:float)->void:
    place(rig)
    var q=d.twist.errand
    var when:=age(d)
    var safe:bool=when<1.9 and last(d).success
    var seen:bool=when<.91 and not safe
    var alert:float=q.clock-q.opening_time()
    var awake:=smoothstep(-.127,.013,alert)
    if q.clock<.0:awake=1.-smoothstep(.0,.316,when)
    var wait0:=.0 if q.clock<.0 else 1.-awake
    var sense:=clampf(.0 if q.clock<.0 else q.clock/q.opening_time(),.0,1.)
    var fluff:=sin(clock*4.12)
    var jerk:=puff(when,3.7)
    var breathe:=fluff*.022
    var look:=sin(clock*6.14)*awake
    if seen:look*=.16
    bird.scale=Vector3(1.-breathe,1.+breathe+.059*awake+.109*jerk+.038*sense,1.)
    head.position=Y*(.654+awake*.114+breathe+jerk*.242)
    head.rotation=Vector3(.328*(1.-awake)-.104,.381*look,.147*fluff*(1.-awake))
    head.rotation.z+=wait0*sin(q.clock*19.)*.201*sense
    if seen:head.rotation.z+=jerk*.512
    sign0.scale=Vector3.ONE*maxf(.001,awake)
    sign0.visible=awake>.01
    for i in 2:
        var side:=1. if i else -1.
        var blink:=maxf(awake,(1.+sin(clock*15.+i))*wait0*sense*.141)
        lids[i].scale.y=maxf(.004,1.-blink)
        lids[i].position.y=.227*blink
        lids[i].visible=blink<.987
        pupils[i].position.x=.218*side+.053*look
        wings[i].rotation.z=side*(.105+breathe+wait0*sense*(1.+sin(clock*22.))*.42+awake*.781+absf(jerk)*(1.4 if safe else 3.))
