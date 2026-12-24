shader_type canvas_item;
render_mode unshaded;
void fragment(){ COLOR = vec4(texture(TEXTURE,UV).rgb,1.0); }
