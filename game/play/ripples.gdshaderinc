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
    float u=x*(.30+.05*noise(vec2(row,2.)))+way*seconds*speed*.16+noise(vec2(row,9.))*7.;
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
    float id=noise(vec2(shown,4.));
    vec3 col=mix(deep,shallows,.18+.64*id)*texture(cloth,here.xz*.42).rgb*1.12;
    col*=mix(.66,1.,smoothstep(0.,.20,under));
    float far=smoothstep(18.,70.,-VERTEX.z);
    float twist=.75+.25*sin((p.x*26.)+edge*30.);
    float yarn=(1.-smoothstep(.055,.085,abs(edge-.10)))*(1.-far*.7);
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
