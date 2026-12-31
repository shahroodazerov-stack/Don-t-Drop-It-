## Picks how many pixels the 3D picture gets. The interface always stays sharp.
## A computer that keeps up never notices. One that does not gets a slightly
## softer picture instead of a slower one, and only when that really helps.
extends RefCounted
const MOST := [1.3e6,2.6e6,INF] ## pixels for each detail setting. Dense screens need no more.
const LEAST := .61
const WINDOW := 1. ## seconds of driving behind each decision
const SLOW := 1./52.
var room := 1. ## the part of the allowed size in use
var spent := 0.
var frames := 0
var before := INF ## seconds a frame took before the last step down
var settled := false

func start(view: Viewport, quality: int) -> void:
    spent=0.
    frames=0
    before=INF
    settled=false
    apply(view,quality)

func apply(view: Viewport, quality: int) -> void:
    var size := Vector2(view.get_window().size) if view.get_window() else Vector2(1280.,800.)
    var limit := minf(1.,sqrt(MOST[quality]/maxf(1.,size.x*size.y)))
    view.scaling_3d_scale=limit*room

## Feed every driven frame. Returns true after changing the size.
func watch(dt: float) -> bool:
    if settled or dt>.25: return false # a hidden tab or a download says nothing about drawing
    spent+=dt
    frames+=1
    if spent<WINDOW: return false
    var each := spent/frames
    spent=0.
    frames=0
    if each>before*.94:
        # Fewer pixels did not help, so the wait is elsewhere. Give them back.
        room=minf(1.,room+.13)
        settled=true
        return true
    if each<=SLOW or room<LEAST+.01: return false
    before=each
    room=maxf(LEAST,room-.13)
    return true
