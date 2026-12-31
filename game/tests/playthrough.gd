## Plays the shipped game from launch with real key presses, for watching and listening.
## Nothing is unlocked and nothing is called behind the menus.
## XDG_DATA_HOME=$(mktemp -d) godot --path game --write-movie /abs/take.avi --fixed-fps 30 \
##   -s res://tests/playthrough.gd -- [style,style,...] [seconds] [3D scale]
## One driving style per attempt: gas, casual, sharp. The last one repeats.
extends SceneTree
const Entry:=preload("res://main.tscn")
const Player:=preload("res://tests/player.gd")
const Pilot:=preload("res://tests/pilot.gd")
const Drive:=preload("res://play/drive.gd")
var game
var hand
var styles:=["casual"]
var limit:=300.
var clock:=0.
var held:={}
var view:=""
var rest:=0.
var tries:=0
var drives:=0
var parcel:=false

func _initialize() -> void:
    var args:=OS.get_cmdline_user_args()
    if args.size()>0:styles=Array(args[0].split(","))
    if args.size()>1:limit=float(args[1])
    if args.size()>2:root.scaling_3d_scale=float(args[2])
    game=Entry.instantiate()
    root.add_child(game)

func key(code:int,down:bool) -> void:
    if held.get(code,false)==down:return
    held[code]=down
    var event:=InputEventKey.new()
    event.keycode=code
    event.physical_keycode=code
    event.pressed=down
    Input.parse_input_event(event)

func tap(code:int) -> void:
    key(code,true)
    await create_timer(.08).timeout
    key(code,false)

func drive(on:Dictionary) -> void:
    for code:int in [KEY_W,KEY_S,KEY_A,KEY_D,KEY_H,KEY_SPACE]:key(code,on.get(code,false))

func _process(dt:float) -> bool:
    clock+=dt
    if game.view!=view:
        view=game.view
        rest=0.
        var extra:=""
        if game.journey and game.journey.d:
            var d:Drive=game.journey.d
            extra="  job %d at %.0f m of %.0f"%[game.journey.job.key,d.s-d.route.start,d.route.distance]
            if view=="paid":extra+="  stars %d %s"%[game.journey.stats.stars,game.journey.earnings]
            if view=="crash":extra+="  "+d.load_state.broken
        print("%.2f %s%s"%[clock,view,extra])
        if view=="drive":
            var style:String=styles[mini(drives,styles.size()-1)]
            drives+=1
            hand=Player.new(style,drives) if game.journey.d.twist else Pilot.new()
        else:drive({})
    rest+=dt
    if clock>limit:
        quit()
        return true
    match view:
        "drive":
            var d:Drive=game.journey.d
            if rest<1.2:return false
            if hand is Player:hand.read(d,dt)
            else:hand.read(d)
            drive({KEY_W:hand.gas>.3,KEY_S:hand.brake>.3,KEY_A:hand.steer< -.3,KEY_D:hand.steer>.3,KEY_H:hand.horn,KEY_SPACE:hand.fire})
        "opening","garage","ticket","jobs","paid","pause":
            # A person reads for a moment, then presses the big button.
            if rest>(5. if view=="paid" else 3.):
                rest=0.
                tap(KEY_ENTER)
        "crash":
            if rest>2.2:
                rest=0.
                tap(KEY_W)
    return false
