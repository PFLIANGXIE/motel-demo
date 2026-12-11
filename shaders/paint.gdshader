shader_type spatial;
uniform sampler2D grain_scan : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D plaster_relief : hint_normal,repeat_enable,filter_linear_mipmap;
uniform vec4 paint:source_color=vec4(.61,.65,.56,1.);
uniform float base_height=0.;
uniform float room_top=7.65;
uniform vec4 bounds=vec4(-6.,6.,-5.,8.);
uniform float shading=.18;
varying vec3 at;
varying vec3 facing;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	bool side=abs(facing.x)>.55;
	float u=side?at.z:at.x;
	vec2 limits=side?bounds.zw:bounds.xy;
	float edge=max(0.,min(u-limits.x,limits.y-u));
	float y=at.y-base_height;
	// Broad, continuous changes in value at timber, corners and the ceiling overhang.
	float corners=1.-smoothstep(.04,2.3,edge);
	float lower=1.-smoothstep(.84,2.95,y);
	float upper=smoothstep(room_top-base_height-1.90,room_top-base_height-.06,y);
	float bay=.5+.5*cos((u+(side?1.4:3.8))*.58);
	float shade=1.-shading*(.55*corners+.55*lower+.48*upper+.21*bay);
	vec2 uv=vec2(u,-at.y)*.56;
	float sample_y=dot(texture(grain_scan,uv).rgb,vec3(.30,.59,.11));
	float wide_y=dot(textureLod(grain_scan,uv,4.).rgb,vec3(.30,.59,.11));
	float tooth=clamp(sample_y-wide_y,-.13,.13);
	ALBEDO=paint.rgb*shade*(.986+.045*(wide_y-.50)+.13*tooth);
	NORMAL_MAP=texture(plaster_relief,uv).rgb;
	NORMAL_MAP_DEPTH=.105;
	ROUGHNESS=.94;
	SPECULAR=.13;
}
