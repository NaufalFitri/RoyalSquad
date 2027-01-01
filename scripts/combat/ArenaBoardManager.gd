class_name ArenaBoardManager
extends Node

signal hand_evaluated(hand_result: Dictionary)
signal merge_executed(hand_name: String)
signal royal_fusion_completed(hand_name: String, result_card: CardData)
signal board_reordered(slot_a: int, slot_b: int)
signal board_changed

# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0
const ARENA_TABLE_Y_LIMIT: float = 388.0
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
signal unit_recall_requested(slot_index: int)
signal unit_drag_started(slot_index: int)
signal unit_drag_moved(slot_index: int, screen_pos: Vector2, in_deploy_zone: bool)
signal unit_drag_ended(slot_index: int, screen_pos: Vector2)
signal unit_tactical_clicked(slot_index: int)
signal arena_point_clicked(world_pos: Vector2)
signal tactical_selection_changed(selected_slots: Array[int])
signal tactical_scroll_requested(selected_slots: Array[int])
signal tactical_scroll_closed
signal wave_leaderboard_changed
signal active_gate_changed(gate_index: int, gate_info: Dictionary)
signal unit_phoenix_reborn(card: CardData, world_pos: Vector2)
signal silverwing_rebate_triggered(gold_amount: int, doubled: bool)
signal warhorn_buff_triggered(bonus_atk: float)
signal fusion_chalice_refund(gold_amount: int)
signal relic_triggered(relic_id: String, label: String, tint: Color)

const MOBILE_HOLD_MARQUEE_SEC: float = 0.18
const UNIT_HOLD_INSPECT_SEC: float = 0.45

var active_gate_index: int = 0
var tactical_pick_mode: String = "" # "", "order"
var tactical_brush: String = "select" # "select", "attack", "defense", "order"
var select_mode_active: bool = false
var selected_tactical_slots: Array[int] = []
var _marquee_active: bool = false
var _marquee_moved: bool = false
var _marquee_touch_mode: bool = false
var _marquee_press_msec: int = 0
var _marquee_hold_ready: bool = false
var _marquee_start_world: Vector2 = Vector2.ZERO
var _marquee_end_world: Vector2 = Vector2.ZERO
var _pressed_slot: int = -1
var _pressed_origin_screen: Vector2 = Vector2.ZERO
var _unit_hold_slot: int = -1
var _unit_hold_press_msec: int = 0
var _unit_hold_origin_screen: Vector2 = Vector2.ZERO
var _unit_hold_touch_mode: bool = false
var _order_tap_pending: bool = false
var _order_tap_origin_screen: Vector2 = Vector2.ZERO
var _dragging_group_slots: Array[int] = []
var _dragging_group_offsets: Dictionary = {}
var last_drag_was_group: bool = false
var _select_overlay: Node2D = null
const DRL_POLICY_VARIANTS := ["200k", "400k", "600k", "800k"]

var active_run_buffs: Dictionary = {
	"hp_mult": 1.0,
	"atk_mult": 1.0,
	"atk_speed_mult": 1.0,
	"move_speed_mult": 1.0,
	"lifesteal_bonus": 0.0,
	"stamina_bonus": 0.0,
	"stamina_regen_mult": 1.0,
	"extra_unit_cap": 0,
	"draw_discount": 0.0,
	"skill_dmg_mult": 1.0,
	"damage_reduction": 0.0,
	"thorn_reflect": 0.0,
	"skill_cd_mult": 1.0,
	"skill_stam_mult": 1.0,
	"execute_bonus": 0.0,
	"full_respawn": false,
	"free_draws": 0,
	"evo_power_mult": 1.0,
	"base_tier_atk_mult": 1.0,
	"castle_bonus_hp": 0.0,
	"drl_relic_level": 0,
	"drl_policy_variant": "200k",
	"chosen_buffs": [],
}

var active_relic_ids: Array[String] = []
var phoenix_ash_used_this_wave: bool = false
var warhorn_triggered_this_wave: bool = false
var whistle_triggered_this_wave: bool = false
var wave_summon_count: int = 0
var suppress_relic_summon_triggers: bool = false
var _warhorn_last_fx_msec: int = -10000

var _dragging_slot: int = -1
var _drag_origin_screen: Vector2 = Vector2.ZERO
var _is_unit_dragging: bool = false
var _drag_overlay: Node2D = null
var _glide_tweens: Dictionary = {}
var _wave_leaderboard_by_slot: Dictionary = {}
var has_wave_combat_data: bool = false
var _fallen_slots: Dictionary = {}
var _fallen_corpses: Array[Node2D] = []

class DeployZoneOverlay extends Node2D:
	var zone_active: bool = false
	var cursor_world: Vector2 = Vector2.ZERO
	var cursor_valid: bool = false
	var show_cursor: bool = false
	var unit_positions: Array[Vector2] = []
	var active_pos_idx: int = -1
	var swap_pos_idx: int = -1
	var gate_arcs: Array[PackedVector2Array] = []
	var active_gate_idx: int = 0

	func update_zone(active: bool, world_pt: Vector2, valid: bool, show_pt: bool, positions: Array[Vector2], active_p: int, swap_p: int = -1, p_gate_arcs: Array[PackedVector2Array] = [], p_active_gate: int = 0) -> void:
		zone_active = active
		cursor_world = world_pt
		cursor_valid = valid
		show_cursor = show_pt
		unit_positions = positions
		active_pos_idx = active_p
		swap_pos_idx = swap_p
		gate_arcs = p_gate_arcs
		active_gate_idx = p_active_gate
		visible = zone_active
		queue_redraw()

	func _draw() -> void:
		if not zone_active:
			return
		if not gate_arcs.is_empty():
			for gi in range(gate_arcs.size()):
				var poly := gate_arcs[gi]
				if poly.size() < 3:
					continue
				var is_cur := (gi == active_gate_idx)
				draw_colored_polygon(poly, Color(0.25, 0.80, 0.96, 0.12 if is_cur else 0.05))
				var outline := poly.duplicate()
				outline.append(poly[0])
				draw_polyline(outline, Color(0.45, 0.92, 1.0, 0.84 if is_cur else 0.42), 2.3 if is_cur else 1.4)
		else:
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

class SelectBoxOverlay extends Node2D:
	var box_rect: Rect2 = Rect2()
	var box_active: bool = false
	var cursor_world: Vector2 = Vector2.ZERO
	var hover_active: bool = false
	var hold_active: bool = false
	var hold_world: Vector2 = Vector2.ZERO
	var hold_progress: float = 0.0
	var brush_mode: String = "select"

	func get_brush_color(mode: String) -> Color:
		match mode:
			"attack":
				return Color(1.0, 0.28, 0.26, 1.0)
			"defense":
				return Color(0.32, 0.72, 1.0, 1.0)
			"order":
				return Color(0.25, 0.98, 0.94, 1.0)
		return Color(0.28, 0.94, 0.58, 1.0)

	func update_box(active: bool, r: Rect2) -> void:
		box_active = active
		box_rect = r
		visible = box_active or hover_active or hold_active
		queue_redraw()

	func update_cursor(active: bool, world_pt: Vector2, mode: String) -> void:
		hover_active = active
		cursor_world = world_pt
		brush_mode = mode
		visible = box_active or hover_active or hold_active
		queue_redraw()

	func update_hold_ring(active: bool, world_pt: Vector2 = Vector2.ZERO, progress: float = 0.0) -> void:
		hold_active = active
		hold_world = world_pt
		hold_progress = clampf(progress, 0.0, 1.0)
		visible = box_active or hover_active or hold_active
		queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		var base_col := get_brush_color(brush_mode)
		if hover_active:
			var ring_col := Color(base_col.r, base_col.g, base_col.b, 0.88)
			var fill_col := Color(base_col.r, base_col.g, base_col.b, 0.14)
			var pts := PackedVector2Array()
			for step in range(25):
				var ang := float(step) / 24.0 * TAU
				pts.append(cursor_world + Vector2(cos(ang) * 16.0, sin(ang) * 8.0))
			draw_colored_polygon(pts.slice(0, 24), fill_col)
			draw_polyline(pts, ring_col, 1.8)
			draw_circle(cursor_world, 2.2, ring_col)
		if hold_active:
			var ready_col := Color(0.35, 1.0, 0.62, 0.95) if hold_progress >= 1.0 else Color(0.95, 0.90, 0.55, 0.85)
			var start_a := -PI * 0.5
			var end_a := start_a + TAU * hold_progress
			draw_arc(hold_world, 15.0, 0.0, TAU, 24, Color(0.1, 0.12, 0.16, 0.45), 2.5)
			draw_arc(hold_world, 15.0, start_a, end_a, 24, ready_col, 2.6)
		if box_active and box_rect.size.x >= 2.0 and box_rect.size.y >= 2.0:
			draw_rect(box_rect, Color(base_col.r, base_col.g, base_col.b, 0.18), true)
			draw_rect(box_rect, Color(base_col.r, base_col.g, base_col.b, 0.95), false, 1.8)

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

	_select_overlay = SelectBoxOverlay.new()
	_select_overlay.z_index = 95
	_select_overlay.visible = false
	pedestals_container.add_child(_select_overlay)

	if wave_spawner:
		wave_spawner.combat_phase_started.connect(func(_w):
			set_pedestals_sunken(true)
			for c in slot_cards:
				if c != null:
					c.spawn_hp_ratio = 1.0
		)
		wave_spawner.wave_cleared.connect(func(_w): clear_all_orders())
		wave_spawner.prep_phase_started.connect(func(_w):
			_awakening_fused_this_prep = false
			clear_all_orders()
			set_pedestals_sunken(false)
			reset_squad_stamina() # Or reset_squad_stamina()
			if not training_mode:
				reset_units_to_pedestals()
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
		if mb.position.y < _get_table_y_limit():
			var hud_node := get_tree().get_first_node_in_group("combat_hud")
			if hud_node != null and hud_node.has_method("try_tap_deploy_at_world") and bool(hud_node.call("try_tap_deploy_at_world", click_world)):
				get_viewport().set_input_as_handled()
				return
		if tactical_pick_mode == "order" and not selected_tactical_slots.is_empty() and mb.position.y < _get_table_y_limit():
			_order_tap_pending = true
			_order_tap_origin_screen = mb.position
			get_viewport().set_input_as_handled()
			return
		var occupied: Array[int] = []
		for i in range(slot_cards.size()):
			if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
				occupied.append(i)
		var clicked_slot: int = _find_best_slot_at(click_world, occupied, 36.0)
		if clicked_slot != -1 and mb.position.y < _get_table_y_limit():
			_pressed_slot = clicked_slot
			_pressed_origin_screen = mb.position
			_unit_hold_slot = clicked_slot
			_unit_hold_press_msec = Time.get_ticks_msec()
			_unit_hold_origin_screen = mb.position
			_unit_hold_touch_mode = (mb.device == InputEvent.DEVICE_ID_EMULATION) or DisplayServer.is_touchscreen_available()
			if mb.double_click:
				_pressed_slot = -1
				_unit_hold_slot = -1
				_dragging_slot = -1
				_is_unit_dragging = false
				if _select_overlay != null:
					_select_overlay.call("update_hold_ring", false)
				clear_tactical_selection()
				tactical_scroll_closed.emit()
				unit_selected.emit(clicked_slot)
				get_viewport().set_input_as_handled()
				return
			# Allow dragging units only during Prep Phase (when wave is inactive).
			if wave_spawner == null or not wave_spawner.is_wave_active:
				_dragging_slot = clicked_slot
				_drag_origin_screen = mb.position
				_is_unit_dragging = false
				if selected_tactical_slots.has(clicked_slot) and selected_tactical_slots.size() > 1:
					_dragging_group_slots = selected_tactical_slots.duplicate()
				else:
					_dragging_group_slots = [clicked_slot]
				_dragging_group_offsets.clear()
				var anchor_u := slot_units[clicked_slot]
				var anchor_pos := anchor_u.global_position if anchor_u != null and is_instance_valid(anchor_u) else _get_slot_home_position(clicked_slot)
				for gs in _dragging_group_slots:
					var gu := slot_units[gs] if gs >= 0 and gs < slot_units.size() else null
					var gp := gu.global_position if gu != null and is_instance_valid(gu) else _get_slot_home_position(gs)
					_dragging_group_offsets[gs] = gp - anchor_pos
			get_viewport().set_input_as_handled()
			return
		if mb.position.y < _get_table_y_limit():
			_marquee_active = true
			_marquee_moved = false
			_marquee_touch_mode = (mb.device == InputEvent.DEVICE_ID_EMULATION) or DisplayServer.is_touchscreen_available()
			_marquee_press_msec = Time.get_ticks_msec()
			_marquee_hold_ready = not _marquee_touch_mode
			_marquee_start_world = click_world
			_marquee_end_world = click_world
			if _select_overlay != null and _marquee_touch_mode:
				_select_overlay.call("update_hold_ring", true, click_world, 0.05)
			if not _marquee_touch_mode:
				get_viewport().set_input_as_handled()
			return
		tactical_pick_mode = ""
		tactical_brush = "select"
		clear_tactical_selection()
		tactical_scroll_closed.emit()
		unit_deselected.emit()


func _input(event: InputEvent) -> void:
	if not training_mode and get_tree().get_first_node_in_group("modal_open") != null:
		if _select_overlay != null and _select_overlay.get("hover_active") == true:
			_select_overlay.call("update_cursor", false, Vector2.ZERO, tactical_brush)
		if _marquee_active:
			_marquee_active = false
			_marquee_moved = false
			if _select_overlay != null:
				_select_overlay.call("update_box", false, Rect2())
		_cancel_unit_hold()
		return
	if not training_mode and event is InputEventMouseButton:
		var rmb := event as InputEventMouseButton
		if rmb.pressed and rmb.button_index == MOUSE_BUTTON_RIGHT and get_tree().get_first_node_in_group("modal_open") == null:
			if get_viewport().gui_get_hovered_control() == null and (wave_spawner == null or not wave_spawner.is_wave_active):
				var rclick_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * rmb.position
				var occupied_r: Array[int] = []
				for i in range(slot_cards.size()):
					if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
						occupied_r.append(i)
				var hit_r := _find_best_slot_at(rclick_world, occupied_r, 36.0)
				if hit_r != -1:
					unit_recall_requested.emit(hit_r)
					get_viewport().set_input_as_handled()
					return

	if tactical_pick_mode == "order" and event is InputEventMouseMotion:
		var m_hover := event as InputEventMouseMotion
		if m_hover.position.y < _get_table_y_limit() and get_tree().get_first_node_in_group("modal_open") == null:
			var hover_w: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * m_hover.position
			if _select_overlay != null:
				_select_overlay.call("update_cursor", true, hover_w, "order")
		elif _select_overlay != null:
			_select_overlay.call("update_cursor", false, Vector2.ZERO, tactical_brush)
	elif _select_overlay != null and _select_overlay.get("hover_active") == true:
		_select_overlay.call("update_cursor", false, Vector2.ZERO, tactical_brush)

	if _marquee_active:
		if event is InputEventScreenDrag and _marquee_touch_mode and not _marquee_hold_ready:
			var sd_m := event as InputEventScreenDrag
			var world_sd: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * sd_m.position
			if _marquee_start_world.distance_to(world_sd) > 8.0:
				_marquee_active = false
				_marquee_moved = false
				if _select_overlay != null:
					_select_overlay.call("update_hold_ring", false)
			return
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			var world_p: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mm.position
			_marquee_end_world = world_p
			if _marquee_touch_mode and not _marquee_hold_ready:
				var elapsed := float(Time.get_ticks_msec() - _marquee_press_msec) / 1000.0
				if elapsed >= MOBILE_HOLD_MARQUEE_SEC:
					_marquee_hold_ready = true
				elif _marquee_start_world.distance_to(_marquee_end_world) > 8.0:
					_marquee_active = false
					_marquee_moved = false
					if _select_overlay != null:
						_select_overlay.call("update_hold_ring", false)
					return
			if _marquee_hold_ready and _marquee_start_world.distance_to(_marquee_end_world) > 6.0:
				_marquee_moved = true
				if _select_overlay != null:
					_select_overlay.call("update_hold_ring", false)
			if _select_overlay != null:
				var min_p := Vector2(minf(_marquee_start_world.x, _marquee_end_world.x), minf(_marquee_start_world.y, _marquee_end_world.y))
				var max_p := Vector2(maxf(_marquee_start_world.x, _marquee_end_world.x), maxf(_marquee_start_world.y, _marquee_end_world.y))
				_select_overlay.call("update_box", _marquee_moved, Rect2(min_p, max_p - min_p))
			return
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
				var was_box := _marquee_moved and _marquee_hold_ready
				var release_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb.position
				_marquee_end_world = release_world
				_marquee_active = false
				_marquee_moved = false
				_marquee_hold_ready = false
				if _select_overlay != null:
					_select_overlay.call("update_box", false, Rect2())
					_select_overlay.call("update_hold_ring", false)
				if was_box:
					var min_p := Vector2(minf(_marquee_start_world.x, _marquee_end_world.x), minf(_marquee_start_world.y, _marquee_end_world.y))
					var max_p := Vector2(maxf(_marquee_start_world.x, _marquee_end_world.x), maxf(_marquee_start_world.y, _marquee_end_world.y))
					var drag_rect := Rect2(min_p, max_p - min_p)
					select_units_in_rect(drag_rect)
					if not selected_tactical_slots.is_empty():
						tactical_scroll_requested.emit(selected_tactical_slots.duplicate())
					else:
						tactical_scroll_closed.emit()
				else:
					tactical_pick_mode = ""
					tactical_brush = "select"
					clear_tactical_selection()
					tactical_scroll_closed.emit()
					unit_deselected.emit()
				get_viewport().set_input_as_handled()
				return

	if _order_tap_pending:
		if tactical_pick_mode != "order" or selected_tactical_slots.is_empty():
			_order_tap_pending = false
		elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and (event as InputEventScreenTouch).index >= 1:
			_order_tap_pending = false
		elif event is InputEventScreenDrag and (event as InputEventScreenDrag).position.distance_to(_order_tap_origin_screen) > 8.0:
			_order_tap_pending = false
		elif event is InputEventMouseMotion and (event as InputEventMouseMotion).position.distance_to(_order_tap_origin_screen) > 8.0:
			_order_tap_pending = false
		elif event is InputEventMouseButton:
			var mb_ord := event as InputEventMouseButton
			if mb_ord.button_index == MOUSE_BUTTON_LEFT and not mb_ord.pressed:
				var should_emit := _order_tap_pending and mb_ord.position.distance_to(_order_tap_origin_screen) <= 8.0 and mb_ord.position.y < _get_table_y_limit()
				_order_tap_pending = false
				if should_emit:
					var release_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb_ord.position
					arena_point_clicked.emit(release_world)
				get_viewport().set_input_as_handled()
				return

	if _unit_hold_slot != -1 and event is InputEventMouseMotion:
		var mm_hold := event as InputEventMouseMotion
		if mm_hold.position.distance_to(_unit_hold_origin_screen) > 8.0:
			_cancel_unit_hold()

	# Handle single-click release during Combat Phase (when dragging is disabled).
	if _dragging_slot == -1 and _pressed_slot != -1:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
				var clicked := _pressed_slot
				var origin := _pressed_origin_screen
				_pressed_slot = -1
				_cancel_unit_hold()
				if mb.position.distance_to(origin) <= 6.0 and clicked >= 0 and clicked < slot_units.size() and slot_units[clicked] != null and is_instance_valid(slot_units[clicked]):
					var u_clicked := slot_units[clicked] as Node2D
					var cam := get_viewport().get_camera_2d()
					if wave_spawner != null and wave_spawner.is_wave_active and cam != null and cam.has_method("toggle_follow_unit"):
						var now_locked := bool(cam.call("toggle_follow_unit", u_clicked))
						GameConfig.haptic(14 if now_locked else 12)
						if now_locked:
							_select_single_tactical_slot(clicked)
							FloatingText.spawn(get_tree().current_scene, u_clicked.global_position + Vector2(0.0, -38.0), "CAM LOCKED", Color(0.55, 0.95, 1.0), true)
						else:
							clear_tactical_selection()
							tactical_scroll_closed.emit()
							FloatingText.spawn(get_tree().current_scene, u_clicked.global_position + Vector2(0.0, -38.0), "CAM UNLOCKED", Color(0.95, 0.85, 0.55), true)
					else:
						_select_single_tactical_slot(clicked)
					get_viewport().set_input_as_handled()
					return

	if _dragging_slot == -1:
		return

	var unit := slot_units[_dragging_slot]
	if unit == null or not is_instance_valid(unit):
		_dragging_slot = -1
		_pressed_slot = -1
		_is_unit_dragging = false
		_dragging_group_slots.clear()
		_dragging_group_offsets.clear()
		set_deploy_preview(false)
		return

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not _is_unit_dragging and mm.position.distance_to(_drag_origin_screen) > 6.0:
			_is_unit_dragging = true
			_pressed_slot = -1
			_cancel_unit_hold()
			for gs in _dragging_group_slots:
				var gu := slot_units[gs] if gs >= 0 and gs < slot_units.size() else null
				if gu != null and is_instance_valid(gu):
					if gu is BaseUnit and gu.stationed_on_tower:
						gu.set_tower_stationed(false)
					_kill_glide_tween(gu)
					gu.z_index = 40
			unit_drag_started.emit(_dragging_slot)
		if _is_unit_dragging:
			var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mm.position
			var is_group := _dragging_group_slots.size() > 1
			var over_table := mm.position.y >= _get_table_y_limit()
			var over_tower := GameConfig.mode == GameConfig.MODE_TOWER and Rect2(416.0, 128.0, 128.0, 165.0).has_point(world_pos)
			var single_in_zone := is_in_deploy_zone(world_pos) or over_tower
			var in_zone := ((not over_table) or over_tower) if is_group else single_in_zone
			for gs in _dragging_group_slots:
				var gu := slot_units[gs] if gs >= 0 and gs < slot_units.size() else null
				if gu == null or not is_instance_valid(gu):
					continue
				var off: Vector2 = _dragging_group_offsets.get(gs, Vector2.ZERO)
				gu.global_position = world_pos + off
				gu.visible = (not over_table and not over_tower) if is_group else single_in_zone
			set_deploy_preview(true, world_pos, in_zone, not over_table and not over_tower, _dragging_slot)
			unit_drag_moved.emit(_dragging_slot, mm.position, in_zone)

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			var released_slot := _dragging_slot
			var was_dragging := _is_unit_dragging
			var moved_group := _dragging_group_slots.duplicate()
			_dragging_slot = -1
			_pressed_slot = -1
			_cancel_unit_hold()
			_is_unit_dragging = false
			_dragging_group_slots.clear()
			_dragging_group_offsets.clear()
			set_deploy_preview(false)
			for gs in moved_group:
				var gu := slot_units[gs] if gs >= 0 and gs < slot_units.size() else null
				if gu != null and is_instance_valid(gu):
					gu.visible = true
					gu.z_index = 20 if (gu is BaseUnit and gu.stationed_on_tower) else 0

			if was_dragging:
				var is_group_move := moved_group.size() > 1
				last_drag_was_group = is_group_move
				var drop_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb.position
				if mb.position.y < _get_table_y_limit() and (is_group_move or is_in_deploy_zone(drop_world)):
					relocate_slots_to_world_pos(moved_group, drop_world, released_slot)
				else:
					for gs in moved_group:
						var gu := slot_units[gs] if gs >= 0 and gs < slot_units.size() else null
						if gu != null and is_instance_valid(gu):
							gu.global_position = _get_slot_home_position(gs)
				unit_drag_ended.emit(released_slot, mb.position)
				get_viewport().set_input_as_handled()
			elif mb.position.distance_to(_drag_origin_screen) <= 6.0:
				_select_single_tactical_slot(released_slot)
				get_viewport().set_input_as_handled()

func cancel_active_touch_interactions() -> void:
	_cancel_unit_hold()
	_order_tap_pending = false
	_pressed_slot = -1
	_dragging_slot = -1
	_is_unit_dragging = false
	_dragging_group_slots.clear()
	_dragging_group_offsets.clear()
	_marquee_active = false
	_marquee_moved = false
	_marquee_hold_ready = false
	if _select_overlay != null:
		_select_overlay.call("update_box", false, Rect2())
		_select_overlay.call("update_hold_ring", false)
	set_deploy_preview(false)


func _cancel_unit_hold() -> void:
	if _unit_hold_slot != -1:
		_unit_hold_slot = -1
		if _select_overlay != null:
			_select_overlay.call("update_hold_ring", false)


func _process(delta: float) -> void:
	if _unit_hold_slot != -1:
		if _unit_hold_slot < 0 or _unit_hold_slot >= slot_units.size() or slot_units[_unit_hold_slot] == null or not is_instance_valid(slot_units[_unit_hold_slot]):
			_cancel_unit_hold()
		elif not _is_unit_dragging and get_tree().get_first_node_in_group("modal_open") == null:
			var hold_sec := float(Time.get_ticks_msec() - _unit_hold_press_msec) / 1000.0
			var u_hold := slot_units[_unit_hold_slot]
			if hold_sec >= UNIT_HOLD_INSPECT_SEC:
				var held_slot := _unit_hold_slot
				_cancel_unit_hold()
				_pressed_slot = -1
				_dragging_slot = -1
				_is_unit_dragging = false
				_dragging_group_slots.clear()
				_dragging_group_offsets.clear()
				clear_tactical_selection()
				tactical_scroll_closed.emit()
				unit_selected.emit(held_slot)
			elif hold_sec >= 0.12 and _select_overlay != null:
				var prog := clampf((hold_sec - 0.12) / (UNIT_HOLD_INSPECT_SEC - 0.12), 0.0, 1.0)
				_select_overlay.call("update_hold_ring", true, u_hold.global_position + Vector2(0.0, -16.0), prog)

	if _marquee_active and _marquee_touch_mode and not _marquee_hold_ready:
		var elapsed := float(Time.get_ticks_msec() - _marquee_press_msec) / 1000.0
		var prog := clampf(elapsed / MOBILE_HOLD_MARQUEE_SEC, 0.0, 1.0)
		if elapsed >= MOBILE_HOLD_MARQUEE_SEC:
			_marquee_hold_ready = true
			if _select_overlay != null:
				_select_overlay.call("update_hold_ring", true, _marquee_start_world, 1.0)
		elif _select_overlay != null:
			_select_overlay.call("update_hold_ring", true, _marquee_start_world, prog)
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
			c.combat_stance = int(BaseUnit.CombatStance.DEFENSE if (i >= 2 and randf() < 0.5) else BaseUnit.CombatStance.ATTACK)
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
				if u is BaseUnit:
					var bu := u as BaseUnit
					bu.set_combat_stance(BaseUnit.CombatStance.DEFENSE if randf() < 0.4 else BaseUnit.CombatStance.ATTACK)
					if randf() < 0.45:
						bu.set_order_target(Vector2(randf_range(340.0, 620.0), randf_range(170.0, 325.0)))
					else:
						bu.clear_order_target()

func get_max_deployed_units() -> int:
	var whistle_extra := 3 if has_active_relic("silverwing_legion_whistle") else 0
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map()) and map_node.has_method("get_total_branch_count"):
		var total_branches := maxi(2, int(map_node.get_total_branch_count()))
		return total_branches * 2 + int(active_run_buffs.get("extra_unit_cap", 0)) + whistle_extra
	var paths := 2
	if map_node != null and map_node.has_method("get_path_count"):
		paths = maxi(1, int(map_node.get_path_count()))
	elif map_node and map_node.has_method("get_enemy_spawn_points"):
		paths = maxi(1, map_node.get_enemy_spawn_points().size())
	return paths * 3 + int(active_run_buffs.get("extra_unit_cap", 0)) + whistle_extra


func _get_castle_gates() -> Array[Dictionary]:
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map()) and map_node.has_method("get_gate_configs"):
		return map_node.get_gate_configs()
	return []


func get_active_gate_config() -> Dictionary:
	var gates := _get_castle_gates()
	if gates.is_empty():
		return {}
	active_gate_index = clampi(active_gate_index, 0, gates.size() - 1)
	return gates[active_gate_index]


func select_gate(idx: int) -> Dictionary:
	var gates := _get_castle_gates()
	if gates.is_empty():
		return {}
	active_gate_index = clampi(idx, 0, gates.size() - 1)
	var info := gates[active_gate_index]
	active_gate_changed.emit(active_gate_index, info)
	return info


func next_gate() -> Dictionary:
	var gates := _get_castle_gates()
	if gates.is_empty():
		return {}
	return select_gate((active_gate_index + 1) % gates.size())


func prev_gate() -> Dictionary:
	var gates := _get_castle_gates()
	if gates.is_empty():
		return {}
	return select_gate((active_gate_index - 1 + gates.size()) % gates.size())


func get_gate_for_world_pos(world_pos: Vector2) -> Dictionary:
	var gates := _get_castle_gates()
	if gates.is_empty():
		return {}
	for g in gates:
		if ArenaMapGenerator.is_point_in_arc(world_pos, g, 24.0, 6.0):
			return g
	var best: Dictionary = gates[0]
	var best_d := INF
	for g in gates:
		var pc: Vector2 = g.get("plaza_center", Vector2.ZERO)
		var d := world_pos.distance_to(pc)
		if d < best_d:
			best_d = d
			best = g
	return best


func _assign_unit_to_gate_for_pos(unit: Node2D, world_pos: Vector2) -> void:
	if unit == null or not is_instance_valid(unit) or not unit.has_method("set_assigned_gate"):
		return
	var gates := _get_castle_gates()
	if gates.is_empty():
		return
	var g := get_gate_for_world_pos(world_pos)
	if g.is_empty():
		return
	unit.set_assigned_gate(str(g.get("id", "")), g.get("sector_min", Vector2(30.0, 75.0)), g.get("sector_max", Vector2(930.0, 465.0)))


func clamp_to_arena_bounds(world_pos: Vector2) -> Vector2:
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map()) and map_node.has_method("get_world_bounds"):
		var b: Rect2 = map_node.get_world_bounds()
		return Vector2(clampf(world_pos.x, b.position.x + 24.0, b.end.x - 24.0), clampf(world_pos.y, b.position.y + 24.0, b.end.y - 24.0))
	return Vector2(clampf(world_pos.x, 30.0, 930.0), clampf(world_pos.y, 75.0, 465.0))


func _get_table_y_limit() -> float:
	if is_inside_tree():
		var vp := get_viewport()
		if vp != null:
			return ARENA_TABLE_Y_LIMIT + maxf(0.0, vp.get_visible_rect().size.y - 540.0)
	return ARENA_TABLE_Y_LIMIT


func set_select_mode(enabled: bool) -> void:
	select_mode_active = enabled
	_marquee_active = false
	_marquee_moved = false
	if enabled:
		var mouse_screen := get_viewport().get_mouse_position()
		if _select_overlay != null:
			var hover_w: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mouse_screen
			_select_overlay.call("update_cursor", mouse_screen.y < _get_table_y_limit(), hover_w, tactical_brush)
	else:
		tactical_pick_mode = ""
		tactical_brush = "select"
		if _select_overlay != null:
			_select_overlay.call("update_box", false, Rect2())
			_select_overlay.call("update_cursor", false, Vector2.ZERO, "select")
		clear_tactical_selection()


func set_tactical_brush(brush: String) -> void:
	tactical_brush = brush if brush in ["select", "attack", "defense", "order"] else "select"
	tactical_pick_mode = "order" if tactical_brush == "order" else ""
	_order_tap_pending = false
	if _select_overlay != null:
		var mouse_screen := get_viewport().get_mouse_position()
		var hover_w: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mouse_screen
		_select_overlay.call("update_cursor", select_mode_active and mouse_screen.y < _get_table_y_limit(), hover_w, tactical_brush)
	board_changed.emit()


func _select_single_tactical_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= slot_units.size() or slot_units[slot_idx] == null or not is_instance_valid(slot_units[slot_idx]):
		return
	var u := slot_units[slot_idx] as BaseUnit
	if u == null or u.is_dead:
		return
	tactical_pick_mode = ""
	tactical_brush = "select"
	selected_tactical_slots = [slot_idx]
	_sync_tactical_selection_visuals()
	unit_tactical_clicked.emit(slot_idx)
	tactical_scroll_requested.emit(selected_tactical_slots.duplicate())


func _find_non_overlapping_arc_pos(desired_pos: Vector2, gate_cfg: Dictionary, occupied_pts: Array[Vector2], min_sep: float = 28.0) -> Vector2:
	var candidates: Array[Vector2] = []
	var clamped_first := ArenaMapGenerator.clamp_point_to_arc(desired_pos, gate_cfg, 10.0, 2.5) if not gate_cfg.is_empty() else clamp_to_deploy_zone(desired_pos)
	candidates.append(clamped_first)

	if not gate_cfg.is_empty():
		var c: Vector2 = gate_cfg.get("arc_center", DEPLOY_CENTER)
		var r_in: float = float(gate_cfg.get("arc_inner_r", 112.0)) + 14.0
		var r_out: float = float(gate_cfg.get("arc_outer_r", 252.0)) - 14.0
		var a0: float = float(gate_cfg.get("arc_start_deg", 122.0)) + 5.0
		var a1: float = float(gate_cfg.get("arc_end_deg", 196.0)) - 5.0
		var iso_y: float = float(gate_cfg.get("arc_iso_y", 0.58))
		var radial_steps := 4
		var angular_steps := 9
		for ri in range(radial_steps):
			var r_t := float(ri) / float(maxi(1, radial_steps - 1))
			var ring_r := lerpf(r_in, r_out, r_t)
			for ai in range(angular_steps):
				var a_t := float(ai) / float(maxi(1, angular_steps - 1))
				var ang_deg := lerpf(a0, a1, a_t)
				var rad := deg_to_rad(ang_deg)
				var pt := c + Vector2(cos(rad) * ring_r, sin(rad) * ring_r * iso_y)
				candidates.append(ArenaMapGenerator.clamp_point_to_arc(pt, gate_cfg, 10.0, 2.5))
		candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return a.distance_squared_to(clamped_first) < b.distance_squared_to(clamped_first)
		)
	else:
		for ring in [0.0, 28.0, 52.0, 76.0]:
			for step in range(8):
				var ang := float(step) / 8.0 * TAU
				candidates.append(clamp_to_deploy_zone(clamped_first + Vector2(cos(ang) * ring, sin(ang) * ring * 0.58)))

	var map_node := get_tree().get_first_node_in_group("arena_map")
	var castle := get_tree().get_first_node_in_group("royal_castle")
	var best_pt := clamped_first
	var best_min_clearance := -1.0
	for cand in candidates:
		var p := cand
		if map_node != null and map_node.has_method("push_outside_moat"):
			p = map_node.push_outside_moat(p, 10.0)
		if castle != null and is_instance_valid(castle) and castle.has_method("push_outside_castle"):
			p = castle.push_outside_castle(p, 12.0)
		var clearance := INF
		for op in occupied_pts:
			clearance = minf(clearance, p.distance_to(op))
		if clearance >= min_sep:
			return p
		if clearance > best_min_clearance:
			best_min_clearance = clearance
			best_pt = p
	return best_pt


func relocate_slots_to_world_pos(slots: Array[int], target_world: Vector2, anchor_slot: int = -1) -> void:
	if slots.is_empty():
		return
	var target_gate := get_gate_for_world_pos(target_world)
	var occupied: Array[Vector2] = []
	for i in range(slot_units.size()):
		if slots.has(i):
			continue
		if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
			occupied.append(_get_slot_home_position(i))

	var ordered_slots := slots.duplicate()
	if anchor_slot != -1 and ordered_slots.has(anchor_slot):
		ordered_slots.erase(anchor_slot)
		ordered_slots.push_front(anchor_slot)

	var anchor_old_home := _get_slot_home_position(ordered_slots[0])
	for s in ordered_slots:
		if s < 0 or s >= slot_units.size() or slot_cards[s] == null:
			continue
		var u := slot_units[s]
		if u == null or not is_instance_valid(u):
			continue
		var rel_off := _get_slot_home_position(s) - anchor_old_home
		if rel_off.length() > 140.0:
			rel_off = rel_off.normalized() * 72.0
		var desired := target_world + rel_off
		var final_pos := _find_non_overlapping_arc_pos(desired, target_gate, occupied, 28.0)
		occupied.append(final_pos)
		_set_slot_home_position(s, final_pos)
		_glide_unit_to_pedestal(u, final_pos)
	board_changed.emit()


func relocate_selected_to_active_gate() -> int:
	if selected_tactical_slots.is_empty():
		return 0
	var ag := get_active_gate_config()
	if ag.is_empty():
		return 0
	var c: Vector2 = ag.get("arc_center", DEPLOY_CENTER)
	var r_in: float = float(ag.get("arc_inner_r", 112.0))
	var r_out: float = float(ag.get("arc_outer_r", 252.0))
	var a0: float = float(ag.get("arc_start_deg", 122.0))
	var a1: float = float(ag.get("arc_end_deg", 196.0))
	var iso_y: float = float(ag.get("arc_iso_y", 0.58))
	var mid_rad := deg_to_rad(lerpf(a0, a1, 0.5))
	var mid_r := lerpf(r_in, r_out, 0.45)
	var center_world := c + Vector2(cos(mid_rad) * mid_r, sin(mid_rad) * mid_r * iso_y)
	var valid_slots := selected_tactical_slots.duplicate()
	relocate_slots_to_world_pos(valid_slots, center_world)
	return valid_slots.size()


func get_selected_units_anchor_screen() -> Vector2:
	var valid_units: Array[BaseUnit] = []
	for s in selected_tactical_slots:
		if s >= 0 and s < slot_units.size():
			var u := slot_units[s] as BaseUnit
			if u != null and is_instance_valid(u) and not u.is_dead:
				valid_units.append(u)
	if valid_units.is_empty():
		return Vector2(-9999.0, -9999.0)
	var xform: Transform2D = get_viewport().get_canvas_transform()
	if valid_units.size() == 1:
		var u := valid_units[0]
		var sy := maxf(0.85, absf(u.scale.y))
		var sx := maxf(0.85, absf(u.scale.x))
		var anchor_w := u.global_position + Vector2(22.0 * sx, -42.0 * sy)
		return xform * anchor_w
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	for u in valid_units:
		min_x = minf(min_x, u.global_position.x)
		max_x = maxf(max_x, u.global_position.x)
		min_y = minf(min_y, u.global_position.y)
		max_y = maxf(max_y, u.global_position.y)
	var group_w := Vector2(max_x + 28.0, lerpf(min_y, max_y, 0.35) - 34.0)
	return xform * group_w


func _sync_tactical_selection_visuals() -> void:
	var valid_slots: Array[int] = []
	for s in selected_tactical_slots:
		if s >= 0 and s < slot_units.size() and slot_units[s] != null and is_instance_valid(slot_units[s]):
			var u := slot_units[s] as BaseUnit
			if u != null and not u.is_dead:
				valid_slots.append(s)
	selected_tactical_slots = valid_slots
	if selected_tactical_slots.is_empty():
		tactical_pick_mode = ""
		tactical_brush = "select"
		_order_tap_pending = false
		if _select_overlay != null:
			_select_overlay.call("update_cursor", false, Vector2.ZERO, "select")
	select_mode_active = not selected_tactical_slots.is_empty() or tactical_pick_mode == "order"
	for i in range(slot_units.size()):
		var u := slot_units[i] as BaseUnit
		if u != null and is_instance_valid(u):
			u.set_tactical_selected(selected_tactical_slots.has(i))
	tactical_selection_changed.emit(selected_tactical_slots.duplicate())


func toggle_tactical_slot_selection(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= slot_units.size() or slot_units[slot_idx] == null or not is_instance_valid(slot_units[slot_idx]):
		return
	if selected_tactical_slots.has(slot_idx):
		selected_tactical_slots.erase(slot_idx)
	else:
		selected_tactical_slots.append(slot_idx)
	_sync_tactical_selection_visuals()


func select_units_in_rect(world_rect: Rect2) -> void:
	selected_tactical_slots.clear()
	for i in get_units_in_rect(world_rect):
		selected_tactical_slots.append(i)
	_sync_tactical_selection_visuals()


func get_units_in_rect(world_rect: Rect2) -> Array[int]:
	var found: Array[int] = []
	for i in range(slot_units.size()):
		var u := slot_units[i] as BaseUnit
		if u == null or not is_instance_valid(u) or u.is_dead:
			continue
		if world_rect.has_point(u.global_position) or world_rect.has_point(u.global_position + Vector2(0.0, -14.0)):
			found.append(i)
	return found


func apply_stance_in_rect(world_rect: Rect2, new_stance: int) -> int:
	var changed := 0
	for i in get_units_in_rect(world_rect):
		set_slot_stance(i, new_stance)
		changed += 1
	return changed


func select_all_deployed() -> void:
	selected_tactical_slots.clear()
	for i in range(slot_units.size()):
		var u := slot_units[i] as BaseUnit
		if u != null and is_instance_valid(u) and not u.is_dead:
			selected_tactical_slots.append(i)
	_sync_tactical_selection_visuals()


func clear_tactical_selection() -> void:
	selected_tactical_slots.clear()
	_sync_tactical_selection_visuals()


func set_selected_stance(new_stance: int) -> int:
	var changed := 0
	for slot_idx in selected_tactical_slots:
		if slot_idx >= 0 and slot_idx < slot_cards.size() and slot_cards[slot_idx] != null:
			set_slot_stance(slot_idx, new_stance)
			changed += 1
	return changed


func set_selected_order(world_pos: Vector2) -> int:
	var changed := 0
	for slot_idx in selected_tactical_slots:
		if slot_idx >= 0 and slot_idx < slot_cards.size() and slot_cards[slot_idx] != null:
			set_slot_order(slot_idx, world_pos)
			changed += 1
	return changed


func set_slot_stance(slot_idx: int, new_stance: int) -> void:
	if slot_idx < 0 or slot_idx >= slot_cards.size() or slot_cards[slot_idx] == null:
		return
	if new_stance == BaseUnit.CombatStance.STAY:
		slot_cards[slot_idx].is_staying = true
	else:
		slot_cards[slot_idx].combat_stance = new_stance
	var u := slot_units[slot_idx]
	if u != null and is_instance_valid(u) and u.has_method("set_combat_stance"):
		u.set_combat_stance(new_stance)
	board_changed.emit()


func toggle_selected_stay() -> bool:
	var any_not_staying := false
	for slot_idx in selected_tactical_slots:
		if slot_idx >= 0 and slot_idx < slot_cards.size() and slot_cards[slot_idx] != null:
			if not slot_cards[slot_idx].is_staying:
				any_not_staying = true
				break
	for slot_idx in selected_tactical_slots:
		if slot_idx >= 0 and slot_idx < slot_cards.size() and slot_cards[slot_idx] != null:
			slot_cards[slot_idx].is_staying = any_not_staying
			var u := slot_units[slot_idx]
			if u != null and is_instance_valid(u) and u.has_method("set_stay_enabled"):
				u.set_stay_enabled(any_not_staying)
	board_changed.emit()
	return any_not_staying


func set_slot_order(slot_idx: int, world_pos: Vector2) -> void:
	if slot_idx < 0 or slot_idx >= slot_cards.size() or slot_cards[slot_idx] == null:
		return
	var clamped := clamp_to_arena_bounds(world_pos)
	slot_cards[slot_idx].has_order_point = true
	slot_cards[slot_idx].order_target_pos = clamped
	var u := slot_units[slot_idx]
	if u != null and is_instance_valid(u) and u.has_method("set_order_target"):
		u.set_order_target(clamped)
	board_changed.emit()


func set_all_order(world_pos: Vector2) -> void:
	var clamped := clamp_to_arena_bounds(world_pos)
	for i in range(slot_cards.size()):
		if slot_cards[i] != null:
			slot_cards[i].has_order_point = true
			slot_cards[i].order_target_pos = clamped
			var u := slot_units[i]
			if u != null and is_instance_valid(u) and u.has_method("set_order_target"):
				u.set_order_target(clamped)
	board_changed.emit()


func clear_selected_orders() -> void:
	if selected_tactical_slots.is_empty():
		clear_all_orders()
		return
	for slot_idx in selected_tactical_slots:
		if slot_idx >= 0 and slot_idx < slot_cards.size() and slot_cards[slot_idx] != null:
			slot_cards[slot_idx].has_order_point = false
			slot_cards[slot_idx].order_target_pos = Vector2.ZERO
			slot_cards[slot_idx].is_staying = false
			var u := slot_units[slot_idx]
			if u != null and is_instance_valid(u) and u.has_method("clear_order_target"):
				u.clear_order_target()
			if u != null and is_instance_valid(u) and u.has_method("break_stay"):
				u.break_stay()
	board_changed.emit()


func clear_all_orders() -> void:
	for i in range(slot_cards.size()):
		if slot_cards[i] != null:
			slot_cards[i].has_order_point = false
			slot_cards[i].order_target_pos = Vector2.ZERO
			slot_cards[i].is_staying = false
		if i < slot_units.size():
			var u := slot_units[i]
			if u != null and is_instance_valid(u) and u.has_method("clear_order_target"):
				u.clear_order_target()
			if u != null and is_instance_valid(u) and u.has_method("break_stay"):
				u.break_stay()
	board_changed.emit()


func apply_run_buff(buff_id: String) -> void:
	var chosen: Array = active_run_buffs.get("chosen_buffs", [])
	chosen.append(buff_id)
	active_run_buffs["chosen_buffs"] = chosen
	match buff_id:
		"titan_vitality":
			active_run_buffs["hp_mult"] = float(active_run_buffs["hp_mult"]) * 1.35
			active_run_buffs["move_speed_mult"] = maxf(0.50, float(active_run_buffs["move_speed_mult"]) * 0.88)
		"warlord_might":
			active_run_buffs["atk_mult"] = float(active_run_buffs["atk_mult"]) * 1.30
			active_run_buffs["hp_mult"] = maxf(0.45, float(active_run_buffs["hp_mult"]) * 0.85)
		"quicksilver_tempo":
			active_run_buffs["atk_speed_mult"] = float(active_run_buffs["atk_speed_mult"]) * 1.24
			active_run_buffs["move_speed_mult"] = float(active_run_buffs["move_speed_mult"]) * 1.20
			active_run_buffs["damage_reduction"] = clampf(float(active_run_buffs.get("damage_reduction", 0.0)) - 0.12, -0.45, 0.50)
		"arcane_conduit":
			active_run_buffs["stamina_bonus"] = float(active_run_buffs["stamina_bonus"]) + 45.0
			active_run_buffs["stamina_regen_mult"] = float(active_run_buffs["stamina_regen_mult"]) * 1.50
			active_run_buffs["atk_mult"] = maxf(0.50, float(active_run_buffs["atk_mult"]) * 0.90)
			max_squad_stamina = maxf(40.0, 100.0 + float(active_run_buffs["stamina_bonus"]))
			squad_stamina = minf(max_squad_stamina, squad_stamina + 45.0)
			stamina_regen_per_sec = maxf(6.0, 16.0 * float(active_run_buffs["stamina_regen_mult"]))
			stamina_changed.emit(squad_stamina, max_squad_stamina)
		"commanders_banner":
			active_run_buffs["extra_unit_cap"] = int(active_run_buffs["extra_unit_cap"]) + 1
			active_run_buffs["atk_speed_mult"] = maxf(0.55, float(active_run_buffs["atk_speed_mult"]) * 0.85)
		"vampiric_pact":
			active_run_buffs["lifesteal_bonus"] = minf(0.50, float(active_run_buffs["lifesteal_bonus"]) + 0.16)
			active_run_buffs["castle_bonus_hp"] = float(active_run_buffs.get("castle_bonus_hp", 0.0)) - 100.0
		"royal_treasury":
			active_run_buffs["draw_discount"] = minf(0.50, float(active_run_buffs["draw_discount"]) + 0.25)
			active_run_buffs["skill_dmg_mult"] = maxf(0.50, float(active_run_buffs["skill_dmg_mult"]) * 0.88)
		"arcane_mastery":
			active_run_buffs["skill_dmg_mult"] = float(active_run_buffs["skill_dmg_mult"]) * 1.40
			active_run_buffs["skill_stam_mult"] = minf(1.80, float(active_run_buffs.get("skill_stam_mult", 1.0)) * 1.20)
		"iron_bulwark":
			active_run_buffs["damage_reduction"] = clampf(float(active_run_buffs.get("damage_reduction", 0.0)) + 0.20, -0.45, 0.55)
			active_run_buffs["atk_speed_mult"] = maxf(0.55, float(active_run_buffs["atk_speed_mult"]) * 0.86)
		"thornmail_edict":
			active_run_buffs["thorn_reflect"] = minf(0.85, float(active_run_buffs.get("thorn_reflect", 0.0)) + 0.32)
			active_run_buffs["move_speed_mult"] = maxf(0.50, float(active_run_buffs["move_speed_mult"]) * 0.85)
		"crown_tactician":
			active_run_buffs["skill_cd_mult"] = maxf(0.45, float(active_run_buffs.get("skill_cd_mult", 1.0)) * 0.75)
			active_run_buffs["skill_stam_mult"] = maxf(0.50, float(active_run_buffs.get("skill_stam_mult", 1.0)) * 0.80)
			active_run_buffs["hp_mult"] = maxf(0.45, float(active_run_buffs["hp_mult"]) * 0.86)
		"castle_mason":
			active_run_buffs["castle_bonus_hp"] = float(active_run_buffs.get("castle_bonus_hp", 0.0)) + 240.0
			active_run_buffs["atk_mult"] = maxf(0.50, float(active_run_buffs["atk_mult"]) * 0.90)
		"executioners_oath":
			active_run_buffs["execute_bonus"] = minf(1.20, float(active_run_buffs.get("execute_bonus", 0.0)) + 0.35)
			active_run_buffs["stamina_regen_mult"] = maxf(0.45, float(active_run_buffs["stamina_regen_mult"]) * 0.82)
			stamina_regen_per_sec = maxf(6.0, 16.0 * float(active_run_buffs["stamina_regen_mult"]))
		"phoenix_blessing":
			active_run_buffs["full_respawn"] = true
			active_run_buffs["hp_mult"] = maxf(0.45, float(active_run_buffs["hp_mult"]) * 0.85)
		"chronicle_draw":
			active_run_buffs["free_draws"] = int(active_run_buffs.get("free_draws", 0)) + 1
			active_run_buffs["stamina_bonus"] = maxf(-60.0, float(active_run_buffs.get("stamina_bonus", 0.0)) - 20.0)
			max_squad_stamina = maxf(40.0, 100.0 + float(active_run_buffs["stamina_bonus"]))
			squad_stamina = minf(squad_stamina, max_squad_stamina)
			stamina_changed.emit(squad_stamina, max_squad_stamina)
		"sovereign_forge":
			active_run_buffs["evo_power_mult"] = float(active_run_buffs.get("evo_power_mult", 1.0)) * 1.30
			active_run_buffs["base_tier_atk_mult"] = maxf(0.50, float(active_run_buffs.get("base_tier_atk_mult", 1.0)) * 0.85)

	for u in slot_units:
		if u != null and is_instance_valid(u) and not u.get("is_dead") and u.has_method("apply_run_buffs"):
			u.apply_run_buffs(active_run_buffs)
			if buff_id == "titan_vitality":
				u.heal(u.max_hp)
				if u.card_data != null:
					u.card_data.spawn_hp_ratio = 1.0
	board_changed.emit()


func get_drl_policy_variant() -> String:
	var lvl := clampi(int(active_run_buffs.get("drl_relic_level", 0)), 0, DRL_POLICY_VARIANTS.size() - 1)
	return str(DRL_POLICY_VARIANTS[lvl])


func set_drl_policy_level(level: int) -> void:
	var clamped := clampi(level, 0, DRL_POLICY_VARIANTS.size() - 1)
	var variant := str(DRL_POLICY_VARIANTS[clamped])
	active_run_buffs["drl_relic_level"] = clamped
	active_run_buffs["drl_policy_variant"] = variant
	for u in slot_units:
		if u != null and is_instance_valid(u) and not u.get("is_dead") and u.card_data != null and u.ai_controller != null:
			if not training_mode and u.ai_controller.has_method("load_suit_policy"):
				u.ai_controller.load_suit_policy(u.card_data.suit, variant)
	board_changed.emit()


func get_deployed_unit_count() -> int:
	var count := 0
	for i in range(slot_cards.size()):
		if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
			count += 1
	return count


func is_in_deploy_zone(world_pos: Vector2) -> bool:
	var gates := _get_castle_gates()
	if not gates.is_empty():
		var in_any := false
		for g in gates:
			if ArenaMapGenerator.is_point_in_arc(world_pos, g):
				in_any = true
				break
		if not in_any:
			return false
		var map_node := get_tree().get_first_node_in_group("arena_map")
		if map_node != null and map_node.has_method("is_point_in_moat_water") and bool(map_node.is_point_in_moat_water(world_pos, 4.0)):
			return false
		var castle := get_tree().get_first_node_in_group("royal_castle")
		if castle != null and is_instance_valid(castle) and castle.has_method("push_outside_castle"):
			if castle.push_outside_castle(world_pos, 10.0).distance_to(world_pos) > 1.0:
				return false
		for g in gates:
			for b in g.get("branches", []):
				var sp: Vector2 = b.get("spawn_pos", Vector2(-9999.0, -9999.0))
				if world_pos.distance_to(sp) < SPAWNER_EXCLUSION_DIST:
					return false
		return true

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
	if GameConfig.mode != GameConfig.MODE_TOWER and Rect2(458.0, 132.0, 44.0, 22.0).has_point(world_pos):
		return false
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node and map_node.has_method("get_enemy_spawn_points"):
		for sp in map_node.get_enemy_spawn_points():
			if world_pos.distance_to(sp) < SPAWNER_EXCLUSION_DIST:
				return false
	return true


func clamp_to_deploy_zone(world_pos: Vector2) -> Vector2:
	var gates := _get_castle_gates()
	if not gates.is_empty():
		var g := get_gate_for_world_pos(world_pos)
		var p := ArenaMapGenerator.clamp_point_to_arc(world_pos, g, 10.0, 2.5)
		var map_node := get_tree().get_first_node_in_group("arena_map")
		if map_node != null and map_node.has_method("push_outside_moat"):
			p = map_node.push_outside_moat(p, 10.0)
		var castle := get_tree().get_first_node_in_group("royal_castle")
		if castle != null and is_instance_valid(castle) and castle.has_method("push_outside_castle"):
			p = castle.push_outside_castle(p, 12.0)
		return p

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
	var gate_arcs: Array[PackedVector2Array] = []
	for g in _get_castle_gates():
		var poly: PackedVector2Array = g.get("arc_poly", PackedVector2Array())
		if poly.is_empty():
			poly = ArenaMapGenerator.build_arc_polygon(g)
		gate_arcs.append(poly)
	_drag_overlay.call("update_zone", active, world_pt, valid, show_pt, positions, active_p, swap_p, gate_arcs, active_gate_index)


func _get_slot_home_position(slot_index: int) -> Vector2:
	if slot_index >= 0 and slot_index < slot_home_positions.size():
		return slot_home_positions[slot_index]
	var gates := _get_castle_gates()
	if not gates.is_empty():
		var ag := get_active_gate_config()
		var c: Vector2 = ag.get("plaza_center", Vector2(860.0, 590.0))
		return clamp_to_deploy_zone(c)
	if slot_index >= 0 and slot_index < pedestal_markers.size():
		return pedestal_markers[slot_index].global_position
	var row := int(slot_index / 4)
	var col := slot_index % 4
	return clamp_to_deploy_zone(DEPLOY_CENTER + Vector2(-90.0 + float(col) * 60.0, -30.0 + float(row) * 34.0))


func _set_slot_home_position(slot_index: int, pos: Vector2) -> void:
	var fallback := DEPLOY_CENTER
	var gates := _get_castle_gates()
	if not gates.is_empty():
		fallback = get_active_gate_config().get("plaza_center", Vector2(860.0, 590.0))
	while slot_home_positions.size() <= slot_index:
		slot_home_positions.append(fallback)
	slot_home_positions[slot_index] = pos
	if slot_index >= 0 and slot_index < slot_units.size() and slot_units[slot_index] != null and is_instance_valid(slot_units[slot_index]):
		_assign_unit_to_gate_for_pos(slot_units[slot_index], pos)


func _ensure_slot_capacity(slot_index: int) -> void:
	while slot_cards.size() <= slot_index:
		slot_cards.append(null)
	while slot_units.size() <= slot_index:
		slot_units.append(null)
	while slot_home_positions.size() <= slot_index:
		slot_home_positions.append(_get_slot_home_position(slot_home_positions.size()))


func summon_card_to_pos(card: CardData, world_pos: Vector2) -> bool:
	if card == null or card.exclude_from_fusion:
		return false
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
	if card == null or card.exclude_from_fusion:
		return false
	if not training_mode and get_deployed_unit_count() >= get_max_deployed_units():
		return false
	var target_slot := preferred_slot
	if target_slot == -1 or (target_slot < slot_cards.size() and slot_cards[target_slot] != null):
		target_slot = slot_cards.find(null)
	if target_slot == -1:
		target_slot = slot_cards.size()
	_ensure_slot_capacity(target_slot)
	var target_pos := _get_slot_home_position(target_slot)
	var gates := _get_castle_gates()
	if not gates.is_empty():
		var ag := get_active_gate_config()
		var c: Vector2 = ag.get("arc_center", DEPLOY_CENTER)
		var r_in: float = float(ag.get("arc_inner_r", 112.0))
		var r_out: float = float(ag.get("arc_outer_r", 252.0))
		var a0: float = float(ag.get("arc_start_deg", 122.0)) + 10.0
		var a1: float = float(ag.get("arc_end_deg", 196.0)) - 10.0
		var iso_y: float = float(ag.get("arc_iso_y", 0.58))
		var t_ang := float((target_slot % 3)) / 2.0
		var ring_r := lerpf(r_in + 36.0, r_out - 36.0, 0.35 if int(target_slot / 3) == 0 else 0.78)
		var rad := deg_to_rad(lerpf(a0, a1, t_ang))
		target_pos = clamp_to_deploy_zone(c + Vector2(cos(rad) * ring_r, sin(rad) * ring_r * iso_y))
		_set_slot_home_position(target_slot, target_pos)
	elif target_slot >= pedestal_markers.size():
		var col := target_slot % 4
		var row := int(target_slot / 4)
		target_pos = clamp_to_deploy_zone(DEPLOY_CENTER + Vector2(-90.0 + float(col) * 60.0, -34.0 + float(row) * 34.0))
		_set_slot_home_position(target_slot, target_pos)
	return _spawn_unit_at_slot(card, target_slot, target_pos)


func _spawn_unit_at_slot(card: CardData, target_slot: int, target_pos: Vector2) -> bool:
	if not training_mode:
		GameConfig.discover_card(card)
	_ensure_slot_capacity(target_slot)
	slot_cards[target_slot] = card
	_set_slot_home_position(target_slot, target_pos)

	var unit_instance: Node2D = unit_scene.instantiate()
	unit_instance.global_position = target_pos
	active_units_container.add_child(unit_instance)

	if unit_instance.has_method("setup_from_card"):
		unit_instance.setup_from_card(card, target_slot)
	if not training_mode and wave_spawner != null and wave_spawner.is_wave_active and unit_instance.has_method("apply_run_buffs"):
		unit_instance.apply_run_buffs(active_run_buffs)
	_apply_unit_relic_attributes(unit_instance)
	_assign_unit_to_gate_for_pos(unit_instance, target_pos)

	if unit_instance.has_signal("unit_died"):
		unit_instance.unit_died.connect(_on_unit_node_died.bind(unit_instance))

	if unit_instance.has_signal("unit_clicked"):
		unit_instance.unit_clicked.connect(func(idx): unit_selected.emit(idx))

	slot_units[target_slot] = unit_instance
	_play_summon_tween(unit_instance)
	if not training_mode and not suppress_relic_summon_triggers and unit_instance is BaseUnit:
		_apply_on_summon_relic_effects(card, unit_instance as BaseUnit, target_pos)
	if not training_mode:
		AudioManager.play("card_flip", 0.04, -2.0)
		AudioManager.play("magic_ui_1", 0.05, -7.0)
		GameConfig.haptic(14)
	_refresh_board_state()
	return true

# Swap a hand card with the unit already deployed on a slot. Returns the old card, or null if the slot is empty or card is locked.
func swap_card_with_slot(card: CardData, slot_index: int) -> CardData:
	if card == null or card.exclude_from_fusion:
		return null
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
	if not training_mode:
		GameConfig.haptic(12)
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
	var tier := maxi(1, card.evolution_tier)
	var evo_val := 60.0 * pow(float(tier), 1.45)
	var num_val := 16.0 if card.is_joker else float(clampi(card.rank, 2, 14))
	var rank_bonus := num_val * 5.0 * float(tier)
	var asc_bonus := float(80 * tier) if card.ascended_form != CardData.AscendedForm.NONE else 0.0
	return int(round((evo_val + rank_bonus + asc_bonus) / 5.0)) * 5
	
# Snap surviving units back onto their home positions when combat ends, clear corpses, and revive fallen units at 50% HP
func register_fallen_corpse(_slot_idx: int, corpse: Node2D) -> void:
	if corpse == null or not is_instance_valid(corpse):
		return
	if not _fallen_corpses.has(corpse):
		_fallen_corpses.append(corpse)


func clear_fallen_corpses(animate: bool = true) -> void:
	var list := _fallen_corpses.duplicate()
	_fallen_corpses.clear()
	for corpse in list:
		if corpse == null or not is_instance_valid(corpse):
			continue
		if corpse.is_in_group("fallen_corpses"):
			corpse.remove_from_group("fallen_corpses")
		if animate and corpse.is_inside_tree():
			var tw: Tween = corpse.create_tween().set_parallel(true)
			tw.tween_property(corpse, "modulate", Color(0.70, 1.0, 1.15, 0.0), 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(corpse, "scale", corpse.scale * 0.65, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.chain().tween_callback(corpse.queue_free)
		else:
			corpse.queue_free()


func reset_units_to_pedestals() -> void:
	clear_all_orders()
	clear_fallen_corpses(true)
	phoenix_ash_used_this_wave = false
	warhorn_triggered_this_wave = false
	whistle_triggered_this_wave = false
	wave_summon_count = 0
	for i in range(slot_units.size()):
		if slot_cards[i] != null:
			slot_cards[i].awakened_this_prep = false
		var unit := slot_units[i]
		if unit != null and is_instance_valid(unit) and not unit.is_dead:
			if unit is BaseUnit:
				var bu := unit as BaseUnit
				bu.reset_wave_relic_bonuses()
				bu.carry_over_persistent_shield(0.0)
			_kill_glide_tween(unit)
			if unit.get("stationed_on_tower") == true:
				continue
			var home := _get_slot_home_position(i)
			_assign_unit_to_gate_for_pos(unit, home)
			if unit.has_method("snap_to_pedestal"):
				unit.snap_to_pedestal(home)

	if not _fallen_slots.is_empty():
		var pending := _fallen_slots.duplicate()
		_fallen_slots.clear()
		var keys := pending.keys()
		keys.sort()
		suppress_relic_summon_triggers = true
		for raw_idx in keys:
			var slot_idx := int(raw_idx)
			var info: Dictionary = pending[raw_idx]
			var fallen_card: CardData = info.get("card") as CardData
			if fallen_card == null:
				continue
			fallen_card.awakened_this_prep = false
			var full_revive: bool = bool(active_run_buffs.get("full_respawn", false))
			fallen_card.spawn_hp_ratio = 1.0 if full_revive else 0.5
			var home: Vector2 = info.get("home", _get_slot_home_position(slot_idx))
			_ensure_slot_capacity(slot_idx)
			var spawn_slot := slot_idx
			if slot_cards[spawn_slot] != null:
				spawn_slot = slot_cards.find(null)
				if spawn_slot == -1:
					spawn_slot = slot_cards.size()
					_ensure_slot_capacity(spawn_slot)
			if _spawn_unit_at_slot(fallen_card, spawn_slot, home):
				var revived_unit := slot_units[spawn_slot] as BaseUnit
				if revived_unit != null and is_instance_valid(revived_unit):
					FloatingText.spawn(revived_unit.get_parent(), home + Vector2(0.0, -14.0), "REVIVED 100% HP" if full_revive else "REVIVED 50% HP", Color(1.0, 0.88, 0.45) if full_revive else Color(0.58, 0.92, 1.0))
		suppress_relic_summon_triggers = false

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
		CardData.AscendedForm.IMPOSSIBLE_DIVINE:
			return PokerEvaluator.HandType.OCTET_FLUSH
		CardData.AscendedForm.IMPOSSIBLE_CELESTIAL:
			return PokerEvaluator.HandType.SIX_OF_A_KIND
		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			return PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH
		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			return PokerEvaluator.HandType.FLUSH_HOUSE
		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			return PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH
		CardData.AscendedForm.MYTH_FIVE_KIND:
			return PokerEvaluator.HandType.FIVE_OF_A_KIND
		CardData.AscendedForm.ROYAL_MONARCH:
			return PokerEvaluator.HandType.ROYAL_FLUSH
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			return PokerEvaluator.HandType.STRAIGHT_FLUSH
		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			return PokerEvaluator.HandType.FOUR_OF_A_KIND
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			return PokerEvaluator.HandType.FULL_HOUSE
		CardData.AscendedForm.GREATER_FLUSH:
			return PokerEvaluator.HandType.FLUSH
		CardData.AscendedForm.STRAIGHT_AVATAR:
			return PokerEvaluator.HandType.STRAIGHT
	if card.evolution_tier >= 10:
		return PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH
	if card.evolution_tier == 9:
		return PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH
	if card.evolution_tier == 8:
		return PokerEvaluator.HandType.FIVE_OF_A_KIND
	if card.evolution_tier == 7:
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
	if not training_mode:
		AudioManager.play_combination_chant(hand_type)
		
	var prev_unit := slot_units[anchor_slot] as BaseUnit
	var prev_max_hp := prev_unit.max_hp if (prev_unit != null and is_instance_valid(prev_unit)) else 0.0
	var prev_atk := prev_unit.attack_damage if (prev_unit != null and is_instance_valid(prev_unit)) else 0.0
	var gained_hp := 0.0
	var gained_atk := 0.0

	var result_card: CardData = slot_cards[anchor_slot].duplicate()
	var prev_hand := _resolve_card_hand_rank(result_card)
	var meta := PokerEvaluator.get_fusion_meta(hand_type)
	var new_power := int(meta["power"])
	var prev_power := PokerEvaluator.hand_power_rank(prev_hand)
	var is_higher_combo: bool = new_power > prev_power
	var inherit_ratio: float = float(meta["inherit"])
	var is_moon: bool = result_card.is_moon_joker()

	if hand_type == PokerEvaluator.HandType.FULL_HOUSE or hand_type == PokerEvaluator.HandType.FLUSH_HOUSE or hand_type == PokerEvaluator.HandType.FULL_MANSION:
		for idx in indices:
			var sc := slot_cards[idx]
			if sc != null and sc.suit != result_card.suit and not result_card.inherited_suits.has(sc.suit):
				result_card.inherited_suits.append(sc.suit)

	if is_higher_combo:
		result_card.evolution_tier = maxi(result_card.evolution_tier, int(meta["tier"]))
		var new_form: CardData.AscendedForm = meta["form"]
		if new_form != CardData.AscendedForm.NONE:
			result_card.ascended_form = new_form

	result_card.is_fusion_locked = false
	result_card.spawn_hp_ratio = 1.0
	if is_higher_combo and result_card.ascended_form != CardData.AscendedForm.NONE:
		result_card.card_name = CardData.get_creature_name_for(result_card.suit, result_card.ascended_form, result_card.is_joker, is_moon)

	result_card.highest_fusion_hand = hand_type if is_higher_combo else prev_hand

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
	var bell_active := has_active_relic("jesters_miracle_bell")
	var horn_active := has_active_relic("warhorn_of_fury")

	var had_home := anchor_slot >= 0 and anchor_slot < slot_home_positions.size()
	var anchor_pos := _get_slot_home_position(anchor_slot)

	# Clear all participating slots and summon the single fused/ascended champion on anchor_slot
	for idx in indices:
		_clear_slot(idx)

	suppress_relic_summon_triggers = true
	if had_home and not _get_castle_gates().is_empty():
		_spawn_unit_at_slot(result_card, anchor_slot, anchor_pos)
	else:
		summon_card_to_slot(result_card, anchor_slot)
	suppress_relic_summon_triggers = false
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
	if bell_active and not training_mode:
		var refund_gold := 30
		if wave_spawner != null:
			wave_spawner.add_chips(refund_gold)
		fusion_chalice_refund.emit(refund_gold)
		if active_units_container != null:
			FloatingText.spawn(active_units_container, anchor_pos + Vector2(0.0, -24.0), "MIRACLE BELL +%dG" % refund_gold, Color(0.96, 0.80, 0.28), true)
		if new_unit != null and is_instance_valid(new_unit):
			new_unit.spawn_relic_aura_vfx(Color(1.0, 0.84, 0.35), 54.0)
		relic_triggered.emit("jesters_miracle_bell", "MIRACLE BELL +30G", Color(1.0, 0.84, 0.35))
	if horn_active and not training_mode:
		trigger_warhorn_fury()

	if not training_mode:
		AudioManager.play("magic_ui_2", 0.04, -3.0)
		if result_card.ascended_form != CardData.AscendedForm.NONE:
			AudioManager.play("hand_synergy", 0.0, -2.0)
			GameConfig.haptic(36)
		else:
			AudioManager.play("wave_clear", 0.0, -2.0)
			GameConfig.haptic(22)
	unit_deselected.emit()
	merge_executed.emit(current_hand_result["name"])
	royal_fusion_completed.emit(current_hand_result["name"], result_card)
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
		CardData.Suit.SPADE: return "Footpad"
		CardData.Suit.HEART: return "Herbalist Monk"
		CardData.Suit.CLUB: return "Militia Woodsman"
		CardData.Suit.DIAMOND: return "Village Hunter"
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
	if selected_tactical_slots.has(slot_index):
		selected_tactical_slots.erase(slot_index)
		tactical_selection_changed.emit(selected_tactical_slots.duplicate())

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

	var phoenix_revived := false
	if not training_mode and slot_index >= 0 and slot_index < slot_cards.size() and slot_cards[slot_index] != null:
		var fallen_card := slot_cards[slot_index]
		var reborn_home := _get_slot_home_position(slot_index)
		if has_active_relic("phoenix_ash_urn") and not phoenix_ash_used_this_wave:
			phoenix_ash_used_this_wave = true
			phoenix_revived = true
			fallen_card.spawn_hp_ratio = 1.0
			call_deferred("_revive_fallen_unit_on_field", fallen_card, slot_index, reborn_home)
		else:
			fallen_card.spawn_hp_ratio = 1.0 if bool(active_run_buffs.get("full_respawn", false)) else 0.5
			_fallen_slots[slot_index] = {
				"card": fallen_card,
				"home": reborn_home,
			}

	mark_unit_dead_in_leaderboard(slot_index)
	slot_units[slot_index] = null
	slot_cards[slot_index] = null
	if selected_tactical_slots.has(slot_index):
		selected_tactical_slots.erase(slot_index)
		tactical_selection_changed.emit(selected_tactical_slots.duplicate())
	unit_deselected.emit()
	if not phoenix_revived:
		_refresh_board_state()
	else:
		_refresh_board_state()

func _make_leaderboard_entry(slot_idx: int, card: CardData) -> Dictionary:
	return {
		"slot_index": slot_idx,
		"card_name": card.card_name if card != null else "Unit",
		"suit": int(card.suit) if card != null else int(CardData.Suit.SPADE),
		"rank": int(card.rank) if card != null else 2,
		"evolution_tier": int(card.evolution_tier) if card != null else 1,
		"is_joker": bool(card.is_joker) if card != null else false,
		"is_moon_variant": card.is_moon_joker() if card != null else false,
		"ascended_form": int(card.ascended_form) if card != null else int(CardData.AscendedForm.NONE),
		"damage_dealt": 0.0,
		"heal_done": 0.0,
		"is_dead": false,
	}

func reset_wave_leaderboard() -> void:
	has_wave_combat_data = true
	_wave_leaderboard_by_slot.clear()
	for i in range(slot_cards.size()):
		var c := slot_cards[i]
		if c != null:
			_wave_leaderboard_by_slot[i] = _make_leaderboard_entry(i, c)
	wave_leaderboard_changed.emit()

func sync_prewave_leaderboard_entries() -> void:
	if has_wave_combat_data:
		return
	_wave_leaderboard_by_slot.clear()
	for i in range(slot_cards.size()):
		var c := slot_cards[i]
		if c != null:
			_wave_leaderboard_by_slot[i] = _make_leaderboard_entry(i, c)
	wave_leaderboard_changed.emit()

func _ensure_leaderboard_entry(unit: BaseUnit) -> Dictionary:
	if unit == null or not is_instance_valid(unit):
		return {}
	var sidx := unit.slot_index
	if not _wave_leaderboard_by_slot.has(sidx):
		var c: CardData = unit.card_data if unit.card_data != null else (slot_cards[sidx] if sidx >= 0 and sidx < slot_cards.size() else null)
		if c == null:
			return {}
		_wave_leaderboard_by_slot[sidx] = _make_leaderboard_entry(sidx, c)
	elif unit.card_data != null:
		var entry: Dictionary = _wave_leaderboard_by_slot[sidx]
		entry["card_name"] = unit.card_data.card_name
		entry["rank"] = int(unit.card_data.rank)
		entry["evolution_tier"] = unit.card_data.evolution_tier
		entry["suit"] = int(unit.card_data.suit)
		entry["is_joker"] = bool(unit.card_data.is_joker)
		entry["is_moon_variant"] = unit.card_data.is_moon_joker()
		entry["ascended_form"] = int(unit.card_data.ascended_form)
	return _wave_leaderboard_by_slot[sidx]

func record_unit_damage(unit: BaseUnit, amount: float) -> void:
	if training_mode or amount <= 0.0:
		return
	var entry := _ensure_leaderboard_entry(unit)
	if entry.is_empty():
		return
	entry["damage_dealt"] = float(entry["damage_dealt"]) + amount
	wave_leaderboard_changed.emit()

func record_unit_heal(healer: BaseUnit, amount: float) -> void:
	if training_mode or amount <= 0.0:
		return
	var entry := _ensure_leaderboard_entry(healer)
	if entry.is_empty():
		return
	entry["heal_done"] = float(entry["heal_done"]) + amount
	wave_leaderboard_changed.emit()

func mark_unit_dead_in_leaderboard(slot_index: int) -> void:
	if training_mode:
		return
	if not _wave_leaderboard_by_slot.has(slot_index) and slot_index >= 0 and slot_index < slot_cards.size() and slot_cards[slot_index] != null:
		_wave_leaderboard_by_slot[slot_index] = _make_leaderboard_entry(slot_index, slot_cards[slot_index])
	if _wave_leaderboard_by_slot.has(slot_index):
		var entry: Dictionary = _wave_leaderboard_by_slot[slot_index]
		entry["is_dead"] = true
		wave_leaderboard_changed.emit()

func get_wave_leaderboard_entries(sort_by: String = "damage") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for key in _wave_leaderboard_by_slot.keys():
		var e: Dictionary = _wave_leaderboard_by_slot[key]
		out.append(e.duplicate())
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if sort_by == "heal":
			var ha := float(a.get("heal_done", 0.0))
			var hb := float(b.get("heal_done", 0.0))
			if not is_equal_approx(ha, hb):
				return ha > hb
			return float(a.get("damage_dealt", 0.0)) > float(b.get("damage_dealt", 0.0))
		var da := float(a.get("damage_dealt", 0.0))
		var db := float(b.get("damage_dealt", 0.0))
		if not is_equal_approx(da, db):
			return da > db
		return float(a.get("heal_done", 0.0)) > float(b.get("heal_done", 0.0))
	)
	return out

func _play_summon_tween(unit: Node2D) -> void:
	if unit == null or not is_instance_valid(unit):
		return
	if unit.has_meta("_summon_tw"):
		var old_tw := unit.get_meta("_summon_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	# Keep the tier-based size from setup_from_card; never compound an active squash-stretch scale.
	var target_scale: Vector2 = unit.get_meta("_base_unit_scale", unit.scale)
	unit.set_meta("_base_unit_scale", target_scale)
	unit.scale = Vector2(target_scale.x * 0.2, target_scale.y * 1.6)
	var tween := create_tween()
	tween.tween_property(unit, "scale", target_scale, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	unit.set_meta("_summon_tw", tween)

func set_active_relics(relic_ids: Array[String]) -> void:
	active_relic_ids = relic_ids.duplicate()
	for u in slot_units:
		_apply_unit_relic_attributes(u)

func has_active_relic(relic_id: String) -> bool:
	return active_relic_ids.has(relic_id)

func _apply_unit_relic_attributes(unit_node: Node2D) -> void:
	if unit_node is BaseUnit and is_instance_valid(unit_node):
		(unit_node as BaseUnit).apply_relic_class_bonuses(has_active_relic("runic_aspect_tablet"), has_active_relic("jesters_miracle_bell"))

func _card_matches_faction(card: CardData, suit: CardData.Suit) -> bool:
	if card == null:
		return false
	if card.is_joker and has_active_relic("jesters_miracle_bell"):
		return true
	return card.suit == suit or card.inherited_suits.has(suit)

func count_deployed_faction(suit: CardData.Suit) -> int:
	var total := 0
	for i in range(slot_cards.size()):
		var c := slot_cards[i]
		var u := slot_units[i] as BaseUnit if i < slot_units.size() else null
		if c != null and (u == null or (is_instance_valid(u) and not u.is_dead)):
			if _card_matches_faction(c, suit):
				total += 1
	return total

func does_unit_pierce_armor(unit: BaseUnit) -> bool:
	if unit == null or not is_instance_valid(unit):
		return false
	return bool(unit.get("_relic_armor_pierce"))

func on_unit_performed_attack(_unit: BaseUnit) -> void:
	pass

func refresh_wave_relic_cooldowns() -> void:
	phoenix_ash_used_this_wave = false
	warhorn_triggered_this_wave = false
	whistle_triggered_this_wave = false

func _revive_fallen_unit_on_field(card: CardData, preferred_slot: int, world_pos: Vector2) -> void:
	if card == null or not is_inside_tree():
		return
	card.spawn_hp_ratio = 1.0
	var target_slot := preferred_slot
	_ensure_slot_capacity(target_slot)
	if slot_cards[target_slot] != null:
		target_slot = slot_cards.find(null)
		if target_slot == -1:
			target_slot = slot_cards.size()
			_ensure_slot_capacity(target_slot)
	suppress_relic_summon_triggers = true
	var spawned := _spawn_unit_at_slot(card, target_slot, world_pos)
	suppress_relic_summon_triggers = false
	if spawned:
		var revived := slot_units[target_slot] as BaseUnit
		if revived != null and is_instance_valid(revived):
			revived.apply_flame_invuln(2.0)
			revived.spawn_relic_aura_vfx(Color(1.0, 0.52, 0.16), 56.0)
		if active_units_container != null:
			FloatingText.spawn(active_units_container, world_pos + Vector2(0.0, -24.0), "PHOENIX REBORN! 100% HP", Color(1.0, 0.58, 0.18), true)
		if not training_mode:
			AudioManager.play("magic_ui_2", 0.0, -2.0)
		relic_triggered.emit("phoenix_ash_urn", "PHOENIX ASH REBORN!", Color(1.0, 0.58, 0.18))
	else:
		unit_phoenix_reborn.emit(card, world_pos)

func trigger_warhorn_fury() -> void:
	var buffed_any := false
	for u in slot_units:
		if u is BaseUnit and is_instance_valid(u) and not (u as BaseUnit).is_dead:
			var bu := u as BaseUnit
			bu.apply_frenzy_buff(1.12, 1.12, 0.0, 5.0)
			bu.spawn_relic_aura_vfx(Color(1.0, 0.36, 0.28), 38.0)
			buffed_any = true
	if buffed_any:
		warhorn_triggered_this_wave = true
		var now_ms := Time.get_ticks_msec()
		if now_ms - _warhorn_last_fx_msec >= 1200:
			_warhorn_last_fx_msec = now_ms
			warhorn_buff_triggered.emit(1.12)
			relic_triggered.emit("warhorn_of_fury", "WARHORN +12% SPD (5s)", Color(1.0, 0.40, 0.30))
			if not training_mode:
				AudioManager.play("draw_weapon", 0.05, -7.0)

func activate_bastion_lion_aegis() -> int:
	var count := 0
	for u in slot_units:
		if u is BaseUnit and is_instance_valid(u) and not (u as BaseUnit).is_dead:
			var bu := u as BaseUnit
			var shield_gain := maxf(25.0, bu.max_hp * 0.25)
			bu.apply_persistent_shield(shield_gain)
			bu.apply_defense_buff(0.40, 5.0)
			bu.spawn_relic_aura_vfx(Color(1.0, 0.84, 0.28), 52.0)
			if active_units_container != null:
				FloatingText.spawn(active_units_container, bu.global_position + Vector2(0.0, -18.0), "AEGIS +%d SHD" % roundi(shield_gain), Color(1.0, 0.88, 0.40))
			count += 1
	if count > 0 and not training_mode:
		AudioManager.play("shield_metal", 0.0, -3.0)
	relic_triggered.emit("bastion_lion_aegis", "LION AEGIS! +25% SHD +40% DR", Color(1.0, 0.86, 0.34))
	return count

func activate_chronos_sandglass() -> int:
	var frozen := 0
	for en in get_tree().get_nodes_in_group("enemies"):
		if en != null and is_instance_valid(en) and en.has_method("apply_freeze"):
			en.apply_freeze(2.5)
			frozen += 1
	for u in slot_units:
		if u is BaseUnit and is_instance_valid(u) and not (u as BaseUnit).is_dead:
			var bu := u as BaseUnit
			bu.reset_skill_cooldown()
			bu.spawn_relic_aura_vfx(Color(0.48, 0.90, 1.0), 48.0)
	squad_stamina = max_squad_stamina
	stamina_changed.emit(squad_stamina, max_squad_stamina)
	if not training_mode:
		AudioManager.play("magic_ui_2", 0.0, -2.0)
	relic_triggered.emit("chronos_sandglass", "CHRONOS! FREEZE 2.5s + CD RESET", Color(0.50, 0.92, 1.0))
	return frozen

func _apply_on_summon_relic_effects(card: CardData, unit: BaseUnit, _world_pos: Vector2) -> void:
	if card == null or unit == null or not is_instance_valid(unit):
		return
	wave_summon_count += 1
	if has_active_relic("runic_aspect_tablet") or (card.is_joker and has_active_relic("jesters_miracle_bell")):
		unit.spawn_relic_aura_vfx(Color(0.75, 0.65, 1.0), 42.0)

func apply_combat_start_relics() -> void:
	if has_active_relic("runic_aspect_tablet") or has_active_relic("jesters_miracle_bell"):
		for u in slot_units:
			if u is BaseUnit and is_instance_valid(u) and not (u as BaseUnit).is_dead:
				(u as BaseUnit).spawn_relic_aura_vfx(Color(0.75, 0.65, 1.0), 44.0)
