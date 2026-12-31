// The same picture as the StandardMaterial3D that Handmade.dress makes.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "handmade.gdshaderinc"
varying flat vec4 made; // layer, normal strength, roughness, metal
varying vec3 at;
varying vec3 blend;

void vertex() {
    int row = int(UV2.x+.5);
    made = vec4(STUFF[row].x,FINISH[row]);
    at = VERTEX*STUFF[row].y*UV2.y*vec3(1.,-1.,1.);
    vec3 n = abs(NORMAL);
    blend = n/dot(n,vec3(1.));
    TANGENT = normalize(vec3(n.y+n.z,0.,-n.x));
    BINORMAL = normalize(vec3(0.,n.x+n.z,-n.y));
}
void fragment() {
    vec3 x = vec3(at.zy*vec2(-1.,1.),made.x), y = vec3(at.xz,made.x), z = vec3(at.xy,made.x);
    ALBEDO = COLOR.rgb*(texture(stuffs_shade,z).rgb*blend.z+texture(stuffs_shade,y).rgb*blend.y+texture(stuffs_shade,x).rgb*blend.x);
    NORMAL_MAP = texture(stuffs_normal,z).rgb*blend.z+texture(stuffs_normal,y).rgb*blend.y+texture(stuffs_normal,x).rgb*blend.x;
    NORMAL_MAP_DEPTH = made.y;
    ROUGHNESS = made.z;
    METALLIC = made.w;
}
