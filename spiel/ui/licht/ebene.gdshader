shader_type canvas_item;
render_mode unshaded;
uniform sampler2D form : repeat_enable, filter_linear;
uniform vec3 nah; uniform vec3 nebel; uniform vec3 kante; uniform vec3 fenster = vec3(1.0,0.72,0.32);
uniform float tiefe = 0.5; uniform float versatz = 0.0; uniform float dunst = 0.5; uniform float kraft = 0.5; uniform float lichter = 1.0;
void fragment(){
	vec4 m = texture(form, vec2(UV.x*0.75+versatz, UV.y));
	vec3 c = mix(nah,nebel,tiefe)*(0.5+m.r*1.35);
	c += kante*m.g*kraft;
	c = mix(c, nebel, smoothstep(0.25,1.0,UV.y)*dunst);
	c = mix(c, fenster*1.25, m.b*lichter);
	COLOR = vec4(c, m.a);
}
