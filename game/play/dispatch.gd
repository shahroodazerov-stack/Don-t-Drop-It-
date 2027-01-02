## The seven delivery districts and their pinned orders.
## A job number is permanent save data. Add new orders at the end of a district.
extends RefCounted
const Twist := preload("res://play/twist.gd")

const REGIONS := ["Buttercup Valley", "Pinewood", "Port Limone", "Frostcap", "Red Mesa", "Riverton", "Rocket Ridge", "House Specials"]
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
    [263,1,1272,1085,1,"The milk round","Honk, then hit a blue cone to feed Pip, Dot or Mittens. They’ll follow you home.","dairy"],
    [267,1,511,1087,1,"A peck of trouble","Look for my nieces with the big baskets. An apple apiece ought to keep them happy till noon.","orchard"],
    [268,8,1273,1086,2,"Against the grain","Take my tractor and the hay wagon. Do not tell the goose what is in the sacks.","grain"],
    [273,20,505,1093,2,"Brick by brick","I’m three bricks short of a chimney. Stop at the green awnings. They’ve put a few aside.","forks"],
    [266,4,1275,1113,2,"Pumpkin royalty","I spent all summer growing this one. Take the back way past the flower stalls.","prize"],
    [346,21,1270,1109,2,"Four strings","Our cellist is up at the chapel. Hear the two taps? Your horn comes in on the third.","strings"],
    [380,13,502,1074,3,"A house call","They’ve given us half the road for the house. My kitchen alone takes up most of that.","wide"],

    [1021,1,575,1099,1,"Let sleeping bears lie","Maple fell asleep at the ranger station. Leave the horn alone and coast over the loose boards.","nap"],
    [227,5,1280,1069,1,"Lunch in the branches","We left our lunch at the trailhead. Bring it up before the raccoons find it.","trail"],
    [1026,1,508,1086,2,"The long way home","Follow the foal round the lake. Too close and he bolts. Too far back and he waits for Mum.","colt"],
    [277,12,1278,1101,2,"Down the chute","The flume’s frozen over. Run the cedar up to the mill on the cable carts.","logs"],
    [288,1,540,1092,2,"Lights out","The river took out our turbine. This generator runs hot, so be glad of the rain.","rain"],
    [230,6,1284,1112,2,"Piano in the pines","The woodpeckers know the tune. They’ll drum twice. You come in on the horn.","piano"],
    [365,7,1281,1114,3,"Bad manners","The owl keeps watch on this trunk. Stand still when she wakes or she’ll sound the alarm.","mimic"],
    [389,12,1284,1110,3,"A pipe dream","Those long pipes snag on the toll arms. Take the open side right up to the bandstand.","organ"],

    [303,1,1289,1095,1,"Three little comets","Three goldfish, one open tank. Slow down before the bridge so the water has time to settle.","reef"],
    [305,15,1287,1080,1,"Lemons at noon","The bell ringers get thirsty. That jug is older than the town. Keep it out of the holes.","lemon"],
    [325,1,1290,1096,2,"Dry land sailor","A boat on a trailer catches every breeze. Watch the flags when you leave the harbour.","boat"],
    [213,2,1293,1081,2,"The last scoop","My freezer’s packing up. Take the little postal trike while the sundae still has a cherry.","melt"],
    [256,1,1286,1097,2,"Keeper of the light","The fleet’s due in at dusk. Charge the harbour lights on the way up to the tower.","light"],
    [306,1,1288,1098,2,"A fresh start","The basin’s run dry. A full tote should get the fountain going again.","water"],
    [370,22,1291,1071,3,"Duck, duck, boat","The harbour master’s put springs under the duck. See how many hurdles she clears.","duck"],
    [382,13,570,1095,3,"Back from the deep","She made it through the storm. Take the trawler back to her shed, barnacles and all.","wide"],

    [258,16,1301,1099,1,"Snow inside","Grandad made a tiny copy of our house. Shake it gently. Hit the wall and a flake drops off.","powder"],
    [337,6,1294,1100,2,"A very cold welcome","They carved this overnight. Catch the shaded road to the ice hall while it still has ears.","statue"],
    [310,1,1299,1096,2,"Fishing on ice","The lake froze over. The seals will flip the little ones out for you. Get the bowl underneath.","thin"],
    [225,14,581,1080,2,"Breakfast club","Six cases of jam and one very bad road. Nobody wants to lick it up again.","jam"],
    [227,9,1295,1099,2,"Cable lunch","We’re stuck on the lift. Could you sling us a few sandwiches? All we’ve got up here is mustard.","snowfall"],
    [315,1,1300,1091,3,"Mountain air","Our rescue flight needs those bottles. Give the snow cutter plenty of room.","medic"],
    [381,23,1297,1084,3,"The valley rings","That bell can set off an avalanche. Keep it quiet all the way to the monument.","bronze"],
    [385,13,554,1107,3,"A mammoth task","The tusks won’t clear a tunnel. Use the old freight road across the glacier.","wide"],

    [314,1,1303,1103,1,"Sticky business","We lost our tools along the canyon. The magnet picks up bikes too. Give the horn a tap to send them back.","iron"],
    [340,18,1303,1103,2,"Pay dirt","It’s payday down the mine. Sling the gold into the carts as they pass.","ore"],
    [226,4,1302,1080,2,"Boot full of pizza","The night shift can’t leave the pit. Toss a pizza in each basket on the way down.","dust"],
    [306,7,1305,1102,2,"Water for the herd","There’s a rockslide at the well. The monster truck should float right over the rubble.","ram"],
    [215,19,1306,1109,2,"The late show","Eight cars and nobody’s got popcorn. The back wheels turn the crank. Watch that little dial!","movie"],
    [350,6,1304,1107,3,"A clear night","Gran says there’s a hare hiding in the stars. The faster you go, the higher the telescope points.","stars"],
    [1150,10,534,1068,3,"A little lift","We threw the spare parts out to get up the pass. Bring them back with the little green car.","tow"],
    [354,17,586,1107,3,"Dust under glass","The microscope just fits the buggy. Find a rhythm in the ruts or the lens is toast.","rally"],

    [235,2,1309,1084,1,"One minute to midnight","The clock’s lost its chime. Give us a toot after each tick and tock. The train’s waiting.","clock"],
    [352,24,1311,1072,2,"Learning to walk","He was two steps from the kettle when the lights went out. Charge his feet on the rails.","robot"],
    [260,5,1313,1082,2,"Now showing","The projectionist took a cab. I’m in the orange coupe. Last one to the cinema buys the tickets.","neon"],
    [334,12,1314,1107,2,"Something to chew on","The pigeons keep pinching Rex’s teeth. Tap the brakes to make him snap his jaws. It scares them silly.","fossil"],
    [324,140,1315,1077,2,"A prickly customer","Try the truck you built. We need those cacti at the glasshouse before the rain sets in.","glass"],
    [246,6,1316,1083,3,"Crystal clear","The old lift can’t take another broken chandelier. Slow right down on the cobbles.","chime"],
    [347,22,1312,1110,3,"Make some noise","Don’t ring the gong until you reach the stands. That’s the signal to start the race.","gong"],
    [336,22,1310,1089,3,"Last tram home","The bridge rails washed out. Take the tram round by road. We’ve folks waiting at four stops.","tram"],

    [288,11,585,1105,2,"Hook, line and power","The night crew ran out of juice. Stop the crane over the green mark and give those robots a jump.","hook"],
    [355,3,1318,1106,2,"Do not thaw","The cold chamber for the shuttle exhibit is still running. Steer around the vents.","cold"],
    [358,1,1319,1107,2,"Good vibrations","These sensors register footsteps. Slow down before the rumble strips.","array"],
    [351,14,1320,1105,2,"The first footprints","Try the rover’s jump springs over the test bars on your way to the crater.","rover"],
    [322,24,1321,1105,3,"Chain reaction","Match the sign on each ring. You’ll pick up speed as you go. The last four are close together.","core"],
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
## The story runs from the wedding to the launch. A House Special is
## always available as a detour when a new order comes in.
static func trail() -> Array:
    return range(56)+range(3000,3000+SPECIALS.size())
## Board page of an order.
static func page(id: int) -> int:
    return SPECIAL_PAGE if id>=3000 else clampi(id>>3,0,6)
const TRAILERS := {1020:86,1022:86,1023:86,1025:86,1026:86,1027:86,325:87}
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
        var rank := 1 + (id*17 % 3)
        var zone := (id*31+7) % 7
        var vehicle := int(fits.suggest(id))
        var address:Array=Twist.Freight.ADDRESSES[id]
        var receiver:int=address[1]
        var person:int=address[2]
        if id in LIVESTOCK:zone=0
        elif id==1021:zone=1
        elif db.assets[receiver].get("receive",{}).get("default",0)==id:
            zone=region_of(receiver)
        var dispatch := _new(1000+id, zone, id, vehicle, receiver, person, rank, label(id), "", "freight")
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

# Clear days have an early and a late round. Freight keeps the same
# light on a retry and on a friend's copy of a time challenge.
static func daylight(key:int) -> StringName:
    if key<1000 or key>=3000:
        if key in [1,6,10,18,25,27,32,38,41,46,49,51,3001]:return &"dawn"
        if key in [3,5,8,14,19,22,29,31,34,45,48,53,3002]:return &"evening"
    else:
        match key%6:
            2,3:return &"dawn"
            1,5:return &"evening"
    return &""

static func region_of(site: int) -> int:
    for i in 7:
        if site < 1278 + i*8:
            return i
    return 6

func _new(key: int, district: int, cargo: int, cab: int, receiver: int, npc: int, rank: int, title: String, note: String, event: String) -> Dictionary:
    var family: String = db.assets[cargo].family
    var origin:int=1495 if event=="tow" else Twist.Freight.ADDRESSES[cargo][0]
    var kind := behaviour(cargo)
    var dark := event in ["movie","light","stars","clock","neon","organ","tram","launch","piano","bronze"]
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
        "hour":daylight(key) if key>=3000 or not (dark or rainy) else &"",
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
