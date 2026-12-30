# res://scripts/ui/RelicVaultWindow.gd
class_name RelicVaultWindow
extends Control

signal closed
signal preparation_confirmed(committed_ids: Array[String])

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const TEX_VAULT_INTERIOR := preload("res://assets/sprites/ui/tavern/workstations/relic_cabinet_gallery.png")
const TEX_PEDESTAL := preload("res://assets/sprites/ui/tavern/workstations/relic_pedestal.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")

const SUIT_CRESTS := {
	"Wyvern": preload("res://assets/sprites/ui/codex_sheet/suit_spade.png"),
	"Phoenix": preload("res://assets/sprites/ui/codex_sheet/suit_heart.png"),
	"Golem": preload("res://assets/sprites/ui/codex_sheet/suit_club.png"),
	"Archer": preload("res://assets/sprites/ui/codex_sheet/suit_diamond.png"),
	"Jester": preload("res://assets/sprites/ui/codex_sheet/suit_jester.png"),
	"Neutral": preload("res://assets/sprites/ui/codex_sheet/res_bag.png"),
}

const DESKTOP_W := 776.0
const DESKTOP_H := 418.0
const TABLET_W := 802.0
const TABLET_H := 424.0

const FILTER_ALL := 0
const FILTER_AVAILABLE := 1
const FILTER_ARMED := 2
const FILTER_MISSING := 3

var _win_w: float = DESKTOP_W
var _win_h: float = DESKTOP_H
var _dim: ColorRect
var _win: Panel
var _hdr_count_lbl: Label
var _filter_mode: int = FILTER_ALL
var _filter_btns: Array[Button] = []

var _cabinet_panel: Control
var _shelf_slots_layer: Control
var _selected_id: String = ""
var _staged_ids: Array[String] = []
var _return_to_cards_on_close: bool = false

# Right Inspector & Parchment Curator Card
var _show_icon: TextureRect
var _show_aura: TextureRect
var _show_faction_icon: TextureRect
var _show_name: Label
var _show_rarity: Label
var _show_faction: Label
var _show_status: Label
var _show_desc: Label
var _show_category: Label
var _float_tw: Tween

# Velvet Expedition Satchel (Run Loadout)
var _loadout_hdr: Label
var _loadout_slots: Array[Panel] = []
var _stage_btn: Button
var _confirm_btn: Button

# Ornate Wax-Seal Confirmation Decree
var _confirm_overlay: Control
var _confirm_icons_row: HBoxContainer
var _confirm_body_lbl: Label

var _glow_tex: GradientTexture2D
var _lantern_glows: Array[TextureRect] = []
var _anim_t: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	z_index = 114
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	_win_w = TABLET_W if is_mob else DESKTOP_W
	_win_h = TABLET_H if is_mob else DESKTOP_H
	var y_bias := 18.0 if is_mob else 28.0

	_glow_tex = _make_glow_tex()

	_dim = ColorRect.new()
	_dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent):
		var tapped: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if tapped:
			if _confirm_overlay != null and _confirm_overlay.visible:
				_close_confirm_modal()
			else:
				close()
	)
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	_win.clip_contents = false
	UITheme.attach_shaped_frame(_win, UITheme.TEX_FRAME_HEARTH, Rect2(27.0, 37.0, 282.0, 170.0), Vector2(_win_w, _win_h))
	add_child(_win)

	_build_header(is_mob)
	_build_gallery_cabinet(is_mob)
	_build_curator_desk(is_mob)
	_build_confirm_modal(is_mob)

	if not GameConfig.profile_changed.is_connected(_on_profile_changed):
		GameConfig.profile_changed.connect(_on_profile_changed)

	var all_r := RelicCatalog.get_all_relics()
	if not all_r.is_empty():
		_selected_id = str(all_r[0]["id"])
	_refresh_all()


func _process(delta: float) -> void:
	if not visible:
		return
	_anim_t += delta
	for i in range(_lantern_glows.size()):
		var g := _lantern_glows[i]
		if g != null and is_instance_valid(g):
			var pulse := 0.86 + 0.14 * sin(_anim_t * (4.1 + float(i) * 0.7) + float(i) * 1.9)
			g.modulate.a = 0.52 * pulse


func _make_glow_tex() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.88, 0.48, 0.70))
	grad.add_point(0.45, Color(1.0, 0.64, 0.22, 0.24))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.50, 0.14, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex


func _build_header(is_mob: bool) -> void:
	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(238, 38, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((_win_w - 238.0) * 0.5, 6.0)
	ribbon.size = Vector2(238.0, 38.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(ribbon)

	var title := Label.new()
	title.text = "RELIC VAULT"
	title.position = Vector2(0.0, 3.0)
	title.size = Vector2(238.0, 28.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", 15 if is_mob else 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	title.add_theme_color_override("font_outline_color", Color(0.18, 0.08, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	_hdr_count_lbl = Label.new()
	_hdr_count_lbl.clip_text = true
	_hdr_count_lbl.text = "0 / %d COLLECTED" % RelicCatalog.get_all_relics().size()
	_hdr_count_lbl.position = Vector2(18.0, 18.0)
	_hdr_count_lbl.size = Vector2(210.0, 20.0)
	_hdr_count_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_hdr_count_lbl.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	_hdr_count_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_hdr_count_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	_hdr_count_lbl.add_theme_constant_override("outline_size", 2)
	_win.add_child(_hdr_count_lbl)

	var rule_hint := Label.new()
	rule_hint.clip_text = true
	rule_hint.text = "1 COM/UNC · 1 RARE/EPIC · 1 LEGEND · SINGLE-USE"
	rule_hint.position = Vector2(_win_w - 328.0, 18.0)
	rule_hint.size = Vector2(278.0, 20.0)
	rule_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rule_hint.add_theme_font_override("font", UITheme.FONT_BODY)
	rule_hint.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	rule_hint.add_theme_color_override("font_color", Color(0.95, 0.72, 0.56))
	_win.add_child(rule_hint)

	var close_btn := TextureButton.new()
	close_btn.texture_normal = UITheme.TEX_CLOSE_BTN
	close_btn.texture_hover = UITheme.TEX_CLOSE_BTN
	close_btn.texture_pressed = UITheme.TEX_CLOSE_BTN
	close_btn.ignore_texture_size = true
	close_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	close_btn.position = Vector2(_win_w - 44.0, 6.0)
	close_btn.size = Vector2(36.0, 36.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.pressed.connect(close)
	_win.add_child(close_btn)


func _build_gallery_cabinet(is_mob: bool) -> void:
	var cab_x := 16.0
	var cab_y := 46.0
	var cab_w := 446.0 if is_mob else 432.0
	var cab_h := _win_h - 60.0

	_cabinet_panel = Panel.new()
	_cabinet_panel.position = Vector2(cab_x, cab_y)
	_cabinet_panel.size = Vector2(cab_w, cab_h)
	_cabinet_panel.clip_contents = true
	_cabinet_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.05, 0.025, 0.020, 0.98), UITheme.GOLD_BORDER, 2, 8
	))
	_win.add_child(_cabinet_panel)

	# Guild Brass Bookmark Filter Bar across the top cornice
	var tab_bar := HBoxContainer.new()
	tab_bar.position = Vector2(10.0, 7.0)
	tab_bar.size = Vector2(cab_w - 20.0, 26.0)
	tab_bar.add_theme_constant_override("separation", 5)
	_cabinet_panel.add_child(tab_bar)

	_filter_btns.clear()
	var filters := ["ALL (%d)" % RelicCatalog.get_all_relics().size(), "STORED", "IN RUN", "LOCKED"]
	for i in range(filters.size()):
		var fbtn := Button.new()
		fbtn.text = filters[i]
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.focus_mode = Control.FOCUS_NONE
		fbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		fbtn.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		fbtn.add_theme_font_size_override("font_size", 8 if is_mob else 7)
		var idx := i
		fbtn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -5.0)
			_filter_mode = idx
			_refresh_all()
		)
		tab_bar.add_child(fbtn)
		_filter_btns.append(fbtn)

	# Handcrafted Triple-Arch Mahogany Cabinet Artwork inside bay
	var stage_y := 38.0
	var stage_h := cab_h - 46.0
	var stage_w := cab_w - 16.0
	var stage := Control.new()
	stage.position = Vector2(8.0, stage_y)
	stage.size = Vector2(stage_w, stage_h)
	stage.clip_contents = true
	_cabinet_panel.add_child(stage)

	var bg_tex := TextureRect.new()
	bg_tex.texture = TEX_VAULT_INTERIOR
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
	bg_tex.size = Vector2(stage_w, stage_h)
	bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg_tex)

	# Warm flickering candlelight halos over left & right top arch corners
	_lantern_glows.clear()
	for lx_ratio in [0.14, 0.86]:
		var glow := TextureRect.new()
		glow.texture = _glow_tex
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.position = Vector2(stage_w * lx_ratio - 30.0, stage_h * 0.14 - 30.0)
		glow.size = Vector2(60.0, 60.0)
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glow.material = mat
		stage.add_child(glow)
		_lantern_glows.append(glow)

	_shelf_slots_layer = Control.new()
	_shelf_slots_layer.size = Vector2(stage_w, stage_h)
	_shelf_slots_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_shelf_slots_layer)


func _build_curator_desk(is_mob: bool) -> void:
	var right_x := 472.0 if is_mob else 456.0
	var top_y := 46.0
	var right_w := _win_w - right_x - 16.0

	# Top Antiquarian Altar (Glass Cloche Pedestal + Crest & Nameplate)
	var insp_h := 98.0
	var altar := Panel.new()
	altar.position = Vector2(right_x, top_y)
	altar.size = Vector2(right_w, insp_h)
	altar.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.075, 0.042, 0.032, 0.96), UITheme.GOLD_BORDER, 2, 8
	))
	_win.add_child(altar)

	var alcove := Panel.new()
	alcove.position = Vector2(8.0, 8.0)
	alcove.size = Vector2(86.0, 88.0)
	alcove.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.045, 0.022, 0.024, 0.98), UITheme.GOLD_BORDER_SUBTLE, 1, 6
	))
	altar.add_child(alcove)

	_show_aura = TextureRect.new()
	_show_aura.texture = _glow_tex
	_show_aura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_show_aura.stretch_mode = TextureRect.STRETCH_SCALE
	_show_aura.position = Vector2(6.0, 5.0)
	_show_aura.size = Vector2(74.0, 74.0)
	_show_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var aura_mat := CanvasItemMaterial.new()
	aura_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_show_aura.material = aura_mat
	alcove.add_child(_show_aura)

	var ped := TextureRect.new()
	ped.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ped.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ped.texture = TEX_PEDESTAL
	ped.position = Vector2(7.0, 7.0)
	ped.size = Vector2(72.0, 76.0)
	ped.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ped.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alcove.add_child(ped)

	_show_icon = TextureRect.new()
	_show_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_show_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_show_icon.position = Vector2(21.0, 19.0)
	_show_icon.size = Vector2(44.0, 44.0)
	_show_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_show_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alcove.add_child(_show_icon)

	_float_tw = _show_icon.create_tween().set_loops()
	_float_tw.tween_property(_show_icon, "position:y", 15.0, 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_float_tw.tween_property(_show_icon, "position:y", 19.0, 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var meta_x := 104.0
	var meta_w := right_w - meta_x - 10.0

	var top_meta := HBoxContainer.new()
	top_meta.position = Vector2(meta_x, 10.0)
	top_meta.size = Vector2(meta_w, 18.0)
	top_meta.add_theme_constant_override("separation", 6)
	altar.add_child(top_meta)

	_show_faction_icon = TextureRect.new()
	_show_faction_icon.custom_minimum_size = Vector2(16.0, 16.0)
	_show_faction_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_show_faction_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_show_faction_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	top_meta.add_child(_show_faction_icon)

	_show_rarity = Label.new()
	_show_rarity.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_show_rarity.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	top_meta.add_child(_show_rarity)

	_show_name = Label.new()
	_show_name.position = Vector2(meta_x, 29.0)
	_show_name.size = Vector2(meta_w, 22.0)
	_show_name.clip_text = true
	_show_name.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_show_name.add_theme_font_size_override("font_size", 11 if is_mob else 10)
	_show_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	altar.add_child(_show_name)

	_show_faction = Label.new()
	_show_faction.clip_text = true
	_show_faction.position = Vector2(meta_x, 52.0)
	_show_faction.size = Vector2(meta_w, 16.0)
	_show_faction.clip_text = true
	_show_faction.add_theme_font_override("font", UITheme.FONT_BODY)
	_show_faction.add_theme_font_size_override("font_size", 10 if is_mob else 9)
	_show_faction.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	altar.add_child(_show_faction)

	_show_status = Label.new()
	_show_status.position = Vector2(meta_x, 73.0)
	_show_status.size = Vector2(meta_w, 20.0)
	_show_status.clip_text = true
	_show_status.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_show_status.add_theme_font_size_override("font_size", 8)
	altar.add_child(_show_status)

	# Middle Illuminated HD Parchment Scroll Effect Card
	var scroll_y := top_y + insp_h + 6.0
	var scroll_h := 108.0
	var scroll_tex := TextureRect.new()
	scroll_tex.position = Vector2(right_x, scroll_y)
	scroll_tex.size = Vector2(right_w, scroll_h)
	scroll_tex.texture = UITheme.make_hd_parchment_texture(int(right_w), int(scroll_h), true)
	scroll_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll_tex.stretch_mode = TextureRect.STRETCH_SCALE
	scroll_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(scroll_tex)

	_show_category = Label.new()
	_show_category.position = Vector2(18.0, 10.0)
	_show_category.size = Vector2(right_w - 36.0, 16.0)
	_show_category.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_show_category.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_show_category.add_theme_font_size_override("font_size", 8)
	_show_category.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	scroll_tex.add_child(_show_category)

	_show_desc = Label.new()
	_show_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_show_desc.position = Vector2(18.0, 26.0)
	_show_desc.size = Vector2(right_w - 36.0, scroll_h - 38.0)
	_show_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_show_desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_show_desc.add_theme_font_override("font", UITheme.FONT_BODY)
	_show_desc.add_theme_font_size_override("font_size", 10 if is_mob else 9)
	_show_desc.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	_show_desc.add_theme_constant_override("line_spacing", 2)
	scroll_tex.add_child(_show_desc)

	# Bottom Velvet Expedition Satchel (Run Loadout + Wax Seal CTA)
	var prep_y := scroll_y + scroll_h + 6.0
	var prep_h := _win_h - prep_y - 14.0
	var satchel := Panel.new()
	satchel.position = Vector2(right_x, prep_y)
	satchel.size = Vector2(right_w, prep_h)
	satchel.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.085, 0.045, 0.032, 0.96), UITheme.GOLD_BORDER, 2, 8
	))
	_win.add_child(satchel)

	var seal_ico := TextureRect.new()
	seal_ico.texture = TEX_WAX_SEAL
	seal_ico.position = Vector2(10.0, 6.0)
	seal_ico.size = Vector2(20.0, 20.0)
	seal_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	satchel.add_child(seal_ico)

	_loadout_hdr = Label.new()
	_loadout_hdr.text = "SATCHEL (0/%d) · 1 C/U · 1 R/E · 1 LEG" % GameConfig.MAX_ACTIVE_RELICS_PER_RUN
	_loadout_hdr.position = Vector2(34.0, 7.0)
	_loadout_hdr.size = Vector2(right_w - 44.0, 16.0)
	_loadout_hdr.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_loadout_hdr.add_theme_font_size_override("font_size", 8)
	_loadout_hdr.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	satchel.add_child(_loadout_hdr)

	var slot_row := HBoxContainer.new()
	slot_row.position = Vector2(10.0, 24.0)
	slot_row.size = Vector2(right_w - 20.0, 48.0)
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 10)
	satchel.add_child(slot_row)

	_loadout_slots.clear()
	for i in range(GameConfig.MAX_ACTIVE_RELICS_PER_RUN):
		var sp := Panel.new()
		sp.custom_minimum_size = Vector2(58.0, 46.0)
		sp.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			Color(0.11, 0.035, 0.038, 0.96), UITheme.GOLD_BORDER_SUBTLE, 2, 14
		))
		slot_row.add_child(sp)
		_loadout_slots.append(sp)

	var btn_row := HBoxContainer.new()
	btn_row.position = Vector2(10.0, prep_h - 40.0)
	btn_row.size = Vector2(right_w - 20.0, 32.0)
	btn_row.add_theme_constant_override("separation", 10)
	satchel.add_child(btn_row)

	_stage_btn = Button.new()
	_stage_btn.text = "STAGE RELIC"
	_stage_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_btn.clip_text = true
	UITheme.style_secondary_button(_stage_btn, 9 if is_mob else 8)
	_stage_btn.pressed.connect(_on_stage_pressed)
	btn_row.add_child(_stage_btn)

	_confirm_btn = Button.new()
	_confirm_btn.text = "SEAL FOR RUN"
	_confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_confirm_btn.clip_text = true
	UITheme.style_primary_button(_confirm_btn, 9 if is_mob else 8)
	_confirm_btn.pressed.connect(_open_confirm_modal)
	btn_row.add_child(_confirm_btn)


func _build_confirm_modal(is_mob: bool) -> void:
	_confirm_overlay = Control.new()
	_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	_confirm_overlay.z_index = 20
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirm_overlay)

	var cdim := ColorRect.new()
	cdim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cdim.color = Color(0.01, 0.005, 0.005, 0.72)
	cdim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_overlay.add_child(cdim)

	var cw := 470.0 if is_mob else 434.0
	var ch := 274.0 if is_mob else 252.0
	var box := Panel.new()
	box.name = "ConfirmBox"
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -cw * 0.5
	box.offset_right = cw * 0.5
	box.offset_top = -ch * 0.5 + 12.0
	box.offset_bottom = ch * 0.5 + 12.0
	box.size = Vector2(cw, ch)
	box.pivot_offset = box.size * 0.5
	box.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_confirm_overlay.add_child(box)

	var title := Label.new()
	title.text = "SEAL RELICS FOR EXPEDITION?"
	title.position = Vector2(24.0, 20.0)
	title.size = Vector2(cw - 48.0, 26.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", 14 if is_mob else 12)
	title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	title.add_theme_constant_override("outline_size", 3)
	box.add_child(title)

	_confirm_icons_row = HBoxContainer.new()
	_confirm_icons_row.position = Vector2(24.0, 52.0)
	_confirm_icons_row.size = Vector2(cw - 48.0, 54.0)
	_confirm_icons_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_confirm_icons_row.add_theme_constant_override("separation", 12)
	box.add_child(_confirm_icons_row)

	var warn_scroll := TextureRect.new()
	warn_scroll.position = Vector2(28.0, 112.0)
	warn_scroll.size = Vector2(cw - 56.0, ch - 178.0)
	warn_scroll.texture = UITheme.make_hd_parchment_texture(int(cw - 56.0), int(ch - 178.0), false)
	warn_scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	warn_scroll.stretch_mode = TextureRect.STRETCH_SCALE
	box.add_child(warn_scroll)

	_confirm_body_lbl = Label.new()
	_confirm_body_lbl.position = Vector2(14.0, 8.0)
	_confirm_body_lbl.size = Vector2(warn_scroll.size.x - 28.0, warn_scroll.size.y - 16.0)
	_confirm_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_confirm_body_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_confirm_body_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 10)
	_confirm_body_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	warn_scroll.add_child(_confirm_body_lbl)

	var b_y := ch - 52.0
	var modal_btn_row := HBoxContainer.new()
	modal_btn_row.name = "ModalBtnRow"
	modal_btn_row.position = Vector2(36.0, b_y)
	modal_btn_row.size = Vector2(cw - 72.0, 36.0)
	modal_btn_row.add_theme_constant_override("separation", 14)
	box.add_child(modal_btn_row)

	var ok_btn := Button.new()
	ok_btn.name = "ConfirmTakeBtn"
	ok_btn.text = "CONFIRM & TAKE"
	ok_btn.custom_minimum_size = Vector2(150.0, 36.0)
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_btn.clip_text = true
	UITheme.style_confirm_button(ok_btn, 10 if is_mob else 9)
	ok_btn.pressed.connect(_confirm_commit_staged)
	modal_btn_row.add_child(ok_btn)

	var cancel_btn := Button.new()
	cancel_btn.name = "CancelModalBtn"
	cancel_btn.text = "CANCEL"
	cancel_btn.custom_minimum_size = Vector2(130.0, 36.0)
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.clip_text = true
	UITheme.style_secondary_button(cancel_btn, 10 if is_mob else 9)
	cancel_btn.pressed.connect(_close_confirm_modal)
	modal_btn_row.add_child(cancel_btn)


func _refresh_all() -> void:
	var valid_staged: Array[String] = []
	var rem := GameConfig.get_remaining_prep_slots()
	var used_slots: Array[int] = []
	for pid in GameConfig.get_prepared_relics():
		var pslot := RelicCatalog.get_loadout_slot_index(pid)
		if pslot >= 0 and not used_slots.has(pslot):
			used_slots.append(pslot)
	for sid in _staged_ids:
		var sslot := RelicCatalog.get_loadout_slot_index(sid)
		if GameConfig.owns_relic_in_vault(sid) and not GameConfig.is_relic_prepared_for_run(sid) and not valid_staged.has(sid) and sslot >= 0 and not used_slots.has(sslot):
			if valid_staged.size() < rem:
				valid_staged.append(sid)
				used_slots.append(sslot)
	_staged_ids = valid_staged

	var owned_count := GameConfig.get_vault_relics().size()
	var prepared_count := GameConfig.get_prepared_relics().size()
	if _hdr_count_lbl != null:
		_hdr_count_lbl.text = "%d / %d STORED · %d IN RUN" % [owned_count, RelicCatalog.get_all_relics().size(), prepared_count]

	for i in range(_filter_btns.size()):
		var active := i == _filter_mode
		var btn := _filter_btns[i]
		UITheme.style_tab_pill(btn, active, 8)

	_rebuild_gallery_shelves()
	_refresh_inspector()
	_refresh_loadout()


func _matches_filter(rid: String) -> bool:
	var is_owned := GameConfig.owns_relic_in_vault(rid)
	var is_armed := GameConfig.is_relic_prepared_for_run(rid)
	match _filter_mode:
		FILTER_AVAILABLE:
			return is_owned
		FILTER_ARMED:
			return is_armed
		FILTER_MISSING:
			return not is_owned and not is_armed
		_:
			return true


func _rebuild_gallery_shelves() -> void:
	if _shelf_slots_layer == null:
		return
	for ch in _shelf_slots_layer.get_children():
		_shelf_slots_layer.remove_child(ch)
		ch.queue_free()

	var sw := _shelf_slots_layer.size.x
	var sh := _shelf_slots_layer.size.y
	# Distribute all 15 relics cleanly across the 3 mahogany cabinet bays & 3 oak shelves (5 + 5 + 5):
	var row_cols: Array = [
		[0.152, 0.376, 0.500, 0.624, 0.848],
		[0.152, 0.376, 0.500, 0.624, 0.848],
		[0.152, 0.376, 0.500, 0.624, 0.848],
	]
	var row_ys: Array[float] = [0.270, 0.518, 0.708]
	var all_relics := RelicCatalog.get_all_relics()

	for idx in range(mini(all_relics.size(), 15)):
		var r: Dictionary = all_relics[idx]
		var rid := str(r.get("id", ""))
		var row_i := 0 if idx < 5 else (1 if idx < 10 else 2)
		var col_list: Array = row_cols[row_i]
		var col_i := idx if idx < 5 else (idx - 5 if idx < 10 else idx - 10)
		var slot_w := 48.0
		var slot_h := 52.0
		var px: float = sw * float(col_list[col_i]) - slot_w * 0.5
		var py: float = sh * row_ys[row_i] - slot_h * 0.5

		var matches := _matches_filter(rid)
		var is_owned := GameConfig.owns_relic_in_vault(rid)
		var is_armed := GameConfig.is_relic_prepared_for_run(rid)
		var is_staged := _staged_ids.has(rid)
		var is_sel := _selected_id == rid
		var r_col := RelicCatalog.get_rarity_color(str(r.get("rarity", "RARE")))

		var niche := Control.new()
		niche.position = Vector2(px, py)
		niche.size = Vector2(slot_w, slot_h)
		if not matches:
			niche.modulate = Color(1.0, 1.0, 1.0, 0.24)
		_shelf_slots_layer.add_child(niche)

		# Small bronze-velvet pedestal pad beneath each relic on the shelf
		var pad := Panel.new()
		pad.position = Vector2(7.0, slot_h - 10.0)
		pad.size = Vector2(slot_w - 14.0, 6.0)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pad.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			Color(0.32, 0.08, 0.06, 0.90) if (is_owned or is_armed) else Color(0.08, 0.05, 0.04, 0.70),
			UITheme.GOLD_BORDER if is_sel else Color(0.55, 0.38, 0.16, 0.65),
			1, 2
		))
		niche.add_child(pad)

		# Subtle rarity backlight aura for owned/armed relics, or bright selection halo
		if is_owned or is_armed or is_sel:
			var glow := TextureRect.new()
			glow.texture = _glow_tex
			glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			glow.stretch_mode = TextureRect.STRETCH_SCALE
			glow.position = Vector2(-4.0, -4.0)
			glow.size = Vector2(slot_w + 8.0, slot_h + 4.0)
			glow.modulate = Color(r_col.r, r_col.g, r_col.b, 0.85 if is_sel else 0.42)
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var gmat := CanvasItemMaterial.new()
			gmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			glow.material = gmat
			niche.add_child(glow)

		var ico := TextureRect.new()
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = RelicCatalog.load_icon(rid)
		ico.position = Vector2(6.0, 3.0)
		ico.size = Vector2(slot_w - 12.0, slot_h - 12.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_owned:
			ico.modulate = Color.WHITE
		elif is_armed:
			ico.modulate = Color(0.70, 0.98, 0.78, 0.88)
		else:
			ico.modulate = Color(0.03, 0.02, 0.02, 0.78)
		niche.add_child(ico)

		if not is_owned and not is_armed:
			var q := Label.new()
			q.text = "?"
			q.position = Vector2(0.0, 8.0)
			q.size = Vector2(slot_w, 22.0)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			q.add_theme_font_size_override("font_size", 11)
			q.add_theme_color_override("font_color", Color(0.74, 0.60, 0.34, 0.75))
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
			niche.add_child(q)

		# Selection outline reticle around active niche
		if is_sel:
			var sel_ring := Panel.new()
			sel_ring.position = Vector2(1.0, 0.0)
			sel_ring.size = Vector2(slot_w - 2.0, slot_h - 2.0)
			sel_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sel_ring.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				Color(0.0, 0.0, 0.0, 0.0), UITheme.GOLD_BORDER_BRIGHT, 2, 6
			))
			niche.add_child(sel_ring)

		if is_armed or is_staged:
			var pill := Label.new()
			pill.text = "IN RUN" if is_armed else "STAGED"
			pill.position = Vector2(2.0, -4.0)
			pill.size = Vector2(slot_w - 4.0, 11.0)
			pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			pill.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			pill.add_theme_font_size_override("font_size", 6)
			pill.add_theme_color_override("font_color", UITheme.GREEN_TEXT if is_armed else UITheme.GOLD_TEXT)
			pill.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
			pill.add_theme_constant_override("outline_size", 3)
			pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			niche.add_child(pill)

		var hit := Button.new()
		hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hit.focus_mode = Control.FOCUS_NONE
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.tooltip_text = "%s (%s)" % [str(r.get("name", "")), "Undiscovered" if (not is_owned and not is_armed) else str(r.get("rarity", ""))]
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			hit.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var target_id := rid
		hit.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -5.0)
			_selected_id = target_id
			_refresh_all()
		)
		niche.add_child(hit)


func _refresh_inspector() -> void:
	if _selected_id == "":
		return
	var r := RelicCatalog.get_relic(_selected_id)
	if r.is_empty():
		return
	var is_owned := GameConfig.owns_relic_in_vault(_selected_id)
	var is_armed := GameConfig.is_relic_prepared_for_run(_selected_id)
	var is_staged := _staged_ids.has(_selected_id)
	var r_col := RelicCatalog.get_rarity_color(str(r.get("rarity", "RARE")))
	var faction := str(r.get("faction", "Neutral"))

	if _show_icon != null:
		_show_icon.texture = RelicCatalog.load_icon(_selected_id)
		_show_icon.modulate = Color.WHITE if (is_owned or is_armed) else Color(0.06, 0.05, 0.05, 0.78)
	if _show_aura != null:
		_show_aura.visible = is_owned or is_armed
		_show_aura.modulate = Color(r_col.r, r_col.g, r_col.b, 0.78)
	if _show_faction_icon != null:
		var fl := faction.to_lower()
		var crest_key := "Neutral"
		if fl.contains("spade") or fl.contains("wyvern"):
			crest_key = "Wyvern"
		elif fl.contains("heart") or fl.contains("phoenix"):
			crest_key = "Phoenix"
		elif fl.contains("club") or fl.contains("golem"):
			crest_key = "Golem"
		elif fl.contains("diamond") or fl.contains("archer"):
			crest_key = "Archer"
		elif fl.contains("jester") or fl.contains("joker"):
			crest_key = "Jester"
		_show_faction_icon.texture = SUIT_CRESTS.get(crest_key, SUIT_CRESTS["Neutral"]) as Texture2D

	if _show_rarity != null:
		_show_rarity.text = str(r.get("rarity", "RARE"))
		_show_rarity.add_theme_color_override("font_color", r_col if (is_owned or is_armed) else UITheme.SUBTLE_TEXT)
	if _show_name != null:
		_show_name.text = str(r.get("name", "Relic")) if (is_owned or is_armed) else "??? · UNDISCOVERED"
		_show_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT if (is_owned or is_armed) else UITheme.SUBTLE_TEXT)
	if _show_faction != null:
		_show_faction.text = faction
	if _show_status != null:
		if is_armed:
			_show_status.text = "● ARMED FOR NEXT RUN"
			_show_status.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		elif is_staged:
			_show_status.text = "◈ STAGED IN SATCHEL"
			_show_status.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		elif is_owned:
			_show_status.text = "◆ AVAILABLE IN VAULT"
			_show_status.add_theme_color_override("font_color", Color(0.70, 0.92, 1.0))
		else:
			_show_status.text = "✕ DEFEAT ENEMIES TO DISCOVER"
			_show_status.add_theme_color_override("font_color", UITheme.BURGUNDY_TEXT)
	if _show_category != null:
		_show_category.text = "— %s RELIC —" % str(r.get("category", "TREASURE")).to_upper()
	if _show_desc != null:
		if is_owned or is_armed:
			_show_desc.text = str(r.get("desc", ""))
		else:
			_show_desc.text = "Not yet in your Relic Cabinet. Defeat bosses and elite commanders in battle to claim this treasure."


func _refresh_loadout() -> void:
	var prepared := GameConfig.get_prepared_relics()
	var total_committed := prepared.size()
	var total_selected := total_committed + _staged_ids.size()

	if _loadout_hdr != null:
		_loadout_hdr.text = "SATCHEL (%d/%d) · 1 C/U · 1 R/E · 1 LEG" % [total_selected, GameConfig.MAX_ACTIVE_RELICS_PER_RUN]

	var is_owned := GameConfig.owns_relic_in_vault(_selected_id)
	var is_armed := GameConfig.is_relic_prepared_for_run(_selected_id)
	var is_staged := _staged_ids.has(_selected_id)
	var prep_check := GameConfig.can_prepare_relic_with_batch(_selected_id, _staged_ids)
	var sel_slot_idx := RelicCatalog.get_loadout_slot_index(_selected_id)
	var sel_slot_short := RelicCatalog.get_loadout_slot_short_label(sel_slot_idx)

	if _stage_btn != null:
		if is_armed:
			_stage_btn.text = "ALREADY ARMED"
			_stage_btn.disabled = true
		elif is_staged:
			_stage_btn.text = "REMOVE STAGED"
			_stage_btn.disabled = false
		elif not is_owned:
			_stage_btn.text = "NOT OWNED"
			_stage_btn.disabled = true
		elif not bool(prep_check.get("ok", false)):
			var reason := str(prep_check.get("reason", ""))
			if reason == "tier_taken":
				_stage_btn.text = "%s SLOT FULL" % str(prep_check.get("slot_label", "TIER"))
			else:
				_stage_btn.text = "SATCHEL FULL (%d)" % GameConfig.MAX_ACTIVE_RELICS_PER_RUN
			_stage_btn.disabled = true
		else:
			_stage_btn.text = "STAGE (%s)" % sel_slot_short
			_stage_btn.disabled = false

	if _confirm_btn != null:
		_confirm_btn.disabled = _staged_ids.is_empty()
		_confirm_btn.text = "SEAL %d FOR RUN" % _staged_ids.size() if not _staged_ids.is_empty() else "SEAL FOR RUN"

	var slot_items: Array[Dictionary] = [{}, {}, {}]
	for rid in prepared:
		var s_idx := RelicCatalog.get_loadout_slot_index(rid)
		if s_idx >= 0 and s_idx < slot_items.size() and slot_items[s_idx].is_empty():
			slot_items[s_idx] = {"id": rid, "state": "armed"}
	for rid in _staged_ids:
		var s_idx := RelicCatalog.get_loadout_slot_index(rid)
		if s_idx >= 0 and s_idx < slot_items.size() and slot_items[s_idx].is_empty():
			slot_items[s_idx] = {"id": rid, "state": "staged"}

	for i in range(_loadout_slots.size()):
		var slot := _loadout_slots[i]
		for ch in slot.get_children():
			slot.remove_child(ch)
			ch.queue_free()
		var item: Dictionary = slot_items[i] if i < slot_items.size() else {}
		var tier_col := RelicCatalog.get_loadout_slot_color(i)
		var tier_short := RelicCatalog.get_loadout_slot_short_label(i)
		var tier_full := RelicCatalog.get_loadout_slot_label(i)
		if item.is_empty():
			slot.tooltip_text = "%s Slot — Stage 1 %s relic for this run." % [tier_full, tier_full.to_lower()]
			slot.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				Color(0.085, 0.030, 0.032, 0.94), Color(tier_col.r, tier_col.g, tier_col.b, 0.55), 2, 16
			))
			var empty_lbl := Label.new()
			empty_lbl.text = "+"
			empty_lbl.position = Vector2(0.0, 2.0)
			empty_lbl.size = Vector2(slot.custom_minimum_size.x, 28.0)
			empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			empty_lbl.add_theme_font_size_override("font_size", 11)
			empty_lbl.add_theme_color_override("font_color", Color(tier_col.r, tier_col.g, tier_col.b, 0.65))
			slot.add_child(empty_lbl)

			var tier_lbl := Label.new()
			tier_lbl.text = tier_short
			tier_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			tier_lbl.offset_left = 2.0
			tier_lbl.offset_right = -2.0
			tier_lbl.offset_top = -13.0
			tier_lbl.offset_bottom = -2.0
			tier_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tier_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tier_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			tier_lbl.add_theme_font_size_override("font_size", 5)
			tier_lbl.add_theme_color_override("font_color", Color(tier_col.r, tier_col.g, tier_col.b, 0.85))
			slot.add_child(tier_lbl)
			continue

		var rid := str(item["id"])
		var is_item_armed := str(item["state"]) == "armed"
		var rel_info := RelicCatalog.get_relic(rid)
		slot.tooltip_text = "%s (%s)\n%s" % [str(rel_info.get("name", rid)), tier_full, str(rel_info.get("desc", ""))]
		slot.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			Color(0.10, 0.16, 0.10, 0.96) if is_item_armed else Color(0.18, 0.12, 0.05, 0.96),
			UITheme.GREEN_BORDER if is_item_armed else UITheme.GOLD_BORDER_BRIGHT,
			2, 16
		))

		var ico := TextureRect.new()
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = RelicCatalog.load_icon(rid)
		ico.position = Vector2(14.0, 3.0)
		ico.size = Vector2(30.0, 30.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(ico)

		var badge := Label.new()
		badge.text = "LOCKED" if is_item_armed else "REMOVE"
		badge.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		badge.offset_left = 2.0
		badge.offset_right = -2.0
		badge.offset_top = -13.0
		badge.offset_bottom = -2.0
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		badge.add_theme_font_size_override("font_size", 5)
		badge.add_theme_color_override("font_color", UITheme.GREEN_TEXT if is_item_armed else UITheme.GOLD_TEXT)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(badge)

		var btn := Button.new()
		btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var target_rid := rid
		btn.pressed.connect(func():
			if is_item_armed:
				_selected_id = target_rid
			else:
				_staged_ids.erase(target_rid)
			AudioManager.play("ui_click", 0.05, -6.0)
			_refresh_all()
		)
		slot.add_child(btn)


func _on_stage_pressed() -> void:
	if _selected_id == "" or not GameConfig.owns_relic_in_vault(_selected_id):
		return
	if GameConfig.is_relic_prepared_for_run(_selected_id):
		return
	if _staged_ids.has(_selected_id):
		_staged_ids.erase(_selected_id)
		AudioManager.play("ui_click", 0.05, -6.0)
	else:
		var prep_check := GameConfig.can_prepare_relic_with_batch(_selected_id, _staged_ids)
		if not bool(prep_check.get("ok", false)):
			return
		_staged_ids.append(_selected_id)
		AudioManager.play("card_flip", 0.04, -4.0)
	_refresh_all()


func _open_confirm_modal() -> void:
	if _staged_ids.is_empty():
		return
	for ch in _confirm_icons_row.get_children():
		_confirm_icons_row.remove_child(ch)
		ch.queue_free()

	var names: Array[String] = []
	for sid in _staged_ids:
		var rel := RelicCatalog.get_relic(sid)
		names.append(str(rel.get("name", sid)))
		var frame := Panel.new()
		frame.custom_minimum_size = Vector2(52.0, 52.0)
		frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_BRIGHT, 2, 16))
		_confirm_icons_row.add_child(frame)
		var ico := TextureRect.new()
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = RelicCatalog.load_icon(sid)
		ico.position = Vector2(6.0, 6.0)
		ico.size = Vector2(40.0, 40.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame.add_child(ico)

	_confirm_body_lbl.text = "Take %s from permanent storage into your next battle?\nCommitted relics cannot be returned to the cabinet and are consumed once the run ends." % ", ".join(names)
	_confirm_overlay.visible = true
	AudioManager.play("ui_click", 0.04, -4.0)


func _close_confirm_modal() -> void:
	if _confirm_overlay != null:
		_confirm_overlay.visible = false


func _confirm_commit_staged() -> void:
	if _staged_ids.is_empty():
		_close_confirm_modal()
		return
	var batch := _staged_ids.duplicate()
	if GameConfig.commit_relics_for_run(batch):
		_staged_ids.clear()
		_close_confirm_modal()
		AudioManager.play("shop_purchase", 0.04, -3.0)
		AudioManager.play("magic_ui_1", 0.04, -4.0)
		_refresh_all()
		preparation_confirmed.emit(batch)


func _on_profile_changed() -> void:
	if visible:
		_refresh_all()


func open(from_battle_prep: bool = false) -> void:
	_return_to_cards_on_close = from_battle_prep
	_staged_ids.clear()
	_close_confirm_modal()
	_refresh_all()
	UITheme.animate_floating_open(self, _dim, _win, UITheme.DIM_COLOR.a)


func close() -> void:
	if not visible:
		return
	_close_confirm_modal()
	_staged_ids.clear()
	AudioManager.play("ui_click", 0.04, -4.0)
	UITheme.animate_floating_close(self, _dim, _win, func(): closed.emit())
