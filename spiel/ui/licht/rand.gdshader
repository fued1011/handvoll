shader_type canvas_item;
render_mode unshaded;
void fragment(){ vec2 q = (UV-0.5)*vec2(1.0,0.92); COLOR = vec4(0.02,0.012,0.045, smoothstep(0.34,0.82,length(q)*1.22)*0.75); }
