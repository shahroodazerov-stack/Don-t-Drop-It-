## The regulars from the sandwich stall have discovered the display
## at the natural history museum. One sits on each brow, one on the
## bridge of the nose and a very brave one right on the snout.
extends "res://play/crumbs.gd"
const Motion:=preload("res://inspection/motion.gd")
const Roost:=preload("res://play/roost.gd")
const SEATS:=[Vector3(-.572,2.697,-.442),Vector3(.572,2.697,-.442),
    Vector3(.428,2.364,.298),Vector3(-.262,2.213,1.202)]
const SIZE:=1.44
var teeth:Array[Node3D]=[]
var marks:Array[Node3D]=[]
var chosen:Array[Roost.Pigeon]=[]
var clack:Array[Node3D]=[]

func build()->void:
    name="ToothFairies"
    for i in SEATS.size():
        _pigeon(i,false)
        chosen.append(null)
        var d:=Tin.new()
        d.rod(O,-Y*.137,.081,Tin.CREAM,7,.065)
        d.rod(-Y*.131,-Y*.317-Z*.067,.065,Tin.WHITE,7,.011)
        teeth.append(d.fit(heads[i],"Fang",Y*.092+Z*.238))
        # A different neckerchief on each perch.
        var ink:Color=[Tin.HONEY,Tin.RED,Tin.PINK,Tin.SEA][i]
        var g:=Tin.new()
        g.rod(Y*.09+Z*.144,Y*.145+Z*.166,.168,ink,11,.153)
        g.bulb(Y*.118+X*.064+Z*.313,.057,ink)
        g.rod(Y*.103+X*.044+Z*.289,-Y*.025-X*.031+Z*.302,.058,ink,6,.028)
        g.fit(bodies[i],"Neckerchief")
        var h:=Tin.new()
        h.rod(O,Y*.216,.052,Tin.RED,7,.071)
        h.bulb(-Y*.093,.056,Tin.LIGHT)
        marks.append(h.fit(self,"Thief"))
        var tap:=Tin.new()
        for k in 3:
            var ray:=X*cos(.726*k-.513)+Y*sin(.726*k-.513)
            tap.rod(ray*.067,ray*(.472 if k==1 else .357),.064,Tin.LIGHT,6,.013)
        clack.append(tap.fit(self,"Clack"))
    hide()

func tick(d,rig)->void:
    var flock:Roost=d.twist.errand.roost
    var skull:Transform3D=rig.cargo.global_transform
    var t:float=d.time
    var now:=t-flock.snapped
    var turn:=4.53*(1.+sin(t*2.481))
    if flock.count:turn=6.1+3.9*flock.warning
    if now<.618:turn=-1.+10.*smoothstep(.088,.41,now)
    Motion.pose(rig.cargo,rig.item,"Jaw",turn)
    # The same physical perch is never used twice while occupied.
    chosen.fill(null)
    for bird in flock.birds:
        if d.s<bird.s-Roost.DROP and bird.landing<0.:continue
        if bird.leave>=.0 and t-bird.leave>1.374:continue
        var k:=bird.seat
        if not chosen[k] or bird.on_board():chosen[k]=bird
    for k in SEATS.size():
        var bird:=chosen[k]
        bodies[k].visible=bird!=null
        marks[k].hide()
        clack[k].visible=now>=.0 and now<.352
        if clack[k].visible:
            var side:float=signf(SEATS[k].x)
            var pivot:=Vector3(side*(.894+now*1.716),1.424+.266*(k%2),-.677 if k<2 else 1.018)
            var size:=.61+.494*sin(now*PI/.352)
            var angle:float=PI*.5-1.571*side
            clack[k].global_transform=skull*Transform3D(Basis(Z,angle),pivot).scaled_local(Vector3.ONE*size)
        if bird:_fly(k,bird,d,skull)

func _fly(k:int,bird:Roost.Pigeon,d,skull:Transform3D)->void:
    var s:float=signf(SEATS[k].x)
    var t:float=d.time
    var phase:=7.32*k+t*32.436
    var shift:=.0 if bird.landing>=.0 else clampf((bird.s-d.s)/Roost.DROP,.0,1.)
    var forward:=maxf(.0,t-bird.leave) if bird.leave>=.0 else .0
    var flier:=maxf(smoothstep(.0,.194,shift),smoothstep(.0,.116,forward))
    var sweep:=smoothstep(.0,1.,shift)
    var dart:=smoothstep(.0,.697,forward)
    var lean:=bird.strain(t)
    var wag:=sin(phase)
    var pos:Vector3=skull*SEATS[k]
    var lane:Basis=d.frame.basis
    var left:Vector3=skull.basis.x.normalized()*s
    var approach:=.0
    if shift>.0:
        approach=6.343*sweep+shift*.561
        pos+=left*approach+Y*(shift*shift*5.076+shift*.713)-lane.z*(2.083*sweep)
    elif forward>.0:
        pos+=left*(5.238*dart+forward*1.262)+Y*(forward*3.514+pow(forward,2.)*2.163)
        pos+=lane.z*(3.613*dart-2.116*forward)
    var peck:float=pow(maxf(0.,sin(6.*t+k)),3.)*smoothstep(.18,.69,lean)
    var tucking:=lerpf(.769*peck,-.446,flier)
    var turn:=lerpf(-s*1.45,-s*.627,1.-flier)
    turn=lerp_angle(turn,s*1.724,smoothstep(.0,.269,forward))
    var direction:=skull.basis.orthonormalized()*Basis(Y,turn)*Basis(X,tucking)
    pos+=direction*ANKLE*SIZE+Y*.039*flier*wag
    bodies[k].global_transform=Transform3D(direction,pos).scaled_local(Vector3.ONE*SIZE)
    var dip:=.304*peck
    heads[k].rotation=Vector3(dip,.38*sin(t*3.41+k)*(1.-flier),.166*cos(t*6.53+k))
    teeth[k].visible=bird.stolen
    marks[k].visible=lean>.574
    if marks[k].visible:
        marks[k].global_position=pos+Y*(.775-.144*peck+.047*sin(phase*.537))
        marks[k].scale=Vector3.ONE*(1.162+.106*wag)
    for i in 2:
        var mirror:=float(2*i-1)
        wings[2*k+i].basis=Basis(Y,mirror*1.41*(1.-flier))*Basis(Z,mirror*lerpf(-.25,wag*1.04,flier))
