shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform float power = 0.0;

// A thin, lit layer of vapour over the exhaust. Draw it after the woolly
// puffs so that steam directly under the bells catches the orange light.
void vertex() {
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
        INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
        INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
        INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
    MODELVIEW_MATRIX[3].z += 1.2;
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float centre = max(0.0, 1.0 - length(p));
    float wash = centre * centre;
    ALBEDO = mix(vec3(1.0, 0.16, 0.015), vec3(1.0, 0.60, 0.13), wash);
    ALPHA = power * wash;
}
