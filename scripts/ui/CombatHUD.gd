# res://scripts/ui/CombatHUD.gd
extends CanvasLayer

const BASE_DRAW_COST := 120
const DRAW_COST_GROWTH := 1.68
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
const TEX_CODEX_BUTTON := preload("res://assets/sprites/HUD/codex_button_hd.png")
const TEX_SETTINGS_BUTTON := preload("res://assets/sprites/HUD/settings_button_hd.png")
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const TEX_DRAW_CARD := preload("res://assets/sprites/HUD/HUD_deck.png")
const TEX_FUSE_BUTTON := preload("res://assets/sprites/HUD/fuse_button.png")
const TEX_SELL_CARD := preload("res://assets/sprites/HUD/sell_card.png")
const TEX_SCROLL := preload("res://assets/sprites/HUD/scroll.png")
const SCROLL_UNROLL_DIR := "res://assets/sprites/HUD/paper/scroll_unroll/frames"
const SCROLL_ROLLUP_DIR := "res://assets/sprites/HUD/paper/scroll_roll_up/frames"
const TEX_TABLE := preload("res://assets/sprites/HUD/table.png")
const TEX_HUD_MERGE := preload("res://assets/sprites/HUD/HUD_merge.png")
const TEX_HUD_SELL := preload("res://assets/sprites/HUD/HUD_sell.png")
const TEX_HUD_DECK := preload("res://assets/sprites/HUD/HUD_card.png")
const TEX_HUD_CARD := preload("res://assets/sprites/HUD/HUD_card.png")
const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const TEX_HUD_FRAME := preload("res://assets/sprites/shop/HUD.png")
const TEX_CLOSE_MEDAL := UITheme.TEX_CLOSE_BTN
const FONT_HUD := UITheme.FONT_DISPLAY
const FONT_BODY := UITheme.FONT_BODY

const HUD_WAVE_RECT := Rect2(15, 4, 94, 19)
const HUD_GOLD_RECT := Rect2(146, 4, 88, 19)
const HUD_BOARD_RECT := Rect2(251, 44, 151, 19)
const HUD_STAMINA_RECT := Rect2(563, 45, 155, 16)
const HUD_START_RECT := Rect2(430, 6, 106, 92)
const HUD_SHOP_RECT := Rect2(0, 128, 72, 72)
const HUD_CODEX_RECT := Rect2(888, 128, 72, 72)
const HUD_SETTINGS_RECT := Rect2(906, 4, 46, 46)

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
const SettingsPanelScript := preload("res://scripts/ui/SettingsPanel.gd")

const SUIT_INFO := {
	CardData.Suit.SPADE: { "role": "Assassin", "skill": "Shadow Blink" },
	CardData.Suit.HEART: { "role": "Medic", "skill": "Solar Pulse" },
	CardData.Suit.CLUB: { "role": "Bruiser", "skill": "Seismic Slam" },
	CardData.Suit.DIAMOND: { "role": "Marksman", "skill": "Piercing Volley" },
}

var inspector_panel: Control
var _inspector_dim: ColorRect
var inspector_image: TextureRect
var inspector_title: Label
var inspector_stats: Label
var _selected_slot: int = -1

var _gallery_drag_slot: int = -1
var _gallery_drag_origin: Vector2 = Vector2.ZERO
var _gallery_did_drag: bool = false
var _inspector_tween: Tween
var _fx_tex_cache: Dictionary = {}
var _orb_pulse_t: float = 0.0
var minimap: Control
var minimap_bg: TextureRect
var _minimap_dots: Control
var _minimap_timer: float = 0.0
var _last_prep_timer_key: String = ""
const TEX_MINIMAP := preload("res://assets/sprites/map/arena_map_minimap.png")
const ARENA_WORLD := Rect2(20.0, 68.0, 920.0, 404.0)

class _MinimapDotsLayer extends Control:
	var unit_pts: PackedVector2Array = PackedVector2Array()
	var enemy_pts: PackedVector2Array = PackedVector2Array()

	func _draw() -> void:
		for p in unit_pts:
			draw_rect(Rect2(p - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.3, 0.7, 1.0))
		for p in enemy_pts:
			draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color(1.0, 0.3, 0.3))
var _low_hp_vignette: ColorRect
var discovered_cards: Array = []
var auto_start_enabled: bool = true
var prep_timer_seconds: float = 30.0
var prep_countdown: float = 0.0
var _prep_timer_active: bool = false
var prep_timer_label: Label
var auto_start_toggle: Button
var wave_banner: Label
var wave_banner_tween: Tween
var victory_overlay: Control
var _victory_title: Label
var _victory_subtitle: Label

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
var settings_button: Button
var settings_panel: Control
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

var current_draw_cost: int = BASE_DRAW_COST
var current_hand_result: Dictionary = {"hand_type": PokerEvaluator.HandType.NONE, "name": "No Hand", "slot_indices": [], "combo_suits": []}
var is_selecting_hand_fusion: bool = false
var is_prep_phase: bool = true

var _drag_swap_slot: int = -1
var _hovered_idx: int = -1
var _dragging_idx: int = -1
var _drag_offset: Vector2 = Vector2.ZERO
var _drag_start_pos: Vector2 = Vector2.ZERO
var _did_drag_move: bool = false

var stamina_bar: ProgressBar
var stamina_label: Label

var draw_stack: Control
var draw_layers: Array[TextureRect] = []
var deck_count_label: Label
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
var _burn_frames: Array[Texture2D] = []
var _cast_frames: Array[Texture2D] = []
var _card_flip_frames: Array[Texture2D] = []
var _level_up_frames: Array[Texture2D] = []
var _scroll_unroll_frames: Array[Texture2D] = []
var _scroll_rollup_frames: Array[Texture2D] = []
var _inspector_scroll_tex: TextureRect = null
var _inspector_content: VBoxContainer = null
var _inspector_scroll_tween: Tween = null
var _inspector_blank_tex: Texture2D = null
var _inspector_closing: bool = false
var _last_inspector_select_ms: int = -1000
const PLACED_CARD_FX_SIZE := Vector2(30.0, 44.0)
var _unit_recall_preview: TextureRect = null
var _unit_recall_out_of_zone: bool = false
var _unit_recall_flip_tw: Tween = null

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

	board_manager.board_reordered.connect(_on_board_reordered)
	board_manager.board_changed.connect(_on_board_changed)
	board_manager.unit_selected.connect(_on_unit_selected)
	board_manager.unit_deselected.connect(_close_inspector)
	board_manager.unit_drag_started.connect(_on_unit_drag_started)
	board_manager.unit_drag_moved.connect(_on_unit_drag_moved)
	board_manager.unit_drag_ended.connect(_on_unit_drag_ended)
	board_manager.stamina_changed.connect(func(cur: float, max_s: float):
		if stamina_bar:
			stamina_bar.max_value = max_s
			stamina_bar.value = cur
		if stamina_label:
			stamina_label.text = "STAM %d/%d" % [roundi(cur), roundi(max_s)]
			var ratio := cur / maxf(1.0, max_s)
			var scol := Color(1.0, 0.9, 0.7)
			if ratio <= 0.25:
				scol = Color(1.0, 0.35, 0.35)
			elif ratio <= 0.5:
				scol = Color(1.0, 0.75, 0.4)
			stamina_label.add_theme_color_override("font_color", scol)
	)
	_refresh_hand_poker_state()

	wave_spawner.wave_changed.connect(func(w, m):
		var mode_txt := ""
		if GameConfig.mode == GameConfig.MODE_INFINITY:
			mode_txt = "  -  INFINITY"
		elif GameConfig.mode == GameConfig.MODE_TOWER:
			mode_txt = "  -  TOWER"
		else:
			mode_txt = "  -  " + GameConfig.difficulty_label()
		if m > 1000:
			wave_label.text = "WAVE %d%s" % [w, mode_txt]
		else:
			wave_label.text = "WAVE %d/%d%s" % [w, m, mode_txt]
	)
	wave_spawner.tower_destroyed.connect(func(): _show_defeat.call_deferred("The royal tower has fallen."))
	wave_spawner.chips_changed.connect(func(c):
		chips_label.text = "GOLD: %d" % c
		codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), c)
	)
	wave_spawner.wave_cleared.connect(func(w: int):
		codex_stats["waves_cleared"] = maxi(int(codex_stats["waves_cleared"]), w)
		if GameConfig.mode == GameConfig.MODE_INFINITY and w > 0 and w % 10 == 0:
			show_wave_banner("WAVE %d CLEARED — NEW REALM PATHS!" % w, Color(0.45, 0.95, 1.0), 2.4)
		else:
			show_wave_banner("WAVE %d CLEARED  +%d G" % [w, 120 + w * 40], Color(0.55, 1.0, 0.65), 2.2)
		FloatingText.spawn(get_tree().current_scene, Vector2(480.0, 220.0), "+%d G" % (120 + w * 40), Color(1.0, 0.85, 0.3), true)
		if wave_spawner != null and w >= wave_spawner.max_waves:
			_show_victory.call_deferred(w)
	)
	chips_label.text = "GOLD: %d" % wave_spawner.chips
	codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), wave_spawner.chips)
	wave_spawner.prep_phase_started.connect(_on_prep_phase_started)
	wave_spawner.combat_phase_started.connect(_on_combat_phase_started)

	fusion_button.disabled = true
	fusion_button.modulate = Color(0.5, 0.5, 0.55, 0.9)
	for i in range(MAX_HAND_SIZE):
		_draw_one_card(true)
	_setup_wave_banner()
	_setup_victory_overlay()
	_setup_prep_timer()
	_setup_minimap()
	_setup_low_hp_vignette()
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
	prep_gallery.visible = false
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
		title.add_theme_font_override("font", FONT_HUD)
		title.add_theme_font_size_override("font_size", 8)
		title.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		title.add_theme_constant_override("outline_size", 2)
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
		stats.add_theme_font_override("font", FONT_BODY)
		stats.add_theme_font_size_override("font_size", 8)
		stats.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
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
	top_lbl.add_theme_font_override("font", FONT_HUD)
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
	center_lbl.add_theme_font_override("font", FONT_HUD)
	center_lbl.add_theme_font_size_override("font_size", 28)
	center_lbl.add_theme_color_override("font_color", ink_col)
	center_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center_lbl)

	if _is_card_outline_eligible(card):
		panel.add_child(_build_card_border_fx_node(card, Vector2.ZERO, card_size, false))

	return panel


func _is_card_outline_eligible(card: CardData) -> bool:
	if card == null:
		return false
	return card.evolution_tier >= 2 or card.ascended_form != CardData.AscendedForm.NONE or card.highest_fusion_hand > 0 or card.is_joker


func _get_card_border_outset(card: CardData) -> float:
	# Visible overhang past the card edge is ~(pad - 1.0)px; shader border_width
	# reaches slightly underneath the card edge so there is never a gap/hole.
	if card.ascended_form != CardData.AscendedForm.NONE or card.evolution_tier >= 4 or card.highest_fusion_hand >= PokerEvaluator.HandType.THREE_OF_A_KIND:
		return 3.6
	if card.evolution_tier >= 2 or card.highest_fusion_hand > 0:
		return 3.0
	return 2.4


func _get_card_border_width(card: CardData, _is_compact: bool) -> float:
	return _get_card_border_outset(card) + 1.0


func _build_card_border_fx_node(card: CardData, base_pos: Vector2, base_size: Vector2, is_compact: bool) -> ColorRect:
	var pad := _get_card_border_outset(card)
	var fx_size := base_size + Vector2(pad * 2.0, pad * 2.0)

	var border_fx := ColorRect.new()
	border_fx.position = base_pos - Vector2(pad, pad)
	border_fx.size = fx_size
	border_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_fx.color = Color.WHITE
	border_fx.show_behind_parent = true

	var mat := ShaderMaterial.new()
	mat.shader = CARD_BORDER_SHADER
	mat.set_shader_parameter("card_size", fx_size)
	mat.set_shader_parameter("border_width", _get_card_border_width(card, is_compact))
	mat.set_shader_parameter("corner_radius", 4.0 + pad * 0.35)
	_apply_card_border_params(mat, card)
	border_fx.material = mat
	return border_fx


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
	mat.set_shader_parameter("glow_intensity", 1.4 if (card.evolution_tier >= 2 or card.ascended_form != CardData.AscendedForm.NONE or card.highest_fusion_hand > 0) else 1.0)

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
	if not _is_card_outline_eligible(card):
		return

	var draw_size := card_size
	if card_node.texture != null:
		var tex_size := card_node.texture.get_size()
		var scale_factor := minf(card_size.x / tex_size.x, card_size.y / tex_size.y)
		draw_size = tex_size * scale_factor
	var draw_pos := (card_size - draw_size) * 0.5

	card_node.add_child(_build_card_border_fx_node(card, draw_pos, draw_size, true))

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
		sb.set_corner_radius_all(5)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(4)

		if card == null:
			sb.bg_color = UITheme.OAK_MUTED
			sb.border_color = UITheme.BRONZE_MUTED
			title.text = "SLOT %d" % (i + 1)
			spr.texture = null
			stats.text = "DROP CARD"
		else:
			sb.bg_color = UITheme.OAK_MID
			if card.exclude_from_fusion:
				sb.border_color = Color(0.42, 0.36, 0.32, 0.85)
			elif is_fusing and i in highlighted:
				sb.border_color = Color(0.38, 0.92, 0.64)
			elif i in highlighted:
				sb.border_color = UITheme.GOLD_BORDER_BRIGHT
			else:
				sb.border_color = UITheme.GOLD_BORDER_SUBTLE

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
	_unit_recall_out_of_zone = false
	var card := board_manager.slot_cards[slot_index]
	if card != null:
		sell_zone_panel.modulate = SELL_HOVER_MOD


func _hide_unit_recall_preview() -> void:
	if _unit_recall_flip_tw and _unit_recall_flip_tw.is_valid():
		_unit_recall_flip_tw.kill()
	_unit_recall_out_of_zone = false
	if _unit_recall_preview != null and is_instance_valid(_unit_recall_preview):
		_unit_recall_preview.queue_free()
	_unit_recall_preview = null


func _on_unit_drag_moved(slot_index: int, screen_pos: Vector2, in_deploy_zone: bool) -> void:
	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		_hide_unit_recall_preview()
		return
	var card := board_manager.slot_cards[slot_index]
	if card == null:
		_hide_unit_recall_preview()
		return

	if in_deploy_zone:
		if _unit_recall_out_of_zone:
			_hide_unit_recall_preview()
			_refresh_hand_poker_state()
		return

	if _unit_recall_preview == null or not is_instance_valid(_unit_recall_preview):
		_unit_recall_preview = TextureRect.new()
		_unit_recall_preview.texture = TEX_DRAW_CARD
		_unit_recall_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_unit_recall_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_unit_recall_preview.size = PLACED_CARD_FX_SIZE
		_unit_recall_preview.pivot_offset = PLACED_CARD_FX_SIZE * 0.5
		_unit_recall_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_unit_recall_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_unit_recall_preview.z_index = 220
		add_child(_unit_recall_preview)

	_unit_recall_preview.position = screen_pos - PLACED_CARD_FX_SIZE * 0.5
	if not _unit_recall_out_of_zone:
		_unit_recall_out_of_zone = true
		var front_tex := _get_card_texture(card)
		_unit_recall_preview.scale = Vector2.ONE
		if _unit_recall_flip_tw and _unit_recall_flip_tw.is_valid():
			_unit_recall_flip_tw.kill()
		_unit_recall_flip_tw = create_tween()
		_unit_recall_flip_tw.tween_property(_unit_recall_preview, "scale:x", 0.05, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_unit_recall_flip_tw.tween_callback(func():
			if is_instance_valid(_unit_recall_preview) and front_tex != null:
				_unit_recall_preview.texture = front_tex
		)
		_unit_recall_flip_tw.tween_property(_unit_recall_preview, "scale:x", 1.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		if hand.size() >= MAX_HAND_SIZE:
			hand_status_label.text = "HAND FULL (5/5)!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.38))
		else:
			hand_status_label.text = "RELEASE TO RETURN CARD TO HAND!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))


func _on_unit_drag_ended(slot_index: int, screen_pos: Vector2) -> void:
	sell_zone_panel.modulate = SELL_IDLE_MOD
	_hide_unit_recall_preview()

	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return

	if sell_zone_panel.get_global_rect().has_point(screen_pos):
		var _card := board_manager.slot_cards[slot_index] if slot_index >= 0 and slot_index < board_manager.slot_cards.size() else null
		var fx_at := _slot_fx_at(slot_index, PLACED_CARD_FX_SIZE)
		var refund := board_manager.sell_unit_from_slot(slot_index)
		if refund > 0:
			_play_card_to_center_then_burn(fx_at + PLACED_CARD_FX_SIZE * 0.5, _card)
			wave_spawner.add_chips(refund)
			AudioManager.play("coin_pickup", 0.05, -2.0)
			FloatingText.spawn(get_tree().current_scene, sell_zone_panel.global_position + Vector2(0, -20), "+%d G" % refund, Color(1.0, 0.85, 0.3))
			if _selected_slot == slot_index:
				_close_inspector()
		return

	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	if GameConfig.mode == GameConfig.MODE_TOWER:
		var tower_rect := Rect2(416.0, 128.0, 128.0, 165.0)
		if tower_rect.has_point(world_pos):
			board_manager.station_unit_on_tower(slot_index)
			FloatingText.spawn(get_tree().current_scene, Vector2(480.0, 132.0), "ON TOWER", Color(0.6, 1.0, 0.7))
			if _selected_slot == slot_index:
				_close_inspector()
			return

	if screen_pos.y >= ARENA_DROP_Y_LIMIT or not board_manager.is_in_deploy_zone(world_pos):
		if hand.size() >= MAX_HAND_SIZE:
			hand_status_label.text = "HAND FULL (5/5)!"
			return
		var recalled := board_manager.recall_unit_from_slot(slot_index)
		if recalled != null:
			_play_card_flip(screen_pos - PLACED_CARD_FX_SIZE * 0.5, PLACED_CARD_FX_SIZE, recalled)
			hand.append(recalled)
			_update_draw_button_text()
			_rebuild_hand_ui()
			if _selected_slot == slot_index:
				_close_inspector()
		return
	_refresh_hand_poker_state()

func _on_board_reordered(slot_a: int, slot_b: int) -> void:
	if _selected_slot == slot_a:
		_selected_slot = slot_b
	elif _selected_slot == slot_b:
		_selected_slot = slot_a


func _on_board_changed() -> void:
	_refresh_hand_poker_state()

func _setup_inspector_sidebar() -> void:
	_inspector_dim = ColorRect.new()
	_inspector_dim.color = Color(0.0, 0.0, 0.0, 0.35)
	_inspector_dim.position = Vector2.ZERO
	_inspector_dim.size = Vector2(960.0, 540.0)
	_inspector_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_inspector_dim.visible = false
	_inspector_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_close_inspector()
	)
	add_child(_inspector_dim)

	inspector_panel = Control.new()
	inspector_panel.size = Vector2(300.0, 400.0)
	inspector_panel.position = Vector2(574.0, 62.0)
	inspector_panel.pivot_offset = inspector_panel.size * 0.5
	inspector_panel.visible = false
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# Above HUD plaques so the scroll is never covered, below the Royal Codex (z 115).
	inspector_panel.z_index = 105
	add_child(inspector_panel)

	var scroll := TextureRect.new()
	scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll.stretch_mode = TextureRect.STRETCH_SCALE
	scroll.size = inspector_panel.size
	scroll.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(scroll)
	_inspector_scroll_tex = scroll

	var content := VBoxContainer.new()
	_inspector_content = content
	content.position = Vector2(46.0, 64.0)
	content.size = Vector2(208.0, 274.0)
	content.add_theme_constant_override("separation", 3)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(content)

	inspector_image = TextureRect.new()
	inspector_image.custom_minimum_size = Vector2(208.0, 88.0)
	inspector_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspector_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspector_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inspector_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_image)

	inspector_title = Label.new()
	inspector_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_title.add_theme_font_override("font", FONT_HUD)
	inspector_title.add_theme_font_size_override("font_size", 17)
	inspector_title.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	inspector_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_title)

	var divider := ColorRect.new()
	divider.color = Color(0.55, 0.40, 0.22, 0.6)
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)

	inspector_stats = Label.new()
	inspector_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inspector_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_stats.add_theme_font_override("font", FONT_BODY)
	inspector_stats.add_theme_font_size_override("font_size", 9)
	inspector_stats.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	inspector_stats.add_theme_constant_override("line_spacing", 4)
	inspector_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_stats)

	var close_btn := Button.new()
	close_btn.name = "InspectorClose"
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE_MEDAL
	close_btn.expand_icon = true
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.position = Vector2(inspector_panel.size.x - 54.0, 2.0)
	close_btn.size = Vector2(44.0, 44.0)
	close_btn.pivot_offset = Vector2(22.0, 22.0)
	close_btn.tooltip_text = "Close unit details"
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	close_btn.mouse_entered.connect(func(): _tween_button_scale(close_btn, 1.12))
	close_btn.mouse_exited.connect(func(): _tween_button_scale(close_btn, 1.0))
	close_btn.pressed.connect(_close_inspector)
	inspector_panel.add_child(close_btn)

func _on_unit_selected(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	if board_manager.slot_cards[slot_index] == null:
		_close_inspector()
		return
	# One click can arrive twice (unit hit shape + board click). Ignore the echo.
	var now := Time.get_ticks_msec()
	if slot_index == _selected_slot and inspector_panel.visible and not _inspector_closing and now - _last_inspector_select_ms < 180:
		return
	_last_inspector_select_ms = now
	# Re-selecting while the scroll is rolling up must restart the open animation,
	# otherwise the roll-up would finish later and hide the refreshed panel.
	var was_visible := inspector_panel.visible and not _inspector_closing
	_inspector_closing = false
	_selected_slot = slot_index
	if _inspector_dim:
		_inspector_dim.visible = true
	inspector_panel.visible = true
	AudioManager.play("book_page", 0.05, -7.0)
	AudioManager.play("scroll_ping", 0.04, -10.0)
	if not was_visible:
		if _inspector_tween and _inspector_tween.is_valid():
			_inspector_tween.kill()
		if _inspector_scroll_tween and _inspector_scroll_tween.is_valid():
			_inspector_scroll_tween.kill()
		_ensure_scroll_frames()
		inspector_panel.scale = Vector2.ONE
		inspector_panel.modulate = Color.WHITE
		if _inspector_content != null:
			_inspector_content.modulate = Color(1, 1, 1, 0)
		if not _scroll_unroll_frames.is_empty() and _inspector_scroll_tex != null:
			_inspector_scroll_tex.texture = _scroll_unroll_frames[0]
			_inspector_scroll_tween = create_tween()
			var step := 1.0 / 20.0
			for i in range(_scroll_unroll_frames.size()):
				_inspector_scroll_tween.tween_callback(_set_inspector_scroll_frame.bind(i)).set_delay(step if i > 0 else 0.0)
			_inspector_scroll_tween.tween_callback(func():
				if _selected_slot == -1 or _inspector_closing:
					return
				if is_instance_valid(_inspector_scroll_tex):
					_inspector_scroll_tex.texture = _get_inspector_blank_scroll_tex()
				if is_instance_valid(_inspector_content):
					var tw := create_tween()
					tw.tween_property(_inspector_content, "modulate:a", 1.0, 0.15)
			)
	_refresh_inspector()

func _close_inspector() -> void:
	_selected_slot = -1
	if inspector_panel == null:
		return
	if _inspector_dim:
		_inspector_dim.visible = false
	if not inspector_panel.visible:
		_inspector_closing = false
		return
	if _inspector_tween and _inspector_tween.is_valid():
		_inspector_tween.kill()
	if _inspector_scroll_tween and _inspector_scroll_tween.is_valid():
		_inspector_scroll_tween.kill()
	_ensure_scroll_frames()
	if _inspector_content != null:
		_inspector_content.modulate = Color(1, 1, 1, 0)
	if _scroll_rollup_frames.is_empty() or _inspector_scroll_tex == null:
		_inspector_closing = false
		inspector_panel.visible = false
		inspector_panel.scale = Vector2.ONE
		inspector_panel.modulate = Color.WHITE
		return
	_inspector_closing = true
	_inspector_scroll_tex.texture = _scroll_rollup_frames[0]
	_inspector_scroll_tween = create_tween()
	var step := 1.0 / 20.0
	for i in range(_scroll_rollup_frames.size()):
		_inspector_scroll_tween.tween_callback(_set_inspector_rollup_frame.bind(i)).set_delay(step if i > 0 else 0.0)
	_inspector_scroll_tween.tween_callback(func():
		_inspector_closing = false
		if is_instance_valid(inspector_panel) and _selected_slot == -1:
			inspector_panel.visible = false
			inspector_panel.scale = Vector2.ONE
			inspector_panel.modulate = Color.WHITE
	)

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
	inspector_title.add_theme_color_override(
		"font_color",
		UITheme.PURPLE_INK if (card.is_joker or card.is_fusion_locked) else UITheme.PARCHMENT_INK_HEAD
	)

	if unit.sprite and unit.sprite.texture:
		inspector_image.texture = unit.sprite.texture
	else:
		inspector_image.texture = _get_card_texture(card)

	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var skill: String = BaseUnit.get_card_skill_name(card)
	var atk_spd := 1.0 / maxf(0.05, unit.attack_timer.wait_time)

	inspector_stats.text = (
		"LV.%d  %s   ROLE: %s\n" +
		"HP: %d/%d    ATK: %d\n" +
		"ATK SPD: %.1f/s\n" +
		"RNG: %d    MOVE: %d\n" +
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
	var _card := board_manager.slot_cards[_selected_slot] if _selected_slot >= 0 and _selected_slot < board_manager.slot_cards.size() else null
	var fx_at := _slot_fx_at(_selected_slot, Vector2(60.0, 80.0))
	var refund := board_manager.sell_unit_from_slot(_selected_slot)
	if refund > 0:
		_play_card_to_center_then_burn(fx_at + Vector2(30.0, 40.0), _card)
		wave_spawner.add_chips(refund)
		AudioManager.play("fire_whoosh", 0.06, -9.0)
		AudioManager.play("coins_clink", 0.05, -3.0)
	_close_inspector()

func _ensure_burn_frames() -> void:
	if not _burn_frames.is_empty():
		return
	for i in range(16):
		var t := load("res://assets/sprites/HUD/cards/burn/frames/burn_%02d.png" % i) as Texture2D
		if t != null:
			_burn_frames.append(t)

func _ensure_scroll_frames() -> void:
	if _scroll_unroll_frames.is_empty():
		for i in range(17):
			var t := load("res://assets/sprites/HUD/paper/scroll_unroll/frames/unroll_%02d.png" % i) as Texture2D
			if t != null:
				_scroll_unroll_frames.append(_clean_scroll_frame(t))
	if _scroll_rollup_frames.is_empty():
		for i in range(17):
			var t := load("res://assets/sprites/HUD/paper/scroll_roll_up/frames/roll_up_%02d.png" % i) as Texture2D
			if t != null:
				_scroll_rollup_frames.append(_clean_scroll_frame(t))

func _is_parchment_pixel(c: Color) -> bool:
	if c.a < 0.5:
		return false
	# Matches the scroll's three parchment tones (base, light speckle, warm speckle).
	return c.r >= 0.78 and c.g >= 0.66 and c.b >= 0.45 and c.r >= c.g and c.g >= c.b

func _clean_scroll_frame(tex: Texture2D) -> Texture2D:
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	img = img.duplicate()
	var w := img.get_width()
	var h := img.get_height()
	if w < 100 or h < 60:
		return tex

	# Scroll parchment interior spans x=33..206 in the 240x300 frames (keep dark side borders intact).
	var x_left := int(round(w * (33.0 / 240.0)))
	var x_right := int(round(w * (206.0 / 240.0)))
	var y_top := int(round(h * (26.0 / 300.0)))

	# Detect where the animated bottom roller begins by scanning the clean side margins
	# (which never contain the wyvern art, bounty text, or wax seal).
	var y_bottom := y_top
	var probes := [
		int(round(w * (36.0 / 240.0))),
		int(round(w * (39.0 / 240.0))),
		int(round(w * (42.0 / 240.0))),
		int(round(w * (197.0 / 240.0))),
		int(round(w * (200.0 / 240.0))),
		int(round(w * (203.0 / 240.0))),
	]
	for y in range(y_top, h):
		var roller_hits := 0
		for px in probes:
			if not _is_parchment_pixel(img.get_pixel(px, y)):
				roller_hits += 1
		if roller_hits >= 4:
			y_bottom = y
			break
		y_bottom = y + 1

	var paper_base := Color8(234, 212, 164, 255)
	var paper_light := Color8(250, 238, 206, 255)
	var paper_warm := Color8(210, 178, 128, 255)

	# Keep the top roller, side outlines, and animated bottom roller intact;
	# replace all baked bounty text, wyvern art, and wax seal inside the paper sheet.
	for y in range(y_top, y_bottom):
		for x in range(x_left, x_right + 1):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if not _is_parchment_pixel(c):
				var hval := (x * 73856093 ^ y * 19349663) & 255
				if hval < 8:
					img.set_pixel(x, y, paper_light)
				elif hval < 13:
					img.set_pixel(x, y, paper_warm)
				else:
					img.set_pixel(x, y, paper_base)

	return ImageTexture.create_from_image(img)

func _set_inspector_scroll_frame(idx: int) -> void:
	if is_instance_valid(_inspector_scroll_tex) and idx >= 0 and idx < _scroll_unroll_frames.size():
		_inspector_scroll_tex.texture = _scroll_unroll_frames[idx]

func _set_inspector_rollup_frame(idx: int) -> void:
	if is_instance_valid(_inspector_scroll_tex) and idx >= 0 and idx < _scroll_rollup_frames.size():
		_inspector_scroll_tex.texture = _scroll_rollup_frames[idx]

func _get_inspector_blank_scroll_tex() -> Texture2D:
	if _inspector_blank_tex != null:
		return _inspector_blank_tex
	_ensure_scroll_frames()
	if _scroll_unroll_frames.is_empty():
		return TEX_SCROLL
	# Reuse the already-cleaned final unroll frame so there is no color pop after the animation.
	_inspector_blank_tex = _scroll_unroll_frames[_scroll_unroll_frames.size() - 1]
	return _inspector_blank_tex

func _slot_fx_at(slot_index: int, card_size: Vector2) -> Vector2:
	if board_manager != null and slot_index >= 0 and slot_index < board_manager.slot_cards.size():
		if slot_index < board_manager.slot_home_positions.size() and board_manager.slot_home_positions[slot_index] != Vector2.ZERO:
			var screen_pos: Vector2 = get_viewport().get_canvas_transform() * board_manager.slot_home_positions[slot_index]
			return screen_pos - card_size * 0.5
		if slot_index < board_manager.pedestal_markers.size():
			var world: Vector2 = board_manager.pedestal_markers[slot_index].global_position
			var screen: Vector2 = get_viewport().get_canvas_transform() * world
			return screen - card_size * 0.5
	return Vector2(480.0, 270.0) - card_size * 0.5

# Slides the card from `from_center` to the upper-right of the arena, then burns it there.
func _play_card_to_center_then_burn(from_center: Vector2, card: CardData = null) -> void:
	var card_size := Vector2(60.0, 80.0)
	var target_center := Vector2(760.0, 160.0)
	var target_at := target_center - card_size * 0.5
	var tex: Texture2D = _get_card_texture(card) if card != null else null
	if tex == null or from_center.distance_to(target_center) < 10.0:
		_play_card_burn(target_at, card_size, card)
		return
	var fly := TextureRect.new()
	fly.texture = tex
	fly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly.stretch_mode = TextureRect.STRETCH_SCALE
	fly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly.size = card_size
	fly.pivot_offset = card_size * 0.5
	fly.position = from_center - card_size * 0.5
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly.z_index = 299
	add_child(fly)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(fly, "position", target_at, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fly, "scale", Vector2(1.1, 1.1), 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		if is_instance_valid(fly):
			fly.queue_free()
		_play_card_burn(target_at, card_size, card)
	)

func _play_card_burn(at: Vector2, card_size: Vector2, card: CardData = null) -> void:
	var frames: Array = _burn_frames
	if card != null:
		var comp := _composite_burn_frames(card)
		if not comp.is_empty():
			frames = comp
	else:
		_ensure_burn_frames()
	if frames.is_empty():
		_ensure_burn_frames()
		frames = _burn_frames
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("hit_normal", 0.04, -8.0)
	var tw := create_tween()
	var step := 0.055
	for i in range(frames.size()):
		tw.tween_callback(_burn_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _burn_frame_at_custom(overlay: TextureRect, frames: Array, i: int) -> void:
	if is_instance_valid(overlay) and i >= 0 and i < frames.size():
		overlay.texture = frames[i]

func _fx_frame_image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img

func _fx_key(c: Color) -> int:
	return (int(c.r * 31.0) << 10) | (int(c.g * 31.0) << 5) | int(c.b * 31.0)

# Places our own card art inside the 56x80 card area of an 88x112 effect frame,
# keeping the animation's shape and effects.
#  burn: card pixels (matching the frame-0 card palette) become our card; holes stay clear; fire and char stay.
#  cast: card body becomes our card and follows the animation's white-hot flash; pure-particle frames stay untouched.
#  flip: back-side frames stay as the crimson card back; front-side frames become our card, masked to the turning shape.
func _composite_card_frames(card: CardData, source_frames: Array, mode: String = "burn") -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	if card == null or source_frames.is_empty():
		return result
	var card_tex := _get_card_texture(card)
	if card_tex == null:
		return result
	var cache_key := "%s|%s" % [card_tex.resource_path, mode]
	if _fx_tex_cache.has(cache_key):
		return _fx_tex_cache[cache_key]
	var card_img := _fx_frame_image(card_tex)
	if card_img == null:
		return result
	card_img = card_img.duplicate()
	card_img.resize(56, 80, Image.INTERPOLATE_BILINEAR)
	var cp := PackedColorArray()
	cp.resize(56 * 80)
	for cy in range(80):
		for cx in range(56):
			cp[cy * 56 + cx] = card_img.get_pixel(cx, cy)

	var n := source_frames.size()
	var palette := {}
	var frame_opaque: Array[int] = []
	var frame_sat: Array[float] = []
	var base_opaque := 0
	var base_sat := 0.0
	if mode == "burn" or mode == "cast":
		for i in range(n):
			var fimg := _fx_frame_image(source_frames[i])
			if fimg == null:
				continue
			if mode == "burn" and i == 0:
				for y in range(16, 96):
					for x in range(16, 72):
						var p0 := fimg.get_pixel(x, y)
						if p0.a > 0.1:
							palette[_fx_key(p0)] = true
			if mode == "cast":
				var cnt := 0
				var ssum := 0.0
				for y in range(16, 96):
					for x in range(16, 72):
						var p := fimg.get_pixel(x, y)
						if p.a > 0.1:
							cnt += 1
							var mx: float = maxf(p.r, maxf(p.g, p.b))
							var mn: float = minf(p.r, minf(p.g, p.b))
							ssum += (mx - mn) / maxf(mx, 0.001)
				frame_opaque.append(cnt)
				frame_sat.append(ssum / maxf(1.0, float(cnt)))
				if i == 0:
					base_opaque = cnt
					base_sat = frame_sat[i]

	var flip_front_start := n / 2 if mode == "flip" else 9999
	for i in range(n):
		var src: Texture2D = source_frames[i]
		if src == null:
			continue
		if mode == "flip" and i < flip_front_start:
			result.append(src)
			continue
		if mode == "cast" and i < frame_opaque.size() and frame_opaque[i] < int(base_opaque * 0.15):
			result.append(src)
			continue
		var bimg := _fx_frame_image(src)
		if bimg == null:
			result.append(src)
			continue
		var out: Image = bimg.duplicate()
		var flash := 0.0
		if mode == "cast" and i < frame_sat.size():
			flash = clampf((base_sat - frame_sat[i]) / maxf(0.05, base_sat * 0.62), 0.0, 1.0)
		for y in range(16, 96):
			for x in range(16, 72):
				var bp := bimg.get_pixel(x, y)
				var c := cp[(y - 16) * 56 + (x - 16)]
				if mode == "burn":
					if bp.a < 0.02:
						out.set_pixel(x, y, Color(0, 0, 0, 0))
					elif palette.has(_fx_key(bp)):
						out.set_pixel(x, y, Color(c.r, c.g, c.b, bp.a * c.a))
				else:
					if bp.a < 0.02:
						continue
					if mode == "cast" and flash > 0.001:
						out.set_pixel(x, y, Color(
							lerpf(c.r, bp.r, flash),
							lerpf(c.g, bp.g, flash),
							lerpf(c.b, bp.b, flash),
							bp.a * lerpf(c.a, 1.0, flash)
						))
					else:
						out.set_pixel(x, y, Color(c.r, c.g, c.b, bp.a * c.a))
		var tex_out := ImageTexture.create_from_image(out)
		result.append(tex_out)
	if _fx_tex_cache.size() > 16:
		_fx_tex_cache.clear()
	_fx_tex_cache[cache_key] = result
	return result

func _composite_burn_frames(card: CardData) -> Array[Texture2D]:
	_ensure_burn_frames()
	return _composite_card_frames(card, _burn_frames, "burn")

func _burn_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _burn_frames.size():
		overlay.texture = _burn_frames[i]

func _ensure_cast_frames() -> void:
	if not _cast_frames.is_empty():
		return
	for i in range(12):
		var t := load("res://assets/sprites/HUD/cards/cast/frames/cast_%02d.png" % i) as Texture2D
		if t != null:
			_cast_frames.append(t)

func _play_card_cast(at: Vector2, card_size: Vector2, card: CardData = null, step: float = 0.05) -> void:
	_ensure_cast_frames()
	var frames: Array = _cast_frames
	if card != null:
		var comp := _composite_card_frames(card, _cast_frames, "cast")
		if not comp.is_empty():
			frames = comp
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("shoot_magic", 0.05, -6.0)
	var tw := create_tween()
	for i in range(frames.size()):
		tw.tween_callback(_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _frame_at_custom(overlay: TextureRect, frames: Array, i: int) -> void:
	if is_instance_valid(overlay) and i >= 0 and i < frames.size():
		overlay.texture = frames[i]

func _ensure_card_flip_frames() -> void:
	if not _card_flip_frames.is_empty():
		return
	for i in range(12):
		var t := load("res://assets/sprites/HUD/cards/flip_crimson/frames/flip_crimson_%02d.png" % i) as Texture2D
		if t != null:
			_card_flip_frames.append(t)

func _play_card_flip(at: Vector2, card_size: Vector2, card: CardData = null, step: float = 0.048) -> void:
	_ensure_card_flip_frames()
	var frames: Array = _card_flip_frames
	if card != null:
		var comp := _composite_card_frames(card, _card_flip_frames, "flip")
		if not comp.is_empty():
			frames = comp
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("card_flip_1", 0.05, -5.0)
	var tw := create_tween()
	for i in range(frames.size()):
		tw.tween_callback(_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _play_card_place_flip(placed_slot: int, card: CardData = null) -> void:
	var card_sz := PLACED_CARD_FX_SIZE
	var fx_at := _slot_fx_at(placed_slot, card_sz)
	_play_card_flip(fx_at, card_sz, card, 0.025)
	var tw := create_tween()
	tw.tween_interval(0.28)
	tw.tween_callback(_play_card_cast.bind(fx_at, card_sz, card, 0.026))


func _card_flip_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _card_flip_frames.size():
		overlay.texture = _card_flip_frames[i]

func _ensure_level_up_frames() -> void:
	if not _level_up_frames.is_empty():
		return
	for i in range(8):
		var t := load("res://assets/sprites/HUD/notifications/level_up/frames/level_up_%02d.png" % i) as Texture2D
		if t != null:
			_level_up_frames.append(t)

func _play_level_up_banner() -> void:
	_ensure_level_up_frames()
	if _level_up_frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = _level_up_frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var w := 400.0
	var h := 120.0
	overlay.size = Vector2(w, h)
	overlay.position = Vector2((960.0 - w) * 0.5, 90.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 350
	add_child(overlay)
	AudioManager.play("wave_clear", 0.0, -4.0)
	var tw := create_tween()
	var step := 0.07
	for i in range(_level_up_frames.size()):
		tw.tween_callback(_level_up_frame_at.bind(overlay, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_interval(0.8)
	tw.tween_property(overlay, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _level_up_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _level_up_frames.size():
		overlay.texture = _level_up_frames[i]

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

	deck_count_label = Label.new()
	deck_count_label.position = Vector2(-4.0, 148.0)
	deck_count_label.size = Vector2(116.0, 16.0)
	deck_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	deck_count_label.add_theme_font_override("font", FONT_HUD)
	deck_count_label.add_theme_font_size_override("font_size", 9)
	deck_count_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80))
	deck_count_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	deck_count_label.add_theme_constant_override("outline_size", 2)
	deck_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_button.add_child(deck_count_label)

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
	_setup_settings_sidebar()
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
	start_wave_button.pivot_offset = HUD_START_RECT.size * 0.5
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
	if deck_count_label != null and is_instance_valid(deck_count_label):
		deck_count_label.position = Vector2(4.0, -18.0)
		deck_count_label.size = Vector2(card_box.size.x - 8.0, 16.0)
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
		if settings_panel != null and settings_panel.visible:
			settings_panel.close()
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
	codex_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var icon := TextureRect.new()
	icon.texture = TEX_CODEX_BUTTON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(2.0, 2.0)
	icon.size = Vector2(HUD_CODEX_RECT.size.x - 4.0, HUD_CODEX_RECT.size.y - 4.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	codex_button.add_child(icon)

	var lbl := Label.new()
	lbl.name = "CodexLbl"
	lbl.text = "CODEX"
	lbl.position = Vector2(0.0, HUD_CODEX_RECT.size.y - 18.0)
	lbl.size = Vector2(HUD_CODEX_RECT.size.x, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	lbl.add_theme_constant_override("outline_size", 3)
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
		if settings_panel != null and settings_panel.visible:
			settings_panel.close()
		if shop_panel != null and shop_panel.visible:
			shop_panel.close()
		_close_combo_sidebar()
		codex_panel.open()

func _setup_settings_sidebar() -> void:
	settings_button = Button.new()
	settings_button.z_index = 100
	settings_button.text = ""
	settings_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	settings_button.position = HUD_SETTINGS_RECT.position
	settings_button.size = HUD_SETTINGS_RECT.size
	settings_button.pivot_offset = HUD_SETTINGS_RECT.size * 0.5
	settings_button.tooltip_text = "Settings"
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		settings_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())

	var icon := TextureRect.new()
	icon.texture = TEX_SETTINGS_BUTTON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(2.0, 2.0)
	icon.size = Vector2(42.0, 42.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_button.add_child(icon)

	settings_button.mouse_entered.connect(func(): _tween_button_scale(settings_button, 1.07))
	settings_button.mouse_exited.connect(func(): _tween_button_scale(settings_button, 1.0))
	settings_button.pressed.connect(_on_settings_button_pressed)
	add_child(settings_button)

	settings_panel = SettingsPanelScript.new()
	settings_panel.set_in_game_mode(true)
	add_child(settings_panel)
	settings_panel.gameplay_changed.connect(_apply_gameplay_settings)
	settings_panel.settings_closed.connect(_apply_gameplay_settings)
	settings_panel.quit_game_requested.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))

func _setup_wave_banner() -> void:
	wave_banner = Label.new()
	wave_banner.text = ""
	wave_banner.position = Vector2(960.0 * 0.5 - 260.0, 58.0)
	wave_banner.size = Vector2(520.0, 46.0)
	wave_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wave_banner.add_theme_font_override("font", FONT_HUD)
	wave_banner.add_theme_font_size_override("font_size", 26)
	wave_banner.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	wave_banner.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	wave_banner.add_theme_constant_override("outline_size", 6)
	wave_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave_banner.z_index = 95
	wave_banner.visible = false
	wave_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	wave_banner.pivot_offset = wave_banner.size * 0.5
	add_child(wave_banner)

func show_wave_banner(text: String, color: Color = Color(1.0, 0.92, 0.45), dur: float = 1.6) -> void:
	if wave_banner == null or not is_instance_valid(wave_banner):
		return
	wave_banner.text = text
	wave_banner.add_theme_color_override("font_color", color)
	wave_banner.visible = true
	wave_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	wave_banner.scale = Vector2(0.85, 0.85)
	if wave_banner_tween != null and wave_banner_tween.is_valid():
		wave_banner_tween.kill()
	wave_banner_tween = create_tween()
	wave_banner_tween.tween_property(wave_banner, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	wave_banner_tween.parallel().tween_property(wave_banner, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	wave_banner_tween.tween_interval(maxf(0.0, dur - 0.75))
	wave_banner_tween.tween_property(wave_banner, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	wave_banner_tween.tween_callback(func():
		if is_instance_valid(wave_banner):
			wave_banner.visible = false
	)

func _setup_victory_overlay() -> void:
	victory_overlay = Control.new()
	victory_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	victory_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	victory_overlay.visible = false
	victory_overlay.z_index = 200
	add_child(victory_overlay)

	var dim := ColorRect.new()
	dim.color = UITheme.DIM_COLOR
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	victory_overlay.add_child(dim)

	var panel := Panel.new()
	panel.size = Vector2(490.0, 384.0)
	panel.position = Vector2((960.0 - panel.size.x) * 0.5, (540.0 - panel.size.y) * 0.5)
	panel.pivot_offset = panel.size * 0.5
	panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	victory_overlay.add_child(panel)

	var ribbon := TextureRect.new()
	ribbon.name = "ResultRibbon"
	ribbon.texture = UITheme.TEX_RIBBON_GOLD
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((panel.size.x - 270.0) * 0.5, 16.0)
	ribbon.size = Vector2(270.0, 48.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(ribbon)

	var title := Label.new()
	_victory_title = title
	title.text = "VICTORY"
	title.position = Vector2(0.0, 3.0)
	title.size = Vector2(ribbon.size.x, 38.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_HUD)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 5)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	var subtitle := Label.new()
	_victory_subtitle = subtitle
	subtitle.text = "All waves cleared. The realm is safe."
	subtitle.position = Vector2(36.0, 68.0)
	subtitle.size = Vector2(panel.size.x - 72.0, 22.0)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", FONT_BODY)
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	subtitle.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	subtitle.add_theme_constant_override("outline_size", 2)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(subtitle)

	var div := TextureRect.new()
	div.texture = UITheme.TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = Vector2((panel.size.x - 220.0) * 0.5, 92.0)
	div.size = Vector2(220.0, 12.0)
	div.modulate = Color(1.0, 0.92, 0.72, 0.85)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div)

	var parchment := TextureRect.new()
	parchment.texture = UITheme.TEX_PARCHMENT_MED
	parchment.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parchment.stretch_mode = TextureRect.STRETCH_SCALE
	parchment.position = Vector2(54.0, 110.0)
	parchment.size = Vector2(panel.size.x - 108.0, 178.0)
	parchment.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parchment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(parchment)

	var stats := Label.new()
	stats.name = "VictoryStats"
	stats.position = Vector2(24.0, 18.0)
	stats.size = Vector2(parchment.size.x - 48.0, parchment.size.y - 36.0)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stats.add_theme_font_override("font", FONT_BODY)
	stats.add_theme_font_size_override("font_size", 12)
	stats.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	stats.add_theme_constant_override("line_spacing", 5)
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parchment.add_child(stats)

	var btn := Button.new()
	btn.text = "PLAY AGAIN"
	btn.position = Vector2(54.0, 304.0)
	btn.size = Vector2(182.0, 42.0)
	btn.pivot_offset = btn.size * 0.5
	UITheme.style_medieval_button(btn, 13)
	btn.mouse_entered.connect(func(): _tween_button_scale(btn, 1.04))
	btn.mouse_exited.connect(func(): _tween_button_scale(btn, 1.0))
	btn.pressed.connect(func(): get_tree().reload_current_scene())
	panel.add_child(btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.position = Vector2(panel.size.x - 54.0 - 182.0, 304.0)
	menu_btn.size = Vector2(182.0, 42.0)
	menu_btn.pivot_offset = menu_btn.size * 0.5
	UITheme.style_medieval_button(menu_btn, 13, Color(0.86, 0.80, 0.78))
	menu_btn.mouse_entered.connect(func(): _tween_button_scale(menu_btn, 1.04))
	menu_btn.mouse_exited.connect(func(): _tween_button_scale(menu_btn, 1.0))
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn"))
	panel.add_child(menu_btn)

func _show_victory(cleared_wave: int) -> void:
	if victory_overlay == null or not is_instance_valid(victory_overlay):
		return
	var ribbon := victory_overlay.find_child("ResultRibbon", true, false) as TextureRect
	if ribbon != null:
		ribbon.modulate = Color.WHITE
	if _victory_title != null:
		_victory_title.text = "VICTORY"
		_victory_title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
		_victory_title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	if _victory_subtitle != null:
		_victory_subtitle.text = "All waves cleared. The realm is safe."
	var stats: Label = victory_overlay.find_child("VictoryStats", true, false) as Label
	if stats != null:
		stats.text = "Waves cleared: %d\nPeak gold: %d\nRoyal fusions: %d\nUnits placed: %d\nBest hand: %s" % [
			int(codex_stats["waves_cleared"]),
			int(codex_stats["gold_peak"]),
			int(codex_stats["fusions"]),
			int(codex_stats["units_summoned"]),
			str(codex_stats["best_hand"]),
		]
	AudioManager.stop_music()
	AudioManager.stop_ambient()
	AudioManager.play("wave_clear", 0.0, -1.0)
	_play_level_up_banner()
	victory_overlay.visible = true
	victory_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tw := create_tween()
	tw.tween_property(victory_overlay, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _show_defeat(reason: String) -> void:
	if victory_overlay == null or not is_instance_valid(victory_overlay):
		return
	var ribbon := victory_overlay.find_child("ResultRibbon", true, false) as TextureRect
	if ribbon != null:
		ribbon.modulate = Color(0.84, 0.42, 0.40)
	if _victory_title != null:
		_victory_title.text = "YOU LOST"
		_victory_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.78))
		_victory_title.add_theme_color_override("font_outline_color", Color(0.24, 0.04, 0.04))
	if _victory_subtitle != null:
		_victory_subtitle.text = reason
	var stats: Label = victory_overlay.find_child("VictoryStats", true, false) as Label
	if stats != null:
		stats.text = "Waves survived: %d\nPeak gold: %d\nRoyal fusions: %d\nUnits placed: %d\nBest hand: %s" % [
			int(codex_stats["waves_cleared"]),
			int(codex_stats["gold_peak"]),
			int(codex_stats["fusions"]),
			int(codex_stats["units_summoned"]),
			str(codex_stats["best_hand"]),
		]
	AudioManager.stop_music()
	AudioManager.stop_ambient()
	AudioManager.play("game_over", 0.0, -2.0)
	victory_overlay.visible = true
	victory_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tw := create_tween()
	tw.tween_property(victory_overlay, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _setup_prep_timer() -> void:
	var timer_pill := Panel.new()
	timer_pill.position = Vector2(436.0, 100.0)
	timer_pill.size = Vector2(94.0, 20.0)
	timer_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 5))
	add_child(timer_pill)

	prep_timer_label = Label.new()
	prep_timer_label.position = Vector2(436.0, 100.0)
	prep_timer_label.size = Vector2(94.0, 20.0)
	prep_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prep_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prep_timer_label.add_theme_font_override("font", FONT_HUD)
	prep_timer_label.add_theme_font_size_override("font_size", 10)
	prep_timer_label.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	prep_timer_label.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	prep_timer_label.add_theme_constant_override("outline_size", 2)
	prep_timer_label.mouse_filter = Control.MOUSE_FILTER_STOP
	prep_timer_label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	prep_timer_label.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			prep_countdown = prep_timer_seconds
	)
	add_child(prep_timer_label)

	auto_start_toggle = Button.new()
	auto_start_toggle.position = Vector2(438.0, 122.0)
	auto_start_toggle.size = Vector2(90.0, 18.0)
	auto_start_toggle.focus_mode = Control.FOCUS_NONE
	auto_start_toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	auto_start_toggle.add_theme_font_override("font", FONT_HUD)
	auto_start_toggle.add_theme_font_size_override("font_size", 8)
	auto_start_toggle.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	auto_start_toggle.add_theme_color_override("font_hover_color", UITheme.GOLD_TEXT)
	auto_start_toggle.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	auto_start_toggle.add_theme_constant_override("outline_size", 2)
	var auto_sb := UITheme.make_box_sb(Color(0.065, 0.042, 0.036, 0.84), UITheme.BRONZE_MUTED, 1, 4)
	var auto_hover_sb := UITheme.make_box_sb(UITheme.OAK_HOVER, UITheme.GOLD_BORDER, 1, 4)
	auto_start_toggle.add_theme_stylebox_override("normal", auto_sb)
	auto_start_toggle.add_theme_stylebox_override("hover", auto_hover_sb)
	auto_start_toggle.add_theme_stylebox_override("pressed", auto_sb)
	auto_start_toggle.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	auto_start_toggle.pressed.connect(func():
		auto_start_enabled = not auto_start_enabled
		_update_auto_start_toggle()
	)
	add_child(auto_start_toggle)
	_update_auto_start_toggle()

func _setup_minimap() -> void:
	minimap = Control.new()
	minimap.position = Vector2(850.0, 472.0)
	minimap.size = Vector2(100.0, 56.0)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.z_index = 5
	add_child(minimap)

	var frame := Panel.new()
	frame.position = Vector2(-2.0, -2.0)
	frame.size = minimap.size + Vector2(4.0, 4.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = -1
	frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 2, 4))
	minimap.add_child(frame)

	minimap_bg = TextureRect.new()
	minimap_bg.texture = TEX_MINIMAP
	minimap_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap_bg.stretch_mode = TextureRect.STRETCH_SCALE
	minimap_bg.size = minimap.size
	minimap_bg.modulate = Color(0.94, 0.90, 0.82, 0.96)
	minimap_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	minimap_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(minimap_bg)

	var lbl := Label.new()
	lbl.text = "MAP"
	lbl.position = Vector2(0.0, -16.0)
	lbl.size = Vector2(100.0, 14.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(lbl)

	_minimap_dots = _MinimapDotsLayer.new()
	_minimap_dots.position = Vector2.ZERO
	_minimap_dots.size = minimap.size
	_minimap_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap_dots.z_index = 2
	minimap.add_child(_minimap_dots)

func _update_minimap(force: bool = false) -> void:
	if _minimap_dots == null or not is_instance_valid(_minimap_dots) or (minimap != null and not minimap.visible):
		return
	var dots_layer := _minimap_dots as _MinimapDotsLayer
	if dots_layer == null:
		return
	var u_pts := PackedVector2Array()
	if board_manager != null:
		for u in board_manager.slot_units:
			if u != null and is_instance_valid(u):
				var p: Vector2 = u.global_position
				u_pts.append(Vector2((p.x - ARENA_WORLD.position.x) / ARENA_WORLD.size.x * minimap.size.x, (p.y - ARENA_WORLD.position.y) / ARENA_WORLD.size.y * minimap.size.y))
	var e_pts := PackedVector2Array()
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e):
			var p: Vector2 = e.global_position
			e_pts.append(Vector2((p.x - ARENA_WORLD.position.x) / ARENA_WORLD.size.x * minimap.size.x, (p.y - ARENA_WORLD.position.y) / ARENA_WORLD.size.y * minimap.size.y))
	if not force and u_pts == dots_layer.unit_pts and e_pts == dots_layer.enemy_pts:
		return
	dots_layer.unit_pts = u_pts
	dots_layer.enemy_pts = e_pts
	dots_layer.queue_redraw()

func _setup_low_hp_vignette() -> void:
	_low_hp_vignette = ColorRect.new()
	_low_hp_vignette.color = Color(0.9, 0.15, 0.15, 0.0)
	_low_hp_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_low_hp_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low_hp_vignette.z_index = 60
	add_child(_low_hp_vignette)

func _update_low_hp_vignette() -> void:
	if _low_hp_vignette == null or not is_instance_valid(_low_hp_vignette):
		return
	var low := false
	if board_manager != null:
		for u in board_manager.slot_units:
			if u != null and is_instance_valid(u) and u.max_hp > 0 and (u.hp / u.max_hp) < 0.3:
				low = true
				break
	var target := 0.22 if low else 0.0
	if absf(_low_hp_vignette.color.a - target) < 0.004:
		_low_hp_vignette.color.a = target
		return
	_low_hp_vignette.color.a = lerpf(_low_hp_vignette.color.a, target, 0.15)

func _apply_gameplay_settings() -> void:
	if settings_panel == null or not is_instance_valid(settings_panel):
		return
	auto_start_enabled = settings_panel.auto_start_enabled
	prep_timer_seconds = settings_panel.prep_timer_seconds
	if minimap != null:
		minimap.visible = settings_panel.show_minimap
	if _low_hp_vignette != null:
		_low_hp_vignette.visible = settings_panel.show_vignette
	_update_auto_start_toggle()

func _update_auto_start_toggle() -> void:
	if auto_start_toggle != null:
		auto_start_toggle.text = "AUTO: %s" % ("ON" if auto_start_enabled else "OFF")

func _update_prep_timer_label() -> void:
	if prep_timer_label == null or not is_instance_valid(prep_timer_label):
		return
	var next_text: String
	var next_color: Color
	if not is_prep_phase:
		next_text = "COMBAT"
		next_color = UITheme.BURGUNDY_TEXT
	elif auto_start_enabled and _prep_timer_active:
		next_text = "AUTO %ds" % maxi(0, int(ceil(prep_countdown)))
		next_color = UITheme.GOLD_TEXT if prep_countdown > 5.0 else UITheme.BURGUNDY_TEXT
	else:
		next_text = "MANUAL"
		next_color = UITheme.SUBTLE_TEXT
	var cache_key := "%s_%s" % [next_text, next_color.to_html()]
	if cache_key == _last_prep_timer_key:
		return
	_last_prep_timer_key = cache_key
	prep_timer_label.text = next_text
	prep_timer_label.add_theme_color_override("font_color", next_color)

func _on_settings_button_pressed() -> void:
	if settings_panel == null:
		return
	if settings_panel.visible:
		settings_panel.close()
	else:
		if codex_panel != null and codex_panel.visible:
			codex_panel.close()
		_close_combo_sidebar()
		settings_panel.open()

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

func _make_medieval_sb(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 30
	sb.texture_margin_right = 30
	sb.texture_margin_top = 12
	sb.texture_margin_bottom = 12
	sb.modulate_color = tint
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _on_prep_phase_started(next_wave: int) -> void:
	is_prep_phase = true
	var in_battle := wave_spawner != null and wave_spawner.is_wave_active
	AudioManager.set_music_mode("battle" if in_battle else "prep")
	AudioManager.set_ambient_mode("battle" if in_battle else "prep")
	_prep_timer_active = auto_start_enabled
	prep_countdown = prep_timer_seconds
	_update_prep_timer_label()
	_pending_draws = 0
	current_draw_cost = BASE_DRAW_COST
	is_selecting_hand_fusion = false
	board_manager.reset_units_to_pedestals()
	if prep_gallery:
		prep_gallery.visible = false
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
	is_selecting_hand_fusion = false
	board_manager.set_deploy_preview(false)
	_prep_timer_active = false
	AudioManager.set_music_mode("battle")
	AudioManager.set_ambient_mode("storm" if active_wave >= 5 else "battle")
	show_wave_banner("WAVE %d" % active_wave, Color(1.0, 0.92, 0.45), 1.5)
	_refresh_hand_poker_state()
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
	AudioManager.play("card_flip", 0.05, -7.0)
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
		for rank in range(2, 15):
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



func _card_id(card: CardData) -> String:
	if card == null:
		return ""
	if card.is_joker:
		return "joker_" + ("moon" if card.card_name.to_lower().contains("moon") else "sun")
	return "s%d_r%d" % [card.suit, card.rank]

func _get_card_texture(card: CardData) -> Texture2D:
	if card == null:
		return null
	if card.is_joker:
		var joker_file := "joker_moon.png" if card.card_name.to_lower().contains("moon") else "joker_sun.png"
		return load(CARD_TEX_DIR + joker_file) as Texture2D
	var prefix: String = CARD_SUIT_PREFIX.get(card.suit, "wyvern")
	var suffix: String = CARD_RANK_SUFFIX.get(card.rank, str(card.rank))
	return load(CARD_TEX_DIR + "%s_%s.png" % [prefix, suffix]) as Texture2D

func _get_next_draw_cost(cost: int) -> int:
	return maxi(cost + 10, int(round(float(cost) * DRAW_COST_GROWTH / 10.0)) * 10)


func _draw_one_card(free_draw: bool = false) -> void:
	if hand.size() + _pending_draws >= MAX_HAND_SIZE:
		return
	if not free_draw:
		if not is_prep_phase:
			return
		if not wave_spawner.spend_chips(current_draw_cost):
			hand_status_label.text = "NEED %dG TO DRAW!" % current_draw_cost
			return
		current_draw_cost = _get_next_draw_cost(current_draw_cost)
		_pending_draws += 1
		AudioManager.play("bag_handle", 0.06, -5.0)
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
	var cid := _card_id(card)
	if not discovered_cards.has(cid):
		discovered_cards.append(cid)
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
	if _is_card_outline_eligible(card):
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
	_refresh_hand_poker_state()

func _update_draw_button_text() -> void:
	var enabled := is_prep_phase and (hand.size() + _pending_draws) < MAX_HAND_SIZE and not _shuffling
	draw_button.disabled = not enabled
	draw_button.modulate = Color.WHITE if enabled else Color(0.93, 0.93, 0.96, 1.0)
	draw_button.tooltip_text = "Draw a card (%dG)  [Resets next wave]" % current_draw_cost
	if deck_count_label != null and is_instance_valid(deck_count_label):
		deck_count_label.text = "%dG  DECK %d" % [current_draw_cost, deck.size()]
	_update_draw_stack()

func _unhandled_input(event: InputEvent) -> void:
	if not is_prep_phase or not is_selecting_hand_fusion:
		return
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
		_cancel_hand_fusion_selection()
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

		var tip := "%s  %s\n%s" % [card.get_rank_label(), card.get_suit_symbol(), card.card_name]
		if not card.is_joker:
			tip += "\n%s" % SUIT_INFO[card.suit]["role"]
		if card.evolution_tier >= 2:
			tip += "\nTier %d" % card.evolution_tier
		if settings_panel == null or settings_panel.show_tooltips:
			card_node.tooltip_text = tip
		else:
			card_node.tooltip_text = ""
		card_node.mouse_entered.connect(func():
			if _dragging_idx == -1:
				_hovered_idx = card_nodes.find(card_node)
		)
		card_node.mouse_exited.connect(func():
			if _dragging_idx == -1 and _hovered_idx == card_nodes.find(card_node):
				_hovered_idx = -1
		)
		card_node.gui_input.connect(_on_card_gui_input.bind(card_node))
	_refresh_hand_poker_state()

func _process(delta: float) -> void:
	var count := card_nodes.size()
	if count > 0:
		var card_size := Vector2(66, 99)
		var center_x := hand_container.size.x * 0.5
		var base_y := -44.0
		var max_fan_deg := 0.0
		var spacing_x := 54.0
		var combo_indices: Array = current_hand_result.get("slot_indices", [])
		var has_combo := is_prep_phase and int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE)) != PokerEvaluator.HandType.NONE

		for i in range(count):
			var node := card_nodes[i]
			if not is_instance_valid(node):
				continue

			var in_combo := has_combo and (i in combo_indices)
			if is_selecting_hand_fusion:
				node.modulate = Color(1.22, 1.18, 0.85, 1.0) if in_combo else Color(0.68, 0.68, 0.72, 1.0)
			else:
				node.modulate = Color(1.06, 1.04, 0.96, 1.0) if in_combo else Color.WHITE

			if i == _dragging_idx:
				var mouse_pos := get_viewport().get_mouse_position()
				var over_arena := mouse_pos.y < ARENA_DROP_Y_LIMIT
				var target_scale := Vector2(0.45, 0.45) if (over_arena and _did_drag_move) else Vector2.ONE
				node.scale = node.scale.lerp(target_scale, delta * 22.0)
				node.rotation_degrees = lerpf(node.rotation_degrees, 0.0, delta * 20.0)
				node.z_index = 100
				continue

			var t := 0.0 if count == 1 else (float(i) / float(count - 1)) * 2.0 - 1.0
			var is_hovered := (i == _hovered_idx and _dragging_idx == -1)

			var target_x := center_x + (t * spacing_x * (count - 1) * 0.5) - (card_size.x * 0.5)
			var lift_y := 0.0
			if is_hovered:
				lift_y = 24.0
			elif in_combo:
				lift_y = 10.0
			var target_y := base_y - lift_y
			var target_rot := 0.0 if is_hovered else (t * max_fan_deg)

			node.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
			node.scale = node.scale.lerp(Vector2.ONE, delta * 22.0)
			node.position = node.position.lerp(Vector2(target_x, target_y), delta * 18.0)
			node.rotation_degrees = lerpf(node.rotation_degrees, target_rot, delta * 18.0)
			node.z_index = 25 if is_hovered else (12 + i if in_combo else i)

	if is_prep_phase and start_wave_button != null and is_instance_valid(start_wave_button):
		_orb_pulse_t += delta
		var sc := 1.0 + 0.04 * sin(_orb_pulse_t * 2.2)
		start_wave_button.scale = Vector2(sc, sc)
	else:
		if start_wave_button != null and is_instance_valid(start_wave_button):
			start_wave_button.scale = Vector2.ONE

	if is_prep_phase and _prep_timer_active and auto_start_enabled:
		prep_countdown -= delta
		if prep_countdown <= 0.0:
			_prep_timer_active = false
			prep_countdown = 0.0
			_on_start_wave_pressed()
		_update_prep_timer_label()
	elif is_prep_phase:
		_update_prep_timer_label()
	_minimap_timer += delta
	if _minimap_timer >= 0.10:
		_minimap_timer = 0.0
		_update_minimap()
	_update_low_hp_vignette()

func _update_unit_rings() -> void:
	if board_manager == null:
		return
	for i in range(board_manager.slot_units.size()):
		var unit := board_manager.slot_units[i] as BaseUnit
		var card := board_manager.slot_cards[i]
		if unit == null or not is_instance_valid(unit) or card == null:
			continue
		unit.ring_state = "normal"
		unit.queue_redraw()
		unit._setup_rank_badge()

func _on_card_gui_input(event: InputEvent, panel: Control) -> void:
	var idx := card_nodes.find(panel)
	if idx == -1:
		return

	if is_selecting_hand_fusion:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				_cancel_hand_fusion_selection()
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				var combo_indices: Array = current_hand_result.get("slot_indices", [])
				if idx in combo_indices:
					_execute_hand_fusion(idx)
				else:
					_cancel_hand_fusion_selection()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging_idx = idx
			_hovered_idx = idx
			_did_drag_move = false
			_drag_swap_slot = -1
			_drag_start_pos = panel.global_position
			panel.pivot_offset = panel.size * 0.5
			_drag_offset = get_viewport().get_mouse_position() - panel.global_position
			panel.z_index = 100
			AudioManager.play("ui_click", 0.04, -5.0)
		else:
			if _dragging_idx == idx:
				_finish_card_drag(idx)

	elif event is InputEventMouseMotion and _dragging_idx == idx:
		var mouse_pos := get_viewport().get_mouse_position()
		if _did_drag_move and mouse_pos.y < ARENA_DROP_Y_LIMIT:
			panel.pivot_offset = panel.size * 0.5
			panel.global_position = mouse_pos - panel.size * 0.5
		else:
			panel.global_position = mouse_pos - _drag_offset
		if not _did_drag_move and (mouse_pos - (_drag_start_pos + _drag_offset)).length() > 6.0:
			_did_drag_move = true

		if mouse_pos.y >= ARENA_DROP_Y_LIMIT:
			board_manager.set_deploy_preview(false)
			if _drag_swap_slot != -1:
				_drag_swap_slot = -1
				_refresh_hand_poker_state()
			_check_live_hand_reorder(idx, panel.global_position.x + panel.size.x * 0.5)
		elif is_prep_phase:
			var hover_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
			var swap_slot := board_manager.find_unit_near_world(hover_world, 38.0)
			if swap_slot != _drag_swap_slot:
				_drag_swap_slot = swap_slot
				if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
					hand_status_label.text = "DROP TO SWAP WITH %s!" % board_manager.slot_cards[swap_slot].card_name.to_upper()
					hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
				else:
					_refresh_hand_poker_state()
			board_manager.set_deploy_preview(true, hover_world, board_manager.is_in_deploy_zone(hover_world) or swap_slot != -1, swap_slot == -1, -1, swap_slot)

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
			_refresh_hand_poker_state()
			break

func _finish_card_drag(idx: int) -> void:
	for slot in gallery_slots:
		slot.modulate = Color.WHITE
	board_manager.set_deploy_preview(false)
	var mouse_pos := get_viewport().get_mouse_position()
	_dragging_idx = -1
	_hovered_idx = -1
	_drag_swap_slot = -1
	sell_zone_panel.modulate = SELL_IDLE_MOD
	if idx >= 0 and idx < card_nodes.size() and is_instance_valid(card_nodes[idx]):
		var node := card_nodes[idx]
		node.scale = Vector2.ONE
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)

	if idx < 0 or idx >= hand.size():
		return
	var card := hand[idx]

	if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
		var refund := board_manager.get_card_sell_value(card)
		# The card flies from where it was dropped to the arena center, then burns.
		_play_card_to_center_then_burn(mouse_pos, card)
		hand.remove_at(idx)
		codex_stats["cards_sold"] = int(codex_stats["cards_sold"]) + 1
		wave_spawner.add_chips(refund)
		AudioManager.play("fire_whoosh", 0.06, -9.0)
		AudioManager.play("coins_clink", 0.05, -3.0)
		_update_draw_button_text()
		_rebuild_hand_ui()
		return

	if is_prep_phase and _did_drag_move and mouse_pos.y < ARENA_DROP_Y_LIMIT:
		var swap_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
		var swap_slot := board_manager.find_unit_near_world(swap_world, 38.0)
		if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
			var old_card := board_manager.swap_card_with_slot(card, swap_slot)
			if old_card != null:
				_play_card_place_flip(swap_slot, card)
				hand[idx] = old_card
				AudioManager.play("card_flip", 0.04, -2.0)
				_update_draw_button_text()
				_rebuild_hand_ui()
				return

	if not _did_drag_move or mouse_pos.y < ARENA_DROP_Y_LIMIT:
		var deployed := board_manager.get_deployed_unit_count()
		var max_units := board_manager.get_max_deployed_units()
		if deployed >= max_units:
			hand_status_label.text = "SQUAD LIMIT REACHED (%d/%d)!" % [deployed, max_units]
			AudioManager.play("ui_click", 0.0, -6.0)
			return

		var drop_world: Vector2
		if _did_drag_move and mouse_pos.y < ARENA_DROP_Y_LIMIT:
			drop_world = get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
			if not board_manager.is_in_deploy_zone(drop_world):
				hand_status_label.text = "PLACE INSIDE COURTYARD!"
				AudioManager.play("ui_click", 0.0, -6.0)
				return
		else:
			var angle := float(deployed) * 2.39996
			var rad := 16.0 + float(deployed) * 9.0
			drop_world = board_manager.clamp_to_deploy_zone(ArenaBoardManager.DEPLOY_CENTER + Vector2(cos(angle) * rad, sin(angle) * rad * 0.55))

		if board_manager.summon_card_to_pos(card, drop_world):
			var placed_slot: int = board_manager.slot_cards.find(card)
			_play_card_place_flip(placed_slot, card)
			if GameConfig.mode == GameConfig.MODE_TOWER and _did_drag_move:
				if Rect2(416.0, 128.0, 128.0, 165.0).has_point(drop_world):
					board_manager.station_unit_on_tower(placed_slot)
					FloatingText.spawn(get_tree().current_scene, Vector2(480.0, 132.0), "ON TOWER", Color(0.6, 1.0, 0.7))
			codex_stats["units_summoned"] = int(codex_stats["units_summoned"]) + 1
			AudioManager.play("card_flip", 0.04, -2.0)
			hand.remove_at(idx)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return

func _find_pedestal_under(screen_pos: Vector2, max_dist: float = 30.0) -> int:
	if prep_gallery != null and prep_gallery.visible:
		for i in range(gallery_slots.size()):
			if gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
		return -1

	var world_pos := get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var best_slot := -1
	var best_dist := max_dist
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
	if is_selecting_hand_fusion:
		_cancel_hand_fusion_selection()
		return
	_refresh_hand_poker_state()
	if int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE)) == PokerEvaluator.HandType.NONE:
		return
	is_selecting_hand_fusion = true
	hand_status_label.text = "CLICK A CARD TO FUSE %s (RMB CANCEL)" % current_hand_result["name"]
	hand_status_label.add_theme_color_override("font_color", Color(0.45, 0.98, 1.0))
	AudioManager.play("ui_click", 0.0, -3.0)


func _cancel_hand_fusion_selection() -> void:
	if not is_selecting_hand_fusion:
		return
	is_selecting_hand_fusion = false
	_refresh_hand_poker_state()


func _refresh_hand_poker_state() -> void:
	current_hand_result = PokerEvaluator.evaluate_board(hand)
	if not is_prep_phase or int(current_hand_result["hand_type"]) == PokerEvaluator.HandType.NONE:
		is_selecting_hand_fusion = false
	_on_hand_evaluated(current_hand_result)


func _estimate_card_base_stats(card: CardData) -> Vector2:
	if card == null:
		return Vector2.ZERO
	var rank_mult := 1.0 + float(card.rank - 2) * 0.06
	var tier_mult := 1.0 + float(card.evolution_tier - 1) * 0.45
	var base_hp := 95.0
	var base_atk := 16.0
	match card.suit:
		CardData.Suit.SPADE:
			base_hp = 85.0
			base_atk = 24.0
		CardData.Suit.HEART:
			base_hp = 90.0
			base_atk = 14.0
		CardData.Suit.CLUB:
			base_hp = 165.0
			base_atk = 22.0
		CardData.Suit.DIAMOND:
			base_hp = 78.0
			base_atk = 21.0
	return Vector2(base_hp * rank_mult * tier_mult + card.bonus_hp, base_atk * rank_mult * tier_mult + card.bonus_atk)


func _execute_hand_fusion(anchor_idx: int) -> void:
	var hand_type: int = int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE))
	var indices: Array = current_hand_result.get("slot_indices", [])
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty() or not (anchor_idx in indices):
		_cancel_hand_fusion_selection()
		return
	if anchor_idx < 0 or anchor_idx >= hand.size():
		_cancel_hand_fusion_selection()
		return

	is_selecting_hand_fusion = false
	var hand_name: String = current_hand_result["name"]
	var result_card: CardData = hand[anchor_idx].duplicate()
	var prev_hand := board_manager._resolve_card_hand_rank(result_card) if board_manager != null else 0
	var is_higher_combo := hand_type > prev_hand
	var inherit_ratio := 0.15

	if is_higher_combo and hand_type in [
		PokerEvaluator.HandType.STRAIGHT,
		PokerEvaluator.HandType.FLUSH,
		PokerEvaluator.HandType.FULL_HOUSE,
		PokerEvaluator.HandType.STRAIGHT_FLUSH,
		PokerEvaluator.HandType.ROYAL_FLUSH
	] and result_card.is_joker:
		var fallback_suit: int = current_hand_result.get("three_suit", -1)
		if fallback_suit == -1:
			for idx in indices:
				var c := hand[idx]
				if c != null and not c.is_joker:
					fallback_suit = c.suit
					break
		if fallback_suit != -1:
			result_card.suit = fallback_suit
		result_card.is_joker = false
		result_card.card_name = board_manager._get_suit_unit_name(result_card.suit) if board_manager != null else result_card.card_name

	var base_name := board_manager._get_base_unit_name(result_card.card_name) if board_manager != null else result_card.card_name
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
				var sc := hand[idx]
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
	var old_tier: int = hand[anchor_idx].evolution_tier
	result_card.evolution_tier = maxi(result_card.evolution_tier, old_tier)

	for idx in indices:
		if idx == anchor_idx:
			continue
		var sac_card := hand[idx]
		if sac_card != null:
			var sac_stats := _estimate_card_base_stats(sac_card)
			result_card.bonus_hp += maxf(10.0, sac_stats.x * inherit_ratio)
			result_card.bonus_atk += maxf(3.0, sac_stats.y * inherit_ratio)
			if not result_card.inherited_suits.has(sac_card.suit):
				result_card.inherited_suits.append(sac_card.suit)

	var fx_pos := Vector2(450.0, 400.0)
	if anchor_idx < card_nodes.size() and is_instance_valid(card_nodes[anchor_idx]):
		fx_pos = card_nodes[anchor_idx].global_position

	hand[anchor_idx] = result_card
	var to_remove: Array[int] = []
	for idx in indices:
		if idx != anchor_idx:
			to_remove.append(int(idx))
	to_remove.sort()
	to_remove.reverse()
	for r_idx in to_remove:
		hand.remove_at(r_idx)

	_play_card_cast(fx_pos, Vector2(66.0, 99.0), result_card)
	AudioManager.play("magic_ui_2", 0.04, -3.0)
	if result_card.ascended_form != CardData.AscendedForm.NONE:
		AudioManager.play("hand_synergy", 0.0, -2.0)
	else:
		AudioManager.play("wave_clear", 0.0, -2.0)
	_on_merge_executed(hand_name)
	_update_draw_button_text()
	_rebuild_hand_ui()


func _on_hand_evaluated(result: Dictionary) -> void:
	var hand_name: String = result["name"]
	if int(result["hand_type"]) > int(codex_stats["best_hand_type"]):
		codex_stats["best_hand_type"] = int(result["hand_type"])
		codex_stats["best_hand"] = hand_name
	var deployed := board_manager.get_deployed_unit_count() if board_manager != null else 0
	var max_units := board_manager.get_max_deployed_units() if board_manager != null else 6
	if is_selecting_hand_fusion:
		hand_status_label.text = "CLICK A CARD TO FUSE %s (RMB CANCEL)" % hand_name
	else:
		hand_status_label.text = "HAND: %s  |  UNITS %d/%d" % [hand_name, deployed, max_units]
	var ht := int(result["hand_type"])
	var hcol := UITheme.SUBTLE_TEXT
	if is_selecting_hand_fusion:
		hcol = Color(0.45, 0.98, 1.0)
	elif ht >= int(PokerEvaluator.HandType.STRAIGHT_FLUSH):
		hcol = UITheme.GOLD_TEXT
	elif ht >= int(PokerEvaluator.HandType.STRAIGHT):
		hcol = UITheme.GREEN_TEXT
	elif ht >= int(PokerEvaluator.HandType.PAIR):
		hcol = UITheme.CREAM_TEXT
	hand_status_label.add_theme_color_override("font_color", hcol)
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
	FloatingText.spawn(get_tree().current_scene, Vector2(480.0, 360.0), "FUSED: %s!" % hand_name, Color(1.0, 0.88, 0.35), true)
	_update_unit_rings()
