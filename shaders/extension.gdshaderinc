const float dither_thresholds[16] = float[](
    0.0, 0.5, 0.125, 0.625,
    0.75, 0.25, 0.875, 0.375,
    0.1875, 0.6875, 0.0625, 0.5625,
    0.9375, 0.4375, 1.0, 0.8125
);

float dither(vec2 uv, float value) {
	// Since dither_thresholds is a 4x4 array
	// we will modulate by 4 on x and y
	int x = int(mod(uv.x, 4.0));
	int y = int(mod(uv.y, 4.0));
	float threshold = dither_thresholds[x + 4 * y];
	if (value > threshold) {
		return 1.0;
	} else {
		return 0.0;
	}
}

vec4 triplanar_map(
	sampler2D color,
	vec3 vertex,
	vec3 normal,
	float scale
) {
	// Determine the weight for each side.
	// For example, if the normal faces completely in the -Z
	// direction, only sample the Z projection
	
	vec3 blend = abs(normal);
	blend /= blend.x + blend.y + blend.z;
	
	// Determine the uv coordinate for each face
	vec2 uv_x = vertex.zy * scale;
	vec2 uv_y = vertex.xz * scale;
	vec2 uv_z = vertex.xy * scale;
	
	// Sample the texture from each uv
	vec4 color_x = texture(color, uv_x);
	vec4 color_y = texture(color, uv_y);
	vec4 color_z = texture(color, uv_z);
	
	// Blend between each sample by the blend value
	vec4 final_color = 
		color_x * blend.x +
		color_y * blend.y +
		color_z * blend.z;
	
	return final_color;
}