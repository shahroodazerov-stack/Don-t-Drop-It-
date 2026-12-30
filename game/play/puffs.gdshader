shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

varying flat vec4 dye;
varying flat float shape;

void vertex() {
    // Each plume is a camera-facing, independently rolling tile. Snow, rain
    // and ribbons keep their orientation so that they can be seen edge-on.
    shape = INSTANCE_CUSTOM.x;
    dye = COLOR;
    if (shape < 1.5) {
        MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
            INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
            INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
            INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
        float turn = INSTANCE_CUSTOM.y;
        VERTEX.xy = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * VERTEX.xy;
    }
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    float r = dot(p,p);
    float strength = dye.a;
    vec3 tint = dye.rgb;
    if (shape < 0.5) {
        float dust = r + .11 * sin(8.2*p.x + 3.0*p.y) * cos(6.*p.y - p.x);
        strength *= pow(max(0.,1.0 - smoothstep(.06,1.,dust)), 1.4);
        tint *= 1.085 - p.y*.28;
    } else if (shape < 1.5) {
        float star = pow(abs(p.x),.56)+pow(abs(p.y),.56);
        strength *= 1.-smoothstep(.76,1.,star);
        tint *= 1.11+max(0.,1.-star*1.5);
    } else if (shape < 2.5) {
        strength *= 1.-smoothstep(.65,1.,r);
        tint *= .93+.4*dot(normalize(vec3(p,.62)),vec3(-.4,-.8,.35));
    } else {
        tint *= .87+.45*abs(NORMAL.z);
    }
    ALBEDO=tint;
    // A scrap right at the lens would cover the whole picture.
    ALPHA=strength*smoothstep(.8,2.2,-VERTEX.z);
}
