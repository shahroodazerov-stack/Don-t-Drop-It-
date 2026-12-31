// One material for every plain painted surface in the library, so a model draws
// in one piece. bake.gd writes the finish and the grain of each vertex to UV2.
// The rows follow Handmade.FINISH and the layers follow stuffs.py. x is the
// layer, y the repeats per metre. The rest is normal strength, roughness, metal.
const vec2 STUFF[21] = {
    vec2(0.0,0.62),
    vec2(0.0,0.62),
    vec2(7.0,0.55),
    vec2(1.0,0.9),
    vec2(1.0,1.4),
    vec2(0.0,0.9),
    vec2(6.0,0.8),
    vec2(7.0,0.7),
    vec2(5.0,1.1),
    vec2(2.0,0.9),
    vec2(2.0,0.55),
    vec2(3.0,1.1),
    vec2(2.0,0.6),
    vec2(2.0,0.45),
    vec2(5.0,0.42),
    vec2(6.0,0.35),
    vec2(3.0,0.55),
    vec2(2.0,0.6),
    vec2(4.0,0.42),
    vec2(6.0,0.6),
    vec2(5.0,0.8)
};
const vec3 FINISH[21] = {
    vec3(0.85,0.8,0.0),
    vec3(0.7,0.42,0.0),
    vec3(1.0,0.5,0.0),
    vec3(0.75,0.52,0.22),
    vec3(1.0,0.3,0.55),
    vec3(1.0,0.88,0.0),
    vec3(0.6,0.82,0.0),
    vec3(1.1,0.86,0.0),
    vec3(1.0,0.95,0.0),
    vec3(1.3,1.0,0.0),
    vec3(1.4,1.0,0.0),
    vec3(1.0,1.0,0.0),
    vec3(1.2,1.0,0.0),
    vec3(1.2,1.0,0.0),
    vec3(0.9,1.0,0.0),
    vec3(1.1,0.95,0.0),
    vec3(1.2,1.0,0.0),
    vec3(1.3,1.0,0.0),
    vec3(1.2,1.0,0.0),
    vec3(1.0,0.9,0.0),
    vec3(1.0,1.0,0.0)
};
uniform sampler2DArray stuffs_shade : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2DArray stuffs_normal : hint_normal, repeat_enable, filter_linear_mipmap;
