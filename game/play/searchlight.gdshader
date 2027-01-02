// Two carbon arcs on the forecourt. Billowing dust only catches
// light inside the cones, fading out over the rooftops.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float burn = 0.0;
varying float height;

void vertex() {
    height = VERTEX.y;
}

void fragment() {
    float soft = pow(clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 1.47);
    float fade = 1.0 - smoothstep(4.0, 27.9, height);
    ALBEDO = vec3(.986, .808, .576);
    ALPHA = burn * soft * fade * (.138 + .171 * exp(-height * .376));
}
