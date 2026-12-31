## Run without a renderer. The same impact should read the same on a slow
## laptop, a 60 Hz phone and a high refresh display.
extends SceneTree
const Rig:=preload("res://play/rig.gd")
const Actor:=preload("res://play/actor.gd")
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
var errors:=0
var checks:=0

func _init() -> void:
    call_deferred("run")

func expect(ok:bool,detail:String) -> void:
    checks+=1
    if not ok:
        errors+=1
        push_error(detail)

func landing(fps:int) -> void:
    var rig:=Rig.new()
    rig.cue("boost")
    rig.cue("land")
    var low:=0.
    var dips:=0
    for i in fps:
        var last:=rig.flex
        rig.animate(1./fps,1.)
        if last>=-.012 and rig.flex<-.012:dips+=1
        low=minf(low,rig.flex)
    var at:=" at %d Hz"%fps
    expect(dips==1 and low<-.062 and low>-.069,"Landing compression %.3f"%low+at)
    expect(absf(rig.flex)<.003 and absf(rig.buck)<.007,"Damped suspension"+at)
    expect(absf(rig.scared-.999)<.001,"Reaction keeps up with simulation"+at)
    rig.free()

func acting() -> void:
    var rig:=Rig.new()
    root.add_child(rig)
    var depot:=Depot.new(Assets.new())
    if not rig.build(depot,Depot.Factory.duplicate(),210,true):
        expect(false,"Failed to mount cake")
        rig.free()
        return
    var pilot:=rig.courier.actor as Actor
    var bride:=rig.toppers[1] as Actor
    var groom:=rig.toppers[0] as Actor
    rig.roll(.0,.42,.0)
    # Let the wheel stay still while presentation continues between ticks.
    rig.cue("horn")
    for frame in 29:rig.animate(1./60.,0.)
    expect(pilot.mood=="Cheer","Wave for the crowd")
    expect(bride.player.current_animation=="cheer" and groom.player.current_animation=="clap","A pair of different reactions")
    for frame in 61:rig.animate(1./60.,0.)
    var right:Vector3=pilot.reaches._R[0]
    var left:Vector3=pilot.reaches._L[0]
    rig.courier.steer(.42)
    expect(right.is_equal_approx(pilot.reaches._R[0]) and left.is_equal_approx(pilot.reaches._L[0]),"Both hands return to the wheel")
    rig.cue("lose")
    for frame in 90:rig.animate(1./60.,.9)
    expect(bride.player.current_animation=="cling" and groom.player.current_animation=="worry","Fight the wobble")
    expect(rig._act.is_empty(),"One lost layer must not lock the driver in a panic")
    for frame in 60:rig.animate(1./60.,.32)
    expect(bride.player.current_animation=="cling","No flicker at the edge of danger")
    for frame in 60:rig.animate(1./60.,0.)
    expect(bride.player.current_animation=="idle","Stand down")
    rig.unbind()
    rig.animate(.08,0.)
    expect(bride.player.current_animation=="cheer","Wedding celebration")
    for frame in 240:rig.animate(1./60.,0.)
    expect(bride.player.current_animation=="sway" and groom.player.current_animation=="sway","Dance at the reception")
    expect(groom.turn.x>0. and bride.turn.x<0.,"Look at each other")
    rig.free()

func expression() -> void:
    var resident:=Actor.make("courier",3)
    root.add_child(resident)
    for mood in ["Grin","Smile","Worry","Gasp","Cheer","Basis"]:
        resident.mood=mood
        var valid:=true
        for i in 50:
            resident.advance(.02)
            var total:=0.
            for k in resident.face.get_blend_shape_count():total+=resident.face.get_blend_shape_value(k)
            if not is_finite(total) or total<0. or total>1.001:valid=false
        expect(valid,"Face weights stay normalized during "+mood)
    resident.free()

func run() -> void:
    for fps in [10,15,20,30,60,90,120,240]:landing(fps)
    acting()
    expression()
    print("Animation: ",checks," checks, ",errors," issues.")
    quit(int(errors>0))
