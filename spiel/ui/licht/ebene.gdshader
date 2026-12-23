shader_type canvas_item;
render_mode unshaded;
uniform sampler2D form : repeat_enable, filter_linear;
uniform vec3 licht; uniform vec3 nebel; uniform float tiefe = 0.5; uniform float dunst = 0.4; uniform float versatz = 0.0; uniform vec2 mass; uniform vec2 bild;
uniform float schein = 0.0; uniform vec2 schein_ort = vec2(0.0); uniform float glut = 0.0;
void fragment(){
	vec2 z = UV*mass; 
	vec4 m = texture(form, vec2(z.x+versatz,clamp(z.y,0.5,bild.y-0.5))/bild);
	vec3 c = m.rgb*licht*1.25; c += m.rgb*licht*smoothstep(0.45,0.8,dot(m.rgb,vec3(0.33)))*0.5;
	c = mix(c, nebel, clamp(tiefe+dunst*smoothstep(0.3,1.0,min(1.0,z.y/bild.y)),0.0,1.0));
	vec2 a = (z-schein_ort)/vec2(170.0,30.0); c += m.rgb*vec3(1.0,0.50,0.20)*exp(-dot(a,a))*glut;                     // Feuerschein auf der Straße
	vec2 b = (z-schein_ort-vec2(250.0,4.0))/vec2(120.0,16.0); c += m.rgb*vec3(1.0,0.86,0.55)*exp(-dot(b,b))*schein;   // Scheinwerfer
	COLOR = vec4(c, m.a);
}
