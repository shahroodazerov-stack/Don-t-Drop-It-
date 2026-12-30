## Draw the fixed faces at triple resolution with Godot fonts and vector paths.
## The driving HUD supplies the animated needles, values and hot button states.
extends "res://ui/paper.gd"

func _draw() -> void:
    draw_set_transform(Vector2.ZERO,.0,Vector2.ONE*3.)
    for i in 4:_arc_face(Vector2(150.,271.+80.*i),bool(i%2),i>=2)
    for i in 2:
        _face(Vector2(381.,78.+i*160.),bool(i))
        symbol("shield",Vector2(561.,24.+48.*i),18.,SKY if i else FOAM,INK)
    for i in 3:
        var icon:=str(["pause","eye","photo"][i])
        round_button(icon,Vector2(499.,36.+80.*i),icon,"",30. if i==0 else 26.)

## A strip of ribbon in five sewn lengths on a felt backing.
func _arc_face(center:Vector2,alarm:bool,contrast:bool) -> void:
    var radius:=246.
    var arc_span:=.541
    var from:=-TURN-arc_span
    var to:=-TURN+arc_span
    arc(center+Vector2(1.,4.),radius,from,to,SHADE,30.)
    arc(center+Vector2(0.,2.),radius,from-.02,to+.02,BLACK,30.)
    _band(center,radius,from-.028,to+.028,30.,INK)
    var colors:=[Color("cb5244"),Color("e6ac46"),Color("7ea95c"),Color("e6ac46"),Color("cb5244")]
    var zones:=[-1.,-.69,-.324,.324,.69,1.]
    if contrast:
        colors=[Color("c9402f"),Color("f4d467"),Color("4fb6cc"),Color("f4d467"),Color("c9402f")]
    if alarm:
        colors=[colors[2],colors[2],colors[2],colors[3],colors[4]]
    for n in 5:
        var a:float=-TURN+float(zones[n])*arc_span
        var b:float=-TURN+float(zones[n+1])*arc_span
        _band(center+Vector2(0,1.),radius,a,b,20.,trim(BLACK,.5))
        _band(center,radius,a+.001,b-.001,19.,colors[n])
        # Zigzag where two lengths meet, running stitch along both sides.
        if n:
            var vec:=Vector2.from_angle(a)
            var side:=vec.orthogonal()
            var zig:=PackedVector2Array()
            for k in 7:zig.append(center+vec*(radius-9.+3.*k)+side*(3. if k%2 else -3.))
            draw_polyline(zig,IVORY,1.5,true)
    for r:float in [radius-13.,radius+13.]:
        var count:=roundi((to-from)*r/9.)
        for k in count:
            var a:=lerpf(from,to,(k+.2)/count)
            arc(center,r,a,a+5./r,trim(IVORY,.85),1.5)
    for side:float in [from-.018,to+.018]:
        dot(center+Vector2.from_angle(side)*radius,3.2,YOLK)

func _band(center:Vector2,radius:float,a:float,b:float,width:float,hue:Color) -> void:
    var count:=maxi(4,ceili((b-a)*radius/5.))
    for k in count:
        var pts:=PackedVector2Array()
        var uv:=PackedVector2Array()
        for q:Vector2 in [Vector2(k,-1),Vector2(k+1,-1),Vector2(k+1,1),Vector2(k,1)]:
            var p:=center+Vector2.from_angle(lerpf(a,b,q.x/count))*(radius+q.y*width*.5)
            pts.append(p)
            uv.append(p/330.)
        draw_colored_polygon(pts,hue,uv,FELT)

## Embroidered on a felt disc in a wooden hoop.
func _face(anchor:Vector2,mph:bool) -> void:
    var radius:=69.
    var start:=PI*.753
    var sweep:=PI*1.494
    dot(anchor+Vector2(1.,5.),radius+5.,SHADE)
    dot(anchor+Vector2(0,1.5),radius+4.,Color("6d4630"))
    dot(anchor,radius+3.,Color("c2915d"))
    for k in 26:
        var a:=k*TAU/26.+.13*sin(k*5.)
        arc(anchor,radius+1.4*sin(k*2.3),a,a+.34,trim(Color("8f6040"),.5),1.)
    dot(anchor,radius-3.4,Color("6d4630"))
    felt(Rect2(anchor-Vector2.ONE*(radius-4.5),Vector2.ONE*(radius-4.5)*2.),radius,INK,false)
    var steps:=5 if mph else 8
    for i in steps*4+1:
        var dir:=Vector2.from_angle(start+sweep*i/(steps*4.))
        var large:=i%4==0
        var color:=FLAME if i>=steps*3.38 else IVORY
        line(anchor+dir*60.,anchor+dir*(53. if large else 57.),color,2.6 if large else 1.7,true)
        if large:
            text_at(str(roundi(i*2.5)),anchor+dir*43.,14,IVORY)
    text_at("mph" if mph else "km/h",anchor+Vector2(0,46.),13,IVORY,.5,55.,true)
