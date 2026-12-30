## Horizontal parts drawer. A tap previews a build using the real assembled
## vehicle. A second action pays and fits it. Drag to the marked mount to fit.
extends "res://ui/jobs.gd"

func _bench() -> void:
    var fleet:=view=="fleet"
    var courier:Profile=host.profile
    var key:String=host.part
    var id:=int(host.part_id)
    var car:int=courier.build.truck
    var options:Array=host.slots
    var preview:Dictionary=host.barn.preview
    var price:int=host.cost()
    var installed:bool=courier.build[key]==id
    var available:=id==0 or key!="charm" or id in courier.prizes
    var title:String=Rig.PAINTS[id] if key=="paint" else host.depot.name_of(id)
    var ready:bool=price<=courier.coins
    var caption:=title
    if id==0 and key not in ["rim","paint","truck","tire"]: caption="None"
    if key=="truck" and id==1:caption="Bluebell"
    fade(true,.18,.32)
    fade(false,.28,.31)
    back("Job" if host.bench_from=="ticket" else "Garage",Vector2(109.,51.))
    cash(Vector2(w-176,26),courier.coins)
    var cols:=9 if fleet else 6
    var index:int=host.part_page
    var chosen:=int(host.part_id)
    var list:Array=host.parts
    var seen:=ceili(float(list.size())/cols)
    var p:=Vector2(mid,h-106.)
    if not fleet:
        var width:=minf(108.,(w-427.)/options.size())
        var left:=mid-(options.size()-1)*width*.5
        for n in options.size():
            var slot:String=options[n]
            var active:=key==slot
            var area:=Rect2(Vector2(left+width*n,50.)-Vector2((width-6.)*.5,26.),Vector2(width-6.,52.))
            var tag:="part."+slot
            var lit:=register(tag,area)
            var face:=SUN if active else (IVORY if lit else FOAM)
            if lit:selected(area,14.)
            board(area,15.,face,CRUST if active else NUT,4.3)
            text_at(Depot.NAMES[slot],area.get_center(),21,COCOA,.5,width-19.)
        var target:Vector2=host.mount_point()/ui_scale
        var drop:Rect2=Rect2(target-Vector2(67.,62.),Vector2(134.,124.))
        preview_focus=target
        var service=host.barn.service
        if service.pointer and service.pointer.visible and not host.drag and service.stage==1.:
            var display:=Vector2(w*.822,h*.353)
            var rim:=h*(.174 if key=="spring" else .151)
            var source:=Rect2(display-Vector2.ONE*rim,Vector2.ONE*rim*2.)
            if register("preview_part."+str(id),source,""):arc(display,rim+.7,.0,TAU,trim(FOAM,.79),2.5)
            var vector:=target-display
            if vector.length()>rim+46.:
                dash(display+vector.normalized()*rim,target-vector.normalized()*22.,trim(COCOA,.73),6.,13.)
                dash(display+vector.normalized()*rim,target-vector.normalized()*22.,FOAM,2.8,13.)
            if not installed:
                hint_line("Drag to fit",display+Vector2(.0,rim+22.))
        if not installed and key!="paint" and not host.drag and host.barn.arrival>.35:
            var glow:=.5+.5*sin(tm*3.9)
            arc(target,17.+glow*7.,.0,TAU,trim(SKY,.79-glow*.54),3.4)
            dot(target,11.5,trim(INK,.79))
            dot(target,7.,SKY)
            dot(target,4.1,IVORY)
        if host.drag:
            var fits:=drop.has_point(point)
            var energy:=SKY if not fits else MINT
            arc(target,39.,.0,TAU,trim(INK,.72),9.)
            arc(target,39.,.0,TAU,energy,5.)
            dash(target,point,FOAM,3.,8.)
            dot(point,59.,trim(BLACK,.29))
            if key!="paint":stamp(id,point,Vector2(151,146))
            else:dot(point,32.,Rig.HUES[id])
    else:
        text_at("Vehicle shed",Vector2(mid,49.),43,IVORY,.5,700.,false,7,COCOA)
        var count:=0
        for item in Board.STOCK: count+=int(item in courier.owned)
        badge(Vector2(mid,102.),"%d of 25 owned"%count,"truck",215.,COCOA,FOAM,21)
    var group:=Depot.NAMES.get(key,"Chassis") as String
    var rail:=Rect2(p-Vector2(571.,84.),Vector2(1142.,168.))
    board(rail,32.,PAGE,CRUST,6.)
    var cell:=1074./cols
    var origin:=p.x-(cols-1)*cell*.5
    var selection:=p
    for offset in cols:
        var i:=index*cols+offset
        if i>=list.size():break
        var part_id:=int(list[i])
        var selected_id:bool=part_id==chosen
        var equipped:bool=courier.build[key]==part_id
        var owned:bool=part_id==0 or part_id in courier.owned or part_id in courier.prizes or key=="paint"
        var loc:=Vector2(origin+offset*cell,p.y)
        var dim:=Vector2(cell-9.,138.)
        var area:=Rect2(loc-dim*.5,dim)
        var tag:="preview."+str(part_id)
        var lit:=register(tag,area,"" if selected_id else host.item_label(key,part_id))
        if lit or selected_id:
            var focus_color:=SUN if selected_id else FOAM
            soft(area.grow(3.),21.,GOLD if selected_id else NUT)
            soft(area,20.,focus_color)
            soft(area.grow(-4.),17.,Color("ffeb9c") if selected_id else IVORY)
        elif offset>0:
            line(area.position+Vector2(-5,20),area.position+Vector2(-5,118),BISCUIT,2.)
        var dy:=-6. if selected_id or lit else 0.
        if selected_id:selection=loc
        if key=="paint":
            dot(loc-Vector2(0,7),42.,COCOA)
            if part_id:
                dot(loc-Vector2(0,8),39.,Rig.HUES[part_id])
                arc(loc-Vector2(0,9),31.,PI*1.26,PI*1.59,trim(IVORY,.76),5.6,true)
            else:
                dot(loc-Vector2(0,7),39.,FOAM)
                stamp(car,loc-Vector2(0,8),Vector2(75.,74.))
            text_at(Rig.PAINTS[part_id],loc+Vector2(.0,47.),17,COCOA,.5,cell-16.)
        elif part_id:
            stamp(part_id,loc+Vector2(0.,dy-(.0 if owned else 8.)),Vector2(cell-19.,122. if owned else 103.))
        else:
            symbol("undo",loc-Vector2(0,9),30.,UMBER,PAGE)
            text_at("Factory" if key=="rim" else "None",loc+Vector2(0,42.),20,UMBER)
        if equipped:
            var check:=area.position+Vector2(17.,18.)
            dot(check,14.,FOAM)
            dot(check,12.,PINE)
            symbol("check",check,9.,IVORY,PINE)
        elif not owned:
            if key=="charm":
                symbol("lock",loc+Vector2(0,45.),13.,NUT,PAGE)
            else:
                coin(loc+Vector2(-23.,47.),10.4)
                text_at(number(host.depot.price(part_id)),loc+Vector2(-6.,47.),19,COCOA,.0,56.)
    if seen>1:
        round_button("tools-1",p-Vector2(617.,0.),"prev","Previous parts",29.)
        round_button("tools+1",p+Vector2(617.,0.),"next","Next parts",29.)
        badge(p+Vector2(.0,82.),"%d / %d"%[index+1,seen],"",89.,COCOA,FOAM,18)
    var info_at:=p-Vector2(0,137.)
    var text:=host.part_tip() as String
    var width:=maxf(321.,minf(640.,maxf(measure(caption,31),measure(text,19,true))+49.))
    var panel:=Rect2(info_at-Vector2(width*.5,39.),Vector2(width,78.))
    board(panel,22.,FOAM,CRUST,4.)
    text_at(caption,info_at-Vector2(0.,12.5),30,COCOA,.5,width-27.)
    text_at(text,info_at+Vector2(0.,17.),18,UMBER,.5,width-27.,true)
    var toggle:=p+Vector2(450.,-137.)
    var command:="Choose" if fleet else "Fit part"
    if not available:command="How to earn"
    elif installed:command="Done"
    elif price>0:command="Buy   "+number(price)
    elif key=="paint":command="Repaint"
    elif not id:command="Remove" if key!="rim" else "Restore"
    var pict:="check" if not price else "plus"
    if not available:pict="lock"
    var gold:=not installed and available
    chip("fit",toggle,Vector2(229.,64.),command,pict,(YOLK if ready else FLAME) if gold else PINE,COCOA if gold and ready else IVORY,28)
    var other:=Vector2(p.x-450.,info_at.y)
    if fleet:chip("shop",other,Vector2(220.,57.),"Workshop","work",FOAM,COCOA,24)
    else:chip("fleet",other,Vector2(220.,57.),"Vehicles","truck",FOAM,COCOA,25)
    _ratings(preview)
    if not host.drag:
        round_button("center",Vector2(w-58.,h-244.),"again","Reset view",26.)

func _ratings(spec:Dictionary) -> void:
    var basic:Dictionary=host.depot.tune({"zone":int(host.zone),"cargo":0,"rain":false},spec)
    var upper:=Vector2(31.,131.)
    var simple:bool=not host.profile.prefs.guide
    if simple and view!="fleet":return
    var data:=[["Speed",float(basic.speed)/22.4],["Balance",float(basic.balance)*.54],["Grip",float(basic.grip)*.67]]
    var box:=Rect2(upper,Vector2(210.,182.))
    board(box,16.,INK,BLACK,3.)
    text_at(str(host.depot.name_of(spec.truck)),upper+Vector2(105.,24.),21,IVORY,.5,188.)
    for i in data.size():
        var p:=upper+Vector2(19.,55.+41.*i)
        var row:Array=data[i]
        var hue:Color=[SKY,SUN,MINT][i]
        text_at(row[0],p,17,FOAM,.0,.0,true)
        if i==0:
            var mph:bool=host.profile.prefs.unit==1
            text_at("%d "%roundi(float(basic.speed)*(2.237 if mph else 3.6))+("mph" if mph else "km/h"),p+Vector2(170.,.0),16,hue,1.,86.,true)
        bar(Rect2(p+Vector2(0,13),Vector2(172.,8.)),row[1],hue,COCOA,Color("693e29"))

func _shelf() -> void:
    shade(.65)
    var courier:Profile=host.profile
    var podium:=courier.podium
    var page:int=host.page
    section("Keepsakes","%d of 65   •   Finish career jobs and collect stars to fill the shelves."%courier.prizes.size())
    back("Garage")
    var p:=home
    var box:=Rect2(p-Vector2(547.,272.),Vector2(1094.,576.))
    board(box,27.,NUT,COCOA)
    var first:=page*18
    for row in 3:
        var up:=box.position.y+182.+row*179.
        inset(Rect2(box.position.x+18.,up-162.,box.size.x-36.,157.),14.,Color("76462d"))
        for n in 6:
            var id:=1325+first+row*6+n
            if id>1389:break
            var owned:=id in courier.prizes
            var pos:=Vector2(box.position.x+111.+n*174.,up-84.)
            var tag:="prize."+str(id)
            var lit:=register(tag,Rect2(pos-Vector2(83,76),Vector2(166,148)))
            if lit or podium==id:
                var glow:=Rect2(pos-Vector2(79,73),Vector2(158,147))
                soft(glow,16.,trim(SUN,.31 if lit else .16))
            stamp(id,pos-Vector2(0,11.),Vector2(149.,116.),CHALK if owned else Color(.31,.21,.17,.87))
            if podium==id:star(pos+Vector2(57.,-48.),13.,SUN,COCOA,.166)
            if not owned:symbol("lock",pos-Vector2(0.,16.),15.,BISCUIT,COCOA)
            text_at(host.board.label(id),pos+Vector2(0,50),17,IVORY if owned else BISCUIT,.5,156.)
        board(Rect2(box.position.x+11.,up-4.,box.size.x-22.,13.),4.,CRUST,UMBER,5.,false)
    page_controls(p+Vector2(0.,357.),164.,page,4,"page")
    chip("collection",p+Vector2(406.,356.),Vector2(265.,53.),"All models","cube",FOAM,COCOA,24)
    text_at("Pick a prize for the garage",p+Vector2(-344.,356.),21,IVORY,.5,416.,true,4,COCOA)

func _catalog() -> void:
    shade(.64)
    back("Garage")
    var title:String=host.filter_name()
    section("Model gallery","All 1,500 models   •   Drag to turn an exhibit. Use the wheel to zoom.")
    var p:=home+Vector2(0,10)
    var box:=Rect2(p-Vector2(602.,291.),Vector2(1204.,582.))
    board(box,26.,PAGE)
    var high:=p-Vector2(.0,251.)
    round_button("filter-1",high-Vector2(198.,0.),"prev","Previous group",22.)
    round_button("filter+1",high+Vector2(198.,0.),"next","Next group",22.)
    text_at(title,high,31,COCOA,.5,312.)
    _find(Rect2(high+Vector2(241,-23),Vector2(324.,46.)))
    badge(high-Vector2(420.,0.),number(host.matches.size())+" models","cube",233.,STEEL,IVORY,21)
    _grid(6,3,host.matches,host.page,18,box.position+Vector2(21.,78.),Vector2(193.67,164.))
    page_controls(p+Vector2(0.,345.),164.,host.page,ceili(float(host.matches.size())/18.))
    chip("surprise",p+Vector2(435.,344.),Vector2(244.,54.),"Surprise me","star",SUN,COCOA,24)
    chip("shelf",p-Vector2(438.,-344.),Vector2(241.,54.),"Keepsakes","cup",PINE,IVORY,23)

func _studio() -> void:
    var entry:Dictionary=host.db.assets[host.showing]
    var id:=int(entry.id)
    var title:String=host.board.label(id)
    var index:int=host.matches.find(id)
    var span:=host.matches.size() as int
    var act:String=host.gallery.exhibit.action_label()
    var dims:Array=entry.size
    var details:="%.2f × %.2f × %.2f m"%[dims[0],dims[1],dims[2]]
    var book:=str(entry.book).capitalize()
    text_at(title,Vector2(mid,54.),43,INK,.5,w-518.)
    text_at("%04d   /   %s   •   %s"%[id,book,details],Vector2(mid,98.),22,STEEL,.5,w-482.,true)
    back("Gallery")
    round_button("center",Vector2(w-59.,58.),"again","Reset view",29.)
    round_button("photo",Vector2(w-133.,58.),"camera","Save picture",29.)
    round_button("exhibit-1",Vector2(72.,cy),"prev","Previous model",37.)
    round_button("exhibit+1",Vector2(w-72.,cy),"next","Next model",37.)
    badge(Vector2(136,h-59.),"%d / %d"%[index+1,span],"cube",191.,INK,IVORY,22)
    if act:
        var width:=clampf(measure(act,28)+113.,224.,484.)
        chip("demo",Vector2(mid,h-72.),Vector2(width,65.),act,"play",SUN,COCOA,28)
    else:
        text_at("Drag to rotate",Vector2(mid,h-68.),25,STEEL,.5,300.,true)
    round_button("plus",Vector2(w-58.,h-141.),"plus","Zoom in",29.)
    round_button("minus",Vector2(w-58.,h-64.),"minus","Zoom out",29.)
    if host.board.all.has(id+1000):
        chip("take",Vector2(w-252.,h-62.),Vector2(211.,52.),"Deliver it","truck",PINE,IVORY,23)
