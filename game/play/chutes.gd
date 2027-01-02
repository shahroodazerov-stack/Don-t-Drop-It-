## A little aerial ropeway for moving timber and pay packets. Built in the
## driver's frame. +Z looks at the chase camera. The hanger stays on the far
## side of the skip so a parcel has room to clear the near edge.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const TAR:=Color("302836")
const WEB:=Color("4d4f52")
const SPRUCE:=Color("97552e")
const COPPER:=Color("db6133")
const OAT:=Color("ffc967")
const LAPIS:=Color("28648b")
const VERD:=Color(.235,.995,.754,.061)
const PALE:=Color(.999,.936,.696,.11)
const PITCH:=4.52
const FLIGHT:=.63
var site:Dictionary
var side:=1.
var timber:=true
var trolley:Node3D
var tub:MeshInstance3D
var wheels:Array[MeshInstance3D]=[]
var lens:Array[MeshInstance3D]=[]
var pointer:MeshInstance3D
var check:MeshInstance3D
var steady:MeshInstance3D
var load0:MeshInstance3D
var home:=Transform3D.IDENTITY
var sent:=false
var landed:=false

func _along(r,s:float)->Transform3D:
    var f:Transform3D=r.frame(s,side*(r.width(s)+1.47))
    return Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z),f.origin-position)

func build(d,stop:Dictionary)->void:
    site=stop
    side=site.side
    timber=d.job.cargo==277
    name="Cable"+str(site.n+1)
    var r=d.route
    var q=d.twist.errand
    position=r.at(site.s)
    var g:=Tin.new()
    var before:=O
    var limit:=int(q.RAIL)+6
    for i in limit+1:
        var frame:=_along(r,site.s-2.+i)
        var now:=frame*(Y*PITCH)
        g.pose=Transform3D.IDENTITY
        if i:
            g.rod(before,now,.069,TAR,6)
            g.rod(before-Y*.225,now-Y*.225,.031,WEB,6)
        before=now
        if i%(limit/3)==0:
            g.pose=frame
            _trestle(g,i==0 or i==limit)
    g.fit(self,"Cable")
    trolley=Node3D.new()
    trolley.name="Hanger"
    add_child(trolley)
    trolley.transform=_along(r,site.s)
    _bogie()
    _basket()
    _load()
    hide()

func _trestle(g:Tin,end:bool)->void:
    var p:=X*side*1.63
    var h:=Y*(PITCH+.82)
    var pigment:=SPRUCE if timber else LAPIS
    var rim:=Tin.HONEY if timber else COPPER
    for z:float in [-1.,1.]:
        g.rod(p+z*Z*1.22-Y*4.,p+h,.159,pigment,7,.116)
        var foot:=p+z*Z*.69
        g.rod(foot-Y*.598,foot+Y*.43,.235,TAR,8,.212)
        g.rod(foot+Y*.43,foot+Y*.55,.221,rim,8)
    for i in 4:
        var at:=float(i)*1.28
        var width:=(h.y-at)*.26+.232
        g.block(p+Y*at,Vector3(.24,.179,width),pigment)
        g.rod(p+Y*(at-.035)+Z*(.5*width-.097),p+Y*(at+1.24)-Z*(.5*width-.255),.081,rim,6)
    g.rod(p+Y*(PITCH-1.37),h+side*X*.52,.106,pigment,7)
    g.block(h+side*X*.656,Vector3(2.636,.265,.305),pigment)
    g.block(h-side*X*.622,Vector3(.229,.306,.336),rim)
    g.rod(h,p+Y*(PITCH+.776),.065,rim,6)
    # The cable hangs off a porcelain shoe, leaving the lane side open.
    g.rod(h+side*X*.383,Y*PITCH+side*X*.383,.075,WEB,7)
    g.rod(Y*(PITCH-.113),Y*(PITCH-.113)+side*X*.388,.112,WEB,7)
    for i in 3:
        var top:=h+side*X*.383-Y*(.228+i*.114)
        g.rod(top,top+Y*.069,.146,Tin.CREAM,8)
    if not end:return
    g.rod(h,h+Y*1.28,.056,TAR,8)
    g.bulb(h+Y*1.345,.108,Tin.HONEY)
    g.cut(PackedVector2Array([Vector2(0.,.389),Vector2(1.144*side,.29),
        Vector2(.821*side,.017),Vector2(1.183*side,-.284),Vector2(0.,-.344)]),
        h+Y*.84,1.,.065,Tin.RED)

func _bogie()->void:
    var g:=Tin.new()
    var h:=Y*PITCH
    var arm:=X*side*.935
    for z:float in [-.627,.627]:
        var hub:=h+Y*.28+Z*z
        g.rod(hub,hub+arm,.082,WEB)
        g.rod(hub+arm,arm+Y*3.14,.108,Tin.HONEY)
        g.rod(arm+Y*3.14,arm+Y*1.517+Z*z*1.526,.103,Tin.HONEY)
        var wheel:=Tin.new()
        wheel.rod(X*-.125,X*.125,.293,TAR,12)
        for a:float in [-1.,1.]:
            wheel.rod(X*.116*a,X*.155*a,.249,Tin.RED,12)
            for k in 3:
                wheel.block(X*.164*a,Vector3(.035,.464,.05),Tin.CREAM,Basis(X,PI*k/3.))
            wheel.rod(X*.16*a,X*.207*a,.091,Tin.BRASS,8)
        wheels.append(wheel.fit(trolley,"Runner",hub))
    g.block(arm+Y*3.126,Vector3(.266,.226,.451),TAR)
    g.rod(X*side*.911+Y*1.553-Z*1.121,X*side*.911+Y*1.553+Z*1.121,.135,WEB)
    g.fit(trolley,"Arm")

func _basket()->void:
    var g:=Tin.new()
    var pigment:=Tin.RED if timber else LAPIS
    # Flared boards on the mill carts, riveted iron for the miners.
    g.block(Y*-.485,Vector3(1.461,.19,2.1),TAR)
    for j:float in [-1.,1.]:
        var plate:=Z*1.064*j
        g.cut(PackedVector2Array([Vector2(-.742,-.54),Vector2(.742,-.54),
            Vector2(1.024,.645),Vector2(-1.024,.645)]),plate,1.,.142,pigment,TAR)
        g.block(plate+Y*.585,Vector3(2.119,.161,.194),Tin.HONEY)
        g.block(plate-Y*.47,Vector3(1.615,.108,.181),WEB)
        for i in 3:
            var p:=plate+Y*(.411*i-.32)+X*j*(.67+i*.098)+Z*.102
            g.bulb(p,.066,OAT)
            g.bulb(p-2.*X*j*(.67+i*.098),.066,OAT)
        for i in 3:
            var rise:=.335*i-.278
            var p:=Vector3(j*(.741+.086*i),rise,0.)
            g.block(p,Vector3(.147,.322,2.194),SPRUCE if timber else pigment,Basis(Z,-j*.241))
        g.block(X*j*.952+Y*.574,Vector3(.181,.17,2.355),Tin.HONEY)
        for k:float in [-.71,.71]:
            g.block(Z*k+X*j*.894,Vector3(.097,1.156,.179),TAR,Basis(Z,-j*.239))
            g.bulb(Z*k+Y*.258+X*j*.994,.078,Tin.HONEY)
    g.block(Z*1.165+Y*.056,Vector3(1.143,.915,.084),TAR)
    g.block(Z*1.21+Y*.056,Vector3(1.,.794,.04),Tin.DEEP)
    for i in 3:
        var at:=Z*1.243+Y*.521+X*(i-1)*.34
        g.rod(at,at+Z*.081,.146,TAR,10)
    tub=g.fit(trolley,"Skip",Y*1.62)
    for i in 3:
        g=Tin.new()
        g.bulb(O,.121,VERD)
        lens.append(g.fit(tub,"Pin",Z*1.319+Y*.521+X*(i-1)*.34))
    var front:=Z*1.267+Y*.039
    g=Tin.new()
    g.cut(PackedVector2Array([Vector2(-.389,.008),Vector2(.0,.349),
        Vector2(.389,.008),Vector2(.159,.008),Vector2(.159,-.305),
        Vector2(-.159,-.305),Vector2(-.159,.008)]),O,1.,.052,PALE)
    pointer=g.fit(tub,"Arrow",front)
    g=Tin.new()
    g.cut(PackedVector2Array([Vector2(-.39,-.015),Vector2(-.268,.141),Vector2(-.107,.014),
        Vector2(.258,.32),Vector2(.411,.148),Vector2(-.112,-.284)]),O,1.,.065,VERD)
    check=g.fit(tub,"InPlace",front)
    g=Tin.new()
    for k:float in [-.128,.128]:
        g.block(Y*k,Vector3(.653,.14,.072),PALE)
    steady=g.fit(tub,"Match",front)

func _load()->void:
    var g:=Tin.new()
    if timber:
        for offset:Vector2 in [Vector2(-.25,.0),Vector2(.25,.0),Vector2(0.,.414)]:
            var p:=Vector3(offset.x,offset.y,.0)
            g.rod(p-Z*.93,p+Z*.93,.249,SPRUCE,11)
            g.rod(p+Z*.928,p+Z*.949,.207,OAT,11)
            g.rod(p+Z*.946,p+Z*.957,.112,Tin.BRASS,10)
            for sign0 in [-1.,1.]:
                g.rod(p+Z*(.577*sign0-.065),p+Z*(.577*sign0+.065),.265,TAR,11)
    else:
        for i in 3:
            for k in 3-i:
                for j in 2:
                    var p:=Vector3(.378*(k-1.+i*.5),i*.208,.796*(j-.5))
                    g.block(p,Vector3(.359,.187,.761),Tin.HONEY)
                    g.block(p+Y*.09,Vector3(.28,.05,.692),OAT)
                    g.star(p+Z*.39,.075,Tin.BRASS,5,.018)
    load0=g.fit(self,"Consignment")
    load0.hide()

func send(rig)->void:
    home=rig.global_transform
    if is_instance_valid(rig.cargo):
        var top:=Vector3(rig.cargo_center.x,rig.item.minimum[1]+rig.item.size[1]*.87,rig.cargo_center.z)
        home.origin=rig.cargo.to_global(top)
    else:home.origin+=Y*rig.height
    home.origin-=position
    sent=true

func tick(d,rig,fx,mixer,clock:float)->void:
    var gap:float=site.s-d.s
    visible=gap<93. and gap> -73.
    if not visible:return
    var q=d.twist.errand
    var s:float=q.trolley(site)
    trolley.transform=_along(d.route,s)
    for wheel in wheels:wheel.rotation.x=-(s-site.s)/.293
    var after:float=d.time-site.time if site.hit else .0
    var elapsed:float=d.time-site.release if site.release>=0. else .0
    var bump:=maxf(.0,after-FLIGHT)
    var knock:=sin(bump*17.46)*exp(-4.6*bump) if site.success else 0.
    var amount:float=1. if site.success else (.0 if site.hit or q.index!=site.n else q.progress/q.transfer())
    tub.rotation.x=sin(elapsed*6.4)*exp(-1.3*elapsed)*.192+knock*.13
    tub.rotation.z=side*(.036*sin(clock*2.3+site.s)+.24*amount*(1.-smoothstep(.16,.57,after))-.28*knock)
    tub.position.y=1.62-.214*knock
    var cue:String=q.direction(site) if q.index==site.n else ""
    check.visible=site.success or cue=="check"
    steady.visible=cue=="road"
    pointer.visible=cue in ["right","back","up","down"]
    if pointer.visible:
        match cue:
            "up":pointer.rotation.z=.0
            "down":pointer.rotation.z=PI
            "right":pointer.rotation.z=-PI*.5
            "back":pointer.rotation.z=PI*.5
    for i in 3:lens[i].visible=amount>(i+.31)/3.
    load0.visible=site.success
    if not site.success:
        sent=false
        landed=false
        return
    if not sent:send(rig)
    var u:=clampf(after/FLIGHT,0.,1.)
    var dest:=trolley.transform*tub.transform
    dest.origin+=dest.basis.y*(.313+absf(knock)*.335)
    load0.transform=home.interpolate_with(dest,u)
    load0.position+=Y*(6.51*u*(1.-u))
    load0.rotate_object_local(Z,-side*sin(u*PI)*.427)
    load0.scale=Vector3.ONE*lerpf(.562,1.,smoothstep(.0,.343,u))
    if u>=1. and not landed:
        landed=true
        fx.celebrate(load0.global_position,.6,13)
        if mixer:mixer.play(&"thump",-6.,.73 if timber else 1.19)
