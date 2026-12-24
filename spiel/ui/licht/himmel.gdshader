shader_type canvas_item;
render_mode unshaded;
// Geschnittener Himmel: Ringe aus Stichen um den Mond, je näher, desto dichter. Nichts flimmert, die Stiche stehen.
uniform vec3 oben; uniform vec3 mitte; uniform vec3 horizont; uniform vec3 mond_farbe; uniform vec2 mass = vec2(480.0,270.0);
uniform vec2 mond = vec2(0.72,0.2); uniform float mond_r = 0.10; uniform float nacht = 0.0; uniform float weg = 0.0; uniform float polarlicht = 0.0; uniform float wolken = 0.5;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<4;i++){ s+=a*rn(p); p=p*2.03+17.1; a*=0.5; } return s; }
void fragment(){
	vec2 z = UV*mass; vec2 mp = mond*mass; vec2 d = z-mp; float r = length(d), R = mond_r*mass.y;
	float wob = (fbm(z*0.028)-0.5)*16.0; float rr = r+wob*smoothstep(R,R+50.0,r);
	float abst = 4.6; float k = floor(rr/abst); float q = abs(fract(rr/abst)-0.5)*2.0;
	vec2 pr = d/max(r,0.01)*(k+0.5)*abst; float hk = h2(vec2(k,3.0))*60.0; float s = rn(pr/34.0+hk)*0.72+rn(pr/11.0+hk*1.7)*0.28;      // auf dem Ring abgetastet: keine Naht
	float hell = 0.92*exp(-max(r-R,0.0)/70.0)+0.36*smoothstep(0.15,0.75,UV.y)+0.10; float breit = clamp((hell-s*0.95)*2.2+0.12,0.0,0.92);
	float w = fwidth(rr/abst)*2.0+0.02; float stich = smoothstep(q-w,q+w,breit);
	vec3 tinte = oben*0.62; vec3 f = mix(mitte,horizont,clamp(smoothstep(0.25,0.72,UV.y)+0.9*exp(-max(r-R,0.0)/34.0),0.0,1.0));
	vec3 c = mix(tinte,f,stich);
	vec2 y = z+vec2(weg*0.05,0.0); float wo = fbm(vec2(y.x*0.0085,y.y*0.036)+9.0); float wf = fwidth(wo)*0.8+0.0004; float ka = smoothstep(-wf,wf,wo-0.60+wolken*0.10);        // Wolken: schwarze Bänder mit heller Oberkante
	float rnd = smoothstep(-wf,wf,fbm(vec2(y.x*0.0085,(y.y+2.2)*0.036)+9.0)-0.60+wolken*0.10)*(1.0-ka); float bd = step(0.0,0.56-UV.y);
	float m = smoothstep(R+0.35,R-0.35,r); float kr = fbm(d/R*2.1+4.0); float fl = smoothstep(0.0,0.015,kr-0.56); float sch = smoothstep(0.0,0.05,rn(vec2(d.x*0.10-d.y*0.05,(d.y+d.x*0.35)*0.42))-0.42-0.55*smoothstep(0.9,-0.5,dot(d/R,vec2(-0.6,0.7))));
	vec3 mo = mix(mond_farbe,mix(mond_farbe,horizont,0.75),max(fl*0.8,sch*0.55)); c = mix(c,tinte,smoothstep(R+2.6,R+2.0,r)); c = mix(c,mo,m);
	c = mix(c,tinte*0.8,ka*bd); c = mix(c,mix(mond_farbe,horizont,0.55),rnd*bd*(0.35+0.65*exp(-r/150.0)));
	vec2 g = floor(z/15.0); float st = h2(g*0.731+3.0); vec2 so = (g+0.25+0.5*vec2(h2(g+4.0),h2(g+8.0)))*15.0; vec2 e = abs(z-so); float gr = 1.0+1.5*h2(g+1.0); float stern = step(0.86,st)*smoothstep(0.25,0.0,e.x*e.y*6.0/gr+max(e.x,e.y)/gr-0.75)*(1.0-m)*(1.0-ka*bd)*smoothstep(0.55,0.3,UV.y)*smoothstep(0.2,0.6,nacht); c = mix(c,mond_farbe,stern);
	COLOR = vec4(c,1.0);
}
