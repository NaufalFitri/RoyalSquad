shader_type canvas_item;

uniform float hover_strength : hint_range(0.0, 1.0) = 0.0;
uniform float outline_width : hint_range(0.5, 2.0) = 0.90;
uniform vec4 outline_color : source_color = vec4(1.0, 0.86, 0.48, 0.58);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * outline_width;

	float neighbor_a = 0.0;
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(-px.x, 0.0)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(0.0, -px.y)).a);

	float pulse = 0.88 + 0.12 * sin(TIME * 4.0);
	float is_edge = clamp(neighbor_a - tex.a, 0.0, 1.0);

	if (hover_strength > 0.01 && tex.a < 0.1 && is_edge > 0.25) {
		COLOR = vec4(outline_color.rgb, outline_color.a * hover_strength * is_edge * pulse);
	} else {
		vec3 lit = tex.rgb + vec3(0.035, 0.025, 0.01) * hover_strength * tex.a;
		COLOR = vec4(lit, tex.a);
	}
}
