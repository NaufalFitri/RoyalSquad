shader_type canvas_item;

uniform float loop_duration : hint_range(4.0, 60.0) = 16.0;
uniform float glow_strength : hint_range(0.0, 2.0) = 1.0;

uniform float hover_entrance : hint_range(0.0, 1.0) = 0.0;
uniform float hover_merchant : hint_range(0.0, 1.0) = 0.0;
uniform float hover_ledger : hint_range(0.0, 1.0) = 0.0;
uniform float hover_fireplace : hint_range(0.0, 1.0) = 0.0;
uniform float hover_notice : hint_range(0.0, 1.0) = 0.0;
uniform float hover_blacksmith : hint_range(0.0, 1.0) = 0.0;
uniform float hover_cards : hint_range(0.0, 1.0) = 0.0;
uniform float hover_guild_door : hint_range(0.0, 1.0) = 0.0;

const float LOOP_TAU = 6.28318530718;
const vec2 ASPECT = vec2(1.7777778, 1.0);

const vec2 FIRE_HEARTH_POS = vec2(0.503, 0.505);
const vec2 FORGE_FIRE_POS = vec2(0.865, 0.492);
const vec2 DOOR_LANTERN_POS = vec2(0.185, 0.435);
const vec2 MERCHANT_LANTERN_POS = vec2(0.350, 0.300);
const vec2 NOTICE_LANTERN_POS = vec2(0.737, 0.400);
const vec2 CHANDELIER_POS = vec2(0.631, 0.255);
const vec2 LEDGER_CANDLE_POS = vec2(0.365, 0.718);
const vec2 TABLE_CANDLE_POS = vec2(0.602, 0.656);
const vec2 CARD_CANDLE_POS = vec2(0.885, 0.715);
const vec2 WINDOW_POS = vec2(0.240, 0.405);

float dist_aspect(vec2 uv, vec2 center) {
	return length((uv - center) * ASPECT);
}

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
	float t = mod(TIME, loop_duration) / loop_duration;
	float phase = t * LOOP_TAU;

	vec2 uv = UV;
	vec4 base = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	float base_lum = luminance(base.rgb);

	// 1. Hearth & Forge flame heat-shimmer distortion
	float d_hearth = dist_aspect(uv, FIRE_HEARTH_POS);
	float flame_hearth = (1.0 - smoothstep(0.015, 0.075, d_hearth))
		* smoothstep(0.40, 0.80, base_lum)
		* smoothstep(0.14, 0.36, base.r - base.b);
	vec2 off_hearth = vec2(
		sin(uv.y * 95.0 + phase * 6.0) * 0.0022,
		cos(uv.x * 75.0 + phase * 5.0) * 0.0010
	) * flame_hearth;

	float d_forge = dist_aspect(uv, FORGE_FIRE_POS);
	float flame_forge = (1.0 - smoothstep(0.012, 0.062, d_forge))
		* smoothstep(0.40, 0.80, base_lum)
		* smoothstep(0.14, 0.36, base.r - base.b);
	vec2 off_forge = vec2(
		sin(uv.y * 105.0 + phase * 7.0 + 1.4) * 0.0018,
		cos(uv.x * 80.0 + phase * 5.0 + 0.7) * 0.0008
	) * flame_forge;

	vec2 final_uv = clamp(uv + off_hearth + off_forge, vec2(0.001), vec2(0.999));
	vec3 col = texture(TEXTURE, final_uv).rgb;
	float lum = luminance(col);
	float lum_x = luminance(texture(TEXTURE, clamp(final_uv + vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0), vec2(0.001), vec2(0.999))).rgb);
	float lum_y = luminance(texture(TEXTURE, clamp(final_uv + vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0), vec2(0.001), vec2(0.999))).rgb);
	float edge = clamp(abs(lum_x - lum) + abs(lum_y - lum), 0.0, 1.0);

	// 2. Warm hearth firelight pulse
	float hearth_flicker = 0.80 + 0.10 * sin(phase * 3.0) + 0.06 * sin(phase * 5.0 + 1.1) + 0.04 * cos(phase * 8.0);
	float hearth_pool = 1.0 - smoothstep(0.05, 0.36, d_hearth);
	col += vec3(1.0, 0.52, 0.15) * hearth_pool * (hearth_flicker - 0.72) * 0.28 * glow_strength;
	col += vec3(1.0, 0.76, 0.32) * flame_hearth * (hearth_flicker - 0.65) * 0.42 * glow_strength;

	// 3. Blacksmith forge amber pulse
	float forge_flicker = 0.80 + 0.11 * sin(phase * 4.0 + 2.2) + 0.06 * cos(phase * 7.0);
	float forge_pool = 1.0 - smoothstep(0.04, 0.26, d_forge);
	col += vec3(1.0, 0.46, 0.14) * forge_pool * (forge_flicker - 0.72) * 0.26 * glow_strength;
	col += vec3(1.0, 0.74, 0.28) * flame_forge * (forge_flicker - 0.65) * 0.38 * glow_strength;

	// 4. Lanterns & candle halos
	float candle_flicker = 0.85 + 0.09 * sin(phase * 4.0 + 0.8) + 0.06 * cos(phase * 6.0);
	float d_door_lan = dist_aspect(uv, DOOR_LANTERN_POS);
	float d_merc_lan = dist_aspect(uv, MERCHANT_LANTERN_POS);
	float d_not_lan = dist_aspect(uv, NOTICE_LANTERN_POS);
	float d_chand = dist_aspect(uv, CHANDELIER_POS);
	float d_ledg_c = dist_aspect(uv, LEDGER_CANDLE_POS);
	float d_tbl_c = dist_aspect(uv, TABLE_CANDLE_POS);
	float d_crd_c = dist_aspect(uv, CARD_CANDLE_POS);

	float lantern_halos = (exp(-d_door_lan * 11.0) + exp(-d_merc_lan * 10.5) + exp(-d_not_lan * 11.0)) * 0.28;
	float chand_halo = exp(-d_chand * 6.5) * 0.22;
	float candle_halos = (exp(-d_ledg_c * 14.0) + exp(-d_tbl_c * 14.0) + exp(-d_crd_c * 14.0)) * 0.30;
	col += vec3(1.0, 0.72, 0.30) * (lantern_halos + chand_halo + candle_halos) * (candle_flicker - 0.70) * glow_strength;

	// 5. Cool twilight moonlight breath through gothic window
	float d_win = dist_aspect(uv, WINDOW_POS);
	float win_pulse = 0.5 + 0.5 * sin(phase * 1.0);
	float win_mask = (1.0 - smoothstep(0.03, 0.11, d_win)) * smoothstep(0.02, 0.18, col.b - col.r);
	col += vec3(0.45, 0.65, 1.0) * win_mask * (0.08 + 0.06 * win_pulse) * glow_strength;

	// 6. Contour-fitted tilted elliptical station hover illumination (no square box edges)
	if (hover_entrance > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.102, 0.495), vec2(0.048, 0.195), 0.0, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(0.95, 0.80, 0.40), hover_entrance);
	}
	if (hover_merchant > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.280, 0.535), vec2(0.095, 0.130), -0.15, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.84, 0.44), hover_merchant);
	}
	if (hover_ledger > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.312, 0.835), vec2(0.072, 0.110), 0.25, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.88, 0.50), hover_ledger);
	}
	if (hover_fireplace > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.502, 0.480), vec2(0.060, 0.130), 0.0, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.68, 0.28), hover_fireplace);
	}
	if (hover_notice > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.658, 0.410), vec2(0.056, 0.090), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.86, 0.46), hover_notice);
	}
	if (hover_guild_door > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.742, 0.400), vec2(0.045, 0.095), 0.0, 0.35);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.82, 0.36), hover_guild_door);
	}
	if (hover_blacksmith > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.875, 0.495), vec2(0.088, 0.145), -0.10, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(1.0, 0.68, 0.28), hover_blacksmith);
	}
	if (hover_cards > 0.001) {
		float m = soft_ellipse_glow(uv, vec2(0.855, 0.815), vec2(0.115, 0.105), -0.25, 0.38);
		col = apply_prop_hover(col, m, lum, edge, vec3(0.95, 0.86, 0.44), hover_cards);
	}

	COLOR = vec4(col, base.a);
}
