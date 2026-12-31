// Petals, leaves, sand and fireflies carried on the wind of a dry day.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float time;
uniform vec3 focus;
uniform vec3 blown;
uniform float glow;
uniform float intensity = 1.;
uniform vec4 first : source_color;
uniform vec4 second : source_color;
varying float fade;
varying float hue;

void vertex() {
    float seed = INSTANCE_CUSTOM.w;
    hue = fract(seed*3.7);
    vec3 span = vec3(36.,10.,36.);
    vec3 p = INSTANCE_CUSTOM.xyz*span + blown*(.7+.6*fract(seed*1.9));
    p += vec3(sin(1.3*time+seed),.5*sin(1.9*time+2.*seed),cos(1.1*time+seed))*.6;
    vec3 pos = mod(p-focus+vec3(18.,2.5,18.),span)-vec3(18.,2.5,18.);
    float blink = mix(1.,smoothstep(-.2,.9,sin(time*1.7+seed*9.)),glow);
    // Never against the windscreen, and small again before it wraps.
    fade = smoothstep(2.6,4.8,length(pos))*(1.-smoothstep(13.,18.,length(pos.xz)))*blink*intensity;
    float r = mix(.12,.05,glow)*(.65+.7*fract(seed*5.3))*fade;
    float a = seed+time*(1.2+hue)*(1.-glow);
    float b = seed*2.+time*1.7*(1.-glow);
    vec3 right = INV_VIEW_MATRIX[0].xyz;
    vec3 up = INV_VIEW_MATRIX[1].xyz;
    vec3 x = right*cos(a)+up*sin(a);
    vec3 y = (up*cos(a)-right*sin(a))*mix(.25+.75*abs(cos(b)),1.,glow);
    MODELVIEW_MATRIX = VIEW_MATRIX*mat4(vec4(x*r,0.),vec4(y*r,0.),INV_VIEW_MATRIX[2],vec4(focus+pos,1.));
}

void fragment() {
    vec2 p = UV*2.-1.;
    // Two arcs meeting in a point make a leaf. A firefly is a plain dot.
    float leaf = glow>.5 ? length(p) : length(vec2(abs(p.x)*1.25+.45,p.y))/1.02;
    if (leaf>.98) discard;
    ALBEDO = mix(first.rgb,second.rgb,hue)*(1.-.16*step(abs(p.x),.07)*(1.-glow));
}
