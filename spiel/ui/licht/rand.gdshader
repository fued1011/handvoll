shader_type canvas_item;
render_mode unshaded;
// Der Rahmen der Miniatur: Goldleiste zwischen zwei Tintenstrichen.
uniform vec2 mass = vec2(480.0,270.0);
void fragment(){
	vec2 z = UV*mass; vec2 e = min(z,mass-z); float d = min(e.x,e.y); float w = 0.12;
	float u = 0.45+0.3*sin((z.x*0.8+z.y)/46.0)+0.45*pow(max(0.0,sin((z.x+z.y*0.6)/70.0-TIME*0.32)),18.0); vec3 g = mix(vec3(0.69,0.44,0.09),vec3(1.0,0.87,0.46),clamp(u,0.0,1.0));
	vec3 c = mix(vec3(0.263,0.165,0.118),g,smoothstep(0.35-w,0.35+w,d)*smoothstep(2.1+w,2.1-w,d));
	COLOR = vec4(c,smoothstep(2.6+w,2.6-w,d));
}
