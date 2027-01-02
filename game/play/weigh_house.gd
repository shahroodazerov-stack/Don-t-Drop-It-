## The launch manifest is weighed a piece at a time. The gantry only
## travels with the hook taut, and the turntable waits for the return.
extends "res://play/workshop.gd"
const SPANS:={"Weigh station":Vector2(9.538,5.79)}
const TABLE:=Vector3(3.803,.093,-.171)
const WEIGH:=Vector3(-5.551,.0,-.171)
const IDLE:=TABLE-X*3.562+Y*.03
const SUN:=Color("ffac26")
const GRAY:=Color("a0aebe")
const INK:=Color("253147")
const CYAN:=Color("32988c")
const BERRY:=Color("c53c35")
const FLARE:=Color(.981,.583,.127,.216)
const CHALK:=Color("fff0bb")
const HEIGHT:=5.176
const LOAD:=.977
const LOOP:=5.431
var gauge:Dictionary
var deck:Dictionary
var clerk:Actor
var boxes:Array[Dictionary]=[]
var trays:Array[Node3D]=[]
var magnet:Node3D
var rope:Node3D
var lamps:MultiMesh
var pigeon:Node3D
var ride:Node3D
var head:Node3D
var sprung:=-10.

func dress()->void:
    dye=Color("404c62")
    path(-2.197,1.86)
    gauge=anchor(1493,WEIGH)
    gauge.attached=true
    deck=anchor(1220,TABLE,.948)
    deck.driven=true
    deck.attached=true
    # Four tie-downs meet at a steel cap. All trays share a lifting
    # height, even the one with a very short (and noisy) passenger.
    var crate0:=Tin.new()
    crate0.block(Y*.066,Vector3(1.929,.133,1.922),SUN)
    for i in 4:
        var side:=Basis(Y,TAU*i/4.)
        var p:=side*Vector3(.927,.127,.92)
        var q:=p+Y*1.149
        crate0.rod(p,q,.051,GRAY)
        crate0.rod(q,Y*1.753,.043,INK,6)
    crate0.rod(Y*1.694,Y*1.773,.344,INK,12)
    crate0.rod(Y*1.771,Y*1.845,.274,GRAY,12)
    for i in 4:
        var tray:=crate0.fit(lot,"Pallet")
        trays.append(tray)
        var spec:=put([151,145,152,146][i],.0,.0,LOAD,1.)
        spec.attached=true
        var record:Dictionary=town.db.assets[spec.id]
        spec.mount=-(Library.vector(record.minimum)+dimensions(spec.id)*Vector3(.5,.0,.5))*LOAD+Y*.141
        boxes.append(spec)
    var d:=Tin.new()
    d.oval(Y*.669,Vector3(.438,.299,.339),SUN)
    d.rod(Y*.712,Y*.798,.416,CHALK,12)
    ride=d.fit(trays[2],"Express")
    d=Tin.new()
    d.oval(O,Vector3(.381,.334,.332),Tin.HONEY)
    for s:float in [-1.,1.]:
        var p:=Vector3(s*.139,.0,.321)
        d.bulb(p,.089,INK)
        d.bulb(p+Vector3(-.029,.057,.067),.023,CHALK)
    d.oval(Vector3(.0,-.119,.341),Vector3(.224,.076,.196),BERRY)
    d.rod(Y*.22,Y*.26,.429,CYAN,12)
    d.bulb(Y*.229,.247,CYAN)
    d.bulb(Y*.484,.072,BERRY)
    head=d.fit(ride,"Passenger",Y*1.021)
    var motor:=Vector3(-2.603,HEIGHT,-.171)
    for s:float in [-1.,1.]:
        var base:=Vector3(motor.x,.0,-.171+s*2.274)
        g.block(base+Y*.076,Vector3(1.081,.159,1.021),INK)
        g.block(base+Y*(HEIGHT*.5),Vector3(.464,HEIGHT,.479),BERRY)
        g.block(base+Y*1.188,Vector3(.506,1.781,.522),INK)
        for j in 4:
            g.block(base+Vector3(.0,.603+j*.427,.277),Vector3(.478,.184,.033),SUN,Basis(Z,-.48))
        g.rod(base+Y*3.021,motor,.092,CHALK)
        g.rod(base+Y*HEIGHT,motor+Y*.709,.132,INK)
    var rail:=Vector3(-2.633,HEIGHT,-.171)
    g.block(rail,Vector3(8.244,.32,.654),BERRY)
    g.block(rail+Y*.207,Vector3(8.395,.11,.731),CHALK)
    g.block(rail+Y*.341,Vector3(8.286,.225,.367),INK)
    for j in 8:
        g.rod(rail+X*(j-4.)+Y*.411,rail+X*(j-3.5)+Y*.958,.051,CHALK)
        g.rod(rail+X*(j-3.5)+Y*.958,rail+X*(j-3.)+Y*.411,.051,GRAY)
    g.block(rail+Y*1.016,Vector3(8.261,.18,.387),BERRY)
    d=Tin.new()
    d.block(O,Vector3(1.01,.443,.823),INK)
    d.block(-Y*.04,Vector3(.924,.307,.834),SUN)
    for s:float in [-1.,1.]:
        d.rod(X*s*.241+Z*.356,X*s*.241+Z*.496,.147,INK,10)
        d.bulb(X*s*.241+Z*.503,.063,FLARE)
    d.block(Vector3(.0,.211,.637),Vector3(.986,.083,.662),CYAN)
    magnet=d.fit(lot,"Shuttle")
    d=Tin.new()
    for s:float in [-1.,1.]:
        d.rod(X*s*.109,X*s*.109+Y,.032,INK)
    rope=d.fit(lot,"Line")
    _gauge()
    clerk=helper(1070,-4.074,3.144,-.316,"lookout")
    helper(1068,-7.818,2.348,.621,"gasp")
    # The pigeon has found the one spot where it can enjoy the ride.
    pigeon=animal(1060,O,.0,1.827)

func _gauge()->void:
    var hub:=TABLE+Y*.043
    g.rod(hub,hub+Y*.367,.926,INK,18)
    g.rod(hub+Y*.281,hub+Y*.476,.738,SUN,18)
    g.rod(hub+Y*.394,hub+Y*2.173,.183,INK)
    var p:=hub+Y*2.707
    g.rod(p-Z*.29,p+Z*.29,1.442,BERRY,24)
    g.rod(p+Z*.289,p+Z*.345,1.32,CHALK,24)
    g.rod(p+Z*.344,p+Z*.38,1.242,INK,24)
    g.block(p+Z*.397,Vector3(.144,1.289,.146),CHALK)
    g.block(p+Z*.397+Y*.646,Vector3(1.297,.104,.146),CHALK)
    g.block(p+Z*.397-Y*.611,Vector3(.826,.142,.146),CHALK)
    for side:float in [-1.,1.]:
        var high:=p+Vector3(side*.669,.677,.406)
        var low:=high-Y*.922
        for i:float in [-1.,1.]:
            g.rod(high,low+X*i*.367,.036,CHALK)
        g.rod(low-Y*.21,low,.167,SUN,12,.414)
    var star:=Tin.new()
    star.bulb(O,.103,FLARE)
    lamps=_many(star,"Readout",24)
    for i in 24:
        var a:=TAU*i/24.
        lamps.set_instance_transform(i,Transform3D(Basis.IDENTITY,p+Vector3(-sin(a)*1.397,-cos(a)*1.397,.288)))

func move(t:float,hail:bool,_view:Vector3)->void:
    if not gauge.has("node"):return
    if hail:sprung=t
    var time:=fposmod(t,LOOP)
    var slot:=floori(t/LOOP)%4
    var turn:=(slot+smoothstep(4.144,LOOP,time))*PI*.5
    var across:=smoothstep(.531,1.39,time)-smoothstep(2.741,3.631,time)
    var position0:=IDLE.lerp(WEIGH+Y*.264,across)
    var rise:=smoothstep(.0,.543,time)-smoothstep(1.342,1.798,time)+smoothstep(2.389,2.804,time)-smoothstep(3.581,4.106,time)
    var mass:=smoothstep(1.727,1.832,time)-smoothstep(2.387,2.513,time)
    var amount:float=mass*[.993,.574,.263,.771][slot]
    var load0:=position0+Y*(1.844*rise-.052*amount)
    var grip:=load0+Y*1.844
    grip.y+=.931*(smoothstep(4.132,4.568,time)-smoothstep(4.981,LOOP,time))
    magnet.position=Vector3(grip.x,HEIGHT-.327,grip.z)
    rope.transform=Transform3D(Basis.IDENTITY.scaled(Vector3(1.,magnet.position.y-grip.y,1.)),grip)
    Motion.pose(gauge.node,town.db.assets[1493],"Pan",-.052*amount)
    Motion.pose(gauge.node,town.db.assets[1493],"Needle",-198.*amount)
    Motion.pose(deck.node,town.db.assets[1220],"Span",rad_to_deg(turn))
    for i in 4:
        var b:=Basis(Y,turn-i*PI*.5)
        var where:=TABLE+b*(IDLE-TABLE)
        if i==slot and time<4.144:where=load0
        trays[i].transform=Transform3D(b,where)
        var axis:=b.scaled(Vector3.ONE*LOAD)
        boxes[i].node.transform=lot.transform*Transform3D(axis,where+b*boxes[i].mount)
    var hop:=clampf((t-sprung)*1.103,.0,1.)
    pigeon.position=magnet.position+Y*(.263+hop*(1.-hop)*3.99)+Z*.706
    town.wildlife.cycle(pigeon,fposmod(t*.916,1.))
    head.rotation.y=sin(2.33*t)*.81
    head.position.y=1.047+.114*sin(7.74*t)+.173*amount
    lamps.visible_instance_count=roundi(amount*24.)
    clerk.turn=Vector2(-.43*across,.226*rise)
    if amount>.779:clerk.mood="Gasp"
