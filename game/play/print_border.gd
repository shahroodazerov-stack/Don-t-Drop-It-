## A photo keeps its full screen dimensions. The same printing plate is used
## for the fullscreen preview and for the one frame the camera saves.
extends "res://ui/ink.gd"

const Board:=preload("res://play/dispatch.gd")
const SKY_MAIL:=Color("347895")
const RED_MAIL:=Color("ba5347")
const CANCEL:=Color("253e50dc")
const MONTHS:=["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"]
const BORDER:=17.
const FOOT:=78.

var district:int
var subject:int
var choice:=-1
var date:String

func compose(game,creature:int) -> void:
    setup(game)
    name="Postcard"
    choice=game.profile.postage
    district=game.journey.job.zone
    subject=creature if creature else game.journey.job.cargo
    var today:=Time.get_date_dict_from_system()
    date="%02d %s %02d"%[today.day,MONTHS[today.month-1],int(today.year)%100]
    # Reuse the album's atlas cache, including its ten-page limit.
    deck=game.ui.deck
    page_use=game.ui.page_use
    queue_redraw()

func _draw() -> void:
    # The exported print covers the whole picture, including the areas
    # reserved for the phone's camera cutout and home indicator.
    var screen:=get_viewport_rect().size
    ui_scale=maxf(.075,minf(screen.x/1060.,screen.y/820.))
    page_origin=Vector2.ZERO
    w=screen.x/ui_scale
    h=screen.y/ui_scale
    begin_print()
    var image:=Rect2(BORDER,BORDER,w-2.*BORDER,h-BORDER-FOOT)
    for bar in [Rect2(0.,0.,w,BORDER),Rect2(0.,0.,BORDER,h),
                Rect2(w-BORDER,0.,BORDER,h),Rect2(0.,h-FOOT,w,FOOT)]:
        draw_rect(bar,FOAM)
        draw_texture_rect_region(FELT,bar,bar.grow(1.),trim(FOAM,.58))
    draw_rect(image.grow(1.),Color("5134227d"),false,2.,true)
    _stripes(Vector2(20.,4.),9)
    _stripes(Vector2(w-248.,h-13.),7)
    var at:=Vector2(37.,h-37.)
    turn(at+Vector2(16.,-2.),-.14)
    var heart:=PackedVector2Array()
    for i in 36:
        var t:=TAU*i/36.
        heart.append(Vector2(16.*pow(sin(t),3.),-13.*cos(t)+5.*cos(2.*t)+2.*cos(3.*t)+cos(4.*t)))
    poly(heart,RED_MAIL)
    var note:="Greetings from"
    turn(at+Vector2(46.,4.),-.038)
    text_at(note,Vector2.ZERO,26,RED_MAIL,.0,.0,true)
    begin_print()
    var start:=at+Vector2(63.+measure(note,26,true),-3.)
    text_at(Board.REGIONS[district],start,46,INK,.0,w-start.x-430.)
    _postage(Vector2(w-105.,h-99.))
    _cancel(Vector2(w-204.,h-61.))

func _stripes(at:Vector2,count:int) -> void:
    for i in count:
        var p:=at+Vector2(i*31.,0.)
        poly(PackedVector2Array([p,p+Vector2(19.,0.),p+Vector2(12.,9.),p+Vector2(-7.,9.)]),
            SKY_MAIL if i%2==0 else RED_MAIL)

func _postage(at:Vector2) -> void:
    turn(at,.092)
    if choice>=0:
        district_ink(choice)
        return
    var edge:=Rect2(-64.,-68.,128.,136.)
    draw_rect(Rect2(edge.position+Vector2(3.,5.),edge.size),SHADE)
    draw_rect(edge,IVORY)
    # The perforations follow the tilt of the stamp.
    for side in [-1.,1.]:
        for i in 12:
            dot(Vector2(64.*side,(i-5.5)*11.),4.9,IVORY)
            dot(Vector2((i-5.5)*10.7,68.*side),4.9,IVORY)
    var tint:Color=SWATCHES[district]
    draw_rect(edge.grow(-6.),tint)
    draw_rect(edge.grow(-10.),tint.lerp(IVORY,.79))
    dot(Vector2(15.,-11.),37.,tint.lerp(IVORY,.55))
    stamp(subject,Vector2(0.,-8.),Vector2(104.,91.))
    draw_rect(Rect2(-56.,32.,112.,28.),tint)
    text_at("AIR MAIL",Vector2(0.,45.),19,IVORY)

func _cancel(at:Vector2) -> void:
    turn(at,-.19)
    var center:=Vector2.ZERO
    dot(center,47.,trim(FOAM,.94))
    for radius in [41.,48.]:arc(center,radius,0.,TAU,CANCEL,2.7)
    print_tile(Tile.TRUCK,Vector2(0.,-21.),14.,CANCEL)
    for side in [-1.,1.]:
        line(Vector2(-39.,side*12.),Vector2(39.,side*12.),CANCEL,2.)
        star(Vector2(side*15.,23.),5.,CANCEL,CANCEL,0.)
    star(Vector2(0.,23.),8.,CANCEL,CANCEL,0.)
    text_at(date,center,17,CANCEL,.5,75.)
    for n in 3:
        var wave:=PackedVector2Array()
        for i in 45:
            wave.append(Vector2(-45.-i*3.,(n-1)*12.+cos(i*.19)*5.))
        draw_polyline(wave,CANCEL,3.,true)
    begin_print()
