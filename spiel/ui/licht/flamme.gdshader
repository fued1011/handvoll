shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float kraft = 1.0; uniform float breite = 1.0; uniform vec2 mass = vec2(24.0);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = floor(UV*mass); vec2 p = vec2((z.x+0.5)/mass.x*2.0-1.0, 1.0-(z.y+0.5)/mass.y); float t = floor(TIME*18.0)/18.0*2.1+saat;
	float e = mass.x/24.0; p.x += (rn(vec2(p.y*2.4-t*1.4,saat))-0.5)*0.7*p.y;
	float zu = rn(vec2(p.x*3.6*e+saat,p.y*1.6-t*1.9))*0.6+rn(vec2(p.x*7.0*e-saat,p.y*3.4-t*3.1))*0.4;
	float f = kraft*(1.0-pow(abs(p.x)/breite,2.4))*(0.35+1.0*zu)-p.y+(h2(z+floor(TIME*18.0))-0.5)*0.10;
	vec4 c = vec4(0.0);
	if (f > 0.0) c = vec4(0.580,0.165,0.141,1.0); if (f > 0.08) c = vec4(0.80,0.247,0.122,1.0); if (f > 0.17) c = vec4(0.933,0.420,0.122,1.0); if (f > 0.29) c = vec4(0.984,0.612,0.204,1.0); if (f > 0.44) c = vec4(1.0,0.808,0.361,1.0); if (f > 0.64) c = vec4(1.0,0.957,0.698,1.0);
	COLOR = c;
}
