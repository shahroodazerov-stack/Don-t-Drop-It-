## Only the iPhone test target supplies this private Application Support path.
## The native side publishes complete snapshots by atomic rename. No receipt,
## network identifier or StoreKit price belongs in the player's save.
extends RefCounted
const FREE:=12
const COUNT:=18
const PACKS:=["rally","coast"]
const LABELS:=["Rally","Coast"]
const REWARD:=75
var directory:=""
var prices:={}
var owned:=[]
var active:=false
var ads:=false
var privacy:=false
var busy:=""
var serial:=0
var sequence:=-1
var delay:=.0
var offered:=false
var wait_until:=.0
var notice:=""
var waiting:=.0
var presenting:=false
var changed:=false

# Test Shop counts are per launch. Keep drawing free of file writes.
var counts:={"deliveries":0,"adOffers":0,"adFirstTaps":0,"rallyPreviews":0,"coastPreviews":0}
var seen:=false
var tapped:=false
var dirty:=false

func previewed(id:int) -> void:
    if not active or allows(id) or not pack(id):return
    counts[pack(id)+"Previews"]+=1
    dirty=true

func displayed_offer() -> void:
    if not offered or seen:return
    seen=true
    counts.adOffers+=1
    dirty=true

static func pack(id:int) -> String:
    if id<FREE or id>=COUNT:return ""
    return PACKS[(id-FREE)/3]

func allows(id:int) -> bool:
    return id>=0 and id<COUNT and (id<FREE or pack(id) in owned)

func connect_phone() -> void:
    if OS.has_feature("ios"):
        directory=OS.get_environment("DDI_TEST_COUNTER")

func send(action:String,id:=-1) -> bool:
    if not active or busy or not directory:return false
    if action=="buy":
        if allows(id) or not prices.get(pack(id),""):return false
    elif action=="ad":
        if not offered or not ads:return false
    elif action=="privacy":
        if not privacy:return false
    elif action!="restore":return false
    serial+=1
    var payload:={"id":serial,"action":action,"pack":pack(id)}
    if not _publish("order",JSON.stringify(payload)):
        notice="Couldn’t open the shop."
        return false
    busy=action
    waiting=.0
    if action=="ad":
        if seen and not tapped:
            tapped=true
            counts.adFirstTaps+=1
            dirty=true
        offered=false
    return true

func _publish(key:String,value:String) -> bool:
    var path:=directory.path_join(key)
    var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
    if not f:return false
    var ok:=f.store_string(value)
    f.close()
    return ok and DirAccess.rename_absolute(path+".tmp",path)==OK

func delivered(now:float) -> void:
    seen=false
    tapped=false
    if active:
        counts.deliveries+=1
        dirty=true
    offered=active and ads and now>=wait_until and not busy

func can_offer(job:int,pay:Dictionary) -> bool:
    if not offered or not ads or busy or pay.daily or pay.opened>=0 or pay.rank_bonus or job==55:
        return false
    # Every first story win comes with a keepsake. Give the opening district
    # and double awards the whole screen. A single later prize sits below the offer.
    return pay.prizes.is_empty() or (job>=8 and job<55 and pay.prizes.size()==1)

func cancel_ad() -> void:
    if busy!="ad" or presenting:return
    if _publish("cancel",str(serial)):
        busy=""
        offered=false
    else:notice="Couldn’t cancel. Check storage."

func poll(dt:float,player,now:float) -> void:
    if directory.is_empty():return
    if dirty:
        # On a full disk, retry with the next event instead of every frame.
        dirty=false
        _publish("views",JSON.stringify(counts))
    if busy=="ad" and not presenting:waiting+=dt
    delay-=dt
    if delay>.0:return
    delay=.24 if busy else .85
    var path:=directory.path_join("state")
    if FileAccess.file_exists(path):
        var data=JSON.parse_string(FileAccess.get_file_as_string(path))
        if data is Dictionary and int(data.get("sequence",-1))>sequence:
            _receive(data,player,now)
    # Only time out a load. Consent and full-screen video can take longer.
    if busy=="ad" and not presenting and waiting>=20.:
        cancel_ad()
        if not busy:notice="No ad available. Your pay is safe."

func _receive(data:Dictionary,player,now:float) -> void:
    var was_presenting:=presenting
    presenting=busy=="ad" and int(data.get("presenting",0))==serial
    if was_presenting and not presenting:waiting=.0
    sequence=int(data.sequence)
    active=true
    prices=data.get("prices",{})
    ads=data.get("ads",false)
    privacy=data.get("privacy",false)
    var rights:Array=data.get("owned",[])
    if rights!=owned:
        owned=rights
        changed=true
        player.apply_rights()
    var token:String=data.get("reward","")
    if token:
        if player.last_reward!=token:
            player.last_reward=token
            player.coins+=REWARD
            wait_until=now+90.
            notice="Ad bonus   +75 coins"
        # A retry after a failed write must save the same balance, never
        # add to it again. Acknowledge only after the wallet is durable.
        if not player.save() or not _publish("ack",token):
            sequence-=1
            delay=5.
            return
    if not busy or int(data.get("done",0))!=serial:return
    var code:String=data.get("result","")
    if code=="owned":notice="Paint pack ready"
    elif code=="restored":notice="Purchases restored" if owned else "No purchases found"
    elif code=="pending":notice="Waiting for approval"
    elif code=="unavailable":notice="No ad available. Your pay is safe."
    elif code=="failed":notice="Couldn’t reach the store."
    elif code=="skipped":notice="No ad bonus this time"
    if busy=="ad" and code in ["skipped","unavailable","failed"]:offered=true
    busy=""
