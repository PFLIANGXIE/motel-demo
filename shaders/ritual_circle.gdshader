shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 ink_color : source_color = vec4(0.88, 0.12, 0.10, 0.92);
uniform float pulse_speed = 1.6;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);

	float outer = smoothstep(0.032, 0.012, abs(r - 0.88));
	float inner = smoothstep(0.028, 0.010, abs(r - 0.62));
	float core  = smoothstep(0.024, 0.008, abs(r - 0.26));

	// Occult geometric spokes & inscribed hex/triangle marks
	float tri1 = smoothstep(0.025, 0.008, abs(r * cos(mod(a + 3.14159, 2.09439) - 1.04719) - 0.34)) * step(r, 0.63);
	float tri2 = smoothstep(0.025, 0.008, abs(r * cos(mod(a, 2.09439) - 1.04719) - 0.34)) * step(r, 0.63);
	float ticks = smoothstep(0.04, 0.01, abs(sin(a * 6.0))) * step(0.62, r) * step(r, 0.88);

	float mask = clamp(outer + inner + core + tri1 + tri2 + ticks * 0.7, 0.0, 1.0);
	float pulse = 0.78 + 0.22 * sin(TIME * pulse_speed + r * 4.0);
	ALBEDO = ink_color.rgb * (1.25 * pulse);
	ALPHA = mask * ink_color.a;
}
