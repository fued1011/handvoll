shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float weg = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return rn(p)*0.5+rn(p*2.1+7.0)*0.3+rn(p*4.3+3.0)*0.2; }
void fragment(){
	vec2 p = UV*2.0-1.0; float t = TIME*0.28+saat; float w = fb(p*1.4+vec2(0.0,t*0.8));
	float n = fb(p*2.0+vec2(t*0.3,t*1.1)+w*1.4); float d = (0.92-length(p*vec2(0.86,1.05)))*1.3+(n-0.5)*0.9-weg*1.3;
	vec3 c = mix(vec3(0.30,0.28,0.34),vec3(0.74,0.72,0.76),smoothstep(0.25,0.75,n+0.25*(-p.y)*0.6)); COLOR = vec4(c,smoothstep(0.0,0.55,d)*0.88);
}
