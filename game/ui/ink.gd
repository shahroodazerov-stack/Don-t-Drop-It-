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
const SWATCHES := [Color("c68442"),Color("4b7f63"),Color("4a8d9e"),Color("6585a6"),
    Color("bf5f47"),Color("86669a"),Color("41557f"),Color("a8493a")]
## Phones and browsers have no quit button and no folder to open.
var own_window:=not(OS.has_feature("mobile") or OS.has_feature("web"))
var regular:FontVariation
var patches:={}
var w:=1440.
var h:=820.
var mid:=720.
var cy:=410.
var ui_scale:=1.
## Room kept free on each side for a camera notch, in the same units as w.
var verge:=0.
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

func resize_print() -> void:
    var screen:=get_viewport_rect().size
    var notch:=notch_width(screen)
    ui_scale=maxf(.075,minf((screen.x-notch*2.)/1340.,screen.y/820.))
    verge=notch/ui_scale
    w=screen.x/ui_scale-verge*2.
    h=screen.y/ui_scale
    home=Vector2(w,h)*.5
    mid=w*.5
    cy=h*.5

## The same on both sides, so the page stays centred whichever way the phone is held.
func notch_width(screen:Vector2) -> float:
    if not OS.has_feature("mobile"):return 0.
    var glass:=Vector2(DisplayServer.screen_get_size())
    var free:=Rect2(DisplayServer.get_display_safe_area())
    if glass.x<=0. or not free.has_area():return 0.
    return clampf(maxf(free.position.x,glass.x-free.end.x)/glass.x,0.,.12)*screen.x

func to_page(p:Vector2) -> Vector2:
    return p/ui_scale-Vector2(verge,0.)

func to_screen(p:Vector2) -> Vector2:
    return (p+Vector2(verge,0.))*ui_scale

func whole() -> Rect2:
    return Rect2(-verge,0.,w+verge*2.,h)

func begin_print() -> void:
    draw_set_transform(to_screen(Vector2.ZERO),.0,Vector2.ONE*ui_scale)

func turn(point:Vector2,rads:=.0,amount:=1.) -> void:
    draw_set_transform(to_screen(point),rads,Vector2.ONE*amount*ui_scale)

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
    if not body:font_size=roundi(font_size*1.13)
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

## The face moves, but a finger always hits the same part of the page.
func enamel(box:Rect2,r:float,face:Color,side:Color,depth:float,rim:float,lit:=false) -> void:
    var body:=Rect2(box.position,box.size+Vector2(0.,depth))
    if lit:soft(body.grow(rim+4.),r+rim+4.,IVORY)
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
    var depth:=h*portion
    var p:=PackedVector2Array([Vector2(-verge,0),Vector2(w+verge,0),Vector2(w+verge,depth),Vector2(-verge,depth)])
    if not top:
        for i in p.size():p[i].y=h-p[i].y
    var shade0:=trim(BLACK,strength)
    var cloud:=trim(BLACK,0.)
    draw_polygon(p,PackedColorArray([shade0,shade0,cloud,cloud]))

func shadow(box:Rect2,r:=20.,amount:=1.) -> void:
    soft(Rect2(box.position+Vector2(0,8),box.size).grow(3.),r+3.,trim(SHADE,.48*amount))
    soft(Rect2(box.position+Vector2(0,6),box.size),r,trim(SHADE,.83*amount))

## The cut edge and the row of stitches of one felt patch, both about its corner.
func _patch(size:Vector2,r:float) -> Array:
    var key:=Vector3i(roundi(size.x),roundi(size.y),roundi(r))
    if patches.has(key):return patches[key]
    if patches.size()>300:patches.clear()
    var rng:=RandomNumberGenerator.new()
    rng.seed=hash(key)
    var edge:=PackedVector2Array([size*.5])
    var uv:=PackedVector2Array([size*.5/380.])
    var faces:=PackedInt32Array()
    # Scissors wander a little between bites.
    for p in _round(size,r,0.,11.):
        p+=Vector2(rng.randf_range(-.6,.6),rng.randf_range(-.6,.6))
        edge.append(p)
        uv.append(p/380.)
    for k in range(1,edge.size()):faces.append_array([0,k,k+1 if k+1<edge.size() else 1])
    var small:=minf(size.x,size.y)<62.
    var thread:=_round(size,r,4. if small else 6.5,4.6 if small else 5.6)
    if thread.size()%2:thread.remove_at(thread.size()-1)
    var rim:=edge.slice(1)
    rim.append(rim[0])
    patches[key]=[edge,uv,faces,thread,rim]
    return patches[key]

func _round(size:Vector2,r:float,inset_by:float,step:float) -> PackedVector2Array:
    var box:=size-Vector2.ONE*inset_by*2.
    r=clampf(r-inset_by,.1,minf(box.x,box.y)*.5)
    var side:=box-Vector2.ONE*r*2.
    var length:=2.*(side.x+side.y)+TAU*r
    var count:=maxi(8,roundi(length/step/2.)*2)
    var out:=PackedVector2Array()
    for k in count:
        var d:=length*k/count
        for n in 4:
            var straight:=side.x if n%2==0 else side.y
            var way:=Vector2.RIGHT.rotated(n*TURN)
            var start:Vector2=[Vector2(r,0),Vector2(box.x,r),Vector2(box.x-r,box.y),Vector2(0,box.y-r)][n]
            if d<=straight:
                out.append(start+way*d+Vector2.ONE*inset_by)
                break
            d-=straight
            if d<=TURN*r:
                var hub:=start+way*straight+way.orthogonal()*-r
                out.append(hub+way.orthogonal().rotated(d/r)*r+Vector2.ONE*inset_by)
                break
            d-=TURN*r
    return out

func felt(box:Rect2,r:float,hue:Color,stitched:=true,thread:=NOVIS) -> void:
    if box.size.x<4. or box.size.y<4.:return
    var cut:=_patch(box.size,minf(r,minf(box.size.x,box.size.y)*.5))
    var at:=Transform2D(.0,box.position)
    RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),cut[2],at*(cut[0] as PackedVector2Array),
        PackedColorArray([hue]),cut[1],PackedInt32Array(),PackedFloat32Array(),FELT.get_rid())
    if hue.a>.95:draw_polyline(at*(cut[4] as PackedVector2Array),hue.darkened(.10),1.2,true)
    if not stitched:return
    if thread==NOVIS:thread=hue.darkened(.27) if hue.get_luminance()>.42 else hue.lightened(.58)
    var row:PackedVector2Array=at*(cut[3] as PackedVector2Array)
    draw_multiline(Transform2D(.0,Vector2(.6,1.1))*row,trim(SHADE,.8),2.2,true)
    draw_multiline(row,thread,1.9,true)

func board(box:Rect2,r:=26.,fill:=PAGE,edge:=NUT,depth:=6.,raised:=true) -> void:
    if raised:shadow(box,r)
    depth=minf(depth,4.)
    felt(Rect2(box.position+Vector2(0,depth),box.size),r,edge.darkened(.12),false)
    felt(box,r,fill,minf(box.size.x,box.size.y)>34.)

func inset(box:Rect2,r:=15.,fill:=BISCUIT) -> void:
    soft(box.grow(1.),r+1.,fill.darkened(.22))
    felt(box,r,fill,false)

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
            star(q,r,SUN,GOLD,.058)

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
