shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 pixel_resolution = vec2(480.0, 270.0);
uniform float color_steps = 28.0;
uniform float dither_strength = 0.65;
uniform bool enable_pixel = true;

float bayer4(vec2 p) {
	ivec2 c = ivec2(mod(floor(p), 4.0));
	int idx = c.y * 4 + c.x;
	const float m[16] = float[16](
		 0.0,  8.0,  2.0, 10.0,
		12.0,  4.0, 14.0,  6.0,
		 3.0, 11.0,  1.0,  9.0,
		15.0,  7.0, 13.0,  5.0
	);
	return (m[idx] / 16.0) - 0.5;
}

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 pix_coord = uv * pixel_resolution;
	if (enable_pixel) {
		uv = (floor(pix_coord) + 0.5) / pixel_resolution;
	}
	vec3 col = texture(scene, uv).rgb;

	// Subtle moody contrast & dark horror grading
	col = pow(max(col, vec3(0.0)), vec3(1.06));
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, 0.96);

	// Subtle CRT/vignette framing
	float edge = smoothstep(0.32, 0.96, length((SCREEN_UV - 0.5) * vec2(1.08, 0.94)));
	col *= (1.0 - 0.24 * edge);

	if (enable_pixel) {
		float b = bayer4(pix_coord) * dither_strength / color_steps;
		col = floor(clamp(col + b, 0.0, 1.0) * color_steps + 0.5) / color_steps;
		float g = (grain(floor(pix_coord) + mod(floor(TIME * 8.0), 61.0)) - 0.5) * 0.014;
		col = clamp(col + g, 0.0, 1.0);
	}

	COLOR = vec4(col, 1.0);
}
