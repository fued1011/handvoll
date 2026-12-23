shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float hitze = 0.0; uniform float schwapp = 0.0; uniform float x0 = 0.0; uniform float stand = 0.60; uniform float weg = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = floor(UV*32.0); float x = z.x/32.0+x0, y = (31.0-z.y)/32.0;
	float hoch = stand*(1.0-weg)+0.030*sin(x*7.0+TIME*3.1)+0.022*sin(x*13.0-TIME*4.3)+schwapp*(z.x/32.0-0.5)*0.5+hitze*0.10*(rn(vec2(x*14.0,TIME*9.0))-0.5);
	hoch = floor(hoch*32.0)/32.0; float f = hoch-y; vec4 c = vec4(0.0);
	if (f >= 0.0 && hoch > 0.02) {
		float d = y/max(hoch,0.05); vec3 w = mix(vec3(0.09,0.22,0.36),vec3(0.17,0.42,0.60),d);
		float k = abs(rn(vec2(x*6.0+TIME*0.5,y*7.0-TIME*0.3))-rn(vec2(x*6.0-TIME*0.4,y*7.0+TIME*0.35)+9.0)); w += vec3(0.16,0.30,0.32)*step(k,0.05)*d;
		if (f < 0.031) w = vec3(0.74,0.88,0.92); else if (f < 0.09) w = vec3(0.36,0.66,0.78);
		for (int i = 0; i < 4; i++) { float s = h2(vec2(float(i),saat)); float u = fract(TIME*(0.3+0.5*s+hitze*1.6)+s*7.0); vec2 b = floor(vec2(0.1+0.8*h2(vec2(s,2.0)),u*hoch)*32.0); vec2 q = abs(vec2(z.x,31.0-z.y)-b); if (q.x+q.y < 1.0+step(0.5,hitze) && u < 0.95) w = vec3(0.66,0.88,0.92); }
		c = vec4(w,0.90);
	}
	COLOR = c;
}
