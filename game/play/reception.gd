## The couple wait on either side of the cake aisle at Orchard Reception.
## Positions are local to the dance floor. The pair and the 3D toppers
## keep the same left/right order. Times are relative to the handoff.
extends RefCounted
const Contact:=preload("res://play/contact.gd")
const Actor:=preload("res://play/actor.gd")
const Motion:=preload("res://inspection/motion.gd")
const Library:=preload("res://inspection/library.gd")
const Tin:=preload("res://play/tin.gd")
var family:Array[Actor]=[]
var camera:MeshInstance3D
var glint:MeshInstance3D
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
    _party()
    _flowers()
    pose(.0,.0,.0)

func pose(t:float,elapsed:float,comfort:float)->void:
    _guests(t,elapsed,comfort)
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
    for guest in family:guest.advance(dt)

func portrait(fraction:float) ->Vector3:
    return site.global_transform*Vector3(.30*fraction,2.055-.32*fraction,-1.79)

## An orchard wedding. The photographer waits until the cake is on the
## turntable. Gran looks up from her plate when the courier loses his grip.
func _party()->void:
    var seats:=[Vector2(-3.39,-2.58),Vector2(-4.54,-.74),Vector2(-4.57,.63),Vector2(4.54,-.74),Vector2(4.57,.63)]
    for i in seats.size():
        var spot:Vector2=seats[i]
        var guest:Actor=Actor.make(["1078","gran","1077","1084","guest"][i],831+i)
        site.add_child(guest)
        guest.on_foot()
        family.append(guest)
        guest.position=Vector3(spot.x,.411,spot.y)
        guest.rotation.y=-signf(spot.x)*[1.12,1.11,1.55,1.14,1.49][i]
        guest.scale=Vector3.ONE*float([1.,1.04,.94,1.,.96][i])
    # Bellows, viewfinder and a magnesium flash dish.
    var t:=Tin.new()
    t.block(Vector3.ZERO,Vector3(.402,.254,.187),Tin.DEEP)
    t.block(Vector3.BACK*.084,Vector3(.378,.225,.048),Tin.BRASS)
    t.block(Vector3.UP*.136,Vector3(.134,.082,.104),Tin.INK)
    for i in 5:
        var p:=Vector3.BACK*(.109+.024*i)
        t.rod(p,p+Vector3.BACK*.026,.107-i*.004,Tin.INK,12,.091-i*.005)
    t.rod(Vector3.BACK*.21,Vector3.BACK*.243,.101,Tin.CREAM,16)
    t.rod(Vector3.BACK*.241,Vector3.BACK*.254,.082,Tin.DEEP,16)
    t.bulb(Vector3(.023,.032,.251),.018,Tin.WHITE)
    var cap:=Vector3(.16,.269,.058)
    t.rod(Vector3(.16,.118,.05),cap,.023,Tin.BRASS)
    t.rod(cap,cap+Vector3.BACK*.072,.058,Tin.CREAM,14,.133)
    t.bulb(cap+Vector3.BACK*.082,.045,Tin.LIGHT)
    camera=t.fit(family[0],"Brownie")
    t=Tin.new()
    t.star(Vector3.ZERO,.36,Tin.LIGHT,8,.015)
    glint=t.fit(camera,"Glint",cap+Vector3.BACK*.133)
    glint.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _guests(t:float,seconds:float,comfort:float)->void:
    var rise:=smoothstep(.31,.52,t)
    var land:=smoothstep(.68,.91,t)
    for i in family.size():
        var person:=family[i]
        var side:=signf(person.position.x)
        var delay:=float([.0,.019,.007,.041,.026][i])
        person.turn=Vector2(side*(.42-.87*land),-.06-.24*rise+.18*land)
        var pace:=.86+.077*i
        if i==0:
            # Raise the viewfinder once the tray clears the aisle.
            person.play("idle",.19)
            person.mood="Worry" if t>.52 and t<.77 else "Smile"
            var lift:=smoothstep(.786,.913,t)*(1.-smoothstep(1.32,2.03,seconds))
            person.rotation.y=1.13-.383*lift
            person.turn=Vector2(.326*(1.-lift),-.102)
            camera.position=Vector3(.0,1.043+.483*lift,.431-.071*lift)
            camera.rotation.x=-.245*lift
            for tag in ["_L","_R"]:
                person.reach(tag,camera.transform*Vector3(-.207 if tag=="_L" else .207,-.012,.0))
            var gleam:=smoothstep(.0,.026,.026-absf(t-.939))*comfort
            glint.visible=gleam>.01
            glint.scale=Vector3.ONE*maxf(.001,gleam)
        elif t<.51+delay:
            person.play("idle" if i%2 else "lookout",.24,pace)
            person.mood="Smile"
        elif t<.8+delay:
            person.play("gasp" if i in [1,3,4] else "worry",.12,pace)
            person.mood="Gasp" if t<.7 else "Worry"
        elif seconds<2.1+i*.31:
            person.play("cheer" if i in [1,4] and comfort>.05 else "clap",.18,pace)
            person.mood="Grin"
        else:
            person.play("laugh" if i==1 else "sway",.5,pace)
            person.mood="Happy"

func _flowers()->void:
    var t:=Tin.new()
    # Silk bunting along the three back bays of the twelve-sided tent.
    for i in range(-1,2):
        t.pose=Transform3D(Basis(Vector3.UP,i*PI/6.),Vector3.ZERO)
        var prev:=Vector3(-1.365,4.18,-5.046)
        for k in range(1,13):
            var p:=Vector3((k-6)*.2275,4.18-.473*sin(PI*k/12.),-5.046)
            t.rod(prev,p,.021,Tin.CREAM,5)
            if k%2:
                var seam:=(p+prev)*.5
                var d:=(p-prev)*.88
                var v:=seam-Vector3.UP*(.56 if k in [5,7] else .464)
                t.panel(seam-d,seam+d,v,v,Tin.PINK if k%4==1 else Tin.CHERRY)
                t.heart((seam+v)*.5+Vector3(.0,.069,.014),.073,Tin.CREAM,.016)
            prev=p
    t.pose=Transform3D.IDENTITY
    for side:float in [-1.,1.]:
        # The tiered plates hold iced biscuits the same colour as the cake.
        t.pose=Transform3D(Basis(Vector3.UP,-side*.037),Vector3(3.517*side,1.337,.171))
        for k in 4:
            var at:=Vector3(.0,.0,(k-1.5)*.902)
            for j in 3:
                var p:=at+Basis(Vector3.UP,j*TAU/3.+k).x*.152
                t.rod(p,p+Vector3.UP*.078,.108,Tin.BRASS,8,.12)
                t.oval(p+Vector3.UP*.092,Vector3(.113,.059,.113),Tin.WHITE if (j+k)%2 else Tin.PINK,8,4)
                t.bulb(p+Vector3.UP*.147,.038,Tin.CHERRY)
        t.pose=Transform3D.IDENTITY
        var pot:=Vector3(2.07*side,.41,-3.59)
        t.rod(pot,pot+Vector3.UP*.704,.225,Tin.SEA,12,.363)
        t.rod(pot+Vector3.UP*.64,pot+Vector3.UP*.754,.388,Tin.HONEY,12)
        for j in 9:
            var d:=Basis(Vector3.UP,j*2.4).x
            var p:=pot+Vector3.UP*(1.642-.058*j)+d*(.109+.049*j)
            t.rod(pot+Vector3.UP*.69,p,.026,Tin.PINE,5)
            var bud:=Basis(Vector3.UP,d.x*.688)*Basis(Vector3.RIGHT,-.53)
            for k in 5:
                var leaf:=bud*Basis(Vector3.BACK,TAU*k/5.)
                t.oval(p+leaf.y*.102,Vector3(.093,.132,.062),[Tin.WHITE,Tin.PINK,Tin.CHERRY][j%3],6,4,leaf)
            t.bulb(p+bud.z*.059,.082,Tin.HONEY)
    t.fit(site,"OrchardParty")
