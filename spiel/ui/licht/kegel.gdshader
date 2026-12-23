shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec3 farbe = vec3(1.0,0.86,0.55); uniform float kraft = 0.5; uniform float weg = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	float x = UV.x, w = 0.06+x*0.44; float d = abs(UV.y-0.5-x*0.10)/w;
	float a = smoothstep(1.0,0.0,d)*pow(1.0-x,1.5);
	a *= 0.72+0.45*rn(vec2(x*7.0+weg*0.006,UV.y*9.0+TIME*0.15));
	COLOR = vec4(farbe*a*kraft,1.0);
}
