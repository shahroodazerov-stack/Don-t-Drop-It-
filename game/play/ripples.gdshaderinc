// Stage water: rows of cut cloth waves pulled past each other on strings, with
// a line of yarn sewn along every crest.
uniform vec3 deep : source_color = vec3(.17,.42,.50);
uniform vec3 shallows : source_color = vec3(.42,.70,.70);
uniform vec3 foam : source_color = vec3(.95,.93,.86);
uniform sampler2D cloth : source_color, repeat_enable, filter_linear_mipmap_anisotropic, hint_default_white;
uniform float seconds;
uniform float speed = 1.;
varying vec3 here;
#ifdef PORTRAIT
uniform vec3 swimmer;
varying vec3 position_in_world;
#endif
float noise(vec2 p){
    vec3 h=fract(vec3(p.xyx)*vec3(.1031,.11369,.11787));
    h+=dot(h,h.yzx+13.76);
    return fract((h.x+h.y)*h.z);
}
float crest(float x,float row){
    float way=mod(row,2.)*2.-1.;
    float u=x*(.24+.13*noise(vec2(row,2.)))+way*seconds*speed*.16+noise(vec2(row,9.))*7.;
    u+=.15*sin(x*.7+row*4.1+seconds*.31);
    // Rounded humps meeting in a point, the way a scalloped edge is cut.
    return .44*abs(sin(u*3.14159))-.22;
}
void vertex() {
    here=VERTEX;
#ifdef PORTRAIT
    position_in_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
#endif
    VERTEX.y+=.03*sin(VERTEX.z*1.3+seconds*1.4);
}
void fragment(){
    vec2 p=here.xz*vec2(1.,.62);
    float row=floor(p.y);
    float v=p.y-row;
    float mine=crest(p.x,row)+.72, prev=crest(p.x,row-1.)-.28;
    // Past its own crest a strip shows the next one behind it.
    float shown=row+step(mine,v)-step(v,prev);
    float edge=v>mine ? 9. : (v<prev ? prev-v : mine-v);
    float under=v>mine ? v-mine : (v<prev ? 9. : v-prev);
    // At the far shore a whole scallop can disappear between pixels.
    // Melt the folds into a broad band of reflected skylight before then.
    float footprint=fwidth(p.y);
    float folds=(1.-smoothstep(.16,.55,footprint))*(1.-smoothstep(45.,130.,-VERTEX.z));
    float near=(1.-smoothstep(14.,62.,-VERTEX.z))*(1.-smoothstep(.06,.26,footprint));
    float id=noise(vec2(shown,4.));
    float swell=sin(p.x*.14+p.y*.19+sin(p.y*.31+seconds*.41)+seconds*.16);
    float body=1.-smoothstep(44.,157.,-VERTEX.z);
    float dye=.49+.16*swell*body+.4*(id-.5)*folds;
    vec3 cloth_tint=mix(vec3(1.),texture(cloth,here.xz*.42).rgb*1.16,near);
    vec3 col=mix(deep,shallows,dye)*cloth_tint;
    col*=1.-.27*(1.-smoothstep(0.,.22,under))*folds;
    float twist=.84+.16*sin((p.x*26.)+edge*30.);
    float thread=1.-smoothstep(.041,.087,abs(edge-.09));
    float light=.5+.5*sin(p.x*1.4+id*12.+seconds*.69);
    float yarn=thread*near*(.21+.62*light);
    ALBEDO=mix(col,foam*twist,yarn);
    ROUGHNESS=.8;
    SPECULAR=.12;
#ifdef PORTRAIT
    // A clear patch follows only the suspended photo subject. The rest
    // of the water stays dense, even when the camera is pulled back.
    float pool = 1.0-smoothstep(2.2,5.81,distance(position_in_world,swimmer));
    ALBEDO=mix(ALBEDO,mix(deep,shallows,.84),.42*pool);
    ALPHA=mix(1.0,.345+.24*yarn,pool);
    SPECULAR=.12-.08*pool;
#endif
}
