// Folded petals and paper wings. The pressure wave travels with the
// bumper. Roots stay put. Taller tips spring back through the wake.
shader_type spatial;
render_mode diffuse_burley, cull_disabled, specular_disabled;
uniform vec3 bumper;
uniform vec3 track;
uniform float strength;
uniform float seconds;
uniform int kind;
varying vec3 dye;
varying float light;

void vertex(){
    vec3 origin=MODEL_MATRIX[3].xyz;
    float seed=INSTANCE_CUSTOM.a*31.41;
    vec3 delta=origin-bumper;
    float forward=dot(delta,track);
    float distance_to_road=length(delta-forward*track);
    vec3 away=(delta-forward*track)/max(1.,distance_to_road);
    float pressure=strength*(1.-smoothstep(4.1,10.9,distance_to_road));
    float seen=1.-smoothstep(48.,67.,length(origin-CAMERA_POSITION_WORLD));
    float wave=sin(seconds*2.18+origin.x*.79+origin.z*.33)+.32*sin(seconds*3.188+seed);
    vec3 drift=vec3(.0);
    vec3 pos=VERTEX;
    if(kind==0){
        float speed=.18*pressure*(1.-smoothstep(.1,7.7,abs(forward-1.)));
        float swing=.32+sin(seed);
        float tilt=clamp(VERTEX.y*1.5,.0,1.);
        float push=speed*tilt*(.72+.28*cos(forward*.85));
        float recover=.073*pressure*sin(-forward*.57)*(1.-smoothstep(.0,15.,abs(forward+2.)));
        drift=(away*(push+tilt*recover)+track*push)*tilt;
        pos.xz+=tilt*tilt*vec2(.063,.032)*(wave+.33*swing);
        pos.y-=tilt*push*.39;
    }else{
        // Wingbeats on a short climb, or a somersault for loose paper.
        float approach=1.-smoothstep(3.,19.,forward+sin(seed)*3.);
        float rising=pressure*approach*(1.-smoothstep(1.,22.,-forward));
        float wind=seconds*2.4+seed;
        float u=1.+.45*sin(seed*17.);
        drift=(track*(1.9+sin(seed))-away*(.84+cos(seed*.78)))*rising;
        drift.y+=rising*(1.43+.674*u);
        float a=seed+rising*3.;
        if(kind==1){
            a+=seconds*.88;
            float beat=.3+sin(seconds*21.+seed)*.94;
            pos.y+=abs(pos.x)*sin(beat);
            pos.x*=cos(beat);
            drift.xz+=vec2(sin(a)*.55,.37*cos(a*1.82));
            drift.y+=1.16+.21*wave+.23*cos(wind*1.15)+.13*sin(seed*13.);
        }else{
            float pitch=rising*(4.6+2.3*sin(wind)+.35*cos(seed));
            float roll=.05*wave+1.66*rising;
            pos.yz=mat2(vec2(cos(pitch),sin(pitch)),vec2(-sin(pitch),cos(pitch)))*pos.yz;
            pos.xy=mat2(vec2(cos(roll),sin(roll)),vec2(-sin(roll),cos(roll)))*pos.xy;
            drift.y+=.063;
        }
        pos.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*pos.xz;
    }
    vec3 local=pos*seen;
    VERTEX=(MODEL_MATRIX*vec4(local,1.)).xyz+drift;
    NORMAL=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    MODELVIEW_MATRIX=VIEW_MATRIX;
    MODELVIEW_NORMAL_MATRIX=mat3(VIEW_MATRIX);
    dye=COLOR.rgb;
    if(COLOR.a<.5)dye*=INSTANCE_CUSTOM.rgb;
    light=(COLOR.a<.5?.173:.061);
}
void fragment(){
    ALBEDO=dye;
    EMISSION=light*dye;
    ROUGHNESS=1.;
}
