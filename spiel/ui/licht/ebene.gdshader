shader_type canvas_item;
render_mode unshaded;
// Landschaft in zwei Tönen: Tinte und ein Licht. Je ferner, desto heller die Tinte.
uniform sampler2D form : repeat_enable, filter_linear;
uniform vec3 licht; uniform vec3 nebel; uniform vec3 dunkel = vec3(0.05); uniform float tiefe = 0.5; uniform float dunst = 0.4; uniform float versatz = 0.0; uniform vec2 mass; uniform vec2 bild;
uniform float schein = 0.0; uniform vec2 schein_ort = vec2(0.0); uniform float glut = 0.0; uniform float schwelle = 0.5; uniform float boden = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = UV*mass; vec2 q = vec2(z.x+versatz,z.y);
	vec4 m = texture(form, vec2(q.x,clamp(q.y,0.5,bild.y-0.5))/bild);
	float l = dot(m.rgb,vec3(0.33));
	float zug = rn(vec2(q.x*0.035-q.y*0.02,q.y*0.62))*0.7+rn(vec2(q.x*0.11,q.y*1.1+4.0))*0.3;       // lange Schnitte
	vec2 a = (z-schein_ort)/vec2(190.0,46.0); float feuer = exp(-dot(a,a))*glut;
	float h = mix(l*0.9+0.12,0.40-0.0035*z.y,boden)+feuer*0.55; float w = 0.03;
	float an = smoothstep(-w,w,h-schwelle*(0.45+zug*0.95));
	vec3 tinte = mix(dunkel,nebel,tiefe); vec3 hell = mix(mix(nebel,licht,0.45),vec3(0.95,0.50,0.16),clamp(feuer*2.0,0.0,1.0));
	COLOR = vec4(mix(tinte,mix(tinte,hell,1.0-tiefe*0.55),an), smoothstep(0.42,0.58,m.a));
}
