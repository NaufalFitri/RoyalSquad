class_name ArenaBoardManager
extends Node

signal hand_evaluated(hand_result: Dictionary)
signal merge_executed(hand_name: String)

@export var unit_scene: PackedScene # Assign res://scenes/units/BaseUnit.tscn
@export var pedestals_container: Node2D # Assign PedestalSlots (with 5 Marker2D children)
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
var pedestal_markers: Array[Marker2D] = []
var current_hand_result: Dictionary = { "hand_type": PokerEvaluator.HandType.NONE, "name": "No Hand", "slot_indices": [] }
var _training_units_spawned: bool = false

var _last_hand_type: int = PokerEvaluator.HandType.NONE
signal unit_selected(slot_index: int)
signal unit_deselected
signal unit_drag_started(slot_index: int)
signal unit_drag_ended(slot_index: int, screen_pos: Vector2)

var _dragging_slot: int = -1
var _drag_origin_screen: Vector2 = Vector2.ZERO
var _is_unit_dragging: bool = false

var _pedestal_base_positions: Array[Vector2] = []
var _pedestals_sunken: bool = false

signal stamina_changed(current_stamina: float, max_stamina: float)

@export var max_squad_stamina: float = 100.0
@export var stamina_regen_per_sec: float = 16.0
var squad_stamina: float = 100.0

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
	
	for child in pedestals_container.get_children():
		if child is Marker2D:
			pedestal_markers.append(child)
			var spr := child.get_node_or_null("Sprite2D") as Sprite2D
			_pedestal_base_positions.append(spr.position if spr else Vector2.ZERO)

	if wave_spawner:
		wave_spawner.combat_phase_started.connect(func(_w): set_pedestals_sunken(true))
		wave_spawner.prep_phase_started.connect(func(_w):
			set_pedestals_sunken(false)
			reset_squad_stamina() # Or reset_squad_stamina()
		)
	_refresh_board_state()
	
	if training_mode:
		reset_training_episode()

# 3. Add set_pedestals_sunken() and update _refresh_board_state() so sunken pedestals stay dim:
func set_pedestals_sunken(sunken: bool) -> void:
	_pedestals_sunken = sunken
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
func _unhandled_input(event: InputEvent) -> void:
	if training_mode:
		return
	if get_tree().get_first_node_in_group("modal_open") != null:
		return
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		var click_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mb.position
		for i in range(pedestal_markers.size()):
			if slot_cards[i] != null and slot_units[i] != null and is_instance_valid(slot_units[i]):
				if click_world.distance_to(slot_units[i].global_position) <= 22.0 or click_world.distance_to(pedestal_markers[i].global_position) <= 20.0:
					unit_selected.emit(i)
					# Allow dragging units only during Prep Phase (when wave is inactive)
					if wave_spawner == null or not wave_spawner.is_wave_active:
						_dragging_slot = i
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
		return

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not _is_unit_dragging and mm.position.distance_to(_drag_origin_screen) > 6.0:
			_is_unit_dragging = true
			unit.z_index = 40
			unit_drag_started.emit(_dragging_slot)
		if _is_unit_dragging:
			var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * mm.position
			unit.global_position = world_pos

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			var released_slot := _dragging_slot
			var was_dragging := _is_unit_dragging
			_dragging_slot = -1
			_is_unit_dragging = false
			unit.z_index = 0

			if was_dragging:
				# Snap back to pedestal first; CombatHUD will recall/sell if dropped on deck or sell zone
				unit.global_position = pedestal_markers[released_slot].global_position
				unit_drag_ended.emit(released_slot, mb.position)
				get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not training_mode:
		return
		
	if training_mode or (wave_spawner != null and wave_spawner.is_wave_active):
		if squad_stamina < max_squad_stamina:
			squad_stamina = minf(max_squad_stamina, squad_stamina + stamina_regen_per_sec * delta)
			stamina_changed.emit(squad_stamina, max_squad_stamina)
	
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
			c.rank = 6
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

# Summon a CardData onto the first open pedestal (or a specific slot_index)
func summon_card_to_slot(card: CardData, preferred_slot: int = -1) -> bool:
	var target_slot := preferred_slot
	if target_slot == -1 or slot_cards[target_slot] != null:
		target_slot = slot_cards.find(null)
	
	if target_slot == -1:
		print("All 5 arena pedestals are full! Trigger a Royal Fusion to free slots.")
		return false
	
	slot_cards[target_slot] = card
	
	var unit_instance: Node2D = unit_scene.instantiate()
	unit_instance.global_position = pedestal_markers[target_slot].global_position
	active_units_container.add_child(unit_instance)
	
	if unit_instance.has_method("setup_from_card"):
		unit_instance.setup_from_card(card, target_slot)
	
	# Connect unit death so dying frees up its pedestal slot
	if unit_instance.has_signal("unit_died"):
		unit_instance.unit_died.connect(_on_unit_died.bind(target_slot))
		
	if unit_instance.has_signal("unit_clicked"):
		unit_instance.unit_clicked.connect(func(idx): unit_selected.emit(idx))
	
	slot_units[target_slot] = unit_instance
	_play_summon_tween(unit_instance)
	if not training_mode:
		AudioManager.play("card_flip", 0.04, -2.0)
	_refresh_board_state()
	return true

# Swap a hand card with the unit already deployed on a slot. Returns the old card, or null if the slot is empty.
func swap_card_with_slot(card: CardData, slot_index: int) -> CardData:
	if slot_index < 0 or slot_index >= slot_cards.size():
		return null
	if slot_cards[slot_index] == null:
		return null
	var old_card: CardData = slot_cards[slot_index]
	_clear_slot(slot_index)
	summon_card_to_slot(card, slot_index)
	return old_card

func recall_unit_from_slot(slot_index: int) -> CardData:
	if slot_index < 0 or slot_index >= slot_cards.size():
		return null
	var card := slot_cards[slot_index]
	if card == null:
		return null
	_clear_slot(slot_index)
	_refresh_board_state()
	AudioManager.play("card_flip", 0.05, -2.0)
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
	return 5 * maxi(1, card.evolution_tier)
	
# Snap surviving units back onto their pedestals when combat ends
func reset_units_to_pedestals() -> void:
	for i in range(slot_units.size()):
		var unit := slot_units[i]
		if unit != null and is_instance_valid(unit) and not unit.is_dead:
			unit.global_position = pedestal_markers[i].global_position
			unit.velocity = Vector2.ZERO
			if unit.sprite:
				unit.sprite.flip_h = false
				unit.sprite.rotation = 0.0
			unit.hp = unit.max_hp
			if unit._hp_bar:
				unit._hp_bar.set_hp(unit.hp, unit.max_hp, true)

# Triggered when the player clicks the golden "ROYAL FUSION" button
func execute_royal_fusion() -> void:
	var hand_type: int = current_hand_result["hand_type"]
	var indices: Array = current_hand_result["slot_indices"]
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty():
		return

	match hand_type:
		PokerEvaluator.HandType.PAIR, PokerEvaluator.HandType.THREE_OF_A_KIND, PokerEvaluator.HandType.FOUR_OF_A_KIND:
			# Compression Merge: Fuse all matching units into 1 powerhouse on the first slot, freeing other slots!
			var anchor_slot: int = indices[0]
			var base_card: CardData = slot_cards[anchor_slot].duplicate()
			base_card.rank = mini(14, base_card.rank + 1)
			base_card.evolution_tier += indices.size() - 1
			
			# Remove all participating units
			for idx in indices:
				_clear_slot(idx)
			
			# Respawn evolved Boss/Veteran unit on anchor slot
			summon_card_to_slot(base_card, anchor_slot)

		PokerEvaluator.HandType.TWO_PAIR:
			# Upgrade the anchor of each pair and free 2 slots
			var pair_a_anchor: int = indices[0]
			var pair_b_anchor: int = indices[2]
			var card_a: CardData = slot_cards[pair_a_anchor].duplicate()
			var card_b: CardData = slot_cards[pair_b_anchor].duplicate()
			card_a.evolution_tier += 1
			card_b.evolution_tier += 1
			
			for idx in indices:
				_clear_slot(idx)
			summon_card_to_slot(card_a, pair_a_anchor)
			summon_card_to_slot(card_b, pair_b_anchor)

		PokerEvaluator.HandType.STRAIGHT, PokerEvaluator.HandType.FLUSH, PokerEvaluator.HandType.FULL_HOUSE, PokerEvaluator.HandType.STRAIGHT_FLUSH:
			# Squad Awakening: Keep all 5 units on field, but empower every single one + enable Hive-Link!
			for idx in indices:
				if slot_cards[idx] != null and slot_units[idx] != null:
					slot_cards[idx].evolution_tier += 1
					if slot_units[idx].has_method("activate_squad_awakening"):
						slot_units[idx].activate_squad_awakening(hand_type)
						
	if not training_mode:
		AudioManager.play("wave_clear", 0.0, -1.0)
	unit_deselected.emit()
	merge_executed.emit(current_hand_result["name"])
	_refresh_board_state()

# Add to ArenaBoardManager.gd so clicking any occupied pedestal recalls the unit reliably:

func _refresh_board_state() -> void:
	current_hand_result = PokerEvaluator.evaluate_board(slot_cards)
	var highlighted_slots: Array = current_hand_result["slot_indices"]
	
	# Highlight pedestals participating in a valid Poker Hand in gold!
	if _pedestals_sunken: hand_evaluated.emit(current_hand_result); return
	for i in range(pedestal_markers.size()):
		var sprite := pedestal_markers[i].get_node_or_null("Sprite2D") as Sprite2D
		if sprite:
			if i in highlighted_slots:
				sprite.modulate = Color(1.4, 1.2, 0.4) # Golden glow
			elif slot_cards[i] != null:
				sprite.modulate = Color(0.7, 0.9, 1.2) # Occupied blue tint
			else:
				sprite.modulate = Color.WHITE # Empty pedestal
	
	var new_hand_type: int = current_hand_result["hand_type"]
	if not training_mode and new_hand_type != PokerEvaluator.HandType.NONE and new_hand_type != _last_hand_type:
		AudioManager.play("hand_synergy", 0.0, -2.0)
	_last_hand_type = new_hand_type
	hand_evaluated.emit(current_hand_result)

func _clear_slot(slot_index: int) -> void:
	if slot_units[slot_index] != null and is_instance_valid(slot_units[slot_index]) and not slot_units[slot_index].get("is_training_unit"):
		slot_units[slot_index].queue_free()
	slot_units[slot_index] = null
	slot_cards[slot_index] = null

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
	unit.scale = Vector2(0.2, 1.6)
	var tween := create_tween()
	tween.tween_property(unit, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
