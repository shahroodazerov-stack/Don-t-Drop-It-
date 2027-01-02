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
uniform vec3 thread : source_color = vec3(.98,.905,.76);
// The same felt and wool as the miniature props, one layer at a time.
uniform sampler2DArray stuffs_shade : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray stuffs_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://play/ground_shade.gdshaderinc"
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
    float walk = step(.1,paved)*step(UV.y,paved);
    turn = walk>0. ? mat2(1.) : turn;
    float knitted = (1.-walk)*step(.52,kind)*step(COLOR.r,.42)*step(.70,UV.y);
    vec3 w = vec3(turn*p*mix(.34,.283,knitted)*(1.+.47*walk),mix(2.,4.,knitted));
    // Fade the yarn and relief before the stitches go subpixel in motion.
    float near = 1.-smoothstep(12.,39.,-VERTEX.z);
    float detail = 1.-smoothstep(23.,114.,-VERTEX.z);
    vec3 tint = texture(stuffs_shade,w).rgb*mix(1.12,1.18,knitted);
    tint = mix(vec3(1.),tint,mix(.86,.59,knitted)*mix(.26,1.,near));
    vec2 bump = (texture(stuffs_normal,w).xy*2.-1.)*mix(1.,.73,knitted);
    bump = (bump*vec2(1.,-1.))*turn*near;

    float dye = .47+.73*(id-.5)*mix(.46,1.,detail)+.13*sin(p.x*.09)*sin(p.y*.07);
    vec3 col = mix(low,high,clamp(dye,0.,1.));
    col = mix(col,stone*(.91+.18*id),smoothstep(.35,.62,COLOR.r));
    // The edges are turned under, so each patch dips at the seam.
    float dip = (1.-smoothstep(0.,.39,seam))*detail;
    col *= 1.-.27*dip;
    vec2 pull = (gap.x<gap.y ? vec2(f.x<.5 ? -1. : 1.,0.) : vec2(0.,f.y<.5 ? -1. : 1.))*dip*.39;
    float sewn = stitch(vec2((fract(along*1.15)-.5)*2.86,(seam-.25)*16.))*near;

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

    // Behind the Riverton pavement: a strip of turf broken by garden
    // paths, a slate mews, then the brick stoops of three rows of houses.
    // Use the surveyor's distances so the alley bends with the main street.
    if (paved > .1 && UV.y > paved && UV.y < 69.) {
        float courts = smoothstep(.82,.972,up.y)*(1.-smoothstep(47.,68.,UV.y));
        float yard = abs(mod(UV.y-6.85,13.92)-6.96);
        float gap_to_row = abs(mod(UV.x+2.5,12.68)-6.34);
        float crosspath = 1.-smoothstep(1.13,1.24,gap_to_row);
        float green = (1.-crosspath)*smoothstep(paved,paved+.38,UV.y)*(1.-smoothstep(8.97,9.17,UV.y));
        float alley = 1.-smoothstep(2.21,2.41,yard);
        vec2 tile = vec2(UV.x*.76,UV.y*1.29);
        tile.x += .5*mod(floor(tile.y),2.);
        float mortar = min(abs(fract(tile.x+.5)-.5),abs(fract(tile.y+.5)-.5));
        float clay = scatter(floor(tile));
        float terrace = step(.51,scatter(vec2(floor((UV.x+2.5)/12.68),floor(UV.y/14.))));
        vec3 brick = mix(vec3(.72,.49,.38),vec3(.65,.565,.491),terrace);
        brick = mix(brick,slab*.934,max(crosspath,1.-step(.41,abs(yard-2.73))));
        vec3 cobbles = mix(brick,vec3(.305,.369,.401),alley);
        float turn_under = mix(.7,1.,smoothstep(.008,.072,mortar));
        cobbles *= mix(.98,turn_under*(.85+.255*clay),detail);
        float hardscape = courts*(1.-green);
        col = mix(col,cobbles,hardscape);
        sewn *= 1.-hardscape;
        pull *= 1.-hardscape;
    }

    // Shoulder of the road, folded over the hill and tacked down.
    float hem = 1.-smoothstep(.62,.70,UV.y+.05*sin(UV.x*1.7));
    vec3 tape = verge*mix(1.,.74,smoothstep(.40,.70,UV.y));
    col = mix(col,tape,hem);
    col *= mix(1.,.66,hem<.5 ? 1.-smoothstep(.66,1.05,UV.y) : 0.);
    float tack = stitch(vec2((UV.y-.62)*3.72,(fract(UV.x*1.28+UV.y*.13)-.5)*13.));
    tack *= near*(1.-smoothstep(.10,.35,fwidth(UV.x)));
    sewn = max(sewn*(1.-hem)*step(1.05,UV.y),tack*step(.001,COLOR.g+hem));

    col = mix(col*tint,thread,sewn*.74);

    // Cut banks show the layers of dyed felt beneath the meadow.
    // Use height here. Looking straight into a cutting, the map of the
    // fields above degenerates into long stripes.
    float cut = (1.-smoothstep(.60,.825,up.y))*smoothstep(1.1,4.9,UV.y);
    if (cut>.001) {
        float chain = dot(p,vec2(.77,.64));
        float depth = here.y*.51+.244*sin(.52*chain)+.125*sin(dot(p,vec2(.81,-.29)));
        float band = floor(depth), edge = fract(depth);
        float course = mod(band,5.);
        vec3 clay = mix(stone,verge,.18+.24*step(3.,course));
        clay *= .84+.24*scatter(vec2(band,11.));
        // Recessed edge, thin rim lit from above and a blind stitch.
        float blur = smoothstep(.026,.17,fwidth(depth));
        float crease = 1.-smoothstep(.0,.18,edge);
        float rim = smoothstep(.79,.98,edge);
        clay *= 1.+(.135*rim-.35*crease)*(1.-blur);
        float running = stitch(vec2((fract((p.x-p.y)*.87)-.5)*2.58,(edge-.811)*29.));
        clay = mix(clay,thread,running*near*.63*step(4.,course));
        col = mix(col,clay*tint,cut*(.70+.30*detail));
        pull *= 1.-cut;
    }
    ALBEDO = col*COLOR.b*mix(vec3(1.),ground_shade(p),detail)*mix(vec3(1.),vec3(.60,.68,.84),cast);
    vec3 push = vec3(bump.x,0.,bump.y)*(1.-sewn)+vec3(pull.x,0.,pull.y);
    NORMAL = normalize(to_view*(normalize(up)+push*.9));
    ROUGHNESS = 1.;
}
