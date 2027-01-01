## The 3D picture trades pixels for frame time. Text and touch targets stay native.
extends RefCounted
const MOST := [1.3e6,2.6e6,INF] ## Pixel budget at each detail setting.
const LEAST := .61
const STEP := .13
const WINDOW := 1.
const SLOW := 1./52.
const FAST := 1./57.
const REST := 3 ## Fast windows before trying a sharper picture.
var room := 1.
var spent := 0.
var frames := 0
var worst := 0.
var before := INF
var settled := false
var ceiling := INF
var fast := 0
var retry := 0
var restoring := false
var previous := 1.
var quality := -1

func start(view: Viewport, detail: int, photo:=false) -> void:
    room=1.
    spent=0.
    frames=0
    worst=0.
    before=INF
    settled=false
    ceiling=INF
    fast=0
    retry=0
    restoring=false
    previous=1.
    quality=detail
    apply(view,detail,photo)

func apply(view: Viewport, detail: int, photo:=false) -> void:
    if detail!=quality:
        start(view,detail,photo)
        return
    var size := Vector2(view.get_window().size) if view.get_window() else Vector2(1280.,800.)
    var limit := minf(1.,sqrt(MOST[detail]/maxf(1.,size.x*size.y)))
    view.scaling_3d_scale=limit if photo else limit*room

## Ignore a hidden tab and the worst single stall of each sample. A shader
## compiling once, or a pause on resume, shouldn't resize the whole viewport.
func watch(dt: float) -> bool:
    if dt<=0. or dt>.25: return false
    spent+=dt
    frames+=1
    worst=maxf(worst,dt)
    if spent<WINDOW: return false
    var each := (spent-worst)/(frames-1)
    spent=0.
    worst=0.
    frames=0
    if restoring:
        restoring=false
        if each>SLOW:
            # Roll back a costly upgrade. Don't pump the scale every few seconds.
            room=previous
            retry=18
            fast=0
            return true
    if before<INF:
        if each>before*.94 and each>SLOW:
            # Fewer pixels couldn't help a capped or CPU-bound display.
            room=previous
            settled=true
            ceiling=each*1.18
            before=INF
            return true
        before=INF
    retry=maxi(0,retry-1)
    fast=fast+1 if each<FAST else 0
    if fast>=REST:
        settled=false
        if room<1. and retry==0:
            previous=room
            room=minf(1.,room+STEP)
            restoring=true
            fast=0
            return true
    # A hard slowdown can straddle two samples and make a useful
    # reduction look like a loss. Recheck it once back at the old size.
    if settled and each>ceiling:settled=false
    if settled or each<=SLOW or room<LEAST+.01: return false
    before=each
    previous=room
    room=maxf(LEAST,room-STEP)
    return true
