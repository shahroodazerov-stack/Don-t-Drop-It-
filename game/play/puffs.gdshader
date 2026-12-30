shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

varying flat vec4 dye;
varying flat float shape;
varying flat float roll;
varying flat vec2 up;

void vertex() {
    // Each plume is a camera-facing, independently rolling tile. Snow, rain
    // and ribbons keep their orientation so that they can be seen edge-on.
    shape = INSTANCE_CUSTOM.x;
    roll = INSTANCE_CUSTOM.y;
    up = vec2(sin(roll),cos(roll));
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
        // A tuft of wool: five lobes, a lit side and curls.
        float a = atan(p.y,p.x);
        float lump = length(p) / (.8 + .11*sin(5.*a+roll) + .05*sin(9.*a));
        strength *= 1. - smoothstep(.78,1.,lump);
        float curl = sin(a*7. + lump*11.) * smoothstep(.1,.5,lump);
        tint *= 1.02 - .16*lump*lump + .05*curl - .16*dot(p,vec2(-up.x,up.y));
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
