## Road lettering cut into narrow strips. A flat decal either disappears
## inside a rise or hangs in the air over a crest. Keep the ink on the road.
extends "res://play/tin.gd"

const FLOUR:=Color(.99,.944,.77,.67)
const SAFFRON:=Color(1.,.666,.07,.64)
const COPPER:=Color("ca6324")
const CHARGE:=Color(.224,.857,.812,.57)
const RUBBER:=Color("273546")
var route
var origin:=O

func paint_stop(r,q,stop:Dictionary,parent:Node3D)->void:
    route=r
    var s:float=stop.s
    var dir:float=stop.side
    origin=r.at(s)
    match q.rule:
        "local","round":
            var pick:bool=q.rule=="local"
            var at:=s if pick else s-8.
            var span:float=q.bay_length() if pick else q.throw_length()
            _marks(at-span,at+span,dir,q.edge(stop),pick)
        "span":
            _arrow(s-6.4,dir*1.42,r.span*.83,SAFFRON)
            _arrow(s-2.65,dir*1.42,r.span*.83,FLOUR)
        "relay":
            for start in [s-q.STARTER,s-q.STARTER-4.]:
                _arrow(start,stop.x,.84,SAFFRON)
            # Tick marks cross the curb line like the ties on a narrow gauge.
            var inside:float=q.edge()*dir
            var curb:float=dir*(r.width(s)-.22)
            _ruled(s-q.STARTER,s+q.RAIL,inside-.071,inside+.071,FLOUR)
            for i in 16:
                var at:=s+i*2.
                _ruled(at,at+.24,curb,curb-dir*(.67 if i%2==0 else .43),FLOUR)
            for i in 3:
                var at:float=s+q.RAIL-1.7+i*.74
                _ruled(at,at+.37,inside,curb,RED if i%2==0 else FLOUR,.018)
        "dynamo":
            _winding(s,q.STRIP,stop.x,q.spread(),stop.turn)
        "hop":
            _arrow(s-9.,.0,1.1,SAFFRON)
            _arrow(s-6.,.0,1.1,FLOUR)
            _arrow(s-3.,.0,1.1,FLOUR)
        "sail":
            for k in 2:
                var at:float=s+k*q.GUST
                for side in [-1.,1.]:
                    var x:float=(r.width(at)-.75)*side
                    _ruled(at,at+.34,x-.52,x+.52,RUBBER)
                    _ruled(at+.06,at+.3,x-.48,x+.48,FLOUR,.009)
    if point.is_empty():return
    var stripe:=fit(parent,"Chalk"+str(stop.n),origin)
    stripe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    stripe.visibility_range_end=76.

func _sample(s:float,x:float,h:float)->Vector3:
    var limit:float=maxf(.01,route.width(s)-.115)
    var offset:=clampf(x,-limit,limit)
    var p:Vector3=route.at(s,offset)
    p.y=route.height(s,offset)+.028+h
    return p-origin

func _ruled(a:float,b:float,x0:float,x1:float,col:Color,h:=.0,slant:=.0)->void:
    var count:=maxi(1,ceili((b-a)/.79))
    var lo:=minf(x0,x1)
    var hi:=maxf(x0,x1)
    var u:=_sample(a,lo,h)
    var v:=_sample(a,hi,h)
    for i in count:
        var f:=float(i+1)/count
        var s:=lerpf(a,b,f)
        var p:=_sample(s,lo+slant*f,h)
        var n:=_sample(s,hi+slant*f,h)
        panel(u,p,n,v,col)
        u=p
        v=n

func _arrow(s:float,x:float,r:float,col:Color)->void:
    for side:float in [-1.,1.]:
        var dx:=side*r
        _ruled(s-.22,s+1.16,x+dx*.73,x+dx*1.36,RUBBER,.0,-dx*1.042)
        _ruled(s-.06,s+1.02,x+dx*.75,x+dx*1.23,col,.011,-dx*.989)

func _marks(a:float,b:float,dir:float,edge:float,pick:bool)->void:
    var mid:=(a+b)*.5
    var outside:float=route.width(mid)-.23
    var color:=FLOUR if pick else SAFFRON
    var ground:=PINE if pick else CHERRY
    var x:=edge*dir
    var y:=outside*dir
    _ruled(a,b,x-.111,x+.111,ground)
    _ruled(a,b,y-.124,y+.124,ground)
    _ruled(a,b,x-.064,x+.064,color,.008)
    _ruled(a,b,y-.077,y+.077,color,.008)
    for s:float in [a,b-.474]:
        _ruled(s,s+.474,x,y,ground)
        var unit:=(y-x)/8.
        for j in 8:
            _ruled(s+.047,s+.417,x+unit*j,x+unit*(j+1),FLOUR if j%2==0 else ground,.011)
    if pick:
        # Three broad brake lines like the slats on the doors of the tram.
        for j in 3:
            var s:=mid+(j-1.)*.62
            _ruled(s-.146,s+.146,x+.27*dir,y-.27*dir,PINE)
            _ruled(s-.095,s+.095,x+.34*dir,y-.34*dir,FLOUR,.011)
    else:
        # Double chevrons pointing off the road toward the waiting basket.
        for j in 2:
            var start:=x+dir*(.28+j*.669)
            _ruled(mid-1.66,mid,start,start+dir*.34,ground,.0,dir*.743)
            _ruled(mid,mid+1.66,start+dir*.743,start+dir*1.083,ground,.0,-dir*.743)
            _ruled(mid-1.53,mid,start+dir*.11,start+dir*.28,color,.011,dir*.7)
            _ruled(mid,mid+1.53,start+dir*.81,start+dir*.98,color,.011,-dir*.7)

func _winding(s:float,meters:float,start:float,width:float,turn:float)->void:
    _ruled(s,s+meters,start-width,start+width,RUBBER,.0,turn)
    for sign0:float in [-1.,1.]:
        var y:=start+sign0*(width-.14)
        _ruled(s,s+meters,y-.12,y+.12,COPPER,.009,turn)
        _ruled(s,s+meters,y-.048,y+.048,SAFFRON,.018,turn)
    for k in 6:
        var at:=s+(k+.5)*meters/6.
        var x:=start+turn*(k+.5)/6.
        var d:=width*.503
        _ruled(at-.84,at+.135,x-d*.742,x+d*.06,CHARGE,.021,d*.687)
        _ruled(at-.135,at+.84,x-d*.743,x+d*.062,CHARGE,.021,d*.687)
        _ruled(at-.125,at+.125,x-d*.781,x+d*.784,CHARGE,.021)
