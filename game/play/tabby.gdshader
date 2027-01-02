// Keep the tabby's woven socks, bib, ear linings and brass tag.
// Re-dye just the orange wool and its stripes on the original print.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D cloth : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D felt : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 wool : source_color;
uniform vec3 stripe : source_color;
varying vec3 local;

void vertex(){
    local=VERTEX;
}

void fragment(){
    vec3 c=COLOR.rgb*texture(cloth,UV).rgb;
    float gold=smoothstep(.06,.17,c.g-c.b)*smoothstep(.07,.16,c.r-c.g);
    float depth=smoothstep(.27,.61,c.g+.15*c.b);
    vec3 ink=mix(stripe,wool,depth)*(.85+.21*c.r);
    vec2 at=local.xy+local.z*vec2(.721,-.375);
    float nap=texture(felt,at*2.43).r;
    ALBEDO=mix(c,ink,gold)*(.46+.62*nap);
    ROUGHNESS=.95;
    SPECULAR=.18;
}
