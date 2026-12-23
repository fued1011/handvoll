shader_type canvas_item;
render_mode unshaded;
// Letzter Schritt: sanfte Tonkurve, Schatten leicht ins Blaue, Lichter ins Warme. Kein Raster, kein Korn, nichts bewegt sich.
void fragment(){
	vec3 c = texture(TEXTURE,UV).rgb; float l = dot(c,vec3(0.3,0.59,0.11));
	c = mix(vec3(l),c,0.94); c = mix(c,c*c*(3.0-2.0*c),0.28); c += vec3(-0.004,0.0,0.012)*(1.0-l)*(1.0-l); c *= mix(vec3(1.0),vec3(1.03,1.0,0.95),l);
	COLOR = vec4(c,1.0);
}
