## A friendly time trial. Sixteen checkpoint times, no identity, account,
## inventory or server. A link can set a target but never award anything.
extends RefCounted
const SITE:="https://shahroodazerov-stack.github.io/Don-t-Drop-It-/"
const PREFIX:="#race="
const POINTS:=16
const BYTES:=36

static func open_to_all(id:int) -> bool:
    return id>=1000 or (id>=0 and id<7)

static func link(id:int,stars:int,path:PackedFloat32Array,distance:float,step:float) -> String:
    if not open_to_all(id) or id>65535 or stars not in [1,2,3] or distance<=.0:return ""
    if path.size()!=ceili(distance/step)+1 or path[-1]>655.:return ""
    var data:=PackedByteArray()
    data.resize(BYTES)
    data[0]=1
    data[1]=stars
    data.encode_u16(2,id)
    for i in POINTS:
        var along:=distance*(i+1)/POINTS
        var low:=mini(floori(along/step),path.size()-2)
        var t:=inverse_lerp(low*step,minf(distance,(low+1)*step),along)
        var when:=lerpf(path[low],path[low+1],t)
        data.encode_u16(4+i*2,roundi(when*100.))
    return SITE+PREFIX+Marshalls.raw_to_base64(data).replace("+","-").replace("/","_")

static func read(fragment:String,board) -> Dictionary:
    if not fragment.begins_with(PREFIX) or fragment.length()!=PREFIX.length()+48:return {}
    var code:=fragment.substr(PREFIX.length())
    for ch in code:
        if not ch in "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ-_":return {}
    var raw:=Marshalls.base64_to_raw(code.replace("-","+").replace("_","/"))
    if raw.size()!=BYTES or raw[0]!=1 or raw[1] not in [1,2,3]:return {}
    var key:=raw.decode_u16(2)
    if not open_to_all(key) or not board.all.has(key):return {}
    var splits:=PackedFloat32Array([.0])
    for i in POINTS:
        var t:=raw.decode_u16(4+i*2)*.01
        if t<=splits[-1] or t>655.:return {}
        splits.append(t)
    if splits[-1]<4.:return {}
    return {"id":key,"stars":raw[1],"times":splits}

static func trace(splits:PackedFloat32Array,distance:float,step:float) -> PackedFloat32Array:
    var route:=PackedFloat32Array()
    var size:=ceili(distance/step)
    for i in size:
        var p:=i*step*POINTS/distance
        var n:=mini(POINTS-1,floori(p))
        route.append(lerpf(splits[n],splits[n+1],p-n))
    route.append(splits[-1])
    return route
