shader_type canvas_item;
render_mode unshaded, blend_add;
// Druckwelle: ein gezeichneter Ring, der ausfranst und in Bögen zerfällt.
uniform float u = 0.0; uniform vec3 farbe = vec3(1.0,0.8,0.5); uniform float kraft = 1.0; uniform float saat = 0.0;
float h1(float x){ return fract(sin(x*91.7+saat)*4375.5); }
float r1(float x){ float i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f); return mix(h1(i),h1(i+1.0),f); }
void fragment(){
	vec2 p = (UV-0.5)*2.0; float d = length(p), w = (atan(p.y,p.x)/6.28318+0.5)*18.0;
	float r = 0.92*(1.0-pow(1.0-u,3.0)); float n = mix(r1(w),r1(w-18.0),smoothstep(17.0,18.0,w));
	float b = (0.055*(1.0-u)+0.005)*(0.45+1.0*n);
	float ring = smoothstep(b,b*0.72,abs(d-r))*step(u*1.25-0.30,n);
	float fein = smoothstep(0.012,0.006,abs(d-r*0.78))*step(u*1.6-0.4,1.0-n);
	float fuell = smoothstep(r,0.0,d)*pow(1.0-u,3.0)*0.18;
	COLOR = vec4(farbe*(ring*0.8*(1.0-u*0.7)+fein*0.6*(1.0-u)+fuell)*min(kraft,1.3),1.0);
}
