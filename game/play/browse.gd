## Library, garage and freight list. Keeping the selected row separate from
## the paid build lets a player compare parts without committing the change.
extends "res://play/runtime.gd"

func catalogue(which:String,restore:=false) -> void:
    if not _new_home():return
    stack.clear()
    barn.rebuild(profile.build)
    barn.goto(Room.BOARD if which=="freight" else Room.BOOK)
    choosing_drive=false
    if not restore:
        drive_style=""
        query=""
        new_only=false
        page=0
        filter=0
        if which=="shelf" and profile.podium:page=floori((profile.podium-1325)/18.)
    screen(which,"")
    refill(true)
    mix.varied(&"drawer",-9.)

func open_trays(open:bool)->void:
    if view!="freight":return
    choosing_drive=open
    var preferred:=maxi(0,Board.Twist.Errands.TRAYS.find(drive_style))
    ui.wants="pick_drive."+str(preferred) if open else "style"
    if ui.via_keys:ui.focus_item(ui.wants)
    ui.queue_redraw()
    mix.varied(&"drawer",-9.)

func choose_drive(index:int)->void:
    if view!="freight" or not choosing_drive:return
    var trays:=Board.Twist.Errands.TRAYS
    if index<0 or index>trays.size():return
    drive_style=trays[index] if index<trays.size() else ""
    filter=0
    query=""
    new_only=false
    open_trays(false)
    refill()

func filter_name() -> String:
    if view=="freight":return CATEGORIES[filter]
    return "Everything" if filter==0 else Paper.Books[filter-1]

func _match(id:int,term:String) -> bool:
    var row:Dictionary=db.assets[id]
    if filter:
        if view=="collection":
            if str(row.book)!=db.books[filter-1].substr(3):return false
        elif filter==1:
            if id not in Board.SPECIAL:return false
        elif filter==2:
            if not id in Board.LIVESTOCK and id!=1021:return false
        elif row.family!=CATEGORIES[filter].to_lower():return false
    if term.is_empty():return true
    return term in board.label(id).to_lower() or term in "%04d"%id or term in str(row.family).replace("_"," ") or term in str(row.book)

func refill(keep:=false) -> void:
    matches=[]
    if not keep:page=0
    var term:=query.to_lower().strip_edges()
    if view=="freight":
        freight_done=0
        for job:Dictionary in board.display:
            if profile.medals(job.key):
                freight_done+=1
                if new_only:continue
            if drive_style and job.twist!=drive_style:continue
            var from_name:bool=not term.is_empty() and term in Board.Twist.Errands.label(job.twist).to_lower()
            if _match(job.cargo,"" if from_name else term):matches.append(int(job.key))
    elif view=="collection":
        for id:int in db.assets:
            if _match(id,term):matches.append(id)
    elif view=="shelf":matches=range(1325,1390)
    page=mini(maxi(0,ceili(float(matches.size())/capacity())-1),page)
    focus_list()

func capacity() -> int:
    return 12 if view=="freight" else 18

func focus_list() -> void:
    var stem:={"freight":"job.","collection":"show.","shelf":"prize."}
    var index:=page*capacity()
    var first_id:=int(matches[index]) if index<matches.size() else -1
    var current:=showing if view=="collection" else (profile.podium if view=="shelf" else order_id)
    var old:=matches.find(current)
    if old>=index and old<index+capacity():first_id=current
    ui.wants=str(stem[view])+str(first_id) if first_id>0 else "search"
    if ui.via_keys and not typing:ui.focus_item(ui.wants)
    ui.queue_redraw()

func turn_page(delta:int) -> void:
    var pages:=ceili(float(matches.size())/capacity())
    if pages<2:return
    page=posmod(page+delta,pages)
    focus_list()
    mix.varied(&"page",-9.)

func change_filter(delta:int) -> void:
    if view=="freight":drive_style=""
    filter=posmod(filter+delta,CATEGORIES.size() if view=="freight" else Paper.Books.size()+1)
    refill()
    mix.varied(&"card",-9.)

func change_district(id:int) -> void:
    zone=posmod(id,Board.REGIONS.size())
    ui.wants="job."+str(3000 if zone==Board.SPECIAL_PAGE else zone*8)
    if ui.via_keys:ui.focus_item(ui.wants)
    mix.varied(&"page",-8.)

func draw_order() -> void:
    var options:=[]
    if view=="jobs":
        for job:Dictionary in board.orders+board.specials:
            if profile.available(job) and Board.page(job.key)==zone:options.append(int(job.key))
    else:
        options=matches.duplicate()
    if options.is_empty():
        deny("Unlock this district first." if view=="jobs" else "Try a different filter.")
        return
    if options.size()>1:options.erase(order_id)
    var pick:int=options.pick_random()
    if view=="freight":page=floori(matches.find(pick)/12.)
    activate_order(pick,view)

func exhibit(id:int) -> void:
    if not matches.has(id):return
    if not gallery:
        _free_scene()
        db.trim()
        gallery=Gallery.new()
        scene=gallery
        add_child(gallery)
        gallery.install(db,profile.prefs.graphics)
        ui.veil=.4
    if not gallery.show_id(id):
        problem("Couldn’t display %04d. Check the model import."%id)
        return
    showing=id
    page=floori(matches.find(id)/18.)
    if view!="studio":screen("studio","demo")
    ui.wants="demo" if gallery.exhibit.action_label() else "exhibit+1"
    if ui.via_keys:ui.focus_item(ui.wants)
    mix.varied(&"swipe",-9.)

func prize_hint(id:int) -> String:
    if id in Profile.BONUS:
        return "Earn %d stars to unlock this prize."%Profile.NEEDED[Profile.BONUS.find(id)]
    for job:Dictionary in board.orders:
        if job.reward==id:return "Finish “%s” in %s."%[job.title,Board.REGIONS[job.zone]]
    return "Complete more jobs to earn this."

func prize(id:int) -> void:
    if not id in profile.prizes:
        deny(prize_hint(id))
        return
    profile.podium=id
    profile.save()
    if barn:barn.display_prize()
    ui.notice("%s is on display in the garage."%board.label(id))
    mix.varied(&"ding",-7.)

func bench(fleet:=false,key:="") -> void:
    if view not in ["shop","fleet"]:bench_from=view
    if not _new_home():return
    var truck:=int(profile.build.truck)
    slots=depot.categories(truck)+["paint"]
    if not key:key=saved_slot
    if key not in slots:key="spring"
    part="truck" if fleet else key
    if fleet:
        parts=Board.STOCK
    else:
        saved_slot=key
        parts=range(Rig.PAINTS.size() if profile.counter.active else profile.counter.FREE) if key=="paint" else depot.choices(truck,key)
    part_id=profile.build[part]
    part_page=floori(maxi(0,parts.find(part_id))/(9. if fleet else 6.))
    pack=profile.build.duplicate()
    if not barn.rebuild(pack):
        problem("Couldn’t restore the saved build.")
        return
    var dest:="fleet" if fleet else "shop"
    if view!=dest:
        barn.goto(Room.FLEET if fleet else Room.WORK)
        mix.varied(&"lift" if not fleet else &"drawer",-10.)
    else:
        mix.varied(&"drawer",-12.)
    screen(dest,"preview."+str(part_id))
    if not fleet:barn.service.watch(barn.vehicle,part,part_id)

func close_bench() -> void:
    if bench_from=="ticket":
        loan=false
        _order()
        _show_ticket()
    else:home()

func preview(id:int) -> void:
    if id not in parts:return
    var draft:=profile.build.duplicate()
    draft[part]=id
    if part=="truck" and profile.build.truck!=id:draft.rim=0
    if part=="trailer" and id:draft.rim=0
    if part=="rim" and id:draft.trailer=0
    if not barn.rebuild(draft):
        deny("This part doesn’t fit the selected vehicle.")
        return
    pack=draft
    part_id=id
    if view=="shop":
        if part=="paint":profile.counter.previewed(id)
        barn.service.watch(barn.vehicle,part,id)
    ui.wants="fit"
    if ui.via_keys:ui.focus_item("fit")
    mix.varied(&"latch",-14.)

func parts_page(step:int) -> void:
    var per:=9 if view=="fleet" else 6
    var pages:=ceili(float(parts.size())/per)
    if pages<2:return
    part_page=posmod(part_page+step,pages)
    ui.wants="preview."+str(parts[part_page*per])
    if ui.via_keys:ui.focus_item(ui.wants)
    mix.varied(&"drawer",-9.)

func cost() -> int:
    if part=="paint" or part_id in profile.owned or part_id in profile.prizes:return 0
    return depot.price(part_id)

func item_label(key:String,id:int) -> String:
    if key=="paint":return Rig.PAINTS[id]
    if not id and key!="rim":return "None"
    return depot.name_of(id)

func part_tip() -> String:
    if part=="charm" and part_id and part_id not in profile.prizes:return prize_hint(part_id)
    if part=="paint":
        var shop:=profile.counter
        if part_id<shop.FREE:return "Free paint. Change it any time."
        var label:String=shop.LABELS[(part_id-shop.FREE)/3]
        if shop.allows(part_id):return label+" pack   •   Owned"
        return label+" pack   •   3 designs, one purchase"
    if part=="truck":
        if part_id==140:return "Choose a deck, motor and tyres in the workshop."
        if part_id==1:return "Add a trailer, roof gear or dashboard charm."
        var fit:=depot.resolve(board.all[order_id],pack)
        return "Needs a loaner for this job." if fit.loan else "Ready for the selected delivery."
    if part_id in Depot.HINTS:return Depot.HINTS[part_id]
    if not part_id:return "Restore the original wheels." if part=="rim" else "Leave this mount empty."
    return {"plaque":"Mounts on Bluebell’s hood.","charm":"Display your keepsake in the cab.",
        "top":"Fits the roof of the pickup.","trailer":"Attaches to the hitch and uses stock tyres.",
        "rim":"Uses the factory hitch with no trailer.","bed":"Sets the size of the loading deck."}.get(part,"Drag onto the blue dot to fit.")

func fit() -> void:
    if part=="paint" and not profile.counter.allows(part_id):
        ui.notice("Use the price button to buy this pack.")
        return
    if profile.build[part]==part_id:
        close_bench()
        return
    var price:=cost()
    if part=="charm" and part_id and part_id not in profile.prizes:
        deny(prize_hint(part_id))
        return
    if price>profile.coins:
        deny("Earn %d more coins to buy this."%(price-profile.coins))
        return
    if not profile.purchase(part,part_id):
        deny("Couldn’t fit this part.")
        return
    mix.varied(&"buy" if price else &"socket",-7.)
    if view=="shop":barn.service.bolt()
    var where:=ui.preview_focus if view=="shop" else Vector2(ui.mid,ui.cy-29.)
    if profile.prefs.shake>.15:ui.twinkle(where,11)
    ui.notice("Fitted   "+item_label(part,part_id) if part_id or part=="paint" else "Original fit restored")
    ui.wants="fit"
    if ui.via_keys:ui.focus_item("fit")

func mount_point() -> Vector2:
    var rig:=barn.vehicle
    var pos:=Vector3(0,rig.height*.55,rig.rear*.54)
    var aim:=rig.to_global(pos)
    match part:
        "tire","rim","spring":
            var best:=INF
            for wheel in rig.wheel_groups:
                var point:Vector3=wheel.node.global_position
                var dist:=point.distance_squared_to(barn.camera.global_position)
                if dist<best:
                    best=dist
                    aim=point
            if part=="spring":aim+=Vector3.UP*.25
        "plaque","top":
            aim=rig.to_global(Vector3(0,rig.height*(.61 if part=="plaque" else .96),rig.front*(.89 if part=="plaque" else .4)))
            if rig.accessory.has(part_id):aim=rig.accessory[part_id].global_position
        "charm","engine":
            aim=rig.to_global(Vector3(0,rig.height*(.69 if part=="charm" else .39),rig.front*.58))
        "trailer":
            aim=rig.to_global(Vector3(0,.48,rig.rear*.71))
        "paint":
            aim=rig.to_global(Vector3(0,rig.height*.76,rig.front*.32))
    if barn.service.pointer:aim=barn.service.mount()
    var point:=ui.to_page(barn.camera.unproject_position(aim))
    return Vector2(clampf(point.x,173.,ui.w-173.),clampf(point.y,148.,ui.h-335.))
