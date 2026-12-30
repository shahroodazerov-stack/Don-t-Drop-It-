## Every tippable load must warn, be catchable and fall if ignored. Drawing between
## ticks must never change the delivery.
## godot --headless --path game -s res://tests/feel.gd
extends SceneTree
const Balance:=preload("res://play/balance.gd")
const TUNE:={"balance":1.,"cushion":1.,"damping":1.,"rewind":1.,"quiet":1.,"cold":1.}
const DT:=1./60.
var bad:=0

func load_of(kind:String) -> Balance:
    var l:=Balance.new({"kind":kind,"cargo":210,"rank":1},TUNE,60.,1)
    l.sway=Vector2(.95,0.)
    return l

func expect(ok:bool,text:String) -> void:
    if ok:return
    bad+=1
    print("ISSUE ",text)

func _init() -> void:
    for kind:String in Balance.FEEL:
        var ignored:=load_of(kind)
        var fall:=0
        while not ignored.lost and fall<600:
            fall+=1
            ignored.update(DT,4.,0.,0.,9.,"gravel",false,0.,0.,0.)
        expect(ignored.lost,kind+" never falls")
        expect(fall>24,kind+" falls in %d ticks, too fast to answer"%fall)
        var caught:=load_of(kind)
        for i in 240:
            # A fifth of a second to notice, then steer under it until it is level.
            var steer:=0. if i<12 or caught.sway.x<.3 else -11.
            caught.update(DT,steer,0.,0.,9.,"gravel",false,0.,0.,0.)
        expect(not caught.lost and caught.saves==1,kind+" cannot be caught")
        var bumped:=load_of(kind)
        bumped.sway=Vector2.ZERO
        var top:=0.
        for i in 240:
            bumped.thump=.26 if i==5 else 0.
            bumped.update(DT,0.,0.,0.,9.,"gravel",false,0.,0.,0.)
            top=maxf(top,bumped.hop)
        expect(top>.01 and top<.12 and bumped.hop==0. and absf(bumped.squash)<.002,kind+" does not settle after a hop")
        expect(bumped.health==1. and bumped.sway.length()<.01,kind+" hurt by a dip in the road")
        print("%s falls in %.2f s, hops %.0f mm"%[kind,fall*DT,top*1000.])
    quit(bad)
