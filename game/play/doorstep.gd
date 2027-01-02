## A short act on the free side of the loading yard. The principal
## moving parts live between -2.42 and 2.42 metres along the verge.
extends Node3D
const Tin:=preload("res://play/tin.gd")
const Motion:=preload("res://inspection/motion.gd")
const Animals:=preload("res://inspection/animals.gd")
const Course:=preload("res://play/course.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const LIME:=Color("a4c143")
const GRASS:=Color("328047")
const PUMPKIN:=Color("ed642b")
const BARK:=Color("662f33")
const GOLD:=Color("ffc641")
var along:=-1.
var side:=.0
var base:Tin
var life:Animals
var players:Array[Node3D]=[]
var dye:Color
var zone:=0
var beat:=.0
var wave:=.0
var last:=-1.
var hue:=0

func survey(town)->bool:
    var r:Course=town.r
    var shoulder:=-r.apron(false)
    var drift:=float(town.job.key%3)*.854
    # Offset the near shoulder to account for the chase camera's bias.
    var first:=13.23 if shoulder>.0 else 10.24
    for off:float in [first+drift,first+2.471,9.42,17.74,22.68,26.98,11.24,8.12,7.24]:
        for edge:float in [2.86,3.955,5.2]:
            var at:=r.start+off
            if r.is_bridge(at) or r.road(at).kind!="lane":continue
            var verge:=off<9.
            var x:=shoulder*(maxf(r.width(at),3.28*r.span)+edge)
            var frame:=r.frame(at,x,3.)
            var p:Vector3=town.valley.ground(at,x)
            if absf(p.y-frame.origin.y)>1.653 or not town.space(p,1.557,.0,verge):continue
            if town.shore.in_view(p,1.4):continue
            var z:=frame.basis.x*shoulder
            z.y=.0
            z=z.normalized()
            var axes:=Basis(Y.cross(z),Y,z)
            var slope:Vector3=Y
            for a:Vector3 in [axes.x,axes.z]:
                slope+=a*((town.valley.elevation(p-a)-town.valley.elevation(p+a))*.5)
            var normal:=slope.normalized()
            if normal.y<.974:continue
            axes=Basis(Quaternion(Y,normal))*axes
            var clear:=true
            for i in 5:
                var center:=p+axes.x*(float(i)-2.)
                if not town.space(center,1.149,.0,verge):
                    clear=false
                    break
                for sign0:float in [-1.,.0,1.]:
                    var q:=center+axes.z*sign0
                    if absf(town.valley.elevation(q)-q.y)>.276 or town.valley.submerged(q):
                        clear=false
                        break
            if not clear:continue
            along=at
            side=shoulder
            transform=Transform3D(axes,p)
            return true
    return false

func open(town)->void:
    life=town.wildlife
    zone=town.zone
    hue=int(town.job.key)%4
    dye=[Tin.RED,Tin.SEA,GOLD,Tin.BLUE][hue]
    beat=float(town.job.seed%137)*.134
    name="Garden"
    base=Tin.new()
    town.ground_shade.oval(position,basis,Vector2(3.23,1.53),.73)
    for x:float in [-1.9,.0,1.9]:
        town.ground_shade.oval(transform*(X*x),basis,Vector2(1.49,.93),.874)
    dress()
    base.fit(self,"Bed")
    base=null
    town._cull(self,56.)
    tick(.0,town.r.at(town.r.start),false)

func dress()->void:
    pass

func animal(id:int,x:float,y:float,z:float,yaw:float,size:float)->Node3D:
    var pup:=life.animal(id)
    add_child(pup)
    pup.transform=Transform3D(Basis(Y,side*yaw).scaled_local(Vector3.ONE*size),Vector3(x*side,y,z))
    players.append(pup)
    return pup

func pose(node:Node3D,key:String,value:float)->void:
    Motion.pose(node,life.record(node),key,value)

func tuft(p:Vector3,scale0:float,ink:=GRASS,tip:=LIME)->void:
    for i in 6:
        var a:=Basis(Y,i*2.4+p.z)
        var stem:=p-Y*.172
        var high:=p+a.z*scale0*(.31+i*.076)+Y*scale0*(.48+.221*sin(i*1.4))
        var edge:=a.x*.177*scale0
        var mid:=stem.lerp(high,.61)+Y*.108*scale0
        base.panel(stem,mid-edge,high,mid,ink)
        base.panel(stem,mid,high,mid+edge,tip)

func tick(time:float,eye:Vector3,hail:bool)->void:
    if position.distance_squared_to(eye)>53.*53.:
        visible=false
        last=-1.
        wave=.0
        return
    visible=true
    var at:=transform.affine_inverse()*eye
    if time<last:wave=.0
    if hail and absf(at.x)<28.:wave=1.
    else:wave=move_toward(wave,.0,clampf(time-last,.0,.21)*.762)
    var near:=1.-smoothstep(3.736,11.069,absf(at.x))
    var u:=time+beat
    for i in players.size():
        var player:=players[i]
        life.blink(player,smoothstep(.973,.999,cos(1.52*u+i*1.316)))
    act(u,maxf(wave,near),at)
    last=time

func act(_time:float,_bump:float,_eye:Vector3)->void:
    pass
