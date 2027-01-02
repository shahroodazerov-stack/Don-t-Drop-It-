## Recommend starting points for levels.gd. Inspect the route and run
## handmade.gd on a different set of seeds before using the numbers.
## godot --headless --path game -s res://tests/level.gd -- part parts [job,job,rule]
extends "res://tests/handmade.gd"
const RANGE:={
    "strap":[.5,4.5],"bear":[.5,3.1],"piano":[.3,1.7],"eggs":[.55,1.32],
    "ice":[.4,3.],"fuse":[.5,3.],"glass":[.2,2.4],
    "slosh":[.92,1.69],"round":[.82,1.6],"local":[.76,1.48],"span":[.64,1.49],
    "sail":[.52,1.72],"hop":[.76,1.63],"band":[.84,1.46],"lookout":[.66,1.6],
    "dynamo":[.71,1.82],"relay":[.78,1.65],"shoal":[.73,1.59],"kettle":[.82,1.62],"stars":[.79,1.72],"premiere":[.7,1.56],"roost":[.72,1.79],"salvage":[.76,1.62]
}

func score(d:Drive,level:float) -> Dictionary:
    var seed0:=int(d.job.key)*6+199
    d.twist.level=level
    var runs:={}
    for style in ["casual","sharp"]:
        var row:=[]
        for k in 6:
            d.again()
            row.append(trip(d,style,seed0+k))
        runs[style]=row
    var easy:float=runs.casual.reduce(func(a,b):return a+b,0)/6.
    var expert:float=runs.sharp.reduce(func(a,b):return a+b,0)/6.
    var home:int=6-runs.casual.count(0)
    var perfect:int=runs.casual.count(3)
    var clean:int=runs.sharp.count(3)
    var ideal:float=2.32-.19*d.job.rank
    var miss:=absf(easy-ideal)+.6*absf(expert-2.72)
    miss+=.5*maxi(0,4-home)+.3*maxi(0,3-clean)+.3*maxi(0,perfect-4)
    var harder:=home>=4 and clean>=3 and (easy>ideal or perfect>4)
    return {"level":level,"miss":miss,"harder":harder,"casual":runs.casual,"sharp":runs.sharp}

func _init() -> void:
    var args:=OS.get_cmdline_user_args()
    var slot:=int(args[0]) if args else 0
    var count:=int(args[1]) if args.size()>1 else 1
    var only:=args[2].split(",") if args.size()>2 else PackedStringArray()
    if slot<0 or slot>=count:
        push_error("Part must be between 0 and the number of parts minus 1")
        quit(1)
        return
    var i:=0
    for key:int in board.all:
        var job:Dictionary=board.all[key]
        if not RANGE.has(job.twist):continue
        if only and not (str(key) in only or job.twist in only):continue
        var part:=i%count
        i+=1
        if part!=slot:continue
        var d:=make(job)
        var lo:float=RANGE[job.twist][0]
        var hi:float=RANGE[job.twist][1]
        var level:=clampf(d.twist.level,lo,hi)
        var best:={}
        var tried:={}
        for step in 6:
            level=snappedf(level,.01)
            if tried.has(level):break
            tried[level]=true
            var attempt:=score(d,level)
            if not best or attempt.miss<best.miss:best=attempt
            if attempt.miss<.19:break
            if attempt.harder:lo=level
            else:hi=level
            level=(hi+lo)*.5
        print("    %d:%.2f, ## %s casual %s sharp %s"%[key,best.level,job.twist,best.casual,best.sharp])
    quit()
