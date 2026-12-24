shader_type canvas_item;
render_mode unshaded;
// Letzter Schritt: Papierfaser. Steht still.
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec3 c = texture(TEXTURE,UV).rgb; vec2 p = UV*vec2(1920.0,1080.0);
	float k = rn(p*0.55)*0.5+rn(p*0.19+7.0)*0.5-0.5; c *= 1.0+0.07*k; COLOR = vec4(c+0.012*k,1.0);
}
