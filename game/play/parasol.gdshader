// The stitched hem is the exact edge of the safe ellipse. Bend the cloth
// up the hill and around the corner instead of burying it in the road.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 before;
uniform vec3 after;
uniform vec3 ice : source_color = vec3(.66,.95,1.);
uniform vec3 indigo : source_color = vec3(.055,.12,.31);

void vertex() {
    float t = UV.y * 2. - 1.;
    VERTEX += mix(before,after,step(0.,t)) * t*t;
}

void fragment() {
    vec2 p = (UV*2.-1.)*1.15;
    float r = length(p);
    float soft = max(.008, fwidth(r)*.65);
    float hem = 1.-smoothstep(.021,.038+soft,abs(r-1.));
    // The long sides take more stitches than the rounded ends.
    float thread = smoothstep(-.6,-.2,cos(p.y*34.));
    float rim = hem * (.43 + .57*thread);
    ALBEDO = mix(indigo,ice,rim);
    ALPHA = max(rim,.58*(1.-smoothstep(.8,1.06,r)));
}
