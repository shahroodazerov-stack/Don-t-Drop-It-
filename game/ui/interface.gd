## The main CanvasLayer. Buttons are authored on their visible surfaces.
## No invisible input layer can survive a page change.
extends "res://ui/letters.gd"
var render_error:=""
var toast:=""
var toast_tint:=PINE
var ttl:=.0
var veil:=0.
var shown_frames:=0
var debug:=false
var neutral:=.0
var log_frames:=[]
var hovered_tip:=""
var fx:=[]
var flash:=.0

func new_sheet(key:String,primary:="") -> void:
    var resume_cut:=view in ["photo","letters"] and key in ["paid","crash"]
    if theatre:_put_away()
    if key=="letters":_take_out()
    super(key,primary)
    if key in ["garage","ticket","shop","fleet"]:
        resize_print()
        _room_frame()
    fx.clear()
    if resume_cut and host.journey:age=host.journey.seconds

func tick(dt:float) -> void:
    step_ui(dt)
    if theatre:theatre.tick(dt)
    # A tray selection can change the open space without changing pages.
    if view=="shop":_room_frame()
    gauges(dt)
    ttl=move_toward(ttl,0.,dt)
    flash=move_toward(flash,0.,dt*3.1)
    if toast and ttl<=.0:toast=""
    for i in range(fx.size()-1,-1,-1):
        fx[i].t+=dt
        if fx[i].t>fx[i].life:fx.remove_at(i)
    queue_redraw()

func notice(t:String,color:=PINE,duration:=2.29) -> void:
    toast=t
    ttl=duration
    toast_tint=color
    queue_redraw()

func twinkle(pos:Vector2,quantity:=14,coin_shower:=false) -> void:
    for i in quantity:
        var angle:=float(i)*2.3999
        var v:=Vector2.from_angle(angle)*randf_range(114.,338.)+Vector2(0,-245.)
        fx.append({"p":pos,"v":v,"t":.0,"life":randf_range(.42,.95),"gold":coin_shower})

# The same hand-cut lettering hangs over the loading road and the truck.
const WORDMARK:=preload("res://ui/wordmark.svg")

func _title_logo(p:Vector2,width:float,angle:=.0) -> void:
    var size:=Vector2(width,width*WORDMARK.get_height()/WORDMARK.get_width())
    turn(p,angle)
    draw_texture_rect(WORDMARK,Rect2(-size*.5,size),false)
    begin_print()

func _splash() -> void:
    draw_rect(whole(),Color("275c63"))
    _title_logo(home-Vector2(0.,62.),646.)
    var start:=home+Vector2(-232.,161.)
    var finish:=home+Vector2(232.,161.)
    var f:=clampf(host.boot_progress,.0,1.)
    var truck:=start.lerp(finish,f)
    line(start,finish,TARMAC,10.,true)
    dash(start,finish,trim(IVORY,.54),2.7,8.)
    line(start,truck+Vector2(.1,0.),BUTTER,6.,true)
    symbol("truck",truck-Vector2(0.,21.),22.,IVORY,TARMAC)
    text_at("Opening the garage",home+Vector2(0.,206.),24,IVORY,.5,450.,true)

func _start_button(p:Vector2) -> void:
    var touch:bool=host.touch() and not host.is_pad()
    var size:=Vector2(388. if touch else 492.,104.)
    var zone:=Rect2(p-size*.5,size)
    var lit:=register("start",zone.grow(6.))
    var held:=down=="start"
    var rise:=6. if held else (-3. if lit else 0.)
    p.y+=rise
    turn(p,-.029)
    var half:=size.x*.5
    var outline:=PackedVector2Array([Vector2(29.-half,-48.),Vector2(half-18.,-48.),
        Vector2(half,-31.),Vector2(half,30.),Vector2(half-18.,48.),Vector2(29.-half,48.),
        Vector2(-half,16.),Vector2(-half,-16.)])
    var shape:=outline.duplicate()
    shape.append(shape[0])
    for i in shape.size():shape[i].y+=9.-rise
    draw_polyline(shape,TARMAC,15.,true)
    draw_polyline(shape,Color("c34727"),8.,true)
    var face:=Color("ffe49d") if lit else Color("ffcd40")
    poly(outline,face)
    outline.append(outline[0])
    draw_polyline(outline,TARMAC,7.,true)
    for s:float in [-1.,1.]:
        line(Vector2(36.-half,39.*s),Vector2(half-22.,39.*s),Color("c57623"),2.)
    var x:=56.-half
    dot(Vector2(x,.0),32.,Color("ba3e32"))
    arc(Vector2(x,.0),30.,.0,TAU,FOAM,2.)
    symbol("play",Vector2(x+2.,.0),17.,IVORY,RED)
    var label:="Open garage" if host.profile.scores else "Deliver the cake"
    text_at(label,Vector2(34. if touch else -17.,.0),36,TARMAC,.5,268.)
    if not touch:
        var key:=Vector2(half-64.,.0)
        dash(key-Vector2(56.,36.),key-Vector2(56.,-36.),Color("b46a25"),2.,5.)
        if host.is_pad():
            dot(key,25.,TARMAC)
            text_at("A",key,31,IVORY)
        else:
            soft(Rect2(key-Vector2(44.,24.),Vector2(88.,48.)),7.,INK)
            text_at("Enter",key,21,IVORY,.5,78.,true)
    begin_print()

func _invitation(p:Vector2) -> void:
    var note:Dictionary=host.invitation
    p.y=minf(p.y,h-189.)
    var page:=Rect2(p-Vector2(285.,63.),Vector2(570.,157.))
    board(page,21.,FOAM,CRUST,6.)
    var top:=p-Vector2(0.,22.)
    symbol("mail",top-Vector2(243.,0.),23.,PINE,FOAM)
    text_at(host.board.all[note.id].title,top-Vector2(205.,0.),29,TARMAC,.0,321.)
    for i in 3:print_tile(Tile.WON if i<note.stars else Tile.EMPTY,top+Vector2(151.+44*i,0.),19.)
    chip("start",p+Vector2(0.,45.),Vector2(538.,77.),"Race  "+race_time(note.times[-1]),"play",BUTTER,TARMAC,36)
    chip("normal_start",p+Vector2(0.,149.),Vector2(254.,65.),"Play solo","",TARMAC,IVORY,27)

func _opening() -> void:
    fade(true,.19,.21)
    fade(false,.23,.31)
    var mood:=float(host.profile.prefs.shake)
    var width:=minf(w*.442,764.)
    var at:=Vector2(w*.255,cy-74.)
    var u:=clampf(age/.48,.0,1.)
    var bounce:=sin(u*TAU*1.4)*pow(1.-u,2.)
    var bob:=mood*(2.5*sin(tm*2.25)-51.*(1.-smoothstep(.0,.28,u))+22.*bounce)
    var angle:=mood*(-.057*bounce+.006*sin(tm*2.25-.8))
    at.y+=bob
    _title_logo(at,width,angle)
    if host.barn:
        var perch:=at+Vector2(-.241,-.165).rotated(angle)*width
        host.barn.perch(to_screen(perch),width*.079*ui_scale)
    if host.invitation:
        _invitation(at+Vector2(0.,width*.256+79.))
    else:_start_button(at+Vector2(0.,width*.256+71.))
    round_button("settings",Vector2(w-68.,66.),"config","Options",35.)
    if own_window:round_button("quit",Vector2(64.,h-65.),"close","Quit game",31.)
    if host.profile.save_problem:hint_line(host.profile.save_problem,Vector2(mid,h-60.))

func _draw() -> void:
    if not host:return
    resize_print()
    _room_frame()
    begin_print()
    buttons.clear()
    drive_buttons.clear()
    hint=""
    shown_frames+=1
    if not visible or host.hide_ui:return
    match view:
        "splash":_splash()
        "opening":_opening()
        "garage":_garage()
        "ledger":_ledger()
        "jobs":_pinned_board()
        "freight":_manifest()
        "ticket":_ticket()
        "shop","fleet":_bench()
        "shelf":_shelf()
        "collection":_catalog()
        "studio":_studio()
        "album":_album()
        "stamps":_stamp_book()
        "letters":_letters()
        "wildlife":_safari()
        "print":_enlargement()
        "settings":_options()
        "help":_help()
        "packing":_packing()
        "loading":_loading()
        "drive":_driving()
        "crash":_crash()
        "paid":_payment()
        "pause":_pause()
        "photo":_photo()
        "confirm":_confirm()
        "credits":_credits()
        "licenses":_licenses()
        "error":
            shade(.78)
            paragraph(render_error,home-Vector2(0,69),762.,26,FOAM,.5)
            chip("home",home+Vector2(0,116.),Vector2(267,61),"Quit","close",SUN)
    if view=="paid" and host.profile.counter.busy=="ad" and not host.profile.counter.presenting:
        buttons.clear()
        shade(.62)
        text_at("Loading ad…",home-Vector2(0.,57.),38,IVORY,.5)
        chip("skip_ad",home+Vector2(0.,53.),Vector2(334.,82.),"Keep driving","back",FOAM,COCOA,31)
    if via_keys and buttons and not buttons.has(focus):
        focus=focus_default()
    if not via_keys:
        # Don't leave a tooltip or rollover on the next screen at the
        # coordinates where a finger was last lifted.
        hover="" if by_finger and not down else target_at(point)
    for bit in fx:
        var t:=float(bit.t)
        var p:Vector2=bit.p+bit.v*t+Vector2(0.,395.*t*t)
        var u:=1.-smoothstep(float(bit.life)*.6,bit.life,t)
        if u<=.02:continue
        if bit.gold:coin(p,11.*u)
        else:star(p,12.*u,FOAM,GOLD,.091,4)
    if not host.drag:tooltip()
    if toast:_toast()
    if host.journey and view in ["loading","drive"] and host.journey.veil()>.0:
        shade(host.journey.veil(),COCOA)
    if veil>.0:shade(veil,BLACK)
    if flash>.0:shade(flash*.73,FOAM)
    if debug:
        var fps:=Engine.get_frames_per_second()
        var ram:=int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
        var draws:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
        hint_line("%d FPS   •   %d draws   •   %d MiB"%[fps,draws,ram],Vector2(mid,23.))

## A trophy choice should leave the customer's note and the stage clear.
func _toast() -> void:
    var y:=h-143. if view not in ["ticket","shop","fleet","drive"] else 157.
    var at:=Vector2(mid,y)
    var available:=w-80.
    if view=="paid":
        var left:=maxf(w*.052,46.)+475.
        var right:=w-345.
        at=Vector2((left+right)*.5,65.)
        available=right-left
    if view=="jobs":
        # A locked route replaces the usual district progress line.
        at=home+Vector2(0.,251.)
        available=856.
    elif view=="shelf":
        at=Vector2(mid,88.)
        available=w-455.
    else:at.y-=18.*(1.-smoothstep(.0,.27,ttl))
    var width:=clampf(measure(toast,22,true)+48.,163.,available)
    var wrapped:=measure(toast,22,true)>width-31.
    var size:=Vector2(width,72. if wrapped else 48.)
    board(Rect2(at-size*.5,size),18.,toast_tint,toast_tint.darkened(.37),4.)
    if wrapped:paragraph(toast,at-Vector2(0.,12.),width-28.,21,IVORY,.5)
    else:text_at(toast,at,22,IVORY,.5,width-31.,true)
