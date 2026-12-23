shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float u = 0.0; uniform vec3 farbe = vec3(1.0,0.8,0.5); uniform float kraft = 1.0; uniform float saat = 0.0;
void fragment(){ vec2 p = (UV-0.5)*2.0; float d = length(p); float r = 0.92*(1.0-pow(1.0-u,3.0)); float b = 0.14*(1.0-u)+0.02; COLOR = vec4(farbe*(smoothstep(b,0.0,abs(d-r))*0.8+smoothstep(r,0.0,d)*0.18)*(1.0-u)*(1.0-u)*kraft,1.0); }
