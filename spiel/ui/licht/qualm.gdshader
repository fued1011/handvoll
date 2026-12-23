shader_type canvas_item;
render_mode unshaded;
uniform float saat = 0.0; uniform float weg = 0.0; uniform vec3 farbe = vec3(0.70,0.64,0.72);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return rn(p)*0.55+rn(p*2.1+7.0)*0.3+rn(p*4.3+3.0)*0.15; }
void fragment(){
	vec2 p = (UV-0.5)*2.0; float t = TIME*0.55+saat; float w = atan(p.y,p.x);
	float r = 0.60+0.16*abs(sin(w*2.5+t*0.25))+0.09*abs(sin(w*4.0-t*0.35+1.0))+0.05*sin(t*1.7);
	float f = r*(1.0-weg*0.4)-length(p*vec2(0.96,1.12)); float s = rn(p*2.6+vec2(-t*0.7,t*0.9)+3.0*rn(p*1.7+t*0.4));
	vec3 c = farbe*(0.62+0.42*smoothstep(0.35,0.62,s)+0.26*(0.5-p.y*0.6));
	if (f < 0.055) c = vec3(0.12,0.08,0.11);
	COLOR = vec4(c, smoothstep(0.0,0.015,f)*(0.90-0.90*smoothstep(0.35,1.0,weg+0.35*s*step(0.01,weg))));
}
