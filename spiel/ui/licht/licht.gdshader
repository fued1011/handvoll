shader_type canvas_item;
render_mode unshaded;
// Weiches Licht auf fertig gemalten Flächen: Feuer und Laternen wärmen ihre Umgebung, sonst bleibt die Farbe, wie sie ist.
uniform vec4 lichter[8];            // Ort (xy, in Bildeinheiten), Radius, Kraft
uniform int zahl = 0;
uniform float grund = 1.0; uniform float licht_mal = 1.0; uniform float hoechst = 1.15;
uniform vec3 ton = vec3(1.0); uniform float fern = 0.0;       // Dunst zwischen uns und den Häusern
varying vec2 ort; varying vec4 mal;
void vertex(){ ort = (MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).xy; mal = COLOR; }
void fragment(){
	vec4 t = texture(TEXTURE,UV); float w = 0.0;
	for (int i = 0; i < zahl; i++) { float f = max(0.0,1.0-length(lichter[i].xy-ort)/lichter[i].z); w += f*f*lichter[i].w; }
	w = min(w*licht_mal,1.0); float h = min(grund+w*0.55,hoechst);
	vec3 c = t.rgb*mix(vec3(1.0),vec3(1.10,0.99,0.84),w)*h; float fenster = smoothstep(0.85,0.95,t.r)*smoothstep(0.65,0.75,t.g)*smoothstep(0.55,0.40,t.b);
	c = mix(c,ton,fern*(1.0-fenster)); COLOR = vec4(c*mal.rgb,t.a*mal.a);
}
