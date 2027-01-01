// One room behind each pane. A late shop, a shaded lamp, and the blue
// fluorescent strip behind the blinds at the launch site.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float laboratory = 0.0;
varying flat vec4 room;
void vertex() {
    vec3 here = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float home = floor(MODEL_MATRIX[3].x*3.+MODEL_MATRIX[3].z*7.);
    float who = fract(sin(UV2.x+mod(home,97.))*437.585);
    room = vec4(who,fract(who*13.),smoothstep(.45,1.1,UV2.y),step(.5,-UV2.y));
    VERTEX += NORMAL*(.024+.00065*distance(here,CAMERA_POSITION_WORLD));
}
void fragment() {
    vec2 uv = UV;
    float pixel = max(.002,max(fwidth(uv.x),fwidth(uv.y)));
    float detail = room.z*(1.-smoothstep(.028,.105,pixel));
    vec2 sides = min(uv,1.-uv);
    float edge = min(sides.x,sides.y);
    vec3 dim = mix(vec3(.045,.065,.145),vec3(.14,.20,.32),uv.y);
    vec3 lit = mix(vec3(1.,.51,.20),vec3(1.,.83,.55),fract(room.x*7.));
    lit = mix(lit,vec3(.56,.69,.86),step(.934,room.x));
    float night_shift = laboratory*step(.41,room.y);
    lit = mix(lit,mix(vec3(.33,.75,.80),vec3(.78,.91,.92),room.y),night_shift);
    lit *= .85+.08*room.y+.10*uv.y;
    if (detail>.0) {
        if (night_shift>.0 || room.y<.27) {
            // The blind is down by a different amount in each room.
            float cover = smoothstep(.29+.44*room.y,.33+.44*room.y,uv.y);
            float fold = smoothstep(.26-pixel*2.,.26+pixel*2.,abs(fract(uv.y*6.)-.5));
            lit *= 1.-detail*cover*(.22+.24*fold);
        } else if (room.y<.61) {
            // Two pieces of cloth pulled back to the sides.
            float tie = .34+.17*fract(5.*room.x);
            float hem = .09+.17*smoothstep(tie,.95,uv.y)+.047*(1.-smoothstep(.03,tie,uv.y));
            float cloth = 1.-smoothstep(hem-pixel,hem+pixel,sides.x);
            float pleat = abs(fract(2.4*sides.x/hem)-.5);
            cloth *= .79+.21*smoothstep(.11,.4,pleat);
            float top = smoothstep(.91-pixel,.91+pixel,uv.y);
            lit = mix(lit,lit*vec3(.69,.45,.39),detail*max(cloth,top));
        } else {
            // A little hanging shade, cut out in silhouette.
            float dx = abs(uv.x-.53);
            float cone = 1.-smoothstep(.11-pixel,.11+pixel,max(dx+(uv.y-.65)*.55,abs(uv.y-.71)*1.83));
            float cord = step(.71,uv.y)*(1.-smoothstep(.008,.008+pixel,dx));
            lit += vec3(.11,.16,.08)*detail*(1.-smoothstep(.04,.29,distance(uv,vec2(.53,.61))));
            lit = mix(lit,lit*vec3(.61,.34,.26),detail*max(cone,cord));
        }
    }
    vec3 glass = room.x<.31 ? dim : lit;
    vec3 atrium = mix(vec3(.15,.21,.32),vec3(.34,.46,.62),uv.y);
    glass = mix(glass,atrium+vec3(.28,.153,.051)*(1.-uv.y),room.w);
    ALBEDO = glass*(1.-.48*detail*(1.-smoothstep(.0,.11,edge)));
}
