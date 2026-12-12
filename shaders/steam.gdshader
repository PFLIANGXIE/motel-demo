shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 uv = UV - 0.5;
	float mist = 1.0 - smoothstep(0.04, 0.5, length(uv));
	ALBEDO = vec3(0.71, 0.78, 0.72);
	ALPHA = mist * mist * 0.47 * smoothstep(0.0, 0.31, -VERTEX.z);
}
