// Keep the centre transparent enough to count the rescued fish.
// Two bent brush strokes move across the blown glass as the camera orbits.
shader_type spatial;
render_mode cull_back,blend_mix,depth_draw_never;

varying vec3 outward;
varying vec3 point;

void vertex() {
    point=VERTEX;
    vec3 radial=vec3(VERTEX.x,VERTEX.y-.576,VERTEX.z);
    outward=normalize(mat3(MODELVIEW_MATRIX)*radial);
}

float dash(vec2 xy, vec2 p, vec2 size, float lean) {
    vec2 q=xy-p;
    q.x+=q.y*lean+q.y*q.y*.35;
    return 1.-smoothstep(.69,1.,length(q/size));
}

void fragment() {
    vec3 n=normalize(outward);
    float eye=dot(n,VIEW);
    float facing=abs(eye);
    float edge=1.-smoothstep(.04,.38,facing);
    float highlight=dash(n.xy,vec2(-.6,.391),vec2(.086,.253),.48);
    highlight+=dash(n.xy,vec2(-.422,.671),vec2(.064,.062),.0);
    highlight+=dash(n.xy,vec2(.734,-.073),vec2(.044,.188),.03)*.68;
    float throat=smoothstep(1.164,1.207,point.y);
    float under=1.-smoothstep(.105,.514,point.y);
    float inside=1.-smoothstep(-.52,-.21,eye);
    highlight*=.97;
    float ink=max(edge*edge,max(highlight,.84*throat));
    vec3 rim=mix(vec3(.13,.52,.64),vec3(.82,.965,1.),smoothstep(.155,.77,point.y));
    vec3 tint=mix(vec3(.264,.69,.787),rim,ink);
    // A pale sky reflection on the inside wall silhouettes the orange
    // tails without erasing the paint of the truck behind the glass.
    tint=mix(tint,mix(vec3(.17,.666,.765),vec3(.674,.923,.963),smoothstep(.112,.966,point.y)),inside);
    tint=mix(tint,vec3(1.,.989,.87),highlight);
    ALBEDO=tint;
    EMISSION=tint*(.136+.6*ink+.415*inside);
    SPECULAR=.27;
    ROUGHNESS=.27;
    ALPHA=min(.96,.045+.081*under+.227*(1.-facing)+.859*ink+.659*inside);
}
