# res://scripts/ui/CombatHUD.gd
extends CanvasLayer

const CARD_COST := 10
const MAX_DRAWS_PER_WAVE := 3
const MAX_HAND_SIZE := 5
const ARENA_DROP_Y_LIMIT := 255.0 # Any drop above Y=255 in 640x360 viewport summons onto the arena

const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const CARD_TEX_DIR := "res://assets/sprites/cards/RoyalSquad_pixel/native_64x96/"
const CARD_SUIT_PREFIX := {
	CardData.Suit.SPADE: "wyvern",
	CardData.Suit.HEART: "phoenix",
	CardData.Suit.CLUB: "golem",
	CardData.Suit.DIAMOND: "archer",
}
const CARD_RANK_SUFFIX := {
	11: "jack",
	12: "queen",
	13: "king",
	14: "ace",
}
const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const TEX_SHOP_BUTTON := preload("res://assets/sprites/shop/shop_button_clean.png")
const TEX_DRAW_CARD := preload("res://assets/sprites/cards/RoyalSquad_pixel/back_card.png")
const TEX_FUSE_BUTTON := preload("res://assets/sprites/HUD/fuse_button.png")
const TEX_SELL_CARD := preload("res://assets/sprites/HUD/sell_card.png")
const TEX_SCROLL := preload("res://assets/sprites/HUD/scroll.png")
const ShopPanelScript := preload("res://scripts/ui/ShopPanel.gd")

const SUIT_INFO := {
	CardData.Suit.SPADE: { "role": "Assassin", "skill": "Shadow Blink" },
	CardData.Suit.HEART: { "role": "Medic", "skill": "Solar Pulse" },
	CardData.Suit.CLUB: { "role": "Bruiser", "skill": "Seismic Slam" },
	CardData.Suit.DIAMOND: { "role": "Marksman", "skill": "Piercing Volley" },
}

var inspector_panel: Control
var inspector_image: TextureRect
var inspector_title: Label
var inspector_stats: Label
var _selected_slot: int = -1

var _gallery_drag_slot: int = -1
var _gallery_drag_origin: Vector2 = Vector2.ZERO
var _gallery_did_drag: bool = false

@export var board_manager: ArenaBoardManager
@export var wave_spawner: WaveSpawner

@onready var wave_label: Label = $TopBar/WaveLabel
@onready var chips_label: Label = $TopBar/ChipsLabel
@onready var hand_status_label: Label = $TopBar/HandStatusLabel
@onready var draw_button: Button = $BottomBar/DrawButton
@onready var hand_container: Control = $BottomBar/HandContainer
@onready var fusion_button: Button = $BottomBar/FusionButton
const CARD_BORDER_SHADER := preload("res://shaders/card_border_outline.gdshader")

var start_wave_button: Button
var sell_zone_panel: TextureRect
var shop_button: Button
var shop_panel: Control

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

# Visual card-back stack for the draw pile
var draw_stack: Control
var draw_layers: Array[TextureRect] = []
var _deck_anim_tween: Tween
var _shuffling: bool = false
var _deck_draw_count: int = 0

var prep_gallery: Control
var gallery_slots: Array[PanelContainer] = []
const GALLERY_SLOT_COUNT := 5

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
	board_manager.fusion_selection_started.connect(func(_slots, hand_name):
		hand_status_label.text = "CLICK UNIT TO FUSE %s (RMB CANCEL)" % hand_name
		_update_unit_rings()
	)
	board_manager.fusion_selection_cancelled.connect(func():
		_on_hand_evaluated(board_manager.current_hand_result)
	)

	wave_spawner.wave_changed.connect(func(w, m): wave_label.text = "WAVE %d/%d" % [w, m])
	wave_spawner.chips_changed.connect(func(c): chips_label.text = "GOLD: %d" % c)
	wave_spawner.prep_phase_started.connect(_on_prep_phase_started)
	wave_spawner.combat_phase_started.connect(_on_combat_phase_started)

	fusion_button.disabled = true
	fusion_button.modulate = Color(0.5, 0.5, 0.55, 0.9)
	for i in range(MAX_HAND_SIZE):
		_draw_one_card(true)
	_on_prep_phase_started.call_deferred(1)

# 2. Call _setup_stamina_bar() inside _setup_extra_ui() in CombatHUD.gd:
func _setup_stamina_bar() -> void:
	var container := Control.new()
	# Moved to the upper area so it never covers the hand cards.
	container.position = Vector2(240.0, 27.0)
	container.size = Vector2(132.0, 12.0)
	container.z_index = 0
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	# Keep stamina behind the shop and other HUD parts.
	move_child(container, 0)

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

# 2. Call _setup_prep_gallery() inside _setup_extra_ui() in CombatHUD.gd:
func _setup_prep_gallery() -> void:
	prep_gallery = Control.new()
	prep_gallery.position = Vector2(80.0, 56.0)
	prep_gallery.size = Vector2(480.0, 172.0)
	prep_gallery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(prep_gallery)

	var hbox := HBoxContainer.new()
	hbox.size = prep_gallery.size
	hbox.add_theme_constant_override("separation", 10)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prep_gallery.add_child(hbox)

	for i in range(GALLERY_SLOT_COUNT):
		var slot_panel := PanelContainer.new()
		slot_panel.custom_minimum_size = Vector2(88.0, 160.0)
		slot_panel.size = Vector2(88.0, 160.0)
		slot_panel.clip_contents = true
		slot_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		slot_panel.gui_input.connect(_on_gallery_slot_gui_input.bind(i))
		hbox.add_child(slot_panel)
		gallery_slots.append(slot_panel)

		var vbox := VBoxContainer.new()
		vbox.name = "VBox"
		vbox.add_theme_constant_override("separation", 2)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(vbox)

		var title := Label.new()
		title.custom_minimum_size = Vector2(80.0, 20.0)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.clip_text = true
		title.name = "Title"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 7)
		title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75))
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(title)

		var sprite_rect := TextureRect.new()
		sprite_rect.name = "UnitSprite"
		sprite_rect.custom_minimum_size = Vector2(72.0, 72.0)
		sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(sprite_rect)

		var stats := Label.new()
		stats.name = "Stats"
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stats.add_theme_font_size_override("font_size", 6)
		stats.add_theme_color_override("font_color", Color(0.85, 0.85, 0.92))
		stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(stats)

	_refresh_prep_gallery()

# 1. Add this helper in CombatHUD.gd to build a clean normal playing card for the hand:
func _create_playing_card_node(card: CardData, card_size: Vector2) -> Control:
	var panel := PanelContainer.new()
	panel.size = card_size
	panel.custom_minimum_size = card_size
	panel.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.96, 0.94, 0.88) if not card.is_joker else Color(0.22, 0.14, 0.30)
	sb.border_color = Color(0.20, 0.16, 0.14)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", sb)

	var is_red := (card.suit == CardData.Suit.HEART or card.suit == CardData.Suit.DIAMOND)
	var ink_col := Color(0.82, 0.16, 0.18) if is_red else Color(0.12, 0.12, 0.16)
	if card.is_joker:
		ink_col = Color(1.0, 0.85, 0.3)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(root)

	# Top-left rank & suit
	var top_lbl := Label.new()
	top_lbl.text = "%s\n%s" % [card.get_rank_label(), card.get_suit_symbol()] if not card.is_joker else "J\n★"
	top_lbl.position = Vector2(6.0, 4.0)
	top_lbl.add_theme_font_size_override("font_size", 9)
	top_lbl.add_theme_color_override("font_color", ink_col)
	top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_lbl)

	# Big center suit symbol
	var center_lbl := Label.new()
	center_lbl.text = "🃏" if card.is_joker else card.get_suit_symbol()
	center_lbl.position = Vector2.ZERO
	center_lbl.size = card_size
	center_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center_lbl.add_theme_font_size_override("font_size", 28)
	center_lbl.add_theme_color_override("font_color", ink_col)
	center_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center_lbl)

	if card.evolution_tier >= 2 or card.is_joker:
		var border_fx := ColorRect.new()
		border_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
		border_fx.size = card_size
		border_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		border_fx.color = Color.WHITE

		var mat := ShaderMaterial.new()
		mat.shader = CARD_BORDER_SHADER
		mat.set_shader_parameter("card_size", card_size)
		mat.set_shader_parameter("border_width", 2.5 if card.evolution_tier < 4 else 3.2)
		mat.set_shader_parameter("corner_radius", 4.0)

		var b_col := Color(0.25, 0.85, 1.0, 1.0) # ★2 (Pair): Cyan
		var s_col := Color(0.8, 0.98, 1.0, 1.0)
		var speed := 2.0

		if card.evolution_tier == 3:
			b_col = Color(1.0, 0.82, 0.2, 1.0)   # ★3 (Two Pair / Straight): Gold
			s_col = Color(1.0, 0.97, 0.75, 1.0)
			speed = 2.4
		elif card.evolution_tier == 4:
			b_col = Color(0.95, 0.45, 0.2, 1.0)  # ★4 (3-Kind / Flush / Full House): Fiery Amber
			s_col = Color(1.0, 0.9, 0.6, 1.0)
			speed = 2.8
		elif card.evolution_tier == 5:
			b_col = Color(0.95, 0.28, 0.85, 1.0) # ★5 (Four of a Kind): Arcane Magenta
			s_col = Color(1.0, 0.8, 1.0, 1.0)
			speed = 3.2
		elif card.evolution_tier >= 6 or card.is_fusion_locked:
			b_col = Color(1.0, 0.22, 0.35, 1.0)  # ★6–★7 (Straight Flush / Royal Flush Locked): Crimson-Gold
			s_col = Color(1.0, 0.92, 0.4, 1.0)
			speed = 4.0
		elif card.is_joker:
			b_col = Color(0.75, 0.35, 1.0, 1.0)  # Joker: Royal Violet
			s_col = Color(1.0, 0.95, 0.6, 1.0)
			speed = 2.6

		mat.set_shader_parameter("border_color", b_col)
		mat.set_shader_parameter("shimmer_color", s_col)
		mat.set_shader_parameter("shimmer_speed", speed)
		border_fx.material = mat
		panel.add_child(border_fx)

	return panel

# 4. Handle clicking a gallery slot (for Fusion selection OR opening Inspector/dragging back):
# Replace _on_gallery_slot_gui_input() in CombatHUD.gd:
func _on_gallery_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	if board_manager.is_selecting_fusion_target:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				board_manager.cancel_fusion_selection()
			elif mb.button_index == MOUSE_BUTTON_LEFT and slot_index in board_manager.current_hand_result.get("slot_indices", []):
				board_manager.is_selecting_fusion_target = false
				board_manager.execute_royal_fusion(slot_index)
		return

	if not is_prep_phase:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var card := board_manager.slot_cards[slot_index]
		if card != null:
			card.exclude_from_fusion = not card.exclude_from_fusion
			AudioManager.play("ui_click", 0.05, -4.0)
			board_manager._refresh_board_state()
			_refresh_prep_gallery()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if board_manager.slot_cards[slot_index] != null:
				_gallery_drag_slot = slot_index
				_gallery_drag_origin = get_viewport().get_mouse_position()
				_gallery_did_drag = false
		else:
			if _gallery_drag_slot == slot_index:
				var mouse_pos := get_viewport().get_mouse_position()
				var from_slot := _gallery_drag_slot
				var was_drag := _gallery_did_drag
				_gallery_drag_slot = -1
				_gallery_did_drag = false
				for s in gallery_slots:
					s.modulate = Color.WHITE

				if was_drag:
					# Dropped on another gallery slot -> swap places!
					for i in range(gallery_slots.size()):
						if gallery_slots[i].get_global_rect().has_point(mouse_pos):
							board_manager.swap_board_slots(from_slot, i)
							_refresh_prep_gallery()
							return
				else:
					# Simple click (no drag) -> recall card back to hand
					if hand.size() < MAX_HAND_SIZE:
						var recalled := board_manager.recall_unit_from_slot(from_slot)
						if recalled != null:
							hand.append(recalled)
							_update_draw_button_text()
							_rebuild_hand_ui()

	elif event is InputEventMouseMotion and _gallery_drag_slot == slot_index:
		var mouse_pos := get_viewport().get_mouse_position()
		if mouse_pos.distance_to(_gallery_drag_origin) > 6.0:
			_gallery_did_drag = true
		if _gallery_did_drag:
			for i in range(gallery_slots.size()):
				if i == _gallery_drag_slot:
					gallery_slots[i].modulate = Color(0.85, 0.85, 1.2)
				elif gallery_slots[i].get_global_rect().has_point(mouse_pos):
					gallery_slots[i].modulate = Color(1.3, 1.3, 0.9)
				else:
					gallery_slots[i].modulate = Color.WHITE

func _attach_card_border_fx(card_node: TextureRect, card: CardData, card_size: Vector2) -> void:
	if card.evolution_tier < 2 and not card.is_joker:
		return

	# Match the ACTUAL rendered image rectangle inside the TextureRect
	var draw_size := card_size
	if card_node.texture != null:
		var tex_size := card_node.texture.get_size()
		var scale_factor := minf(card_size.x / tex_size.x, card_size.y / tex_size.y)
		draw_size = tex_size * scale_factor
	var draw_pos := (card_size - draw_size) * 0.5

	var border_fx := ColorRect.new()
	border_fx.position = draw_pos
	border_fx.size = draw_size
	border_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_fx.color = Color.WHITE
	border_fx.show_behind_parent = false
	border_fx.z_index = 1
	border_fx.z_as_relative = true

	var mat := ShaderMaterial.new()
	mat.shader = CARD_BORDER_SHADER
	mat.set_shader_parameter("card_size", draw_size)
	mat.set_shader_parameter("border_width", 2.0 if card.evolution_tier < 4 else 2.8)
	mat.set_shader_parameter("corner_radius", 4.0)

	var b_col := Color(0.25, 0.85, 1.0, 1.0) # Tier 2: Cyan
	var s_col := Color(0.8, 0.98, 1.0, 1.0)
	var speed := 2.0

	if card.evolution_tier == 3:
		b_col = Color(1.0, 0.82, 0.2, 1.0)   # Tier 3: Gold
		s_col = Color(1.0, 0.97, 0.75, 1.0)
		speed = 2.4
	elif card.evolution_tier == 4:
		b_col = Color(0.95, 0.45, 0.2, 1.0)  # Tier 4: Fiery Amber
		s_col = Color(1.0, 0.9, 0.6, 1.0)
		speed = 2.8
	elif card.evolution_tier == 5:
		b_col = Color(0.95, 0.28, 0.85, 1.0) # Tier 5: Arcane Magenta
		s_col = Color(1.0, 0.8, 1.0, 1.0)
		speed = 3.2
	elif card.evolution_tier >= 6 or card.is_fusion_locked:
		b_col = Color(1.0, 0.22, 0.35, 1.0)  # Tier 6–7 / Locked: Crimson-Gold
		s_col = Color(1.0, 0.92, 0.4, 1.0)
		speed = 4.0
	elif card.is_joker:
		b_col = Color(0.75, 0.35, 1.0, 1.0)  # Joker: Royal Violet
		s_col = Color(1.0, 0.95, 0.6, 1.0)
		speed = 2.6

	mat.set_shader_parameter("border_color", b_col)
	mat.set_shader_parameter("shimmer_color", s_col)
	mat.set_shader_parameter("shimmer_speed", speed)
	border_fx.material = mat
	card_node.add_child(border_fx)

# 3. Refresh the 5 gallery slots whenever cards change, merge, or enter fusion selection:
func _refresh_prep_gallery() -> void:
	if prep_gallery == null or board_manager == null:
		return
	var highlighted: Array = board_manager.current_hand_result.get("slot_indices", [])
	var is_fusing: bool = board_manager.is_selecting_fusion_target

	for i in range(gallery_slots.size()):
		var panel := gallery_slots[i]
		var card: CardData = board_manager.slot_cards[i]
		var unit := board_manager.slot_units[i] as BaseUnit

		var title := panel.find_child("Title", true, false) as Label
		var spr := panel.find_child("UnitSprite", true, false) as TextureRect
		var stats := panel.find_child("Stats", true, false) as Label

		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(3)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(4)

		if card == null:
			sb.bg_color = Color(0.08, 0.07, 0.11, 0.72)
			sb.border_color = Color(0.32, 0.30, 0.40, 0.85)
			title.text = "SLOT %d" % (i + 1)
			spr.texture = null
			stats.text = "DROP CARD"
		else:
			sb.bg_color = Color(0.13, 0.10, 0.18, 0.94)
			if card.exclude_from_fusion:
				sb.border_color = Color(0.42, 0.42, 0.48, 0.85) # Dimmed slate border = excluded
			elif is_fusing and i in highlighted:
				sb.border_color = Color(0.3, 1.0, 0.9) # Cyan click-me highlight during fusion
			elif i in highlighted:
				sb.border_color = Color(1.0, 0.82, 0.25) # Gold poker-hand highlight
			else:
				sb.border_color = Color(0.55, 0.50, 0.65)

			var star_str := "" if card.evolution_tier <= 1 else " ★%d" % card.evolution_tier
			var lock_str := " [LOCK]" if card.is_fusion_locked else ""
			title.text = "%s%s%s\n%s%s" % [card.get_rank_label(), card.get_suit_symbol(), star_str, card.card_name, lock_str]

			if unit and is_instance_valid(unit) and unit.sprite:
				spr.texture = _get_card_texture(card)
				spr.modulate = unit.sprite.modulate
			else:
				spr.texture = _get_card_texture(card)
				spr.modulate = Color.WHITE

			if unit and is_instance_valid(unit):
				var role: String = "Wild" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
				stats.text = "%s\nHP %d  ATK %d\nRNG %d  SPD %d" % [
					role, roundi(unit.max_hp), roundi(unit.attack_damage),
					roundi(unit.attack_range), roundi(unit.move_speed)
				]
			else:
				stats.text = ""

		panel.add_theme_stylebox_override("panel", sb)

func _on_unit_drag_started(slot_index: int) -> void:
	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	var card := board_manager.slot_cards[slot_index]
	if card != null:
		sell_zone_panel.modulate = Color(1.45, 0.6, 0.6)


func _on_unit_drag_ended(slot_index: int, screen_pos: Vector2) -> void:
	sell_zone_panel.modulate = Color(1.0, 1.0, 1.0, 0.95)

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
	# Character details panel written on a parchment scroll.
	inspector_panel = Control.new()
	inspector_panel.position = Vector2(426.0, 10.0)
	inspector_panel.size = Vector2(210.0, 280.0)
	inspector_panel.visible = false
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(inspector_panel)

	var scroll := TextureRect.new()
	scroll.texture = TEX_SCROLL
	scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll.stretch_mode = TextureRect.STRETCH_SCALE
	scroll.size = inspector_panel.size
	scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(scroll)

	var content := VBoxContainer.new()
	content.position = Vector2(34.0, 43.0)
	content.size = Vector2(145.0, 202.0)
	content.add_theme_constant_override("separation", 1)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(content)

	# Character image so the player knows who the details belong to
	inspector_image = TextureRect.new()
	inspector_image.custom_minimum_size = Vector2(145.0, 78.0)
	inspector_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspector_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspector_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inspector_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_image)

	inspector_title = Label.new()
	inspector_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_title.add_theme_font_size_override("font_size", 8)
	inspector_title.add_theme_color_override("font_color", Color(0.32, 0.13, 0.05))
	inspector_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_title)

	inspector_stats = Label.new()
	inspector_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_stats.add_theme_font_size_override("font_size", 7)
	inspector_stats.add_theme_color_override("font_color", Color(0.24, 0.13, 0.07))
	inspector_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_stats)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.position = Vector2(180.0, 6.0)
	close_btn.size = Vector2(22.0, 20.0)
	close_btn.add_theme_font_size_override("font_size", 8)
	var close_sb := StyleBoxFlat.new()
	close_sb.bg_color = Color(0.24, 0.13, 0.08, 0.92)
	close_sb.border_color = Color(0.74, 0.54, 0.24)
	close_sb.set_border_width_all(1)
	for state in ["normal", "hover", "pressed"]:
		close_btn.add_theme_stylebox_override(state, close_sb)
	close_btn.pressed.connect(_close_inspector)
	inspector_panel.add_child(close_btn)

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

	# Show the character image of the selected unit
	if unit.sprite and unit.sprite.texture:
		inspector_image.texture = unit.sprite.texture
	else:
		inspector_image.texture = _get_card_texture(card)

	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var skill: String = str(SUIT_INFO[card.suit]["skill"])
	var atk_spd := 1.0 / maxf(0.05, unit.attack_timer.wait_time)

	inspector_stats.text = (
		"LV.%d  %s  ROLE: %s\n" +
		"HP: %d/%d  ATK: %d\n" +
		"SPD: %.1f/s  RNG: %d  MOVE: %d\n" +
		"SKILL: %s"
	) % [
		card.rank, card.get_suit_symbol(),
		role,
		roundi(unit.hp), roundi(unit.max_hp),
		roundi(unit.attack_damage),
		atk_spd, roundi(unit.attack_range), roundi(unit.move_speed),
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

	for lbl in [$TopBar/WaveLabel, $TopBar/ChipsLabel, $TopBar/HandStatusLabel]:
		lbl.add_theme_font_size_override("font_size", 8)

	# Image buttons: card back for Draw, fuse card for Fusion. No text words.
	var icon_empty_sb := StyleBoxEmpty.new()
	var icon_hover_sb := StyleBoxFlat.new()
	icon_hover_sb.bg_color = Color(1.0, 0.9, 0.5, 0.14)
	icon_hover_sb.border_color = Color(1.0, 0.88, 0.4, 0.8)
	icon_hover_sb.set_border_width_all(1)

	# Draw button shows a stack of card backs that gets thinner as cards are drawn.
	draw_button.text = ""
	draw_button.icon = null
	draw_button.custom_minimum_size = Vector2(88.0, 112.0)
	draw_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(draw_button, icon_empty_sb, icon_hover_sb)
	draw_stack = Control.new()
	draw_stack.position = Vector2(2.0, 4.0)
	draw_stack.size = Vector2(84.0, 108.0)
	draw_stack.pivot_offset = Vector2(36.0, 48.0)
	draw_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_button.add_child(draw_stack)
	for i in range(4):
		var layer := TextureRect.new()
		layer.texture = TEX_DRAW_CARD
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_SCALE
		layer.size = Vector2(72.0, 96.0)
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.visible = false
		layer.z_index = -i
		draw_stack.add_child(layer)
		draw_layers.append(layer)

	fusion_button.text = ""
	fusion_button.icon = TEX_FUSE_BUTTON
	fusion_button.expand_icon = true
	fusion_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fusion_button.custom_minimum_size = Vector2(72.0, 96.0)
	fusion_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(fusion_button, icon_empty_sb, icon_hover_sb)

	# 1. Compact Start Wave button in TopBar
	start_wave_button = Button.new()
	start_wave_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	start_wave_button.add_theme_font_size_override("font_size", 8)
	start_wave_button.add_theme_stylebox_override("normal", panel_sb)
	start_wave_button.add_theme_stylebox_override("hover", panel_sb)
	start_wave_button.add_theme_color_override("font_color", Color(0.35, 1.0, 0.55))
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	$TopBar.add_child(start_wave_button)

	# 2. Drag-to-Sell Drop Zone in BottomBar uses the sell_card image
	sell_zone_panel = TextureRect.new()
	sell_zone_panel.texture = TEX_SELL_CARD
	sell_zone_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sell_zone_panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sell_zone_panel.custom_minimum_size = Vector2(112.0, 112.0)
	sell_zone_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sell_zone_panel.tooltip_text = "Drop a card or unit here to sell for 50% gold"
	sell_zone_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	sell_zone_panel.modulate = Color(1.0, 1.0, 1.0, 0.95)
	$BottomBar.add_child(sell_zone_panel)

	# Clear SELL label on the image so players know what it does
	var sell_lbl := Label.new()
	sell_lbl.text = "SELL"
	sell_lbl.position = Vector2(0.0, 94.0)
	sell_lbl.size = Vector2(112.0, 16.0)
	sell_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_lbl.add_theme_font_size_override("font_size", 9)
	sell_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4))
	sell_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03))
	sell_lbl.add_theme_constant_override("outline_size", 4)
	sell_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sell_zone_panel.add_child(sell_lbl)

	# Fit hand fan neatly inside the middle of the 640px bar
	hand_container.custom_minimum_size = Vector2(240, 86)
	hand_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	_setup_inspector_sidebar()
	_setup_stamina_bar()
	_setup_shop_sidebar()

func _setup_shop_sidebar() -> void:
	var panel_sb := _make_pixel_stylebox(TEX_PANEL, 4)

	# Sidebar shop button on the left edge under the TopBar
	shop_button = Button.new()
	shop_button.icon = TEX_SHOP_BUTTON
	shop_button.expand_icon = true
	shop_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shop_button.position = Vector2(4, 28)
	shop_button.size = Vector2(32, 32)
	shop_button.tooltip_text = "Shop"
	shop_button.add_theme_stylebox_override("normal", panel_sb)
	shop_button.add_theme_stylebox_override("hover", panel_sb)
	shop_button.add_theme_stylebox_override("pressed", panel_sb)
	shop_button.pressed.connect(_on_shop_button_pressed)
	add_child(shop_button)

	shop_panel = ShopPanelScript.new()
	shop_panel.setup(wave_spawner)
	add_child(shop_panel)

func _on_shop_button_pressed() -> void:
	if shop_panel.visible:
		shop_panel.close()
	else:
		shop_panel.open()

func _apply_icon_button_style(btn: Button, empty_sb: StyleBoxEmpty, hover_sb: StyleBoxFlat) -> void:
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("disabled", empty_sb)
	btn.add_theme_stylebox_override("focus", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)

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
	if prep_gallery:
		prep_gallery.visible = true
		_refresh_prep_gallery()
	draws_remaining = MAX_DRAWS_PER_WAVE
	board_manager.reset_units_to_pedestals()
	start_wave_button.disabled = false
	start_wave_button.text = "START WAVE %d" % next_wave
	sell_zone_panel.visible = true
	if shop_panel:
		shop_panel.close()
		shop_panel.refresh_for_round()
	_update_draw_button_text()
	_rebuild_hand_ui()

func _on_combat_phase_started(active_wave: int) -> void:
	is_prep_phase = false
	if prep_gallery:
		prep_gallery.visible = false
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
		# Smaller 22-card deck (ranks 2-6 plus 2 jokers) so the deck can run out
		# and the shuffle animation can show during a normal game.
		for rank in range(2, 7):
			var c := CardData.new()
			c.suit = suit
			c.rank = rank
			c.card_name = suit_names[suit]
			deck.append(c)

	for joker_name in ["Sun Joker", "Moon Joker"]:
		var joker := CardData.new()
		joker.is_joker = true
		joker.rank = 14
		joker.card_name = joker_name
		deck.append(joker)
	deck.shuffle()
	_deck_draw_count = 0

func _get_card_texture(card: CardData) -> Texture2D:
	if card == null:
		return null
	if card.is_joker:
		var joker_file := "joker_moon.png" if card.card_name.to_lower().contains("moon") else "joker_sun.png"
		return load(CARD_TEX_DIR + joker_file) as Texture2D
	var prefix: String = CARD_SUIT_PREFIX.get(card.suit, "wyvern")
	var suffix: String = CARD_RANK_SUFFIX.get(card.rank, str(card.rank))
	return load(CARD_TEX_DIR + "%s_%s.png" % [prefix, suffix]) as Texture2D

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
		_update_draw_button_text()
		_play_deck_shuffle(func(): _deal_one_card(free_draw))
		return

	_deal_one_card(free_draw)
	if free_draw:
		_deck_draw_count = 0
		_update_draw_stack()

func _deal_one_card(instant: bool = false) -> void:
	if hand.size() >= MAX_HAND_SIZE:
		return
	if deck.is_empty():
		_build_starter_deck()
	var card: CardData = deck.pop_back()
	_deck_draw_count += 1
	_update_draw_stack()

	if instant:
		hand.append(card)
		_update_draw_button_text()
		_rebuild_hand_ui()
		return

	var fly_card := TextureRect.new()
	fly_card.texture = TEX_DRAW_CARD
	fly_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fly_card.size = Vector2(66, 99)
	fly_card.pivot_offset = Vector2(33.0, 49.5)
	fly_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly_card.z_index = 90
	fly_card.global_position = draw_stack.global_position if is_instance_valid(draw_stack) else Vector2(40.0, 265.0)
	add_child(fly_card)

	var target_pos := hand_container.global_position + Vector2(hand_container.size.x * 0.5 - 33.0, -10.0)
	var front_tex := _get_card_texture(card)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(fly_card, "global_position", target_pos, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fly_card, "scale:x", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		if is_instance_valid(fly_card):
			fly_card.texture = front_tex
	)
	tw.tween_property(fly_card, "scale:x", 1.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		var final_local_pos := fly_card.global_position - hand_container.global_position if is_instance_valid(fly_card) else Vector2.ZERO
		if is_instance_valid(fly_card):
			fly_card.queue_free()
		hand.append(card)
		_append_single_card_node(card, final_local_pos)
		_update_draw_button_text()
		# Trigger deck shuffle animation only AFTER the card lands if the deck just hit 0
		if deck.is_empty():
			_play_deck_shuffle(Callable())
	)

func _append_single_card_node(card: CardData, start_local_pos: Vector2) -> void:
	var card_size := Vector2(66, 99)
	var card_node := TextureRect.new()
	card_node.texture = _get_card_texture(card)
	card_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_node.size = card_size
	card_node.custom_minimum_size = card_size
	card_node.position = start_local_pos
	card_node.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
	card_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_node.mouse_filter = Control.MOUSE_FILTER_STOP
	if card.evolution_tier >= 2 or card.is_joker:
		_attach_card_border_fx(card_node, card, card_size)
	hand_container.add_child(card_node)
	card_nodes.append(card_node)

	card_node.mouse_entered.connect(func():
		if _dragging_idx == -1:
			_hovered_idx = card_nodes.find(card_node)
	)
	card_node.mouse_exited.connect(func():
		if _dragging_idx == -1 and _hovered_idx == card_nodes.find(card_node):
			_hovered_idx = -1
	)
	card_node.gui_input.connect(_on_card_gui_input.bind(card_node))

func _update_draw_button_text() -> void:
	# The draw button is the card back image only, with no words on it.
	var enabled := is_prep_phase and draws_remaining > 0 and hand.size() < MAX_HAND_SIZE and not _shuffling
	draw_button.disabled = not enabled
	draw_button.modulate = Color.WHITE if enabled else Color(0.5, 0.5, 0.55, 0.9)
	draw_button.tooltip_text = "Draw a card (%dG)  [%d/%d left]" % [CARD_COST, draws_remaining, MAX_DRAWS_PER_WAVE]
	_update_draw_stack()

func _unhandled_input(event: InputEvent) -> void:
	if not is_prep_phase:
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_RIGHT:
		return
	if board_manager.is_selecting_fusion_target:
		return # Let board_manager handle RMB to cancel fusion selection

	var slot_idx := _find_pedestal_under(get_viewport().get_mouse_position())
	if slot_idx != -1 and board_manager.slot_cards[slot_idx] != null:
		var card := board_manager.slot_cards[slot_idx]
		card.exclude_from_fusion = not card.exclude_from_fusion
		AudioManager.play("ui_click", 0.05, -4.0)
		board_manager._refresh_board_state()
		_update_unit_rings()
		get_viewport().set_input_as_handled()

# --- SMOOTH FAN ANIMATION + DRAG-AND-DROP ---

func _rebuild_hand_ui() -> void:
	for child in hand_container.get_children():
		child.queue_free()
	card_nodes.clear()
	_hovered_idx = -1

	var card_size := Vector2(66, 99)

	for i in range(hand.size()):
		var card := hand[i]
		var card_node := TextureRect.new()
		card_node.texture = _get_card_texture(card)
		card_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_node.size = card_size
		card_node.custom_minimum_size = card_size
		card_node.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
		card_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card_node.mouse_filter = Control.MOUSE_FILTER_STOP
		if card.evolution_tier >= 2 or card.is_joker:
			_attach_card_border_fx(card_node, card, card_size)
		hand_container.add_child(card_node)
		card_nodes.append(card_node)

		card_node.mouse_entered.connect(func():
			if _dragging_idx == -1:
				_hovered_idx = card_nodes.find(card_node)
		)
		card_node.mouse_exited.connect(func():
			if _dragging_idx == -1 and _hovered_idx == card_nodes.find(card_node):
				_hovered_idx = -1
		)
		card_node.gui_input.connect(_on_card_gui_input.bind(card_node))

func _process(delta: float) -> void:
	var count := card_nodes.size()
	if count == 0:
		return

	var card_size := Vector2(66, 99)
	var center_x := hand_container.size.x * 0.5
	var base_y := -10.0      # Lift slightly higher so taller 99px cards sit comfortably in BottomBar
	var max_fan_deg := 12.0
	var spacing_x := 46.0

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

func _update_unit_rings() -> void:
	if board_manager == null:
		return
	var highlighted: Array = board_manager.current_hand_result.get("slot_indices", [])
	var is_fusing: bool = board_manager.is_selecting_fusion_target

	for i in range(board_manager.slot_units.size()):
		var unit := board_manager.slot_units[i] as BaseUnit
		var card := board_manager.slot_cards[i]
		if unit == null or not is_instance_valid(unit) or card == null:
			continue

		if card.exclude_from_fusion:
			unit.ring_state = "off"
		elif is_fusing and i in highlighted:
			unit.ring_state = "fusion"
		elif i in highlighted:
			unit.ring_state = "hand"
		else:
			unit.ring_state = "normal"

		unit.queue_redraw()
		unit._setup_rank_badge()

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
			panel.z_index = 100 # Float above the middle gallery while dragging
			AudioManager.play("ui_click", 0.04, -5.0)
		else:
			if _dragging_idx == idx:
				_finish_card_drag(idx)

	elif event is InputEventMouseMotion and _dragging_idx == idx:
		var mouse_pos := get_viewport().get_mouse_position()
		panel.global_position = mouse_pos - _drag_offset
		if panel.global_position.distance_to(_drag_start_pos) > 6.0:
			_did_drag_move = true

		# Live horizontal hand reordering while dragging inside the hand bar
		if mouse_pos.y >= ARENA_DROP_Y_LIMIT:
			_check_live_hand_reorder(idx, panel.global_position.x + panel.size.x * 0.5)

		# Highlight the middle gallery slot currently under the mouse cursor
		for i in range(gallery_slots.size()):
			var slot := gallery_slots[i]
			if slot.get_global_rect().has_point(mouse_pos):
				slot.modulate = Color(1.3, 1.3, 1.1)
			else:
				slot.modulate = Color.WHITE

		# Highlight Sell Zone when hovering over it
		if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
			sell_zone_panel.modulate = Color(1.5, 0.5, 0.5)
		else:
			sell_zone_panel.modulate = Color(1.0, 1.0, 1.0, 0.95)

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
	for slot in gallery_slots:
		slot.modulate = Color.WHITE
	var mouse_pos := get_viewport().get_mouse_position()
	_dragging_idx = -1
	_hovered_idx = -1
	sell_zone_panel.modulate = Color(1.0, 1.0, 1.0, 0.95)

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

	# 2. Dropped onto an occupied pedestal -> Swap this hand card with the deployed unit.
	if is_prep_phase and _did_drag_move and mouse_pos.y < ARENA_DROP_Y_LIMIT:
		var drop_slot := _find_pedestal_under(mouse_pos)
		if drop_slot != -1 and board_manager.slot_cards[drop_slot] != null:
			var old_card := board_manager.swap_card_with_slot(card, drop_slot)
			if old_card != null:
				hand[idx] = old_card
				AudioManager.play("card_flip", 0.04, -2.0)
				_update_draw_button_text()
				_rebuild_hand_ui()
				return

	# 3. Dropped onto Arena (above bottom HUD) OR simple click -> Summon onto nearest open pedestal!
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
# Returns the pedestal under a screen position (within a small radius), or -1.
func _find_pedestal_under(screen_pos: Vector2) -> int:
	if prep_gallery != null and prep_gallery.visible:
		for i in range(gallery_slots.size()):
			if gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
		return -1

	var world_pos := get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var best_slot := -1
	var best_dist := 30.0
	for i in range(board_manager.pedestal_markers.size()):
		var d := world_pos.distance_to(board_manager.pedestal_markers[i].global_position)
		if d < best_dist:
			best_dist = d
			best_slot = i
	return best_slot

func _find_nearest_open_pedestal(screen_pos: Vector2) -> int:
	if prep_gallery != null and prep_gallery.visible:
		# First check if the player dropped directly onto a specific empty gallery slot
		for i in range(gallery_slots.size()):
			if board_manager.slot_cards[i] == null and gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
		# Otherwise pick the closest empty gallery slot horizontally (or first open slot on a simple click)
		var best_slot := -1
		var best_dist := INF
		for i in range(gallery_slots.size()):
			if board_manager.slot_cards[i] == null:
				var slot_center := gallery_slots[i].get_global_rect().get_center()
				var d := screen_pos.distance_to(slot_center)
				if d < best_dist:
					best_dist = d
					best_slot = i
		return best_slot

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
	if _shuffling:
		return
	_draw_one_card(false)

func _update_draw_stack() -> void:
	if draw_stack == null or not is_instance_valid(draw_stack):
		return
	var layers := 0
	if not deck.is_empty():
		# 4 layers max; one layer drops every 3 cards drawn.
		layers = clampi(4 - int(_deck_draw_count / 3), 1, 4)
	for i in range(draw_layers.size()):
		var layer := draw_layers[i]
		if layer == null or not is_instance_valid(layer):
			continue
		layer.visible = i < layers
		if i < layers:
			layer.position = Vector2(i * 1.6, i * 1.6)
			layer.rotation_degrees = 0.0
			layer.modulate = Color.WHITE

func _play_deck_shuffle(on_done: Callable) -> void:
	if _shuffling:
		return
	_shuffling = true
	_build_starter_deck()
	if _deck_anim_tween and _deck_anim_tween.is_valid():
		_deck_anim_tween.kill()
	draw_stack.rotation_degrees = 0.0
	# Stack is empty now; new cards drop in one by one, bottom to top.
	for i in range(draw_layers.size()):
		var layer := draw_layers[i]
		layer.visible = false
		layer.rotation_degrees = 0.0
		layer.modulate = Color.WHITE
		layer.position = Vector2(i * 1.6, i * 1.6 - 28.0)
	_deck_anim_tween = create_tween()
	for i in range(draw_layers.size() - 1, -1, -1):
		var layer := draw_layers[i]
		var home := Vector2(i * 1.6, i * 1.6)
		_deck_anim_tween.tween_callback(func(): layer.visible = true)
		layer.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_deck_anim_tween.tween_property(layer, "modulate:a", 1.0, 0.08)
		_deck_anim_tween.parallel().tween_property(layer, "position", home, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_deck_anim_tween.tween_interval(0.04)
	_deck_anim_tween.tween_callback(func():
		for layer in draw_layers:
			layer.modulate = Color.WHITE
		_shuffling = false
		_update_draw_stack()
		if on_done.is_valid():
			on_done.call()
	)

func _on_fusion_pressed() -> void:
	if not is_prep_phase:
		hand_status_label.text = "FUSE BETWEEN WAVES!"
		return
	board_manager.begin_fusion_selection()

func _on_hand_evaluated(result: Dictionary) -> void:
	var hand_name: String = result["name"]
	hand_status_label.text = "BOARD: " + hand_name
	fusion_button.disabled = (result["hand_type"] == PokerEvaluator.HandType.NONE) or (not is_prep_phase)
	fusion_button.modulate = Color(1.15, 1.1, 0.75) if not fusion_button.disabled else Color(0.5, 0.5, 0.55, 0.9)
	_update_unit_rings()

func _on_merge_executed(hand_name: String) -> void:
	hand_status_label.text = "FUSED: " + hand_name + "!"
	_update_unit_rings()
