// Wool clouds with a lit side and a dark side. The near ones hang over the road and
// slide past as the truck drives. The banks stand behind the mountains.
// Every place follows from INSTANCE_CUSTOM, so nothing is updated per cloud.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec3 silver : source_color = vec3(1.);
uniform vec3 shade : source_color = vec3(.6,.7,.9);
uniform vec3 horizon : source_color = vec3(.9);
uniform vec3 sun = vec3(0.,1.,0.);
uniform vec3 lamp = vec3(.0,1.,.0);
uniform float hours = 0.;
uniform float gloom = 0.;
varying vec3 facing;
varying vec3 eye;
varying float open;
varying float haze;

const float SPAN = 920.;

void vertex() {
    float seed = INSTANCE_CUSTOM.w, size, turn = seed*TAU*7.;
    float height = 1.;
    vec3 at;
    if (INSTANCE_CUSTOM.y>=0.) {
        at = vec3(INSTANCE_CUSTOM.x*SPAN+hours*2.4,0.,INSTANCE_CUSTOM.z*SPAN+hours*1.1)-CAMERA_POSITION_WORLD;
        at = mod(at+SPAN*.5,SPAN)-SPAN*.5;
        float far = length(at.xz);
        // Grow in at the rim of the sky, and keep clear of the road itself.
        size = mix(45.,101.,fract(seed*5.3))*(1.-smoothstep(SPAN*.40,SPAN*.5,far))*smoothstep(90.,210.,far);
        at.y = 52.+70.*INSTANCE_CUSTOM.y+.06*far;
        haze = .42*smoothstep(120.,460.,far);
    } else {
        float a = INSTANCE_CUSTOM.x*TAU+hours*.0009;
        at = vec3(cos(a),0.,sin(a))*mix(500.,560.,INSTANCE_CUSTOM.z);
        size = mix(233.,345.,fract(seed*5.3));
        at.y = 8.+36.*fract(seed*3.1);
        // Vary the height of the distant banks to leave windows of blue
        // between them. The tallest clouds are out over the road.
        height = mix(.48,.85,fract(seed*2.1));
        turn = -a+1.5708+.3*sin(seed*40.);
        haze = .19;
    }
    // Let the cotton banks thin in the opening under the painted lamp.
    float aligned = smoothstep(.74,.976,dot(normalize(at.xz),normalize(lamp.xz)))*(1.-gloom);
    if (INSTANCE_CUSTOM.y < 0.) {
        height *= mix(1.,.41,aligned);
        at.y *= 1.-.64*aligned;
    } else {
        at.y += aligned*31.;
    }
    float c = cos(turn), s = sin(turn);
    mat3 spin = mat3(vec3(c,0.,-s),vec3(0.,1.,0.),vec3(s,0.,c));
    float breath = 1.+.02*sin(hours*.5+seed*30.);
    vec3 stretch = vec3(1.,height*mix(1.,.8,gloom)*breath,1.);
    vec3 p = CAMERA_POSITION_WORLD+at+spin*(VERTEX*stretch)*size;
    facing = normalize(spin*(NORMAL/stretch));
    eye = p-CAMERA_POSITION_WORLD;
    open = COLOR.r;
    // Mist gathers at the foot of a bank.
    haze += INSTANCE_CUSTOM.y<0. ? .75*(1.-smoothstep(6.,78.,eye.y)) : 0.;
    MODELVIEW_MATRIX = VIEW_MATRIX;
    VERTEX = p;
}

void fragment() {
    vec3 n = normalize(facing), v = normalize(eye);
    float lit = smoothstep(-.65,.60,dot(n,sun))*mix(.25,1.,open*open);
    lit = mix(lit,lit*.55+.2*open,gloom);
    vec3 dark = shade*mix(.80,1.,smoothstep(-1.,.4,n.y));
    // The lower wool is dipped in a cool dye. Leave the top tuft cream.
    float tipping = .44*smoothstep(.32,.4,lit)+.56*smoothstep(.4,.96,lit);
    vec3 col = mix(dark,silver,tipping);
    // Light bleeds through the thin edge toward the sun.
    float rim = pow(1.-abs(dot(n,v)),2.5);
    col += silver*rim*(.19+.55*pow(max(dot(v,sun),0.),6.))*(1.-gloom);
    ALBEDO = mix(col*1.07,horizon,clamp(haze,0.,.95));
}
