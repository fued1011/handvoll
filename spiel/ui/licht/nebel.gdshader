shader_type canvas_item;
render_mode unshaded;
uniform vec3 farbe; uniform float dichte = 0.5; uniform float weg = 0.0; uniform float saat = 0.0; uniform vec2 mass;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = floor(UV*mass); vec2 p = vec2((z.x+floor(weg))/100.0+TIME*0.05+saat, z.y/32.0+saat);
	float n = rn(p)*0.6+rn(p*2.1+3.0-TIME*0.03)*0.4; float a = smoothstep(0.2,0.8,n)*smoothstep(0.0,0.5,UV.y)*smoothstep(1.0,0.55,UV.y);
	COLOR = vec4(farbe, a*dichte);
}
