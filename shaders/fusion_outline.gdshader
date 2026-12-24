shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.2, 1.0);
uniform vec4 outline_color_b : source_color = vec4(0.85, 0.25, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 4.0, 1.0) = 0.0;
uniform int outline_mode : hint_range(0, 2) = 0; // 0 = solid, 1 = 2-color gradient (Sovereign), 2 = rainbow moving (Monarch)
uniform float pulse_speed : hint_range(0.1, 6.0) = 1.8;

varying vec2 v_local_pos;

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void vertex() {
	v_local_pos = VERTEX;
}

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

	float is_outline = step(0.15, neighbor_alpha) * (1.0 - step(0.04, tex.a));
	vec4 active_outline = outline_color;
	if (outline_mode == 1) {
		float grad = sin((v_local_pos.x + v_local_pos.y) * 0.09 - TIME * pulse_speed) * 0.5 + 0.5;
		active_outline = mix(outline_color, outline_color_b, grad);
	} else if (outline_mode == 2) {
		float hue = fract((v_local_pos.x * 0.016 + v_local_pos.y * 0.012) - TIME * 0.65);
		active_outline = vec4(hsv_to_rgb(vec3(hue, 0.92, 1.0)), outline_color.a);
	}

	// In Godot 4 canvas_item fragment(), COLOR is already tex * vertex_color.
	vec4 final_color = mix(COLOR, active_outline, is_outline * active_outline.a);
	final_color.a = max(COLOR.a, is_outline * active_outline.a);
	COLOR = final_color;
}
