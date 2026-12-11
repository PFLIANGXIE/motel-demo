shader_type spatial;
uniform sampler2D road : source_color, repeat_enable, filter_nearest_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D rough_map : repeat_enable, filter_linear_mipmap;
varying vec3 street_position;
void vertex() {
	street_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash21(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);
}
float reflection(vec3 lamp, vec3 origin, vec3 ray, float spread) {
	vec2 hit=origin.xz+ray.xz*max(.1,lamp.y-origin.y)/max(.04,ray.y);
	vec2 v=(hit-lamp.xz)/vec2(spread,spread*1.55);
	return exp(-dot(v,v));
}
void fragment() {
	vec2 p=street_position.xz;
	vec2 uv=p*.37;
	float patches=.48*noise(p*vec2(.62,.38))+.32*noise(p*vec2(2.7,.98)+vec2(3.,13.))+.20*noise(p*vec2(5.8,8.8));
	float water=smoothstep(.38,.68,patches);
	vec3 surf=texture(road,uv).rgb;
	ALBEDO=surf*vec3(.40,.43,.425)*mix(1.,.83,water);
	vec2 ripple=vec2(sin(p.y*41.+TIME*2.3+p.x*4.),sin(p.x*32.-TIME*2.1+p.y))*.028*water;
	NORMAL_MAP=texture(relief,uv).rgb+vec3(ripple,0);
	NORMAL_MAP_DEPTH=mix(.60,.23,water);
	ROUGHNESS=mix(.58+.25*texture(rough_map,uv).r,.26+.075*noise(p*2.6),water);
	SPECULAR=.53;
	METALLIC=.07*water;
	vec3 ray=reflect(normalize(street_position-CAMERA_POSITION_WORLD),vec3(ripple.x,1.,ripple.y));
	float a=reflection(vec3(-9.93,3.36,-2.40),street_position,ray,.70);
	float b=reflection(vec3(-6.68,4.05,-4.48),street_position,ray,.87);
	float c=reflection(vec3(-9.20,4.62,12.6),street_position,ray,1.05);
	EMISSION=(vec3(.40,.20,.085)*a+vec3(.27,.34,.33)*b+vec3(.26,.23,.17)*c)*water*(.34+.66*noise(p*vec2(34.,96.)));
}
