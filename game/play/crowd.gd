## People beside the road. They look out for the truck, wave it through, gasp when the
## load leans, jump clear when it comes too close and turn to watch it go.
## A few actors serve the whole route: the ones left behind walk on ahead unseen.
extends RefCounted
const Actor:=preload("res://play/actor.gd")
const Course:=preload("res://play/course.gd")
const LOCALS:=[
    [1085,1077,1087,1086,1080,1090,1084,1088],[1101,1069,1093,1107,1068,1072,1114,1067],
    [1095,1081,1096,1098,1094,1097,1082,1071],[1099,1100,1091,1101,1079,1114,1069,1078],
    [1102,1104,1103,1066,1108,1083,1107,1093],[1089,1092,1074,1111,1070,1094,1090,1083],
    [1105,1109,1106,1112,1073,1110,1113,1107]]
const PER_STOP:=2
const LIVE:=3 ## stops with somebody standing at them
const WAITING:=["lookout","tap","idle","lookout","clap"]
const JOY:=["flag","cheer","pump","flag","clap"]
const SIGHT:=62.
const REACH:=78.
const SHADE:=15. ## beyond this nobody casts a shadow, which saves a second draw
const SIZE:=1.16 ## a touch larger than life, to read at speed
var stops:Array=[] ## [s, side, facing, points]
var cast:Array[Dictionary]=[] ## the travelling few, then everyone with a fixed place
var travelling:=0
var hot:=0. ## seconds left of a trick worth cheering
var fright:=0.
var horn:=0.
var even:=false
var roar:=false ## a stop has just gone wild, for the mixer
var _roared:=-1
var _rng:=RandomNumberGenerator.new()

func install(town) -> void:
    var r:Course=town.r
    _rng.seed=int(town.job.seed)+901
    var s:=r.start+34.
    while s<r.finish-46.:
        var side:=1. if _rng.randf()>.5 else -1.
        var found:=_stand(town,s,side)
        if found.is_empty():found=_stand(town,s,-side)
        if found.is_empty():
            s+=5.
            continue
        stops.append([s,found])
        for p:Vector3 in found:town.used(p,1.25)
        s+=_rng.randf_range(27.,41.)
    var fixed:=cast
    cast=[]
    var local:Array=LOCALS[town.zone]
    travelling=PER_STOP*mini(LIVE,stops.size())
    for k in travelling:_join(town,int(local[(int(town.job.key)*3+k)%local.size()]),Vector3.ZERO,0.)
    cast.append_array(fixed)

func _stand(town,s:float,side:float) -> Array:
    var r:Course=town.r
    var found:=[]
    if r.is_bridge(s) or r.road(s).id in Course.TUNNELS or r.road(s).id==694:return found
    for k in PER_STOP:
        for out:float in [.75,1.15,1.7]:
            var p:Vector3=town.valley.ground(s+k*1.15+.2*out,side*(3.17*town.span+out+.22*k))
            if absf(p.y-r.at(s).y)>1.1 or p.y<town.valley.lake_height+.15 or not town.space(p,.45):continue
            found.append(p)
            break
        if found.size()<=k:return []
    return found

func _join(town,id:int,p:Vector3,s:float) -> void:
    var actor:=Actor.make(str(id),cast.size()*7+id)
    town.add_child(actor)
    town._cull(actor,REACH)
    cast.append({"actor":actor,"p":p,"s":s,"stop":-1,"yaw":_rng.randf()*TAU,"nerve":_rng.randf(),"till":0.,"back":0.,"side":0.,"clip":"idle","skip":0.,"shaded":true,"meshes":actor.find_children("*","MeshInstance3D",true,false)})
    if s==0.:actor.hide()
    else:_settle(town.r,cast[-1])

## Somebody with a fixed place, such as the finish line.
func add(town,id:int,p:Vector3,s:float) -> void:
    _join(town,id,p,s)

func _settle(route:Course,one:Dictionary) -> void:
    var way:Vector3=route.at(one.s)-one.p
    one.side=signf((route.at(one.s)-route.at(one.s,1.)).dot(way))
    one.yaw=atan2(way.x,way.z)+_rng.randf_range(-.4,.4)
    one.back=0.
    one.till=0.
    _place(one,0.)

func _place(one:Dictionary,away:float) -> void:
    one.actor.transform=Transform3D(Basis(Vector3.UP,one.yaw).scaled(Vector3.ONE*SIZE),one.p+Vector3(sin(one.yaw),0.,cos(one.yaw))*-away)

func reset() -> void:
    hot=0.
    fright=0.
    horn=0.
    roar=false
    _roared=-1
    for one in cast:
        one.till=.0
        one.skip=.0
        one.back=.0

func event(key:String) -> void:
    match key:
        "tip","saved","ramp","boost","kick","bank","stamp":hot=maxf(hot,1.1 if key=="stamp" else 2.4)
        "collision","edge","near","hay":fright=.9
        "lose","failure","bust":fright=3.
        "horn":horn=1.6

func step(dt:float,d,origin:Vector3) -> void:
    hot=maxf(0.,hot-dt)
    fright=maxf(0.,fright-dt)
    horn=maxf(0.,horn-dt)
    even=not even
    var next:=0
    while next<stops.size()-1 and stops[next][0]<d.s-15.:next+=1
    for k in cast.size():
        var one:Dictionary=cast[k]
        if k<travelling:
            # Stops share the actors in turn, so the same place always has the same faces.
            var group:=k/PER_STOP
            var groups:=travelling/PER_STOP
            var stop:=next+posmod(group-next,groups)
            if stop>=stops.size():
                one.actor.hide()
                continue
            if one.stop!=stop:
                one.stop=stop
                one.s=stops[stop][0]
                one.p=stops[stop][1][k%PER_STOP]
                one.actor.show()
                _settle(d.route,one)
        var ahead:float=one.s-d.s
        if hot>0. and one.stop>=0 and one.stop!=_roared and ahead>-6. and ahead<18.:
            _roared=one.stop
            roar=true
        if ahead>SIGHT or ahead<-16.:continue
        var near:=ahead<SHADE
        if near!=one.shaded:
            one.shaded=near
            for mesh:MeshInstance3D in one.meshes:mesh.cast_shadow=int(near)
        one.skip+=dt
        if ahead>32. and even==bool(k%2):continue
        _watch(one,ahead,d,origin,one.skip)
        one.skip=0.

func _watch(one:Dictionary,ahead:float,d,origin:Vector3,dt:float) -> void:
    var actor:Actor=one.actor
    one.till-=dt
    var way:Vector3=origin-one.p
    var bearing:=atan2(way.x,way.z)
    var close:float=absf(way.slide(Vector3.UP).length())
    var clip:String=one.clip
    var hold:=.9
    # Too close at speed: out of the way first, whatever else was going on.
    if clip!="shoo" and d.v>5. and ahead>-1. and close<3.6+d.v*.10 and absf(d.x)>.75 and signf(d.x)==one.side:
        clip="shoo"
        hold=1.25
        one.till=0.
    elif one.till<=0.:
        if fright>0. and ahead<34.:clip="gasp"
        elif ahead>30.:
            clip=WAITING[int(one.nerve*4.99)]
            hold=2.
        elif d.state==1:clip="gasp" if one.nerve<.6 else "laugh"
        elif d.load_state.risk>.5:clip="gasp"
        elif hot>0.:clip="cheer" if one.nerve>.5 else "pump"
        elif horn>0. or ahead>-9.:clip=JOY[int(one.nerve*4.99)]
        else:
            clip="clap" if one.nerve>.4 else "lookout"
            hold=1.6
    if one.till<=0.:
        # Nobody moves on the same beat.
        one.till=hold+_rng.randf()*.35
        if clip!=one.clip:
            one.clip=clip
            actor.play(clip,.16 if clip!="shoo" else .05,_rng.randf_range(.92,1.12))
    var turn:=angle_difference(one.yaw,bearing)
    one.yaw+=turn*(1.-exp(-dt*(4.5 if ahead<30. else 1.2)))
    actor.turn=Vector2(clampf(angle_difference(one.yaw,bearing),-.9,.9),0.)
    one.back=move_toward(one.back,.55 if clip=="shoo" else 0.,dt*(3.2 if clip=="shoo" else .5))
    _place(one,one.back)
    actor.advance(dt)
