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
    // A second, paler sheet is laid on top and leaves a border.
    float top=smoothstep(.62,.66,edge);
    vec3 col=mix(dye*.72,dye*(.94+.12*step(.5,fract((p.x+p.z)*.16))),top);
    col*=.86+.14*smoothstep(.66,.95,edge)+.14*(1.-top);
    float bite=(1.-smoothstep(.045,.075,abs(fract(along*1.4)-.5)/1.4))*step(.44,edge)*(1.-step(.92,edge));
    float line=1.-smoothstep(.035,.06,abs(edge-.92));
    vec3 cloth=texture(felt,p.xz*.31).rgb;
    ALBEDO=mix(col*cloth*1.12,thread,max(bite,line)*.9)*(.62+.38*up)*ground_shade(point);
    ROUGHNESS=1.;
}
