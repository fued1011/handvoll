shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float kraft = 0.5; uniform float weg = 0.0; uniform vec2 mass;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){ vec2 z = floor(UV*mass)/mass; float w = 0.05+z.x*0.40; float d = abs(z.y-0.5-z.x*0.12)/w; float a = smoothstep(1.0,0.2,d)*pow(1.0-z.x,1.4)*(0.65+0.5*rn(vec2(z.x*7.0+weg*0.02,z.y*9.0+TIME*0.2))); COLOR = vec4(vec3(1.0,0.84,0.52)*a*kraft,1.0); }
