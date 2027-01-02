## Deterministic stress runs. What if each new thumb press is a few
## frames late? What if the driver banks no boosts, or uses Training?
## This reports outliers for review, not a forecast of real player skill.
## godot --headless --path game -s res://tests/sensitivity.gd -- 0 1 [jobs,rules] [trials]
extends "res://tests/handmade.gd"

const STYLES:=["late","training","unboosted"]
const SEED:=73037

func trial(d:Drive,style:String,k:int) -> PackedInt32Array:
    var seed0:=SEED+int(d.job.key)*317+k*37
    var rng:=RandomNumberGenerator.new()
    rng.seed=seed0
    d.steering_assist=Drive.TRAINING if style=="training" else Drive.CLASSIC
    d.again()
    var steady:=style=="unboosted"
    var hand:=Player.new("sharp" if steady else "casual",seed0)
    # Delay the application of input without stalling physics or
    # reading ahead. Queue the *whole* sample, including the lift.
    var frames:=0 if steady else 2+k%4
    var samples:Array[Vector3]=[]
    var buttons:Array[Vector2i]=[]
    samples.resize(frames+1)
    buttons.resize(frames+1)
    var pos:=0
    var previous:=0.
    var missed:=false
    var use_boost:=style=="late" and k%3!=0
    while d.state==Drive.RUNNING and d.time<150.:
        var decision:=hand.wait<=DT
        hand.read(d,DT)
        if decision:
            # A short touch occasionally fails to register or stays
            # held for one more sample. Never steer the opposite way.
            if not steady:
                missed=rng.randf()<.081
                if rng.randf()<.062:hand.wait+=rng.randf_range(.058,.139)
            if not missed:previous=hand.steer
        samples[pos]=Vector3(hand.gas,hand.brake,previous)
        buttons[pos]=Vector2i(int(use_boost and hand.fire),int(hand.horn))
        pos=(pos+1)%samples.size()
        var axes:=samples[pos]
        var flags:=buttons[pos]
        d.tick(DT,axes.x,axes.y,axes.z,flags.x>0,flags.y>0)
        d.requests.clear()
    var stars:=d.twist.left if d.state==Drive.ARRIVED else 0
    var coins:=d.twist.coins.filter(func(c:Dictionary)->bool:return c.hit).size()
    return PackedInt32Array([stars,coins,d.twist.coins.size(),d.twist.boosts,roundi(d.s-d.route.start)])

func _init() -> void:
    var args:=OS.get_cmdline_user_args()
    var slot:=int(args[0]) if args else 0
    var count:=int(args[1]) if args.size()>1 else 1
    var only:=args[2].split(",") if args.size()>2 else PackedStringArray()
    var trials:=int(args[3]) if args.size()>3 else 8
    if slot<0 or slot>=count or trials<1:
        push_error("Use a valid part number and at least one trial")
        quit(1)
        return
    var i:=0
    for key:int in board.all:
        var job:Dictionary=board.all[key]
        if only and not (str(key) in only or job.twist in only):continue
        var part:=i%count
        i+=1
        if part!=slot:continue
        var d:=make(job)
        for style:String in STYLES:
            var seq:=""
            var coins:=0
            var available:=0
            var boosts:=0
            var stops:PackedInt32Array=[]
            for k in trials:
                var row:=trial(d,style,k)
                seq+=str(row[0])
                coins+=row[1]
                available+=row[2]
                boosts+=row[3]
                if not row[0]:stops.append(row[4])
            print("Study ",key," ",job.twist," ",style," ",seq," ",coins," ",available," ",boosts," ",stops)
    quit()
