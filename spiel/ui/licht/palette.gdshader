shader_type canvas_item;
render_mode unshaded;
// Letzter Schritt: jeder Bildpunkt wird mit Raster auf die feste Palette gelegt. Flächen, die schon genau passen, bleiben ruhig.
uniform sampler2D lut : filter_nearest, repeat_disable;
uniform float raster = 0.062;
vec3 nimm(vec3 c){ c = clamp(c,0.0,1.0); vec3 q = floor(c*63.0+0.5); return texelFetch(lut, ivec2(int(q.r)+int(mod(q.b,8.0))*64, int(q.g)+int(floor(q.b/8.0))*64), 0).rgb; }
void fragment(){
	vec2 p = floor(UV/TEXTURE_PIXEL_SIZE); vec3 c = texture(TEXTURE,UV).rgb; vec3 g = nimm(c);
	vec2 a = mod(p,2.0), b = mod(floor(p/2.0),2.0); float m = (abs(a.x-a.y)*2.0+a.y)*4.0+abs(b.x-b.y)*2.0+b.y;
	float l = dot(c,vec3(0.3,0.59,0.11));
	COLOR = vec4(distance(g,c) < 0.022 ? g : nimm(c+(m/16.0-0.47)*raster*(0.55+l)),1.0);
}
