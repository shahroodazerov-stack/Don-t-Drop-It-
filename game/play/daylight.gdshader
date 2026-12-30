// A painted backcloth with felt clouds hung in front of it on threads. They sit
// in angular space, so they stay on the horizon as the truck turns.
shader_type sky;

uniform vec3 zenith : source_color = vec3(.11,.42,.99);
uniform vec3 horizon : source_color = vec3(.85,.95,1.);
uniform vec3 silver : source_color = vec3(1.);
uniform vec3 shade : source_color = vec3(.65,.79,.98);
uniform vec3 sun = vec3(-.52,.49,.7);
uniform float cloud_cover = .5;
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

float cap(vec2 p, float radius) {
    return radius*radius - dot(p,p);
}

float union_caps(float a, float b) {
    float pinch = max(.0015 - abs(a-b), 0.);
    return max(a,b) + 166.67*pinch*pinch;
}

float billow(vec2 p, float seed) {
    float body = cap((p-vec2(-.015,.013))*vec2(.76,1.19), .143);
    float top = cap(p-vec2(-.053,.102+seed*.042),.123);
    float left = cap(p-vec2(-.195,.007),.102);
    float right = cap(p-vec2(.156,.043+seed*.04),.115);
    float tip = cap(p-vec2(.279,-.017),.077);
    float crest = cap(p-vec2(.074,.126),.091+seed*.014);
    float edge = cap(p-vec2(-.302,-.036),.056+seed*.013);
    float front = cap(p-vec2(.091,-.009),.124);
    return union_caps(union_caps(union_caps(body,front),union_caps(top,crest)),
                      union_caps(union_caps(left,edge),union_caps(right,tip)));
}

vec3 clouds(vec3 bg, vec2 sky_uv, float count, float level, float lift, float shift, float diffuse) {
    float longitude = sky_uv.x*count + shift;
    vec2 seed = vec2(mod(floor(longitude),count),count);
    float a = hash(seed);
    float b = hash(seed+7.2);
    float storm = smoothstep(.49,.655,cloud_cover);
    float extent = (.58+.36*a) * (.93+.22*storm);
    vec2 p = vec2(fract(longitude)-.5+.112*(b-.5),
        (sky_uv.y - level - lift*(b-.5)) * count/TAU);
    p /= extent;
    float hung = (1.-smoothstep(.0010,.0026,abs(p.x-.02)))*step(.12,p.y)*smoothstep(.24,.47,cloud_cover);
    bg = mix(bg,silver,hung*.42);
    if (abs(p.x) > .42 || p.y < -.18 || p.y > .35) {
        return bg;
    }
    p.x *= mix(-1.,1.,step(.49,a));
    p.y *= 1.0-.16*storm;
    vec2 q = vec2(p.x+.012,p.y-.018);
    float shell = billow(p, b);
    float behind = billow(q, b);
    float fuzz = puff(p*70.+seed)*.5+puff(p*31.-seed)*.5;
    float opacity = smoothstep(-.0012,.0006,shell+(fuzz-.5)*.0011);
    float cast = smoothstep(-.001,.004,behind)*(1.-opacity);
    vec3 body = mix(shade,silver,smoothstep(-.10,.10,p.y+.03*(fuzz-.5)));
    body *= .955+.07*fuzz;
    // A running stitch just inside the edge.
    float rim = 1.-smoothstep(.0009,.0016,abs(shell-.0052));
    float dashes = step(.42,fract((p.x-p.y*.6)*21.));
    body = mix(body,shade*.80,rim*dashes*.8);
    body = mix(body,horizon,diffuse);
    float visible = smoothstep(.24,.47,cloud_cover);
    bg = mix(bg,bg*.86,cast*.5*visible);
    return mix(bg,body,opacity*visible);
}

void sky() {
    vec3 d = EYEDIR;
    float height = max(d.y,0.);
    float a = pow(min(1.,height*1.39),.71);
    vec3 base = mix(horizon,zenith,a);
    // Broad brush marks in the paint.
    base *= .985+.03*puff(vec2(atan(d.z,d.x)*5.+d.y*3.,d.y*46.));
    float arc = max(0.,dot(sun,d));
    base+=silver*(pow(arc,18.)*.36+pow(arc,188.)*.74+.6*smoothstep(.998,.9991,arc));
    vec2 sphere = vec2(atan(d.z,d.x)/TAU,asin(clamp(d.y,-1.,1.)));
    if (crystal>.1) {
        vec2 g = sphere*vec2(641.,102.);
        float pixel = 1.-smoothstep(.0,.164,length(fract(g)-.5));
        float star=step(.949,hash(floor(g)));
        base += crystal * pixel*star*(.91+.09*sin(hours*2.+g.x))*smoothstep(0.,.15,d.y);
    }
    if (height>.04 && height<.85) {
        float wind = hours*.0027;
        base = clouds(base,sphere,22.,.148,.098,.635+wind,.29);
        base = clouds(base,sphere,15.,.236,.123,.442+wind*1.5,.04);
        if (height>.26) {
            base = clouds(base,sphere,8.,.471,.196,.771+wind*.87,.02);
        }
    }
    COLOR = base;
}
