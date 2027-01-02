## Riverton between the shops and the hills. The second street keeps
## low. Behind it the newspaper office, clock tower and elevated water
## tanks stand up above the roofs, especially on the last bend.
extends RefCounted
const Tin:=preload("res://play/tin.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const O:=Vector3.ZERO
const SAND:=Color("daa984")
const BUTTER:=Color("f4cf93")
const BRICK:=Color("ad5042")
const PURPLE:=Color("77465b")
const MARINE:=Color("334259")
const IRON:=Color("352c41")
const MINT:=Color("70ab9e")
const CERAMIC:=Color("b8b4a3")
const PINE:=Color("2f6563")
const BLACK:=Color("242638")
const RYE:=Color("b07943")
const DAY:=Color("627a84")
const DUSK:=Color("36526b")
const LIGHT:=Color(.98,.646,.231,.34)
const LAMB:=Color(1.,.814,.553,.41)
const BLUE:=Color(.368,.712,.826,.598)
const RISE:=3.136
const FRONT:=3.568
const WIDE:=5.114
const INN:=0
const SAWTOOTH:=1
const FOUNDRY:=2
const FLATS:=3
const CANNERY:=4
const HOTEL:=5
const COURIER:=6
const CLOCK:=7
const BANK:=8
const PLANS:=[
    [3,PINE,CERAMIC,4],[2,BRICK,BUTTER,4],[3,PURPLE,SAND,3],
    [4,Color("556681"),MINT,4],[2,RYE,BUTTER,5],[5,BRICK,CERAMIC,4],
    [6,Color("306b76"),SAND,5],[4,Color("9c4049"),BUTTER,3],[6,PURPLE,CERAMIC,4]]
var rng:=RandomNumberGenerator.new()
var stacks:Array[Array]=[]
var night:=false
var pen:Tin
var blocks:Array[Dictionary]=[]

func build(town)->void:
    var r=town.r
    rng.seed=town.job.seed+83621
    night=town.job.night
    for _key in PLANS.size():stacks.append([])
    for side:float in [-1.,1.]:
        # Start behind the receiving apron, then follow the street.
        for row in 3:
            var s:float=r.finish+18.-rng.randf_range(.0,4.)
            var prev:=-1
            while s>-1.:
                var district:float=(float(row)*13.917+24.216+rng.randf_range(-.72,1.))+3.*(r.span-1.)
                if s>r.finish-29. or s<r.start+29.:district+=3.841 if row==0 else 1.236
                if row==2 and rng.randf()<.274:
                    s-=12.57
                    continue
                var shape:=rng.randi_range(0 if row!=2 else 5,5 if row==0 else 8)
                if shape==prev:shape=(shape+1)%(6 if row==0 else 9)
                var lot:=_site(town,s,side*district,shape)
                if lot:
                    prev=shape
                    s-=12.694
                else:s-=4.116
    for key in stacks.size():
        if stacks[key].is_empty():continue
        pen=Tin.new()
        _draw(key)
        var lot:=MultiMesh.new()
        lot.transform_format=MultiMesh.TRANSFORM_3D
        lot.mesh=pen.mesh()
        lot.instance_count=stacks[key].size()
        for i in lot.instance_count:lot.set_instance_transform(i,stacks[key][i])
        var block:=MultiMeshInstance3D.new()
        block.name="Tenements"+str(key)
        block.multimesh=lot
        block.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        town.add_child(block)
        # One batch per design, one conservative sphere per building. A
        # long block extends well behind the truck on most of the run.
        var bounds:=lot.mesh.get_aabb()
        var places:=PackedVector3Array()
        var radii:=PackedFloat32Array()
        var all:=AABB()
        for home:Transform3D in stacks[key]:
            var box:=home*bounds
            all=box if places.is_empty() else all.merge(box)
            places.append(box.get_center())
            radii.append(box.size.length()*.5+1.5)
        lot.custom_aabb=all
        blocks.append({"lot":lot,"key":key,"places":places,"radii":radii,"order":[]})
    if blocks:
        town.scenery.city=self
        pen=null

## Do not sort the streets by distance or rebuild the meshes. Copy only
## changed addresses into the visible prefix of each shared instance buffer.
## Test the actual camera so a backwards look and a photo pan work too.
func focus(camera:Camera3D)->void:
    var planes:=camera.get_frustum()
    for batch in blocks:
        var lot:MultiMesh=batch.lot
        var places:PackedVector3Array=batch.places
        var radii:PackedFloat32Array=batch.radii
        var order:Array=batch.order
        var n:=0
        for i in places.size():
            var visible:=true
            for plane:Plane in planes:
                if plane.distance_to(places[i])>radii[i]:
                    visible=false
                    break
            if not visible:continue
            if n==order.size():order.append(-1)
            if order[n]!=i:
                order[n]=i
                lot.set_instance_transform(n,stacks[batch.key][i])
            n+=1
        if n!=lot.visible_instance_count:lot.visible_instance_count=n

func _site(town,s:float,x:float,key:int)->bool:
    var field=town.valley
    var p:Vector3=field.ground(s,x)
    if field.from_path(p)<20. or not town.space(p,6.11):return false
    var forward:Vector3=town.r.at(s)-p
    forward.y=.0
    if forward.length()<16.:return false
    var dir:=Basis.looking_at(forward.normalized(),Y,true)
    var high:=p.y
    var low:=p.y
    if field.submerged(p) or town.fair.obscured(p,6.15):return false
    for u:float in [-WIDE,.0,WIDE]:
        for v:float in [-FRONT,.0,FRONT]:
            var q:=p+dir*Vector3(u,.0,v)
            q.y=field.elevation(q)
            if field.submerged(q):return false
            high=maxf(high,q.y)
            low=minf(low,q.y)
    if high-low>6.18:return false
    p.y=lerpf(low,high,.69)
    var tall:=rng.randf_range(.905,1.176)
    if absf(x)>41.:tall*=1.059
    # Keep a patch of sky around the Orbit's turning planet. Put
    # the chimneys on either side of it, well back from the apron.
    if town.job.end==1313 and signf(x)==town.r.apron(true):
        var delta:float=absf(s-town.r.finish+2.)
        if delta<17.9 and absf(x)>40.:return false
        if delta<18.5:
            key=INN if x<.0 else SAWTOOTH
            tall*=.824
        elif delta<26.:tall*=.89
    var size:=Vector3(rng.randf_range(.842,.991),tall,.907)
    stacks[key].append(Transform3D(dir.scaled_local(size),p))
    town.used(p,6.055)
    return true

func _draw(key:int)->void:
    rng.seed=8125+key
    var home:Array=PLANS[key]
    var floors:int=home[0]
    var brick:Color=home[1]
    var trim:Color=home[2]
    var top:=floors*RISE+.418
    var roof:=Y*top
    pen.block(Y*(top-5.79)*.5,Vector3(2.*WIDE,top+5.79,2.*FRONT),brick)
    pen.block(-Y*1.46,Vector3(2.*WIDE+.16,3.831,2.*FRONT+.16),brick.darkened(.29))
    for side in 4:
        var front:=side%2==0
        pen.pose=Transform3D(Basis(Y,PI*.5*side),O)
        var width:=WIDE if front else FRONT
        var depth:=FRONT if front else WIDE
        var bays:int=home[3] if front else 3
        var lip:=.15 if key==CANNERY else .438
        var pitch:=(width-lip)*2./bays
        for column in bays:
            var xc:=pitch*(column-.5*(bays-1))
            for floor0 in floors:
                var here:=Vector3(xc,2.013+floor0*RISE,depth+.026)
                var size:=Vector2(pitch*.614,1.69)
                if key in [CANNERY,SAWTOOTH,COURIER]:size=Vector2(.817*pitch,2.116)
                if key==CLOCK:size=Vector2(1.284,2.209)
                if side==0 and floor0==0 and column==floori(float(bays)*.5):
                    _doorway(key,xc,pitch,depth,trim)
                else:
                    _pane(here,size,trim if key in [FLATS,INN,FOUNDRY] else IRON,floor0%2==0)
                if side==0 and floor0==1 and column==0 and key in [INN,FLATS,HOTEL]:
                    _balcony(here-Y*1.034,pitch,trim)
            if column>0 and key in [BANK,COURIER,SAWTOOTH,HOTEL]:
                pen.block(Vector3(xc-pitch*.5,.5*top,depth),Vector3(.228,top,.437),trim)
        for end:float in [-1.,1.]:
            pen.block(Vector3((width-.13)*end,.5*top,depth),Vector3(.324,top,.374),trim)
    pen.pose=Transform3D.IDENTITY
    if key in [INN,FLATS,HOTEL,COURIER,CLOCK]:_canopy(key)
    for u:float in [top-.254,top+.288]:
        pen.block(Y*u,Vector3(10.773,.243,7.681),trim)
    pen.block(roof+Y*.107,Vector3(10.425,.293,7.469),MARINE)
    pen.block(roof+Y*.464,Vector3(10.03,.2,6.918),IRON)
    match key:
        INN:
            _slope(roof,2.713,MARINE)
            for side:float in [-1.,1.]:
                pen.block(roof+Vector3(3.822*side,1.867,-.793),Vector3(1.224,4.061,1.872),BRICK)
                pen.block(roof+Vector3(3.822*side,3.989,-.793),Vector3(1.415,.34,2.02),SAND)
            for j in 3:
                var p:=roof+Vector3((j-1)*2.718,1.297,1.998)
                pen.block(p,Vector3(1.814,1.937,1.84),MINT)
                pen.block(p+Y*.941,Vector3(2.185,.25,2.13),PINE)
                _pane(p+Y*.044+Z*.946,Vector2(.955,1.163),BUTTER,false)
        SAWTOOTH:
            pen.pose=Transform3D(Basis(Y,-PI*.5),roof)
            for i in 3:
                var x:=(i-1)*2.315
                var pt:=Vector3(x,.473,.0)
                pen.block(pt+Vector3(.13,.827,.0),Vector3(3.161,.164,10.318),PINE,Basis(Z,.672))
                pen.block(pt+Vector3(1.133,.861,.0),Vector3(.128,1.883,10.134),DAY)
                for side:float in [-1.,1.]:
                    var edge:=pt+side*Z*5.102
                    var base:=edge+X*1.186
                    if side>0.:pen.panel(edge-X*1.106,base+Y*1.831,base,edge,BRICK)
                    else:pen.panel(base,base+Y*1.831,edge-X*1.106,edge,BRICK)
            pen.pose=Transform3D.IDENTITY
            _chimney(roof+Vector3(2.981,.0,-2.142),8.231)
        FOUNDRY:
            for j in 2:_chimney(roof+Vector3(3.218-j*3.276,.0,-1.533),6.328+j*1.228)
            pen.block(roof+Vector3(-2.349,1.265,1.055),Vector3(4.351,1.657,2.817),BRICK)
        FLATS,CANNERY:
            _cistern(roof+X*1.959-Z*.761,key==CANNERY)
            pen.block(roof-X*2.919+Y*1.177,Vector3(2.741,1.867,2.344),brick)
        HOTEL:
            for i in 3:
                var p:=roof+Y*(i*.86+.734)
                pen.block(p,Vector3(8.911-i*2.729,.913,5.447-i*1.222),brick)
                pen.block(p+Y*.421,Vector3(9.141-i*2.729,.197,5.72-i*1.222),BUTTER)
            _mast(roof+Y*2.754,3.892)
        COURIER:
            var pt:=roof+Y*.452
            pen.block(pt+Y*1.843,Vector3(6.12,3.739,4.763),brick)
            for end:float in [-1.,1.]:
                _pane(pt+Vector3(.0,1.68,end*2.421),Vector2(5.3,2.111),MARINE,false,end)
            _mast(pt+Y*3.58,4.638)
        CLOCK:
            _clock(roof)
        BANK:
            _cistern(roof-X*2.728,false)
            _mast(roof+X*3.471+Z*1.553,5.418)

# The upper storeys can be seen over the tram. At ground level the
# broad steps, striped awnings and lamps are what read from the main road.
func _doorway(key:int,x:float,pitch:float,z:float,trim:Color)->void:
    var base:=Vector3(x,.264,z+.13)
    var w:=pitch*.787
    var paint:Color=PINE if key in [HOTEL,FOUNDRY,INN] else PURPLE
    pen.block(base+Y*1.226,Vector3(w+.22,2.812,.154),trim)
    _flat(base+Y*1.15+Z*.085,w,2.48,paint)
    _flat(base+Y*1.58+Z*.126,w-.259,1.34,LAMB if night else DAY)
    _flat(base+Y*1.15+Z*.149,.105,2.48,IRON)
    _flat(base+Y*.748+Z*.163,.421,.153,Tin.HONEY)
    for i in 3:
        var step:=base+Vector3(.0,-.223-i*.147,.286+i*.256)
        pen.block(step,Vector3(w+1.16,.468,.36),CERAMIC)
    if key in [FOUNDRY,SAWTOOTH,CANNERY]:
        pen.block(base+Y*2.712,Vector3(w+1.25,.176,1.076),MARINE)
    else:
        for side:float in [-1.,1.]:
            var fixture:=base+Vector3(side*(w*.5+.19),2.113,.235)
            pen.block(fixture,Vector3(.289,.664,.326),LIGHT if night else BUTTER)
            pen.block(fixture+Y*.353,Vector3(.367,.145,.411),IRON)

func _canopy(key:int)->void:
    var dye:Color=[PURPLE,BRICK,PINE,BRICK,MINT,Color("b12f41"),PINE,DUSK,RYE][key]
    var cant:=Basis(X,.312)
    for j in 15:
        var p:=Vector3((j-7)*.65,3.32,FRONT+.499)
        var shade:Color=dye if j%2==0 else Tin.CREAM
        pen.block(p,Vector3(.655,.081,1.32),shade,cant)
        pen.block(p+Vector3(.0,-.354,.61),Vector3(.655,.346,.08),shade)
    for x:float in [-4.52,4.52]:
        pen.rod(Vector3(x,2.36,FRONT),Vector3(x,3.14,FRONT+1.07),.048,IRON,5)

func _balcony(p:Vector3,pitch:float,trim:Color)->void:
    var width:=pitch*.835
    pen.block(p+Z*.36,Vector3(width,.228,.95),trim)
    for i in 6:
        var foot:=p+Vector3(width*(i*.2-.5),.105,.794)
        pen.rod(foot,foot+Y*.72,.048,IRON,5)
    pen.block(p+Vector3(.0,.821,.785),Vector3(width+.143,.117,.16),IRON)
    pen.block(p+Vector3(-.423,.77,.83),Vector3(1.,.281,.32),BRICK)
    for i in 4:
        pen.bulb(p+Vector3(i*.233-.774,.985,.799),.162,Tin.RED if i%2 else Tin.HONEY)

func _flat(p:Vector3,w:float,h:float,ink:Color,side:=1.)->void:
    var x:=X*w*.5*side
    var y:=Y*h*.5
    pen.panel(p-x-y,p-x+y,p+x+y,p+x-y,ink)

func _pane(p:Vector3,size:Vector2,trim:Color,blind:bool,side:=1.)->void:
    var a:=rng.randf()
    var pane:Color=[DUSK,LIGHT,LAMB,BLUE][int(a*6.)%4] if night and a<.647 else (DUSK if night else DAY)
    var step:=Z*.028*side
    _flat(p,size.x+.248,size.y+.264,trim,side)
    _flat(p+step,size.x,size.y,pane,side)
    var h:=size.y*(.326 if blind else .127)
    var shade:=MARINE if a>.28 else PINE
    _flat(p+2.*step+Y*((size.y-h)*.5),size.x,h,shade,side)
    if size.x>1.368:_flat(p+3.*step,.116,size.y,trim,side)

func _slope(p:Vector3,h:float,paint:Color)->void:
    var a:=X*5.416
    var z:=Z*3.898
    var e:=p+Y*.383
    var r:=p+Y*h
    for s:float in [-1.,1.]:
        pen.panel(e-a*s+z*s,r-a*s,r+a*s,e+a*s+z*s,paint)
        pen.panel(e+a*s+z*s,r+a*s,e+a*s-z*s,e+a*s,paint.lightened(.197))
    pen.rod(r-a,r+a,.177,IRON,6)

func _chimney(p:Vector3,h:float)->void:
    pen.rod(p,p+Y*h,.861,BRICK,9,.539)
    for k in 3:
        var pt:=p+Y*(h-.936*k)
        pen.rod(pt,pt+Y*.32,.572+k*.062,SAND,9)
    pen.rod(p+Y*(h+.263),p+Y*(h+.361),.38,IRON,9)

func _cistern(p:Vector3,high:bool)->void:
    var drum:=p+Y*(4.142 if high else 2.773)
    for side:float in [-1.,1.]:
        for back:float in [-1.,1.]:
            var foot:=(X*side+Z*back)*1.215
            pen.rod(p+foot,drum+foot,.146,IRON,5)
            pen.rod(p+foot+Y*.729,drum+foot-X*side*2.43,.084,IRON,5)
    pen.rod(drum,drum+Y*3.636,1.966,RYE,12)
    for j in 3:
        var at:=drum+Y*(1.571*j+.21)
        pen.rod(at,at+Y*.162,2.075,MARINE,12)
    pen.rod(drum+Y*3.631,drum+Y*4.459,2.24,PINE,12,.158)

func _mast(p:Vector3,h:float)->void:
    pen.rod(p,p+Y*h,.162,IRON,6,.084)
    for end:float in [1.,-1.]:pen.rod(p+X*end*.986,p+Y*(.644*h),.09,BRICK,6)
    pen.bulb(p+Y*h,.223,Color(1.,.123,.032,.235))

func _clock(p:Vector3)->void:
    var center:=p+Y*3.068
    pen.block(center,Vector3(5.687,5.219,5.688),BRICK)
    pen.block(p+Y*5.747,Vector3(6.183,.492,6.183),BUTTER)
    for i in 4:
        pen.pose=Transform3D(Basis(Y,i*PI*.5),center)
        var at:=Z*2.921
        pen.rod(at-Z*.166,at+Z*.112,2.11,LAMB if night else BUTTER,18)
        pen.ring(at,2.293,.292,.368,PINE,18)
        var base:=at+Z*.196
        pen.rod(base-X*.166-Y*.136,base+Vector3(-.929,.876,.0),.132,IRON,6)
        pen.rod(base-X*.165,base+Vector3(1.31,.792,.0),.114,BLACK,6)
    pen.pose=Transform3D.IDENTITY
    pen.rod(p+Y*5.991,p+Y*9.227,3.762,PINE,8,.272)
    pen.bulb(p+Y*9.236,.376,Tin.HONEY)
