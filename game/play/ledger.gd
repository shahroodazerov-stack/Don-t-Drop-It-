## Three calls pencilled against the courier's open goals. Suggestions never
## open a locked road. Different rows and successive pages get first pick of
## different loads, even if the same job could earn all three ticks.
extends RefCounted
const Missions:=preload("res://play/missions.gd")
const ROWS:=3
const SHEETS:=3
const SPECIALISTS:=["parcels","local","round","hop","watch","dynamo","span","band"]
const JUMPS:=[0,1,3002,3004,1213,1221]

var page:=0
var places:Array[Array]=[]
var pin:=-1

func accepts(m:Missions,key:String,job:Dictionary)->bool:
    if key in SPECIALISTS:return key in Missions.STOPS.get(job.twist,[])
    if key in Missions.STAMPS:return m.stamp_for(key,job) not in m.marks
    # Earlier save files can have a card which calls for special equipment.
    if key=="saves":return job.twist in ["cake","strap"]
    if key in ["air","ramps"]:return job.key in JUMPS
    if key=="slides":return job.vehicle in [1,2,3,4,5,6,7,9,14,15,16,17,18,19,21]
    return true

func open(profile,board)->int:
    var m:Missions=profile.missions
    var goals:=m.current()
    page=0
    pin=-1
    places.clear()
    var taken:={}
    var order:Array[int]=[]
    for i in ROWS:
        places.append([])
        if m.done(i):continue
        if pin<0:pin=i
        # Fill the rows with few eligible jobs before the open ones.
        if goals[i][0] in SPECIALISTS+["saves","air","ramps"]:order.push_front(i)
        else:order.append(i)
    var pool:=[]
    for job:Dictionary in board.all.values():
        if not profile.available(job):continue
        var record:Dictionary=profile.scores.get(job.key,{})
        var score:int=record.get("stars",0)*80+mini(50,record.get("runs",0))
        if job.key>=1000:score+=11 if job.key>=3000 else 18
        if job.key==profile.selected:score-=5
        pool.append([job,score+job.rank*2])
    for sheet in SHEETS:
        var drives:=[]
        var districts:=[]
        for i in order:
            var key:String=goals[i][0]
            var best:=INF
            var keep:Dictionary={}
            for pair in pool:
                var job:Dictionary=pair[0]
                if not accepts(m,key,job) or job.key in places[i]:continue
                var cost:float=pair[1]
                if job.cargo in taken:cost+=500.
                if job.twist in drives:cost+=43.
                if job.zone in districts:cost+=4.
                if places[i] and job.twist==board.all[places[i][-1]].twist:cost+=15.
                if cost<best:
                    keep=job
                    best=cost
            if not keep:continue
            places[i].append(keep.key)
            taken[keep.cargo]=true
            drives.append(keep.twist)
            districts.append(keep.zone)
    return pin

func order(row:int)->int:
    if row<0 or row>=places.size() or not places[row]:return -1
    return places[row][page%places[row].size()]
