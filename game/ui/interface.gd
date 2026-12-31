## The main CanvasLayer. Buttons are authored on their visible surfaces.
## No invisible input layer can survive a page change.
extends "res://ui/twist.gd"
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
var rested:=false

func tick(dt:float) -> void:
    step_ui(dt)
    gauges(dt)
    ttl=move_toward(ttl,0.,dt)
    flash=move_toward(flash,0.,dt*3.1)
    if toast and ttl<=.0:toast=""
    for i in range(fx.size()-1,-1,-1):
        fx[i].t+=dt
        if fx[i].t>fx[i].life:fx.remove_at(i)
    # The gauges read just as well at half the rate, and drawing them is a fifth of a frame.
    rested=view=="drive" and not rested and dt<.025
    if not rested:queue_redraw()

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

func _title_logo(p:Vector2,amount:=1.) -> void:
    turn(p,-.084,amount)
    for n in 2:
        var t:String=["DON’T","DROP IT!"][n]
        var s:int=[105,142][n]
        var first:=n==0
        var at:=Vector2(-13.,-62. if first else 42.)
        var row_limit:=446. if first else 612.
        var fill:=IVORY if first else YOLK
        var side:=Color("e6b575") if first else FLAME
        text_at(t,at+Vector2(-3.,16.),s,COCOA,.5,row_limit,false,29,trim(BLACK,.34))
        text_at(t,at+Vector2(0.,10.),s,COCOA,.5,row_limit,false,27,Color("431f20"))
        text_at(t,at,s,COCOA,.5,row_limit,false,25,Color("431f20"))
        text_at(t,at+Vector2(1.,7.),s,side,.5,row_limit,false,10,COCOA)
        text_at(t,at,s,fill,.5,row_limit)
    for row in [-1.,1.]:
        var a:=float(row)
        for i in 3:
            var v:=Vector2(a,-.33-i*.28).normalized()
            var loc:=Vector2(a*179.-13.,-36.)+v*(30.+i*13.)
            line(loc,loc+v*(51.-i*7.),COCOA,12.,true)
            line(loc,loc+v*(51.-i*7.),SUN,6.,true)
    begin_print()

func _splash() -> void:
    draw_rect(whole(),Color("326877"))
    for i in 48:
        var angle:=i*TAU/48.-.2+age*.017
        var tip:=maxf(w,h)
        var a:=Vector2.from_angle(angle)*tip
        var b:=Vector2.from_angle(angle+.055)*tip
        poly(PackedVector2Array([home,home+a,home+b]),trim(IVORY,.023))
    _title_logo(home-Vector2(.0,61.),.88)
    var f:=clampf(host.boot_progress,.03,1.)
    bar(Rect2(mid-219.,cy+152.,438.,17.),f,YOLK,COCOA,FOAM)
    text_at("Opening the garage",home+Vector2(.0,204.),23,IVORY,.5,448.,true)

func _opening() -> void:
    fade(false,.36,.53)
    fade(true,.233,.27)
    var at:=Vector2(w*.272,cy-65.)
    var scale_ratio:=clampf(w/1557.,.7,1.03)
    var bob:=float(host.profile.prefs.shake)*3.*sin(tm*2.43)
    _title_logo(at+Vector2(0,bob),scale_ratio)
    var p:=at+Vector2(-7.,176.)
    chip("start",p,Vector2(310.,73.),"Open garage" if host.profile.scores else "Start driving","play",YOLK,COCOA,34)
    var input:String="Press Enter or click to start"
    if host.is_pad():input="Press A to start"
    elif host.touch():input="Tap to start"
    text_at(input,p+Vector2(0,71.),20,IVORY,.5,488.,true,4,COCOA)
    round_button("settings",Vector2(w-58.,59.),"config","Options",30.)
    if own_window:round_button("quit",Vector2(55.,h-59.),"close","Quit game",26.)
    if host.profile.save_problem:hint_line(host.profile.save_problem,Vector2(mid,h-59.))

func _draw() -> void:
    if not host:return
    resize_print()
    begin_print()
    buttons.clear()
    drive_buttons.clear()
    hint=""
    shown_frames+=1
    if not visible:return
    match view:
        "splash":_splash()
        "opening":_opening()
        "garage":_garage()
        "jobs":_pinned_board()
        "freight":_manifest()
        "ticket":_ticket()
        "shop","fleet":_bench()
        "shelf":_shelf()
        "collection":_catalog()
        "studio":_studio()
        "album":_album()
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
    if via_keys and buttons and not buttons.has(focus):
        focus=focus_default()
    if not via_keys:
        hover=target_at(point)
    for bit in fx:
        var t:=float(bit.t)
        var p:Vector2=bit.p+bit.v*t+Vector2(0.,395.*t*t)
        var u:=1.-smoothstep(float(bit.life)*.6,bit.life,t)
        if u<=.02:continue
        if bit.gold:coin(p,11.*u)
        else:star(p,12.*u,FOAM,GOLD,.091,4)
    if not host.drag:tooltip()
    if toast:
        var y:=h-143. if view not in ["ticket","shop","fleet","drive","paid"] else 157.
        var at:=Vector2(mid,y-24.*(1.-smoothstep(.0,.27,ttl)))
        var width:=clampf(measure(toast,23,true)+76.,163.,w-80.)
        board(Rect2(at-Vector2(width*.5,24.),Vector2(width,48.)),18.,toast_tint,toast_tint.darkened(.37),4.)
        text_at(toast,at,22,IVORY,.5,width-35.,true)
    if host.journey and view in ["loading","drive"] and host.journey.veil()>.0:
        shade(host.journey.veil(),COCOA)
    if veil>.0:shade(veil,BLACK)
    if flash>.0:shade(flash*.73,FOAM)
    if debug:
        var fps:=Engine.get_frames_per_second()
        var ram:=int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
        var draws:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
        hint_line("%d FPS   •   %d draws   •   %d MiB"%[fps,draws,ram],Vector2(mid,23.))
