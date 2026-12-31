// Triplanar stuff in model space, for shaders that cannot be a StandardMaterial3D.
#ifdef MIXED
#include "handmade.gdshaderinc"
varying flat vec4 made; // layer, normal strength, roughness, metal
#define SHADE(at) texture(stuffs_shade,vec3(at,made.x))
#define RELIEF(at) texture(stuffs_normal,vec3(at,made.x))
#else
#define SHADE(at) texture(stuff_shade,at)
#define RELIEF(at) texture(stuff_normal,at)
uniform sampler2D stuff_shade : source_color, repeat_enable, filter_linear_mipmap, hint_default_white;
uniform sampler2D stuff_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float stuff_scale = .6;
uniform float stuff_relief = 1.;
#endif
varying vec3 stuff_at;
varying vec3 stuff_blend;

vec3 stuff_weights(vec3 normal) {
    vec3 w=pow(abs(normal),vec3(4.));
    return w/max(dot(w,vec3(1.)),.0001);
}
// Colour multiplier.
vec3 stuff_tint() {
    return SHADE(stuff_at.zy).rgb*stuff_blend.x+SHADE(stuff_at.xz).rgb*stuff_blend.y
        +SHADE(stuff_at.xy*vec2(1.,-1.)).rgb*stuff_blend.z;
}
// The bump as a push in model space. Add it to the model normal and renormalise.
vec3 stuff_push() {
    vec2 x=RELIEF(stuff_at.zy).xy*2.-1.;
    vec2 y=RELIEF(stuff_at.xz).xy*2.-1.;
    vec2 z=RELIEF(stuff_at.xy*vec2(1.,-1.)).xy*2.-1.;
    return (vec3(0.,-x.y,x.x)*stuff_blend.x+vec3(y.x,0.,-y.y)*stuff_blend.y+vec3(z.x,z.y,0.)*stuff_blend.z)
#ifdef MIXED
        *made.y;
#else
        *stuff_relief;
#endif
}
