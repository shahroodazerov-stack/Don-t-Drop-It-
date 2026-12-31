## A fast computer keeps every pixel, a slow one trades some, and a computer
## that is slow for another reason gets them back.
extends SceneTree
const Sharpness := preload("res://play/sharpness.gd")

func drive(cost: Callable) -> Sharpness:
    var s := Sharpness.new()
    for i in 1500: s.watch(cost.call(s.room))
    return s

func _initialize() -> void:
    var fast := drive(func(_room: float) -> float: return 1./60.)
    var pixels := drive(func(room: float) -> float: return maxf(1./60.,.028*room*room))
    var weak := drive(func(room: float) -> float: return .09*room*room)
    var elsewhere := drive(func(_room: float) -> float: return 1./30.)
    var ok: bool = fast.room==1. and pixels.room<1. and pixels.room>.7 and is_equal_approx(weak.room,Sharpness.LEAST) and elsewhere.room==1. and elsewhere.settled
    print("Sharpness ",[fast.room,pixels.room,weak.room,elsewhere.room]," ","passed" if ok else "FAILED")
    quit(0 if ok else 1)
