# res://scripts/ui/CombatHUD.gd
extends CanvasLayer

const CARD_COST := 10
const MAX_DRAWS_PER_WAVE := 3
const MAX_HAND_SIZE := 5
const ARENA_DROP_Y_LIMIT := 404.0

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
const TEX_SHOP_BUTTON := preload("res://assets/sprites/shop/shop_buttonV2.png")
const TEX_CODEX_BUTTON := preload("res://assets/sprites/HUD/scroll.png")
const TEX_DRAW_CARD := preload("res://assets/sprites/HUD/HUD_deck.png")
const TEX_FUSE_BUTTON := preload("res://assets/sprites/HUD/fuse_button.png")
const TEX_SELL_CARD := preload("res://assets/sprites/HUD/sell_card.png")
const TEX_SCROLL := preload("res://assets/sprites/HUD/scroll.png")
const TEX_TABLE := preload("res://assets/sprites/HUD/table.png")
const TEX_HUD_MERGE := preload("res://assets/sprites/HUD/HUD_merge.png")
const TEX_HUD_SELL := preload("res://assets/sprites/HUD/HUD_sell.png")
const TEX_HUD_DECK := preload("res://assets/sprites/HUD/HUD_card.png")
const TEX_HUD_CARD := preload("res://assets/sprites/HUD/HUD_card.png")
const TEX_HUD_FRAME := preload("res://assets/sprites/shop/HUD.png")
const FONT_HUD := preload("res://assets/fonts/medieval-pixel.ttf")

const HUD_WAVE_RECT := Rect2(15, 4, 94, 19)
const HUD_GOLD_RECT := Rect2(146, 4, 88, 19)
const HUD_BOARD_RECT := Rect2(251, 44, 151, 19)
const HUD_STAMINA_RECT := Rect2(563, 45, 155, 16)
const HUD_START_RECT := Rect2(430, 6, 106, 92)
const HUD_SHOP_RECT := Rect2(0, 128, 72, 72)
const HUD_CODEX_RECT := Rect2(888, 128, 72, 72)

const TABLE_SCREEN_X := 131.7
const TABLE_SCREEN_W := 695.9
const TABLE_SCREEN_BOTTOM := 540.0

const TABLE_NATIVE := Vector2(1344.0, 756.0)
const TABLE_CARD_QUAD := [Vector2(167, 567), Vector2(252, 567), Vector2(214, 635), Vector2(120, 635)]
const TABLE_MERGE_QUAD := [Vector2(949, 561), Vector2(1028, 561), Vector2(1069, 639), Vector2(976, 643)]
const TABLE_SELL_QUAD := [Vector2(1076, 556), Vector2(1177, 557), Vector2(1234, 640), Vector2(1122, 642)]
const DECK_SRC_QUAD := [Vector2(106, 64), Vector2(322, 69), Vector2(250, 290), Vector2(5, 283)]
const SELL_IDLE_MOD := Color(1.0, 1.0, 1.0, 0.0)
const SELL_HOVER_MOD := Color(1.7, 0.2, 0.15, 0.6)
const MERGE_LIT_COLOR := Color(1.0, 0.82, 0.3, 0.32)
const MERGE_HOVER_COLOR := Color(1.0, 0.92, 0.5, 0.6)
const QUAD_SHADER_CODE := """
shader_type canvas_item;

uniform vec3 h0;
uniform vec3 h1;
uniform vec3 h2;
uniform vec2 node_size;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec2 px = UV * node_size;
	vec3 q = px.x * h0 + px.y * h1 + h2;
	if (q.z <= 0.0001) {
		discard;
	}
	vec2 st = q.xy / q.z;
	if (st.x < 0.0 || st.x > 1.0 || st.y < 0.0 || st.y > 1.0) {
		discard;
	}
	COLOR = texture(TEXTURE, st) * v_mod;
}
"""
const ShopPanelScript := preload("res://scripts/ui/ShopPanel.gd")
const CodexPanelScript := preload("res://scripts/ui/CodexPanel.gd")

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
var codex_button: Button
var codex_panel: Control
var codex_stats := {
	"waves_cleared": 0,
	"units_summoned": 0,
	"fusions": 0,
	"cards_drawn": 0,
	"cards_sold": 0,
	"gold_peak": 0,
	"best_hand": "No Hand",
	"best_hand_type": -1,
	"hand_counts": {},
}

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

var draw_stack: Control
var draw_layers: Array[TextureRect] = []
var _deck_anim_tween: Tween
var _shuffling: bool = false
var _deck_draw_count: int = 0
var _pending_draws: int = 0
var _shuffle_on_table_in: bool = false
var _card_mat: ShaderMaterial
var _card_box_size: Vector2 = Vector2.ZERO
var _shuffle_cards: Array[TextureRect] = []

var prep_gallery: Control
var gallery_slots: Array[PanelContainer] = []
const GALLERY_SLOT_COUNT := 5

var table_rect: TextureRect
var table_tween: Tween
var merge_hover: TextureRect
var _quad_shader: Shader
var _white_tex: ImageTexture

var hud_frame: TextureRect
var _orb_dim: ColorRect
var _table_offset: Vector2 = Vector2.ZERO
var _table_home: Vector2 = Vector2.ZERO
var _draw_home: Vector2 = Vector2.ZERO
var _fusion_home: Vector2 = Vector2.ZERO
var _sell_home: Vector2 = Vector2.ZERO

func _ready() -> void:
	_setup_extra_ui()
	_build_starter_deck()
	if "--mergeshot" in OS.get_cmdline_user_args():
		var shot_script = load("res://_tmp_merge_shot.gd")
		if shot_script != null:
			var sh = shot_script.new()
			sh.hud = self
			add_child(sh)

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
	wave_spawner.chips_changed.connect(func(c):
		chips_label.text = "GOLD: %d" % c
		codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), c)
	)
	wave_spawner.wave_cleared.connect(func(w: int):
		codex_stats["waves_cleared"] = maxi(int(codex_stats["waves_cleared"]), w)
	)
	chips_label.text = "GOLD: %d" % wave_spawner.chips
	codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), wave_spawner.chips)
	wave_spawner.prep_phase_started.connect(_on_prep_phase_started)
	wave_spawner.combat_phase_started.connect(_on_combat_phase_started)

	fusion_button.disabled = true
	fusion_button.modulate = Color(0.5, 0.5, 0.55, 0.9)
	for i in range(MAX_HAND_SIZE):
		_draw_one_card(true)
	_on_prep_phase_started.call_deferred(1)

func _setup_stamina_bar() -> void:
	var container := Control.new()
	container.position = Vector2(HUD_STAMINA_RECT.position.x + 3.0, HUD_STAMINA_RECT.position.y + 2.0)
	container.size = Vector2(HUD_STAMINA_RECT.size.x - 6.0, HUD_STAMINA_RECT.size.y - 4.0)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.z_index = 5
	add_child(container)

	stamina_bar = ProgressBar.new()
	stamina_bar.size = container.size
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

	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.90, 0.46))
	grad.set_color(1, Color(0.84, 0.50, 0.10))
	grad.add_point(0.5, Color(0.97, 0.71, 0.21))
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 4
	grad_tex.height = 32
	grad_tex.fill_from = Vector2(0.0, 0.0)
	grad_tex.fill_to = Vector2(0.0, 1.0)
	var fill_sb := StyleBoxTexture.new()
	fill_sb.texture = grad_tex
	stamina_bar.add_theme_stylebox_override("background", bg_sb)
	stamina_bar.add_theme_stylebox_override("fill", fill_sb)
	container.add_child(stamina_bar)

	stamina_label = Label.new()
	stamina_label.size = container.size
	stamina_label.text = "STAM 100/100"
	stamina_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamina_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamina_label.add_theme_font_override("font", FONT_HUD)
	stamina_label.add_theme_font_size_override("font_size", 10)
	stamina_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.90))
	stamina_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	stamina_label.add_theme_constant_override("outline_size", 2)
	stamina_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(stamina_label)

func _setup_prep_gallery() -> void:
	prep_gallery = Control.new()
	prep_gallery.position = Vector2(120.0, 84.0)
	prep_gallery.size = Vector2(720.0, 258.0)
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
		slot_panel.custom_minimum_size = Vector2(132.0, 240.0)
		slot_panel.size = Vector2(132.0, 240.0)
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
		title.custom_minimum_size = Vector2(120.0, 30.0)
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
		sprite_rect.custom_minimum_size = Vector2(108.0, 108.0)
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

	var top_lbl := Label.new()
	top_lbl.text = "%s\n%s" % [card.get_rank_label(), card.get_suit_symbol()] if not card.is_joker else "J\n★"
	top_lbl.position = Vector2(6.0, 4.0)
	top_lbl.add_theme_font_size_override("font_size", 9)
	top_lbl.add_theme_color_override("font_color", ink_col)
	top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_lbl)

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
		_apply_card_border_params(mat, card)
		border_fx.material = mat
		panel.add_child(border_fx)

	return panel


func _apply_card_border_params(mat: ShaderMaterial, card: CardData) -> void:
	var b_col := Color(0.25, 0.85, 1.0, 1.0)
	var b_col_b := Color(0.85, 0.25, 1.0, 1.0)
	var s_col := Color(0.8, 0.98, 1.0, 1.0)
	var speed := 2.0
	var mode := 0

	var hand_rank: int = card.highest_fusion_hand
	if hand_rank == 0:
		match card.ascended_form:
			CardData.AscendedForm.ROYAL_MONARCH: hand_rank = PokerEvaluator.HandType.ROYAL_FLUSH
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: hand_rank = PokerEvaluator.HandType.STRAIGHT_FLUSH
			CardData.AscendedForm.FULL_HOUSE_PARAGON: hand_rank = PokerEvaluator.HandType.FULL_HOUSE
			CardData.AscendedForm.GREATER_FLUSH: hand_rank = PokerEvaluator.HandType.FLUSH
			CardData.AscendedForm.STRAIGHT_AVATAR: hand_rank = PokerEvaluator.HandType.STRAIGHT
			_:
				if card.evolution_tier >= 7: hand_rank = PokerEvaluator.HandType.ROYAL_FLUSH
				elif card.evolution_tier == 6: hand_rank = PokerEvaluator.HandType.STRAIGHT_FLUSH
				elif card.evolution_tier == 5: hand_rank = PokerEvaluator.HandType.FOUR_OF_A_KIND
				elif card.evolution_tier == 4: hand_rank = PokerEvaluator.HandType.THREE_OF_A_KIND
				elif card.evolution_tier == 3: hand_rank = PokerEvaluator.HandType.TWO_PAIR
				elif card.evolution_tier == 2: hand_rank = PokerEvaluator.HandType.PAIR

	if hand_rank == PokerEvaluator.HandType.ROYAL_FLUSH or card.ascended_form == CardData.AscendedForm.ROYAL_MONARCH or card.evolution_tier >= 7:
		b_col = Color(1.0, 0.3, 0.4, 1.0)
		s_col = Color(1.0, 0.98, 0.85, 1.0)
		speed = 4.0
		mode = 2
	elif hand_rank == PokerEvaluator.HandType.STRAIGHT_FLUSH or card.ascended_form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN or card.evolution_tier == 6:
		b_col = Color(0.22, 0.92, 1.0, 1.0)
		b_col_b = Color(0.88, 0.28, 1.0, 1.0)
		s_col = Color(0.92, 0.96, 1.0, 1.0)
		speed = 3.2
		mode = 1
	elif hand_rank == PokerEvaluator.HandType.FOUR_OF_A_KIND or card.evolution_tier == 5:
		b_col = Color(1.0, 0.48, 0.14, 1.0)
		s_col = Color(1.0, 0.92, 0.65, 1.0)
		speed = 3.0
	elif hand_rank == PokerEvaluator.HandType.FULL_HOUSE or card.ascended_form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		b_col = Color(1.0, 0.26, 0.56, 1.0)
		s_col = Color(1.0, 0.84, 0.94, 1.0)
		speed = 2.8
	elif hand_rank == PokerEvaluator.HandType.FLUSH or card.ascended_form == CardData.AscendedForm.GREATER_FLUSH:
		b_col = Color(0.76, 0.34, 1.0, 1.0)
		s_col = Color(0.95, 0.82, 1.0, 1.0)
		speed = 2.8
	elif hand_rank == PokerEvaluator.HandType.STRAIGHT or card.ascended_form == CardData.AscendedForm.STRAIGHT_AVATAR or hand_rank == PokerEvaluator.HandType.TWO_PAIR or card.evolution_tier == 3:
		b_col = Color(1.0, 0.82, 0.2, 1.0)
		s_col = Color(1.0, 0.97, 0.75, 1.0)
		speed = 2.4
	elif hand_rank == PokerEvaluator.HandType.THREE_OF_A_KIND or card.evolution_tier == 4:
		b_col = Color(0.28, 0.94, 0.56, 1.0)
		s_col = Color(0.85, 1.0, 0.9, 1.0)
		speed = 2.6
	elif card.is_joker:
		b_col = Color(0.75, 0.35, 1.0, 1.0)
		s_col = Color(1.0, 0.95, 0.6, 1.0)
		speed = 2.6

	mat.set_shader_parameter("border_color", b_col)
	mat.set_shader_parameter("border_color_b", b_col_b)
	mat.set_shader_parameter("shimmer_color", s_col)
	mat.set_shader_parameter("shimmer_speed", speed)
	mat.set_shader_parameter("border_mode", mode)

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
					for i in range(gallery_slots.size()):
						if gallery_slots[i].get_global_rect().has_point(mouse_pos):
							board_manager.swap_board_slots(from_slot, i)
							_refresh_prep_gallery()
							return
				else:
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
	_apply_card_border_params(mat, card)
	border_fx.material = mat
	card_node.add_child(border_fx)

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
				sb.border_color = Color(0.42, 0.42, 0.48, 0.85)
			elif is_fusing and i in highlighted:
				sb.border_color = Color(0.3, 1.0, 0.9)
			elif i in highlighted:
				sb.border_color = Color(1.0, 0.82, 0.25)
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
		sell_zone_panel.modulate = SELL_HOVER_MOD

func _on_unit_drag_ended(slot_index: int, screen_pos: Vector2) -> void:
	sell_zone_panel.modulate = SELL_IDLE_MOD

	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return

	if sell_zone_panel.get_global_rect().has_point(screen_pos):
		var refund := board_manager.sell_unit_from_slot(slot_index)
		if refund > 0:
			wave_spawner.add_chips(refund)
			AudioManager.play("coin_pickup", 0.05, -2.0)
			if _selected_slot == slot_index:
				_close_inspector()
		return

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
	inspector_panel = Control.new()
	inspector_panel.position = Vector2(639.0, 15.0)
	inspector_panel.size = Vector2(315.0, 420.0)
	inspector_panel.visible = false
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	inspector_panel.z_index = 20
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
	content.position = Vector2(51.0, 64.5)
	content.size = Vector2(217.5, 303.0)
	content.add_theme_constant_override("separation", 1)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(content)

	inspector_image = TextureRect.new()
	inspector_image.custom_minimum_size = Vector2(217.5, 90.0)
	inspector_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspector_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspector_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inspector_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_image)

	inspector_title = Label.new()
	inspector_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_title.add_theme_font_size_override("font_size", 7)
	inspector_title.add_theme_color_override("font_color", Color(0.32, 0.13, 0.05))
	inspector_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_title)

	inspector_stats = Label.new()
	inspector_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_stats.add_theme_font_size_override("font_size", 6)
	inspector_stats.add_theme_color_override("font_color", Color(0.24, 0.13, 0.07))
	inspector_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_stats)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.position = Vector2(270.0, 9.0)
	close_btn.size = Vector2(33.0, 30.0)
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

	if unit.sprite and unit.sprite.texture:
		inspector_image.texture = unit.sprite.texture
	else:
		inspector_image.texture = _get_card_texture(card)

	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var skill: String = BaseUnit.get_card_skill_name(card)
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

	var icon_empty_sb := StyleBoxEmpty.new()
	var icon_hover_sb := StyleBoxEmpty.new()

	draw_button.text = ""
	draw_button.icon = null
	draw_button.custom_minimum_size = Vector2(132.0, 168.0)
	draw_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(draw_button, icon_empty_sb, icon_hover_sb)
	draw_stack = Control.new()
	draw_stack.position = Vector2(3.0, 6.0)
	draw_stack.size = Vector2(126.0, 162.0)
	draw_stack.pivot_offset = Vector2(36.0, 48.0)
	draw_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_button.add_child(draw_stack)
	for i in range(1):
		var layer := TextureRect.new()
		layer.texture = TEX_HUD_DECK
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_SCALE
		layer.size = Vector2(108.0, 144.0)
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.visible = false
		layer.z_index = -i
		draw_stack.add_child(layer)
		draw_layers.append(layer)

	fusion_button.text = ""
	fusion_button.icon = null
	fusion_button.expand_icon = false
	fusion_button.custom_minimum_size = Vector2(108.0, 144.0)
	fusion_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(fusion_button, icon_empty_sb, icon_empty_sb)
	fusion_button.mouse_filter = Control.MOUSE_FILTER_PASS
	fusion_button.visible = true

	start_wave_button = Button.new()
	start_wave_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	start_wave_button.add_theme_font_size_override("font_size", 8)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	$TopBar.add_child(start_wave_button)
	
	sell_zone_panel = TextureRect.new()
	sell_zone_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sell_zone_panel.stretch_mode = TextureRect.STRETCH_SCALE
	sell_zone_panel.custom_minimum_size = Vector2(168.0, 168.0)
	sell_zone_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sell_zone_panel.tooltip_text = "Drop a card or unit here to sell for 50% gold"
	sell_zone_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	sell_zone_panel.modulate = SELL_IDLE_MOD
	sell_zone_panel.mouse_entered.connect(func(): sell_zone_panel.modulate = SELL_HOVER_MOD)
	sell_zone_panel.mouse_exited.connect(func():
		if _dragging_idx == -1:
			sell_zone_panel.modulate = SELL_IDLE_MOD
	)
	add_child(sell_zone_panel)

	var sell_lbl := Label.new()
	sell_lbl.text = ""
	sell_lbl.position = Vector2(0.0, 141.0)
	sell_lbl.size = Vector2(168.0, 24.0)
	sell_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_lbl.add_theme_font_size_override("font_size", 9)
	sell_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4))
	sell_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03))
	sell_lbl.add_theme_constant_override("outline_size", 4)
	sell_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sell_zone_panel.add_child(sell_lbl)

	hand_container.custom_minimum_size = Vector2(360, 129)
	hand_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand_container.z_index = 5

	_setup_inspector_sidebar()
	_setup_stamina_bar()
	_setup_table()
	_place_table_integrations()
	_setup_shop_sidebar()
	_setup_codex_sidebar()
	_setup_hud_frame()
	if table_rect and is_instance_valid(table_rect) and hud_frame and is_instance_valid(hud_frame):
		move_child(table_rect, hud_frame.get_index() + 1)

func _setup_hud_frame() -> void:
	hud_frame = TextureRect.new()
	hud_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_frame.texture = TEX_HUD_FRAME
	hud_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hud_frame.stretch_mode = TextureRect.STRETCH_SCALE
	hud_frame.position = Vector2.ZERO
	hud_frame.size = Vector2(960.0, 540.0)
	hud_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hud_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_frame.z_index = 0
	add_child(hud_frame)

	$TopBar.visible = false
	_place_label_in_rect(wave_label, HUD_WAVE_RECT, 12, Color(1.0, 0.93, 0.78))
	_place_label_in_rect(chips_label, HUD_GOLD_RECT, 12, Color(1.0, 0.86, 0.4))
	_place_label_in_rect(hand_status_label, HUD_BOARD_RECT, 11, Color(0.96, 0.9, 0.8))
	hand_status_label.clip_text = true
	hand_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	if hand_container.get_parent() != self:
		hand_container.reparent(self)
	hand_container.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hand_container.position = Vector2(300.0, 451.0)
	hand_container.size = Vector2(360.0, 148.0)
	hand_container.custom_minimum_size = Vector2(360.0, 148.0)
	hand_container.z_index = 5

	if start_wave_button.get_parent() != self:
		start_wave_button.reparent(self)
	start_wave_button.position = HUD_START_RECT.position
	start_wave_button.size = HUD_START_RECT.size
	start_wave_button.custom_minimum_size = HUD_START_RECT.size
	start_wave_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var orb_empty := StyleBoxEmpty.new()
	for state in ["normal", "pressed", "focus", "disabled", "hover"]:
		start_wave_button.add_theme_stylebox_override(state, orb_empty)
	_orb_dim = ColorRect.new()
	_orb_dim.position = Vector2.ZERO
	_orb_dim.size = HUD_START_RECT.size
	_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)
	_orb_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_wave_button.add_child(_orb_dim)
	start_wave_button.mouse_entered.connect(func():
		pass
	)
	start_wave_button.mouse_exited.connect(func():
		pass
	)

	shop_button.position = HUD_SHOP_RECT.position
	shop_button.size = HUD_SHOP_RECT.size
	shop_button.icon = TEX_SHOP_BUTTON
	shop_button.expand_icon = true
	shop_button.text = ""
	shop_button.focus_mode = Control.FOCUS_NONE
	shop_button.pivot_offset = HUD_SHOP_RECT.size * 0.5
	shop_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shop_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shop_button.mouse_entered.connect(func(): _tween_button_scale(shop_button, 1.07))
	shop_button.mouse_exited.connect(func(): _tween_button_scale(shop_button, 1.0))

func _place_label_in_rect(lbl: Label, rect: Rect2, font_size: int, color: Color) -> void:
	if lbl.get_parent() != self:
		lbl.reparent(self)
	lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lbl.position = rect.position
	lbl.size = rect.size
	lbl.custom_minimum_size = Vector2.ZERO
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _setup_table() -> void:
	table_rect = TextureRect.new()
	table_rect.texture = TEX_TABLE
	table_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	table_rect.stretch_mode = TextureRect.STRETCH_SCALE
	var table_w := TABLE_SCREEN_W
	var table_h := table_w * (TABLE_NATIVE.y / TABLE_NATIVE.x)
	_table_home = Vector2(TABLE_SCREEN_X, TABLE_SCREEN_BOTTOM - table_h)
	table_rect.size = Vector2(table_w, table_h)
	table_rect.position = _table_home + Vector2(0.0, 540.0)
	table_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	table_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table_rect.z_index = 0
	table_rect.visible = true
	add_child(table_rect)
	_table_offset = Vector2(0.0, 540.0)

func _quad_to_screen(quad: Array, f: float, origin: Vector2 = Vector2.ZERO) -> Array:
	var out: Array = []
	for p in quad:
		out.append(Vector2(p.x, p.y) * f + origin)
	return out

func _quad_bbox(pts: Array) -> Rect2:
	var min_p: Vector2 = pts[0]
	var max_p: Vector2 = pts[0]
	for p in pts:
		min_p = Vector2(minf(min_p.x, p.x), minf(min_p.y, p.y))
		max_p = Vector2(maxf(max_p.x, p.x), maxf(max_p.y, p.y))
	return Rect2(min_p, max_p - min_p)

func _set_quad_control(ctrl: Control, quad: Array, f: float, origin: Vector2 = Vector2.ZERO) -> void:
	var box := _quad_bbox(_quad_to_screen(quad, f, origin))
	ctrl.rotation = 0.0
	ctrl.position = box.position
	ctrl.size = box.size
	ctrl.custom_minimum_size = box.size
	ctrl.pivot_offset = box.size * 0.5

func _get_quad_shader() -> Shader:
	if _quad_shader == null:
		_quad_shader = Shader.new()
		_quad_shader.code = QUAD_SHADER_CODE
	return _quad_shader

func _make_quad_material(pts: Array, origin: Vector2, node_size: Vector2) -> ShaderMaterial:
	var local: Array = []
	for p in pts:
		local.append(p - origin)
	var h := _homography_from_unit_square(local[0], local[1], local[2], local[3])
	var mat := ShaderMaterial.new()
	mat.shader = _get_quad_shader()
	var inv := _invert_3x3(h)
	mat.set_shader_parameter("h0", Vector3(inv[0], inv[1], inv[2]))
	mat.set_shader_parameter("h1", Vector3(inv[3], inv[4], inv[5]))
	mat.set_shader_parameter("h2", Vector3(inv[6], inv[7], inv[8]))
	mat.set_shader_parameter("node_size", node_size)
	return mat

func _homography_from_unit_square(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2) -> Array:
	var dx1 := p1.x - p2.x
	var dx2 := p3.x - p2.x
	var dx3 := p0.x - p1.x + p2.x - p3.x
	var dy1 := p1.y - p2.y
	var dy2 := p3.y - p2.y
	var dy3 := p0.y - p1.y + p2.y - p3.y
	var a: float
	var b: float
	var c: float
	var d: float
	var e: float
	var f: float
	var g := 0.0
	var h := 0.0
	if absf(dx3) < 0.00001 and absf(dy3) < 0.00001:
		a = p1.x - p0.x
		b = p3.x - p0.x
		c = p0.x
		d = p1.y - p0.y
		e = p3.y - p0.y
		f = p0.y
	else:
		var det := dx1 * dy2 - dx2 * dy1
		g = (dx3 * dy2 - dx2 * dy3) / det
		h = (dx1 * dy3 - dx3 * dy1) / det
		a = p1.x - p0.x + g * p1.x
		b = p3.x - p0.x + h * p3.x
		c = p0.x
		d = p1.y - p0.y + g * p1.y
		e = p3.y - p0.y + h * p3.y
		f = p0.y
	return [a, d, g, b, e, h, c, f, 1.0]

func _invert_3x3(m: Array) -> Array:
	var m00: float = m[0]
	var m01: float = m[3]
	var m02: float = m[6]
	var m10: float = m[1]
	var m11: float = m[4]
	var m12: float = m[7]
	var m20: float = m[2]
	var m21: float = m[5]
	var m22: float = m[8]
	var det := m00 * (m11 * m22 - m12 * m21) - m01 * (m10 * m22 - m12 * m20) + m02 * (m10 * m21 - m11 * m20)
	if absf(det) < 0.0000001:
		det = 0.0000001
	var i00 := (m11 * m22 - m12 * m21) / det
	var i01 := -(m01 * m22 - m02 * m21) / det
	var i02 := (m01 * m12 - m02 * m11) / det
	var i10 := -(m10 * m22 - m12 * m20) / det
	var i11 := (m00 * m22 - m02 * m20) / det
	var i12 := -(m00 * m12 - m02 * m10) / det
	var i20 := (m10 * m21 - m11 * m20) / det
	var i21 := -(m00 * m21 - m01 * m20) / det
	var i22 := (m00 * m11 - m01 * m10) / det
	return [i00, i10, i20, i01, i11, i21, i02, i12, i22]

func _mul_3x3(a: Array, b: Array) -> Array:
	var out: Array = []
	for col in range(3):
		for row in range(3):
			var v := 0.0
			for k in range(3):
				v += float(a[k * 3 + row]) * float(b[col * 3 + k])
			out.append(v)
	return out

func _apply_h(m: Array, p: Vector2) -> Vector2:
	var x: float = m[0] * p.x + m[3] * p.y + m[6]
	var y: float = m[1] * p.x + m[4] * p.y + m[7]
	var w: float = m[2] * p.x + m[5] * p.y + m[8]
	if absf(w) < 0.00001:
		w = 0.00001
	return Vector2(x / w, y / w)

func _place_table_integrations() -> void:
	var f := table_rect.size.x / TABLE_NATIVE.x
	var origin := _table_home
	if draw_button.get_parent() != self:
		draw_button.reparent(self)
	if fusion_button.get_parent() != self:
		fusion_button.reparent(self)
	if sell_zone_panel.get_parent() != self:
		sell_zone_panel.reparent(self)
	draw_button.z_index = 1
	fusion_button.z_index = 1
	sell_zone_panel.z_index = 1

	if _white_tex == null:
		var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white_tex = ImageTexture.create_from_image(img)

	var slot_pts := _quad_to_screen(TABLE_CARD_QUAD, f, origin)
	var deck_size := Vector2(TEX_HUD_DECK.get_width(), TEX_HUD_DECK.get_height())
	var h_tf := _homography_from_unit_square(DECK_SRC_QUAD[0], DECK_SRC_QUAD[1], DECK_SRC_QUAD[2], DECK_SRC_QUAD[3])
	var h_slot := _homography_from_unit_square(slot_pts[0], slot_pts[1], slot_pts[2], slot_pts[3])
	var tex_to_screen := _mul_3x3(h_slot, _invert_3x3(h_tf))
	var card_pts := [
		_apply_h(tex_to_screen, Vector2(0, 0)),
		_apply_h(tex_to_screen, Vector2(deck_size.x, 0)),
		_apply_h(tex_to_screen, Vector2(deck_size.x, deck_size.y)),
		_apply_h(tex_to_screen, Vector2(0, deck_size.y)),
	]
	var card_box := _quad_bbox(card_pts)
	var card_mat := _make_quad_material(card_pts, card_box.position, card_box.size)
	_card_mat = card_mat
	_card_box_size = card_box.size
	_draw_home = card_box.position
	draw_button.position = _draw_home
	draw_button.size = card_box.size
	draw_button.custom_minimum_size = card_box.size
	draw_button.pivot_offset = card_box.size * 0.5
	draw_button.rotation = 0.0
	draw_button.clip_contents = false
	draw_stack.position = Vector2.ZERO
	draw_stack.size = card_box.size
	draw_stack.pivot_offset = card_box.size * 0.5
	draw_stack.rotation = 0.0
	draw_stack.clip_contents = false
	for layer in draw_layers:
		layer.position = Vector2.ZERO
		layer.size = card_box.size
		layer.material = card_mat

	_set_quad_control(fusion_button, TABLE_MERGE_QUAD, f, origin)
	_fusion_home = fusion_button.position
	if merge_hover == null or not is_instance_valid(merge_hover):
		merge_hover = TextureRect.new()
		merge_hover.texture = _white_tex
		merge_hover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		merge_hover.stretch_mode = TextureRect.STRETCH_SCALE
		merge_hover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		merge_hover.modulate = MERGE_LIT_COLOR
		merge_hover.visible = false
		fusion_button.add_child(merge_hover)
		fusion_button.mouse_entered.connect(func():
			merge_hover.modulate = MERGE_HOVER_COLOR
			merge_hover.visible = not fusion_button.disabled
		)
		fusion_button.mouse_exited.connect(func():
			merge_hover.modulate = MERGE_LIT_COLOR
			merge_hover.visible = not fusion_button.disabled
		)
	merge_hover.position = Vector2.ZERO
	merge_hover.size = fusion_button.size
	merge_hover.material = _make_quad_material(_quad_to_screen(TABLE_MERGE_QUAD, f, origin), fusion_button.position, fusion_button.size)

	sell_zone_panel.texture = _white_tex
	_set_quad_control(sell_zone_panel, TABLE_SELL_QUAD, f, origin)
	_sell_home = sell_zone_panel.position
	sell_zone_panel.modulate = SELL_IDLE_MOD
	var sell_pts := _quad_to_screen(TABLE_SELL_QUAD, f, origin)
	sell_zone_panel.material = _make_quad_material(sell_pts, sell_zone_panel.position, sell_zone_panel.size)
	for child in sell_zone_panel.get_children():
		if child is Label:
			child.position = Vector2.ZERO
			child.size = sell_zone_panel.size

func _setup_shop_sidebar() -> void:
	var panel_sb := _make_pixel_stylebox(TEX_PANEL, 4)

	shop_button = Button.new()
	shop_button.z_index = 100
	shop_button.icon = TEX_SHOP_BUTTON
	shop_button.expand_icon = true
	shop_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shop_button.position = Vector2(0, 0)
	shop_button.size = Vector2(0, 0)
	shop_button.tooltip_text = "Shop"
	var shop_empty_sb := StyleBoxEmpty.new()
	shop_button.add_theme_stylebox_override("normal", shop_empty_sb)
	shop_button.add_theme_stylebox_override("hover", shop_empty_sb)
	shop_button.add_theme_stylebox_override("pressed", shop_empty_sb)
	shop_button.add_theme_stylebox_override("focus", shop_empty_sb)
	shop_button.pressed.connect(_on_shop_button_pressed)
	add_child(shop_button)

	shop_panel = ShopPanelScript.new()
	shop_panel.setup(wave_spawner)
	shop_panel.shop_opened.connect(_on_shop_opened)
	shop_panel.shop_closed.connect(_on_shop_closed)
	add_child(shop_panel)

func _on_shop_button_pressed() -> void:
	if shop_panel.visible:
		shop_panel.close()
	else:
		shop_panel.open()

func _on_shop_opened() -> void:
	_set_table_shown(false)

func _on_shop_closed() -> void:
	if is_prep_phase:
		_set_table_shown(true)

func _make_hud_side_button_sb(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb

func _tween_button_scale(btn: Button, target: float) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var tw := btn.create_tween()
	tw.tween_property(btn, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _setup_codex_sidebar() -> void:
	codex_button = Button.new()
	codex_button.z_index = 100
	codex_button.text = ""
	codex_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	codex_button.position = HUD_CODEX_RECT.position
	codex_button.size = HUD_CODEX_RECT.size
	codex_button.pivot_offset = HUD_CODEX_RECT.size * 0.5
	codex_button.tooltip_text = "Royal Codex"
	codex_button.focus_mode = Control.FOCUS_NONE
	codex_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	codex_button.add_theme_stylebox_override("normal", _make_hud_side_button_sb(Color(0.15, 0.085, 0.23, 0.92), Color(0.78, 0.60, 0.28, 0.95)))
	codex_button.add_theme_stylebox_override("hover", _make_hud_side_button_sb(Color(0.23, 0.13, 0.34, 0.96), Color(1.0, 0.84, 0.42, 1.0)))
	codex_button.add_theme_stylebox_override("pressed", _make_hud_side_button_sb(Color(0.11, 0.06, 0.17, 0.96), Color(1.0, 0.84, 0.42, 1.0)))
	codex_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var icon := TextureRect.new()
	icon.texture = TEX_CODEX_BUTTON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(20.0, 4.0)
	icon.size = Vector2(32.0, 43.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	codex_button.add_child(icon)

	var lbl := Label.new()
	lbl.name = "CodexLbl"
	lbl.text = "CODEX"
	lbl.position = Vector2(0.0, 48.0)
	lbl.size = Vector2(HUD_CODEX_RECT.size.x, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	codex_button.add_child(lbl)

	codex_button.mouse_entered.connect(func(): _tween_button_scale(codex_button, 1.07))
	codex_button.mouse_exited.connect(func(): _tween_button_scale(codex_button, 1.0))
	codex_button.pressed.connect(_on_codex_button_pressed)
	add_child(codex_button)

	codex_panel = CodexPanelScript.new()
	codex_panel.setup(self, wave_spawner, board_manager, shop_panel, ShopPanelScript.RELICS)
	add_child(codex_panel)

func _close_combo_sidebar() -> void:
	var combo := get_node_or_null("CombinationSidebar")
	if combo != null and combo.get("_is_open") == true:
		combo.toggle_sidebar()

func _on_codex_button_pressed() -> void:
	if codex_panel == null:
		return
	if codex_panel.visible:
		codex_panel.close()
	else:
		if shop_panel != null and shop_panel.visible:
			shop_panel.close()
		_close_combo_sidebar()
		codex_panel.open()

func _apply_icon_button_style(btn: Button, empty_sb: StyleBoxEmpty, hover_sb: StyleBox) -> void:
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
	_pending_draws = 0
	draws_remaining = MAX_DRAWS_PER_WAVE
	board_manager.reset_units_to_pedestals()
	board_manager._refresh_board_state()
	if prep_gallery:
		prep_gallery.visible = true
		_refresh_prep_gallery()
	_shuffle_on_table_in = true
	_animate_table_in()
	start_wave_button.disabled = false
	start_wave_button.text = ""
	if _orb_dim:
		_orb_dim.visible = false
	sell_zone_panel.visible = true
	if shop_panel:
		shop_panel.close()
		shop_panel.refresh_for_round()
	_update_draw_button_text()
	_set_all_unit_badges_visible(true)
	_rebuild_hand_ui()

func _on_combat_phase_started(active_wave: int) -> void:
	is_prep_phase = false
	_on_hand_evaluated(board_manager.current_hand_result)
	_shuffle_on_table_in = false
	_pending_draws = 0
	if _deck_anim_tween and _deck_anim_tween.is_valid():
		_deck_anim_tween.kill()
	_clear_shuffle_cards()
	_shuffling = false
	if prep_gallery:
		prep_gallery.visible = false
	_animate_table_out()
	_dragging_idx = -1
	sell_zone_panel.visible = false
	if merge_hover != null and is_instance_valid(merge_hover):
		merge_hover.visible = false
	start_wave_button.disabled = true
	start_wave_button.text = ""
	if _orb_dim:
		_orb_dim.visible = false
	_update_draw_button_text()
	_set_all_unit_badges_visible(false)
	_rebuild_hand_ui()

func _set_all_unit_badges_visible(show: bool) -> void:
	if board_manager == null:
		return
	for unit in board_manager.slot_units:
		if unit != null and is_instance_valid(unit):
			if unit.has_method("set_badge_visible"):
				unit.set_badge_visible(show)
			unit.queue_redraw()

func _apply_table_offset(offset: Vector2) -> void:
	_table_offset = offset
	if table_rect and is_instance_valid(table_rect):
		table_rect.position = _table_home + offset
	if draw_button and is_instance_valid(draw_button):
		draw_button.position = _draw_home + offset
	if fusion_button and is_instance_valid(fusion_button):
		fusion_button.position = _fusion_home + offset
	if sell_zone_panel and is_instance_valid(sell_zone_panel):
		sell_zone_panel.position = _sell_home + offset

func _set_table_shown(shown: bool, instant: bool = false) -> void:
	if table_rect == null or not is_instance_valid(table_rect):
		return
	if table_tween and table_tween.is_valid():
		table_tween.kill()
	var target := Vector2.ZERO if shown else Vector2(0.0, table_rect.size.y + 40.0)
	if instant:
		_apply_table_offset(target)
		return
	table_tween = create_tween()
	table_tween.tween_method(_apply_table_offset, _table_offset, target, 0.42 if shown else 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if shown else Tween.EASE_IN)
	if shown:
		table_tween.tween_callback(func():
			if _shuffle_on_table_in and is_prep_phase and (shop_panel == null or not shop_panel.visible):
				_shuffle_on_table_in = false
				_play_deck_shuffle(Callable(), false)
		)

func _animate_table_in() -> void:
	_set_table_shown(true)

func _animate_table_out() -> void:
	_set_table_shown(false)

func _on_start_wave_pressed() -> void:
	if wave_spawner.start_next_wave():
		AudioManager.play("ui_click", 0.04, -2.0)
		if _orb_dim:
			_orb_dim.visible = false
			_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)
	else:
		if _orb_dim:
			_orb_dim.visible = false
			_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)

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
		_update_draw_button_text()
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
	if hand.size() + _pending_draws >= MAX_HAND_SIZE:
		return
	if not free_draw:
		if not is_prep_phase or draws_remaining <= 0:
			return
		if not wave_spawner.spend_chips(CARD_COST):
			hand_status_label.text = "NEED %dG TO DRAW!" % CARD_COST
			return
		draws_remaining -= 1
		_pending_draws += 1
		AudioManager.play("card_flip", 0.05, -2.0)

	if deck.is_empty():
		_update_draw_button_text()
		_play_deck_shuffle(func(): _deal_one_card(free_draw), true)
		return

	_update_draw_button_text()
	_deal_one_card(free_draw)
	if free_draw:
		_deck_draw_count = 0
		_update_draw_stack()

func _deal_one_card(instant: bool = false) -> void:
	if hand.size() >= MAX_HAND_SIZE:
		if not instant:
			_pending_draws = maxi(0, _pending_draws - 1)
			_update_draw_button_text()
		return
	if deck.is_empty():
		_build_starter_deck()
	var card: CardData = deck.pop_back()
	codex_stats["cards_drawn"] = int(codex_stats["cards_drawn"]) + 1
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
	fly_card.size = Vector2(99, 148.5)
	fly_card.pivot_offset = Vector2(49.5, 74.25)
	fly_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly_card.z_index = 90
	fly_card.global_position = draw_stack.global_position if is_instance_valid(draw_stack) else Vector2(40.0, 265.0)
	add_child(fly_card)

	var target_pos := hand_container.global_position + Vector2(hand_container.size.x * 0.5 - 49.5, -15.0)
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
		_pending_draws = maxi(0, _pending_draws - 1)
		var final_local_pos := fly_card.global_position - hand_container.global_position if is_instance_valid(fly_card) else Vector2.ZERO
		if is_instance_valid(fly_card):
			fly_card.queue_free()
		if hand.size() < MAX_HAND_SIZE:
			hand.append(card)
			_append_single_card_node(card, final_local_pos)
		_update_draw_button_text()
		if deck.is_empty():
			_play_deck_shuffle(Callable(), true)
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
	var enabled := is_prep_phase and draws_remaining > 0 and (hand.size() + _pending_draws) < MAX_HAND_SIZE and not _shuffling
	draw_button.disabled = not enabled
	draw_button.modulate = Color.WHITE if enabled else Color(0.93, 0.93, 0.96, 1.0)
	draw_button.tooltip_text = "Draw a card (%dG)  [%d/%d left]" % [CARD_COST, draws_remaining, MAX_DRAWS_PER_WAVE]
	_update_draw_stack()

func _unhandled_input(event: InputEvent) -> void:
	if not is_prep_phase:
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_RIGHT:
		return
	if board_manager.is_selecting_fusion_target:
		return

	var slot_idx := _find_pedestal_under(get_viewport().get_mouse_position())
	if slot_idx != -1 and board_manager.slot_cards[slot_idx] != null:
		var card := board_manager.slot_cards[slot_idx]
		card.exclude_from_fusion = not card.exclude_from_fusion
		AudioManager.play("ui_click", 0.05, -4.0)
		board_manager._refresh_board_state()
		_update_unit_rings()
		get_viewport().set_input_as_handled()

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
		card_node.position = Vector2.ZERO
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
	var base_y := -44.0
	var max_fan_deg := 0.0
	var spacing_x := 54.0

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
		var target_y := base_y - (14.0 if is_hovered else 0.0)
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
			panel.z_index = 100
			AudioManager.play("ui_click", 0.04, -5.0)
		else:
			if _dragging_idx == idx:
				_finish_card_drag(idx)

	elif event is InputEventMouseMotion and _dragging_idx == idx:
		var mouse_pos := get_viewport().get_mouse_position()
		panel.global_position = mouse_pos - _drag_offset
		if panel.global_position.distance_to(_drag_start_pos) > 6.0:
			_did_drag_move = true

		if mouse_pos.y >= ARENA_DROP_Y_LIMIT:
			_check_live_hand_reorder(idx, panel.global_position.x + panel.size.x * 0.5)

		for i in range(gallery_slots.size()):
			var slot := gallery_slots[i]
			if slot.get_global_rect().has_point(mouse_pos):
				slot.modulate = Color(1.3, 1.3, 1.1)
			else:
				slot.modulate = Color.WHITE

		sell_zone_panel.modulate = SELL_HOVER_MOD if (is_prep_phase and _did_drag_move) else SELL_IDLE_MOD

func _check_live_hand_reorder(drag_idx: int, drag_center_x: float) -> void:
	for i in range(card_nodes.size()):
		if i == drag_idx:
			continue
		var other := card_nodes[i]
		var other_center_x := other.global_position.x + other.size.x * 0.5
		if (drag_idx < i and drag_center_x > other_center_x) or (drag_idx > i and drag_center_x < other_center_x):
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
	sell_zone_panel.modulate = SELL_IDLE_MOD

	if idx < 0 or idx >= hand.size():
		return
	var card := hand[idx]

	if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
		var refund := board_manager.get_card_sell_value(card)
		hand.remove_at(idx)
		codex_stats["cards_sold"] = int(codex_stats["cards_sold"]) + 1
		wave_spawner.add_chips(refund)
		AudioManager.play("coin_pickup", 0.05, -2.0)
		_update_draw_button_text()
		_rebuild_hand_ui()
		return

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

	if mouse_pos.y < ARENA_DROP_Y_LIMIT or not _did_drag_move:
		var preferred_slot := _find_nearest_open_pedestal(mouse_pos)
		if board_manager.summon_card_to_slot(card, preferred_slot):
			codex_stats["units_summoned"] = int(codex_stats["units_summoned"]) + 1
			AudioManager.play("card_flip", 0.04, -2.0)
			hand.remove_at(idx)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return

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
		for i in range(gallery_slots.size()):
			if board_manager.slot_cards[i] == null and gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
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

func _clear_shuffle_cards() -> void:
	for c in _shuffle_cards:
		if is_instance_valid(c):
			c.queue_free()
	_shuffle_cards.clear()
	if draw_stack and is_instance_valid(draw_stack):
		draw_stack.scale = Vector2.ONE
		draw_stack.rotation_degrees = 0.0

func _play_deck_shuffle(on_done: Callable, rebuild_deck: bool = true) -> void:
	if _shuffling:
		return
	_shuffling = true
	_update_draw_button_text()
	if rebuild_deck or deck.is_empty():
		_build_starter_deck()
	else:
		deck.shuffle()
	if _deck_anim_tween and _deck_anim_tween.is_valid():
		_deck_anim_tween.kill()
	_clear_shuffle_cards()

	var card_sz := _card_box_size if _card_box_size != Vector2.ZERO else draw_stack.size
	for i in range(6):
		var c := TextureRect.new()
		c.texture = TEX_HUD_DECK
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_SCALE
		c.size = card_sz
		c.pivot_offset = card_sz * 0.5
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _card_mat != null:
			c.material = _card_mat
		c.z_index = 2 + i
		var side := -1.0 if (i % 2 == 0) else 1.0
		c.position = Vector2(side * 4.0, -3.0)
		c.rotation_degrees = side * 3.0
		c.modulate = Color(1.0, 1.0, 1.0, 0.0)
		draw_stack.add_child(c)
		_shuffle_cards.append(c)

	_deck_anim_tween = create_tween()
	# Split into two piles quickly, then drop pairs simultaneously in fast succession.
	for i in range(_shuffle_cards.size()):
		var c := _shuffle_cards[i]
		var side := -1.0 if (i % 2 == 0) else 1.0
		var tier := float(int(i / 2))
		var split_pos := Vector2(side * (16.0 + tier * 2.5), -9.0 - tier * 2.5)
		if i == 0:
			_deck_anim_tween.tween_property(c, "modulate:a", 0.95, 0.05)
		else:
			_deck_anim_tween.parallel().tween_property(c, "modulate:a", 0.95, 0.05)
		_deck_anim_tween.parallel().tween_property(c, "position", split_pos, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_deck_anim_tween.parallel().tween_property(c, "rotation_degrees", side * 6.0, 0.07)

	_deck_anim_tween.tween_callback(func(): AudioManager.play("card_flip", 0.10, -5.0))
	for pair_idx in range(3):
		var left_c := _shuffle_cards[pair_idx * 2]
		var right_c := _shuffle_cards[pair_idx * 2 + 1]
		var drop_y := -float(pair_idx) * 0.8
		var delay_s := 0.03 * float(pair_idx)
		if pair_idx == 0:
			_deck_anim_tween.tween_property(left_c, "position", Vector2(0.0, drop_y), 0.065).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			_deck_anim_tween.parallel().tween_property(left_c, "position", Vector2(0.0, drop_y), 0.065).set_delay(delay_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_deck_anim_tween.parallel().tween_property(left_c, "rotation_degrees", 0.0, 0.065).set_delay(delay_s)
		_deck_anim_tween.parallel().tween_property(left_c, "modulate:a", 0.0, 0.04).set_delay(delay_s + 0.035)
		_deck_anim_tween.parallel().tween_property(right_c, "position", Vector2(0.0, drop_y), 0.065).set_delay(delay_s + 0.015).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_deck_anim_tween.parallel().tween_property(right_c, "rotation_degrees", 0.0, 0.065).set_delay(delay_s + 0.015)
		_deck_anim_tween.parallel().tween_property(right_c, "modulate:a", 0.0, 0.04).set_delay(delay_s + 0.05)

	_deck_anim_tween.tween_callback(func(): AudioManager.play("card_flip", 0.12, -6.0))
	_deck_anim_tween.tween_property(draw_stack, "scale", Vector2(1.05, 0.95), 0.04).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_deck_anim_tween.tween_property(draw_stack, "scale", Vector2.ONE, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_deck_anim_tween.tween_callback(func():
		_clear_shuffle_cards()
		for layer in draw_layers:
			if is_instance_valid(layer):
				layer.modulate = Color.WHITE
		_shuffling = false
		_update_draw_stack()
		_update_draw_button_text()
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
	if int(result["hand_type"]) > int(codex_stats["best_hand_type"]):
		codex_stats["best_hand_type"] = int(result["hand_type"])
		codex_stats["best_hand"] = hand_name
	hand_status_label.text = "BOARD: " + hand_name
	fusion_button.disabled = (result["hand_type"] == PokerEvaluator.HandType.NONE) or (not is_prep_phase)
	fusion_button.modulate = Color(1.15, 1.1, 0.75) if not fusion_button.disabled else Color(0.5, 0.5, 0.55, 0.9)
	if merge_hover != null and is_instance_valid(merge_hover):
		merge_hover.visible = not fusion_button.disabled
		merge_hover.modulate = MERGE_LIT_COLOR
	_update_unit_rings()

func _on_merge_executed(hand_name: String) -> void:
	codex_stats["fusions"] = int(codex_stats["fusions"]) + 1
	var counts: Dictionary = codex_stats["hand_counts"]
	counts[hand_name] = int(counts.get(hand_name, 0)) + 1
	hand_status_label.text = "FUSED: " + hand_name + "!"
	_update_unit_rings()
