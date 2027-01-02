## Local prints, favourite postcards and the field guide.
extends "res://ui/gauges.gd"
const Prints:=preload("res://play/postcards.gd")

func _print_photo(pic:Texture2D,frame:Rect2,crop:=true) -> void:
    if not pic:return
    var size:=pic.get_size()
    var f:=frame.size/size
    if crop:
        var region:=frame.size/maxf(f.x,f.y)
        draw_texture_rect_region(pic,frame,Rect2((size-region)*.5,region))
    else:
        size*=minf(f.x,f.y)
        draw_texture_rect(pic,Rect2(frame.get_center()-size*.5,size),false)

func _album() -> void:
    var book:Prints=host.album
    var guide=host.profile.safari
    var count:=book.entries.size()
    var caption:="Photos from the road and the toy box"
    if count:
        var item:="favourite" if book.favorites_only else "postcard"
        caption="%d %s%s"%[count,item,"" if count==1 else "s"]
    shade(.67,TARMAC)
    section("Postcard album",caption)
    back("Garage")
    chip("letters",Vector2(319.,61.),Vector2(206.,66.),"Letters","mail",FOAM,INK,27)
    if own_window:chip("folder",Vector2(w-92.,61.),Vector2(131.,66.),"Folder","",FOAM,TARMAC,25,"Open folder")
    chip("stamps",Vector2(w-(297. if own_window else 155.),61.),Vector2(227.,66.),"Stamps   %d / 7"%host.profile.collected,"mail",FOAM,TARMAC,25)
    if not count:
        _blank_postcard()
        return
    var n:=mini(book.PER_PAGE,count-book.first)
    var columns:=2 if n in [2,4] else 3
    var rows:=ceili(n/float(columns))
    var pitch:=minf(1282.,w-52.)/columns
    var page:=floori(book.first/float(book.PER_PAGE))
    var shift:=_leaf(page,book.pages())*12.
    for i in n:
        var index:=book.first+i
        if n==1:
            _single_print(book,index,shift)
            break
        var row:=floori(i/float(columns))
        var span:=mini(columns,n-row*columns)
        var height:=272. if rows>1 else (415. if n==2 else 317.)
        var width:=minf(pitch-21.,height*1.92)
        var x:=(float(i%columns)-float(span-1)*.5)*pitch
        var y:=(float(row)-float(rows-1)*.5)*(height+23.)
        _pinned_print(book,index,home+shift+Vector2(x,y),Vector2(width,height))
    var y:=h-63.
    page_controls(Vector2(mid,y),286.,page,book.pages(),"album_page")
    chip("favorites",Vector2(178.,y),Vector2(288.,67.),"Show all" if book.favorites_only else "Favourites","star",BUTTER if book.favorites_only else FOAM,TARMAC,28)
    var safari:="Photo safari    %d / %d"%[guide.seen.size(),guide.MARKERS.size()]
    chip("wildlife",Vector2(w-214.,y),Vector2(364.,67.),safari,"photo",BUTTER,TARMAC,27)

## Red and blue slips around the long and short edges of the letter.
func _airmail(p:Vector2) -> void:
    var blue:=PackedVector2Array()
    var red:=PackedVector2Array()
    for s in [-1.,1.]:
        for i in 30:
            var at:=p+Vector2((float(i)-14.5)*37.,247.*s)
            var pair:=blue if i%2 else red
            pair.push_back(at-Vector2(7.,-5.))
            pair.push_back(at+Vector2(7.,-5.))
        for i in 12:
            var at:=p+Vector2(576.*s,(float(i)-5.5)*39.)
            var pair:=blue if i%2 else red
            pair.push_back(at-Vector2(5.,-7.))
            pair.push_back(at+Vector2(5.,-7.))
    draw_multiline(blue,Color("347895"),9.,true)
    draw_multiline(red,Color("ba5347"),9.,true)

func _blank_postcard() -> void:
    var origin:=home+Vector2(.0,12.)
    var letter:=Rect2(origin-Vector2(594.,266.),Vector2(1188.,532.))
    board(letter,23.,FOAM,CRUST,9.,false)
    _airmail(origin)
    var art:=origin-Vector2(281.,0.)
    turn(art,-.068)
    var panel:=Rect2(-230.,-167.,460.,334.)
    board(panel,7.,IVORY,EDGE,6.,false)
    soft(panel.grow(-14.),7.,Color("badde0"))
    dot(Vector2(111.,-71.),46.,Color("fdea9c"))
    pill(Vector2(-117.,-92.),Vector2(112.,25.),12.,IVORY)
    dot(Vector2(-120.,-107.),25.,IVORY)
    dot(Vector2(-152.,-100.),16.,IVORY)
    soft(Rect2(-216.,33.,432.,120.),8.,Color("89bd82"))
    stamp(1,Vector2(-23.,8.),Vector2(322.,258.))
    stamp(1028,Vector2(110.,82.),Vector2(100.,95.))
    button_pin(Vector2(0.,-153.),12.,RUST)
    begin_print()
    dash(origin+Vector2(-16.,-202.),origin+Vector2(-16.,202.),CRUST,2.,8.)
    var at:=origin+Vector2(268.,.0)
    symbol("mail",at-Vector2(.0,165.),30.,RUST,FOAM)
    text_at("Your first postcard",at-Vector2(0.,103.),43,TARMAC,.5,461.)
    var copy:="Use the camera in the toy box or pause a delivery to take a photo."
    paragraph(copy,at-Vector2(.0,47.),473.,25,UMBER,.5,1.26,true)
    chip("collection",at+Vector2(.0,70.),Vector2(345.,66.),"Pick a toy","cube",BUTTER,TARMAC,29)
    chip("wildlife",at+Vector2(.0,185.),Vector2(345.,64.),"Photo safari","photo",SEA,IVORY,28)

func _postmark(date:String,full:=false) -> String:
    const MONTHS:=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
    var month:String=MONTHS[clampi(int(date.substr(5,2))-1,0,11)]
    var stamp_date:="%d %s"%[int(date.substr(8,2)),month]
    if full:stamp_date+=" "+date.left(4)
    return stamp_date

func _thumbnail(book:Prints,index:int,box:Rect2,mount:=false) -> void:
    var pic:Texture2D=book.thumbs.get(index)
    if not pic:
        soft(box,4.,INK)
        if book.thumbs.has(index):text_at("Picture unavailable",box.get_center(),27,FOAM,.5,box.size.x-17.)
        else:symbol("camera",box.get_center(),32.,PAGE,INK)
        return
    if not mount:
        _print_photo(pic,box)
        return
    # Keep both portrait and wide photos intact on the full-size letter.
    var ratio:=box.size/pic.get_size()
    var dim:=pic.get_size()*minf(ratio.x,ratio.y)
    turn(box.get_center(),-.038)
    var picture:=Rect2(-dim*.5,dim)
    board(picture.grow(13.),7.,IVORY,EDGE,6.,false)
    _print_photo(pic,picture,false)
    button_pin(Vector2(0.,-dim.y*.5-6.),11.,RUST)
    begin_print()

func _single_print(book:Prints,index:int,shift:Vector2) -> void:
    var card:Dictionary=book.entries[index]
    var tag:="enlarge."+str(index)
    var box:=Rect2(home+shift-Vector2(594.,266.),Vector2(1188.,532.))
    var lit:=register(tag,box)
    var rise:=4. if down==tag else (-3. if lit else .0)
    box.position.y+=rise
    var p:=box.get_center()
    if lit:selected(box,24.)
    board(box,23.,FOAM,CRUST,9.-rise,false)
    _airmail(p)
    var frame:=Rect2(p-Vector2(537.,207.),Vector2(641.,414.))
    _thumbnail(book,index,frame,true)
    var at:=p+Vector2(339.,.0)
    var pinned:bool=host.profile.photos.get(card.name,false)
    var icon:="star" if pinned else ("cube" if card.model else "camera")
    symbol(icon,at-Vector2(0.,132.),36.,GOLD if pinned else SEA,FOAM)
    _small_caption(card.title,at-Vector2(.0,13.),39,383.,TARMAC)
    text_at(_postmark(card.date,true),at+Vector2(0.,44.),25,UMBER,.5,342.,true)
    var chip0:=at+Vector2(0.,135.)
    enamel(Rect2(chip0-Vector2(139.,35.),Vector2(278.,70.)),21.,BUTTER,Color("d46128"),5.,3.)
    symbol("eye",chip0-Vector2(91.,0.),21.,TARMAC,BUTTER)
    text_at("View photo",chip0+Vector2(20.,0.),31,TARMAC,.5,178.)

func _pinned_print(book:Prints,index:int,p:Vector2,dim:Vector2) -> void:
    var card:Dictionary=book.entries[index]
    var tag:="enlarge."+str(index)
    var area:=Rect2(p-dim*.5,dim)
    var lit:=register(tag,area)
    var rise:=3. if down==tag else (-5. if lit else .0)
    area.position.y+=rise
    if lit:selected(area,13.)
    board(area,11.,SUN if lit else FOAM,CRUST,5.-rise,false)
    var photo:=Rect2(area.position+Vector2(12.,12.),dim-Vector2(24.,80.))
    _thumbnail(book,index,photo)
    var mark:=Vector2(area.get_center().x,area.position.y+8.)
    button_pin(mark,10.,[RUST,SEA,PINE][index%3])
    if host.profile.photos.get(card.name,false):star(photo.position+Vector2(29.,28.),21.,BUTTER,COCOA)
    var date:=_postmark(card.date)
    var name_width:=dim.x-139.
    var y:=area.end.y-34.
    var label:String=card.title
    var offset:=13. if measure(label,26)>name_width*1.08 else .0
    _small_caption(label,Vector2(area.position.x+name_width*.5+17.,y+offset),26,name_width,TARMAC)
    text_at(date,Vector2(area.end.x-16.,y),22,UMBER,1.,83.,true)

func _safari() -> void:
    var guide=host.profile.safari
    var tally:=int(guide.seen.size())
    var total:=int(guide.MARKERS.size())
    var name0:String=guide.TITLES[guide.page]
    shade(.67,TARMAC)
    section("Photo safari","%s   •   %d of %d found"%[name0,tally,total])
    back("Album")
    cash(Vector2(w-192.,30.),host.profile.coins)
    var ids:Array=guide.MARKERS.keys()
    var pitch:=minf(432.,(w-55.)/3.)
    var origin:=home-Vector2(0.,19.)+_leaf(guide.page,guide.TITLES.size())*12.
    for i in guide.PER_PAGE:
        var id:=int(ids[i+guide.page*guide.PER_PAGE])
        var at:=origin+Vector2((i%3-1)*pitch,(floori(i/3.)-.5)*262.)
        _clue_card(id,at,Vector2(pitch-22.,243.))
    var tip:="Choose a subject. At the gold camera, press %s. Switch with [  ]."%host.key_name("photo")
    if host.is_pad():tip="Choose a subject. At the gold camera, open photo mode. Switch with the D-pad."
    elif host.touch():tip="Choose a subject. Tap the gold camera as you drive by, then save your photo."
    if host.profile.medals(0)==0:tip="Deliver the wedding cake to unlock gold camera prompts on the road."
    var width:=minf(w-120.,measure(tip,23,true)+48.)
    pill(Vector2(mid,h-126.),Vector2(width,46.),16.,TARMAC)
    text_at(tip,Vector2(mid,h-126.),23,IVORY,.5,width-27.,true)
    var y:=h-63.
    badge(Vector2(213.,y),"+%d per new photo"%guide.FEE,"coin",329.,TARMAC,IVORY,26)
    page_controls(Vector2(mid,y),284.,guide.page,guide.TITLES.size(),"wild_page")
    badge(Vector2(w-211.,y),"Set complete!" if tally==total else "+%d for the set"%guide.BONUS,"star",330.,PINE if tally==total else TARMAC,IVORY,26)

func _clue_card(id:int,p:Vector2,dim:Vector2) -> void:
    var guide=host.profile.safari
    var clue:Array=guide.MARKERS[id]
    var order:Dictionary=host.board.all[clue[0]]
    var done:bool=guide.seen.has(id)
    var available:bool=host.profile.available(order)
    var tag:="trail."+str(id)
    var area:=Rect2(p-dim*.5,dim)
    var hint:="Open ticket" if available else "Unlock "+str(Board.REGIONS[order.zone])+" at the job board"
    var lit:=register(tag,area,hint)
    var rise:=3. if down==tag else (-4. if lit else .0)
    area.position.y+=rise
    p.y+=rise
    if lit:selected(area,19.)
    var hue:=PINE if done else (SEA if available else STEEL)
    board(area,16.,Color("ffe699") if lit else FOAM,CRUST,5.-rise,false)
    var art:=Rect2(area.position+Vector2(10.,10.),dim-Vector2(20.,95.))
    _habitat(art,id,guide.page,available or done)
    var corner:=area.position+Vector2(43.,43.)
    dot(corner,24.,hue)
    var icon:="check" if done else ("photo" if available else "lock")
    symbol(icon,corner,16.,IVORY,hue)
    var job:="Job %02d"%(int(order.key)+1) if order.key<56 else "Freight"
    badge(Vector2(area.end.x-81.,corner.y),job,"",117.,hue,IVORY,22)
    text_at(host.board.label(id),Vector2(p.x,area.end.y-59.),29,TARMAC,.5,dim.x-36.)
    var place:String=clue[1] if available else Board.REGIONS[order.zone]
    text_at("Photographed" if done else place,Vector2(p.x,area.end.y-24.),23,hue,.5,dim.x-23.,true)

## Field notes have a different horizon in each chapter. Keep a patch
## of light sky around the portrait so a lock never covers its face.
func _habitat(box:Rect2,id:int,page:int,open:bool) -> void:
    var sky:Color=[Color("bde1d8"),Color("b9e4f0"),Color("fbe0ba")][page] if open else Color("d9d8d0")
    var ground:Color=[Color("83b477"),Color("6caabc"),Color("cd8c65")][page] if open else Color("aaa69a")
    soft(box,12.,sky)
    var base:=box.get_center()
    var bottom:=box.end.y
    var width:=box.size.x
    var offset:=box.position.x
    dot(base+Vector2(-97.,-10.),27.,Color("fff6cb") if open else PAGE)
    var ridge:=PackedVector2Array()
    for i in 24:
        var u:=float(i)/23.
        var y:=20.+sin(u*7.+float(id)*.17)*14.
        if page==1:y=21.+sin(u*31.+float(id)*.36)*3.
        if page==2:y=24.+absf(cos(u*9.+float(id)*1.17))*21.
        ridge.append(Vector2(offset+u*width,bottom-12.-y))
    ridge.append(box.end-Vector2(0.,11.))
    ridge.append(Vector2(offset,bottom-11.))
    draw_colored_polygon(ridge,ground)
    soft(Rect2(offset,bottom-18.,width,18.),8.,ground)
    var spot:=base+Vector2(.0,6.)
    stamp(id,spot,Vector2(189.,136.),Color.WHITE if open else Color(.72,.7,.69,.8))

func _enlargement() -> void:
    var book:Prints=host.album
    var i:=book.selected
    if i<0:return
    var card:Dictionary=book.entries[i]
    shade(1.,BLACK)
    if book.full:_print_photo(book.full,whole(),false)
    else:text_at("Picture unavailable",home,38,FOAM)
    if host.hide_ui:return
    fade(true,.26,.70)
    fade(false,.23,.72)
    back("Album")
    text_at(card.title,Vector2(mid,41.),38,IVORY,.5,w-786.,false,6,TARMAC)
    text_at(_postmark(card.date,true)+"    •    "+card.time.left(5),Vector2(mid,87.),24,FOAM,.5,447.,true,4,TARMAC)
    var pinned:bool=book.marked.get(card.name,false)==true
    chip("keep",Vector2(w-257.,62.),Vector2(237.,61.),"Starred" if pinned else "Favourite","star",BUTTER if pinned else FOAM,TARMAC,26)
    round_button("hide",Vector2(w-65.,62.),"eye","Hide controls",32.)
    if book.entries.size()>1:
        round_button("postcard-1",Vector2(66.,cy),"prev","Previous picture",34.)
        round_button("postcard+1",Vector2(w-66.,cy),"next","Next picture",34.)
        badge(Vector2(mid,h-64.),"%d / %d"%[i+1,book.entries.size()],"",169.,INK,FOAM,26)
    var corner:=Vector2(172.,h-64.)
    var size:=Vector2(278.,66.)
    if OS.has_feature("web"):
        if book.full:chip("download_print",corner,size,"Save PNG","mail",PAGE,TARMAC,27)
    elif OS.has_feature("ios"):
        chip("find_print",corner,size,"Where saved?","mail",PAGE,TARMAC,27)
    elif own_window:
        chip("folder",corner,size,"Open folder","mail",PAGE,TARMAC,27)
    if card.known:
        var title:="See toy" if card.model else "View delivery"
        chip("subject",Vector2(w-184.,h-64.),Vector2(301.,67.),title,"cube" if card.model else "road",BUTTER,TARMAC,27)

## Paper hinges leave a space for each future delivery. Uncollected
## districts can be seen in pencil but cannot be used on a print.
func _stamp_book() -> void:
    var profile:Profile=host.profile
    shade(.74)
    section("District stamps","One stamp per daily delivery    •    %d of 7"%profile.collected)
    back()
    var center:=home-Vector2(0.,1.)
    var binding:=Color("78433a")
    board(Rect2(center-Vector2(602.,288.),Vector2(1204.,576.)),25.,binding,Color("4d302b"),9.)
    for side in [-1.,1.]:
        var sheet:=center+Vector2(290.*side,.0)
        board(Rect2(sheet-Vector2(288.,273.),Vector2(576.,546.)),12.,FOAM,BISCUIT,6.)
        line(sheet-Vector2(260.,.0),sheet+Vector2(260.,.0),BISCUIT,2.)
    for y in [-218.,-156.,156.,218.]:
        var hole:=center+Vector2(.0,y)
        for side in [-1.,1.]:dot(hole+Vector2(28.*side,.0),9.,binding)
        pill(hole,Vector2(68.,11.),5.,GOLD)
        pill(hole-Vector2(.0,2.),Vector2(64.,4.),2.,BUTTER)
    for i in range(-1,7):
        var n:=i+1
        var at:=center+Vector2((n%4-1.5)*275.,(n/4-.5)*264.)
        var cell:=Rect2(at-Vector2(117.,117.),Vector2(234.,234.))
        var chosen:=profile.postage==i
        var valid:=i<profile.collected
        var lit:=valid and register("postage."+str(i) if i>=0 else "postage.auto",cell)
        if lit or chosen:soft(cell,16.,BUTTER if lit else Color("c4debf"))
        var title:String="Auto stamp" if i<0 else PLACE_NAMES[i]
        var art:=at-Vector2(.0,19.)
        if i<0:
            turn(art,-.065)
            board(Rect2(-77.,-82.,154.,164.),2.,IVORY,CRUST,5.)
            soft(Rect2(-70.,-75.,140.,150.),2.,Color("c9e0d9"))
            stamp(1,Vector2.ZERO,Vector2(132.,106.))
            symbol("photo",Vector2(41.,46.),22.,SEA,IVORY)
        elif valid:
            turn(art,[.031,-.046,.069,-.057,.04,-.036,.062][i],1.22)
            district_ink(i)
        else:
            soft(Rect2(art-Vector2(78.,82.),Vector2(156.,164.)),5.,Color("e8d9bd"))
            symbol("lock",art-Vector2(.0,22.),26.,NUT,FOAM)
            text_at("No. %d"%(i+1),art+Vector2(0.,34.),24,NUT,.5,130.,true)
            title=Board.REGIONS[i]
        begin_print()
        text_at(title,at+Vector2(.0,86.),27,TARMAC if valid else NUT,.5,217.)
        if chosen:
            dot(at+Vector2(78.,-82.),23.,PINE)
            symbol("check",at+Vector2(78.,-82.),14.,IVORY,PINE)
    var hint:="Choose a stamp for your postcards."
    if not profile.collected:hint="Finish a daily delivery to collect your first stamp."
    elif profile.collected<7:hint="Choose a stamp. Your collection stays with you if you miss a day."
    hint_line(hint,Vector2(mid,h-59.),1145.)
