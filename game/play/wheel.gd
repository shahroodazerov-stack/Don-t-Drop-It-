## Buttercup Valley's travelling fair. A pair of hares and the band go
## round in painted teacups. Each cup hangs from its own free axle.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const AXLE:=Y*7.4
const R:=5.22
const N:=10
const COATS:=[Tin.RED,Tin.BLUE,Tin.PINK,Tin.SEA,Tin.HONEY]
var rim:MeshInstance3D
var seats:Array[MeshInstance3D]=[]
var birds:Array[MeshInstance3D]=[]
var arms:Array[MeshInstance3D]=[]
var signboard:MeshInstance3D
var wedding:=false

static func angle(a:float)->Vector3:
    return X*cos(a)+Y*sin(a)

func assemble(key:int) -> void:
    name="TheHoneyWheel"
    wedding=key==0
    var t:=Tin.new()
    for side:float in [-1.,1.]:
        for face:float in [-1.,1.]:
            var foot:=Vector3(side*3.56,.1,face*2.23)
            var head:=AXLE+Z*face*1.75
            t.rod(foot,head,.245,Tin.BLUE,8,.165)
            t.rod(foot.lerp(head,.13),foot.lerp(head,.24),.253,Tin.CREAM)
            t.rod(foot.lerp(head,.68),foot.lerp(head,.75),.213,Tin.RED)
            t.block(foot-Y*.68,Vector3(1.,1.66,1.),Tin.PINE)
            t.block(foot,Vector3(1.23,.29,1.23),Tin.HONEY)
        for h:float in [.72,2.]:
            t.block(Vector3(0.,h,2.19*side),Vector3(6.99-h*.73,.18,.19),Tin.BLUE)
    t.rod(AXLE-2.*Z,AXLE+2.*Z,.41,Tin.RED)
    t.fit(self,"Struts")

    t=Tin.new()
    t.ring(Vector3.ZERO,R+.13,.32,.23,Tin.RED,70)
    t.ring(Z*.03,R,.082,.197,Tin.CREAM,70)
    t.ring(Vector3.ZERO,R-.92,.12,.12,Tin.HONEY,60)
    for i in N:
        var a:=TAU*i/N
        var out:=angle(a)
        t.rod(Vector3.ZERO,out*R,.093,Tin.RED,6)
        t.rod(out*(R-1.),angle(a+PI/N)*R,.071,Tin.HONEY,5)
        t.rod(out*(R-1.),angle(a-PI/N)*R,.071,Tin.HONEY,5)
        t.rod(out*R-Z*.15,out*R+Z*1.51,.123,Tin.BLUE)
        t.bulb(out*R+Z*1.82,.17,Tin.HONEY)
        for j in range(1,5):
            t.bulb(angle(a+j*TAU/(5*N))*R+Z*.17,.108,Tin.LIGHT)
    t.rod(-Z*.25,Z*.25,1.64,Tin.HONEY,30)
    t.star(Z*.31,2.8,Tin.RED,10)
    rim=t.fit(self,"Carousel",AXLE-Z*1.20)
    # The white bands on the seats follow the curve of the china.
    for i in N:
        t=Tin.new()
        var paint:Color=COATS[(i+key)%5]
        var floor0:=Vector3(0.,-1.52,0.)
        t.rod(floor0,floor0+Y*.61,.61,paint,16,1.)
        t.rod(floor0+Y*.55,floor0+Y*.67,1.,Tin.CREAM,16,1.033)
        t.rod(floor0-Y*.086,floor0,.657,Tin.BRASS,16)
        for s:float in [-1.,1.]:
            t.rod(Z*.312,Vector3(.968*s,-.9,.26),.036,Tin.CHERRY,5)
        t.ring(Vector3(.978,-1.19,0.),.29,.098,.12,paint,12)
        for j in 3:
            var p:=Vector3(.38*(j-1),-1.23,.831 if j==1 else .746)
            if wedding:t.heart(p,.134,Tin.WHITE,.053)
            else:t.star(p,.144,Tin.CREAM,5,.063)
        var rabbit:=i%2==0
        var fur:Color=Tin.WHITE if rabbit else Tin.BRASS
        for s:float in [-1.,1.]:
            var ear:=Vector3(.23*s,-.25,.0)
            if rabbit:
                var tilt:=Basis(Z,-s*.47)
                t.oval(ear,Vector3(.115,.31,.13),fur,8,5,tilt)
                t.oval(ear+.09*Z,Vector3(.07,.23,.065),Tin.PINK,8,4,tilt)
            else:t.bulb(ear,.161,fur)
        t.oval(Y*-.655,Vector3(.463,.461,.42),fur)
        t.oval(Vector3(0.,-.78,.328),Vector3(.212,.16,.15),Tin.CREAM)
        for s:float in [-1.,1.]:
            t.bulb(Vector3(.162*s,-.61,.396),.061,Tin.INK)
            t.bulb(Vector3(.367*s,-.902,.61),.126,fur)
        t.bulb(Vector3(0.,-.726,.5),.073,Tin.CHERRY if rabbit else Tin.INK)
        seats.append(t.fit(self,"Cup%d"%i))
    t=Tin.new()
    t.rod(-.15*Z,.1*Z,1.68,Tin.BLUE,40)
    t.ring(.12*Z,1.63,.156,.1,Tin.CREAM)
    if wedding:
        t.heart(.21*Z,1.32,Tin.CREAM)
        t.heart(.325*Z,1.13,Tin.RED)
        t.oval(Vector3(-.582,.45,.38),Vector3(.184,.091,.046),Tin.PINK)
    else:
        for i in 8:
            var a:=TAU*i/8.
            t.oval(angle(a)*.8+.19*Z,Vector3(.53,.272,.12),Tin.WHITE,8,5,Basis(Z,a))
        t.oval(Z*.27,Vector3(.581,.581,.202),Tin.HONEY)
    signboard=t.fit(self,"Medallion",AXLE+Z*2.1)
    for i in 2:
        t=Tin.new()
        var side:=1.-i*2.
        t.oval(Vector3.ZERO,Vector3(.55,.31,.34),Tin.WHITE)
        t.bulb(Vector3(.365*side,.309,.0),.273,Tin.WHITE)
        t.bulb(Vector3(.424*side,.35,.245),.059,Tin.DEEP)
        t.rod(Vector3(.564*side,.285,.0),Vector3(.862*side,.25,.0),.128,Tin.HONEY,6,.01)
        t.oval(Vector3(-.23*side,.098,.189),Vector3(.498,.191,.179),Tin.CREAM,9,5,Basis(Z,-.54*side))
        for j in 3:
            t.oval(Vector3(-.624*side,.16+.112*j,0.),Vector3(.413,.12,.123),Tin.WHITE,7,4,Basis(Z,-side*(.21+.18*j)))
        birds.append(t.fit(self,"Dove%d"%i))
        t=Tin.new()
        t.rod(Vector3.ZERO,Y,.062,Tin.HONEY)
        arms.append(t.fit(self,"Arm%d"%i,AXLE+Z*1.94))
    play(.0,.0,.0)

func play(t:float,approach:float,reply:float) -> void:
    var a:=t*.295
    rim.rotation.z=a
    for i in N:
        var spin:=TAU*i/N+a
        var swing:=.075*sin(4.*t+7.*i)+.06*cos(spin)+.25*reply*sin(9.*t)
        seats[i].position=AXLE+angle(spin)*R
        seats[i].rotation.z=swing
    var kiss:=approach*.86+.14*reply
    for i in 2:
        var s:=1.-i*2.
        birds[i].position=AXLE+Vector3(-s*lerpf(1.846,.855,kiss),1.94+.22*kiss+.12*cos(t*3.)+.61*reply,1.879)
        birds[i].rotation.z=s*(.13-.27*kiss+.14*sin(t*4.))
        var lift:=birds[i].position-arms[i].position
        arms[i].rotation.z=atan2(-lift.x,lift.y)
        arms[i].scale.y=lift.length()
    signboard.scale=Vector3.ONE*(1.+.16*reply+.07*approach*cos(t*8.))
