shader_type spatial;
render_mode cull_back;

uniform sampler2D surface_scan : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief_scan : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 deep_color : source_color = vec3(0.08, 0.045, 0.02);
uniform vec3 vein_color : source_color = vec3(0.76, 0.42, 0.10);
uniform float pulse_speed = 1.15;
uniform float glow_strength = 0.62;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	vec2 uv = (abs(world_normal.y) > 0.6) ? world_pos.xz : vec2(world_pos.x + world_pos.z, world_pos.y);
	uv *= 0.65;
	float flow = noise(uv * 2.4 + vec2(0.0, TIME * 0.06)) * 0.65 + noise(uv * 6.2 - vec2(TIME * 0.03, 0.0)) * 0.35;
	float veins = smoothstep(0.46, 0.78, flow);
	float pulse = 0.78 + 0.22 * sin(TIME * pulse_speed + world_pos.y * 1.9 + world_pos.x * 0.7);
	vec3 scan = texture(surface_scan, uv).rgb;
	ALBEDO = mix(deep_color, vein_color * 0.55, veins) * (0.75 + 0.35 * scan);
	NORMAL_MAP = texture(relief_scan, uv).rgb;
	NORMAL_MAP_DEPTH = 0.42;
	ROUGHNESS = mix(0.24, 0.11, veins);
	METALLIC = 0.14;
	SPECULAR = 0.72;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	EMISSION = vein_color * (veins * 0.72 + fresnel * 0.45) * pulse * glow_strength;
}
