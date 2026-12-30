# res://scripts/ui/BlacksmithWindow.gd
class_name BlacksmithWindow
extends Control

signal closed

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const CARD_TEX_DIR := "res://assets/sprites/cards/RoyalSquad_pixel/native_64x96/"
const TEX_WORKSHOP_BG := preload("res://assets/sprites/ui/tavern/workstations/blacksmith_workshop_bg.png")
const TEX_BLACKSMITH_SHEET := preload("res://assets/sprites/ui/tavern/workstations/blacksmith_sheet/Master_Blacksmith-Idle.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_EMBER := preload("res://assets/sprites/ui/tavern/workstations/forge_ember.png")
const TEX_ANVIL_ICO := preload("res://assets/sprites/ui/codex_sheet/res_anvil.png")

const WINDOW_W := 656.0
const WINDOW_H := 384.0
const WINDOW_Y_BIAS := 35.0

const SUIT_TABS := [
	{"id": CardData.Suit.SPADE, "label": "WYVERN", "icon": preload("res://assets/sprites/ui/codex_sheet/suit_spade.png")},
	{"id": CardData.Suit.HEART, "label": "PHOENIX", "icon": preload("res://assets/sprites/ui/codex_sheet/suit_heart.png")},
	{"id": CardData.Suit.CLUB, "label": "GOLEM", "icon": preload("res://assets/sprites/ui/codex_sheet/suit_club.png")},
	{"id": CardData.Suit.DIAMOND, "label": "ARCHER", "icon": preload("res://assets/sprites/ui/codex_sheet/suit_diamond.png")},
	{"id": -1, "label": "JOKER", "icon": preload("res://assets/sprites/ui/codex_sheet/suit_jester.png")},
]

var _dim: ColorRect
var _win: Panel
var _win_w: float = WINDOW_W
var _win_h: float = WINDOW_H
var _gold_lbl: Label
var _ember_lbl: Label
var _mode_forge_btn: Button
var _mode_tiers_btn: Button
var _forge_view: Control
var _tiers_view: Control

var _suit_btns: Dictionary = {}
var _card_grid: GridContainer
var _card_cells: Array[Button] = []
var _selected_suit_tab: int = CardData.Suit.SPADE
var _selected_card: CardData = null

var _blacksmith_sprite: AnimatedSprite2D
var _anvil_sparks: CPUParticles2D
var _furnace_embers: CPUParticles2D
var _flash_rect: ColorRect

var _orig_tex: TextureRect
var _orig_lvl_lbl: Label
var _orig_name_lbl: Label
var _orig_stats_lbl: Label

var _up_tex: TextureRect
var _up_lvl_lbl: Label
var _up_name_lbl: Label
var _up_stats_lbl: Label
var _up_delta_lbl: Label
var _up_frame: Panel

var _cost_gold_lbl: Label
var _cost_ember_lbl: Label
var _forge_btn: Button
var _status_lbl: Label
var _smith_quote_lbl: Label

# Fusion Tiers preview state
var _tier_btns: Array[Button] = []
var _tier_idx: int = 0
var _tier_suit: int = CardData.Suit.SPADE
var _tier_suit_btns: Dictionary = {}
var _tier_tex: TextureRect
var _tier_title: Label
var _tier_sub: Label
var _tier_stats: Label
var _tier_note: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	z_index = 110
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_dim = ColorRect.new()
	_dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var is_mob := UITheme._is_mobile_layout()
	_win_w = 784.0 if is_mob else WINDOW_W
	_win_h = 414.0 if is_mob else WINDOW_H
	var y_bias := 12.0 if is_mob else WINDOW_Y_BIAS
	_win = Panel.new()
	_win.anchor_left = 0.5
	_win.anchor_right = 0.5
	_win.anchor_top = 0.5
	_win.anchor_bottom = 0.5
	_win.offset_left = -_win_w * 0.5
	_win.offset_right = _win_w * 0.5
	_win.offset_top = -_win_h * 0.5 + y_bias
	_win.offset_bottom = _win_h * 0.5 + y_bias
	_win.size = Vector2(_win_w, _win_h)
	_win.pivot_offset = _win.size * 0.5
	_win.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_shaped_frame(_win, UITheme.TEX_FRAME_BLACKSMITH, Rect2(25.0, 26.0, 300.0, 175.0), Vector2(_win_w, _win_h))
	add_child(_win)

	_build_header()
	_build_forge_view()
	_build_tiers_view()
	_select_mode(0)

	_selected_card = _make_card_obj(CardData.Suit.SPADE, 14, false, false)
	if not GameConfig.profile_changed.is_connected(_on_profile_changed):
		GameConfig.profile_changed.connect(_on_profile_changed)
	_refresh_all()


func _build_iron_border_accents() -> void:
	# Forged wrought-iron corner brackets with brass rivets
	var corners := [
		Vector2(6.0, 6.0),
		Vector2(_win_w - 14.0, 6.0),
		Vector2(6.0, _win_h - 14.0),
		Vector2(_win_w - 14.0, _win_h - 14.0),
	]
	for cp in corners:
		var rivet := Panel.new()
		rivet.position = cp
		rivet.size = Vector2(8.0, 8.0)
		rivet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rivet.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.76, 0.56, 0.24), Color(0.24, 0.14, 0.06), 1, 4))
		_win.add_child(rivet)


func _build_header() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var bar := Panel.new()
	bar.position = Vector2(8.0, 6.0)
	bar.size = Vector2(_win_w - 16.0, 42.0 if is_mob else 38.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.055, 0.040, 0.036, 0.94), Color(0.48, 0.36, 0.22, 0.88), 1, 6))
	_win.add_child(bar)

	var anvil_ico := TextureRect.new()
	anvil_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	anvil_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anvil_ico.texture = TEX_ANVIL_ICO
	anvil_ico.position = Vector2(10.0, 9.0 if is_mob else 7.0)
	anvil_ico.size = Vector2(24.0, 24.0)
	anvil_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anvil_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(anvil_ico)

	var title := Label.new()
	title.text = "BLACKSMITH FORGE"
	title.position = Vector2(40.0, 9.0 if is_mob else 7.0)
	title.size = Vector2(236.0 if is_mob else 190.0, 24.0)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", UITheme.mob_font(14, 17))
	title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	title.add_theme_constant_override("outline_size", 3)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(title)

	# Mode Toggle: Card Upgrade vs Fusion Tier Reference
	var tab_x0 := 284.0 if is_mob else 236.0
	var tab_w := 98.0 if is_mob else 80.0
	var tab_h := 30.0 if is_mob else 26.0
	_mode_forge_btn = Button.new()
	UITheme.style_tab_button(_mode_forge_btn, true, UITheme.mob_font(8, 11))
	_mode_forge_btn.text = "UPGRADE"
	_mode_forge_btn.position = Vector2(tab_x0, 6.0)
	_mode_forge_btn.size = Vector2(tab_w, tab_h)
	_mode_forge_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		_select_mode(0)
	)
	bar.add_child(_mode_forge_btn)

	_mode_tiers_btn = Button.new()
	UITheme.style_tab_button(_mode_tiers_btn, false, UITheme.mob_font(8, 11))
	_mode_tiers_btn.text = "FUSIONS"
	_mode_tiers_btn.position = Vector2(tab_x0 + tab_w + 6.0, 6.0)
	_mode_tiers_btn.size = Vector2(tab_w, tab_h)
	_mode_tiers_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		_select_mode(1)
	)
	bar.add_child(_mode_tiers_btn)

	# Resource Display Pill
	var res_w := 214.0 if is_mob else 180.0
	var res_box := Panel.new()
	res_box.position = Vector2(bar.size.x - res_w - 46.0 if is_mob else 412.0, 6.0)
	res_box.size = Vector2(res_w, tab_h)
	res_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.09, 0.06, 0.04, 0.96), UITheme.GOLD_BORDER_SUBTLE, 1, 5))
	bar.add_child(res_box)

	var g_ico := TextureRect.new()
	g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g_ico.texture = TEX_COIN
	g_ico.position = Vector2(8.0, 7.0 if is_mob else 5.0)
	g_ico.size = Vector2(16.0, 16.0)
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_box.add_child(g_ico)

	_gold_lbl = Label.new()
	_gold_lbl.clip_text = true
	_gold_lbl.position = Vector2(28.0, 5.0 if is_mob else 3.0)
	_gold_lbl.size = Vector2(84.0 if is_mob else 68.0, 20.0)
	_gold_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_gold_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_gold_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	res_box.add_child(_gold_lbl)

	var e_ico := TextureRect.new()
	e_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	e_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	e_ico.texture = TEX_EMBER
	e_ico.position = Vector2(120.0 if is_mob else 104.0, 6.0 if is_mob else 4.0)
	e_ico.size = Vector2(18.0, 18.0)
	e_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_box.add_child(e_ico)

	_ember_lbl = Label.new()
	_ember_lbl.clip_text = true
	_ember_lbl.position = Vector2(142.0 if is_mob else 126.0, 5.0 if is_mob else 3.0)
	_ember_lbl.size = Vector2(58.0 if is_mob else 46.0, 20.0)
	_ember_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ember_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_ember_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_ember_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34))
	res_box.add_child(_ember_lbl)

	# Close Button
	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = UITheme.TEX_CLOSE_BTN
	close_btn.expand_icon = true
	close_btn.position = Vector2(bar.size.x - 36.0, 2.0)
	close_btn.size = Vector2(34.0, 34.0)
	close_btn.pivot_offset = Vector2(17.0, 17.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = "Close Blacksmith (Esc)"
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	close_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2(1.10, 1.10), 0.12)
	)
	close_btn.mouse_exited.connect(func():
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2.ONE, 0.12)
	)
	close_btn.pressed.connect(close)
	bar.add_child(close_btn)


func _build_forge_view() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 52.0 if is_mob else 48.0
	_forge_view = Control.new()
	_forge_view.position = Vector2(8.0, top_y)
	_forge_view.size = Vector2(_win_w - 16.0, _win_h - top_y - 6.0)
	_forge_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_forge_view)

	# Left Column: Card Selection Rack
	var rack_w := 244.0 if is_mob else 204.0
	var rack := Panel.new()
	rack.position = Vector2(0.0, 0.0)
	rack.size = Vector2(rack_w, _forge_view.size.y)
	rack.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.055, 0.038, 0.034, 0.94), Color(0.42, 0.32, 0.20, 0.88), 1, 7))
	_forge_view.add_child(rack)

	var rack_lbl := Label.new()
	rack_lbl.clip_text = true
	rack_lbl.text = "SELECT CARD"
	rack_lbl.position = Vector2(4.0, 5.0)
	rack_lbl.size = Vector2(rack_w - 8.0, 18.0)
	rack_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rack_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	rack_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	rack_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	rack.add_child(rack_lbl)

	# 5 Suit Tabs
	var tab_w_r := 44.0 if is_mob else 36.0
	var tab_step_r := 47.0 if is_mob else 39.0
	var tx := 6.0
	for st_info in SUIT_TABS:
		var sid: int = int(st_info["id"])
		var btn := Button.new()
		UITheme.style_tab_button(btn, sid == _selected_suit_tab, UITheme.mob_font(8, 10))
		btn.position = Vector2(tx, 26.0 if is_mob else 24.0)
		btn.size = Vector2(tab_w_r, 30.0 if is_mob else 26.0)
		btn.icon = st_info["icon"]
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.tooltip_text = str(st_info["label"])
		btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -5.0)
			_selected_suit_tab = sid
			_populate_card_rack()
		)
		rack.add_child(btn)
		_suit_btns[sid] = btn
		tx += tab_step_r

	var sc := ScrollContainer.new()
	sc.position = Vector2(6.0 if is_mob else 5.0, 60.0 if is_mob else 54.0)
	sc.size = Vector2(rack_w - 12.0 if is_mob else 194.0, rack.size.y - (66.0 if is_mob else 60.0))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rack.add_child(sc)
	UITheme.style_scrollbar(sc)

	_card_grid = GridContainer.new()
	_card_grid.columns = 3
	_card_grid.add_theme_constant_override("h_separation", 6 if is_mob else 4)
	_card_grid.add_theme_constant_override("v_separation", 6 if is_mob else 5)
	sc.add_child(_card_grid)

	# Right Column: Handcrafted Smithy Workshop Stage
	var stage_x := rack_w + 8.0
	var stage_w := _forge_view.size.x - stage_x
	var stage := Panel.new()
	stage.position = Vector2(stage_x, 0.0)
	stage.size = Vector2(stage_w, _forge_view.size.y)
	stage.clip_contents = true
	stage.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.03, 0.025, 0.98), UITheme.GOLD_BORDER, 2, 8))
	_forge_view.add_child(stage)

	# Top-Left: Full un-cropped 256x160 (1.6:1) Blacksmith Workshop Diorama (264x165 exact ratio)
	var diorama_frame := Panel.new()
	diorama_frame.position = Vector2(6.0, 6.0)
	diorama_frame.size = Vector2(264.0, 165.0)
	diorama_frame.clip_contents = true
	diorama_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.04, 0.025, 0.02, 1.0), UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	stage.add_child(diorama_frame)

	var ws_bg := TextureRect.new()
	ws_bg.texture = TEX_WORKSHOP_BG
	ws_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ws_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ws_bg.position = Vector2.ZERO
	ws_bg.size = diorama_frame.size
	ws_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ws_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	diorama_frame.add_child(ws_bg)

	# Ambient rising forge embers from the left brick furnace mouth
	_furnace_embers = _make_spark_particles(Vector2(36.0, 108.0), 12, false)
	diorama_frame.add_child(_furnace_embers)

	# Subtle shadow under the Blacksmith's boots on the stone floor beside the painted anvil
	var shadow := Panel.new()
	shadow.position = Vector2(126.0, 144.0)
	shadow.size = Vector2(52.0, 10.0)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.02, 0.01, 0.008, 0.62), Color(0, 0, 0, 0), 0, 5))
	diorama_frame.add_child(shadow)

	# Master Blacksmith standing prominently on the stone floor beside the painted anvil
	_blacksmith_sprite = AnimatedSprite2D.new()
	_blacksmith_sprite.sprite_frames = _build_blacksmith_frames()
	_blacksmith_sprite.position = Vector2(152.0, 112.0)
	_blacksmith_sprite.scale = Vector2(1.56, 1.56)
	_blacksmith_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_blacksmith_sprite.play("idle")
	_blacksmith_sprite.animation_finished.connect(func():
		if _blacksmith_sprite != null and is_instance_valid(_blacksmith_sprite) and _blacksmith_sprite.animation == "forge_strike":
			_blacksmith_sprite.play("idle")
	)
	diorama_frame.add_child(_blacksmith_sprite)

	# Sparks burst off the actual painted anvil striking face
	_anvil_sparks = _make_spark_particles(Vector2(194.0, 94.0), 28, true)
	diorama_frame.add_child(_anvil_sparks)

	# Top-Right: Blacksmith Dialogue & Forge Cost / Action Console
	var action_col := Panel.new()
	action_col.position = Vector2(276.0, 6.0)
	action_col.size = Vector2(stage_w - 282.0, 165.0)
	action_col.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.065, 0.042, 0.036, 0.96), UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	stage.add_child(action_col)

	var smith_hdr := Label.new()
	smith_hdr.clip_text = true
	smith_hdr.text = "BLACKSMITH"
	smith_hdr.position = Vector2(6.0, 5.0)
	smith_hdr.size = Vector2(action_col.size.x - 12.0, 15.0 if is_mob else 13.0)
	smith_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	smith_hdr.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	smith_hdr.add_theme_font_size_override("font_size", UITheme.mob_font(7, 10))
	smith_hdr.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	action_col.add_child(smith_hdr)

	var quote_box := Panel.new()
	quote_box.position = Vector2(6.0, 22.0 if is_mob else 20.0)
	quote_box.size = Vector2(action_col.size.x - 12.0, 56.0 if is_mob else 54.0)
	quote_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.04, 0.025, 0.022, 0.94), Color(0.46, 0.34, 0.20, 0.72), 1, 5))
	action_col.add_child(quote_box)

	_smith_quote_lbl = Label.new()
	_smith_quote_lbl.text = "\"Pick a card from the rack and I'll temper it hot!\""
	_smith_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_smith_quote_lbl.clip_text = true
	_smith_quote_lbl.position = Vector2(6.0, 4.0)
	_smith_quote_lbl.size = Vector2(quote_box.size.x - 12.0, quote_box.size.y - 8.0)
	_smith_quote_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_smith_quote_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_smith_quote_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_smith_quote_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
	_smith_quote_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_smith_quote_lbl.add_theme_constant_override("line_spacing", 1)
	quote_box.add_child(_smith_quote_lbl)

	var cost_hdr := Label.new()
	cost_hdr.clip_text = true
	cost_hdr.text = "FORGE COST"
	cost_hdr.position = Vector2(6.0, 79.0)
	cost_hdr.size = Vector2(action_col.size.x - 12.0, 14.0 if is_mob else 12.0)
	cost_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_hdr.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	cost_hdr.add_theme_font_size_override("font_size", UITheme.mob_font(7, 9))
	cost_hdr.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	action_col.add_child(cost_hdr)

	var cost_pill := Panel.new()
	cost_pill.position = Vector2(6.0, 94.0 if is_mob else 93.0)
	cost_pill.size = Vector2(action_col.size.x - 12.0, 26.0 if is_mob else 24.0)
	cost_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 5))
	action_col.add_child(cost_pill)

	var cg_ico := TextureRect.new()
	cg_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cg_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cg_ico.texture = TEX_COIN
	cg_ico.position = Vector2(8.0, 5.0 if is_mob else 4.0)
	cg_ico.size = Vector2(16.0, 16.0)
	cg_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cost_pill.add_child(cg_ico)

	_cost_gold_lbl = Label.new()
	_cost_gold_lbl.clip_text = true
	_cost_gold_lbl.position = Vector2(28.0 if is_mob else 26.0, 3.0 if is_mob else 2.0)
	_cost_gold_lbl.size = Vector2(64.0 if is_mob else 46.0, 20.0)
	_cost_gold_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_gold_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_cost_gold_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	cost_pill.add_child(_cost_gold_lbl)

	var ce_ico := TextureRect.new()
	ce_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ce_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ce_ico.texture = TEX_EMBER
	ce_ico.position = Vector2(action_col.size.x * 0.56 if is_mob else 76.0, 4.0 if is_mob else 3.0)
	ce_ico.size = Vector2(17.0, 17.0)
	ce_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cost_pill.add_child(ce_ico)

	_cost_ember_lbl = Label.new()
	_cost_ember_lbl.clip_text = true
	_cost_ember_lbl.position = Vector2(ce_ico.position.x + 21.0, 3.0 if is_mob else 2.0)
	_cost_ember_lbl.size = Vector2(46.0 if is_mob else 34.0, 20.0)
	_cost_ember_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_ember_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_cost_ember_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	cost_pill.add_child(_cost_ember_lbl)

	_forge_btn = Button.new()
	_forge_btn.text = "UPGRADE"
	_forge_btn.position = Vector2(6.0, 123.0 if is_mob else 122.0)
	_forge_btn.size = Vector2(action_col.size.x - 12.0, 38.0 if is_mob else 36.0)
	_forge_btn.pivot_offset = _forge_btn.size * 0.5
	_forge_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_medieval_button(_forge_btn, UITheme.mob_font(10, 13), Color(1.0, 0.90, 0.72))
	_forge_btn.mouse_entered.connect(func():
		if not _forge_btn.disabled:
			AudioManager.play("ui_hover", 0.05, -13.0)
			var tw := _forge_btn.create_tween()
			tw.tween_property(_forge_btn, "scale", Vector2(1.04, 1.04), 0.12)
	)
	_forge_btn.mouse_exited.connect(func():
		var tw := _forge_btn.create_tween()
		tw.tween_property(_forge_btn, "scale", Vector2.ONE, 0.12)
	)
	_forge_btn.pressed.connect(_on_forge_pressed)
	action_col.add_child(_forge_btn)

	# Bottom Bench: Clean CURRENT » NEXT LEVEL Comparison + Status Strip
	var bench := Panel.new()
	bench.position = Vector2(6.0, 176.0)
	bench.size = Vector2(stage_w - 12.0, _forge_view.size.y - 182.0)
	bench.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.06, 0.042, 0.036, 0.96), Color(0.50, 0.38, 0.22, 0.90), 1, 7))
	stage.add_child(bench)

	var plaque_w: float = (bench.size.x - 44.0) * 0.5
	var plaque_h: float = bench.size.y - 30.0

	# Left Plaque: CURRENT
	var orig_box := Panel.new()
	orig_box.position = Vector2(6.0, 6.0)
	orig_box.size = Vector2(plaque_w, plaque_h)
	orig_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, Color(0.55, 0.44, 0.28, 0.90), 2, 7))
	bench.add_child(orig_box)

	_orig_tex = TextureRect.new()
	_orig_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_orig_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_orig_tex.position = Vector2(8.0, 12.0)
	_orig_tex.size = Vector2(62.0, 92.0)
	_orig_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	orig_box.add_child(_orig_tex)

	var orig_tag := Label.new()
	orig_tag.clip_text = true
	orig_tag.text = "CURRENT"
	orig_tag.position = Vector2(76.0, 8.0)
	orig_tag.size = Vector2(plaque_w - 82.0, 16.0)
	orig_tag.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	orig_tag.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	orig_tag.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	orig_box.add_child(orig_tag)

	_orig_name_lbl = Label.new()
	_orig_name_lbl.clip_text = true
	_orig_name_lbl.position = Vector2(76.0, 26.0)
	_orig_name_lbl.size = Vector2(plaque_w - 82.0, 20.0)
	_orig_name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_orig_name_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
	_orig_name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	orig_box.add_child(_orig_name_lbl)

	_orig_lvl_lbl = Label.new()
	_orig_lvl_lbl.clip_text = true
	_orig_lvl_lbl.position = Vector2(76.0, 48.0)
	_orig_lvl_lbl.size = Vector2(plaque_w - 82.0, 18.0)
	_orig_lvl_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_orig_lvl_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
	_orig_lvl_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	orig_box.add_child(_orig_lvl_lbl)

	_orig_stats_lbl = Label.new()
	_orig_stats_lbl.clip_text = true
	_orig_stats_lbl.position = Vector2(76.0, 72.0)
	_orig_stats_lbl.size = Vector2(plaque_w - 82.0, 28.0)
	_orig_stats_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_orig_stats_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_orig_stats_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 13))
	_orig_stats_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	orig_box.add_child(_orig_stats_lbl)

	# Center Anvil Arrow Emblem
	var mid_x: float = 6.0 + plaque_w + 4.0
	var anvil_ico := TextureRect.new()
	anvil_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	anvil_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anvil_ico.texture = TEX_ANVIL_ICO
	anvil_ico.position = Vector2(mid_x + 2.0, 28.0)
	anvil_ico.size = Vector2(20.0, 20.0)
	anvil_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bench.add_child(anvil_ico)

	var arrow_lbl := Label.new()
	arrow_lbl.text = "->"
	arrow_lbl.position = Vector2(mid_x, 52.0)
	arrow_lbl.size = Vector2(24.0, 26.0)
	arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	arrow_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	arrow_lbl.add_theme_font_size_override("font_size", 16)
	arrow_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	bench.add_child(arrow_lbl)

	# Right Plaque: NEXT LEVEL
	_up_frame = Panel.new()
	_up_frame.position = Vector2(bench.size.x - plaque_w - 6.0, 6.0)
	_up_frame.size = Vector2(plaque_w, plaque_h)
	_up_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.08, 0.055, 0.036, 0.96), UITheme.GOLD_BORDER_BRIGHT, 2, 7))
	bench.add_child(_up_frame)

	_up_tex = TextureRect.new()
	_up_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_up_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_up_tex.position = Vector2(8.0, 12.0)
	_up_tex.size = Vector2(62.0, 92.0)
	_up_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_up_frame.add_child(_up_tex)

	var up_tag := Label.new()
	up_tag.clip_text = true
	up_tag.text = "NEXT LEVEL"
	up_tag.position = Vector2(76.0, 8.0)
	up_tag.size = Vector2(plaque_w - 82.0, 16.0)
	up_tag.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	up_tag.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	up_tag.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_up_frame.add_child(up_tag)

	_up_name_lbl = Label.new()
	_up_name_lbl.clip_text = true
	_up_name_lbl.position = Vector2(76.0, 26.0)
	_up_name_lbl.size = Vector2(plaque_w - 82.0, 20.0)
	_up_name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_up_name_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
	_up_name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_up_frame.add_child(_up_name_lbl)

	_up_lvl_lbl = Label.new()
	_up_lvl_lbl.clip_text = true
	_up_lvl_lbl.position = Vector2(76.0, 48.0)
	_up_lvl_lbl.size = Vector2(plaque_w - 82.0, 18.0)
	_up_lvl_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_up_lvl_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
	_up_lvl_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	_up_frame.add_child(_up_lvl_lbl)

	_up_stats_lbl = Label.new()
	_up_stats_lbl.clip_text = true
	_up_stats_lbl.position = Vector2(76.0, 68.0)
	_up_stats_lbl.size = Vector2(plaque_w - 82.0, 20.0)
	_up_stats_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_up_stats_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 13))
	_up_stats_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_up_frame.add_child(_up_stats_lbl)

	_up_delta_lbl = Label.new()
	_up_delta_lbl.clip_text = true
	_up_delta_lbl.position = Vector2(76.0, 90.0 if is_mob else 88.0)
	_up_delta_lbl.size = Vector2(plaque_w - 82.0, 18.0)
	_up_delta_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_up_delta_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(7, 10))
	_up_delta_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	_up_frame.add_child(_up_delta_lbl)

	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(1.0, 0.85, 0.45, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_up_frame.add_child(_flash_rect)
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_status_lbl = Label.new()
	_status_lbl.position = Vector2(8.0, plaque_h + 9.0)
	_status_lbl.size = Vector2(bench.size.x - 16.0, 20.0)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.clip_text = true
	_status_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_status_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
	_status_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	bench.add_child(_status_lbl)


func _build_tiers_view() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 52.0 if is_mob else 48.0
	_tiers_view = Control.new()
	_tiers_view.position = Vector2(8.0, top_y)
	_tiers_view.size = Vector2(_win_w - 16.0, _win_h - top_y - 6.0)
	_tiers_view.visible = false
	_tiers_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_tiers_view)

	# Suit strip
	var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
	var sw := 178.0 if is_mob else 150.0
	var sx := (_tiers_view.size.x - (sw * 4.0 + 10.0 * 3.0)) * 0.5
	for i in range(suits.size()):
		var s: int = suits[i]
		var meta: Dictionary = TavernOverlays.SUIT_META[s]
		var sbtn := Button.new()
		sbtn.text = str(meta["faction"])
		sbtn.icon = meta["icon"]
		sbtn.expand_icon = true
		sbtn.position = Vector2(sx + (sw + 10.0) * float(i), 2.0)
		sbtn.size = Vector2(sw, 32.0 if is_mob else 28.0)
		UITheme.style_tab_button(sbtn, s == _tier_suit, UITheme.mob_font(10, 12))
		sbtn.pressed.connect(func():
			AudioManager.play("draw_weapon", 0.05, -6.0)
			_tier_suit = s
			_refresh_tiers_preview()
		)
		_tiers_view.add_child(sbtn)
		_tier_suit_btns[s] = sbtn

	var left_w := 312.0 if is_mob else 276.0
	var left := Panel.new()
	left.position = Vector2(0.0, 40.0 if is_mob else 38.0)
	left.size = Vector2(left_w, _tiers_view.size.y - (40.0 if is_mob else 38.0))
	left.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
	_tiers_view.add_child(left)

	var sc := ScrollContainer.new()
	sc.position = Vector2(8.0, 8.0)
	sc.size = Vector2(left_w - 16.0, left.size.y - 16.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(sc)
	UITheme.style_scrollbar(sc)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 5 if is_mob else 4)
	sc.add_child(vb)

	for i in range(TavernOverlays.FORGE_TIERS.size()):
		var td: Dictionary = TavernOverlays.FORGE_TIERS[i]
		var tbtn := Button.new()
		tbtn.text = "%s (%s)" % [str(td["label"]), str(td["hand"])]
		tbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tbtn.custom_minimum_size = Vector2(left_w - 34.0, 30.0 if is_mob else 25.0)
		UITheme.style_tab_button(tbtn, i == _tier_idx, UITheme.mob_font(9, 11))
		var idx := i
		tbtn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -5.0)
			_tier_idx = idx
			_refresh_tiers_preview()
		)
		vb.add_child(tbtn)
		_tier_btns.append(tbtn)

	var right_x := left_w + 10.0
	var right := Panel.new()
	right.position = Vector2(right_x, 40.0 if is_mob else 38.0)
	right.size = Vector2(_tiers_view.size.x - right_x, _tiers_view.size.y - (40.0 if is_mob else 38.0))
	right.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 7))
	_tiers_view.add_child(right)

	var spr_box := Panel.new()
	spr_box.position = Vector2(18.0, 18.0)
	spr_box.size = Vector2(92.0, 92.0)
	spr_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 2, 8))
	right.add_child(spr_box)

	_tier_tex = TextureRect.new()
	_tier_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tier_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_tier_tex.position = Vector2(10.0, 10.0)
	_tier_tex.size = Vector2(72.0, 72.0)
	_tier_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr_box.add_child(_tier_tex)

	_tier_title = Label.new()
	_tier_title.position = Vector2(124.0, 22.0)
	_tier_title.size = Vector2(right.size.x - 138.0, 30.0)
	_tier_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_tier_title.add_theme_font_size_override("font_size", UITheme.mob_font(14, 17))
	_tier_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	right.add_child(_tier_title)

	_tier_sub = Label.new()
	_tier_sub.position = Vector2(124.0, 54.0)
	_tier_sub.size = Vector2(right.size.x - 138.0, 48.0)
	_tier_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tier_sub.add_theme_font_override("font", UITheme.FONT_BODY)
	_tier_sub.add_theme_font_size_override("font_size", UITheme.mob_font(11, 13))
	_tier_sub.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	right.add_child(_tier_sub)

	UITheme.add_panel_divider(right, Vector2(18.0, 122.0), right.size.x - 36.0)

	_tier_stats = Label.new()
	_tier_stats.position = Vector2(18.0, 142.0)
	_tier_stats.size = Vector2(right.size.x - 36.0, 96.0)
	_tier_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tier_stats.add_theme_font_override("font", UITheme.FONT_BODY)
	_tier_stats.add_theme_font_size_override("font_size", UITheme.mob_font(12, 14))
	_tier_stats.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_tier_stats.add_theme_constant_override("line_spacing", 4)
	right.add_child(_tier_stats)

	var note_box := Panel.new()
	note_box.position = Vector2(18.0, right.size.y - 72.0)
	note_box.size = Vector2(right.size.x - 36.0, 56.0)
	note_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	right.add_child(note_box)

	_tier_note = Label.new()
	_tier_note.position = Vector2(10.0, 6.0)
	_tier_note.size = Vector2(note_box.size.x - 20.0, 44.0)
	_tier_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tier_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_note.add_theme_font_override("font", UITheme.FONT_BODY)
	_tier_note.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_tier_note.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	note_box.add_child(_tier_note)


func _select_mode(mode_idx: int) -> void:
	var is_forge := mode_idx == 0
	_forge_view.visible = is_forge
	_tiers_view.visible = not is_forge
	UITheme.style_tab_button(_mode_forge_btn, is_forge, UITheme.mob_font(9, 11))
	UITheme.style_tab_button(_mode_tiers_btn, not is_forge, UITheme.mob_font(9, 11))
	if not is_forge:
		_refresh_tiers_preview()


func _make_card_obj(suit: int, rank: int, is_joker: bool, is_moon: bool) -> CardData:
	var c := CardData.new()
	c.suit = suit as CardData.Suit
	c.rank = rank
	c.is_joker = is_joker
	c.is_moon_variant = is_moon
	if is_joker:
		c.card_name = "Moon Joker" if is_moon else "Sun Joker"
	else:
		c.card_name = str(TavernOverlays.SUIT_META[suit]["faction"]).capitalize()
	return c


func _populate_card_rack() -> void:
	var is_mob := UITheme._is_mobile_layout()
	for sid in _suit_btns.keys():
		UITheme.style_tab_button(_suit_btns[sid], int(sid) == _selected_suit_tab, UITheme.mob_font(8, 10))
	for ch in _card_grid.get_children():
		_card_grid.remove_child(ch)
		ch.queue_free()
	_card_cells.clear()

	var cards: Array[CardData] = []
	if _selected_suit_tab == -1:
		cards.append(_make_card_obj(CardData.Suit.SPADE, 14, true, false))
		cards.append(_make_card_obj(CardData.Suit.SPADE, 14, true, true))
	else:
		for r in [14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]:
			cards.append(_make_card_obj(_selected_suit_tab, r, false, false))

	var sel_id := GameConfig.get_card_base_id(_selected_card)
	var matches_tab := false
	for c in cards:
		if GameConfig.get_card_base_id(c) == sel_id:
			matches_tab = true
			break
	if not matches_tab and not cards.is_empty():
		_selected_card = cards[0]
		sel_id = GameConfig.get_card_base_id(_selected_card)

	var cw := 70.0 if is_mob else 60.0
	var ch := 94.0 if is_mob else 86.0
	for c in cards:
		var cid := GameConfig.get_card_base_id(c)
		var lvl := GameConfig.get_card_upgrade_level_by_id(cid)
		var is_sel := cid == sel_id
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(cw, ch)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bg_col := Color(0.18, 0.11, 0.06, 0.98) if is_sel else Color(0.08, 0.055, 0.045, 0.94)
		var bd_col := UITheme.GOLD_BORDER_BRIGHT if is_sel else (UITheme.GREEN_BORDER if lvl > 0 else UITheme.GOLD_BORDER_SUBTLE)
		btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(bg_col, bd_col, 2 if is_sel else 1, 5))
		btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_HOVER, UITheme.GOLD_BORDER_BRIGHT, 2, 5))
		btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 2, 5))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture = CardArt.get_card_texture(c)
		tr.position = Vector2(8.0 if is_mob else 7.0, 4.0)
		tr.size = Vector2(cw - (16.0 if is_mob else 14.0), ch - 26.0)
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tr)

		var lbl := Label.new()
		lbl.text = ("+%d" % lvl) if lvl > 0 else ("SUN" if (c.is_joker and not c.is_moon_variant) else ("MOON" if c.is_joker else c.get_rank_label()))
		lbl.position = Vector2(2.0, ch - 20.0 if is_mob else 68.0)
		lbl.size = Vector2(cw - 4.0, 16.0 if is_mob else 14.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
		lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT if lvl > 0 else UITheme.CREAM_TEXT)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(lbl)

		var card_ref := c
		btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -6.0)
			_selected_card = card_ref
			_populate_card_rack()
			_refresh_anvil_stage()
		)
		_card_grid.add_child(btn)
		_card_cells.append(btn)


func _refresh_anvil_stage() -> void:
	if _selected_card == null:
		return
	var lvl := GameConfig.get_card_upgrade_level(_selected_card)
	var is_max := lvl >= GameConfig.MAX_CARD_UPGRADE_LEVEL
	var next_lvl := mini(lvl + 1, GameConfig.MAX_CARD_UPGRADE_LEVEL)
	var ctex := CardArt.get_card_texture(_selected_card)

	_orig_tex.texture = ctex
	_up_tex.texture = ctex

	var rank_mult := 1.0 + float(_selected_card.rank - 2) * 0.06
	var base_hp := 92.0 if _selected_card.is_joker else float(TavernOverlays.SUIT_META[_selected_card.suit]["hp"])
	var base_atk := 22.0 if _selected_card.is_joker else float(TavernOverlays.SUIT_META[_selected_card.suit]["atk"])

	var cur_bonus := GameConfig.get_card_upgrade_bonus(_selected_card.suit, _selected_card.is_joker, lvl)
	var cur_hp := roundi(base_hp * rank_mult + float(cur_bonus["hp"]))
	var cur_atk := roundi(base_atk * rank_mult + float(cur_bonus["atk"]))

	var next_bonus := GameConfig.get_card_upgrade_bonus(_selected_card.suit, _selected_card.is_joker, next_lvl)
	var next_hp := roundi(base_hp * rank_mult + float(next_bonus["hp"]))
	var next_atk := roundi(base_atk * rank_mult + float(next_bonus["atk"]))

	var title_txt := _selected_card.card_name.to_upper() if _selected_card.is_joker else "%s %s" % [_selected_card.get_rank_label(), str(TavernOverlays.SUIT_META[_selected_card.suit]["faction"])]
	_orig_name_lbl.text = title_txt
	_orig_lvl_lbl.text = "FORGE LV. +%d" % lvl
	_orig_stats_lbl.text = "%d HP  ·  %d ATK" % [cur_hp, cur_atk]

	_up_name_lbl.text = title_txt
	if is_max:
		_up_lvl_lbl.text = "MAX FORGED (+%d)" % lvl
		_up_stats_lbl.text = "%d HP  ·  %d ATK" % [cur_hp, cur_atk]
		_up_delta_lbl.text = "MASTERWORK COMPLETE"
		_up_delta_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_cost_gold_lbl.text = "MAX"
		_cost_ember_lbl.text = "MAX"
		_cost_gold_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_cost_ember_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_status_lbl.text = "This card has reached peak smithing mastery!"
		_forge_btn.disabled = true
		_forge_btn.text = "MAX LEVEL"
		if _smith_quote_lbl != null:
			_smith_quote_lbl.text = "\"%s is already tempered to peak perfection!\"" % title_txt
	else:
		_up_lvl_lbl.text = "FORGE LV. +%d" % next_lvl
		_up_stats_lbl.text = "%d HP  ·  %d ATK" % [next_hp, next_atk]
		_up_delta_lbl.text = "+%d HP   +%d ATK" % [next_hp - cur_hp, next_atk - cur_atk]
		_up_delta_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)

		var cost := GameConfig.get_card_upgrade_cost(lvl)
		var g_cost: int = int(cost["gold"])
		var e_cost: int = int(cost["embers"])
		var has_gold := GameConfig.treasury_gold >= g_cost
		var has_embers := GameConfig.forge_embers >= e_cost
		_cost_gold_lbl.text = "%d G" % g_cost
		_cost_ember_lbl.text = "%d" % e_cost
		_cost_gold_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if has_gold else UITheme.BURGUNDY_TEXT)
		_cost_ember_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34) if has_embers else UITheme.BURGUNDY_TEXT)

		var can_forge := has_gold and has_embers
		_forge_btn.disabled = not can_forge
		_forge_btn.text = "UPGRADE"
		if can_forge:
			_status_lbl.text = "Permanent +12% HP & ATK per level."
			_status_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			if _smith_quote_lbl != null:
				_smith_quote_lbl.text = "\"Fine steel! Strike the anvil to forge %s Lv. +%d!\"" % [title_txt, next_lvl]
		elif not has_gold:
			_status_lbl.text = "Need %d more Gold (earned by clearing waves)." % (g_cost - GameConfig.treasury_gold)
			_status_lbl.add_theme_color_override("font_color", UITheme.BURGUNDY_TEXT)
			if _smith_quote_lbl != null:
				_smith_quote_lbl.text = "\"Even iron answers to coin—bring %d more Gold!\"" % (g_cost - GameConfig.treasury_gold)
		else:
			_status_lbl.text = "Need %d more Forge Shard (earned each wave)." % (e_cost - GameConfig.forge_embers)
			_status_lbl.add_theme_color_override("font_color", UITheme.BURGUNDY_TEXT)
			if _smith_quote_lbl != null:
				_smith_quote_lbl.text = "\"Stoke the coals—we need %d more Forge Shard!\"" % (e_cost - GameConfig.forge_embers)


func _refresh_tiers_preview() -> void:
	for s in _tier_suit_btns.keys():
		UITheme.style_tab_button(_tier_suit_btns[s], int(s) == _tier_suit, UITheme.mob_font(10, 12))
	for i in range(_tier_btns.size()):
		UITheme.style_tab_button(_tier_btns[i], i == _tier_idx, UITheme.mob_font(9, 11))

	var meta: Dictionary = TavernOverlays.SUIT_META[_tier_suit]
	var td: Dictionary = TavernOverlays.FORGE_TIERS[_tier_idx]
	var tier: int = int(td["tier"])
	var asc: int = int(td["ascended"])
	var tier_mult: float = 1.0 + float(tier - 1) * 0.45

	var asc_form: CardData.AscendedForm = asc as CardData.AscendedForm
	var form_prefix := CardData.get_form_portrait_prefix(asc_form)
	var short_title := CardData.get_form_short_title(asc_form)
	var title_prefix := ("%s " % short_title) if short_title != "" else ""

	var tex: Texture2D = meta["unit_tex"]
	if form_prefix != "":
		var p := "res://assets/sprites/units/%s%s.png" % [form_prefix, str(meta["unit_pascal"])]
		if ResourceLoader.exists(p):
			tex = TavernOverlays._first_sheet_frame(load(p) as Texture2D)
	_tier_tex.texture = tex
	_tier_title.text = "%s%s ★%d" % [title_prefix, str(meta["faction"]).capitalize(), tier]
	_tier_sub.text = "%s · Hand: %s\nSkill: %s (%d Stamina)" % [str(meta["role"]), str(td["hand"]), str(meta["skill"]), int(meta["stam"])]

	var calc_hp: int = roundi(float(meta["hp"]) * tier_mult)
	var calc_atk: int = roundi(float(meta["atk"]) * tier_mult)
	_tier_stats.text = "Base Ace Stats at Tier ★%d:  %d HP  ·  %d ATK\nRange: %dpx  ·  Move Speed: %d  ·  Sell: %d Gold\nInherited Bonus from Sacrificed Allies: %s" % [
		tier, calc_hp, calc_atk, int(meta["range"]), int(meta["speed"]), 60 * tier, str(td["inherit"])
	]
	_tier_note.text = "Formula: Base × Rank(1.00x–1.72x) × Tier(%.2fx) + Blacksmith Forge Bonus." % tier_mult


func _on_forge_pressed() -> void:
	if _selected_card == null:
		return
	if not GameConfig.upgrade_card(_selected_card):
		return
	AudioManager.play("draw_weapon", 0.05, -2.0)
	AudioManager.play("ui_click", 0.04, -4.0)
	if _blacksmith_sprite != null:
		_blacksmith_sprite.play("forge_strike")
	if _anvil_sparks != null:
		_anvil_sparks.restart()
		_anvil_sparks.emitting = true
	if _flash_rect != null:
		_flash_rect.color = Color(1.0, 0.88, 0.45, 0.65)
		var tw := _flash_rect.create_tween()
		tw.tween_property(_flash_rect, "color:a", 0.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _up_frame != null:
		_up_frame.pivot_offset = _up_frame.size * 0.5
		_up_frame.scale = Vector2(1.08, 1.08)
		var stw := _up_frame.create_tween()
		stw.tween_property(_up_frame, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_refresh_all()
	if _smith_quote_lbl != null:
		_smith_quote_lbl.text = "\"CLANG! Watch those sparks fly—steel tempered!\""


func _on_profile_changed() -> void:
	_refresh_resources()
	if visible:
		_refresh_anvil_stage()


func _refresh_resources() -> void:
	if _gold_lbl != null:
		_gold_lbl.text = "%d G" % GameConfig.treasury_gold
	if _ember_lbl != null:
		_ember_lbl.text = "%d" % GameConfig.forge_embers


func _refresh_all() -> void:
	_refresh_resources()
	_populate_card_rack()
	_refresh_anvil_stage()


func _build_blacksmith_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	var fw: int = TEX_BLACKSMITH_SHEET.get_width() / 8
	var fh: int = TEX_BLACKSMITH_SHEET.get_height() / 3
	# Use clean Row-0 3/4 right-facing smith idle pose facing the workshop anvil (no Row-2 fireball VFX).
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 2.0)
	var idle_atlas := AtlasTexture.new()
	idle_atlas.atlas = TEX_BLACKSMITH_SHEET
	idle_atlas.region = Rect2(1 * fw, 0, fw, fh)
	sf.add_frame("idle", idle_atlas)

	sf.add_animation("forge_strike")
	sf.set_animation_loop("forge_strike", false)
	sf.set_animation_speed("forge_strike", 14.0)
	for i in range(7):
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_BLACKSMITH_SHEET
		atlas.region = Rect2(i * fw, 1 * fh, fw, fh)
		sf.add_frame("forge_strike", atlas)
	return sf


func _make_spark_particles(pos: Vector2, amount: int, burst: bool) -> CPUParticles2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.96, 0.72, 1.0))
	grad.add_point(0.5, Color(1.0, 0.65, 0.22, 0.9))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.45, 0.12, 0.0))
	var dot := GradientTexture2D.new()
	dot.gradient = grad
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 16
	dot.height = 16

	var p := CPUParticles2D.new()
	p.texture = dot
	p.position = pos
	p.amount = amount
	p.lifetime = 0.55 if burst else 1.6
	p.one_shot = burst
	p.explosiveness = 0.92 if burst else 0.0
	p.emitting = not burst
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(16.0, 4.0)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 75.0 if burst else 24.0
	p.gravity = Vector2(0.0, 140.0 if burst else -18.0)
	p.initial_velocity_min = 45.0 if burst else 12.0
	p.initial_velocity_max = 115.0 if burst else 28.0
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.35
	p.color_ramp = grad
	return p


func open() -> void:
	AudioManager.play("draw_weapon", 0.04, -5.0)
	_refresh_all()
	if _smith_quote_lbl != null:
		_smith_quote_lbl.text = "\"CLANG! Watch those sparks fly—steel tempered!\""
	if _blacksmith_sprite != null:
		_blacksmith_sprite.play("idle")
	UITheme.animate_floating_open(self, _dim, _win, 0.52)


func close() -> void:
	if not visible:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	UITheme.animate_floating_close(self, _dim, _win, func(): closed.emit())
