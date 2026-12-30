// Triplanar stuff in model space, for shaders that cannot be a StandardMaterial3D.
uniform sampler2D stuff_shade : source_color, repeat_enable, filter_linear_mipmap, hint_default_white;
uniform sampler2D stuff_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float stuff_scale = .6;
uniform float stuff_relief = 1.;
varying vec3 stuff_at;
varying vec3 stuff_blend;

vec3 stuff_weights(vec3 normal) {
    vec3 w=pow(abs(normal),vec3(4.));
    return w/max(dot(w,vec3(1.)),.0001);
}
// Colour multiplier.
vec3 stuff_tint() {
    return texture(stuff_shade,stuff_at.zy).rgb*stuff_blend.x+texture(stuff_shade,stuff_at.xz).rgb*stuff_blend.y
        +texture(stuff_shade,stuff_at.xy*vec2(1.,-1.)).rgb*stuff_blend.z;
}
// The bump as a push in model space. Add it to the model normal and renormalise.
vec3 stuff_push() {
    vec2 x=texture(stuff_normal,stuff_at.zy).xy*2.-1.;
    vec2 y=texture(stuff_normal,stuff_at.xz).xy*2.-1.;
    vec2 z=texture(stuff_normal,stuff_at.xy*vec2(1.,-1.)).xy*2.-1.;
    return (vec3(0.,-x.y,x.x)*stuff_blend.x+vec3(y.x,0.,-y.y)*stuff_blend.y+vec3(z.x,z.y,0.)*stuff_blend.z)*stuff_relief;
}
