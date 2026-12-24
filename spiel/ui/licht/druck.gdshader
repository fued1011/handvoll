shader_type canvas_item;
render_mode unshaded;
// Lebender Holzschnitt: Der Schnittplan sagt für jede Stelle, wie hell es sein muss, damit sie Farbe zeigt. Alles andere ist Tinte.
uniform vec4 lichter[8];            // Ort (xy, in Bildeinheiten), Radius, Kraft
uniform int zahl = 0;
uniform float grund = 0.3;          // so hell ist es ohne Licht
uniform vec2 himmel = vec2(0.45,-0.9); uniform float himmel_kraft = 0.12;
uniform vec3 ton = vec3(1.0); uniform float licht_mal = 1.0; uniform float hoechst = 2.0;
varying vec2 ort; varying vec4 mal; varying vec2 ax; varying vec2 ay;
void vertex(){ ort = (MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).xy; mal = COLOR; ax = normalize(MODEL_MATRIX[0].xy); ay = normalize(MODEL_MATRIX[1].xy); }
void fragment(){
	vec4 t = texture(TEXTURE,UV); vec3 p = texture(NORMAL_TEXTURE,UV).rgb;
	vec2 n = ax*(p.g*2.0-1.0)-ay*(p.b*2.0-1.0);
	float h = grund+himmel_kraft*dot(n,himmel); float warm = 0.0;
	for (int i = 0; i < zahl; i++) {
		vec2 d = lichter[i].xy-ort; float l = length(d); float f = max(0.0,1.0-l/lichter[i].z); f = f*f*lichter[i].w;
		float k = f*(0.75+0.65*dot(n,d/max(l,6.0))); h += max(k,0.0); warm += max(k,0.0);
	}
	h = min(grund+(h-grund)*licht_mal,hoechst)*mal.r; float w = max(fwidth(p.r),0.035);
	float farbe = smoothstep(-w,w,h-p.r)*step(p.r,0.985);
	float hell = smoothstep(-w,w,h-0.62-p.r*0.75);                       // dritte Platte: Licht
	vec3 c = t.rgb*mix(vec3(1.0),ton,step(0.02,p.r)); c = mix(c,min(c*1.18+vec3(0.10,0.07,0.02),vec3(1.0)),hell*0.8); c = mix(c,c*vec3(1.10,0.97,0.80),min(warm,1.0)*0.5);
	COLOR = vec4(mix(vec3(0.078,0.055,0.063),c,farbe), t.a*mal.a);
}
