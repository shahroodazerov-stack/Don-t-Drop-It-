// Lithographed backdrop behind the three moving layers of card and wool.
// The lamp is mounted on the backcloth. Sunlight on the toys comes from above.
shader_type sky;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 silver : source_color;
uniform vec3 sun;
uniform float crystal = 0.;
uniform float hours = 0.;
uniform vec3 lamp;
uniform float size = .098;
uniform float storm = 0.;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(.1031,.1030,.0973));
    q += dot(q, q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}

float puff(vec2 p) {
    vec2 a = floor(p), v = fract(p);
    v = v*v*(3.0-2.0*v);
    return mix(mix(hash(a),hash(a+vec2(1.,0.)),v.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),v.x),v.y);
}

void sky() {
    vec3 d = EYEDIR;
    vec2 sphere = vec2(atan(d.z,d.x)/TAU,asin(clamp(d.y,-1.,1.)));
    float height = max(d.y,0.);
    float a = pow(clamp((height-.04)*2.95,0.,1.),.67);
    vec3 base = mix(horizon,zenith,a);
    float ink = puff(vec2(sphere.x*73.+d.y*4.,d.y*79.));
    base *= .972+.052*ink;
    float arc = max(0.,dot(lamp,d));
    if (crystal>.1) {
        vec2 g = sphere*vec2(277.,44.);
        vec2 id = floor(g);
        vec2 p = abs(fract(g)-.3-.4*vec2(hash(id+1.),hash(id+2.)));
        float dash = min(p.x*3.+p.y,p.y*3.+p.x);
        float star = 1.-smoothstep(.065,.165,dash);
        float pulse = .74+.26*sin(hours*1.7+id.x*43.);
        base += vec3(1.,.89,.68)*star*step(.732,hash(id))*pulse*smoothstep(.065,.2,d.y);
    }
    if (arc>.79 && storm<1.) {
        vec3 right = normalize(cross(lamp,vec3(0.,1.,0.)));
        vec2 p = vec2(dot(d,right),dot(d,cross(right,lamp)))/size;
        float r = length(p);
        float angle = atan(p.y,p.x);
        float halo = 1.-smoothstep(0.,4.1,r);
        float beam = smoothstep(.16,.78,cos(24.*angle));
        float curl = abs(r-1.055);
        float glint = 1.-smoothstep(.003,.021,curl);
        vec3 glow = mix(vec3(1.,.76,.34),vec3(.49,.72,1.),crystal);
        base += glow*(halo*halo*(.19+.12*beam)+glint*.26)*(1.-storm);
        vec4 print_ink = texture(face,vec2(.5)+vec2(.5,-.5)*p);
        float clip = 1.-step(1.,max(abs(p.x),abs(p.y)));
        base = mix(base,print_ink.rgb*1.10,print_ink.a*clip*(1.-storm));
    }
    COLOR = base;
}
