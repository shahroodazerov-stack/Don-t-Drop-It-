## Both live shutters and the complete postcard UI. No writes to the
## player's profile or pictures, even on a machine with an existing save.
extends "res://tests/game.gd"
const Album:=preload("res://play/postcards.gd")
const Profile:=preload("res://play/profile.gd")
var directory:String
var created:=PackedStringArray()

func visit(tag:String) -> void:
    await draw()
    if renderer:click(tag)
    else:game.command(tag)
    advance(.36)
    await draw()

func snap(hint:String) -> bool:
    if not renderer:return true
    game.postcard_path=""
    game.command("snap" if game.view=="photo" else "photo")
    for step in 6:
        await draw()
        if not game.shutter:break
    var file:=game.postcard_path
    if not expect(file!="" and FileAccess.file_exists(file),"PNG saved"):return false
    var name:=file.get_file()
    created.append(name)
    return expect(name.begins_with(hint) and file.begins_with(ProjectSettings.globalize_path(directory)),"photo subject")

func run()->void:
    args=OS.get_cmdline_user_args()
    if "--qa" not in args:
        quit(2)
        return
    if args.size()>1:prefix=args[1]
    renderer=DisplayServer.get_name()!="headless"
    game=Entry.instantiate()
    root.add_child(game)
    game.set_process(false)
    await process_frame
    for tick in 20:
        if game.view!="splash":break
        game._process(.1)
        if game.boot_stage==0:await draw()
    if not expect(game.view=="opening" and game.qa and game.profile.path=="","sandboxed"):
        quit(3)
        return
    directory=game.album.directory
    if not directory.begins_with("user://qa-") or DirAccess.dir_exists_absolute(directory):
        print("Requires a clean test folder")
        quit(2)
        return
    DirAccess.make_dir_recursive_absolute(directory)
    var path:=directory+"album-test.cfg"
    game.profile.path=path
    await test_album()
    for name in created:
        var file:=directory+name
        if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
    for ext in ["",".previous",".write"]:
        if FileAccess.file_exists(path+ext):DirAccess.remove_absolute(path+ext)
    DirAccess.remove_absolute(directory)
    DirAccess.remove_absolute(directory.left(-1).get_base_dir())
    print("Album ",checks," checks, ",images," plates, ",errors," issues")
    game.mix.stop_all()
    game.free()
    for t in 4:await process_frame
    quit(int(errors>0))

func test_album()->void:
    var book:Album=game.album
    game.home()
    advance(.9)
    await capture("home")
    await visit("album")
    expect(game.view=="album" and book.total==0,"empty")
    await capture("new")
    await visit("collection")
    if not expect(game.view=="collection","gallery link"):return
    if renderer:
        for id in [314,1021,1068,1150,1202,1203,1294]:
            game.exhibit(id)
            advance(.94)
            if not await snap("model-%04d-"%id):return
        game.home()
        game.activate_order(0,"garage",true)
        for i in 56:
            if game.view!="packing":break
            game._process(.075)
        if not expect(game.view=="loading","start job"):return
        game.journey.skip()
        game.pilot=Hand.new("sharp")
        advance(7.7)
        game.command("photo")
        advance(.35)
        await draw()
        if not expect(game.view=="photo","road camera"):return
        if not await snap("job-0000"):return
    else:
        for i in 8:
            var title:="model-%04d"%[314,1021,1068,1150,1202,1203,1294,314][i] if i!=7 else "job-0000"
            var name:=title+"-2026-10-15T12-00-%02d.png"%i
            var img:=Image.create(863,583,false,Image.FORMAT_RGB8)
            img.fill(Color.RED)
            expect(img.save_png(directory+name)==OK,"write sandboxed print")
            created.append(name)
    game.home()
    advance(1.)
    var extra:="model-0001-2018-01-21T21-33-22-1.png"
    var img:=Image.create(512,1300,false,Image.FORMAT_RGBA8)
    img.fill(Color.TEAL)
    for name in [extra,"ignore.png","job-0040-junk.png","copy.png.bak"]:
        created.append(name)
        expect(img.save_png(directory+name)==OK,"test file")
    await visit("album")
    if not expect(book.total==9 and book.pages()==2 and book.entries.size()==9,"only camera files"):return
    expect(book.selected_png().is_empty(),"No export before opening a postcard")
    expect(book.entries[0].id==0 and not book.entries[0].model,"newest first")
    expect(book.thumbs.size()==6 and book.thumbs[0]!=null,"thumbnail page")
    await capture("all")
    await visit("album_page+1")
    expect(book.thumbs.size()==3 and book.first==6 and book.thumbs[8]!=null,"second page")
    await visit("enlarge.8")
    if not expect(book.full!=null and game.view=="print","portrait"):return
    expect(book.full.get_size()==Vector2(512,1300),"original size")
    expect(book.selected_png()==FileAccess.get_file_as_bytes(directory+book.entries[8].name),"Full-size PNG")
    key(KEY_RIGHT)
    advance(.36)
    await draw()
    expect(book.selected==0,"wrap")
    expect(book.selected_png()==FileAccess.get_file_as_bytes(directory+book.entries[0].name),"Export tracks selection")
    await capture("print")
    await visit("keep")
    await visit("hide")
    expect(game.hide_ui,"fullscreen")
    await capture("full")
    key(KEY_ENTER)
    if not expect(not game.hide_ui,"bring back controls"):return
    var fresh:=Profile.new(game.depot,game.profile.path)
    fresh.read()
    expect(fresh.photos.get(book.entries[0].name,false)==true,"reload favourite")
    await visit("back")
    await visit("favorites")
    if not expect(book.entries.size()==1 and book.favorites_only,"filter to favourites"):return
    await capture("favorites")
    await visit("enlarge.0")
    await visit("keep")
    await visit("back")
    expect(book.entries.size()==9 and not book.favorites_only,"unmark last favourite")
    await visit("enlarge.0")
    await visit("subject")
    expect(game.view=="ticket" and game.order_id==0 and book.entries.is_empty(),"reopen job")
    game.home()
    await visit("album")
    await visit("enlarge.1")
    var subject:=int(book.entries[1].id)
    await visit("subject")
    expect(game.view=="studio" and game.showing==subject,"reopen model")
    game.home()
    await visit("album")
    DirAccess.remove_absolute(directory+extra)
    await visit("album_page+1")
    await visit("enlarge.8")
    expect(book.full==null,"file moved while browsing")
    expect(book.selected_png().is_empty(),"No export for a missing photo")
    await visit("back")
    await visit("back")
    expect(game.view=="garage" and not book.thumbs,"released pictures")
