shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float strength : hint_range(0.,1.) = 0.63;
uniform vec3 ink : source_color = vec3(0.176, 0.093, 0.069);

void fragment() {
    vec2 offset = abs(UV * 2.0 - 1.0);
    float radius = length(offset * offset);
    float falloff = 1.0 - smoothstep(0.018, 0.95, radius);
    ALBEDO = ink;
    ALPHA = strength * falloff * falloff * COLOR.a;
}
