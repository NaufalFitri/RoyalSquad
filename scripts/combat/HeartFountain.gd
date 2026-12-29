# res://scripts/combat/HeartFountain.gd
class_name HeartFountain
extends Node2D

signal fountain_destroyed

const TEX_FOUNTAIN := preload("res://assets/sprites/props/mini_heart_fountain.png")
const TEX_FOUNTAIN_SHEET := preload("res://assets/sprites/props/mini_heart_fountain_sheet.png")
const FONT_PIXEL := preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const MAX_HP := 150.0
const BAR_W := 48.0
const BAR_H := 5.0
const FOUNTAIN_BASE_OFFSET := Vector2(0.0, 2.0)
const FOUNTAIN_BLOCK_RX := 20.0
const FOUNTAIN_BLOCK_RY := 10.0

var max_hp: float = MAX_HP
var hp: float = MAX_HP
var is_dead: bool = false
var _sprite: AnimatedSprite2D
var _fill: ColorRect
var _label: Label


func _ready() -> void:
	add_to_group("heart_fountain")

	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_speed("idle", 8.5)
	sf.set_animation_loop("idle", true)
	if TEX_FOUNTAIN_SHEET != null:
		var frame_count := clampi(int(round(float(TEX_FOUNTAIN_SHEET.get_width()) / maxf(1.0, float(TEX_FOUNTAIN_SHEET.get_height())))), 1, 16)
		var fw := int(TEX_FOUNTAIN_SHEET.get_width() / frame_count)
		var fh := TEX_FOUNTAIN_SHEET.get_height()
		for i in range(frame_count):
			var atlas := AtlasTexture.new()
			atlas.atlas = TEX_FOUNTAIN_SHEET
			atlas.region = Rect2(i * fw, 0, fw, fh)
			sf.add_frame("idle", atlas)
	elif TEX_FOUNTAIN != null:
		sf.add_frame("idle", TEX_FOUNTAIN)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = sf
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(0.85, 0.85)
	_sprite.position = Vector2(0.0, -14.0)
	add_child(_sprite)
	_sprite.play("idle")

	var bar_y := 8.0
	var bar_x := -BAR_W * 0.5
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.04, 0.08, 0.94)
	bg.position = Vector2(bar_x - 2.0, bar_y - 2.0)
	bg.size = Vector2(BAR_W + 4.0, BAR_H + 4.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.z_index = 1
	add_child(bg)

	var frame := ColorRect.new()
	frame.color = Color(0.88, 0.62, 0.42, 0.90)
	frame.position = Vector2(bar_x - 1.0, bar_y - 1.0)
	frame.size = Vector2(BAR_W + 2.0, BAR_H + 2.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = 2
	add_child(frame)

	_fill = ColorRect.new()
	_fill.color = Color(0.96, 0.24, 0.38, 1.0)
	_fill.position = Vector2(bar_x, bar_y)
	_fill.size = Vector2(BAR_W, BAR_H)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.z_index = 3
	add_child(_fill)

	_label = Label.new()
	_label.text = "HEART"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", FONT_PIXEL)
	_label.add_theme_font_size_override("font_size", 8)
	_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.84))
	_label.add_theme_color_override("font_outline_color", Color(0.12, 0.02, 0.06))
	_label.add_theme_constant_override("outline_size", 2)
	_label.size = Vector2(80.0, 12.0)
	_label.position = Vector2(-40.0, bar_y + 5.0)
	_label.resized.connect(func(): _label.position.x = -_label.size.x * 0.5)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.z_index = 4
	add_child(_label)
	_label.position.x = -_label.size.x * 0.5

	_update_bar()


func take_damage(amount: float) -> bool:
	if is_dead:
		return false
	hp = maxf(0.0, hp - amount)
	_update_bar()
	FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -32.0), "-%d" % roundi(amount), Color(1.0, 0.40, 0.44))
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = Color(2.0, 0.85, 0.85)
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.10)
	if hp <= 0.0:
		is_dead = true
		remove_from_group("heart_fountain")
		if _sprite != null:
			_sprite.stop()
			_sprite.modulate = Color(0.45, 0.35, 0.40, 0.72)
		var am := get_node_or_null("/root/AudioManager")
		if am != null:
			am.call("play", "explosion_large", 0.0, -2.0)
			am.call("play", "game_over", 0.0, -3.0)
		fountain_destroyed.emit()
		return true
	var am2 := get_node_or_null("/root/AudioManager")
	if am2 != null:
		am2.call("play", "rock_impact", 0.14, -7.0)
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
	FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -40.0), "+%d HP" % roundi(actual), Color(0.42, 1.0, 0.62))
	if _sprite != null and is_instance_valid(_sprite):
		_sprite.modulate = Color(0.68, 1.55, 0.86)
		var tw := create_tween()
		tw.tween_property(_sprite, "modulate", Color.WHITE, 0.30)
	return actual


func get_base_center() -> Vector2:
	return global_position + FOUNTAIN_BASE_OFFSET


func get_edge_inset(from_pos: Vector2) -> float:
	var diff := from_pos - get_base_center()
	if diff.length_squared() < 0.01:
		return FOUNTAIN_BLOCK_RX
	var angle := diff.angle()
	var edge_pt := get_base_center() + Vector2(cos(angle) * FOUNTAIN_BLOCK_RX, sin(angle) * FOUNTAIN_BLOCK_RY)
	return global_position.distance_to(edge_pt)


func push_outside_fountain(world_pos: Vector2, pad: float = 4.0) -> Vector2:
	if is_dead:
		return world_pos
	var center := get_base_center()
	var rx := FOUNTAIN_BLOCK_RX + pad
	var ry := FOUNTAIN_BLOCK_RY + pad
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
		_fill.color = Color(1.0, 0.22, 0.20, 1.0)
	else:
		_fill.color = Color(0.96, 0.24, 0.42, 1.0)
