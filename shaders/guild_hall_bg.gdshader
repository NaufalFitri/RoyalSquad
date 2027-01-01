shader_type canvas_item;

uniform float hover_back : hint_range(0.0, 1.0) = 0.0;
uniform float hover_rankings : hint_range(0.0, 1.0) = 0.0;
uniform float hover_atelier : hint_range(0.0, 1.0) = 0.0;
uniform float hover_vault : hint_range(0.0, 1.0) = 0.0;
uniform float hover_wargate : hint_range(0.0, 1.0) = 0.0;

float luminance(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float soft_ellipse_glow(vec2 uv, vec2 center, vec2 radii, float angle_rad, float softness) {
	vec2 d = uv - center;
	float cs = cos(angle_rad);
	float sn = sin(angle_rad);
	vec2 rd = vec2(d.x * cs + d.y * sn, -d.x * sn + d.y * cs);
	float ell = length(rd / max(radii, vec2(0.001)));
	return 1.0 - smoothstep(1.0 - softness, 1.0 + softness, ell);
}

vec3 apply_prop_hover(vec3 col, float mask, float lum, float edge, vec3 tint, float strength) {
	float detail_mask = smoothstep(0.08, 0.48, lum) * 0.72 + smoothstep(0.04, 0.22, edge) * 0.95;
	return col + tint * mask * (0.04 + 0.22 * detail_mask) * strength;
}

void fragment() {
	vec2 uv = UV;
	vec4 base = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	vec3 col = base.rgb;
	float lum = luminance(col);
	float lum_x = luminance(texture(TEXTURE, clamp(uv + vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0), vec2(0.001), vec2(0.999))).rgb);
	float lum_y = luminance(texture(TEXTURE, clamp(uv + vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0), vec2(0.001), vec2(0.999))).rgb);
	float edge = clamp(abs(lum_x - lum) + abs(lum_y - lum), 0.0, 1.0);

	if (hover_back > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.094, 0.515), vec2(0.052, 0.185), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.80, 0.40), hover_back);
	}
	if (hover_rankings > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.222, 0.388), vec2(0.062, 0.092), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.86, 0.46), hover_rankings);
	}
	if (hover_atelier > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.275, 0.555), vec2(0.088, 0.105), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.78, 0.38), hover_atelier);
	}
	if (hover_vault > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.518, 0.470), vec2(0.108, 0.195), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.84, 0.40), hover_vault);
	}
	if (hover_wargate > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.876, 0.485), vec2(0.075, 0.215), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(0.62, 0.86, 1.0), hover_wargate);
	}

	COLOR = vec4(col, base.a);
}
