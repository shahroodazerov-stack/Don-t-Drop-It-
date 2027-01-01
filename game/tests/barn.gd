extends SceneTree
const Barn:=preload("res://play/barn.gd")
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Profile:=preload("res://play/profile.gd")
const Board:=preload("res://play/dispatch.gd")
var b:Barn
var args:=PackedStringArray()
var shots:=0
var errors:=0
var checks:=0

func _initialize() -> void:
    call_deferred("run")

func check(ok:bool,label:String) -> void:
    checks+=1
    if not ok:
        print("ISSUE ",label)
        errors+=1

func shot(label:String) -> void:
    if not args or DisplayServer.get_name()=="headless":return
    b.snap=true
    b.tick(.016)
    for i in (2 if not shots else 1):await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    check(img.save_png(args[0]+"-"+label+".png")==OK,label+" photo")
    print("Shot ",label," ",b.camera.position," ",b.camera.target)
    shots+=1

func check_cover(depot:Depot) -> void:
    var viewport:=SubViewport.new()
    viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
    root.add_child(viewport)
    var opening:=Barn.new()
    viewport.add_child(opening)
    var save:=Profile.new(depot,"")
    save.build.paint=4
    var keep:=save.build.duplicate()
    check(opening.install(save,true),"Title assembled")
    check(opening.yard==null and opening.door==1.,"No outdoor scenery behind the closed doors")
    check(opening.cargo==210 and opening.preview.paint==4,"First load and saved pickup colour")
    for size in [Vector2i(1024,768),Vector2i(1136,640),Vector2i(844,390),Vector2i(960,400)]:
        viewport.size=size
        for stage in [0.,.8,1.9,3.9,7.7]:
            opening.day=stage
            opening.snap=true
            opening.tick(.016)
            var lens:=opening.camera
            var soles:=lens.unproject_position(opening.hero.global_position)/Vector2(size)
            check(soles.x>.57 and soles.x<.92 and soles.y<.964,"Boots on screen %s %s"%[size,soles])
            for doll in opening.vehicle.toppers:
                var head:=lens.unproject_position(doll.to_global(Vector3.UP*1.85))/Vector2(size)
                check(head.x>.49 and head.x<.80 and head.y>.042,"Topper clear of lettering %s %s"%[size,head])
    save.prefs.shake=0.
    opening.tick(.1)
    var still:=opening.camera.transform
    opening.tick(1.)
    check(still.is_equal_approx(opening.camera.transform),"No camera sway with motion off")
    save.prefs.shake=1.
    check(opening.rebuild(save.build),"Reassemble personal truck")
    opening.goto(Barn.HOME)
    opening.tick(.17)
    check(opening.yard!=null and 0.<opening.door and opening.door<1.,"Garage reveal")
    var last:=opening.door
    opening.goto(Barn.BOARD)
    opening.tick(.04)
    check(opening.door<last,"Changing pages never shuts the doors")
    opening.tick(.85)
    check(opening.door==0. and opening.cargo==0 and save.build==keep,"Return to the saved truck")
    check(not opening.footfall.visible,"No floating shadow at the board")
    viewport.free()

func run() -> void:
    args=OS.get_cmdline_user_args()
    root.mesh_lod_threshold=1.64
    root.msaa_3d=Viewport.MSAA_2X
    var db:=Assets.new()
    var depot:=Depot.new(db)
    var save:=Profile.new(depot,"")
    var board:=Board.new(db,depot)
    check_cover(depot)
    b=Barn.new()
    root.add_child(b)
    var before:=Time.get_ticks_msec()
    check(b.install(save),"Setup")
    print("Garage ",Time.get_ticks_msec()-before,"ms")
    await shot("home")
    b.goto(Barn.WORK,true)
    await shot("bench")
    b.goto(Barn.FLEET,true)
    await shot("fleet")
    b.goto(Barn.BOARD,true)
    await shot("map")
    b.goto(Barn.TICKET,true)
    var job:Dictionary=board.all[0]
    check(b.rebuild(depot.resolve(job,save.build,true),210),"load")
    await shot("ticket")
    b.goto(Barn.WORK,true)
    for truck in Board.STOCK:
        var pack:=Depot.Factory.duplicate()
        pack.truck=truck
        pack.paint=1
        check(b.rebuild(pack),"Carrier "+str(truck))
        b.goto(Barn.WORK,true)
        b.tick(.24)
        check(b.camera.transform.is_finite(),"Camera "+str(truck))
        check(b.vehicle.vehicle_id==truck,"ID")
        var skins:=0
        for node in b.vehicle.vehicle.find_children("*","MeshInstance3D",true,false):
            for n in node.mesh.get_surface_count():
                if node.get_surface_override_material(n) is ShaderMaterial:skins+=1
        check(skins>0,"No paint surfaces on "+str(truck))
        if args.has("trucks") and truck in [1,2,13,15,20,24,140]:await shot("custom"+str(truck))
    for slot in depot.categories(1):
        for item in depot.choices(1,slot):
            var build:=Depot.Factory.duplicate()
            build[slot]=item
            check(b.rebuild(build),slot+" "+str(item))
    print(checks," tests / ",errors," issues")
    b.free()
    quit(1 if errors else 0)
