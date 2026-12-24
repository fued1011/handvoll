shader_type canvas_item;
render_mode unshaded;
// Ein glatter Abendhimmel: Verlauf, drei Lichthöfe um den Mond, ein paar klare Wolken.
uniform vec3 oben; uniform vec3 mitte; uniform vec3 horizont; uniform vec3 mond_farbe; uniform vec2 mass = vec2(480.0,270.0);
uniform vec2 mond = vec2(0.72,0.2); uniform float mond_r = 0.10; uniform float nacht = 0.0; uniform float weg = 0.0; uniform float polarlicht = 0.0; uniform float wolken = 0.5;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float kapsel(vec2 p, vec2 m, float l, float r){ p -= m; p.x = max(abs(p.x)-l,0.0); return length(p)-r; }
float wolke(vec2 p, float s){      // liegende Kapseln, unten bündig
	float d = kapsel(p,vec2(0.0,0.0),30.0+14.0*s,3.6); d = min(d,kapsel(p,vec2(-8.0+10.0*s,-5.0),15.0+6.0*s,4.2)); d = min(d,kapsel(p,vec2(4.0-9.0*s,-10.5),6.0+4.0*s,3.8)); return d; }
void fragment(){
	vec2 z = UV*mass; vec2 d = z-mond*mass; float r = length(d), R = mond_r*mass.y; float w = 0.25;
	vec3 c = mix(oben,mitte,smoothstep(-0.05,0.45,UV.y)); c = mix(c,horizont,smoothstep(0.30,0.78,UV.y));
	for (int i = 1; i < 4; i++) c = mix(c,mond_farbe,0.10*smoothstep(R+13.0*float(i)*(0.85+0.15*float(i))+w,R+13.0*float(i)*(0.85+0.15*float(i))-w,r));
	vec2 g = floor(z/19.0); vec2 so = (g+0.2+0.6*vec2(h2(g+4.0),h2(g+8.0)))*19.0; float gr = 0.35+0.45*h2(g+1.0); c = mix(c,mond_farbe,step(0.72,h2(g*0.731+3.0))*smoothstep(gr+0.2,gr-0.1,length(z-so))*smoothstep(0.50,0.25,UV.y)*smoothstep(0.25,0.7,nacht)*0.85);
	c = mix(c,mix(vec3(0.35,0.85,0.70),mitte,0.35),polarlicht*0.35*smoothstep(0.42,0.10,UV.y)*smoothstep(0.35,0.75,rn(vec2(z.x*0.022+z.y*0.012,1.0+z.y*0.004))));
	float m = smoothstep(R+w,R-w,r); vec3 mo = mond_farbe; vec3 kr = mix(mond_farbe,horizont,0.30)*0.95;
	mo = mix(mo,kr,max(max(smoothstep(0.24*R+w,0.24*R-w,length(d-vec2(-0.30,-0.22)*R)),smoothstep(0.17*R+w,0.17*R-w,length(d-vec2(0.36,0.12)*R))),smoothstep(0.12*R+w,0.12*R-w,length(d-vec2(-0.10,0.46)*R)))); c = mix(c,mo,m);
	for (int i = 0; i < 6; i++) { float s = h2(vec2(float(i),7.0)); vec2 o = vec2(mod(float(i)*113.0+s*60.0-weg*0.05*(0.6+0.6*s),mass.x+170.0)-85.0,24.0+float(i)*13.5+s*16.0); float e = wolke(z-o,s); c = mix(c,mix(mix(mitte,horizont,0.35),mond_farbe,0.16+0.12*s),smoothstep(w,-w,e)*(0.55+0.35*wolken)); }
	COLOR = vec4(c,1.0);
}
