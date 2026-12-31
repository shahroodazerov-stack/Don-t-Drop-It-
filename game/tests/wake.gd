## Count effects at real frame rates without rasterizing hundreds of frames.
extends SceneTree
const Journey:=preload("res://play/journey.gd")
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
const Profile:=preload("res://play/profile.gd")
const Contact:=preload("res://play/contact.gd")
const Show:=preload("res://play/twist_view.gd")

class Wake extends "res://play/effects.gd":
    var emitted:=0
    var strokes:Array[Vector3]=[]
    func _stroke(a:Vector3,b:Vector3,up:Vector3,width:float,shade:Color) -> void:
        strokes.append(b-a)
        super(a,b,up,width,shade)
    func _bit(p:Vector3,v:Vector3,size:float,dye:Color,shape:int,life:float,g:=9.8,deck:=-INF) -> void:
        emitted+=1
        super(p,v,size,dye,shape,life,g,deck)

var checks:=0
var errors:=0
var j:=Journey.new()
var wake:=Wake.new()
var show:=Show.new()
var feet:=Contact.new()

func _init() -> void:call_deferred("run")
func expect(ok:bool,what:String) -> void:
    checks+=1
    if not ok:
        errors+=1
        push_error(what)

func run() -> void:
    var db:=Assets.new()
    var depot:=Depot.new(db)
    var job:Dictionary=Board.new(db,depot).all[0]
    root.add_child(j)
    j.ticket(Profile.new(depot,""),job,depot.resolve(job,Depot.Factory,true))
    expect(j.prepare(),"Cake truck")
    j.add_child(feet)
    feet.install(j.rig,j.route)
    j.add_child(wake)
    wake.install(j.d,j.rig,j.camera,1)
    j.add_child(show)
    show.install(j.d,j.rig,null,wake,null)
    var base:=trial(60)
    for hz in [15,30,90,120,240]:
        var other:=trial(hz)
        expect(absi(base.x-other.x)<=2,"Same burst density at %d Hz"%hz)
        expect(absi(base.y-other.y)<=2,"Same slide density at %d Hz"%hz)
    tracks()
    ballistic()
    j.free()
    print("Wake: ",checks," checks, ",errors," issues.")
    quit(int(errors>0))

func trial(hz:int) -> Vector2i:
    var dt:=1./hz
    var d:=j.d
    d.s=j.route.start
    d.trip=0.
    d.v=16.
    d.surface=&"blacktop"
    d.drift=.0
    d.twist.boost=2.
    d.twist.slide=.0
    wake.reset()
    show.reset()
    wake.emitted=0
    var burst:=0
    var peak:=0
    for frame in hz*2:
        if frame==hz:
            burst=wake.emitted
            wake.emitted=0
            d.twist.boost=.0
            d.twist.slide=.85
        d.s+=dt*d.v
        d.trip+=dt*d.v
        d.frame=j.route.frame(d.s,.0)
        j.rig.transform=d.frame
        feet.place(d.s)
        show.draw(dt,true)
        wake.tick(dt)
        peak=maxi(peak,wake.active.size())
    print(hz," Hz burst ",burst,", slide ",wake.emitted,", peak ",peak)
    expect(peak<wake.pool.instance_count/2,"Leave room for prizes and collisions")
    expect(wake.emitted>10 and burst>10,"Feedback visible")
    return Vector2i(burst,wake.emitted)


func move_wheels(s:float,x:float) -> void:
    j.d.s=s
    j.d.frame=j.route.frame(s,x)
    j.rig.transform=j.d.frame
    feet.place(s)
    wake._skid()

func tracks() -> void:
    wake.reset()
    j.d.skidding=true
    var start:=j.route.start
    move_wheels(start,0.)
    expect(wake.strokes.is_empty(),"No mark until a tyre moves")
    move_wheels(start+3.,1.)
    var lengths:=0.
    var follow:=true
    var aimed:=j.d.frame.basis*Vector3(-1.,0.,3.).normalized()
    for stroke in wake.strokes:
        follow=follow and stroke.length()<=.721 and stroke.normalized().dot(aimed)>.995
        lengths+=stroke.length()
    expect(follow and lengths>6.25,"Marks cover the whole slide and follow sideways travel")
    var before:=wake.strokes.size()
    j.d.airborne=true
    move_wheels(start+4.,1.)
    j.d.airborne=false
    move_wheels(start+5.,1.)
    expect(wake.strokes.size()==before,"No line through a jump")
    move_wheels(start+4.4,1.)
    expect(wake.strokes.size()>before and wake.strokes[-1].dot(aimed)<0.,"Follow the tyre in reverse")
    before=wake.strokes.size()
    move_wheels(j.route.finish,.0)
    expect(wake.strokes.size()==before,"No line across the entire road")
    wake.reset()
    move_wheels(start,.0)
    expect(wake.strokes.size()==before and wake.marks.visible_instance_count==0,"Clean start")

func ballistic() -> void:
    j.d.skidding=false
    j.d.v=0.
    for hz in [15,60,120]:
        wake.reset()
        wake._bit(Vector3.ZERO,Vector3(2.,7.,0.),.13,Color.WHITE,2,2.,10.)
        for frame in hz:wake.tick(1./hz)
        expect(wake.active.size()==1 and (wake.active[0].p as Vector3).distance_to(Vector3(2.,2.,0.))<.001,"Spark trajectory at %d Hz"%hz)
