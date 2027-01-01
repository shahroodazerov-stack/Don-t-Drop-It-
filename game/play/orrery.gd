## The Rocket Ridge school observatory runs a clockwork demonstration.
## Three independent brass races and a passenger on the outer rail.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const HUB:=Y*7.652
const TILTS:=[.61,-.86,.083]
const RADII:=[2.606,3.993,5.798]
const RATES:=[1.353,.704,.912]
const BRASS:=Color("bc6228")
const MOSS:=Color("7ed373")
const DEEP:=Color("203862")
var rotor:MeshInstance3D
var races:Array[Node3D]=[]
var globes:Array[MeshInstance3D]=[]
var jet:MeshInstance3D
var visor:MeshInstance3D
var start:=.0

func assemble(key:int)->void:
    name="SmallUniverse"
    start=1.51*key
    var t:=Tin.new()
    t.rod(O,Y*1.13,3.219,DEEP,16,2.59)
    t.rod(.672*Y,.877*Y,2.921,Tin.HONEY,16,2.832)
    t.rod(Y*1.132,Y*1.334,2.761,Tin.RED,16)
    t.rod(Y*1.334,Y*1.429,2.778,Tin.CREAM,16)
    for s:float in [-1.,1.]:
        var a:=Vector3(1.726*s,1.276,-1.732)
        var leg:=Vector3(.521*s,7.,-2.771)
        t.rod(a,leg,.306,Tin.BLUE,10,.176)
        t.rod(a.lerp(leg,.526),a.lerp(leg,.609),.253,Tin.WHITE)
    t.rod(HUB-Z*2.631,HUB,.6,Tin.BRASS)
    for i in 3:
        var tilt:=Basis(X,TILTS[i])
        t.pose=Transform3D(tilt,HUB)
        t.ring(O,RADII[i],.086,.093,Tin.HONEY,72)
        for j in 18:
            t.bulb(Basis(Z,j*TAU/18.).y*RADII[i],.092,Tin.LIGHT)
        var spinner:=Node3D.new()
        spinner.name="Orbit%d"%i
        add_child(spinner)
        spinner.transform=t.pose
        races.append(spinner)
    t.fit(self,"Gearing")
    t=Tin.new()
    t.bulb(O,1.283,Tin.HONEY)
    t.star(O,1.86,Tin.RED,13,.41)
    for i in 8:
        var a:=Basis(Z,i*TAU/8.).y
        t.oval(a*.953+Z*.994,Vector3(.217,.217,.229),Tin.LIGHT)
    t.oval(Z*1.248,Vector3(.747,.747,.331),Tin.LIGHT,16)
    rotor=t.fit(self,"Sun",HUB)
    t=Tin.new()
    t.oval(O,Vector3.ONE*.622,Tin.BLUE,16,10)
    for j in 5:
        var a:=TAU*j/5.
        var turn:=Basis(Y,a)
        t.oval(turn.z*.504+Y*.198*sin(a*3.),Vector3(.303,.426,.15),MOSS,10,6,turn*Basis(Z,a))
    for s:float in [-1.,1.]:t.oval(s*Y*.56,Vector3(.278,.089,.277),Tin.CREAM)
    globes.append(t.fit(races[0],"Home"))
    t=Tin.new()
    t.oval(O,Vector3(.939,.894,.939),Tin.RED,16,10)
    t.rod(-.137*Y,.137*Y,.962,Tin.HONEY,16)
    t.pose=Transform3D(Basis(X,1.169)*Basis(Y,.34),O)
    t.ring(O,1.498,.222,.093,Tin.CREAM)
    t.ring(O,1.656,.079,.089,Tin.HONEY)
    globes.append(t.fit(races[1],"RingedPlanet"))
    globes[-1].scale=Vector3.ONE*.636
    # A striped nose cone and a little suit in a porthole.
    t=Tin.new()
    t.oval(O,Vector3(.679,1.544,.664),Tin.CREAM,14,10)
    t.rod(Y*.831,Y*1.85,.591,Tin.RED,16,.02)
    t.rod(Y*.66,Y*.799,.639,Tin.BLUE,16,.617)
    t.rod(Y*-.976,Y*-1.24,.495,Tin.DEEP,12,.588)
    for side:float in [-1.,1.]:
        t.cut(PackedVector2Array([Vector2(side*.45,-.148),Vector2(side*1.06,-.839),
            Vector2(side*1.074,-1.491),Vector2(side*.322,-.985)]),O,1.,.33,Tin.RED)
    t.rod(.523*Z,.709*Z,.52,Tin.BRASS,14)
    t.rod(.716*Z,.732*Z,.391,DEEP,14)
    var vessel:=t.fit(races[2],"OutwardBound")
    globes.append(vessel)
    t=Tin.new()
    t.rod(O,-1.179*Y,.44,Tin.RED,10,.013)
    t.rod(-.028*Y+.161*Z,-.778*Y+.254*Z,.362,Tin.LIGHT,10,.01)
    jet=t.fit(vessel,"Flame",-1.23*Y)
    t=Tin.new()
    for s:float in [-1.,1.]:t.oval(X*s*.136,Vector3(.06,.14,.04),Tin.LIGHT)
    visor=t.fit(vessel,"Passenger",Z*.748)
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float)->void:
    rotor.rotation.z=t*.17
    for i in 3:
        var phase:float=t*RATES[i]+i*1.88+start
        var turn:=Basis(Z,phase)
        var globe:=globes[i]
        globe.position=turn.x*RADII[i]
        if i==2:globe.basis=turn*Basis(X,-.22*approach)
        else:globe.rotation.y=t*(1.+i*.165)
    jet.scale.y=.674+.247*sin(t*31.)+.832*reply
    visor.scale.y=.13 if fmod(t,2.817)<.099 else 1.
