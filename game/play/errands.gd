## The job number stays on the save. These are the instructions on the back of
## the ticket. The freight board can put a familiar load to a different use.
extends RefCounted

const STORY:={
    2:"round",4:"local",6:"band",7:"span",10:"colt",11:"relay",13:"band",14:"lookout",15:"span",
    18:"sail",20:"dynamo",21:"slosh",22:"hop",23:"span",24:"flurry",26:"shoal",28:"sling",31:"sail",
    32:"salvage",33:"relay",34:"round",35:"slosh",36:"kettle",37:"stars",38:"local",40:"band",41:"dynamo",42:"premiere",43:"roost",
    44:"span",47:"local",48:"crane",51:"hop",52:"coil",53:"sail",54:"strap"
}
## Load IDs. Keep a new type of drive within a swipe or two on every page.
const FREIGHT:={
    "round":[212,215,218,220,226,228,239,262,268,272,276,283,349],
    "local":[227,232,236,237,240,270,273,280,285,298,335,336,340,371],
    "band":[219,230,235,244,289,341,346,347,369,381,389],
    "span":[231,234,243,275,278,282,284,291,301,326,327,330,332,334,339,378,383,387,388],
    "sail":[229,241,251,286,297,302,325,329,333,338,342,356,372,380,382],
    "slosh":[214,223,224,252,263,279,292,304,305,306,307,308,309,310,311,312,321],
    # Leave the wardrobe, ghost lantern and cursed mirror to their
    # own spirits. A lookout would suppress the shiver and horn.
    "lookout":[242,254,343,361,363,364,365,368],
    "dynamo":[256,260,287,288,296,299,317,351,352,353,358,359,373,384],
    "hop":[211,238,266,274,281,357,370,374,375,376,377],
    "salvage":[314]
}

## Twelve cards to a page. Mix destinations and controls on every leaf.
const SHELVES:=[
    226,336,230,211,303,380,314,269,260,330,263,1021,
    256,281,213,340,389,247,382,264,294,327,279,268,
    267,381,296,315,385,306,274,1027,275,371,223,257,
    282,241,285,308,370,259,379,353,212,234,242,261,
    273,388,361,222,377,245,358,329,219,249,307,239,
    220,351,367,302,236,354,216,284,305,265,238,366,
    288,292,297,272,280,316,1020,332,300,347,248,355,
    218,235,271,240,217,372,311,210,320,345,278,352,
    365,375,231,262,338,360,309,298,244,299,334,225,
    227,328,291,229,1022,255,384,344,349,221,252,319,
    228,290,362,387,304,286,337,270,313,246,266,341,
    348,224,254,215,289,232,357,326,318,317,277,251,
    310,243,363,324,283,342,301,331,1023,359,386,346,
    343,323,325,293,376,1026,312,373,237,369,378,253,
    214,322,350,364,335,374,258,383,287,333,276,233,
    1025,295,368,339,321,356,250,
]

## Reading order in the freight drawer. Each tray has six pins. The
## piano with a stuck accelerator is exclusive to a House Special.
const TRAYS:=[
    "round","local","band","hop","lookout","dynamo",
    "span","sail","salvage","slosh","fuse","glass",
    "bear","eggs","fish","ice","cake","strap"]
const LABELS:={"cake":"Cake tiers","strap":"Lashings","eggs":"The chase","fish":"Catch fish",
    "piano":"No brakes","bear":"Quiet ride","ice":"Stay cool","fuse":"Short fuse","glass":"Potholes"}

const TEXT:={
    "round":{
        "label":"Basket round","goal":"Fill three roadside baskets",
        "how":"Take their side. Honk to throw",
        "lost":["A basket went empty","Only one left to fill","Nobody got a delivery"]},
    "local":{
        "label":"Pickups","goal":"Make three pickups",
        "how":"Brake in the painted bays",
        "lost":["Missed the pickup","Just one stop left","We missed every stop"]},
    "shoal":{
        "label":"Ice fishing","goal":"Catch three flying fish",
        "how":"Drive through the ring as it closes",
        "lost":["The seal caught it","One flip left","They’re all back in the lake"]},
    "relay":{
        "label":"Cable carts","goal":"Load three moving carts",
        "how":"Drive beside each cart. Match its speed",
        "lost":["Missed the cart","One cart left","Last cart went empty"]},
    "band":{
        "label":"The band","goal":"Play along three times",
        "how":"Two knocks, then honk on three",
        "lost":["We lost the beat","Last cue coming up","We missed our part"]},
    "span":{
        "label":"Toll gates","goal":"Clear the swinging barriers",
        "how":"Steer through the open side",
        "lost":["Clipped the first one","Scraped the paint again","That won't fit through"]},
    "sail":{
        "label":"Crosswinds","goal":"Ride out the gusts",
        "how":"Steer into the wind. Stay near the middle",
        "lost":["The first line gave","One rope holding","The wind took it"]},
    "slosh":{
        "label":"High water","goal":"Keep the lid on",
        "how":"Ease off before bends. Hard braking spills it",
        "lost":["Lost a pint","Down to the dregs","Every last drop"]},
    "lookout":{
        "label":"The lookout","goal":"Slip past the night watch",
        "how":"Stop before the eyes open. Hold the brake",
        "lost":["It saw us move","We've been spotted again","Caught in the act"]},
    "dynamo":{
        "label":"Power line","goal":"Light three strings of bulbs",
        "how":"Coast along the copper strips",
        "lost":["One string went dark","One more to light","A complete blackout"]},
    "hop":{
        "label":"Frog springs","goal":"Hop over the little hurdles",
        "how":"Honk at the arrow to jump",
        "lost":["Knocked one down","Two bars down","Three in a row"]},
    "coil":{
        "label":"Polarity","goal":"Match the signs on the rings",
        "how":"Tap Flip to swap plus and minus",
        "lost":["A coil shorted out","The core’s getting hot","Tripped the mains"]},
    "crane":{
        "label":"Crane brake","goal":"Wake the night crew",
        "how":"Hold Lock in green until they light up",
        "lost":["Still asleep","Another flat battery","Nobody’s on duty"]},
    "sling":{
        "label":"Lunch lift","goal":"Serve three riders",
        "how":"Hold to pull. Let go in the green",
        "lost":["One rider still hungry","Down to the last lunch","No lunch on the lifts"]},
    "flurry":{
        "label":"Snow globe","goal":"Shake loose twelve snowflakes",
        "how":"Steer left, then right. Keep weaving",
        "lost":["The snow’s settling","Still a little bare","We missed the snow"]},
    "colt":{
        "label":"Pony trail","goal":"Earn eight horseshoes",
        "how":"Stay in the green behind Conker",
        "lost":["Easy, Conker","A little too far apart","Lost the foal"]},
    "roost":{
        "label":"Chatterbox","goal":"Shake off 11 pigeons",
        "how":"Tap Brake at speed once they land",
        "lost":["Short a few teeth","Last tooth","Nothing left but gums"]},
    "premiere":{
        "label":"Picture race","goal":"Win without hitting either car",
        "how":"Follow close, then pull out for a burst",
        "lost":["Second place","Last over the line","Out of the race"]},
    "stars":{
        "label":"Stargazing","goal":"Trace the Hare’s six stars",
        "how":"Hold the speed on the dial. Focus helps",
        "lost":["A few gaps in the chart","We got the ears","No stars on the plate"]},
    "kettle":{
        "label":"Popcorn","goal":"Pop eight bags for the late show",
        "how":"Drive to heat. Pop on green. Gold pays double",
        "lost":["A few seats short","Pass the bag around","Just burnt kernels"]},
    "salvage":{
        "label":"Scrap run","goal":"Pick up tools with the magnet",
        "how":"Steer to tools. Honk to repel bikes",
        "lost":["Short a spanner","Where's the rest of it?","Nothing for the scrapyard"]}
}

static func label(kind:String)->String:
    return TEXT[kind].label if kind in TEXT else LABELS.get(kind,"")

static func job_rule(job:Dictionary)->String:
    if job.key<1000:return STORY.get(job.key,"")
    if job.key<3000:
        for rule in FREIGHT:
            if job.cargo in FREIGHT[rule]:return rule
    return ""
