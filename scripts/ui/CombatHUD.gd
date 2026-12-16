# res://scripts/ui/CombatHUD.gd
extends CanvasLayer

const CARD_COST := 10
const MAX_DRAWS_PER_WAVE := 3
const MAX_HAND_SIZE := 5
const ARENA_DROP_Y_LIMIT := 255.0 # Any drop above Y=255 in 640x360 viewport summons onto the arena

const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const TEX_CARD := preload("res://assets/sprites/ui/card_frame_9patch.png")
const SUIT_ICONS := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/suit_spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/suit_heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/suit_club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/suit_diamond.png"),
}
const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")

const SUIT_INFO := {
	CardData.Suit.SPADE: { "role": "Assassin", "skill": "Shadow Blink" },
	CardData.Suit.HEART: { "role": "Medic", "skill": "Solar Pulse" },
	CardData.Suit.CLUB: { "role": "Bruiser", "skill": "Seismic Slam" },
	CardData.Suit.DIAMOND: { "role": "Marksman", "skill": "Piercing Volley" },
}

var inspector_panel: PanelContainer
var inspector_title: Label
var inspector_stats: Label
var take_unit_btn: Button
var sell_unit_btn: Button
var _selected_slot: int = -1

@export var board_manager: ArenaBoardManager
@export var wave_spawner: WaveSpawner

@onready var wave_label: Label = $TopBar/WaveLabel
@onready var chips_label: Label = $TopBar/ChipsLabel
@onready var hand_status_label: Label = $TopBar/HandStatusLabel
@onready var draw_button: Button = $BottomBar/DrawButton
@onready var hand_container: Control = $BottomBar/HandContainer
@onready var fusion_button: Button = $BottomBar/FusionButton

var start_wave_button: Button
var sell_zone_panel: PanelContainer
var sell_zone_label: Label

var deck: Array[CardData] = []
var hand: Array[CardData] = []
var card_nodes: Array[Control] = []

var draws_remaining: int = MAX_DRAWS_PER_WAVE
var is_prep_phase: bool = true

var _hovered_idx: int = -1
var _dragging_idx: int = -1
var _drag_offset: Vector2 = Vector2.ZERO
var _drag_start_pos: Vector2 = Vector2.ZERO
var _did_drag_move: bool = false

var stamina_bar: ProgressBar
var stamina_label: Label

func _ready() -> void:
	_setup_extra_ui()
	_build_starter_deck()

	draw_button.pressed.connect(_on_draw_pressed)
	fusion_button.pressed.connect(_on_fusion_pressed)

	board_manager.hand_evaluated.connect(_on_hand_evaluated)
	board_manager.merge_executed.connect(_on_merge_executed)
	board_manager.unit_selected.connect(_on_unit_selected)
	board_manager.unit_deselected.connect(_close_inspector)
	board_manager.unit_drag_started.connect(_on_unit_drag_started)
	board_manager.unit_drag_ended.connect(_on_unit_drag_ended)
	board_manager.stamina_changed.connect(func(cur: float, max_s: float):
		if stamina_bar:
			stamina_bar.max_value = max_s
			stamina_bar.value = cur
		if stamina_label:
			stamina_label.text = "STAM %d/%d" % [roundi(cur), roundi(max_s)]
	)

	wave_spawner.wave_changed.connect(func(w, m): wave_label.text = "WAVE %d/%d" % [w, m])
	wave_spawner.chips_changed.connect(func(c): chips_label.text = "GOLD: %d" % c)
	wave_spawner.prep_phase_started.connect(_on_prep_phase_started)
	wave_spawner.combat_phase_started.connect(_on_combat_phase_started)

	fusion_button.disabled = true
	for i in range(MAX_HAND_SIZE):
		_draw_one_card(true)
	_on_prep_phase_started.call_deferred(1)

# 2. Call _setup_stamina_bar() inside _setup_extra_ui() in CombatHUD.gd:
func _setup_stamina_bar() -> void:
	var container := Control.new()
	container.position = Vector2(254.0, 263.0)
	container.size = Vector2(132.0, 12.0)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)

	stamina_bar = ProgressBar.new()
	stamina_bar.size = Vector2(132.0, 12.0)
	stamina_bar.max_value = 100.0
	stamina_bar.value = 100.0
	stamina_bar.show_percentage = false
	stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.10, 0.08, 0.06, 0.92)
	bg_sb.border_width_left = 1
	bg_sb.border_width_top = 1
	bg_sb.border_width_right = 1
	bg_sb.border_width_bottom = 1
	bg_sb.border_color = Color(0.02, 0.02, 0.03)

	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.95, 0.72, 0.16) # Warm gold/amber stamina fill
	stamina_bar.add_theme_stylebox_override("background", bg_sb)
	stamina_bar.add_theme_stylebox_override("fill", fill_sb)
	container.add_child(stamina_bar)

	stamina_label = Label.new()
	stamina_label.size = Vector2(132.0, 12.0)
	stamina_label.text = "STAM 100/100"
	stamina_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamina_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamina_label.add_theme_font_size_override("font_size", 7)
	stamina_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.90))
	stamina_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	stamina_label.add_theme_constant_override("outline_size", 2)
	stamina_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(stamina_label)

func _on_unit_drag_started(slot_index: int) -> void:
	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	var card := board_manager.slot_cards[slot_index]
	if card != null:
		var sell_val := board_manager.get_card_sell_value(card)
		sell_zone_label.text = "DROP\n+%dG" % sell_val
		sell_zone_panel.modulate = Color(1.4, 0.55, 0.55)


func _on_unit_drag_ended(slot_index: int, screen_pos: Vector2) -> void:
	sell_zone_label.text = "SELL\n50%"
	sell_zone_panel.modulate = Color(1.0, 0.65, 0.65)

	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return

	# 1. Dropped onto Sell Zone -> Sell unit for 50% gold
	if sell_zone_panel.get_global_rect().has_point(screen_pos):
		var refund := board_manager.sell_unit_from_slot(slot_index)
		if refund > 0:
			wave_spawner.add_chips(refund)
			AudioManager.play("coin_pickup", 0.05, -2.0)
			if _selected_slot == slot_index:
				_close_inspector()
		return

	# 2. Dropped onto Bottom Hand / Deck area -> Recall unit back as a card
	if screen_pos.y >= ARENA_DROP_Y_LIMIT:
		if hand.size() >= MAX_HAND_SIZE:
			hand_status_label.text = "HAND FULL (5/5)!"
			return
		var recalled := board_manager.recall_unit_from_slot(slot_index)
		if recalled != null:
			hand.append(recalled)
			_update_draw_button_text()
			_rebuild_hand_ui()
			if _selected_slot == slot_index:
				_close_inspector()

func _setup_inspector_sidebar() -> void:
	var panel_sb := _make_pixel_stylebox(TEX_PANEL, 6)

	inspector_panel = PanelContainer.new()
	inspector_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inspector_panel.add_theme_stylebox_override("panel", panel_sb)
	inspector_panel.position = Vector2(506.0, 34.0)
	inspector_panel.size = Vector2(128.0, 164.0)
	inspector_panel.visible = false
	add_child(inspector_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	inspector_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	inspector_title = Label.new()
	inspector_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector_title.add_theme_font_size_override("font_size", 8)
	inspector_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4))
	header.add_child(inspector_title)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.add_theme_font_size_override("font_size", 8)
	close_btn.add_theme_stylebox_override("normal", panel_sb)
	close_btn.add_theme_stylebox_override("hover", panel_sb)
	close_btn.pressed.connect(_close_inspector)
	header.add_child(close_btn)

	inspector_stats = Label.new()
	inspector_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_stats.add_theme_font_size_override("font_size", 7)
	inspector_stats.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
	vbox.add_child(inspector_stats)

func _on_unit_selected(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	if board_manager.slot_cards[slot_index] == null:
		_close_inspector()
		return
	_selected_slot = slot_index
	inspector_panel.visible = true
	AudioManager.play("ui_click", 0.04, -3.0)
	_refresh_inspector()

func _close_inspector() -> void:
	_selected_slot = -1
	if inspector_panel:
		inspector_panel.visible = false

func _refresh_inspector() -> void:
	if _selected_slot == -1 or inspector_panel == null or not inspector_panel.visible:
		return
	var card := board_manager.slot_cards[_selected_slot]
	var unit := board_manager.slot_units[_selected_slot] as BaseUnit
	if card == null or unit == null or not is_instance_valid(unit) or unit.is_dead:
		_close_inspector()
		return

	var tier_str := "" if card.evolution_tier <= 1 else " ★%d" % card.evolution_tier
	inspector_title.text = "%s%s" % [card.card_name.to_upper(), tier_str]

	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var skill: String = str(SUIT_INFO[card.suit]["skill"])
	var atk_spd := 1.0 / maxf(0.05, unit.attack_timer.wait_time)

	inspector_stats.text = (
		"LV.%d  %s\n" +
		"ROLE: %s\n" +
		"HP: %d/%d\n" +
		"ATK: %d (%.1f/s)\n" +
		"RNG: %d  SPD: %d\n" +
		"SKILL:\n%s"
	) % [
		card.rank, card.get_suit_symbol(),
		role,
		roundi(unit.hp), roundi(unit.max_hp),
		roundi(unit.attack_damage), atk_spd,
		roundi(unit.attack_range), roundi(unit.move_speed),
		skill
	]

func _on_inspector_take_pressed() -> void:
	if not is_prep_phase or _selected_slot == -1 or hand.size() >= MAX_HAND_SIZE:
		return
	var recalled := board_manager.recall_unit_from_slot(_selected_slot)
	if recalled != null:
		hand.append(recalled)
		_update_draw_button_text()
		_rebuild_hand_ui()
	_close_inspector()

func _on_inspector_sell_pressed() -> void:
	if not is_prep_phase or _selected_slot == -1:
		return
	var refund := board_manager.sell_unit_from_slot(_selected_slot)
	if refund > 0:
		wave_spawner.add_chips(refund)
		AudioManager.play("coin_pickup", 0.05, -2.0)
	_close_inspector()

func _setup_extra_ui() -> void:
	var panel_sb := _make_pixel_stylebox(TEX_PANEL, 4)

	# Apply compact 8px pixel font & 9-patch style to existing TopBar/BottomBar controls
	for ctrl in [$TopBar/WaveLabel, $TopBar/ChipsLabel, $TopBar/HandStatusLabel, draw_button, fusion_button]:
		ctrl.add_theme_font_size_override("font_size", 8)
		if ctrl is Button:
			ctrl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ctrl.add_theme_stylebox_override("normal", panel_sb)
			ctrl.add_theme_stylebox_override("hover", panel_sb)
			ctrl.add_theme_stylebox_override("disabled", panel_sb)

	fusion_button.text = "FUSE"

	# 1. Compact Start Wave button in TopBar
	start_wave_button = Button.new()
	start_wave_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	start_wave_button.add_theme_font_size_override("font_size", 8)
	start_wave_button.add_theme_stylebox_override("normal", panel_sb)
	start_wave_button.add_theme_stylebox_override("hover", panel_sb)
	start_wave_button.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55))
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	$TopBar.add_child(start_wave_button)

	# 2. Compact Drag-to-Sell Drop Zone in BottomBar
	sell_zone_panel = PanelContainer.new()
	sell_zone_panel.custom_minimum_size = Vector2(56, 40)
	sell_zone_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sell_zone_panel.add_theme_stylebox_override("panel", panel_sb)
	sell_zone_panel.modulate = Color(1.0, 0.65, 0.65)
	$BottomBar.add_child(sell_zone_panel)

	sell_zone_label = Label.new()
	sell_zone_label.text = "SELL\n50%"
	sell_zone_label.add_theme_font_size_override("font_size", 8)
	sell_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_zone_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_zone_panel.add_child(sell_zone_label)

	# Fit hand fan neatly inside the middle of the 640px bar
	hand_container.custom_minimum_size = Vector2(240, 86)
	hand_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	_setup_inspector_sidebar()
	_setup_stamina_bar()

func _make_pixel_stylebox(tex: Texture2D, margin: int = 6) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	return sb

func _on_prep_phase_started(next_wave: int) -> void:
	is_prep_phase = true
	draws_remaining = MAX_DRAWS_PER_WAVE
	board_manager.reset_units_to_pedestals()
	start_wave_button.disabled = false
	start_wave_button.text = "START WAVE %d" % next_wave
	sell_zone_panel.visible = true
	_update_draw_button_text()
	_rebuild_hand_ui()

func _on_combat_phase_started(active_wave: int) -> void:
	is_prep_phase = false
	_dragging_idx = -1
	sell_zone_panel.visible = false
	start_wave_button.disabled = true
	start_wave_button.text = "WAVE %d IN PROGRESS" % active_wave
	_update_draw_button_text()
	_rebuild_hand_ui()

func _on_start_wave_pressed() -> void:
	if wave_spawner.start_next_wave():
		AudioManager.play("ui_click", 0.04, -2.0)

func _on_unit_recall_requested(slot_index: int) -> void:
	if not is_prep_phase:
		hand_status_label.text = "WAIT FOR WAVE END TO RECALL!"
		return
	if hand.size() >= MAX_HAND_SIZE:
		hand_status_label.text = "HAND FULL (5/5)!"
		return
	var recalled := board_manager.recall_unit_from_slot(slot_index)
	if recalled != null:
		hand.append(recalled)
		_rebuild_hand_ui()

func _build_starter_deck() -> void:
	deck.clear()
	var suit_names := {
		CardData.Suit.SPADE: "Wyvern",
		CardData.Suit.HEART: "Phoenix",
		CardData.Suit.CLUB: "Golem",
		CardData.Suit.DIAMOND: "Archer"
	}
	for suit in suit_names.keys():
		for rank in range(2, 15):
			var c := CardData.new()
			c.suit = suit
			c.rank = rank
			c.card_name = suit_names[suit]
			deck.append(c)

	for j in range(2):
		var joker := CardData.new()
		joker.is_joker = true
		joker.rank = 14
		joker.card_name = "Jester"
		deck.append(joker)
	deck.shuffle()

func _draw_one_card(free_draw: bool = false) -> void:
	if hand.size() >= MAX_HAND_SIZE:
		return
	if not free_draw:
		if not is_prep_phase or draws_remaining <= 0:
			return
		if not wave_spawner.spend_chips(CARD_COST):
			return
		draws_remaining -= 1
		AudioManager.play("card_flip", 0.05, -2.0)

	if deck.is_empty():
		_build_starter_deck()
	var card: CardData = deck.pop_back()
	hand.append(card)
	_update_draw_button_text()
	_rebuild_hand_ui()

func _update_draw_button_text() -> void:
	draw_button.text = "DRAW %dG\n[%d/%d]" % [CARD_COST, draws_remaining, MAX_DRAWS_PER_WAVE]
	draw_button.disabled = (not is_prep_phase) or (draws_remaining <= 0) or (hand.size() >= MAX_HAND_SIZE)

# --- SMOOTH FAN ANIMATION + DRAG-AND-DROP ---

func _rebuild_hand_ui() -> void:
	for child in hand_container.get_children():
		child.queue_free()
	card_nodes.clear()
	_hovered_idx = -1

	var card_style := _make_pixel_stylebox(TEX_CARD, 6)
	var card_size := Vector2(64, 84)

	for i in range(hand.size()):
		var card := hand[i]
		var panel := PanelContainer.new()
		panel.size = card_size
		panel.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.add_theme_stylebox_override("panel", card_style)
		if card.evolution_tier >= 2 or card.is_joker:
			var mat := ShaderMaterial.new()
			mat.shader = FUSION_OUTLINE_SHADER
			mat.set_shader_parameter("outline_width", 1.0)
			var outline_col := Color(0.25, 0.85, 1.0, 1.0) # Tier 2: Cyan
			if card.evolution_tier == 3:
				outline_col = Color(1.0, 0.82, 0.2, 1.0)    # Tier 3: Radiant Gold
			elif card.evolution_tier >= 4 or card.is_joker:
				outline_col = Color(0.9, 0.35, 1.0, 1.0)    # Tier 4 / Jester: Arcane Magenta
			mat.set_shader_parameter("outline_color", outline_col)
			panel.material = mat
		hand_container.add_child(panel)
		card_nodes.append(panel)

		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_theme_constant_override("separation", 2)
		panel.add_child(vbox)

		if not card.is_joker and SUIT_ICONS.has(card.suit):
			var icon_rect := TextureRect.new()
			icon_rect.texture = SUIT_ICONS[card.suit]
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vbox.add_child(icon_rect)

		var lbl := Label.new()
		var tier_tag := "" if card.evolution_tier <= 1 else " ★%d" % card.evolution_tier
		lbl.text = "%s%s\n%s" % [card.get_rank_label(), tier_tag, card.card_name]
		lbl.add_theme_font_size_override("font_size", 7)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_color_override("font_color", Color(0.12, 0.09, 0.16))
		vbox.add_child(lbl)

		panel.mouse_entered.connect(func():
			if _dragging_idx == -1:
				_hovered_idx = card_nodes.find(panel)
		)
		panel.mouse_exited.connect(func():
			if _dragging_idx == -1 and _hovered_idx == card_nodes.find(panel):
				_hovered_idx = -1
		)
		panel.gui_input.connect(_on_card_gui_input.bind(panel))

func _process(delta: float) -> void:
	var count := card_nodes.size()
	if count == 0:
		return

	var card_size := Vector2(64, 84)
	var center_x := hand_container.size.x * 0.5
	var base_y := -6.0       # Lift slightly higher so taller 84px cards sit comfortably in BottomBar
	var max_fan_deg := 12.0
	var spacing_x := 44.0

	for i in range(count):
		var node := card_nodes[i]
		if not is_instance_valid(node):
			continue

		if i == _dragging_idx:
			node.rotation_degrees = lerpf(node.rotation_degrees, 0.0, delta * 20.0)
			node.z_index = 50
			continue

		var t := 0.0 if count == 1 else (float(i) / float(count - 1)) * 2.0 - 1.0
		var is_hovered := (i == _hovered_idx and _dragging_idx == -1)

		var target_x := center_x + (t * spacing_x * (count - 1) * 0.5) - (card_size.x * 0.5)
		var target_y := base_y + (absf(t) * absf(t) * 9.0) - (14.0 if is_hovered else 0.0)
		var target_rot := 0.0 if is_hovered else (t * max_fan_deg)

		node.position = node.position.lerp(Vector2(target_x, target_y), delta * 18.0)
		node.rotation_degrees = lerpf(node.rotation_degrees, target_rot, delta * 18.0)
		node.z_index = 25 if is_hovered else i

func _on_card_gui_input(event: InputEvent, panel: Control) -> void:
	var idx := card_nodes.find(panel)
	if idx == -1:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging_idx = idx
			_hovered_idx = idx
			_did_drag_move = false
			_drag_start_pos = panel.global_position
			_drag_offset = get_viewport().get_mouse_position() - panel.global_position
			AudioManager.play("ui_click", 0.04, -5.0)
		else:
			if _dragging_idx == idx:
				_finish_card_drag(idx)

	elif event is InputEventMouseMotion and _dragging_idx == idx:
		var mouse_pos := get_viewport().get_mouse_position()
		panel.global_position = mouse_pos - _drag_offset
		if panel.global_position.distance_to(_drag_start_pos) > 6.0:
			_did_drag_move = true

		# Live horizontal hand reordering while dragging inside the hand bar!
		if mouse_pos.y >= ARENA_DROP_Y_LIMIT:
			_check_live_hand_reorder(idx, panel.global_position.x + panel.size.x * 0.5)

		# Highlight Sell Zone when hovering over it
		if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
			var sell_val := board_manager.get_card_sell_value(hand[idx])
			sell_zone_label.text = "RELEASE TO\nSELL +%dG" % sell_val
			sell_zone_panel.modulate = Color(1.5, 0.45, 0.45)
		else:
			sell_zone_label.text = "DRAG HERE\nTO SELL 50%"
			sell_zone_panel.modulate = Color(1.0, 0.65, 0.65)

func _check_live_hand_reorder(drag_idx: int, drag_center_x: float) -> void:
	for i in range(card_nodes.size()):
		if i == drag_idx:
			continue
		var other := card_nodes[i]
		var other_center_x := other.global_position.x + other.size.x * 0.5
		if (drag_idx < i and drag_center_x > other_center_x) or (drag_idx > i and drag_center_x < other_center_x):
			# Swap in both hand data array and card_nodes array!
			var tmp_card := hand[drag_idx]
			hand[drag_idx] = hand[i]
			hand[i] = tmp_card

			var tmp_node := card_nodes[drag_idx]
			card_nodes[drag_idx] = card_nodes[i]
			card_nodes[i] = tmp_node

			_dragging_idx = i
			AudioManager.play("card_flip", 0.04, -6.0)
			break

func _finish_card_drag(idx: int) -> void:
	var mouse_pos := get_viewport().get_mouse_position()
	_dragging_idx = -1
	_hovered_idx = -1
	sell_zone_label.text = "DRAG HERE\nTO SELL 50%"
	sell_zone_panel.modulate = Color(1.0, 0.65, 0.65)

	if idx < 0 or idx >= hand.size():
		return
	var card := hand[idx]

	# 1. Dropped onto Sell Zone during Prep Phase -> Refund 50% gold
	if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
		var refund := board_manager.get_card_sell_value(card)
		hand.remove_at(idx)
		wave_spawner.add_chips(refund)
		AudioManager.play("coin_pickup", 0.05, -2.0)
		_update_draw_button_text()
		_rebuild_hand_ui()
		return

	# 2. Dropped onto Arena (above bottom HUD) OR simple click -> Summon onto nearest open pedestal!
	if mouse_pos.y < ARENA_DROP_Y_LIMIT or not _did_drag_move:
		var preferred_slot := _find_nearest_open_pedestal(mouse_pos)
		if board_manager.summon_card_to_slot(card, preferred_slot):
			AudioManager.play("card_flip", 0.04, -2.0)
			hand.remove_at(idx)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return

	# 3. Otherwise smoothly glides back to its slot in the fanned hand!

# Converts HUD screen coordinates into World coordinates (accounting for Camera2D offset 320,180)
func _find_nearest_open_pedestal(screen_pos: Vector2) -> int:
	var world_pos := get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var best_slot := -1
	var best_dist := INF
	for i in range(board_manager.pedestal_markers.size()):
		if board_manager.slot_cards[i] == null:
			var d := world_pos.distance_to(board_manager.pedestal_markers[i].global_position)
			if d < best_dist:
				best_dist = d
				best_slot = i
	return best_slot

func _on_draw_pressed() -> void:
	_draw_one_card(false)

func _on_fusion_pressed() -> void:
	if not is_prep_phase:
		hand_status_label.text = "FUSE BETWEEN WAVES!"
		return
	board_manager.execute_royal_fusion()

func _on_hand_evaluated(result: Dictionary) -> void:
	var hand_name: String = result["name"]
	hand_status_label.text = "BOARD: " + hand_name
	fusion_button.disabled = (result["hand_type"] == PokerEvaluator.HandType.NONE) or (not is_prep_phase)
	fusion_button.modulate = Color(1.4, 1.2, 0.3) if not fusion_button.disabled else Color.WHITE

func _on_merge_executed(hand_name: String) -> void:
	hand_status_label.text = "FUSED: " + hand_name + "!"
