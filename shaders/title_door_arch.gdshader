shader_type canvas_item;

// Arch-shaped mask for the title-screen tavern door (leaf and interior light).
// Also foreshortens + darkens the door leaf as it swings open around its left hinge.

uniform vec2 rect_size = vec2(72.14, 124.29);
uniform float arc_radius = 36.07;
uniform float open_amount : hint_range(0.0, 1.0) = 0.0;
uniform float leaf_perspective : hint_range(0.0, 0.3) = 0.0;
uniform float leaf_far_darken : hint_range(0.0, 0.9) = 0.0;

void vertex() {
	if (leaf_perspective > 0.001) {
		// Free edge (right side) shrinks a little toward the middle as the door turns inward.
		float shrink = UV.x * leaf_perspective * open_amount;
		VERTEX.y = rect_size.y * 0.5 + (VERTEX.y - rect_size.y * 0.5) * (1.0 - shrink);
	}
}

void fragment() {
	vec2 p = UV * rect_size;
	float cx = rect_size.x * 0.5;
	float d;
	if (p.y < arc_radius) {
		d = distance(p, vec2(cx, arc_radius));
	} else {
		d = abs(p.x - cx);
	}
	float mask = 1.0 - smoothstep(arc_radius - 1.0, arc_radius, d);
	mask *= smoothstep(rect_size.y, rect_size.y - 0.75, p.y);

	vec4 col = texture(TEXTURE, UV);
	float shade = 1.0 - leaf_far_darken * open_amount * smoothstep(0.0, 1.0, UV.x);
	col.rgb *= shade;
	COLOR = vec4(col.rgb, col.a * mask);
}
