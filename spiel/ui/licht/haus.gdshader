shader_type canvas_item;
render_mode unshaded;
uniform vec3 licht = vec3(0.6); uniform vec3 nebel = vec3(0.2);
void fragment(){
	vec4 t = texture(TEXTURE,UV); vec3 c = mix(t.rgb*(licht*1.15+0.18), nebel, 0.06);
	float fenster = smoothstep(0.80,0.95,t.r)*smoothstep(0.35,0.5,t.g)*smoothstep(0.90,0.75,t.b);      // Fenster und Feuer leuchten selbst
	COLOR = vec4(mix(c,t.rgb*vec3(1.0,0.86,0.62),fenster),t.a);
}
