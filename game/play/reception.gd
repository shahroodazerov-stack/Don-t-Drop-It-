## The couple wait on either side of the cake aisle at Orchard Reception.
## Positions are local to the dance floor. The pair and the 3D toppers
## keep the same left/right order. Times are relative to the handoff.
extends RefCounted
const Contact:=preload("res://play/contact.gd")
const Actor:=preload("res://play/actor.gd")
const Motion:=preload("res://inspection/motion.gd")
const Library:=preload("res://inspection/library.gd")
var couple:Array[Node3D]=[]
var site:Node3D
var db:Library
var floor_y:=.0
var parked_angle:=.0

func install(model:Node3D,source:Library,side:float) ->void:
    site=model
    db=source
    parked_angle=24.*side
    floor_y=float(db.assets[1271].anchors.Dance[1])
    var base:=Contact.footprint(Vector2.ONE*2.65,.46)
    site.add_child(base)
    base.position=Vector3(0.,floor_y+.011,-1.996)
    for who in ["groom","bride"]:
        var guest:=Actor.make(who,couple.size()+5)
        site.add_child(guest)
        guest.on_foot()
        couple.append(guest)
    pose(.0,.0,.0)

func pose(t:float,elapsed:float,comfort:float)->void:
    var done:=t>=1.
    var till:=elapsed if done else .0
    for index in 2:
        var guest:=couple[index]
        var side:=1. if index else -1.
        var dance:=smoothstep(4.4,5.6,till)
        guest.position=Vector3(side*lerpf(1.62,1.50,dance),floor_y,-1.60)
        guest.rotation.y=-side*lerpf(.42,.86,dance)
        # They look up at the cake, then at each other.
        guest.turn=Vector2(-side*lerpf(.5,.18,dance),-.18*(1.-dance))
        if t<.40:
            guest.play("lookout" if index else "idle",.2)
            guest.mood="Happy"
        elif t<.60:
            guest.play("worry",.2,.9+.2*index)
            guest.mood="Worry"
        elif t<.72:
            guest.play("gasp",.10)
            guest.mood="Gasp"
        elif t<.80:
            guest.play("worry",.15)
            guest.mood="Worry"
        elif till<3.9:
            guest.play("cheer" if comfort>.05 else "clap",.15,1. if index else 1.09)
            guest.mood="Cheer"
        else:
            guest.play("sway",.4)
            guest.mood="Happy"
    if done:Motion.pose(site,db.assets[1271],"Platter",parked_angle+15.*sin(till*.48)*comfort)

func advance(dt:float) -> void:
    for guest in couple:guest.advance(dt)

func portrait(fraction:float) ->Vector3:
    return site.global_transform*Vector3(.30*fraction,2.055-.32*fraction,-1.79)
