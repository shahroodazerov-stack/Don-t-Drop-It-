// Pose for static foliage batches. No automatic time source.
// INSTANCE_CUSTOM.r is a phase in radians, g a per-copy brightness.
#include "stuff.gdshaderinc"
uniform vec3 height_curve; // Fixed base, tip, tip travel in local metres.
uniform float origin_height;
uniform bool printed;
uniform vec3 wind; // World direction and strength in XZ. Phase in Y.
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 paint : source_color = vec4(1.0);
uniform float finish = 0.78;
uniform float metal = 0.0;

varying mat3 to_view;

void vertex() {
#ifdef MIXED
    int row = int(UV2.x+.5);
    made = vec4(STUFF[row].x,FINISH[row]);
    stuff_at=VERTEX*STUFF[row].y;
#else
    stuff_at=VERTEX*stuff_scale;
#endif
    stuff_blend=stuff_weights(NORMAL);
    float h = clamp((VERTEX.y + origin_height - height_curve.x) / max(0.0001, height_curve.y - height_curve.x), 0.0, 1.0);
    float travel = h * h * (1.5 - 0.5 * h) * height_curve.z;
    float phase = wind.y + INSTANCE_CUSTOM.r;
    float wave = 0.68 + 0.25 * sin(phase) + 0.07 * sin(phase * 2.3);
    vec3 push = transpose(mat3(MODEL_MATRIX)) * vec3(wind.x, 0.0, wind.z) / max(0.0001, length(MODEL_MATRIX[1].xyz));
    VERTEX += push * travel * wave;
    float slope = (3.0 * h - 1.5 * h * h) * height_curve.z / max(0.0001, height_curve.y - height_curve.x);
    NORMAL.y -= dot(push, NORMAL) * slope * wave;
    NORMAL = normalize(NORMAL);
    to_view = mat3(MODELVIEW_MATRIX);
    COLOR.rgb *= max(INSTANCE_CUSTOM.g, 0.78);
}

void fragment() {
#ifdef MIXED
    ALBEDO = COLOR.rgb * stuff_tint();
    ROUGHNESS = made.z;
    METALLIC = made.w;
#else
    vec3 weave = printed ? texture(grain, UV).rgb : vec3(1.0);
    ALBEDO = weave * COLOR.rgb * paint.rgb * stuff_tint();
    ROUGHNESS = finish;
    METALLIC = metal;
#endif
    NORMAL = normalize(NORMAL + to_view * stuff_push() / max(length(to_view[1]), .0001));
}

