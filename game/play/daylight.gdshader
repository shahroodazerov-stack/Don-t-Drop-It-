// The air behind everything: a deep gradient, the sun or a round moon, and stars.
// The clouds are models. See clouds.gdshader.
shader_type sky;

uniform vec3 zenith : source_color = vec3(.11,.42,.99);
uniform vec3 horizon : source_color = vec3(.85,.95,1.);
uniform vec3 silver : source_color = vec3(1.);
uniform vec3 sun = vec3(-.52,.49,.7);
uniform float crystal = 0.;
uniform float hours = 0.;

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
    float height = max(d.y,0.);
    float a = pow(min(1.,height*1.77),.65);
    vec3 base = mix(horizon,zenith,a);
    // Broad brush marks in the paint.
    base *= .985+.03*puff(vec2(atan(d.z,d.x)*5.+d.y*3.,d.y*46.));
    // The moon rides lower than its light, where the windscreen can see it.
    vec3 orb = crystal>.1 ? normalize(vec3(sun.x,.36,sun.z)) : sun;
    float arc = max(0.,dot(orb,d));
    base += silver*(pow(arc,18.)*.30+pow(arc,188.)*.55)*mix(1.,.45,crystal);
    vec2 sphere = vec2(atan(d.z,d.x)/TAU,asin(clamp(d.y,-1.,1.)));
    if (crystal>.1) {
        vec2 g = sphere*vec2(641.,102.);
        float pixel = 1.-smoothstep(.0,.164,length(fract(g)-.5));
        float star=step(.949,hash(floor(g)));
        base += crystal * pixel*star*(.91+.09*sin(hours*2.+g.x))*smoothstep(0.,.15,d.y);
    }
    // The sun is a soft ball. The moon is a felt one, lit from the side, with pressed craters.
    float wide = mix(.052,.088,step(.1,crystal));
    if (arc>.99) {
        vec3 right = normalize(cross(vec3(0.,1.,0.),orb)), top = cross(orb,right);
        vec2 p = vec2(dot(d,right),dot(d,top))/wide;
        float r = dot(p,p);
        float disc = 1.-smoothstep(.94,1.,r);
        vec3 n = vec3(p,sqrt(max(0.,1.-r)));
        if (crystal>.1) {
            float dent = 1.;
            for (int i=0;i<6;i++) {
                vec2 c = vec2(hash(vec2(float(i),3.)),hash(vec2(float(i),9.)))*1.5-.75;
                float size = .13+.17*hash(vec2(float(i),5.));
                float e = length((p-c)/vec2(1.,.94))/size;
                dent *= mix(.80,1.,smoothstep(.72,1.,e));
                dent += .10*(1.-smoothstep(.0,.16,abs(e-1.06)))*step(0.,dot(p-c,vec2(.6,-.5)));
            }
            float lit = smoothstep(-.25,.75,dot(n,normalize(vec3(-.55,.45,.70))));
            base = mix(base,mix(vec3(.36,.36,.66),vec3(1.05,1.,.88),lit)*dent*(.97+.05*puff(p*24.)),disc);
        } else {
            base = mix(base,silver*(1.02+.10*n.z),disc);
        }
    }
    COLOR = base;
}
