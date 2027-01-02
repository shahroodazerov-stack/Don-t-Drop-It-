## Flats over working premises, built to take the catalogue fittings.
extends "res://play/workshop.gd"
var washing:Array[Node3D]=[]
var gust:=.0

func dress() -> void:
    dye=Color("9a8277")
    match site.title:
        "Seafront balconies":limone()
        "Builders' merchant":tailor()
        "Roof yard":radio()
        "Crash corner":hydrant()
        "Furniture sale":auction()
    if site.title!="Crash corner":
        path({"Furniture sale":2.246,"Roof yard":-3.671,"Seafront balconies":2.671,"Builders' merchant":-3.26}[site.title],2.767)

## A pair of neighbours sharing a clothes line over the steps. One pair
## of bloomers, two shirts, a beach towel and the missing sock.
func limone() -> void:
    dye=Color("c1996f")
    var coral:=Color("dc6c54")
    var lemon:=Color("edae53")
    var pine:=Color("23635d")
    house(-3.26,-.17,6.41,2.788,7.59,lemon,PAPER)
    house(3.35,-.53,6.81,2.42,8.16,coral,Tin.CREAM)
    _eaves(Vector3(-3.26,7.57,-1.55),7.04,3.15,Tin.CHERRY)
    _eaves(Vector3(3.35,8.14,-1.72),7.39,2.89,TILE)
    _cornice(-6.419,-.146,.0,7.428,9)
    put(607,-3.63,.442,1.,.163)
    _lemons()
    # A slatted blind and a lit transom behind the French doors.
    g.block(Vector3(2.675,6.054,-.476),Vector3(2.452,3.046,.137),GLASS)
    for i in 7:
        g.block(Vector3(2.677,7.43-i*.14,-.395),Vector3(2.417,.099,.099),REED)
    g.block(Vector3(2.7,1.822,-.469),Vector3(2.021,3.062,.135),IRON)
    put(606,2.716,-.274,1.,.0)
    put(614,2.671,-.431,.938,4.22)
    put(616,3.12,.32,.947,3.03)
    put(608,-3.631,.031,.94,4.73)
    put(610,2.7,.371,1.,3.154)
    for y in [1.87,5.81]:
        window(Vector3(5.447,y,-.46),1.004,1.707,Tin.CREAM,town.job.night,true)
    g.block(Vector3(.231,3.794,-.056),Vector3(.191,7.611,.138),pine)
    for i in 5:g.block(Vector3(.231,i*1.62+.45,-.056),Vector3(.241,.107,.193),Tin.BRASS)
    # A strip of blue tile along the lemon house.
    for i in 24:
        var a:=Vector3(-6.214+i*.261,.324,-.097)
        g.block(a,Vector3(.247,.338,.061),pine if i%2==0 else PAPER)
        if i%2:g.block(a+Z*.039,Vector3(.133,.133,.038),Tin.BLUE,Basis(Z,PI*.25))
    # Set the line on an iron bracket a little forward of the bay.
    var start:=Vector3(-6.276,5.42,1.661)
    var end:=Vector3(.88,5.075,1.67)
    for p:Vector3 in [start,end]:
        g.rod(p-Z*2.23,p,.057,pine)
        g.rod(p-Z*2.19-Y*.731,p-Z*.151,.047,pine)
        g.bulb(p,.126,Tin.HONEY)
    var p0:=start
    for n in range(1,13):
        var f:=n/12.
        var peg:=start.lerp(end,f)-Y*(f*(1.-f)*1.602)
        g.rod(p0,peg,.024,BARK)
        p0=peg
        if n%2 or n==12:continue
        _linen(peg,n/2)
    planter(Vector3(-5.91,.0,1.002),1.62,Tin.PINK)
    planter(Vector3(5.65,.0,.679),1.77,Tin.RED)
    helper(1087,1.196,1.723,-.53,"lookout")
    helper(1096,4.109,.342,.21,"laugh",4.239,.931)

func _lemons() -> void:
    # The deep bay is the shop window. Set two trays of citrus inside.
    var at:=Vector3(-3.631,2.011,-.113)
    g.block(at,Vector3(3.71,2.791,.184),GLASS)
    for i in 8:
        g.block(at+Vector3((i-3.5)*.457,1.021,.106),Vector3(.411,.567,.102),Tin.CREAM if i%2 else IVY)
    var deck:=Vector3(-3.631,1.036,.402)
    for row in 2:
        var edge:=deck+Y*.547*row
        g.block(edge,Vector3(3.293,.162,.774),REED)
        g.block(edge+Z*.397,Vector3(3.331,.244,.062),IVY)
        for i in 8:
            var c:=edge+Vector3(.378*(i-3.5),.249,.119*sin(i+row))
            g.oval(c,Vector3(.192,.207,.16),Tin.HONEY if (i+row)%3 else Color("ff7634"),7,4)
            g.oval(c+X*.084+Y*.194,Vector3(.117,.048,.074),LIME,6,3,Basis(Z,.268))
    var sign0:=Vector3(-3.631,2.609,.081)
    g.oval(sign0,Vector3(.391,.267,.189),Tin.HONEY,12,7,Basis(Z,.42))
    g.oval(sign0+Y*.306-X*.231,Vector3(.237,.109,.088),LIME,9,5,Basis(Z,-.516))

func _eaves(p:Vector3,width:float,depth:float,col:Color) -> void:
    g.block(p,Vector3(width,.31,depth),col)
    var count:=ceili(width/.326)
    for i in count:
        var v:=p+Vector3(width*((i+.5)/count-.5),.171,.0)
        g.rod(v-Z*depth*.48,v+Z*(depth*.5+.07),.13,col.lightened((i*71%6)*.042),6,.168)
    for side in [-1.,1.]:
        g.block(p+Vector3((width*.5-.134)*side,-.31,.0),Vector3(.194,.3,depth-.06),PUTTY)

func _cornice(x:float,z:float,base:float,height:float,count:int) -> void:
    for i in count:
        g.block(Vector3(x,base+(i+.26)*height/count,z),Vector3(.48,.24,.46),Tin.CREAM)

func _linen(at:Vector3,n:int) -> void:
    var cloth:=Tin.new()
    var colors:=[Tin.RED,Tin.WHITE,Tin.BLUE,Tin.HONEY,Tin.CREAM]
    var hue:Color=colors[n-1]
    var pin:=.281
    if n==1 or n==4:
        cloth.cut(PackedVector2Array([Vector2(-.27,.0),Vector2(-.48,-.185),Vector2(-.389,-.385),
            Vector2(-.294,-.339),Vector2(-.313,-.883),Vector2(.301,-.881),Vector2(.267,-.362),
            Vector2(.386,-.391),Vector2(.481,-.136),Vector2(.264,.0),Vector2(.084,-.084),Vector2(-.079,-.084)]),O,1.,.043,hue,hue)
        if n==1:cloth.heart(Vector3(.0,-.413,.031),.19,Tin.CREAM,.042)
        else:cloth.star(Vector3(.0,-.4,.032),.203,Tin.WHITE,6,.032)
    elif n==3:
        cloth.block(-Y*.723,Vector3(.92,1.468,.044),hue)
        for i in 5:cloth.block(-Y*(.201+i*.284),Vector3(.937,.122,.066),Tin.CREAM)
    elif n==2:
        pin=.128
        cloth.block(-Y*.315,Vector3(.268,.61,.082),hue)
        cloth.oval(-Y*.623+X*.066,Vector3(.237,.136,.057),Tin.WHITE)
        for y in [.13,.204]:cloth.block(-Y*y,Vector3(.271,.049,.088),Tin.RED)
    else:
        cloth.cut(PackedVector2Array([Vector2(-.367,.0),Vector2(-.462,-.551),Vector2(-.073,-.621),
            Vector2(.0,-.363),Vector2(.09,-.608),Vector2(.463,-.569),Vector2(.386,.0)]),O,1.,.061,hue,hue)
        cloth.block(-Y*.067,Vector3(.762,.083,.1),Tin.SEA)
        for side in [-1.,1.]:cloth.heart(Vector3(.203*side,-.348,.031),.106,Tin.PINK,.014)
    for side in [-1.,1.]:
        var p:Vector3=at+X*side*pin
        g.block(p,Vector3(.067,.18,.108),REED,Basis(Z,-side*.143))
    var tag:=cloth.fit(lot,"Washing",at)
    tag.visibility_range_end=70.
    washing.append(tag)

## A garment factory with a shop at one end and its coal-fired pressing
## room at the other. The seamstress has left a half-finished coat out.
func tailor() -> void:
    var brick:=Color("a94937")
    house(-3.279,.0,7.723,4.821,8.28,brick,PUTTY)
    house(3.882,1.53,6.619,6.57,6.311,Color("a06445"),Color("e69c67"))
    put(611,-3.289,.439)
    put(612,3.87,-1.051,.964,.0)
    put(600,4.931,-3.246,.82,5.96)
    put(605,3.597,1.977,.91,.884)
    put(621,4.12,3.34,.96)
    for i in 3:
        var x:float=-5.624+i*2.337
        window(Vector3(x,6.179,.08),1.472,1.994,PUTTY,i==1 or town.job.night)
        planter(Vector3(x,4.461,.37),2.101,Tin.RED if i%2 else Tin.CREAM)
    # A finished frock hung on the rail beside the fitting room.
    g.rod(Vector3(-6.228,.0,2.021),Vector3(-6.228,2.368,2.021),.064,GLASS)
    g.rod(Vector3(-6.228,2.3,2.021),Vector3(-4.801,2.3,2.021),.051,GLASS)
    var hook:=Vector3(-5.373,2.207,2.021)
    g.ring(hook,.121,.031,.044,Tin.BRASS,14)
    g.cut(PackedVector2Array([Vector2(-.111,-.174),Vector2(-.424,-.327),Vector2(-.202,-.745),
        Vector2(-.637,-1.712),Vector2(.0,-1.903),Vector2(.616,-1.722),Vector2(.204,-.744),
        Vector2(.451,-.302),Vector2(.106,-.182),Vector2(.0,-.091)]),hook,1.,.167,Tin.RED,Tin.CHERRY)
    g.block(hook+Vector3(.0,-.737,.089),Vector3(.47,.115,.033),Tin.CREAM)
    for i in 5:g.heart(hook+Vector3((i-2)*.196,-1.573+.03*absf(i-2),.093),.081,Tin.PINK,.018)
    # The stepped parapet, with a pair of brass shears in relief.
    for i in 3:
        g.block(Vector3(-3.279,8.4+i*.367,-.154),Vector3(5.237-i*1.863,.39,.39),brick)
        g.block(Vector3(-3.279,8.57+i*.367,-.154),Vector3(5.311-i*1.86,.097,.461),PUTTY)
    var p:=Vector3(-3.264,8.229,.249)
    g.rod(p,p+Z*.123,.934,Tin.PINE,16)
    g.ring(p+Z*.125,.908,.062,.043,Tin.HONEY,24)
    for side in [-1.,1.]:
        var c:Vector3=p+Z*.184+X*side*.265-Y*.341
        g.ring(c,.18,.063,.046,Tin.HONEY,14)
        g.rod(c+Y*.146-X*side*.064,p+Z*.184+Y*.581-X*side*.381,.097,Tin.HONEY,5,.017)
    crate(Vector3(5.859,.899,3.39))
    crate(Vector3(4.673,.897,3.648),.74)
    helper(1072,3.683,3.419,1.264,"polish",.862)
    helper(1082,-2.296,1.948,-.47,"tap")

## A windy rooftop. Four side-by-side dormers would blur at speed,
## so the aerial and the turbine stand against a lower, flat parapet.
func radio() -> void:
    var primary:=Color("346675")
    var cedar:=Color("ae6245")
    house(-3.548,2.71,8.513,8.153,6.478,primary,PAPER)
    house(3.758,2.076,6.339,6.735,4.732,cedar,PUTTY)
    put(596,-3.548,-1.366,1.044,5.872)
    put(599,-3.548,1.317,.866,6.132)
    put(601,-6.531,-2.048,.794,6.781)
    put(598,1.832,.377,.847,4.728)
    put(603,5.001,-2.651,.893,4.721)
    put(604,4.951,.461,.911,4.734)
    for i in 4:
        window(Vector3(-6.671+2.036*i,4.723,2.79),1.147,1.506,Tin.CREAM,i==1 or town.job.night)
    door(Vector3(-3.712,.042,2.772),1.68,2.862,Tin.RED,true)
    for n in [-1.,1.]:
        window(Vector3(-3.684+n*2.401,1.81,2.78),1.97,1.764,PAPER,true)
        planter(Vector3(-3.684+n*2.401,.071,3.176),2.279,Tin.PINK)
    door(Vector3(5.14,.0,2.168),1.361,2.861,IVY)
    window(Vector3(2.584,1.911,2.16),2.336,2.123,Tin.CREAM,true)
    # Advertising radio. Three raised sound waves stand up in silhouette.
    var p:=Vector3(3.813,3.85,2.263)
    g.block(p,Vector3(2.6,1.254,.236),GLASS)
    g.ring(p+Z*.221-X*.482,.44,.074,.051,Tin.WHITE)
    for i in 7:g.rod(p+Z*.217+X*(.124+i*.129)-Y*.264,p+Z*.217+X*(.124+i*.129)+Y*.264,.029,Tin.HONEY)
    var start:=Vector3(1.291,.0,3.642)
    bench(start.x,start.z,2.52,1.182,.857)
    extra(472,1.821,3.642,.842,.871)
    helper(1066,.673,3.046,.439,"polish")

func hydrant() -> void:
    house(2.124,-1.061,7.96,2.136,8.08,Color("aa4d33"),BARK)
    for y in [2.084,5.729]:
        for i in 3:window(Vector3(-.199+2.437*i,y,-1.014),1.543,1.899,PUTTY,town.job.night)
    put(620,2.158,.36,.985,.316)
    # The hydrant's broken loose by the fruit stand. Leave a dry spot
    # for the fire captain and face the jet away from the oncoming truck.
    put(1464,-3.81,-.798,1.,.012,-.067)
    put(1456,-5.061,1.915,.875,.0,.38)
    put(1457,4.784,2.313,.697,.0,-.463)
    put(1459,-1.414,1.731,.779,.0,-.121)
    helper(1092,.727,2.042,-1.127,"gasp")
    staff[-1].call="worry"

func auction() -> void:
    house(.0,-.712,12.077,3.333,4.64,Color("376c63"),PAPER)
    put(402,2.409,1.584,.898,-.18,PI*.5)
    put(404,2.883,.067,1.,3.227)
    put(458,4.461,-.462,1.,.0)
    put(453,1.723,1.828)
    put(454,-2.327,1.832,1.,.0,.319)
    put(452,-4.796,1.081,1.,.0,.831)
    for i in 3:
        var x:float=-4.666+1.811*i
        put(460+i,x,-.64,1.69,2.116)
        # Two little brass pins and picture wire above the frame.
        for side in [-1.,1.]:
            g.rod(Vector3(x,3.798,-.5),Vector3(x+side*.539,3.19,-.509),.022,IRON,5)
        g.bulb(Vector3(x,3.798,-.5),.069,Tin.HONEY)
    door(Vector3(2.246,.0,-.659),1.786,3.149,Tin.RED,true)
    helper(1083,1.726,.761,.117,"flag")
    helper(1074,-.276,2.058,-1.262,"lookout")

func move(t:float,hail:bool,_view:Vector3) -> void:
    gust=move_toward(gust,1. if hail else .0,.119)
    for i in washing.size():
        var v:=t*3.41-i*.912
        washing[i].rotation=Vector3(-.343-.266*cos(v)-gust*.94,.21*sin(v),.098*cos(v*.531))
