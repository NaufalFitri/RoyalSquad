# res://scripts/ui/TouchScrollController.gd
class_name TouchScrollController
extends Node

const SLOP_PX: float = 6.0

var _scroll: ScrollContainer = null
var _tracking: bool = false
var _moved: bool = false
var _is_touch: bool = false
var _touch_id: int = -1
var _start_pos: Vector2 = Vector2.ZERO
var _last_pos: Vector2 = Vector2.ZERO
var _vel_y: float = 0.0
var _vel_x: float = 0.0
var _last_drag_msec: int = 0


func attach(scroll: ScrollContainer) -> void:
	_scroll = scroll
	if _scroll != null:
		_scroll.add_to_group("touch_scrollables")


func _is_point_over_scrollbar(pos: Vector2) -> bool:
	if _scroll == null:
		return false
	var vbar := _scroll.get_v_scroll_bar()
	if vbar != null and vbar.visible and vbar.get_global_rect().has_point(pos):
		return true
	var hbar := _scroll.get_h_scroll_bar()
	if hbar != null and hbar.visible and hbar.get_global_rect().has_point(pos):
		return true
	return false


func _can_handle_at(pos: Vector2) -> bool:
	if _scroll == null or not is_instance_valid(_scroll) or not _scroll.is_visible_in_tree():
		return false
	var vp := _scroll.get_viewport()
	if vp == null:
		return false
	var vp_rect := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	var gr := _scroll.get_global_rect()
	if not vp_rect.intersects(gr) or not gr.has_point(pos):
		return false
	return not _is_point_over_scrollbar(pos)


func _begin_track(pos: Vector2, is_touch: bool, touch_id: int) -> void:
	_tracking = true
	_moved = false
	_is_touch = is_touch
	_touch_id = touch_id
	_start_pos = pos
	_last_pos = pos
	_vel_y = 0.0
	_vel_x = 0.0
	_last_drag_msec = Time.get_ticks_msec()


func _apply_drag(pos: Vector2) -> void:
	if _scroll == null or not is_instance_valid(_scroll):
		_tracking = false
		return
	if not _moved:
		if pos.distance_to(_start_pos) < SLOP_PX:
			return
		_moved = true
	var now_ms := Time.get_ticks_msec()
	var dt := maxf(0.008, float(now_ms - _last_drag_msec) * 0.001)
	_last_drag_msec = now_ms
	var delta := pos - _last_pos
	_last_pos = pos
	if _scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_scroll.scroll_vertical = maxi(0, _scroll.scroll_vertical - int(round(delta.y)))
		_vel_y = lerpf(_vel_y, delta.y / dt, 0.55)
	if _scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_scroll.scroll_horizontal = maxi(0, _scroll.scroll_horizontal - int(round(delta.x)))
		_vel_x = lerpf(_vel_x, delta.x / dt, 0.55)
	var vp := get_viewport()
	if vp != null:
		vp.set_input_as_handled()


func _end_track() -> void:
	var was_moved := _moved
	_tracking = false
	_touch_id = -1
	_moved = false
	if Time.get_ticks_msec() - _last_drag_msec > 120:
		_vel_y = 0.0
		_vel_x = 0.0
	if was_moved:
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _can_handle_at(st.position):
				_begin_track(st.position, true, st.index)
		elif _tracking and _is_touch and st.index == _touch_id:
			_end_track()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _tracking and _is_touch and sd.index == _touch_id:
			_apply_drag(sd.position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if not (_tracking and _is_touch) and _can_handle_at(mb.position):
					_begin_track(mb.position, false, -1)
			elif _tracking and not _is_touch:
				_end_track()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _tracking and not _is_touch and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_apply_drag(mm.position)


func _process(delta: float) -> void:
	if _tracking or _scroll == null or not is_instance_valid(_scroll) or not _scroll.is_visible_in_tree():
		return
	var ui_dt := minf(delta / maxf(Engine.time_scale, 0.01), 0.05)
	if absf(_vel_y) > 10.0 and _scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		var step_y := int(round(_vel_y * ui_dt))
		if step_y != 0:
			_scroll.scroll_vertical = maxi(0, _scroll.scroll_vertical - step_y)
		_vel_y *= exp(-10.0 * ui_dt)
	else:
		_vel_y = 0.0
	if absf(_vel_x) > 10.0 and _scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		var step_x := int(round(_vel_x * ui_dt))
		if step_x != 0:
			_scroll.scroll_horizontal = maxi(0, _scroll.scroll_horizontal - step_x)
		_vel_x *= exp(-10.0 * ui_dt)
	else:
		_vel_x = 0.0
