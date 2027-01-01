## A folded delivery slip flies at the recorded pace. Only time and distance
## were saved, so keep it beside the racing line, clear of traffic and cargo.
extends MeshInstance3D
const Course:=preload("res://play/course.gd")
const PAPER:=Color("fff8db")
const BLUE:=Color("177eb1")
const INK:=Color("153c60")
const RED:=Color("ed4938")

func _init() -> void:
    name="AirMail"
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var paper:=SurfaceTool.new()
    paper.begin(Mesh.PRIMITIVE_TRIANGLES)
    var paint:=StandardMaterial3D.new()
    paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    paint.vertex_color_use_as_albedo=true
    paint.cull_mode=BaseMaterial3D.CULL_DISABLED
    paper.set_material(paint)
    var nose:=Vector3(0.,.06,.91)
    for side:float in [-1.,1.]:
        var keel:=Vector3(0.,-.3,-.54)
        var fold:=Vector3(side*.12,.0,-.49)
        var tip:=Vector3(side*.83,.21,-.75)
        var lip:=tip+Vector3(.04*side,.115,.02)
        _triangle(paper,nose,keel,fold,INK if side>0. else BLUE)
        _triangle(paper,nose,tip,lip,BLUE)
        # A pair of tapered slipstreams, folded into the same draw call.
        var wake:=tip+Vector3(.015*side,.0,-.13)
        _triangle(paper,wake,wake+Vector3(.107*side,.0,.0),wake+Vector3(.11*side,.045,-1.35),Color("aff4ff"))
        var dash:=wake+Vector3(-.12*side,-.013,-.09)
        _triangle(paper,dash,dash+Vector3(.082*side,.0,.0),dash+Vector3(.025*side,.015,-.61),PAPER)
        # Print the stripes into the wing rather than floating decals above it.
        var near:=nose
        var far:=nose
        for band:Array in [[.58,PAPER],[.72,BLUE],[.78,PAPER],[.9,RED],[1.,PAPER]]:
            var a:=nose.lerp(fold,band[0])
            var b:=nose.lerp(tip,band[0])
            var tint:Color=band[1] if side>0. else band[1].darkened(.14)
            _triangle(paper,near,a,b,tint)
            if near!=nose:_triangle(paper,near,b,far,tint)
            near=a
            far=b
    mesh=paper.commit()
    hide()

func _triangle(sheet:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tint:Color) -> void:
    sheet.set_color(tint)
    sheet.add_vertex(a)
    sheet.add_vertex(b)
    sheet.add_vertex(c)

func fly(route:Course,progress:float,truck_s:float,seconds:float,motion:float) -> void:
    var s:=route.start+progress*route.distance
    var gap:=s-truck_s
    visible=progress>.0 and progress<1. and gap> -3. and gap<62.
    if not visible:return
    var over:=route.frame(s,-minf(2.65,route.width(s)*.77),2.5)
    var bank:=clampf(route.bend(s)*-8.,-.57,.57)
    var bob:=sin(seconds*3.1)*motion
    var lift:=3.13+.16*bob
    var size:=smoothstep(.0,.75,seconds)*smoothstep(-3.,.6,gap)*(1.-smoothstep(44.,62.,gap))
    size*=lerpf(.74,1.55,smoothstep(.0,19.,gap))
    visible=size>.01
    if not visible:return
    var roll:=bank+.27+.13*motion*sin(seconds*3.)
    var turn:=Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,-.16-.055*bob)
    transform=Transform3D((over.basis*turn).scaled(Vector3.ONE*size),over.origin+Vector3.UP*lift)
