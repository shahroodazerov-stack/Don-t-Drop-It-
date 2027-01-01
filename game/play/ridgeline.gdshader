// Slide the mountain ring more slowly than the nearby hills. Its outermost
// edge stays within the camera's 670 m range even on the kilometre routes.
shader_type spatial;
render_mode unshaded;

uniform sampler2D fabric : source_color,filter_linear_mipmap,repeat_enable;

void vertex() {
    // Emboss the card before parallax, so the folds and print slide together.
    UV = vec2(VERTEX.x+.34*VERTEX.z,VERTEX.y-.27*VERTEX.z)*.009;
    COLOR.rgb *= .91+.24*dot(NORMAL,vec3(-.81,.41,.414));
    VERTEX.xz += (CAMERA_POSITION_WORLD.xz-MODEL_MATRIX[3].xz)*.77;
}

void fragment() {
    ALBEDO = COLOR.rgb*(.6+.55*texture(fabric,UV).r);
}
