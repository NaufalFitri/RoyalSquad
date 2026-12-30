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

const WINDOW_W := 688.0
const WINDOW_H := 404.0
const WINDOW_Y_BIAS := 24.0

var _dim: ColorRect
var _win: Panel
var _win_w: float = WINDOW_W
var _win_h: float = WINDOW_H
var _tab_btns: Array[Button] = []
var _pages: Array[Control] = []
var _active_tab: int = 0

# Left dossier identity widgets
var _p_outer: Panel
var _p_frame: Panel
var _portrait_tex: TextureRect
var _name_lbl: Label
var _rank_lbl: Label
var _motto_lbl: Label
var _gold_lbl: Label
var _ember_lbl: Label
var _headline_vals: Array[Label] = []

# Customization draft state (Page 3)
var _draft_name: String = ""
var _draft_avatar_id: String = "adventurer"
var _draft_title: String = ""
var _draft_banner_id: String = "royal_gold"
var _draft_motto: String = ""
var _name_input: LineEdit
var _motto_input: LineEdit
var _title_cycle_btn: Button
var _avatar_btns: Array[Button] = []
var _banner_btns: Array[Button] = []
var _custom_status_lbl: Label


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
	_win_h = 436.0 if is_mob else WINDOW_H
	var y_bias := 10.0 if is_mob else WINDOW_Y_BIAS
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

	var inner_trim := Panel.new()
	inner_trim.position = Vector2(3.0, 3.0)
	inner_trim.size = Vector2(_win_w - 6.0, _win_h - 6.0)
	inner_trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_trim.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.0, 0.0, 0.0, 0.0), UITheme.GOLD_BORDER_SUBTLE, 2, 6))
	_win.add_child(inner_trim)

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
	title.text = "COMMANDER DOSSIER"
	title.clip_text = true
	title.position = Vector2(40.0, 9.0 if is_mob else 7.0)
	title.size = Vector2(236.0 if is_mob else 192.0, 24.0)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", UITheme.mob_font(12, 14))
	title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	title.add_theme_constant_override("outline_size", 3)
	bar.add_child(title)

	var tab_names := ["CAREER", "COLLECTION", "HISTORY", "CUSTOMIZE"]
	var tab_row := HBoxContainer.new()
	var t_row_w := 456.0 if is_mob else 380.0
	tab_row.position = Vector2(bar.size.x - t_row_w - 42.0 if is_mob else 238.0, 6.0)
	tab_row.size = Vector2(t_row_w, 30.0 if is_mob else 26.0)
	tab_row.add_theme_constant_override("separation", 5 if is_mob else 4)
	bar.add_child(tab_row)
	for i in range(tab_names.size()):
		var tbtn := Button.new()
		UITheme.style_tab_button(tbtn, i == 0, UITheme.mob_font(8, 10))
		tbtn.text = tab_names[i]
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.size_flags_vertical = Control.SIZE_EXPAND_FILL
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
	var folio_w := 264.0 if is_mob else 224.0
	var folio := Panel.new()
	folio.position = Vector2(10.0, top_y)
	folio.size = Vector2(folio_w, _win_h - top_y - 8.0)
	folio.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.11, 0.055, 0.044, 0.96), UITheme.GOLD_BORDER, 2, 8))
	_win.add_child(folio)

	# Double-rimmed Commander Portrait Frame
	var po_sz := 88.0 if is_mob else 82.0
	_p_outer = Panel.new()
	_p_outer.position = Vector2((folio.size.x - po_sz) * 0.5, 8.0)
	_p_outer.size = Vector2(po_sz, po_sz)
	_p_outer.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.18, 0.11, 0.06, 0.98), UITheme.GOLD_BORDER, 2, 9))
	folio.add_child(_p_outer)

	_p_frame = Panel.new()
	_p_frame.position = Vector2(3.0, 3.0)
	_p_frame.size = Vector2(po_sz - 6.0, po_sz - 6.0)
	_p_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.032, 0.028, 0.96), UITheme.GOLD_BORDER_BRIGHT, 2, 7))
	_p_outer.add_child(_p_frame)

	_portrait_tex = TextureRect.new()
	_portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_tex.texture = TEX_PORTRAIT
	_portrait_tex.position = Vector2(5.0, 5.0)
	_portrait_tex.size = Vector2(_p_frame.size.x - 10.0, _p_frame.size.y - 10.0)
	_portrait_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_p_frame.add_child(_portrait_tex)

	var name_y := po_sz + 10.0
	_name_lbl = Label.new()
	_name_lbl.text = "ROYAL COMMANDER"
	_name_lbl.clip_text = true
	_name_lbl.position = Vector2(8.0, name_y)
	_name_lbl.size = Vector2(folio.size.x - 16.0, 18.0)
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_name_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	folio.add_child(_name_lbl)

	_rank_lbl = Label.new()
	_rank_lbl.clip_text = true
	_rank_lbl.position = Vector2(8.0, name_y + 18.0)
	_rank_lbl.size = Vector2(folio.size.x - 16.0, 15.0)
	_rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rank_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_rank_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	_rank_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	folio.add_child(_rank_lbl)

	_motto_lbl = Label.new()
	_motto_lbl.clip_text = true
	_motto_lbl.position = Vector2(10.0, name_y + 33.0)
	_motto_lbl.size = Vector2(folio.size.x - 20.0, 14.0)
	_motto_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_motto_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_motto_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	_motto_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	folio.add_child(_motto_lbl)

	var edit_w := 148.0 if is_mob else 132.0
	var edit_h := 26.0 if is_mob else 24.0
	var edit_btn := Button.new()
	edit_btn.clip_text = true
	edit_btn.text = "EDIT PROFILE"
	edit_btn.position = Vector2((folio.size.x - edit_w) * 0.5, name_y + 50.0)
	edit_btn.custom_minimum_size = Vector2(edit_w, edit_h)
	edit_btn.size = Vector2(edit_w, edit_h)
	UITheme.style_compact_button(edit_btn, UITheme.mob_font(8, 9), false)
	edit_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -5.0)
		_select_tab(3)
	)
	folio.add_child(edit_btn)

	# Purse Bar
	var purse_y := name_y + 50.0 + edit_h + 6.0
	var purse := Panel.new()
	purse.position = Vector2(10.0, purse_y)
	purse.size = Vector2(folio.size.x - 20.0, 32.0 if is_mob else 30.0)
	purse.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	folio.add_child(purse)

	var g_ico := TextureRect.new()
	g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g_ico.texture = TEX_COIN
	g_ico.position = Vector2(8.0, 7.0)
	g_ico.size = Vector2(16.0, 16.0)
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	purse.add_child(g_ico)

	var ember_x := purse.size.x - (84.0 if is_mob else 74.0)
	_gold_lbl = Label.new()
	_gold_lbl.clip_text = true
	_gold_lbl.position = Vector2(28.0, 5.0)
	_gold_lbl.size = Vector2(ember_x - 34.0, 20.0)
	_gold_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_gold_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	_gold_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	purse.add_child(_gold_lbl)

	var e_ico := TextureRect.new()
	e_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	e_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	e_ico.texture = TEX_EMBER
	e_ico.position = Vector2(ember_x, 6.0)
	e_ico.size = Vector2(18.0, 18.0)
	e_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	purse.add_child(e_ico)

	_ember_lbl = Label.new()
	_ember_lbl.clip_text = true
	_ember_lbl.position = Vector2(ember_x + 20.0, 5.0)
	_ember_lbl.size = Vector2(purse.size.x - (ember_x + 24.0), 20.0)
	_ember_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ember_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_ember_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	_ember_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34))
	purse.add_child(_ember_lbl)

	# 4 Key Headline Pills
	var keys := ["RUNS PLAYED", "VICTORIES", "BEST SCORE", "BEST WAVE"]
	var ky := purse_y + purse.size.y + 6.0
	var row_h_f := 32.0 if is_mob else 28.0
	var row_step_f := 36.0 if is_mob else 32.0
	for k in keys:
		var row := Panel.new()
		row.position = Vector2(10.0, ky)
		row.size = Vector2(folio.size.x - 20.0, row_h_f)
		row.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 5))
		folio.add_child(row)

		var kl := Label.new()
		kl.clip_text = true
		kl.text = k
		kl.position = Vector2(10.0 if is_mob else 8.0, 4.0)
		kl.size = Vector2(130.0 if is_mob else 108.0, row_h_f - 8.0)
		kl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		kl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		kl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
		kl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		row.add_child(kl)

		var vl := Label.new()
		vl.clip_text = true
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
	var sheet_x := 284.0 if is_mob else 244.0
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

	for _i in range(4):
		var pg := Control.new()
		pg.position = Vector2(12.0, 10.0)
		pg.size = Vector2(sheet.size.x - 24.0, sheet.size.y - 20.0)
		pg.visible = false
		sheet.add_child(pg)
		_pages.append(pg)


func _select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _pages.size() - 1)
	for i in range(_tab_btns.size()):
		UITheme.style_tab_button(_tab_btns[i], i == _active_tab, UITheme.mob_font(8, 10))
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
	kl.clip_text = true
	kl.text = k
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


func _apply_identity_preview(p_name: String, avatar_id: String, p_title: String, banner_id: String, p_motto: String) -> void:
	var banner: Dictionary = GameConfig.get_profile_banner_spec(banner_id)
	var b_border: Color = banner.get("border", UITheme.GOLD_BORDER_BRIGHT)
	var b_bg: Color = banner.get("bg", Color(0.05, 0.032, 0.028, 0.96))
	var b_accent: Color = banner.get("accent", UITheme.GOLD_TEXT)
	if _p_outer != null and is_instance_valid(_p_outer):
		_p_outer.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.14, 0.08, 0.04, 0.98), b_accent, 2, 9))
	if _p_frame != null and is_instance_valid(_p_frame):
		_p_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(b_bg, b_border, 2, 7))
	if _portrait_tex != null and is_instance_valid(_portrait_tex):
		_portrait_tex.texture = GameConfig.get_profile_avatar_texture(avatar_id)
	if _name_lbl != null and is_instance_valid(_name_lbl):
		var clean_n := p_name.strip_edges()
		_name_lbl.text = clean_n if clean_n != "" else GameConfig.DEFAULT_PROFILE_NAME
		_name_lbl.add_theme_color_override("font_color", b_accent)
	if _rank_lbl != null and is_instance_valid(_rank_lbl):
		var clean_t := p_title.strip_edges()
		_rank_lbl.text = clean_t if clean_t != "" else GameConfig.get_adventurer_rank_title()
	if _motto_lbl != null and is_instance_valid(_motto_lbl):
		var clean_m := p_motto.strip_edges()
		_motto_lbl.text = "\"%s\"" % (clean_m if clean_m != "" else GameConfig.DEFAULT_PROFILE_MOTTO)


func _rebuild_pages() -> void:
	var cs: Dictionary = GameConfig.career_stats
	_apply_identity_preview(
		GameConfig.get_profile_display_name(),
		GameConfig.profile_avatar_id,
		GameConfig.profile_title,
		GameConfig.profile_banner_id,
		GameConfig.get_profile_display_motto()
	)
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
		["Cards Discovered", "%d / 126" % cards_found],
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
			res_lbl.clip_text = true
			res_lbl.text = ("VICTORY" if win_flag else "DEFEAT") + " · " + str(entry.get("mode", "normal")).to_upper()
			res_lbl.position = Vector2(10.0, 4.0)
			res_lbl.size = Vector2(236.0 if is_mob_h else 206.0, 18.0)
			res_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			res_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
			res_lbl.add_theme_color_override("font_color", UITheme.GREEN_INK if win_flag else UITheme.PARCHMENT_INK_HEAD)
			row.add_child(res_lbl)

			var sc_lbl := Label.new()
			sc_lbl.clip_text = true
			sc_lbl.text = "SCORE %d" % int(entry.get("score", 0))
			sc_lbl.position = Vector2(250.0 if is_mob_h else 220.0, 4.0)
			sc_lbl.size = Vector2(row.custom_minimum_size.x - (262.0 if is_mob_h else 230.0), 18.0)
			sc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			sc_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			sc_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
			sc_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
			row.add_child(sc_lbl)

			var sub_lbl := Label.new()
			sub_lbl.clip_text = true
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

	# Page 3: PROFILE CUSTOMIZATION
	_build_customize_page()


func _build_customize_page() -> void:
	var p3 := _pages[3]
	_clear_node(p3)
	_avatar_btns.clear()
	_banner_btns.clear()
	_draft_name = GameConfig.get_profile_display_name()
	_draft_avatar_id = GameConfig.profile_avatar_id
	_draft_title = GameConfig.profile_title
	_draft_banner_id = GameConfig.profile_banner_id
	_draft_motto = GameConfig.get_profile_display_motto()

	_add_ink_heading(p3, "CUSTOMIZE COMMANDER DOSSIER", 0.0)
	var is_mob := UITheme._is_mobile_layout()
	var pw := p3.size.x

	# Commander Name & Motto row
	var name_cap := Label.new()
	name_cap.clip_text = true
	name_cap.text = "COMMANDER NAME"
	name_cap.position = Vector2(8.0, 28.0)
	name_cap.size = Vector2(pw * 0.46 - 12.0, 16.0)
	name_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	name_cap.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	name_cap.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	p3.add_child(name_cap)

	_name_input = LineEdit.new()
	_name_input.text = _draft_name
	_name_input.placeholder_text = GameConfig.DEFAULT_PROFILE_NAME
	_name_input.max_length = 20
	_name_input.position = Vector2(8.0, 46.0)
	_name_input.size = Vector2(pw * 0.46 - 12.0, 28.0)
	_name_input.add_theme_font_override("font", UITheme.FONT_BODY)
	_name_input.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
	_name_input.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_name_input.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 5))
	_name_input.add_theme_stylebox_override("focus", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	_name_input.text_changed.connect(func(new_txt: String) -> void:
		_draft_name = new_txt
		_apply_identity_preview(_draft_name, _draft_avatar_id, _draft_title, _draft_banner_id, _draft_motto)
	)
	p3.add_child(_name_input)

	var title_cap := Label.new()
	title_cap.clip_text = true
	title_cap.text = "TITLE / HONORIFIC"
	title_cap.position = Vector2(pw * 0.48, 28.0)
	title_cap.size = Vector2(pw * 0.52 - 8.0, 16.0)
	title_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title_cap.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	title_cap.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	p3.add_child(title_cap)

	_title_cycle_btn = Button.new()
	_title_cycle_btn.position = Vector2(pw * 0.48, 46.0)
	var tb_w := pw * 0.52 - 8.0
	_title_cycle_btn.custom_minimum_size = Vector2(tb_w, 28.0)
	_title_cycle_btn.size = Vector2(tb_w, 28.0)
	UITheme.style_compact_button(_title_cycle_btn, UITheme.mob_font(9, 10), false)
	_title_cycle_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click", 0.04, -5.0)
		var cur_i := GameConfig.PROFILE_TITLES.find(_draft_title)
		var nxt := (cur_i + 1) % GameConfig.PROFILE_TITLES.size()
		_draft_title = str(GameConfig.PROFILE_TITLES[nxt])
		_refresh_customize_controls()
	)
	p3.add_child(_title_cycle_btn)

	# Motto
	var motto_cap := Label.new()
	motto_cap.clip_text = true
	motto_cap.text = "WAR MOTTO"
	motto_cap.position = Vector2(8.0, 80.0)
	motto_cap.size = Vector2(pw - 16.0, 16.0)
	motto_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	motto_cap.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	motto_cap.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	p3.add_child(motto_cap)

	_motto_input = LineEdit.new()
	_motto_input.text = _draft_motto
	_motto_input.placeholder_text = GameConfig.DEFAULT_PROFILE_MOTTO
	_motto_input.max_length = 48
	_motto_input.position = Vector2(8.0, 98.0)
	_motto_input.size = Vector2(pw - 16.0, 28.0)
	_motto_input.add_theme_font_override("font", UITheme.FONT_BODY)
	_motto_input.add_theme_font_size_override("font_size", UITheme.mob_font(10, 11))
	_motto_input.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_motto_input.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 5))
	_motto_input.add_theme_stylebox_override("focus", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	_motto_input.text_changed.connect(func(new_txt: String) -> void:
		_draft_motto = new_txt
		_apply_identity_preview(_draft_name, _draft_avatar_id, _draft_title, _draft_banner_id, _draft_motto)
	)
	p3.add_child(_motto_input)

	# Portrait selector
	var av_cap := Label.new()
	av_cap.clip_text = true
	av_cap.text = "PORTRAIT EMBLEM"
	av_cap.position = Vector2(8.0, 132.0)
	av_cap.size = Vector2(pw - 16.0, 16.0)
	av_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	av_cap.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	av_cap.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	p3.add_child(av_cap)

	var av_row := HBoxContainer.new()
	av_row.position = Vector2(8.0, 150.0)
	av_row.size = Vector2(pw - 16.0, 48.0 if is_mob else 44.0)
	av_row.add_theme_constant_override("separation", 6)
	p3.add_child(av_row)
	for a in GameConfig.PROFILE_AVATARS:
		var aid := str(a["id"])
		var ab := Button.new()
		ab.custom_minimum_size = Vector2(36.0, 44.0)
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ab.focus_mode = Control.FOCUS_NONE
		ab.tooltip_text = str(a["label"])
		ab.set_meta("avatar_id", aid)
		var ico := TextureRect.new()
		ico.texture = GameConfig.get_profile_avatar_texture(aid)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ico.offset_left = 4.0
		ico.offset_right = -4.0
		ico.offset_top = 4.0
		ico.offset_bottom = -4.0
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab.add_child(ico)
		ab.pressed.connect(func() -> void:
			AudioManager.play("ui_click", 0.04, -5.0)
			_draft_avatar_id = aid
			_refresh_customize_controls()
		)
		av_row.add_child(ab)
		_avatar_btns.append(ab)

	# Banner crest color selector
	var bn_cap := Label.new()
	bn_cap.clip_text = true
	bn_cap.text = "CREST FRAME"
	bn_cap.position = Vector2(8.0, 202.0 if is_mob else 200.0)
	bn_cap.size = Vector2(pw - 16.0, 16.0)
	bn_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	bn_cap.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
	bn_cap.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	p3.add_child(bn_cap)

	var bn_row := HBoxContainer.new()
	bn_row.position = Vector2(8.0, 220.0 if is_mob else 218.0)
	bn_row.size = Vector2(pw - 16.0, 30.0)
	bn_row.add_theme_constant_override("separation", 6)
	p3.add_child(bn_row)
	for b in GameConfig.PROFILE_BANNERS:
		var bid := str(b["id"])
		var bb := Button.new()
		bb.text = str(b["label"]).split(" ")[0].to_upper()
		bb.clip_text = true
		bb.focus_mode = Control.FOCUS_NONE
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bb.tooltip_text = str(b["label"])
		bb.set_meta("banner_id", bid)
		bb.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		bb.add_theme_font_size_override("font_size", UITheme.mob_font(8, 9))
		bb.pressed.connect(func() -> void:
			AudioManager.play("ui_click", 0.04, -5.0)
			_draft_banner_id = bid
			_refresh_customize_controls()
		)
		bn_row.add_child(bb)
		_banner_btns.append(bb)

	_custom_status_lbl = Label.new()
	_custom_status_lbl.clip_text = true
	_custom_status_lbl.text = ""
	_custom_status_lbl.position = Vector2(8.0, p3.size.y - 58.0)
	_custom_status_lbl.size = Vector2(pw - 16.0, 18.0)
	_custom_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_custom_status_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_custom_status_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
	_custom_status_lbl.add_theme_color_override("font_color", UITheme.GREEN_INK)
	p3.add_child(_custom_status_lbl)

	var reset_btn := Button.new()
	reset_btn.clip_text = true
	reset_btn.text = "RESET DEFAULT"
	reset_btn.position = Vector2(8.0, p3.size.y - 34.0)
	reset_btn.custom_minimum_size = Vector2(148.0, 32.0)
	reset_btn.size = Vector2(148.0, 32.0)
	UITheme.style_compact_button(reset_btn, UITheme.mob_font(9, 10), false)
	reset_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click", 0.04, -5.0)
		_draft_name = GameConfig.DEFAULT_PROFILE_NAME
		_draft_avatar_id = "adventurer"
		_draft_title = ""
		_draft_banner_id = "royal_gold"
		_draft_motto = GameConfig.DEFAULT_PROFILE_MOTTO
		if is_instance_valid(_name_input):
			_name_input.text = _draft_name
		if is_instance_valid(_motto_input):
			_motto_input.text = _draft_motto
		_refresh_customize_controls()
		if is_instance_valid(_custom_status_lbl):
			_custom_status_lbl.text = "Defaults restored — press SAVE PROFILE to apply."
	)
	p3.add_child(reset_btn)

	var save_btn := Button.new()
	save_btn.clip_text = true
	save_btn.text = "SAVE PROFILE"
	save_btn.position = Vector2(pw - 172.0, p3.size.y - 34.0)
	save_btn.custom_minimum_size = Vector2(164.0, 32.0)
	save_btn.size = Vector2(164.0, 32.0)
	UITheme.style_compact_button(save_btn, UITheme.mob_font(9, 11), true)
	save_btn.pressed.connect(func() -> void:
		AudioManager.play("coin_bag", 0.05, -4.0)
		GameConfig.set_profile_customization(_draft_name, _draft_avatar_id, _draft_title, _draft_banner_id, _draft_motto)
		if is_instance_valid(_custom_status_lbl):
			_custom_status_lbl.text = "Profile saved!"
	)
	p3.add_child(save_btn)

	_refresh_customize_controls()


func _refresh_customize_controls() -> void:
	if is_instance_valid(_title_cycle_btn):
		var t_lbl := _draft_title if _draft_title != "" else ("Auto (%s)" % GameConfig.get_adventurer_rank_title())
		_title_cycle_btn.text = t_lbl + "  ▾"
	for ab in _avatar_btns:
		var aid := str(ab.get_meta("avatar_id", ""))
		var sel := (aid == _draft_avatar_id)
		var norm := UITheme.make_box_sb(UITheme.OAK_MID if sel else UITheme.OAK_DARK, UITheme.GOLD_BORDER_BRIGHT if sel else UITheme.GOLD_BORDER_SUBTLE, 2 if sel else 1, 6)
		ab.add_theme_stylebox_override("normal", norm)
		ab.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 2, 6))
		ab.add_theme_stylebox_override("pressed", norm)
		ab.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for bb in _banner_btns:
		var bid := str(bb.get_meta("banner_id", ""))
		var spec := GameConfig.get_profile_banner_spec(bid)
		var b_col: Color = spec.get("border", UITheme.GOLD_BORDER)
		var bg_col: Color = spec.get("bg", UITheme.OAK_DARK)
		var sel := (bid == _draft_banner_id)
		var sb := UITheme.make_box_sb(bg_col, b_col if sel else Color(b_col.r, b_col.g, b_col.b, 0.45), 2 if sel else 1, 5)
		bb.add_theme_stylebox_override("normal", sb)
		bb.add_theme_stylebox_override("hover", UITheme.make_box_sb(bg_col.lightened(0.08), b_col, 2, 5))
		bb.add_theme_stylebox_override("pressed", sb)
		bb.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		bb.add_theme_color_override("font_color", spec.get("accent", UITheme.GOLD_TEXT))
	_apply_identity_preview(_draft_name, _draft_avatar_id, _draft_title, _draft_banner_id, _draft_motto)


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
