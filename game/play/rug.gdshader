// A felt mat under a roadside scene, blanket-stitched round the edge.
shader_type spatial;
render_mode diffuse_burley,specular_disabled;
uniform vec3 dye:source_color=vec3(.7,.5,.4);
uniform vec3 thread:source_color=vec3(.95,.90,.78);
uniform vec2 extent=vec2(4.,6.);
uniform sampler2D felt:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
#include "res://play/ground_shade.gdshaderinc"
varying vec2 point;
varying vec3 p;
varying float up;
void vertex(){
    point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    p=VERTEX;
    up=NORMAL.y;
}
void fragment(){
    vec2 rim=extent-abs(p.xz);
    float edge=min(rim.x,rim.y);
    float along=rim.x<rim.y?p.z:p.x;
    // Hem the edge with short running stitches. Avoid marking off the edge
    // of the road a second time, especially beside a painted loading bay.
    float hem=edge+.017*sin(3.21*along);
    float grain=.035*cos(dot(p.xz,vec2(2.,3.2)));
    vec3 col=dye*(.82+grain+.215*smoothstep(.065,.264,hem));
    float dash=1.-smoothstep(.284,.39,abs(fract(along*2.013+.419)-.5));
    float line=dash*(1.-smoothstep(.027,.046,abs(hem-.145)));
    vec3 cloth=texture(felt,p.xz*.31).rgb;
    ALBEDO=mix(col*cloth*1.12,thread,line*.565)*(.62+.38*up)*ground_shade(point);
    ROUGHNESS=1.;
}
