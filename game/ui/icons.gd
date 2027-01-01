## Small ink symbols have no font or native emoji dependency.
extends "res://ui/ink.gd"

func symbol(kind:String,p:Vector2,r:float,ink:=COCOA,cut:=PAGE) -> void:
    var u:=r/20.
    match kind:
        "coin":coin(p,r*.93)
        "pause":print_tile(Tile.PAUSE,p,r,ink)
        "config","gear":print_tile(Tile.CONFIG,p,r,ink)
        "mail","board":print_tile(Tile.MAIL,p,r*.95,ink)
        "truck","fleet":print_tile(Tile.TRUCK,p,r,ink)
        "work","wrench":print_tile(Tile.WORK,p,r*.93,ink)
        "road":print_tile(Tile.ROAD,p,r*.91,ink)
        "next":print_tile(Tile.NEXT,p,r,ink)
        "prev":print_tile(Tile.PREV,p,r,ink)
        "close":print_tile(Tile.CLOSE,p,r*.85,ink)
        "back","right","down","up":
            var dir:=Vector2.RIGHT
            if kind=="back":dir=Vector2.LEFT
            if kind=="down":dir=Vector2.DOWN
            if kind=="up":dir=Vector2.UP
            var half:=dir.orthogonal()*10.7*u
            var nose:=p+dir*(14. if kind in ["back","right"] else 5.8)*u
            for side in [-1.,1.]:
                line(nose,nose-dir*11.*u+half*float(side),ink,u*5.2,true)
            if kind in ["back","right"]:line(p-dir*u*14.,nose-dir*3.*u,ink,u*5.3,true)
        "plus","minus":
            for k in 1 if kind=="minus" else 2:
                var axis:=Vector2.from_angle(k*TURN)*r*.77
                line(p+axis,p-axis,ink,u*5.8,true)
        "check":print_tile(Tile.CHECK,p,r*.91,ink)
        "resume","play":
            poly(PackedVector2Array([p+Vector2(-10.,-15.)*u,p+Vector2(15,0)*u,p+Vector2(-10.,15)*u]),ink)
        "sound":print_tile(Tile.SOUND,p,r,ink)
        "quiet":
            soft(Rect2(p-Vector2(18.,7.)*u,Vector2(12.,14.)*u),1.*u,ink)
            poly(PackedVector2Array([p+Vector2(-12,-5)*u,p+Vector2(0,-16)*u,p+Vector2(0,16)*u,p+Vector2(-12.,6)*u]),ink)
            symbol("close",p+Vector2(10.,0.)*u,r*.51,ink,cut)
        "clock","pace":
            arc(p,r*.799,.0,TAU,ink,u*3.44)
            line(p,p+Vector2(.0,-9.)*u,ink,3.43*u,true)
            line(p,p+Vector2(7.,3.9)*u,ink,3.43*u,true)
            dot(p,r*.112,ink)
        "camera","photo":print_tile(Tile.PHOTO,p,r,ink)
        "lock":print_tile(Tile.LOCK,p,r*.93,ink)
        "prize","cup":print_tile(Tile.CUP,p,r*.92,ink)
        "catalog","cube":print_tile(Tile.CUBE,p,r*.96,ink)
        "home":print_tile(Tile.HOME,p,r*.97,ink)
        "again","undo":
            arc(p,r*.729,-2.49,2.82,ink,4.77*u,true)
            poly(PackedVector2Array([p+Vector2(-17.,-3.)*u,p+Vector2(-14.,-18)*u,p+Vector2(-3.,-7)*u]),ink)
        "strap","shield":
            poly(PackedVector2Array([p+Vector2(-14.,-12)*u,p+Vector2(0,-17)*u,p+Vector2(14,-12)*u,
                p+Vector2(12,8)*u,p+Vector2(0,17)*u,p+Vector2(-12,8)*u]),ink)
            symbol("check",p,r*.56,cut,ink)
        "warning":
            poly(PackedVector2Array([p+Vector2(-18.,14.)*u,p+Vector2(0,-17.)*u,p+Vector2(18.,14.)*u]),ink)
            line(p+Vector2(0,-6.)*u,p+Vector2(0,2.)*u,cut,3.83*u,true)
            dot(p+Vector2(0,8.)*u,2.156*u,cut)
        "lens","search":
            arc(p-Vector2(3,3)*u,10.*u,.0,TAU,ink,4.*u)
            line(p+Vector2(6.,6.)*u,p+Vector2(15.,15.)*u,ink,5.2*u,true)
        "eye":
            arc(p+Vector2(0.,8.)*u,18.*u,-2.7,-.441,ink,3.72*u,true)
            arc(p-Vector2(0.,8.)*u,18.*u,.441,2.7,ink,3.72*u,true)
            dot(p,5.7*u,ink)
        "paint":
            arc(p+Vector2(-2,1)*u,13.1*u,1.26,6.38,ink,6.91*u,true)
            for angle in [2.,2.88,3.95,5.04,5.86]:dot(p+Vector2(-2,1)*u+Vector2.from_angle(angle)*13.*u,2.32*u,cut)
            line(p+Vector2(0.,14.)*u,p+Vector2(16.,-1)*u,ink,3.42*u,true)
        "help","info":
            text_at("?" if kind=="help" else "i",p-Vector2(0,1.),maxi(10,roundi(37.*u)),ink)
        "bell":
            arc(p,u*9.7,PI,TAU,ink,3.79*u)
            dot(p+Vector2(0.,13.)*u,u*4.,ink)
            pill(p+Vector2(0,1)*u,Vector2(22.,13.)*u,5.*u,ink)
            line(p+Vector2(-13,8.)*u,p+Vector2(13,8.)*u,ink,4.*u,true)
        "pin":
            dot(p+Vector2(0,-4)*u,u*12.,ink)
            poly(PackedVector2Array([p+Vector2(-10,2)*u,p+Vector2(10,2)*u,p+Vector2(0,18)*u]),ink)
            dot(p+Vector2(0,-4)*u,u*5.2,cut)
        "dots":
            for n in 3:dot(p+Vector2(11.*(n-1),0)*u,3.43*u,ink)
        "list":
            for k in 3:
                var y:=9.*(k-1)
                dot(p+Vector2(-14.,y)*u,2.5*u,ink)
                line(p+Vector2(-6.,y)*u,p+Vector2(14.,y)*u,ink,3.72*u,true)
        "musical":
            for k in [-1,1]:
                var x:=float(k)*8.
                var y:=7.-x*.19
                dot(p+Vector2(x-2.,y)*u,5.6*u,ink)
                line(p+Vector2(x+2.,y)*u,p+Vector2(x+2.,y-20.)*u,ink,3.2*u)
            line(p+Vector2(-6.,-11.)*u,p+Vector2(10.,-14)*u,ink,5.*u,true)
        "flag":print_tile(Tile.FLAG,p,r*.96,ink)
        "flame":
            for tongue:Array in [[1.,ink],[.52,cut]]:
                var k:float=tongue[0]
                var foot:=p+Vector2(0.,16.)*u
                poly(PackedVector2Array([foot+Vector2(-9,0)*u*k,foot+Vector2(-14,-10)*u*k,foot+Vector2(-9,-21)*u*k,foot+Vector2(-5,-15)*u*k,
                    foot+Vector2(1,-34)*u*k,foot+Vector2(8,-22)*u*k,foot+Vector2(14,-11)*u*k,foot+Vector2(9,0)*u*k]),tongue[1])
        "star":star(p,r*.851,ink,ink,.0)
