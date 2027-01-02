## Two wound copper half-rings. The commutator on the crosshead
## carries a different cutout for each pole. Lamps across the inner
## radius come on as soon as the rotor settles in the right direction.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Field:=preload("res://play/polarity.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const R:=5.041
const HUB:=Y*1.77
const BRONZE:=Color("a84b21")
const SHADE:=Color("552137")
const STEEL:=Color("274059")
const COPPER:=Color("ec8638")
const BONE:=Color("ffe9aa")
const BULB:=Color(.99,.912,.583,.146)
const POS:=Color("de412a")
const NEG:=Color("0079ba")
const SHINE:=[Color(.432,.887,1.,.123),Color(1.,.472,.148,.133)]
var plate:MeshInstance3D
var bulbs:MeshInstance3D
var live:MeshInstance3D
var stop:Dictionary
var positive:bool
var paint:Color
var lamp:Color
var spread:=1.

func install(d,mark:Dictionary)->void:
    stop=mark
    name="Loop"+str(stop.n)
    positive=stop.side>.0
    paint=POS if positive else NEG
    lamp=SHINE[int(positive)]
    var f:Transform3D=d.route.frame(stop.s,.0)
    transform=Transform3D(Basis(-f.basis.x,f.basis.y,-f.basis.z),f.origin)
    spread=(d.route.width(stop.s)+2.041)/R
    scale.x=spread
    var g:=Tin.new()
    var halo:=Tin.new()
    var spark:=Tin.new()
    for s:float in [-1.,1.]:
        var foot:=R*s*X
        g.block(foot-Y*.65,Vector3(1.368,2.281,1.668),STEEL)
        g.block(foot+Y*.454,Vector3(1.165,.942,1.325),paint)
        g.block(foot+Y*.965,Vector3(1.368,.134,1.497),BONE)
        g.rod(foot+Y*.934,foot+HUB,.337,SHADE)
        for k in 3:
            var seat:=foot+Y*(1.131+.232*k)
            g.rod(seat,seat+Y*.106,.47,COPPER,10,.394)
        for j in 3:
            var p:=foot+Z*.676+Vector3((j-1)*.317,.652,.0)
            g.bulb(p,.134,STEEL)
            spark.bulb(p+Z*.077,.117,BULB)
        # Poles can still be read when the crosshead is above the camera.
        var at:=foot+Vector3(.0,1.883,.644)
        _token(g,at,.553)
        _wind(g,halo,s)
    g.fit(self,"Insulators")
    live=spark.fit(self,"Fuses")
    bulbs=halo.fit(self,"Loop lights")
    var board:=Tin.new()
    _token(board,O,1.013)
    board.rod(O,-Y*1.151,.055,STEEL)
    board.bulb(-Y*1.151,.096,COPPER)
    var p:=HUB+Y*(R-.267)+Z*.634
    plate=board.fit(self,"Pole",p)
    hide()

func _token(g:Tin,p:Vector3,r:float)->void:
    var sides:=20 if positive else 8
    g.rod(p-Z*.339,p+Z*.019,r,STEEL,sides)
    g.rod(p,p+Z*.055,r*.948,BONE,sides)
    g.rod(p+Z*.032,p+Z*.098,r*.837,paint,sides)
    g.block(p+Z*.123,Vector3(1.24*r,.322*r,.066),BULB)
    if positive:g.block(p+Z*.125,Vector3(.322*r,1.237*r,.067),BULB)

func _wind(g:Tin,halo:Tin,s:float)->void:
    # Flat strips between windings follow a radius. The ceramic collars
    # have individual widths, independent of the size of the painted sign.
    for k in 16:
        var a:=PI*k/32.
        var b:=PI*(k+1)/32.
        var u:=Vector3(s*cos(a),sin(a),.0)
        var v:=Vector3(s*cos(b),sin(b),.0)
        var along:=(u+v).normalized()
        var direction:=Basis(Z,atan2(along.y,along.x))
        var at:=HUB+along*R
        g.rod(HUB+u*R,HUB+v*R,.271,STEEL,6)
        var color:=COPPER if k%5 in [1,2,3] else paint
        g.block(at,Vector3(.677,.47,.687),color,direction)
        if color==COPPER:
            for i in 2:
                var notch:=(i-.5)*.206
                g.block(at+direction*Y*notch,Vector3(.724,.06,.738),BRONZE,direction)
        else:
            g.block(at,Vector3(.734,.116,.748),BONE,direction)
        var p:=at-along*.237+Z*.345
        g.bulb(p,.114,STEEL)
        halo.bulb(p+Z*.053,.116,BULB if k%4==0 else lamp)
        g.block(at+along*.469,Vector3(.224,.112,.588),STEEL,direction)

func tick(d,t:float)->void:
    var gap:float=stop.s-d.s
    visible=gap<103. and gap> -24.
    if not visible:return
    var q=d.twist.errand
    var sign0:int=q.field.sign0
    var aligned:bool=q.index==stop.n and stop.side==sign0 and not q.field.switching()
    var since:float=d.time-stop.time if stop.hit else -1.
    bulbs.visible=aligned or stop.success
    live.visible=stop.success or q.index==stop.n and (aligned or cos(t*9.44)>.0)
    var size:=1.
    if stop.hit:
        plate.rotation.y=smoothstep(.0,.523,since)*(TAU if stop.success else PI)*stop.side
    elif q.index==stop.n:
        plate.rotation.y=sin(t*3.031)*.103
        if aligned:size+=.099
    else:
        plate.rotation.y=.0
        size=.841
    # Pull the tall crest clear as the chase camera comes through.
    plate.position.y=HUB.y+R-.267+smoothstep(4.8,-3.,gap)*1.429
    plate.scale=Vector3(1./spread,1.,1.)*size
