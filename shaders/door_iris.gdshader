shader_type canvas_item;
// Rapid radial edge-to-center blackout ("屏幕快速周围渐黑") with subtle retro pixel dither.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 pixel_grid = vec2(320.0, 180.0);

float bayer4(ivec2 p) {
	int idx = (p.y & 3) * 4 + (p.x & 3);
	int m[16] = int[16](
		0,  8,  2, 10,
		12, 4, 14,  6,
		3, 11,  1,  9,
		15, 7, 13,  5
	);
	return (float(m[idx]) + 0.5) / 16.0;
}

void fragment() {
	if (progress <= 0.001) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else if (progress >= 0.999) {
		COLOR = vec4(0.008, 0.008, 0.010, 1.0);
	} else {
		vec2 q = floor(UV * pixel_grid) / pixel_grid;
		vec2 delta = (q - vec2(0.5, 0.5)) * vec2(1.18, 1.0);
		float dist = length(delta);
		// Shrink dark perimeter inward from corners (0.95) past center (-0.28)
		float edge = mix(0.95, -0.28, progress);
		float vig = smoothstep(edge - 0.30, edge + 0.06, dist);
		// Subtle retro Bayer dither on the closing shadow edge
		float d = (bayer4(ivec2(floor(UV * pixel_grid))) - 0.5) * 0.10;
		float a = clamp(vig + d * smoothstep(0.0, 0.15, vig) * smoothstep(1.0, 0.85, vig), 0.0, 1.0);
		// Ensure edges darken slightly faster while center holds a brief peephole before full black
		a = max(a, smoothstep(0.84, 1.0, progress));
		COLOR = vec4(0.008, 0.008, 0.010, a);
	}
}
