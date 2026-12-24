shader_type canvas_item;
render_mode unshaded;
// Eine Lage Landschaft: Grundton und Lichtseite, nach unten im Dunst.
uniform sampler2D form : repeat_enable, filter_linear;
uniform vec3 dunkel; uniform vec3 hell; uniform vec3 nebel; uniform float dunst = 0.3; uniform float versatz = 0.0; uniform vec2 mass; uniform vec2 bild;
uniform vec2 schein_ort = vec2(0.0); uniform float glut = 0.0;
void fragment(){
	vec2 z = UV*mass; vec4 m = texture(form, vec2(z.x+versatz,clamp(z.y,0.5,bild.y-0.5))/bild);
	vec3 c = mix(dunkel,hell,m.r); c = mix(c,nebel,dunst*smoothstep(0.35,1.0,UV.y));
	vec2 a = (z-schein_ort)/vec2(170.0,34.0); c += vec3(0.42,0.22,0.06)*exp(-dot(a,a))*glut;
	COLOR = vec4(c,m.a);
}
