// The clear part of the sight glass is one moving ribbon behind the
// lip of the frame. Its angle comes from the simulated free surface.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec2 slope;
uniform float force;
uniform float dip;
uniform float clock;
uniform vec4 water : source_color;
varying float froth;
varying float high;
varying float warning;

void vertex(){
    float x = VERTEX.x;
    float ripples = .017*sin(x*10.+clock*6.)+.012*cos(x*14.-clock*5.7);
    float level = .342 - dip - .433*slope.x*x+.121*slope.y+ripples;
    high = VERTEX.y;
    warning = smoothstep(.52,.591,level);
    froth = COLOR.r;
    VERTEX.y = .046+VERTEX.y*clamp(level-.046,.068,.539);
}

void fragment(){
    vec3 body = water.rgb*(.526+.483*high);
    vec3 wave = mix(vec3(.96,.961,.87),vec3(1.,.307,.082),warning*force);
    ALBEDO=mix(body,wave,froth);
}
