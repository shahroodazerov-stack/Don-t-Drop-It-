## Handmade jobs must be won by driving. Holding full gas never earns three stars,
## a careless first try usually gets something home, and practice pays.
## godot --headless --path game -s res://tests/handmade.gd [-- 0,3000 | career | freight]
extends SceneTree
const Board:=preload("res://play/dispatch.gd")
const Library:=preload("res://inspection/library.gd")
const Depot:=preload("res://play/depot.gd")
const Course:=preload("res://play/course.gd")
const Drive:=preload("res://play/drive.gd")
const Player:=preload("res://tests/player.gd")
const DT:=1./60.
var db:=Library.new()
var depot:=Depot.new(db)
var board:=Board.new(db,depot)

const LEAD_FOOT:=[4,15,27,36,43,48,55]

func trip(d:Drive,style:String,seed0:=0) -> int:
    var hand:=Player.new(style,seed0+7)
    while d.state==Drive.RUNNING and d.time<150.:
        hand.read(d,DT)
        d.tick(DT,hand.gas,hand.brake,hand.steer,hand.fire,hand.horn)
        d.requests.clear()
    return d.twist.left if d.state==Drive.ARRIVED else 0

func make(job:Dictionary) -> Drive:
    var spec:=depot.resolve(job,Depot.Factory)
    return Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC,null)

func _init() -> void:
    var bad:=0
    var only:=OS.get_cmdline_user_args()
    var jobs:Array=[board.orders[0]]+board.specials
    if only and only[0]=="career":jobs=board.orders
    elif only and only[0]=="freight":jobs=board.extra
    elif only:jobs=board.all.values().filter(func(j:Dictionary)->bool:return str(j.key) in only[0].split(","))
    for job:Dictionary in jobs:
        var d:=make(job)
        var flat:=trip(d,"gas")
        var row:={}
        for style in ["casual","sharp"]:
            var got:=[]
            var seconds:=0.
            var tip:=0.
            var boosts:=0
            var taken:=0
            for k in 12:
                # Every go after the first uses the instant retry.
                d.again()
                if d.s!=d.route.start or d.time!=0. or d.twist.left!=3 or d.picked!=0 or d.twist.boost>0. or d.twist.coins.any(func(c:Dictionary)->bool:return c.hit):
                    bad+=1
                    print("BAD retry leaves something behind")
                got.append(trip(d,style,k))
                seconds+=d.time/12.
                tip+=d.twist.tip/12.
                boosts+=d.twist.boosts
                taken+=d.twist.coins.filter(func(c:Dictionary)->bool:return c.hit).size()
            row[style]=got
            print("%d %s %s %s  %.0f s  tip %.0f  boosts %.1f  coins %.0f of %d  jumps %d"%[job.key,job.twist,style,got,seconds,tip,boosts/12.,taken/12.,d.twist.coins.size(),d.twist.pads.size()])
        var home:=(row.casual as Array).filter(func(n:int)->bool:return n>0).size()
        # A few short or straight roads let a lead foot through. The first job and the specials never may.
        var ok:bool=(flat<3 or job.key in LEAD_FOOT) and home>=4 and (d.route.wide or row.casual.count(3)<=9 and row.sharp.count(3)>=3) and d.route.distance>200.
        bad+=int(not ok)
        print("%s job %d %s | full gas %d | casual home %d/12, perfect %d | sharp perfect %d/12 | %.0f m"%[
            "OK" if ok else "BAD",job.key,job.twist,flat,home,row.casual.count(3),row.sharp.count(3),d.route.distance])
    quit(bad)
