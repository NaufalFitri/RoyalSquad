# res://scripts/ui/BookmarkFlagBg.gd
class_name BookmarkFlagBg
extends Control

@export var attach_side: String = "right" # "left" or "right"
@export var ribbon_color: Color = Color(0.16, 0.22, 0.36, 0.96)
@export var inner_color: Color = Color(0.26, 0.36, 0.54, 0.92)
@export var border_color: Color = Color(0.92, 0.74, 0.32, 0.98)
@export var notch_depth: float = 13.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	resized.connect(queue_redraw)
	var p := get_parent() as Control
	if p != null and not p.resized.is_connected(_sync_to_parent):
		p.resized.connect(_sync_to_parent)
	_sync_to_parent()
	call_deferred("_sync_to_parent")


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


func _flag_poly(w: float, h: float, inset_tb: float, inset_end: float, depth: float, y_off: float = 0.0) -> PackedVector2Array:
	if attach_side == "left":
		var right_x := w - inset_end
		return PackedVector2Array([
			Vector2(0.0, inset_tb + y_off),
			Vector2(right_x, inset_tb + y_off),
			Vector2(right_x - depth, h * 0.5 + y_off),
			Vector2(right_x, h - inset_tb + y_off),
			Vector2(0.0, h - inset_tb + y_off),
		])
	var left_x := inset_end
	return PackedVector2Array([
		Vector2(left_x, inset_tb + y_off),
		Vector2(w, inset_tb + y_off),
		Vector2(w, h - inset_tb + y_off),
		Vector2(left_x, h - inset_tb + y_off),
		Vector2(left_x + depth, h * 0.5 + y_off),
	])


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 12.0 or h < 12.0:
		return

	# Drop shadow behind the bookmark ribbon
	var shadow := _flag_poly(w, h, 3.0, 2.0, notch_depth, 3.0)
	draw_colored_polygon(shadow, Color(0.02, 0.01, 0.03, 0.55))

	# Outer dark cloth rim & primary velvet ribbon fill
	var outer := _flag_poly(w, h, 3.0, 2.0, notch_depth)
	draw_colored_polygon(outer, ribbon_color)

	# Lighter inner inlay so the icon & label pop crisply
	var inner := _flag_poly(w, h, 6.5, 5.5, maxf(4.0, notch_depth - 2.0))
	draw_colored_polygon(inner, inner_color)

	# Metallic gold outline (open on screen-attached side)
	if attach_side == "left":
		var trim := PackedVector2Array([
			Vector2(0.0, 3.0),
			Vector2(w - 2.0, 3.0),
			Vector2(w - 2.0 - notch_depth, h * 0.5),
			Vector2(w - 2.0, h - 3.0),
			Vector2(0.0, h - 3.0),
		])
		draw_polyline(trim, border_color, 2.0)
		var stitch := PackedVector2Array([
			Vector2(2.0, 7.0),
			Vector2(w - 6.0, 7.0),
			Vector2(w - 6.0 - maxf(4.0, notch_depth - 2.0), h * 0.5),
			Vector2(w - 6.0, h - 7.0),
			Vector2(2.0, h - 7.0),
		])
		draw_polyline(stitch, Color(border_color.r, border_color.g, border_color.b, 0.45), 1.0)
		draw_circle(Vector2(5.0, 12.0), 1.6, border_color)
		draw_circle(Vector2(5.0, h - 12.0), 1.6, border_color)
	else:
		var trim_r := PackedVector2Array([
			Vector2(w, 3.0),
			Vector2(2.0, 3.0),
			Vector2(2.0 + notch_depth, h * 0.5),
			Vector2(2.0, h - 3.0),
			Vector2(w, h - 3.0),
		])
		draw_polyline(trim_r, border_color, 2.0)
		var stitch_r := PackedVector2Array([
			Vector2(w - 2.0, 7.0),
			Vector2(6.0, 7.0),
			Vector2(6.0 + maxf(4.0, notch_depth - 2.0), h * 0.5),
			Vector2(6.0, h - 7.0),
			Vector2(w - 2.0, h - 7.0),
		])
		draw_polyline(stitch_r, Color(border_color.r, border_color.g, border_color.b, 0.45), 1.0)
		draw_circle(Vector2(w - 5.0, 12.0), 1.6, border_color)
		draw_circle(Vector2(w - 5.0, h - 12.0), 1.6, border_color)
