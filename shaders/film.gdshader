shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene:hint_screen_texture,repeat_disable,filter_nearest;
float grain(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 src=texture(scene,uv).rgb;
	float l=dot(src,vec3(.26,.60,.14));
	vec3 grade=mix(vec3(l),src,.83);
	grade*=mix(vec3(.94,.995,1.018),vec3(1.025,1.002,.965),smoothstep(.12,.63,l));
	float edge=smoothstep(.25,.82,length((uv-.5)*vec2(1.04,.91)));
	float g=grain(floor(uv/SCREEN_PIXEL_SIZE*.84)+mod(floor(TIME*9.),97.))-.5;
	COLOR=vec4(clamp(grade*(1.-.165*edge)+g*.016,0.,1.),1.);
}
