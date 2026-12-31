## Hit targets are rebuilt from the visible page. Input and drawing share
## a coordinate system, including for the pins over 3D objects.
extends "res://ui/icons.gd"
const Board:=preload("res://play/dispatch.gd")
const Depot:=preload("res://play/depot.gd")
const Rig:=preload("res://play/rig.gd")
const Profile:=preload("res://play/profile.gd")
const Mixer:=preload("res://audio/mixer.gd")
const Journey:=preload("res://play/journey.gd")
const SENSE:=preload("res://audio/bank.gd")
const Books:=["Vehicles","Garage parts","Cargo","Workshop","Buildings","Roads & bridges",
    "Trees & plants","Street props","Animals","People & outfits","Traffic","Machinery",
    "Landmarks","Keepsakes","Damage & debris","Loading bays"]
const Chapters:=["The hilltop wedding","The sleeping forest","The harbour run","The high passes",
    "The salvage route","Friday in the city","A piece of the sky","One idea each. Three things to keep."]
const MIN_TARGET:=104.
const THEMES:=["Saffron","Warm white","Blueberry"]
var focus:=""
var hover:=""
var down:=""
var point:=Vector2(-1000.,-1000.)
var via_keys:=false
var by_finger:=false
var buttons:={}
var paths:={}
var hint:=""
var age:=.0
var view:=""
var visible_page:=""
var press_at:=Vector2.ZERO
var active_overlays:=0
var action_tip:=""
var drive_buttons:={}
var last_hint:=""
var focused:=""
var wants:=""
var clickable:=true
var controls_mode:=0
var touch_points:={}
var touch_pad:={}
var receipts:=[]
var elapsed:=.0

func new_sheet(key:String,primary:="") -> void:
    age=.0
    view=key
    if via_keys:focus=primary
    else:focus=""
    hover=""
    down=""
    hint=""
    wants=primary
    buttons.clear()
    drive_buttons.clear()
    touch_pad.clear()
    queue_redraw()

func step_ui(dt:float) -> void:
    tm+=dt
    age+=dt
    for i in range(receipts.size()-1,-1,-1):
        receipts[i].time+=dt
        if receipts[i].time>receipts[i].length:receipts.remove_at(i)
    if via_keys and not focus and buttons:
        focus=wants if buttons.has(wants) else buttons.keys()[0]

func focus_item(id:String) -> void:
    focus=id
    wants=id
    via_keys=true
    hover=""
    queue_redraw()

func target_at(pos:Vector2) -> String:
    var result:=""
    var outside:=""
    var best:=INF
    var touch:bool=host and host.touch()
    for tag:String in buttons:
        var rect:Rect2=buttons[tag]
        if rect.has_point(pos):
            result=tag
        elif touch and minf(rect.size.x,rect.size.y)<MIN_TARGET:
            # Fill only unused space around a small button. A direct tap
            # always wins, even if its neighbour's extra hit area reaches it.
            var off:=(pos-rect.get_center()).abs()
            var reach:=rect.size.max(Vector2.ONE*MIN_TARGET)*.5
            if off.x>=reach.x or off.y>=reach.y:continue
            var gap:=pos.distance_squared_to(pos.clamp(rect.position,rect.end))
            if gap<best:
                best=gap
                outside=tag
    if result:return result
    if outside:return outside
    # Preserve a real button for directional navigation while any empty
    # patch of road, including the last pedal position, can start a retry.
    if view=="crash" and "again" in buttons and whole().has_point(pos):return "again"
    return ""

func pointer(p:Vector2) -> void:
    point=p
    by_finger=host.touch_owner>=0
    via_keys=false
    var new_tag:=target_at(p)
    if new_tag and new_tag!=hover and view!="drive" and view!="photo":
        host.mix.varied(&"tick",-21.,.07,.086)
    hover=new_tag
    queue_redraw()

func focus_default() -> String:
    if focus and buttons.has(focus) and via_keys:return focus
    if wants and buttons.has(wants):return wants
    if buttons:return buttons.keys()[0]
    return ""

func navigate(axis:Vector2,tab:=false) -> void:
    if buttons.is_empty():return
    var start:=focus_default()
    var next:=start
    if not via_keys:
        focus_item(start)
        return
    if tab:
        var order:=buttons.keys()
        next=order[posmod(order.find(start)+(-1 if axis.x<0 else 1),order.size())]
    else:
        var a:Rect2=buttons[start]
        var best:=INF
        var behind:=INF
        var opposite:=""
        for id:String in buttons:
            if id==start:continue
            var b:Rect2=buttons[id]
            var offset:=b.get_center()-a.get_center()
            var ahead:=offset.dot(axis)
            var side:=absf(offset.dot(axis.orthogonal()))
            var tolerance:=absf(axis.orthogonal().dot(b.size+a.size))*.37
            var adjusted:=maxf(0.,side-tolerance*.71)
            if ahead<-.01:
                var wrap:=ahead+side+adjusted*3.5
                if wrap<behind:
                    behind=wrap
                    opposite=id
            if ahead<10.:continue
            var cost:=ahead+.6*side+adjusted*1.5+adjusted*adjusted/maxf(ahead,1.)*.33
            if cost<best:
                next=id
                best=cost
        if next==start and opposite:next=opposite
    focus_item(next)
    host.mix.varied(&"tick",-16.,.043,.071)

func hot(tag:String) -> bool:
    if not tag:return false
    if via_keys:return focus==tag
    return hover==tag and (not by_finger or down==tag)

func register(tag:String,area:Rect2,tip:="") -> bool:
    if not clickable or tag.is_empty():return false
    buttons[tag]=area
    var lit:=hot(tag)
    if lit and tip:hint=tip
    return lit

func selected(r:Rect2,radius:=20.,active:=true) -> void:
    if not active:return
    soft(r.grow(8.),radius+8.,TARMAC)
    soft(r.grow(6.),radius+6.,BUTTER)

func chip(tag:String,p:Vector2,dim:Vector2,t:String,icon:="",fill:=FOAM,ink:=COCOA,sz:=26,tip:="",r:=20.,fav:=false) -> void:
    var box:=Rect2(p-.5*dim,dim)
    var lit:=register(tag,box.grow(2.),tip)
    var pushed:=down==tag and tag!=""
    var rise:=4. if pushed else (-2. if lit else 0.)
    p.y+=rise
    box.position.y+=rise
    if fill in [SUN,YOLK]:fill=BUTTER
    if ink==COCOA:ink=TARMAC
    var face:=fill.lightened(.17 if lit else .0)
    var edge:=Color("d46229") if fill==BUTTER else (CRUST if fill in [PAGE,FOAM] else fill.darkened(.36))
    if ink==IVORY and host.profile.prefs.contrast:face=face.darkened(.22)
    if fav:edge=GOLD
    enamel(box,r,face,edge,5.-rise,3.3,lit or fav)
    var extra:=.0 if icon=="" else minf(dim.y*.68,42.)
    var max_len:=maxf(.0,dim.x-extra-21.)
    if t:
        var length:=minf(max_len,measure(t,sz))
        if icon:
            symbol(icon,p-Vector2((length+7.)*.5,0.),extra*.447,ink,face)
        text_at(t,p+Vector2(extra*.5,-.4),sz,ink,.5,max_len,false,2 if ink==IVORY else 0,edge)
    elif icon:symbol(icon,p,extra*.53,ink,face)

func round_button(tag:String,p:Vector2,icon:String,tip:="",radius:=30.,fill:=FOAM,ink:=COCOA,marked:=false) -> void:
    var rect:=Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2.)
    var lit:=register(tag,rect.grow(4.),tip)
    var rise:=3. if down==tag else (-2. if lit else .0)
    if ink==COCOA:ink=TARMAC
    if fill in [SUN,YOLK]:fill=BUTTER
    var side:=CRUST if fill==FOAM else fill.darkened(.37)
    rect.position.y+=rise
    p.y+=rise
    enamel(rect,radius,fill.lightened(.17 if lit else .0),side,4.-rise,3.,lit or marked)
    if icon:symbol(icon,p,radius*.58,ink,fill)

func cash(p:Vector2,pay:int,width:=145.) -> void:
    var area:=Rect2(p,Vector2(width,51.))
    soft(area,26.,TARMAC)
    coin(p+Vector2(23.,25.),23.)
    text_at(number(pay),p+Vector2(width*.5+18.,24.),32,IVORY,.5,width-60.)

func badge(p:Vector2,caption:String,glyph:="",width:=139.,hue:=STEEL,face:=FOAM,size:=22) -> void:
    var area:=Rect2(p-Vector2(width*.5,20.),Vector2(width,40.))
    soft(area,13.,hue)
    var pad:=.0
    if glyph:
        pad=25.
        symbol(glyph,p-Vector2((width-44.)*.5,0),14.,face,hue)
    text_at(caption,p+Vector2(pad*.5,-.1),size,face,.5,width-24.-pad)

func bar(rect:Rect2,f:float,hue:Color,base:=Color("713b2b"),rim:=PAGE) -> void:
    var height:=rect.size.y
    soft(rect.grow(2.),height*.5+2.,rim)
    soft(rect,height*.5,base)
    rect=rect.grow(-2.)
    rect.size.x*=clampf(f,.0,1.)
    if rect.size.x<1.:return
    soft(rect,height*.5,hue)
    if rect.size.x>height and height>13.:
        var shine:=Rect2(rect.position+Vector2(height*.4,1.5),Vector2(rect.size.x-height*.8,2.4))
        soft(shine,1.2,trim(FOAM,.55))

func back(t:="Back",p:=Vector2(108,54)) -> void:
    chip("back",p,Vector2(166,56),t,"back",FOAM,COCOA,26)

func section(t:String,sub:="",background:=true) -> void:
    if background:fade(true,.26,.52)
    text_at(t,Vector2(mid,49.),46,IVORY,.5,w-494.,false,7,COCOA)
    if sub:text_at(sub,Vector2(mid,91.),22,FOAM,.5,w-390.,true,5,COCOA)

func page_controls(p:Vector2,span:float,index:int,count:int,tag:="page") -> void:
    if count<2:return
    var off:=span*.5
    round_button(tag+"-1",p-Vector2(off,0), "prev","Previous page",26.)
    round_button(tag+"+1",p+Vector2(off,0), "next","Next page",26.)
    badge(p,"%d / %d"%[index+1,count],"",105.,COCOA,IVORY,22)

func hint_line(t:String,p:Vector2,length:=.0) -> void:
    var desired:=minf(w-38.,measure(t,20,true)+32.) if length==.0 else length
    soft(Rect2(p-Vector2(desired,39.)*.5,Vector2(desired,39.)),12.,TARMAC)
    text_at(t,p,20,IVORY,.5,desired-21.,true)

func tooltip() -> void:
    if not hint or (by_finger and not via_keys) or view in ["drive","photo"]:return
    var length:=clampf(measure(hint,20,true)+34.,112.,478.)
    var x:=point.x
    var y:=point.y+43.
    if via_keys and buttons.has(focus):
        var hit:Rect2=buttons[focus]
        x=hit.get_center().x
        y=hit.end.y+31.
        if y>h-34.:y=hit.position.y-33.
    elif y>h-34.:y=point.y-38.
    x=clampf(x,length*.5+12.,w-length*.5-12.)
    hint_line(hint,Vector2(x,y),length)

## The three goals of this rank, each with its bar. p is the top left corner.
func _goals(p:Vector2,width:=322.) -> void:
    var m=host.profile.missions
    board(Rect2(p,Vector2(width,206.)),20.,FOAM,CRUST,5.)
    text_at("Courier rank %d"%(m.rank+1),p+Vector2(20.,26.),24,COCOA,.0,190.)
    text_at("Tips x%.1f"%m.multiplier(),p+Vector2(width-20.,26.),21,PINE,1.,110.)
    dash(p+Vector2(18.,46.),p+Vector2(width-18.,46.),CRUST,2.,6.)
    var goals:Array=m.current()
    for i in 3:
        var at:=p+Vector2(20.,66.+49.*i)
        var have:int=m.got[i]
        var target:int=goals[i][2]
        var finished:bool=have>=target
        text_at(goals[i][1],at,19,PINE if finished else COCOA,.0,width-108.,true)
        if finished:symbol("check",at+Vector2(width-52.,6.),13.,PINE,FOAM)
        else:text_at("%d/%d"%[have,target],at+Vector2(width-40.,0.),18,UMBER,1.,74.,true)
        bar(Rect2(at+Vector2(0.,14.),Vector2(width-(74. if finished else 40.),9.)),clampf(float(have)/target,.0,1.),PINE if finished else SUN,BISCUIT,CRUST)
