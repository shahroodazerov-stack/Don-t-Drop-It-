## F6. Pick a view in the inspector or pass its name after --.
extends "res://inspection/diorama.gd"

const Cab := preload("res://inspection/cab.gd")
var driver:Cab
const Cast := preload("res://inspection/people.gd")
const Animals := preload("res://inspection/animals.gd")
@export_enum("Bluebell","Harbour","RadioCheck","Patrol","Timber","Prospect","TestFlight","LiftOff","Specimen","Parade","Cascade","Abracadabra","Equinox","Windscreen","OnTheRoad","Clubhouse","OrchardCrew","SixBySix","Counterweight","CornerCafe","OilPaint","HearYe","MarketDay","Flock","Outbound","CrossHere","Bookmobile","Rescue","HardHat","Bouquet","CakeArrival","Portrait","FreshBake","TrailPost","PitCrew","TowLine","SortingOffice","LastStop","Winner","Manifest","RainCheck","RouteEight") var view := "Bluebell"
@export var demonstrate := true
const SHOTS := {
    "Harbour":[Vector3(-1.76,1.771,4.394),Vector3(.02,1.327,.127),28.6,"4d9d9b","6ec1bd"],
    "RadioCheck":[Vector3(-.994,1.558,4.724),Vector3(-.086,.791,.011),29.87,"e0ad67","e3c679"],
    "Patrol":[Vector3(1.208,1.628,4.172),Vector3(.013,.879,.012),28.9,"b4d0ea","ebe8ee"],
    "Timber":[Vector3(-1.103,1.347,4.531),Vector3(.048,.817,.03),29.28,"729348","bbab57"],
    "Prospect":[Vector3(.691,1.478,4.609),Vector3(-.09,.84,.0),27.89,"b86948","deaf5e"],
    "TestFlight":[Vector3(1.551,1.391,4.308),Vector3(.094,.929,.022),27.316,"adaa55","dca75f"],
    "LiftOff":[Vector3(-1.177,1.439,4.497),Vector3(.023,.864,.037),30.268,"9dac67","c3a565"],
    "Specimen":[Vector3(1.452,1.385,3.478),Vector3(-.083,.821,.015),31.666,"7f9749","c7ac52"],
    "Parade":[Vector3(.982,1.35,4.651),Vector3(.019,.913,.104),29.14,"739644","c5ac69"],
    "Cascade":[Vector3(-.597,1.177,4.152),Vector3(.037,1.091,.015),34.816,"869641","be935a"],
    "Abracadabra":[Vector3(1.345,1.421,3.831),Vector3(.028,1.036,-.019),33.42,"759642","bfa958"],
    "Equinox":[Vector3(-1.122,1.344,4.776),Vector3(-.078,1.006,.013),30.892,"7c913d","c9a85a"],
    "Windscreen":[Vector3(.756,1.683,3.363),Vector3(-.337,1.457,.639),19.818,"838f46","cda05f"],
    "OnTheRoad":[Vector3(3.363,1.72,5.2),Vector3(.021,1.16,.081),36.57,"8da746","cda05f"],
    "Clubhouse":[Vector3(-3.97,1.387,1.116),Vector3(-.14,1.009,.198),27.146,"90a745","c9a273"],
    "OrchardCrew":[Vector3(2.043,1.732,2.347),Vector3(.025,1.501,-.119),28.321,"8eab44","cda05f"],
    "SixBySix":[Vector3(1.014,2.419,5.951),Vector3(-.493,2.058,2.167),19.7,"9ab348","c8aa76"],
    "Counterweight":[Vector3(-2.542,1.521,.692),Vector3(-.037,1.106,.11),28.443,"8da74e","c9a673"],
    "CornerCafe":[Vector3(-.976,1.326,4.453),Vector3(.144,.921,.092),29.008,"8e9953","cbae6c"],
    "OilPaint":[Vector3(-.643,1.278,4.83),Vector3(.0,.84,.041),26.396,"a4ab54","cda467"],
    "HearYe":[Vector3(1.141,1.461,3.626),Vector3(.027,.889,-.068),32.871,"92a061","c8aa5f"],
    "MarketDay":[Vector3(1.145,1.331,3.54),Vector3(.01,.828,.064),28.702,"839453","c5af65"],
    "Flock":[Vector3(-1.129,1.201,4.836),Vector3(.014,.801,-.052),29.19,"769142","c3bc6f"],
    "Outbound":[Vector3(-1.373,1.324,4.417),Vector3(.199,.876,-.049),28.251,"8e9953","c8ac62"],
    "CrossHere":[Vector3(-1.74,1.193,3.957),Vector3(.08,.842,.151),27.289,"75884b","c8a662"],
    "Bookmobile":[Vector3(1.121,1.448,3.314),Vector3(.0,.801,-.029),32.157,"8c994b","c2ab5f"],
    "Rescue":[Vector3(.131,1.255,4.493),Vector3(.074,.909,-.031),30.342,"83954d","cab368"],
    "HardHat":[Vector3(-1.338,1.458,3.146),Vector3(.086,.935,.126),34.784,"899257","c6aa79"],
    "Bouquet":[Vector3(.731,1.224,4.506),Vector3(.0,.855,.054),28.936,"86a445","bdc561"],
    "CakeArrival":[Vector3(-1.143,2.197,10.662),Vector3(-.522,1.898,-.678),32.961,"86a445","bdc561"],
    "Portrait":[Vector3(.759,1.287,4.563),Vector3(.046,.798,.112),28.917,"86a445","bdc561"],
    "FreshBake":[Vector3(-2.018,1.258,3.894),Vector3(.016,.878,.143),28.289,"86a445","bdc561"],
    "TrailPost":[Vector3(-1.011,1.533,3.934),Vector3(-.016,.818,.013),31.023,"86a445","bdc561"],
    "PitCrew":[Vector3(-5.326,1.495,3.673),Vector3(-2.952,.861,.672),38.34,"ac905e","dbbb8a"],
    "TowLine":[Vector3(-1.737,1.397,4.399),Vector3(-.206,.832,-.022),31.226,"bf9255","d8b367"],
    "SortingOffice":[Vector3(.573,1.394,4.281),Vector3(.023,.799,.102),30.125,"af954d","e7c581"],
    "LastStop":[Vector3(-1.223,1.487,4.314),Vector3(-.561,.799,.008),29.375,"a4994b","e7c581"],
    "Winner":[Vector3(.739,1.194,4.429),Vector3(.104,.975,.186),33.419,"88a348","cdbb61"],
    "Bluebell":[Vector3(1.687,1.581,4.614),Vector3(-.096,.842,-.034),26.9,"929c49","daba65"],
    "Manifest":[Vector3(1.064,1.646,3.195),Vector3(.063,1.086,.12),26.881,"929c49","daba65"],
    "RainCheck":[Vector3(.176,1.374,3.817),Vector3(.01,.896,.113),28.616,"526137","9c9c4e"],
    "RouteEight":[Vector3(-1.065,1.526,2.973),Vector3(-.083,.991,.107),29.41,"929c49","daba65"],
}
var cast: Cast
var animals: Animals
var residents := []
var helpers := []
var clock := 0.0

func human(id: int,x:float,z:float,yaw:=0.0,y=null) -> Node3D:
    var guest := cast.person(id)
    add_child(guest)
    guest.position = Vector3(x,ground if y==null else float(y),z)
    guest.rotation_degrees.y=yaw
    residents.append(guest)
    return guest

func pet(id: int,x:float,z:float,yaw:=0.0,y=null) -> Node3D:
    var guest := animals.animal(id)
    add_child(guest)
    guest.position = Vector3(x,ground if y==null else float(y),z)
    guest.rotation_degrees.y=yaw
    helpers.append(guest)
    return guest

func _ready() -> void:
    var args := OS.get_cmdline_user_args()
    if args.size() and args[0] in SHOTS:
        view = args[0]
    if "--pose" in args:
        pose = clampf(args[args.find("--pose")+1].to_float(),0.0,1.0)
    if "--pose" in args or "--still" in args:
        demonstrate = false
    rng.seed = 889
    library = Library.new("--raw" not in args)
    kit = Street.new(library)
    cast = Cast.new(library)
    animals = Animals.new(library)
    routes = Routes.new(library)
    forest = Nature.new(library)
    frame = SHOTS[view]
    night = at_night or "--night" in args or view=="RainCheck"
    match view:
        "Harbour": around(0)
        "RadioCheck": around(1)
        "Patrol": around(2)
        "Timber": around(3)
        "Prospect": around(4)
        "TestFlight": around(5)
        "LiftOff": around(6)
        "Specimen": around(7)
        "Parade": around(8)
        "Cascade": around(9)
        "Abracadabra": around(10)
        "Equinox": around(11)
        "Windscreen": drive_demo(1)
        "OnTheRoad": drive_demo(1)
        "Clubhouse": drive_demo(21)
        "OrchardCrew": drive_demo(8)
        "SixBySix": drive_demo(9)
        "Counterweight": drive_demo(20)
        "CornerCafe": promenade(0)
        "OilPaint": promenade(1)
        "HearYe": promenade(2)
        "MarketDay": promenade(3)
        "Flock": promenade(4)
        "Outbound": promenade(5)
        "CrossHere": promenade(6)
        "Bookmobile": promenade(7)
        "Rescue": promenade(8)
        "HardHat": promenade(9)
        "Bouquet": wedding(0)
        "CakeArrival": wedding(1)
        "Portrait": wedding(2)
        "FreshBake": wedding(3)
        "TrailPost": wedding(4)
        "PitCrew": repairs()
        "TowLine": recovery()
        "SortingOffice": depot()
        "LastStop": riders()
        "Winner": finish_line()
        "Bluebell","Manifest","RainCheck","RouteEight": post_round()
    sample(pose)
    illuminate(view,ground,args)

func _process(delta: float) -> void:
    if not demonstrate:
        return
    clock+=delta
    sample(pose+clock*(.455 if view=="Cascade" else .312))

func sample(t: float) -> void:
    if driver:
        driver.steer(.98*sin(TAU*t))
        cast.blink(driver.actor,maxf(0.0,1.0-absf(fposmod(t,.987)-.451)*58.0))
    for i in residents.size():
        cast.gesture(residents[i],t+.379*i)
        if residents[i].has_meta("visor"):
            Motion.pose(residents[i],cast.record(residents[i]),"Goggles",12.0+12.0*cos(t*TAU))
    for helper: Node3D in helpers:
        animals.cycle(helper,t)
        animals.blink(helper,maxf(0.0,1.0-absf(fposmod(t+.138,.881)-.21)*63.0))

func post_round() -> void:
    var guy := human(1065,.0,.014,4 if view!="RouteEight" else 154)
    if view=="Manifest":
        cast.dress(guy,1130)
        cast.dress(guy,1131,"Grip_L")
    elif view=="RainCheck":
        cast.dress(guy,1129)
        var light := cast.dress(guy,1137)
        Cast.Lamps.install(light,library.assets[1137])
        cast.dress(guy,1138,"Grip_L")
    elif view=="RouteEight":
        Motion.pose(guy,cast.record(guy),"Post",.053)
    if view=="Bluebell":
        pet(1058,-.831,.122,34)
    var truck := put(1,1.696,-2.849,-66)
    if night:Street.headlights(truck)
    put(912,-1.843,-1.021,14)
    for j in range(3):
        put(946,-1.961-3.501*j,-2.986,0)
        put(946,4.935-3.501*j,-6.414,0)
    put(503,-3.835,-14.13,21)
    put(823,-15.365,-29.71,28)
    put(745,-9.321,-7.493)
    put(739,-12.341,-8.369)
    put(741,1.046,-15.442)
    put(506,7.141,-15.431,-8)
    put(747,-4.381,-4.95,36)
    put(746,4.328,-4.272,16)
    put(756,-.522,-9.638,43)
    bank([775,791,792,798],-2.271,-1.854,.842,.827,10)
    bank([775,791],2.286,-.215,.417,.24,6)
    put(790,1.277,.41,11).scale=Vector3.ONE*.67
    bank([731,739,746],-1.513,-22.736,11.462,3.797,19)


func backdrop(_which: String, env: Environment, _mat: ShaderMaterial, sun: DirectionalLight3D, bounce: DirectionalLight3D) -> void:
    if view=="Harbour":
        _mat.set_shader_parameter("wet",true)
    if view in ["PitCrew","Windscreen"]:
        env.fog_enabled=false
        env.ambient_light_energy=.642
        sun.position=Vector3(-5.08,3.4,2.46)
        sun.look_at(Vector3.ZERO)
        bounce.position=Vector3(-4.1,2.75,3.2)
        bounce.look_at(Vector3.ZERO)
        bounce.light_energy=.392
        env.ambient_light_color=Color('ffe8dc')
        env.tonemap_exposure=1.047
        return
    if not night:
        env.fog_density=.007
        env.ambient_light_color=Color("efe8fb")
        env.ambient_light_energy=.671
        bounce.light_energy=.147
        sun.directional_shadow_max_distance=17
        var lamp := DirectionalLight3D.new()
        add_child(lamp)
        lamp.position=Vector3(1.521,1.844,2.802)
        lamp.look_at(Vector3.ZERO)
        lamp.light_color=Color("fff0d8")
        lamp.light_energy=.062



const Rooms := preload("res://inspection/rooms.gd")

func repairs() -> void:
    var shop := Rooms.new(library).assemble("repair",true)
    add_child(shop)
    Rooms.item(shop,'Stool').position.z=-1.86
    Rooms.item(shop,'Wheel').position.z=2.357
    human(1066,-3.227,-.268,-17,.0)
    human(1072,-2.91,1.456,-63,.0)

func verge_trees() -> void:
    bank([733,742,746],-14.01,-24.112,12.146,4.891,18)
    bank([732,735,747],15.344,-22.34,9.137,3.636,14)
    put(823,-11.162,-43.34,16)
    put(827,15.062,-52.45,-57)
    put(781,-4.601,-9.73,23)
    put(739,8.374,-4.851,85)
    put(737,-7.281,-6.454,31)

func forecourt(x:float,z:float,w:float,d:float,col:="b09c85") -> void:
    Architecture.slab(self,"Setts",Vector3(x,ground-.066,z),Vector3(w,.132,d),Color(col))

func recovery() -> void:
    forecourt(1.316,-4.321,13,11.41)
    human(1068,-.714,-.196,3)
    human(1067,.678,.172,-28)
    put(10,-1.764,-3.924,39)
    put(534,6.211,-14.717,-19)
    put(465,2.408,-1.564,18)
    put(415,1.648,-1.319,-27)
    put(531,-8.606,-15.263,8)
    verge_trees()

func depot() -> void:
    forecourt(.0,-2.99,15.13,9.426,"c5a279")
    human(1070,-.767,.276,37)
    human(1074,.769,.115,-39)
    put(547,1.411,-11.775,7)
    put(5,-3.412,-1.21,24)
    put(912,2.116,-1.737,-18)
    put(451,-1.247,-1.834,3)
    put(416,1.294,-1.915,-4)
    verge_trees()

func riders() -> void:
    forecourt(0,-1.225,8.916,4.28)
    var guest:=human(1071,.088,.114,-23)
    human(1069,-1.255,-.193,16)
    put(2,2.334,-2.871,-53)
    put(912,-2.454,-1.643,27)
    put(503,-6.711,-13.23,25)
    put(738,-3.11,-3.097)
    put(744,-2.183,-5.746,11)
    bank([779,791,792],-3.928,-2.216,.641,.231,8)
    verge_trees()
    guest.set_meta("visor",true)

func finish_line() -> void:
    human(1073,-.133,.252,16)
    put(17,-2.673,-3.652,54)
    put(823,1.371,-27.183,36)
    bank([743,739,735],.563,-14.146,5.683,1.346,8)
    put(1019,.262,-5.483,0)
    put(1014,2.124,-1.421,-10)
    put(1011,1.321,-9.262,-13)
    put(1018,3.549,-4.289,-24)
    put(752,-2.519,-9.016,67)
    put(799,1.783,-.001,37)
    put(756,5.846,-5.446,17)
    bank([788,792,779],-1.922,.581,.436,.407,6)
    verge_trees()



func wedding(which: int) -> void:
    var aisle_y := ground+.018
    if which in [0,1]:
        var arch:=put(1008,.093,-1.929 if which==0 else -4.51)
        Motion.pose(arch,kit.record(arch),"Bell",(pose-.5)*43)
        put(929,0,-10.696)
        Architecture.slab(self,"Rose_path",Vector3(0,ground+.009,-.167),Vector3(2.818,.018,13.52),Color("ecaa98"))
        for s in [-1,1]:
            if which==0:
                put(1009,s*1.964,.212,-s*26)
                put(770,s*2.679,-1.421)
            put(747,s*(4.937 if which==0 else 7.567),-5.591,26*s)
            bank([775,775,779,790],(2.821 if which==0 else 5.041)*s,-2.607 if which==0 else .52,.431,1.026,11)
        human(1075,-.564,.006,25,aisle_y)
        human(1076,.538,-.049,-22,aisle_y)
        if which==1:
            var truck:=routes.loads.loaded(1,210)
            add_child(truck)
            truck.position=Vector3(-3.656,ground+.0021,-2.163)
            truck.rotation_degrees.y=-131
            human(1065,2.069,-.552,-41)
            human(1077,4.241,-.193,-51)
            human(1078,2.285,2.494,-123)
            put(1009,3.943,-2.852,-38)
            put(765,5.391,2.224,90)
    if which==2:
        human(1077,-.668,.0,23)
        human(1078,.721,.013,7)
        put(520,-.543,-11.847,12)
        put(770,1.891,-.764,-29)
        put(1009,-2.168,-1.513,14)
        bank([775,779,790,775],-2.26,-1.453,.624,1.157,9)
        put(747,2.814,-3.061,25)
        put(755,-5.114,-4.127)
    if which>=3:
        var chef:=human(1079,0,.106,-19 if which==3 else 137)
        if which==4:
            cast.dress(chef,1143)
            cast.dress(chef,1118)
        put(517,-3.514,-9.462,21)
        put(745,2.359,-3.913)
        put(765,1.885,-1.911,-28)
        bank([775,790,791],1.507,-1.388,.631,.528,7)
        put(912,-1.862,-1.725,15)
    put(747,7.046,-7.781,-18)
    put(750,-8.586,-7.638,4)
    bank([747,746,741],2.491,-16.869,8.321,1.473,11)
    verge_trees()



func plaza(id: int,x: float,angle: float,depth := 10.76) -> void:
    forecourt(.0,-5.738,18.406,16.971,"c9a682")
    put(id,x,-depth,angle)
    for s in [-1,1]:
        put(747,s*6.375,-4.192,63*s)
        put(880,s*3.941,-2.173,4)
        bank([775,776,779,790],s*4.741,-3.311,.637,1.614,5)

func promenade(which: int) -> void:
    match which:
        0:
            plaza(518,-1.688,17,7.314)
            put(521,8.743,-9.137,-21)
            put(909,-2.984,-.583,28)
            put(910,2.031,-.91,-22)
            human(1080,-.821,-.089,17)
            human(1081,.82,.241,-41)
        1:
            plaza(522,3.172,-27)
            put(926,-2.796,-.793,26)
            put(934,-3.593,-3.79,38)
            human(1082,-.787,.062,-17)
            human(1083,.736,-.143,18)
        2:
            plaza(592,1.615,-7,16.33)
            put(906,2.119,-1.501,-6)
            put(907,-2.682,-1.914,13)
            human(1084,.084,.012,24)
            pet(1060,-.879,.316,41)
            pet(1060,-.965,-.407,47)
        3:
            plaza(525,.372,8,10.181)
            put(932,-1.167,-1.99,27)
            put(933,2.627,-1.786,-31)
            human(1087,.16,.082,13)
            put(790,1.312,-.316,37)
        4:
            put(505,-1.396,-15.318,13)
            put(940,-2.31,-2.133,15)
            put(941,3.041,-5.684,-38)
            for j in 3:
                put(946,-7.212+j*3.512,-4.528)
            human(1085,.904,-.463,-32)
            human(1086,-.481,.02,18)
            pet(1020,-1.457,.629,74)
            pet(1020,1.768,.372,-67)
            put(747,4.612,-3.771,51)
            bank([775,776,791],-1.013,-2.562,.838,.445,6)
        5:
            plaza(593,-1.046,8,11.517)
            put(913,-1.82,-.79,24)
            put(914,2.763,-2.214,-23)
            put(5,.173,-3.782,-77)
            human(1088,-.673,.125,13)
            human(1094,.494,.331,-8)
        6:
            plaza(589,2.382,-13,14.28)
            put(869,-2.284,-1.748,13)
            put(1,-2.173,-4.957,28)
            put(923,2.281,-2.856,-24)
            human(1089,.332,.126,-11)
            pet(1058,-.7,.223,10)
        7:
            plaza(594,.128,12,12.201)
            put(900,-2.25,-.812,37)
            put(926,1.967,-.468,-27)
            put(745,-4.087,-3.082)
            human(1090,.0,-.009,24)
            pet(1059,.713,.265,-31)
        8:
            plaza(590,.147,-7,12.341)
            put(894,-1.871,-1.13,32)
            put(10,-.243,-4.078,61)
            put(591,-13.571,-16.743,18)
            human(1091,-.796,-.081,21)
            human(1092,.871,.159,-14)
        9:
            plaza(535,-1.419,13,14.02)
            put(23,1.386,-4.241,-65)
            put(416,-1.656,-.622,31)
            put(415,-1.22,-.407,31)
            human(1093,.198,.053,-18)
    verge_trees()



func drive_demo(id:int) -> void:
    var vehicle: Node3D
    if id==1:
        vehicle=routes.loads.loaded(1,210)
        add_child(vehicle)
        vehicle.position.y=ground
    else:
        vehicle=put(id,0,0)
    driver=Cab.new(cast)
    driver.board(vehicle,id)
    if id in [8,21]:
        put(504,-4,-13.47,13)
        bank([746,747,748,752],1.992,-7.231,4.677,1.536,6)
        bank([775,779,790],-1.789,-1.689,.793,.716,9)
        put(951,3.252,-3.46,-14)
        put(940,-3.658,-2.692,18)
    else:
        forecourt(.0,-.18,10.416,19.039,"cc9967")
        put(547,-4.171,-17.012,16)
        put(914,4.82,-4.472,-29)
        put(913,-4.831,-2.682,11)
        put(897,-3.591,-4.784,3)
    put(747,5.742,-4.884,32)
    bank([779,791,792],3.976,-3.771,.968,1.721,9)
    verge_trees()


func around(which: int) -> void:
    match which:
        0:
            var pier:=put(969,0,0)
            pier.position.y=ground-.241
            var h:float=(pier.transform*Street.marker(pier,"Deck").position).y
            human(1095,-.631,.19,-6,h)
            human(1096,.734,.089,-33,h)
            put(964,-.827,-1.276,14,h)
            put(967,-1.612,-1.071,18,h)
            put(960,1.624,-1.015,7,h)
            pet(1061,1.481,.757,-53,h)
            put(961,-3.913,-5.049,9,ground-.27)
            put(961,3.977,-7.361,-4,ground-.29)
            put(828,-6.728,-14.881)
            put(847,9.461,-12.114)
            put(748,7.682,-11.193)
            return
        1:
            put(571,-4.023,-10.238,18)
            put(935,2.218,-2.226,-14)
            put(967,-2.653,-2.612,14)
            human(1097,-.736,-.091,31)
            human(1098,.807,.157,14)
            put(748,-3.287,-4.379)
            put(748,5.234,-6.883)
            put(569,6.581,-11.863,-9)
            pet(1054,-.248,.623,32)
        2:
            put(576,1.161,-14.217,-2)
            put(977,-2.141,-1.873,29)
            put(970,2.431,-2.173,-28)
            put(974,-4.939,-3.349,6)
            put(971,-.61,-5.71)
            human(1099,-.698,.027,21)
            human(1100,.693,.089,-11)
            bank([730,731,732,735],1.278,-22.36,18.432,3.693,32)
            put(821,-8.966,-18.223)
            return
        3:
            put(577,-2.14,-14.984,19)
            put(832,-1.311,-.033,37).scale=Vector3.ONE*.709
            var stump:=put(832,1.164,-.331,7)
            var tip:Vector3=stump.transform*Nature.point(forest.record(stump),"Step_01")
            pet(1034,tip.x,tip.z,-48,tip.y)
            human(1101,.071,.054,-23)
            bank([731,732,736,743],-1.399,-6.621,6.981,1.717,11)
            bank([765,779,790],-.221,-1.628,1.866,.468,12)
        4:
            put(991,2.141,-1.717,-37)
            put(993,-2.286,-1.763,19)
            put(994,-5.093,-6.884)
            put(992,6.194,-11.476)
            put(813,-2.861,-1.116).scale=Vector3.ONE*.56
            human(1102,-.564,-.037,16)
            human(1103,.692,.161,-26)
            put(825,4.531,-19.84,-23)
            put(826,-6.779,-26.847,23)
            put(827,15.74,-27.728)
            return
        5:
            plaza(551,2.587,-7,14.63)
            put(995,-2.046,-1.565,5)
            put(17,1.711,-3.416,-56)
            human(1108,-.625,.141,38)
            human(1104,.769,-.049,31)
        6:
            plaza(585,1.162,-12,13.264)
            put(1002,-2.214,-1.17,31)
            put(1003,3.251,-3.007,9)
            put(1007,-1.058,-4.814,19)
            human(1106,-.912,.221,8)
            human(1105,.987,.16,-22)
        7:
            put(588,1.557,-13.238,-19)
            put(1005,-2.073,-1.672,14)
            put(1001,3.817,-3.847)
            bank([775,779,791],1.876,-.871,.753,.527,11)
            human(1107,.118,.0,29)
            pet(1030,-.741,.371,42)
        _:
            put(1011,-.046,-9.546)
            put(1014,-2.339,-1.411,18)
            put(1014,3.312,-2.916,-9)
            put(1015,2.393,-1.508,-11)
            put(1013,-4.717,-4.492,39)
            put(747,2.281,-6.768)
            if which==8:
                human(1109,-.764,.149,18)
                human(1110,.791,-.118,-16)
            if which==9:
                human(1111,0,.027,-9)
            if which==10:
                human(1112,.069,-.039,11)
                pet(1030,.753,.241,-29)
            if which==11:
                human(1113,-.732,.016,31)
                human(1114,.766,.157,-19)
            bank([775,779,791,792],-1.782,-.73,.426,.271,5)
    verge_trees()
