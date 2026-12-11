shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;

void vertex(){
	vec3 up=vec3(0.,1.,0.);
	vec3 right=normalize(cross(up,INV_VIEW_MATRIX[2].xyz));
	vec3 towards=cross(right,up);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right,0.),vec4(up,0.),vec4(towards,0.),MODEL_MATRIX[3]);
}

void fragment(){
	float slant=UV.x-.5+(UV.y-.5)*.28;
	float streak=(1.-smoothstep(.09,.49,abs(slant)))*smoothstep(0.,.35,UV.y)*(1.-smoothstep(.65,1.,UV.y));
	ALBEDO=vec3(.51,.57,.58);
	ALPHA=.27*streak*smoothstep(.45,1.7,-VERTEX.z);
}
