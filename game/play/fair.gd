## Site the travelling fair on a clear shoulder. It faces the approach, not
## the road normal. Its turntable, feet and view down the lane all need room.
extends Node3D
const Course:=preload("res://play/course.gd")
const Tin:=preload("res://play/tin.gd")
const Wheel:=preload("res://play/wheel.gd")
const ACTS:=[
    Wheel,preload("res://play/cuckoo.gd"),preload("res://play/kites.gd"),
    preload("res://play/conjurer.gd"),preload("res://play/drummer.gd"),
    preload("res://play/playhouse.gd"),preload("res://play/orrery.gd")
]
const HALF:=[
    Vector3(6.72,6.6,2.89),Vector3(4.68,6.91,2.14),Vector3(4.81,6.92,2.24),
    Vector3(5.45,6.56,3.28),Vector3(5.04,5.74,2.81),Vector3(4.81,6.43,2.88),
    Vector3(7.37,7.22,4.01)
]
var act
var station:=.0
var footprint:=Vector3.ZERO
var answering:=false
var call_time:=-40.
var reply:=.0
var key:=0
var site_side:=0.
var offshore:=false
var audience:=PackedVector2Array()
var street:=Vector2.ZERO

func install(town)->void:
    name="Midway"
    var zone:=int(town.zone)
    var route:Course=town.r
    key=route.job.key
    # Freight uses the same valley many times. Leave some trips between
    # performances. All regular story jobs can receive a letter.
    if key>=1000 and (key+zone)%3!=0:return
    var half:Vector3=HALF[zone]
    # On the wedding run the road curls towards the fair after the chapel.
    var mark:float=.49 if key==0 else [.32,.64,.49,.57,.43,.36,.53,.68][key%8]
    if key==49:mark=.435
    if key==51:mark=.72
    if key==53:mark=.743
    var want:=route.start+maxf(120.,mark*route.distance)
    var best:=INF
    var choice:=Transform3D.IDENTITY
    var sign0:=1. if key%2==0 else -1.
    for attempt in 3:
        var size:float=[1.,.86,.68][attempt]
        var b:=half*size
        for i in range(0,39):
            var s:=want+float((i+1)>>1)*(-7. if i%2 else 7.)
            if s<route.start+(86. if attempt==0 else 49.) or s>route.finish-48.:continue
            if absf(s-want)*.12>best:continue
            if route.is_bridge(s) or route.road(s).id in Course.TUNNELS:continue
            var focal:=route.at(s-35.)
            var forward:=route.tangent(s-35.)
            var right:=forward.cross(Vector3.UP).normalized()
            for side:float in [sign0,-sign0]:
                for offset:float in [10.75,14.,17.,22.]:
                    var p:Vector3=town.valley.ground(s,(offset+(route.span-1.)*3.4)*side)
                    # In Port Limone a signal tower can stand on piles out
                    # at sea. Leave the marked ferry channels clear.
                    var water:float=town.valley.lake_height
                    var pier:=zone==2 and side>.0 and p.y<water-.33
                    if pier:p.y=water+1.47*size
                    elif p.y<water+.3:continue
                    var away:=p-focal
                    var depth:=forward.dot(away)
                    if depth<19.:continue
                    var angle:=absf(away.dot(right)/depth)
                    if angle<.13 or angle>.82:continue
                    var cost:=absf(s-want)*.12+absf(angle-.426)*23.+absf(away.y)*.72+absf(depth-36.)*.24
                    cost+=.28*(offset-10.75)
                    if zone==2 and not pier:cost+=10.+maxf(.0,away.y-1.)*2.
                    if cost>=best:continue
                    # The stage needs to stay in shot on the bends as well.
                    for from:float in [50.,25.]:
                        var a:=p-route.at(s-from)
                        var gaze:=route.tangent(s-from)
                        var bearing:=absf(a.dot(gaze.cross(Vector3.UP)))/maxf(a.dot(gaze),1.)
                        cost+=maxf(.19-bearing,bearing-.59)*12. if bearing<.19 or bearing>.59 else .0
                        if a.dot(right)*away.dot(right)<0.:cost+=5.
                    # Keep the marquee distinct from the face in the sky.
                    var sky_dir:Vector3=town.valley.sky.LAMPS[zone]
                    var sight:=(away+Vector3.UP*(b.y-3.5)).normalized()
                    cost+=smoothstep(.91,1.,sight.dot(sky_dir.normalized()))*7.
                    if cost>=best:continue
                    if not town.space(p,b.z+.24):continue
                    var face:=Basis.looking_at(Vector3(away.x,0.,away.z))
                    if not town.fits(p,face,b,.6):continue
                    var low:=p.y
                    var high:=p.y
                    for x:float in [-.79,0.,.79]:
                        for z:float in [-.9,.9]:
                            var h:float=town.valley.elevation(p+face*Vector3(b.x*x,0.,b.z*z))
                            low=minf(low,h)
                            high=maxf(high,h)
                    if pier:
                        if high>p.y+.01:continue
                        for inlet in town.valley.waters:
                            var delta:Vector3=p-inlet.center
                            if absf(delta.dot(inlet.direction))<float(inlet.length)*.5+5. and absf(delta.dot(inlet.direction.cross(Vector3.UP)))<48.:
                                high=INF
                        low=p.y
                    if high-low>size*2.78 or low<town.valley.lake_height:continue
                    cost+=(high-low)*2.
                    # Watch the show from a turning truck. Set pieces, stage
                    # buildings and tunnel portals can swallow a whole act.
                    for sight_at:float in [30.,45.]:
                        var eye:=route.at(s-sight_at)
                        var ray:=p-eye
                        for n in town.reserved.size():
                            var r:float=town.radii[n]
                            if r<2.35:continue
                            var to:Vector3=town.reserved[n]-eye
                            var along:=ray.dot(to)/ray.length_squared()
                            if along<.18 or along>.91:continue
                            if (to-ray*along).length()<r+b.x*along*.39:cost+=3.7
                            if cost>=best:break
                        if cost>=best:break
                    if cost>=best:continue
                    best=cost
                    station=s
                    site_side=side
                    offshore=pier
                    choice=Transform3D(face.scaled(Vector3.ONE*size),Vector3(p.x,high+.092,p.z))
                    footprint=b
        if is_finite(best):break
    if not is_finite(best):return
    transform=choice
    street=Vector2(position.x,position.z)
    for dist:float in [28.,40.,57.]:
        var eye:=route.at(station-dist)
        audience.append(Vector2(eye.x,eye.z))
    var frame:=choice.basis.orthonormalized()
    town.claim(position,frame,footprint)
    town.ground_shade.oval(position,frame,Vector2(footprint.x*1.26,footprint.z*1.46),.97)
    var base:=Tin.new()
    var wall:Color=[Tin.PINE,Tin.WOOD,Tin.BLUE,Color("76a3ba"),Color("9f452e"),Tin.INK,Tin.DEEP][zone]
    var trim:Color=[Tin.RED,Tin.PINE,Tin.RED,Tin.WHITE,Tin.BLUE,Tin.CHERRY,Tin.SEA][zone]
    if not offshore:base.block(Vector3.DOWN*2.54,Vector3(half.x*1.59,4.78,half.z*1.84),wall)
    base.block(Vector3.DOWN*.19,Vector3(half.x*1.64,.19,half.z*1.89),Tin.HONEY)
    base.block(Vector3.DOWN*.056,Vector3(half.x*1.68,.18,half.z*1.94),trim)
    if offshore:_pier(base)
    else:_foundation(base,half,zone)
    for i in 13:
        var v:=Vector3((i-6)*half.x*.119,-.385,half.z*.924)
        base.block(v,Vector3(half.x*.115,.583,.052),trim if i%2 else Tin.CREAM)
        base.oval(v+Vector3.DOWN*.245,Vector3(half.x*.057,.156,.061),trim if i%2 else Tin.CREAM)
        base.bulb(v+Vector3.UP*.235+Vector3.BACK*.076,.058,Tin.LIGHT)
    base.fit(self,"Skirt")
    act=ACTS[zone].new()
    add_child(act)
    act.assemble(key)
    town._cull(self,195.)
    hide()

func _pier(base:Tin)->void:
    var up:=Vector3.UP
    for side:float in [-1.,1.]:
        for j in 5:
            var pile:=Vector3((j-2)*1.756,.0,side*1.634)
            base.rod(pile-up*3.97,pile,.191,Tin.WOOD)
            base.rod(pile-up*1.246,pile-up*1.134,.207,Tin.DEEP)
            if j>0:
                var prev:=pile-Vector3.RIGHT*1.756
                base.rod(pile-up*.22,prev-up*1.87,.093,Tin.BRASS,6)
                base.rod(prev-up*.213,pile-up*1.86,.093,Tin.WOOD,6)
        var top:=Vector3(3.50*side,.0,1.766)
        base.rod(top-up*.32,top+up*1.12,.122,Tin.BLUE)
        base.bulb(top+up*1.14,.17,Tin.LIGHT)
        var centre:=top+Vector3(.0,.519,.189)
        base.ring(centre,.447,.16,.144,Tin.RED,20)
        for i in 4:
            var frame:=Basis(Vector3.BACK,i*PI*.5)
            base.block(centre+frame.y*.367,Vector3(.15,.194,.16),Tin.WHITE,frame)
    # A slack safety rope along the edge of the landing.
    for i in 14:
        var p:=Vector3((i-7)*.5,.941-.31*absf(sin(PI*i/7.)),1.772)
        var q:=Vector3((i-6)*.5,.941-.31*absf(sin(PI*(i+1)/7.)),1.772)
        base.rod(p,q,.03,Tin.CREAM,5)
    base.rod(Vector3(.0,.0,1.772),Vector3(.0,1.,1.772),.079,Tin.BLUE)
    base.bulb(Vector3(.0,1.,1.772),.115,Tin.HONEY)

## A hillside can expose nearly a storey beneath the show. Extend the
## framing into the hill. The orrery stands on its own little laboratory.
func _foundation(base:Tin,half:Vector3,zone:int)->void:
    var hull:=half.x*.79
    var brim:=half.z*.92
    var up:=Vector3.UP
    var brass:=Tin.BRASS if zone!=6 else Tin.HONEY
    for n in 4:
        var side:=n%2==1
        var wall:=hull if side else brim
        var span:=brim if side else hull
        var run:=Basis(up,n*PI*.5)
        var anchor:=run.z*wall
        base.pose=Transform3D(run,anchor)
        var bays:=maxi(2,roundi(span*.828))
        var step:=span*2./bays
        for j in bays+1:
            var x:=-span+step*j
            base.block(Vector3(x,-2.48,.01),Vector3(.19,4.51,.22),Tin.DEEP if zone==6 else Tin.WOOD)
            base.block(Vector3(x,-.721,.01),Vector3(.241,.147,.278),brass)
            if j==bays:continue
            var left:=Vector3(x,-.383,.042)
            var right:=left+Vector3.RIGHT*step
            if zone==6:
                var window:=(left+right)*.5-up*.871
                base.block(window,Vector3(step*.73,1.14,.114),Tin.BLUE)
                base.rod(window,window+Vector3.BACK*.125,.532,Tin.CREAM,12)
                base.rod(window,window+Vector3.BACK*.151,.438,Tin.INK,12)
                base.rod(window,window+Vector3.BACK*.175,.35,Tin.LIGHT,12)
                base.block(window+Vector3.BACK*.203,Vector3(.069,.82,.063),Tin.DEEP)
                for k in 3:
                    base.block(window+Vector3(step*(k-1)*.285,-.96,.067),Vector3(.484,.173,.143),brass,Basis(Vector3.BACK,.66))
            else:
                base.rod(left,right-up*2.46,.075,Tin.BRASS,5)
                base.rod(right,left-up*2.46,.079,Tin.BRASS,5)
        for k in 3:
            base.block(Vector3(0.,-1.89-1.41*k,.019),Vector3(span*2.07,.156,.161),Tin.SEA if zone==6 else Tin.WOOD)
    base.pose=Transform3D.IDENTITY

## Leave low growth under the sightlines. Only prune tall trees in front
## of the show, so there is still a canopy behind it.
func obscured(point:Vector3,radius:float)->bool:
    var foot:=Vector2(point.x,point.z)
    if foot.distance_squared_to(street)>4356.:return false
    for eye in audience:
        var beam:=street-eye
        var along:=(foot-eye).dot(beam)/beam.length_squared()
        if along>.01 and along<1. and foot.distance_to(eye+beam*along)<radius+footprint.x*along*.72:
            return true
    return false

func reset()->void:
    answering=false
    call_time=-40.
    reply=.0

func honk(t:float,s:float)->void:
    if act and station-s>=-2. and station-s<61. and t-call_time>1.5:
        call_time=t
        answering=true

## Leave a breath after the horn. Consume one reply even when the
## renderer presents several frames for the same simulation step.
func answer(t:float)->bool:
    if not answering or t-call_time<.23:return false
    answering=false
    return t-call_time<1.42

func animate(seconds:float,s:float,origin:Vector3)->void:
    if not act:return
    visible=origin.distance_squared_to(position)<190.*190.
    if not visible:return
    var gap:=station-s
    var u:=seconds-call_time
    reply=smoothstep(.0,.22,u)*(1.-smoothstep(.75,1.42,u))
    var approach:=smoothstep(56.,21.,gap)*smoothstep(-10.,9.,gap)
    act.play(seconds,approach,reply)
