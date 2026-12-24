shader_type canvas_item;
render_mode unshaded;
// Gemalte Flammen: Zinnober, Mennige, Gold, mit Sepiarand.
uniform float saat = 0.0; uniform float kraft = 1.0; uniform float breite = 1.0; uniform vec2 mass = vec2(24.0);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p = vec2(UV.x*2.0-1.0,1.0-UV.y); float t = TIME*0.75+saat; float e = mass.x/24.0;
	float x = UV.x*3.2*e*0.8+(rn(vec2(p.y*2.0-t*1.1,saat))-0.5)*0.8*p.y; float z = floor(x), q = fract(x)-0.5;
	float ho = 0.0; for (int i = -1; i <= 1; i++) { float s = h2(vec2(z+float(i),saat)); float hh = (0.62+0.5*s)*(0.88+0.12*sin(t*(2.0+s*2.0)+s*9.0)); float d = abs(q-float(i)-0.25*(s-0.5)); ho = max(ho,hh*(1.0-pow(d/0.62,1.5))); }
	float f = kraft*ho-p.y*0.92; float w = fwidth(f)+0.004; vec3 c = vec3(0.80,0.19,0.13);
	c = mix(c,vec3(0.92,0.50,0.17),smoothstep(0.12-w,0.12+w,f)); c = mix(c,vec3(0.97,0.78,0.27),smoothstep(0.32-w,0.32+w,f)); c = mix(c,vec3(1.0,0.95,0.80),smoothstep(0.55-w,0.55+w,f));
	c = mix(vec3(0.263,0.165,0.118),c,smoothstep(0.035-w,0.035+w,f));
	COLOR = vec4(c,smoothstep(-w,w,f));
}
