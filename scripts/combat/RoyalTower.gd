# res://scripts/combat/RoyalTower.gd
class_name RoyalTower
extends Node2D

signal tower_destroyed

const TEX_TOWER := preload("res://assets/sprites/props/royal_tower.png")
const FONT_PIXEL := preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const MAX_HP := 400.0
const BAR_W := 108.0
const BAR_H := 10.0
const TOWER_PERCH_OFFSET := Vector2(0.0, -82.0)
const TOWER_BASE_OFFSET := Vector2(0.0, 12.0)
const TOWER_BLOCK_RX := 54.0
const TOWER_BLOCK_RY := 30.0

var max_hp: float = MAX_HP
var hp: float = MAX_HP
var is_dead: bool = false
var _fill: ColorRect
var _label: Label
var _body: StaticBody2D
var _body_shape: CollisionShape2D

func _ready() -> void:
	add_to_group("tower")

	var spr := Sprite2D.new()
	spr.texture = TEX_TOWER
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = Vector2(0.0, -34.0)
	add_child(spr)

	_body = StaticBody2D.new()
	_body.position = TOWER_BASE_OFFSET
	_body.collision_layer = 1
	_body.collision_mask = 0
	_body_shape = CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 28.0
	cap.height = 104.0
	_body_shape.shape = cap
	_body_shape.rotation = PI * 0.5
	_body.add_child(_body_shape)
	add_child(_body)

	var bar_y := -168.0
	var bar_x := -BAR_W * 0.5
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.06, 0.10, 0.95)
	bg.position = Vector2(bar_x - 2.0, bar_y - 2.0)
	bg.size = Vector2(BAR_W + 4.0, BAR_H + 4.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var frame := ColorRect.new()
	frame.color = Color(0.85, 0.68, 0.34, 0.9)
	frame.position = Vector2(bar_x - 1.0, bar_y - 1.0)
	frame.size = Vector2(BAR_W + 2.0, BAR_H + 2.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = 1
	add_child(frame)

	_fill = ColorRect.new()
	_fill.color = Color(0.32, 0.78, 0.96, 1.0)
	_fill.position = Vector2(bar_x, bar_y)
	_fill.size = Vector2(BAR_W, BAR_H)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.z_index = 2
	add_child(_fill)
	# The dark background sits behind the gold frame; move it below via z_index.
	bg.z_index = 0

	_label = Label.new()
	_label.text = "ROYAL TOWER"
	_label.position = Vector2(-BAR_W * 0.5 - 20.0, bar_y - 20.0)
	_label.size = Vector2(BAR_W + 40.0, 16.0)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", FONT_PIXEL)
	_label.add_theme_font_size_override("font_size", 10)
	_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.62))
	_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_label.add_theme_constant_override("outline_size", 3)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.z_index = 3
	add_child(_label)

	_update_bar()

func take_damage(amount: float) -> bool:
	if is_dead:
		return false
	hp = maxf(0.0, hp - amount)
	_update_bar()
	FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -110.0), "-%d" % roundi(amount), Color(1.0, 0.55, 0.45))
	if hp <= 0.0:
		is_dead = true
		remove_from_group("tower")
		if _body_shape != null:
			_body_shape.set_deferred("disabled", true)
		AudioManager.play("explosion_large", 0.0, -2.0)
		AudioManager.play("game_over", 0.0, -3.0)
		tower_destroyed.emit()
		return true
	AudioManager.play("rock_impact", 0.14, -6.0)
	AudioManager.play("shield_metal", 0.14, -9.0)
	return false


func heal(amount: float) -> float:
	if is_dead or amount <= 0.0 or hp >= max_hp:
		return 0.0
	var old_hp := hp
	hp = minf(max_hp, hp + amount)
	var actual := hp - old_hp
	if actual <= 0.0:
		return 0.0
	_update_bar()
	FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -118.0), "+%d HP" % roundi(actual), Color(0.42, 1.0, 0.62))
	modulate = Color(0.70, 1.50, 0.85)
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color.WHITE, 0.30)
	return actual

func get_perch_position() -> Vector2:
	return global_position + TOWER_PERCH_OFFSET

func get_base_center() -> Vector2:
	return global_position + TOWER_BASE_OFFSET

func get_edge_inset(from_pos: Vector2) -> float:
	var diff := from_pos - get_base_center()
	if diff.length_squared() < 0.01:
		return TOWER_BLOCK_RX
	var angle := diff.angle()
	var rx := TOWER_BLOCK_RX
	var ry := TOWER_BLOCK_RY
	# Distance from base center to ellipse perimeter along the approach ray, shifted to tower origin.
	var edge_pt := get_base_center() + Vector2(cos(angle) * rx, sin(angle) * ry)
	return global_position.distance_to(edge_pt)

func push_outside_tower(world_pos: Vector2, pad: float = 6.0) -> Vector2:
	if is_dead:
		return world_pos
	var center := get_base_center()
	var rx := TOWER_BLOCK_RX + pad
	var ry := TOWER_BLOCK_RY + pad
	var diff := world_pos - center
	var norm_d := sqrt((diff.x / rx) * (diff.x / rx) + (diff.y / ry) * (diff.y / ry))
	if norm_d >= 1.0:
		return world_pos
	if norm_d < 0.001:
		return center + Vector2(0.0, ry)
	return center + Vector2(diff.x / norm_d, diff.y / norm_d)

func _update_bar() -> void:
	if _fill == null:
		return
	var ratio := clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
	_fill.size.x = BAR_W * ratio
	if ratio <= 0.3:
		_fill.color = Color(0.95, 0.30, 0.28, 1.0)
	else:
		_fill.color = Color(0.32, 0.78, 0.96, 1.0)
