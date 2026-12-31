## Damped motion of clay, suspension and camera. The two components are
## displacement from rest and velocity. Integrate the entire frame, including
## frames longer than the oscillation's first peak.
extends RefCounted

## Exact step for x'' + drag*x' + stiffness*x = 0 (underdamped).
static func response(dt:float,stiffness:float,drag:float) -> Transform2D:
    var decay:=drag*.5
    var rate:=sqrt(stiffness-decay*decay)
    var fade:=exp(-decay*dt)
    var c:=cos(rate*dt)*fade
    var s:=sin(rate*dt)*fade/rate
    return Transform2D(Vector2(c+decay*s,-stiffness*s),Vector2(s,c-decay*s),Vector2.ZERO)
