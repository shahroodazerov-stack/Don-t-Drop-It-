## Pictures of real play for the guide and the store page. A stand-in player drives
## and the camera shutter goes off on the way, so nothing here is posed.
## xvfb-run godot --path game --resolution 1920x1200 -s res://tests/shots.gd -- --qa outdir [menus] [job,job]
extends SceneTree
const Entry:=preload("res://main.tscn")
const Journey:=preload("res://play/journey.gd")
const DT:=1./30.
var game
var folder:=""

class Hand extends "res://tests/player.gd":
    var counter:=0
    var grip:=false
    func read(d,dt:=5./60.) -> void:
        super(d,dt)
        grip=fire

func _initialize() -> void:
    call_deferred("run")

func play(seconds:float) -> void:
    RenderingServer.render_loop_enabled=false # nothing here depends on drawn frames
    for i in ceili(seconds/DT):game._process(DT)
    RenderingServer.render_loop_enabled=true

func snap(title:String) -> void:
    for i in 3:
        game._process(.004)
        await process_frame
    await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    image.convert(Image.FORMAT_RGB8)
    image.save_jpg(folder.path_join(title+".jpg"),.9)
    print("Saved ",title)

func ride(key:int) -> void:
    game.activate_order(key,"freight" if key>=1000 and key<3000 else "jobs")
    play(.8)
    await snap("%04d_ticket"%key)
    game.command("drive")
    play(1.7)
    await snap("%04d_pickup"%key)
    var j=game.journey
    while j.phase==Journey.LOADING:play(DT)
    game.pilot=Hand.new("casual",key)
    var marks:=[.12,.25,.4,.55,.7,.85]
    var spilled:=false
    var tricks:=0
    for n in 9000:
        play(DT)
        if j.phase==Journey.RECOVER:
            play(1.3)
            if not spilled:await snap("%04d_spill"%key)
            spilled=true
            game.pilot.style="sharp"
            game.command("again")
        elif j.phase not in [Journey.DRIVING,Journey.SPILL]:break
        elif j.d.twist and j.d.twist.chain>=3 and tricks<3 and j.d.twist.chain_left>2.45:
            tricks+=1
            play(.1)
            await snap("%04d_chain%d"%[key,tricks])
        elif marks and j.d.progress()>marks[0]:
            await snap("%04d_road%02d"%[key,roundi(marks.pop_front()*100.)])
    game.pilot=null
    play(1.8+j.drop_time*.5)
    await snap("%04d_handoff"%key)
    play(j.drop_time*.5+2.6)
    await snap("%04d_paid"%key)
    game.home()

func run() -> void:
    var args:=OS.get_cmdline_user_args()
    folder=args[1]
    DirAccess.make_dir_recursive_absolute(folder)
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    for tick in 40:
        if game.view!="splash":break
        game._process(.1)
        await process_frame
    game.profile.prefs.graphics=2
    game._settings()
    for i in 56:game.profile.scores[i]={"stars":2+i%2,"runs":1,"time":50.,"best":1.,"stamps":3,"tip":180+i*7}
    if "menus" in args:
        play(1.)
        await snap("title")
        game.home()
        play(1.5)
        await snap("garage")
        game.jobs()
        play(.6)
        await snap("board")
        game.home()
        game.command("shop")
        play(1.)
        game.command("preview.48")
        play(1.5)
        await snap("lift")
        game.home()
    if args.size()>2:
        for key in args[-1].split(","):
            if key.is_valid_int():await ride(int(key))
    quit()
