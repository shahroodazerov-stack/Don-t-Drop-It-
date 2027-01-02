## A folded rock shelf built around a falling stream. Local +Z points
## downstream, Y=0 is the surface of the actual body of water here.
extends Node3D
const CLIFF:=preload("res://play/escarpment.gdshader")
const WATER:=preload("res://play/cataract.gdshader")
const SPRAY:=preload("res://play/spray.gdshader")
const GRAY:=["616774","7b7974","716c77","91807b","ab967c","888783"]
const WARM:=["975f55","b78266","966e64","cf9976","e0b889","ba9474"]
var water:=ShaderMaterial.new()
var veil:=ShaderMaterial.new()
var crag:=ShaderMaterial.new()
var rng:=RandomNumberGenerator.new()
var rock:=SurfaceTool.new()
var stream:=SurfaceTool.new()
var mist:=SurfaceTool.new()
var zone:int
var quality:int
var sprouts:Array[Transform3D]=[]
var ledge:=.0
var width:=.0
var warm:=false
var station:=.0

func build(w:Dictionary,level:float,region:int,detail:int,route_seed:int,span:float) -> void:
    name="HighFalls"
    zone=region
    quality=detail
    warm=zone==2
    station=w.at
    rng.seed=route_seed*57+int(w.at)
    var forward:Vector3=w.direction
    forward.y=.0
    forward=forward.normalized()
    var right:=forward.cross(Vector3.UP)
    # The lower buttress projects up to 15 m towards the carriageway.
    # Leave a verge even on the turn beyond the narrowest harbour bridge.
    var plume:Vector3=w.center+right*(21.5+3.5*(span-1.))+forward*(8.4 if zone==1 else 9.8)
    plume.y=level
    var facing:=(-right-forward*1.18).normalized()
    transform=Transform3D(Basis.looking_at(-facing),plume)
    var small:=zone==1
    ledge=8.06 if small else 12.36 if warm else 14.21
    width=3.57 if small else 5.84
    water.shader=WATER
    veil.shader=SPRAY
    crag.shader=CLIFF
    if small:water.set_shader_parameter("pool",Color("288c86"))
    if warm:water.set_shader_parameter("pool",Color("158fac"))
    rock.begin(Mesh.PRIMITIVE_TRIANGLES)
    stream.begin(Mesh.PRIMITIVE_TRIANGLES)
    mist.begin(Mesh.PRIMITIVE_TRIANGLES)
    _shelf()
    _curtain(-width*.33,width*.54,1.16,ledge)
    _curtain(-width*.78,width*.21,1.22,ledge-.134)
    _curtain(-.005*width,width*.13,1.32,ledge-.07)
    _curtain(.38*width,width*.62,1.036,ledge)
    _curtain(.775*width,width*.12,1.41,ledge-.26)
    _curtain(.94*width,width*.04,1.53,ledge-.39)
    _patch()
    _make(rock,crag,"Gorge")
    _make(stream,water,"River")
    if quality:
        _spray(255 if quality>1 else 139)
        _make(mist,veil,"Spindrift")
    tick(.0)

## Here the river supplies the upper pool. Build only the two buttresses
## and the spill, using the same water clock as the end of the channel.
func outlet(height:float,region:int,seed0:int,silk:ShaderMaterial)->void:
    name="LowerFalls"
    width=4.24
    ledge=height
    warm=region==4
    rng.seed=seed0
    rock.begin(Mesh.PRIMITIVE_TRIANGLES)
    stream.begin(Mesh.PRIMITIVE_TRIANGLES)
    crag.shader=CLIFF
    for side:float in [-1.,1.]:
        for n in 4:
            var x:=side*(6.61+2.94*n)
            var top:=height*rng.randf_range(.91,1.24)
            _column(x,.08,top,2.86,2.04,true)
            _column(x+side*1.14,1.97,top*rng.randf_range(.28,.77),2.92,2.31)
            _column(x,3.6,rng.randf_range(.62,1.59),2.54,2.24)
    _curtain(-1.97,4.1,1.06,height+.04)
    _curtain(2.09,3.44,.83,height+.03)
    _curtain(3.99,.46,1.07,height)
    _patch()
    _make(rock,crag,"Ledges")
    _make(stream,silk,"Lace")

func _make(st:SurfaceTool,paint:ShaderMaterial,label:String) -> void:
    var piece:=MeshInstance3D.new()
    piece.mesh=st.commit()
    piece.material_override=paint
    piece.name=label
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    piece.visibility_range_end=174.
    piece.visibility_range_end_margin=3.
    piece.extra_cull_margin=3.
    add_child(piece)

func _triangle(a:Vector3,b:Vector3,c:Vector3,color:Color) -> void:
    var normal:=(c-a).cross(b-a).normalized()
    if normal.length_squared()<.9:return
    rock.set_normal(normal)
    rock.set_color(color)
    rock.add_vertex(a)
    rock.add_vertex(b)
    rock.add_vertex(c)

func _column(x:float,z:float,height:float,rx:float,rz:float,grass:=false) -> void:
    var cuts:=8 if grass else 6
    var tint:=Color((WARM if warm else GRAY)[rng.randi_range(0,5)])
    var topper:=Color("91ae54" if warm else "75a94c") if grass else tint.lightened(.1)
    # The crags have two sloping ledges and a folded lip of moss. Pebbles
    # at water level have no ledges, so the rings never turn inside out.
    var levels:=[-3.98,height*.28,height*.42,height*.62,height*.84,height*.98,height]
    var scale_at:=[1.1,1.13,.977,1.1,.86,.963,.76]
    if not grass:
        levels=[-3.98,height*.31,height*.86,height]
        scale_at=[1.08,1.21,.94,.63]
    var rings:Array[PackedVector3Array]=[]
    var phase:=rng.randf_range(.0,.42)
    var tilt:=rng.randf_range(-.14,.15)
    var shift:=rng.randf_range(-.15,.08)
    for j in levels.size():
        var ring:=PackedVector3Array()
        for i in cuts:
            var t:=phase+i*TAU/cuts
            var radius:=float(scale_at[j])*rng.randf_range(.91,1.09)
            var y:float=levels[j]+minf(height*.16,.49)*sin(t*2.+phase*5.)
            var v:=Vector3(x+radius*cos(t)*rx+y*tilt,y,z+radius*sin(t)*rz+y*shift)
            ring.append(v)
        rings.append(ring)
    var top:=rings.size()-1
    for j in range(1,rings.size()):
        for i in cuts:
            var next:=(i+1)%cuts
            var a:=rings[j-1][i]
            var b:=rings[j-1][next]
            var c:=rings[j][next]
            var d:=rings[j][i]
            var shade:=rng.randf_range(.0,.13)
            var hue:=tint.darkened(shade+(.17 if j==3 and grass else 0.))
            if j==top and grass:hue=topper.darkened(.17+shade)
            elif j==top-1 and grass:hue=topper.darkened(.32+shade)
            _triangle(a,b,c,hue)
            _triangle(a,c,d,hue)
            if j==top:_triangle(Vector3(x+height*tilt,height,z+height*shift),d,c,topper)
    if grass and rng.randf()<.53:
        var pt:=Vector3(x+height*tilt,height-.27,z+height*shift)
        var scale0:=rng.randf_range(.52,.91)
        sprouts.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale0),pt))

func _shelf()->void:
    for i in range(-4,5):
        var x:=i*3.62
        var rise:=1.-smoothstep(5.,18.,absf(x))
        var top:=.6+rise*(ledge-1.45+rng.randf_range(-1.8,.97))
        _column(x,-5.1,top,3.98,4.26,true)
        _column(x,-8.95,top+rng.randf_range(1.2,4.8),4.12,3.85,true)
    for side in [-1.,1.]:
        for i in 5:
            var x:float=side*(width*.83+3.11+i*1.64)
            var z:=rng.randf_range(-2.2,.329)+i*.42
            var top:=maxf(3.48,ledge+rng.randf_range(-1.76,2.3)-i*1.8)
            _column(x,z,top,rng.randf_range(1.85,3.4),2.16,true)
            if i>0:_column(x-side*.47,z+2.14,top*rng.randf_range(.28,.56),2.21,2.36,true)
    # A dark unbroken backing and irregular undercut lip behind the streams.
    var deep:=Color("665652" if warm else "5d5660")
    var a:=Vector3(-width-1.,-4.,-.46)
    var b:=Vector3(width+1.,-4.,-.46)
    var c:=Vector3(width+1.,ledge-.17,-.46)
    var d:=Vector3(-width-1.,ledge-.17,-.46)
    _triangle(a,d,c,deep)
    _triangle(a,c,b,deep)
    for i in range(-3,4):
        _column(width*i*.26,-1.71,ledge-.34-rng.randf_range(.0,.57),1.76,1.72)
    for i in 27:
        var x:=rng.randf_range(-width-2.7,width+2.7)
        var radius:=rng.randf_range(.37,1.6)
        var z:=rng.randf_range(.0,3.6)
        if absf(x)<width*.74:z*=.62
        _column(x,z,radius*.91,radius*1.21,radius)

# The top surface bends from +Y to +Z as the water picks up speed.
# Keep the winding facing out, so the ribbons take the sunlight.
func _ribbon(row:PackedVector3Array,prev:PackedVector3Array,v:float,step:float,foam:bool)->void:
    var width_index:=row.size()-1
    for j in width_index:
        for offset:Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,
                Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
            var k:=j+offset.x
            var points:=row if offset.y else prev
            var p:=points[k]
            var t:=v if offset.y else v-step
            var edge:=float(k)/width_index
            var across:=points[mini(width_index,k+1)]-points[maxi(0,k-1)]
            var down:=row[k]-prev[k]
            stream.set_normal(down.cross(across).normalized())
            stream.set_uv(Vector2(p.x,p.z if foam else t))
            stream.set_color(Color(1. if foam else .0,clampf(t,.0,1.),.0 if foam else edge))
            stream.add_vertex(p)

func _curtain(x:float,b:float,start:float,h:float)->void:
    var last:=PackedVector3Array()
    var slices:=21
    var sections:=maxi(3,ceili(b*2.4))
    var ripple:=rng.randf_range(.07,.33)
    for k in range(-1,slices+1):
        var t:=float(k)/slices
        var layer:=PackedVector3Array()
        for j in range(sections+1):
            var u:=float(j)/sections
            var bx:=x+(u-.5)*b
            var side:=sin(bx*5.91+t*2.7)+.41*sin(bx*11.+t*7.9)
            var xx:=bx+(u-.5)*b*t*.139+side*t*.066
            var y:=h-maxf(.0,t*t)*(h+.56)+.036*side
            var z:=start+t*(2.12+ripple)+.146*side
            if k==-1:z=-4.62
            layer.append(Vector3(xx,y,z))
        if k>=0:
            _ribbon(layer,last,t,1./slices,false)
        last=layer

func _patch()->void:
    var prev:=PackedVector3Array()
    for k in 8:
        var t:=float(k)/7.
        var row:=PackedVector3Array()
        for j in 36:
            var x:=(2.*j/35.-1.)*(width+1.19)
            var z:=1.27+t*(3.6+.51*sin(x*2.61)+.56*sin(x*4.97)+1.67*(1.-absf(x/width)))
            var y:=.03+.49*(1.-t)+.18*sin(x*9.14+t*2.14)*(1.-t)-.136*t*t
            row.append(Vector3(x,y,z))
        if k>0:_ribbon(row,prev,t,1./7.,true)
        prev=row

    # Small tufts catch the light even where spray is disabled.
    var tufts:=ceili(width*3.3)
    for i in tufts:
        var x:=lerpf(-width*.89,width*.89,float(i)/float(tufts-1))
        var p:=Vector3(x,.26,rng.randf_range(3.52,4.34))
        _tuft(p,rng.randf_range(.4,1.1))

func _tuft(center:Vector3,radius:float)->void:
    var top:=Vector3.UP
    for i in 7:
        var base:=Vector3.BACK.rotated(top,float(i)*TAU/7.)
        var next:=Vector3.BACK.rotated(top,float(i+1)*TAU/7.)
        for n:Vector3 in [base,top,next]:
            var p:=center+n*Vector3(1.,.89,.97)*radius
            stream.set_normal(n)
            stream.set_uv(Vector2(p.x,p.z))
            stream.set_color(Color(1.,.31,1.))
            stream.add_vertex(p)

func _spray(count:int)->void:
    for i in count:
        var pt:=Vector3(rng.randf_range(-width*.86,width*.86),.13,rng.randf_range(2.7,3.51))
        var shade:=Color(rng.randf(),rng.randf(),rng.randf(),rng.randf())
        for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
            mist.set_normal(Vector3.UP)
            mist.set_uv(uv)
            mist.set_color(shade)
            mist.add_vertex(pt)

func tick(seconds:float)->void:
    water.set_shader_parameter("seconds",seconds)
    if quality:veil.set_shader_parameter("seconds",seconds)
