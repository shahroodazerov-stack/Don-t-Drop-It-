## Somebody waits at every ordinary stop, and the courier walks the load
## across. Positions are absolute functions of the load, so skipping and
## stepping agree. Units are metres in the stop's space, as in porter.gd.
extends RefCounted
const Actor:=preload("res://play/actor.gd")
const Porter:=preload("res://play/porter.gd")
const Crowd:=preload("res://play/crowd.gd")
const ROOM:=1.25 ## deck kept free at each end for one person
var hero:Node3D
var host:Node3D
var side:=1.
var deck:=Vector3.ZERO ## centre of the deck, at standing height
var span:=Vector3.ZERO
var kerb:=0. ## how far from the road's middle the truck reaches
var tail:=0. ## a loading machine does the lifting, the courier guides it in past here
var arm:=0. ## from the middle of the load to its forward face
var light:=true ## one person could plausibly carry this
var launch:=false

func _init(stop:Node3D,key:int,customer:=true,zone:=0,recipient:=0,inbound:=false) -> void:
    hero=Actor.make("courier",3)
    stop.add_child(hero)
    hero.on_foot()
    if not customer:return
    var local:Array=Crowd.LOCALS[clampi(zone,0,6)]
    var name0:String=["gran",str(local[key%local.size()]),"guest",str(local[(key+3)%local.size()])][key%4]
    # At the pad, an engineer takes the stage. The pilot is already
    # standing at the launch console in the same shot.
    launch=inbound and key==55
    var name_on_ticket:=Actor.resident(recipient)
    if inbound:name0="1105" if launch else name_on_ticket
    elif name0==name_on_ticket:name0="guest"
    host=Actor.make(name0,key%17+7)
    stop.add_child(host)
    host.on_foot()

func _ground(x:float) -> float:
    return deck.y*smoothstep(deck.x*side+span.x*.5+.45,deck.x*side+span.x*.5+.05,x*side)

## Beside the tailgate until the load comes past, then a steadying hand on it.
func _guide(load:Vector3,height:float,q:float) -> void:
    var near:=smoothstep(tail-1.1,tail-.2,load.z)*(1.-smoothstep(.0,.06,.06-q))
    hero.position=Vector3(side*(maxf(kerb,arm)+.42),0.,clampf(load.z,tail-.35,tail+.75))
    hero.rotation.y=-side*PI*.5+side*.5*(1.-near)
    hero.play("worry" if near>.1 and q>.0 else "idle",.25)
    hero.mood="Worry" if near>.1 and q>.0 else "Happy"
    var palm:=hero.transform.affine_inverse()*Vector3(side*arm,clampf(load.y+height*.4,.9,1.6),hero.position.z)
    for tag in ["_L","_R"]:
        hero.reach(tag,palm+Vector3(.2 if tag=="_R" else -.2,0.,0.),near)

## load is the middle of the load's underside, q runs from truck to deck.
func pose(load:Vector3,height:float,q:float,till:float,joy:int) -> void:
    if not host:
        _guide(load,height,q)
        return
    var front:=Vector3(deck.x+side*span.x*.22,deck.y,deck.z+span.z*.5-ROOM*.45)
    var x:=clampf(load.x*side,front.x*side,-kerb-.35)*side
    var at:=Vector3(x,_ground(x),front.z)
    hero.position=at
    var near:=load-at
    hero.rotation.y=lerp_angle(atan2(near.x,near.z),atan2(side*.72,-.72),smoothstep(.2,.9,till))
    var held:=smoothstep(.3,.42,q)*(1.-smoothstep(.93,.99,q)) if light else 0.
    if q>=1. and till>.25:
        Porter.party(hero,till-.25,joy)
    elif q<.3 or q>.97:
        hero.play("idle",.2)
        hero.mood="Happy"
    else:
        hero.play("carry" if light else "worry",.2)
        hero.mood="Grit" if light else "Worry"
    var palm:=hero.transform.affine_inverse()*Vector3(at.x,load.y+height*.25,load.z+arm)
    for tag in ["_L","_R"]:
        hero.reach(tag,palm+Vector3(.3 if tag=="_R" else -.3,0.,0.),held)
    var back:=Vector3(deck.x-side*span.x*.22,deck.y,deck.z-span.z*.5+ROOM*.45)
    host.position=back
    var toward:=load-back
    host.rotation.y=lerp_angle(atan2(toward.x,toward.z),atan2(side,-1.),smoothstep(.0,.48,till))
    if till>.12:
        host.play(["clap","cheer","flag"][joy-1] if till<4. else ("clap" if joy>2 and till<7. else "sway"),.2)
        host.mood="Cheer" if till<4. else "Happy"
    elif q>.2 and q<.97:
        host.play("worry",.25)
        host.mood="Wide"
    else:
        host.play("idle",.25)
        host.mood="Happy"

## The courier is behind the wheel now. Whoever sent the load waves it off.
func leave() -> void:
    hero.hide()
    if host:
        host.play("flag",.3)
        host.mood="Happy"

func advance(dt:float) -> void:
    hero.advance(dt)
    if host:host.advance(dt)

## The space the photograph has to keep in view.
func box() -> AABB:
    var size:=Vector3(span.x*.6,1.95,span.z-.2)
    return AABB(deck-Vector3(size.x*.5,0.,size.z*.5),size)
