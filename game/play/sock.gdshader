// The mouth is laced to the ring. Each gust travels down the whole tube
// and both tail flukes, including the scales sewn on top.
shader_type spatial;
render_mode cull_disabled;
uniform float wind = 0.;
uniform float lift = 0.;
uniform sampler2D cloth : source_color, filter_linear_mipmap,repeat_enable;
varying vec2 stitch;
void vertex() {
    stitch=VERTEX.xy*.66+VERTEX.z*.3;
    float t=clamp(VERTEX.x/5.75,0.,1.);
    float gust=wind-7.1*t;
    float roll=.27*t*sin(3.2*t-wind*.7);
    float a=cos(roll), b=sin(roll);
    mat2 spin=mat2(vec2(a,b),vec2(-b,a));
    VERTEX.yz=spin*VERTEX.yz;
    NORMAL.yz=spin*NORMAL.yz;
    VERTEX.y+=t*(.22*cos(gust*1.31)+lift*(.97+.33*sin(gust)));
    VERTEX.z+=t*(.66+.34*t)*sin(gust);
    NORMAL.x-=t*.92*cos(gust)*NORMAL.z;
    NORMAL=normalize(NORMAL);
}
void fragment(){
    ALBEDO=COLOR.rgb*mix(.6,1.24,texture(cloth,stitch).r);
    ROUGHNESS=.82;
    BACKLIGHT=COLOR.rgb*.22;
    EMISSION=COLOR.rgb*.119;
}
