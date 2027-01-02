## Light and aerial perspective shared by the seven districts.
extends Node3D

const SKY := preload("res://play/daylight.gdshader")
const DAWN := preload("res://scenery/dawn.svg")
const EVENING := preload("res://scenery/evening.svg")
const NOON := preload("res://scenery/noon.svg")
const MIDNIGHT := preload("res://scenery/midnight.svg")
# The painted sun hangs just above the mountain ring.
const LAMPS := [
    Vector3(-.398,.174,-1.),Vector3(.406,.19,-1.),Vector3(-.54,.18,-1.),
    Vector3(.45,.215,-1.),Vector3(-.39,.18,-1.),Vector3(-.44,.18,-1.),Vector3(.43,.19,-1.)
]
const GRASS := preload("res://play/pasture.gdshader")
const WATER := preload("res://play/stream.gdshader")
# Meadow shadow, grass tips, bare cliff, shoulders.
const Clouds := preload("res://play/clouds.gd")
const Handmade := preload("res://inspection/handmade.gd")
const FIELDS := [
    ["207567","dace58","8c827a","c5a276"],
    ["195759","e8ae40","86776a","b58f60"],
    ["087c78","c4d577","bcab90","dcc295"],
    ["9ebed2","dfeaf0","7489a0","d9dcd8"],
    ["b06a51","e7ae6e","9d5a49","d9a066"],
    ["4b7963","a6b875","957565","b39f86"],
    ["526979","ada574","8d6a5e","ab8768"]
]
const SKIES := [
    ["0077a3","f7f7ce","fff5d7","68aec8","b7e2d5"],
    ["5469a6","ffd387","ffefba","bd7174","ffd4a1"],
    ["007baa","ffe9b3","fff5de","69adbd","a3e2db"],
    ["35659e","e0fffc","fbf8f0","b8ccd9","dce9ee"],
    ["17658c","ffd57f","fbe9c8","ce8367","fdc385"],
    ["4465ae","ffbc72","ffe3a8","ca7685","ffd0a1"],
    ["403988","ff9c73","ffd887","ac526a","ffb18f"]
]
# Sky, horizon, lit and unlit wool, distant haze.
const PEACH := ["3c77a0","ffdf9d","fff0cf","ac82a1","ffd1af"]
const EMBER := ["432866","fb9057","ffcb70","9b4466","ef977c"]
const ICE := ["0c204a","377797","a5ede7","363c73","5385a9"]
const WET := ["597199","b1c6da","cfdfed","6e85a5","abbbd3"]
const DARK := ["0c1642","626bb1","8ab6e6","322363","51468f"]
const FROZEN := ["6881a1","c6dded","edf7fc","8faab4","d2e2ee"]
var sky_material := ShaderMaterial.new()
var soil := ShaderMaterial.new()
var stream := ShaderMaterial.new()
var spill:ShaderMaterial
var sun := DirectionalLight3D.new()
var fill := DirectionalLight3D.new()
var env := Environment.new()
var clouds := Clouds.new()
var skybox := WorldEnvironment.new()
var night := false
var wet := false
var zone := 0
var garage := false
var quality := 2
var weather_clock := 0.
var shift:=0
var sunlight_energy:=0.
var ambient_energy:=0.

func install(district:=0, dark:=false, storm:=false, detail:=2, inside:=false, hour:=&"") -> void:
    zone=district
    night=dark
    wet=storm
    garage=inside
    quality=detail
    var snow := zone==3
    var polar:=snow and dark and not storm
    shift=0
    if not (inside or dark or storm):
        if hour==&"dawn":shift=1
        if hour==&"evening":shift=-1
    var sunset := shift<0 or shift==0 and zone in [1,5,6] and not dark and not storm
    var shades: Array = DARK if dark else ((FROZEN if snow else WET) if storm else SKIES[zone])
    var cutout:=MIDNIGHT if dark else NOON
    if polar:shades=ICE
    if shift>0:
        shades=PEACH
        cutout=DAWN
    if shift<0:
        shades=EMBER
        cutout=EVENING
    var field: Array = FIELDS[zone]
    var sunlight := Vector3(-5.817,7.36,4.639).normalized()
    if sunset: sunlight = Vector3(6.5,5.4,3.89).normalized()
    if shift>0:sunlight=Vector3(-6.05,4.8,4.55).normalized()
    if shift<0:sunlight=Vector3(6.75,4.41,3.73).normalized()
    if dark: sunlight = Vector3(-3.6,5.15,-7.837).normalized()
    if inside: sunlight = Vector3(-3.818,6.24,6.53).normalized()
    name = "Atmosphere"
    sky_material.shader=SKY
    for n in 3:
        sky_material.set_shader_parameter(["zenith","horizon","silver"][n],Color(shades[n]))
    sky_material.set_shader_parameter("sun",sunlight)
    sky_material.set_shader_parameter("crystal",1. if dark else .0)
    sky_material.set_shader_parameter("polar",polar)
    sky_material.set_shader_parameter("face",cutout)
    sky_material.set_shader_parameter("storm",1. if storm or inside else .0)
    sky_material.set_shader_parameter("size",.116 if shift else (.112 if dark else .103))
    clouds.install(district*7+3+shift,detail,storm)
    for n in 3:
        clouds.wool.set_shader_parameter(["horizon","silver","shade"][n],Color(shades[n+1]))
    clouds.wool.set_shader_parameter("sun",sunlight)
    _mount(.0)
    add_child(clouds)
    soil.shader=GRASS
    for n in 4: soil.set_shader_parameter(["low","high","stone","verge"][n],Color(field[n]))
    soil.set_shader_parameter("paved",[0.,0.,0.,0.,0.,3.3,0.][zone])
    for map in ["stuffs_shade","stuffs_normal"]:
        soil.set_shader_parameter(map,Handmade.MIXED.get_shader_parameter(map))
    stream.shader=WATER
    stream.set_shader_parameter("cloth",Handmade.shade("weave"))
    if zone==2:
        stream.set_shader_parameter("deep",Color("176984"))
        stream.set_shader_parameter("shallows",Color("6acaba"))
    if snow or dark:
        stream.set_shader_parameter("deep",Color("2f4f78"))
        stream.set_shader_parameter("shallows",Color("7aa6bd"))
    if zone==4:
        stream.set_shader_parameter("deep",Color("3a6a6c"))
        stream.set_shader_parameter("shallows",Color("93c0a8"))
    # A job or garage can be replaced before the viewport draws it. Creating
    # a GLES sky for that world would leave its pending radiance maps unused.
    if DisplayServer.get_name()!="headless":
        RenderingServer.frame_pre_draw.connect(_attach_sky,CONNECT_ONE_SHOT)
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("bdcafd") if dark else (Color("ffe4de") if inside else (Color("cbcbff") if sunset else Color("bcdfff")))
    if shift>0:env.ambient_light_color=Color("b5d1ff")
    if shift<0:env.ambient_light_color=Color("c3beff")
    env.ambient_light_energy=.455 if dark else (.63 if inside else (.56 if storm else .395))
    env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
    env.tonemap_exposure=1.02 if dark else .868
    env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
    env.fog_enabled=true
    env.fog_light_color=Color(shades[4])
    env.fog_density=(.009 if dark else .013) if storm else (.0056 if dark else .00243)
    if inside: env.fog_density=.003
    elif shift:env.fog_density=.00326
    env.fog_sky_affect=.015
    env.fog_aerial_perspective=.041
    env.fog_sun_scatter=.08
    env.fog_light_energy=.91
    env.adjustment_enabled=true
    env.adjustment_contrast=1.035 if inside or dark else 1.07
    env.adjustment_saturation=1.065
    skybox.environment=env
    add_child(skybox)
    add_child(sun)
    sun.light_color=Color("94b9ff") if dark else (Color("ffd2a0") if sunset else Color("ffe9c8"))
    if shift>0:sun.light_color=Color("ffd6b8")
    if shift<0:sun.light_color=Color("ffc38b")
    if polar:sun.light_color=Color("9cfff0")
    sun.light_energy=.296 if dark else (.155 if storm else (.341 if inside else .535))
    sun.light_specular=.62
    sun.shadow_bias=.023
    sun.shadow_normal_bias=.489
    sun.directional_shadow_blend_splits=true
    sun.position=sunlight*50.
    sun.basis=Basis.looking_at(-sunlight)
    add_child(fill)
    # Keep the blue sky and distant ridges dark. A warmer bounce separates
    # the freight and the near side of the road from the moonlit trees.
    fill.light_energy=.112 if dark else (.168 if inside else .091)
    fill.light_color=Color("efc0d5") if dark else (Color("d9e9ff") if sunset else Color("fff3dc"))
    fill.light_specular=.32
    fill.basis=Basis.looking_at(Vector3(sunlight.x,-.51,sunlight.z).normalized())
    sunlight_energy=sun.light_energy
    ambient_energy=env.ambient_light_energy
    configure(quality)

func _attach_sky() -> void:
    env.sky=Sky.new()
    env.sky.sky_material=sky_material
    env.sky.radiance_size=Sky.RADIANCE_SIZE_32
    env.sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
    env.background_mode=Environment.BG_SKY

func configure(mode:int) -> void:
    quality=mode
    # GLES lights with a shadow map are drawn in a separate pass. Keep the
    # unshadowed path close to that value without raising the sky or the HUD.
    var direct:=mode==0 and not garage
    sun.light_energy=sunlight_energy*(1.82 if direct else 1.)
    env.ambient_light_energy=ambient_energy*(1.36 if direct else 1.)
    sun.shadow_enabled=mode>0
    sun.directional_shadow_max_distance=20. if garage else (48. if mode>1 else 31.)
    sun.directional_shadow_split_1=.39 if garage else .312
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if mode>1 else DirectionalLight3D.SHADOW_ORTHOGONAL

# Advance the sun along a shallow arc on the backcloth. A driver who
# stops to take a photograph can't miss the sunset.
func _mount(progress:float)->void:
    var direction:Vector3=LAMPS[zone]
    if shift:
        var position_on_arc:=float(shift)*(progress-.5)
        direction.y+=position_on_arc*.079
        direction.x+=.128*position_on_arc*signf(direction.x)
    sky_material.set_shader_parameter("lamp",direction.normalized())
    clouds.wool.set_shader_parameter("lamp",direction)

func tick(seconds:float,progress:=.0) -> void:
    if absf(seconds-weather_clock)>.166:
        weather_clock=seconds
        sky_material.set_shader_parameter("hours",seconds)
        if shift:_mount(clampf(progress,.0,1.))
    clouds.wool.set_shader_parameter("hours",seconds)
    soil.set_shader_parameter("hours",seconds)
    stream.set_shader_parameter("seconds",seconds)
    if spill:spill.set_shader_parameter("seconds",seconds)

# Sample the triangles the stream shader actually draws. Interpolating the
# displaced rows matters on the lake where one quad can span forty metres.
static func stream_level(surface:MeshInstance3D,p:Vector3,seconds:float)->Vector2:
    var mesh:=surface.mesh as PlaneMesh
    var half:=mesh.size.y*.5
    var step:=mesh.size.y/(mesh.subdivide_depth+1)
    var z:=surface.basis.z.dot(p-surface.position)
    var start:=floorf((z+half)/step)*step-half
    var a:=sin(start*1.3+seconds*1.4)*.03
    var b:=sin((start+step)*1.3+seconds*1.4)*.03
    return Vector2(lerpf(a,b,(z-start)/step),(b-a)/step)
