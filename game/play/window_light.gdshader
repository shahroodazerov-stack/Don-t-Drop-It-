// Lit rooms at night. One sheet of glass per building, seen at any distance.
shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 inside;
varying flat float home;
void vertex() {
    vec3 here = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    inside = VERTEX-NORMAL*.7;
    home = floor(MODEL_MATRIX[3].x*3.+MODEL_MATRIX[3].z*7.);
    VERTEX += NORMAL*(.03+.0011*distance(here,CAMERA_POSITION_WORLD));
}
void fragment() {
    vec3 room = floor(inside/vec3(2.3,2.9,2.3)+.37);
    float who = fract(sin(dot(room,vec3(12.98,78.23,37.71))+mod(home,97.))*437.585);
    vec3 warm = mix(vec3(1.,.47,.13),vec3(1.,.72,.34),fract(who*7.));
    float tall = fract(inside.y/2.9+.37);
    ALBEDO = who<.34 ? vec3(.04,.05,.13) : warm*(.66+.3*fract(who*13.)+.22*tall);
}
