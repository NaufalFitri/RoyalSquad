# res://scripts/combat/RoyalCastle.gd
class_name RoyalCastle
extends Node2D

signal castle_destroyed
signal castle_damaged(current_hp: float, max_hp: float, gate_id: String)

const TEX_CASTLE := preload("res://assets/sprites/props/royal_castle.png")
const FONT_PIXEL := preload("res://assets/fonts/LinLibertine_RB_G.ttf")

const CASTLE_FLAG_SHADER := """
shader_type canvas_item;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec2 uv = UV;
	float t = floor(TIME * 7.0) * 0.65;

	// 1. Rooftop yellow pennant anchored near flagpole UV.x ~= 0.435, fluttering rightward
	float in_pennant_y = step(0.130, uv.y) * step(uv.y, 0.258);
	float in_pennant_x = step(0.440, uv.x) * step(uv.x, 0.525);
	float pennant_mask = in_pennant_x * in_pennant_y;
	float p_dist = clamp((uv.x - 0.440) / 0.080, 0.0, 1.0);
	float p_dy = floor(sin(t * 1.4 - uv.x * 48.0) * p_dist * 1.6 + 0.5) * TEXTURE_PIXEL_SIZE.y;

	// 2. Keep facade hanging blue & gold banner anchored at crossbar UV.y ~= 0.275
	float in_banner_x = step(0.398, uv.x) * step(uv.x, 0.450);
	float in_banner_y = step(0.282, uv.y) * step(uv.y, 0.442);
	float banner_mask = in_banner_x * in_banner_y;
	float b_dist = clamp((uv.y - 0.282) / 0.155, 0.0, 1.0);
	float b_dx = floor(sin(t * 1.15 - uv.y * 42.0) * b_dist * 1.4 + 0.5) * TEXTURE_PIXEL_SIZE.x;

	vec2 sample_uv = clamp(uv - vec2(b_dx * banner_mask, p_dy * pennant_mask), vec2(0.0), vec2(1.0));
	vec4 col = texture(TEXTURE, sample_uv);

	// Ensure only actual yellow pennant or blue/gold banner pigments get sampled displaced, keep stonework locked
	float is_gold_pennant = step(0.12, col.r - col.b) * step(0.45, col.r) * pennant_mask;
	float is_blue_banner = step(0.08, col.b - col.r * 0.8) * banner_mask;
	float cloth = max(is_gold_pennant, is_blue_banner);
	if (cloth < 0.5) {
		col = texture(TEXTURE, uv);
	} else {
		float sheen = 1.0 + 0.08 * sin(t * 1.4 - uv.x * 45.0 - uv.y * 30.0);
		col.rgb *= sheen;
	}
	COLOR = col * v_mod;
}
"""

const CASTLE_SPRITE_SCALE: float = 1.15
const CASTLE_SPRITE_OFFSET: Vector2 = Vector2(0.0, -56.0)
const MAX_HP: float = 500.0
const BAR_W: float = 152.0
const BAR_H: float = 11.0
const CASTLE_BLOCK_RX: float = 186.0
const CASTLE_BLOCK_RY: float = 114.0

var max_hp: float = MAX_HP
var hp: float = MAX_HP
var is_dead: bool = false
var _sprite: Sprite2D
var _bar_view: _CastleBarOverlay
var _gate_anchors: Dictionary = {}


class _CastleBarOverlay extends Node2D:
	var ratio: float = 1.0
	var fill_color: Color = Color(0.32, 0.80, 0.96, 1.0)
	var title_text: String = "ROYAL CASTLE 500/500"
	var font_res: Font = null

	func _draw() -> void:
		var bar_y := -268.0
		var bar_x := -BAR_W * 0.5
		# Flush dark backing + gold rim + empty track + live HP fill aligned around x = 0
		draw_rect(Rect2(bar_x - 2.0, bar_y - 2.0, BAR_W + 4.0, BAR_H + 4.0), Color(0.08, 0.05, 0.10, 0.96), true)
		draw_rect(Rect2(bar_x - 1.0, bar_y - 1.0, BAR_W + 2.0, BAR_H + 2.0), Color(0.88, 0.70, 0.32, 0.96), true)
		draw_rect(Rect2(bar_x, bar_y, BAR_W, BAR_H), Color(0.10, 0.06, 0.10, 0.96), true)
		if ratio > 0.0:
			draw_rect(Rect2(bar_x, bar_y, BAR_W * clampf(ratio, 0.0, 1.0), BAR_H), fill_color, true)
		if font_res != null:
			var sz := font_res.get_string_size(title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
			var text_pos := Vector2(roundf(-sz.x * 0.5), bar_y - 6.0)
			for off in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(-1.0, -1.0), Vector2(1.0, 1.0)]:
				draw_string(font_res, text_pos + off, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.06, 0.03, 0.02, 0.95))
			draw_string(font_res, text_pos, title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.93, 0.65, 1.0))


func _ready() -> void:
	add_to_group("royal_castle")
	add_to_group("map_obstacles")
	set_meta("obstacle_radius", 140.0)

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_CASTLE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2.ONE * CASTLE_SPRITE_SCALE
	_sprite.position = CASTLE_SPRITE_OFFSET
	var flag_sh := Shader.new()
	flag_sh.code = CASTLE_FLAG_SHADER
	var flag_mat := ShaderMaterial.new()
	flag_mat.shader = flag_sh
	_sprite.material = flag_mat
	add_child(_sprite)

	# Keep collision polygon around the main castle island so ground units and enemies fight outside the walls.
	var body := StaticBody2D.new()
	body.name = "CastleKeepBody"
	body.add_to_group("map_prop_bodies")
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = Vector2(0.0, 15.0)
	var col := CollisionPolygon2D.new()
	var poly := PackedVector2Array()
	for i in range(20):
		var a := (TAU / 20.0) * float(i)
		poly.append(Vector2(cos(a) * CASTLE_BLOCK_RX, sin(a) * CASTLE_BLOCK_RY))
	col.polygon = poly
	body.add_child(col)
	add_child(body)

	# Pixel-exact centered floating Castle HP bar & centered text above the keep spire
	_bar_view = _CastleBarOverlay.new()
	_bar_view.font_res = FONT_PIXEL
	_bar_view.z_index = 4
	add_child(_bar_view)

	_setup_default_gate_anchors()
	_update_bar()


func _setup_default_gate_anchors() -> void:
	_gate_anchors = {
		"sw_gate": global_position + Vector2(-75.0, 96.0),
		"se_gate": global_position + Vector2(78.0, 92.0),
	}


func register_gate_configs(gates: Array[Dictionary]) -> void:
	_gate_anchors.clear()
	for g in gates:
		var gid := str(g.get("id", ""))
		if gid != "":
			_gate_anchors[gid] = g.get("gate_anchor", global_position)


func get_gate_attack_pos(gate_id: String) -> Vector2:
	if gate_id != "" and _gate_anchors.has(gate_id):
		return _gate_anchors[gate_id]
	return get_base_center()


func get_base_center() -> Vector2:
	return global_position + Vector2(0.0, 15.0)


func get_edge_inset(from_pos: Vector2) -> float:
	var diff := from_pos - get_base_center()
	if diff.length_squared() < 0.01:
		return CASTLE_BLOCK_RX
	var angle := diff.angle()
	var edge_pt := get_base_center() + Vector2(cos(angle) * CASTLE_BLOCK_RX, sin(angle) * CASTLE_BLOCK_RY)
	return global_position.distance_to(edge_pt)


func push_outside_castle(world_pos: Vector2, pad: float = 8.0) -> Vector2:
	if is_dead:
		return world_pos
	var center := get_base_center()
	var rx := CASTLE_BLOCK_RX + pad
	var ry := CASTLE_BLOCK_RY + pad
	var diff := world_pos - center
	var norm_d := sqrt((diff.x / rx) * (diff.x / rx) + (diff.y / ry) * (diff.y / ry))
	if norm_d >= 1.0:
		return world_pos
	if norm_d < 0.001:
		return center + Vector2(0.0, ry)
	return center + Vector2(diff.x / norm_d, diff.y / norm_d)


func take_damage(amount: float, gate_id: String = "") -> bool:
	if is_dead:
		return false
	hp = maxf(0.0, hp - amount)
	_update_bar()
	var dmg_pos := get_gate_attack_pos(gate_id) + Vector2(0.0, -34.0) if gate_id != "" else global_position + Vector2(0.0, -110.0)
	FloatingText.spawn(get_parent(), dmg_pos, "-%d" % roundi(amount), Color(1.0, 0.45, 0.40))
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = Color(1.65, 0.88, 0.88)
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
	castle_damaged.emit(hp, max_hp, gate_id)

	var am := get_node_or_null("/root/AudioManager")
	if hp <= 0.0:
		is_dead = true
		remove_from_group("royal_castle")
		if am != null:
			am.call("play", "explosion_large", 0.0, -2.0)
			am.call("play", "game_over", 0.0, -3.0)
		castle_destroyed.emit()
		return true
	if am != null:
		am.call("play", "rock_impact", 0.14, -6.0)
		am.call("play", "shield_metal", 0.14, -9.0)
	return false


func heal(amount: float) -> float:
	if is_dead or amount <= 0.0 or hp >= max_hp:
		return 0.0
	var prev := hp
	hp = minf(max_hp, hp + amount)
	var healed := hp - prev
	if healed <= 0.0:
		return 0.0
	_update_bar()
	castle_damaged.emit(hp, max_hp, "")
	if healed >= 1.0 and is_inside_tree() and get_parent() != null:
		FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -78.0), "+%d CASTLE" % roundi(healed), Color(0.42, 0.96, 0.56))
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = Color(0.68, 1.55, 0.86)
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.30)
	return healed


func _update_bar() -> void:
	if _bar_view == null:
		return
	var r := clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
	_bar_view.ratio = r
	if r <= 0.30:
		_bar_view.fill_color = Color(0.95, 0.28, 0.26, 1.0)
	elif r <= 0.60:
		_bar_view.fill_color = Color(0.96, 0.72, 0.28, 1.0)
	else:
		_bar_view.fill_color = Color(0.32, 0.80, 0.96, 1.0)
	_bar_view.title_text = "ROYAL CASTLE %d/%d" % [roundi(hp), roundi(max_hp)]
	_bar_view.queue_redraw()
