shader_type spatial;
render_mode specular_disabled;
varying vec3 here;

float noise(vec2 v) {
    vec3 i=fract(vec3(v.xyx)*vec3(.1031,.0987,.1095));
    i+=dot(i,i.yzx+19.5);
    return fract((i.x+i.y)*i.z);
}
float wash(vec2 x) {
    vec2 i=floor(x);
    vec2 u=smoothstep(vec2(.0),vec2(1.),fract(x));
    return mix(mix(noise(i),noise(i+vec2(1,0)),u.x),mix(noise(i+vec2(0,1)),noise(i+vec2(1,1)),u.x),u.y);
}
void vertex(){here=VERTEX;}
void fragment() {
    vec2 p=vec2(here.x+.75*here.z,here.y-.17*here.z+here.x*.08);
    float grain=wash(p*vec2(4.8,8.16));
    float blot=wash(p*vec2(1.6,.76));
    float field=wash(p*.33);
    float seam=fract(p.y*.53+.22*blot+.04*grain+.31*field);
    vec3 col=COLOR.rgb*(.75+.22*field+.16*blot+.13*grain);
    float moss=smoothstep(.06,.16,COLOR.g-COLOR.r);
    col*=1.-.19*(1.-smoothstep(.0,.089,seam))*(1.-moss);
    col*=1.-.33*exp(-abs(here.y)*.62);
    ALBEDO=col;
    ROUGHNESS=.97;
}
