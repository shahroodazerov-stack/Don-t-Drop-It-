## Riverton's courtyards sit in the gaps between the pavement and
## the second street. A small radius survey keeps them off the rails.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const LIMESTONE:=Color("c2aa8d")
const ROSE:=Color("bf704e")
const PALE:=Color("e1c594")
const PLUM:=Color("643552")
const BLUE:=Color("325073")
const PINE:=Color("105a55")
const SKY:=Color("82ced4")
const LEAF:=Color("689553")
const LIME:=Color("bad25f")
const CAFE:=0
const POOL:=1
const PAPER:=2
const TREE:=3
const VAN:=4
const FRAME:=5
const COUNT:=6
const EDGE:=2.426
const PATRONS:=[1074,1090,1089,1081,1092,1070,1111]
const IDS:=["Cafe","Heron","EveningNews","Gardens","IceCream","Roses"]
static var shapes:=[]
static var loose:=[]
var sites:Array[Dictionary]=[]
var moving:Array[MeshInstance3D]=[]
var rng:=RandomNumberGenerator.new()
var visits:=0

# Separate batches for the moving parts. Only turn the ones near the eye.
func fill(town)->void:
    name="Courtyards"
    rng.seed=town.job.seed+213823
    if shapes.is_empty():_cut()
    var groups:Array[Array]=[]
    for i in COUNT:groups.append([])
    var r=town.r
    var district:=int(town.job.key)%COUNT
    var slot:=0
    var left:=1. if rng.randf()>.5 else -1.
    var stop:float=r.finish+8.
    var last_guest:=INF
    while stop>=r.start-7.:
        for side:float in [left,-left]:
            var type:=(district+slot)%COUNT
            if slot>=COUNT and rng.randf()<.24:type=TREE
            var parcel:=_lot(town,stop,side)
            if parcel.is_empty():continue
            var frame:Transform3D=parcel.pose
            var street:Vector3=frame.origin
            groups[type].append(frame)
            town.used(street,EDGE+.224)
            town.ground_shade.oval(street,frame.basis,Vector2(2.75,2.75),.63)
            parcel.type=type
            sites.append(parcel)
            if type in [CAFE,POOL,VAN]:
                var piece:=MeshInstance3D.new()
                piece.name=IDS[type]+"Moving"
                piece.mesh=loose[type]
                piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                piece.transform=frame
                piece.set_meta("site",sites.size()-1)
                piece.visibility_range_end=65.
                add_child(piece)
                moving.append(piece)
            if type in [VAN,PAPER,CAFE] and last_guest-parcel.s>58. and visits<6:
                var near:=Vector3(-1.368,.0,.876)
                if type==CAFE:near=Vector3(-1.482,.0,.975)
                town.crowd.add(town,PATRONS[(visits+district)%PATRONS.size()],frame*near,parcel.s)
                last_guest=parcel.s
                visits+=1
            slot+=1
        stop-=rng.randf_range(9.236,14.42)
        left=-left
    for i in COUNT:
        var poses:=groups[i]
        if poses.is_empty():continue
        var lot:=MultiMesh.new()
        lot.transform_format=MultiMesh.TRANSFORM_3D
        lot.mesh=shapes[i]
        lot.instance_count=poses.size()
        for j in poses.size():lot.set_instance_transform(j,poses[j])
        var batch:=MultiMeshInstance3D.new()
        batch.name=IDS[i]
        batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        batch.multimesh=lot
        add_child(batch)

func _lot(town,s:float,side:float)->Dictionary:
    var field=town.valley
    var r=town.r
    for distance0:float in [8.32,11.54,16.91]:
        var station:=s+rng.randf_range(-2.51,2.51)
        if station>r.total-2. or station<2.:continue
        var at:Vector3=field.ground(station,side*(r.width(station)+distance0-.236))
        if field.submerged(at) or town.fair.obscured(at,EDGE+.8):continue
        if not town.space(at,EDGE+.291,1.69):continue
        var low:=at.y
        var high:=at.y
        var clear:=true
        for j in 20:
            var p:=at+(X*cos(j*TAU/20.)+Z*sin(j*TAU/20.))*EDGE
            p.y=field.elevation(p)
            if field.submerged(p):
                clear=false
                break
            low=minf(low,p.y)
            high=maxf(high,p.y)
        if not clear or high-low>.741:continue
        at.y=high+.096
        var forward:Vector3=r.at(station)-at
        forward.y=.0
        if forward.length_squared()<72.:continue
        var face:=Basis.looking_at(forward.normalized(),Y,true)
        return {"pose":Transform3D(face*Basis(Y,-side*.29),at),"s":station}
    return {}

func tick(t:float,eye:Vector3,horn:float)->void:
    for part in moving:
        var i:int=part.get_meta("site")
        var place:=sites[i]
        var seat:Transform3D=place.pose
        if eye.distance_squared_to(seat.origin)>4900.:continue
        var phase:=t+float(i)*1.39
        var stir:=smoothstep(.0,.5,horn)
        match place.type:
            CAFE:
                var turn:=.244*sin(phase*1.427)+stir*.286
                part.transform=seat*Transform3D(Basis(Y,turn),Y*2.898)
            POOL:
                var toss:=.22*sin(phase*3.)+.31*stir
                part.transform=seat*Transform3D(Basis(Y,phase*.94).scaled(Vector3(1.,1.+toss,1.)),Y*.547)
            VAN:
                var nod:=.155*sin(phase*2.31)+stir*.29
                part.transform=seat*Transform3D(Basis(Z,nod),Vector3(.871,2.714,-.349))

func _cut()->void:
    for type in COUNT:
        var art:=Tin.new()
        var motion:=Tin.new()
        art.rod(-Y*.876,-Y*.132,EDGE-.04,ROSE,12)
        art.rod(-Y*.132,O,EDGE,LIMESTONE,12)
        art.rod(-Y*.039,Y*.008,EDGE-.209,PALE,12)
        match type:
            CAFE:_cafe(art,motion)
            POOL:_fountain(art,motion)
            PAPER:_news(art)
            TREE:_green(art)
            VAN:_gelato(art,motion)
            FRAME:_roses(art)
        shapes.append(art.mesh())
        loose.append(null if motion.index.is_empty() else motion.mesh())

func _chair(a:Tin,at:Vector3,b:Basis,wide:bool)->void:
    var w:=.97 if wide else .364
    var colour:=PINE if wide else Tin.RED
    for side:float in [-1.,1.]:
        a.rod(at+b*Vector3(w*.81*side,.0,.087),at+b*Vector3(w*.81*side,.504,.087),.067,BLUE,5)
        a.rod(at+b*Vector3(w*.82*side,.022,-.212),at+b*Vector3(w*.82*side,1.256,-.33),.066,BLUE,5)
    a.block(at+Y*.473,Vector3(w*2.,.136,.622),colour,b)
    for j in 2:
        a.block(at+b*Vector3(.0,.881+.25*j,-.304),Vector3(w*2.,.183,.101),colour,b)

func _cafe(a:Tin,sail:Tin)->void:
    _chair(a,Vector3(1.202,.0,.297),Basis(Y,-1.731),false)
    _chair(a,Vector3(-.58,.0,-1.247),Basis(Y,.427),false)
    a.rod(O,Y*2.94,.083,Tin.WOOD)
    a.rod(Y*.882,Y*1.023,.742,Tin.WHITE,12)
    for j:float in [-1.,1.]:
        var tea:=Vector3(j*.412,1.022,.15)
        a.rod(tea,tea+Y*.184,.114,Tin.BLUE,7,.151)
        a.rod(tea+Y*.182,tea+Y*.193,.101,Tin.WOOD,7)
    for i in 12:
        var rim:=Vector3(cos(i*TAU/12.),.0,sin(i*TAU/12.))*1.861
        var end:=Vector3(cos((i+1)*TAU/12.),.0,sin((i+1)*TAU/12.))*1.861
        var tint:=Tin.RED if i%2 else Tin.CREAM
        var cap:=(rim+end)*.004+Y*.691
        sail.panel(rim,end,cap,cap-Y*.007,tint)
        sail.panel(cap,end,rim,cap-Y*.007,tint)
        sail.panel(end,end-Y*.211,rim-Y*.211,rim,tint)
        sail.panel(rim,rim-Y*.211,end-Y*.211,end,tint)
    sail.bulb(Y*.737,.13,Tin.HONEY)

func _fountain(a:Tin,water:Tin)->void:
    a.rod(O,Y*.545,1.91,BLUE,12,2.067)
    a.rod(Y*.458,Y*.557,2.123,LIMESTONE,12)
    a.rod(Y*.554,Y*.574,1.866,Tin.SEA,16)
    a.rod(Y*.545,Y*2.17,.524,LIMESTONE,10,.253)
    a.rod(Y*2.,Y*2.51,.487,PINE,10,1.132)
    a.rod(Y*2.47,Y*2.645,1.173,PALE,12)
    a.rod(Y*2.64,Y*2.672,1.035,SKY,12)
    # A brass heron, one foot tucked up and the other in the water.
    a.rod(Y*2.62,Y*3.26,.068,Tin.BRASS)
    a.oval(Y*3.314,Vector3(.568,.263,.237),Tin.HONEY)
    a.rod(Vector3(.292,3.38,.0),Vector3(.559,3.995,.0),.113,Tin.BRASS,8,.079)
    a.oval(Vector3(.58,3.991,.0),Vector3(.208,.181,.138),Tin.HONEY)
    a.rod(Vector3(.719,3.991,.0),Vector3(1.207,3.88,.0),.109,Tin.BRASS,7,.011)
    a.bulb(Vector3(.646,4.02,.13),.037,Tin.INK)
    for k in 7:
        var ray:=Vector3(cos(TAU*k/7.),.0,sin(TAU*k/7.))
        var p:=Y*.031+ray*.462
        for j in 5:
            var u:=(j+1)*.2
            var end:=ray*(.462+u*1.19)+Y*(.031+u*(1.-u)*4.1)
            water.rod(p,end,.049,SKY,5)
            p=end
        water.bulb(p+Y*.047,.112,Tin.WHITE)

func _news(a:Tin)->void:
    var hub:=-Z*.482
    a.block(hub+Y*1.388,Vector3(2.593,2.752,1.111),PINE)
    a.block(hub+Y*1.672+Z*.541,Vector3(2.277,1.799,.168),PLUM)
    for j in 2:
        var shelf:=hub+Y*(.763+j*.662)+Z*.769
        a.block(shelf,Vector3(2.64,.131,.584),Tin.WOOD)
        for i in 5:
            var front:=shelf+X*((i-2)*.451)+Y*.311+Z*.21
            var ink:Color=[Tin.RED,PALE,LIME,SKY,Tin.CREAM][(i+j*3)%5]
            a.block(front,Vector3(.406,.494,.143),ink)
            a.block(front+Y*.154+Z*.083,Vector3(.333,.075,.035),BLUE)
            a.block(front-X*.045-Y*.071+Z*.083,Vector3(.215,.21,.035),ROSE)
    for i in 9:
        var strip:=Vector3((i-4)*.361,2.821,.498)
        var dye:=Tin.HONEY if i%2==0 else Tin.CREAM
        a.block(strip,Vector3(.365,.167,1.541),dye,Basis(X,.196))
        a.block(strip+Vector3(.0,-.245,.718),Vector3(.364,.282,.134),dye)
    a.block(hub+Y*3.021,Vector3(2.89,.422,1.48),PINE)
    a.block(hub+Y*3.304,Vector3(2.382,.157,1.275),BLUE)
    var face:=Vector3(.0,3.131,.383)
    a.rod(face,face+Z*.18,.614,Tin.HONEY,16)
    a.rod(face+Z*.171,face+Z*.204,.529,Tin.WHITE,16)
    a.rod(face+Z*.234,face+Vector3(.212,.338,.234),.036,Tin.DEEP,6)
    a.rod(face+Z*.234,face+Vector3(-.243,.145,.234),.05,Tin.DEEP,6)
    a.bulb(face+Z*.273,.064,Tin.RED)

func _green(a:Tin)->void:
    var p:=Vector3(-.69,.0,-.685)
    a.rod(p+Y*.12,p+Y*2.686,.189,Tin.WOOD,8,.132)
    a.block(p+Y*.197,Vector3(1.893,.432,1.532),ROSE)
    a.block(p+Y*.439,Vector3(1.782,.13,1.424),LEAF)
    for n in 5:
        var arm:=Vector3(cos(n*TAU/5.),.16,sin(n*TAU/5.))
        var twig:=p+Y*2.64+arm*.961
        a.rod(p+Y*1.779,twig,.121,Tin.WOOD,6,.062)
        a.oval(twig,Vector3(.999,1.154,.998),LEAF if n%2 else PINE,7,5)
        a.oval(twig+Y*.683,Vector3(.722,.736,.746),LIME if n%2 else LEAF,7,4)
    a.oval(p+Y*4.271,Vector3(1.232,1.54,1.259),LEAF,9,6)
    _chair(a,Vector3(.375,.0,.76),Basis(Y,.0),true)
    var lamp:=Vector3(1.732,.0,-.851)
    a.rod(lamp,lamp+Y*3.315,.092,BLUE)
    a.rod(lamp,lamp+Y*.681,.234,PINE,8,.165)
    var lamp_top:=lamp+Y*3.344
    a.rod(lamp_top-Y*.177,lamp_top+Y*.508,.269,Tin.LIGHT,6,.371)
    a.rod(lamp_top+Y*.466,lamp_top+Y*.834,.481,PINE,6,.071)
    a.bulb(lamp_top+Y*.853,.112,Tin.HONEY)

func _gelato(a:Tin,sweet:Tin)->void:
    var hub:=-Z*.136
    for s:float in [-1.,1.]:
        var foot:=hub+X*s*1.183+Y*.527
        a.rod(foot-Z*.114,foot+Z*.114,.511,Tin.RED,14)
        a.rod(foot+Z*.112,foot+Z*.138,.414,Tin.WHITE,14)
        a.rod(foot+Z*.137,foot+Z*.183,.227,Tin.BLUE,10)
        a.rod(hub+s*X*1.03,hub+s*X*1.03+Y*2.357,.069,Tin.WOOD,7)
    a.block(hub+Y*.901,Vector3(2.19,1.042,1.072),Tin.SEA)
    a.block(hub+Y*1.415,Vector3(2.478,.164,1.281),Tin.WHITE)
    a.heart(hub+Y*.93+Z*.556,.441,Tin.RED)
    for i in 9:
        var c:=Vector3((i-4)*.323,2.525,-.3)
        var paint:=BLUE if i%2==0 else Tin.CREAM
        a.block(c,Vector3(.327,.301,1.835),paint)
        a.block(c-Y*.195+Z*.854,Vector3(.322,.311,.148),paint)
    for i in 4:
        var p:=Vector3((i-1.5)*.397,1.6,.186)
        a.rod(p-Y*.136,p+Y*.113,.151,Tin.BRASS,7)
        a.oval(p+Y*.093,Vector3(.158,.21,.154),[Tin.PINK,Tin.CREAM,Tin.SEA,Tin.WOOD][i],8,5)
    sweet.rod(O,Y*1.045,.059,Tin.HONEY,10,.431)
    sweet.rod(Y*.783,Y*1.049,.379,ROSE,10,.456)
    sweet.bulb(Y*1.118,.52,Tin.PINK)
    sweet.bulb(Vector3(-.079,1.69,.128),.316,Tin.WHITE)
    sweet.bulb(Vector3(-.101,1.973,.189),.134,Tin.RED)

func _roses(a:Tin)->void:
    for s:float in [-1.,1.]:
        var bed:=Vector3(1.496*s,.0,.0)
        a.block(bed+Y*.364,Vector3(.809,.728,2.42),ROSE)
        a.block(bed+Y*.722,Vector3(.947,.196,2.572),LIMESTONE)
        a.block(bed+Y*.856,Vector3(.795,.289,2.359),LEAF)
        a.rod(bed+Y*.864,bed+Y*2.964,.123,PINE)
        for i in 5:
            var top:=bed+Vector3(.185*cos(i*PI),1.143+.119*sin(i*2.81),i*.46-.904)
            a.oval(top,Vector3(.177,.369,.153),LIME,6,4,Basis(Z,.402*i))
            a.bulb(top+Y*.223,.175,Tin.RED if i%2==0 else Tin.PINK)
    _chair(a,-Z*.631,Basis.IDENTITY,true)
    for i in 3:a.block(Vector3(.0,2.91,.541*(i-1)),Vector3(3.789,.179,.174),PINE)
    for i in 9:
        var mark:=X*(i-4)*.381+Y*3.036
        a.block(mark,Vector3(.173,.136,1.789),PINE)
        a.oval(mark+Y*.14,Vector3(.37,.241,.659),LEAF,7,4)
        if i%2:a.bulb(mark+Vector3(.0,.088,.641),.216,Tin.PINK)
