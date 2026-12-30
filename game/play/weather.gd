## Light and aerial perspective shared by the seven districts.
extends Node3D

const SKY := preload("res://play/daylight.gdshader")
const GRASS := preload("res://play/pasture.gdshader")
const WATER := preload("res://play/stream.gdshader")
# Meadow shadow, grass tips, bare cliff, shoulders.
const Handmade := preload("res://inspection/handmade.gd")
const FIELDS := [
    ["618139","bfc153","817363","cda266"],
    ["416f43","b3b84e","887662","bb965d"],
    ["6c9b47","d2cc64","bfb598","e4c990"],
    ["a1bdd4","f8f6f2","798397","d4dfe6"],
    ["c77744","f6c877","a85d49","e6a45e"],
    ["679454","c3c872","9b7669","ae9d8b"],
    ["627d6c","c9b77e","946c60","ac866a"]
]
const SKIES := [
    ["1d72e9","b1e4ff","fffcea","a8c1f1","c0def4"],
    ["637acc","ffce9d","fff5be","d9979a","f1c6a9"],
    ["027cdd","b2edfd","fffdf1","a6bbf1","b6e6ee"],
    ["477ac6","def4ff","fffefa","b7d5e9","d1ebf5"],
    ["387fe9","ffd599","ffedc6","e5a59b","f4c89c"],
    ["5184df","ffe0be","fffbf4","d9b4ba","fad5b7"],
    ["21519f","ecafa5","ffdcad","aa84a2","efc4a4"]
]
const WET := ["597199","b1c6da","cfdfed","6e85a5","abbbd3"]
const DARK := ["111344","6a67ab","848cd9","352967","474884"]
const FROZEN := ["6881a1","c6dded","edf7fc","8faab4","d2e2ee"]
var sky_material := ShaderMaterial.new()
var soil := ShaderMaterial.new()
var stream := ShaderMaterial.new()
var sun := DirectionalLight3D.new()
var fill := DirectionalLight3D.new()
var env := Environment.new()
var skybox := WorldEnvironment.new()
var night := false
var wet := false
var zone := 0
var garage := false
var quality := 2
var weather_clock := 0.

func install(district:=0, dark:=false, storm:=false, detail:=2, inside:=false) -> void:
    zone=district
    night=dark
    wet=storm
    garage=inside
    quality=detail
    var snow := zone==3
    var sunset := zone in [1,5,6] and not dark and not storm
    var shades: Array = DARK if dark else ((FROZEN if snow else WET) if storm else SKIES[zone])
    var field: Array = FIELDS[zone]
    var sunlight := Vector3(-5.817,7.36,4.639).normalized()
    if sunset: sunlight = Vector3(6.5,5.4,3.89).normalized()
    if dark: sunlight = Vector3(-3.6,5.15,-7.837).normalized()
    if inside: sunlight = Vector3(-3.818,6.24,6.53).normalized()
    name = "Atmosphere"
    sky_material.shader=SKY
    for n in 4:
        sky_material.set_shader_parameter(["zenith","horizon","silver","shade"][n],Color(shades[n]))
    sky_material.set_shader_parameter("sun",sunlight)
    sky_material.set_shader_parameter("cloud_cover",.36 if dark else (.655 if storm else .493))
    sky_material.set_shader_parameter("crystal",1. if dark else .0)
    soil.shader=GRASS
    for n in 4: soil.set_shader_parameter(["low","high","stone","verge"][n],Color(field[n]))
    for stuff in ["felt","knit"]:
        soil.set_shader_parameter(stuff+"_shade",Handmade.shade(stuff))
        soil.set_shader_parameter(stuff+"_normal",Handmade.normal(stuff))
    stream.shader=WATER
    if snow or dark:
        stream.set_shader_parameter("deep",Color("144885"))
        stream.set_shader_parameter("shallows",Color("58afd2"))
    if zone==4:
        stream.set_shader_parameter("deep",Color("2c676f"))
        stream.set_shader_parameter("shallows",Color("9ce3c6"))
    # A job or garage can be replaced before the viewport draws it. Creating
    # a GLES sky for that world would leave its pending radiance maps unused.
    if DisplayServer.get_name()!="headless":
        RenderingServer.frame_pre_draw.connect(_attach_sky,CONNECT_ONE_SHOT)
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("bdcafd") if dark else (Color("ffe4de") if sunset or inside else Color("e4eeff"))
    env.ambient_light_energy=.455 if dark else (.63 if storm or inside else .52)
    env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
    env.tonemap_exposure=1.02 if dark else .868
    env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
    env.fog_enabled=true
    env.fog_light_color=Color(shades[4])
    env.fog_density=(.009 if dark else .013) if storm else (.0082 if dark else .0055)
    if inside: env.fog_density=.003
    env.fog_sky_affect=.015
    env.fog_aerial_perspective=.041
    env.fog_sun_scatter=.08
    env.fog_light_energy=.91
    env.adjustment_enabled=true
    env.adjustment_contrast=1.035
    env.adjustment_saturation=1.065
    skybox.environment=env
    add_child(skybox)
    add_child(sun)
    sun.light_color=Color("94b9ff") if dark else (Color("ffd2a0") if sunset else Color("ffe9c8"))
    sun.light_energy=.232 if dark else (.155 if storm else (.341 if inside else .27))
    sun.light_specular=.62
    sun.shadow_bias=.023
    sun.shadow_normal_bias=.489
    sun.directional_shadow_blend_splits=true
    sun.position=sunlight*50.
    sun.basis=Basis.looking_at(-sunlight)
    add_child(fill)
    fill.light_energy=.054 if dark else (.168 if inside else .091)
    fill.light_color=Color("efc0d5") if dark else (Color("d9e9ff") if sunset else Color("fff3dc"))
    fill.light_specular=.32
    fill.basis=Basis.looking_at(Vector3(sunlight.x,-.51,sunlight.z).normalized())
    configure(quality)

func _attach_sky() -> void:
    env.sky=Sky.new()
    env.sky.sky_material=sky_material
    env.sky.radiance_size=Sky.RADIANCE_SIZE_32
    env.sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
    env.background_mode=Environment.BG_SKY

func configure(mode:int) -> void:
    quality=mode
    sun.shadow_enabled=mode>0
    sun.directional_shadow_max_distance=20. if garage else (48. if mode>1 else 31.)
    sun.directional_shadow_split_1=.39 if garage else .312
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if mode>1 else DirectionalLight3D.SHADOW_ORTHOGONAL

func tick(seconds:float) -> void:
    if absf(seconds-weather_clock)>.166:
        weather_clock=seconds
        sky_material.set_shader_parameter("hours",seconds)
    stream.set_shader_parameter("seconds",seconds)
