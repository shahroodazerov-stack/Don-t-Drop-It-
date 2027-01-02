## The seven delivery districts and their pinned orders.
## A job number is permanent save data. Add new orders at the end of a district.
extends RefCounted
const Twist := preload("res://play/twist.gd")

const REGIONS := ["Buttercup Valley", "Pinewood", "Port Limone", "Frostcap", "Red Mesa", "Riverton", "Rocket Ridge", "House Specials"]
const ORIGINS := [517, 575, 548, 554, 542, 547, 585]
const SONGS := [&"switchback", &"hairpins", &"brine", &"drifts", &"arroyo", &"fete", &"orbit"]
const BEDS := [&"uplands", &"pines", &"harbour", &"ridge", &"canyon", &"market", &"hangar"]
const SPECIAL := [210,1021,303,314]
const STOCK := [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,140]
const LIVESTOCK := [1020,1022,1023,1025,1026,1027]
const PRIZES := [
    [1325,1336,1373,1335,1332,1354,1374,1379],
    [1326,1337,1362,1375,1369,1338,1370,1330],
    [1327,1339,1340,1377,1376,1349,1378,1350],
    [1334,1341,1371,1342,1351,1363,1352,1353],
    [1329,1343,1367,1344,1361,1355,1372,1328],
    [1333,1345,1357,1346,1364,1365,1366,1331],
    [1360,1347,1356,1348,1368,1358,1359,1388]
]
## District order, load, requested vehicle, receiver, resident, skill, title, note.
## The last column selects a distinct set of road encounters.
const PINNED := [
    [210,1,1271,1075,1,"Something blue","Grandma made our toppers. Keep the two of us upright until the first dance!","vows"],
    [263,1,1272,1085,1,"The milk round","The lids on those churns are just resting on top. And nobody has mended this road since spring.","dairy"],
    [267,1,511,1087,1,"A peck of trouble","Look for my nieces with the big baskets. An apple apiece ought to keep them happy till noon.","orchard"],
    [268,8,1273,1086,2,"Against the grain","Take my tractor and the hay wagon. Do not tell the goose what is in the sacks.","grain"],
    [273,20,505,1093,2,"Brick by brick","I’m three bricks short of a chimney. Stop at the green awnings. They’ve put a few aside.","forks"],
    [266,4,1275,1113,2,"Pumpkin royalty","I spent all summer growing this one. Take the back way past the flower stalls.","prize"],
    [346,21,1270,1109,2,"Four strings","Our cellist is at the chapel. The cart is tiny, but the cello fits. Every bump costs a string.","strings"],
    [380,13,502,1074,3,"A house call","They’ve given us half the road for the house. My kitchen alone takes up most of that.","wide"],

    [1021,1,575,1099,1,"Let sleeping bears lie","Maple fell asleep at the ranger station. Leave the horn alone and coast over the loose boards.","nap"],
    [227,5,1280,1069,1,"Lunch in the branches","We left our lunch at the trailhead. Bring it up before the raccoons find it.","trail"],
    [1026,1,508,1086,2,"The long way home","Chestnut hates sudden stops. Bring her round the lake in the horse float.","colt"],
    [277,12,1278,1101,2,"Down the chute","The mill’s out of cedar. Start braking before the downhill bends with those logs.","logs"],
    [288,1,540,1092,2,"Lights out","The river took out our turbine. This generator runs hot, so be glad of the rain.","rain"],
    [230,6,1284,1112,2,"Piano in the pines","The woodpeckers know the tune. They’ll drum twice. You come in on the horn.","piano"],
    [365,7,1281,1114,3,"Bad manners","The owl keeps watch on this trunk. Stand still when she wakes or she’ll sound the alarm.","mimic"],
    [389,12,1284,1110,3,"A pipe dream","Those long pipes snag on the toll arms. Take the open side right up to the bandstand.","organ"],

    [303,1,1289,1095,1,"Three little comets","Three goldfish, one open tank. Slow down before the bridge so the water has time to settle.","reef"],
    [305,15,1287,1080,1,"Lemons at noon","The bell ringers get thirsty. That jug is older than the town. Keep it out of the holes.","lemon"],
    [325,1,1290,1096,2,"Dry land sailor","A boat on a trailer catches every breeze. Watch the flags when you leave the harbour.","boat"],
    [213,2,1293,1081,2,"The last scoop","My freezer’s packing up. Take the little postal trike while the sundae still has a cherry.","melt"],
    [256,1,1286,1097,2,"Keeper of the light","The beam went dark at dusk. Spare bulbs are packed in straw. Mind the rails.","light"],
    [306,1,1288,1098,2,"A fresh start","The basin’s run dry. A full tote should get the fountain going again.","water"],
    [370,22,1291,1071,3,"Duck, duck, boat","The harbour master’s put springs under the duck. See how many hurdles she clears.","duck"],
    [382,13,570,1095,3,"Back from the deep","She made it through the storm. Take the trawler back to her shed, barnacles and all.","wide"],

    [258,16,1301,1099,1,"Snow inside","We live in a snow globe, so naturally I wanted a smaller one. Look out for drifts.","powder"],
    [337,6,1294,1100,2,"A very cold welcome","They carved this overnight. Catch the shaded road to the ice hall while it still has ears.","statue"],
    [310,1,1299,1096,2,"Fishing on ice","The lake froze before I could take him home. Bring the bowl across the ice slowly.","thin"],
    [225,14,581,1080,2,"Breakfast club","Six cases of jam and one very bad road. Nobody wants to lick it up again.","jam"],
    [227,9,1295,1099,2,"Cable lunch","It’s the last gondola up. The weather can turn before you reach the top station.","snowfall"],
    [315,1,1300,1091,3,"Mountain air","Our rescue flight needs those bottles. Give the snow cutter plenty of room.","medic"],
    [381,23,1297,1084,3,"The valley rings","That bell can set off an avalanche. Keep it quiet all the way to the monument.","bronze"],
    [385,13,554,1107,3,"A mammoth task","The tusks won’t clear a tunnel. Use the old freight road across the glacier.","wide"],

    [314,1,1303,1103,1,"Sticky business","We lost our tools along the canyon. The magnet picks up bikes too. Give the horn a tap to send them back.","iron"],
    [340,18,1303,1102,2,"Pay dirt","There’s a payday in the back of that little van. Be gentle over the tracks.","ore"],
    [226,4,1302,1080,2,"Boot full of pizza","The night shift can’t leave the pit. Toss a pizza in each basket on the way down.","dust"],
    [306,7,1305,1102,2,"Water for the herd","There’s a rockslide at the well. The monster truck should float right over the rubble.","ram"],
    [215,19,1306,1109,2,"The late show","The film’s already started. Keep the popcorn in the cart and bring it round the screen.","movie"],
    [350,6,1304,1104,3,"A clear night","We can see the comet from the rim tonight. One good knock and we see two of them.","stars"],
    [1150,10,534,1068,3,"A little lift","We threw the spare parts out to get up the pass. Bring them back with the little green car.","tow"],
    [354,17,586,1107,3,"Dust under glass","The microscope just fits the buggy. Find a rhythm in the ruts or the lens is toast.","rally"],

    [235,2,1309,1084,1,"One minute to midnight","The clock’s lost its chime. Give us a toot after each tick and tock. The train’s waiting.","clock"],
    [352,24,1311,1072,2,"Learning to walk","He was two steps from the kettle when the lights went out. Charge his feet on the rails.","robot"],
    [260,5,1313,1082,2,"Now showing","The cinema sign points the wrong way. We’ll take a new one before the matinee.","neon"],
    [334,12,1314,1090,2,"Something to chew on","That dinosaur jaw is real. We’ve had enough trouble getting all the teeth in order.","fossil"],
    [324,140,1315,1077,2,"A prickly customer","Try the truck you built. We need those cacti at the glasshouse before the rain sets in.","glass"],
    [246,6,1316,1083,3,"Crystal clear","The old lift can’t take another broken chandelier. Slow right down on the cobbles.","chime"],
    [347,22,1312,1110,3,"Make some noise","Don’t ring the gong until you reach the stands. That’s the signal to start the race.","gong"],
    [336,22,1310,1089,3,"Last tram home","The bridge rails washed out. Take the tram round by road. We’ve folks waiting at four stops.","tram"],

    [288,11,585,1105,2,"Hook, line and power","It’s a tight fit. Let the generator settle on the hook before each turn.","hook"],
    [355,3,1318,1106,2,"Do not thaw","The cold chamber for the shuttle exhibit is still running. Steer around the vents.","cold"],
    [358,1,1319,1107,2,"Good vibrations","These sensors register footsteps. Slow down before the rumble strips.","array"],
    [351,14,1320,1105,2,"The first footprints","Try the rover’s jump springs over the test bars on your way to the crater.","rover"],
    [322,24,1321,1105,3,"Chain reaction","The core reacts to every bump. Use the quiet strips between the induction coils.","core"],
    [356,22,1322,1104,3,"Up in the air","There’s a balloon hanging off the rig. Turn into the gusts to keep the wheels planted.","balloon"],
    [349,3,1323,1104,3,"Stitch in time","The airship needs a patch. Don’t let those silk bolts catch the wind by the hangar.","silk"],
    [386,13,1317,1106,3,"Special delivery","The last rocket stage is yours. Cooling pools come in pairs, then singles. We’ll hold the countdown.","launch"]
]
## One idea each. [load, vehicle, receiver, resident, district, title, note, road, rule]
const SPECIALS := [
    [303,1,1289,1095,2,"Flying fish","They've been practising. Please don't let them practise on the road.","comets","fish"],
    [1021,1,575,1099,1,"Bear with me","Maple is a light sleeper and a heavy bear. Roll down the hills with your foot off the gas.","hush","bear"],
    [264,1,1272,1085,0,"Wild goose chase","Three trays of eggs. Yes, I asked the goose. No, she didn't say yes.","goose","eggs"],
    [230,6,1284,1112,1,"Piano forte, brakes no","Good news, it's downhill all the way. That's also the bad news.","brakes","piano"],
    [337,6,1304,1104,4,"Melting point","One ice swan, one desert, one cloud. Keep the first under the third.","melting","ice"]
]
const SPECIAL_PAGE := 7
## The order a new courier meets the jobs: the cake, the specials, then the career.
static func trail() -> Array:
    return [0]+range(3000,3000+SPECIALS.size())+range(1,56)
## Board page of an order.
static func page(id: int) -> int:
    return SPECIAL_PAGE if id>=3000 else clampi(id>>3,0,6)
const STARTS := {210:1480,1021:1481,303:1482,267:1483,263:1484,277:1485,256:1486,230:1487,273:1488,306:1489,288:1490,337:1491,314:1492}
const TRAILERS := {1020:86,1022:86,1023:86,1025:86,1026:86,1027:86,325:87}
const FROM := {
    "edible":[517,519,525,521,518], "furniture":[553,504,555,594], "fragile":[544,553,522],
    "farm":[505,506,509,511], "construction":[537,545,542], "industrial":[535,530,538],
    "liquids":[523,546,536], "hazardous":[535,586], "oversized":[550,551,552], "valuables":[592,553,594],
    "science":[583,586,588], "strange":[526,553,588], "oddities":[526,521,504], "milestones":[550,551,552]
}
const TO := {
    "edible":[1271,521,589,1293,572,1306], "furniture":[485,487,492,501,553,589,594], "fragile":[1314,1316,544,572],
    "farm":[505,506,508,511,516,549], "construction":[537,542,545,535,538,540], "industrial":[530,535,538,539,541],
    "liquids":[536,546,1289,1305], "hazardous":[585,586,587,1317,1321], "oversized":[551,552,1290,1314],
    "valuables":[1284,1314,1316,592], "science":[583,586,588,1318,1320,1324], "strange":[488,526,583,1281],
    "oddities":[526,1274,1291,1306], "milestones":[547,550,551,1314,1318,1320]
}
var db
var fits
var orders: Array[Dictionary] = []
var extra: Array[Dictionary] = []
var display: Array[Dictionary] = []
var specials: Array[Dictionary] = []
var all: Dictionary = {}

func _init(library, garage) -> void:
    db = library
    fits = garage
    for i in PINNED.size():
        var line: Array = PINNED[i]
        var district := floori(i/8.)
        var job := _new(i, district, line[0], line[1], line[2], line[3], line[4], line[5], line[6], line[7])
        job.reward = PRIZES[district][i%8]
        orders.append(job)
    for i in SPECIALS.size():
        var row: Array = SPECIALS[i]
        var job := _new(3000+i,row[4],row[0],row[1],row[2],row[3],1,row[5],row[6],row[7])
        job.twist = row[8]
        job.night = false
        job.rain = false
        if job.twist=="eggs": job.pest = 1029
        job.song = [&"brine",&"lanterns",&"fete",&"hairpins",&"arroyo"][i]
        _settle(job)
        specials.append(job)
    # A separate, repeatable freight list covers every regular cargo and the animal stalls.
    for id: int in range(210,390) + [1021] + LIVESTOCK:
        var row: Dictionary = db.assets[id]
        var rank := 1 + (id*17 % 3)
        var zone := (id*31+7) % 7
        var vehicle := int(fits.suggest(id))
        var receiver := 508
        var person := 1086
        if id < 1020:
            var slots: Array = TO.get(row.family,[547])
            receiver = slots[(id*23+3)%slots.size()]
            person = [1080,1099,1097,1100,1102,1067,1107][zone]
            for site in range(1270,1325):
                var index: Dictionary = db.assets[site]
                if index.get("receive",{}).get("default",0) == id:
                    receiver = site
                    zone = region_of(site)
                    break
        elif id == 1021:
            receiver = 575
            person = 1099
            zone = 1
        else:
            zone = 0
        var dispatch := _new(1000+id, zone, id, vehicle, receiver, person, rank, label(id), "", "freight")
        if dispatch.origin == receiver:
            dispatch.origin = 547 if receiver != 547 else 550
        dispatch.note = Twist.Freight.NOTES[id][0]
        extra.append(dispatch)
    for cargo: int in Twist.Errands.SHELVES:
        display.append(all[1000 + cargo])

func label(id: int) -> String:
    if id == 140:
        return "Workshop Special"
    if id == 1021:
        return "Maple the Bear"
    if not db.assets.has(id):
        return "Factory fit"
    return str(db.assets[id].name).capitalize()

static func region_of(site: int) -> int:
    for i in 7:
        if site < 1278 + i*8:
            return i
    return 6

func _new(key: int, district: int, cargo: int, cab: int, receiver: int, npc: int, rank: int, title: String, note: String, event: String) -> Dictionary:
    var family: String = db.assets[cargo].family
    var origins: Array = FROM.get(family,[ORIGINS[district]])
    var origin := int(origins[(key+2)%origins.size()])
    if STARTS.has(cargo):
        origin = STARTS[cargo]
    if event == "tow":
        origin = 1495
    var kind := behaviour(cargo)
    var dark := event in ["movie","light","stars","clock","neon","organ","tram","launch","piano"]
    var rainy := event in ["rain","glass","tram","thin"]
    if key >= 1000:
        dark = key%5 == 1
        rainy = key%7 == 4
    var song: StringName = SONGS[district]
    if dark and event != "launch":
        song = &"lanterns"
    if cargo == 314:
        song = &"iron"
    var job := {"key":key, "zone":district, "cargo":cargo, "vehicle":cab, "end":receiver, "npc":npc,
        "rank":rank, "title":title, "note":note, "event":event, "origin":origin, "kind":kind,
        "trailer":int(TRAILERS.get(cargo,0)), "night":dark, "rain":rainy, "song":song,
        "reward":0, "handmade":true, "family":family, "load_name":label(cargo).to_lower(), "pay":(100+rank*60+district*15 if key<1000 else 105 + rank*50),
        "seed":(key+3)*15731 + cargo*7421, "frost":district==3}
    var rule := Twist.rule(job)
    job.twist = rule[0]
    if rule.size()>1: job.pest = rule[1]
    _settle(job)
    all[key] = job
    return job

## One rule per job. The load only has to stay upright when something else is the point.
func _settle(job: Dictionary) -> void:
    if job.twist=="eggs":
        job.pest = job.get("pest",1029)
        job.pest_name = label(job.pest).get_slice(" ",label(job.pest).get_slice_count(" ")-1).to_lower()
    job.kind = behaviour(job.cargo)
    if job.twist == "bear" and job.kind not in ["bear","live"]: job.kind = "quiet"
    if job.twist in ["bear","fish"]: return
    if job.twist in Twist.Errands.TEXT:
        job.kind = "magnet" if job.twist=="salvage" else "heavy"
    elif job.twist in ["ice","piano","fuse","glass"]: job.kind = "heavy"
    elif job.kind in ["quiet","live","bear","fish","liquid","cold"]: job.kind = "cargo"

static func behaviour(id: int) -> String:
    if id == 210: return "cake"
    if id == 1021: return "bear"
    if id == 314: return "magnet"
    if id == 303: return "fish"
    if id == 1150: return "tow"
    if id in LIVESTOCK: return "live"
    if id in [213,337,355,385]: return "cold"
    if id in [265,235,347,381,346,389,244,230,358]: return "quiet"
    if id in [322,315,313,316,317,319,320,323,366,379,386]: return "hot"
    if id in [224,223,263,279,321] or (id >= 303 and id <= 312): return "liquid"
    if id in [214,216,226,222,241,378,388]: return "stack"
    if id in [180,229,329,356,372,387,349]: return "gust"
    if id in [211,261,274,281,287,297,374,376]: return "roll"
    if id >= 360 and id <= 369: return "haunt"
    if (id >= 246 and id <= 260) or id in [225,264,324,354,344,345,348]: return "glass"
    if id >= 380 or (id >= 325 and id <= 339): return "heavy"
    return "cargo"

static func tip(kind: String) -> String:
    return {
        "cake":"Brake before bends. Watch the little couple at the top.",
        "bear":"Coast over planks. Hard stops and the horn wake Maple.",
        "magnet":"Catch the small tools. Keep your distance from bicycles.",
        "fish":"Ease out of each turn. The wave comes back the other way.",
        "liquid":"Hold a steady line. Sudden changes of speed cost you liquid.",
        "hot":"Slow down to cool the load after a hard bump.",
        "cold":"Keep moving. The ice pack only lasts so long.",
        "quiet":"Keep the noise down. Coast over rough patches.",
        "stack":"The higher it goes, the further it sways. Ease into turns.",
        "glass":"Watch for rough ground. Each hard blow leaves a crack.",
        "live":"Give your passenger a smooth ride. Slow down before the turns.",
        "gust":"Watch the wind. Turn into a gust to keep your line.",
        "haunt":"Watch for a shiver. Press the horn to settle the spirits.",
        "tow":"Take wide turns. The little car will cut inside the bends.",
        "roll":"Brake early. A rolling load can pull you into the next turn.",
        "heavy":"Use both lanes. Let the trailer straighten out after a bend.",
        "cargo":"Keep the load between the rails and brake before turns."
    }.get(kind,"Drive with care.")
