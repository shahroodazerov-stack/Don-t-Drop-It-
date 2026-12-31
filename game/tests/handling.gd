## Single-tick contracts that a successful drive alone cannot prove.
## godot --headless --path game -s res://tests/handling.gd
extends "res://tests/handmade.gd"
var issues:=0
var checks:=0

func expect(ok:bool,why:String) -> void:
    checks+=1
    if not ok:
        push_error(why)
        issues+=1

func retired() -> WeakRef:
    var d:=make(board.orders[0])
    d.tick(DT,1.,.0,.0)
    return weakref(d.route)

func reset() -> void:
    var d:=make(board.orders[0])
    for i in 118:
        d.tick(DT,1.,0.,0.)
        d.requests.clear()
    d.tick(DT,0.,1.,1.,true)
    d.twist.pay(8.,"Test")
    d.twist.drop()
    d.again()
    expect(not d.braking and not d.sliding and not d.brake_hold and not d.input_axis,"no pedal or wheel carried into a retry")
    expect(not d.twist.pressed and not d.twist.at_stake,"fresh booster and risk on a retry")
    expect(d.load_state.tilt_peak==0. and d.load_state.saves==0,"a fresh load")
    var first:=make(board.orders[0])
    for i in 180:
        var steer:=.6 if i>100 else .0
        for run:Drive in [d,first]:
            run.requests.clear()
            run.tick(DT,1.,0.,steer)
    expect(d.frame.is_equal_approx(first.frame),"a retry follows the same line")
    expect(d.load_state.sway.is_equal_approx(first.load_state.sway),"a retry balances the same way")

## Approach the first right bend from just left of the centre line.
func bend() -> Drive:
    var d:=make(board.orders[0])
    d.s=d.route.start+28.
    d.v=11.5
    d.x=-.55
    d._pose(DT,true)
    return d

func steer(d:Drive,ticks:int,foot:=.0,axis:=1.) -> void:
    for n in ticks:
        d.requests.clear()
        d.tick(DT,.0,foot,axis)

func slides() -> void:
    var fast:=bend()
    fast.drift=.35
    for n in 90:fast.twist._tricks(DT)
    fast.drift=.0
    fast.twist._tricks(DT)
    expect(not fast.twist.kick and not fast.twist.chain,"automatic tail swing cannot earn a slide")
    fast.steering_assist=Drive.TRAINING
    fast.v=16.
    for n in 4:
        fast.requests.clear()
        fast.tick(DT,1.,.0,1.)
    expect(fast.braking and not fast.sliding and not fast.brake_hold,"a speed assist cannot arm a slide")

    var stop:=bend()
    steer(stop,22,1.)
    expect(stop.v<9.5 and not stop.sliding,"holding the brake gives full stopping power in a turn")
    steer(stop,1)
    expect(not stop.sliding,"releasing after a long press is safe")

    var d:=bend()
    steer(d,6,1.)
    steer(d,75)
    expect(d.sliding and d.twist.slide>d.twist.LONG,"a long slide fits the first bend at full lock")
    steer(d,1,.0,.0)
    expect(d.twist.kick>.5 and not d.sliding,"straightening up releases the long kick immediately")
    var speed:=d.v
    steer(d,6,.0,.0)
    expect(d.v>speed and d.twist.left==3,"the kick accelerates the truck with the load intact")

    # Ride the assisted opening at full throttle. Its speed limiter can be
    # applying brake when the driver countersteers. The kick is still theirs.
    var guided:=make(board.orders[0])
    guided.induction=true
    for n in 230:
        var brake:=n>=177 and n<183
        var steer_axis:=0. if n<177 else (1. if n<229 else -1.)
        guided.requests.clear()
        guided.tick(DT,0. if brake else 1.,1. if brake else .0,steer_axis)
    expect(guided.twist.kick>0. and guided.twist.kick<=.3,"countersteering releases a short kick even with speed assist")
    guided.twist.drop()
    expect(not guided.twist.kick,"a drop costs the rest of the kick")

    var crash:=bend()
    steer(crash,6,1.)
    steer(crash,44)
    expect(crash.twist.slide>crash.twist.SHORT,"a short tap starts a slide")
    crash.twist._bust()
    steer(crash,1,.0,.0)
    expect(not crash.twist.kick and not crash.twist.slide,"a crash cancels a wound-up slide")

func rules() -> void:
    var chase:=make(board.orders[3])
    chase.twist.horn()
    expect(chase.twist.honk_wait==0.,"honking on the driveway cannot waste the first defence")
    chase.twist.goose=chase.s-8.
    chase.twist.horn()
    expect(chase.twist.fright>0. and chase.twist.honk_wait>0.,"a successful scare starts the cooldown")
    var parked:=make(board.orders[5])
    var runaway:=make(board.orders[5])
    for i in 90:
        parked.tick(DT,1.,1.,0.,false,false,true)
        runaway.tick(DT,1.,.0,.0)
    expect(parked.v==runaway.v and parked.v>3.,"neither brake works on a runaway delivery")
    var final:=make(board.orders[0])
    var t:=final.twist
    for n in t.CHAIN:t.pay(1.,"Test")
    t.button(true)
    var gate:={"s":final.s+25.,"passed":false,"value":0.}
    final.world.gates.append(gate)
    t._boost(DT)
    expect(t.wanted and not t.boost,"the boost waits for a closed gate")
    gate.passed=true
    final.s=final.route.finish-10.
    t._boost(DT)
    expect(t.boost>0. and not t.wanted,"the boost can save the last few metres")

func _init() -> void:
    expect(retired().get_ref()==null,"leaving a delivery must release its route")
    reset()
    slides()
    rules()
    print("Handling ",checks," checks, ",issues," failures.")
    quit(1 if issues else 0)
