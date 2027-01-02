## Mouse, keyboard and gamepad all feed the same menu commands.
extends "res://play/browse.gd"
var postcard_path:=""
var search_input:LineEdit

func edit_search(enable:bool) -> void:
    typing=enable
    if not enable:
        if search_input:
            search_input.release_focus()
            search_input.hide()
        return
    if not search_input:
        search_input=LineEdit.new()
        search_input.placeholder_text="Search"
        search_input.max_length=36
        search_input.modulate.a=.0
        search_input.mouse_filter=Control.MOUSE_FILTER_IGNORE
        search_input.context_menu_enabled=false
        search_input.text_changed.connect(_search_for)
        search_input.text_submitted.connect(func(_t:String):edit_search(false))
        overlay.add_child(search_input)
    search_input.show()
    if ui.buttons.has("search"):
        var area:Rect2=ui.buttons.search
        search_input.position=ui.to_screen(area.position)
        search_input.size=area.size*ui.ui_scale
    search_input.text=query
    search_input.caret_column=query.length()
    search_input.grab_focus()

func _search_for(word:String) -> void:
    query=word
    refill()

func go_back() -> void:
    if profile and profile.counter.busy=="ad":
        command("skip_ad")
        return
    if capture_key:
        capture_key=""
        return
    if typing:
        edit_search(false)
        return
    if view in ["splash","packing"]:return
    mix.varied(&"back",-11.)
    if view=="paid" and ui.itemized:
        ui.itemized=false
        return
    match view:
        "garage","opening":confirm("quit")
        "jobs","collection","shelf","paid","crash":home()
        "ledger":
            order_id=profile.selected
            home()
            ui.wants="ledger"
        "studio":catalogue("collection",true)
        "wildlife":
            open_album()
            ui.wants="wildlife"
        "album":
            home()
            ui.wants="album"
        "print":
            var old:=album.selected
            if album.favorites_only:
                var keep:=str(album.entries[old].name)
                album.scan(board,db,profile.photos,keep)
                old=clampi(album.selected if album.selected>=0 else old,0,maxi(0,album.entries.size()-1))
                album.first=old-old%album.PER_PAGE
            album.full=null
            album.selected=-1
            screen("album","enlarge."+str(old))
        "drive","loading":pause_game()
        "pause":resume()
        "photo":
            journey.earth.portrait(Vector3.ZERO,false)
            profile.safari.reset()
            journey.toggle_photo()
            pop()
        "ticket":
            if ticket_from=="jobs":jobs()
            elif ticket_from=="freight":catalogue("freight",true)
            elif ticket_from=="studio":exhibit(showing)
            elif ticket_from=="wildlife":open_safari(false)
            elif ticket_from=="ledger":
                barn.rebuild(profile.build)
                barn.goto(Room.HOME)
                screen("ledger","offer."+str(ledger.pin))
            else:home()
        "freight":
            if choosing_drive:open_trays(false)
            else:jobs()
        "shop","fleet":close_bench()
        "settings":
            profile.save()
            pop()
        "help","licenses","confirm","stamps","letters":pop()
        "credits":
            mix.music(radio_last)
            pop()
        "error":quit_now()

func credits(ending:=false) -> void:
    if ending:home()
    radio_last=mix.song
    if ending:mix.music(Bank.SONGS.keys().back())
    popup("credits")

func toggle_photo() -> void:
    if view=="studio":
        shutter_release()
    elif view=="photo":
        go_back()
    elif journey and view in ["pause","crash","paid","drive","loading"]:
        journey.toggle_photo()
        if not journey.photo:return
        profile.safari.reset()
        if journey.phase==Journey.DRIVING:profile.safari.find_nearby(journey.houses.shore.exhibits,journey.d.s)
        if journey.phase in [Journey.DRIVING,Journey.PAID]:journey.visits.add_stops(profile.safari,journey)
        popup("photo","snap")
        mix.play(&"swipe",-9.)

func shutter_release() -> void:
    if shutter or DisplayServer.get_name()=="headless":return
    var directory:=album.directory
    if DirAccess.make_dir_recursive_absolute(directory)!=OK:
        deny("Couldn’t make a postcards folder.")
        return
    var name_hint:="model-%04d"%showing if view=="studio" else "job-%04d"%int(journey.job.key)
    var date:=Time.get_datetime_string_from_system().replace(":","-")
    var stem:=directory+name_hint+"-"+date
    var creature:=profile.safari.framed(journey.camera,journey.earth) if view=="photo" else 0
    var suffix:="-s%04d.png"%creature if creature else ".png"
    var filename:=stem+suffix
    var number:=1
    while FileAccess.file_exists(filename):
        filename=stem+"-"+str(number)+suffix
        number+=1
    shutter=true
    ui.hide()
    _print_frame(creature)
    await RenderingServer.frame_post_draw
    var picture:=get_viewport().get_texture().get_image()
    _clear_frame()
    var saved:=picture.save_png(filename) if picture and not picture.is_empty() else ERR_UNAVAILABLE
    ui.show()
    shutter=false
    if saved==OK:
        postcard_path=ProjectSettings.globalize_path(filename)
        mix.play(&"snap",-3.)
        ui.flash=1.
        var fee:=profile.safari.collect(creature,filename.get_file())
        if fee:
            profile.coins+=fee
            if profile.save():
                var subject:="Safari complete" if fee>profile.safari.FEE else board.label(creature)
                ui.notice("%s   •   +%d coins   •   %d / %d photos"%[subject,fee,profile.safari.seen.size(),profile.safari.MARKERS.size()],Paper.PINE,3.3)
                mix.play(&"coin",-9.)
            else:ui.notice(profile.save_problem,Paper.RUST,4.1)
        elif creature:ui.notice(board.label(creature)+"   •   Saved to the album",Paper.PINE,2.5)
        else:ui.notice("Picture saved   •   Open the album in your garage",Paper.PINE,3.2)
    else:deny("Couldn’t save the picture.")

func open_safari(fresh:=true)->void:
    var guide:=profile.safari
    if fresh:guide.open_notes()
    if view!="wildlife":barn.goto(Room.BOOK)
    screen("wildlife","trail."+str(guide.MARKERS.keys()[guide.page*guide.PER_PAGE]))
    mix.varied(&"page",-9.)

func change_focus(delta:int)->void:
    if view!="photo" or not journey:return
    var guide:=profile.safari
    if not guide.nearby:return
    ui.flash=.0
    ui.toast=""
    guide.choice=posmod(guide.choice+delta+1,guide.nearby.size()+1)-1
    journey.visits.leave(journey)
    if guide.choice<0:center_camera()
    elif guide.nearby[guide.choice].has("shop"):
        journey.visits.aim(journey,guide.nearby[guide.choice].shop)
        mix.varied(&"tick",-9.)
    else:
        var animal:Dictionary=guide.nearby[guide.choice]
        guide.aim_at(animal,journey.camera,journey.route)
        journey.earth.portrait(animal.node.position,animal.id in [1051,1056,1053,1052])
        journey.houses.scenery.focus(journey.camera.position,journey.camera)
        mix.varied(&"tick",-9.)
    ui.wants="snap"
    if ui.via_keys:ui.focus_item("snap")

func open_album(favorites:=false) ->void:
    album.favorites_only=favorites
    album.scan(board,db,profile.photos)
    if view!="album":barn.goto(Room.BOOK)
    screen("album","enlarge.0" if album.entries else "back")
    if favorites and not album.favorites_only:
        ui.notice("Use the star on a postcard to keep a favourite.")
    mix.varied(&"page",-9.)

func open_print(index:int) -> void:
    if album.select(index):
        if view!="print":screen("print","keep")
        mix.varied(&"swipe",-10.)
        ui.toast=""

func return_to_subject() -> void:
    if album.selected<0:return
    var entry:Dictionary=album.entries[album.selected]
    if not entry.known:return
    if entry.model:
        catalogue("collection")
        exhibit(entry.id)
    else:activate_order(entry.id,"garage")

func adjust(key:String,delta:int) -> void:
    if not profile.prefs.has(key):return
    if key=="assist" and journey:
        if journey.training:profile.prefs.assist=journey.d.steering_assist
        journey.training=false
    var before=profile.prefs[key]
    if before is bool:profile.prefs[key]=not before
    if before is int:profile.prefs[key]=posmod(int(before)+delta,Paper.LABELS[key].size())
    if before is float:profile.prefs[key]=clampf(snappedf(float(before)+delta*.05,.05),.0,1.)
    _settings()
    profile.save()
    mix.varied(&"press",-10.)
    if key=="camera":ui.camera_time=1.45

func slider(tag:String,x:float,done:=false) -> void:
    if not ui.buttons.has(tag):return
    var area:Rect2=ui.buttons[tag].grow(-9.)
    var key:=tag.get_slice(".",1)
    profile.prefs[key]=clampf(snappedf((x-area.position.x)/area.size.x,.01),.0,1.)
    _settings()
    if done:
        profile.save()
        mix.varied(&"tick",-11.)

func center_camera() -> void:
    if view=="photo":
        profile.safari.choice=-1
        journey.earth.portrait(Vector3.ZERO,false)
        journey.toggle_photo()
        journey.toggle_photo()
        journey.houses.scenery.focus(journey.camera.position,journey.camera)
    elif gallery:gallery.center()
    elif barn:
        barn.yaw=.0
        barn.pitch=.0
        barn.distance=1.
    mix.varied(&"press",-12.)

func settings_pages() -> int:
    return 3 if OS.has_feature("mobile") else 4

func flip(tag:String,delta:int) -> void:
    match tag:
        "zone":change_district(zone+delta)
        "wild_page":
            profile.safari.page=posmod(profile.safari.page+delta,profile.safari.TITLES.size())
            open_safari(false)
        "focus_subject":change_focus(delta)
        "album_page":
            album.page_step(delta)
            ui.wants="enlarge."+str(album.first)
            if ui.via_keys:ui.focus_item(ui.wants)
            mix.varied(&"page",-9.)
        "postcard":
            if album.entries:open_print(posmod(album.selected+delta,album.entries.size()))
        "page":turn_page(delta)
        "lesson":lesson=posmod(lesson+delta,3)
        "license":license_page=posmod(license_page+delta,licenses.size())
        "filter":change_filter(delta)
        "tools":parts_page(delta)
        "exhibit":exhibit(matches[posmod(matches.find(showing)+delta,matches.size())])
        "tab":settings_tab=posmod(settings_tab+delta,settings_pages())
        "song":
            var list:=Bank.SONGS.keys()
            mix.music(list[posmod(list.find(mix.song)+delta,list.size())])
    if tag in ["lesson","license","tab","song"]:mix.varied(&"page",-9.)

func navigate_book(delta:int) -> void:
    if view=="freight" and choosing_drive:return
    if view=="ticket" and calls.size()>1:
        turn_ticket(calls[posmod(calls.find(order_id)+delta,calls.size())])
        return
    var pages:={"jobs":"zone","help":"lesson","shelf":"page","collection":"page","freight":"page",
        "studio":"exhibit","shop":"tools","fleet":"tools","settings":"tab","credits":"song","licenses":"license",
        "album":"album_page","print":"postcard","wildlife":"wild_page","photo":"focus_subject"}
    if view in pages:flip(pages[view],delta)

func command(tag:String) -> void:
    if closed or shutter or not tag or view in ["splash","packing"]:return
    if profile and profile.counter.busy=="ad":
        if tag in ["skip_ad","back","cancel"]:
            profile.counter.cancel_ad()
            if not profile.counter.busy:mix.paused=false
        return
    if typing and tag!="search":edit_search(false)
    if tag.ends_with("+1") or tag.ends_with("-1"):
        flip(tag.left(-2),1 if tag.ends_with("+1") else -1)
        return
    var value:=tag.get_slice(".",1)
    var id:=int(value)
    match tag.get_slice(".",0):
        "normal_start":
            invitation={}
            command("start")
        "copy_race":
            if view!="paid" or not journey.race_link or qa:return
            if OS.has_feature("web"):
                var mail:=JavaScriptBridge.get_interface("CourierMail")
                if mail and not copying:
                    copying=true
                    mail.copy(journey.race_link)
            elif DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
                DisplayServer.clipboard_set(journey.race_link)
                ui.notice("Race link copied")
        "start":
            if view=="opening" and invitation:
                activate_order(invitation.id,"race",true)
            elif profile.scores.is_empty():activate_order(0,"garage",true) # first launch goes straight to the cake
            else:home()
            mix.play(&"ready",-8.)
        "back","cancel","apply":go_back()
        "quit":confirm("quit")
        "home":
            if view=="error":quit_now()
            else:home()
        "jobs":
            if view=="paid":zone=Board.page(journey.job.key) if journey.job.key<56 or journey.job.key>=3000 else clampi(int(journey.job.zone),0,6)
            jobs()
        "go","ticket":activate_order(order_id,"garage",tag=="go")
        "job":activate_order(id,view)
        "call":turn_ticket(id)
        "rush":start_rush()
        "daily":activate_order(Profile.daily_order(),"garage")
        "region":change_district(id)
        "random":draw_order()
        "freight","collection","shelf":catalogue(tag)
        "style":open_trays(true)
        "pick_drive":choose_drive(id)
        "search":
            if view=="freight" and choosing_drive:open_trays(false)
            edit_search(true)
        "clear":
            query=""
            refill()
        "cleared":
            new_only=not new_only
            refill()
            mix.varied(&"page",-9.)
        "switch":
            loan=not loan
            _order()
            _show_ticket()
        "drive":start_route()
        "modify","shop":bench()
        "cats":
            if view!="garage" or not barn.cats or not barn.cats.visible:return
            var n:int=ui.nearest_cat()
            if n<0 or barn.cats.wag[n]>.76:return
            barn.cats.scratch(n)
            mix.play(Room.Kittens.Milk.VOICES[n],-5.)
            mix.play(&"purr",-10.,[1.,1.12,.963][n])
        "fleet","cab":bench(true)
        "part":bench(false,value)
        "preview":preview(id)
        "preview_part":fit()
        "fit":fit()
        "buy_finish":
            if view=="shop" and part=="paint" and part_id==id:
                profile.counter.send("buy",id)
        "restore_paint","ad_privacy":
            if view=="shop" and part=="paint":
                profile.counter.send("restore" if tag=="restore_paint" else "privacy")
        "ad_tip":
            if view=="paid" and profile.counter.send("ad"):mix.paused=true
        "show":exhibit(id)
        "surprise":
            if matches:exhibit(matches.pick_random())
            else:deny("Try a different filter.")
        "take":activate_order(showing+1000,"studio")
        "demo":
            gallery.demo()
            mix.varied(&"latch",-12.)
        "plus","minus":orbit(Vector2.ZERO,-.14 if tag=="plus" else .14)
        "center":center_camera()
        "prize":prize(id)
        "settings":
            popup("settings","tab."+str(settings_tab))
            mix.varied(&"card",-8.)
        "help":
            lesson=0
            popup("help","lesson+1")
            mix.varied(&"page",-8.)
        "tab":
            if id<0 or id>=settings_pages():return
            settings_tab=id
            mix.varied(&"page",-8.)
        "opt","more","less","slider":adjust(value, -1 if tag.begins_with("less") else 1)
        "bind":
            capture_key=value
            ui.wants="cancel"
            mix.varied(&"press",-10.)
        "defaults":
            bindings.reset()
            ui.notice("Original keys restored")
        "credits":credits()
        "licenses":
            if licenses.is_empty():build_licenses()
            license_page=0
            popup("licenses","license+1")
        "photo":toggle_photo()
        "visit":
            if view!="paid" or not journey.visits.attraction:return
            toggle_photo()
            if view!="photo":return
            var guide=profile.safari
            for i in guide.nearby.size():
                if guide.nearby[i].get("title","")==journey.visits.attraction:
                    guide.choice=i-1
                    change_focus(1)
                    command("clockwork")
                    break
        "album":open_album()
        "wildlife":open_safari()
        "wild_shot":
            toggle_photo()
            if view=="photo":change_focus(1)
        "trail":
            if id not in profile.safari.MARKERS:return
            var job_id:=int(profile.safari.MARKERS[id][0])
            activate_order(job_id,"wildlife")
        "catch":change_focus(1)
        "clockwork":
            if view=="photo" and journey and journey.visits.shop:
                journey.visits.wind()
                mix.varied(&"latch",-8.)
        "enlarge":open_print(id)
        "favorites":open_album(not album.favorites_only)
        "keep":
            if album.selected<0:return
            var kept:=album.pin()
            profile.save()
            mix.varied(&"latch" if kept else &"back",-10.)
        "subject":return_to_subject()
        "download_print":
            if view!="print" or not OS.has_feature("web"):return
            var data:=album.selected_png()
            if data.is_empty():
                deny("This postcard is no longer available.")
                return
            var name_hint:String=album.entries[album.selected].name
            JavaScriptBridge.download_buffer(data,"Dont-Drop-It-"+name_hint,"image/png")
            mix.play(&"snap",-7.)
        "find_print":
            if view=="print" and OS.has_feature("ios"):
                ui.notice("Files  ›  On My iPhone  ›  Don’t Drop It!  ›  postcards",Paper.SEA,6.)
        "folder":
            var folder:=ProjectSettings.globalize_path(album.directory)
            if qa:return
            if DirAccess.make_dir_recursive_absolute(folder)!=OK or OS.shell_show_in_file_manager(folder,false)!=OK:
                ui.notice("Saved in "+folder,Paper.SEA,6.)
        "ledger":
            if view=="garage" and profile.medals(0)>0:
                ledger.open(profile,board)
                screen("ledger","offer."+str(ledger.pin) if ledger.pin>=0 else "back")
                mix.varied(&"page",-9.)
        "shuffle_goals":
            if view=="ledger":
                ledger.page=(ledger.page+1)%ledger.SHEETS
                mix.varied(&"page",-9.)
        "offer":
            if view!="ledger" or not value.is_valid_int():return
            var match_id:=ledger.order(id)
            if match_id<0 or profile.missions.done(id):return
            ledger.pin=id
            activate_order(match_id,"ledger")
        "letters":
            if view in ["paid","garage","album"]:
                if view=="paid":letter_id=journey.earnings.get("letter",-1)
                if not profile.has_letter(letter_id):
                    letter_id=clampi(int(board.all[order_id].zone),0,6)
                    for i in 7:
                        if profile.has_letter(i) and not profile.has_letter(letter_id):letter_id=i
                popup("letters","wind")
                mix.varied(&"page",-8.)
        "show_letter":
            if view=="letters" and id>=0 and id<7:
                letter_id=id
                ui.theatre.show_letter(id,profile.has_letter(id))
                mix.varied(&"card",-8.)
        "wind":
            if view=="letters":
                ui.theatre.wind()
                mix.varied(&"tick",-7.)
                if ui.theatre.opened:mix.windup(ui.theatre.district)
                else:mix.varied(&"bird",-8.)
        "stamps":
            if view in ["photo","album"]:
                popup("stamps","postage."+str(profile.postage) if profile.postage>=0 else "postage.auto")
                mix.varied(&"page",-9.)
        "postage":
            if view=="stamps" and profile.choose_stamp(-1 if value=="auto" else id):
                pop()
                if view=="photo":framed_print=true
                ui.wants="stamps"
                mix.varied(&"card",-8.)
        "stamp_photo":
            if view=="paid" and journey.earnings.get("district_stamp",-1)==id and profile.choose_stamp(id):
                framed_print=true
                toggle_photo()
                if view=="photo":
                    hide_ui=true
                    Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
        "invite":
            if view=="photo" and profile.all_letters():
                journey.invite(framed_print)
                mix.varied(&"bird" if journey.picture_side==1 else &"card",-11.)
        "frame_photo":
            if view=="photo":
                framed_print=not framed_print
                mix.varied(&"page",-9.)
        "snap":shutter_release()
        "hide":
            ui.toast=""
            hide_ui=true
            Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
        "pause":pause_game()
        "view":adjust("camera",1)
        "resume":resume()
        "leave":confirm("home")
        "skip":
            if view=="pause":resume()
            journey.skip()
        "payout":
            if view=="paid":ui.itemized=not ui.itemized
        "retry":
            if view=="pause":confirm("retry")
            else:start_route()
        "rescue","again":rescue()
        "guidance":
            if view!="crash" or journey.phase!=Journey.RECOVER:return
            stack.clear()
            mix.paused=false
            journey.guided_recovery()
            bindings.stop()
            ui.notice("Training for this delivery",Paper.SEA)
        "confirm":
            match confirm_for:
                "home":home()
                "quit":quit_now()
                "retry":start_route()
        "next":
            var last:=int(journey.job.key)
            if last==55:credits(true)
            elif last>=1000 and last<3000 and ticket_from not in ["garage","ledger"]:
                catalogue("freight",ticket_from=="freight")
            else:activate_order(profile.selected,"jobs",false,last)
        _:push_warning("Unhandled menu action "+tag)
