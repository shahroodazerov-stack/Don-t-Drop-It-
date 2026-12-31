// Slide the mountain ring more slowly than the nearby hills. Its outermost
// edge stays within the camera's 670 m range even on the kilometre routes.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, shadows_disabled;

void vertex() {
    VERTEX.xz += (CAMERA_POSITION_WORLD.xz-MODEL_MATRIX[3].xz)*.77;
}

void fragment() {
    ALBEDO = COLOR.rgb;
}
