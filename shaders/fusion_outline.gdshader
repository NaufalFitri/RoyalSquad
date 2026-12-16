shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform float outline_width : hint_range(0.0, 4.0, 1.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * outline_width;
	
	float neighbor_alpha = 0.0;
	if (outline_width > 0.0) {
		neighbor_alpha = max(neighbor_alpha, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
		neighbor_alpha = max(neighbor_alpha, texture(TEXTURE, UV + vec2(-px.x, 0.0)).a);
		neighbor_alpha = max(neighbor_alpha, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
		neighbor_alpha = max(neighbor_alpha, texture(TEXTURE, UV + vec2(0.0, -px.y)).a);
	}
	
	float is_outline = step(0.1, neighbor_alpha) * (1.0 - step(0.1, tex.a));
	vec4 final_color = mix(tex * COLOR, outline_color, is_outline * outline_color.a);
	final_color.a = max(tex.a * COLOR.a, is_outline * outline_color.a);
	COLOR = final_color;
}
