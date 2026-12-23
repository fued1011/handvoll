shader_type canvas_item;
render_mode unshaded;
// Weiches Feuer: Zungen steigen ruhig auf, außen rot und durchsichtig, innen hell.
uniform float saat = 0.0; uniform float kraft = 1.0; uniform float breite = 1.0; uniform vec2 mass = vec2(24.0);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p = vec2(UV.x*2.0-1.0,1.0-UV.y); float t = TIME*1.05+saat; float e = mass.x/24.0;
	p.x += (rn(vec2(p.y*2.0-t*1.1,saat))-0.5)*0.55*p.y;
	float zu = rn(vec2(p.x*3.0*e+saat,p.y*1.4-t*1.6))*0.55+rn(vec2(p.x*6.0*e-saat,p.y*2.8-t*2.4))*0.30+rn(vec2(p.x*12.0*e+saat,p.y*6.0-t*3.4))*0.15;
	float f = kraft*(1.0-pow(abs(p.x)/breite,2.4))*(0.35+1.0*zu)-p.y;
	vec3 c = mix(vec3(0.55,0.06,0.02),vec3(0.95,0.30,0.05),smoothstep(0.0,0.20,f)); c = mix(c,vec3(1.0,0.62,0.16),smoothstep(0.16,0.42,f)); c = mix(c,vec3(1.0,0.92,0.62),smoothstep(0.40,0.80,f));
	COLOR = vec4(c,smoothstep(0.0,0.10,f));
}
