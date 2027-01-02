## The same small enamel pictures appear on the ticket, at the wheel and
## on the board. They can be read in silhouette on a narrow phone.
extends "res://ui/icons.gd"
const WORK_INK:={
    "round":Color("b95032"),"local":Color("25645b"),"band":Color("774566"),
    "span":Color("aa4233"),"sail":Color("25657c"),"slosh":Color("20638b"),
    "lookout":Color("4c486f"),"dynamo":Color("1e6f6d"),"hop":Color("45673b"),"relay":Color("33597a"),"shoal":Color("1d6a83"),
    "salvage":Color("913749"),"kettle":Color("b2382f"),"stars":Color("41356a"),"premiere":Color("5b3561"),"roost":Color("4e496b"),"colt":Color("166561"),"coil":Color("42315a"),"crane":Color("1b5768"),"sling":Color("783655"),"bear":Color("413e65"),"eggs":Color("873c34"),
    "flurry":Color("176685"),"piano":Color("963529"),"glass":Color("394f79")}
const CLASSIC_PINS:={"cake":Tile.CAKE,"strap":Tile.STRAP,"fuse":Tile.FUSE,"fish":Tile.FISH,"ice":Tile.ICE}

func job_pin(kind:String,p:Vector2,r:float,full:=true)->void:
    var u:=r*.05
    var body:=IVORY if full else Color("a4b1ad")
    var bright:=BUTTER if full else Color("b8c4be")
    var paint:Color=WORK_INK.get(kind,INK) if full else Color("364a53")
    dot(p,r,paint)
    match kind:
        "round":
            arc(p+Vector2(0.,-1.)*u,9.3*u,PI,TAU,bright,3.2*u)
            poly(PackedVector2Array([p+Vector2(-14.,-1.)*u,p+Vector2(14.,-1.)*u,
                p+Vector2(10.,11.)*u,p+Vector2(-10.,11.)*u]),body)
            for i in [-1.,0.,1.]:
                var slat:=Vector2(i*5.6,1.)*u
                line(p+slat,p+slat+Vector2(0.,7.)*u,paint,2.2*u)
            line(p+Vector2(-14.,-2.)*u,p+Vector2(14.,-2.)*u,bright,3.5*u,true)
        "local":
            # A little front-on tram.
            var box:=Rect2(p+Vector2(-10.,-11.)*u,Vector2(20.,21.)*u)
            soft(box,4.*u,body)
            soft(Rect2(p+Vector2(-7.5,-8.)*u,Vector2(15.,9.)*u),1.5*u,paint)
            line(p-Vector2(0.,9.)*u,p+Vector2(0.,1.)*u,body,2.*u)
            line(p-Vector2(4.,13.)*u,p+Vector2(4.,-13.)*u,bright,3.*u,true)
            for side:float in [-1.,1.]:
                dot(p+Vector2(6.*side,5.8)*u,2.1*u,paint)
                line(p+Vector2(5.*side,10.)*u,p+Vector2(8.*side,13.)*u,bright,3.*u,true)
        "coil":
            # Two tilted tracks meet behind the red heart of the motor.
            for s:float in [-1.,1.]:
                var prev:=p+Vector2(16.,.0).rotated(s*.829)*u
                for i in range(1,17):
                    var f:=TAU*i/16.
                    var edge:=p+Vector2(cos(f)*16.,sin(f)*6.5).rotated(s*.829)*u
                    line(prev,edge,body,1.96*u,true)
                    prev=edge
            dot(p,5.6*u,paint)
            dot(p,4.32*u,bright)
            dot(p+Vector2(11.4,-11.34)*u,3.53*u,bright)
        "crane":
            # Head, round ears and the sprung aerial.
            for s:float in [-1.,1.]:
                dot(p+Vector2(s*12.,.0)*u,3.45*u,bright)
            line(p-Vector2(0.,6.)*u,p-Vector2(0.,11.)*u,body,2.2*u)
            dot(p-Vector2(0.,13.)*u,3.2*u,bright)
            pill(p+Vector2(.0,1.)*u,Vector2(22.,17.)*u,3.*u,body)
            pill(p,Vector2(18.,9.)*u,3.*u,paint)
            for s:float in [-1.,1.]:
                dot(p+Vector2(s*4.,.0)*u,2.5*u,bright)
            line(p+Vector2(-5.,12.)*u,p+Vector2(5.,12.)*u,body,3.*u,true)
        "sling":
            for s:float in [-1.,1.]:
                line(p+Vector2(11.*s,-11.)*u,p+Vector2(.0,1.)*u,body,5.*u,true)
                dot(p+Vector2(11.*s,-11.)*u,3.*u,bright)
                line(p+Vector2(11.*s,-11.)*u,p+Vector2(.0,-6.)*u,bright,2.25*u,true)
            dot(p+Vector2(.0,-7.)*u,3.72*u,body)
            line(p,p+Vector2(.0,13.)*u,bright,6.*u,true)
        "flurry":
            var center:=p+Vector2.UP*2.6*u
            arc(center,10.46*u,-PI*1.27,PI*.27,body,2.52*u)
            for j in 6:
                var branch:=Vector2.UP.rotated(j*TAU/6.)
                line(center,center+branch*6.755*u,body,2.67*u,true)
            dot(center,3.24*u,bright)
            line(p+Vector2(-8.,7.)*u,p+Vector2(8.,7.)*u,bright,3.36*u,true)
            line(p+Vector2(-10.,11.)*u,p+Vector2(10.,11.)*u,body,4.616*u,true)
        "colt":
            arc(p-Vector2(0.,1.)*u,10.1*u,-.734,PI+.734,bright,6.1*u)
            for side:float in [-1.,1.]:
                line(p+Vector2(8.*side,-5.)*u,p+Vector2(6.*side,-11.)*u,bright,6.*u,true)
                line(p+Vector2(3.*side,-11.)*u,p+Vector2(11.*side,-11.)*u,body,3.5*u,true)
                for a:float in [-.23,.51,1.14]:
                    dot(p+Vector2(10.*side*cos(a),10.*sin(a)-1.)*u,1.38*u,paint)
        "roost":
            dot(p+Vector2(-2.,3.)*u,8.8*u,body)
            dot(p+Vector2(5.,-5.)*u,7.7*u,bright)
            dot(p+Vector2(6.9,-6.2)*u,2.24*u,TARMAC)
            poly(PackedVector2Array([p+Vector2(11.,-5.)*u,p+Vector2(16.,-2.7)*u,p+Vector2(9.,-.8)*u]),body)
            line(p+Vector2(-12.,1.9)*u,p+Vector2(-2.,6.)*u,paint,4.8*u,true)
            line(p+Vector2(-11.,.2)*u,p+Vector2(-4.,2.8)*u,bright,4.*u,true)
        "premiere":
            line(p+Vector2(-9.,-11.)*u,p+Vector2(-9.,12.)*u,bright,2.9*u,true)
            for i in 4:
                for k in 3:
                    var q:=p+Vector2(-7.+4.99*i,-10.+4.68*k)*u
                    var check:=body if (i+k)%2==0 else TARMAC
                    poly(PackedVector2Array([q,q+Vector2(5.1,.0)*u,q+Vector2(5.1,4.7)*u,q+Vector2(.0,4.7)*u]),check)
        "stars":
            var tube:=Vector2(1.,-.441).normalized()
            for i in [-1.,1.]:line(p,p+Vector2(i*6.26,12.4)*u,body,2.13*u,true)
            line(p-tube*11.*u,p+tube*8.*u,body,6.*u,true)
            line(p-tube*15.*u,p-tube*8.*u,bright,3.65*u)
            line(p+tube*6.*u,p+tube*11.*u,bright,9.*u)
            star(p+Vector2(-7.,-9.)*u,5.2*u,bright,bright,.0)
        "kettle":
            poly(PackedVector2Array([p+Vector2(-11.,-3.)*u,p+Vector2(11.,-3.)*u,
                p+Vector2(8.,12.)*u,p+Vector2(-8.,12.)*u]),body)
            for i:float in [-1.,.0,1.]:
                line(p+Vector2(i*7.2,-2.)*u,p+Vector2(i*5.7,12.)*u,paint,3.*u)
            for i in 3:
                dot(p+Vector2(-7.+7.*i,-5.-3.*(i%2))*u,5.3*u,bright)
                dot(p+Vector2(-8.+7.*i,-6.5-3.*(i%2))*u,2.6*u,body)
            line(p+Vector2(-11.,-1.)*u,p+Vector2(11.,-1.)*u,body,2.2*u,true)
        "shoal":
            arc(p+Vector2(.0,2.)*u,10.84*u,.214,PI-.214,body,3.6*u,true)
            poly(PackedVector2Array([p+Vector2(-13.,-9.)*u,p+Vector2(-13.,3.)*u,
                p+Vector2(-4.,-3.)*u]),bright)
            pill(p+Vector2(3.,-3.)*u,Vector2(17.,12.)*u,6.*u,bright)
            dot(p+Vector2(6.,-4.)*u,2.28*u,paint)
        "relay":
            line(p+Vector2(-15.,-7.)*u,p+Vector2(15.,-12.)*u,bright,2.85*u,true)
            line(p+Vector2(0.,-10.)*u,p,body,3.*u)
            for x0:float in [-5.,5.]:
                dot(p+Vector2(x0,-10.-x0*.17)*u,3.*u,bright)
            poly(PackedVector2Array([p+Vector2(-13.,-2.)*u,p+Vector2(13.,-2.)*u,
                p+Vector2(9.,11.)*u,p+Vector2(-9.,11.)*u]),body)
            line(p+Vector2(-12.,-2.)*u,p+Vector2(12.,-2.)*u,bright,3.*u,true)
            line(p+Vector2(-6.,4.5)*u,p+Vector2(6.,4.5)*u,paint,2.4*u,true)
        "band":
            symbol("musical",p,16.*u,bright,paint)
        "span":
            line(p+Vector2(-11.,-5.)*u,p+Vector2(-11.,11.)*u,bright,5.*u,true)
            line(p+Vector2(-12.,-2.)*u,p+Vector2(12.,-9.)*u,body,7.*u,true)
            for x0:float in [-7.,.0,7.]:
                var a:=p+Vector2(x0,-5.5-.29*x0)*u
                line(a+Vector2(-1.,4.)*u,a+Vector2(1.,-4.)*u,paint,3.*u)
            dot(p+Vector2(-11.,-2.)*u,2.*u,paint)
        "sail":
            line(p+Vector2(-10.,12.)*u,p+Vector2(-10.,-11.)*u,body,3.*u,true)
            poly(PackedVector2Array([p+Vector2(-6.,-11.)*u,p+Vector2(-6.,5.)*u,
                p+Vector2(14.,-2.)*u,p+Vector2(14.,-9.)*u]),bright)
            for i in 2:
                var x0:=i*8.-1.
                line(p+Vector2(x0,-11.+i)*u,p+Vector2(x0,4.-i*3.)*u,paint,3.4*u)
        "slosh":
            poly(PackedVector2Array([p+Vector2(-8.,1.)*u,p+Vector2(0.,-14.)*u,p+Vector2(8.,1.)*u]),body)
            dot(p+Vector2(0.,4.)*u,9.*u,body)
            arc(p+Vector2(0.,4.)*u,5.5*u,.15,1.66,paint,2.65*u,true)
        "lookout":
            for side:float in [-1.,1.]:
                var eye:=p+Vector2(6.85*side,0.)*u
                pill(eye,Vector2(12.,18.)*u,6.*u,body)
                dot(eye+Vector2(1.,2.)*u,3.2*u,paint)
        "dynamo":
            var bolt:=PackedVector2Array()
            for v:Vector2 in [Vector2(2.,-14.),Vector2(11.,-14.),Vector2(3.,-3.),
                Vector2(11.,-3.),Vector2(-5.,15.),Vector2(-1.,3.),Vector2(-10.,3.)]:
                bolt.append(p+v*u)
            poly(bolt,bright)
        "hop":
            for side:float in [-1.,1.]:
                var eye:=p+Vector2(7.*side,-6.)*u
                dot(eye,6.2*u,bright)
                dot(eye,3.*u,paint)
            pill(p+Vector2(.0,3.)*u,Vector2(28.,15.)*u,7.*u,bright)
            arc(p-Vector2(.0,1.)*u,7.6*u,.72,2.42,paint,2.5*u,true)
        "salvage":
            arc(p+Vector2(.0,2.)*u,9.*u,.0,PI,body,7.*u)
            for side:float in [-1.,1.]:
                var end:=p+Vector2(9.*side,2.)*u
                line(end,end-Vector2(.0,8.)*u,body,7.*u)
                line(end-Vector2(.0,9.)*u,end-Vector2(.0,14.)*u,bright,7.*u)
        "glass":
            # A tyre and the gap in the road it has to clear.
            dot(p+Vector2(-5.,-4.)*u,8.9*u,body)
            dot(p+Vector2(-5.,-4.)*u,4.7*u,paint)
            dot(p+Vector2(-5.,-4.)*u,1.9*u,bright)
            line(p+Vector2(-13.,7.)*u,p+Vector2(-2.,7.)*u,bright,3.4*u,true)
            arc(p+Vector2(4.,6.)*u,5.4*u,.08,3.07,bright,3.4*u,true)
            line(p+Vector2(10.,7.)*u,p+Vector2(13.,7.)*u,bright,3.5*u,true)
        "piano":
            # The accelerator is jammed. This badge belongs to the hay brake.
            for sign0:float in [-1.,1.]:
                var shift:=Vector2(6.*sign0,.0)*u
                for s:float in [-1.,1.]:
                    line(p+shift+Vector2(-4.,10.*s)*u,p+shift+Vector2(5.,.0)*u,bright if sign0<0. else body,5.*u,true)
        "bear":
            var moon:=p+Vector2(-2.,.0)*u
            dot(moon,12.7*u,body)
            dot(moon+Vector2(6.,-5.)*u,11.*u,paint)
            var spark0:=p+Vector2(7.,-5.)*u
            line(spark0-Vector2(4.,0.)*u,spark0+Vector2(4.,0.)*u,bright,3.*u,true)
            line(spark0-Vector2(0.,5.)*u,spark0+Vector2(0.,5.)*u,bright,3.*u,true)
        "eggs":
            for sign0:float in [-1.,1.]:
                dot(p+Vector2(sign0*10.4,-3.)*u,3.56*u,body)
                dot(p+Vector2(sign0*4.5,-9.4)*u,4.*u,body)
            dot(p+Vector2(0.,4.)*u,6.3*u,bright)
            dot(p+Vector2(-4.7,7.8)*u,4.6*u,bright)
            dot(p+Vector2(4.7,7.8)*u,4.6*u,bright)
        _:
            if kind in CLASSIC_PINS:print_tile(CLASSIC_PINS[kind],p,r*.85)
            else:symbol("road",p,r*.76,body,paint)
