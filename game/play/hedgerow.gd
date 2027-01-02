## The wind leaves tall seed heads on the high side of the bank.
## Three shapes share the flower shader. Roots and shadows use the same
## triangles as the road verge, including the fold below each hill.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Course:=preload("res://play/course.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const TIP:=Color(1.,1.,1.,.0)
const LEAVES:=[
    ["2b7337","8eaf3d","ffd351","ffffd9","eba730"],
    ["125e50","8da13c","f4832e","bc4b26","f3b629"],
    ["0e7464","70b257","f84256","ffb0c4","fff468"],
    ["205969","bacfc7","f84128","ffe9af","ffe8dc"],
    ["915236","dc9c48","f7ce57","ee4026","ff7e29"],
    ["135751","3b906e","f54769","fac884","ffe182"],
    ["40507a","ab6d69","37dfc4","efb43b","f4e6eb"]]
var groups:={}
var zone:=0
var count:=0
var low:Color
var rim:Color
var rng:=RandomNumberGenerator.new()
var assets:Array[ArrayMesh]=[]

func plant(town)->void:
    name="Hedges"
    var r:Course=town.r
    zone=town.zone
    low=Color(LEAVES[zone][0])
    rim=Color(LEAVES[zone][1])
    rng.seed=town.job.seed+128376
    for i in 3:
        var g:=Tin.new()
        if i==0:_rise(g)
        elif i==1:_seed(g)
        else:_bunch(g)
        var mesh:=g.mesh()
        if i!=0 or zone in [0,1,2,5]:mesh.surface_set_material(0,town.bank.paint[0])
        assets.append(mesh)
    _thicket(town)
    var bed:=town.doorstep as Node3D
    if bed:
        # A taller back and short scalloped sides. Leave a break in
        # front for the rabbit, pail and other moving parts.
        for i in 10:
            var off:=Vector3((i-4.5)*.873,-.073,-1.659-.483*rng.randf())
            _root(town,bed.transform*off,0,rng.randf_range(1.08,1.736),true)
        for s:float in [-1.,1.]:
            for j in 8:
                var off:=Vector3(s*(2.871+rng.randf()),.0,j*.391-1.464)
                _root(town,bed.transform*off,1+(j%2),rng.randf_range(.47,.875) if s==town.doorstep.side else rng.randf_range(.738,1.337),true)
    # The edge of the unloading apron is left free for the ramp. Where
    # the bank runs down to the creek, let the water cut the planting short.
    for arrival in [false,true]:
        var at:=r.finish if arrival else r.start
        var shoulder:=-r.apron(arrival)
        for i in 5:
            var station:=at+(-1. if arrival else 1.)*(i*5.376+rng.randf_range(2.,4.))
            if not arrival and bed and absf(station-town.doorstep.along)<4.1:continue
            _bed(town,station,shoulder,rng.randf_range(2.216,5.51),true)
        if not arrival:
            # Low borders on the departure side begin past the loading
            # ramp and stay beside the road, clear of every shopfront.
            if zone!=5:
                for j in 3:
                    _bed(town,at+10.471+j*5.314,-shoulder,1.932+.153*j,true)
        else:
            for j in 2:
                _bed(town,at+8.6+j*5.646,shoulder,5.19+j*1.86,true)
    if zone!=5:
        for s in ceili(r.distance/27.2):
            var at:=r.start+33.+s*26.714+rng.randf_range(-3.,3.)
            if at>r.finish-32.:break
            _bed(town,at,1. if (s+int(town.job.key))%2 else -1.,rng.randf_range(2.71,6.831),false)
    for tag:Vector3i in groups:
        var pos:Vector3=groups[tag][0][0].origin
        var node:=MultiMeshInstance3D.new()
        var mm:=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_colors=true
        mm.use_custom_data=true
        mm.mesh=assets[tag.y]
        mm.instance_count=groups[tag].size()
        for i in mm.instance_count:
            var item:Array=groups[tag][i]
            var pose:Transform3D=item[0]
            pose.origin-=pos
            mm.set_instance_transform(i,pose)
            mm.set_instance_color(i,item[2])
            mm.set_instance_custom_data(i,item[1])
        node.multimesh=mm
        node.position=pos
        node.lod_bias=.336
        node.visibility_range_end=74.
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(node)
    groups.clear()

func _bed(town,at:float,shoulder:float,depth:float,near:bool)->void:
    var r:Course=town.r
    if at>r.total or at<.0 or r.is_bridge(at) or r.road(at).kind!="lane" or r.road(at).id in [694,1238,1269]:return
    var wide:=maxf(r.width(at),3.362*r.span)+(.92 if zone==5 else .0)
    var extent:=rng.randf_range(2.43,3.956)
    var wind:=rng.randf_range(-.55,.55)
    var round0:=rng.randf()<.732
    for j in (13 if near else 9):
        var u:=rng.randf_range(-1.,1.)
        var s:=at+u*extent
        var k:=0 if round0 and j<4 else (1 if j%3 else 2)
        var gap:=depth+u*extent*wind+rng.randf_range(-.36,.78)
        if k:gap-=rng.randf_range(.37,1.768)
        var x:=wide+maxf(gap,1.463 if not k else .948)
        var pos:Vector3=town.valley.ground(s,x*shoulder)
        var factor:=rng.randf_range(.713,1.441)*(.78 if k and absf(u)>.534 else 1.)
        var side_bed:=near and shoulder==r.apron(false)
        var narrow:=side_bed and s>r.start+6.33 and s<r.start+24.81 and x<wide+2.971
        if side_bed:
            if not narrow:continue
            factor*=.813
        # The broad yard reservation protects the distant doors and
        # transfer arm. The opposite verge is safe on either approach.
        if absf(pos.y-r.at(s).y)>1.664 or not town.space(pos,.283 if k else .549,.0,near):continue
        if town.doorstep:
            var here:Vector3=town.doorstep.transform.affine_inverse()*pos
            if absf(here.x)<3.43 and absf(here.z)<2.19:continue
        _root(town,pos,k,factor,false)

func _root(town,p:Vector3,k:int,factor:float,screen:bool)->void:
    var ground=town.valley
    p.y=ground.elevation(p)
    if ground.submerged(p) or p.y< -49.:return
    if ground.from_path(p)<3.471*town.span+(.73 if k==0 else .512):return
    if screen and (town._taken(p,.482) or town.shore.in_view(p,.7)):return
    var rise:=Vector3(ground.elevation(p-X*.42)-ground.elevation(p+X*.42),
        .84,ground.elevation(p-Z*.42)-ground.elevation(p+Z*.42))
    if rise.normalized().y<.794:return
    var a:=Basis(Quaternion(Y,rise.normalized()))*Basis(Y,rng.randf()*TAU)
    var scale_by:=Vector3(factor,factor*rng.randf_range(.826,1.292),factor)
    var pose:=Transform3D(a.scaled_local(scale_by),p-Y*.036)
    var tag:=Vector3i(floori(p.x/49.),k,floori(p.z/49.))
    var ink:=Color(LEAVES[zone][2+rng.randi_range(0,2)])
    ink.a=rng.randf()
    var shade:=rng.randf_range(.847,1.)
    groups.get_or_add(tag,[]).append([pose,ink,Color(shade,shade*1.014,shade*.978)])
    ground_shade(town,p,a,factor,k)
    count+=1

func ground_shade(town,p:Vector3,a:Basis,factor:float,k:int)->void:
    var size:=.896 if k==0 else .443
    town.ground_shade.oval(p,a,Vector2(size,size*.853)*factor,.767 if k==0 else .457)

# A broken line behind the opening, and against the bare field opposite
# the customer. Keep the band between it and the road open for the camera.
const COPSE:=[[737,738,742],[731,732,735],[748,749,750],[734,732,733],
    [758,840,756],[753,750,747],[735,754,750]]

func _thicket(town)->void:
    var r:Course=town.r
    for arrival in [false,true]:
        var edge:=r.finish if arrival else r.start
        var side:=-r.apron(arrival)
        var limit:=5 if zone in [1,3] else (2 if zone in [5,4] else 3)
        var base:=rng.randf_range(9.86,14.236)
        for n in limit:
            var off:=rng.randf_range(-3.51,-.7)+n*4.416
            if not arrival:off+=7.13
            var station:=clampf(edge+off,1.,r.total-1.)
            var gap:=base+3.42*sin(n*3.639+1.135*side)
            var p:Vector3=town.valley.ground(station,(gap+(r.span-1.)*3.35)*side)
            var id:int=COPSE[zone][(n+int(town.job.key))%3]
            var size:=rng.randf_range(.578,.93)*(.748 if zone in [4,5] else 1.)
            var radius:=clampf(town.db.assets[id].size[0]*size*.37,.801,3.121)
            if not town.space(p,radius,1.231) or town.fair.obscured(p,radius*1.91):continue
            if town.shore.in_view(p,radius) or town.valley.submerged(p):continue
            if town.doorstep and p.distance_to(town.doorstep.position)<radius+3.57:continue
            var a:=Basis(Y,rng.randf()*TAU).scaled_local(Vector3.ONE*size)
            town._stamp(id,Transform3D(a,p-Y*.184),97.,radius)
            for j in 4:
                var crown:=a.z*1.34*cos(1.57*j)+a.x*1.153*sin(1.57*j)
                _root(town,p+crown,0,rng.randf_range(.86,1.31),true)

func _rise(g:Tin)->void:
    if zone in [0,1,2,5]:
        # Two cuts of leaf, a dark underbody and a run of sunlit tops.
        g.oval(-Y*.019,Vector3(.968,.439,.702),low,7,4)
        for j in 5:
            var a:=TAU*j/5.
            var p:=Vector3(.546*cos(a),.313+.158*cos(a+1.81),.396*sin(a))
            g.oval(p,Vector3(.436,.394,.366),low.lerp(rim,.187+.121*j),6,4)
            if j%2==0 and zone!=1:
                g.oval(p+Y*.237+X*.209,Vector3(.089,.118,.124),TIP,5,3)
                g.oval(p+Y*.282+X*.109+Z*.07,Vector3(.074,.097,.091),TIP,5,3)
        g.oval(Y*.586,Vector3(.523,.364,.387),rim,7,4)
        return
    var dust:=Color(["d3e6eb","bf6438","a16354","736277"][zone-3])
    g.oval(-Y*.096,Vector3(.968,.476,.786),dust.darkened(.235),7,4)
    g.oval(Vector3(.273,.197,.098),Vector3(.734,.562,.697),dust,6,4,Basis(Z,.246))
    if zone==3:
        g.oval(Vector3(.241,.398,.104),Vector3(.781,.417,.699),Tin.WHITE,7,4,Basis(Z,.215))
    else:
        g.oval(Vector3(-.407,.158,.376),Vector3(.381,.314,.367),dust.lightened(.237),5,3)
        g.oval(Vector3(-.049,.174,-.552),Vector3(.411,.635,.393),dust.darkened(.165),5,3,Basis(Z,-.37))

func _seed(g:Tin)->void:
    for i in 5:
        var a:=Basis(Y,i*2.447)
        var head:=a.x*.332+Y*(.249+.279*absf(cos(2.69*i)))
        var p:=head*.611
        var w:=a.z*.102
        g.panel(-Y*.133,p-w,head,p+Y*.048,low)
        g.panel(-Y*.133,p+Y*.048,head,p+w,rim)
    var high:=.834 if zone in [0,1,4] else .619
    var spear:=Y*high-X*.163
    g.rod(-Y*.142,spear,.019,low,4,.012)
    if zone in [0,3,4,5]:
        g.oval(spear,Vector3(.069,.219,.068),TIP,5,3,Basis(Z,.427))
        g.rod(-Y*.071,Y*.68+X*.178,.014,rim,4)
        g.oval(Y*.721+X*.191,Vector3(.052,.176,.064),TIP,5,3,Basis(Z,-.343))
    elif zone in [1,2]:
        g.oval(spear,Vector3(.216,.146,.207),TIP,6,4)
        g.oval(spear-Y*.037,Vector3(.19,.081,.184),Tin.CREAM,6,3)
        g.rod(spear-Y*.341,spear-Y*.07,.053,Tin.CREAM,4)
    else:
        g.rod(Y*.037,spear,.097,TIP,5,.062)
        g.rod(spear,spear+Y*.164,.081,Tin.WHITE,5,.0)

func _bunch(g:Tin)->void:
    for i in 11:
        var a:=Basis(Y,2.299*i)
        var len0:=.188+.267*absf(cos(1.673*i))
        var foot:=a.z*len0*.326-Y*.146
        var tip:=a.z*len0+Y*(.663-len0+.086*sin(i*3.947))
        var wing:=a.x*(.052 if zone==0 else .116)
        var mid:=foot.lerp(tip,.574)+Y*.065
        g.panel(foot,mid+wing,tip,mid-Y*.037,low)
        g.panel(foot,mid-Y*.037,tip,mid-wing,rim)
        if i%4==1:g.oval(tip,Vector3(.081,.089,.081),TIP,4,3)
