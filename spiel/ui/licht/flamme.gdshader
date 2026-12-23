shader_type canvas_item;
render_mode unshaded;
// Gezeichnetes Feuer: harte Farbstufen mit Tuscherand, damit es zur Zeichnung passt.
uniform float saat = 0.0; uniform float kraft = 1.0; uniform float breite = 1.0; uniform float rand = 1.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return rn(p)*0.55+rn(p*2.1+7.0)*0.3+rn(p*4.3+3.0)*0.15; }
void fragment(){
	vec2 p = vec2((UV.x-0.5)*2.0, 1.0-UV.y); float t = TIME*1.9+saat;
	p.x += (rn(vec2(p.y*2.2-t*1.3,saat))-0.5)*0.75*p.y;
	float zunge = rn(vec2(p.x*3.4+saat, p.y*1.5-t*1.7))*0.62+rn(vec2(p.x*5.5-saat, p.y*3.2-t*2.9))*0.38;
	float hoch = kraft*(1.0-pow(abs(p.x)/breite,2.2))*(0.42+0.90*zunge);
	float f = hoch-p.y;
	vec4 c = vec4(0.0);
	if (f > 0.0) c = vec4(0.075,0.043,0.06,rand);
	if (f > 0.045*rand) c = vec4(0.88,0.23,0.05,1.0);
	if (f > 0.13) c = vec4(1.0,0.48,0.10,1.0);
	if (f > 0.27) c = vec4(1.0,0.77,0.24,1.0);
	if (f > 0.47) c = vec4(1.0,0.95,0.70,1.0);
	COLOR = c;
}
