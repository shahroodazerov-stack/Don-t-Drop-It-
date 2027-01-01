shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx,diffuse_burley;

uniform float seconds;
uniform vec3 pool:source_color=vec3(.12,.53,.69);
uniform vec3 froth:source_color=vec3(.96,.95,.90);

float random(vec2 p) {
    vec3 h=fract(vec3(p.xyx)*vec3(.1031,.11369,.11787));
    h+=dot(h,h.yzx+13.76);
    return fract((h.x+h.y)*h.z);
}
float wash(vec2 p) {
    vec2 a=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(random(a),random(a+vec2(1.,0.)),f.x),mix(random(a+vec2(0.,1.)),random(a+vec2(1.,1.)),f.x),f.y);
}

void vertex() {
    if (COLOR.r<.5) {
        VERTEX.z+=.04*sin(UV.y*39.-seconds*5.+UV.x*6.1);
    } else {
        VERTEX.y+=.053*sin(seconds*4.+UV.x*4.);
    }
}

// Position along a ribbon is quadratic in time. A mark that travels at
// constant speed in UV.y accelerates towards the pool in world space.
void fragment() {
    float foam;
    float light;
    if(COLOR.r<.5) {
        float v=COLOR.g;
        float spread=UV.x+.098*sin(UV.x*1.27+v*4.62-seconds*1.78);
        vec2 run=vec2(spread*3.42,v*6.4-seconds*3.86);
        float fold=wash(vec2(spread*1.3,v*3.-seconds*1.81));
        float streak=wash(run);
        float rim=1.-smoothstep(.01,.12,min(COLOR.b,1.-COLOR.b));
        foam=.07+.22*fold+.39*smoothstep(.53,.89,streak)+.2*rim;
        foam+=.63*(1.-smoothstep(.0,.18,v))+.46*smoothstep(.81,.99,v);
        light=.9+.083*fold+.07*sin(spread*11.+streak*2.);
    } else {
        // A hem of teased wool gathers around the foot of the falls.
        float tuft=wash(vec2(UV.x*2.8,UV.y*2.1-seconds*1.1));
        foam=.45+.89*smoothstep(.3,.64,tuft)+COLOR.b*.28-.46*smoothstep(.72,.97,COLOR.g);
        light=.92+.08*tuft;
    }
    ALBEDO=mix(pool,froth,clamp(foam,.0,1.))*light*.87;
    EMISSION=ALBEDO*.073;
    ROUGHNESS=.63;
    SPECULAR=.16;
}
