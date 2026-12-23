shader_type canvas_item;
render_mode unshaded;
// Letzter Schritt: jeder Bildpunkt wird mit Raster auf die feste Palette gelegt. Flächen, die schon genau passen, bleiben ruhig.
// Passt der Bildschirm nicht ganzzahlig, werden nur die Kanten zwischen zwei Punkten anteilig gemischt, damit alle Punkte gleich groß wirken.
uniform sampler2D lut : filter_nearest, repeat_disable;
uniform float raster = 0.062;
vec3 nimm(vec3 c){ c = clamp(c,0.0,1.0); vec3 q = floor(c*63.0+0.5); return texelFetch(lut, ivec2(int(q.r)+int(mod(q.b,8.0))*64, int(q.g)+int(floor(q.b/8.0))*64), 0).rgb; }
vec3 punkt(sampler2D bild, vec2 p){
	vec3 c = texelFetch(bild, ivec2(clamp(p, vec2(0.0), vec2(textureSize(bild,0))-1.0)), 0).rgb; vec3 g = nimm(c);
	vec2 a = mod(p,2.0), b = mod(floor(p/2.0),2.0); float m = (abs(a.x-a.y)*2.0+a.y)*4.0+abs(b.x-b.y)*2.0+b.y;
	float l = dot(c,vec3(0.3,0.59,0.11));
	return distance(g,c) < 0.022 ? g : nimm(c+(m/16.0-0.47)*raster*(0.55+l));
}
void fragment(){
	vec2 t = UV/TEXTURE_PIXEL_SIZE;
	vec2 w = max(fwidth(t), vec2(0.0001));
	vec2 von = floor(t-w*0.49), bis = floor(t+w*0.49);
	vec2 u = clamp((t+w*0.49-bis)/(w*0.98), 0.0, 1.0);
	vec3 c = punkt(TEXTURE, bis);
	if (von.x < bis.x) c = mix(punkt(TEXTURE, vec2(von.x,bis.y)), c, u.x);
	if (von.y < bis.y) {
		vec3 d = punkt(TEXTURE, vec2(bis.x,von.y));
		if (von.x < bis.x) d = mix(punkt(TEXTURE, von), d, u.x);
		c = mix(d, c, u.y);
	}
	COLOR = vec4(c,1.0);
}
