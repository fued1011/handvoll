shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float weg = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = floor(UV*40.0); vec2 p = (z+0.5)/20.0-1.0; float t = TIME*0.6+saat;
	float n = rn(p*2.2+vec2(t*0.4,t*1.1))*0.6+rn(p*4.6+vec2(-t*0.6,t*1.7))*0.4; float d = (0.92-length(p*vec2(0.86,1.05)))*1.3+(n-0.5)*0.95-weg*1.3;
	vec2 a = mod(z,2.0), b = mod(floor(z/2.0),2.0); float m = ((abs(a.x-a.y)*2.0+a.y)*4.0+abs(b.x-b.y)*2.0+b.y)/16.0;
	float e = d+(m-0.5)*0.22; vec3 c = vec3(0.42,0.40,0.47); if (e > 0.62) { c = vec3(0.75,0.74,0.78); } else if (e > 0.36) { c = vec3(0.58,0.56,0.63); }
	COLOR = vec4(c, step(m*0.55+0.04,d));
}
