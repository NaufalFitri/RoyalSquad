shader_type canvas_item;

uniform float hover_strength : hint_range(0.0, 1.0) = 0.0;
uniform float outline_width : hint_range(0.5, 3.0) = 1.35;
uniform vec4 outline_color : source_color = vec4(1.0, 0.86, 0.34, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * outline_width;

	float neighbor_a = 0.0;
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(-px.x, 0.0)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(0.0, -px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(px.x, px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
	neighbor_a = max(neighbor_a, texture(TEXTURE, UV + vec2(-px.x, -px.y)).a);

	float pulse = 0.82 + 0.18 * sin(TIME * 5.0);
	float is_edge = clamp((neighbor_a - tex.a) * 1.6, 0.0, 1.0);

	if (hover_strength > 0.01 && tex.a < 0.1 && is_edge > 0.15) {
		COLOR = vec4(outline_color.rgb * (1.05 + 0.15 * pulse), outline_color.a * hover_strength * is_edge * pulse);
	} else {
		vec3 lit = tex.rgb + vec3(0.09, 0.07, 0.03) * hover_strength * tex.a;
		COLOR = vec4(lit, tex.a);
	}
}
