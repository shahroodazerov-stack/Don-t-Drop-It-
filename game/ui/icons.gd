## Small ink symbols have no font or native emoji dependency.
extends "res://ui/ink.gd"

func symbol(kind:String,p:Vector2,r:float,ink:=COCOA,cut:=PAGE) -> void:
    var u:=r/20.
    match kind:
        "road":
            poly(PackedVector2Array([p+Vector2(-7,-16)*u,p+Vector2(7,-16)*u,p+Vector2(16,16)*u,p+Vector2(-16,16)*u]),ink)
            for side in [-1.,1.]:line(p+Vector2(side*10.,-16)*u,p+Vector2(side*19.,15)*u,ink,u*1.87,true)
            for y in [-13.,-5.,6.]:
                line(p+Vector2(0,y)*u,p+Vector2(0,y+5.+float(y)*.11)*u,cut,u*(3.5+float(y)*.056))
        "work","wrench":
            var a:=p+Vector2(8,-8)*u
            var b:=p+Vector2(-12,12)*u
            line(a,b,ink,9.*u,true)
            arc(a,7.5*u,-.177,4.79,ink,5.32*u,true)
            line(a+Vector2(-6,-1)*u,a+Vector2(.7,5.)*u,ink,7.*u,true)
            line(a+Vector2(-3.,-5.)*u,a+Vector2(4,3.)*u,ink,3.*u,true)
            dot(b,5.64*u,ink)
            dot(b,2.18*u,cut)
        "coin":coin(p,r*.93)
        "mail","board":
            soft(Rect2(p-Vector2(19,13)*u,Vector2(38,26)*u),4.*u,ink)
            soft(Rect2(p-Vector2(16.2,10.1)*u,Vector2(32.4,20.2)*u),1.85*u,cut)
            for side in [-1.,1.]:
                line(p+Vector2(side*16.,10)*u,p+Vector2(side*5.,-.43)*u,ink,2.2*u)
                line(p+Vector2(side*17.,-10.5)*u,p+Vector2(.0,3.53)*u,ink,2.97*u,true)
        "truck","fleet":
            soft(Rect2(p-Vector2(19,4)*u,Vector2(38,12)*u),3.*u,ink)
            poly(PackedVector2Array([p+Vector2(-4.,-14.)*u,p+Vector2(9.,-14.)*u,p+Vector2(16.,-3.)*u,p+Vector2(-4.,-3.)*u]),ink)
            poly(PackedVector2Array([p+Vector2(-1.,-11.)*u,p+Vector2(7.,-11.)*u,p+Vector2(11.,-4.)*u,p+Vector2(-1.,-4.)*u]),cut)
            for side in [-1.,1.]:
                var axle:=p+Vector2(11.*side,9)*u
                dot(axle,6.*u,cut)
                dot(axle,4.6*u,ink)
                dot(axle,1.89*u,cut)
        "config","gear":
            for k in 8:
                var axis:=Vector2.from_angle(k*PI*.25)
                line(p+axis*r*.5,p+axis*r*.934,ink,u*6.65)
            dot(p,r*.788,ink)
            dot(p,r*.365,cut)
        "pause":
            for side in [-1.,1.]:
                pill(p+Vector2(side*7.,0)*u,Vector2(8.8,30.)*u,2.17*u,ink)
        "back","right","down","up","prev","next":
            var dir:=Vector2.RIGHT
            if kind in ["back","prev"]:dir=Vector2.LEFT
            if kind=="down":dir=Vector2.DOWN
            if kind=="up":dir=Vector2.UP
            var half:=dir.orthogonal()*10.7*u
            var nose:=p+dir*(14. if kind in ["back","right"] else 5.8)*u
            for side in [-1.,1.]:
                line(nose,nose-dir*11.*u+half*float(side),ink,u*5.2,true)
            if kind in ["back","right"]:line(p-dir*u*14.,nose-dir*3.*u,ink,u*5.3,true)
        "close","plus","minus":
            var off:=PI*.25 if kind=="close" else .0
            for k in 1 if kind=="minus" else 2:
                var axis:=Vector2.from_angle(off+k*TURN)*r*.77
                line(p+axis,p-axis,ink,u*5.8,true)
        "check":
            line(p+Vector2(-14.,1)*u,p+Vector2(-5.,10.)*u,ink,u*6.31,true)
            line(p+Vector2(-5.,10.)*u,p+Vector2(14,-11)*u,ink,u*6.31,true)
        "resume","play":
            poly(PackedVector2Array([p+Vector2(-10.,-15.)*u,p+Vector2(15,0)*u,p+Vector2(-10.,15)*u]),ink)
        "sound","quiet":
            soft(Rect2(p-Vector2(18.,7.)*u,Vector2(12.,14.)*u),1.*u,ink)
            poly(PackedVector2Array([p+Vector2(-12,-5)*u,p+Vector2(0,-16)*u,p+Vector2(0,16)*u,p+Vector2(-12.,6)*u]),ink)
            if kind=="quiet":
                symbol("close",p+Vector2(10.,0.)*u,r*.51,ink,cut)
            else:
                for rr in [8.,15.]:arc(p+Vector2(2.,.0)*u,rr*u,-.9,.9,ink,3.43*u,true)
        "clock","pace":
            arc(p,r*.799,.0,TAU,ink,u*3.44)
            line(p,p+Vector2(.0,-9.)*u,ink,3.43*u,true)
            line(p,p+Vector2(7.,3.9)*u,ink,3.43*u,true)
            dot(p,r*.112,ink)
        "camera","photo":
            soft(Rect2(p-Vector2(18,11)*u,Vector2(36,25)*u),3.*u,ink)
            pill(p+Vector2(0,-11)*u,Vector2(18,9)*u,2.6*u,ink)
            dot(p+Vector2(0,1)*u,r*.443,cut)
            dot(p+Vector2(0,1)*u,r*.298,ink)
            dot(p+Vector2(13,-6)*u,r*.083,cut)
        "lock":
            arc(p+Vector2(0,-5)*u,u*8.,PI-0.1,TAU+.1,ink,u*4.)
            soft(Rect2(p+Vector2(-13,-4)*u,Vector2(26,20)*u),4.*u,ink)
            dot(p+Vector2(0,4)*u,2.88*u,cut)
            line(p+Vector2(0,4)*u,p+Vector2(0,10)*u,cut,3.01*u)
        "prize","cup":
            for s in [-1.,1.]:
                arc(p+Vector2(11.3*float(s),-4.)*u,5.5*u,-PI,PI,ink,3.1*u)
            line(p+Vector2(0.,1.)*u,p+Vector2(0,14.)*u,ink,5.3*u)
            pill(p+Vector2(0,15)*u,Vector2(20,4.)*u,1.75*u,ink)
            dot(p+Vector2(0,-2.)*u,u*10.,ink)
            soft(Rect2(p-Vector2(10.,14)*u,Vector2(20.,12.)*u),1.*u,ink)
            star(p-Vector2(0.,5.)*u,u*6.5,cut,cut,.0)
        "catalog","cube":
            var points:=PackedVector2Array()
            for i in 6:points.append(p+Vector2.from_angle(PI*i/3.-TURN)*r*.936)
            poly(points,ink)
            for n in [1,3,5]:line(points[n].lerp(p,.102),p,cut,u*2.12,true)
            line(points[0].lerp(points[5],.48),points[1].lerp(points[2],.13)+Vector2(-6.,2.)*u,cut,2.06*u)
        "home":
            poly(PackedVector2Array([p+Vector2(-18,0)*u,p+Vector2(0,-16)*u,p+Vector2(18,0)*u]),ink)
            soft(Rect2(p+Vector2(-13,-2)*u,Vector2(26,17)*u),1.48*u,ink)
            soft(Rect2(p+Vector2(-6,4)*u,Vector2(12,12)*u),.63*u,cut)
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
        "flag":
            line(p+Vector2(-12,-16)*u,p+Vector2(-12,16)*u,ink,u*3.5,true)
            for i in 4:
                for j in 3:
                    var q:=p+Vector2(-11+i*6.,-15.+j*6.)*u
                    soft(Rect2(q,Vector2.ONE*6.1*u),0.,ink if (i+j)%2==0 else cut)
        "flame":
            for tongue:Array in [[1.,ink],[.52,cut]]:
                var k:float=tongue[0]
                var foot:=p+Vector2(0.,16.)*u
                poly(PackedVector2Array([foot+Vector2(-9,0)*u*k,foot+Vector2(-14,-10)*u*k,foot+Vector2(-9,-21)*u*k,foot+Vector2(-5,-15)*u*k,
                    foot+Vector2(1,-34)*u*k,foot+Vector2(8,-22)*u*k,foot+Vector2(14,-11)*u*k,foot+Vector2(9,0)*u*k]),tongue[1])
        "star":star(p,r*.851,ink,ink,.0)
