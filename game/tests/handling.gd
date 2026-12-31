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
    expect(not d.braking and not d.sliding and not d.input_axis,"no pedal or wheel carried into a retry")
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

func _init() -> void:
    expect(retired().get_ref()==null,"leaving a delivery must release its route")
    reset()
    print("Handling ",checks," checks, ",issues," failures.")
    quit(1 if issues else 0)
