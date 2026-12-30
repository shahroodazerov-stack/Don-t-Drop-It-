// Painted card seen from the front, with a pale line where the scissors went.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 dye : source_color;
uniform vec3 mist : source_color;
uniform float fall = 40.;
uniform sampler2D paper : source_color, repeat_enable, filter_linear_mipmap_anisotropic;

void fragment() {
    vec3 grain = texture(paper,UV*.021).rgb*texture(paper,UV.yx*.0063+.37).rgb;
    float soak = .5+.5*sin(UV.x*.031+2.*sin(UV.y*.043));
    vec3 col = dye*(.90+.10*soak)*mix(.92,1.06,smoothstep(.55,1.,grain.r));
    col = mix(col,mist,.62*smoothstep(fall*.15,fall*1.35,UV.y));
    float rim = 1.-smoothstep(.45,.75,UV.y);
    ALBEDO = mix(col,min(dye*1.28+.10,vec3(1.)),rim*.8);
}
