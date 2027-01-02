## Route notation uses existing road IDs. A negative number means enter via
## the far port. Names mark events, units are metres after assembly.
extends RefCounted
const SCENERY := ["pasture","garland","apple","den","mill","gulls","fair","orchard","glasshouse","yeti","bones","comms"]
const STOPS := [694,1216,1217,1218,1219]
const BASE := [626,626,627,629,630,625,625]
const CROSSES := [
    [650,651,654,660],[651,653,654,660],[650,659,1216,1217,1219],
    [655,652,1254],[658,660,652],[661,656,1219],[659,656,652]
]
const SECTIONS := [
    [[632,626,-632],[626,"flock",642],[626,644,632,626],[626,"apple",626],[632,642,-632]],
    [[626,632,651,-632],[626,628,"log",626],[636,628,626],[626,644,632,626],[-632,654,632]],
    [[627,632,627,-632],[625,648,627],[627,"net",627],[627,"gulls",627],[627,634,625,-634]],
    [[629,-632,629,632],[629,676,629],[629,"snow",629],[629,655,629],[629,641,629]],
    [[630,658,630],[630,"rock",630],[630,632,630,-632],[630,675,630],[630,"dust",630]],
    [[625,636,625],[625,694,625],[625,"tram",625],[627,633,625,-633],[625,677,625]],
    [[625,678,625],[625,"field",625],[625,"fan",625],[634,625,-634],[625,641,625]]
]
## Each authored line is the sequence of encounters between departure and arrival.
## Additional small roads wrap the landmarks, including approaches and runout.
const RUNS := {
    "hush": [-638,-632,626,-638,632,639,651,-632,-638,632,626,641,626,"den",-638,-632,626],
    "comets": [627,632,627,641,-632,627,650,627,"gulls",632,627,639,627,-632,641,627,627],
    "goose": [626,632,626,642,-632,626,639,626,"apple",-632,641,626,632,626,"mill",639,626],
    "brakes": [-638,632,-638,-632,626,-638,-632,-638,632,626,639,-638,-632,626,-638,632,626],
    "melting": [630,632,630,639,-632,630,630,641,630,-632,630,630,632,639,630,630],
    "vows": [626,632,626,"pasture",639,-632,626,641,626,669,626,650,626,642,-632,626,"garland",632,627],
    "dairy": [626,"pasture",642,626,632,626,651,626,662,626,-632,626,"flock",626,626,694,626,626],
    "orchard": [626,-632,626,"apple",626,665,642,626,"flock",626,651,628,632,626,"mill",626,-632],
    "grain": [626,634,"pasture",626,-634,628,651,626,663,626,1242,626,634,"mill",626,626,-634,626],
    "forks": [625,643,625,632,625,667,625,"crew",625,-632,625,725,625,647,625,"posts",625,625],
    "prize": [626,632,626,"maze",626,645,626,-632,626,"bale",626,626,654,626,632,626,"fair",626],
    "strings":[627,634,627,"tram",627,-634,627,"garland",627,648,625,1217,625,636,627,"market",627,627],
    "nap":[626,-632,626,"den",626,651,626,669,626,632,626,"pasture",626,642,626,-632,626,651,626,626],
    "trail":[626,632,"tree",626,628,632,653,626,631,626,-632,626,"stag",626,-632,626,642,626,628],
    "colt":[626,644,626,"stag",626,632,626,651,626,670,626,-632,626,694,626,626,632,626,"flock",626,626],
    "logs":[626,-632,-638,626,"log",626,632,626,671,626,652,625,"chain",625,634,625,1238,625,-634,625,625],
    "rain":[625,636,626,"tree",626,628,626,1216,626,724,626,644,628,632,628,"jet",626,626,694,625,625],
    "piano":[626,632,626,"den",626,638,626,660,626,646,626,-632,626,"stag",626,636,626,651,626,"tree",626],
    "mimic":[628,632,626,645,626,-632,628,"stag",628,1242,626,657,626,653,626,644,626,632,626,"log",626,626],
    "organ":[625,634,625,652,625,-634,625,"log",625,694,625,668,625,-634,625,647,625,634,625,"fair",625],
    "reef":[627,632,627,"gulls",627,-632,627,650,627,662,627,627,"fountain",627,632,627,1216,627,627,-632,627],
    "lemon":[627,-632,627,"market",627,632,627,1217,627,668,627,648,627,636,627,"gulls",627,627,650,627],
    "boat":[625,634,627,"gulls",625,-634,625,1219,625,667,625,625,"fan",625,636,625,647,625,"market",627,627],
    "melt":[627,-633,627,"market",627,633,627,648,625,728,625,1216,625,"jet",625,637,625,636,627,"fair",627],
    "light":[625,634,625,694,625,672,625,625,"gulls",625,-634,627,1217,627,673,627,627,"posts",627,638,627,627],
    "water":[627,632,627,1269,627,"net",627,-632,627,663,627,1216,627,627,633,627,"gulls",627,-633,627,"market",627],
    "duck":[625,634,625,"jet",625,-634,625,659,625,646,625,643,625,"gulls",625,694,625,625,634,625,625],
    "powder":[629,634,629,"yeti",629,-634,629,674,629,655,629,"goat",629,629,1254,629,634,629,629],
    "statue":[629,632,629,"goat",629,676,629,-632,629,673,629,639,629,"snow",629,629,652,629,629,1254,629],
    # Give both seals a firm bank before each crossing. Leave time
    # to watch the fish come down before the road starts to turn.
    "thin":[629,629,629,629,629,1254,629,632,629,629,629,629,670,629,-632,655,
        629,629,629,629,634,1254,629,629,629,629,629],
    "jam":[629,-638,629,634,629,676,629,"gate",629,629,679,629,-634,629,"goat",629,641,629,652,629,629],
    "snowfall":[629,632,629,"gate",629,676,629,-632,629,"snow",629,639,629,669,629,634,629,652,629,-634,629,629],
    "medic":[629,636,629,1254,629,"cutter",629,629,644,629,671,629,632,629,"gate",629,655,629,641,629,629],
    "bronze":[629,634,629,629,"fan",629,-634,629,652,629,672,629,629,"goat",629,629,694,629,634,629,629],
    "iron":[627,632,627,"metal",627,627,-632,627,"market",627,648,627,627,"metal",627,634,625,694,625,625],
    "ore":[630,632,630,"rock",630,-632,630,694,630,666,630,630,"chain",630,630,675,630,634,630,630],
    "dust":[630,634,630,"dust",630,630,-634,630,1238,630,631,630,658,630,632,630,"rock",630,-632,630,"dust",630],
    "ram":[630,632,630,"rock",630,1242,630,-632,630,670,630,660,630,630,"dust",630,645,630,638,630,630],
    "movie":[630,634,630,675,630,630,"chain",630,-634,630,669,630,694,630,630,"dust",630,638,630,630,"fair",630],
    "stars":[630,638,630,"fan",630,644,630,658,630,657,630,632,630,"rock",630,1242,630,638,630,634,630,630],
    "tow":[630,634,630,"chain",630,630,658,630,630,671,630,-634,630,"rock",630,630,694,625,625,647,625,625],
    "rally":[630,632,630,1242,630,"dust",630,-632,630,641,630,670,630,636,630,"bones",630,658,630,1238,630,"rock",630,630],
    "clock":[627,633,627,"market",627,-633,627,648,625,662,625,694,625,625,"tram",625,636,625,625],
    "robot":[625,636,625,"fan",625,625,647,625,661,625,664,625,625,"posts",625,-634,625,638,625,634,625],
    "neon":[625,634,625,677,627,"tram",627,-634,625,667,625,1219,625,637,625,"crew",625,636,627,627],
    "fossil":[625,634,625,"signs",625,656,625,-634,625,646,625,694,625,625,"posts",625,647,625,636,625,625],
    "glass":[625,"glasshouse",625,636,625,"jet",625,1254,625,668,625,632,627,1217,627,-632,627,1269,627,"market",627],
    "chime":[625,633,627,"tram",627,648,627,640,625,694,625,625,"crew",625,1238,625,661,625,625],
    "gong":[625,634,625,"fair",625,636,625,661,625,-634,625,724,625,625,"donut",625,647,625,694,625,625,"garland",625],
    "tram":[625,625,634,625,656,625,625,"posts",625,-634,625,694,625,625,"tram",625,647,625,625,625],
    "hook":[625,625,634,625,"posts",625,-634,625,679,625,647,625,"fan",625,656,625,636,625,625],
    "cold":[625,636,625,678,625,634,625,"field",625,625,673,625,-634,625,1219,625,625,"fan",625,647,625,625],
    "array":[625,634,625,643,625,"fan",625,678,625,666,625,-634,625,641,625,694,625,625,636,625,"field",625],
    "rover":[625,636,625,1238,625,634,625,652,625,"posts",625,-634,625,671,625,647,625,694,625,625,"fan",625],
    "core":[625,634,625,"field",625,-634,625,647,625,674,625,678,625,"fan",625,641,625,1219,625,625,"field",625],
    "balloon":[625,634,625,"fan",625,625,659,625,625,667,625,-634,625,"fan",625,625,647,625,694,625,625,625],
    "silk":[625,634,625,678,625,"field",625,625,728,625,-634,625,"fan",625,641,625,1217,625,725,625,625,634,625,"fan",625],
    "launch":[625,634,625,"comms",625,"posts",625,-634,625,"fan",625,625,"tug",634,625,663,625,625,"chain",625,-634,625,"comms",625,"tug",625,625]
}

## The low-loader used to make the same four bends in seven districts.
## Surveyed wide routes leave a truck length both sides of a sharp turn.
const HAULS:={
    7:[626,634,626,"pasture",626,642,626,-634,626,650,626,626,632,626,"mill",626,-632,626],
    23:[627,-634,627,627,659,625,647,627,634,627,"gulls",627,636,627,648,627,627],
    31:[629,641,629,634,629,"goat",629,629,651,629,-634,629,639,629,634,629,629],
    1380:[625,634,"comms",625,647,625,-634,625,641,625,625,656,625,-632,625,634,625],
    1382:[625,647,625,634,625,661,625,625,-632,625,627,"fair",627,-634,625,625],
    1383:[626,-632,626,638,626,634,626,651,626,"mill",626,634,626,639,626,-634,626],
    1384:[630,630,634,630,647,630,-634,630,658,630,630,634,630,"bones",630,630],
    1385:[626,632,626,626,"pasture",626,642,626,-634,626,626,626,-632,626,641,626,626],
    1386:[629,634,629,629,639,629,-634,629,629,629,634,629,629,-634,629,629],
    1387:[625,-634,625,639,625,632,625,"comms",625,-632,625,625,634,625,647,625,656,625,625],
    1388:[627,"gulls",627,634,627,639,627,-634,625,627,650,627,636,627,627]
}

## The order of the bends matters. The second turn can catch a wave
## coming back across the tank, or let the driver surf it and keep speed.
const SPILLWAYS:={
    1279:[630,632,630,-632,630,"rock",630,630,658,630,-632,630,632,630,630],
    1321:[630,-634,630,634,630,642,630,"dust",630,632,630,658,630,-632,630,630],
    1310:[625,632,625,678,625,-632,625,636,625,652,625,"field",625,-634,625,634,625,632,625,-632,625],
    1307:[630,-632,630,632,630,639,630,675,630,632,630,658,630,630,-632,630,"rock",630,634,630,-634,630],
    1309:[629,632,629,676,629,-632,629,655,629,"snow",629,-632,629,632,629,629]
}

# Pinewood's henhouse run. Give the plank bridge a straight run-in.
# The two crossings between opposing turns have their rails up.
const HENHOUSE:=[-632,654,632,626,626,641,632,626,626,651,626,636,628,
        626,626,626,632,660,-632,626,626,628,"log",626,626,626,632,650,-632]

## Work on the line. Keep the crossing on the straight and the lorries
## clear of the approach. The wider trailers get the road bypass in Course.
const WORKS:={
    # The cheese press waits for the express on the coastal road.
    1269:[627,"gulls",627,694,627,634,625,-634,627,650,627,627,632,627,-632,627,625,648,627,627,627,"net",627,627],
    # Retractable posts outside the machine shop on the quay.
    1290:[625,648,627,627,"posts","gulls",627,627,650,627,627,632,627,-632,627,627,634,625,-634,627,627,"net",627,627],
    # Milling the left lane between the two viaducts.
    1293:[630,675,630,630,630,632,630,-632,630,658,630,630,"dust",630,"crew",630,658,630,630,630,"rock",630,630],
    # The stock train crosses the boiler run below the snow shed.
    1295:[629,641,629,629,629,-632,629,632,629,1254,629,629,"snow",629,629,629,676,629,694,629,655,629,629,629,655,629,629],
    # Carry the saw past the quarry chain on the far bank.
    1300:[630,658,630,"chain",630,"dust",630,630,652,630,630,675,630,630,630,"rock",630,630],
    # A leak in the line to the new park fountain.
    1328:[630,658,630,630,630,675,630,630,660,630,630,"dust",630,"jet",630,632,630,-632,630,630,"rock",630,630,630,632,630,-632,630]
}

## The approaches to Red Mesa should still feel different when the
## high cab takes the open bypass around the galleries.
const MESA:={
    # Two galleries answer the piano, one on each bank of the river.
    1244:[630,634,630,630,675,630,630,-634,630,658,630,630,675,630,"bones",630,636,630,641,630,630],
    # Leave a straight landing and a free shoulder at the four pick-ups.
    1335:[630,630,630,634,630,630,660,630,630,630,630,-634,630,630,630,639,630,630,630,630,630,630,630],
    # No roof over the trampoline. The last jump overlooks the ravine.
    1377:[630,636,630,630,630,641,630,630,-634,630,630,630,642,630,630,634,630,658,630,630]
}

static func route(job: Dictionary, specs: Dictionary) -> Array:
    var b := int(BASE[job.zone])
    var route_parts := [b,b,b]
    # Keep the working roads on jobs with room to look up. Moving hazards
    # stay out of the way of a brake test or a jump. Preserve the bends and
    # lengths of the other streets, even when their signals are switched off.
    var calm: bool = job.twist not in ["strap","salvage","slosh","sail"]
    var road: Array
    if job.key==1271:
        road=HENHOUSE
    elif WORKS.has(job.key):
        road=WORKS[job.key]
    elif MESA.has(job.key):
        road=MESA[job.key]
    elif job.twist=="slosh" and SPILLWAYS.has(job.key):
        road=SPILLWAYS[job.key]
    elif HAULS.has(job.key) and (job.event=="wide" or int(specs.get("trailer",0))==90):
        road=HAULS[job.key]
    # On an optional low-loader keep the actual consignment's itinerary.
    # Course supplies its wider radius, headroom and junction bypasses.
    elif RUNS.has(job.event):
        road = RUNS[job.event]
    else:
        var rng := RandomNumberGenerator.new()
        rng.seed = int(job.seed)
        var options: Array = SECTIONS[job.zone].duplicate(true)
        for n in 3+int(job.rank):
            var row: Array = options.pop_at(rng.randi_range(0,options.size()-1))
            road.append_array(row)
            road.append(b)
            if n == 1:
                road.append(CROSSES[job.zone][rng.randi_range(0,CROSSES[job.zone].size()-1)])
                road.append(b)
            if options.is_empty(): options = SECTIONS[job.zone].duplicate(true)
    if job.twist in ["round","local","span","band","lookout","dynamo","hop","relay","shoal"]:
        var through:=[]
        for part in road:
            if part is String and part not in SCENERY:
                through.append(b)
                if part in ["metal","flock","fan","log","snow","tram","goat","stag","rock","maze","tree","yeti","glasshouse","bones"]:through.append(b)
            elif part is int and part in STOPS:through.append(b)
            else:through.append(part)
        road=through
    elif calm:
        # One rule at a time: nothing to stop for when the job is not about stopping.
        road = road.filter(func(p) -> bool: return not p is String or p in SCENERY).map(func(p): return b if p is int and p in STOPS else p)
    route_parts.append_array(road)
    route_parts.append_array([b,b,b,b,b,b])
    return route_parts
