## Carry a single apple or orange from the branch, over the lip of the
## chute and down to the packing case. Honk for a second one in a hurry.
extends "res://play/workshop.gd"
const TOP:=Vector3(1.327,1.686,1.417)
const END:=Vector3(-1.38,.956,1.417)
const STEM:=Vector3(.754,2.717,.691)
var first:MeshInstance3D
var second:MeshInstance3D
var picker:Actor
var catch_up:=-1.
var shout:=false

func dress() -> void:
    _bank()
    _ladder()
    _chute()
    _case()
    picker=helper(1087 if town.zone==2 else 1085,1.487,.562,-1.107,"hold",1.34,.958)
    staff[0].call=""
    var fruit:=Tin.new()
    fruit.oval(O,Vector3(.203,.209,.207),dye,10,6)
    fruit.rod(Y*.153,Y*.251+X*.061,.027,BARK)
    fruit.oval(X*.134+Y*.221,Vector3(.137,.042,.078),LIME,7,4,Basis(Z,.302))
    first=fruit.fit(lot,"Picked")
    second=fruit.fit(lot,"Windfall")
    second.hide()
    for p in [first,second]:
        p.visibility_range_end=61.
        p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _bank() -> void:
    var stone:=Color("9f7157") if town.zone==2 else BARK
    g.block(-Y*.686,Vector3(5.49,1.246,3.887),stone.darkened(.16))
    g.block(-Y*.066,Vector3(5.653,.135,4.012),Color("968745") if town.zone!=2 else Color("b59556"))
    for i in 8:
        for n in 3:
            var p:=Vector3((i-3.5)*.691,-.238-.369*n,1.949)
            var col:=stone.lightened(.067*((13*i+17*n)%5))
            g.block(p,Vector3(.674,.346,.095),col)
    # Stakes in the bank and three low clumps of clover.
    for side:float in [-1.,1.]:
        for z:float in [-1.9,1.962]:
            var v:=Vector3(2.686*side,-1.47,z)
            g.rod(v,v+Y*1.928,.111,BARK,7)
            g.rod(v+Y*1.811,v+Y*1.867,.131,Tin.BRASS,7)
    for i in 3:
        var a:=Vector3(-2.369,.18,-1.312+.757*i)
        g.oval(a,Vector3(.544,.236+.136*sin(i),.533),IVY,8,4)
        for n in 4:g.bulb(a+Vector3(.21*cos(n*6.1),.251,.21*sin(n*2.518)),.094,Tin.WHITE if i%2 else Tin.HONEY)
    town.ground_shade.oval(site.center,site.frame,Vector2(4.619,3.12),.81)

func _ladder() -> void:
    for s:float in [-1.,1.]:
        var heel:=Vector3(2.253,.0,.455+s*.58)
        var head:=heel-X*1.042+Y*2.317
        g.rod(heel-Y*.147,head,.083,REED,7)
        g.rod(head-Y*.267,heel-X*1.61,.071,BARK,7)
        g.rod(head-Y*.192,head+Y*.033,.092,Tin.RED)
        g.bulb(head,.091,Tin.HONEY)
        g.rod(heel+Y*.269-X*.119,heel+Y*.269-X*1.561,.039,IRON,6)
        for n in 4:
            var pin:=heel.lerp(head,.154+n*.137)
            g.bulb(pin+Z*s*.04,.071,BARK)
    for i in 4:
        var p:=Vector3(2.083-.148*i,.334+i*.328,.457)
        g.block(p,Vector3(.172,.079,1.174),REED)
    g.block(Vector3(1.486,1.267,.451),Vector3(1.331,.146,1.421),PUTTY)
    g.block(Vector3(1.486,1.267,1.161),Vector3(1.36,.158,.127),IVY)

func _chute() -> void:
    var slope:=atan2(TOP.y-END.y,TOP.x-END.x)
    var p:=TOP.lerp(END,.5)
    var length0:=TOP.distance_to(END)
    var angle:=Basis(Z,slope)
    var base:=p-angle.y*.264
    g.block(base,Vector3(length0+.192,.089,.696),BARK,angle)
    for side:float in [-1.,1.]:
        g.block(p+Z*side*.335-angle.y*.123,Vector3(length0+.225,.267,.106),REED,angle)
        g.block(p+Z*side*.346,Vector3(length0+.259,.022,.136),PUTTY,angle)
    for i in 10:
        var drum:=TOP.lerp(END,(i+.5)*.1)-angle.y*.256
        g.rod(drum-Z*.422,drum+Z*.422,.064,IRON,6)
    for fraction:float in [.103,.811]:
        var v:=TOP.lerp(END,fraction)
        g.block(Vector3(v.x,v.y*.5-.19,v.z),Vector3(.176,v.y-.34,.381),IVY)

func _case() -> void:
    var p:=Vector3(-1.971,.0,1.331)
    g.block(p+Y*.261,Vector3(1.389,.521,.946),BARK)
    for s in [-1.,1.]:
        for i in 3:
            g.block(p+Vector3(.0,.104+.191*i,s*.51),Vector3(1.392,.159,.071),REED.lightened(.062*i))
        g.block(p+X*.673*s+Y*.271,Vector3(.109,.56,1.115),REED)
        g.block(p+Vector3(s*.534,.276,.556),Vector3(.119,.568,.061),PUTTY)
    g.block(p+Z*.562+Y*.286,Vector3(.666,.378,.031),GLASS)
    g.heart(p+Z*.596+Y*.284,.154,Tin.PINK,.04)
    for i in 7:
        var spot:=Vector3((i%4-1.5)*.31,.614,.238*cos(i*3.141593))
        if i>3:spot+=Vector3(.162,.093,.042)
        g.oval(p+spot,Vector3(.194,.208,.181),dye.lightened((i%3)*.069),7,4)

func move(t:float,hail:bool,_view:Vector3) -> void:
    var cycle:=fposmod(t*.412,1.)
    # The picker's mittens follow the fruit until its weight is on the rollers.
    var lift:=smoothstep(.66,1.,cycle)
    var start:=STEM+Y*.104*sin(t*3.)
    first.position=_path(cycle,start)
    first.rotation.z=clampf((cycle-.321)*16.,.0,8.16)
    first.visible=cycle<.825
    var hold:=first.position if cycle<.317 else TOP.lerp(start,smoothstep(.42,.881,cycle))
    var local:=picker.transform.affine_inverse()*hold
    picker.reach("_L",local-X*.155,.97)
    picker.reach("_R",local+X*.155,.97)
    picker.turn=Vector2(.611-.84*lift,.63*(1.-lift))
    if hail and not shout:catch_up=t
    shout=hail
    if catch_up>t or catch_up+.978<t:
        second.hide()
    else:
        second.show()
        var u:=(t-catch_up)/.978
        second.position=STEM.lerp(Vector3(-2.093,.516,1.304),u)+Y*3.941*u*(1.-u)
        second.rotation.z=7.124*u
        picker.mood="Gasp"

func _path(cycle:float,start:Vector3) -> Vector3:
    if cycle<.295:
        var f:=smoothstep(.0,.295,cycle)
        return start.lerp(TOP,f)+Y*(f*(1.-f)*1.034)
    if cycle<.713:
        var f:=(cycle-.295)/.418
        return TOP.lerp(END,f*f)
    var u:=clampf((cycle-.713)/.112,.0,1.)
    return END+Vector3(-u*.611,-.428*u*u,.11*u)
