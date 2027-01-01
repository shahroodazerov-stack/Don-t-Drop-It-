## Re-render the boot and iPhone artwork with the actual truck, cast and lettering.
## godot --path game --resolution 1024x1024 --script ../authoring/branding.gd
## For just the early boot logo, run headless and append -- splash
extends SceneTree
const Rig:=preload("res://play/rig.gd")
const Actor:=preload("res://play/actor.gd")
const Assets:=preload("res://play/assets.gd")
const Depot:=preload("res://play/depot.gd")
const Board:=preload("res://play/dispatch.gd")
var room:Node3D
var lighting:=Environment.new()
const OUTPUT:="res://branding/"

func _init() -> void:call_deferred("run")

## Godot scales the first PNG to the window height in landscape. Keep
## the letters at the position and size of the live loading card so
## the progress track can appear without a jump or a second logo.
func boot_image() -> int:
    var mark:=Image.new()
    var data:=FileAccess.get_file_as_string("res://ui/wordmark.svg")
    var error:=mark.load_svg_from_string(data)
    if error!=OK:return error
    var scale:=float(mark.get_width())/646.
    var panel:=Image.create_empty(mark.get_width(),roundi(820.*scale),false,Image.FORMAT_RGBA8)
    panel.fill(Color.TRANSPARENT)
    var y:=roundi((410.-62.)*scale-mark.get_height()*.5)
    panel.blit_rect(mark,Rect2i(Vector2i.ZERO,mark.get_size()),Vector2i(0,y))
    return panel.save_png(OUTPUT+"Opening.png")

func sun(dir:Vector3,energy:float,hue:Color,shadows:=false) -> void:
    var lamp:=DirectionalLight3D.new()
    lamp.light_energy=energy
    lamp.light_color=hue
    lamp.light_specular=.42
    lamp.shadow_enabled=shadows
    lamp.shadow_opacity=.6
    lamp.directional_shadow_max_distance=23.
    lamp.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    room.add_child(lamp)
    lamp.position=dir
    lamp.look_at(Vector3.ZERO)

# Center the lettering a little above the progress track, as in the first
# frame of interface.gd. The storyboard draws at its natural point size.
func launch(scale:int) -> int:
    var panel:=SubViewport.new()
    panel.size=Vector2i(316,221)*scale
    panel.disable_3d=true
    panel.transparent_bg=true
    root.add_child(panel)
    var mark:=Sprite2D.new()
    mark.texture=preload("res://ui/wordmark.svg")
    mark.position=Vector2(158.,80.)*scale
    mark.scale=Vector2.ONE*316.*scale/mark.texture.get_width()
    panel.add_child(mark)
    panel.render_target_update_mode=SubViewport.UPDATE_ONCE
    await RenderingServer.frame_post_draw
    var result:=panel.get_texture().get_image().save_png(OUTPUT+"Launch@%dx.png"%scale)
    panel.free()
    return result

func run() -> void:
    if "splash" in OS.get_cmdline_user_args():
        quit(boot_image())
        return
    if DisplayServer.get_name()=="headless" or root.size!=Vector2i(1024,1024):
        push_error("Render the icon in a 1024 x 1024 window")
        quit(1)
        return
    var db:=Assets.new()
    var depot:=Depot.new(db)
    var job:Dictionary=Board.new(db,depot).all[0]
    room=Node3D.new()
    var rig:=Rig.new()
    var cam:=Camera3D.new()
    var bg:=WorldEnvironment.new()
    root.add_child(room)
    root.msaa_3d=Viewport.MSAA_4X
    room.add_child(cam)
    lighting.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    lighting.ambient_light_color=Color("e6e0e1")
    lighting.ambient_light_energy=.40
    lighting.tonemap_mode=Environment.TONE_MAPPER_LINEAR
    lighting.tonemap_exposure=.966
    lighting.adjustment_enabled=true
    lighting.adjustment_saturation=1.14
    lighting.adjustment_contrast=1.035
    bg.environment=lighting
    room.add_child(bg)
    burst()
    sun(Vector3(-4.,5.2,5.3),.47,Color("fff0d4"),true)
    sun(Vector3(-.4,3.,-3.8),.8,Color("fff9d5"))
    sun(Vector3(5.,1.72,1.9),.36,Color("bce4ff"))
    room.add_child(rig)
    rig.build(depot,depot.resolve(job,Depot.Factory,true),210,true)
    rig.handmade=true
    rig.whip=Vector2(-1.87,-.45)
    rig.hop=.115
    rig.scared=.82
    rig.roll(.22,.46,.33,.0,.025,.06)
    rig.pose(Vector2(-1.03,.11),Vector2.ZERO,.33,.75)
    rig.cue("horn")
    for k in 14:rig.animate(.033,.21)
    for doll in rig.toppers:
        doll.rotate_y(PI-.63)
        doll.scale*=1.15
        doll.position.x*=1.19
        doll.play("cheer" if doll.who=="groom" else "flag",.02)
        doll.mood="Grin"
        for i in 13:doll.advance(.04)
    var pilot:=rig.courier.actor as Actor
    pilot.mood="Grin"
    pilot.turn=Vector2(-.52,-.08)
    for i in 8:pilot.advance(.025)
    pilot.mood="Gasp"
    pilot.turn=Vector2(-.56,-.16)
    for i in 7:pilot.advance(.025)
    cam.position=Vector3(-3.55,2.91,5.14)
    cam.look_at(Vector3(-.035,1.27,.42))
    cam.fov=41.5
    cam.current=true
    await RenderingServer.frame_post_draw
    var icon:=root.get_texture().get_image()
    icon.convert(Image.FORMAT_RGB8)
    room.free()
    var code:=icon.save_png(OUTPUT+"Bluebell.png")
    code|=boot_image()
    for scale in [2,3]:code|=await launch(scale)
    if code:push_error("Cannot write the iPhone artwork")
    quit(code)

func burst() -> void:
    var layer:=CanvasLayer.new()
    layer.layer=-1
    root.add_child(layer)
    var bg_fill:=ColorRect.new()
    layer.add_child(bg_fill)
    bg_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var material:=ShaderMaterial.new()
    var shader:=Shader.new()
    shader.code="""
shader_type canvas_item;
render_mode unshaded;
void fragment() {
    vec2 q=UV-vec2(.4,.505);
    float r=length(q);
    float fan=pow(max(0.,cos(atan(q.y,q.x)*11.+.8)),2.);
    vec3 dye=mix(vec3(1.,.896,.29),vec3(.98,.36,.059),smoothstep(.03,.88,r+.23*q.y));
    dye+=vec3(.059,.078,.04)*fan;
    COLOR=vec4(dye,1.);
}
"""
    material.shader=shader
    bg_fill.material=material
    lighting.background_mode=Environment.BG_CANVAS
    lighting.background_canvas_max_layer=-1
