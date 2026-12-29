# res://scripts/ui/PixelHealthBar.gd
class_name PixelHealthBar
extends Node2D

const TEX_UNIT_FRAME := preload("res://assets/sprites/ui/hp_bar_unit_frame.png")
const TEX_ENEMY_FRAME := preload("res://assets/sprites/ui/hp_bar_enemy_frame.png")

@export var is_enemy: bool = false

var _ratio: float = 1.0
var _ghost_ratio: float = 1.0
var _ghost_timer: float = 0.0
var _pulse_t: float = 0.0

func _ready() -> void:
	z_index = 24
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	set_process(false)

func set_hp(current: float, maximum: float, instant: bool = false) -> void:
	var new_ratio := clampf(current / maxf(1.0, maximum), 0.0, 1.0)
	if instant or new_ratio > _ratio:
		_ratio = new_ratio
		_ghost_ratio = new_ratio
		_ghost_timer = 0.0
	else:
		_ratio = new_ratio
		_ghost_timer = 0.18
	_update_visibility()
	queue_redraw()

func _process(delta: float) -> void:
	if _ghost_ratio > _ratio:
		if _ghost_timer > 0.0:
			_ghost_timer -= delta
		else:
			_ghost_ratio = move_toward(_ghost_ratio, _ratio, delta * 1.8)
			_update_visibility()
			queue_redraw()
	if _ratio > 0.0 and _ratio <= 0.35:
		_pulse_t += delta * 4.5
		queue_redraw()
	else:
		_update_process_state()

func _update_visibility() -> void:
	# Hide when dead (<= 0) OR when completely full and damage trail has finished
	var is_full := (_ratio >= 0.999 and _ghost_ratio >= 0.999)
	visible = (_ratio > 0.0 and not is_full)
	_update_process_state()

func _update_process_state() -> void:
	set_process(visible and (_ghost_ratio > _ratio or (_ratio > 0.0 and _ratio <= 0.35)))

func _draw() -> void:
	var frame_tex := TEX_ENEMY_FRAME if is_enemy else TEX_UNIT_FRAME
	var fw := float(frame_tex.get_width())
	var fh := float(frame_tex.get_height())
	var top_left := Vector2(-fw * 0.5, 0.0)

	draw_texture(frame_tex, top_left)

	var inner_w := int(fw) - 4
	var inner_h := int(fh) - 4
	var inner_pos := top_left + Vector2(2.0, 2.0)

	var ghost_px := int(round(_ghost_ratio * inner_w))
	var fill_px := int(round(_ratio * inner_w))
	if _ratio > 0.0 and fill_px == 0:
		fill_px = 1

	if ghost_px > fill_px:
		draw_rect(Rect2(inner_pos, Vector2(ghost_px, inner_h)), Color(1.0, 0.95, 0.85))

	if fill_px > 0:
		var main_col := Color(0.24, 0.86, 0.44)
		var hi_col := Color(0.55, 1.0, 0.68)
		if is_enemy:
			main_col = Color(0.86, 0.20, 0.28)
			hi_col = Color(1.0, 0.48, 0.52)
		elif _ratio <= 0.35:
			main_col = Color(0.92, 0.24, 0.24)
			hi_col = Color(1.0, 0.55, 0.45)
		if _ratio <= 0.35:
			var a := 0.72 + 0.28 * (0.5 + 0.5 * sin(_pulse_t))
			main_col.a = a
			hi_col.a = a

		draw_rect(Rect2(inner_pos, Vector2(fill_px, inner_h)), main_col)
		draw_rect(Rect2(inner_pos, Vector2(fill_px, 1.0)), hi_col)
