shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx,diffuse_burley;

uniform float seconds;
uniform vec3 pool:source_color=vec3(.25,.55,.61);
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
        VERTEX.z+=.034*sin(UV.y*8.-seconds*5.+UV.x*6.1);
    } else {
        VERTEX.y+=.041*sin(seconds*4.+UV.x*6.);
    }
}
// A curtain of satin ribbons let down over a board, with threads running through.
void fragment() {
    float t=seconds;
    float u=UV.x*3.1;
    float strip=floor(u), f=fract(u);
    float id=random(vec2(strip,3.));
    float slack=sin(UV.y*2.4-t*(2.2+id)+id*9.);
    float bend=1.-pow(abs(f*2.-1.),2.5);
    float foam=.16+.52*id+.16*slack;
    float thread=smoothstep(.80,.92,wash(vec2(UV.x*17.,UV.y*.7-t*(1.6+id))));
    foam+=.35*thread+.5*pow(1.-COLOR.g,6.);
    if(COLOR.r>.5) {
        // Teased wool where the ribbons land.
        float tuft=wash(vec2(UV.x*3.2,UV.y*3.2-t*.9))*.6+wash(UV*11.)*.4;
        foam=.35+.9*smoothstep(.30,.62,tuft)-.5*smoothstep(.72,.97,COLOR.g);
        bend=1.;
    }
    ALBEDO=mix(pool,froth,clamp(foam,.0,1.))*mix(.62,1.,bend);
    EMISSION=ALBEDO*.22;
    ROUGHNESS=.45;
    SPECULAR=.3;
}
