## Replay saved sector times without serialising the player's steering or
## spawning another 3D truck. No save I/O.
extends SceneTree
const Journey:=preload("res://play/journey.gd")
var failures:=0

func check(times:PackedFloat32Array,seconds_elapsed:float,want:float) -> void:
    var result:=Journey.pace_at(times,seconds_elapsed,8.)
    if not is_equal_approx(result,want):
        failures+=1
        push_error("At %.6f s expected %.3f, got %.3f"%[seconds_elapsed,want,result])

func _init() -> void:
    var track:=PackedFloat32Array([0.,1.,3.,7.])
    check(PackedFloat32Array(),0.,-1.)
    check(track,-1.,0.)
    check(track,.5,1.5/8.)
    check(track,1.,3./8.)
    check(track,2.,4.5/8.)
    # Two metres remain in this final sector.
    check(track,5.,7./8.)
    check(track,6.999999999,1.)
    check(track,7.,1.)
    check(track,10.,1.)
    check(PackedFloat32Array([0.,1.,1.,7.]),1.,6./8.)
    print("Rival pace: ",failures," issues.")
    quit(1 if failures else 0)
