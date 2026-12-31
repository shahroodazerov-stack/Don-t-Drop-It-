// The hills are a quilt. Felt and knitted patches are sewn together with a
// running stitch, and the road is tacked on with a blanket stitch.
// COLOR.r is bare ground, g the shoulder, b shade. UV is metres along the road
// and metres out from its edge.
shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform vec3 low : source_color = vec3(.4,.56,.2);
uniform vec3 high : source_color = vec3(.8,.9,.3);
uniform vec3 stone : source_color = vec3(.44,.36,.28);
uniform vec3 verge : source_color = vec3(.83,.68,.37);
// Metres of pavement beside the road, in towns.
uniform float paved = 0.;
uniform vec3 slab : source_color = vec3(.74,.67,.60);
uniform vec3 thread : source_color = vec3(.96,.92,.80);
uniform sampler2D felt_shade : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D felt_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D knit_shade : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D knit_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 here;
varying vec3 up;
varying mat3 to_view;
varying float cast;
uniform float hours = 0.;

float scatter(vec2 p) {
    vec3 h = fract(vec3(p.xyx) * vec3(.1031,.11369,.13787));
    h += dot(h,h.yzx+21.09);
    return fract((h.x+h.y)*h.z);
}
// One stitch of thread: x along it from -1 to 1, y across it.
float stitch(vec2 p) {
    return 1.-smoothstep(.7,1.,length(vec2(max(abs(p.x)-.55,0.)*2.2,p.y)));
}
void vertex() {
    here = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
    up = NORMAL;
    to_view = mat3(VIEW_MATRIX);
    // Clouds trail their shadows over the hills. Near the road the props would give it away.
    vec2 w = (here.xz-vec2(2.4,1.1)*hours*2.)*.021;
    float cover = sin(w.x+1.7*sin(w.y*.8))+sin(w.y*1.3+1.4*sin(w.x*.7+2.));
    cast = smoothstep(.15,.75,cover)*smoothstep(35.,90.,distance(here,CAMERA_POSITION_WORLD));
}
void fragment() {
    vec2 p = here.xz;
    // A hand-cut grid: every other row is shifted and no seam is straight.
    vec2 q = p/vec2(11.5,9.);
    q += vec2(.16*sin(p.y*.21)+.05*sin(p.y*.83),.17*sin(p.x*.17+1.)+.05*sin(p.x*.71));
    float row = floor(q.y);
    q.x += .5*mod(row,2.)+.3*scatter(vec2(row,3.));
    vec2 cell = floor(q), f = fract(q);
    float id = scatter(cell), kind = scatter(cell+17.);
    vec2 gap = min(f,1.-f)*vec2(11.5,9.);
    float seam = min(gap.x,gap.y);
    float along = gap.x<gap.y ? p.y : p.x;

    // Turn each patch its own way.
    float a = floor(id*4.)*.7854;
    mat2 turn = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
    // Pavement uses the same two felt reads as the patches do.
    float walk = step(UV.y,paved);
    turn = walk>0. ? mat2(1.) : turn;
    vec2 w = turn*p*(1.+.47*walk);
    float knitted = (1.-walk)*step(.52,kind)*(1.-smoothstep(.2,.5,COLOR.r));
    vec3 tint = mix(texture(felt_shade,w*.34).rgb,texture(knit_shade,w*.24).rgb,knitted);
    vec2 bump = mix((texture(felt_normal,w*.34).xy*2.-1.)*1.3,(texture(knit_normal,w*.24).xy*2.-1.)*1.1,knitted);
    bump = bump*turn;

    float near = 1.-smoothstep(22.,60.,-VERTEX.z);
    vec3 col = mix(low,high,clamp(.12+.80*id+.10*sin(p.x*.09)*sin(p.y*.07),0.,1.));
    col = mix(col,stone*(.86+.3*id),smoothstep(.35,.62,COLOR.r));
    // The edges are turned under, so each patch swells a little and dips at the seam.
    float dip = smoothstep(0.,.42,seam);
    col *= mix(.62,1.,dip);
    vec2 pull = (gap.x<gap.y ? vec2(f.x<.5 ? -1. : 1.,0.) : vec2(0.,f.y<.5 ? -1. : 1.))*(1.-dip)*.55;
    float sewn = stitch(vec2((fract(along*1.15)-.5)*2.6,(seam-.27)*13.))*near;

    // Pavement: felt squares laid in courses beside the kerb.
    if (walk>0.) {
        vec2 t = vec2(UV.x/1.15,UV.y/.95);
        t.x += .5*mod(floor(t.y),2.);
        vec2 e = min(fract(t),1.-fract(t))*vec2(1.15,.95);
        float joint = smoothstep(.015,.07,min(e.x,e.y));
        col = slab*(.84+.28*scatter(floor(t)))*mix(.66,1.,joint);
        float trim = smoothstep(paved-.22,paved-.18,UV.y);
        col = mix(col,slab*.62,trim);
        pull = vec2(0.);
        sewn = trim*stitch(vec2((fract(UV.x*1.6)-.5)*2.6,(UV.y-paved+.11)*22.))*near;
    }

    // Shoulder of the road, folded over the hill and tacked down.
    float hem = 1.-smoothstep(.62,.70,UV.y+.05*sin(UV.x*1.7));
    vec3 tape = verge*mix(.7,1.,smoothstep(.70,.40,UV.y));
    col = mix(col,tape,hem);
    col *= mix(1.,.66,hem<.5 ? 1.-smoothstep(.66,1.05,UV.y) : 0.);
    float tack = stitch(vec2((UV.y-.62)*3.1,(fract(UV.x*1.35)-.5)*11.));
    sewn = max(sewn*(1.-hem)*step(1.05,UV.y),tack*step(.001,COLOR.g+hem));

    col = mix(col*tint*1.12,thread,sewn*.92);
    ALBEDO = col*COLOR.b*mix(vec3(1.),vec3(.60,.68,.84),cast);
    vec3 push = vec3(bump.x,0.,-bump.y)*(1.-sewn)+vec3(pull.x,0.,pull.y);
    NORMAL = normalize(to_view*(normalize(up)+push*.9));
    ROUGHNESS = 1.;
}
