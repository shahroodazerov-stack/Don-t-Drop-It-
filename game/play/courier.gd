## Lift off both pedals for a beat and let the swallow catch up with the
## truck. Use the actual input, even on runaway jobs with a stuck throttle.
extends Node3D
const Swallow:=preload("res://play/swallow.gd")
const HOLD:=1.24
const DEADLINE:=3.63
const EXIT:=12.
const APPROACH:=78.
const HEAD_START:=13.
var station:=.0
var minimum:=-INF
var side:=1.
var began:=-1.
var elapsed:=.0
var together:=.0
var caught:=false
var announced:=false
var braking:=false
var released:=-1.
var bird:Swallow
var grip:=Vector3.ZERO

func install(stage,route)->void:
    name="FlyingPost"
    station=stage.station
    side=-stage.site_side
    bird=Swallow.new()
    add_child(bird)
    bird.assemble()
    grip=bird.letter.position
    # A turnout can come early on some shorter jobs.
    minimum=route.start+31.
    reset()

func reset()->void:
    began=-1.
    elapsed=.0
    together=.0
    released=-1.
    caught=false
    announced=false
    braking=false
    hide()

func flying()->bool:
    return began>=.0 and (released<.0 or elapsed-released<1.21)

func step(dt:float,s:float,v:float,time:float,gas:float,brake:float)->StringName:
    var gap:=station-s
    if began<.0:
        # Never ask the driver to lift while still getting a heavy load
        # over the first rise, or start a handoff with no time to react.
        if s<minimum or v<5. or gap>APPROACH+HEAD_START or gap<32.:return &""
        began=time
        return &"bird"
    elapsed=time-began
    braking=brake>=.12
    if released>=.0:return &""
    if gap<EXIT or gap>APPROACH+HEAD_START+5. or elapsed>DEADLINE:
        released=elapsed
    elif gap<=APPROACH and elapsed>.81:
        if v>1. and gas<.12 and not braking:
            together+=dt
            if together>=HOLD:
                released=elapsed
                caught=true
                return &"stamp"
        else:together=move_toward(together,.0,dt*2.2)
    return &""

## A shallow bank puts the letter on the far side of the load, away
## from the driving line. Transfer the slip out of the beak on the beat.
func follow(camera:Camera3D,comfort:float)->void:
    visible=flying() and camera.is_inside_tree()
    if not visible:return
    var size:=camera.get_viewport().get_visible_rect().size
    var since:=.0 if released<.0 else elapsed-released
    var glide:=smoothstep(.0,1.03,elapsed)
    var rise:=smoothstep(.31,1.18,since)
    var pitch:=elapsed*16.7+sin(3.2*elapsed)
    var bob:=sin(pitch)*.018+sin(elapsed*4.)*.031
    var swing:=sin(elapsed*2.9)*.023
    var x:=.5+side*(.294+.42*(1.-glide)+swing*comfort-.142*rise)
    var y:=.407+.154*(1.-glide)-.68*rise+bob*comfort
    var distance:=3.64+4.*(1.-glide)+6.1*rise
    var eye:=Vector2(x,y)*size
    position=camera.project_position(eye,distance)
    var body:=.203+comfort*(.16*(1.-glide)-.139*rise)
    var lean:=(.093+.41*(1.-glide)+.34*rise+swing*4.)*side
    var turn:=side*(.443+.71*(1.-glide)+.56*rise+.135*sin(3.61*elapsed))
    var facing:=camera.basis*Basis(Vector3.UP,-turn)*Basis(Vector3.RIGHT,body)
    basis=facing*Basis(Vector3.BACK,lean)
    var span:=clampf(size.x*.188,size.y*.241,size.y*.385)
    var scale_by:=position.distance_to(camera.project_position(eye+Vector2(0.,span),distance))/6.48
    scale=Vector3.ONE*scale_by
    var peep:=smoothstep(.0,.13,since)*(1.-smoothstep(.17,.51,since))
    bird.pose(pitch,.72+sin(elapsed*3.2)*.207,lean,.0,Vector2(side*.227,-.136+.08*sin(elapsed*4.2)),peep)
    bird.letter.position=grip
    bird.letter.rotation.x=.165+.141*sin(pitch-.9)
    bird.letter.visible=not caught or since<.49
    if caught and since>.0 and bird.letter.visible:
        var drop:=smoothstep(.0,.52,since)
        var cabin:=camera.project_position(size*Vector2(.5+side*.025,.65),7.1)
        bird.letter.global_position=bird.letter.global_position.lerp(cabin,drop)+Vector3.UP*sin(drop*PI)*.3
        bird.letter.rotate_z(.66*drop)
