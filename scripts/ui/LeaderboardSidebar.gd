# res://scripts/ui/LeaderboardSidebar.gd
extends Control

@export var panel_width: float = 376.0
@export var slide_duration: float = 0.24

const FONT_PIXEL: Font = preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const FONT_BOOKMARK: Font = preload("res://assets/fonts/medieval-pixel.ttf")
const TEX_BTN_ICON: Texture2D = preload("res://assets/sprites/HUD/leaderboard_button_hd.png")
const TEX_BG: Texture2D = preload("res://assets/sprites/ui/combination_bg.png")
const BookmarkFlagBgScript := preload("res://scripts/ui/BookmarkFlagBg.gd")
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.68)
const SUIT_TEXTURES := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/cards/Spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/cards/Heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/cards/Club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/cards/Diamond.png"),
}

const COLOR_TITLE := Color(1.0, 0.86, 0.45)
const COLOR_NAME := Color(0.99, 0.94, 0.82)
const COLOR_BORDER := Color(0.80, 0.62, 0.30, 0.95)

var _board: ArenaBoardManager = null
var _spawner: WaveSpawner = null
var _dim: ColorRect
var _dim_tween: Tween
var _drawer: Control
var _toggle_btn: Button
var _toggle_arrow: Label
var _status_lbl: Label
var _summary_lbl: Label
var _rows_vbox: VBoxContainer
var _sort_dmg_btn: Button
var _sort_heal_btn: Button
var _sort_by: String = "damage"
var _is_open: bool = false
var _tween: Tween
var _live_timer: float = 0.0
var _dirty: bool = true

signal sidebar_opened


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _dim != null and is_instance_valid(_dim):
		_dim.size = size


func setup(board_manager: ArenaBoardManager, wave_spawner: WaveSpawner) -> void:
	_board = board_manager
	_spawner = wave_spawner
	if _board != null and not _board.wave_leaderboard_changed.is_connected(_on_leaderboard_changed):
		_board.wave_leaderboard_changed.connect(_on_leaderboard_changed)
	_dirty = true
	if _is_open:
		_refresh_rows()


func _on_leaderboard_changed() -> void:
	_dirty = true


func _process(delta: float) -> void:
	if not _is_open:
		return
	_live_timer += delta / maxf(Engine.time_scale, 0.01)
	if _dirty and _live_timer >= 0.12:
		_live_timer = 0.0
		_refresh_rows()


func _make_panel_sb(bg: Color, border: Color, radius: int, border_w: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.visible = false
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.z_index = 107
	_dim.z_as_relative = false
	_dim.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _is_open:
			close_sidebar()
	)
	add_child(_dim)

	var d_w := 436.0 if (GameConfig != null and GameConfig.is_mobile_layout()) else panel_width
	panel_width = d_w
	_drawer = Control.new()
	_drawer.anchor_left = 1.0
	_drawer.anchor_right = 1.0
	_drawer.anchor_top = 0.0
	_drawer.anchor_bottom = 1.0
	_drawer.offset_left = 0.0
	_drawer.offset_right = panel_width
	_drawer.z_index = 102
	_drawer.z_as_relative = false
	add_child(_drawer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxTexture.new()
	style.texture = TEX_BG
	style.texture_margin_left = 54.0
	style.texture_margin_right = 54.0
	style.texture_margin_top = 56.0
	style.texture_margin_bottom = 56.0
	style.content_margin_left = 24.0
	style.content_margin_right = 20.0
	style.content_margin_top = 24.0
	style.content_margin_bottom = 24.0
	panel.add_theme_stylebox_override("panel", style)
	_drawer.add_child(panel)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var btn_w := 96.0 if is_mob else 78.0
	var btn_h := 84.0 if is_mob else 70.0
	var notch_d := 10.0 if is_mob else 8.0
	var top_y := -5.0 if is_mob else -21.0

	_toggle_btn = Button.new()
	_toggle_btn.name = "LeaderboardToggle"
	_toggle_btn.text = ""
	_toggle_btn.tooltip_text = "Unit Leaderboard (Damage, Heal & Casualties)"
	_toggle_btn.focus_mode = Control.FOCUS_NONE
	_toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_toggle_btn.custom_minimum_size = Vector2(btn_w, btn_h)
	_toggle_btn.anchor_left = 0.0
	_toggle_btn.anchor_right = 0.0
	_toggle_btn.anchor_top = 0.5
	_toggle_btn.anchor_bottom = 0.5
	_toggle_btn.offset_left = -btn_w
	_toggle_btn.offset_right = 0.0
	_toggle_btn.offset_top = top_y
	_toggle_btn.offset_bottom = top_y + btn_h
	_toggle_btn.pivot_offset = Vector2(btn_w, btn_h * 0.5)
	_toggle_btn.clip_contents = false
	for st in ["normal", "hover", "pressed", "focus"]:
		_toggle_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_toggle_btn.pressed.connect(toggle_sidebar)
	_toggle_btn.mouse_entered.connect(func():
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_toggle_btn, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	_toggle_btn.mouse_exited.connect(func():
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_toggle_btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	_drawer.add_child(_toggle_btn)

	var flag := BookmarkFlagBgScript.new()
	flag.attach_side = "right"
	flag.notch_depth = notch_d
	flag.ribbon_color = Color(0.36, 0.13, 0.17, 0.96)
	flag.inner_color = Color(0.50, 0.20, 0.24, 0.92)
	flag.border_color = Color(0.94, 0.76, 0.34, 0.98)
	_toggle_btn.add_child(flag)

	var center_x := ((notch_d + 4.0) + (btn_w - 4.0)) * 0.5
	var icon_sz := 42.0 if is_mob else 36.0
	var icon_x := roundf(center_x - icon_sz * 0.5)
	var icon_y := 12.0 if is_mob else 10.0
	var toggle_icon := TextureRect.new()
	toggle_icon.texture = TEX_BTN_ICON
	toggle_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	toggle_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	toggle_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	toggle_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toggle_icon.position = Vector2(icon_x, icon_y)
	toggle_icon.size = Vector2(icon_sz, icon_sz)
	_toggle_btn.add_child(toggle_icon)

	var lbl_w := btn_w - notch_d - 6.0
	var btn_lbl := Label.new()
	btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_lbl.add_theme_font_override("font", FONT_BOOKMARK)
	btn_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 8)
	btn_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	btn_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	btn_lbl.add_theme_constant_override("outline_size", 3)
	btn_lbl.text = "RANKS"
	btn_lbl.clip_text = true
	btn_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle_btn.add_child(btn_lbl)
	btn_lbl.size = Vector2(lbl_w, 14.0)
	btn_lbl.position = Vector2(roundf(center_x - lbl_w * 0.5), icon_y + icon_sz + 1.0)

	_toggle_arrow = Label.new()
	_toggle_arrow.text = "◀"
	_toggle_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toggle_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toggle_arrow.add_theme_font_override("font", FONT_BOOKMARK)
	_toggle_arrow.add_theme_font_size_override("font_size", 8)
	_toggle_arrow.add_theme_color_override("font_color", COLOR_TITLE)
	_toggle_arrow.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_toggle_arrow.add_theme_constant_override("outline_size", 2)
	_toggle_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle_arrow.position = Vector2(-11.0, (btn_h - 18.0) * 0.5)
	_toggle_arrow.size = Vector2(12.0, 18.0)
	_toggle_btn.add_child(_toggle_arrow)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "UNIT LEADERBOARD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 22 if is_mob else 20)
	title.add_theme_color_override("font_color", COLOR_TITLE)
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.06, 0.22))
	title.add_theme_constant_override("outline_size", 4)
	vbox.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.text = "WAVE 1  •  PREP"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_override("font", FONT_PIXEL)
	_status_lbl.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	_status_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65))
	vbox.add_child(_status_lbl)

	var sort_row := HBoxContainer.new()
	sort_row.add_theme_constant_override("separation", 6)
	sort_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(sort_row)

	var sort_sz := Vector2(164.0, 28.0) if is_mob else Vector2(142.0, 22.0)
	_sort_dmg_btn = Button.new()
	_sort_dmg_btn.text = "SORT: DAMAGE"
	_sort_dmg_btn.custom_minimum_size = sort_sz
	_sort_dmg_btn.focus_mode = Control.FOCUS_NONE
	_sort_dmg_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_sort_dmg_btn.add_theme_font_override("font", FONT_PIXEL)
	_sort_dmg_btn.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	_sort_dmg_btn.pressed.connect(func():
		_sort_by = "damage"
		_update_sort_buttons()
		_refresh_rows()
	)
	sort_row.add_child(_sort_dmg_btn)

	_sort_heal_btn = Button.new()
	_sort_heal_btn.text = "SORT: HEAL"
	_sort_heal_btn.custom_minimum_size = sort_sz
	_sort_heal_btn.focus_mode = Control.FOCUS_NONE
	_sort_heal_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_sort_heal_btn.add_theme_font_override("font", FONT_PIXEL)
	_sort_heal_btn.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	_sort_heal_btn.pressed.connect(func():
		_sort_by = "heal"
		_update_sort_buttons()
		_refresh_rows()
	)
	sort_row.add_child(_sort_heal_btn)
	_update_sort_buttons()

	_summary_lbl = Label.new()
	_summary_lbl.text = "TOTAL DMG: 0  |  HEAL: 0  |  ALIVE: 0/0"
	_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_lbl.add_theme_font_override("font", FONT_PIXEL)
	_summary_lbl.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	_summary_lbl.add_theme_color_override("font_color", Color(0.88, 0.85, 0.78))
	vbox.add_child(_summary_lbl)

	var divider := ColorRect.new()
	divider.color = Color(0.80, 0.62, 0.30, 0.55)
	divider.custom_minimum_size = Vector2(0, 1)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(divider)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)
	RoyalUITheme.style_scrollbar(scroll)

	var scroll_pad := MarginContainer.new()
	scroll_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_pad.add_theme_constant_override("margin_right", 14)
	scroll.add_child(scroll_pad)

	_rows_vbox = VBoxContainer.new()
	_rows_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_vbox.add_theme_constant_override("separation", 6)
	scroll_pad.add_child(_rows_vbox)


func _update_sort_buttons() -> void:
	if _sort_dmg_btn != null:
		var active := _sort_by == "damage"
		_sort_dmg_btn.add_theme_stylebox_override("normal", _make_panel_sb(Color(0.46, 0.16, 0.14, 0.95) if active else Color(0.16, 0.12, 0.18, 0.85), Color(1.0, 0.56, 0.34) if active else COLOR_BORDER, 5, 1, 3))
		_sort_dmg_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.78) if active else Color(0.75, 0.72, 0.68))
	if _sort_heal_btn != null:
		var active_h := _sort_by == "heal"
		_sort_heal_btn.add_theme_stylebox_override("normal", _make_panel_sb(Color(0.14, 0.38, 0.20, 0.95) if active_h else Color(0.16, 0.12, 0.18, 0.85), Color(0.45, 0.98, 0.56) if active_h else COLOR_BORDER, 5, 1, 3))
		_sort_heal_btn.add_theme_color_override("font_color", Color(0.88, 1.0, 0.90) if active_h else Color(0.75, 0.72, 0.68))


func toggle_sidebar() -> void:
	_is_open = not _is_open
	AudioManager.play("book_page", 0.05, -7.0)
	if _is_open:
		_drawer.z_index = 108
		add_to_group("modal_open")
		move_to_front()
		sidebar_opened.emit()
		_refresh_rows()
	else:
		_drawer.z_index = 102
		remove_from_group("modal_open")
	var target_left := -panel_width if _is_open else 0.0
	var target_right := 0.0 if _is_open else panel_width
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(_drawer, "offset_left", target_left, slide_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_drawer, "offset_right", target_right, slide_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _dim != null:
		if _dim_tween and _dim_tween.is_valid():
			_dim_tween.kill()
		if _is_open:
			_dim.visible = true
			_dim.mouse_filter = Control.MOUSE_FILTER_STOP
			_dim_tween = create_tween()
			_dim_tween.set_ignore_time_scale(true)
			_dim_tween.tween_property(_dim, "color", DIM_COLOR, 0.20)
		else:
			_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_dim_tween = create_tween()
			_dim_tween.set_ignore_time_scale(true)
			_dim_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.18)
			_dim_tween.tween_callback(func():
				if not _is_open and is_instance_valid(_dim):
					_dim.visible = false
			)
	_toggle_arrow.text = "▶" if _is_open else "◀"


func close_sidebar() -> void:
	if _is_open:
		toggle_sidebar()


func _refresh_rows() -> void:
	_dirty = false
	if _rows_vbox == null:
		return
	for ch in _rows_vbox.get_children():
		ch.queue_free()

	var wave_num := 1
	var phase_str := "PREP"
	if _spawner != null:
		wave_num = maxi(1, _spawner.current_wave if (_spawner.is_wave_active or _spawner.current_wave > 0) else 1)
		if _spawner.is_wave_active:
			phase_str = "LIVE"
		elif _spawner.current_wave > 0:
			phase_str = "LAST WAVE"
	if _status_lbl != null:
		_status_lbl.text = "WAVE %d  •  %s" % [wave_num, phase_str]
		_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.52, 0.42) if phase_str == "LIVE" else Color(0.95, 0.88, 0.65))

	var entries: Array[Dictionary] = _board.get_wave_leaderboard_entries(_sort_by) if _board != null else []
	var total_dmg := 0.0
	var total_heal := 0.0
	var alive_cnt := 0
	var max_dmg := 1.0
	var max_heal := 1.0
	for e in entries:
		var d := float(e.get("damage_dealt", 0.0))
		var h := float(e.get("heal_done", 0.0))
		total_dmg += d
		total_heal += h
		if not bool(e.get("is_dead", false)):
			alive_cnt += 1
		max_dmg = maxf(max_dmg, d)
		max_heal = maxf(max_heal, h)

	if _summary_lbl != null:
		_summary_lbl.text = "DMG: %d  |  HEAL: %d  |  ALIVE: %d/%d" % [roundi(total_dmg), roundi(total_heal), alive_cnt, entries.size()]

	if entries.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Deploy units to track Wave Damage,\nHealing & Casualties live."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_font_override("font", FONT_PIXEL)
		empty_lbl.add_theme_font_size_override("font_size", 11)
		empty_lbl.add_theme_color_override("font_color", Color(0.76, 0.72, 0.64))
		_rows_vbox.add_child(empty_lbl)
		return

	for i in range(entries.size()):
		var e: Dictionary = entries[i]
		var is_dead := bool(e.get("is_dead", false))
		var dmg := float(e.get("damage_dealt", 0.0))
		var heal := float(e.get("heal_done", 0.0))
		var suit := int(e.get("suit", CardData.Suit.SPADE))
		var rank := int(e.get("rank", 2))
		var tier := int(e.get("evolution_tier", 1))
		var is_joker := bool(e.get("is_joker", false))
		var is_moon := bool(e.get("is_moon_variant", false))
		var ascended := int(e.get("ascended_form", int(CardData.AscendedForm.NONE)))
		var slot_idx := int(e.get("slot_index", i))
		var uname := str(e.get("card_name", "Unit"))

		var row_bg := Color(0.24, 0.10, 0.12, 0.88) if is_dead else Color(0.14, 0.11, 0.18, 0.90)
		var row_bd := Color(0.85, 0.30, 0.28, 0.95) if is_dead else COLOR_BORDER
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_panel_sb(row_bg, row_bd, 7, 1, 7))
		_rows_vbox.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		cv.add_child(top)

		var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
		var rank_lbl := Label.new()
		rank_lbl.text = "#%d" % (i + 1)
		rank_lbl.custom_minimum_size = Vector2(26.0, 20.0) if is_mob else Vector2(22.0, 18.0)
		rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rank_lbl.add_theme_font_override("font", FONT_PIXEL)
		rank_lbl.add_theme_font_size_override("font_size", 13 if is_mob else 11)
		var rank_col := COLOR_TITLE if i == 0 else (Color(0.84, 0.88, 0.94) if i == 1 else (Color(0.86, 0.58, 0.34) if i == 2 else Color(0.76, 0.72, 0.66)))
		rank_lbl.add_theme_color_override("font_color", rank_col)
		top.add_child(rank_lbl)

		var char_tex := _resolve_unit_portrait(suit, is_joker, is_moon, ascended)
		if char_tex != null:
			var portrait_box := PanelContainer.new()
			portrait_box.custom_minimum_size = Vector2(30.0, 30.0) if is_mob else Vector2(26.0, 26.0)
			portrait_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			portrait_box.add_theme_stylebox_override("panel", _make_panel_sb(Color(0.08, 0.06, 0.10, 0.95), COLOR_BORDER, 4, 1, 2))
			top.add_child(portrait_box)

			var p_rect := TextureRect.new()
			p_rect.texture = char_tex
			p_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			p_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			p_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			portrait_box.add_child(p_rect)

		var suit_tex: Texture2D = null if is_joker else SUIT_TEXTURES.get(suit)
		if suit_tex != null:
			var icon := TextureRect.new()
			icon.texture = suit_tex
			icon.custom_minimum_size = Vector2(13.0, 13.0)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top.add_child(icon)

		var rank_tag := "WILD" if is_joker else _format_rank_tag(rank)
		var slot_tag := "S%d" % (slot_idx + 1)
		var name_lbl := Label.new()
		name_lbl.text = "%s [%s] · %s%s" % [uname, rank_tag, slot_tag, (" ★%d" % tier) if tier > 1 else ""]
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.add_theme_font_override("font", FONT_PIXEL)
		name_lbl.add_theme_font_size_override("font_size", 12 if is_mob else 10)
		name_lbl.add_theme_color_override("font_color", Color(0.78, 0.62, 0.62) if is_dead else COLOR_NAME)
		top.add_child(name_lbl)

		var status_pill := Label.new()
		status_pill.text = "DEAD" if is_dead else "ALIVE"
		status_pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_pill.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		status_pill.custom_minimum_size = Vector2(52.0, 18.0) if is_mob else Vector2(46.0, 16.0)
		status_pill.add_theme_font_override("font", FONT_PIXEL)
		status_pill.add_theme_font_size_override("font_size", 11 if is_mob else 9)
		status_pill.add_theme_color_override("font_color", Color(1.0, 0.42, 0.38) if is_dead else Color(0.45, 0.98, 0.56))
		top.add_child(status_pill)

		cv.add_child(_make_stat_row("DMG", roundi(dmg), dmg / max_dmg, Color(0.96, 0.36, 0.24), Color(1.0, 0.72, 0.54)))
		cv.add_child(_make_stat_row("HEAL", roundi(heal), heal / max_heal, Color(0.28, 0.88, 0.45), Color(0.62, 1.0, 0.72)))


func _format_rank_tag(r: int) -> String:
	match r:
		11: return "J"
		12: return "Q"
		13: return "K"
		14: return "A"
	return str(r)


func _resolve_unit_portrait(suit: int, is_joker: bool, is_moon: bool, ascended: int) -> Texture2D:
	var form_prefix: String = {
		CardData.AscendedForm.STRAIGHT_AVATAR: "Ascend",
		CardData.AscendedForm.GREATER_FLUSH: "Greater",
		CardData.AscendedForm.FULL_HOUSE_PARAGON: "Paragon",
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "Sovereign",
		CardData.AscendedForm.ROYAL_MONARCH: "Monarch",
	}.get(ascended, "")
	if is_joker:
		var variant := "MoonJoker" if is_moon else "SunJoker"
		var j_path := ("res://assets/sprites/units/%s%s.png" % [form_prefix, variant]) if form_prefix != "" else ("res://assets/sprites/units/moonJoker.png" if is_moon else "res://assets/sprites/units/sunJoker.png")
		if ResourceLoader.exists(j_path):
			return _crop_portrait_if_sheet(load(j_path) as Texture2D)
		return null
	var base_map := {
		CardData.Suit.SPADE: "Wyvern",
		CardData.Suit.HEART: "Phoenix",
		CardData.Suit.CLUB: "BaseGolem",
		CardData.Suit.DIAMOND: "BaseElf",
	}
	var asc_map := {
		CardData.Suit.SPADE: "Wyvern",
		CardData.Suit.HEART: "Phoenix",
		CardData.Suit.CLUB: "Golem",
		CardData.Suit.DIAMOND: "Elf",
	}
	var path := ""
	if form_prefix != "":
		path = "res://assets/sprites/units/%s%s.png" % [form_prefix, str(asc_map.get(suit, "Wyvern"))]
	if path == "" or not ResourceLoader.exists(path):
		path = "res://assets/sprites/units/%s.png" % str(base_map.get(suit, "Wyvern"))
	if ResourceLoader.exists(path):
		return _crop_portrait_if_sheet(load(path) as Texture2D)
	return null


func _crop_portrait_if_sheet(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var w := tex.get_width()
	var h := tex.get_height()
	if w >= 256 and h >= 256 and w == h:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(0.0, 0.0, float(w) / 4.0, float(h) / 4.0)
		return at
	return tex


func _make_stat_row(tag: String, val: int, ratio: float, bar_col: Color, txt_col: Color) -> HBoxContainer:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)

	var t_lbl := Label.new()
	t_lbl.text = tag
	t_lbl.custom_minimum_size = Vector2(40.0, 14.0) if is_mob else Vector2(34.0, 12.0)
	t_lbl.add_theme_font_override("font", FONT_PIXEL)
	t_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	t_lbl.add_theme_color_override("font_color", txt_col)
	hb.add_child(t_lbl)

	var track := Control.new()
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.custom_minimum_size = Vector2(0.0, 12.0 if is_mob else 10.0)
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(track)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.05, 0.08, 0.92)
	track.add_child(bg)

	var fill := ColorRect.new()
	fill.anchor_left = 0.0
	fill.anchor_top = 0.0
	fill.anchor_bottom = 1.0
	fill.anchor_right = clampf(ratio, 0.0, 1.0)
	fill.color = bar_col
	track.add_child(fill)

	var v_lbl := Label.new()
	v_lbl.text = str(val)
	v_lbl.custom_minimum_size = Vector2(54.0, 14.0) if is_mob else Vector2(46.0, 12.0)
	v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v_lbl.add_theme_font_override("font", FONT_PIXEL)
	v_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	v_lbl.add_theme_color_override("font_color", txt_col)
	hb.add_child(v_lbl)
	return hb
