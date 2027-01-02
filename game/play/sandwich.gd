## A pair of elastic bands, pulled together at the wrapping paper.
## Both the seat and the driver use this same sandwich.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SUN:=Color("ffc32d")
const TOMATO:=Color("df3720")
const CORAL:=Color("ed785d")
const CRUST:=Color("ad4b23")
var pins:Array[Vector3]=[]
var bands:Array[MeshInstance3D]=[]
var sheet:MeshInstance3D
var roll:MeshInstance3D
var loaf:ArrayMesh
var height:=.0

static func club()->ArrayMesh:
    var bread:=Tin.new()
    var flour:=Color("ffcf81")
    bread.oval(-Y*.153,Vector3(.478,.148,.354),CRUST)
    bread.oval(-Y*.11,Vector3(.485,.144,.348),flour)
    for i in 6:
        var at:=Vector3(.332*cos(i*1.047),-.029,.234*sin(i*1.047))
        bread.oval(at,Vector3(.211,.069,.169),Color("63bc3b") if i%2 else Color("a2d439"),8,4,Basis(Z,sin(i)*.25))
    bread.oval(Y*.033,Vector3(.473,.104,.349),TOMATO)
    bread.block(Y*.09,Vector3(.813,.064,.623),SUN,Basis(Y,.229))
    bread.oval(Y*.143,Vector3(.464,.053,.316),CORAL)
    bread.oval(Y*.212,Vector3(.487,.196,.372),flour)
    for j in 9:
        var a:=j*.699
        bread.oval(Vector3(.317*cos(a),.358,.211*sin(a)),Vector3(.029,.016,.054),Tin.WHITE,5,3,Basis(Y,a+.223))
    bread.rod(Y*.342,Y*.717,.018,Tin.WOOD,5)
    bread.panel(Y*.504,Y*.717,Y*.716+X*.316,Y*.537+X*.261,Tin.RED)
    bread.panel(Y*.504,Y*.537+X*.261,Y*.716+X*.316,Y*.717,Tin.RED)
    return bread.mesh()

func install(rig)->void:
    name="Sandwich press"
    loaf=club()
    height=maxf(.87,float(rig.item.size[1])*.667)
    var g:=Tin.new()
    for s:float in [-1.,1.]:
        var foot:=X*s*.711
        var handle:=X*s*.953+Y*.621
        g.rod(foot-Y*.295,handle,.083,Tin.WOOD,8,.103)
        g.rod(foot+Y*.102,handle,.064,Tin.RED,8,.094)
        g.rod(foot-Z*.347,foot+Z*.345,.073,Tin.BLUE)
        g.rod(handle-Y*.079,handle+Y*.066,.15,SUN)
        g.bulb(handle+Y*.135,.107,Tin.RED)
        pins.append(handle)
        var rubber:=Tin.new()
        rubber.rod(O,Z,.051,Tin.CHERRY,6)
        rubber.rod(Y*.035,Y*.035+Z,.024,SUN,6)
        bands.append(rubber.fit(self,"Elastic"))
    g.rod(-X*.775,X*.775,.079,Tin.WOOD)
    g.fit(self,"Fork")
    var wrap:=Tin.new()
    wrap.oval(O,Vector3(.38,.326,.236),Tin.CREAM)
    for i in 4:
        wrap.block(X*(i-1.5)*.155-Z*.177,Vector3(.085,.335,.126),Tin.RED)
    sheet=wrap.fit(self,"Wrapper")
    roll=MeshInstance3D.new()
    roll.mesh=loaf
    add_child(roll)

func _tighten(where:Vector3)->void:
    sheet.position=where-Y*.195-Z*.162
    for i in 2:
        var delta:=sheet.position-pins[i]
        var aim:=Basis.looking_at(-delta.normalized(),Y)
        bands[i].transform=Transform3D(aim.scaled_local(Vector3(1.,1.,delta.length())),pins[i])
    roll.position=where

func fit(rig,pull:float,time:float)->void:
    var center:Vector3=rig.to_local(rig.cargo.to_global(rig.cargo_center))
    global_transform=rig.global_transform.translated_local(center+Y*height*.71)
    var bounce:=.0
    if time>=.0 and time<1.:
        bounce=sin(26.5*time)*exp(-5.96*time)
    var where:=Vector3(.0,.789-.273*pull+.21*bounce,.146-1.075*pull+.437*bounce)
    _tighten(where)
    roll.rotation.z=.196*pull-.14*bounce
    var reload:=smoothstep(.376,.599,time)
    roll.visible=reload>.0
    if roll.visible:roll.scale=Vector3.ONE*maxf(.01,reload)

func draw(d,rig,driving:bool)->void:
    var q=d.twist.errand
    visible=driving and (q.index<q.stops.size() or d.time-q.lunch.fired<.334)
    if not visible:return
    fit(rig,q.progress,d.time-q.lunch.fired)
