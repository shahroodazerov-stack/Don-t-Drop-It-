## Common lettering, paints, stamps and small hand-drawn symbols. Positions
## here are paper coordinates. One transform fits this to the actual window.
extends Control
const BOLD := preload("res://lettering/LilitaOne.ttf")
const HAND := preload("res://lettering/Nunito.ttf")
const COCOA := Color("502e23")
const UMBER := Color("824e32")
const NUT := Color("a6653d")
const WOOD := Color("ad6840")
const CRUST := Color("d99957")
const EDGE := Color("e4ae69")
const BISCUIT := Color("f4ce90")
const PAGE := Color("ffeaca")
const FOAM := Color("fff7de")
const IVORY := Color("fffaec")
const CHALK := Color("fffefe")
const YOLK := Color("ffc83c")
const SUN := Color("ffdd57")
const GOLD := Color("ee9020")
const FLAME := Color("f66d3e")
const RED := Color("e5473e")
const RUST := Color("a43932")
const BLUE := Color("318cc9")
const WATER := Color("4bb6dc")
const SEA := Color("207580")
const INK := Color("19384a")
const STEEL := Color("395865")
const MINT := Color("67c466")
const PINE := Color("27836d")
const LEAF := Color("38855e")
const SPRING := Color("a6d858")
const LILAC := Color("a18bcb")
const BERRY := Color("de6682")
const SHADE := Color(.125,.046,.019,.31)
const BLACK := Color("1e1c25")
const TURN := PI*.5
const NOVIS := Color.TRANSPARENT
const SKY := Color("66d5ef")
const SWATCHES := [Color("d58740"),Color("458364"),Color("3994ac"),Color("5787b2"),
    Color("d05b43"),Color("9261a8"),Color("374f87"),Color("b8452f")]
var regular:FontVariation
var w:=1440.
var h:=820.
var mid:=720.
var cy:=410.
var ui_scale:=1.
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
    regular=FontVariation.new()
    regular.base_font=HAND
    regular.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):790}
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    resize_print()

func resize_print() -> void:
    var screen:=get_viewport_rect().size
    ui_scale=maxf(.075,minf(screen.x/1340.,screen.y/820.))
    w=screen.x/ui_scale
    h=screen.y/ui_scale
    home=Vector2(w,h)*.5
    mid=w*.5
    cy=h*.5

func begin_print() -> void:
    draw_set_transform(Vector2.ZERO,.0,Vector2.ONE*ui_scale)

func turn(point:Vector2,rads:=.0,amount:=1.) -> void:
    draw_set_transform(point*ui_scale,rads,Vector2.ONE*amount*ui_scale)

func trim(ink:Color,alpha:float) -> Color:
    return Color(ink,ink.a*alpha)

func measure(t:String,sz:int,body:=false) -> float:
    var face:Font=regular if body else BOLD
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
    var pos:=(p+Vector2(-align*width,(face.get_ascent(font_size)-face.get_descent(font_size))*.5)).round()
    if outline:draw_string_outline(face,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,outline,stroke_ink)
    draw_string(face,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,ink)

func paragraph(t:String,p:Vector2,span:float,sz:int,ink:=COCOA,align:=.0,spacing:=1.17,body:=true) -> float:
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
    for line in lines:
        text_at(line,p,sz,ink,align,span,body)
        p.y+=step
    return lines.size()*step

func line(a:Vector2,b:Vector2,ink:Color,width:=3.,caps:=false) -> void:
    draw_line(a,b,ink,width,true)
    if caps:
        dot(a,width*.5,ink)
        dot(b,width*.5,ink)

func dot(p:Vector2,r:float,ink:Color) -> void:
    if r>.0:draw_circle(p,r,ink,true,-1.,true)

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

func soft(box:Rect2,r:float,hue:Color) -> void:
    if box.size.x<=0 or box.size.y<=0 or hue.a<=.0:return
    var s:=StyleBoxFlat.new()
    s.set_corner_radius_all(maxi(0,floori(minf(r,minf(box.size.x,box.size.y)*.5))))
    s.bg_color=hue
    s.corner_detail=9
    s.anti_aliasing=true
    s.anti_aliasing_size=.84
    draw_style_box(s,box)

func pill(a:Vector2,b:Vector2,r:float,pigment:Color) -> void:
    soft(Rect2(a-b*.5,b),r,pigment)

func shade(amount:=.52,tint:=BLACK) -> void:
    draw_rect(Rect2(-1.,-1.,w+2.,h+2.),trim(tint,amount))

func fade(top:bool,portion:float=.21,strength:=.32) -> void:
    var depth:=h*portion
    var p:=PackedVector2Array([Vector2(0,0),Vector2(w,0),Vector2(w,depth),Vector2(0,depth)])
    if not top:
        for i in p.size():p[i].y=h-p[i].y
    var shade0:=trim(BLACK,strength)
    var cloud:=trim(BLACK,0.)
    draw_polygon(p,PackedColorArray([shade0,shade0,cloud,cloud]))

func shadow(box:Rect2,r:=20.,amount:=1.) -> void:
    soft(Rect2(box.position+Vector2(0,8),box.size).grow(3.),r+3.,trim(SHADE,.48*amount))
    soft(Rect2(box.position+Vector2(0,6),box.size),r,trim(SHADE,.83*amount))

func board(box:Rect2,r:=26.,fill:=PAGE,edge:=NUT,depth:=6.,raised:=true) -> void:
    if raised:shadow(box,r)
    var bottom:=Rect2(box.position+Vector2(0,depth),box.size)
    soft(bottom.grow(2.),r+2.,edge.darkened(.26))
    soft(bottom,r,edge)
    soft(box.grow(1.),r+1.,edge.darkened(.09))
    soft(box,r,fill.lightened(.29))
    soft(Rect2(box.position+Vector2(2,3),box.size-Vector2(4,5)),r-2.,fill)
    if box.size.y>44 and box.size.x>60:
        line(box.position+Vector2(r+3.,3),Vector2(box.end.x-r-5.,box.position.y+3.),Color(1.,1.,1.,.47),1.7,true)

func inset(box:Rect2,r:=15.,fill:=BISCUIT) -> void:
    soft(Rect2(box.position+Vector2(0,2),box.size),r,Color(1.,1.,1.,.74))
    soft(box,r,fill.darkened(.17))
    soft(Rect2(box.position+Vector2(1,3),box.size-Vector2(2,3)),r-1.,fill)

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
    dot(p-Vector2(r*.32,r*.46),r*.27,trim(IVORY,.72))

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
    var pts:=PackedVector2Array()
    for i in count*2:
        pts.append(p+Vector2.from_angle(-TURN+PI*i/count)*r*(1. if i%2==0 else .557))
    if depth>.0:
        var rim:=pts.duplicate()
        rim.append(rim[0])
        draw_polyline(rim,edge,maxf(1.8,r*depth*2.),true)
        for k in range(0,pts.size(),2):dot(pts[k],r*depth,edge)
    poly(pts,hue)

func stars(p:Vector2,n:int,r:=15.,offset:=.0,on:=YOLK,off:=Color("c9a782")) -> void:
    for k in 3:
        var q:=p+Vector2((k-1)*r*2.31,-offset if k==1 else 0.)
        var bright:=k<n
        star(q+Vector2(0,r*.117),r,on if bright else off,Color("ad6723") if bright else off.darkened(.23),.106)
        if bright:
            star(q,r,Color("ffda43"),Color("da8618"),.058)
            line(q+Vector2(-.15,-.3)*r,q+Vector2(0,-.66)*r,FOAM,maxf(1.,r*.105),true)

func coin(p:Vector2,r:=18.) -> void:
    dot(p+Vector2(.0,r*.11),r*1.06,Color("9e5620"))
    dot(p,r,GOLD)
    dot(p,r*.913,SUN)
    dot(p,r*.749,Color("dc7921"))
    dot(p+Vector2(0,r*.055),r*.723,Color("ffb424"))
    star(p+Vector2(0,r*.054),r*.661,GOLD,Color("cc701c"),.0)
    star(p,r*.629,Color("fff59d"),Color("fa9b25"),.0)
    arc(p,r*.817,-PI*.945,-PI*.424,FOAM,r*.091,true)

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
