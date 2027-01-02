## Horizontal parts drawer. A tap previews a build using the real assembled
## vehicle. A second action pays and fits it. Drag to the marked mount to fit.
extends "res://ui/catalog.gd"

func _bench() -> void:
    var fleet:=view=="fleet"
    var player:Profile=host.profile
    var key:String=host.part
    var id:=int(host.part_id)
    var fitted:=int(player.build[key])==id
    var price:=int(host.cost())
    var locked:=key=="charm" and id!=0 and not id in player.prizes
    var short:=maxi(0,price-player.coins)
    var stats:=fleet or bool(player.prefs.guide)
    fade(true,.18,.4)
    fade(false,.29,.45)
    back("Job" if host.bench_from=="ticket" else "Garage")
    cash(Vector2(w-182.,34.),player.coins,162.)
    if fleet:
        var n:=0
        for car in Board.STOCK:n+=int(car in player.owned)
        section("Vehicle shed","%d of %d owned"%[n,Board.STOCK.size()],false)
    else:_tabs(key)
    if key=="paint" and player.counter.active:
        chip("restore_paint",Vector2(153.,165.),Vector2(264.,78.),"Restore purchases","again",FOAM,COCOA,25)
        if player.counter.privacy:
            chip("ad_privacy",Vector2(153.,264.),Vector2(264.,78.),"Ad privacy","shield",FOAM,COCOA,26)
    elif stats and key!="paint":_ratings(host.barn.preview)
    _tray(key,id)
    _selection(key,id,fitted)
    _buy_part(key,id,fitted,locked,price,short)
    if not host.drag:round_button("center",Vector2(w-61.,h-266.),"again","Reset view",33.)
    if not fleet:_mount(key,id,fitted,locked,price,short)

func _tabs(key:String) -> void:
    var n:=int(host.slots.size())
    var pitch:=minf(139.,(w-401.)/n)
    for i in n:
        var slot:String=host.slots[i]
        var tag:="part."+slot
        var on:=slot==key
        var at:=Vector2(mid+8.+(i-float(n-1)*.5)*pitch,60.)
        var size:=Vector2(pitch-9.,61.)
        var area:=Rect2(at-size*.5,size)
        var lit:=register(tag,area.grow(1.))
        var move:=4. if down==tag else (-2. if lit else .0)
        at.y+=move
        area.position.y+=move
        var color:=BUTTER if on else (SEA if lit else STEEL)
        enamel(area,14.,color,Color("d46128") if on else BLACK,5.-move,3.,lit)
        text_at(Depot.NAMES[slot],at,25,TARMAC if on else IVORY,.5,size.x-11.)

func _selection(key:String,id:int,fitted:bool) -> void:
    var part_name:=str(host.item_label(key,id))
    if key=="truck" and id==1:part_name="Bluebell"
    var tip:=str(host.part_tip())
    var center:=Vector2(mid,h-264.)
    var span:=clampf(maxf(measure(part_name,31),measure(tip,24,true))+55.,368.,614.)
    var zone:=Rect2(center-Vector2(span*.5,46.),Vector2(span,92.))
    board(zone,21.,FOAM,CRUST,5.)
    var head:=center-Vector2(0.,17.)
    var mark:="Fitted" if fitted else "Preview"
    if key=="truck" and fitted:mark="Chosen"
    var size:=minf(span-144.,measure(part_name,31))
    var left:=head.x-(size+108.)*.5
    var label:=Vector2(left+46.,head.y)
    pill(label,Vector2(96.,34.),11.,PINE if fitted else STEEL)
    text_at(mark,label,22,IVORY,.5,85.)
    text_at(part_name,Vector2(left+108.,head.y),31,TARMAC,.0,span-144.)
    text_at(tip,center+Vector2(0.,20.),24,UMBER,.5,span-32.,true)
    var toggle:=center-Vector2(451.,0.)
    if key=="truck":chip("shop",toggle,Vector2(233.,66.),"Workshop","work",FOAM,COCOA,28)
    else:chip("fleet",toggle,Vector2(233.,66.),"Vehicles","truck",FOAM,COCOA,28)

func _buy_part(key:String,id:int,fitted:bool,locked:bool,price:int,short:int) -> void:
    # Leave the reset button its full padded hit area on a 4:3 tablet.
    # Keep the left edge clear of the part description as the row narrows.
    var left:=mid+330.5
    var width:=minf(241.,w-121.-left)
    var at:=Vector2(left+width*.5,h-264.)
    var size:=Vector2(width,75.)
    if key=="paint" and not host.profile.counter.allows(id):
        var shop=host.profile.counter
        var amount:String=shop.prices.get(shop.pack(id),"")
        if shop.busy or not amount:
            pill(at,size,18.,TARMAC)
            text_at("Waiting…" if shop.busy else "Unavailable",at,28,IVORY,.5,width-22.)
        else:chip("buy_finish."+str(id),at,size,"Buy "+amount,"",BUTTER,COCOA,30)
        return
    var words:="Fit part"
    var icon:="check"
    var color:=BUTTER
    var ink:=TARMAC
    if fitted:
        words="Done"
        color=PINE
        ink=IVORY
    elif locked:
        words="Prize clue"
        icon="lock"
        color=FOAM
    elif short:
        words="Need "+number(short)
        icon="coin"
        color=RUST
        ink=IVORY
    elif price:
        words="Buy "+number(price)
        icon="coin"
    elif key=="paint":words="Repaint"
    elif key=="truck":words="Choose"
    elif not id:words="Restore" if key=="rim" else "Remove"
    chip("fit",at,size,words,icon,color,ink,32)

func _tray(key:String,chosen:int) -> void:
    var p:=Vector2(mid,h-111.)
    var slots:=9 if key=="truck" else 6
    var page:=int(host.part_page)
    var total:=ceili(float(host.parts.size())/slots)
    var rail:=Rect2(p-Vector2(574.,86.),Vector2(1148.,172.))
    enamel(rail,25.,STEEL,TARMAC,6.,3.)
    var cell:=1116./slots
    for i in slots:
        var index:=page*slots+i
        var at:=p+Vector2(cell*(i-float(slots-1)*.5),0.)
        var size:=Vector2(cell-9.,146.)
        var area:=Rect2(at-size*.5,size)
        if index>=host.parts.size():
            inset(area,17.,INK)
            continue
        var id:=int(host.parts[index])
        var tag:="preview."+str(id)
        var current:=chosen==id
        var lit:=register(tag,area,"" if current else host.item_label(key,id))
        var rise:=3. if down==tag else (-4. if current or lit else .0)
        at.y+=rise
        area.position.y+=rise
        if lit:selected(area,15.)
        if current:soft(area.grow(3.),18.,BUTTER)
        board(area,15.,Color("ffe298") if current else (IVORY if lit else FOAM),GOLD if current else TARMAC,4.-rise,false)
        _part_card(key,id,at,size.x)
    if total>1:
        for side in [-1.,1.]:
            var right:bool=side>0.
            round_button("tools+1" if right else "tools-1",p+Vector2(side*minf(625.,mid-59.),0.),"next" if right else "prev","Next parts" if right else "Previous parts",33.)
        badge(p+Vector2(0.,87.),"%d / %d"%[page+1,total],"",99.,TARMAC,IVORY,22)

func _swatch(id:int,p:Vector2,c:Color) -> void:
    match id:
        8,13:
            for i in 3:
                var a:=p+Vector2(-21.+16.*i,12.)
                line(a,a+Vector2(11.,-24.),TARMAC if id==8 and i==1 else c,10.,false)
        9:
            for i in 3:
                for k in 3:
                    if (i+k)%2==0:soft(Rect2(p+Vector2(i*14.-21.,k*14.-21.),Vector2(14.,14.)),1.,c)
        10:
            for k in [-1.,1.]:
                var q:=p+Vector2(0.,6.*k)
                arc(q+Vector2(-12.,0.),12.,PI,TAU,c,5.,true)
                arc(q+Vector2(12.,0.),12.,.0,PI,c,5.,true)
        11:
            for x in [-1.,1.]:
                for y in [-1.,1.]:dot(p+Vector2(x,y)*11.,11.,c)
            dot(p,5.,IVORY)
        12:
            line(p+Vector2(-24.,12.),p+Vector2(-9.,12.),c,10.,true)
            line(p+Vector2(-9.,12.),p+Vector2(9.,-12.),c,10.,true)
            line(p+Vector2(9.,-12.),p+Vector2(24.,-12.),c,10.,true)
        14:
            dot(p,24.,c)
            text_at("8",p,38,TARMAC,.5)
        15:
            dot(p-Vector2(0.,4.),20.,c)
            for i in 2:line(p+Vector2(-24.,7.+i*10.),p+Vector2(24.,7.+i*10.),Rig.HUES[id],5.)
        16:
            for i in 2:
                for j in 2:arc(p+Vector2(-13.+22.*i,-10.+18.*j),11.,.0,PI,c,5.,true)
        17:
            poly(PackedVector2Array([p+Vector2(-25.,-13.),p+Vector2(-25.,13.),p+Vector2(-5.,0.)]),c)
            line(p-Vector2(3.,0.),p+Vector2(13.,0.),c,24.,true)
            dot(p+Vector2(15.,-3.),3.5,TARMAC)

func _part_card(key:String,id:int,p:Vector2,width:float) -> void:
    var player:Profile=host.profile
    var equipped:=int(player.build[key])==id
    var owned:=id==0 or id in player.owned or id in player.prizes or key=="paint"
    var mark:=p+Vector2(0.,48.)
    var icon:=p-Vector2(0.,19.)
    if key=="paint" and id:
        dot(icon,43.,TARMAC)
        dot(icon,40.,Rig.HUES[id])
        if id>=8:
            var color:Color=Rig.ACCENT[id-8]
            _swatch(id,icon,color)
            if not player.counter.allows(id):
                dot(icon+Vector2(34.,20.),18.,TARMAC)
                symbol("lock",icon+Vector2(34.,20.),13.,IVORY,TARMAC)
        arc(icon,31.,PI*1.22,PI*1.66,trim(IVORY,.72),6.,true)
    elif key=="paint" or id:
        stamp(int(player.build.truck) if key=="paint" else id,icon,Vector2(width-10.,95.))
    else:symbol("undo",icon,32.,UMBER,PAGE)
    if equipped:
        var flag:=p+Vector2(19.-width*.5,-52.)
        dot(flag,17.,IVORY)
        dot(flag,15.,PINE)
        symbol("check",flag,11.,IVORY,PINE)
    if key=="paint":text_at(Rig.PAINTS[id],mark,23,TARMAC,.5,width-13.)
    elif not id:text_at("Factory" if key=="rim" else "None",mark,23,TARMAC)
    elif equipped:text_at("Chosen" if key=="truck" else "Fitted",mark,23,PINE)
    elif owned:text_at("Owned",mark,23,STEEL)
    elif key=="charm":
        symbol("lock",mark-Vector2(45.,0.),14.,UMBER,PAGE)
        text_at("Locked",mark+Vector2(14.,0.),23,UMBER)
    else:
        coin(mark-Vector2(25.,0.),14.8)
        text_at(number(host.depot.price(id)),mark+Vector2(16.,0.),24,TARMAC,.5,61.)

func _ratings(spec:Dictionary) -> void:
    var current:Dictionary=host.profile.build.duplicate()
    if current.truck!=1:current.trailer=0
    if current.trailer:current.rim=0
    # Compare empty trucks on the selected road, even in wet weather.
    var job:Dictionary=host.board.all[host.order_id]
    var route:={"zone":int(job.zone),"cargo":0,"rain":job.rain}
    var actual:Dictionary=host.depot.tune(route,spec)
    var saved:Dictionary=host.depot.tune(route,current)
    var upper:=Vector2(24.,129.)
    var panel:=Rect2(upper,Vector2(254.,239.))
    board(panel,19.,INK,TARMAC,5.)
    var name0:=str(host.depot.name_of(spec.truck))
    text_at(name0,upper+Vector2(127.,31.),27,IVORY,.5,222.)
    for i in 3:
        var key:String=["speed","balance","grip"][i]
        var p:=upper+Vector2(19.,78.+55.*i)
        var base:=float(saved[key])
        var value:=float(actual[key])
        var denom:float=[25.,1.75,1.5][i]
        var data:="%d%%"%roundi(value*100.)
        if i==0:
            var mph:bool=host.profile.prefs.unit==1
            data="%d "%roundi(value*(2.237 if mph else 3.6))+("mph" if mph else "km/h")
        var tint:=Color("a7df9e") if value>base else (Color("ffae92") if value<base else SKY)
        text_at(key.capitalize(),p,23,IVORY,.0,90.,true)
        var length:=minf(94.,measure(data,23))
        text_at(data,p+Vector2(216.,0.),23,tint,1.,94.)
        if not is_equal_approx(value,base):
            symbol("up" if value>base else "down",p+Vector2(200.-length,0.),11.,tint,INK)
        var strip:=Rect2(p+Vector2(0.,19.),Vector2(216.,11.))
        bar(strip,value/denom,tint,TARMAC,STEEL)
        if not is_equal_approx(value,base):
            var tick:=strip.position+Vector2(clampf(base/denom,.0,1.)*strip.size.x,0.)
            line(tick-Vector2(0.,2.),tick+Vector2(0.,13.),IVORY,3.,true)

func _mount(key:String,id:int,fitted:bool,locked:bool,price:int,short:int) -> void:
    var target:Vector2=host.mount_point()
    preview_focus=target
    var service=host.barn.service
    if host.drag:
        _placing(key,id,target,fitted,locked,price,short)
        return
    if service.pointer and service.pointer.visible and service.stage==1.:
        var display:=to_page(get_viewport_rect().size*Station.Service.PART_CENTER)
        var rim:=_display_radius(key)
        var source:=Rect2(display-Vector2.ONE*rim,Vector2.ONE*rim*2.)
        if register("preview_part."+str(id),source):arc(display,rim,.0,TAU,IVORY,3.)
        if not fitted:
            var vector:=target-display
            if vector.length()>rim+46.:
                var dir:=vector.normalized()
                dash(display+dir*rim,target-dir*27.,trim(TARMAC,.8),7.,13.)
                dash(display+dir*rim,target-dir*27.,FOAM,3.,13.)
            if not short and not locked:
                var hint0:=("X to " if host.is_pad() else "Drag to ")+("buy" if price else "fit")
                badge(display+Vector2(0.,rim+23.),hint0,"",170.,TARMAC,IVORY,24)
    if not fitted and not short and not locked and key!="paint" and host.barn.arrival>.35:
        var glow:=.5+.5*sin(tm*3.9)*float(host.profile.prefs.shake)
        arc(target,18.+glow*7.,.0,TAU,trim(SKY,.85-glow*.5),3.4)
        dot(target,13.,TARMAC)
        dot(target,10.,SKY)
        dot(target,5.,IVORY)

func _placing(key:String,id:int,target:Vector2,fitted:bool,locked:bool,price:int,short:int) -> void:
    var fits:=Rect2(target-Vector2(67.,62.),Vector2(134.,124.)).has_point(point)
    var hue:=RUST if short or locked else (MINT if fits else SKY)
    arc(target,51.,.0,TAU,TARMAC,11.)
    arc(target,51.,.0,TAU,hue,6.)
    if not fits:dash(target,point,FOAM,3.,8.)
    dot(point,61.,trim(TARMAC,.74))
    if key=="paint" and id:dot(point,37.,Rig.HUES[id])
    elif id:stamp(id,point,Vector2(135.,134.))
    else:symbol("undo",point,36.,IVORY,INK)
    var instruction:="Release to fit" if not price else "Release to buy for "+number(price)
    if not fits:instruction="Drag to the ring"
    if key=="paint" and not host.profile.counter.allows(id):instruction="Preview only"
    if fitted:instruction="Already fitted"
    elif short:instruction="Need "+number(short)+" more coins"
    elif locked:instruction="Earn this prize first"
    var where:=(point-Vector2(0.,91.)).clamp(Vector2(170.,55.),Vector2(w-170.,h-55.))
    badge(where,instruction,"",304.,TARMAC,IVORY,24)

func _studio() -> void:
    var id:int=host.showing
    var entry:Dictionary=host.db.assets[id]
    var title:String=host.board.label(id)
    var index:int=host.matches.find(id)
    var span:int=host.matches.size()
    var act:String=host.gallery.exhibit.action_label()
    var group:=str(entry.book).capitalize()
    var info:="%s   •   No. %04d"%[group,id]
    text_at(title,Vector2(mid,48.),42,TARMAC,.5,w-801.)
    text_at(info,Vector2(mid,96.),24,TARMAC,.5,w-801.,true)
    back("Toy box")
    chip("photo",Vector2(w-263.,62.),Vector2(247.,63.),"Save photo","photo",FOAM,TARMAC,26)
    round_button("center",Vector2(w-65.,62.),"again","Reset view",31.)
    round_button("exhibit-1",Vector2(72.,cy),"prev","Previous toy",37.)
    round_button("exhibit+1",Vector2(w-72.,cy),"next","Next toy",37.)
    var y:=h-66.
    badge(Vector2(153.,y),"%d / %d"%[index+1,span],"cube",237.,INK,IVORY,25)
    if act:
        var width:=clampf(measure(act,30)+98.,254.,433.)
        chip("demo",Vector2(mid,y),Vector2(width,72.),act,"play",BUTTER,TARMAC,30)
    else:
        var guide:="Right stick to rotate" if host.is_pad() else "Drag to rotate"
        text_at(guide,Vector2(mid,y),25,STEEL,.5,322.,true)
    round_button("plus",Vector2(w-65.,y-124.),"plus","Zoom in",31.)
    round_button("minus",Vector2(w-65.,y),"minus","Zoom out",31.)
    if host.board.all.has(id+1000):
        chip("take",Vector2(w-277.,y),Vector2(266.,64.),"Deliver it","truck",PINE,IVORY,27)
