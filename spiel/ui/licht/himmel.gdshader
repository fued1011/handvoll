shader_type canvas_item;
render_mode unshaded;
uniform vec3 oben; uniform vec3 mitte; uniform vec3 horizont; uniform vec3 mond_farbe;
uniform vec2 mond = vec2(1380.0, 230.0); uniform float mond_r = 120.0;
uniform float nacht = 0.0; uniform float weg = 0.0; uniform float polarlicht = 0.0; uniform float wolken = 0.5; uniform int stufen = 5;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<stufen;i++){ s+=a*rn(p); p=p*2.03+17.1; a*=0.5; } return s; }
void fragment(){
	vec2 p = UV*vec2(1920.0,1080.0);
	float y = p.y/690.0 + (fbm(p*vec2(0.0018,0.006))-0.5)*0.16;
	vec3 c = mix(oben, mitte, smoothstep(0.0,0.62,y));
	c = mix(c, horizont, smoothstep(0.42,1.0,y));
	vec2 z = floor(p/38.0), q = fract(p/38.0)-0.5; float r = h2(z);
	if (r > 0.72) { vec2 o = (vec2(h2(z+3.1),h2(z+7.7))-0.5)*0.7; float d = length(q-o)*38.0; float f = 0.55+0.45*sin(TIME*(1.0+3.0*h2(z+1.3))+r*40.0);
		c += vec3(1.0,0.95,0.85)*(smoothstep(1.9*h2(z+9.0)+0.7,0.0,d)+0.12*exp(-d*0.5)*step(0.95,r))*f*nacht*(1.0-smoothstep(0.35,0.9,y)); }
	if (polarlicht > 0.01) { float w = fbm(vec2(p.x*0.0022+TIME*0.02, 3.0)); float b = p.y-120.0-w*260.0; float s = fbm(vec2(p.x*0.018+TIME*0.12, 9.0));
		float a = smoothstep(90.0,0.0,b)*smoothstep(-230.0,0.0,b)*(0.35+0.9*s); c += mix(vec3(0.15,0.95,0.6),vec3(0.55,0.3,1.0),clamp(-b/200.0,0.0,1.0))*a*polarlicht; }
	float d = distance(p,mond); vec2 m = (p-mond)/mond_r;
	float hof = max(d-mond_r,0.0); vec3 li0 = mix(mond_farbe,horizont,0.45)*(0.50*exp(-hof/min(mond_r*0.45,90.0))+0.30*exp(-hof/min(mond_r*2.2,420.0))); c = 1.0-(1.0-min(c,vec3(1.0)))*(1.0-li0);
	float sch = smoothstep(mond_r+1.2,mond_r-1.2,d);
	float kr = fbm(m*2.3+4.0); float fl = smoothstep(0.46,0.52,kr)*0.16+smoothstep(0.60,0.63,fbm(m*5.0+1.0))*0.10;
	vec3 mk = mond_farbe*(1.10-fl)*(0.98+0.10*dot(m,vec2(0.5,-0.6)));
	c = mix(c, mk, sch);
	vec2 u = vec2(p.x*0.0017+weg*0.00009+TIME*0.004, p.y*0.0085);
	float n = fbm(u+vec2(0.0,2.0)), n2 = fbm(u+vec2(0.0,2.0)+normalize(mond-p)*vec2(0.03,0.09));
	float band = smoothstep(0.05,0.35,p.y/690.0)*smoothstep(1.05,0.7,p.y/690.0);
	float k = smoothstep(0.62-wolken*0.2,0.72-wolken*0.18,n)*band;
	float li = clamp((n-n2)*7.0,0.0,1.0);
	c = mix(c, mix(mix(oben,mitte,0.75), mix(horizont,mond_farbe,0.45), li*0.85+0.08), k*mix(0.82,0.38,sch));
	COLOR = vec4(c,1.0);
}
