## Inspect the river channel against the physical span with the normal
## stop timers and a second, overhead view. Prefix after -- to write plates.
extends "res://tests/landscape.gd"
const Shipping:=preload("res://play/shipping.gd")
var prefix:=""
var samples:=0
var hulls:Dictionary={}
var collisions:Dictionary={}
var shorelines:Dictionary={}
var misfits:Dictionary={}
var inspected:=0

func run()->void:
    db=Library.new()
    garage=Depot.new(db)
    board=Board.new(db,garage)
    args=OS.get_cmdline_user_args()
    var ids:=[16,17,18,19,21,42,1263,1339]
    if args and args[0]=="all":ids=board.all.keys()
    if args and args[0]=="plates":ids=[16,17,18,19]
    if "render" in args:
        prefix=args[args.find("render")+1]
        root.msaa_3d=Viewport.MSAA_2X
    for id in ids:
        var job:Dictionary=board.all[id]
        var spec:=garage.resolve(job,Depot.Factory,true)
        var r:=Course.new(db,job,spec)
        if not (r.ids.has(1216) or r.ids.has(1217) or r.ids.has(1219)):continue
        await test_channel(r,spec)
        checked+=1
        await process_frame
        db.trim()
    print("Checked ",checked," routes, ",inspected," shape pairs, ",samples," poses. Hulls ",hulls,". Span ",collisions,". Draft ",shorelines,". Edges ",misfits)
    quit(int(not checked or hulls.size()!=4 or collisions or shorelines or misfits))

func test_channel(r:Course,spec:Dictionary) -> void:
    var stage:=Node3D.new()
    root.add_child(stage)
    var sky:=Weather.new()
    stage.add_child(sky)
    sky.install(r.job.zone,r.job.night,r.job.rain,2,false,r.job.hour)
    var terrain:=Valley.new()
    stage.add_child(terrain)
    terrain.prepare(r,sky)
    var rig:=Rig.new()
    stage.add_child(rig)
    rig.build(garage,spec,r.job.cargo)
    var drive:=Drive.new(r,garage.tune(r.job,spec),1,rig)
    var track:=Road.new()
    stage.add_child(track)
    track.install(drive,rig,terrain)
    var camera:=Camera.new()
    stage.add_child(camera)
    var houses:=Houses.new()
    stage.add_child(houses)
    var render:=prefix!="" and DisplayServer.get_name()!="headless"
    terrain.paint()
    if render:
        houses.install(terrain)
        camera.current=true
    for a in track.gates:
        if not a.has("ship"):continue
        var ship:Shipping=a.ship
        var g:Dictionary=a.data
        var span:Node3D=a.model.find_child("Span",true,false)
        var h_id:=ship.hull_id
        hulls[h_id]=int(hulls.get(h_id,0))+1
        var hull:Dictionary=db.assets[h_id]
        var section:Dictionary=r.stretches[g.index]
        var label:=str(r.job.key)+"/"+str(h_id)
        var bottom:=float(hull.minimum[1])
        var w:=float(hull.size[0])*.49
        var z:=float(hull.size[2])*.49
        for tick in 301:
            var time:=tick/60.
            g.running=true
            g.meter=time
            g.value=smoothstep(float(g.duration)-1.34,float(g.duration),time)
            ship.update_crossing(time)
            track.machines.passage(a.model,g.value)
            var inverse:=span.global_transform.affine_inverse()
            var row:Dictionary=db.assets[int(g.id)]
            var pin:=Library.vector(row.pivots.Span)
            for box in row.hazard.bodies:
                var leaf:bool=box.part=="Span"
                var frame:Transform3D=inverse if leaf else section.pose.affine_inverse()
                var origin:=Library.vector(box.p)
                if leaf:origin-=pin
                var half:=.5*Library.vector(box.size)
                var local:=frame*ship.boat.global_transform
                for body in hull.bodies:
                    inspected+=1
                    var rel:=local*Library.vector(body.p)-origin
                    if absf(rel.x)>half.x+6.:continue
                    var volumes:=local.basis.scaled_local(Library.vector(body.size)*.5)
                    if boxes_touch(half,rel,volumes):
                        collisions[label]=time
            for x:float in [-w,.0,w]:
                for y:float in [bottom]:
                    for f:float in [-z,-z*.5,0.,z*.5,z]:
                        var point:=ship.boat.transform*Vector3(x,y,f)
                        if y==bottom:
                            var land:=terrain.elevation(point)
                            if land>point.y and absf(ship.travel)<29.:
                                if not shorelines.has(label):
                                    print("SHORT ",label," pos ",section.pose.affine_inverse()*point," offset ",ship.travel," bottom ",point.y," ground ",land)
                                shorelines[label]=maxf(float(shorelines.get(label,0.)),land-point.y)
            var edge:=float(section.half)
            for off:float in [-edge,.0,edge]:
                for at:float in [float(section.a)-.25,float(section.b)+.25]:
                    if terrain.ground(at,off).y>=r.height(at,off):misfits[label]=true
            samples+=1
        if render:
            for frame in [.32,1.54,3.15,4.65]:
                var s:=float(g.s)-maxf(3.5,32.-float(frame)*9.5)
                drive.s=s
                rig.transform=r.frame(s,.74)
                g.running=true
                g.meter=frame
                g.value=smoothstep(float(g.duration)-1.34,float(g.duration),frame)
                track.step(.016,frame)
                sky.tick(frame)
                houses.tick(frame,rig.position)
                drive.frame=rig.transform
                drive.x=.74
                drive.v=maxf(.0,10.5-frame*2.05)
                camera.chase(drive,rig,.033,false,true)
                var point:=camera.position
                houses.scenery.focus(point)
                await capture(r.job.key,"drive",frame)
                if frame==1.54 or frame==3.15:
                    point=ship.center-r.tangent(s)*8.+Vector3.UP*13.+r.tangent(s).cross(Vector3.UP)*13.
                    camera.set_shot(point,ship.center+Vector3.UP*2.8,47.)
                    houses.scenery.focus(point)
                    await capture(r.job.key,"wide",frame)
    stage.free()

func capture(id:int,kind:String,time:float) -> void:
    await RenderingServer.frame_post_draw
    var im:=root.get_texture().get_image()
    im.save_png(prefix+"-%02d-"%id+kind+"-%03d.png"%roundi(time*100.))

## Separating axes for an unscaled axis-aligned half box versus a second
## box with the three half edges in the first frame. A cylindrical pier is
## enclosed in its box. Only the moving bridge changes the reference frame.
static func boxes_touch(half:Vector3,rel:Vector3,b:Basis)->bool:
    for i in 3:
        if absf(rel[i])>half[i]+absf(b.x[i])+absf(b.y[i])+absf(b.z[i]):return false
    for i in 3:
        var n:=b[(i+1)%3].cross(b[(i+2)%3])
        if absf(rel.dot(n))>n.abs().dot(half)+absf(b[i].dot(n)):return false
        for j in 3:
            n=Basis.IDENTITY[j].cross(b[i])
            if absf(rel.dot(n))>n.abs().dot(half)+absf(b[(i+1)%3].dot(n))+absf(b[(i+2)%3].dot(n)):return false
    return true
