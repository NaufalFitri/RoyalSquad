shader_type canvas_item;

// Master loop period in seconds; matches main_menu_bg.gdshader for seamless continuous motion.
uniform float loop_duration : hint_range(4.0, 60.0) = 16.0;
uniform float mist_strength : hint_range(0.0, 1.0) = 0.24;
uniform float glow_strength : hint_range(0.0, 2.0) = 1.0;
uniform float enter_blur : hint_range(0.0, 1.0) = 0.0;
uniform vec2 enter_focus = vec2(0.5, 0.5);
uniform float hover_book : hint_range(0.0, 1.0) = 0.0;
uniform float hover_card : hint_range(0.0, 1.0) = 0.0;
uniform float hover_board : hint_range(0.0, 1.0) = 0.0;
uniform float hover_joker : hint_range(0.0, 1.0) = 0.0;

const float LOOP_TAU = 6.28318530718;
const vec2 ASPECT = vec2(1.7777778, 1.0);

// Feature coordinates normalized to tower_interior_bg.png (1344x756)
const vec2 LEFT_TORCH_POS = vec2(0.1230, 0.3303);
const vec2 RIGHT_TORCH_POS = vec2(0.9156, 0.3254);
const vec2 CANDLE_POS = vec2(0.2742, 0.6289);
const vec2 TABLE_BOOK_POS = vec2(0.1990, 0.8060);
const vec2 TABLE_CARD_POS = vec2(0.3241, 0.7768);
const vec2 WALL_BOARD_POS = vec2(0.4094, 0.4037);
const vec2 WINDOW_MOON_POS = vec2(0.7700, 0.2833);
const vec2 FLOOR_BEAM_POS = vec2(0.6200, 0.7500);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float tile_noise(vec2 p, vec2 period) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	vec2 i00 = mod(i, period);
	vec2 i10 = mod(i + vec2(1.0, 0.0), period);
	vec2 i01 = mod(i + vec2(0.0, 1.0), period);
	vec2 i11 = mod(i + vec2(1.0, 1.0), period);
	float a = hash21(i00);
	float b = hash21(i10);
	float c = hash21(i01);
	float d = hash21(i11);
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float tile_fbm(vec2 p, vec2 period) {
	float val = 0.0;
	val += 0.55 * tile_noise(p, period);
	val += 0.30 * tile_noise(p * 2.0, period * 2.0);
	val += 0.15 * tile_noise(p * 4.0, period * 4.0);
	return val;
}

float dist_aspect(vec2 uv, vec2 center) {
	return length((uv - center) * ASPECT);
}

float luminance(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	float t = mod(TIME, loop_duration) / loop_duration;
	float phase = t * LOOP_TAU;

	// Subtle breathing camera drift inside the room.
	float breathe = 0.5 - 0.5 * cos(phase);
	float zoom = 0.996 - 0.003 * breathe;
	vec2 sway = vec2(0.0008 * sin(phase), 0.0006 * sin(phase * 2.0));
	vec2 uv = (UV - 0.5) * zoom + 0.5 + sway;

	vec4 base = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	float base_lum = luminance(base.rgb);

	// 1. Left & right wall torch flame dance (strictly masked to bright flame tongues).
	float d_torch_l = dist_aspect(uv, LEFT_TORCH_POS);
	float flame_l = (1.0 - smoothstep(0.008, 0.048, d_torch_l))
		* smoothstep(0.42, 0.78, base_lum)
		* smoothstep(0.12, 0.34, base.r - base.b);
	vec2 offset_l = vec2(
		sin(uv.y * 105.0 + phase * 6.0) * 0.0024 + cos(uv.y * 65.0 - phase * 4.0) * 0.0012,
		cos(uv.x * 85.0 + phase * 5.0) * 0.0012
	) * flame_l;

	float d_torch_r = dist_aspect(uv, RIGHT_TORCH_POS);
	float flame_r = (1.0 - smoothstep(0.008, 0.048, d_torch_r))
		* smoothstep(0.42, 0.78, base_lum)
		* smoothstep(0.12, 0.34, base.r - base.b);
	vec2 offset_r = vec2(
		sin(uv.y * 105.0 + phase * 6.0 + 1.9) * 0.0024 + cos(uv.y * 65.0 - phase * 4.0 + 0.8) * 0.0012,
		cos(uv.x * 85.0 + phase * 5.0 + 1.4) * 0.0012
	) * flame_r;

	// 2. Table candle flame gentle sway.
	float d_candle = dist_aspect(uv, CANDLE_POS);
	float flame_c = (1.0 - smoothstep(0.004, 0.025, d_candle))
		* smoothstep(0.55, 0.88, base_lum)
		* smoothstep(0.10, 0.30, base.r - base.b);
	vec2 offset_c = vec2(
		sin(uv.y * 130.0 + phase * 5.0 + 0.5) * 0.0014,
		0.0
	) * flame_c;

	vec2 final_uv = clamp(uv + offset_l + offset_r + offset_c, vec2(0.001), vec2(0.999));
	vec3 col = texture(TEXTURE, final_uv).rgb;
	float lum = luminance(col);

	// 3. Warm flickering firelight on the left & right stone walls.
	float flicker_l = 0.78
		+ 0.11 * sin(phase * 3.0)
		+ 0.07 * sin(phase * 5.0 + 1.2)
		+ 0.04 * cos(phase * 8.0 + 0.5);
	float wall_glow_l = 1.0 - smoothstep(0.04, 0.27, d_torch_l);
	col += vec3(1.0, 0.54, 0.16) * wall_glow_l * (flicker_l - 0.72) * 0.32 * glow_strength;
	col += vec3(1.0, 0.76, 0.34) * flame_l * (flicker_l - 0.68) * 0.42 * glow_strength;

	float flicker_r = 0.78
		+ 0.11 * sin(phase * 3.0 + 2.1)
		+ 0.07 * sin(phase * 5.0 + 3.4)
		+ 0.04 * cos(phase * 8.0 + 1.9);
	float wall_glow_r = 1.0 - smoothstep(0.04, 0.27, d_torch_r);
	col += vec3(1.0, 0.54, 0.16) * wall_glow_r * (flicker_r - 0.72) * 0.32 * glow_strength;
	col += vec3(1.0, 0.76, 0.34) * flame_r * (flicker_r - 0.68) * 0.42 * glow_strength;

	// 4. Candlelight shimmer on the oak table, tome, and scrolls.
	float candle_flicker = 0.84 + 0.10 * sin(phase * 4.0 + 0.9) + 0.06 * cos(phase * 6.0);
	float candle_halo = exp(-d_candle * 14.0) * (candle_flicker - 0.74);
	col += vec3(1.0, 0.72, 0.32) * candle_halo * 0.40 * glow_strength;

	// 5. Arcane card on the war table pulsing gently.
	float d_card = dist_aspect(uv, TABLE_CARD_POS);
	float card_pulse = 0.5 + 0.5 * sin(phase * 2.0 - 0.6);
	float card_mask = (1.0 - smoothstep(0.012, 0.062, d_card))
		* smoothstep(0.08, 0.30, col.r - col.b);
	col += vec3(1.0, 0.80, 0.28) * (exp(-d_card * 18.0) * 0.14 + card_mask * 0.16) * (0.65 + 0.35 * card_pulse) * glow_strength;

	// 6. Drifting clouds & moonlit glow through the Gothic window.
	float window_box = smoothstep(0.66, 0.69, uv.x)
		* (1.0 - smoothstep(0.80, 0.83, uv.x))
		* smoothstep(0.14, 0.18, uv.y)
		* (1.0 - smoothstep(0.52, 0.57, uv.y));
	float sky_through_window = window_box
		* smoothstep(0.02, 0.12, col.b - col.r)
		* (1.0 - smoothstep(0.45, 0.68, lum));
	vec2 win_period = vec2(4.0, 3.0);
	vec2 win_uv = uv * win_period + vec2(-t * win_period.x, 0.0) + win_period;
	float win_cloud = smoothstep(0.44, 0.85, tile_fbm(win_uv, win_period));
	col += vec3(0.32, 0.44, 0.68) * win_cloud * sky_through_window * 0.28 * mist_strength;

	float d_moon = dist_aspect(uv, WINDOW_MOON_POS);
	float moon_pulse = 0.5 + 0.5 * sin(phase);
	col += vec3(0.66, 0.80, 1.0) * exp(-d_moon * 10.0) * window_box * (0.06 + 0.05 * moon_pulse) * glow_strength;

	// Soft moonlight dust drift across the stone floor beam.
	float d_beam = dist_aspect(uv, FLOOR_BEAM_POS);
	float beam_mask = exp(-d_beam * 3.8) * smoothstep(0.55, 0.72, uv.y);
	vec2 dust_period = vec2(5.0, 4.0);
	vec2 dust_uv = uv * dust_period + vec2(t * dust_period.x, 0.0) + dust_period;
	float dust_wisp = smoothstep(0.45, 0.85, tile_fbm(dust_uv, dust_period));
	col += vec3(0.55, 0.68, 0.88) * beam_mask * (0.04 + 0.08 * dust_wisp) * (0.75 + 0.25 * moon_pulse);

	// 7. Interactive prop hover highlights inside the tower.
	if (hover_book > 0.001) {
		vec2 bd = (uv - TABLE_BOOK_POS) * vec2(1.0, 1.85);
		float book_dist = length(bd * ASPECT);
		float book_glow = exp(-book_dist * 6.5) * 0.28 + (1.0 - smoothstep(0.06, 0.22, book_dist)) * smoothstep(0.20, 0.65, lum) * 0.44;
		col += vec3(1.0, 0.88, 0.50) * book_glow * hover_book;
	}
	if (hover_card > 0.001) {
		float card_hover_glow = exp(-d_card * 10.5) * 0.48 + card_mask * 0.46;
		col += vec3(1.0, 0.86, 0.36) * card_hover_glow * hover_card;
	}
	if (hover_board > 0.001) {
		vec2 board_d = abs(uv - WALL_BOARD_POS);
		float board_box = (1.0 - smoothstep(0.068, 0.082, board_d.x))
			* (1.0 - smoothstep(0.175, 0.198, board_d.y));
		float board_rim = smoothstep(0.056, 0.072, board_d.x) * (1.0 - smoothstep(0.072, 0.084, board_d.x)) * (1.0 - smoothstep(0.180, 0.198, board_d.y))
			+ smoothstep(0.160, 0.182, board_d.y) * (1.0 - smoothstep(0.182, 0.200, board_d.y)) * (1.0 - smoothstep(0.072, 0.084, board_d.x));
		col += vec3(1.0, 0.84, 0.44) * (board_box * 0.18 + clamp(board_rim, 0.0, 1.0) * 0.48) * hover_board;
	}
	if (hover_joker > 0.001) {
		vec2 joker_pos = vec2(0.735, 0.455);
		float d_joker = dist_aspect(uv, joker_pos);
		float joker_glow = exp(-d_joker * 7.5) * 0.36 + window_box * exp(-d_joker * 3.8) * 0.30;
		col += vec3(0.68, 0.48, 1.0) * joker_glow * hover_joker;
		col += vec3(1.0, 0.84, 0.42) * exp(-d_joker * 12.0) * 0.25 * hover_joker;
	}

	if (enter_blur > 0.001) {
		vec2 dir = (final_uv - enter_focus) * enter_blur * 0.020;
		vec3 blur_acc = col * 0.34;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir * 0.5, vec2(0.001), vec2(0.999))).rgb * 0.26;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir, vec2(0.001), vec2(0.999))).rgb * 0.22;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir * 1.5, vec2(0.001), vec2(0.999))).rgb * 0.18;
		col = mix(col, blur_acc, clamp(enter_blur, 0.0, 1.0));
	}

	COLOR = vec4(col, base.a);
}
