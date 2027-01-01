## Replay measured frame costs without depending on the machine running the test.
extends SceneTree
const Sharpness := preload("res://play/sharpness.gd")
var checks:=0
var failed:=0

func check(ok:bool,why:String) -> void:
    checks+=1
    if not ok:
        push_error(why)
        failed+=1

func sample(s:Sharpness,cost:Callable,count:=1500) -> int:
    var changes:=0
    for i in count:
        if s.watch(cost.call(s.room)):changes+=1
    return changes

func _initialize() -> void:
    var fast:=func(_room:float)->float:return 1./60.
    var pixels:=func(room:float)->float:return maxf(1./60.,.028*room*room)
    var weak:=func(room:float)->float:return .09*room*room
    var capped:=func(_room:float)->float:return 1./30.
    var s:=Sharpness.new()
    check(sample(s,fast)==0 and s.room==1.,"Full speed should keep all pixels")
    for i in 7:
        check(not s.watch(.24) and not s.watch(.6) and sample(s,fast,55)==0,"Isolated hitch softened the picture")
    var changes:=sample(s,pixels)
    check(s.room<1. and s.room>.7,"Pixel cost should settle between .7 and 1")
    check(changes<=6,"An attempted upgrade repeated too often")
    sample(s,weak)
    check(is_equal_approx(s.room,Sharpness.LEAST),"Pixel cost should stop at its lower bound")
    sample(s,fast,720)
    check(is_equal_approx(s.room,1.),"An easier stretch should regain sharpness")
    check(sample(s,capped)==2 and s.room==1. and s.settled,"A frame cap should restore quality after one trial")
    sample(s,fast,360)
    sample(s,weak,300)
    check(is_equal_approx(s.room,Sharpness.LEAST),"A frame cap permanently disabled adaptation")
    s.apply(root,1)
    sample(s,weak)
    s.apply(root,1,true)
    check(is_equal_approx(root.scaling_3d_scale,1.),"Photo inherited an expensive section's soft focus")
    s.apply(root,1)
    check(is_equal_approx(root.scaling_3d_scale,Sharpness.LEAST),"Photo lost the road's scale")
    s.apply(root,2)
    check(s.room==1. and root.scaling_3d_scale==1., "Detail change kept the old scale")
    sample(s,weak)
    s.start(root,2)
    check(s.room==1. and s.frames==0 and s.fast==0 and not s.settled, "Next road carried old samples")
    print("Sharpness ",checks-failed,"/",checks)
    quit(0 if failed==0 else 1)
