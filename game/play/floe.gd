## A fishing hole on each bank. A missed comet skips across to the far
## seal. Caught fish go on swimming in the bowl, including at the finish.
extends Node3D
const Animals:=preload("res://inspection/animals.gd")
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const RIM:=Color("84d0e0")
const FROST:=Color("ddf5fa")
const MOSS:=Color("346576")
const BERRY:=Color("b83747")
const LEMON:=Color(1.,.785,.119,.129)
const LIGHT:=Color(1.,.973,.79,.082)
const KERB:=5.36
const HEIGHT:=1.66
var stop:Dictionary
var seals:Array[Node3D]=[]
var poses:Array[Vector3]=[]
var hats:Array[Node3D]=[]
var fish:Node3D
var animals:Animals
var wreath:MeshInstance3D
var timer:MeshInstance3D
var pool:Node3D
var spot:=O
var rocked:=false
var phase:=.0
var slot:=0

func build(d,rig,life:Animals,place:Dictionary)->void:
    animals=life
    stop=place
    name="FishingHole"+str(stop.n+1)
    var r=d.route
    var bowl:Vector3=rig.to_local(rig.cargo.to_global(rig.cargo_center))
    var f:Transform3D=r.frame(stop.s+bowl.z,.0)
    transform=Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z),f.origin)
    spot=X*(stop.x-bowl.x)
    pool=Node3D.new()
    pool.name="Ice"
    add_child(pool)
    var g:=Tin.new()
    for i in 2:
        var side:float=stop.side*(2.*i-1.)
        var p:=X*side*KERB
        _pond(g,p,side)
        var seal:=animals.animal(1057)
        pool.add_child(seal)
        var feet:=p+Y*.19+Z*.092
        poses.append(feet)
        seals.append(seal)
        hats.append(_cap(seal,stop.n*2+i))
        _seal(i,.0,.0,.0)
    g.fit(pool,"FrozenOver")
    _hoop()
    fish=animals.animal(1050)
    add_child(fish)
    hide()

func _pond(g:Tin,at:Vector3,side:float)->void:
    g.rod(at-Y*.653,at+Y*.061,1.94,MOSS,14,1.876)
    g.rod(at+Y*.047,at+Y*.154,1.886,RIM,14,1.767)
    g.rod(at+Y*.147,at+Y*.177,1.76,FROST,14,1.736)
    g.rod(at+Y*.172,at+Y*.188,1.341,Tin.BLUE,15,1.285)
    g.rod(at+Y*.18,at+Y*.2,1.12,Tin.DEEP,15,1.063)
    for j in 9:
        var a:float=TAU*(j*.111+.093*stop.n)
        var rim:=at+Vector3(sin(a)*1.537,.179,cos(a)*1.556)
        if j%4:
            g.oval(rim,Vector3(.174,.114,.376),FROST,7,4,Basis(Y,a+PI*.5))
        else:g.block(rim,Vector3(.319,.191,.316),RIM,Basis(Y,a))
    var marker:=at+Vector3(side*1.206,.181,-.973)
    g.rod(marker,marker+Y*1.673,.082,Tin.DEEP,7,.061)
    for k in 4:
        var band:=marker+Y*(.391*k+.148)
        g.rod(band,band+Y*.162,.084,Tin.CREAM,7)
    g.bulb(marker+Y*1.692,.126,Tin.HONEY)
    g.cut(PackedVector2Array([Vector2(.0,.22),Vector2(.962*side,.0),
        Vector2(.0,-.269)]),marker+Y*1.366,1.,.058,BERRY,Tin.CHERRY)

func _cap(seal:Node3D,id:int)->Node3D:
    var tint:Color=[BERRY,Tin.HONEY,Tin.PINE,Tin.RED,Tin.BLUE,Tin.CHERRY,Tin.BRASS,Color("874769")][id]
    var g:=Tin.new()
    # The neckerchief is tied at one ear. The last pair wear both their
    # caps down over their eyes, so they have to tip their noses up.
    g.rod(Vector3(.0,.435,.341),Vector3(.0,.606,.341),.31,tint,12,.282)
    g.rod(Vector3(.0,.541,.341),Vector3(.0,.579,.341),.306,Tin.WHITE,12,.291)
    for bend in [-1.,1.]:
        var tied:=Vector3(-.22,.57,.24)
        g.rod(tied,tied+Vector3(-.172,.105*bend,-.41),.076,tint,7,.084)
    g.fit(seal,"Scarf")
    var head:Node3D=seal.find_child("Head",true,false)
    g=Tin.new()
    g.oval(Y*.005,Vector3(.232,.183,.212),tint,11)
    g.rod(Y*-.061,Y*.035,.248,tint,12,.242)
    g.rod(Y*-.025,Y*.013,.251,Tin.CREAM,12,.248)
    g.bulb(Vector3(.0,.207,-.033),.083,Tin.CREAM)
    var cap:=g.fit(seal,"Woolly",Vector3(.0,.885-(.07 if id>5 else .0),.413))
    cap.reparent(head)
    cap.rotation.z=.223*(-1. if id%2 else 1.)
    return cap

func _hoop()->void:
    var g:=Tin.new()
    var flat:=Basis(X,-PI*.5)
    g.pose=Transform3D(flat,O)
    # Alternating dark and light quarters read equally well on packed
    # snow and on an ice patch. The outside ring is the moving hand.
    g.ring(O,1.279,.332,.035,Tin.DEEP,28)
    for j in 28:
        var a:=TAU*j/28.
        var b:=TAU*(j+1.)/28.
        var u:=Vector3(sin(a),cos(a),.0)
        var v:=Vector3(sin(b),cos(b),.0)
        g.panel(u*1.21+Z*.024,u*1.024+Z*.024,v*1.024+Z*.024,v*1.21+Z*.024,
            BERRY if j%7<3 else LIGHT)
    wreath=g.fit(pool,"Hoop",spot+Y*.06)
    g=Tin.new()
    g.pose=Transform3D(flat,O)
    g.ring(O,1.364,.184,.041,Tin.DEEP,28)
    g.ring(Z*.037,1.312,.091,.042,LEMON,28)
    for i in 4:
        var a:=PI*.5*i
        var p:=Vector3(sin(a),cos(a),.06)
        g.bulb(p*1.269,.109,LIGHT)
    timer=g.fit(pool,"Closing",spot+Y*.124)
    wreath.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    timer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _seal(i:int,t:float,push:float,dive:float)->void:
    var seal:=seals[i]
    var side:float=stop.side*(2.*i-1.)
    animals.cycle(seal,phase*.86+i*.31)
    var rock:=sin(t*4.+i*2.+stop.s)*.036
    var turn:=Basis(Y,-side*1.23)*Basis(X,-.215-.492*push-rock+.533*dive)
    var p:=poses[i]+Y*(.109+.359*push-.419*dive+rock)+X*side*(.23*dive-.112*push)
    seal.transform=Transform3D(turn.scaled(Vector3.ONE*1.364),p)
    hats[i].rotation.z=side*(.144+push*.259+dive*.154)

func _nose(i:int)->Vector3:
    return seals[i].transform*Vector3(.0,.821,.809)

func _swim(rig,t:float)->void:
    if not is_instance_valid(rig.cargo):return
    var a:=t*1.02+slot*TAU*.25
    var p:=Vector3(.347*sin(a),.43+.074*slot+.043*sin(a*3.),.357*cos(a))
    fish.global_transform=rig.cargo.global_transform*Transform3D(
        (Basis(Y,a+PI*.5)*Basis(X,sin(5.*a)*.17)).scaled(Vector3.ONE*.633),p)
    animals.cycle(fish,phase)

func tick(d,rig,fx,mixer,t:float,dt:float)->void:
    var q=d.twist.errand
    var gap:float=stop.s-d.s
    pool.visible=gap<79. and gap> -35.
    visible=pool.visible or stop.success
    if not visible:return
    phase=t+stop.s*.027
    var flying:bool=stop.release>=0.
    var after:float=d.time-stop.time if stop.hit else .0
    var u:float=clampf(1.-q.splash_in(stop)/stop.tempo,.0,1.)
    var crossed:bool=stop.hit and not stop.success
    var splash:=smoothstep(.049,.529,after)
    var dive:=smoothstep(.194,.682,after)
    var ready:float=clampf(1.-(gap-q.CAST)*.113,.0,1.) if not flying else .0
    var launch:=sin(u*PI*3.)*(1.-smoothstep(.11,.31,u))
    var clap:=sin(after*15.)*exp(-after*1.265)
    if pool.visible:
        _seal(0,t,launch+.27*clap,.49*ready)
        _seal(1,t,.42*clap,dive*(.38 if crossed else .0))
        wreath.visible=not stop.hit
        timer.visible=flying and not stop.hit
        timer.scale=Vector3.ONE*lerpf(1.968,1.,u)
    if not stop.hit:rocked=false
    if stop.success and after>.107:
        if not rocked:
            slot=maxi(0,q.good-1)
            rocked=true
        _swim(rig,t)
        return
    if not flying:
        fish.position=_nose(0)+Y*(.255+.298*absf(sin(phase*4.39)))
    else:
        var goal:=spot+Y*HEIGHT
        var release:=Vector3(-stop.side*(KERB-1.),1.75,.419)
        var origin:=(_nose(0)+Y*.25).lerp(release,smoothstep(.0,.212,u))
        if stop.success and is_instance_valid(rig.cargo):
            goal=to_local(rig.cargo.to_global(Y*1.094))
        elif not stop.hit and u>.748 and q.under_ring(stop) and is_instance_valid(rig.cargo):
            var landing:Vector3=rig.cargo.to_global(Y*1.064)+d.frame.basis.z*d.v*q.splash_in(stop)
            if landing.distance_to(to_global(goal))<3.7:
                goal=goal.lerp(to_local(landing),smoothstep(.748,1.,u))
        fish.position=origin.lerp(goal,u)+Y*(12.671*u*(1.-u))
        if crossed:
            fish.position=goal.lerp(_nose(1)+Y*.253,splash)+Y*(3.746*splash*(1.-splash))
            fish.position.y+=absf(sin(maxf(.0,after-.529)*4.))*.242
        if stop.success:fish.position.y-=smoothstep(.0,.107,after)*.532
    var spin:float=clampf((u-.037)*1.123,.0,1.)
    var pitch:float=lerpf(-.871,1.1,spin) if flying else sin(phase*5.1)*.126
    if stop.hit:pitch=lerpf(1.1,.0,smoothstep(.0,.31,after))
    var ready_to_land:=smoothstep(.72,.965,u)
    var shrink:=smoothstep(.0,.099,after) if stop.success else .0
    var size:=lerpf(2.21+sin(PI*u)*.62,.63,shrink)
    fish.basis=(Basis(Y,stop.side*1.415)*Basis(X,pitch)*Basis(Z,spin*TAU)).scaled(Vector3.ONE*size)
    animals.cycle(fish,phase*(2.5 if flying else 1.4))
    if not rocked and stop.hit:
        rocked=true
        slot=maxi(0,q.good-1)
        if stop.success:
            fx.fling(fish.global_position,true,10)
            if mixer:mixer.play(&"splash",-6.,1.4)
    if flying and not stop.hit and ready_to_land<1.:
        var droplets:int=fx.pulses(dt,17.)
        if droplets:fx.fling(fish.global_position,true,droplets)
