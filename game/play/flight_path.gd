## A bird follows an ellipse. The model's +Z points along the tangent
## and its wings bank inward in proportion to the acceleration.
extends RefCounted
const Animals:=preload("res://inspection/animals.gd")
const Motion:=preload("res://inspection/motion.gd")
# Pigeon, gull, owl, parrot and bat.
const SPEED:=[.52,.39,.34,.48,.78]
const FLUTTER:=[1.49,.91,1.03,1.42,.51]
var bird:Node3D
var species:int
var center:Vector3
var across:Vector3
var along:Vector3
var angle:float
var phase:float
var rate:float
var height:float
var start:=Vector3.INF
var takeoff:=-1.

func _init(model:Node3D,id:int,at:Vector3,road:Basis,group:int,index:int,rng:RandomNumberGenerator) -> void:
    bird=model
    species=id-1060
    center=at
    across=road.x*(9. if species==4 else 14.)
    along=road.z*(6. if species==4 else 11.)
    phase=rng.randf()*TAU
    rate=rng.randf_range(2.13,3.63)*float(FLUTTER[species])
    height=rng.randf_range(5.38,8.66)
    angle=group*2.7+index*.23
    bird.position=center+across*sin(angle)+along*cos(angle)+Vector3.UP*height

# The first pair sit on adjacent posts until the truck approaches.
func perch(post:Vector3,rail:Basis,departure:Vector3,index:int) -> void:
    start=departure
    across=rail*Vector3(-10.2-index*1.8,.0,-12.3)
    along=rail.z*11.1
    center=post-along
    angle=.0
    height=8.6+index*.8
    bird.transform=Transform3D(Basis.looking_at(across,Vector3.UP,true),post)

# Ease the last wingbeat into a glide, then accelerate into the next stroke.
static func beat(clock:float) -> float:
    var t:=fposmod(clock,5.8)
    if t>=3.:return .0
    if t<.32:return t*smoothstep(.0,.32,t)
    if t>2.68:return 3.-(3.-t)*smoothstep(.0,.32,3.-t)
    return t

func tick(wildlife:Animals,seconds:float,origin:Vector3) -> void:
    if origin.distance_squared_to(center)>13225.:return
    var elapsed:=seconds
    var unfold:=.96
    var lift:=1.
    var rise:=.0
    if start.is_finite():
        if takeoff>=.0 and origin.distance_squared_to(start)<1.:
            takeoff=-1.
            wildlife.flight(bird,.0,.0)
        if takeoff<.0:
            var rail:=center+along
            if origin.distance_squared_to(rail)>169.:
                bird.transform=Transform3D(Basis.looking_at(across,Vector3.UP,true),rail)
                if bird.visible:
                    Motion.pose(bird,wildlife.record(bird),"Head",26.*sin(seconds*2.1+phase))
                return
            takeoff=seconds
        elapsed=seconds-takeoff
        unfold*=smoothstep(.0,.21,elapsed)
        lift=1.-exp(-.57*elapsed)
        rise=.57*(1.-lift)
    var speed:float=SPEED[species]
    var a:=angle+elapsed*speed
    var horizontal:=across*sin(a)+along*cos(a)
    var velocity:=(across*cos(a)-along*sin(a))*speed
    var altitude:=height+.63*sin(2.*a+phase)
    velocity.y=(rise*altitude+lift*1.26*speed*cos(2.*a+phase))*smoothstep(.0,.16,elapsed)
    var up:=Vector3.UP*9.81-horizontal*speed*speed*unfold
    var facing:=Basis.looking_at(velocity,up,true)
    bird.transform=Transform3D(facing,center+horizontal+Vector3.UP*(lift*altitude))
    if not bird.visible:return
    if species==4:
        wildlife.cycle(bird,elapsed*rate+phase)
    else:
        var clock:=elapsed*rate
        if start.is_finite():
            clock+=.84*(1.-exp(-elapsed*2.6))
            Motion.pose(bird,wildlife.record(bird),"Head",26.*sin(seconds*2.1+phase)*(1.-unfold))
        else:clock+=phase
        wildlife.flight(bird,unfold,beat(clock))
