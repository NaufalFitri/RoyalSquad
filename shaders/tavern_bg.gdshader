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

float soft_box_glow(vec2 uv, vec2 center, vec2 half_ext, float softness) {
	vec2 d = abs(uv - center) - half_ext;
	float outside = length(max(d, vec2(0.0)));
	float inside = 1.0 - smoothstep(0.0, softness, outside);
	return inside;
}

void fragment() {
	float t = mod(TIME, loop_duration) / loop_duration;
	float phase = t * LOOP_TAU;

	// Keep UV locked 1:1 with foreground cutouts (merchant counter) so there is zero seam drift.
	vec2 uv = UV;

	vec4 base = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	float base_lum = luminance(base.rgb);

	// 1. Hearth & Forge flame heat-shimmer distortion (masked strictly to bright warm flames)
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

	// 2. Warm hearth firelight pulse spilling onto stones & central rug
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

	// 5. Cool twilight moonlight breath through gothic window (warm/cool contrast)
	float d_win = dist_aspect(uv, WINDOW_POS);
	float win_pulse = 0.5 + 0.5 * sin(phase * 1.0);
	float win_mask = (1.0 - smoothstep(0.03, 0.11, d_win)) * smoothstep(0.02, 0.18, col.b - col.r);
	col += vec3(0.45, 0.65, 1.0) * win_mask * (0.08 + 0.06 * win_pulse) * glow_strength;

	// 6. Interactive station hover illumination (tighter, focused around each prop)
	if (hover_entrance > 0.001) {
		float m = soft_box_glow(uv, vec2(0.105, 0.500), vec2(0.028, 0.115), 0.028);
		col += vec3(0.95, 0.80, 0.40) * (m * 0.14 + m * smoothstep(0.15, 0.55, lum) * 0.18) * hover_entrance;
	}
	if (hover_merchant > 0.001) {
		float m = soft_box_glow(uv, vec2(0.280, 0.535), vec2(0.068, 0.095), 0.034);
		col += vec3(1.0, 0.84, 0.44) * (m * 0.12 + m * smoothstep(0.18, 0.60, lum) * 0.16) * hover_merchant;
	}
	if (hover_ledger > 0.001) {
		float m = soft_box_glow(uv, vec2(0.312, 0.835), vec2(0.045, 0.082), 0.028);
		col += vec3(1.0, 0.88, 0.50) * (m * 0.14 + m * smoothstep(0.25, 0.72, lum) * 0.20) * hover_ledger;
	}
	if (hover_fireplace > 0.001) {
		float m = soft_box_glow(uv, vec2(0.502, 0.450), vec2(0.044, 0.088), 0.032);
		col += vec3(1.0, 0.66, 0.26) * (m * 0.16 + m * smoothstep(0.22, 0.68, lum) * 0.20) * hover_fireplace;
	}
	if (hover_notice > 0.001) {
		float m = soft_box_glow(uv, vec2(0.658, 0.415), vec2(0.038, 0.060), 0.026);
		col += vec3(1.0, 0.86, 0.46) * (m * 0.14 + m * smoothstep(0.25, 0.70, lum) * 0.20) * hover_notice;
	}
	if (hover_guild_door > 0.001) {
		float m = soft_box_glow(uv, vec2(0.742, 0.400), vec2(0.028, 0.060), 0.024);
		col += vec3(1.0, 0.82, 0.36) * (m * 0.16 + m * smoothstep(0.18, 0.65, lum) * 0.22) * hover_guild_door;
	}
	if (hover_blacksmith > 0.001) {
		float m = soft_box_glow(uv, vec2(0.880, 0.485), vec2(0.062, 0.105), 0.032);
		col += vec3(1.0, 0.68, 0.28) * (m * 0.14 + m * smoothstep(0.20, 0.65, lum) * 0.18) * hover_blacksmith;
	}
	if (hover_cards > 0.001) {
		float m = soft_box_glow(uv, vec2(0.848, 0.825), vec2(0.070, 0.085), 0.030);
		col += vec3(0.95, 0.86, 0.44) * (m * 0.14 + m * smoothstep(0.22, 0.65, lum) * 0.18) * hover_cards;
	}

	COLOR = vec4(col, base.a);
}
