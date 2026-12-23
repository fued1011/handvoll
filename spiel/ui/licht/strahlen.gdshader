shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float kraft = 0.0;
void fragment(){
	vec2 d = UV-vec2(0.74,-0.08); float w = atan(d.x,d.y);
	float s = 0.5+0.5*sin(w*26.0+TIME*0.25); s *= 0.6+0.4*sin(w*61.0-TIME*0.4);
	COLOR = vec4(vec3(1.0,0.78,0.42)*(s*0.5+0.35)*smoothstep(1.15,0.1,length(d))*kraft,1.0);
}
