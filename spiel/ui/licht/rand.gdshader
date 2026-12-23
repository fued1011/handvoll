shader_type canvas_item;
render_mode unshaded;
uniform vec3 farbe = vec3(0.02,0.01,0.04); uniform float staerke = 0.8;
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
void fragment(){
	vec2 q = (UV-0.5)*vec2(1.0,0.92); float v = smoothstep(0.32,0.80,length(q)*1.22);
	float k = h2(floor(UV*vec2(960.0,540.0))+fract(TIME)*97.0);
	COLOR = vec4(farbe + vec3(k)*0.02, v*staerke + 0.018*k);
}
