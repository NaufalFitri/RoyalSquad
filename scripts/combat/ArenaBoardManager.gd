class_name ArenaBoardManager
extends Node

signal hand_evaluated(hand_result: Dictionary)
signal merge_executed(hand_name: String)
signal board_reordered(slot_a: int, slot_b: int)
signal board_changed

# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0
const ARENA_TABLE_Y_LIMIT: float = 404.0
const LIVE_SWAP_RADIUS: float = 26.0
const DROP_SLOT_RADIUS: float = 36.0
const DEPLOY_CENTER: Vector2 = Vector2(480.0, 248.0)
# Slightly larger than the grey flagstone box (200px) while safely inside outer enemy spawners.
const DEPLOY_ISO_RADIUS: float = 300.0
const DEPLOY_MIN_BOUNDS: Vector2 = Vector2(180.0, 108.0)
const DEPLOY_MAX_BOUNDS: Vector2 = Vector2(780.0, 388.0)
const SPAWNER_EXCLUSION_DIST: float = 95.0

@export var unit_scene: PackedScene # Assign res://scenes/units/BaseUnit.tscn
@export var pedestals_container: Node2D # Assign PedestalSlots (used for training anchors / overlay)
@export var active_units_container: Node2D # Assign Entities/ActiveUnits
# --- ADD THESE EXPORTS AT THE TOP OF ArenaBoardManager.gd ---
@export_group("DRL Training Mode")
@export var training_mode: bool = false
@export var target_training_suit: CardData.Suit = CardData.Suit.SPADE
@export var wave_spawner: WaveSpawner
@export var episode_duration: float = 25.0

var _episode_timer: float = 0.0

var slot_cards: Array[CardData] = [null, null, null, null, null]
var slot_units: Array[Node2D] = [null, null, null, null, null]
var slot_home_positions: Array[Vector2] = []
var pedestal_markers: Array[Marker2D] = []
var current_hand_result: Dictionary = { "hand_type": PokerEvaluator.HandType.NONE, "name": "No Hand", "slot_indices": [] }
var _training_units_spawned: bool = false

signal unit_selected(slot_index: int)
signal unit_deselected
signal unit_drag_started(slot_index: int)
signal unit_drag_moved(slot_index: int, screen_pos: Vector2, in_deploy_zone: bool)
signal unit_drag_ended(slot_index: int, screen_pos: Vector2)

var _dragging_slot: int = -1
var _drag_origin_screen: Vector2 = Vector2.ZERO
var _is_unit_dragging: bool = false
var _drag_overlay: Node2D = null
var _glide_tweens: Dictionary = {}

class DeployZoneOverlay extends Node2D:
	var zone_active: bool = false
	var cursor_world: Vector2 = Vector2.ZERO
	var cursor_valid: bool = false
	var show_cursor: bool = false
	var unit_positions: Array[Vector2] = []
	var active_pos_idx: int = -1
	var swap_pos_idx: int = -1

	func update_zone(active: bool, world_pt: Vector2, valid: bool, show_pt: bool, positions: Array[Vector2], active_p: int, swap_p: int = -1) -> void:
		zone_active = active
		cursor_world = world_pt
		cursor_valid = valid
		show_cursor = show_pt
		unit_positions = positions
		active_pos_idx = active_p
		swap_pos_idx = swap_p
		visible = zone_active
		queue_redraw()

	func _draw() -> void:
		if not zone_active:
			return
		var c := DEPLOY_CENTER
		var rx := DEPLOY_ISO_RADIUS
		var ry := DEPLOY_ISO_RADIUS * 0.5
		var diamond := PackedVector2Array([
			c + Vector2(0.0, -ry),
			c + Vector2(rx, 0.0),
			c + Vector2(0.0, ry),
			c + Vector2(-rx, 0.0),
			c + Vector2(0.0, -ry),
		])
		draw_colored_polygon(diamond.slice(0, 4), Color(0.25, 0.78, 0.95, 0.06))
		draw_polyline(diamond, Color(0.45, 0.90, 1.0, 0.62), 2.0)

		for i in range(unit_positions.size()):
			var center := unit_positions[i]
			var is_swap := (i == swap_pos_idx)
			var is_active := (i == active_pos_idx)
			var col := Color(1.0, 0.86, 0.35, 0.92) if is_swap else (Color(1.0, 0.86, 0.35, 0.80) if is_active else Color(0.75, 0.85, 1.0, 0.32))
			var width := 2.6 if is_swap else (2.0 if is_active else 1.3)
			var r := 22.0 if is_swap else 16.0
			var pts := PackedVector2Array()
			for step in range(25):
				var ang := float(step) / 24.0 * TAU
				pts.append(center + Vector2(cos(ang) * r, sin(ang) * (r * 0.5)))
			draw_polyline(pts, col, width)

		if show_cursor:
			var ring_col := Color(0.35, 1.0, 0.65, 0.92) if cursor_valid else Color(1.0, 0.32, 0.32, 0.92)
			var c_pts := PackedVector2Array()
			for step in range(25):
				var ang := float(step) / 24.0 * TAU
				c_pts.append(cursor_world + Vector2(cos(ang) * 18.0, sin(ang) * 9.0))
			draw_polyline(c_pts, ring_col, 2.2)

var _pedestal_base_positions: Array[Vector2] = []
var _pedestals_sunken: bool = false

var _awakening_fused_this_prep: bool = false

signal stamina_changed(current_stamina: float, max_stamina: float)

@export var max_squad_stamina: float = 100.0
@export var stamina_regen_per_sec: float = 16.0
var squad_stamina: float = 100.0
var _last_emitted_stamina: float = -1.0

signal fusion_selection_started(eligible_slots: Array, hand_name: String)
signal fusion_selection_cancelled

var is_selecting_fusion_target: bool = false

func _ready() -> void:
	add_to_group("board_manager")
	
	# Parse --suit=<name> even when godot-rl wraps it inside --additional_args=[...]
	var all_args := " ".join(OS.get_cmdline_args()) + " " + " ".join(OS.get_cmdline_user_args())
	if "--suit=" in all_args:
		training_mode = true
		if "--suit=heart" in all_args:
			target_training_suit = CardData.Suit.HEART
		elif "--suit=club" in all_args:
			target_training_suit = CardData.Suit.CLUB
		elif "--suit=diamond" in all_args:
			target_training_suit = CardData.Suit.DIAMOND
		elif "--suit=spade" in all_args:
			target_training_suit = CardData.Suit.SPADE

	var sync_node := get_node_or_null("../Sync")
	if sync_node:
		sync_node.set("control_mode", 1 if training_mode else 0) # 1 = TRAINING, 0 = HUMAN (JSON inference runs in UnitAIController2D)
		if not training_mode:
			sync_node.set("onnx_model_path", "")
	
	for child in pedestals_container.get_children():
		if child is Marker2D:
			pedestal_markers.append(child)
			slot_home_positions.append(child.global_position)
			child.scale = Vector2.ONE * ARENA_ACTOR_SCALE
			var spr := child.get_node_or_null("Sprite2D") as Sprite2D
			if spr:
				spr.visible = false
			_pedestal_base_positions.append(spr.position if spr else Vector2.ZERO)

	# Keep all 5 ground pedestals outside the solid Royal Tower footprint in Tower Mode.
	if GameConfig.mode == GameConfig.MODE_TOWER and pedestal_markers.size() >= 5:
		pedestal_markers[1].position = Vector2(412.0, 220.0)
		pedestal_markers[2].position = Vector2(480.0, 316.0)
		pedestal_markers[3].position = Vector2(548.0, 220.0)
		for i in range(pedestal_markers.size()):
			slot_home_positions[i] = pedestal_markers[i].global_position

	_drag_overlay = DeployZoneOverlay.new()
	_drag_overlay.z_index = -1
	_drag_overlay.visible = false
	pedestals_container.add_child(_drag_overlay)

	if wave_spawner:
		wave_spawner.combat_phase_started.connect(func(_w): set_pedestals_sunken(true))
		wave_spawner.prep_phase_started.connect(func(_w):
			_awakening_fused_this_prep = false
			set_pedestals_sunken(false)
			reset_squad_stamina() # Or reset_squad_stamina()
		)
	_refresh_board_state()
	
	if training_mode:
		reset_training_episode()

# 3. Add set_pedestals_sunken() and update _refresh_board_state() so sunken pedestals stay dim:
func set_pedestals_sunken(sunken: bool) -> void:
	_pedestals_sunken = sunken
	if sunken and _dragging_slot != -1:
		var cancelled_unit := slot_units[_dragging_slot]
		if cancelled_unit != null and is_instance_valid(cancelled_unit):
			cancelled_unit.z_index = 20 if (cancelled_unit is BaseUnit and cancelled_unit.stationed_on_tower) else 0
			cancelled_unit.global_position = _get_slot_home_position(_dragging_slot)
		_dragging_slot = -1
		_is_unit_dragging = false
		set_deploy_preview(false)
	for i in range(pedestal_markers.size()):
		var spr := pedestal_markers[i].get_node_or_null("Sprite2D") as Sprite2D
		if spr == null:
			continue
		var base_pos := _pedestal_base_positions[i]
		var tw := create_tween().set_parallel(true)
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN if sunken else Tween.EASE_OUT)
		if sunken:
			tw.tween_property(spr, "position:y", base_pos.y + 10.0, 0.24).set_delay(i * 0.04)
			tw.tween_property(spr, "scale", Vector2(1.08, 0.15), 0.24).set_delay(i * 0.04)
			tw.tween_property(spr, "modulate", Color(0.35, 0.32, 0.42, 0.55), 0.20).set_delay(i * 0.04)
		else:
			tw.tween_property(spr, "position:y", base_pos.y, 0.28).set_delay(i * 0.04)
			tw.tween_property(spr, "scale", Vector2.ONE, 0.28).set_delay(i * 0.04)
	if not sunken:
		_refresh_board_state()

# Add to ArenaBoardManager.gd so clicking any occupied pedestal recalls the unit reliably:
# 3. Replace _unhandled_input() and add _input() in ArenaBoardManager.gd:
func _unit_pointer_distance(world_pos: Vector2, unit: Node2D, fallback_pos: Vector2 = Vector2.ZERO) -> float:
	var best_d := INF if fallback_pos == Vector2.ZERO else world_pos.distance_to(fallback_pos)
	if unit != null and is_instance_valid(unit):
		var u_pos := unit.global_position
		best_d = minf(best_d, world_pos.distance_to(u_pos))
		best_d = minf(best_d, world_pos.distance_to(u_pos + Vector2(0.0, -16.0)))
		best_d = minf(best_d, world_pos.distance_to(u_pos + Vector2(0.0, -30.0)))
		if unit.has_method("is_point_in_interaction") and unit.is_point_in_interaction(world_pos):
			best_d = minf(best_d, world_pos.distance_to(u_pos + Vector2(0.0, -16.0)) * 0.5)
	return best_d


func _find_best_slot_at(click_world: Vector2, candidate_indices: Array, max_dist: float = 36.0) -> int:
	var best_idx: int = -1
	var has_stationed := false
	for i in candidate_indices:
		var si: int = int(i)
		if si >= 0 and si < slot_units.size() and slot_units[si] != null and slot_units[si].get("stationed_on_tower") == true:
			has_stationed = true
	var effective_max := max_dist
	if has_stationed:
		effective_max = maxf(effective_max, 44.0)
	var best_dist: float = effective_max
	for i in candidate_indices:
		var slot_i: int = int(i)
		if slot_i < 0 or slot_i >= slot_cards.size():
			continue
		var d := _unit_pointer_distance(click_world, slot_units[slot_i], _get_slot_home_position(slot_i))
		if d <= best_dist:
			best_dist = d
			best_idx = slot_i
	return best_idx


func _unhandled_input(event: InputEvent) -> void:
	if training_mode:
		return
	if get_tree().get_first_node_in_group("modal_open") != null:
		return
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		var click_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb.position
		var occupied: Array[int] = []
		for i in range(slot_cards.size()):
			if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
				occupied.append(i)
		var clicked_slot: int = _find_best_slot_at(click_world, occupied, 36.0)
		if clicked_slot != -1:
			# The unit scroll opens on a double click only; a single click just starts a drag.
			if mb.double_click:
				unit_selected.emit(clicked_slot)
			# Allow dragging units only during Prep Phase (when wave is inactive)
			if wave_spawner == null or not wave_spawner.is_wave_active:
				_dragging_slot = clicked_slot
				_drag_origin_screen = mb.position
				_is_unit_dragging = false
			get_viewport().set_input_as_handled()
			return
		unit_deselected.emit()


func _input(event: InputEvent) -> void:
	if _dragging_slot == -1:
		return

	var unit := slot_units[_dragging_slot]
	if unit == null or not is_instance_valid(unit):
		_dragging_slot = -1
		_is_unit_dragging = false
		set_deploy_preview(false)
		return

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not _is_unit_dragging and mm.position.distance_to(_drag_origin_screen) > 3.0:
			_is_unit_dragging = true
			if unit is BaseUnit and unit.stationed_on_tower:
				unit.set_tower_stationed(false)
			_kill_glide_tween(unit)
			unit.z_index = 40
			unit_drag_started.emit(_dragging_slot)
		if _is_unit_dragging:
			var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mm.position
			unit.global_position = world_pos
			var over_tower := GameConfig.mode == GameConfig.MODE_TOWER and Rect2(416.0, 128.0, 128.0, 165.0).has_point(world_pos)
			var in_zone := is_in_deploy_zone(world_pos) or over_tower
			var show_pt := (mm.position.y < ARENA_TABLE_Y_LIMIT) and not over_tower
			unit.visible = in_zone
			set_deploy_preview(true, world_pos, in_zone, show_pt, _dragging_slot)
			unit_drag_moved.emit(_dragging_slot, mm.position, in_zone)

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			var released_slot := _dragging_slot
			var was_dragging := _is_unit_dragging
			_dragging_slot = -1
			_is_unit_dragging = false
			set_deploy_preview(false)
			unit.visible = true
			if unit is BaseUnit and unit.stationed_on_tower:
				unit.z_index = 20
			else:
				unit.z_index = 0

			if was_dragging:
				var drop_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb.position
				if mb.position.y < ARENA_TABLE_Y_LIMIT and is_in_deploy_zone(drop_world):
					var clamped := clamp_to_deploy_zone(drop_world)
					_set_slot_home_position(released_slot, clamped)
					unit.global_position = clamped
				else:
					unit.global_position = _get_slot_home_position(released_slot)
				unit_drag_ended.emit(released_slot, mb.position)
				get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if training_mode or (wave_spawner != null and wave_spawner.is_wave_active):
		if squad_stamina < max_squad_stamina:
			squad_stamina = minf(max_squad_stamina, squad_stamina + stamina_regen_per_sec * delta)
			if absf(squad_stamina - _last_emitted_stamina) >= 0.4 or squad_stamina >= max_squad_stamina:
				_last_emitted_stamina = squad_stamina
				stamina_changed.emit(squad_stamina, max_squad_stamina)

	if not training_mode:
		return
	
	_episode_timer += delta
	if _episode_timer >= episode_duration:
		reset_training_episode()

# 3. Add these helper methods to ArenaBoardManager.gd:
func reset_squad_stamina() -> void:
	squad_stamina = max_squad_stamina
	stamina_changed.emit(squad_stamina, max_squad_stamina)

func get_stamina_ratio() -> float:
	return clampf(squad_stamina / maxf(1.0, max_squad_stamina), 0.0, 1.0)

func can_spend_stamina(cost: float) -> bool:
	return squad_stamina >= cost

func spend_stamina(cost: float) -> bool:
	if squad_stamina < cost:
		return false
	squad_stamina -= cost
	stamina_changed.emit(squad_stamina, max_squad_stamina)
	return true

func add_squad_stamina(amount: float) -> void:
	squad_stamina = minf(max_squad_stamina, squad_stamina + amount)
	stamina_changed.emit(squad_stamina, max_squad_stamina)

func reset_training_episode() -> void:
	_episode_timer = 0.0
	reset_squad_stamina()
	
	if wave_spawner and wave_spawner.has_method("reset_for_training"):
		wave_spawner.reset_for_training()
	
	var squad_suits: Array[CardData.Suit] = [
		target_training_suit,
		target_training_suit,
		CardData.Suit.CLUB if target_training_suit != CardData.Suit.CLUB else CardData.Suit.HEART,
		CardData.Suit.HEART if target_training_suit != CardData.Suit.HEART else CardData.Suit.DIAMOND
	]
	
	# Spawn once on frame 0; recycle the exact same nodes on all future resets!
	if not _training_units_spawned:
		_training_units_spawned = true
		for i in range(squad_suits.size()):
			var c := CardData.new()
			c.suit = squad_suits[i]
			c.rank = randi_range(4, 10)
			c.card_name = "TrainUnit_%d" % i
			summon_card_to_slot(c, i)
			
			var spawned := slot_units[i]
			if spawned:
				spawned.is_training_unit = true # <-- THIS WAS MISSING!
				var ai := spawned.get_node_or_null("AIController2D")
				if ai:
					if squad_suits[i] == target_training_suit:
						ai.add_to_group("AGENT")
					else:
						ai.remove_from_group("AGENT")
						ai.heuristic = "human"
	else:
		for i in range(squad_suits.size()):
			var u := slot_units[i]
			if u != null and is_instance_valid(u):
				var ai := u.get_node_or_null("AIController2D")
				if ai:
					ai.done = true
					ai.reset()
				u.revive_at(pedestal_markers[i].global_position)

func get_max_deployed_units() -> int:
	var paths := 2
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node and map_node.has_method("get_enemy_spawn_points"):
		paths = maxi(1, map_node.get_enemy_spawn_points().size())
	return paths * 3


func get_deployed_unit_count() -> int:
	var count := 0
	for i in range(slot_cards.size()):
		if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
			count += 1
	return count


func is_in_deploy_zone(world_pos: Vector2) -> bool:
	if world_pos.x < DEPLOY_MIN_BOUNDS.x or world_pos.x > DEPLOY_MAX_BOUNDS.x:
		return false
	if world_pos.y < DEPLOY_MIN_BOUNDS.y or world_pos.y > DEPLOY_MAX_BOUNDS.y:
		return false
	var dx := absf(world_pos.x - DEPLOY_CENTER.x)
	var dy := absf(world_pos.y - DEPLOY_CENTER.y)
	if dx + dy * 2.0 > DEPLOY_ISO_RADIUS:
		return false
	if GameConfig.mode == GameConfig.MODE_TOWER and Rect2(424.0, 180.0, 112.0, 94.0).has_point(world_pos):
		return false
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node and map_node.has_method("get_enemy_spawn_points"):
		for sp in map_node.get_enemy_spawn_points():
			if world_pos.distance_to(sp) < SPAWNER_EXCLUSION_DIST:
				return false
	return true


func clamp_to_deploy_zone(world_pos: Vector2) -> Vector2:
	var p := Vector2(
		clampf(world_pos.x, DEPLOY_MIN_BOUNDS.x, DEPLOY_MAX_BOUNDS.x),
		clampf(world_pos.y, DEPLOY_MIN_BOUNDS.y, DEPLOY_MAX_BOUNDS.y)
	)
	var rel := p - DEPLOY_CENTER
	var iso_d := absf(rel.x) + absf(rel.y) * 2.0
	if iso_d > DEPLOY_ISO_RADIUS and iso_d > 0.001:
		p = DEPLOY_CENTER + rel * (DEPLOY_ISO_RADIUS / iso_d)
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node and map_node.has_method("get_enemy_spawn_points"):
		for sp in map_node.get_enemy_spawn_points():
			if p.distance_to(sp) < SPAWNER_EXCLUSION_DIST:
				p = p.lerp(DEPLOY_CENTER, 0.35)
	return p


func set_deploy_preview(active: bool, world_pt: Vector2 = Vector2.ZERO, valid: bool = false, show_pt: bool = false, dragging_idx: int = -1, swap_idx: int = -1) -> void:
	if _drag_overlay == null:
		return
	var positions: Array[Vector2] = []
	var active_p := -1
	var swap_p := -1
	for i in range(slot_units.size()):
		if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
			if i == dragging_idx:
				active_p = positions.size()
			if i == swap_idx:
				swap_p = positions.size()
			positions.append(_get_slot_home_position(i))
	_drag_overlay.call("update_zone", active, world_pt, valid, show_pt, positions, active_p, swap_p)


func _get_slot_home_position(slot_index: int) -> Vector2:
	if slot_index >= 0 and slot_index < slot_home_positions.size():
		return slot_home_positions[slot_index]
	if slot_index >= 0 and slot_index < pedestal_markers.size():
		return pedestal_markers[slot_index].global_position
	var row := int(slot_index / 4)
	var col := slot_index % 4
	return clamp_to_deploy_zone(DEPLOY_CENTER + Vector2(-90.0 + float(col) * 60.0, -30.0 + float(row) * 34.0))


func _set_slot_home_position(slot_index: int, pos: Vector2) -> void:
	while slot_home_positions.size() <= slot_index:
		slot_home_positions.append(DEPLOY_CENTER)
	slot_home_positions[slot_index] = pos


func _ensure_slot_capacity(slot_index: int) -> void:
	while slot_cards.size() <= slot_index:
		slot_cards.append(null)
	while slot_units.size() <= slot_index:
		slot_units.append(null)
	while slot_home_positions.size() <= slot_index:
		slot_home_positions.append(_get_slot_home_position(slot_home_positions.size()))


func summon_card_to_pos(card: CardData, world_pos: Vector2) -> bool:
	if not training_mode and get_deployed_unit_count() >= get_max_deployed_units():
		return false
	var target_pos := clamp_to_deploy_zone(world_pos)
	# Nudge gently if another deployed unit sits directly underneath.
	for i in range(slot_units.size()):
		if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
			var existing := _get_slot_home_position(i)
			if existing.distance_to(target_pos) < 14.0:
				target_pos = clamp_to_deploy_zone(target_pos + Vector2(22.0, 10.0))

	var target_slot := slot_cards.find(null)
	if target_slot == -1:
		target_slot = slot_cards.size()
	_ensure_slot_capacity(target_slot)
	_set_slot_home_position(target_slot, target_pos)
	return _spawn_unit_at_slot(card, target_slot, target_pos)


# Summon a CardData onto a specific slot or first open slot/position
func summon_card_to_slot(card: CardData, preferred_slot: int = -1) -> bool:
	if not training_mode and get_deployed_unit_count() >= get_max_deployed_units():
		return false
	var target_slot := preferred_slot
	if target_slot == -1 or (target_slot < slot_cards.size() and slot_cards[target_slot] != null):
		target_slot = slot_cards.find(null)
	if target_slot == -1:
		target_slot = slot_cards.size()
	_ensure_slot_capacity(target_slot)
	var target_pos := _get_slot_home_position(target_slot)
	if target_slot >= pedestal_markers.size():
		var col := target_slot % 4
		var row := int(target_slot / 4)
		target_pos = clamp_to_deploy_zone(DEPLOY_CENTER + Vector2(-90.0 + float(col) * 60.0, -34.0 + float(row) * 34.0))
		_set_slot_home_position(target_slot, target_pos)
	return _spawn_unit_at_slot(card, target_slot, target_pos)


func _spawn_unit_at_slot(card: CardData, target_slot: int, target_pos: Vector2) -> bool:
	_ensure_slot_capacity(target_slot)
	slot_cards[target_slot] = card
	_set_slot_home_position(target_slot, target_pos)

	var unit_instance: Node2D = unit_scene.instantiate()
	unit_instance.global_position = target_pos
	active_units_container.add_child(unit_instance)

	if unit_instance.has_method("setup_from_card"):
		unit_instance.setup_from_card(card, target_slot)

	if unit_instance.has_signal("unit_died"):
		unit_instance.unit_died.connect(_on_unit_node_died.bind(unit_instance))

	if unit_instance.has_signal("unit_clicked"):
		unit_instance.unit_clicked.connect(func(idx): unit_selected.emit(idx))

	slot_units[target_slot] = unit_instance
	_play_summon_tween(unit_instance)
	if not training_mode:
		AudioManager.play("card_flip", 0.04, -2.0)
		AudioManager.play("magic_ui_1", 0.05, -7.0)
	_refresh_board_state()
	return true

# Swap a hand card with the unit already deployed on a slot. Returns the old card, or null if the slot is empty.
func swap_card_with_slot(card: CardData, slot_index: int) -> CardData:
	if slot_index < 0 or slot_index >= slot_cards.size():
		return null
	if slot_cards[slot_index] == null:
		return null
	var old_card: CardData = slot_cards[slot_index]
	var keep_pos := _get_slot_home_position(slot_index)
	_clear_slot(slot_index)
	_spawn_unit_at_slot(card, slot_index, keep_pos)
	return old_card

func recall_unit_from_slot(slot_index: int) -> CardData:
	if slot_index < 0 or slot_index >= slot_cards.size():
		return null
	var card := slot_cards[slot_index]
	if card == null:
		return null
	_clear_slot(slot_index)
	_refresh_board_state()
	AudioManager.play("card_flip", 0.05, -3.0)
	return card
	
func sell_unit_from_slot(slot_index: int) -> int:
	if slot_index < 0 or slot_index >= slot_cards.size():
		return 0
	var card := slot_cards[slot_index]
	if card == null:
		return 0
	var refund := get_card_sell_value(card)
	_clear_slot(slot_index)
	_refresh_board_state()
	return refund

func get_card_sell_value(card: CardData) -> int:
	if card == null:
		return 0
	return 60 * maxi(1, card.evolution_tier)
	
# Snap surviving units back onto their home positions when combat ends
func reset_units_to_pedestals() -> void:
	for i in range(slot_units.size()):
		if slot_cards[i] != null:
			slot_cards[i].awakened_this_prep = false
		var unit := slot_units[i]
		if unit != null and is_instance_valid(unit) and not unit.is_dead:
			_kill_glide_tween(unit)
			if unit.get("stationed_on_tower") == true:
				continue
			var home := _get_slot_home_position(i)
			if unit.has_method("snap_to_pedestal"):
				unit.snap_to_pedestal(home)

func begin_fusion_selection() -> void:
	var hand_type: int = current_hand_result["hand_type"]
	var indices: Array = current_hand_result["slot_indices"]
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty():
		return

	# Full House automatically uses one of the 3-of-a-kind cards as the chassis, or still lets you pick among eligible slots!
	is_selecting_fusion_target = true
	fusion_selection_started.emit(indices, current_hand_result["name"])
	_highlight_fusion_candidates(indices)

func cancel_fusion_selection() -> void:
	if not is_selecting_fusion_target:
		return
	is_selecting_fusion_target = false
	fusion_selection_cancelled.emit()
	_refresh_board_state()

func _highlight_fusion_candidates(indices: Array) -> void:
	for i in range(pedestal_markers.size()):
		var spr := pedestal_markers[i].get_node_or_null("Sprite2D") as Sprite2D
		if spr:
			if i in indices:
				spr.modulate = Color(0.4, 1.8, 1.6) # Bright cyan-gold "Click Me!" pulse
			else:
				spr.modulate = Color(0.35, 0.35, 0.4)

func _resolve_card_hand_rank(card: CardData) -> int:
	if card == null:
		return PokerEvaluator.HandType.NONE
	if card.highest_fusion_hand > 0:
		return card.highest_fusion_hand
	match card.ascended_form:
		CardData.AscendedForm.ROYAL_MONARCH:
			return PokerEvaluator.HandType.ROYAL_FLUSH
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			return PokerEvaluator.HandType.STRAIGHT_FLUSH
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			return PokerEvaluator.HandType.FULL_HOUSE
		CardData.AscendedForm.GREATER_FLUSH:
			return PokerEvaluator.HandType.FLUSH
		CardData.AscendedForm.STRAIGHT_AVATAR:
			return PokerEvaluator.HandType.STRAIGHT
	if card.evolution_tier >= 7:
		return PokerEvaluator.HandType.ROYAL_FLUSH
	if card.evolution_tier == 6:
		return PokerEvaluator.HandType.STRAIGHT_FLUSH
	if card.evolution_tier == 5:
		return PokerEvaluator.HandType.FOUR_OF_A_KIND
	if card.evolution_tier == 4:
		return PokerEvaluator.HandType.THREE_OF_A_KIND
	if card.evolution_tier == 3:
		return PokerEvaluator.HandType.TWO_PAIR
	if card.evolution_tier == 2:
		return PokerEvaluator.HandType.PAIR
	return PokerEvaluator.HandType.NONE


# Triggered when the player clicks the golden "ROYAL FUSION" button
func execute_royal_fusion(anchor_slot: int = -1) -> void:
	var hand_type: int = current_hand_result["hand_type"]
	var indices: Array = current_hand_result["slot_indices"]
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty():
		return
	if anchor_slot == -1 or not (anchor_slot in indices):
		anchor_slot = indices[0]
		
	var prev_unit := slot_units[anchor_slot] as BaseUnit
	var prev_max_hp := prev_unit.max_hp if (prev_unit != null and is_instance_valid(prev_unit)) else 0.0
	var prev_atk := prev_unit.attack_damage if (prev_unit != null and is_instance_valid(prev_unit)) else 0.0
	var gained_hp := 0.0
	var gained_atk := 0.0

	var result_card: CardData = slot_cards[anchor_slot].duplicate()
	var prev_hand := _resolve_card_hand_rank(result_card)
	var is_higher_combo: bool = hand_type > prev_hand
	var inherit_ratio := 0.15
	if is_higher_combo and hand_type in [
		PokerEvaluator.HandType.STRAIGHT,
		PokerEvaluator.HandType.FLUSH,
		PokerEvaluator.HandType.FULL_HOUSE,
		PokerEvaluator.HandType.STRAIGHT_FLUSH,
		PokerEvaluator.HandType.ROYAL_FLUSH
	] and result_card.is_joker:
		# If a Joker wildcard is clicked as the anchor of an Ascended hand, adopt the primary suit of the hand
		var fallback_suit: int = current_hand_result.get("three_suit", -1)
		if fallback_suit == -1:
			for idx in indices:
				var c := slot_cards[idx]
				if c != null and not c.is_joker:
					fallback_suit = c.suit
					break
		if fallback_suit != -1:
			result_card.suit = fallback_suit
		result_card.is_joker = false
		result_card.card_name = _get_suit_unit_name(result_card.suit)

	var base_name := _get_base_unit_name(result_card.card_name)

	# Determine inherit ratio per hand type; only upgrade outline rank & form when the new combination is strictly higher
	match hand_type:
		PokerEvaluator.HandType.PAIR:
			inherit_ratio = 0.15
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 2)
		PokerEvaluator.HandType.TWO_PAIR:
			inherit_ratio = 0.12
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 3)
		PokerEvaluator.HandType.THREE_OF_A_KIND:
			inherit_ratio = 0.15
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 4)
		PokerEvaluator.HandType.STRAIGHT:
			inherit_ratio = 0.15
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 3)
				result_card.ascended_form = CardData.AscendedForm.STRAIGHT_AVATAR
				result_card.card_name = "Ascended " + base_name
		PokerEvaluator.HandType.FLUSH:
			inherit_ratio = 0.18
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 4)
				result_card.ascended_form = CardData.AscendedForm.GREATER_FLUSH
				result_card.card_name = "Greater " + base_name
		PokerEvaluator.HandType.FULL_HOUSE:
			inherit_ratio = 0.20
			for idx in indices:
				var sc := slot_cards[idx]
				if sc != null and sc.suit != result_card.suit and not result_card.inherited_suits.has(sc.suit):
					result_card.inherited_suits.append(sc.suit)
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 4)
				result_card.ascended_form = CardData.AscendedForm.FULL_HOUSE_PARAGON
				result_card.card_name = "Paragon " + base_name
		PokerEvaluator.HandType.FOUR_OF_A_KIND:
			inherit_ratio = 0.22
			if is_higher_combo:
				result_card.evolution_tier = maxi(result_card.evolution_tier, 5)
		PokerEvaluator.HandType.STRAIGHT_FLUSH:
			inherit_ratio = 0.28
			if is_higher_combo:
				result_card.evolution_tier = 6
				result_card.ascended_form = CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN
				result_card.is_fusion_locked = true
				result_card.card_name = "Sovereign " + base_name
		PokerEvaluator.HandType.ROYAL_FLUSH:
			inherit_ratio = 0.35
			if is_higher_combo:
				result_card.evolution_tier = 7
				result_card.ascended_form = CardData.AscendedForm.ROYAL_MONARCH
				result_card.is_fusion_locked = true
				result_card.card_name = "Monarch " + base_name

	result_card.highest_fusion_hand = maxi(prev_hand, hand_type)

	# Absorb a percentage of stats + secondary suit tags from all sacrificed units
	for idx in indices:
		if idx == anchor_slot:
			continue
		var sac_unit := slot_units[idx] as BaseUnit
		var sac_card := slot_cards[idx]
		if sac_unit != null and is_instance_valid(sac_unit):
			var add_hp := maxf(10.0, sac_unit.max_hp * inherit_ratio)
			var add_atk := maxf(3.0, sac_unit.attack_damage * inherit_ratio)
			result_card.bonus_hp += add_hp
			result_card.bonus_atk += add_atk
			gained_hp += add_hp
			gained_atk += add_atk
		if sac_card != null and not result_card.inherited_suits.has(sac_card.suit):
			result_card.inherited_suits.append(sac_card.suit)

	# Preserve inherited stats without lowering evolution_tier below old_tier
	var old_tier: int = slot_cards[anchor_slot].evolution_tier
	result_card.evolution_tier = maxi(result_card.evolution_tier, old_tier)

	# Clear all participating slots and summon the single fused/ascended champion on anchor_slot
	for idx in indices:
		_clear_slot(idx)

	summon_card_to_slot(result_card, anchor_slot)
	
	var new_unit := slot_units[anchor_slot] as BaseUnit
	if new_unit != null and is_instance_valid(new_unit):
		var min_hp := prev_max_hp + gained_hp
		var min_atk := prev_atk + gained_atk
		if new_unit.max_hp < min_hp:
			result_card.bonus_hp += (min_hp - new_unit.max_hp)
			new_unit.max_hp = min_hp
			new_unit.hp = min_hp
		if new_unit.attack_damage < min_atk:
			result_card.bonus_atk += (min_atk - new_unit.attack_damage)
			new_unit.attack_damage = min_atk

	if not training_mode:
		AudioManager.play("magic_ui_2", 0.04, -3.0)
		if result_card.ascended_form != CardData.AscendedForm.NONE:
			AudioManager.play("hand_synergy", 0.0, -2.0)
		else:
			AudioManager.play("wave_clear", 0.0, -2.0)
	unit_deselected.emit()
	merge_executed.emit(current_hand_result["name"])
	_refresh_board_state()

func swap_board_slots(slot_a: int, slot_b: int, keep_b_dragging: bool = false) -> void:
	if slot_a == slot_b or slot_a < 0 or slot_b < 0:
		return
	if slot_a >= slot_cards.size() or slot_b >= slot_cards.size():
		return

	var tmp_card: CardData = slot_cards[slot_a]
	slot_cards[slot_a] = slot_cards[slot_b]
	slot_cards[slot_b] = tmp_card

	var tmp_unit: Node2D = slot_units[slot_a]
	slot_units[slot_a] = slot_units[slot_b]
	slot_units[slot_b] = tmp_unit

	# Swap home positions and update each unit's slot_index
	var home_a := _get_slot_home_position(slot_a)
	var home_b := _get_slot_home_position(slot_b)
	_set_slot_home_position(slot_a, home_b)
	_set_slot_home_position(slot_b, home_a)
	for i in [slot_a, slot_b]:
		var u := slot_units[i] as BaseUnit
		if u != null and is_instance_valid(u):
			u.slot_index = i
			if keep_b_dragging and i == slot_b:
				continue
			if u.stationed_on_tower:
				continue
			if keep_b_dragging:
				_glide_unit_to_pedestal(u, _get_slot_home_position(i))
			else:
				_kill_glide_tween(u)
				u.global_position = _get_slot_home_position(i)

	if keep_b_dragging:
		AudioManager.play("card_flip", 0.04, -6.0)
	else:
		AudioManager.play("card_flip", 0.05, -3.0)
	board_reordered.emit(slot_a, slot_b)
	_refresh_board_state()

func find_unit_near_world(world_pos: Vector2, max_dist: float = 36.0) -> int:
	var best_idx: int = -1
	var best_dist: float = max_dist
	for i in range(slot_units.size()):
		if slot_cards[i] == null or slot_units[i] == null or not is_instance_valid(slot_units[i]):
			continue
		var u := slot_units[i]
		if u.get("stationed_on_tower") == true:
			continue
		var d: float = _unit_pointer_distance(world_pos, u)
		if d <= best_dist:
			best_dist = d
			best_idx = i
	return best_idx

func _update_drag_overlay(active_slot: int, hover_slot: int) -> void:
	if _drag_overlay == null:
		return
	var positions: Array[Vector2] = []
	for m in pedestal_markers:
		positions.append(m.global_position)
	_drag_overlay.call("update_state", positions, active_slot, hover_slot)

func _find_pedestal_near_world(world_pos: Vector2, max_dist: float, occupied_only: bool, exclude_slot: int) -> int:
	var best_idx: int = -1
	var best_dist: float = max_dist
	for i in range(pedestal_markers.size()):
		if i == exclude_slot:
			continue
		if occupied_only:
			if slot_cards[i] == null or slot_units[i] == null or not is_instance_valid(slot_units[i]):
				continue
			if slot_units[i].get("stationed_on_tower") == true:
				continue
		var d: float = world_pos.distance_to(pedestal_markers[i].global_position)
		if occupied_only and slot_units[i] != null and is_instance_valid(slot_units[i]):
			d = minf(d, world_pos.distance_to(slot_units[i].global_position + Vector2(0.0, -10.0)))
		if d <= best_dist:
			best_dist = d
			best_idx = i
	return best_idx

func _kill_glide_tween(u: Node2D) -> void:
	if u == null:
		return
	var id := u.get_instance_id()
	if _glide_tweens.has(id):
		var old_tw := _glide_tweens[id] as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
		_glide_tweens.erase(id)

func _glide_unit_to_pedestal(u: Node2D, target_pos: Vector2) -> void:
	if u == null or not is_instance_valid(u):
		return
	_kill_glide_tween(u)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(u, "global_position", target_pos, 0.12)
	_glide_tweens[u.get_instance_id()] = tw

func _get_suit_unit_name(suit: int) -> String:
	match suit:
		CardData.Suit.SPADE: return "Wyvern"
		CardData.Suit.HEART: return "Phoenix"
		CardData.Suit.CLUB: return "Golem"
		CardData.Suit.DIAMOND: return "Archer"
	return "Champion"

func _get_base_unit_name(raw_name: String) -> String:
	for prefix in ["Ascended ", "Greater ", "Paragon ", "Sovereign ", "Monarch "]:
		raw_name = raw_name.replace(prefix, "")
	return raw_name.strip_edges()

# Add to ArenaBoardManager.gd so clicking any occupied pedestal recalls the unit reliably:

func station_unit_on_tower(slot_index: int) -> void:
	if GameConfig.mode != GameConfig.MODE_TOWER:
		return
	if slot_index < 0 or slot_index >= slot_units.size():
		return
	var unit := slot_units[slot_index] as BaseUnit
	if unit == null or not is_instance_valid(unit) or unit.is_dead:
		return
	var tower := get_tree().get_first_node_in_group("tower")
	if tower == null or not is_instance_valid(tower):
		return
	# Only one troop can stay on the tower: unstation any previous one.
	for i in range(slot_units.size()):
		if i == slot_index:
			continue
		var other := slot_units[i] as BaseUnit
		if other != null and is_instance_valid(other) and other.get("stationed_on_tower") == true:
			unstation_unit_from_tower(i)
	var perch_pos: Vector2 = tower.get_perch_position() if tower.has_method("get_perch_position") else (tower.global_position + Vector2(0.0, -64.0))
	unit.set_tower_stationed(true, perch_pos)

func unstation_unit_from_tower(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= slot_units.size():
		return
	var unit := slot_units[slot_index] as BaseUnit
	if unit == null or not is_instance_valid(unit):
		return
	unit.set_tower_stationed(false)
	var home := _get_slot_home_position(slot_index)
	if unit.has_method("snap_to_pedestal"):
		unit.snap_to_pedestal(home)
	else:
		unit.global_position = home

func _refresh_board_state() -> void:
	board_changed.emit()

func _clear_slot(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= slot_units.size():
		return
	if slot_units[slot_index] != null and is_instance_valid(slot_units[slot_index]) and not slot_units[slot_index].get("is_training_unit"):
		_kill_glide_tween(slot_units[slot_index])
		slot_units[slot_index].queue_free()
	slot_units[slot_index] = null
	slot_cards[slot_index] = null

func _on_unit_node_died(unit: Node2D) -> void:
	var idx: int = slot_units.find(unit)
	if idx == -1 and unit != null and is_instance_valid(unit) and "slot_index" in unit:
		idx = int(unit.slot_index)
	if idx != -1:
		_on_unit_died(idx)

func _on_unit_died(slot_index: int) -> void:
	if training_mode:
		var any_alive := false
		for u in slot_units:
			if u != null and is_instance_valid(u) and not u.is_dead:
				any_alive = true
				break
		if not any_alive:
			var dead_unit := slot_units[slot_index] as BaseUnit
			if dead_unit and dead_unit.ai_controller:
				dead_unit.ai_controller.reward -= 2.0
			reset_training_episode()
		return

	slot_units[slot_index] = null
	slot_cards[slot_index] = null
	unit_deselected.emit()
	_refresh_board_state()

func _play_summon_tween(unit: Node2D) -> void:
	# Keep the tier-based size from setup_from_card; only squash and pop around it.
	var target_scale: Vector2 = unit.scale
	unit.scale = Vector2(target_scale.x * 0.2, target_scale.y * 1.6)
	var tween := create_tween()
	tween.tween_property(unit, "scale", target_scale, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
