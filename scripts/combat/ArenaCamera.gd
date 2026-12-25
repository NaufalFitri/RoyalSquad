extends Camera2D

# Lets the player look around the arena with WASD / arrow keys, right-mouse drag,
# or mobile touch drag, and zoom with mouse wheel or pinch gestures.
# Input is blocked while a modal panel (shop) or unit/card drag is active.

const MAP_RECT := Rect2(-264.0, -156.0, 1488.0, 852.0)
const PREP_ZOOM: float = 1.0
const COMBAT_ZOOM: float = 0.68
const HOME_CENTER: Vector2 = Vector2(480.0, 270.0)
@export var move_speed: float = 260.0
@export var min_zoom: float = 0.68
@export var max_zoom: float = 2.0
@export var zoom_step: float = 0.1

var _center: Vector2 = HOME_CENTER
var _current_zoom: float = 1.0
var _dragging: bool = false
var _zoom_tween: Tween = null
var _touch_points: Dictionary = {}
var _pinch_prev_dist: float = 0.0
var _pinch_prev_mid: Vector2 = Vector2.ZERO
var _board_manager: Node = null
var _combat_hud: Node = null

func _ready() -> void:
	offset = Vector2.ZERO
	_current_zoom = PREP_ZOOM
	_apply_zoom()
	limit_left = int(MAP_RECT.position.x)
	limit_top = int(MAP_RECT.position.y)
	limit_right = int(MAP_RECT.end.x)
	limit_bottom = int(MAP_RECT.end.y)
	position = _center
	var ws := get_node_or_null("../WaveSpawner")
	if ws:
		if ws.has_signal("combat_phase_started"):
			ws.combat_phase_started.connect(func(_w): transition_to_view(COMBAT_ZOOM, HOME_CENTER, 0.45))
		if ws.has_signal("prep_phase_started"):
			ws.prep_phase_started.connect(func(_w): transition_to_view(PREP_ZOOM, HOME_CENTER, 0.45))
	var bm := get_node_or_null("../BoardManager")
	_board_manager = bm
	_combat_hud = get_node_or_null("../CombatHUD")
	if bm and bm.get("training_mode") == true:
		_current_zoom = COMBAT_ZOOM
		_apply_zoom()
		_move_center(Vector2.ZERO)


func transition_to_view(target_zoom: float, target_center: Vector2 = HOME_CENTER, duration: float = 0.45) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	var clamped_zoom := clampf(target_zoom, min_zoom, max_zoom)
	_zoom_tween = create_tween().set_parallel(true)
	_zoom_tween.set_ignore_time_scale(true)
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_method(_set_zoom_animated, _current_zoom, clamped_zoom, duration)
	_zoom_tween.tween_property(self, "_center", target_center, duration)
	_zoom_tween.finished.connect(func(): _move_center(Vector2.ZERO))


func _set_zoom_animated(val: float) -> void:
	_current_zoom = clampf(val, min_zoom, max_zoom)
	_apply_zoom()
	_move_center(Vector2.ZERO)

func _is_modal_open() -> bool:
	return get_tree().get_first_node_in_group("modal_open") != null


func _is_interaction_busy() -> bool:
	if _board_manager != null and is_instance_valid(_board_manager):
		if int(_board_manager.get("_dragging_slot")) != -1 or bool(_board_manager.get("_marquee_active")):
			return true
	if _combat_hud != null and is_instance_valid(_combat_hud):
		if int(_combat_hud.get("_dragging_idx")) != -1 or bool(_combat_hud.get("_inspect_drag_active")):
			return true
	return false


func _is_pointer_over_scrollable() -> bool:
	var hovered := get_viewport().gui_get_hovered_control()
	var cur: Node = hovered
	while cur != null:
		if cur is ScrollContainer or cur is ScrollBar or cur is Slider:
			return true
		if cur is PanelContainer and (cur.get_parent() is Control and (cur.get_parent().name == "" or cur.get_parent().z_index >= 100)):
			return true
		cur = cur.get_parent()
	return false


func _process(delta: float) -> void:
	if _is_modal_open() or _is_interaction_busy():
		_dragging = false
		_touch_points.clear()
		_pinch_prev_dist = 0.0
		return
	if _dragging and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_dragging = false
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if dir != Vector2.ZERO:
		var ui_delta := delta / maxf(Engine.time_scale, 0.01)
		_move_center(dir.normalized() * move_speed * ui_delta)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			_dragging = false
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if not st.pressed:
			_touch_points.erase(st.index)
			_reset_pinch_anchor()

func _unhandled_input(event: InputEvent) -> void:
	if _is_modal_open() or _is_interaction_busy():
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_kill_zoom_tween()
			_touch_points[st.index] = st.position
			_reset_pinch_anchor()
		else:
			_touch_points.erase(st.index)
			_reset_pinch_anchor()
		return
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		var prev_pos: Vector2 = _touch_points.get(sd.index, sd.position)
		_touch_points[sd.index] = sd.position
		_kill_zoom_tween()
		if _touch_points.size() == 1:
			var delta_screen: Vector2 = sd.position - prev_pos
			_move_center(-delta_screen / zoom)
			get_viewport().set_input_as_handled()
		elif _touch_points.size() >= 2:
			_handle_pinch_drag()
			get_viewport().set_input_as_handled()
		return
	elif event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		_set_zoom_at_point(_current_zoom * mg.factor, mg.position)
		get_viewport().set_input_as_handled()
		return
	elif event is InputEventPanGesture:
		var pg := event as InputEventPanGesture
		_move_center(pg.delta * 18.0 / zoom)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if not _is_pointer_over_scrollable():
				_set_zoom(_current_zoom + zoom_step)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not _is_pointer_over_scrollable():
				_set_zoom(_current_zoom - zoom_step)
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_move_center(-mm.relative / zoom)
		get_viewport().set_input_as_handled()


func _kill_zoom_tween() -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()


func _reset_pinch_anchor() -> void:
	if _touch_points.size() >= 2:
		var keys := _touch_points.keys()
		var p0: Vector2 = _touch_points[keys[0]]
		var p1: Vector2 = _touch_points[keys[1]]
		_pinch_prev_dist = p0.distance_to(p1)
		_pinch_prev_mid = (p0 + p1) * 0.5
	else:
		_pinch_prev_dist = 0.0


func _handle_pinch_drag() -> void:
	if _touch_points.size() < 2:
		return
	var keys := _touch_points.keys()
	var p0: Vector2 = _touch_points[keys[0]]
	var p1: Vector2 = _touch_points[keys[1]]
	var new_dist := p0.distance_to(p1)
	var new_mid := (p0 + p1) * 0.5
	if _pinch_prev_dist > 10.0 and new_dist > 10.0:
		var mid_delta := new_mid - _pinch_prev_mid
		_move_center(-mid_delta / zoom)
		_set_zoom_at_point(_current_zoom * (new_dist / _pinch_prev_dist), new_mid)
	_pinch_prev_dist = new_dist
	_pinch_prev_mid = new_mid


func _set_zoom_at_point(target_zoom: float, screen_point: Vector2) -> void:
	_kill_zoom_tween()
	var old_zoom := _current_zoom
	var new_zoom := clampf(target_zoom, min_zoom, max_zoom)
	if is_equal_approx(old_zoom, new_zoom):
		return
	var view_half := get_viewport_rect().size * 0.5
	var focus_offset := screen_point - view_half
	_current_zoom = new_zoom
	_apply_zoom()
	_move_center(focus_offset * (1.0 / old_zoom - 1.0 / new_zoom))

func _set_zoom(value: float) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_current_zoom = clampf(value, min_zoom, max_zoom)
	_apply_zoom()
	# Re-clamp the center after the visible area changes.
	_move_center(Vector2.ZERO)

func _apply_zoom() -> void:
	zoom = Vector2(_current_zoom, _current_zoom)

func _move_center(delta_pos: Vector2) -> void:
	var view_size := get_viewport_rect().size
	var half_view := view_size * 0.5 / zoom
	_center += delta_pos
	_center.x = clampf(_center.x, MAP_RECT.position.x + half_view.x, MAP_RECT.end.x - half_view.x)
	_center.y = clampf(_center.y, MAP_RECT.position.y + half_view.y, MAP_RECT.end.y - half_view.y)
	position = _center
