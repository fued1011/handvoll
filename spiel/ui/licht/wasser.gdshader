shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float hitze = 0.0; uniform float schwapp = 0.0; uniform float x0 = 0.0; uniform float stand = 0.60; uniform float weg = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	float x = UV.x+x0, y = 1.0-UV.y;
	float hoch = stand*(1.0-weg)+0.020*sin(x*7.0+TIME*1.4)+0.012*sin(x*13.0-TIME*2.0)+schwapp*(UV.x-0.5)*0.5+hitze*0.05*(rn(vec2(x*9.0,TIME*3.0))-0.5);
	float f = hoch-y; float d = clamp(y/max(hoch,0.05),0.0,1.0); vec3 w = mix(vec3(0.03,0.13,0.24),vec3(0.10,0.38,0.52),d*d);
	float k = abs(rn(vec2(x*5.0+TIME*0.22,y*6.0-TIME*0.12))-rn(vec2(x*5.0-TIME*0.18,y*6.0+TIME*0.15)+9.0)); w += vec3(0.14,0.30,0.32)*smoothstep(0.10,0.0,k)*d*0.8;
	w = mix(w,vec3(0.40,0.72,0.82),smoothstep(0.09,0.02,f)*0.7); w = mix(w,vec3(0.86,0.96,0.98),smoothstep(0.030,0.012,f));
	for (int i = 0; i < 4; i++) { float s = h2(vec2(float(i),saat)); float u = fract(TIME*(0.14+0.2*s+hitze*0.7)+s*7.0); vec2 b = vec2(0.1+0.8*h2(vec2(s,2.0)),u*hoch); float q = distance(vec2(UV.x,y),b); float ra = 0.016+0.014*s+0.012*hitze; w += vec3(0.5,0.7,0.75)*smoothstep(0.010,0.0,abs(q-ra))*(1.0-u)*0.7; }
	COLOR = vec4(w,smoothstep(0.0,0.012,f)*0.92*step(0.02,hoch));
}
