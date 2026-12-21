shader_type canvas_item;

// 迷雾是一张按视野烘焙的低分辨率贴图；在显示时做轻微模糊与颗粒扰动，
// 让视野边界保持柔和的手绘雾感，不暴露六边形格子的硬边。
uniform vec2 texel_size = vec2(0.001, 0.002);
uniform float blur_px : hint_range(0.0, 4.0) = 1.4;
uniform float fog_noise : hint_range(0.0, 0.2) = 0.04;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 acc = vec4(0.0);
	float wsum = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			float w = (x == 0 && y == 0) ? 2.0 : 1.0;
			acc += texture(TEXTURE, UV + vec2(float(x), float(y)) * texel_size * blur_px) * w;
			wsum += w;
		}
	}
	vec4 col = acc / wsum;
	float n = hash21(floor(UV * vec2(170.0, 118.0)));
	col.a = clamp(col.a * (1.0 + (n - 0.5) * fog_noise * 2.0), 0.0, 1.0);
	COLOR = col;
}
