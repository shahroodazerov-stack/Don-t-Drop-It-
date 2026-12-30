shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://inspection/stuff.gdshaderinc"
varying mat3 to_view;
// Repaint the enamel, leaving mud, chips and the original shaded edges.
uniform vec4 paint : source_color = vec4(.73,.2,.26,1.);
uniform vec4 original : source_color = vec4(.3,.5,.7,1.);
uniform bool preserve_trim = false;
uniform sampler2D coachwork : source_color, hint_default_white, filter_linear_mipmap;

float peak(vec3 c) { return max(.01, max(max(c.r,c.g),c.b)); }

void vertex() {
    stuff_at=VERTEX*stuff_scale;
    stuff_blend=stuff_weights(NORMAL);
    to_view=mat3(MODELVIEW_MATRIX);
}

void fragment() {
    vec3 col = COLOR.rgb;
    if (!preserve_trim) {
        col *= texture(coachwork, UV).rgb;
    }
    float value = peak(col);
    float original_value=peak(original.rgb);
    vec3 tint = original.rgb / original_value;
    vec3 hue = col / value;
    float delta = distance(tint,hue);
    float weight = 1.-smoothstep(.135,.36,delta);
    if (preserve_trim) {
        weight *= smoothstep(.085,.19,value);
    } else {
        weight *= smoothstep(.26,.58,value/original_value);
    }
    float lightness = .18+.825*value/max(original_value,.2);
    ALBEDO = mix(col, paint.rgb*min(lightness,1.26), weight)*stuff_tint();
    NORMAL=normalize(NORMAL+to_view*stuff_push()/max(length(to_view[1]),.0001));
    ROUGHNESS = mix(.8,.5,weight);
    SPECULAR = .45;
}
