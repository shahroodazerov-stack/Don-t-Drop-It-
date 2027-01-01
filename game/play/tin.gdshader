// Brushed paint on cutouts. The last colour channel is a lamp mask.
// Use local coordinates so that the printed grain turns with the gear.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D paint : source_color,filter_linear_mipmap,repeat_enable;
varying vec3 paper;

void vertex() {
    paper = VERTEX*vec3(.43,.35,.39);
}

void fragment() {
    vec2 at = paper.xy+paper.z*vec2(.692,-.733);
    float brush = texture(paint,at).g;
    float rim = 1.-max(0.,dot(NORMAL,VIEW));
    vec3 color = COLOR.rgb*(.39+.67*brush);
    vec3 gilt = vec3(1.,.67,.21);
    ALBEDO = color;
    EMISSION = color*.092+rim*rim*rim*.105*gilt+(1.-COLOR.a)*(color+gilt*.48);
    ROUGHNESS = .76;
    SPECULAR = .27;
}
