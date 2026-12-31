## The home meadow is always visible through both sets of windows.
## The road winds up to Rosehill over the hill, past the flower borders.
extends Node3D
const Library:=preload("res://inspection/library.gd")
const Animals:=preload("res://inspection/animals.gd")
const Ridge:=preload("res://play/ridgeline.gd")
const Scenery:=preload("res://play/scenery.gd")
const Weather:=preload("res://play/weather.gd")
const POS:=[[-5.,13.,730,.94],[9.,19.,730,1.13],[10.,37.,731,1.1],[-11.,31.,743,.76],
    [6.9,10.,737,.89],[-9.8,6.2,732,.88],[-17.,3.,730,.96],[14.,4.,743,1.3],[-24.,-6.,737,.87],
    [33.,11.,730,1.19],[-11.,24.,732,1.14],[4.21,23.,732,.87],[-6.,40.,737,1.13],[8.,51.,732,1.2],
    [3.,65.,731,1.14],[18.,62.,737,1.41],[19.,76.,731,1.33],[-14.,77.,743,.93],[-22.,40.,730,.91]]
const HOMES:=[[-14.,48.,487,.81,-.23],[8.,50.,485,.77,.18],[-8.,62.,486,.77,.21],[18.,47.,489,.75,.38],
    [4.,85.,1270,.97,.31],[13.,86.,486,.91,.26],[-5.,77.,485,.72,-.19],[-14.,88.,491,.96,-.27]]
var db:Library
var sky:Weather
var borders:={}
var rng:=RandomNumberGenerator.new()
var sheep:Node3D
var wildlife:Animals
var day:=0.
var fields:Node3D

func install(library:Library,weather:Weather) -> void:
    name="Rosehill"
    db=library
    sky=weather
    rng.seed=9922
    fields=Node3D.new()
    fields.name="Outdoors"
    add_child(fields)
    _hill()
    var scenery:=Scenery.new(db,sky.quality)
    # The roofs and trees frame the view through the barn doors. Only the
    # skyline shows above them, so we need a single strip of mountains here.
    add_child(Ridge.new().build(0,71551,Rect2(-8.,-58.,16.,60.),Callable(),-9.))
    for h in HOMES:
        var home:=MeshInstance3D.new()
        home.mesh=scenery.get_shape(h[2])
        home.transform=Transform3D(Basis(Vector3.UP,h[4]).scaled(Vector3.ONE*h[3]),Vector3(h[0],height(h[0],h[1])-.44,-h[1]))
        home.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        fields.add_child(home)
    for t in POS: plant(t[2],t[0],t[1],t[3],rng.randf()*TAU,-.23)
    for i in 28:
        var side:=1. if i%2==0 else -1.
        var x:=side*rng.randf_range(12.,46.)
        var depth:=rng.randf_range(-17.,90.)
        plant([730,736,731,737,732][i%5],x,depth,rng.randf_range(.65,1.54),rng.randf()*TAU,-.1)
    for side in [-1.,1.]:
        for i in 4:
            var at:=8.4+i*6.
            var a:=_point(at-3.,side*3.39)
            var b:=_point(at+3.,side*3.39)
            var basis:=Basis.looking_at((b-a).normalized()).scaled_local(Vector3(1.,.84,b.distance_to(a)/6.))
            borders.get_or_add(Vector2i(680,1),[]).append(Transform3D(basis,(a+b)*.5))
        for i in 16:
            var depth:=6.+float(i)*.88
            var x:=float(side)*rng.randf_range(3.12,4.03)+bend(depth)
            plant([775,788,777,790,780][i%5],x,depth,rng.randf_range(.58,1.24),rng.randf()*TAU,-.073)
    for i in 2:
        var side:=1. if i else -1.
        for j in 7:
            plant([775,788,777,790][j%4],side*(7.+rng.randf()),-4.+j*1.36,rng.randf_range(.98,1.36),rng.randf()*TAU)
    wildlife=Animals.new(db)
    sheep=wildlife.animal(1020)
    fields.add_child(sheep)
    sheep.position=_point(15.,4.46)
    sheep.rotation.y=-1.47
    var lantern:=db.instance(880)
    lantern.transform=Transform3D(Basis(Vector3.UP,.32).scaled(Vector3.ONE*.842),Vector3(-3.83,height(-3.83,7.85),-7.85))
    fields.add_child(lantern)
    for i in 4:
        var far:=25.+float(i)*7.1
        plant(802,bend(far)+7.,far,.73,rng.randf()*TAU,-.26)
    var pieces:={}
    for key:Vector2i in borders:
        if not pieces.has(key.x):pieces[key.x]=scenery.parts(key.x)
        for part in pieces[key.x]:
            var group:=Scenery.batch(part,borders[key])
            group.lod_bias=.19 if key.y>1 else .36
            if key.y==1:group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
            fields.add_child(group)
    borders.clear()

func bend(depth:float) -> float:
    return 5.3*sin((depth-9.)*.12)*smoothstep(6.,42.,depth)

func height(x:float,s:float) -> float:
    var base:=maxf(.0,smoothstep(6.1,50.,s)*1.66+smoothstep(38.,79.,s)*4.21)
    var side:=smoothstep(3.48,16.,absf(x-bend(s)))
    return base+side*(1.79+.85*sin(x*.125+s*.19)+cos(s*.21-x*.34)*.73)*smoothstep(4.,12.,absf(x))-.021

func _point(s:float,off:float) -> Vector3:
    var x:=bend(s)+off
    return Vector3(x,height(x,s),-s)

func plant(id:int,x:float,depth:float,scale_by:float=1.,yaw:=0.,rise:=.0) -> void:
    var pose:=Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_by),Vector3(x,height(x,depth)+rise,-depth))
    # Keep the tiny flower beds outside the side windows separate. Otherwise
    # the bounds span the camera and defeat both culling and distance detail.
    var bed:=1
    if depth>=22. or absf(x)>=15.:bed=2
    elif id>=775 and id<=800:bed=3 if depth>5. else (4 if x<.0 else 5)
    borders.get_or_add(Vector2i(id,bed),[]).append(pose)

func _hill() -> void:
    var x:=[-68.,-39.,-20.,-13.,-10.,-8.,-6.,-4.5,-3.5,-3.22,-2.83,-2.72,-2.,-1.32,-1.08,-.72,.0,.72,1.08,1.32,2.,2.72,2.83,3.22,3.5,4.5,6.,8.,10.,13.,20.,39.,68.]
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var n:=0
    for i in range(-14,120):
        for k in x.size():
            var point:=_point(i,x[k])
            var dx:=absf(x[k])
            # The yard shares the road's material. Its second coordinate is
            # the distance to the edge of the path, including the grass beyond.
            var out:=maxf(dx-2.16,point.z+5.)
            var tread:=(1.-smoothstep(.03,.21,absf(dx-1.051))) if out<.0 else .0
            var slope_x:=height(point.x+.2,-point.z)-height(point.x-.2,-point.z)
            var slope_z:=height(point.x,-point.z-.2)-height(point.x,-point.z+.2)
            st.set_color(Color(.0,1.-smoothstep(.41,.95,out),.8-.11*tread))
            st.set_normal(Vector3(-slope_x,.4,-slope_z).normalized())
            st.set_uv(Vector2(-point.z,out))
            st.add_vertex(point)
            if i> -14 and k>0:
                var a:=n-x.size()-1
                for vertex in [a,n,a+1,a,n-1,n]:st.add_index(vertex)
            n+=1
    var turf:=MeshInstance3D.new()
    turf.name="Drive"
    turf.mesh=st.commit()
    turf.material_override=sky.soil
    turf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    fields.add_child(turf)

func tick(t:float) -> void:
    if absf(t-day)>.066:
        day=t
        wildlife.cycle(sheep,t*.189)
        wildlife.blink(sheep,maxf(0.,1.-absf(fmod(t,4.266)-2.41)*10.))
