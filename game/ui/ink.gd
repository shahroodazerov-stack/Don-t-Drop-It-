## Common lettering, paints, stamps and small hand-drawn symbols. Positions
## here are paper coordinates. One transform fits this to the actual window.
extends Control
const BOLD := preload("res://lettering/LondrinaSolid.ttf")
const HAND := preload("res://lettering/Grandstander.ttf")
const FELT := preload("res://lettering/felt.png")
const TARMAC := Color("172636")
const BUTTER := Color("ffc53a")
const COCOA := Color("502e23")
const UMBER := Color("824e32")
const NUT := Color("a6653d")
const WOOD := Color("ad6840")
const CRUST := Color("d99957")
const EDGE := Color("e4ae69")
const BISCUIT := Color("e8cb98")
const PAGE := Color("f5e3c4")
const FOAM := Color("fbf1da")
const IVORY := Color("fffaec")
const CHALK := Color("fffefe")
const YOLK := Color("ebb440")
const SUN := Color("f1ca5e")
const GOLD := Color("d58d36")
const FLAME := Color("de6d47")
const RED := Color("c94f40")
const RUST := Color("98443a")
const BLUE := Color("4983ab")
const WATER := Color("69a8bc")
const SEA := Color("2e6b71")
const INK := Color("26394a")
const STEEL := Color("395865")
const MINT := Color("7fb068")
const PINE := Color("3b7862")
const LEAF := Color("4b8058")
const SPRING := Color("abc065")
const LILAC := Color("9b8bb5")
const BERRY := Color("ca6b7e")
const SHADE := Color(.10,.08,.12,.31)
const BLACK := Color("22283a")
const TURN := PI*.5
const NOVIS := Color.TRANSPARENT
const SKY := Color("80c3d1")
const SWATCHES := [Color("99521e"),Color("36674f"),Color("276a7c"),Color("4a6788"),
    Color("a83f2d"),Color("775582"),Color("394875"),Color("943d2f")]
## Phones and browsers have no quit button and no folder to open.
var own_window:=not(OS.has_feature("mobile") or OS.has_feature("web"))
var regular:FontVariation
var printing:=Transform2D.IDENTITY
var w:=1440.
var h:=820.
var mid:=720.
var cy:=410.
var ui_scale:=1.
## Room kept free on each side for a camera notch, in the same units as w.
var verge:=0.
var page_origin:=Vector2.ZERO
var bleed:=Rect2(0.,0.,1440.,820.)
var home:=Vector2(720.,410.)
var tm:=.0
var host
var deck:={}
var page_use:=[]
var overprint:=false
var layout:=""

func setup(root_node:Node) -> void:
    name="Letterpress"
    host=root_node
    mouse_filter=MOUSE_FILTER_IGNORE
    texture_repeat=TEXTURE_REPEAT_ENABLED
    texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    regular=FontVariation.new()
    regular.base_font=HAND
    regular.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):660}
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    resize_print()

## The page is centred between the notch and the opposite rim. Preserve the
## vertical safe area independently (status bar, camera or home indicator).
static func safe_frame(screen:Vector2,glass:Vector2,free:Rect2) -> Rect2:
    var full:=Rect2(Vector2.ZERO,screen)
    if glass.x<=.0 or glass.y<=.0:return full
    var live:=free.intersection(Rect2(Vector2.ZERO,glass))
    if not live.has_area():return full
    var unit:=screen/glass
    var notch:=maxf(live.position.x,glass.x-live.end.x)*unit.x
    if notch*2.>=screen.x:return full
    return Rect2(notch,live.position.y*unit.y,screen.x-2.*notch,live.size.y*unit.y)

func _page_scale(size:Vector2) -> float:
    return minf(size.x/1340.,size.y/820.)

func resize_print() -> void:
    var screen:=get_viewport_rect().size
    var frame:=Rect2(Vector2.ZERO,screen)
    if OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android"):
        frame=safe_frame(screen,Vector2(DisplayServer.screen_get_size()),Rect2(DisplayServer.get_display_safe_area()))
    ui_scale=maxf(.075,_page_scale(frame.size))
    page_origin=frame.position/ui_scale
    bleed=Rect2(-page_origin,screen/ui_scale)
    verge=page_origin.x
    w=frame.size.x/ui_scale
    h=frame.size.y/ui_scale
    home=Vector2(w,h)*.5
    mid=w*.5
    cy=h*.5

func to_page(p:Vector2) -> Vector2:
    return p/ui_scale-page_origin

func to_screen(p:Vector2) -> Vector2:
    return (p+page_origin)*ui_scale

func whole() -> Rect2:
    return bleed

func begin_print() -> void:
    turn(Vector2.ZERO)

func turn(point:Vector2,rads:=.0,amount:=1.) -> void:
    printing=Transform2D(rads,Vector2.ONE*amount*ui_scale,.0,to_screen(point))
    draw_set_transform_matrix(printing)

func trim(ink:Color,alpha:float) -> Color:
    return Color(ink,ink.a*alpha)

## Londrina is cut narrow and small on its body, so it is set a size up.
func measure(t:String,sz:int,body:=false) -> float:
    var face:Font=regular if body else BOLD
    if not body:sz=roundi(sz*1.13)
    return face.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x

## Text positions are vertically centred on the optical midline. Fit small
## variations in translated names without depending on a system font.
func text_at(t:String,p:Vector2,sz:int,ink:=COCOA,align:=.5,limit:=.0,body:=false,outline:=0,stroke_ink:=COCOA) -> void:
    if t.is_empty():return
    var face:Font=regular if body else BOLD
    var font_size:=sz
    var width:=measure(t,font_size,body)
    if limit>.0 and width>limit:
        font_size=maxi(12,floori(float(font_size)*limit/width))
        width=measure(t,font_size,body)
        # A rounded font size can still be a pixel too wide per letter.
        while width>limit and font_size>12:
            font_size-=1
            width=measure(t,font_size,body)
    if not body:font_size=roundi(font_size*1.13)
    var pos:=(p+Vector2(-align*width,(face.get_ascent(font_size)-face.get_descent(font_size))*.5)).round()
    if outline:draw_string_outline(face,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,outline,stroke_ink)
    draw_string(face,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,ink)

func paragraph(t:String,p:Vector2,span:float,sz:int,ink:=COCOA,align:=.0,spacing:=1.17,body:=true,center_y:=false) -> float:
    var lines:=PackedStringArray()
    for piece in t.split("\n"):
        var line:=""
        for word in piece.split(" "):
            var next:=word if line.is_empty() else line+" "+word
            if line and measure(next,sz,body)>span:
                lines.append(line)
                line=word
            else:
                line=next
        lines.append(line)
    var step:=sz*spacing
    if center_y:p.y-=(lines.size()-1)*step*.5
    for line in lines:
        text_at(line,p,sz,ink,align,span,body)
        p.y+=step
    return lines.size()*step

func line(a:Vector2,b:Vector2,ink:Color,width:=3.,caps:=false) -> void:
    draw_line(a,b,ink,width,true)
    if caps:
        dot(a,width*.5,ink)
        dot(b,width*.5,ink)

## 128px cells. Each has an 8px border for minification and rotation.
const TILES:=preload("res://ui/tiles.svg")
enum Tile {
    DISC, ROUND, STAR, COIN, WON, EMPTY, TWINKLE, FLAG,
    PREV, NEXT, PAUSE, CONFIG, HOME, TRUCK, PHOTO, CHECK,
    LOCK, CUP, CUBE, WORK, MAIL, ROAD, SOUND, CLOSE,
    CAKE, HEART, STRAP, FISH, EGG, MILK, FUSE, ICE,
}

func print_tile(index:Tile,p:Vector2,r:float,ink:=Color.WHITE) -> void:
    if r<=.0 or ink.a<=.0:return
    var src:=Rect2(128.*(index%8)+8.,128.*(index>>3)+8.,112.,112.)
    draw_texture_rect_region(TILES,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),src,ink)

func dot(p:Vector2,r:float,ink:Color) -> void:
    print_tile(Tile.DISC,p,r,ink)

func arc(p:Vector2,r:float,a:float,b:float,hue:Color,width:=3.,caps:=false) -> void:
    if r<=.0 or width<=.0 or is_equal_approx(a,b):return
    draw_arc(p,r,a,b,clampi(ceili(r*absf(b-a)*.46),10,120),hue,width,true)
    if caps:
        dot(p+Vector2.from_angle(a)*r,width*.5,hue)
        dot(p+Vector2.from_angle(b)*r,width*.5,hue)

func poly(points:PackedVector2Array,hue:Color) -> void:
    draw_colored_polygon(points,hue)
    if hue.a>.99:
        points.append(points[0])
        draw_polyline(points,hue,.94,true)

## The four corners are quadrants of the first disc. Scale them together,
## leaving the middle texel to stretch across the centre. Four clear texels
## around the disc keep sloped edges smooth as cards rotate or shrink.
const DISC_SOURCE:=Rect2(4.,4.,120.,120.)
const EDGE_SIZE:=Vector2(59.5,59.5)

func soft(box:Rect2,r:float,hue:Color) -> void:
    if not box.has_area() or hue.a<=.0:return
    r=minf(r,minf(box.size.x,box.size.y)*.5)
    if r<1.:
        draw_rect(box,hue)
        return
    var ratio:=r/55.5
    draw_set_transform_matrix(printing.translated_local(box.position).scaled_local(Vector2.ONE*ratio))
    var dest:=Rect2(Vector2.ZERO,box.size/ratio).grow(4.)
    RenderingServer.canvas_item_add_nine_patch(get_canvas_item(),dest,DISC_SOURCE,TILES.get_rid(),
        EDGE_SIZE,EDGE_SIZE,RenderingServer.NINE_PATCH_STRETCH,RenderingServer.NINE_PATCH_STRETCH,true,hue)
    draw_set_transform_matrix(printing)

## The face moves, but a finger always hits the same part of the page.
func enamel(box:Rect2,r:float,face:Color,side:Color,depth:float,rim:float,lit:=false) -> void:
    var body:=Rect2(box.position,box.size+Vector2(0.,depth))
    if lit:
        # Keep focus visible against both cream paper and a dark room.
        soft(body.grow(rim+6.5),r+rim+6.5,TARMAC)
        soft(body.grow(rim+4.),r+rim+4.,IVORY)
    soft(body.grow(rim),r+rim,TARMAC)
    soft(body,r,side)
    soft(box,r,face.lightened(.38))
    var glint:=clampf(box.size.y*.046,1.8,4.)
    soft(Rect2(box.position+Vector2(0.,glint),box.size-Vector2(0.,glint)),r,face)

func pill(a:Vector2,b:Vector2,r:float,pigment:Color) -> void:
    soft(Rect2(a-b*.5,b),r,pigment)

func shade(amount:=.52,tint:=BLACK) -> void:
    draw_rect(whole().grow(1.),trim(tint,amount))

func fade(top:bool,portion:float=.21,strength:=.32) -> void:
    var a:=whole().position
    var b:=whole().end
    var outer:=a.y if top else b.y
    var inner:=lerpf(outer,b.y if top else a.y,portion)
    var p:=PackedVector2Array([Vector2(a.x,outer),Vector2(b.x,outer),Vector2(b.x,inner),Vector2(a.x,inner)])
    var shade0:=trim(BLACK,strength)
    var cloud:=trim(BLACK,0.)
    draw_polygon(p,PackedColorArray([shade0,shade0,cloud,cloud]))

func shadow(box:Rect2,r:=20.,amount:=1.) -> void:
    soft(Rect2(box.position+Vector2(0,8),box.size).grow(3.),r+3.,trim(SHADE,.48*amount))
    soft(Rect2(box.position+Vector2(0,6),box.size),r,trim(SHADE,.83*amount))

## A little fibre on the larger sheets. The grain follows the card.
func felt(box:Rect2,r:float,hue:Color) -> void:
    soft(box,r,hue)
    if minf(box.size.x,box.size.y)<139. or hue.a<.95:return
    r=clampf(r,2.,minf(box.size.x,box.size.y)*.5)
    var center:=box.get_center()
    var half:=box.size*.5-Vector2.ONE*r
    var outline:=PackedVector2Array()
    var uv:=PackedVector2Array()
    for i in 4:
        var start:=PI+i*TURN
        var corner:=center+half*Vector2.from_angle(start+TURN*.5).sign()
        for j in 5:
            var vertex:=corner+Vector2.from_angle(start+j*TURN*.25)*(r-1.)
            outline.append(vertex)
            uv.append((vertex-box.position)/380.)
    draw_polygon(outline,PackedColorArray([trim(hue,.77)]),uv,FELT)

func board(box:Rect2,r:=26.,fill:=PAGE,edge:=NUT,depth:=6.,raised:=true) -> void:
    if raised:shadow(box,r)
    var side:=Rect2(box.position,box.size+Vector2(0.,depth))
    soft(side.grow(1.85),r+1.85,edge.darkened(.31))
    soft(side,r,edge)
    felt(box,r,fill)
    if minf(box.size.x,box.size.y)>245.:corner_stitch(box,r,fill)

## A short line of thread turns each corner of a larger sheet.
func corner_stitch(box:Rect2,r:float,face:Color) -> void:
    var corner:=r-7.
    if corner<7.:return
    var ink:=face.darkened(.50) if face.get_luminance()>.5 else face.lightened(.64)
    var marks:=PackedVector2Array()
    for i in 4:
        var start:=PI+i*TURN
        var way:=Vector2.from_angle(start+TURN*.5).sign()
        var pivot:=box.get_center()+(box.size*.5-Vector2.ONE*r)*way
        for n in 3:
            var arc0:=start+TURN*(n+.19)/3.
            marks.append(pivot+Vector2.from_angle(arc0)*corner)
            marks.append(pivot+Vector2.from_angle(arc0+TURN*.22)*corner)
        for j in 3:
            var gap:=4.+12.*j
            marks.append(pivot+Vector2(corner,-gap)*way)
            marks.append(pivot+Vector2(corner,-gap-7.)*way)
            marks.append(pivot+Vector2(-gap,corner)*way)
            marks.append(pivot+Vector2(-gap-7.,corner)*way)
    draw_multiline(marks,trim(ink,.62),2.2,true)

func inset(box:Rect2,r:=15.,fill:=BISCUIT) -> void:
    soft(box.grow(1.),r+1.,fill.darkened(.22))
    soft(box,r,fill)

func dash(a:Vector2,b:Vector2,ink:Color,width:=2.,segment:=7.) -> void:
    draw_dashed_line(a,b,ink,width,segment,true,true)

func ribbon(p:Vector2,len_x:float,text:String,hue:=RED,sz:=29) -> void:
    var tail:=.5*len_x
    for s in [-1.,1.]:
        poly(PackedVector2Array([p+Vector2(s*(tail-14.),-14.),p+Vector2(s*(tail+24.),-10.),
            p+Vector2(s*(tail+12.),9.),p+Vector2(s*(tail+23.),28.),p+Vector2(s*(tail-14.),23.)]),hue.darkened(.24))
    board(Rect2(p-Vector2(tail,24),Vector2(len_x,47)),8.,hue,hue.darkened(.33),3.,false)
    text_at(text,p,sz,IVORY,.5,len_x-21.)

func button_pin(p:Vector2,r:=9.,color:=RED) -> void:
    dot(p+Vector2(1,r*.38),r+1.,SHADE)
    dot(p,r,color.darkened(.31))
    dot(p-Vector2(.47,r*.19),r*.86,color)
    for k in 2:dot(p+Vector2(r*(.5*k-.25),-r*.19),r*.13,color.darkened(.5))

func stamp(id:int,p:Vector2,fit:Vector2,ink:=Color.WHITE,cast:=true) -> void:
    if id<1 or id>1500:return
    var slot:=id-1
    var leaf:=slot>>6
    if not deck.has(leaf):
        if page_use.size()>=10:deck.erase(page_use.pop_front())
        deck[leaf]=load("res://stamps/page_%02d.png"%leaf)
    page_use.erase(leaf)
    page_use.append(leaf)
    var image:Texture2D=deck[leaf]
    if not image:return
    var dim:=Vector2(224,192)
    var index:=slot%64
    var area:=Rect2(Vector2(index%8*224,(index>>3)*192),dim)
    var span:=dim*minf(fit.x/dim.x,fit.y/dim.y)
    var dest:=Rect2(p-span*.5,span)
    if cast:
        var under:=Rect2(dest.position+Vector2(1.7,3.3),span)
        draw_texture_rect_region(image,under,area,trim(SHADE,.81*ink.a))
    draw_texture_rect_region(image,dest,area,ink)

func star(p:Vector2,r:float,hue:=YOLK,edge:=COCOA,depth:=.07,count:=5) -> void:
    var tile:=Tile.TWINKLE if count==4 else Tile.STAR
    if depth>.0:print_tile(tile,p,r*(1.+depth*1.65),edge)
    print_tile(tile,p,r,hue)

func stars(p:Vector2,n:int,r:=15.,offset:=.0) -> void:
    for k in 3:
        var q:=p+Vector2((k-1)*r*2.31,-offset if k==1 else 0.)
        print_tile(Tile.WON if k<n else Tile.EMPTY,q,r*1.1)

func coin(p:Vector2,r:=18.) -> void:
    print_tile(Tile.COIN,p,r)

func number(x:int) -> String:
    var t:=str(x)
    var out:=""
    while t.length()>3:
        out=","+t.right(3)+out
        t=t.left(t.length()-3)
    return t+out

func timer(value:float,ms:=false) -> String:
    var seconds:=maxf(0.,value)
    var result:="%d:%02d"%[floori(seconds/60.),floori(fmod(seconds,60.))]
    if ms:result+=".%d"%floori(fmod(seconds*10.,10.))
    return result

## Use the same precision on the receipt and on the next starting line.
func race_time(seconds:float) -> String:
    var ticks:=roundi(maxf(.0,seconds)*100.)
    return "%d:%02d.%02d"%[floori(ticks/6000.),floori(ticks/100.)%60,ticks%100]

## The camera and stamp book share one printing plate. The atlas is twice
## the artwork's design size so the tiny panes survive a close-up.
const LANDMARKS:=preload("res://ui/landmarks.svg")
const PLACE_NAMES:=["Mill Lane","Overnight watch","The breakwater","First car up","Last fare","Fairground pier","The last flight"]
const DISTRICT_LABELS:=preload("res://play/dispatch.gd").REGIONS

# Ticket stock is torn from a roll. The two little notches mark
# where the driver tears off the customer's half.
func waybill(box:Rect2,split:float,ink:Color)->void:
    var a:=box.position
    var b:=box.end
    var points:=PackedVector2Array([a+Vector2(11.,.0),Vector2(b.x-11.,a.y),Vector2(b.x,a.y+11.)])
    for i in 9:
        var u:=i*PI/8.
        points.append(Vector2(b.x-13.*sin(u),a.y+split-13.*cos(u)))
    var count:=roundi(box.size.x/21.)
    for i in count*2+1:
        points.append(Vector2(b.x-box.size.x*i/(2.*count),b.y-6.*(i%2)))
    for i in 9:
        var u:=i*PI/8.
        points.append(Vector2(a.x+13.*sin(u),a.y+split+13.*cos(u)))
    points.append(a+Vector2(.0,11.))
    var uv:=PackedVector2Array()
    var lift:=PackedVector2Array()
    for point in points:
        uv.append((point-a)/380.)
        lift.append(point+Vector2(2.,7.))
    draw_colored_polygon(lift,SHADE)
    draw_colored_polygon(points,FOAM)
    draw_polygon(points,PackedColorArray([trim(FOAM,.77)]),uv,FELT)
    points.append(points[0])
    draw_polyline(points,Color("794528"),2.2,true)
    for sign0:float in [-1.,1.]:
        var x:=box.get_center().x+sign0*(box.size.x*.5-9.)
        for i in 3:
            var y:=a.y+split-31.-i*18.
            line(Vector2(x,y),Vector2(x,y-11.),ink if i!=1 else CRUST,5.)
    dash(a+Vector2(21.,split),Vector2(b.x-21.,a.y+split),CRUST,2.,8.)

func vignette(id:int,box:Rect2)->void:
    var source:=Rect2(Vector2(id%4*320.,id/4*256.),Vector2(320.,256.)).grow(-1.)
    draw_texture_rect_region(LANDMARKS,box,source)

func district_ink(id:int) -> void:
    var border:=Rect2(-63.,-66.,126.,132.)
    draw_rect(Rect2(border.position+Vector2(3.,4.),border.size),SHADE)
    draw_rect(border,IVORY)
    for side in [-1.,1.]:
        for i in 12:
            dot(Vector2(63.*side,(i-5.5)*11.),4.4,IVORY)
            dot(Vector2((i-5.5)*10.5,66.*side),4.4,IVORY)
    var color:Color=SWATCHES[id]
    draw_rect(border.grow(-5.),color)
    vignette(id,Rect2(-54.,-57.,108.,86.4))
    draw_rect(Rect2(-54.,32.,108.,2.),IVORY)
    text_at(DISTRICT_LABELS[id].to_upper(),Vector2(.0,46.),17,IVORY,.5,103.)
