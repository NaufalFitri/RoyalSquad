# res://scripts/ui/ProfileDossierWindow.gd
class_name ProfileDossierWindow
extends Control

signal closed

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const ShopPanelScript := preload("res://scripts/ui/ShopPanel.gd")
const RelicCatalogScript := preload("res://scripts/data/RelicCatalog.gd")
const TEX_DOSSIER_BG := preload("res://assets/sprites/ui/tavern/workstations/profile_dossier_bg.png")
const TEX_PORTRAIT := preload("res://assets/sprites/ui/tavern/workstations/adventurer_portrait.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_EMBER := preload("res://assets/sprites/ui/tavern/workstations/forge_ember.png")
const TEX_PARCHMENT := preload("res://assets/sprites/ui/codex_sheet/parchment_medium.png")

const WINDOW_W := 640.0
const WINDOW_H := 396.0
const WINDOW_Y_BIAS := 34.0

var _dim: ColorRect
var _win: Panel
var _win_w: float = WINDOW_W
var _win_h: float = WINDOW_H
var _tab_btns: Array[Button] = []
var _pages: Array[Control] = []
var _active_tab: int = 0

# Left dossier identity labels
var _rank_lbl: Label
var _gold_lbl: Label
var _ember_lbl: Label
var _headline_vals: Array[Label] = []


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
	_win_w = 796.0 if is_mob else WINDOW_W
	_win_h = 426.0 if is_mob else WINDOW_H
	var y_bias := 8.0 if is_mob else WINDOW_Y_BIAS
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
	UITheme.attach_shaped_frame(_win, UITheme.TEX_FRAME_PROFILE_DOSSIER, Rect2(22.0, 24.0, 292.0, 189.0), Vector2(_win_w, _win_h))
	add_child(_win)

	var desk_bg := TextureRect.new()
	desk_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	desk_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	desk_bg.texture = TEX_DOSSIER_BG
	desk_bg.position = Vector2(2.0, 2.0)
	desk_bg.size = Vector2(_win_w - 4.0, _win_h - 4.0)
	desk_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	desk_bg.modulate = Color(0.55, 0.48, 0.44, 0.42)
	desk_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(desk_bg)

	_build_header()
	_build_left_folio()
	_build_right_chronicle()

	if not GameConfig.profile_changed.is_connected(_on_profile_changed):
		GameConfig.profile_changed.connect(_on_profile_changed)
	_refresh_all()


func _build_header() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var bar := Panel.new()
	bar.position = Vector2(12.0, 10.0)
	bar.size = Vector2(_win_w - 24.0, 42.0 if is_mob else 38.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.11, 0.055, 0.042, 0.94), UITheme.GOLD_BORDER, 1, 6))
	_win.add_child(bar)

	var seal := TextureRect.new()
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.texture = TEX_WAX_SEAL
	seal.position = Vector2(8.0, 7.0 if is_mob else 5.0)
	seal.size = Vector2(28.0, 28.0)
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_child(seal)

	var title := Label.new()
	title.text = "ADVENTURER'S DOSSIER"
	title.position = Vector2(42.0, 9.0 if is_mob else 7.0)
	title.size = Vector2(276.0 if is_mob else 230.0, 24.0)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", UITheme.mob_font(13, 16))
	title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	title.add_theme_constant_override("outline_size", 3)
	bar.add_child(title)

	var tab_names := ["CAREER", "COLLECTION", "HISTORY"]
	var tab_row := HBoxContainer.new()
	var t_row_w := 378.0 if is_mob else 298.0
	tab_row.position = Vector2(bar.size.x - t_row_w - 48.0 if is_mob else 262.0, 6.0)
	tab_row.size = Vector2(t_row_w, 30.0 if is_mob else 26.0)
	tab_row.add_theme_constant_override("separation", 6 if is_mob else 5)
	bar.add_child(tab_row)
	for i in range(tab_names.size()):
		var tbtn := Button.new()
		UITheme.style_tab_button(tbtn, i == 0, UITheme.mob_font(8, 11))
		tbtn.text = tab_names[i]
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		tbtn.pressed.connect(func():
			AudioManager.play("book_page", 0.05, -6.0)
			_select_tab(idx)
		)
		tab_row.add_child(tbtn)
		_tab_btns.append(tbtn)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = UITheme.TEX_CLOSE_BTN
	close_btn.expand_icon = true
	close_btn.position = Vector2(bar.size.x - 36.0, 2.0)
	close_btn.size = Vector2(34.0, 34.0)
	close_btn.pivot_offset = Vector2(17.0, 17.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = "Close Dossier (Esc)"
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


func _build_left_folio() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 56.0 if is_mob else 52.0
	var folio_w := 248.0 if is_mob else 204.0
	var folio := Panel.new()
	folio.position = Vector2(10.0, top_y)
	folio.size = Vector2(folio_w, _win_h - top_y - 8.0)
	folio.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.11, 0.055, 0.044, 0.94), UITheme.GOLD_BORDER, 2, 8))
	_win.add_child(folio)

	# Commander Portrait Frame
	var p_frame := Panel.new()
	p_frame.position = Vector2((folio.size.x - 102.0) * 0.5, 12.0)
	p_frame.size = Vector2(102.0, 102.0)
	p_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.032, 0.028, 0.96), UITheme.GOLD_BORDER_BRIGHT, 2, 8))
	folio.add_child(p_frame)

	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = TEX_PORTRAIT
	portrait.position = Vector2(6.0, 6.0)
	portrait.size = Vector2(90.0, 90.0)
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_frame.add_child(portrait)

	var name_lbl := Label.new()
	name_lbl.text = "ROYAL COMMANDER"
	name_lbl.position = Vector2(8.0, 120.0)
	name_lbl.size = Vector2(folio.size.x - 16.0, 20.0)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	name_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(11, 14))
	name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	folio.add_child(name_lbl)

	_rank_lbl = Label.new()
	_rank_lbl.position = Vector2(8.0, 142.0 if is_mob else 138.0)
	_rank_lbl.size = Vector2(folio.size.x - 16.0, 18.0)
	_rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rank_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_rank_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_rank_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	folio.add_child(_rank_lbl)

	# Purse Bar
	var purse := Panel.new()
	purse.position = Vector2(12.0, 164.0 if is_mob else 160.0)
	purse.size = Vector2(folio.size.x - 24.0, 34.0 if is_mob else 32.0)
	purse.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	folio.add_child(purse)

	var g_ico := TextureRect.new()
	g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g_ico.texture = TEX_COIN
	g_ico.position = Vector2(10.0, 8.0)
	g_ico.size = Vector2(16.0, 16.0)
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	purse.add_child(g_ico)

	_gold_lbl = Label.new()
	_gold_lbl.position = Vector2(30.0, 6.0)
	_gold_lbl.size = Vector2(84.0 if is_mob else 66.0, 20.0)
	_gold_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_gold_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_gold_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	purse.add_child(_gold_lbl)

	var e_ico := TextureRect.new()
	e_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	e_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	e_ico.texture = TEX_EMBER
	e_ico.position = Vector2(folio.size.x * 0.56 if is_mob else 104.0, 7.0)
	e_ico.size = Vector2(18.0, 18.0)
	e_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	purse.add_child(e_ico)

	_ember_lbl = Label.new()
	_ember_lbl.position = Vector2(e_ico.position.x + 22.0, 6.0)
	_ember_lbl.size = Vector2(60.0 if is_mob else 46.0, 20.0)
	_ember_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ember_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_ember_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_ember_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34))
	purse.add_child(_ember_lbl)

	# 4 Key Headline Pills
	var keys := ["RUNS PLAYED", "VICTORIES", "BEST SCORE", "BEST WAVE"]
	var ky := 206.0 if is_mob else 202.0
	var row_h_f := 34.0 if is_mob else 29.0
	var row_step_f := 38.0 if is_mob else 33.0
	for k in keys:
		var row := Panel.new()
		row.position = Vector2(12.0, ky)
		row.size = Vector2(folio.size.x - 24.0, row_h_f)
		row.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 5))
		folio.add_child(row)

		var kl := Label.new()
		kl.text = k
		kl.position = Vector2(10.0 if is_mob else 8.0, 5.0 if is_mob else 4.0)
		kl.size = Vector2(130.0 if is_mob else 100.0, 22.0)
		kl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		kl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		kl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
		kl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		row.add_child(kl)

		var vl := Label.new()
		vl.position = Vector2(row.size.x - 80.0 if is_mob else 106.0, 5.0 if is_mob else 4.0)
		vl.size = Vector2(70.0 if is_mob else 66.0, 22.0)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		vl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		vl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
		vl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		row.add_child(vl)
		_headline_vals.append(vl)
		ky += row_step_f


func _build_right_chronicle() -> void:
	var is_mob := UITheme._is_mobile_layout()
	var top_y := 56.0 if is_mob else 52.0
	var sheet_x := 268.0 if is_mob else 222.0
	var sheet := Panel.new()
	sheet.position = Vector2(sheet_x, top_y)
	sheet.size = Vector2(_win_w - sheet_x - 10.0, _win_h - top_y - 8.0)
	sheet.clip_contents = true
	sheet.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.92, 0.85, 0.70, 1.0), Color(0.46, 0.30, 0.16, 0.96), 2, 8))
	_win.add_child(sheet)

	var parch := TextureRect.new()
	parch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parch.stretch_mode = TextureRect.STRETCH_SCALE
	parch.texture = UITheme.make_hd_parchment_texture(int(sheet.size.x), int(sheet.size.y))
	parch.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parch.modulate = Color.WHITE
	parch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(parch)
	parch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for _i in range(3):
		var pg := Control.new()
		pg.position = Vector2(12.0, 10.0)
		pg.size = Vector2(sheet.size.x - 24.0, sheet.size.y - 20.0)
		pg.visible = false
		sheet.add_child(pg)
		_pages.append(pg)


func _select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _pages.size() - 1)
	for i in range(_tab_btns.size()):
		UITheme.style_tab_button(_tab_btns[i], i == _active_tab, UITheme.mob_font(8, 11))
	for i in range(_pages.size()):
		_pages[i].visible = (i == _active_tab)


func _clear_node(n: Control) -> void:
	for ch in n.get_children():
		n.remove_child(ch)
		ch.queue_free()


func _add_ink_heading(parent: Control, text: String, y: float) -> void:
	var lbl := Label.new()
	lbl.clip_text = true
	lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	lbl.add_theme_font_size_override("font_size", UITheme.mob_font(11, 14))
	lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.position = Vector2(0.0, y)
	lbl.size = Vector2(parent.size.x, 20.0)
	lbl.text = text
	parent.add_child(lbl)
	UITheme.add_panel_divider(parent, Vector2(parent.size.x * 0.5 - 100.0, y + 20.0), 200.0, Color(0.55, 0.36, 0.18, 0.85))


func _add_ink_row(parent: Control, k: String, v: String, y: float, alt: bool) -> void:
	var is_mob := UITheme._is_mobile_layout()
	var row_h := 22.0 if is_mob else 20.0
	if alt:
		var band := ColorRect.new()
		band.position = Vector2(12.0, y)
		band.size = Vector2(parent.size.x - 24.0, row_h)
		band.color = Color(0.45, 0.30, 0.14, 0.08)
		parent.add_child(band)
	var kl := Label.new()
	kl.text = k
	kl.position = Vector2(18.0, y + 1.0)
	kl.size = Vector2(214.0 if is_mob else 174.0, row_h - 2.0)
	kl.add_theme_font_override("font", UITheme.FONT_BODY)
	kl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	kl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	parent.add_child(kl)

	var vl := Label.new()
	vl.clip_text = true
	vl.position = Vector2(234.0 if is_mob else 194.0, y + 1.0)
	vl.size = Vector2(parent.size.x - (254.0 if is_mob else 216.0), row_h - 2.0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vl.text = v
	vl.add_theme_font_override("font", UITheme.FONT_BODY)
	vl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	vl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	parent.add_child(vl)


func _rebuild_pages() -> void:
	var cs: Dictionary = GameConfig.career_stats
	_rank_lbl.text = GameConfig.get_adventurer_rank_title()
	_gold_lbl.text = "%d G" % GameConfig.treasury_gold
	_ember_lbl.text = "%d" % GameConfig.forge_embers
	_headline_vals[0].text = str(int(cs.get("runs_played", 0)))
	_headline_vals[1].text = str(int(cs.get("victories", 0)))
	_headline_vals[2].text = str(int(cs.get("best_score", 0)))
	_headline_vals[3].text = "W%d" % int(cs.get("best_wave", 0))

	# Page 0: CAREER STATS & ACTIVE SAVED RUNS
	var p0 := _pages[0]
	_clear_node(p0)
	_add_ink_heading(p0, "LIFETIME BATTLE RECORDS", 0.0)
	var hand_counts: Dictionary = cs.get("hand_counts", {})
	var top_hand := "-"
	var top_n := 0
	for hk in hand_counts.keys():
		if int(hand_counts[hk]) > top_n:
			top_n = int(hand_counts[hk])
			top_hand = "%s (%dx)" % [str(hk), top_n]

	var rows0 := [
		["Total Gold Earned", "%d G" % int(cs.get("total_gold_earned", 0))],
		["Total Waves Cleared", str(int(cs.get("total_waves_cleared", 0)))],
		["Royal Fusions Forged", str(int(cs.get("total_fusions", 0)))],
		["Units Summoned", str(int(cs.get("total_units_summoned", 0)))],
		["Cards Drawn / Sold", "%d / %d" % [int(cs.get("total_cards_drawn", 0)), int(cs.get("total_cards_sold", 0))]],
		["Highest Poker Hand", str(cs.get("best_hand", "No Hand"))],
		["Favorite Fusion Hand", top_hand],
	]
	var y0 := 34.0
	for i in range(rows0.size()):
		_add_ink_row(p0, rows0[i][0], rows0[i][1], y0, i % 2 == 1)
		y0 += 21.0

	_add_ink_heading(p0, "ACTIVE SAVED EXPEDITIONS", y0 + 8.0)
	var sy := y0 + 40.0
	var modes := [
		{"id": GameConfig.MODE_NORMAL, "label": "Normal Campaign"},
		{"id": GameConfig.MODE_INFINITY, "label": "Infinity Endless"},
		{"id": GameConfig.MODE_TOWER, "label": "Protect Tower"},
	]
	for i in range(modes.size()):
		var m: Dictionary = modes[i]
		var sum := GameConfig.get_saved_run_summary(str(m["id"]))
		var status := "No active save"
		if bool(sum.get("exists", false)):
			status = "Wave %d · %d G · %d Units" % [int(sum.get("wave", 1)), int(sum.get("gold", 0)), int(sum.get("units_count", 0))]
		_add_ink_row(p0, str(m["label"]), status, sy, i % 2 == 1)
		sy += 21.0

	# Page 1: COLLECTION & FORGE MASTERY
	var p1 := _pages[1]
	_clear_node(p1)
	_add_ink_heading(p1, "COLLECTION & CARD FORGE", 0.0)
	var cards_found := GameConfig.discovered_card_ids.size()
	var total_upgrades := GameConfig.get_total_card_upgrades()
	var max_lvl := 0
	for k in GameConfig.card_upgrades.keys():
		max_lvl = maxi(max_lvl, int(GameConfig.card_upgrades[k]))
	var relics_found := 0
	var all_vault_relics := RelicCatalogScript.get_all_relics()
	for r in all_vault_relics:
		if GameConfig.is_relic_discovered(str(r["id"])):
			relics_found += 1

	var rows1 := [
		["Cards Discovered", "%d / 84" % cards_found],
		["Relics Collected", "%d / %d" % [relics_found, all_vault_relics.size()]],
		["Total Forge Upgrades", "+%d Levels" % total_upgrades],
		["Highest Card Level", "Lv. +%d / +%d" % [max_lvl, GameConfig.MAX_CARD_UPGRADE_LEVEL]],
	]
	var y1 := 34.0
	for i in range(rows1.size()):
		_add_ink_row(p1, rows1[i][0], rows1[i][1], y1, i % 2 == 1)
		y1 += 21.0

	_add_ink_heading(p1, "COLLECTED RELICS VAULT", y1 + 8.0)
	var relic_box := Panel.new()
	relic_box.position = Vector2(6.0, y1 + 38.0)
	relic_box.size = Vector2(p1.size.x - 12.0, p1.size.y - (y1 + 42.0))
	relic_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.24, 0.14, 0.08, 0.12), Color(0.46, 0.30, 0.16, 0.45), 1, 6))
	p1.add_child(relic_box)

	var r_grid := GridContainer.new()
	r_grid.columns = 7
	r_grid.position = Vector2(12.0, 10.0)
	r_grid.add_theme_constant_override("h_separation", 8)
	r_grid.add_theme_constant_override("v_separation", 8)
	relic_box.add_child(r_grid)

	for r in all_vault_relics:
		var rid := str(r["id"])
		var got := GameConfig.is_relic_discovered(rid)
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(42.0, 42.0)
		slot.tooltip_text = str(r["name"]) + (" (Collected)" if got else " (Undiscovered)")
		slot.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK if got else Color(0.18, 0.13, 0.10, 0.45), UITheme.GOLD_BORDER if got else Color(0.45, 0.35, 0.24, 0.5), 1, 5))
		var ico := TextureRect.new()
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var r_tex: Texture2D = RelicCatalogScript.load_icon(rid)
		if r_tex == null and str(r.get("file", "")) != "":
			r_tex = ShopPanelScript.load_relic_icon_texture(str(r["file"]))
		ico.texture = r_tex
		ico.position = Vector2(5.0, 5.0)
		ico.size = Vector2(32.0, 32.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.modulate = Color.WHITE if got else Color(0.20, 0.18, 0.20, 0.55)
		slot.add_child(ico)
		r_grid.add_child(slot)

	# Page 2: RUN HISTORY
	var p2 := _pages[2]
	_clear_node(p2)
	_add_ink_heading(p2, "CHRONICLE OF PAST EXPEDITIONS", 0.0)
	if GameConfig.run_history.is_empty():
		var empty := Label.new()
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.custom_minimum_size = Vector2(p2.size.x - 40.0, 120.0)
		empty.position = Vector2(20.0, 88.0)
		empty.size = Vector2(p2.size.x - 40.0, 120.0)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty.text = "No completed expeditions recorded yet.\nStep through the tavern door to begin your chronicle!"
		empty.add_theme_font_override("font", UITheme.FONT_BODY)
		empty.add_theme_font_size_override("font_size", UITheme.mob_font(11, 14))
		empty.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_DIM)
		p2.add_child(empty)
	else:
		var is_mob_h := UITheme._is_mobile_layout()
		var sc := ScrollContainer.new()
		sc.position = Vector2(0.0, 36.0 if is_mob_h else 34.0)
		sc.size = Vector2(p2.size.x, p2.size.y - 38.0)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		p2.add_child(sc)
		UITheme.style_scrollbar(sc)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 6)
		sc.add_child(vb)

		for entry in GameConfig.run_history:
			var win_flag := bool(entry.get("victory", false))
			var row := Panel.new()
			row.custom_minimum_size = Vector2(p2.size.x - 14.0, 50.0 if is_mob_h else 44.0)
			row.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.24, 0.34, 0.18, 0.18) if win_flag else Color(0.36, 0.14, 0.12, 0.14), UITheme.GREEN_INK if win_flag else UITheme.PARCHMENT_INK_HEAD, 1, 5))
			vb.add_child(row)

			var res_lbl := Label.new()
			res_lbl.text = ("VICTORY" if win_flag else "DEFEAT") + " · " + str(entry.get("mode", "normal")).to_upper()
			res_lbl.position = Vector2(10.0, 4.0)
			res_lbl.size = Vector2(240.0 if is_mob_h else 210.0, 18.0)
			res_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			res_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
			res_lbl.add_theme_color_override("font_color", UITheme.GREEN_INK if win_flag else UITheme.PARCHMENT_INK_HEAD)
			row.add_child(res_lbl)

			var sc_lbl := Label.new()
			sc_lbl.text = "SCORE %d" % int(entry.get("score", 0))
			sc_lbl.position = Vector2(250.0 if is_mob_h else 220.0, 4.0)
			sc_lbl.size = Vector2(row.custom_minimum_size.x - (262.0 if is_mob_h else 230.0), 18.0)
			sc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			sc_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			sc_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
			sc_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
			row.add_child(sc_lbl)

			var sub_lbl := Label.new()
			sub_lbl.text = "Wave %d · Peak %d G · %d Fusions · Best: %s" % [
				int(entry.get("wave", 0)),
				int(entry.get("gold_peak", 0)),
				int(entry.get("fusions", 0)),
				str(entry.get("best_hand", "No Hand")),
			]
			sub_lbl.position = Vector2(10.0, 25.0 if is_mob_h else 22.0)
			sub_lbl.size = Vector2(row.custom_minimum_size.x - 20.0, 18.0)
			sub_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
			sub_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
			sub_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_DIM)
			row.add_child(sub_lbl)


func _refresh_all() -> void:
	_rebuild_pages()
	_select_tab(_active_tab)


func _on_profile_changed() -> void:
	if visible:
		_refresh_all()


func open() -> void:
	AudioManager.play("book_handle", 0.05, -4.0)
	_refresh_all()
	UITheme.animate_floating_open(self, _dim, _win, 0.52)


func close() -> void:
	if not visible:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	UITheme.animate_floating_close(self, _dim, _win, func(): closed.emit())
