shader_type canvas_item;

uniform vec2 card_size = vec2(66.0, 99.0);
uniform vec4 border_color : source_color = vec4(0.25, 0.85, 1.0, 1.0);
uniform vec4 border_color_b : source_color = vec4(0.85, 0.25, 1.0, 1.0);
uniform vec4 shimmer_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float border_width : hint_range(1.0, 8.0) = 2.5;
uniform float corner_radius : hint_range(0.0, 12.0) = 4.0;
uniform float shimmer_speed : hint_range(0.0, 6.0) = 2.2;
uniform float glow_intensity : hint_range(0.0, 2.0) = 1.0;
uniform float time_sec = -1.0;
uniform int border_mode : hint_range(0, 2) = 0; // 0 = solid+shimmer, 1 = gradient, 2 = rainbow

float sd_rounded_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + vec2(r);
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * card_size;
	float d = sd_rounded_box(p, card_size * 0.5 - vec2(1.0), corner_radius);

	float border_mask = smoothstep(0.6, -0.4, d) * smoothstep(-border_width - 0.4, -border_width + 0.6, d);

	float t_val = time_sec >= 0.0 ? time_sec : TIME;
	float wave = sin((UV.x * 4.5 + UV.y * 3.0) - t_val * shimmer_speed) * 0.5 + 0.5;
	float shine = pow(wave, 4.0) * 0.65;

	vec3 base_rgb = border_color.rgb;
	if (border_mode == 1) {
		float grad = sin((UV.x * 3.5 + UV.y * 2.5) - t_val * shimmer_speed * 0.7) * 0.5 + 0.5;
		base_rgb = mix(border_color.rgb, border_color_b.rgb, grad);
	} else if (border_mode == 2) {
		float hue = fract((UV.x * 0.7 + UV.y * 0.45) - t_val * 0.55);
		base_rgb = hsv_to_rgb(vec3(hue, 0.9, 1.0));
	}

	vec3 final_rgb = mix(base_rgb, shimmer_color.rgb, shine) * (1.0 + shine * 0.35 * glow_intensity);
	COLOR = vec4(final_rgb, border_mask * border_color.a);
}
