## godot --path game --resolution 844x390 -s res://tests/paint_fleet.gd -- --qa /tmp/cab
## Inspect both sides of every paint option on the working suspension.
extends "res://tests/game.gd"
const Rig:=preload("res://play/rig.gd")

func run() -> void:
    args=OS.get_cmdline_user_args()
    if "--qa" not in args or args.size()<2:
        quit(2)
        return
    renderer=DisplayServer.get_name()!="headless"
    prefix=args[1]
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    game.touch_mode=true
    for i in 20:
        await draw()
        if game.view!="splash":break
    game.home()
    game.profile.counter.active=true
    game.profile.counter.prices={"rally":"$2.99","coast":"$2.99"}
    var balance:=game.profile.coins
    var trucks:Array=game.board.STOCK
    if args.size()>2:trucks=Array(args[2].split(","))
    for truck in trucks:
        var id:=int(truck)
        game.profile.build.truck=id
        game.bench(false,"paint")
        advance(2.)
        for index in range(8,Rig.PAINTS.size()):
            game.preview(index)
            game.part_page=index/6
            advance(1.3)
            var vehicle:=game.barn.vehicle
            expect(vehicle.tint==index and vehicle.vehicle_id==id,"wrong preview")
            expect(game.profile.build.paint==0 and game.profile.coins==balance,"preview changed garage")
            var layers:=0
            for part:MeshInstance3D in vehicle.vehicle.find_children("*","MeshInstance3D",true,false):
                if not part.mesh:continue
                for surface in part.mesh.get_surface_count():
                    var material:=part.get_active_material(surface) as ShaderMaterial
                    if material and material.shader==preload("res://play/enamel.gdshader"):
                        expect(material.get_shader_parameter("design")==index-7,"wrong signwriting")
                        layers+=1
            expect(layers>0,"no paintable surfaces on %d"%id)
            if id==140:expect(vehicle.chassis.cab.has_node("NumberBoards"),"missing number boards")
            if renderer:
                for side in 2:
                    await draw()
                    await capture("%03d-%02d-%d"%[id,index,side])
                    game.barn.orbit(Vector2(PI,0.),0.)
                    advance(1.)
        print("Truck ",id," images ",images," checks ",checks," errors ",errors)
    game.mix.stop_all()
    game.free()
    for i in 4:await process_frame
    quit(int(errors>0))
