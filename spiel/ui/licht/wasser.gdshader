shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float hitze = 0.0; uniform float schwapp = 0.0; uniform float x0 = 0.0; uniform float stand = 0.66; uniform float weg = 0.0; uniform float links = 1.0; uniform float rechts = 1.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return rn(p)*0.55+rn(p*2.1+7.0)*0.3+rn(p*4.3+3.0)*0.15; }
void fragment(){
	float x = UV.x+x0; float y = 1.0-UV.y;
	float hoch = stand*(1.0-weg)+0.035*sin(x*7.5+TIME*3.1)+0.022*sin(x*13.0-TIME*4.3)+schwapp*(UV.x-0.5)*0.5+hitze*0.05*(rn(vec2(x*14.0,TIME*9.0))-0.5);
	float f = hoch-y; vec4 c = vec4(0.0);
	if (f > 0.0) {
		float d = clamp(y/max(hoch,0.05),0.0,1.0); vec3 w = mix(vec3(0.10,0.27,0.46),vec3(0.25,0.62,0.85),d);
		float k = abs(rn(vec2(x*5.0+TIME*0.35,y*6.0-TIME*0.2))-rn(vec2(x*5.0-TIME*0.3,y*6.0+TIME*0.25)+9.0)); w += vec3(0.35,0.55,0.6)*smoothstep(0.07,0.0,k)*0.45*d;
		if (f < 0.10) w = mix(vec3(0.84,0.97,1.0),w,smoothstep(0.055,0.10,f));
		for (int i = 0; i < 5; i++) { float s = h2(vec2(float(i),saat)); float u = fract(TIME*(0.25+0.5*s+hitze*1.2)+s*7.0); vec2 b = vec2(0.12+0.76*h2(vec2(s,2.0))+0.03*sin(u*12.0),u*hoch); float r = 0.018+0.025*s+0.03*hitze; float q = distance(vec2(UV.x,y),b); w = mix(w,vec3(0.80,0.95,1.0),smoothstep(0.012,0.0,abs(q-r))*step(u,0.94)*(0.35+0.65*hitze)); }
		// Eigener Rand wie bei allen Waren; liegt daneben auch Wasser, fließt beides zusammen.
		float e = min(min(mix(1.0,UV.x-0.03,links),mix(1.0,0.97-UV.x,rechts)),y-0.03);
		vec2 ek = vec2(max(0.13-min(mix(1.0,UV.x-0.03,links),mix(1.0,0.97-UV.x,rechts)),0.0),max(0.13-(y-0.03),0.0)); if (ek.x>0.0&&ek.y>0.0) e = 0.13-length(ek);
		if (f < 0.035 || e < 0.035) w = vec3(0.075,0.043,0.06);
		else if (e < 0.075) w = mix(w,vec3(0.45,0.80,0.98),0.45);
		c = vec4(w,0.95*smoothstep(0.0,0.012,e));
	}
	COLOR = c;
}
