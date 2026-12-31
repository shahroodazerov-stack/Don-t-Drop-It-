## Compare representative rendered frames on the same hardware. No save I/O.
## -- --qa /tmp/prefix 0,8,16,32 0,1,2 [detail] [capture]
extends "res://tests/game.gd"
var quality:=1
var measurements:=0
var id:=0

func sample(key:String,include_image:=false) -> void:
    var before:=Time.get_ticks_usec()
    await RenderingServer.frame_post_draw
    var rs:=RenderingServer
    var draws:=rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
    var count:=rs.get_rendering_info(rs.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
    var vram:=rs.get_rendering_info(rs.RENDERING_INFO_VIDEO_MEM_USED)
    print("Cost\t",quality,"\t",id,"\t",key,"\t",draws,"\t",count,"\t",vram>>20,"\t",(Time.get_ticks_usec()-before)/1000)
    if include_image and "capture" in args:
        var image:=root.get_texture().get_image()
        var path:=prefix+"-%d-%d-%s.png"%[quality,id,key]
        expect(image.save_png(path)==OK,"save "+key)
    measurements+=1

func trial(n:int) -> void:
    id=n
    game.home()
    game.activate_order(n,"jobs")
    game.command("drive")
    advance(.49)
    if not expect(game.view=="loading","initialisation"):return
    game.command("skip")
    var j:=game.journey
    game.pilot=Hand.new("sharp",n)
    var points:=[.16,.34,.54,.75]
    while points and j.phase==Journey.DRIVING and j.d.time<150.:
        game._process(.05)
        if j.d.progress()<points[0]: continue
        var mark:=float(points.pop_front())
        var label:="road%02d"%roundi(mark*100.)
        if mark==.16:await sample("warmup")
        await sample(label,true)
        if mark==.34 and "detail" in args:
            var subjects:={"cargo":j.rig,"road":j.road,"land":j.earth,"village":j.houses,
                "distance":j.houses.sky,"departure":j.start,"arrival":j.end,"ui":game.ui}
            for key in subjects:
                var actor=subjects[key]
                if not is_instance_valid(actor):continue
                var state=actor.visible
                actor.hide()
                await sample("hide_"+key)
                actor.visible=state
            var shadows:=j.sky.sun.shadow_enabled
            j.sky.sun.shadow_enabled=false
            await sample("no_shadows")
            j.sky.sun.shadow_enabled=shadows
            for group in ["MultiMeshInstance3D","MeshInstance3D"]:
                var units:=j.houses.find_children("*",group,true,false)
                var shown:=[]
                for node in units:
                    if not node.visible or node.get_parent()==j.houses.sky:continue
                    shown.append(node)
                    node.hide()
                await sample("hide_"+group)
                for node in shown:node.show()
            await sample("reset")
    expect(points.is_empty(),"route completed")
    game.pilot=null

func run() -> void:
    args=OS.get_cmdline_user_args()
    if args.size()<4 or not "--qa" in args or DisplayServer.get_name()=="headless":
        quit(2)
        return
    prefix=args[1]
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    for tick in 20:
        if game.view!="splash":break
        game._process(.1)
        if game.boot_stage==0:await draw()
    game.home()
    for district in 7:
        for job in 4:game.profile.scores[district*8+job]={"stars":1,"runs":1,"time":999.,"best":.8,"stamps":0}
    for q in args[3].split(","):
        quality=int(q)
        game.profile.prefs.graphics=quality
        game._settings()
        game.home()
        advance(1.)
        id=-1
        await sample("load")
        await sample("garage",true)
        for key in args[2].split(","):
            await trial(int(key))
    game.mix.stop_all()
    game.free()
    for i in 4:await process_frame
    print("Sampled ",measurements," frames, ",errors," issues.")
    quit(1 if errors else 0)
