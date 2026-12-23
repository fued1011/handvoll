shader_type canvas_item;
render_mode unshaded;
uniform vec3 oben; uniform vec3 mitte; uniform vec3 horizont; uniform vec3 mond_farbe; uniform vec2 mass = vec2(480.0,270.0);
uniform vec2 mond = vec2(0.72,0.2); uniform float mond_r = 0.10; uniform float nacht = 0.0; uniform float weg = 0.0; uniform float polarlicht = 0.0; uniform float wolken = 0.5;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<4;i++){ s+=a*rn(p); p=p*2.03+17.1; a*=0.5; } return s; }
void fragment(){
	vec2 z = UV*mass; vec2 p = z/mass.y; float y = p.y/0.66;   // Einheit: Bildhöhe
	vec3 c = mix(oben,mitte,smoothstep(0.0,0.6,y)); c = mix(c,horizont,smoothstep(0.35,1.0,y));
	vec2 sz = floor(z/7.0); float r = h2(sz*0.731+3.0); vec2 so = (sz+0.2+0.6*vec2(h2(sz+4.0),h2(sz+8.0)))*7.0; if (r > 0.80) c += vec3(1.0,0.95,0.85)*smoothstep(0.62*h2(sz+2.0)+0.22,0.0,distance(z,so))*(0.35+0.65*h2(sz+9.0))*nacht*smoothstep(0.85,0.3,y);
	if (polarlicht > 0.01) { float w = fbm(vec2(p.x*2.4+TIME*0.02,3.0)); float b = p.y-0.12-w*0.26; float s = fbm(vec2(p.x*20.0+TIME*0.12,9.0)); c += mix(vec3(0.10,0.80,0.55),vec3(0.35,0.25,0.9),clamp(-b/0.2,0.0,1.0))*smoothstep(0.09,0.0,b)*smoothstep(-0.24,0.0,b)*(0.25+0.8*s)*polarlicht; }
	vec2 mp = mond*mass/mass.y; float d = distance(p,mp); vec2 m = (p-mp)/mond_r; float hof = max(d-mond_r,0.0);
	vec3 li = mix(mond_farbe,horizont,0.5)*(0.34*exp(-hof/0.05)+0.26*exp(-hof/0.24)); c = 1.0-(1.0-min(c,vec3(1.0)))*(1.0-li);
	float sch = smoothstep(mond_r+0.0012,mond_r-0.0012,d); float kr = fbm(m*2.3+4.0); float fl = smoothstep(0.40,0.56,kr)*0.22+smoothstep(0.54,0.66,fbm(m*5.0+1.0))*0.12;
	c = mix(c, mond_farbe*(1.05-fl)*(0.90+0.24*dot(m,vec2(0.5,-0.6))), sch);
	vec2 u = vec2(p.x*1.7+weg*0.0008+TIME*0.004,p.y*8.5); float n = fbm(u), n2 = fbm(u+normalize(mp-p+0.0001)*vec2(0.03,0.09));
	float band = smoothstep(0.05,0.3,y)*smoothstep(1.05,0.7,y); float k = smoothstep(0.54-wolken*0.2,0.78-wolken*0.18,n)*band;
	c = mix(c, mix(mix(oben,mitte,0.8),mix(horizont,mond_farbe,0.4),clamp((n-n2)*7.0,0.0,1.0)*0.85+0.05), k*mix(0.8,0.45,sch));
	COLOR = vec4(c,1.0);
}
