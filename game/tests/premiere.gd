## Sweep the grid with every shape of truck the glass shop can take.
## Include a tail slide, a close pass and a lane change in the long truck.
## Run with --headless --path game -s res://tests/premiere.gd [-- trials]
extends "res://tests/handmade.gd"

func contact(d,car)->float:
    var a:Transform3D=d.frame
    var b:Transform3D=d.route.frame(car.s,car.x,1.81)
    var p:Vector3=(a.origin+a.basis.z*((d.nose+d.tail)*.5))-(b.origin+b.basis.z*((car.nose+car.tail)*.5))
    var depth:=INF
    p.y=.0
    for axis in [a.basis.x,a.basis.z,b.basis.x,b.basis.z]:
        var x:float=absf(axis.dot(a.basis.x))*d.width*.5+absf(axis.dot(a.basis.z))*(d.nose-d.tail)*.5
        var y:float=absf(axis.dot(b.basis.x))*car.half+absf(axis.dot(b.basis.z))*(car.nose-car.tail)*.5
        depth=minf(depth,x+y-absf(p.dot(axis)))
    return depth

func _init()->void:
    var job:Dictionary=board.all[42]
    var args:=OS.get_cmdline_user_args()
    var trials:=maxi(1,int(args[0])) if args else 3
    var issues:=0
    var entries:=0
    var grid:=0
    var runs:=0
    var depth:=-INF
    for truck in Board.STOCK:
        var config:=Depot.Factory.duplicate()
        config.truck=truck
        var spec:=depot.resolve(job,config)
        if spec.truck!=truck:continue
        grid+=1
        var d:=Drive.new(Course.new(db,job,spec),depot.tune(job,spec),Drive.CLASSIC,null)
        var r=d.twist.errand.race
        for style in ["gas","casual","sharp"]:
            for k in (1 if style=="gas" else trials):
                var seed0:int=[13,16,12][k] if trials==3 else 7+k
                var hand:=Player.new(style,seed0)
                d.again()
                var worst:=-INF
                runs+=1
                while d.state==Drive.RUNNING and d.time<115.:
                    hand.read(d,DT)
                    d.tick(DT,hand.gas,hand.brake,hand.steer,hand.fire,hand.horn)
                    d.requests.clear()
                    for car in r.cars:
                        if absf(car.s-d.s)>11.-d.tail:continue
                        worst=maxf(worst,contact(d,car))
                        entries+=1
                depth=maxf(worst,depth)
                var stars:=d.twist.left if d.state==Drive.ARRIVED else 0
                if worst>.012 or d.state==Drive.RUNNING or (style=="gas" and stars==3):
                    print("ISSUE truck %d %s %d depth %.3f, %d stars at %.2f"%[truck,style,seed0,worst,stars,d.time])
                    issues+=1
    if grid<15 or entries<1000:issues+=1
    print("Picture race: %d trucks, %d runs, %d checks, closest %.3f m, %d issues"%[grid,runs,entries,-depth,issues])
    quit(int(issues>0))
