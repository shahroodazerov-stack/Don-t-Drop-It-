## The finish banner runs up a pair of telescopic posts. The truck,
## its trailer and the chase camera all pass underneath the same cloth.
extends Node3D
const Herald:=preload("res://play/herald.gd")
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const POST:=4.571 # metres either side of Mount_Passage on model 1019
const TRIM:=[Tin.PINE,Tin.CHERRY,Tin.BLUE,Tin.BLUE,Tin.RED,Tin.DEEP,Tin.SEA]
const BUNTING:=[Tin.BLUE,Tin.RED,Tin.SEA,Tin.CHERRY,Tin.PINE,Tin.RED,Tin.BLUE,Tin.CHERRY]
var cloth:Node3D
var trunk:MeshInstance3D
var honours:MeshInstance3D
var faces:Array[MeshInstance3D]=[]
var toys:Array[MeshInstance3D]=[]
var arms:Array[MeshInstance3D]=[]
var pins:Array[Vector3]=[]
var stitching:=PackedInt32Array()
var zone:=0
var cross:=.0
var ground:=.0
var base:=.0
var size:=1.
var spread:=1.
var stretch:=1.
var raised:=.0

func build(district:int,s:float,original:Node3D)->void:
    zone=district
    name="Salute"
    cross=s
    spread=original.scale.x
    size=.944+.228*(spread-1.)
    stretch=maxf(original.scale.y,sqrt(spread))
    var stand:=original.transform
    transform=stand.orthonormalized()
    ground=position.y
    cloth=original
    cloth.reparent(self,false)
    cloth.transform=Transform3D(Basis.from_scale(Vector3(spread,stretch,sqrt(spread))),O)
    base=4.278*stretch
    var cups:=Tin.new()
    var rods:=Tin.new()
    var pieces:=Herald.new().make(zone)
    for side:float in [-1.,1.]:
        var foot:=X*(POST*spread*side)
        var peg:=foot+X*side*.479*size+Y*(3.864*size)+Z*.747
        pins.append(peg)
        var paint:Color=TRIM[zone]
        # The lift slides inside the same shoes as the original poles.
        rods.rod(foot,foot+Y,.147*size,Tin.BRASS,9)
        cups.rod(foot-Y*.72,foot+Y*.733,.403*size,paint,10,.259*size)
        cups.rod(foot+Y*.632,foot+Y*.817,.29*size,Tin.HONEY,10)
        cups.rod(foot+Y*.682,peg-Y*.953*size,.156*size,paint,9)
        cups.rod(foot+Y*1.521,peg-Y*1.189*size+X*side*.484,.063,Tin.BRASS)
        for i in 3:
            var stripe:=foot.lerp(peg-Y*.953*size,.395+i*.123)
            cups.rod(stripe,stripe+Y*.124,.161*size,Tin.CREAM,9)
        var pad:=peg-Y*size
        cups.rod(pad-Y*.21,pad,.645*size,paint,12,.751*size)
        cups.rod(pad-Y*.094,pad+Y*.032,.784*size,Tin.HONEY,12)
        cups.heart(pad+Z*.717*size-Y*.18,.237,Tin.RED)
        var head:=_piece(self,pieces[0],"Marshal",peg)
        faces.append(head)
        toys.append(_piece(head,pieces[1],"Pin",pieces[2]))
        arms.append(_flag(side,paint,pad+Z*.2+X*.608*size*side))
    trunk=rods.fit(self,"Lift")
    cups.fit(self,"Posts")
    honours=MeshInstance3D.new()
    honours.name="RollOfHonour"
    cloth.add_child(honours)
    reset()

func _piece(host:Node3D,mesh0:ArrayMesh,label:String,p:Vector3)->MeshInstance3D:
    var part:=MeshInstance3D.new()
    part.mesh=mesh0
    part.position=p
    part.name=label
    host.add_child(part)
    return part

func _flag(side:float,paint:Color,pin:Vector3)->MeshInstance3D:
    var flag:=Tin.new()
    flag.rod(-.255*Y,2.09*Y,.043,Tin.CREAM,7)
    flag.bulb(2.118*Y,.105,Tin.HONEY)
    flag.bulb(O,.144,Tin.BRASS)
    # A wave stitched in by hand. The checker goes round the back too.
    var prev:=O
    for j in 5:
        var edge:=Vector3((j+1)*.216*side,.077*sin(1.15*(j+1)),.126*sin(1.154*(j+1)))
        var along:=edge-prev
        var n:Vector3=along.normalized()
        var axis:=Basis(n,Y,n.cross(Y).normalized()).orthonormalized()
        for i in 3:
            var at:Vector3=(prev+edge)*.5+Y*(1.376+.215*i)
            flag.block(at,Vector3(along.length()+.018,.231,.045),Tin.WHITE if (i+j)%2 else paint,axis)
        prev=edge
    return flag.fit(self,"Semaphore",pin)

# Fly only the jobs this player brought home. Put a star on the cloth
# for each one on the receipt. Changing Best Time alone leaves the mesh.
func dress(profile)->void:
    var row:=PackedInt32Array()
    for i in 8:row.append(profile.medals(zone*8+i))
    if row==stitching:return
    stitching=row
    var clothwork:=Tin.new()
    for i in 8:
        var count:=clampi(row[i],0,3)
        if not count:continue
        var u:=(float(i)+.5)/8.
        var start:=Vector3((u-.5)*8.644,4.701-.311*sin(PI*u),.061)
        var shade:Color=BUNTING[i]
        var swallow:=PackedVector2Array([Vector2(-.435,.051),Vector2(.435,.051),Vector2(.416,-.994),Vector2(.0,-.743),Vector2(-.416,-.994)])
        clothwork.cut(swallow,start,1.,.067,shade,Tin.HONEY)
        clothwork.block(start+Y*.087,Vector3(.92,.098,.185),Tin.BRASS)
        for n in count:
            var at:=Vector3((n-.5*(count-1))*.257,-.375 if n!=1 or count==2 else -.213,.069)
            clothwork.star(start+at,.217 if count==1 else .143,Tin.LIGHT)
    honours.mesh=null if clothwork.index.is_empty() else clothwork.mesh()

func reset()->void:
    show()
    raised=.0
    cloth.position=O
    trunk.hide()
    _wave(.0,.0,.0)

func floor_height()->float:
    return ground+base+raised-(1.055*stretch if honours.mesh else .0)

func play(s:float,time:float,rig,eye:Vector3,horn:float)->void:
    var gap:=cross-s
    if gap>102.:
        if raised>0.:reset()
        return
    var approach:=smoothstep(.0,1.,(37.+rig.front-gap)/26.)
    # Give the operator a little more headroom on the down slope. In
    # particular, the horse float has a low lens that rises over the crest.
    var top:=maxf(rig.global_position.y+rig.height+1.783,eye.y+2.064)
    var hem:=base-(1.055*stretch if honours.mesh else .0)
    raised=maxf(5.616*size,top-ground-hem)*approach
    cloth.position=Y*raised
    trunk.visible=raised>.001
    if trunk.visible:trunk.scale=Vector3(1.,raised+.14,1.)
    _wave(time,smoothstep(.0,1.,(49.-gap)/32.),horn)

func _wave(time:float,approach:float,horn:float)->void:
    for k in 2:
        var side:=-1. if k==0 else 1.
        var beat:=time*6.458+float(k)*1.67
        var cheer:=maxf(approach,smoothstep(.0,.7,horn))
        var clap:=.5+.5*sin(beat)
        var head:=faces[k]
        head.position=pins[k]+Y*size*cheer*clap*.229
        head.basis=Basis(Y,-side*(.164+.355*approach))*Basis(Z,side*(.043+.152*cheer*cos(beat)))*Basis.from_scale(Vector3.ONE*size)
        var arm:float=.608+.391*cheer*sin(beat+.34)
        arms[k].basis=Basis(Z,-side*arm)*Basis.from_scale(Vector3.ONE*size)
        var loose:=toys[k]
        var lifted:=cheer*clap
        match zone:
            0,4:loose.rotation.x=.071+.61*lifted
            1:loose.rotation.z=.169*cos(beat)*cheer
            2:
                loose.rotation.z=.23*cheer*cos(beat)
                loose.position.y=.12*lifted
            3:
                loose.position.y=1.015+.62*lifted
                loose.rotation.z=beat*.317
            5:
                loose.position.y=.512+.46*lifted
                loose.rotation.z=.063+.379*lifted
            6:loose.rotation.y=beat*1.313
