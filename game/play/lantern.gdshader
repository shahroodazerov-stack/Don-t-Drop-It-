// A warm shaft of light through the harbour mist. The cone is a single
// metre long before scaling, with the Fresnel lens at local y = -.5.
shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;
uniform float strength=1.;
varying float run;

void vertex() {
    run=VERTEX.y+.5;
}

void fragment() {
    float core=abs(dot(normalize(NORMAL),VIEW));
    float attenuation=1.-smoothstep(.02,.98,run);
    float inner=1.-smoothstep(.0,.17,run);
    ALBEDO=mix(vec3(1.,.683,.252),vec3(1.,.924,.626),inner);
    ALPHA=strength*core*(.104*attenuation+.275*inner);
}
