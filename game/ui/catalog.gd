## The freight and toy catalogues share a search field and page grid.
## Garage prizes have their own shelf.
extends "res://ui/jobs.gd"

func _manifest() -> void:
    _index(true)

func _catalog() -> void:
    _index(false)

func _index(freight:bool) -> void:
    var player:Profile=host.profile
    var total:int=host.matches.size()
    var board_ink:=SEA if freight else STEEL
    var base:=home+Vector2(0.,8.)
    var cover:=Rect2(base-Vector2(617.,294.),Vector2(1234.,588.))
    var band:=base-Vector2(0.,236.)
    shade(.58)
    section("Freight board" if freight else "The toy box",
        "Pick any cargo to deliver" if freight else "Pick a toy to spin it around")
    back("Jobs" if freight else "Garage")
    if freight:cash(Vector2(w-192.,29.),player.coins,164.)
    board(cover,24.,board_ink,board_ink.darkened(.34),9.)
    var group:String=host.filter_name()
    var count:="%d / %d delivered"%[host.freight_done,host.board.extra.size()] if freight else number(total)+(" toy" if total==1 else " toys")
    badge(band-Vector2(448.,0.),count,"check" if freight else "cube",282.,TARMAC,IVORY,25)
    round_button("filter-1",band-Vector2(223.,0.),"prev","Previous group",34.)
    round_button("filter+1",band+Vector2(223.,0.),"next","Next group",34.)
    text_at(group,band,33,IVORY,.5,355.)
    _find(Rect2(band+Vector2(294.,-31.),Vector2(295.,62.)))
    var cols:=4 if freight else 6
    var box:=Rect2(base-Vector2(600.,184.),Vector2(1200.,462.))
    inset(box.grow(7.),18.,board_ink.darkened(.27))
    var bottom:=base+Vector2(0.,344.)
    var pages:=ceili(total/float(host.capacity()))
    box.position+=_leaf(host.page,pages)*10.
    _index_grid(box,cols,freight)
    page_controls(bottom,239.,host.page,pages)
    if total>1:chip("random" if freight else "surprise",bottom+Vector2(459.,0.),Vector2(289.,68.),"Surprise me","star",BUTTER,COCOA,28)
    if freight:
        chip("cleared",bottom-Vector2(459.,0.),Vector2(289.,68.),"New jobs" if not host.new_only else "Show all","check",PINE if host.new_only else FOAM,IVORY if host.new_only else COCOA,28)
    else:chip("shelf",bottom-Vector2(459.,0.),Vector2(289.,68.),"Prizes","cup",FOAM,COCOA,28)

func _find(area:Rect2) -> void:
    var query:String=host.query
    var hit:=area
    if query:hit.size.x-=93.
    var lit:=register("search",hit)
    var inner:=area.get_center().y
    if lit or host.typing:selected(hit,16.)
    inset(hit,16.,IVORY if lit or host.typing else FOAM)
    symbol("search",Vector2(area.position.x+29.,inner),18.,UMBER,FOAM)
    var room:=hit.size.x-65.
    var cap:=query
    if not host.typing and not cap:cap="Search"
    elif measure(cap,24,true)>room-8.:
        # Keep the newest letters and the insertion point legible, even
        # when a pasted search fills the 36-character keyboard field.
        cap=cap.right(16)
        while cap.length()>1 and measure("…"+cap,24,true)>room-8.:cap=cap.right(-1)
        cap="…"+cap
    var start:=Vector2(hit.position.x+54.,inner)
    text_at(cap,start,24,TARMAC if query else UMBER,.0,room,true)
    if host.typing and fmod(tm,1.)<.5:
        var x:=start.x+measure(cap,24,true)+3.
        line(Vector2(x,inner-14.),Vector2(x,inner+13.),TARMAC,3.)
    if query:round_button("clear",area.get_center()+Vector2(area.size.x*.5-29.,0.),"close","Clear search",29.,RUST,IVORY)

func _index_grid(box:Rect2,cols:int,freight:bool) -> void:
    var cell:=box.size/Vector2(cols,3.)
    if host.matches.is_empty():
        var center:=box.get_center()
        var words:="All delivered!" if freight and host.new_only and not host.query else "No matches"
        var help:="Choose “Show all” to go again." if words=="All delivered!" else "Try another group or shorten your search."
        text_at(words,center-Vector2(0.,19.),45,IVORY)
        text_at(help,center+Vector2(0.,40.),25,IVORY,.5,791.,true)
        return
    if host.matches.size()-host.page*host.capacity()==1:
        _featured(box.get_center(),freight)
        return
    for i in host.capacity():
        var k:int=host.page*host.capacity()+i
        if k>=host.matches.size():break
        var id:=int(host.matches[k])
        var item:Dictionary=host.board.all[id] if freight else {}
        var cargo:=int(item.cargo) if freight else id
        var tag:=("job." if freight else "show.")+str(id)
        var at:=box.position+cell*Vector2(i%cols,i/cols)
        var card:=Rect2(at,cell).grow(-6.)
        var lit:=register(tag,card)
        var p:=card.get_center()
        var rise:=2. if down==tag else -3. if lit else .0
        p.y+=rise
        card.position.y+=rise
        if lit:selected(card,12.)
        board(card,12.,IVORY if lit else FOAM,CRUST,3.-rise,false)
        var label:String=host.board.label(cargo)
        var words:=_small_caption(label,p+Vector2(0.,card.size.y*.5-22.),26 if freight else 22,card.size.x-17.,TARMAC)
        var h0:=card.size.y-(40. if words==1 else 62.)
        stamp(cargo,p-Vector2(0.,(card.size.y-h0)*.5-3.),Vector2(card.size.x*.72,h0))
        if freight:
            var medals:int=host.profile.medals(id)
            if medals:stars(card.position+Vector2(51.,25.),medals,12.,3.)
            else:
                coin(card.position+Vector2(24.,23.),15.)
                text_at(str(item.pay)+"+",card.position+Vector2(42.,23.),21,COCOA,.0,67.)
        else:
            text_at("%04d"%id,card.position+Vector2(11.,17.),19,UMBER,.0,54.)
            if id in host.profile.prizes:print_tile(Tile.WON,Vector2(card.end.x-21.,card.position.y+20.),14.)

# With one result, the whole ticket opens it. Leave the search and
# group controls in place so changing a query keeps the same gesture.
func _featured(p:Vector2,freight:bool) -> void:
    var id:=int(host.matches[host.page*host.capacity()])
    var order:Dictionary=host.board.all[id] if freight else {}
    var cargo:=int(order.cargo) if freight else id
    var tag:=("job." if freight else "show.")+str(id)
    var area:=Rect2(p-Vector2(352.,159.),Vector2(704.,318.))
    var lit:=register(tag,area)
    var rise:=3. if down==tag else (-3. if lit else .0)
    area.position.y+=rise
    p.y+=rise
    if lit:selected(area,23.)
    board(area,23.,IVORY if lit else FOAM,CRUST,6.-rise)
    var portrait:=p-Vector2(196.,0.)
    dot(portrait,127.,BISCUIT)
    dot(portrait,121.,PAGE)
    stamp(cargo,portrait,Vector2(267.,229.))
    dash(p-Vector2(43.,127.),p-Vector2(43.,-127.),CRUST,2.,8.)
    var center:=p+Vector2(153.,.0)
    var group:=str(host.db.assets[cargo].book).capitalize()
    if freight:group=Board.REGIONS[order.zone]
    text_at("%04d   •   %s"%[cargo,group],center-Vector2(0.,100.),23,UMBER,.5,344.,true)
    var caption:=str(host.board.label(cargo))
    var y:=.0 if measure(caption,38)>358. else -22.
    _small_caption(caption,center+Vector2(.0,y),38,333.,TARMAC)
    var cta:=center+Vector2(.0,87.)
    enamel(Rect2(cta-Vector2(128.,32.),Vector2(256.,64.)),18.,BUTTER,Color("d46128"),5.,3.)
    symbol("play",cta-Vector2(88.,.0),19.,TARMAC,BUTTER)
    text_at("Open job" if freight else "View toy",cta+Vector2(17.,.0),32,TARMAC,.5,152.)

# Two lines keep long toy names legible on small phones. Start at
# the lower baseline, then reserve a little less room for the art.
func _small_caption(label:String,p:Vector2,sz:int,width:float,ink:Color) -> int:
    var whole_width:=measure(label,sz)
    if whole_width>width*1.08:
        var split:=-1
        var best:=whole_width
        for i in label.length():
            if label[i]!=" ":continue
            var span:=maxf(measure(label.left(i),sz),measure(label.substr(i+1),sz))
            if span<best:
                best=span
                split=i
        if split>0:
            text_at(label.left(split),p-Vector2(0.,sz+1.),sz,ink,.5,width)
            text_at(label.substr(split+1),p,sz,ink,.5,width)
            return 2
    text_at(label,p,sz,ink,.5,width)
    return 1

func _shelf() -> void:
    var player:Profile=host.profile
    var base:=home+Vector2(0.,8.)
    shade(.56)
    if host.ui.toast:
        fade(true,.26,.52)
        text_at("Garage prizes",Vector2(mid,33.),41,IVORY,.5,w-494.,false,7,COCOA)
    else:section("Garage prizes","Earn them on deliveries and choose one to display")
    back("Garage")
    badge(Vector2(w-123.,53.),"%d / %d"%[player.prizes.size(),host.matches.size()],"cup",192.,TARMAC,IVORY,27)
    var frame:=Rect2(base-Vector2(620.,294.),Vector2(1240.,588.))
    board(frame,22.,NUT,COCOA,9.)
    var capacity:=int(host.capacity())
    var arriving:=_leaf(host.page,ceili(host.matches.size()/float(capacity)))*9.
    for row in 3:
        var plank:=frame.position+Vector2(17.,185.+row*187.)
        inset(Rect2(plank-Vector2(0.,169.),Vector2(1206.,170.)),12.,Color("653b2e"))
        for col in 6:
            var offset:=int(host.page)*capacity+row*6+col
            if offset>=host.matches.size():break
            var id:=int(host.matches[offset])
            var owned:=id in player.prizes
            var at:=plank+arriving+Vector2(102.+col*200.,-85.)
            var slot:=Rect2(at-Vector2(95.,80.),Vector2(190.,160.))
            var tag:="prize."+str(id)
            var lit:=register(tag,slot)
            var mark:=player.podium==id
            var shade0:=Color("543124")
            if lit:selected(slot.grow(-5.),14.)
            if owned or lit:soft(slot.grow(-5.),14.,shade0 if not mark else Color("285e4c"))
            var words:=_small_caption(host.board.label(id),at+Vector2(0.,54.),22,171.,IVORY if owned or lit else PAGE)
            var room:=109. if words==1 else 88.
            var anchor:=at+Vector2(0.,room*.5-71.)
            stamp(id,anchor,Vector2(154.,room),Color.WHITE if owned else Color(.61,.46,.38,.52))
            if mark:
                dot(at+Vector2(66.,-49.),17.,BUTTER)
                symbol("check",at+Vector2(66.,-49.),12.,TARMAC,BUTTER)
            elif not owned:
                dot(anchor,24.,TARMAC)
                symbol("lock",anchor,15.,PAGE,TARMAC)
        board(Rect2(plank-Vector2(6.,1.),Vector2(1218.,14.)),5.,EDGE,UMBER,5.,false)
        for side in [-1.,1.]:
            var peg:=Vector2(mid+583.*side,plank.y+6.)
            dot(peg,5.,UMBER)
            dot(peg-Vector2(0.,1.),3.,BISCUIT)
    var bottom:=base+Vector2(0.,344.)
    page_controls(bottom,239.,host.page,ceili(host.matches.size()/float(capacity)))
    chip("collection",bottom+Vector2(459.,0.),Vector2(289.,68.),"Toy box","cube",FOAM,COCOA,28)
    var footer:="Select a lock for its clue"
    if player.podium:footer=host.board.label(player.podium)+" on display"
    badge(bottom-Vector2(418.,0.),footer,"cup",386.,TARMAC,IVORY,23)
