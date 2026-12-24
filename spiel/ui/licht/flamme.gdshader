shader_type canvas_item;
render_mode unshaded;
// Feuer aus vier Druckplatten: Tinte, Rot, Orange, Gelb, Creme. Harte Kanten, ruhige Zungen.
uniform float saat = 0.0; uniform float kraft = 1.0; uniform float breite = 1.0; uniform vec2 mass = vec2(24.0);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p = vec2(UV.x*2.0-1.0,1.0-UV.y); float t = TIME*0.75+saat; float e = mass.x/24.0;
	float x = UV.x*3.2*e*0.8+(rn(vec2(p.y*2.2-t*1.2,saat))-0.5)*0.9*p.y; float z = floor(x), q = fract(x)-0.5;
	float ho = 0.0; for (int i = -1; i <= 1; i++) { float s = h2(vec2(z+float(i),saat)); float hh = (0.62+0.55*s)*(0.86+0.14*sin(t*(2.0+s*2.0)+s*9.0)); float d = abs(q-float(i)-0.25*(s-0.5)); ho = max(ho,hh*(1.0-pow(d/(0.62),1.35))); }
	float f = kraft*ho-p.y*0.92+(rn(vec2(UV.x*26.0*e,p.y*3.0-t*1.5))-0.5)*0.10;
	float w = fwidth(f)+0.004; vec3 c = vec3(0.078,0.055,0.063);
	c = mix(c,vec3(0.76,0.20,0.09),smoothstep(0.05-w,0.05+w,f)); c = mix(c,vec3(0.95,0.52,0.14),smoothstep(0.17-w,0.17+w,f)); c = mix(c,vec3(0.98,0.77,0.25),smoothstep(0.36-w,0.36+w,f)); c = mix(c,vec3(1.0,0.93,0.74),smoothstep(0.58-w,0.58+w,f));
	COLOR = vec4(c,smoothstep(-w,w,f));
}
