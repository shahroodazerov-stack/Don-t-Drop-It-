## Lunch break in Riverton. The tram crew have the swings. The pigeons
## keep cutting the queue by flying straight back to the top of the slide.
extends "res://play/workshop.gd"
const SPANS:={"Playground":Vector2(10.431,5.917)}
const PINK:=Color("eb7573")
const COAL:=Color("2a243c")
const POND:=Color("17868a")
const SUN:=Color("ffbd41")
const ECRU:=Color("ffe2a3")
const PLUM:=Color("b33554")
const SLIDE:=Vector3(-1.075,.02,-1.921)
const CHUTE:=1.377
const ROCKER:=Vector3(-3.28,.0,3.186)
const SEAT:=Vector3(5.727,.0,-.922)
const STRING:=1.323
const RIDER:=.843
const SAW:=1.374
const RUN:=1.533
const HOP:=1.981
const CYCLE:=RUN+HOP
var beam:Dictionary
var swing:Dictionary
var points:Array[Node3D]=[]
var hangers:Array[Node3D]=[]
var operators:Array[Actor]=[]
var cats:Array[Node3D]=[]
var birds:Array[Node3D]=[]
var leaves:MultiMesh
var lift:=-10.

func dress()->void:
    dye=Color("86a35e")
    path(1.355,1.769)
    put(925,-7.348,-.928,1.302)
    swing=anchor(922,SEAT,STRING)
    swing.attached=true
    anchor(923,SLIDE,CHUTE)
    beam=anchor(924,ROCKER,SAW,-.089)
    beam.attached=true
    put(862,-8.342,3.141,.891,.0,.631)
    put(861,9.446,3.493,.886,.0,-.735)
    # Broken border of flowering shrubs, a pair of cherries and a low
    # iron fence. Footworn earth under the swings and at the runout.
    extra(747,-7.724,-3.855,.687,-.063,.338)
    extra(747,8.379,-4.432,.616,-.068,.953)
    for i in 5:
        var x:=-7.686+3.818*i
        extra(760,x,-4.902,.961,-.047,.0)
        if i==2 or i==0:extra(765,x,-4.058,.79,.023,.0)
    for side:float in [-1.,1.]:
        var corner:=Vector3(9.845*side,.0,-4.423)
        for k in 11:
            var foot:=corner+Z*k*.886
            var rise:=foot+Y*.992
            g.rod(foot,rise,.047,COAL,6)
            g.bulb(rise,.091,SUN)
            if k<10:
                g.rod(rise-Y*.148,rise-Y*.148+Z*.886,.048,COAL,6)
                g.rod(foot+Y*.264,foot+Y*.264+Z*.886,.042,COAL,6)
    for i in 2:
        var s:float=1. if i else -1.
        var p:=SEAT+X*(s*1.142)
        g.oval(p,Vector3(.851,.031,2.218),REED)
        for j in 5:
            var scuff:=p+Vector3(.282*sin(5.*j),.026,.737*cos(j*8.46))
            g.oval(scuff,Vector3(.167,.023,.499),BARK.lightened(.23))
        g.oval(ROCKER+X*(s*2.187),Vector3(1.316,.036,.823),REED)
    g.oval(SLIDE-X*2.806*CHUTE,Vector3(1.472,.039,.874),REED)
    planter(Vector3(5.491,.0,4.869),4.017,PINK)
    for j in 5:
        var at:=Vector3(5.323+j*.642,.0,3.924+.427*sin(3.486*j))
        bloom(at+Y*.686,.213,PINK if j%2 else SUN)
        g.rod(at,at+Y*.687,.035,IVY,6)
    for i in 2:
        var s:float=1. if i else -1.
        var actor:=seated(1097 if i else 1089,SEAT,.0,RIDER*STRING)
        operators.append(actor)
        var kitten:=animal(1059,ROCKER,-s*PI*.5,1.591)
        _collar(kitten,PLUM if i else POND)
        cats.append(kitten)
        var bird:=animal(1060,SLIDE,.0,2.284)
        var tie:=Tin.new()
        tie.rod(Y*.211+Z*.053,Y*.264+Z*.091,.092,PLUM if i else SUN,9,.081)
        tie.block(Y*.226+Z*.17,Vector3(.204,.076,.043),PLUM if i else SUN,Basis(Z,-.223))
        tie.fit(bird,"Ribbon")
        birds.append(bird)
    bench(-7.494,1.669,2.821,.682,.628,POND)
    seated(1090,Vector3(-7.812,.636,1.714),.315,1.049)
    helper(1094,1.413,1.138,-.898,"clap",.0,1.149)
    # The return flight shakes the blossoms loose.
    var bud:=Tin.new()
    bud.oval(O,Vector3(.161,.046,.096),PINK,6,4)
    bud.oval(X*.186,Vector3(.119,.034,.071),ECRU,6,4)
    leaves=_many(bud,"Blossoms",24)

func _collar(cat:Node3D,col:Color)->void:
    var tie:=Tin.new()
    tie.rod(Y*.329+Z*.053,Y*.395+Z*.097,.182,col,10,.168)
    tie.bulb(Y*.296+Z*.234,.067,SUN)
    tie.fit(cat,"Bell")

func move(t:float,hail:bool,_view:Vector3)->void:
    if not swing.has("node") or not beam.has("node"):return
    if hail:lift=t
    if points.is_empty():
        for k in 2:
            points.append(town.street.seat(beam.node,k))
            hangers.append(town.street.seat(swing.node,k))
    var bigger:=1.-smoothstep(.186,1.479,t-lift)
    var tilt:=(14.184+1.653*bigger)*cos(2.618*t-.267)
    Motion.pose(beam.node,town.db.assets[924],"Balance",tilt)
    var ground:=lot.global_transform.affine_inverse()
    for k in 2:
        var sign0:=1. if k==0 else -1.
        var phase:=t*sqrt(9.81/(2.719*STRING))+.384*k
        var arc:=sin(phase)*sign0
        var angle:=arc*(38.+bigger*12.)
        Motion.pose(swing.node,town.db.assets[922],"Swing_"+str(k),angle)
        var actor:=operators[k]
        var frame:=ground*hangers[k].global_transform
        var shift:=.112*arc
        actor.transform=frame*Transform3D(Basis(X,shift).scaled(Vector3.ONE*RIDER),Vector3(.0,-.464*RIDER,-.041))
        var hands:=actor.transform.affine_inverse()*frame
        actor.reach("_L",hands*Vector3(-.324,.613,.0))
        actor.reach("_R",hands*Vector3(.324,.613,.0))
        actor.mood="Grin" if arc<.2 else "Gasp"
        var cat:=cats[k]
        cat.transform=ground*points[k].global_transform*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1.168),Y*.017)
        town.wildlife.cycle(cat,fposmod(t*.917+.424*k,1.))
        Motion.pose(cat,town.db.assets[1059],"Head",sign0*(29.+11.*sin(t*3.264)))
        _chute(k,fposmod(t+CYCLE*.5*k,CYCLE),bigger)
    for k in leaves.instance_count:
        var u:=fposmod(.318*t+.734*k,1.)
        var wind:=sin(1.368*k+.443*t)
        var p:=Vector3(-7.619+u*7.296+2.711*wind,4.619*(1.-u),-2.446+.957*cos(t*3.413+k)+u*4.247)
        var s:=.721*sin(PI*u)
        var basis:=(Basis(Y,k+t*4.567)*Basis(X,u*12.21)).scaled(Vector3.ONE*s)
        leaves.set_instance_transform(k,Transform3D(basis,p))

## Use the timber chute's cubic curve for the ride down. Its lip kicks
## the passenger briefly into the air before the first full wingbeat.
func _chute(k:int,t:float,hail:float)->void:
    var bird:=birds[k]
    var yaw:=-PI*.5
    var pitch:=.0
    var p:=Vector3.ZERO
    var open:=.0
    if t<RUN:
        var u:=1.-pow(t/RUN,1.884)
        var a:=Vector3(-2.039,.314,.0)
        var b:=Vector3(-.649,.056,.0)
        var c:=Vector3(-.334,2.166,.0)
        var d:=Vector3(1.151,2.166,.0)
        var ab:=a.lerp(b,u)
        var bc:=b.lerp(c,u)
        var cd:=c.lerp(d,u)
        var before:=ab.lerp(bc,u)
        var after:=bc.lerp(cd,u)
        p=before.lerp(after,u)
        var tangent:=after-before
        pitch=atan2(tangent.y,tangent.x)
        open=.263*sin(PI*u)
    else:
        var u:=(t-RUN)/HOP
        var a:=Vector3(-2.039,.314,.0)
        var b:=Vector3(-5.082,.774,-1.069)
        var c:=Vector3(2.633,5.342,.318)
        var d:=Vector3(1.151,2.166,.0)
        p=a.bezier_interpolate(b,c,d,u)
        p.y+=hail*.473*sin(PI*u)
        var dir:=a.bezier_derivative(b,c,d,u)
        var guide:=smoothstep(.0,.126,u)*(1.-smoothstep(.731,1.,u))
        yaw=lerp_angle(-PI*.5,atan2(dir.x,dir.z),guide)
        pitch=lerpf(-.184*cos(PI*u),.0,smoothstep(.737,.997,u))
        open=smoothstep(.0,.079,u)*(1.-smoothstep(.857,1.,u))
    p.y+=.039+.053*absf(sin(pitch))
    bird.position=SLIDE+p*CHUTE
    bird.basis=(Basis(Y,yaw)*Basis(X,pitch)).scaled(Vector3.ONE*2.284)
    town.wildlife.flight(bird,open,fposmod(t*3.943,1.))
