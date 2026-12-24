shader_type canvas_item;
render_mode unshaded;
// Eine Lage Landschaft in voller Farbe. Tageszeit färbt sie, Ferne liegt im Dunst, Pigmentkorn hält sie auf dem Pergament.
uniform sampler2D form : repeat_enable, filter_linear;
uniform vec3 tag = vec3(1.0); uniform vec3 nebel; uniform float dunst = 0.3; uniform float versatz = 0.0; uniform vec2 mass; uniform vec2 bild;
uniform vec2 schein_ort = vec2(0.0); uniform float glut = 0.0;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 z = UV*mass; vec2 o = vec2(z.x+versatz,z.y); vec4 m = texture(form, vec2(o.x,clamp(o.y,0.5,bild.y-0.5))/bild);
	vec3 c = m.rgb*(1.0+0.15*(rn(o*0.055)-0.5)+0.09*(rn(o*0.7)-0.5)+0.07*(rn(o*2.1)-0.5)); c = mix(c*tag,nebel,dunst);
	vec2 a = (z-schein_ort)/vec2(170.0,34.0); c += vec3(0.24,0.13,0.03)*exp(-dot(a,a))*glut;
	COLOR = vec4(c,m.a);
}
