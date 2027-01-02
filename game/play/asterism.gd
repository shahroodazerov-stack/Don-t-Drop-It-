## Six points on the moving chart and the very same six lights over
## the plateau. Distances in the drawing are angular, relative to its span.
extends Node3D
const Chart:=preload("res://play/starchart.gd")
const Artist:=preload("res://play/actor.gd")
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const INK:=Color("ffbc72")
const LACE:=Color("ffe4af")
const ICE:=Color("9bdeff")
const LOW:=Color("707296")
const DISTANCE:=347.
const SIZE:=.357
const TOWARD:=Vector3(-.969,.0,.247)
const ANGLE:=.323
var astronomer
var chart:Node3D
var lamps:Array[Node3D]=[]
var lines:Array[Node3D]=[]
var pelt:Node3D
var glints:Array[Node3D]=[]
var stars:=StandardMaterial3D.new()
var velvet:=StandardMaterial3D.new()

func open(stop)->void:
    name="SkyHare"
    stop.model.add_child(self)
    astronomer=Artist.make("1107",13)
    add_child(astronomer)
    astronomer.on_foot()
    astronomer.position=Vector3(1.622,3.681,5.305)
    astronomer.rotation.y=-.884
    astronomer.play("lookout")
    astronomer.mood="Smile"
    var hearth:=OmniLight3D.new()
    hearth.position=Vector3(.3,6.471,3.847)
    hearth.light_color=Color("ffbf66")
    hearth.light_energy=2.175
    hearth.light_specular=.281
    hearth.omni_range=6.874
    add_child(hearth)
    chart=Node3D.new()
    add_child(chart)
    var to:=(TOWARD+Y*ANGLE).normalized()
    chart.transform=Transform3D(Basis.looking_at(to,Y).scaled(Vector3.ONE*SIZE*DISTANCE),
        Vector3(.778,5.73,4.204)+to*DISTANCE)
    for m in [stars,velvet]:
        m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        m.vertex_color_use_as_albedo=true
        m.disable_fog=true
        m.cull_mode=BaseMaterial3D.CULL_DISABLED
    _lights()
    _silk()
    chart.visible=false

func _draw(tin:Tin,label:String,spot:=O,cloth:=false)->MeshInstance3D:
    var body:=tin.fit(chart,label,spot)
    body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    body.material_override=velvet if cloth else stars
    return body

func _lights()->void:
    var d:=Tin.new()
    for i in Chart.PATH.size():
        var p:Vector3=Chart.PATH[i]
        d.star(p,.016,LOW,4,.003)
        var pick:=Tin.new()
        if i>0:
            var start:Vector3=Chart.PATH[Chart.LINKS[i]]
            var count:=ceili(start.distance_to(p)/.026)
            for j in range(1,count):
                var a:=start.lerp(p,float(j)/count)
                d.bulb(a,.0027,LOW)
            pick.rod(start-p,O,.0034,ICE,5)
        else:pick.bulb(O,.001,ICE)
        lines.append(_draw(pick,"Stitch",p+Z*.011))
        var dot:=Tin.new()
        dot.star(O,.046,INK,4,.004)
        dot.star(Z*.004,.032,Tin.WHITE,4,.004)
        lamps.append(_draw(dot,"Star",p+Z*.029))
    for k in 32:
        var a:=Vector3(.721*cos(k*1.869),.443*sin(k*1.869)+.116,.004)
        if k%6:
            d.rod(a,a+Z*.003,.002+.003*absf(sin(k*23.04)),ICE,6)
        else:
            var dot:=Tin.new()
            dot.star(O,.026,LACE,4,.003)
            glints.append(_draw(dot,"Twinkle",a))
    _draw(d,"Traces")

## A stroke through quadratic control points with tapered ends.
func _seam(g:Tin,points:Array,width:float,dye:Color)->void:
    var a:=Vector3(points[0],points[1],.0)
    for j in range(2,points.size(),4):
        var b:=Vector3(points[j],points[j+1],.0)
        var c:=Vector3(points[j+2],points[j+3],.0)
        var p:=a
        for i in 6:
            var k:=(i+1)/6.
            var q:=a.lerp(b,k).lerp(b.lerp(c,k),k)
            var line:=(q-p).normalized().cross(Z)
            var w:=width*(.478+.522*sin(PI*(j-2.+4.*k)/(points.size()-2.)))
            g.panel(p-line*w,p+line*w,q+line*w,q-line*w,dye)
            g.rod(q-Z*.001,q+Z*.001,w,dye,6)
            p=q
        a=c

func _silk()->void:
    var g:=Tin.new()
    # From the heel, around the tail, across the back and up the long ear.
    _seam(g,[-.53,-.26, -.384,-.105,-.37,.024, -.599,.028,-.51,.141,
        -.45,.187,-.41,.114, -.258,.241,-.086,.129, .05,.077,.185,.134,
        -.018,.32,.019,.467, .163,.452,.274,.228],.008,LACE)
    _seam(g,[.176,.135, -.071,.188,-.072,.37, .046,.334,.092,.301],.006,INK)
    _seam(g,[.085,.39, .188,.303,.209,.212],.004,INK)
    _seam(g,[.242,.205, .37,.232,.416,.126, .449,.067,.45,.019,
        .389,-.059,.249,-.004, .518,-.058,.543,-.19, .471,-.204,.323,-.156,
        .168,-.101,.123,-.108],.008,LACE)
    _seam(g,[.35,-.138, .33,-.234,.21,-.181, .123,-.065,-.014,-.128,
        -.084,-.139,-.117,-.115],.006,INK)
    _seam(g,[-.075,.024, .006,-.103,-.217,-.163,
        -.38,-.197,-.456,-.28, -.527,-.326,-.54,-.266],.008,LACE)
    _seam(g,[-.312,-.146,-.469,-.208,-.627,-.155, -.593,-.08,-.423,-.085],.005,INK)
    for j in 3:
        _seam(g,[.415,.059,.494,.074-.026*j,.539,.096-.051*j],.003,ICE)
    g.oval(Vector3(.443,.064,.008),Vector3(.028,.017,.004),LACE)
    pelt=_draw(g,"Hare",Z*.018,true)

func develop(stop,time:float,comfort:float)->void:
    var steps:int=stop._drive.twist.errand.good
    # As the tripod swivels to the northwest the astronomer follows it.
    var roll:=smoothstep(.241,2.153,time)
    var turn:=atan2(TOWARD.x,TOWARD.z)
    stop.item.rotation.y=turn*roll
    Motion.pose(stop.item,stop._rig.item,"Tube",lerpf(.0,4.57,roll))
    Motion.pose(stop.model,stop._row,"Streamer",sin(time*1.294)*24.)
    astronomer.rotation.y=lerp_angle(-.884,turn+.095,roll)
    astronomer.turn=Vector2(-.041,-.318)*roll
    astronomer.play("lookout" if time<3.88 else ("gasp" if time<5.51 else "idle"),.31)
    astronomer.mood="Wide" if time>3.232 else "Smile"
    chart.visible=true
    var seen:=time if comfort>.05 else time+3.2
    for i in lamps.size():
        var age0:=seen-1.318-i*.263
        var glow:=smoothstep(.0,.262,age0) if i<steps else .0
        lines[i].visible=glow>.0
        lamps[i].visible=glow>.0
        lamps[i].scale=Vector3.ONE*maxf(.01,glow*(1.+.161*sin(age0*5.132)*comfort))
    for i in glints.size():
        var pulse:=sin(time*3.15+i*5.742)
        glints[i].scale=Vector3.ONE*(.733+.231*pulse*comfort)
    var weight:float=[.0,.0,.0,.234,.378,.567,1.][steps]
    velvet.albedo_color=Color("555672").lerp(Color.WHITE,weight*smoothstep(2.5,3.68,seen))
    pelt.visible=seen>2.47
