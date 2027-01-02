## Three small goals at a time, counted across every trip, failed ones too. Clear all
## three and the courier goes up a rank, and every tip from then on is worth more.
extends RefCounted
## Keep an in-progress card printed by an earlier build until it's paid.
const POOL := [
    ["coins","Collect %d coins",80,40], ["saves","Save a falling load %d times",2,1], ["home","Finish %d jobs",2,1],
    ["boosts","Light the boost %d times",2,1], ["lines","Take %d full lines of coins",6,3], ["tip","Earn a tip of %d in one go",350,50],
    ["air","Catch big air %d times",3,2], ["perfect","Finish %d jobs with three stars",1,1], ["slides","Finish %d slides",3,2],
    ["shaves","Have %d close shaves",3,2], ["stamps","Collect %d stamps",15,6], ["ramps","Bounce on %d trampolines",3,2]]
# Each page offers one specific drive and two ways to earn the rest of
# the promotion. At most one row on the page keeps distinct stamps.
const PAGES := [
    [["coins","Collect %d coins",80],["parcels","Make %d pickups or throws",2],["home","Finish %d jobs",2]],
    [["combo","Link %d tricks",5],["loads","Carry %d different loads",3],["band","Hit %d band cues",3]],
    [["hop","Clear %d hurdles",3],["lines","Take %d full lines of coins",5],["districts","Finish in %d districts",2]],
    [["boosts","Light the boost %d times",4],["dynamo","Light %d strings of bulbs",3],["variety","Finish %d kinds of job",3]],
    [["perfect","Get %d three-star results",2],["span","Clear %d toll gates",5],["coins","Collect %d coins",160]],
    [["watch","Pass %d lookouts unseen",3],["loads","Carry %d different loads",4],["tip","Earn a tip of %d in one go",400]],
    [["combo","Link %d tricks",7],["round","Fill %d roadside baskets",4],["districts","Finish in %d districts",3]],
    [["variety","Finish %d kinds of job",4],["local","Make %d roadside pickups",4],["boosts","Light the boost %d times",6]]
]
const STOPS:={"local":["local","parcels"],"round":["round","parcels"],"hop":["hop"],"span":["span"],
        "lookout":["watch"],"dynamo":["dynamo"],"band":["band"]}
const STAMPS:={"loads":"cargo","variety":"twist","districts":"zone"}
## Which trick counts for which goal.
const TRICKS := {"Nice save":"saves","Full line":"lines","Big air":"air","Nice slide":"slides","Long slide":"slides","Miracle save":"saves","Close shave":"shaves","Stamp":"stamps"}
const LONGEST := 12 ## targets stop growing here
const FEE := 60
var old_card:=false
var marks:Array[String]=[]
var rank := 0
var got: Array[int] = [0,0,0]

## The three of this rank: [key, words, target].
func current() -> Array:
    var out := []
    for i in 3:
        var row:Array=PAGES[rank%PAGES.size()][i]
        if old_card:row=POOL[(rank*3+i)%POOL.size()]
        var target:=int(row[2])
        if old_card:target+=int(row[3])*mini(rank,LONGEST)
        out.append([row[0],str(row[1])%target,target])
    return out

func stamp_for(key:String,job:Dictionary)->String:
    if key not in STAMPS:return ""
    return str(job.get(STAMPS[key],""))

## A repeated order never takes the place of another district or cargo.
func postmark(job:Dictionary)->String:
    for goal in current():
        var tag:=stamp_for(goal[0],job)
        if tag and tag not in marks and marks.size()<goal[2]:
            marks.append(tag)
            return goal[0]
    return ""

func done(i: int) -> bool:
    return got[i]>=int(current()[i][2])

func multiplier() -> float:
    return 1.+.1*mini(rank,20)

## Adds to whatever is being counted. Returns the words of a goal this just finished.
func count(key: String, amount := 1) -> String:
    if not key:return ""
    var goals:=current()
    for i in 3:
        if goals[i][0]!=key or got[i]>=goals[i][2]:continue
        got[i] = maxi(got[i],amount) if key in ["tip","combo"] else got[i]+amount
        got[i] = mini(got[i],goals[i][2])
        if done(i): return goals[i][1]
    return ""

func cleared() -> bool:
    return done(0) and done(1) and done(2)

func promotion_pay()->int:
    return 150+50*mini(rank+1,10)

## Coins for going up a rank.
func promote() -> int:
    var reward:=promotion_pay()
    rank += 1
    marks.clear()
    old_card=false
    got = [0,0,0]
    return reward

func restore(saved) -> void:
    rank = 0
    marks.clear()
    old_card=false
    got = [0,0,0]
    if not (saved is Dictionary and saved.get("rank") is int and saved.get("got") is Array and saved.got.size()==3): return
    rank = maxi(0,saved.rank)
    old_card=saved.get("edition",1)!=2
    if not old_card and saved.get("marks") is Array:
        for value in saved.marks:
            if value is String and value and value not in marks:marks.append(value)
            if marks.size()==4:break
    for i in 3:
        if saved.got[i] is int: got[i] = clampi(saved.got[i],0,int(current()[i][2]))

func saved() -> Dictionary:
    return {"rank":rank,"got":got.duplicate(),"edition":1 if old_card else 2,"marks":marks.duplicate()}
