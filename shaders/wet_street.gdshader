shader_type spatial;
uniform sampler2D road : source_color, repeat_enable, filter_nearest_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rough_map : repeat_enable, filter_linear_mipmap;
uniform vec3 lamp_a = vec3(-5.8, 4.6, 1.5);
uniform vec3 lamp_a_color = vec3(0.72, 0.16, 0.10);
uniform vec3 lamp_b = vec3(5.6, 2.2, 0.0);
uniform vec3 lamp_b_color = vec3(0.55, 0.30, 0.08);
uniform vec3 lamp_c = vec3(0.5, 4.8, -8.5);
uniform vec3 lamp_c_color = vec3(0.32, 0.38, 0.36);

varying vec3 street_position;

void vertex() {
	street_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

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

float reflection(vec3 lamp, vec3 origin, vec3 ray, float spread) {
	vec2 hit = origin.xz + ray.xz * max(0.1, lamp.y - origin.y) / max(0.04, ray.y);
	vec2 v = (hit - lamp.xz) / vec2(spread, spread * 1.45);
	return exp(-dot(v, v));
}

void fragment() {
	vec2 p = street_position.xz;
	vec2 uv = p * 0.36;
	float patches = 0.48 * noise(p * vec2(0.55, 0.36)) + 0.32 * noise(p * vec2(2.4, 0.95) + vec2(3.0, 13.0)) + 0.20 * noise(p * vec2(5.4, 8.2));
	float water = smoothstep(0.36, 0.66, patches);
	vec3 surf = texture(road, uv).rgb;
	ALBEDO = surf * vec3(0.36, 0.38, 0.38) * mix(1.0, 0.80, water);
	vec2 ripple = vec2(sin(p.y * 38.0 + TIME * 2.4 + p.x * 4.0), sin(p.x * 30.0 - TIME * 2.2 + p.y)) * 0.026 * water;
	NORMAL_MAP = texture(relief, uv).rgb + vec3(ripple, 0.0);
	NORMAL_MAP_DEPTH = mix(0.58, 0.22, water);
	ROUGHNESS = mix(0.60 + 0.24 * texture(rough_map, uv).r, 0.22 + 0.07 * noise(p * 2.5), water);
	SPECULAR = 0.56;
	METALLIC = 0.08 * water;
	vec3 ray = reflect(normalize(street_position - CAMERA_POSITION_WORLD), vec3(ripple.x, 1.0, ripple.y));
	float a = reflection(lamp_a, street_position, ray, 1.45);
	float b = reflection(lamp_b, street_position, ray, 1.35);
	float c = reflection(lamp_c, street_position, ray, 1.65);
	EMISSION = (lamp_a_color * a + lamp_b_color * b + lamp_c_color * c) * water * (0.36 + 0.64 * noise(p * vec2(32.0, 88.0)));
}
