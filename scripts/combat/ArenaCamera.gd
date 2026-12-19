extends Camera2D

# Lets the player look around the arena with WASD / arrow keys or right-mouse drag,
# and zoom with the mouse wheel. Input is blocked while a modal panel (shop) is open.

const MAP_RECT := Rect2(-200.0, -112.5, 1200.0, 675.0)
@export var move_speed: float = 260.0
# Zoom 1.0 fits 960x540 of the 1200x675 arena into the 960x540 view; pan to see the rest.
@export var min_zoom: float = 1.0
@export var max_zoom: float = 1.5
@export var zoom_step: float = 0.1

var _center: Vector2 = Vector2(400.0, 225.0)
var _current_zoom: float = 1.0
var _dragging: bool = false

func _ready() -> void:
	offset = Vector2.ZERO
	_current_zoom = min_zoom
	_apply_zoom()
	limit_left = int(MAP_RECT.position.x)
	limit_top = int(MAP_RECT.position.y)
	limit_right = int(MAP_RECT.end.x)
	limit_bottom = int(MAP_RECT.end.y)
	position = _center

func _is_modal_open() -> bool:
	return get_tree().get_first_node_in_group("modal_open") != null

func _process(delta: float) -> void:
	if _is_modal_open():
		_dragging = false
		return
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
	_current_zoom = clampf(value, min_zoom, max_zoom)
	_apply_zoom()
	# Re-clamp the center after the visible area changes.
	_move_center(Vector2.ZERO)

func _apply_zoom() -> void:
	zoom = Vector2(_current_zoom, _current_zoom)
	position = _center * zoom + position - _center
	position = _center * zoom + position - _center

func _move_center(delta_pos: Vector2) -> void:
	var view_size := get_viewport_rect().size
	var half_view := view_size * 0.5 / zoom
	_center += delta_pos
	_center.x = clampf(_center.x, MAP_RECT.position.x + half_view.x, MAP_RECT.end.x - half_view.x)
	_center.y = clampf(_center.y, MAP_RECT.position.y + half_view.y, MAP_RECT.end.y - half_view.y)
	position = _center
