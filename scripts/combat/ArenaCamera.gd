extends Camera2D

# Lets the player look around the arena with WASD / arrow keys or right-mouse drag,
# and zoom with the mouse wheel. Input is blocked while a modal panel (shop) is open.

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
	if bm and bm.get("training_mode") == true:
		_current_zoom = COMBAT_ZOOM
		_apply_zoom()
		_move_center(Vector2.ZERO)


func transition_to_view(target_zoom: float, target_center: Vector2 = HOME_CENTER, duration: float = 0.45) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	var clamped_zoom := clampf(target_zoom, min_zoom, max_zoom)
	_zoom_tween = create_tween().set_parallel(true)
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

func _process(delta: float) -> void:
	if _is_modal_open():
		_dragging = false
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
		_move_center(dir.normalized() * move_speed * delta)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			_dragging = false

func _unhandled_input(event: InputEvent) -> void:
	if _is_modal_open():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(_current_zoom + zoom_step)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(_current_zoom - zoom_step)
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_move_center(-mm.relative / zoom)
		get_viewport().set_input_as_handled()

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
