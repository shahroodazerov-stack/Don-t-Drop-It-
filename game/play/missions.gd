## Three small goals at a time, counted across every trip, failed ones too. Clear all
## three and the courier goes up a rank, and every tip from then on is worth more.
extends RefCounted
## What is counted, how it reads, how many at rank 0 and how many more each rank.
const POOL := [
    ["coins","Collect %d coins",80,40], ["saves","Save a falling load %d times",2,1], ["home","Finish %d jobs",2,1],
    ["boosts","Light the boost %d times",2,1], ["lines","Take %d full lines of coins",6,3], ["tip","Earn a tip of %d in one go",350,50],
    ["air","Catch big air %d times",3,2], ["perfect","Finish %d jobs with three stars",1,1], ["slides","Hold %d long slides",3,2],
    ["shaves","Have %d close shaves",3,2], ["stamps","Collect %d stamps",15,6], ["ramps","Bounce on %d trampolines",3,2]]
## Which trick counts for which goal.
const TRICKS := {"Nice save":"saves","Full line":"lines","Big air":"air","Nice slide":"slides","Long slide":"slides","Miracle save":"saves","Close shave":"shaves","Stamp":"stamps"}
const LONGEST := 12 ## targets stop growing here
const FEE := 60
var rank := 0
var got: Array[int] = [0,0,0]

## The three of this rank: [key, words, target].
func current() -> Array:
    var out := []
    for i in 3:
        var row: Array = POOL[(rank*3+i)%POOL.size()]
        var target := int(row[2])+int(row[3])*mini(rank,LONGEST)
        out.append([row[0],str(row[1])%target,target])
    return out

func done(i: int) -> bool:
    return got[i]>=int(current()[i][2])

func multiplier() -> float:
    return 1.+.1*mini(rank,20)

## Adds to whatever is being counted. Returns the words of a goal this just finished.
func count(key: String, amount := 1) -> String:
    var goals := current()
    for i in 3:
        if goals[i][0]!=key or done(i): continue
        got[i] = maxi(got[i],amount) if key=="tip" else got[i]+amount
        got[i] = mini(got[i],goals[i][2])
        if done(i): return goals[i][1]
    return ""

func cleared() -> bool:
    return done(0) and done(1) and done(2)

## Coins for going up a rank.
func promote() -> int:
    rank += 1
    got = [0,0,0]
    return 150+50*mini(rank,10)

func restore(saved) -> void:
    rank = 0
    got = [0,0,0]
    if not (saved is Dictionary and saved.get("rank") is int and saved.get("got") is Array and saved.got.size()==3): return
    rank = maxi(0,saved.rank)
    for i in 3:
        if saved.got[i] is int: got[i] = clampi(saved.got[i],0,int(current()[i][2]))

func saved() -> Dictionary:
    return {"rank":rank,"got":got.duplicate()}
