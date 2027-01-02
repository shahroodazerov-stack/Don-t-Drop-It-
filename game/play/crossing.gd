## The two kinds of railway gate. One is hinged sideways. The other
## folds flat if the truck doesn't quite make it over the cane.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const O:=Vector3.ZERO
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const LAKE:=Color("19404b")
const SIGNAL:=Color(.35,1.,.66,.07)
const PEPPER:=Color(.95,.178,.136,.25)
const PEAS:=Color("79ba52")
const MOSS:=Color("318457")
const MINT:=Color("bade73")
const BRONZE:=Color("9c522d")

var stop:Dictionary
var across:=1.
var side:=1.
var scale0:=1.
var gate:MeshInstance3D
var clear_sign:MeshInstance3D
var frog:Node3D
var feet:Array[MeshInstance3D]=[]
var arms:Array[MeshInstance3D]=[]
var key:MeshInstance3D
var hop:=false
var cane_height:=.0

func build(d,site:Dictionary)->void:
    stop=site
    hop=d.job.twist=="hop"
    var s:float=site.s
    var floor0:Transform3D=d.route.frame(s,.0)
    transform=Transform3D(Basis(-floor0.basis.x,floor0.basis.y,-floor0.basis.z),floor0.origin)
    side=site.side
    across=d.route.width(s)+.27
    scale0=clampf(d.route.span,.94,1.57)
    if hop:
        name="HighJump"+str(site.n)
        _cane(d.twist.errand.jump_height())
        _frog()
    else:
        name="Pike"+str(site.n)
        _barrier(across+d.twist.errand.opening()-d.width*.49)

func _pedestal(post:Tin,x:float,h:float,r:float,col:Color)->void:
    var p:=x*X
    post.rod(p-Y*.83,p+.14*Y,r*1.65,LAKE,10)
    post.rod(p+.14*Y,p+.249*Y,r*1.66,Tin.BRASS,10,r*1.15)
    post.rod(p+Y*.21,p+Y*h,r,col,12,r*.805)
    for top:float in [.32,.59,h-.26]:
        post.rod(p+Y*top,p+Y*(top+.104),r*1.04,Tin.CREAM,12)
    post.bulb(p+Y*h,r*1.07,Tin.HONEY)

func _barrier(reach:float)->void:
    var pole:=Tin.new()
    var hinge:=-side*across*X+Y*1.24*scale0
    var open:=side*across*X+Y*2.23*scale0
    _pedestal(pole,hinge.x,hinge.y+.39,.18*scale0,Tin.RED)
    _pedestal(pole,open.x,open.y,.135*scale0,Tin.PINE)
    pole.rod(hinge-.29*Z,hinge+.466*Z,.34*scale0,Tin.DEEP,14)
    pole.rod(hinge+.46*Z,hinge+.535*Z,.201*scale0,Tin.HONEY,14)
    pole.rod(hinge+.534*Z,hinge+.581*Z,.12*scale0,Tin.WOOD,6)
    pole.rod(hinge+Y*.42,hinge+Y*.578,.214,Tin.DEEP,12)
    pole.oval(hinge+Y*.608,Vector3(.16,.201,.16),PEPPER)
    pole.fit(self,"Lamp posts")
    var bar:=Tin.new()
    var center:=X*(side*(reach-.48)*.5)
    var height:=.411*scale0
    bar.block(center,Vector3(reach+.539,height+.127,.184),Tin.CHERRY)
    bar.block(center+.079*Z,Vector3(reach+.548,height+.046,.105),Tin.CREAM)
    var count:=maxi(2,roundi(reach/(.88*scale0)))
    var piece:=reach/count
    for i in count:
        var p:=X*(side*(i+.57)*piece)+Z*.138
        var v:=X*(side*.248*piece)
        var offset:=Y*(height*.51)-v*.53
        if side<0.:v=-v
        bar.panel(p-v-offset,p-v+offset,p+v+offset,p+v-offset,Tin.RED)
        for k:float in [-1.,1.]:bar.bulb(p+offset*k*.782,.039,Tin.HONEY)
    # The end weight is a pad of red felt with an enamel "no entry" disc.
    var end:=X*(side*(reach-.137))
    var radius:=.494*scale0
    bar.rod(end-Z*.141,end+Z*.164,radius,Tin.CHERRY,20)
    bar.ring(end+Z*.185,radius*.929,.068,.061,Tin.CREAM,24)
    bar.rod(end+Z*.162,end+Z*.211,radius*.852,Tin.RED,20)
    bar.block(end+Z*.24,Vector3(radius*1.1,radius*.384,.075),Tin.LIGHT)
    gate=bar.fit(self,"Hinge",hinge+Z*.262)
    # A lit arrow points into the clear lane. It bobs on a little spring.
    var sign0:=Tin.new()
    sign0.pose=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale0),O)
    sign0.rod(-Z*.091,Z*.091,.679,LAKE,24)
    sign0.ring(.122*Z,.647,.086,.051,Tin.HONEY,28)
    sign0.cut(PackedVector2Array([Vector2(.0,.518),Vector2(.396,.014),Vector2(.157,.014),
        Vector2(.157,-.351),Vector2(-.157,-.351),Vector2(-.157,.014),Vector2(-.396,.014)]),
        Z*.143,1.,.047,SIGNAL,Tin.PINE)
    clear_sign=sign0.fit(self,"Right of way",open)

func _cane(h:float)->void:
    var stands:=Tin.new()
    for sign0:float in [-1.,1.]:
        var x:=across*sign0
        _pedestal(stands,x,1.42,.127,Tin.BLUE)
        stands.rod(X*x+Y*h-Z*.186,X*x+Y*h+.37*Z,.154,Tin.HONEY,8)
        stands.bulb(X*x+Y*h+.376*Z,.082,BRONZE)
    stands.fit(self,"Pins")
    var cane:=Tin.new()
    cane_height=h*.5
    var at:=Y*cane_height
    var top:=X*across
    cane.rod(at-top,at+top,.109,Tin.BLUE,12)
    var n:=maxi(6,ceili(across*1.66))
    for i in n*2:
        var p:=at-top+X*(i*across/n)
        cane.rod(p,p+X*(across/n),.12,Tin.WHITE if i%2 else Tin.BLUE,8)
        if i%3==1:
            var a:=p+X*.061-Y*.086
            var b:=a+X*.39
            var c:=(a+b)*.5-Y*minf(.29,h*.54)+Z*.1
            cane.panel(a,b,c,c,Tin.HONEY)
            cane.panel(b,a,c,c,Tin.RED)
    gate=cane.fit(self,"Cane",at)
    # A turned oak spool on the verge for the wind-up judge.
    var base:=Tin.new()
    var p:=X*(side*(across+1.03))
    base.rod(p-Y*1.9,p+Y*.449,.63,Tin.WOOD,12)
    base.rod(p-Y*.17,p+Y*.374,.649,Tin.RED,12)
    base.rod(p+Y*.43,p+Y*.577,.845,BRONZE,14)
    base.rod(p+Y*.568,p+Y*.638,.836,Tin.HONEY,14)
    base.fit(self,"Podium")

func _frog()->void:
    frog=Node3D.new()
    frog.name="Judge"
    add_child(frog)
    # Painted lime. Lower jaw, spot of rouge, tiny nostrils and a pencil
    # line smile. The eyes project beyond the body like real glass eyes.
    var t:=Tin.new()
    t.oval(Y*.411,Vector3(.52,.47,.415),MOSS,13,8)
    t.oval(Vector3(.0,.381,.147),Vector3(.473,.421,.334),MINT,14,7)
    t.oval(Vector3(.0,.88,.065),Vector3(.667,.37,.547),PEAS,16,9)
    t.oval(Vector3(.0,.746,.17),Vector3(.579,.196,.438),MINT,14,7)
    for k in 9:
        var x:=(k-4.5)*.092
        var p:=Vector3(x,.758+.48*x*x,.624-.72*x*x)
        x+=.092
        t.rod(p,Vector3(x,.758+.48*x*x,.624-.72*x*x),.015,Tin.INK,6)
    for n:float in [-1.,1.]:
        t.oval(Vector3(n*.14,.932,.587),Vector3(.028,.037,.021),LAKE)
        t.oval(Vector3(n*.495,.868,.431),Vector3(.104,.061,.062),Tin.PINK)
        var socket:=Vector3(n*.339,1.178,.108)
        t.bulb(socket,.298,MOSS)
        t.bulb(socket+Z*.071,.264,PEAS)
        t.oval(socket+Z*.188,Vector3(.235,.242,.14),Tin.WHITE)
        t.oval(socket+Z*.306-X*side*.038,Vector3(.117,.156,.061),Tin.INK)
        t.bulb(socket+Z*.353+Y*.079-X*side*.07,.045,Tin.WHITE)
        for i in 3:
            t.bulb(Vector3(n*.308,.368+i*.074,-.267),.072-i*.009,PEAS)
        # Folded knees, long toes and three gilded pads.
        var leg:=Tin.new()
        leg.oval(Vector3(n*.047,.016,.0),Vector3(.269,.218,.269),MOSS,10,6)
        leg.rod(X*.175*n,Y*-.168+Z*.26,.125,PEAS,8,.082)
        for j in 3:
            var p:=Vector3((j-1.)*.145,-.192,.53-absf(j-1.)*.043)
            leg.rod(Y*-.168+Z*.26,p,.064,MOSS,7,.049)
            leg.oval(p,Vector3(.086,.061,.089),Tin.HONEY)
        feet.append(leg.fit(frog,"Flipper",Vector3(n*.419,.273,-.018)))
        var arm:=Tin.new()
        arm.rod(O,Vector3(n*.154,-.183,.152),.108,MOSS,8,.073)
        arm.rod(Vector3(n*.154,-.183,.152),Vector3(n*.18,-.206,.387),.086,PEAS,8,.06)
        for j in 3:
            var p:=Vector3(n*(.141+j*.063),-.267,.454-absf(j-1.)*.029)
            arm.rod(Vector3(n*.18,-.206,.387),p,.043,MOSS,6)
            arm.bulb(p,.06,PEAS)
        arms.append(arm.fit(frog,"Hand",Vector3(n*.352,.489,.05)))
    # Red neckerchief, two folded tails and a whistle.
    t.rod(Y*.54,Y*.639,.457,Tin.RED,16,.486)
    for i:float in [1.,-1.]:
        var p:=Vector3(.13*i,.582,.455)
        t.oval(p,Vector3(.154,.072,.069),Tin.CHERRY,9,5,Basis(Z,i*.33))
    t.bulb(Vector3(.0,.563,.49),.078,Tin.RED)
    t.rod(Y*.503+Z*.477,Y*.337+Z*.52,.017,BRONZE,6)
    t.rod(Y*.35+Z*.52,Y*.35+Z*.628,.105,Tin.HONEY,8)
    t.block(Vector3(.064,.358,.604),Vector3(.215,.089,.074),Tin.BRASS)
    t.fit(frog,"Peeper")
    t=Tin.new()
    t.rod(-Y*.058,Y*.277,.058,Tin.BRASS)
    for x:float in [-.094,.094]:t.ring(Vector3(x,.274,.0),.114,.054,.039,Tin.HONEY,12)
    key=t.fit(frog,"Winder",Vector3(.0,1.19,-.108))

func _jump(gap:float,age:float,time:float,clock:float)->void:
    var u:=clampf(1.-(time-.13)/.82,.0,1.)
    var extension:=4.*u*(1.-u)
    if gap<=.0:extension=0.
    # The judge jumps a fraction before the truck. Then it tucks its
    # head when a bar is knocked loose, or applauds a clean jump.
    var bounce:=.0
    var applaud:=.0
    var bend:=.0
    if age>=.0:
        if stop.success:
            bounce=absf(sin(age*9.))*exp(-age*2.56)
            applaud=(.66+.29*sin(age*19.))*exp(-age*1.38)
        else:
            bend=sin(minf(PI,age*5.1))
    var breath:=sin(clock*5.41+stop.n)*.023
    var rise:=maxf(.0,extension*1.284+bounce*.61)
    frog.position=Vector3(side*(across+1.03-.348*extension),.655+rise,.0)
    frog.rotation=Vector3(.461*bend-.061*extension,-side*(.46+.49*smoothstep(-.34,1.,u)),.182*side*extension)
    frog.scale=Vector3(1.-breath,1.+breath+extension*.11-.33*bend,1.-breath)
    for i in 2:
        var sign0:=1. if i else -1.
        feet[i].rotation.x=.49*extension
        feet[i].rotation.z=sign0*(.846*extension+.4*bounce)
        arms[i].rotation.z=sign0*(.14+1.9*maxf(extension,applaud)+breath)
    key.rotation.y=clock*1.4+extension*4.3
    var fold:=.0
    if age>=.0:
        fold=smoothstep(.0,.28 if stop.success else .068,age)
        fold=fold*(.54 if stop.success else 1.63)+sin(age*19.6)*exp(-age*5.)*.22
    gate.rotation.x=-fold
    gate.position.y=maxf(.014,cos(fold)*cane_height)

func tick(d,clock:float)->void:
    var gap:float=stop.s-d.s
    visible=gap<103. and gap> -27.
    if not visible:return
    var age:float=d.time-stop.time if stop.hit else -1.
    if hop:
        _jump(gap,age,gap/maxf(4.,d.v),clock)
        return
    var turn:=.0
    var flick:=.0
    if age>=.0:
        turn=smoothstep(.0,.161,age) if not stop.success or d.twist.boost>0. else .0
        flick=smoothstep(.012,.638,age) if stop.success else .0
    var adv:=sin(clock*5.7+stop.n*.599)
    gate.rotation=Vector3(.0,side*turn*(1.711+sin(age*16.)*exp(-maxf(.0,age)*5.)*.26),side*(flick*1.47+adv*.024))
    clear_sign.rotation.z=side*(.496+adv*.11)+TAU*flick
    clear_sign.position.y=(2.26+adv*.097+.176*flick)*scale0
