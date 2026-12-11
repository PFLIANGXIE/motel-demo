shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform vec4 color : source_color = vec4(.42,.46,.46,.24);
uniform float seed=0.0;
float h(vec2 p){return fract(sin(dot(p,vec2(41.17,113.71)))*31927.253);}
float n(vec2 p){
	vec2 c=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(h(c),h(c+vec2(1,0)),f.x),mix(h(c+vec2(0,1)),h(c+1.),f.x),f.y);
}
void fragment(){
	vec2 uv=UV;
	vec2 q=uv*vec2(4.3,2.8)+vec2(TIME*.053+seed,TIME*.017);
	float density=.55*n(q)+.30*n(q*2.05)+.15*n(q*4.23);
	float edge=smoothstep(0.,.22,uv.x)*smoothstep(0.,.22,1.-uv.x)*smoothstep(0.,.30,uv.y)*smoothstep(0.,.25,1.-uv.y);
	ALBEDO=color.rgb;
	ALPHA=color.a*edge*smoothstep(.24,.76,density)*smoothstep(.6,2.8,-VERTEX.z);
}
