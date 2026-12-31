## Finds how hard to push each job so that somebody new usually gets something home
## and somebody practised usually gets it all. Prints rows for play/levels.gd.
## godot --headless --path game -s res://tests/level.gd -- part parts [job,job]
extends "res://tests/handmade.gd"
const RANGE:={"strap":[.5,4.5],"bear":[.5,3.],"piano":[.3,1.7],"eggs":[.55,1.25],"ice":[.4,3.],"fuse":[.5,3.],"glass":[.2,2.4]}

func score(d:Drive,level:float) -> Array:
    d.twist.level=level
    var total:=0.
    var home:=0
    for k in 8:
        for style in ["casual","sharp"]:
            d.again()
            var left:=trip(d,style,k)
            total+=left/16.
            if style=="casual":home+=int(left>0)
    return [total,home]

func _init() -> void:
    var args:=OS.get_cmdline_user_args()
    var keys:Array=range(1,56)
    for job in board.extra:keys.append(int(job.key))
    if args.size()>2:keys=Array(args[2].split(",")).map(func(k:String)->int:return int(k))
    for i in keys.size():
        if i%int(args[1])!=int(args[0]):continue
        var job:Dictionary=board.all[keys[i]]
        if not RANGE.has(job.twist):continue
        var d:=make(job)
        var want:float=2.4-.12*job.rank
        var lo:float=RANGE[job.twist][0]
        var hi:float=RANGE[job.twist][1]
        var best:=[9.,1.,[]]
        for step in 6:
            var mid:=sqrt(lo*hi)
            var got:=score(d,mid)
            var miss:=absf(got[0]-want)+(1. if got[1]<5 else 0.)
            if miss<best[0]:best=[miss,mid,got]
            if got[0]>want and got[1]>=5:lo=mid
            else:hi=mid
        print("    %d:%.2f, ## %s stars %.2f, %d of 8 beginners home"%[job.key,best[1],job.twist,best[2][0],best[2][1]])
    quit()
