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
	_refresh_board_state()
	
	if training_mode:
		reset_training_episode()

func _process(delta: float) -> void:
	if not training_mode:
		return
	
	_episode_timer += delta
	if _episode_timer >= episode_duration:
		reset_training_episode()

func reset_training_episode() -> void:
	_episode_timer = 0.0
	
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
	
	slot_units[target_slot] = unit_instance
	_play_summon_tween(unit_instance)
	_refresh_board_state()
	return true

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

	merge_executed.emit(current_hand_result["name"])
	_refresh_board_state()

func _refresh_board_state() -> void:
	current_hand_result = PokerEvaluator.evaluate_board(slot_cards)
	var highlighted_slots: Array = current_hand_result["slot_indices"]
	
	# Highlight pedestals participating in a valid Poker Hand in gold!
	for i in range(pedestal_markers.size()):
		var sprite := pedestal_markers[i].get_node_or_null("Sprite2D") as Sprite2D
		if sprite:
			if i in highlighted_slots:
				sprite.modulate = Color(1.4, 1.2, 0.4) # Golden glow
			elif slot_cards[i] != null:
				sprite.modulate = Color(0.7, 0.9, 1.2) # Occupied blue tint
			else:
				sprite.modulate = Color.WHITE # Empty pedestal
	
	hand_evaluated.emit(current_hand_result)

func _clear_slot(slot_index: int) -> void:
	if slot_units[slot_index] != null and is_instance_valid(slot_units[slot_index]) and not slot_units[slot_index].get("is_training_unit"):
		slot_units[slot_index].queue_free()
	slot_units[slot_index] = null
	slot_cards[slot_index] = null

func _on_unit_died(slot_index: int) -> void:
	if training_mode:
		return
	slot_units[slot_index] = null
	slot_cards[slot_index] = null
	_refresh_board_state()

func _play_summon_tween(unit: Node2D) -> void:
	unit.scale = Vector2(0.2, 1.6)
	var tween := create_tween()
	tween.tween_property(unit, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
