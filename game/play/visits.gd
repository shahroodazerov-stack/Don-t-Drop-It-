## A wind-up handle in photo mode. The selected scene borrows a local
## clock. No delivery events, wildlife stamps or drive time come from it.
extends RefCounted
const Workshop:=preload("res://play/workshop.gd")
const RANGE:=58.
const TURN:=7.63
# The handle, the dancers and the flying balls seldom sit at the
# centre of their plot. Each plate specifies the point to orbit, the
# photographer's eye (positive z is the street) and vertical aperture.
const PLATES:={
    "Rose nursery":[Vector3(2.249,1.373,0.834),Vector3(0.569,2.331,4.922),46.],
    "Flower stall":[Vector3(-0.324,1.827,0.896),Vector3(-0.637,2.324,5.341),56.],
    "Garden party":[Vector3(0.135,2.781,1.665),Vector3(4.406,3.05,6.581),64.],

    "Barn raising":[Vector3(3.827,3.039,0.159),Vector3(2.562,4.813,5.046),44.],
    "Rose garden":[Vector3(-0.14,1.49,3.011),Vector3(1.815,2.592,6.41),51.],
    "Village fete":[Vector3(-0.061,1.522,2.407),Vector3(-1.453,2.676,6.252),57.],
    "Tractor spares":[Vector3(-0.38,1.33,2.66),Vector3(4.866,2.3,6.334),47.],
    "Railway halt":[Vector3(-2,1.45,0.24),Vector3(5.19,3.044,7.16),41.],
    "Wedding morning":[Vector3(-0.871,1.919,0.701),Vector3(-0.711,3.281,6.621),57.],
    "Threshing day":[Vector3(-1.61,1.57,1.32),Vector3(-5.81,3.97,6.216),47.],
    "Kitchen garden":[Vector3(-0.42,1.026,1.583),Vector3(-2.93,2.72,6.391),45.],

    "Sawmill":[Vector3(-1.31,1.089,1.927),Vector3(-4.182,3.716,5.653),52.],
    "Storm damage":[Vector3(-0.54,2.287,1.382),Vector3(4.1,3.4,6.36),61.],
    "Forest line":[Vector3(-3.51,1.408,2.56),Vector3(-7.36,2.28,7.91),52.],
    "Tree house":[Vector3(-1.447,2.486,-0.634),Vector3(-5.544,3.654,7.398),48.],
    "Winch school":[Vector3(0.75,2.73,0.2),Vector3(4.84,3.1,6.13),56.],
    "Old workings":[Vector3(-0.714,1.396,2.397),Vector3(-4.94,3.11,7.118),51.],
    "Camp kitchen":[Vector3(-0.58,1.46,1.353),Vector3(-3.41,2.47,6.371),43.],
    "Rope works":[Vector3(-0.449,1.999,0.574),Vector3(2.879,3.15,6.457),51.],

    "Boatyard":[Vector3(-0.75,1.27,1.314),Vector3(-3.19,2.81,7.51),45.],
    "Seafront balconies":[Vector3(1.989,4.543,0.69),Vector3(5.43,5.11,5.267),42.],
    "Chandlery":[Vector3(-0.03,1.523,1.664),Vector3(3.684,2.612,6.204),44.],
    "Puncture club":[Vector3(-0.614,1.224,1.312),Vector3(1.985,3.994,6.797),54.],
    "Lily pond":[Vector3(-0.817,1.237,0.301),Vector3(0.97,2.057,7.068),44.],
    "Marina works":[Vector3(1.38,1.378,1.953),Vector3(-4.699,3.274,8.131),46.],
    "Diving school":[Vector3(0.117,2.48,0.87),Vector3(3.34,2.695,7.245),57.],
    "Quay repairs":[Vector3(-0.941,1.473,1.854),Vector3(1.697,3.54,7.334),49.],

    "Ski jump":[Vector3(0.374,2.122,0.29),Vector3(4.46,2.607,6.235),54.],
    "Snow works":[Vector3(0.53,2.054,0.41),Vector3(-2.807,2.51,6.113),56.],
    "Ice fall":[Vector3(0.06,0.748,0.33),Vector3(3.466,4.964,6.436),45.],
    "Avalanche school":[Vector3(-0.17,1.197,2.117),Vector3(-3.007,3.215,6.415),52.],
    "Mountain tunnel":[Vector3(-0.84,1.737,4.179),Vector3(-6.19,2.343,11.44),42.],
    "Sledge doctor":[Vector3(0.619,1.693,1.291),Vector3(-4.749,3.13,5.891),49.],
    "Snowed-in garage":[Vector3(0.09,1.288,1.73),Vector3(1.031,2.234,6.095),56.],
    "Lost property":[Vector3(-0.19,1.924,1.029),Vector3(2.492,3.093,6.001),54.],

    "Mine head":[Vector3(-1.59,2.168,1.11),Vector3(-6.42,3.763,6.477),51.],
    "Rockfall":[Vector3(0.257,1.766,1.481),Vector3(-4.813,2.733,6.224),44.],
    "Salvage yard":[Vector3(-2.614,1.743,1.227),Vector3(2.924,2.051,6.341),47.],
    "Wild west":[Vector3(-5.34,2.041,0.76),Vector3(-6.967,2.89,6.113),53.],
    "Goods line":[Vector3(-1.515,1.729,4.351),Vector3(4.297,3.21,11.741),41.],
    "Mason's yard":[Vector3(-1.561,1.719,0.485),Vector3(-5.48,2.187,6.17),45.],
    "Water station":[Vector3(-3.551,1.896,0.476),Vector3(-6.931,2.57,6.48),46.],
    "Dust-up":[Vector3(2.246,2.908,0.433),Vector3(-1.792,3.49,6.417),53.],

    "Builders' merchant":[Vector3(-0.847,1.968,1.491),Vector3(-1.665,2.498,6.849),52.],
    "Roof yard":[Vector3(0.363,1.298,2.698),Vector3(3.74,2.624,7.336),43.],
    "Street repairs":[Vector3(-0.504,1.311,1.057),Vector3(1.718,2.388,5.466),46.],
    "Fairground":[Vector3(-2.062,3.104,1.469),Vector3(2.292,2.198,7.903),54.],
    "Furniture sale":[Vector3(0.612,1.276,1.551),Vector3(-2.143,2.413,5.281),48.],
    "Crash corner":[Vector3(-0.218,1.125,1.87),Vector3(-2.955,2.151,4.743),54.],
    "Signal box":[Vector3(-3.2,1.372,1.758),Vector3(-8.392,2.331,6.981),43.],
    "Playground":[Vector3(-3.31,1.354,1.067),Vector3(0.167,2.334,6.128),45.],

    "Test bench":[Vector3(-0.996,3.161,-0.78),Vector3(3.531,3.742,6.032),54.],
    "Weigh station":[Vector3(-4.789,1.441,1.397),Vector3(-8.419,2.466,7.231),50.],
    "Tool museum":[Vector3(-0.826,2.813,-0.271),Vector3(3.76,2.831,5.621),52.],
    "Radar works":[Vector3(2.214,3.185,1.689),Vector3(-0.623,3.354,6.274),57.],
    "Storm chasers":[Vector3(0.765,1.513,1.314),Vector3(3.467,2.649,7.553),48.],
    "Magnet lab":[Vector3(0.413,2.168,0.007),Vector3(2.693,2.265,5.567),49.],
    "Branch line":[Vector3(-0.467,1.524,0.228),Vector3(3.471,2.693,5.079),48.],
    "Pit stop":[Vector3(0.124,1.178,1.23),Vector3(-3.432,2.962,6.911),48.],
}
const Bank:=preload("res://audio/bank.gd")
const Foley:=preload("res://play/foley.gd")
# Places without a cue on the road can be heard with the engine off.
const CLOSE_UP:={
    "Rose nursery":[&"millrace",1.17,"Water rushes"],
    "Flower stall":[&"bird",1.12,"Birds chirp"],
    "Garden party":[&"cheer",1.06,"Cheering"],
    "Rose garden":[&"bird",.94,"Birds chirp"],
    "Wedding morning":[&"chapel",1.,"Wedding bells"],
    "Storm damage":[&"joinery",.83,"Hammer taps"],
    "Tree house":[&"cuckoo",.98,"Cuckoo calls"],
    "Seafront balconies":[&"surf_air",1.,"Waves break"],
    "Puncture club":[&"bark",1.184,"Dog barks"],
    "Rockfall":[&"stonecut",.72,"Stones knock"],
    "Furniture sale":[&"joinery",1.27,"Gavel taps"],
    "Tool museum":[&"mess_tin",1.1,"Metal clinks"],
    "Railway halt":[&"whistle",1.,"Whistle"],
    "Forest line":[&"whistle",.88,"Whistle"],
    "Mountain tunnel":[&"whistle",.76,"Whistle"],
    "Goods line":[&"whistle",1.07,"Whistle"],
    "Signal box":[&"tramcar",.98,"Tram bell"],
    "Branch line":[&"whistle",1.28,"Whistle"],
}
var shop:Workshop
var time:=0.
var left:=0.
# There is just one place on the receipt for an invitation. A letter
# takes precedence. On repeat trips the next performance gets the slot.
const SHOWS:={
    "Garden party":"Meet the juggler", "Village fete":"See the dance",
    "Sawmill":"Watch the press", "Camp kitchen":"See the pancakes",
    "Rope works":"See the donkey", "Winch school":"Watch the lift",
    "Boatyard":"Meet the octopus", "Diving school":"Watch the dive",
    "Lily pond":"See the ducklings", "Chandlery":"Fish on the line",
    "Ski jump":"See the ski jump", "Ice fall":"See the skaters",
    "Avalanche school":"See the rescue", "Lost property":"Watch the hat",
    "Wild west":"On the film set", "Water station":"Camel wash",
    "Salvage yard":"Boxing match", "Dust-up":"See the stunt",
    "Street repairs":"Meet the band", "Fairground":"At the fair",
    "Playground":"At the playground", "Crash corner":"Fire drill",
    "Magnet lab":"Floating robot", "Radar works":"Flying saucer",
    "Storm chasers":"Rain machine", "Pit stop":"See the pit crew",
}
var attraction:=""
var voice:AudioStreamPlayer
var sound:Array
var caption:=""
var ttl:=.0

func advertise(j)->void:
    attraction=""
    if j.rush or j.launch:return
    var shows:=[]
    for title in SHOWS:
        for corner in j.earth.corners.corners:
            if title==corner.site.title:
                shows.append(title)
                break
    if not shows:return
    var visits:=int(j.profile.scores.get(j.job.key,{}).get("runs",1))
    attraction=shows[posmod(int(j.job.key)+visits-1,shows.size())]

func add_stops(guide,j)->void:
    var by_distance:Array[Dictionary]=[]
    var sets=j.earth.corners.corners
    for i in sets.size():
        var site=sets[i].site
        var gap:float=absf(site.station-j.d.s)
        if j.phase==j.DRIVING and gap>RANGE:continue
        by_distance.append({"id":0,"shop":i,"gap":gap,"title":site.title})
    by_distance.sort_custom(func(a,b):return a.gap<b.gap)
    # Keep wildlife ahead of the shops. The gold camera on the road
    # takes the player straight to the animal that triggered it.
    guide.nearby.append_array(by_distance)

func aim(j,index:int)->void:
    shop=j.earth.corners.corners[index]
    var p=shop.site
    sound=phrase(p.title)
    var camera=j.camera
    var plate:Array=PLATES.get(p.title,[Vector3(.0,1.41,1.32),Vector3(-2.45,3.91,p.half.y+1.42),54.])
    var lens:float=plate[2]
    var glass:Vector2=camera.get_viewport().get_visible_rect().size
    # Keep both hands in shot on square tablets.
    lens+=clampf((1.76-glass.aspect())*19.,.0,11.)
    var frame:=Transform3D(p.frame,p.center)
    camera.swivel(frame*plate[0],frame*plate[1],lens)
    camera.orbit(Vector2.ZERO,0.)
    time=j.houses.last_tick
    left=0.
    shop.tick(time,camera.position)
    j.earth.portrait(Vector3.ZERO,false)
    j.houses.scenery.focus(camera.position,camera)

static func phrase(title:String)->Array:
    if title in Foley.CONTACT:return Foley.CONTACT[title]
    if title in Foley.PASS:return Foley.PASS[title]
    return CLOSE_UP.get(title,[])

func wind()->void:
    if not shop:return
    if left>0.:
        left=.0
        ttl=.0
        if voice:voice.stop()
    else:left=TURN

func run(dt:float,eye:Vector3,mixer=null)->void:
    ttl=maxf(.0,ttl-dt)
    if not shop or left<=.0:return
    var step:=minf(dt,left)
    time+=step
    left-=step
    shop.tick(time,eye)
    if not sound:return
    var at:=time+shop.moment
    if sound.size()==5:
        if not Foley.strike(at-step,at,sound[1],sound[2]):return
    elif not (left<=TURN-.47 and left+step>TURN-.47):return
    ttl=1.05
    caption=sound[2] if sound.size()==3 else Foley.DESCRIPTIONS[sound[0]]
    if not mixer or mixer.quiet:return
    # One voice that stops with the key, even on a long whistle.
    if not voice:
        voice=AudioStreamPlayer.new()
        shop.lot.add_child(voice)
    voice.stream=mixer.stream(sound[0])
    voice.bus=Bank.bus(sound[0])
    voice.volume_db=-8.61
    voice.pitch_scale=sound[4] if sound.size()==5 else sound[1]
    voice.play()

func leave(j)->void:
    if not shop:return
    # Restore the hands to the clock on the road before driving on.
    shop.tick(j.houses.last_tick,j.d.frame.origin)
    if voice:
        voice.stop()
        voice.queue_free()
        voice=null
    shop=null
    sound=[]
    ttl=.0
    caption=""
    left=.0
    time=.0
