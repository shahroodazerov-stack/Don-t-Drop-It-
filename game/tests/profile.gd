extends SceneTree
const Depot := preload("res://play/depot.gd")
const Bindings := preload("res://play/bindings.gd")
const Orders := preload("res://play/dispatch.gd")
const Profile := preload("res://play/profile.gd")
const Library := preload("res://inspection/library.gd")
var errors := 0
var checks := 0
func verify(ok: bool, reason: String) -> void:
    checks += 1
    if not ok:
        push_error(reason)
        errors += 1

func _init() -> void:
    var library := Library.new()
    var garage := Depot.new(library)
    var board := Orders.new(library,garage)
    var profile := Profile.new(garage,"")
    verify(profile.open(0) and not profile.open(1), "First episode")
    verify(not profile.available(board.orders[7]),"Long haul")
    verify(profile.purchase("spring",46) and profile.coins==400,"Paid part")
    verify(not profile.purchase("spring",56),"Overdraw")
    verify(not profile.purchase("charm",1372),"Locked charm")
    verify(not profile.purchase("truck",1105),"Wrong item")
    verify(profile.purchase("spring",46) and profile.coins==400,"Pay once")
    verify(profile.purchase("trailer",86),"Tow")
    verify(profile.purchase("rim",25) and not profile.build.trailer,"Stock suspension")
    for trip in board.orders:
        var prior := profile.coins
        verify(profile.available(trip), "Dead end " + trip.title)
        var note := profile.record(trip, {"stars":3,"time":61.24,"distance":423.,"chain":8,"picked":8,"health":98.})
        verify(note.old_time==INF and not note.best,"No prior finish")
        verify(profile.medals(trip.key)==3 and note.cash+note.goal_bonus+note.rank_bonus+prior==profile.coins,trip.title)
        # The five handmade jobs come straight after the first one.
        verify(profile.next_order(trip.key) == (3000 if trip.key==0 else (trip.key+1)%56) or trip.key==55,"Next delivery")
        if trip.key==0:
            for special in board.specials: profile.record(special,{"stars":3,"time":61.24,"distance":423.,"chain":0,"picked":0,"health":98.,"tip":120})
        verify((note.opened != -1) == (trip.key%8 == 3 and trip.zone<6),"New region")
        verify((trip.key==55)==note.ending,"One ending")
    verify(profile.finished and profile.prizes.size()==65 and profile.stars()==168, "All stars")
    verify(profile.purchase("charm",1372),"Earned charm")
    var second := profile.record(board.orders[55], {"stars":1,"time":39.,"distance":430.,"chain":1,"picked":1,"health":35.})
    verify(second.old_time==61.24,"Receipt compares to the previous record")
    verify(not second.ending and not second.first and second.best and second.prizes.is_empty(),"Replay")
    verify(profile.scores[55].stars==3 and profile.scores[55].time==39. and profile.scores[55].best==98.,"Best scores")
    var temp := "user://qa_profile_%s.cfg" % OS.get_process_id()
    profile.path = temp
    verify(profile.save(),"First save")
    for i in 2:
        var another := Profile.new(garage,temp)
        another.read()
        verify(another.owned==profile.owned and another.prizes==profile.prizes,"Stored items")
        verify(another.scores==profile.scores and another.build==profile.build,"Stored progress")
        if i==0:
            verify(profile.save(),"Second save")
            var damage := FileAccess.open(temp,FileAccess.WRITE)
            damage.store_string("[valley]\nversion=0\n")
            damage.close()
        else:
            verify(another.save_problem.begins_with("Recovered"), "Backup on disk")
    # Even a syntactically valid partial save (version and coins only) must
    # not replace the intact backup following another interrupted write.
    var partial:=ConfigFile.new()
    partial.set_value("valley","version",Profile.VERSION)
    partial.set_value("valley","coins",1)
    partial.save(temp)
    var recovered:=Profile.new(garage,temp)
    recovered.read()
    verify(recovered.save_problem.begins_with("Recovered"),"partial file")
    verify(recovered.scores==profile.scores and recovered.coins==profile.coins,"fallback progress")
    recovered.prefs.unit=-14
    recovered.prefs.swivel=738
    recovered.keys={"gas":KEY_D,"horn":[]}
    recovered.pace={"broken":PackedFloat32Array([.0,3.,1.]),"ok":PackedFloat32Array([.0,.2,1.])}
    verify(recovered.save(),"save over recovered progress")
    var clean:=Profile.new(garage,temp)
    clean.read()
    var map:=Bindings.new(clean)
    verify(clean.prefs.unit==0 and clean.prefs.swivel==2,"options range")
    verify(clean.pace.keys()==["ok"],"ignore broken split")
    verify(map.assigned==Bindings.DEFAULT,"damaged controls reset")
    verify(map.remap("brake",KEY_W) and map.assigned.gas==KEY_S,"exchange keys")
    verify(not map.remap("pause",KEY_S),"preserve escape")
    var again:=Profile.new(garage,temp)
    again.read()
    verify(Bindings.new(again).assigned==map.assigned,"custom controls retained")
    verify(again.scores==profile.scores and again.build==profile.build,"preserve progress after invalid options")
    # An old unmarked save still opens. New saves can detect a write cut
    # immediately after the truck number, before any of the fitted parts.
    var legacy:=ConfigFile.new()
    legacy.load(temp)
    if legacy.has_section_key("valley","revision"):legacy.erase_section_key("valley","revision")
    if legacy.has_section("end"):legacy.erase_section("end")
    legacy.save(temp)
    var imported:=Profile.new(garage,temp)
    imported.read()
    verify(imported.save_problem.is_empty() and imported.build==again.build,"Existing career")
    imported.build.paint=6
    verify(imported.save(),"New paint")
    var good:=FileAccess.get_file_as_string(temp)
    imported.coins+=135
    imported.build.paint=3
    verify(imported.save(),"A later journey")
    var fresh:=FileAccess.get_file_as_string(temp)
    var cut:=fresh.find("\n",fresh.find("truck=",fresh.find("[garage]")))
    var stub:=FileAccess.open(temp,FileAccess.WRITE)
    stub.store_string(fresh.left(cut+1))
    stub.close()
    var interrupted:=Profile.new(garage,temp)
    interrupted.read()
    verify(interrupted.save_problem.begins_with("Recovered"),"Detect a cut after truck")
    verify(interrupted.build.paint==6 and interrupted.coins==imported.coins-135,"Keep a whole earlier garage")
    # Another failed attempt can change the notice. It must not change
    # which file is safe to rotate into the backup slot.
    interrupted.save_problem="Couldn’t save. Check free space and folder permissions."
    verify(interrupted.save(),"Retry after an error")
    verify(good==FileAccess.get_file_as_string(temp+".previous"),"Preserve the intact backup")
    # Simulate suspension after rotating the old file but before the new
    # verified sibling has acquired its final name.
    DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
    var pending:=FileAccess.open(temp+".write",FileAccess.WRITE)
    pending.store_string(fresh)
    pending.close()
    var resumed:=Profile.new(garage,temp)
    resumed.read()
    verify(resumed.coins==imported.coins and resumed.build.paint==3,"Recover the completed write")
    verify(FileAccess.file_exists(temp) and not FileAccess.file_exists(temp+".write"),"Finish the interrupted rename")
    verify(resumed.save(),"Save after suspension")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
    pending=FileAccess.open(temp+".write",FileAccess.WRITE)
    pending.store_string(fresh.left(cut+1))
    pending.close()
    var short_write:=Profile.new(garage,temp)
    short_write.read()
    verify(short_write.build.paint==6,"Ignore a partial write during recovery")
    for suffix in ["", ".previous", ".write"]:
        if not FileAccess.file_exists(temp+suffix):continue
        DirAccess.remove_absolute(ProjectSettings.globalize_path(temp+suffix))
    print("Route and save checks ",checks,". Errors ",errors)
    quit(1 if errors else 0)
