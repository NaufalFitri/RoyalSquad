shader_type canvas_item;

// Master loop period in seconds; every harmonic and noise drift wraps cleanly at loop_duration.
uniform float loop_duration : hint_range(4.0, 60.0) = 16.0;
uniform float mist_strength : hint_range(0.0, 1.0) = 0.28;
uniform float star_twinkle_strength : hint_range(0.0, 2.0) = 1.15;
uniform float glow_strength : hint_range(0.0, 2.0) = 1.0;
uniform float enter_blur : hint_range(0.0, 1.0) = 0.0;
uniform vec2 enter_focus = vec2(0.1646, 0.3611);

const float LOOP_TAU = 6.28318530718;
const vec2 ASPECT = vec2(1.7777778, 1.0);

// Feature coordinates normalized to main_,menu2.png (1672x941)
const vec2 TORCH_POS = vec2(0.1106, 0.3450);
const vec2 CARD_POS = vec2(0.3875, 0.4303);
const vec2 MOON_POS = vec2(0.7689, 0.1261);
const vec2 PHOENIX_POS = vec2(0.8822, 0.2409);
const vec2 BOW_POS = vec2(0.9329, 0.7937);
const vec2 DRAGON_EYE_POS = vec2(0.7420, 0.5050);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// Strictly periodic 2D value noise over `period` so scrolling by `period` loops seamlessly.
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

	// Subtle, seamless camera breathing zoom (starts slightly zoomed in to avoid edge clamping).
	float breathe = 0.5 - 0.5 * cos(phase);
	float zoom = 0.995 - 0.004 * breathe;
	vec2 sway = vec2(0.0012 * sin(phase), 0.0008 * sin(phase * 2.0));
	vec2 uv = (UV - 0.5) * zoom + 0.5 + sway;

	// Sample base color first to build color-aware localized masks (protects stone walls from warping).
	vec4 base = texture(TEXTURE, clamp(uv, vec2(0.001), vec2(0.999)));
	float base_lum = luminance(base.rgb);

	// 1. Localized torch flame dance (strictly masked to bright warm flame pixels).
	float d_torch = dist_aspect(uv, TORCH_POS);
	float torch_flame_mask = (1.0 - smoothstep(0.008, 0.045, d_torch))
		* smoothstep(0.42, 0.78, base_lum)
		* smoothstep(0.10, 0.32, base.r - base.b);
	vec2 torch_offset = vec2(
		sin(uv.y * 110.0 + phase * 6.0) * 0.0024 + cos(uv.y * 68.0 - phase * 4.0) * 0.0012,
		cos(uv.x * 90.0 + phase * 5.0) * 0.0012
	) * torch_flame_mask;

	// 2. Localized Phoenix fire plume shimmer (strictly masked to glowing orange feathers/tail).
	vec2 phoenix_delta = (uv - PHOENIX_POS) * vec2(1.0, 1.15);
	float d_phoenix = length(phoenix_delta * ASPECT);
	float phoenix_fire_mask = (1.0 - smoothstep(0.04, 0.17, d_phoenix))
		* smoothstep(0.18, 0.48, base.r - base.b)
		* smoothstep(0.32, 0.68, base.r);
	vec2 phoenix_offset = vec2(
		sin(uv.y * 62.0 + phase * 3.0) * 0.0016,
		cos(uv.x * 48.0 - phase * 4.0) * 0.0020
	) * phoenix_fire_mask;

	// 3. Localized glowing card aura ripple (very subtle shimmer on the card face only).
	float d_card = dist_aspect(uv, CARD_POS);
	float card_face_mask = (1.0 - smoothstep(0.015, 0.068, d_card))
		* smoothstep(0.45, 0.80, base_lum)
		* smoothstep(0.08, 0.28, base.r - base.b);
	vec2 card_offset = vec2(
		sin(uv.y * 80.0 - phase * 3.0),
		cos(uv.x * 80.0 + phase * 2.0)
	) * 0.0008 * card_face_mask;

	vec2 final_uv = clamp(uv + torch_offset + phoenix_offset + card_offset, vec2(0.001), vec2(0.999));
	vec3 col = texture(TEXTURE, final_uv).rgb;
	float lum = luminance(col);

	// 4. Warm flickering torchlight inside the stone tower arch.
	float fire_flicker = 0.78
		+ 0.11 * sin(phase * 3.0)
		+ 0.07 * sin(phase * 5.0 + 1.3)
		+ 0.04 * cos(phase * 8.0 + 0.7);
	float arch_mask = (1.0 - smoothstep(0.04, 0.24, d_torch))
		* (1.0 - smoothstep(0.24, 0.34, uv.x));
	col += vec3(1.0, 0.54, 0.16) * arch_mask * (fire_flicker - 0.72) * 0.34 * glow_strength;
	col += vec3(1.0, 0.74, 0.32) * torch_flame_mask * (fire_flicker - 0.68) * 0.45 * glow_strength;

	// 5. Commander's glowing card arcane aura & gentle rotating light rays.
	float card_pulse = 0.5 + 0.5 * sin(phase * 2.0 - 0.4);
	float card_breathe = 0.75 + 0.25 * card_pulse;
	vec2 card_vec = (uv - CARD_POS) * ASPECT;
	float card_angle = atan(card_vec.y, card_vec.x);
	float card_rays = 0.5 + 0.5 * sin(card_angle * 6.0 + phase * 2.0);
	float card_halo = exp(-d_card * 14.5) * (0.14 + 0.08 * card_rays) * card_breathe;
	col += vec3(1.0, 0.76, 0.28) * card_halo * glow_strength;
	col += vec3(1.0, 0.88, 0.52) * card_face_mask * (0.06 + 0.10 * card_pulse) * glow_strength;

	// 6. Moonlit sky halo breathing.
	float d_moon = dist_aspect(uv, MOON_POS);
	float moon_pulse = 0.5 + 0.5 * sin(phase);
	float moon_halo = exp(-d_moon * 8.5) * (0.07 + 0.05 * moon_pulse);
	col += vec3(0.68, 0.80, 1.0) * moon_halo * glow_strength;

	// 7. Twinkling stars in the night sky (pinpoint peak detector avoids twinkling clouds).
	float sky_region = smoothstep(0.30, 0.38, uv.x)
		* (1.0 - smoothstep(0.32, 0.44, uv.y))
		* smoothstep(0.058, 0.095, d_moon)
		* smoothstep(0.11, 0.18, d_phoenix);
	if (sky_region > 0.001) {
		vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
		float blur_lum = 0.25 * (
			luminance(texture(TEXTURE, clamp(final_uv + vec2(px.x, 0.0), vec2(0.001), vec2(0.999))).rgb)
			+ luminance(texture(TEXTURE, clamp(final_uv - vec2(px.x, 0.0), vec2(0.001), vec2(0.999))).rgb)
			+ luminance(texture(TEXTURE, clamp(final_uv + vec2(0.0, px.y), vec2(0.001), vec2(0.999))).rgb)
			+ luminance(texture(TEXTURE, clamp(final_uv - vec2(0.0, px.y), vec2(0.001), vec2(0.999))).rgb)
		);
		float star_peak = smoothstep(0.025, 0.10, lum - blur_lum) * smoothstep(0.22, 0.48, lum);
		vec2 star_cell = floor(uv * vec2(220.0, 124.0));
		float seed = hash21(star_cell);
		float freq = (seed > 0.5) ? 3.0 : 2.0;
		float twinkle = 0.5 + 0.5 * sin(phase * freq + seed * LOOP_TAU);
		float sparkle = pow(max(twinkle, 0.0), 2.2);
		col += vec3(0.84, 0.92, 1.0) * star_peak * sky_region * sparkle * 0.65 * star_twinkle_strength;
	}

	// 8. Seamless drifting clouds in the night sky and mist in the mountain valley.
	vec2 cloud_period = vec2(6.0, 4.0);
	vec2 cloud_uv = uv * cloud_period + vec2(-t * cloud_period.x, 0.0) + cloud_period;
	float cloud_noise = tile_fbm(cloud_uv, cloud_period);
	float cloud_wisp = smoothstep(0.46, 0.84, cloud_noise);
	float sky_cloud_mask = smoothstep(0.32, 0.44, uv.x)
		* smoothstep(0.06, 0.18, uv.y)
		* (1.0 - smoothstep(0.38, 0.56, uv.y))
		* smoothstep(0.055, 0.13, d_moon)
		* (1.0 - smoothstep(0.36, 0.62, lum));
	col += vec3(0.30, 0.38, 0.56) * cloud_wisp * sky_cloud_mask * 0.22 * mist_strength;

	vec2 mist_period = vec2(5.0, 3.0);
	vec2 mist_uv = uv * mist_period + vec2(t * mist_period.x, 0.0) + mist_period;
	float mist_noise = tile_fbm(mist_uv, mist_period);
	float mist_wisp = smoothstep(0.40, 0.82, mist_noise);
	float valley_mask = smoothstep(0.30, 0.42, uv.x)
		* (1.0 - smoothstep(0.70, 0.84, uv.x))
		* smoothstep(0.54, 0.68, uv.y)
		* (1.0 - smoothstep(0.82, 0.96, uv.y));
	col += vec3(0.42, 0.52, 0.70) * mist_wisp * valley_mask * 0.26 * mist_strength;

	// 9. Phoenix fiery aura pulse.
	float phoenix_pulse = 0.5 + 0.5 * sin(phase * 3.0 + uv.x * 10.0);
	float phoenix_halo = exp(-d_phoenix * 11.0) * (0.06 + 0.06 * phoenix_pulse);
	col += vec3(1.0, 0.48, 0.12) * phoenix_halo * glow_strength;
	col += vec3(1.0, 0.62, 0.18) * phoenix_fire_mask * (0.06 + 0.10 * phoenix_pulse) * glow_strength;

	// 10. Dragon arcane eye / rim pulse.
	float d_dragon_eye = dist_aspect(uv, DRAGON_EYE_POS);
	float dragon_eye_mask = (1.0 - smoothstep(0.015, 0.055, d_dragon_eye))
		* smoothstep(0.28, 0.55, col.r + col.b - col.g);
	float dragon_pulse = 0.5 + 0.5 * sin(phase * 2.0 + 2.1);
	col += vec3(0.74, 0.28, 1.0) * dragon_eye_mask * (0.10 + 0.22 * dragon_pulse) * glow_strength;

	// 11. Archer's cyan bow arcane shimmer.
	float d_bow = dist_aspect(uv, BOW_POS);
	float bow_mask = (1.0 - smoothstep(0.018, 0.075, d_bow))
		* smoothstep(0.08, 0.30, col.b - col.r);
	float bow_pulse = 0.5 + 0.5 * sin(phase * 2.0 + 1.1);
	col += vec3(0.22, 0.92, 1.0) * (bow_mask * 0.24 + exp(-d_bow * 20.0) * 0.08) * (0.65 + 0.35 * bow_pulse) * glow_strength;

	// 12. Distant valley castle warm window flicker.
	float castle_mask = smoothstep(0.39, 0.42, uv.x)
		* (1.0 - smoothstep(0.55, 0.58, uv.x))
		* smoothstep(0.75, 0.78, uv.y)
		* (1.0 - smoothstep(0.90, 0.93, uv.y))
		* smoothstep(0.14, 0.34, col.r - col.b)
		* smoothstep(0.42, 0.72, col.r);
	float castle_flicker = 0.5 + 0.5 * sin(phase * 4.0 + uv.x * 40.0);
	col += vec3(1.0, 0.68, 0.24) * castle_mask * (0.08 + 0.16 * castle_flicker) * glow_strength;

	if (enter_blur > 0.001) {
		vec2 dir = (final_uv - enter_focus) * enter_blur * 0.024;
		vec3 blur_acc = col * 0.34;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir * 0.5, vec2(0.001), vec2(0.999))).rgb * 0.26;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir, vec2(0.001), vec2(0.999))).rgb * 0.22;
		blur_acc += texture(TEXTURE, clamp(final_uv - dir * 1.5, vec2(0.001), vec2(0.999))).rgb * 0.18;
		col = mix(col, blur_acc, clamp(enter_blur, 0.0, 1.0));
	}

	COLOR = vec4(col, base.a);
}
