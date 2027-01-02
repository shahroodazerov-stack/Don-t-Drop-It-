## A finished corner. In this frame the shop front faces +Z, X runs
## along the pavement. The survey in corners.gd reserves the whole site.
extends RefCounted
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const Actor:=preload("res://play/actor.gd")
const Library:=preload("res://inspection/library.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const PAPER:=Color("ffdf9b")
const REED:=Color("c57d40")
const BARK:=Color("653633")
const IVY:=Color("2a7353")
const LIME:=Color("92b74f")
const TILE:=Color("bf5346")
const PUTTY:=Color("ffcb8b")
const IRON:=Color("39505d")
const GLASS:=Color("174356")
const BULB:=Color(.972,.602,.278,.589)
const ROAD:=Color("50606c")
var lot:Node3D
var town
var site
var w:float
var h:float
var g:=Tin.new()
var items:={}
var staff:Array[Dictionary]=[]
var twins:={}
var last:=-10.
var dye:Color
var moment:=0.

func open(t,patch,cloth:Color) -> void:
    town=t
    site=patch
    w=patch.half.x
    h=patch.half.y
    lot=Node3D.new()
    lot.name=patch.title
    lot.transform=Transform3D(patch.frame,patch.center)
    town.add_child(lot)
    for row in patch.rows:
        for item in row:
            if items.has(item.id):
                if not twins.has(item.id):twins[item.id]=[items[item.id]]
                twins[item.id].append(item)
            items[item.id]=item
    dye=cloth
    moment=fposmod(site.station*.298741,6.)
    dress()
    if not g.index.is_empty():
        var walls:=g.fit(lot,"Joinery")
        walls.visibility_range_end=140.
        walls.lod_bias=.592 if town.quality==0 else .847
        if town.quality==0:walls.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # Moving cutouts used to draw beyond the hills long after their rigs
    # had gone to sleep. Give a whole assembly the same horizon. Keep the
    # walls visible so that the buildings still read from across the valley.
    for part:GeometryInstance3D in lot.find_children("*","GeometryInstance3D",true,false):
        if part.visibility_range_end>0.:continue
        part.visibility_range_end=detail_range(3.85)
        part.visibility_range_end_margin=3.
        part.lod_bias=.53 if town.quality==0 else .762
        if town.quality==0:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    # Keep the baked surface. The arrays in the drawing tool can go.
    g=null

func dress() -> void:
    pass

func dimensions(id:int) -> Vector3:
    return Library.vector(town.db.assets[id].size)

## Rest an item on the surface at y, with its footprint centred on (x,z).
func detail_range(metres:float)->float:
    return range_for(town.quality,metres)

static func range_for(quality:int,metres:float)->float:
    var base:=32.+minf(74.,metres*7.4)
    return base*(.879 if quality==0 else 1.074 if quality==2 else 1.)

func put(id:int,x:float,z:float,size:=1.,y:=.0,angle:=.0) -> Dictionary:
    var spec:Dictionary=twins[id].pop_front() if twins.has(id) else items[id]
    spec.x=x
    spec.z=z
    spec.size=size
    spec.angle=angle
    spec.floor=y
    spec.depth=dimensions(id).z*size
    return spec

## Rail joints and floor sockets specify the model origin rather than
## the middle of its bounds. +Z is the front end of a rail vehicle.
func anchor(id:int,at:Vector3,size:=1.,yaw:=.0) -> Dictionary:
    var record:Dictionary=town.db.assets[id]
    var center:=Library.vector(record.minimum)+dimensions(id)*Vector3(.5,.0,.5)
    var p:=at+Basis(Y,yaw)*center*size
    return put(id,p.x,p.z,size,p.y,yaw)

func extra(id:int,x:float,z:float,size:=1.,y:=.0,angle:=.0) -> Node3D:
    var a:Dictionary=town.db.assets[id]
    var extent:=dimensions(id)
    var center:=Library.vector(a.minimum)+Vector3(extent.x,.0,extent.z)*.5
    var turn:=Basis(Y,angle).scaled(Vector3.ONE*size)
    var origin:Vector3=site.center+site.frame*(Vector3(x,y+.008,z)-turn*center)
    var node:Node3D=town._single(id,origin,site.frame*turn,minf(84.,detail_range(extent.length()*size)))
    if y<.24:
        town.ground_shade.oval(site.center+site.frame*Vector3(x,.0,z),site.frame*turn,Vector2(extent.x,extent.z)*.73+Vector2.ONE*.26,.83)
    return node

func helper(who:int,x:float,z:float,yaw:float,clip:String,y:=0.,size:=1.06) -> Actor:
    var a:=Actor.make(Actor.resident(who),who+int(site.station*9.))
    lot.add_child(a)
    if clip!="drive":a.on_foot()
    a.transform=Transform3D(Basis(Y,yaw).scaled(Vector3.ONE*size),Vector3(x,y+.018,z))
    a.mood="Smile"
    a.play(clip,.0)
    a.player.seek(fposmod(1.47*x+moment,1.65))
    a.advance(.0)
    town._cull(a,detail_range(2.18))
    staff.append({"actor":a,"home":a.transform,"clip":clip,"call":"flag" if who%2 else "pump","pace":.93+.034*(who%5)})
    return a

func animal(id:int,p:Vector3,yaw:=.0,size:=1.) -> Node3D:
    var a:Node3D=town.wildlife.animal(id)
    if not a:return null
    a.transform=Transform3D(Basis(Y,yaw).scaled_local(Vector3.ONE*size),p)
    lot.add_child(a)
    town._cull(a,detail_range(2.18))
    return a

func seated(who:int,seat:Vector3,yaw:=.0,size:=.947) -> Actor:
    var a:=helper(who,seat.x,seat.z,yaw,"drive",seat.y-.454*size,size)
    staff[-1].call=""
    for side:float in [-1.,1.]:
        a.reach("_L" if side<0. else "_R",Vector3(side*.189,.743,.268))
    return a

func tick(time:float,eye:Vector3) -> void:
    var dist:=eye.distance_squared_to(lot.position)
    if dist>78.*78.:
        if last>=0.:
            for one in staff:one.actor.hide()
            last=-10.
        return
    var viewer:Vector3=site.frame.transposed()*(eye-site.center)
    var dt:=clampf(time-last,.0,.12)
    var hail:bool=town.crowd.horn>.31 and dist<23.*23.
    var off:=time<last or last<0. or time-last>.51
    last=time
    var t:=time+moment
    for one in staff:
        var actor:Actor=one.actor
        actor.visible=dist<57.*57.
        if not actor.visible:continue
        if off:actor.settle()
        var answer:bool=hail and one.call!=""
        actor.play(one.call if answer else one.clip,.17,one.pace)
        actor.mood="Grin" if answer else "Smile"
        var delta:Vector3=actor.basis.transposed()*(viewer-actor.position)
        var interest:=1.-smoothstep(8.,22.,delta.length())
        if one.clip=="drive":interest*=.23
        actor.turn=Vector2(lerpf(.27*sin(t*1.51),clampf(atan2(delta.x,delta.z),-.73,.73),interest),.11*cos(2.17*t))
    move(t,hail,viewer)
    for one in staff:
        if one.actor.visible:one.actor.advance(dt)

func move(_t:float,_hail:bool,_view:Vector3) -> void:
    pass

## Timber box with raised corner pilasters, foot and eaves. The front plane
## is z. Keep inset windows clear of it by a few centimetres.
func house(x:float,z:float,width:float,depth:float,height:float,color:Color,trim:Color,base:=.0) -> void:
    var ground:=Vector3(x,base,z-depth*.5)
    g.block(ground+Y*height*.5,Vector3(width,height,depth),color)
    for side in [-1.,1.]:
        var front:Vector3=ground+X*side*(width*.5-.12)+Y*height*.5
        for edge in [-1.,1.]:
            g.block(front+Z*edge*(depth*.5-.1),Vector3(.29,height,.27),trim)
    var spans:=Vector3(width+.15,.14,depth+.16)
    g.block(ground+Y*(height-.3),spans,trim.darkened(.22))
    g.block(ground+Y*(height-.11),spans+Vector3(.21,.09,.21),trim)
    g.block(ground+Y*.2,Vector3(width+.17,.42,depth+.15),color.darkened(.38))
    g.block(ground+Y*.41,spans,trim)
    if height>3.85 and depth>2.1:
        # Side walls are the first face to come into view from the cab.
        var count:=maxi(1,floori(depth/2.68))
        for side in [-1.,1.]:
            g.pose=Transform3D(Basis(Y,side*PI*.5),ground+X*side*(width*.5+.038))
            for i in count:
                var u:=depth*((i+.5)/count-.5)
                window(Vector3(u,height*.641,.0),minf(1.44,depth/count*.487),minf(1.897,height*.338),trim,town.job.night and i%2==1)
                if height>6.49:window(Vector3(u,1.971,.0),minf(1.38,depth/count*.45),1.657,trim,false)
            g.pose=Transform3D.IDENTITY
    if base<.2:
        town.ground_shade.oval(site.center+site.frame*ground,site.frame,Vector2(width,depth)*.84+Vector2.ONE*.57,.91)

func window(at:Vector3,width:float,height:float,trim:Color,glow:=false,shutters:=false) -> void:
    var size:=Vector3(width,height,.13)
    g.block(at,size+Vector3(.24,.27,.02),trim.darkened(.13))
    g.block(at+Z*.052,size,BULB if glow else GLASS)
    g.block(at+Z*.132,Vector3(.065,height,.065),trim)
    g.block(at+Z*.132+Y*height*.12,Vector3(width,.065,.065),trim)
    if glow:
        var curtain:=Color(.873,.401,.199,.692)
        for side in [-1.,1.]:
            g.block(at+Z*.124+X*(width*.441*side),Vector3(.122*width,height,.022),curtain)
        g.block(at+Z*.126+Y*(height*.413),Vector3(width,.172*height,.022),curtain)
    else:
        g.block(at+Z*.121+Vector3(-.23*width,.30*height,.001),Vector3(.39*width,.24*height,.014),Color("437985"))
    g.block(at+Vector3(.0,-height*.5-.105,.062),Vector3(width+.43,.18,.32),trim)
    g.block(at+Vector3(.0,height*.5+.098,.053),Vector3(width+.34,.16,.24),trim)
    if shutters:
        for side in [-1.,1.]:
            var p:Vector3=at+X*side*(width*.71+.145)
            g.block(p,Vector3(.39*width,height+.05,.111),IVY)
            for i in 5:
                g.block(p+Y*(i-2.)*height*.185+Z*.065,Vector3(width*.331,.071,.09),Tin.PINE.lightened(.11))

func door(at:Vector3,width:float,height:float,col:Color,lit:=false) -> void:
    g.block(at+Y*height*.5,Vector3(width+.24,height+.22,.25),PAPER)
    g.block(at+Y*height*.5+Z*.1,Vector3(width,height,.17),col)
    g.block(at+Y*height*.27+Z*.18,Vector3(width-.23,height*.35,.08),col.darkened(.24))
    window(at+Y*height*.73+Z*.2,width*.58,height*.31,col.lightened(.07),lit)
    g.bulb(at+Vector3(width*.34,height*.47,.25),.088,Tin.HONEY)

func bench(x:float,z:float,width:float,depth:float,rise:float,paint:=IVY,base:=.0) -> void:
    var p:=Vector3(x,base,z)
    for a in [-1.,1.]:
        for b in [-1.,1.]:
            g.block(p+Vector3((width*.5-.15)*a,rise*.46,(depth*.5-.15)*b),Vector3(.17,rise*.92,.18),paint)
        g.block(p+Vector3(.0,rise*.41,(depth*.5-.17)*a),Vector3(width-.14,.12,.084),paint.darkened(.26))
    g.block(p+Y*(rise-.19),Vector3(width-.06,.19,depth-.08),paint)
    g.block(p+Y*(rise-.063),Vector3(width,.126,depth),REED)
    g.block(p+Y*(rise-.06)+Z*depth*.5,Vector3(width,.065,.023),PUTTY)

func planter(at:Vector3,len0:float,col:Color) -> void:
    g.block(at+Y*.23,Vector3(len0,.46,.56),TILE)
    g.block(at+Y*.434,Vector3(len0+.07,.105,.61),TILE.lightened(.22))
    var count:=ceili(len0*2.7)
    for i in count:
        var p:=at+Vector3(((i+.5)/count-.5)*len0,.54+.07*cos(i*2.3),.04*sin(i))
        g.oval(p,Vector3(.321,.203,.29),Tin.PINE if i%3 else IVY,7,4)
        g.oval(p+Vector3(-.144,.155,.014),Vector3(.095,.222,.083),LIME,6,3,Basis(Z,.681+.21*sin(i)))
        g.oval(p+Vector3(.067,.09,.222),Vector3(.21,.097,.136),LIME.darkened(.187),6,3,Basis(Z,.51))
        bloom(p+Vector3(.089,.186+.067*sin(i*4.),.174),.183 if i%3 else .131,col if i%4 else Tin.HONEY,i*2.031)
        if i%2:bloom(p+Vector3(-.103,.036,.312),.088,Tin.WHITE,i)
        if i%4==3:
            for j in 5:
                g.oval(p+Vector3(.089-.166*(j%2),-.017-.096*j,.33),Vector3(.101,.067,.052),IVY if j%2 else LIME,5,3,Basis(Z,.622 if j%2 else -.622))

func bloom(at:Vector3,r:float,col:Color,turn:=.0) -> void:
    # A folded paper corolla with one small brass stud in the centre.
    var face:=Basis(X,-.416)*Basis(Z,turn)
    var petals:=6
    for i in petals:
        var b:=face*Basis(Z,i*TAU/petals)
        var u:=b*X*r
        var v:=b*Y*r
        var k:=b*Z*r
        g.panel(at,at+u*.332+v*.737,at+v+k*.232,at-u*.332+v*.737,col)
        g.panel(at,at-u*.332+v*.737,at+v+k*.232,at+u*.332+v*.737,col.darkened(.208))
    g.rod(at,at+face*Z*r*.312,r*.38,REED if col==Tin.HONEY else Tin.HONEY,7,r*.281)

func crate(p:Vector3,size:=.93,pigment:=REED) -> void:
    g.block(p+Y*size*.46,Vector3(1.06,.92,.78)*size,pigment.darkened(.3))
    for i in 3:
        var across:=Vector3(1.11,.267,.84)*size
        g.block(p+Y*(.162+i*.31)*size,across,pigment.lightened(.07*i))
    for side in [-1.,1.]:
        var end:Vector3=p+X*side*.468*size
        g.block(end+Y*.467*size,Vector3(.119,.952,.906)*size,pigment.lightened(.21))
    g.block(p+Vector3(.0,.467,.44)*size,Vector3(1.13,.088,.057)*size,pigment.lightened(.27),Basis(Z,.722))

## A plank walk over the verge, or a strip of paving in town.
## Measure the gap to the road at this door. A bend can bring the
## asphalt closer to one edge of the plot than the other.
func path(x:float,wide:=1.771,rail:=false) -> void:
    var r=town.r
    var v:=site.frame as Basis
    var door_x:=INF
    for n in ceili(w*6.):
        var test:=x+ceilf(n*.5)*(.69 if n%2 else -.69)
        if absf(test)+wide*.5>w-.217:continue
        var clear:=true
        for off:float in [-.55,.0,.55]:
            var check:float=site.station-site.side*(test+off*wide)
            if town.valley.corners.railed(r.road(check),site.side):clear=false
        if clear:
            door_x=test
            break
    if door_x==INF:return
    x=door_x
    var p:Vector3=site.center+v*Vector3(x,.0,h)
    var station:float=site.station-site.side*x
    var span:=INF
    for u:float in [-.5,.0,.5]:
        var s:float=station-site.side*u*wide
        var kerb:Vector3=r.at(s,site.side*maxf(r.width(s),3.377*town.span))
        span=minf(span,(kerb-p).dot(v.z)-.08)
    if span<.589 or span>3.2:return
    var start:=Vector3(x,.0,h)
    var rise:float=r.at(station).y-p.y
    if absf(rise)>.482:return
    site.path_x=x
    site.path_half=wide*.5+.146
    var timber:bool=town.zone in [0,1,3,4]
    var tint:=Color(["bd905c","b68457","efcd90","b59168","b47d4d","898492","80969b"][town.zone])
    var count:=maxi(2,roundi(span/(.368 if timber else .56)))
    var stride:=span/count
    var y:=.0
    for i in count:
        var t:=(i+.5)/count
        var mid:=p+v.z*span*t
        var floor0:float=town.valley.elevation(mid)-p.y
        y=clampf(maxf(lerpf(.0,rise,t),floor0)+.026,y-.186,y+.191)
        var color:=tint.lightened(.032*((i+count)%3))
        var top:=start+Vector3(.0,y,span*t)
        g.block(top-Y*.214,Vector3(wide,.428,stride-.012),color)
        if timber:
            for side:float in [-1.,1.]:
                var peg:=top+X*side*(wide*.5-.13)
                g.rod(peg,peg+Y*.014,.037,BARK,5)
        else:
            var band:=top+Vector3(wide*.25*(1.-2.*(i%2)),.009,.0)
            g.block(band,Vector3(.024,.01,stride),ROAD)
    if rail:
        for side:float in [-1.,1.]:
            var at:=start+X*side*(wide*.5-.051)
            for j in 2:
                var stake:=at+Z*(.067+j*(span-.278))
                g.block(stake+Y*.334,Vector3(.14,1.085,.161),BARK)
                g.block(stake+Y*.902,Vector3(.183,.073,.201),PAPER)
            g.block(at+Z*(span*.5-.075)+Y*.761,Vector3(.126,.117,span),REED)

func _many(t:Tin,key:String,count:int) -> MultiMesh:
    var m:=MultiMesh.new()
    m.transform_format=MultiMesh.TRANSFORM_3D
    m.mesh=t.mesh()
    m.instance_count=count
    m.custom_aabb=AABB(Vector3(-w,.0,-h),Vector3(w*2.,8.,h*2.))
    var item:=MultiMeshInstance3D.new()
    item.multimesh=m
    item.name=key
    item.visibility_range_end=detail_range(2.918)
    item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    lot.add_child(item)
    return m
