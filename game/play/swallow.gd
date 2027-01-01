## Nell. The courier's wings have a long hand that folds on the upstroke.
## The two white windows in her tail stay visible from the chase camera.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const NAVY:=Color("142945")
const CAP:=Color("216188")
const QUILL:=Color("168caa")
const RUST:=Color("ed6038")
const GOLD:=Color("ffca47")
const POST:=Color("bc2936")
const BROWN:=Color("572737")
const MILK:=Color("fff2cc")
const PEACH:=Color("ffb15c")
const INK:=Color("160f20")
const EYE:=Vector3(.342,.071,.481)
const CHIN:=Vector3(0.,-.089,.572)
const WRIST:=Vector3(.989,.093,-.032)

var shoulders:Array[MeshInstance3D]=[]
var primaries:Array[MeshInstance3D]=[]
var streamers:Array[MeshInstance3D]=[]
var pupils:Array[MeshInstance3D]=[]
var neck:MeshInstance3D
var toes:MeshInstance3D
var jaw:MeshInstance3D
var letter:MeshInstance3D

## Translate a cut-paper pattern onto a feather. The drawing's Y is forward.
func _pattern(t:Tin,side:float,path:Array,height:float,color:Color,depth:=.051)->void:
    var outline:=PackedVector2Array()
    for v in path:outline.append(Vector2(v[0]*side,v[1]))
    t.pose=Transform3D(Basis(X,PI*.5),O)
    t.cut(outline,-Z*height,1.,depth,color,NAVY)
    t.pose=Transform3D.IDENTITY

func _wing(side:float)->void:
    var t:=Tin.new()
    _pattern(t,side,[[-.19,-.34],[.08,-.75],[.26,-.86],[.34,-.72],[.53,-.84],[.61,-.72],
        [.81,-.78],[.93,-.67],[1.21,-.42],[1.16,.109],[.97,.195],[.42,.224],[-.12,.132]],.024,NAVY,.121)
    _pattern(t,side,[[-.145,-.18],[.16,-.52],[.34,-.44],[.43,-.55],[.65,-.43],
        [.78,-.49],[1.10,-.29],[1.103,.133],[.8,.202],[.16,.193]],.104,CAP)
    _pattern(t,side,[[.16,-.03],[.49,-.25],[.51,-.14],[.74,-.248],[1.04,-.096],
        [1.06,.077],[.58,.174],[.13,.117]],.136,QUILL,.028)
    t.rod(Vector3(.02*side,.108,.15),Vector3(.92*side,.105,.171),.045,MILK,6,.028)
    var bone:=t.fit(self,"Elbow",Vector3(.336*side,.078,.195))
    shoulders.append(bone)
    t=Tin.new()
    _pattern(t,side,[[-.102,.16],[.267,.13],[.573,.021],[.946,-.207],[1.342,-.534],
        [1.897,-1.277],[1.365,-1.057],[1.02,-.869],[1.174,-1.058],[.64,-.816],
        [.762,-1.003],[.31,-.81],[.351,-.958],[-.002,-.74],[-.172,-.368]],-.011,NAVY,.104)
    _pattern(t,side,[[-.117,.109],[.239,.139],[.538,.03],[.933,-.225],[1.699,-1.095],
        [1.05,-.691],[.504,-.539],[.244,-.527],[-.071,-.315]],.064,CAP)
    for up:float in [1.,-1.]:
        _pattern(t,side,[[.161,.074],[.351,.052],[.613,-.154],[.731,-.39],[.607,-.639],
            [.454,-.598],[.507,-.457],[.454,-.252]],.103*up,MILK,.026)
    _pattern(t,side,[[.627,-.047],[1.115,-.367],[1.636,-.991],[1.138,-.58]],.101,QUILL,.025)
    t.oval(Vector3(.105*side,.111,-.208),Vector3(.109,.037,.098),GOLD)
    primaries.append(t.fit(bone,"Hand",WRIST*Vector3(side,1.,1.)))

    t=Tin.new()
    _pattern(t,side,[[-.113,.188],[.166,.211],[.299,-.43],[.433,-1.356],[.766,-2.085],
        [.385,-1.719],[.14,-1.086],[-.106,-.702]],.0,NAVY,.093)
    for up:float in [1.,-1.]:
        _pattern(t,side,[[.012,-.388],[.21,-.239],[.285,-.754],[.156,-.86]],.056*up,MILK,.025)
    _pattern(t,side,[[.263,-.822],[.34,-.676],[.45,-1.48]],.067,QUILL,.026)
    streamers.append(t.fit(self,"Fork",Vector3(side*.169,.026,-.979)))

func assemble(with_post:bool=true)->void:
    name="Nell"
    var t:=Tin.new()
    t.oval(Vector3(0.,0.,-.188),Vector3(.576,.518,1.089),NAVY,20,14,Basis(X,.069))
    t.oval(Vector3(0.,-.162,-.087),Vector3(.554,.459,.939),MILK,20,14)
    t.oval(Vector3(0.,.323,-.385),Vector3(.354,.198,.65),CAP,16,8,Basis(X,-.209))
    t.oval(Vector3(0.,-.038,.383),Vector3(.593,.449,.553),POST,20,12)
    for side:float in [-1.,1.]:
        t.oval(Vector3(.345*side,-.188,.407),Vector3(.232,.197,.157),RUST)
    t.fit(self,"Waistcoat")
    t=Tin.new()
    for side:float in [-1.,1.]:
        var heel:=Vector3(.251*side,-.237,-.07)
        t.rod(Vector3(side*.175,.099,.088),heel,.047,Tin.BRASS)
        for digit in 3:
            var toe:=heel+Vector3((digit-1.)*.106,-.011,.194)
            t.rod(heel,toe,.037,GOLD,6,.029)
            t.rod(toe,toe+Vector3(.008,-.076,.017),.029,Tin.BRASS,6,.009)
        t.rod(heel,heel-Z*.104,.04,GOLD,5,.02)
    toes=t.fit(self,"Toes",Vector3(0.,-.48,-.017))
    for side:float in [-1.,1.]:_wing(side)

    t=Tin.new()
    t.oval(O,Vector3(.637,.581,.621),NAVY,24,16)
    t.oval(Vector3(0.,-.144,.108),Vector3(.579,.432,.564),RUST,20,14)
    t.oval(Vector3(0.,-.308,.09),Vector3(.565,.309,.474),MILK,20,12)
    t.oval(Vector3(0.,-.252,.327),Vector3(.443,.298,.35),RUST,16,10)
    t.rod(CHIN,CHIN+Z*.39-Y*.043,.15,GOLD,5,.028)
    for side:float in [-1.,1.]:
        var pivot:=Basis(Y,.58*side)
        var eye:=Vector3(side*EYE.x,EYE.y,EYE.z)
        t.oval(eye,Vector3(.202,.236,.094),MILK,16,9,pivot)
        t.oval(eye+Vector3(.056*side,-.268,-.021),Vector3(.131,.073,.069),PEACH,12,6,pivot)
        t.oval(eye+Vector3(.047*side,.262,-.053),Vector3(.15,.041,.054),QUILL,10,6,pivot*Basis(Z,-.29*side))
    if with_post:
        # A railway cap with a winged brass button, tilted over one eyebrow.
        t.pose=Transform3D(Basis(Z,-.119)*Basis(X,.097)*Basis(Y,-.067),Y*.473)
        t.rod(-Y*.09,Y*.116,.448,NAVY,24,.503)
        t.rod(Y*.035,Y*.094,.489,GOLD,24,.509)
        t.oval(Vector3(0.,.182,-.076),Vector3(.581,.184,.531),POST,24,10)
        t.oval(Vector3(.0,.222,-.061),Vector3(.577,.16,.545),Tin.RED,24,10)
        t.oval(Vector3(0.,-.014,.444),Vector3(.446,.05,.292),NAVY,20,8,Basis(X,.098))
        t.oval(Vector3(0.,.16,.48),Vector3(.117,.113,.059),GOLD)
        for side:float in [-1.,1.]:
            t.rod(Vector3(.068*side,.17,.479),Vector3(.294*side,.244,.398),.046,GOLD,5,.021)
        t.pose=Transform3D.IDENTITY
    neck=t.fit(self,"Cap",Vector3(0.,.339,.555))
    for side:float in [-1.,1.]:
        var eye:=Vector3(side*EYE.x,EYE.y,EYE.z)
        var pivot:=Basis(Y,.58*side)
        t=Tin.new()
        t.oval(O,Vector3(.15,.192,.072),INK,16,10)
        t.oval(Vector3(.037,-.096,.063),Vector3(.077,.067,.025),BROWN)
        t.bulb(Vector3(-.049,.093,.061),.055,Tin.WHITE)
        t.bulb(Vector3(.062,-.06,.073),.025,Tin.WHITE)
        var pupil:=t.fit(neck,"Pupil",eye+pivot*Z*.066)
        pupil.basis=pivot
        pupils.append(pupil)
    t=Tin.new()
    t.rod(O-Y*.128,Z*.338-Y*.096,.106,Tin.BRASS,5,.026)
    jaw=t.fit(neck,"Bill",CHIN)
    if with_post:
        t=Tin.new()
        t.block(-Y*.311,Vector3(1.,.634,.045),Tin.CREAM)
        for i in range(9):
            var c:Color=POST if i%2 else Tin.BLUE
            for h:float in [-.575,-.046]:
                t.block(Vector3((i-4.)*.104,h,0.),Vector3(.064,.07,.053),c,Basis(Z,-.42))
        for sign0:float in [-1.,1.]:
            var seam:=Vector3(.489*sign0,-.068,0.)
            t.rod(seam,Y*-.369,.034,Tin.BRASS,5)
            t.rod(Vector3(-.48*sign0,-.572,0.),Y*-.23,.028,PEACH,5)
        t.oval(Y*-.358,Vector3(.109,.109,.055),POST)
        t.heart(Y*-.358+Z*.058,.058,GOLD,.025)
        letter=t.fit(jaw,"Dispatch",Vector3(0.,-.092,.324))

## Beat and fold are independent so the wingtips can trail the shoulders.
func pose(t:float,beat:float,bank:float,rest:float,look:Vector2,call:=.0)->void:
    var up:=sin(t)*beat
    var drag:=sin(t-.91)*beat
    var closing:=smoothstep(.08,.84,rest)
    var blink:=smoothstep(.115,.014,absf(fposmod(t*.164+1.3,4.27)-2.))
    neck.rotation=Vector3(-look.y+.081*up,look.x,-bank*.47-.071*rest)
    toes.rotation.x=(1.-rest)*1.46
    jaw.rotation.x=call*.514
    if letter:letter.rotation=Vector3(.91*(1.-rest)+.17*drag,.03*cos(t),-.16)
    for i in 2:
        var s:=-1. if i==0 else 1.
        shoulders[i].rotation=Vector3(.051+.128*drag,s*closing*1.053,s*(.097+.973*up-.218*rest)+bank*.32)
        primaries[i].rotation=Vector3(.11*drag,s*(.201*closing+.14*(1.-cos(t))*beat),s*(.627*drag-.11-.25*up))
        streamers[i].rotation=Vector3(.058*cos(t)+-.213*rest,s*(-.077*beat-.118-.081*drag+.136*rest),bank*.37)
        pupils[i].scale.y=1.-.939*blink

## A rosette sewn from the seven colours of the show fronts. This is
## the off-duty model. There is no envelope hiding her face in a photo.
func rosette()->void:
    letter.hide()
    if not has_node("Rosette"):
        var t:=Tin.new()
        var centre:=Vector3(.0,-.183,.844)
        for side:float in [-1.,1.]:
            var tail:=centre+X*.127*side-Y*.237-Z*.054
            var turn:=Basis(Z,side*.42)*Basis(X,.274)
            t.block(tail,Vector3(.132,.349,.026),POST,turn)
            t.block(tail-turn.y*.117,Vector3(.141,.029,.029),GOLD,turn)
        var silk:=["dc4c3b","207760","228ab9","5265c2","df6727","b42143","67349c"]
        for i in 7:
            var arc:=Basis(Z,TAU*i/7.)
            t.oval(centre+arc.y*.146,Vector3(.088,.134,.046),Color(silk[i]),8,5,arc)
        t.rod(centre,centre+Z*.067,.151,GOLD,16)
        t.star(centre+Z*.075,.124,INK,5,.013)
        t.fit(self,"Rosette")
    for part:MeshInstance3D in find_children("*","MeshInstance3D",true,false):
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Tuck the feet just behind the rim and keep clear of the postmark. Use
## the field of view of the live camera, including after an orbit.
func sit_for_picture(camera:Camera3D,side:int,framed:bool)->void:
    var viewport:=camera.get_viewport().get_visible_rect().size
    if viewport.y<=.0 or viewport.x<=.0:return
    var unit:=minf(viewport.x/1060.,viewport.y/820.)
    var edge:=75.*unit if framed else -.012*viewport.y
    var left:=side==1
    var dir:=1. if left else -1.
    var size:=minf(viewport.y*.133,viewport.x*.081)
    var inset:=maxf(2.03*size,211.*unit+size*.67) if not left and framed else 2.03*size
    var foot:=Vector2(inset if left else viewport.x-inset,viewport.y-edge)
    var point:=camera.project_position(foot,.85)
    var factor:=point.distance_to(camera.project_position(foot+Vector2.RIGHT*size,.85))
    var eye:=point+camera.basis.y*factor*.734
    var axes:=Basis.looking_at(eye-camera.global_position,camera.global_basis.y)
    global_transform=Transform3D((axes*Basis(Y,.44*dir)*Basis(Z,-.053*dir)).scaled(Vector3.ONE*factor),eye)
    pose(1.39,.0,.0,1.,Vector2(-.36*dir,.08 if left else .24),.21 if left else .68)
