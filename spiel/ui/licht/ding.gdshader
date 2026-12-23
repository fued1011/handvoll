shader_type canvas_item;
// Was mit einem Ding geschieht, sieht man an ihm selbst: Glut kriecht von der heißen Seite hinein, Eis setzt Kristalle an, Rauch färbt, Alter fleckt.
uniform float hitze = 0.0; uniform vec2 h_seite = vec2(1.0,0.0); uniform int h_art = 0;   // 0 glühen, 1 verkohlen, 2 bräunen, 3 schmelzen
uniform float frost = 0.0; uniform vec2 f_seite = vec2(1.0,0.0);
uniform float nass = 0.0; uniform float rauch = 0.0; uniform float kalt = 0.0; uniform float alt = 0.0;
uniform float weg = 0.0; uniform vec3 glut_farbe = vec3(1.0,0.55,0.12); uniform float blitz = 0.0; uniform vec3 blitz_farbe = vec3(1.0,0.95,0.8);
uniform vec4 ton = vec4(1.0); uniform float saat = 0.0; uniform vec2 mass = vec2(1.0,1.0);
float h2(vec2 p){ p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float rn(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ return rn(p)*0.55+rn(p*2.1+7.0)*0.3+rn(p*4.3+3.0)*0.15; }
void fragment(){
	vec4 t = texture(TEXTURE, UV); vec3 c = t.rgb; vec2 q = floor(UV*mass*32.0)/8.0+saat;
	float n = fb(q*1.3), fein = fb(q*3.1+5.0); vec3 leucht = vec3(0.0);
	if (hitze > 0.001) {
		float nah = dot(UV-0.5, h_seite)+0.5;
		float front = nah + (n-0.5)*0.55 - (1.0-hitze*1.25);
		float m = smoothstep(0.0,0.35,front); float saum = smoothstep(-0.10,0.0,front)*smoothstep(0.12,0.0,front);
		float puls = 0.85+0.15*sin(TIME*5.0+n*9.0);
		if (h_art == 0) {
			float ader = smoothstep(0.10,0.0,abs(fein-0.5))*smoothstep(-0.35,0.05,front);
			vec3 g = mix(vec3(0.75,0.09,0.02), vec3(1.0,0.72,0.22), clamp(front*1.7,0.0,1.0));
			leucht = g*(m*0.95+ader*0.8*(1.0-m))*puls; c = mix(c, c*0.45, m);
		} else if (h_art == 1) {
			c = mix(c, vec3(0.07,0.055,0.06)*(0.7+fein), m); leucht = vec3(1.0,0.42,0.08)*(saum*1.5+m*smoothstep(0.62,0.75,fein+0.08*sin(TIME*3.0+n*20.0))*0.9)*puls;
		} else if (h_art == 2) {
			c = mix(c, c*vec3(0.80,0.52,0.30), m*0.9); leucht = vec3(1.0,0.45,0.12)*saum*0.7*puls;
		} else {
			float glanz = smoothstep(0.55,0.75,fb(vec2(q.x*1.5,q.y*0.6-TIME*0.5))); c = mix(c, mix(c*vec3(0.55,0.85,1.1),vec3(0.85,0.97,1.0),glanz), m*0.85); leucht = vec3(0.5,0.35,0.2)*saum;
		}
	}
	if (rauch > 0.001) { float s = fb(q*0.9+vec2(TIME*0.15,-TIME*0.35)); c = mix(c, c*vec3(0.62,0.38,0.26)+vec3(0.05,0.03,0.02), smoothstep(0.95-rauch,1.25-rauch,s+0.25)); }
	if (alt > 0.001) { float s = smoothstep(1.02-alt*0.75,1.10-alt*0.75,fb(q*1.7+11.0)+0.28); c = mix(c, vec3(0.42,0.50,0.20)*(0.6+0.6*dot(t.rgb,vec3(0.33))), s*0.85); }
	if (kalt > 0.001) { float s = smoothstep(0.0,0.2,kalt*1.25-n); c = mix(c, vec3(dot(c,vec3(0.30,0.5,0.2)))*vec3(0.62,0.56,0.58), s); }
	if (nass > 0.001) { float s = smoothstep(0.62,0.70,fb(vec2(q.x*2.6,q.y*0.8-TIME*0.6))); c = mix(c*(1.0-0.30*nass), vec3(0.75,0.92,1.0), s*nass*0.55); }
	if (frost > 0.001) {
		float nah = dot(UV-0.5, f_seite)+0.5; float k = abs(sin(q.x*5.0+fein*7.0))*abs(sin(q.y*5.5+n*8.0));
		float m = smoothstep(0.0,0.22, nah+(k-0.5)*0.5-(1.0-frost*0.95));
		c = mix(c, mix(vec3(0.62,0.84,0.98),vec3(0.96,1.0,1.0),k), m*0.80); leucht += vec3(0.7,0.9,1.0)*step(0.985,h2(floor(q*9.0)))*m*(0.5+0.5*sin(TIME*4.0+n*30.0));
	}
	leucht *= 0.45+1.15*dot(t.rgb,vec3(0.33));      // die Form bleibt auch weißglühend lesbar
	float a = t.a;
	if (weg > 0.001) { float s = fb(q*1.9+3.0)*0.9+0.05-weg; a *= smoothstep(0.0,0.02,s); leucht += glut_farbe*smoothstep(0.13,0.0,s)*2.2; }
	c = mix(c*ton.rgb+leucht, blitz_farbe*1.15, blitz);
	COLOR = vec4(c, a*ton.a);
}
