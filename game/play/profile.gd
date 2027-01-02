## Save to a sibling file, verify it, then rotate a last-known-good backup.
## Scores are keyed by permanent numeric order ID. Price and ownership checks
## live here so a controller shortcut and a click always buy the same thing.
extends RefCounted
const Garage := preload("res://play/depot.gd")
const Board := preload("res://play/dispatch.gd")
const Missions := preload("res://play/missions.gd")
const DEFAULTS := {
    "Master":.9, "Vehicle":.88,"Music":.79,"Environment":.92,"Effects":.92,"Interface":.81,
    "guide":true, "assist":1,"shake":.65,"graphics":1,"fullscreen":false,
    "unit":0, "camera":0,"touch":false, "invert":false, "contrast":false,
    "mist":true, "swivel":1, "rumble":true, "ghost":true, "captions":false
}
const FILE := "user://bluebell.cfg"
const VERSION := 1
const BONUS := [1380,1381,1382,1383,1384,1385,1386,1387,1389]
const NEEDED := [3,8,14,23,36,50,72,96,140]

var counter:=preload("res://play/counter.gd").new()
var last_reward:=""
## Earn the district set over any seven daily deliveries. -1 keeps the
## original camera stamp based on the load or animal in the viewfinder.
const DISTRICTS:=7
var collected:=0
var postage:=-1
var letters:=0

func all_letters()->bool:
    return letters==(1<<DISTRICTS)-1

func has_letter(district:int)->bool:
    return district>=0 and district<DISTRICTS and (letters&(1<<district))!=0


func choose_stamp(id:int) -> bool:
    if id< -1 or id>=collected:return false
    postage=id
    save()
    return true

var preferred:=0

func apply_rights() -> void:
    if counter.allows(preferred):build.paint=preferred
    elif not counter.allows(build.paint):build.paint=0

var prefs := DEFAULTS.duplicate()
var build := Garage.Factory.duplicate()
var coins := 560
var owned := [1,25,45,58,68,114]
var prizes := []
var scores := {}
var photos := {}
var safari:=preload("res://play/fieldbook.gd").new()
var pace := {}
var missions := Missions.new()
## Only used to itemise the current receipt. Coins are credited as each goal lands.
var goal_fees := 0
## The last day an order of the day was finished, and how many days in a row.
var daily := {"day":0,"streak":0}
## Best number of drops and best tip in one rush, today and ever.
var rush := {"day":0,"today":0,"best":0,"tip":0}
var keys := {}
var selected := 0
var km := .0
var best_chain := 0
var finished := false
var podium := 0
var save_problem := ""
var _revision := 0
var _keep_backup := false
var path := FILE
var depot: Garage

func _init(garage: Garage, location := FILE) -> void:
    depot = garage
    path = location

func read() -> void:
    if path.is_empty(): return
    if _load(path):
        save_problem=""
        _keep_backup=false
        return
    # If the app closed between the two renames, the new garage is still
    # waiting beside the backup. Only a fully marked file may take its place.
    if not FileAccess.file_exists(path) and _load(path+".write",true):
        # Reclaim the primary name before another save reuses .write.
        var from:=ProjectSettings.globalize_path(path+".write")
        var to:=ProjectSettings.globalize_path(path)
        _keep_backup=true
        if DirAccess.rename_absolute(from,to)!=OK:
            save_problem = "Recovered the latest save. Check the save folder."
            return
        save_problem = "Recovered the latest save."
        return
    if _load(path+".previous"):
        _keep_backup=true
        save_problem = "Recovered the previous save."
        return
    if FileAccess.file_exists(path):
        save_problem = "Couldn’t read the save. A new log has been started."

func _number(v) -> bool:
    return (v is int or v is float) and is_finite(float(v))

func _valid_score(v) -> bool:
    if not (v is Dictionary):return false
    for field in ["stars","runs","stamps"]:
        var count=v.get(field)
        if not count is int or count<0:return false
    var cats=v.get("litter",0)
    if not cats is int or cats<0 or cats>7:return false
    if not _number(v.get("time")) or not _number(v.get("best")):return false
    return v.stars in [1,2,3] and v.runs>0 and v.time>0 and v.best>=0

func _valid_times(values) -> bool:
    if not values is PackedFloat32Array or values.size()<2 or values.size()>2400:return false
    var last:=.0
    for t in values:
        if not is_finite(t) or t<last:return false
        last=t
    return last>.0

## Verify the progress block before touching any live fields. ConfigFile
## accepts files truncated between keys, so a good version alone isn't enough.
func _load(location: String, pending:=false) -> bool:
    if not FileAccess.file_exists(location): return false
    var cfg := ConfigFile.new()
    if cfg.load(location) != OK: return false
    if cfg.get_value("valley","version",0) != VERSION: return false
    # Saves made before the two markers remain readable. For later saves,
    # require the last section even if the file ends at a valid key boundary.
    var revision=cfg.get_value("valley","revision",0)
    if pending or cfg.has_section_key("valley","revision"):
        if not revision is int or revision<1 or cfg.get_value("end","revision",0)!=revision:return false
    for section in ["coins","owned","prizes","scores"]:
        if not cfg.has_section_key("valley",section):return false
    var saved_coins=cfg.get_value("valley","coins")
    var inventory=cfg.get_value("valley","owned")
    var awards=cfg.get_value("valley","prizes")
    var data=cfg.get_value("valley","scores")
    if not (saved_coins is int and inventory is Array and awards is Array and data is Dictionary):
        return false
    for id in data:
        if not id is int or not _valid_score(data[id]):return false
    if not (cfg.get_value("garage","truck",null) is int):return false
    _revision=revision
    scores=data
    coins=maxi(saved_coins,0)
    prefs=DEFAULTS.duplicate()
    build=Garage.Factory.duplicate()
    owned=[1,25,45,58,68,114]
    prizes=[]
    photos={}
    safari.restore(cfg.get_value("valley","wildlife",{}))
    pace={}
    keys={}
    missions.restore(cfg.get_value("valley","missions",{}))
    daily={"day":0,"streak":0}
    var habit=cfg.get_value("valley","daily",{})
    if habit is Dictionary:
        for field in daily:
            if habit.get(field) is int:daily[field]=maxi(0,habit[field])
    var mail=cfg.get_value("valley","mail",0)
    letters=mail if mail is int and mail>=0 and mail<(1<<DISTRICTS) else 0
    var series=cfg.get_value("valley","district_stamps",daily.streak)
    collected=clampi(series,0,DISTRICTS) if series is int else 0
    var favorite=cfg.get_value("valley","postage",-1)
    postage=favorite if favorite is int and favorite>=0 and favorite<collected else -1
    rush={"day":0,"today":0,"best":0,"tip":0}
    var records=cfg.get_value("valley","rush",{})
    if records is Dictionary:
        for field in rush:
            if records.get(field) is int:rush[field]=maxi(0,records[field])
    for slot: String in prefs:
        var value = cfg.get_value("options",slot,prefs[slot])
        if typeof(value) == typeof(prefs[slot]) and (not value is float or is_finite(value)):
            prefs[slot] = value
    for bus in ["Master","Vehicle","Music","Environment","Effects","Interface","shake"]:
        prefs[bus] = clampf(prefs[bus],0,1)
    prefs.camera = clampi(prefs.camera,0,2)
    prefs.assist = clampi(prefs.assist,0,2)
    prefs.graphics = clampi(prefs.graphics,0,2)
    prefs.unit = clampi(prefs.unit,0,1)
    prefs.swivel = clampi(prefs.swivel,0,2)
    var odometer=cfg.get_value("valley","km",0.)
    km = maxf(0.,odometer) if _number(odometer) else 0.
    var chain=cfg.get_value("valley","chain",0)
    best_chain = maxi(0,chain) if chain is int else 0
    for k in inventory:
        if typeof(k)==TYPE_INT and depot.db.assets.has(k) and not owned.has(k): owned.append(k)
    for k in awards:
        if typeof(k)==TYPE_INT and k>=1325 and k<=1389 and k not in prizes: prizes.append(k)
    var saved = cfg.get_value("valley","podium",0)
    podium = saved if saved is int and saved in prizes else 0
    var trials=cfg.get_value("valley","pace",{})
    if trials is Dictionary:
        for k in trials:
            var track=trials[k]
            if k is String and _valid_times(track):
                pace[k]=track
    var snapshots = cfg.get_value("valley","photos",{})
    if snapshots is Dictionary: photos = snapshots
    var controls = cfg.get_value("options","keys",{})
    if controls is Dictionary: keys = controls
    var id_hint = cfg.get_value("valley","selected",0)
    selected = id_hint if id_hint is int and id_hint in Board.trail() else 0
    finished = scores.has(55)
    var cab := int(cfg.get_value("garage","truck",1))
    if cab in Board.STOCK and cab in owned: build.truck = cab
    for slot in build:
        if slot in ["truck","paint"]: continue
        var id = cfg.get_value("garage",slot,build[slot])
        if not id is int:continue
        if (id == 0 or id in owned or id in prizes) and id in depot.choices(build.truck,slot):
            build[slot] = id
    var paint=cfg.get_value("garage","paint",0)
    last_reward=str(cfg.get_value("valley","last_reward",""))
    preferred=paint if paint is int and paint>=0 and paint<counter.COUNT else 0
    apply_rights()
    if build.rim and build.trailer: build.rim=0
    return true

func save() -> bool:
    if path.is_empty(): return true
    var cfg := ConfigFile.new()
    var revision:=1 if _revision>=2147483647 else _revision+1
    var saved := {"version":VERSION,"revision":revision,"last_reward":last_reward,"coins":coins,"owned":owned,"prizes":prizes,"selected":selected,
        "km":km,"scores":scores,"pace":pace,"photos":photos,"wildlife":safari.seen,"podium":podium,"chain":best_chain,
        "district_stamps":collected,"postage":postage,"mail":letters,
        "missions":missions.saved(),"daily":daily,"rush":rush}
    for key in saved: cfg.set_value("valley",key,saved[key])
    for key in prefs: cfg.set_value("options",key,prefs[key])
    for key in build: cfg.set_value("garage",key,build[key])
    if preferred>=counter.FREE and not counter.allows(preferred):
        cfg.set_value("garage","paint",preferred)
    cfg.set_value("options","keys",keys)
    cfg.set_value("end","revision",revision)
    var tmp := path+".write"
    var backup := path+".previous"
    var checked := ConfigFile.new()
    if (cfg.save(tmp)!=OK or checked.load(tmp)!=OK or checked.get_value("valley","coins",-1)!=coins
            or checked.get_value("valley","revision",0)!=revision or checked.get_value("end","revision",0)!=revision):
        save_problem = "Couldn’t save. Check free space and folder permissions."
        return false
    var dir := DirAccess.open(path.get_base_dir())
    if dir == null:
        save_problem = "Couldn’t find the save folder."
        return false
    if FileAccess.file_exists(path) and not _keep_backup:
        if FileAccess.file_exists(backup): dir.remove(backup)
        if dir.rename(path,backup) != OK:
            save_problem = "Couldn’t update the save backup."
            return false
    if dir.rename(tmp,path) != OK:
        save_problem = "Couldn’t replace the save."
        return false
    _keep_backup=false
    _revision=revision
    save_problem = ""
    return true

## Days since 1970 on the player's own calendar.
static func today() -> int:
    return floori(Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system())/86400.)

## The same freight order for everybody on the same day.
static func daily_order(day := today()) -> int:
    return 1210+posmod(day*67+29,180)

func daily_done() -> bool:
    return daily.day==today()

## The streak a finish today would make.
func daily_streak() -> int:
    if daily_done(): return daily.streak
    return daily.streak+1 if daily.day==today()-1 else 1

func daily_bonus() -> int:
    return 100+50*mini(daily_streak(),7)

## A different road and load every day, the same for everybody.
const RUSH := [0,3000,3002,3004,3003,3001]
static func rush_order(day := today()) -> int:
    return RUSH[posmod(day,RUSH.size())]

func rush_today() -> int:
    return rush.today if rush.day==today() else 0

func count_goal(key:String,amount:=1) -> String:
    var words:=missions.count(key,amount)
    if words:
        goal_fees+=Missions.FEE
        coins+=Missions.FEE
    return words

## Seal the result, goals, rank and pay in the same save. The handoff and
## receipt can be skipped, or interrupted by suspending the app at the door.
## Price the tip before promotion. A new multiplier starts with the next job.
func _settle(pay:Dictionary, delivered:=false, perfect:=false, tip:=0,job:={}) -> Dictionary:
    var earlier:=goal_fees
    if delivered:
        count_goal("home")
        count_goal(missions.postmark(job))
    if perfect:count_goal("perfect")
    if tip>0:count_goal("tip",tip)
    pay.goal_bonus=goal_fees
    pay.goal_at_finish=goal_fees>earlier
    pay.rank_bonus=missions.promote() if missions.cleared() else 0
    coins+=int(pay.rank_bonus)
    goal_fees=0
    save()
    return pay

func record_spill() -> Dictionary:
    return _settle({"cash":0})

## A rush always ends with a spill, so the pay is for how far it got.
func record_rush(drops: int, tip: int) -> Dictionary:
    var beaten: bool = drops>rush.best
    var pay := roundi(tip*missions.multiplier()*.5)
    coins += pay
    rush = {"day":today(),"today":maxi(rush_today(),drops),"best":maxi(rush.best,drops),"tip":maxi(rush.tip,tip)}
    return _settle({"cash":pay,"beaten":beaten},false,false,tip)

func litter() -> int:
    return int(scores.get(1,{}).get("litter",0))

func medals(key: int) -> int:
    return int(scores.get(key,{}).get("stars",0))

func stars(season_only := true) -> int:
    var n := 0
    for key: int in scores:
        if key < 1000 or not season_only: n += medals(key)
    return n

func count(zone: int = -1) -> int:
    var n := 0
    for id in 56:
        if (zone<0 or (id >> 3)==zone) and medals(id)>0: n += 1
    return n

func open(zone: int) -> bool:
    return zone == 0 or zone == Board.SPECIAL_PAGE or count(zone-1) >= 4

func available(job: Dictionary) -> bool:
    var id := int(job.key)
    if id >= 1000:
        return true
    if not open(job.zone): return false
    if id%8 == 7: return count(job.zone) >= 4
    return true

func next_order(id := -1) -> int:
    # A detour keeps the next stop of the main round in reserve.
    var start:=id+1 if id>=0 and id<56 else (selected if selected<56 else 0)
    var replay:=selected
    var low:=Vector2i(4,0)
    for step in 56:
        var key:=posmod(start+step,56)
        var district:=key>>3
        if not open(district) or (key%8==7 and count(district)<4):continue
        if not medals(key):return key
        var score:=Vector2i(medals(key),int(scores[key].get("runs",1)))
        if key!=id and score<low:
            low=score
            replay=key
    for i in Board.SPECIALS.size():
        if not medals(3000+i):return 3000+i
    # Once every ticket has a stamp, go back for a missed star. Break
    # ties in favour of the orders the player has seen least.
    return replay

## The top ticket stays a one-press start. Two other jobs stick out
## behind it. Prefer a new district just opened, then the nearest stop,
## and a House Special with a different rule and load.
func other_calls(board:Board,lead:int,previous:int)->Array[int]:
    var cards:Array[int]=[lead]
    var avoid:=[board.all[lead].twist]
    var cargo:=[board.all[lead].cargo]
    if board.all.has(previous):
        avoid.append(board.all[previous].twist)
        cargo.append(board.all[previous].cargo)
    var first:=int(board.all[lead].zone)
    var last:=board.all.get(previous,{}) as Dictionary
    var opened:bool=last and previous>=0 and previous<56 and last.zone<6 and open(last.zone+1) and count(last.zone+1)==0
    for special in [false,true]:
        var best:=-1
        var price:=INF
        for key:int in Board.trail():
            if key in cards or key==previous or (key>=3000)!=special:continue
            var job:Dictionary=board.all[key]
            if not available(job) or job.twist in avoid or job.cargo in cargo:continue
            var next:=int(job.zone)
            var rank:float=medals(key)*100.+mini(48,int(scores.get(key,{}).get("runs",0)))
            if not special:
                rank+=4.*abs(next-first)+job.rank*.25
                if opened and next==last.zone+1:rank-=12.
            else:
                # Rotate the call even on days when every special is done.
                rank+=.13*posmod(key-3000-count()+1,Board.SPECIALS.size())
            if rank<price:
                price=rank
                best=key
        if best<0:continue
        cards.append(best)
        avoid.append(board.all[best].twist)
        cargo.append(board.all[best].cargo)
    return cards

## Never silently replace an owned build if a trial job uses a loaner.
func purchase(slot: String, id: int) -> bool:
    if not build.has(slot): return false
    if slot == "truck":
        if id not in Board.STOCK: return false
    elif slot == "paint":
        if not counter.allows(id):return false
        preferred=id
        build[slot] = id
        save()
        return true
    elif slot not in depot.categories(build.truck) or id not in depot.choices(build.truck,slot): return false
    if slot == "charm" and id and id not in prizes: return false
    if id != 0 and id not in owned and id not in prizes:
        var cost := depot.price(id)
        if cost > coins: return false
        coins -= cost
        owned.append(id)
    if slot == "truck" and build.truck != id:
        build.rim = 0
    if slot == "trailer" and id: build.rim = 0
    if slot == "rim" and id: build.trailer = 0
    build[slot] = id
    save()
    return true

func record(job: Dictionary, result: Dictionary) -> Dictionary:
    var key := int(job.key)
    var old: Dictionary = scores.get(key,{"stars":0, "time":INF, "runs":0, "best":0., "stamps":0})
    var before := medals(key)
    var previous := open(int(job.zone)+1)
    var first := int(old.runs) == 0
    var fresh := float(result.time) < float(old.time)
    var gold := int(result.stars)
    # Keep the amounts that actually changed the wallet. On the receipt the
    # driver may already have been promoted to a different tip multiplier.
    var fee:=roundi(float(job.pay)*(1. if first else .37))
    var rate:=missions.multiplier()
    var gratuity:=roundi(int(result.tip)*rate) if result.has("tip") else int(result.picked)*8
    var stars_pay:=45*maxi(0,gold-before)
    var crew:=int(result.get("greeting",0))
    var reward:=fee+gratuity+stars_pay+crew
    var bonus := 0
    var stamp_id:=-1
    if key==daily_order() and not daily_done():
        if collected<DISTRICTS:
            stamp_id=collected
            collected+=1
        bonus = daily_bonus()
        reward += bonus
        daily = {"day":today(),"streak":daily_streak()}
    var prizes_new := []
    coins += reward
    km += float(result.distance) * .001
    best_chain = maxi(best_chain,int(result.chain))
    scores[key] = {"stars":maxi(before,gold),"time":minf(float(result.time),old.time),
        "tip":maxi(int(old.get("tip",0)),int(result.get("tip",0))),"runs":int(old.runs)+1,"best":maxf(old.best,result.health),"stamps":maxi(old.stamps,result.picked)}
    if key==1:scores[key].litter=int(old.get("litter",0)) | (int(result.get("litter",0))&7)
    if int(job.reward) and job.reward not in prizes:
        prizes_new.append(int(job.reward))
    for i in BONUS.size():
        if stars(false) >= NEEDED[i] and BONUS[i] not in prizes: prizes_new.append(BONUS[i])
    prizes.append_array(prizes_new)
    if prizes_new and not podium:
        podium = prizes_new[0]
    var region := int(job.zone)+1
    var opened := region if region<7 and not previous and open(region) else -1
    var ending := key==55 and not finished
    if key==55: finished=true
    if key < 1000 or key >= 3000:
        selected = next_order(key)
    var letter:=-1
    if result.get("mail",false) and gold>0 and key>=0 and key<56 and not has_letter(job.zone):
        letter=int(job.zone)
        letters|=1<<letter
    var pay:={"letter":letter,"district_stamp":stamp_id,"cash":reward,"old_tip":int(old.get("tip",0)),
        "fee":fee,"gratuity":gratuity,"rate":rate,"stars_pay":stars_pay,"crew":crew,
        "old_time":float(old.time),"prizes":prizes_new,"opened":opened,"first":first,"best":fresh and not first,"ending":ending,"daily":bonus}
    return _settle(pay,true,gold==3,int(result.get("tip",0)),job)
