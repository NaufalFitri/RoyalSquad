# res://scripts/ui/BookmarkFlagBg.gd
class_name BookmarkFlagBg
extends Control

@export var attach_side: String = "right" # "left" or "right"
@export var ribbon_color: Color = Color(0.16, 0.22, 0.36, 0.96)
@export var inner_color: Color = Color(0.26, 0.36, 0.54, 0.92)
@export var border_color: Color = Color(0.92, 0.74, 0.32, 0.98)
@export var notch_depth: float = 8.0
@export var wave_amp: float = 1.6

var _wave_phase: float = 0.0
var _redraw_acc: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	resized.connect(queue_redraw)
	var p := get_parent() as Control
	if p != null and not p.resized.is_connected(_sync_to_parent):
		p.resized.connect(_sync_to_parent)
	_wave_phase = 1.4 if attach_side == "left" else 0.0
	_sync_to_parent()
	call_deferred("_sync_to_parent")


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var ui_dt := delta / maxf(Engine.time_scale, 0.01)
	_wave_phase += ui_dt * 2.1
	_redraw_acc += ui_dt
	if _redraw_acc >= 0.06:
		_redraw_acc = 0.0
		queue_redraw()


func _sync_to_parent() -> void:
	var p := get_parent() as Control
	if p == null:
		return
	var target := p.size
	if target.x < 12.0 or target.y < 12.0:
		target = p.custom_minimum_size
	if target.x >= 12.0 and target.y >= 12.0:
		position = Vector2.ZERO
		size = target
	queue_redraw()


func _wave_y(t_from_attach: float, edge_sign: float) -> float:
	# Anchor edge at wall is taut (0 wave); outer tip flutters softly like silk pennant.
	var cloth_t := clampf(t_from_attach, 0.0, 1.0)
	var envelope := pow(cloth_t, 1.15)
	var s_curve := sin(cloth_t * PI * 1.45 - _wave_phase) * wave_amp
	var pinch := -edge_sign * sin(cloth_t * PI) * 1.15
	return (s_curve + pinch) * envelope


func _flag_poly(w: float, h: float, inset_tb: float, inset_end: float, depth: float, y_off: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var segs := 10
	var tip_segs := 6
	if attach_side == "left":
		var x_tip := w - inset_end
		for i in range(segs + 1):
			var t := float(i) / float(segs)
			var x := lerpf(0.0, x_tip, t)
			var wy := _wave_y(t, -1.0)
			pts.append(Vector2(x, inset_tb + wy + y_off))
		var top_y_end := inset_tb + _wave_y(1.0, -1.0)
		var bot_y_end := (h - inset_tb) + _wave_y(1.0, 1.0)
		for ti in range(1, tip_segs):
			var tt := float(ti) / float(tip_segs)
			var notch := sin(tt * PI) * depth + sin(tt * TAU + _wave_phase * 0.5) * 1.1
			var y := lerpf(top_y_end, bot_y_end, tt)
			pts.append(Vector2(x_tip - notch, y + y_off))
		for i in range(segs, -1, -1):
			var t := float(i) / float(segs)
			var x := lerpf(0.0, x_tip, t)
			var wy := _wave_y(t, 1.0)
			pts.append(Vector2(x, h - inset_tb + wy + y_off))
	else:
		var x_tip := inset_end
		for i in range(segs + 1):
			var t := float(i) / float(segs)
			var x := lerpf(w, x_tip, t)
			var wy := _wave_y(t, -1.0)
			pts.append(Vector2(x, inset_tb + wy + y_off))
		var top_y_end := inset_tb + _wave_y(1.0, -1.0)
		var bot_y_end := (h - inset_tb) + _wave_y(1.0, 1.0)
		for ti in range(1, tip_segs):
			var tt := float(ti) / float(tip_segs)
			var notch := sin(tt * PI) * depth + sin(tt * TAU + _wave_phase * 0.5) * 1.1
			var y := lerpf(top_y_end, bot_y_end, tt)
			pts.append(Vector2(x_tip + notch, y + y_off))
		for i in range(segs, -1, -1):
			var t := float(i) / float(segs)
			var x := lerpf(w, x_tip, t)
			var wy := _wave_y(t, 1.0)
			pts.append(Vector2(x, h - inset_tb + wy + y_off))
	return pts


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 12.0 or h < 12.0:
		return

	var pad_tb := 3.0
	var pad_end := 2.0

	# Drop shadow beneath waving pennant
	var shadow := _flag_poly(w, h, pad_tb, pad_end, notch_depth, 3.0)
	draw_colored_polygon(shadow, Color(0.02, 0.01, 0.03, 0.52))

	# Outer velvet ribbon fill & lighter cloth inlay
	var outer := _flag_poly(w, h, pad_tb, pad_end, notch_depth)
	draw_colored_polygon(outer, ribbon_color)

	var inner := _flag_poly(w, h, pad_tb + 3.0, pad_end + 3.0, maxf(3.5, notch_depth - 2.0))
	draw_colored_polygon(inner, inner_color)

	# Subtle cloth sheen highlight fold along upper crease
	var fold_col := Color(1.0, 0.96, 0.88, 0.09)
	if attach_side == "left":
		draw_rect(Rect2(6.0, pad_tb + 5.0, maxf(8.0, w - notch_depth - 14.0), 4.0), fold_col, true)
	else:
		draw_rect(Rect2(notch_depth + 8.0, pad_tb + 5.0, maxf(8.0, w - notch_depth - 14.0), 4.0), fold_col, true)

	# Metallic gold rim & inner gold stitch (leaving wall edge open)
	var trim := outer.duplicate()
	draw_polyline(trim, border_color, 1.8)
	var stitch := inner.duplicate()
	draw_polyline(stitch, Color(border_color.r, border_color.g, border_color.b, 0.44), 1.0)

	# Rivet studs near stone wall attachment
	if attach_side == "left":
		draw_circle(Vector2(4.5, pad_tb + 6.5), 1.5, border_color)
		draw_circle(Vector2(4.5, h - pad_tb - 6.5), 1.5, border_color)
	else:
		draw_circle(Vector2(w - 4.5, pad_tb + 6.5), 1.5, border_color)
		draw_circle(Vector2(w - 4.5, h - pad_tb - 6.5), 1.5, border_color)
