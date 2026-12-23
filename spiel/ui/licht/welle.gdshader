shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float u = 0.0; uniform vec3 farbe = vec3(1.0,0.8,0.5); uniform float kraft = 1.0; uniform float saat = 0.0;
float h1(float x){ return fract(sin(x*91.7+saat)*4375.5); }
void fragment(){ vec2 p = (UV-0.5)*2.0; float d = length(p); float w = floor((atan(p.y,p.x)/6.28318+0.5)*26.0); float r = 0.92*(1.0-pow(1.0-u,3.0)); float b = 0.05*(1.0-u)+0.012; COLOR = vec4(farbe*step(abs(d-r),b)*step(u*1.3-0.35,h1(w))*(1.0-u)*kraft,1.0); }
