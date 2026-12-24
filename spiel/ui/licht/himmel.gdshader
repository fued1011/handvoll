shader_type canvas_item;
render_mode unshaded;
// Der Himmel einer Buchmalerei: Pigmentgrund mit goldenem Rautennetz, dahinter eine Scheibe aus Blattgold mit Strahlen. Der Glanz wandert langsam über das Gold.
uniform vec3 oben; uniform vec3 mitte; uniform vec3 horizont; uniform vec3 mond_farbe; uniform vec2 mass = vec2(480.0,270.0);
uniform vec2 mond = vec2(0.72,0.2); uniform float mond_r = 0.10; uniform float nacht = 0.0; uniform float weg = 0.0; uniform float polarlicht = 0.0; uniform float wolken = 0.5;
const vec3 TINTE = vec3(0.263,0.165,0.118);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
vec3 gold(vec2 z, float s){ float u = 0.42+0.26*sin((z.x*0.8+z.y)/38.0+s)+0.16*(rn(z*0.05+s)-0.5)+0.07*(rn(z*1.3)-0.5); float g = pow(max(0.0,sin((z.x+z.y*0.6)/70.0-TIME*0.32+rn(z*0.03)*1.6)),18.0); return mix(vec3(0.69,0.44,0.09),vec3(1.0,0.87,0.46),clamp(u+g*0.45,0.0,1.0)); }
float kapsel(vec2 p, vec2 m, float l, float r){ p -= m; p.x = max(abs(p.x)-l,0.0); return length(p)-r; }
float ballen(vec2 p, float s){ float d = kapsel(p,vec2(0.0,0.5),17.0+3.0*s,2.6); for (int i = 0; i < 5; i++) { float k = float(i)-2.0; d = min(d,length(p-vec2(k*8.0+s*2.0,-3.0-4.4*(1.0-abs(k)*0.36)))-(6.2-abs(k)*0.9)); } return d; }
void fragment(){
	vec2 z = UV*mass; vec2 d = z-mond*mass; float r = length(d), R = min(mond_r*mass.y*1.45,70.0), w = 0.22;
	vec3 c = mix(oben,mitte,smoothstep(0.02,0.62,UV.y)); c = mix(c,horizont,0.75*smoothstep(0.42,0.86,UV.y)); c *= 1.0+0.09*(rn(z*0.045)-0.5)+0.07*(rn(z*0.9)-0.5)+0.05*(rn(z*2.3)-0.5);
	vec2 q = z+vec2(weg*0.03,0.0)+0.35*vec2(rn(z*0.12),rn(z*0.12+7.0)); float Z = 22.0; vec2 a = vec2(q.x+q.y,q.x-q.y); vec2 m = mod(a,Z); vec2 e = min(m,Z-m); float netz = min(e.x,e.y)/1.414; vec2 v = m-Z*0.5; float rr = length(v)/1.414;
	float blume = max(smoothstep(0.95,0.65,rr),smoothstep(0.55,0.25,abs(rr-2.7))*step(0.15,cos(4.0*atan(v.y,v.x))));
	float li = max(smoothstep(0.42,0.16,netz)*0.9,blume); float dicht = mix(0.95,0.45,smoothstep(0.15,0.75,UV.y)); c = mix(c,gold(z,1.0),li*dicht);
	// Strahlen: abwechselnd gerade und geschwungen
	float an = atan(d.y,d.x); float n = 24.0; float k = floor((an/6.2832+0.5)*n); float x = fract((an/6.2832+0.5)*n)-0.5; float gerade = step(0.5,fract(k*0.5+0.1)); float ll = mix(R*1.62,R*1.85,gerade); float u = (r-R*1.12)/(ll-R*1.12); x += (1.0-gerade)*0.16*sin(u*9.0); float b = 0.30*(1.0-u); float str = (b-abs(x))*r*6.2832/n; float st = step(0.0,u)*step(u,1.0);
	c = mix(c,TINTE,st*smoothstep(-0.45-w,-0.45+w,str)); c = mix(c,gold(z,3.0),st*smoothstep(-w,w,str));
	c = mix(c,TINTE,smoothstep(R*1.10+0.35+w,R*1.10+0.35-w,r)); c = mix(c,vec3(0.76,0.20,0.15),smoothstep(R*1.10-0.2+w,R*1.10-0.2-w,r)); c = mix(c,TINTE,smoothstep(R+0.6+w,R+0.6-w,r)); c = mix(c,gold(z*0.7,0.0)*(1.0-0.16*smoothstep(R*0.7,R,r)),smoothstep(R+w,R-w,r));
	for (int i = 0; i < 5; i++) { float s = h2(vec2(float(i),7.0)); vec2 o = vec2(mod(float(i)*131.0+s*60.0-weg*0.05*(0.6+0.6*s),mass.x+170.0)-85.0,30.0+float(i)*14.0+s*16.0); vec2 p = z-o; float f = ballen(p,s); float da = 0.55+0.45*wolken; float ju = smoothstep(0.45,0.15,abs(f+2.0)); vec3 wo = mix(vec3(0.985,0.945,0.86),mix(mitte,vec3(1.0),0.45),smoothstep(-5.0,3.5,p.y)*0.8); wo = mix(wo,mix(oben,vec3(1.0),0.25),ju*0.7); c = mix(c,TINTE,smoothstep(0.42+w,0.42-w,f)*0.9); c = mix(c,wo,smoothstep(w,-w,f)); }
	COLOR = vec4(c,1.0);
}
