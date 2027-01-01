uniform sampler2D imprints : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec4 field_uv = vec4(0.);

vec3 ground_shade(vec2 point) {
    vec2 uv = (point-field_uv.xy)*field_uv.zw;
    return vec3(1.)-vec3(.52,.48,.39)*texture(imprints,uv).r;
}
