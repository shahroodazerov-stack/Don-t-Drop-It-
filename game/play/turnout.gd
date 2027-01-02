## One small work site or roadside business per eligible road. Survey its
## footprint before the ground is meshed. The residents only respond once.
extends RefCounted
const Course:=preload("res://play/course.gd")
const Fleet:=preload("res://inspection/traffic.gd")
const Motion:=preload("res://inspection/motion.gd")
const Library:=preload("res://inspection/library.gd")
const CREWS:=[
    [1159,1176,1177,1181,1173,1180,1194,1186],
    [1189,1186,1176,1179,1175,1169,1191,1166],
    [1194,1164,1162,1164,1190,1188,1165,1172],
    [1178,1175,1191,1169,1163,1160,1178,1170],
    [1185,1182,1183,1188,1191,1184,1174,1173],
    [1167,1171,1166,1168,1169,1170,1172,1190],
    [1187,1174,1184,1160,1173,1190,1177,1175],
]
# Vehicle, employee, work clothes, item in hand, pack, local detail.
const ROSTER:={
    1159:[1078,1124,1135,0,1009],1160:[1091,1116,1131,1145,977],
    1162:[1077,1118,1132,1148,934],1163:[1069,1127,1138,1143,982],
    1164:[1081,1119,0,0,910],1165:[1070,1120,1130,0,904],
    1166:[1089,1115,1133,0,869],1167:[1067,1115,1130,1142,902],
    1168:[1074,1120,1131,0,903],1169:[1090,1121,0,1149,911],
    1170:[1092,1117,1136,1144,894],1171:[1072,1117,1141,0,917],
    1172:[1068,1129,1130,0,917],1173:[1093,1117,1131,0,912],
    1174:[1105,1122,1137,1147,874],1175:[1068,1116,1131,1145,465],
    1176:[1086,1123,1140,0,945],1177:[1087,1118,0,1148,956],
    1178:[1100,1128,1137,1145,974],1179:[1101,1116,1140,0,835],
    1180:[1085,1123,0,0,959],1181:[1113,1126,1134,0,952],
    1182:[1103,1117,1137,0,993],1183:[1102,1123,1138,0,991],
    1184:[1093,1117,1141,0,860],1185:[1103,1117,1130,0,993],
    1186:[1082,1121,1138,0,927],1187:[1108,1122,1134,1146,995],
    1188:[1093,1117,1131,0,942],1189:[1101,1116,1138,1143,984],
    1190:[1088,1115,1130,1142,914],1191:[1112,1124,1138,1147,877],
    1194:[1079,1119,1139,0,933]
}
const TIP:=25
const LATE:=3.1
const EARLY:=24.
const APRON:=preload("res://play/apron.gdshader")
const DYES:=["bd9477","876954","bd9e87","bbcbd1","cb8563","96898a","918d9a"]
var id:=0
var station:=.0
var side:=1.
var center:=Vector3.ZERO
var frame:=Basis.IDENTITY
var pivot:=Transform3D.IDENTITY
var length:=.0
var half:=.0
var flat:=.0
var panel:=Vector3.ZERO
var model:Node3D
var rider:Node3D
var passenger:Node3D
var host:Node3D
var crew:Node3D
var fleet:Fleet
var responding:=false
var reaction:=-1.
var allowed:=false
var spot:=Vector3.ZERO
var pose:=Transform3D.IDENTITY
var mark:Vector3
var score:=0
var ready:=false

func plan(r:Course,waters:Array[Dictionary]) ->void:
    var key:=int(r.job.key)
    var zone:=int(r.job.zone)
    var local:=key%8 if key<56 else (key*613+int(r.job.cargo/7.))%8
    var pick:=int(CREWS[zone][local])
    var size:=Library.vector(r.db.assets[pick].size)
    var want:=.58 if key%2 else .34
    if key==0:want=.79
    # The greeting and Feed share the same thumb. Put the milk crew
    # between Dot and Mittens, well clear of both feeding windows.
    if key==1:want=.71
    var cost:=INF
    var across:=maxf(3.32*r.span,3.5)
    half=maxf(3.42,size.x*.5+2.42)
    length=maxf(5.,size.z*.5+2.73)
    var shoulder:=across+half+.32
    for part in r.stretches:
        if part.id not in [625,626,627,628,629,630]:continue
        var s:=float(part.x)
        if s<r.start+47. or s>r.finish-48.:continue
        # Save the waterfall reveal and the last approach to the gantry.
        if key==0 and s<r.start+.61*r.distance:continue
        if absf(r.grade(s))>.046 or absf(r.grade(s-length))>.057 or absf(r.grade(s+length))>.057:continue
        var cost0:=absf(s-r.start-r.distance*want)
        if cost0>cost:continue
        var clear:=true
        for e in r.events:
            if absf(e.s-s)<length+12.:clear=false
        for water in waters:
            if absf(s-water.at)<length+float(water.length)*.5+14.:
                clear=false
                break
        if not clear:continue
        for nearby in r.stretches:
            if nearby.b<s-length-5. or nearby.a>s+length+5.:continue
            if nearby.id in Course.TUNNELS+[644,645,694]:clear=false
        if not clear:continue
        var aimed:=r.tangent(s,5.)
        aimed.y=.0
        aimed=aimed.normalized()
        for edge:float in [1.,-1.]:
            if zone==2 and edge>0.:continue
            if r.beside_bay(s,edge,length):continue
            var t:=r.at(s,shoulder*edge)
            var forward:=aimed*edge
            var normal:=aimed.cross(Vector3.UP)*edge
            var closest:=INF
            for k in r.points.size():
                var p:=r.points[k]-t
                if absf(p.x)>18. or absf(p.z)>18.:continue
                var u:=maxf(.0,absf(p.dot(normal))-half)
                var v:=maxf(.0,absf(p.dot(forward))-length)
                var gap:=sqrt(u*u+v*v)-r.across[k].length()
                closest=minf(closest,gap)
            if closest<.28:continue
            var rating:=cost0+(4. if (edge>0.)==(key%3==1) else .0)
            if rating>cost:continue
            id=pick
            cost=rating
            station=s
            side=edge
            frame=Basis.looking_at(forward,Vector3.UP,true)
            center=t
            center.y=r.at(s).y-.07
            pivot=Transform3D(frame,center)
            flat=center.y-.11
            # In this right-handed basis +X faces the road on both sides.
    allowed=id>0 and r.job.kind not in ["quiet","bear","live","haunt"]

func level(p:Vector3,d:float,y:float,span:float) ->float:
    var off:=p-center
    var u:=absf(off.dot(frame.x))-half
    var v:=absf(off.dot(frame.z))-length
    var edge:=maxf(u,v)
    if edge>3.7:return y
    return lerpf(y,flat,(1.-smoothstep(.46,3.7,edge))*smoothstep(2.96*span,3.72*span,d))

func inside(p:Vector3,radius:float) ->bool:
    if not id:return false
    var off:=p-center
    return absf(off.dot(frame.x))<half+radius and absf(off.dot(frame.z))<length+radius+.4

func nearby(s:float) ->bool:
    return ready and allowed and not responding and station-s>=-LATE and station-s<EARLY

func reset(town) -> void:
    if responding and crew:
        var row:=town.citizens.record(crew) as Dictionary
        Motion.pose(crew,row,"Shoulder_L",.0)
        Motion.pose(crew,row,"Elbow_L",.0)
        crew.position.y=.015
    reaction=-1.
    responding=false
    score=0

func credit(s:float,t:float)->bool:
    if not nearby(s):return false
    reaction=t
    responding=true
    score=TIP
    return true

func install(town)->void:
    if not id:return
    var r:Course=town.r
    var db:Library=town.db
    var row:Dictionary=db.assets[id]
    var entry:Array=ROSTER[id]
    var size:=Library.vector(row.size)
    var low:=Library.vector(row.minimum)
    var offset:=low+.5*size
    offset.y=low.y
    host=Node3D.new()
    host.name="LayBy_%04d"%id
    town.add_child(host)
    host.transform=pivot
    fleet=Fleet.new(db)
    var mat:=ShaderMaterial.new()
    mat.shader=APRON
    mat.set_shader_parameter("aggregate",Color(DYES[r.job.zone]))
    mat.set_shader_parameter("extent",Vector2(half,length))
    var platform:=MeshInstance3D.new()
    var plinth:=BoxMesh.new()
    plinth.size=Vector3(half*2.,.55,2.*length)
    platform.mesh=plinth
    platform.material_override=mat
    platform.position.y=-.275
    host.add_child(platform)
    # Retain the articulated service gear and stowed door positions.
    model=fleet.spawn(id)
    host.add_child(model)
    var direction:=-1. if id in [1170,1177,1182,1183,1188,1189] else 1.
    var yaw:=.0 if direction>0. else PI
    var travel:=Basis(Vector3.UP,yaw)
    pose=Transform3D(travel,Vector3(-.48,.009,.34)-travel*offset)
    model.transform=pose
    if id in [1170,1177]:
        rider=fleet.ride(model,"Platform")
    if id==1176:
        passenger=town.wildlife.animal(1020)
        if not fleet.board(model,passenger,-.39):
            passenger.free()
            passenger=null
    if r.job.night:fleet.lights(model,true)
    if id in [1166,1167,1168]:fleet.doors(model,1.,"entry")
    if id in [1164,1169]:fleet.doors(model,1.,"awning")
    crew=town.citizens.person(entry[0])
    host.add_child(crew)
    for i in range(1,4):
        if entry[i]:town.citizens.dress(crew,int(entry[i]))
    var z:=-side*(length-1.68)
    # Turn towards incoming traffic. Scene placement is measured from the
    # surveyed centreline, including the two wider trailer gauges.
    crew.position=Vector3(half-1.12,.015,z)
    crew.basis=Basis.looking_at(Vector3(1.,.0,-side*1.67).normalized(),Vector3.UP,true)
    spot=pivot*crew.position
    mark=spot+Vector3.UP*1.3
    panel=pivot*Vector3(half-.38,0.,side*(length-.51))
    var detail:=int(entry[4])
    var detail_size:=Library.vector(db.assets[detail].size)
    var pos:=Vector3(half-1.59,0.,-z*.85)
    var cap:=minf(1.,2.17/maxf(detail_size.x,detail_size.z))
    town._single(detail,pivot*pos,frame*Basis(Vector3.UP,PI*.5).scaled_local(Vector3.ONE*cap),87.)
    var stakes:=887 if r.job.night else (1014 if id==1159 else 875)
    town._single(stakes,panel,frame*Basis(Vector3.UP,PI-.41 if side>0. else .41),93.)
    town._cull(host,116.)
    ready=true
    animate(town,.0,center)

func animate(town,seconds:float,origin:Vector3)->void:
    if not ready:return
    var distance_m:=origin.distance_squared_to(center)
    if distance_m>10816.:return
    var t:=seconds-reaction
    var work:=.46+.25*sin(seconds*.794)
    if id in [1170,1177,1189,1181,1182,1183,1185,1188,1172,1175,1178,1173]:
        fleet.deploy(model,work)
    if id in [1171,1173,1181]:fleet.drive(model,0.,0.,seconds)
    if rider:town.citizens.gesture(rider,seconds*.61+.43)
    if passenger:town.wildlife.cycle(passenger,seconds*.41)
    if distance_m>3721.:return
    town.citizens.gesture(crew,seconds*(1.31 if responding and t<2.1 else .42))
    var look:=origin-spot
    look.y=.0
    if look.length_squared()>1.:
        crew.basis=Basis.looking_at(frame.transposed()*look.normalized(),Vector3.UP,true)
    var hop:=maxf(.0,sin(t*8.1))*(1.-smoothstep(1.,2.31,t)) if responding and t>=.0 else .0
    crew.position.y=.015+.277*hop
    if responding:
        var row:=town.citizens.record(crew) as Dictionary
        var greeting:=smoothstep(.0,.226,t)*(1.-smoothstep(1.96,2.41,t))
        if greeting>.0:
            Motion.pose(crew,row,"Shoulder_L",(-101.+17.*sin(t*15.))*greeting)
            Motion.pose(crew,row,"Elbow_L",(-28.+14.*sin(t*16.))*greeting)
        elif t>=2.41:
            Motion.pose(crew,row,"Shoulder_L",.0)
            Motion.pose(crew,row,"Elbow_L",.0)
