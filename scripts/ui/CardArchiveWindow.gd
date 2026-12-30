# res://scripts/ui/CardArchiveWindow.gd
class_name CardArchiveWindow
extends Control

signal closed

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const TEX_ARCHIVE_BG := preload("res://assets/sprites/ui/tavern/workstations/card_archive_bg.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")
const TEX_CARD_BACK := preload("res://assets/sprites/ui/codex_sheet/card_back.png")
const TEX_CARDS_ICO := preload("res://assets/sprites/ui/codex_sheet/res_cards.png")

const WINDOW_W := 664.0
const WINDOW_H := 362.0
const WINDOW_Y_BIAS := 38.0

const SORT_MODES := ["RANK", "RARITY", "LEVEL", "FOUND"]

var _dim: ColorRect
var _win: Panel
var _win_w: float = WINDOW_W
var _win_h: float = WINDOW_H
var _header_lbl: Label
var _sort_btn: Button
var _sort_idx: int = 0
var _active_filter: int = -2 # -2=ALL, -1=JOKERS, 0..3=Suit
var _filter_btns: Array[Button] = []
var _grid: GridContainer
var _pool: Array[CardData] = []
var _selected_card: CardData = null

# Inspector Lectern nodes
var _insp_frame: Panel
var _insp_tex: TextureRect
var _insp_q_lbl: Label
var _insp_lvl_pill: Panel
var _insp_lvl_lbl: Label
var _insp_rarity: Label
var _insp_name: Label
var _insp_role: Label
var _insp_skill: Label
var _insp_stats: Label
var _insp_note: Label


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
	_win_w = 816.0 if is_mob else WINDOW_W
	_win_h = 398.0 if is_mob else WINDOW_H
	var y_bias := 14.0 if is_mob else WINDOW_Y_BIAS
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
	UITheme.attach_shaped_frame(_win, UITheme.TEX_FRAME_CARD_ARCHIVE, Rect2(16.0, 36.0, 327.0, 183.0), Vector2(_win_w, _win_h))
	add_child(_win)

	# Atmospheric study backdrop fitted inside the carved mahogany frame
	var study_bg := TextureRect.new()
	study_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	study_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	study_bg.texture = TEX_ARCHIVE_BG
	study_bg.position = Vector2(2.0, 2.0)
	study_bg.size = Vector2(_win_w - 4.0, _win_h - 4.0)
	study_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	study_bg.modulate = Color(0.55, 0.48, 0.44, 0.45)
	study_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(study_bg)

	_build_header()
	_build_shelves()
	_build_lectern()
	_build_pool()

	if not GameConfig.profile_changed.is_connected(_on_profile_changed):
		GameConfig.profile_changed.connect(_on_profile_changed)
	_set_filter(-2)


func _build_header() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var bar := Panel.new()
	bar.position = Vector2(12.0, 10.0)
	bar.size = Vector2(_win_w - 24.0, 42.0 if is_mob else 38.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.06, 0.08, 0.055, 0.94), UITheme.GOLD_BORDER, 1, 6))
	_win.add_child(bar)

	var ico := TextureRect.new()
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture = TEX_CARDS_ICO
	ico.position = Vector2(10.0, 9.0 if is_mob else 7.0)
	ico.size = Vector2(24.0, 24.0)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_child(ico)

	_header_lbl = Label.new()
	_header_lbl.clip_text = true
	_header_lbl.text = "MAGICAL CARD ARCHIVE (0 / 126)"
	_header_lbl.position = Vector2(40.0, 9.0 if is_mob else 7.0)
	_header_lbl.size = Vector2(440.0 if is_mob else 360.0, 24.0)
	_header_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_header_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_header_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(13, 16))
	_header_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_header_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	_header_lbl.add_theme_constant_override("outline_size", 3)
	bar.add_child(_header_lbl)

	var sbtn_w := 136.0 if is_mob else 114.0
	var sbtn_h := 30.0 if is_mob else 26.0
	_sort_btn = Button.new()
	_sort_btn.clip_text = true
	_sort_btn.text = "SORT: RANK"
	_sort_btn.position = Vector2(bar.size.x - sbtn_w - 46.0, 6.0)
	_sort_btn.custom_minimum_size = Vector2(sbtn_w, sbtn_h)
	_sort_btn.size = Vector2(sbtn_w, sbtn_h)
	UITheme.style_tab_button(_sort_btn, false, UITheme.mob_font(8, 11))
	_sort_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		_sort_idx = (_sort_idx + 1) % SORT_MODES.size()
		_sort_btn.text = "SORT: %s" % SORT_MODES[_sort_idx]
		_rebuild_grid()
	)
	bar.add_child(_sort_btn)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = UITheme.TEX_CLOSE_BTN
	close_btn.expand_icon = true
	close_btn.position = Vector2(bar.size.x - 36.0, 2.0)
	close_btn.size = Vector2(34.0, 34.0)
	close_btn.pivot_offset = Vector2(17.0, 17.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = "Close Archive (Esc)"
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


func _build_shelves() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 54.0 if is_mob else 50.0
	var cab_w := 492.0 if is_mob else 404.0
	var cabinet := Panel.new()
	cabinet.position = Vector2(8.0, top_y)
	cabinet.size = Vector2(cab_w, _win_h - top_y - 6.0)
	cabinet.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.06, 0.13, 0.08, 0.90), UITheme.GOLD_BORDER, 2, 8))
	_win.add_child(cabinet)

	var filters := [
		{"id": -2, "label": "ALL"},
		{"id": CardData.Suit.SPADE, "label": "WYVERN"},
		{"id": CardData.Suit.HEART, "label": "PHOENIX"},
		{"id": CardData.Suit.CLUB, "label": "GOLEM"},
		{"id": CardData.Suit.DIAMOND, "label": "ARCHER"},
		{"id": -1, "label": "JOKERS"},
	]
	var fbar_h := 28.0 if is_mob else 24.0
	var filter_bar := HBoxContainer.new()
	filter_bar.position = Vector2(8.0, 8.0)
	filter_bar.size = Vector2(cabinet.size.x - 16.0, fbar_h)
	filter_bar.add_theme_constant_override("separation", 5 if is_mob else 4)
	cabinet.add_child(filter_bar)

	for i in range(filters.size()):
		var f: Dictionary = filters[i]
		var fbtn := Button.new()
		UITheme.style_tab_button(fbtn, false, UITheme.mob_font(7, 10))
		fbtn.text = str(f["label"])
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.custom_minimum_size = Vector2(44.0, fbar_h)
		var fid: int = int(f["id"])
		fbtn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -5.0)
			_set_filter(fid)
		)
		filter_bar.add_child(fbtn)
		_filter_btns.append(fbtn)

	var leg_h := 24.0 if is_mob else 20.0
	var sc := ScrollContainer.new()
	sc.position = Vector2(8.0, fbar_h + 14.0)
	sc.size = Vector2(cabinet.size.x - 16.0, cabinet.size.y - (fbar_h + leg_h + 24.0))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cabinet.add_child(sc)
	UITheme.style_scrollbar(sc)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 8 if is_mob else 7)
	_grid.add_theme_constant_override("v_separation", 9 if is_mob else 8)
	sc.add_child(_grid)

	# Rarity strip along bottom of emerald velvet archive
	var legend := Panel.new()
	legend.position = Vector2(8.0, cabinet.size.y - leg_h - 6.0)
	legend.size = Vector2(cabinet.size.x - 16.0, leg_h)
	legend.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.035, 0.025, 0.92), UITheme.GOLD_BORDER_SUBTLE, 1, 4))
	cabinet.add_child(legend)

	var leg_row := HBoxContainer.new()
	leg_row.alignment = BoxContainer.ALIGNMENT_CENTER
	leg_row.add_theme_constant_override("separation", 10 if is_mob else 8)
	legend.add_child(leg_row)
	leg_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var leg_short := ["COM", "UNC", "RARE", "EPIC", "LEG", "MYTH"]
	for ri in range(TavernOverlays.RARITY_TIERS.size()):
		var rinfo: Dictionary = TavernOverlays.RARITY_TIERS[ri]
		var rcol: Color = rinfo["color"]
		var item := HBoxContainer.new()
		item.add_theme_constant_override("separation", 4 if is_mob else 3)
		var sw := ColorRect.new()
		sw.custom_minimum_size = Vector2(8.0, 8.0) if is_mob else Vector2(7.0, 7.0)
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sw.color = rcol
		item.add_child(sw)
		var rl := Label.new()
		rl.text = leg_short[ri]
		rl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		rl.add_theme_font_size_override("font_size", UITheme.mob_font(7, 9))
		rl.add_theme_color_override("font_color", rcol)
		item.add_child(rl)
		leg_row.add_child(item)


func _build_lectern() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 54.0 if is_mob else 50.0
	var insp_x := 508.0 if is_mob else 420.0
	var insp := Panel.new()
	insp.position = Vector2(insp_x, top_y)
	insp.size = Vector2(_win_w - insp_x - 8.0, _win_h - top_y - 6.0)
	insp.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.065, 0.042, 0.034, 0.94), UITheme.GOLD_BORDER, 2, 8))
	_win.add_child(insp)

	_insp_frame = Panel.new()
	_insp_frame.position = Vector2((insp.size.x - 92.0) * 0.5, 8.0)
	_insp_frame.size = Vector2(92.0, 122.0)
	_insp_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER, 2, 7))
	insp.add_child(_insp_frame)

	_insp_tex = TextureRect.new()
	_insp_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_insp_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_insp_tex.position = Vector2(8.0, 6.0)
	_insp_tex.size = Vector2(76.0, 110.0)
	_insp_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_insp_frame.add_child(_insp_tex)

	_insp_q_lbl = Label.new()
	_insp_q_lbl.text = "?"
	_insp_q_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_insp_q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_insp_q_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_insp_q_lbl.add_theme_font_size_override("font_size", 36)
	_insp_q_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	_insp_q_lbl.add_theme_constant_override("outline_size", 4)
	_insp_q_lbl.visible = false
	_insp_frame.add_child(_insp_q_lbl)

	_insp_lvl_pill = Panel.new()
	_insp_lvl_pill.position = Vector2(_insp_frame.size.x - 36.0, 4.0)
	_insp_lvl_pill.size = Vector2(32.0, 16.0)
	_insp_lvl_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.GREEN_BG, UITheme.GREEN_BORDER, 1, 4))
	_insp_lvl_pill.visible = false
	_insp_frame.add_child(_insp_lvl_pill)

	_insp_lvl_lbl = Label.new()
	_insp_lvl_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_insp_lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_lvl_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_insp_lvl_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_insp_lvl_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	_insp_lvl_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	_insp_lvl_pill.add_child(_insp_lvl_lbl)

	var seal := TextureRect.new()
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.texture = TEX_WAX_SEAL
	seal.position = Vector2(insp.size.x - 38.0, 12.0)
	seal.size = Vector2(28.0, 28.0)
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	insp.add_child(seal)

	_insp_rarity = Label.new()
	_insp_rarity.clip_text = true
	_insp_rarity.position = Vector2(8.0, 134.0)
	_insp_rarity.size = Vector2(insp.size.x - 16.0, 16.0)
	_insp_rarity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_rarity.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_insp_rarity.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
	insp.add_child(_insp_rarity)

	_insp_name = Label.new()
	_insp_name.clip_text = true
	_insp_name.position = Vector2(8.0, 150.0)
	_insp_name.size = Vector2(insp.size.x - 16.0, 22.0)
	_insp_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_name.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_insp_name.add_theme_font_size_override("font_size", UITheme.mob_font(11, 14))
	insp.add_child(_insp_name)

	_insp_role = Label.new()
	_insp_role.clip_text = true
	_insp_role.position = Vector2(8.0, 175.0 if is_mob else 173.0)
	_insp_role.size = Vector2(insp.size.x - 16.0, 18.0)
	_insp_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_role.add_theme_font_override("font", UITheme.FONT_BODY)
	_insp_role.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_insp_role.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	insp.add_child(_insp_role)

	_insp_skill = Label.new()
	_insp_skill.clip_text = true
	_insp_skill.position = Vector2(8.0, 194.0 if is_mob else 190.0)
	_insp_skill.size = Vector2(insp.size.x - 16.0, 18.0)
	_insp_skill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_skill.add_theme_font_override("font", UITheme.FONT_BODY)
	_insp_skill.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_insp_skill.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	insp.add_child(_insp_skill)

	var stat_panel := Panel.new()
	stat_panel.position = Vector2(10.0, 214.0 if is_mob else 209.0)
	stat_panel.size = Vector2(insp.size.x - 20.0, 52.0 if is_mob else 46.0)
	stat_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	insp.add_child(stat_panel)

	_insp_stats = Label.new()
	_insp_stats.position = Vector2(6.0, 3.0)
	_insp_stats.size = Vector2(stat_panel.size.x - 12.0, stat_panel.size.y - 6.0)
	_insp_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_insp_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_stats.add_theme_font_override("font", UITheme.FONT_BODY)
	_insp_stats.add_theme_font_size_override("font_size", UITheme.mob_font(10, 13))
	_insp_stats.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	stat_panel.add_child(_insp_stats)

	_insp_note = Label.new()
	_insp_note.position = Vector2(10.0, 272.0 if is_mob else 259.0)
	_insp_note.size = Vector2(insp.size.x - 20.0, 56.0 if is_mob else 44.0)
	_insp_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insp_note.add_theme_font_override("font", UITheme.FONT_BODY)
	_insp_note.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	_insp_note.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	insp.add_child(_insp_note)


func _build_pool() -> void:
	_pool.clear()
	var rank_order := [14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]
	var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
	var evo_forms := [
		{"form": CardData.AscendedForm.STRAIGHT_AVATAR, "tier": 3},
		{"form": CardData.AscendedForm.GREATER_FLUSH, "tier": 4},
		{"form": CardData.AscendedForm.FULL_HOUSE_PARAGON, "tier": 4},
		{"form": CardData.AscendedForm.FOUR_KIND_CHAMPION, "tier": 5},
		{"form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "tier": 6},
		{"form": CardData.AscendedForm.ROYAL_MONARCH, "tier": 7},
		{"form": CardData.AscendedForm.MYTH_FIVE_KIND, "tier": 8},
		{"form": CardData.AscendedForm.MYTH_FOUR_FLUSH, "tier": 9},
		{"form": CardData.AscendedForm.MYTH_FLUSH_HOUSE, "tier": 9},
		{"form": CardData.AscendedForm.MYTH_FIVE_FLUSH, "tier": 10},
		{"form": CardData.AscendedForm.IMPOSSIBLE_CELESTIAL, "tier": 11},
		{"form": CardData.AscendedForm.IMPOSSIBLE_DIVINE, "tier": 13},
	]
	for r in rank_order:
		for suit in suits:
			var meta: Dictionary = TavernOverlays.SUIT_META[suit]
			var c := CardData.new()
			c.suit = suit
			c.rank = r
			c.card_name = str(meta["faction"]).capitalize()
			_pool.append(c)
		if r == 14:
			for jn in ["Sun Joker", "Moon Joker"]:
				var j := CardData.new()
				j.is_joker = true
				j.is_moon_variant = (jn == "Moon Joker")
				j.rank = 14
				j.card_name = jn
				_pool.append(j)
	for ef in evo_forms:
		var f_val: CardData.AscendedForm = ef["form"]
		var t_val: int = int(ef["tier"])
		for suit in suits:
			var ec := CardData.new()
			ec.suit = suit
			ec.rank = 14
			ec.evolution_tier = t_val
			ec.ascended_form = f_val
			ec.card_name = CardData.get_creature_name_for(suit, f_val, false, false)
			_pool.append(ec)
		for is_moon in [false, true]:
			var ej := CardData.new()
			ej.is_joker = true
			ej.is_moon_variant = is_moon
			ej.rank = 14
			ej.evolution_tier = t_val
			ej.ascended_form = f_val
			ej.card_name = CardData.get_creature_name_for(CardData.Suit.SPADE, f_val, true, is_moon)
			_pool.append(ej)


func _update_header_count() -> void:
	var found := 0
	for c in _pool:
		if GameConfig.is_card_discovered(c):
			found += 1
	_header_lbl.text = "MAGICAL CARD ARCHIVE (%d / %d)" % [found, _pool.size()]


func _rarity_weight(c: CardData) -> int:
	var rlabel := str(TavernOverlays._card_rarity_info(c)["id"])
	match rlabel:
		"mythic": return 5
		"legendary": return 4
		"epic": return 3
		"rare": return 2
		"uncommon": return 1
	return 0


func _set_filter(fid: int) -> void:
	_active_filter = fid
	for i in range(_filter_btns.size()):
		var active := false
		if fid == -2:
			active = (i == 0)
		elif fid == -1:
			active = (i == 5)
		else:
			active = (i == fid + 1)
		UITheme.style_tab_button(_filter_btns[i], active, UITheme.mob_font(8, 10))
	_rebuild_grid()


func _rebuild_grid() -> void:
	_update_header_count()
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()

	var filtered: Array[CardData] = []
	for c in _pool:
		if _active_filter == -2:
			filtered.append(c)
		elif _active_filter == -1 and c.is_joker:
			filtered.append(c)
		elif _active_filter >= 0 and not c.is_joker and c.suit == _active_filter:
			filtered.append(c)

	match _sort_idx:
		1:
			filtered.sort_custom(func(a: CardData, b: CardData): return _rarity_weight(a) > _rarity_weight(b))
		2:
			filtered.sort_custom(func(a: CardData, b: CardData): return GameConfig.get_card_upgrade_level(a) > GameConfig.get_card_upgrade_level(b))
		3:
			filtered.sort_custom(func(a: CardData, b: CardData): return int(GameConfig.is_card_discovered(a)) > int(GameConfig.is_card_discovered(b)))

	var is_mob := UITheme._is_mobile_layout()
	var cw := 84.0 if is_mob else 68.0
	var ch := 112.0 if is_mob else 98.0
	for c in filtered:
		var found := GameConfig.is_card_discovered(c)
		var forge_lvl := GameConfig.get_card_upgrade_level(c) if c.ascended_form == CardData.AscendedForm.NONE else 0
		var rinfo := TavernOverlays._card_rarity_info(c)
		var rcol: Color = rinfo["color"]
		var is_sel := _selected_card == c
		var border_col := UITheme.GOLD_BORDER_BRIGHT if is_sel else (rcol if found else Color(rcol.r * 0.55, rcol.g * 0.55, rcol.b * 0.55, 0.80))

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(cw, ch)
		btn.pivot_offset = Vector2(cw * 0.5, ch * 0.5)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_HOVER if is_sel else (UITheme.OAK_DARK if found else UITheme.OAK_MUTED), border_col, 2 if (found or is_sel) else 1, 5))
		btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_HOVER, rcol.lightened(0.24), 2, 5))
		btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(UITheme.OAK_MID, rcol, 2, 5))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		# Shelf shadow ledge below card
		var rbar := ColorRect.new()
		rbar.position = Vector2(4.0, 3.0)
		rbar.size = Vector2(cw - 8.0, 3.0)
		rbar.color = rcol if found else Color(rcol.r, rcol.g, rcol.b, 0.45)
		rbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(rbar)

		if found:
			var tex: Texture2D = CardArt.get_card_texture(c)
			var tr := TextureRect.new()
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.texture = tex
			tr.position = Vector2(5.0, 8.0)
			tr.size = Vector2(cw - 10.0, ch - 14.0)
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(tr)

			if forge_lvl > 0:
				var fbadge := Panel.new()
				fbadge.position = Vector2(cw - 30.0, 6.0)
				fbadge.size = Vector2(26.0, 16.0)
				fbadge.mouse_filter = Control.MOUSE_FILTER_IGNORE
				fbadge.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.GREEN_BG, UITheme.GREEN_BORDER, 1, 3))
				btn.add_child(fbadge)
				var flbl := Label.new()
				flbl.text = "+%d" % forge_lvl
				flbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				flbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				flbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
				flbl.add_theme_font_size_override("font_size", UITheme.mob_font(7, 10))
				flbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
				fbadge.add_child(flbl)
				flbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		else:
			var back := TextureRect.new()
			back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			back.texture = TEX_CARD_BACK
			back.position = Vector2(6.0, 8.0)
			back.size = Vector2(cw - 12.0, ch - 16.0)
			back.modulate = Color(0.55, 0.52, 0.60, 0.85)
			back.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			back.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(back)
			var q := Label.new()
			q.text = "?"
			q.position = Vector2(0.0, 4.0)
			q.size = Vector2(cw, ch - 10.0)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			q.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			q.add_theme_font_size_override("font_size", UITheme.mob_font(22, 26))
			q.add_theme_color_override("font_color", rcol.lightened(0.22))
			q.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
			q.add_theme_constant_override("outline_size", 3)
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(q)

		var card_ref := c
		btn.mouse_entered.connect(func():
			AudioManager.play("ui_hover", 0.05, -15.0)
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2(1.05, 1.05), 0.10)
		)
		btn.mouse_exited.connect(func():
			var tw := btn.create_tween()
			tw.tween_property(btn, "scale", Vector2.ONE, 0.10)
		)
		btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -6.0)
			_inspect_card(card_ref)
		)
		_grid.add_child(btn)

	if not filtered.is_empty():
		if _selected_card == null or not filtered.has(_selected_card):
			_inspect_card(filtered[0])
		else:
			_inspect_card(_selected_card)


func _inspect_card(c: CardData) -> void:
	_selected_card = c
	var found := GameConfig.is_card_discovered(c)
	var rinfo := TavernOverlays._card_rarity_info(c)
	var rcol: Color = rinfo["color"]
	var rlabel: String = str(rinfo["label"])
	var forge_lvl := GameConfig.get_card_upgrade_level(c)
	_insp_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, rcol, 2, 7))
	_insp_rarity.text = rlabel
	_insp_rarity.add_theme_color_override("font_color", rcol.lightened(0.15))

	if not found:
		_insp_tex.texture = TEX_CARD_BACK
		_insp_tex.modulate = Color(0.55, 0.52, 0.60, 0.85)
		_insp_q_lbl.visible = true
		_insp_q_lbl.add_theme_color_override("font_color", rcol.lightened(0.25))
		_insp_lvl_pill.visible = false
		_insp_name.text = "??? - UNDISCOVERED"
		_insp_name.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		_insp_role.text = "Not Discovered Yet"
		_insp_skill.text = "Skill: ???"
		_insp_stats.text = "HP: ???  ·  ATK: ???\nRarity: %s" % rlabel
		_insp_note.text = "Forge this evolved form via Poker Fusion in battle." if c.ascended_form != CardData.AscendedForm.NONE else "Draw, summon, or forge this card to add it to your archive."
		return

	_insp_tex.modulate = Color.WHITE
	_insp_q_lbl.visible = false
	_insp_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_insp_lvl_pill.visible = forge_lvl > 0 and c.ascended_form == CardData.AscendedForm.NONE
	_insp_lvl_lbl.text = "+%d" % forge_lvl

	_insp_tex.texture = CardArt.get_card_texture(c)
	if c.ascended_form != CardData.AscendedForm.NONE:
		_insp_name.text = "%s ★%d" % [c.card_name, c.evolution_tier]
		if c.is_joker:
			_insp_role.text = "Evolved Wildcard"
			_insp_skill.text = "Skill: %s" % BaseUnit.get_card_skill_name(c)
			_insp_stats.text = "Ascended Tier ★%d\nInherits Anchor & Synergy" % c.evolution_tier
			_insp_note.text = "Forged by fusing a Joker into a high-tier Poker hand."
		else:
			var meta: Dictionary = TavernOverlays.SUIT_META[c.suit]
			var tier_mult := 1.0 + float(c.evolution_tier - 1) * 0.45
			var rank_mult := 1.0 + float(c.rank - 2) * 0.06
			var hp_val := roundi(float(meta["hp"]) * rank_mult * tier_mult)
			var atk_val := roundi(float(meta["atk"]) * rank_mult * tier_mult)
			_insp_role.text = "%s (%s)" % [str(meta["role"]), str(meta["suit"]).capitalize()]
			_insp_skill.text = "%s (%d Stam)" % [BaseUnit.get_card_skill_name(c), int(meta["stam"])]
			_insp_stats.text = "HP: %d  ·  ATK: %d  (★%d)\nRange: %dpx  ·  Speed: %d" % [hp_val, atk_val, c.evolution_tier, int(meta["range"]), int(meta["speed"])]
			_insp_note.text = "Forged via Poker Fusion in battle. Inherits %s stats." % str(meta["faction"]).capitalize()
		return

	var bonus := GameConfig.get_card_upgrade_bonus(c.suit, c.is_joker, forge_lvl)
	if c.is_joker:
		_insp_name.text = c.card_name.to_upper()
		_insp_role.text = "Wildcard Champion · Forge +%d" % forge_lvl
		_insp_skill.text = "Skill: Adopts Anchored Suit"
		_insp_stats.text = "Wild Suit & Rank\nForge Bonus: +%d HP  +%d ATK" % [int(bonus["hp"]), int(bonus["atk"])]
		_insp_note.text = "Counts as any card in Poker Fusion. Upgrade at the Blacksmith!"
	else:
		var meta: Dictionary = TavernOverlays.SUIT_META[c.suit]
		var rank_mult := 1.0 + float(c.rank - 2) * 0.06
		var hp_val := roundi(float(meta["hp"]) * rank_mult + float(bonus["hp"]))
		var atk_val := roundi(float(meta["atk"]) * rank_mult + float(bonus["atk"]))
		_insp_name.text = "%s - %s" % [c.get_rank_label(), str(meta["faction"])]
		_insp_role.text = "%s · Forge Lv. +%d" % [str(meta["role"]), forge_lvl]
		_insp_skill.text = "%s (%d Stam)" % [BaseUnit.get_card_skill_name(c), int(meta["stam"])]
		_insp_stats.text = "HP: %d  ·  ATK: %d  (%.2fx)\nRange: %dpx  ·  Speed: %d" % [hp_val, atk_val, rank_mult, int(meta["range"]), int(meta["speed"])]
		_insp_note.text = "Forge Bonus: +%d HP / +%d ATK. Visit Blacksmith to strengthen." % [int(bonus["hp"]), int(bonus["atk"])]


func _on_profile_changed() -> void:
	if visible:
		_rebuild_grid()


func open() -> void:
	AudioManager.play("book_page", 0.05, -4.0)
	_set_filter(_active_filter)
	UITheme.animate_floating_open(self, _dim, _win, 0.52)


func close() -> void:
	if not visible:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	UITheme.animate_floating_close(self, _dim, _win, func(): closed.emit())
