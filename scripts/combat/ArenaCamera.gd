extends Camera2D

# Lets the player look around the arena with WASD / arrow keys, right-mouse drag,
# or mobile touch drag, and zoom with mouse wheel or pinch gestures.
# Input is blocked while a modal panel (shop) or unit/card drag is active.

const MAP_RECT := Rect2(-264.0, -156.0, 1488.0, 852.0)
const PREP_ZOOM: float = 1.0
const COMBAT_ZOOM: float = 0.68
const GATE_PREP_ZOOM: float = 1.0
const GATE_COMBAT_ZOOM: float = 0.84
const CASTLE_OVERVIEW_ZOOM: float = 0.62
const CASTLE_OVERVIEW_CENTER: Vector2 = Vector2(1200.0, 560.0)
const HOME_CENTER: Vector2 = Vector2(480.0, 270.0)
@export var move_speed: float = 260.0
@export var min_zoom: float = 0.62
@export var max_zoom: float = 2.4
@export var zoom_step: float = 0.1

func _get_prep_zoom() -> float:
	var gc := get_node_or_null("/root/GameConfig") if is_inside_tree() else null
	if gc != null and gc.has_method("is_mobile_layout") and bool(gc.call("is_mobile_layout")):
		return 1.18
	return GATE_PREP_ZOOM if _is_castle_mode else PREP_ZOOM

func _get_combat_zoom() -> float:
	if _is_castle_mode:
		return CASTLE_OVERVIEW_ZOOM
	var gc := get_node_or_null("/root/GameConfig") if is_inside_tree() else null
	if gc != null and gc.has_method("is_mobile_layout") and bool(gc.call("is_mobile_layout")):
		return 0.82
	return COMBAT_ZOOM

var _map_rect: Rect2 = MAP_RECT
var _center: Vector2 = HOME_CENTER
var _current_zoom: float = 1.0
var _dragging: bool = false
var _pinch_active: bool = false
var _zoom_tween: Tween = null
var _touch_points: Dictionary = {}
var _touch_start_points: Dictionary = {}
var _touch_blocked_ids: Dictionary = {}
var _pinch_prev_dist: float = 0.0
var _pinch_prev_mid: Vector2 = Vector2.ZERO
var _board_manager: Node = null
var _combat_hud: Node = null
var _is_castle_mode: bool = false
var _follow_unit: Node2D = null

signal camera_follow_changed(unit: Node2D)

func _ready() -> void:
	offset = Vector2.ZERO
	_current_zoom = PREP_ZOOM
	_apply_zoom()
	var ws := get_node_or_null("../WaveSpawner")
	var bm := get_node_or_null("../BoardManager")
	var map_node := get_node_or_null("../ArenaMap")
	_is_castle_mode = map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
	if _is_castle_mode and map_node.has_method("get_world_bounds"):
		_map_rect = map_node.get_world_bounds()
		min_zoom = 0.62
	else:
		_map_rect = MAP_RECT
		min_zoom = 0.68

	limit_left = int(_map_rect.position.x)
	limit_top = int(_map_rect.position.y)
	limit_right = int(_map_rect.end.x)
	limit_bottom = int(_map_rect.end.y)

	if ws:
		if ws.has_signal("combat_phase_started"):
			ws.combat_phase_started.connect(_on_combat_phase_started)
		if ws.has_signal("prep_phase_started"):
			ws.prep_phase_started.connect(_on_prep_phase_started)
	_board_manager = bm
	_combat_hud = get_node_or_null("../CombatHUD")
	if bm and bm.has_signal("active_gate_changed"):
		bm.active_gate_changed.connect(_on_active_gate_changed)
	if bm and bm.get("training_mode") == true:
		_current_zoom = COMBAT_ZOOM
		_apply_zoom()
		_move_center(Vector2.ZERO)
	else:
		_init_initial_view.call_deferred()


func _init_initial_view() -> void:
	var bm := get_node_or_null("../BoardManager")
	var map_node := get_node_or_null("../ArenaMap")
	_is_castle_mode = map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
	if _is_castle_mode and map_node.has_method("get_world_bounds"):
		_map_rect = map_node.get_world_bounds()
		min_zoom = 0.62
	else:
		_map_rect = MAP_RECT
		min_zoom = 0.68
	limit_left = int(_map_rect.position.x)
	limit_top = int(_map_rect.position.y)
	limit_right = int(_map_rect.end.x)
	limit_bottom = int(_map_rect.end.y)
	if _is_castle_mode and bm and bm.has_method("get_active_gate_config"):
		var g: Dictionary = bm.get_active_gate_config()
		var gate_center: Vector2 = g.get("cam_prep_pos", HOME_CENTER)
		_center = gate_center
		_current_zoom = 0.90
		_apply_zoom()
		position = _center
		transition_to_view(_get_prep_zoom(), gate_center, 0.72)
	else:
		_current_zoom = 0.90
		_apply_zoom()
		position = _center
		transition_to_view(_get_prep_zoom(), HOME_CENTER, 0.72)


func _on_combat_phase_started(_w: int) -> void:
	_dragging = false
	_pinch_active = false
	_touch_points.clear()
	unlock_follow()
	if _is_castle_mode:
		var map_node := get_node_or_null("../ArenaMap")
		var ws := get_node_or_null("../WaveSpawner")
		var threatened: Array = ws.get("threatened_gate_ids") if (ws != null and ws.get("threatened_gate_ids") is Array) else []
		if threatened.size() == 1 and map_node != null and map_node.has_method("get_gate_configs"):
			var target_gid := str(threatened[0])
			var gates: Array = map_node.get_gate_configs()
			for i in range(gates.size()):
				if str(gates[i].get("id", "")) == target_gid:
					if _board_manager != null and is_instance_valid(_board_manager):
						_board_manager.set("active_gate_index", i)
					if _combat_hud != null and is_instance_valid(_combat_hud) and _combat_hud.has_method("_refresh_castle_siege_hud"):
						_combat_hud.call("_refresh_castle_siege_hud")
					var pan_pos: Vector2 = gates[i].get("cam_combat_pos", gates[i].get("cam_prep_pos", HOME_CENTER))
					# Pan smoothly to the single threatened side without changing the player's zoom.
					transition_to_view(_current_zoom, pan_pos, 0.50)
					return
		var cc := CASTLE_OVERVIEW_CENTER
		if map_node != null and map_node.has_method("get_castle_center"):
			cc = (map_node.call("get_castle_center") as Vector2) + Vector2(0.0, 175.0)
		transition_to_view(_get_combat_zoom(), cc, 0.50)
		return
	transition_to_view(_get_combat_zoom(), HOME_CENTER, 0.45)


func _on_prep_phase_started(w: int) -> void:
	_dragging = false
	_pinch_active = false
	_touch_points.clear()
	unlock_follow()
	if _is_castle_mode:
		var bm := get_node_or_null("../BoardManager")
		var map_node := get_node_or_null("../ArenaMap")
		if w > 1:
			var ws := get_node_or_null("../WaveSpawner")
			var threatened: Array = ws.get("threatened_gate_ids") if (ws != null and ws.get("threatened_gate_ids") is Array) else []
			var sw_count := 0
			var se_count := 0
			if bm != null and bm.get("slot_units") is Array:
				for u_var in bm.get("slot_units"):
					var u := u_var as Node2D
					if u == null or not is_instance_valid(u) or u.get("is_dead") == true:
						continue
					var gid := str(u.get("assigned_gate_id")) if u.get("assigned_gate_id") != null else ""
					if gid == "":
						gid = "sw_gate" if u.global_position.x < 1200.0 else "se_gate"
					if gid == "sw_gate":
						sw_count += 1
					elif gid == "se_gate":
						se_count += 1
			var single_threat := str(threatened[0]) if threatened.size() == 1 else ""
			var zoom_same_gate := (single_threat == "sw_gate" and sw_count > 0 and se_count == 0) or (single_threat == "se_gate" and se_count > 0 and sw_count == 0)
			if zoom_same_gate and map_node != null and map_node.has_method("get_gate_configs"):
				var gates: Array = map_node.get_gate_configs()
				for i in range(gates.size()):
					if str(gates[i].get("id", "")) == single_threat:
						if bm != null and bm.has_method("select_gate") and int(bm.get("active_gate_index")) != i:
							bm.select_gate(i)
						else:
							transition_to_view(_get_prep_zoom(), gates[i].get("cam_prep_pos", HOME_CENTER), 0.48)
						return
			var cc := CASTLE_OVERVIEW_CENTER
			if map_node != null and map_node.has_method("get_castle_center"):
				cc = (map_node.call("get_castle_center") as Vector2) + Vector2(0.0, 175.0)
			transition_to_view(_get_combat_zoom(), cc, 0.48)
			return
		if bm and bm.has_method("get_active_gate_config"):
			var g: Dictionary = bm.get_active_gate_config()
			transition_to_view(_get_prep_zoom(), g.get("cam_prep_pos", HOME_CENTER), 0.48)
		return
	transition_to_view(_get_prep_zoom(), HOME_CENTER, 0.45)


func _on_active_gate_changed(_idx: int, gate_info: Dictionary) -> void:
	if not _is_castle_mode or gate_info.is_empty():
		return
	var ws := get_node_or_null("../WaveSpawner")
	var in_combat := ws != null and bool(ws.get("is_wave_active"))
	var target_pos: Vector2 = gate_info.get("cam_combat_pos" if in_combat else "cam_prep_pos", HOME_CENTER)
	var target_zoom: float = GATE_COMBAT_ZOOM if in_combat else _get_prep_zoom()
	transition_to_view(target_zoom, target_pos, 0.45)


func _effective_min_zoom() -> float:
	var view_size := get_viewport_rect().size
	if view_size.x <= 1.0 or view_size.y <= 1.0:
		return min_zoom
	return maxf(min_zoom, maxf(view_size.x / maxf(1.0, _map_rect.size.x), view_size.y / maxf(1.0, _map_rect.size.y)))


func _clamp_center_for_zoom(c: Vector2, target_zoom: float) -> Vector2:
	var view_size := get_viewport_rect().size
	var half_view := view_size * 0.5 / maxf(0.01, target_zoom)
	var min_x := _map_rect.position.x + half_view.x
	var max_x := _map_rect.end.x - half_view.x
	var min_y := _map_rect.position.y + half_view.y
	var max_y := _map_rect.end.y - half_view.y
	return Vector2(
		_map_rect.get_center().x if min_x >= max_x else clampf(c.x, min_x, max_x),
		_map_rect.get_center().y if min_y >= max_y else clampf(c.y, min_y, max_y)
	)


func transition_to_view(target_zoom: float, target_center: Vector2 = HOME_CENTER, duration: float = 0.45) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	var start_zoom := _current_zoom
	var start_center := _center
	var clamped_zoom := clampf(target_zoom, _effective_min_zoom(), max_zoom)
	var clamped_center := _clamp_center_for_zoom(target_center, clamped_zoom)
	_zoom_tween = create_tween()
	_zoom_tween.set_ignore_time_scale(true)
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_method(func(t: float):
		_current_zoom = lerpf(start_zoom, clamped_zoom, t)
		_apply_zoom()
		_center = _clamp_center_for_zoom(start_center.lerp(clamped_center, t), _current_zoom)
		position = _center
	, 0.0, 1.0, duration)

func _is_modal_open() -> bool:
	return get_tree().get_first_node_in_group("modal_open") != null


func _is_interaction_busy() -> bool:
	if _pinch_active or _touch_points.size() >= 2:
		return false
	if _board_manager != null and is_instance_valid(_board_manager):
		var dslot = _board_manager.get("_dragging_slot")
		if (dslot != null and int(dslot) != -1) or (bool(_board_manager.get("_marquee_active")) and bool(_board_manager.get("_marquee_hold_ready"))):
			return true
	if _combat_hud != null and is_instance_valid(_combat_hud):
		var didx = _combat_hud.get("_dragging_idx")
		if (didx != null and int(didx) != -1) or bool(_combat_hud.get("_inspect_drag_active")):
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
		_pinch_active = false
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
	var ui_delta := delta / maxf(Engine.time_scale, 0.01)
	if dir != Vector2.ZERO:
		unlock_follow()
		_move_center(dir.normalized() * move_speed * ui_delta)
	elif _follow_unit != null:
		if not is_instance_valid(_follow_unit) or _follow_unit.get("is_dead") == true:
			unlock_follow()
		else:
			_kill_zoom_tween()
			var fk := 1.0 - exp(-10.0 * ui_delta)
			_move_center((_follow_unit.global_position - _center) * fk)

func _is_point_over_touch_scrollable(screen_pos: Vector2) -> bool:
	if not is_inside_tree():
		return false
	var vp := get_viewport()
	if vp == null:
		return false
	var vp_rect := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	for n in get_tree().get_nodes_in_group("touch_scrollables"):
		if n is Control and is_instance_valid(n) and (n as Control).is_visible_in_tree():
			var gr := (n as Control).get_global_rect()
			if vp_rect.intersects(gr) and gr.has_point(screen_pos):
				return true
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			_dragging = false
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _is_modal_open() or _is_interaction_busy() or _is_point_over_touch_scrollable(st.position):
				_touch_blocked_ids[st.index] = true
				return
			_kill_zoom_tween()
			_touch_points[st.index] = st.position
			_touch_start_points[st.index] = st.position
			_reset_pinch_anchor()
			if _touch_points.size() >= 2 and _board_manager != null and is_instance_valid(_board_manager) and _board_manager.has_method("cancel_active_touch_interactions"):
				_board_manager.call("cancel_active_touch_interactions")
		else:
			if _touch_blocked_ids.has(st.index):
				_touch_blocked_ids.erase(st.index)
				_touch_start_points.erase(st.index)
				return
			_touch_points.erase(st.index)
			_touch_start_points.erase(st.index)
			_reset_pinch_anchor()
	elif event is InputEventScreenDrag and not _is_modal_open() and not _is_interaction_busy():
		var sd := event as InputEventScreenDrag
		if _touch_blocked_ids.has(sd.index):
			return
		if _touch_points.size() >= 2:
			_touch_points[sd.index] = sd.position
			_kill_zoom_tween()
			_handle_pinch_drag()
			get_viewport().set_input_as_handled()
		elif _touch_points.size() == 1 and not _pinch_active:
			_handle_single_touch_pan(sd)

func _handle_single_touch_pan(sd: InputEventScreenDrag) -> void:
	var prev_pos: Vector2 = _touch_points.get(sd.index, sd.position)
	_touch_points[sd.index] = sd.position
	if not _touch_start_points.has(sd.index):
		_touch_start_points[sd.index] = prev_pos
	var start_pos: Vector2 = _touch_start_points[sd.index]
	var delta_screen: Vector2 = sd.position - prev_pos
	if delta_screen.length_squared() < 0.01:
		delta_screen = sd.relative
	# Require deliberate pan drag (>= 10px) before breaking camera follow so taps never unlock.
	if sd.position.distance_to(start_pos) < 10.0 and delta_screen.length() < 10.0:
		return
	_kill_zoom_tween()
	unlock_follow()
	_move_center(-delta_screen / zoom)
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _is_modal_open() or _is_interaction_busy():
		return
	if event is InputEventScreenTouch:
		return
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _touch_blocked_ids.has(sd.index):
			return
		if _touch_points.size() == 1 and not _pinch_active:
			_handle_single_touch_pan(sd)
		elif _touch_points.size() >= 2:
			_touch_points[sd.index] = sd.position
			_kill_zoom_tween()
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
		if pg.delta.length_squared() > 0.01:
			unlock_follow()
		_move_center(pg.delta * 18.0 / zoom)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mb.pressed
			if mb.pressed:
				unlock_follow()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if not _is_pointer_over_scrollable():
				_set_zoom(_current_zoom + zoom_step)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not _is_pointer_over_scrollable():
				_set_zoom(_current_zoom - zoom_step)
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		unlock_follow()
		_move_center(-mm.relative / zoom)
		get_viewport().set_input_as_handled()


func follow_unit(unit: Node2D) -> void:
	if unit == null or not is_instance_valid(unit) or unit.get("is_dead") == true:
		unlock_follow()
		return
	if _follow_unit == unit:
		return
	_follow_unit = unit
	_kill_zoom_tween()
	camera_follow_changed.emit(_follow_unit)


func unlock_follow() -> void:
	if _follow_unit == null:
		return
	_follow_unit = null
	camera_follow_changed.emit(null)


func toggle_follow_unit(unit: Node2D) -> bool:
	if unit == null or not is_instance_valid(unit) or unit.get("is_dead") == true:
		unlock_follow()
		return false
	if _follow_unit == unit:
		unlock_follow()
		return false
	follow_unit(unit)
	return true


func get_follow_unit() -> Node2D:
	if _follow_unit != null and (not is_instance_valid(_follow_unit) or _follow_unit.get("is_dead") == true):
		_follow_unit = null
	return _follow_unit


func _kill_zoom_tween() -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()


func _reset_pinch_anchor() -> void:
	if _touch_points.size() >= 2:
		_pinch_active = true
		var keys := _touch_points.keys()
		var p0: Vector2 = _touch_points[keys[0]]
		var p1: Vector2 = _touch_points[keys[1]]
		_pinch_prev_dist = p0.distance_to(p1)
		_pinch_prev_mid = (p0 + p1) * 0.5
	else:
		_pinch_active = false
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
	var new_zoom := clampf(target_zoom, _effective_min_zoom(), max_zoom)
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
	_current_zoom = clampf(value, _effective_min_zoom(), max_zoom)
	_apply_zoom()
	# Re-clamp the center after the visible area changes.
	_move_center(Vector2.ZERO)

func _apply_zoom() -> void:
	zoom = Vector2(_current_zoom, _current_zoom)

func _move_center(delta_pos: Vector2) -> void:
	_center = _clamp_center_for_zoom(_center + delta_pos, zoom.x)
	position = _center
