## Importer LODs eventually reduce an entire field of corn to four
## triangles on the ground. Trade the fine leaf tips for folded sheaves
## before then. Keep the seed heads and the undulating top of each hedge.
extends RefCounted
const Tin:=preload("res://play/tin.gd")
const LIMIT:={793:.29,952:.71,761:.68,765:.41,762:.59,763:.61}
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK

static func field(id:int) -> ArrayMesh:
    var g:=Tin.new()
    match id:
        793:
            for i in 4:
                for j in 3:
                    var base:=Vector3((i-1.5)*.473,.0,(j-1.)*.634)
                    var crown:=base+Vector3(.114,1.187+.166*sin(4.713*j+i*2.216),.077)
                    var straw:=Color("c49439").lightened(.076*cos(i*2.+j)+.054)
                    g.rod(base-Y*.071,crown,.348,straw,5,.321)
                    for s:float in [-1.,1.]:
                        var a:=crown+Z*.094*s+X*.076*s
                        g.rod(a-Y*.27,a+Y*.176+X*.035,.09,Color("f8cd5b"),3,.046)
        952:
            g.block(-Y*.014,Vector3(3.664,.124,1.535),Color("64402a"))
            for i in 6:
                for j in 2:
                    var p:=Vector3((i-2.5)*.616+(.095 if j else -.095),.03,j*.802-.406)
                    var height:=1.93+.371*cos(i*4.2641+j*1.346)
                    g.rod(p,p+Y*height,.117,Color("597b2a"),4,.086)
                    g.rod(p+Y*(height-.077),p+Y*(height+.129)+X*.05,.091,Color("ceab47"),3,.03)
                    for k in 4:
                        var d:=Basis(Y,i+j+k*1.533)
                        var start:=p+Y*(height*(.135+.133*k))
                        var b:=start+d.z*.451+Y*.644
                        var color:Color=[Color("397530"),Color("648a32"),Color("729936")][(i+k+j)%3]
                        for s:float in [-1.,1.]:
                            g.panel(start-d.x*.154*s,start+d.x*.154*s,b+d.x*.142*s,b-d.x*.189*s,color)
                            g.panel(b-d.x*.189*s,b+d.x*.142*s,b+d.z*.234-Y*.247,b-d.x*.189*s,color)
        765:
            for i in 7:
                var p:=X*((i-3.)*.488)
                g.oval(p+Y*.431,Vector3(.413,.539,.554),Color("62824a"),6,4)
                for j in 3:
                    var a:=p+Y*.691+Z*((j-1.)*.267)
                    var b:=p+Vector3(.136*sin(j+i),1.22+.177*cos(i*2.77+j),(j-1.)*.527)
                    g.rod(a,b,.167,Color("875d9c").lightened((j%2)*.149),4,.069)
        _:
            var thorn:=id==761
            var count:=7 if thorn else 5 if id==763 else 3
            var width:=5.77 if thorn else 3.39 if id==763 else 2.24
            var r:=Vector3(.738,1.078,1.096) if thorn else Vector3(.61,.792,.814)
            if id==762:r.y=.681
            for i in count:
                var at:=Vector3(((i+.5)/count-.5)*width,r.y*.731+.131*cos(i*2.741),.08*sin(i))
                g.oval(at,r,Color("336945").lightened(.067*(i%3)),7,4)
                g.oval(at+Vector3(.106,r.y*.804,.048),r*Vector3(.717,.541,.772),Color("5b8c38").lightened(.078*sin(i)),6,3)
                var berry:Color=Color("e5bb93") if thorn else Color("a63342") if id==763 else Color("3b4088")
                for j in 4:
                    var p:=at+Vector3(.132*cos(i+j),.271-.193*sin(i+j),r.z*(.847 if j%2 else -.846))
                    g.rod(p-Y*.051,p+Y*.112,.129,berry,4,.091)
    return g.mesh()
