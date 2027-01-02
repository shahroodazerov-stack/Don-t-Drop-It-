## Road instruments. Green is level. The pointer measures the worst of
## lateral tilt, fore/aft tilt and the load's additional loss condition.
extends "res://ui/workshop.gd"
const Drive:=preload("res://play/drive.gd")
const Controls:={"gas":"Accelerate","brake":"Brake / reverse","left":"Steer left","right":"Steer right",
    "brace":"Boost","horn":"Horn","park":"Handbrake","backview":"Look back",
    "camera":"Change view","photo":"Photo mode","recover":"Start again","pause":"Pause"}
const FORMS:={"bear":"Sleep","live":"Calm","quiet":"Quiet","hot":"Heat","cold":"Ice",
    "fish":"Water","liquid":"Fill","magnet":"Pull","haunt":"Nerves","glass":"Glass"}
const WARN:={"train":"Train crossing","span":"Bridge rising","posts":"Rising posts",
    "chain":"Chain barrier","gate":"Gate closed","animal":"Animal crossing","rolling":"Watch the road",
    "traffic":"Oncoming traffic","park":"Blocked lane","wind":"Crosswind","puddle":"Water ahead"}
var pulse:=.0
var incident:=.0
var signal_time:=.0
var stamp_time:=.0
var pass_message:=""
var pass_color:=PINE
var snap_text:=""
var focus_time:=.0
var flash_time:=.0
var camera_time:=.0
var stars_rung:=0
var warn_key:=""
var warning_count:=0

func delivery_notice(what:String,details) -> void:
    var j:Journey=host.journey
    var d:=j.d
    match what:
        "stamp":
            stamp_time=.39
            var mark:Dictionary=d.route.stamps[int(details)]
            if d.chain%5==0:
                say("Streak of %d"%d.chain,PINE,.94)
            elif d.picked==ceili(d.route.stamps.size()*.54) and d.job.cargo!=314:
                say("Stamp goal met",PINE,1.12)
            elif mark.gold:
                say("Gold stamp",GOLD,.67)
        "greeting":say("Crew tip   +%d"%int(details),PINE,1.59)
        "miss":pass
        "checkpoint":say("Checkpoint",SEA,1.5)
        "magnet":say("Heavy scrap!" if details.type=="iron" else "Tool collected",RED if details.type=="iron" else SEA,1.1)
        "near":say("Give them room",RUST)
        "saved":say("Nice save!",PINE,1.3)
        "clear":say("All clear",PINE,1.2)
        "haunt":say("Honk to calm it",RUST,2.71)
        "calm":say("All quiet",PINE,1.)
        "collision","edge","gate":
            incident=.396
        "splash":say("Splash!",BLUE,.69)
        "rescue":say("Back on the road",SEA,1.21)
        "failure","impact":incident=.46

func say(what:String,hue:=SEA,duration:=1.25) -> void:
    pass_message=what
    pass_color=hue
    signal_time=duration

func gauges(dt:float) -> void:
    if view!="drive":return
    pulse+=dt
    for key in ["incident","signal_time","stamp_time","camera_time"]:
        set(key,maxf(0.,float(get(key))-dt))

# Legacy route instruments never appear on the campaign dashboard.
var dials:Texture2D

func decal(at:Vector2,strip:Rect2) -> void:
    if not dials:dials=load("res://lettering/instruments.png")
    draw_texture_rect_region(dials,Rect2(at,strip.size),Rect2(strip.position*3.,strip.size*3.))

func _corner(tag:String,at:Vector2,i:int) -> void:
    var icon:=str(["pause","eye","photo"][i])
    var radius:=30. if i==0 else 26.
    if hot(tag) or down==tag:
        round_button(tag,at,icon,"",radius)
        return
    var edge:=Vector2.ONE*(radius+4.)
    register(tag,Rect2(at-edge,edge*2.))
    decal(at-Vector2(37,36),Rect2(462.,i*80.,74.,80.))

func _dial(d:Drive) -> void:
    var cargo:=d.load_state
    var danger:=clampf(cargo.risk,.0,1.)
    # The needle leans the way the load does on screen. Positive sway is to the left.
    var lateral:=-(cargo.wave.x if d.job.kind in ["fish","liquid"] else cargo.sway.x)
    var sign_dir:=1. if lateral>=.0 else -1.
    var ratio:float=clampf(sign_dir*maxf(absf(lateral),cargo.risk),-1.,1.)
    if d.job.kind in ["bear","quiet","live","hot","cold"]:ratio=cargo.risk
    var center:=Vector2(mid,291.)
    var radius:=246.
    var arc_span:=.541
    var needle:=-TURN+ratio*arc_span
    var boost:=float(host.profile.prefs.shake)
    var jiggle:=maxf(0.,danger-.7)*sin(pulse*36.)*2.*boost
    center.y+=jiggle
    var alarm:bool=d.job.kind in ["bear","quiet","live","hot","cold"]
    var row:=int(alarm)+int(host.profile.prefs.contrast)*2
    decal(center-Vector2(150.,271.),Rect2(0.,row*80.,300.,80.))
    var dir:=Vector2.from_angle(needle)
    var tip:=center+dir*(radius-7.1)
    # A dressmaker's pin pushed through the ribbon.
    line(tip-dir*15.+Vector2(2,3),tip+dir*18.+Vector2(2,3),SHADE,4.,true)
    line(tip-dir*17.,tip+dir*18.,COCOA,4.6,true)
    line(tip-dir*16.,tip+dir*18.,Color("d6dbe0"),2.4,true)
    dot(tip+dir*20.,10.6,COCOA)
    dot(tip+dir*20.,9.,IVORY)
    var label:="Steady"
    if cargo.holding:label="Bracing"
    if d.job.kind=="bear" or d.job.kind=="quiet" or d.job.kind=="live":
        label="Quiet" if cargo.heat<.4 else ("Hush!" if cargo.heat<.71 else "Too loud!")
        var pos:=Vector2(mid,88.)
        felt(Rect2(pos-Vector2(64.5,18.5),Vector2(129.,37.)),12.,INK)
        symbol("sound",pos-Vector2(43.,0.),15.,IVORY,COCOA)
        text_at(label,pos+Vector2(10.,0.),19,IVORY)
    elif d.job.kind in ["hot","cold","haunt"]:
        var meter:float=cargo.heat
        if d.job.kind=="haunt":meter=minf(cargo.shiver,1.)
        var msg:="%s  %d%%"%[FORMS[d.job.kind],roundi(100.*(1.-meter if d.job.kind=="cold" else meter))]
        badge(Vector2(mid,92.),msg,"",156.,RUST if meter>.72 else SEA)
    if not is_instance_valid(host.journey.rig.cargo):return
    var j:Journey=host.journey
    var body:=j.rig.cargo
    var pivot:=body.global_transform*j.rig.cargo_center
    var y:=float(j.rig.item.size[1])
    var crown:=pivot+body.global_basis.y*y*.66
    if j.camera.is_position_behind(crown):return
    var at:=to_page(j.camera.unproject_position(crown))
    if d.job.kind=="bear" and cargo.heat<.64:
        for n in 3:
            var u:=fposmod(pulse*.52+n*.32,1.)
            var strength:=sin(PI*u)
            var spot:=at+Vector2(49.+sin(u*6.6)*17.+u*41.,-32.-u*99.)
            text_at("z",spot,roundi(27.+u*22.),trim(IVORY,strength),.5,0.,false,3,trim(COCOA,strength*.56))
    elif danger>.38 and host.profile.prefs.guide:
        var tint:=IVORY if danger<.76 else SUN
        var size:=1.-smoothstep(.76,.999,danger)*.14
        var width:=(.9+sin(pulse*15.)*.096)*size
        var extent:=clampf(y*47.,60.,122.)
        for side in [-1.,1.]:
            var a:=PI if side<.0 else .0
            var q:=at+Vector2(float(side)*extent,1.4)
            for k in 2:
                var rr:=(16.+k*13.)*width
                arc(q,rr,a-.71,a+.71,trim(COCOA,.49),6.2,true)
                arc(q,rr,a-.71,a+.71,tint,4.08,true)

func _speed(d:Drive,anchor:Vector2) -> void:
    var mph:bool=host.profile.prefs.unit==1
    var scale_factor:=2.23694 if mph else 3.6
    var velocity:=absf(d.v)*scale_factor
    var max_speed:=50. if mph else 80.
    var start:=PI*.753
    var sweep:=PI*1.494
    decal(anchor-Vector2(80,78),Rect2(301,160*int(mph),160,160))
    var v:=minf(1.,velocity/max_speed)
    var ray:=Vector2.from_angle(start+sweep*v)
    var normal:=ray.orthogonal()
    var warn:=minf(.99,d.hint_limit*scale_factor/max_speed)
    if warn<.92:
        var arrow:=Vector2.from_angle(start+sweep*warn)
        dot(anchor+arrow*59.,3.,YOLK)
    poly(PackedVector2Array([anchor-normal*4.,anchor+ray*53.,anchor+normal*4.,anchor-ray*9.]),RED)
    line(anchor,anchor+ray*45.,FLAME,1.6,true)
    dot(anchor,8.4,Color("131c23"))
    dot(anchor,6.43,RED)
    dot(anchor-Vector2(1,2),2.6,FLAME)
    text_at("R" if d.v<-.1 else str(roundi(velocity)),anchor+Vector2(.0,26.),21,YOLK if d.v<-.1 else FOAM)


func _race(d:Drive,at:Vector2) -> void:
    var j:Journey=host.journey
    var goal:=ceili(d.route.stamps.size()*.54)
    var count:=d.picked
    var medal:="mail"
    if d.job.cargo==314:
        goal=d.expected_metal
        count=d.world.fresh
        medal="work"
    var p:=at
    var pocket:=Rect2(at,Vector2(250.,68.))
    board(pocket,15.,INK,BLACK,3.)
    var token:=Vector2.ONE*(22.+stamp_time*9.)
    board(Rect2(p+Vector2(37,34)-token,token*2.),token.x,PINE if count<goal else GOLD,FOAM,1.,false)
    symbol(medal,p+Vector2(37,34),13.,IVORY,PINE if count<goal else GOLD)
    var progress:="%d/%d"%[count,goal] if count<goal else str(count)
    text_at(progress,p+Vector2(70.,24.),25,IVORY if count<goal else SUN,.0,79.)
    if count>=goal:symbol("check",p+Vector2(88.+measure(progress,25),25.),10.,SUN,COCOA)
    text_at(timer(d.time_left()),p+Vector2(229.,24.),24,SUN if d.time_left()>=0 else FLAME,1.,76.)
    # A thread drawn through the label, with a bead for the truck.
    dash(p+Vector2(72,49),p+Vector2(228.,49),trim(CHALK,.5),2.4,6.)
    line(p+Vector2(72,49),p+Vector2(72.+d.progress()*156.,49),YOLK,4.6,true)
    dot(p+Vector2(72.+d.progress()*156.,49),6.4,COCOA)
    dot(p+Vector2(72.+d.progress()*156.,49),5.2,FOAM)
    if j.showing_rival() and is_finite(j.split) and j.started and d.time>2.:
        var gain:=j.split<.0
        badge(at+Vector2(121.,96.),("%+.1f s"%j.split)+("  rival" if j.invitation else "  best"),"clock",196.,PINE if gain else RUST,IVORY,19)
    if d.load_state.health<.995:
        var next:=at+Vector2(0.,151. if j.showing_rival() and is_finite(j.split) and j.started and d.time>2. else 81.)
        var life:=d.load_state.health
        var ink:=MINT if life>=.84 else (YOLK if life>.38 else RED)
        var box:=Rect2(next,Vector2(176.,50.))
        board(box,13.,INK,BLACK,3.)
        symbol("cube",next+Vector2(23.,25.),14.,IVORY,COCOA)
        text_at("%d%%"%roundi(life*100.),next+Vector2(112.,24.),19,IVORY,.0,53.)
        bar(Rect2(next+Vector2(44.,20.),Vector2(61.,10.)),life,ink,BLACK,STEEL)
    var remain:=maxi(0,roundi(d.target-d.s))
    if remain<80:
        var p2:=Vector2(mid,134. if d.job.kind in FORMS else 102.)
        badge(p2,"%d m"%remain,"flag",129.,PINE,IVORY,23)

func _hint(d:Drive) -> void:
    var payload:=d.load_state
    var j:Journey=host.journey
    var badge_at:=Vector2(mid,h-91.)
    var face:=IVORY
    var t:=""
    var tone:=COCOA
    var icon:="warning"
    var low:=false
    if not j.started:
        icon="road"
        if host.touch():
            t="Hold the green pedal to start"
        else:
            t="Hold "+host.key_name("gas")+" to start"
        tone=PINE
    elif d.offroad:
        t="Ease back onto the road"
        tone=RUST
    elif d.hint and d.hint.kind!="puddle":
        var hint:Dictionary=d.hint
        t=WARN.get(hint.kind,"Slow down")
        if hint.has("wait") and float(hint.wait)>.0:t+="   %d s"%ceili(float(hint.wait))
        elif hint.d>0:t+="   %d m"%ceili(hint.d)
        if hint.kind in ["park","traffic","rolling"]:
            var x:=float(hint.get("x",0.))
            if absf(x)>.4:icon="back" if x>.0 else "right"
        tone=RUST if d.overspeed or d.v>9. else UMBER
    elif d.job.kind=="haunt" and payload.shiver>.13:
        t="Honk   "+host.key_name("horn")
        tone=RUST
        icon="sound"
    elif payload.feel and payload.sway.length()>.6:
        # The save: drive back under the load. Positive sway leans to the driver's left.
        t="Steer left to catch it" if payload.sway.x>0. else "Steer right to catch it"
        icon="back" if payload.sway.x>0. else "right"
        tone=RUST
    elif payload.risk>.74:
        if d.job.kind=="cold": t="Ice melting"
        elif d.job.kind in ["bear","quiet","live"]: t="Coast to quiet the load"
        elif d.job.kind=="hot":t="Slow down to cool off"
        elif payload.brace<.08:t="Slow down"
        elif not payload.holding:t="Brace   "+host.key_name("brace")
        else:t="Ease off"
        tone=RUST
    elif d.overspeed and d.steering_assist!=0:
        t="Brake before the bend"
        var turn_dir:=d.route.bend(d.s+maxf(d.v,6.),6.)
        if absf(turn_dir)>.009:icon="right" if turn_dir<.0 else "back"
        tone=RUST
    elif signal_time>.0:
        t=pass_message
        icon="check" if pass_color!=RUST and pass_color!=RED else "warning"
        tone=pass_color
        low=true
    elif j.earth.turnout.nearby(d.s):
        t="Say hello   •   "+host.key_name("horn") if not host.touch() else "Say hello with the horn"
        icon="sound"
        tone=SEA
        low=true
    elif host.profile.prefs.guide and host.profile.medals(0)==0 and d.job.key==0:
        var left:String=host.key_name("left")
        var right:String=host.key_name("right")
        var foot:String=host.key_name("brake")
        var protect:String=host.key_name("brace")
        if d.time<3.72:
            t="Catch the stamps" if host.touch() else "Steer with %s and %s  •  Catch the stamps"%[left,right]
            icon="mail"
        elif d.time<7.3:t="Brake before a turn" if host.touch() else "Tap %s before a turn"%foot
        elif d.time<10.5:t="Cake leaning? Steer the same way"
        elif d.time<13.24:
            icon="shield"
            t="Hold Brace to steady the cake" if host.touch() else "Hold %s to steady the cake"%protect
        elif d.time<17.:
            icon="clock"
            t="Let go to recharge"
        tone=SEA
        low=true
    if host.touch():badge_at.y=h-112.
    if t:
        var visible_width:=minf(616.,maxf(211.,measure(t,24)+78.))
        if low:badge_at.y+=14.
        var b:=Rect2(badge_at-Vector2(visible_width*.5,25.),Vector2(visible_width,50.))
        if not low and tone==RUST:
            var danger:=smoothstep(.5,.99,payload.risk)
            b.position.y-=3.75*danger*float(host.profile.prefs.shake)*sin(tm*14.)
        board(b,20.,tone,tone.darkened(.33),3.,false)
        symbol(icon,b.position+Vector2(31,25.),16.,FOAM,tone)
        text_at(t,b.get_center()+Vector2(16,0),24,face,.5,b.size.x-59.)
    if host.profile.prefs.captions and not j.audio.caption.is_empty():
        hint_line(j.audio.caption,Vector2(mid,h-154.))
    if camera_time>.0:
        var msg:String=["Chase camera","High camera","Cargo camera"][j.camera.mode]
        badge(Vector2(w-155.,157.),msg,"eye",232.,STEEL)

func _touch_control(tag:String,p:Vector2,dim:Vector2,text:String,glyph:String,ink:Color) -> void:
    var box:=Rect2(p-dim*.5,dim)
    drive_buttons[tag]=box
    var glow:=host.touch_held(tag) as bool
    var bg:=ink.lightened(.21) if glow else ink
    felt(box,29.,trim(bg,1. if glow else .86))
    if glyph:symbol(glyph,p-Vector2(0.,14. if text else .0),minf(32.,dim.y*.3),IVORY,bg)
    if text:text_at(text,p+Vector2(0.,24. if glyph else .0),21,IVORY,.5,dim.x-6.)

func _control_hints(d:Drive) -> void:
    var l:=d.load_state
    var pos:=Vector2(142.,h-57.)
    var touch:=host.touch() as bool
    if touch:
        _touch_control("left",Vector2(86.,h-96.),Vector2(123.,132.),"","prev",INK)
        _touch_control("right",Vector2(226.,h-96.),Vector2(123.,132.),"","next",INK)
        _touch_control("horn",Vector2(103.,h-224.),Vector2(115.,87.),"Horn","sound",STEEL)
        _touch_control("brace",Vector2(w-336.,h-120.),Vector2(123.,103.),"Brace","shield",SEA)
        _touch_control("brake",Vector2(w-197.,h-102.),Vector2(114.,136.),"Brake","down",RUST)
        _touch_control("gas",Vector2(w-68.,h-130.),Vector2(103.,192.),"Go","up",PINE)
        pos=Vector2(w-334.,h-44.)
        bar(Rect2(pos-Vector2(56.,6.),Vector2(112.,12.)),l.brace,SKY,INK,IVORY)
        return
    if host.profile.prefs.guide or l.holding or l.brace<.997:
        var face:=SKY if l.holding else FOAM
        var rect:=Rect2(pos-Vector2(112.,32.),Vector2(224.,64.))
        board(rect,15.,INK,BLACK,3.)
        decal(pos+Vector2(-109.,-29.),Rect2(537.,48.*int(l.holding),48.,48.))
        text_at("Bracing" if l.holding else "Brace",pos+Vector2(-61.,-8.),21,face,.0,88.)
        var hint:String=host.key_name("brace")
        pill(pos+Vector2(62.,-8.),Vector2(76.,25.),8.,face)
        text_at(hint,pos+Vector2(62.,-9.),17,COCOA,.5,65.,true)
        bar(Rect2(pos+Vector2(-89.,13.),Vector2(180.,10.)),l.brace,SKY if l.brace>.088 else FLAME,INK,STEEL)
    if not host.journey.started and host.profile.prefs.guide:
        var tutorial:="%s / %s  Steer       %s  Brake       %s  Horn       %s  View"%[host.key_name("left"),host.key_name("right"),host.key_name("brake"),host.key_name("horn"),host.key_name("camera")]
        hint_line(tutorial,Vector2(mid,h-35.))

## Ordinary deliveries and requests from the field guide use the same
## subject order as the camera. Let new drivers finish the cake first.
func _wild_shot(j:Journey,d:Drive) -> void:
    if camera_time>.0 or j.rush or host.profile.medals(0)==0:return
    var animal:int=host.profile.safari.closest(j.houses.shore.exhibits,d.s)
    if not animal:return
    var label:String=host.board.label(animal)
    chip("wild_shot",Vector2(w-168.,174.),Vector2(288.,63.),label,"photo",YOLK,TARMAC,26,"Photograph "+label)

func _driving() -> void:
    var j:Journey=host.journey
    var d:=j.d
    var low:bool=not host.profile.prefs.guide
    var handheld:=host.touch() as bool
    if incident>.0:
        fade(true,.29,incident*.46)
        fade(false,.27,incident*.68)
    _dial(d)
    _speed(d,Vector2(w-107.,h-101.) if not handheld else Vector2(w-120.,h-319.))
    if not low or d.time_left()<12. or d.load_state.health<.92 or stamp_time>.0 or d.progress()<.047:
        _race(d,Vector2(24.,24.))
    _corner("pause",Vector2(w-56.,57.),0)
    if not low or handheld:
        _corner("view",Vector2(w-128.,57.),1)
        _corner("photo",Vector2(w-196.,57.),2)
        _wild_shot(j,d)
    _control_hints(d)
    _hint(d)

func _loading() -> void:
    var j:Journey=host.journey
    if j.phase==Journey.SPILL or j.phase==Journey.PARK:return
    var pickup:=j.phase==Journey.LOADING
    var item:String=host.board.label(j.job.cargo) if pickup else _address(j.job.end)
    var action:="Picking up" if pickup else "Delivering to"
    var prefix:=measure(action,23)
    var width:=minf(w*.39,prefix+measure(item,26)+67.)
    # Keep the handoff and the courier's feet clear in the middle.
    var p:=Vector2(23.,h-59.)
    soft(Rect2(p-Vector2(0.,28.),Vector2(width,56.)),19.,trim(TARMAC,.93))
    text_at(action,p+Vector2(19.,0.),23,SKY,.0)
    dot(p+Vector2(prefix+34.,0.),3.,SKY)
    text_at(item,p+Vector2(prefix+49.,0.),26,IVORY,.0,width-prefix-67.)
    if j.phase in [Journey.LOADING,Journey.HANDOFF]:
        chip("skip",Vector2(w-106.,h-59.),Vector2(146.,51.),"Skip","next",FOAM,COCOA,22)

func _photo() -> void:
    if host.hide_ui:return
    var guide=host.profile.safari
    var pad:bool=host.is_pad()
    var touch:bool=host.touch() and not pad
    var framed:bool=host.framed_print
    fade(true,.19,.53)
    fade(false,.18,.55)
    back()
    if guide.nearby:
        var id:int=guide.subject()
        var title:String=host.board.label(id) if id else "Vehicle"
        var active:bool=id and guide.framed(host.journey.camera,host.journey.earth)==id
        var swap:="D-pad" if pad else ("Switch" if touch else "[   ]")
        var visit=host.journey.visits
        if visit.shop:title=visit.shop.site.title
        elif not id and guide.nearby[0].has("shop"):title="Visit "+guide.nearby[0].title
        var has_tab:bool=id or visit.shop
        var width:=421. if visit.shop else (482. if not id else 369.)
        chip("catch",Vector2(mid-149. if has_tab else mid,62.),Vector2(width,64.),title+"   •   "+swap,"next",FOAM,TARMAC,27,"Switch subject")
        if visit.shop:
            var word:="Hold still" if visit.left>0. else "Wind the key"
            if pad:word+="   R3"
            elif not touch:word+="   "+host.key_name("horn")
            chip("clockwork",Vector2(mid+216.,62.),Vector2(277.,64.),word,"pause" if visit.left>0. else "again",BUTTER,TARMAC,26)
            if host.profile.prefs.captions and visit.ttl>.0:
                var pos:=Vector2(mid,h-162.)
                var space:=measure(visit.caption,23,true)+45.
                pill(pos,Vector2(space,46.),15.,TARMAC)
                text_at(visit.caption,pos,23,IVORY,.5,space-28.,true)
        if id:
            var check:String="In frame" if guide.seen.has(id) else "In frame    +%d"%guide.FEE
            badge(Vector2(mid+190.,62.),check if active else "Reframe subject","photo",263.,PINE if active else RUST,IVORY,24)
    else:
        text_at("Photo mode",Vector2(mid,45.),37,IVORY,.5,623.,false,6,TARMAC)
        var tip:="Drag to orbit   •   Scroll to zoom"
        if pad:tip="Right stick to orbit   •   Triggers to zoom"
        elif touch:tip="Drag to orbit   •   Pinch or tap + / − to zoom"
        text_at(tip,Vector2(mid,91.),23,IVORY,.5,w-555.,true,5,TARMAC)
    round_button("center",Vector2(w-65.,62.),"again","Reset camera",31.)
    round_button("plus",Vector2(w-65.,cy-62.),"plus","Zoom in",33.)
    round_button("minus",Vector2(w-65.,cy+62.),"minus","Zoom out",33.)
    # Both lower corners belong to the subject and the postmark.
    var y:=176.
    chip("hide",Vector2(161.,y),Vector2(263.,68.),"Preview","eye",FOAM,TARMAC,28,"Press anywhere to return")
    _frame_switch(Vector2(mid,h-67.),framed)
    var stamps_y:=y+112.
    if framed:chip("stamps",Vector2(159.,stamps_y),Vector2(259.,68.),"Stamps   %d / 7"%host.profile.collected,"mail",FOAM,TARMAC,27)
    if host.profile.all_letters():
        var pose:String=["Call Nell","Move Nell","Send Nell off"][host.journey.picture_side]
        chip("invite",Vector2(159.,y+224.),Vector2(259.,68.),pose,"mail",FOAM,TARMAC,28)
    var label:="Save postcard" if framed else "Save photo"
    chip("snap",Vector2(w-198.,y),Vector2(335.,73.),label,"photo",BUTTER,TARMAC,31)

func _frame_switch(p:Vector2,on:bool) -> void:
    var box:=Rect2(p-Vector2(174.,34.),Vector2(348.,68.))
    var lit:=register("frame_photo",box,"Switch between a plain photo and a postcard")
    var rise:=4. if down=="frame_photo" else (-2. if lit else .0)
    p.y+=rise
    box.position.y+=rise
    enamel(box,21.,IVORY if lit else FOAM,CRUST,5.-rise,3.,lit)
    symbol("mail",p-Vector2(131.,0.),21.,TARMAC,FOAM)
    text_at("Postcard",p-Vector2(43.,0.),28,TARMAC,.5,132.)
    var track:=p+Vector2(93.,0.)
    pill(track,Vector2(122.,45.),22.,PINE if on else STEEL)
    dot(track+Vector2(38. if on else -38.,0.),17.,IVORY)
    text_at("On" if on else "Off",track+Vector2(-16. if on else 16.,0.),23,IVORY)
