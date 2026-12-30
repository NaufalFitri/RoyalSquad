# res://scripts/ui/SettingsPanel.gd
extends Control

signal settings_closed
signal quit_game_requested
signal save_and_quit_requested
signal gameplay_changed

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const TEX_DIVIDER := UITheme.TEX_DIVIDER
const TEX_CLOSE := UITheme.TEX_CLOSE_BTN
const FONT_PIXEL := UITheme.FONT_DISPLAY
const FONT_SMALL := UITheme.FONT_BODY

const DIM_COLOR := UITheme.DIM_COLOR
const PANEL_SIZE := Vector2(560.0, 514.0)

const COLOR_GOLD := UITheme.GOLD_TEXT
const COLOR_LABEL := UITheme.CREAM_TEXT
const COLOR_VALUE := Color(1.0, 0.82, 0.42)
const COLOR_MUTED := UITheme.BURGUNDY_TEXT
const COLOR_SUBTLE := UITheme.SUBTLE_TEXT

const CHANNELS := [
	{"id": "master", "label": "MASTER"},
	{"id": "music", "label": "MUSIC"},
	{"id": "sfx", "label": "SOUND FX"},
]

var _panel: Panel
var _dim: ColorRect
var _tween: Tween
var _sliders := {}
var _value_labels := {}
var _mute_buttons := {}
var _mute_all_button: Button
var _song_name_label: Label
var _change_song_button: Button
var _quit_btn: Button
var _quit_note: Label
var _in_game_mode: bool = false
var _wave_active_hint: bool = false
var _current_wave_hint: int = 1
var _in_game_confirm_overlay: Control
var _in_game_confirm_panel: Panel
var _in_game_confirm_body: Label
var _menu_exit_confirm_overlay: Control
var _menu_exit_confirm_panel: Panel

var auto_start_enabled: bool = false
var prep_timer_seconds: float = 30.0
var show_minimap: bool = true
var show_damage_numbers: bool = true
var show_vignette: bool = true
var show_tooltips: bool = true

var _gameplay_toggles := {}
var _prep_seconds_slider: HSlider
var _prep_seconds_label: Label

func set_in_game_mode(in_game: bool) -> void:
	_in_game_mode = in_game
	_refresh_quit_copy()

func set_exit_wave_context(wave_active: bool, display_wave: int) -> void:
	_wave_active_hint = wave_active
	_current_wave_hint = maxi(1, display_wave)

func _refresh_quit_copy() -> void:
	if _quit_btn != null and is_instance_valid(_quit_btn):
		_quit_btn.text = "RETURN TO MAIN MENU" if _in_game_mode else "EXIT GAME"
	if _quit_note != null and is_instance_valid(_quit_note):
		_quit_note.text = (
			"Saves 1 run slot per mode when returning to the main menu."
			if _in_game_mode
			else "Closes Royal Squad and returns to desktop."
		)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_index = 112
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var ps := Vector2(640.0, 524.0) if is_mob else PANEL_SIZE
	var lbl_fs := 12 if is_mob else 10
	var val_fs := 13 if is_mob else 11
	var btn_fs := 11 if is_mob else 9
	var small_btn_fs := 10 if is_mob else 8

	var rest_scale := Vector2.ONE
	var y_shift := 4.0 if is_mob else 2.0
	_panel = Panel.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -ps.x * 0.5
	_panel.offset_right = ps.x * 0.5
	_panel.offset_top = -ps.y * 0.5 + y_shift
	_panel.offset_bottom = ps.y * 0.5 + y_shift
	_panel.size = ps
	_panel.scale = rest_scale
	_panel.pivot_offset = ps * 0.5
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	add_child(_panel)

	# Antique gold ribbon header banner (avoids making purple dominant on utility screens)
	var rb_sz := Vector2(276.0, 46.0) if is_mob else Vector2(246.0, 44.0)
	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(int(rb_sz.x), int(rb_sz.y), false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((ps.x - rb_sz.x) * 0.5, 16.0)
	ribbon.size = rb_sz
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(ribbon)

	var title := Label.new()
	title.text = "SETTINGS"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(rb_sz.x, 36.0 if is_mob else 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 20 if is_mob else 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	var div_top := TextureRect.new()
	div_top.texture = TEX_DIVIDER
	div_top.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div_top.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div_top.position = Vector2((ps.x - 220.0) * 0.5, 62.0)
	div_top.size = Vector2(220.0, 10.0)
	div_top.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	div_top.modulate = Color(1.0, 0.92, 0.72, 0.85)
	div_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(div_top)

	var grabber_tex := _make_grabber_texture(20 if is_mob else 18, false)
	var grabber_hi := _make_grabber_texture(20 if is_mob else 18, true)

	# --- Audio recessed chamber ---
	var audio_box := _make_chamber_panel(Vector2(34.0, 74.0), Vector2(ps.x - 68.0, 144.0 if is_mob else 140.0))
	_panel.add_child(audio_box)

	var a_title := _make_section_label("AUDIO", Vector2(16.0, 8.0), Vector2(140.0, 22.0))
	audio_box.add_child(a_title)

	var mute_all_sz := Vector2(136.0, 24.0) if is_mob else Vector2(122.0, 22.0)
	_mute_all_button = _make_seal_button("MUTE ALL", Vector2(audio_box.size.x - mute_all_sz.x - 16.0, 7.0), mute_all_sz, btn_fs, FONT_PIXEL)
	_mute_all_button.pressed.connect(_on_mute_all_pressed)
	audio_box.add_child(_mute_all_button)
	_mute_all_button.set_deferred("size", mute_all_sz)

	var row_y := 35.0 if is_mob else 34.0
	var lbl_w := 114.0 if is_mob else 100.0
	var sl_x := 136.0 if is_mob else 124.0
	var sl_w := (audio_box.size.x - sl_x - 166.0) if is_mob else 216.0
	for ch in CHANNELS:
		var id: String = ch["id"]
		var lbl := Label.new()
		lbl.name = "Lbl_" + id
		lbl.text = ch["label"]
		lbl.position = Vector2(16.0, row_y)
		lbl.size = Vector2(lbl_w, 22.0 if is_mob else 20.0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_PIXEL)
		lbl.add_theme_font_size_override("font_size", lbl_fs)
		lbl.add_theme_color_override("font_color", COLOR_LABEL)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		audio_box.add_child(lbl)

		var slider := HSlider.new()
		slider.name = "Slider_" + id
		slider.position = Vector2(sl_x, row_y + 1.0)
		slider.size = Vector2(sl_w, 20.0 if is_mob else 18.0)
		slider.min_value = 0.0
		slider.max_value = 100.0
		slider.step = 1.0
		slider.focus_mode = Control.FOCUS_NONE
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_slider(slider, grabber_tex, grabber_hi)
		slider.value_changed.connect(_on_slider_changed.bind(id))
		audio_box.add_child(slider)
		_sliders[id] = slider

		var val := Label.new()
		val.name = "Val_" + id
		val.add_theme_font_override("font", FONT_SMALL)
		val.add_theme_font_size_override("font_size", val_fs)
		val.add_theme_color_override("font_color", COLOR_VALUE)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.mouse_filter = Control.MOUSE_FILTER_IGNORE
		audio_box.add_child(val)
		val.position = Vector2(sl_x + sl_w + 6.0, row_y)
		val.size = Vector2(58.0, 22.0 if is_mob else 20.0)
		_value_labels[id] = val

		var mute_w := 76.0 if is_mob else 68.0
		var mute := _make_seal_button("ON", Vector2(audio_box.size.x - mute_w - 16.0, row_y - 1.0), Vector2(mute_w, 24.0 if is_mob else 22.0), btn_fs, FONT_PIXEL)
		mute.name = "Mute_" + id
		mute.pressed.connect(_on_mute_pressed.bind(id))
		audio_box.add_child(mute)
		_mute_buttons[id] = mute

		row_y += 26.0 if is_mob else 25.0

	var song_lbl := Label.new()
	song_lbl.clip_text = true
	song_lbl.text = "MUSIC TRACK"
	song_lbl.position = Vector2(16.0, row_y + 2.0)
	song_lbl.size = Vector2(lbl_w + 2.0, 22.0)
	song_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	song_lbl.add_theme_font_override("font", FONT_PIXEL)
	song_lbl.add_theme_font_size_override("font_size", lbl_fs)
	song_lbl.add_theme_color_override("font_color", COLOR_LABEL)
	song_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	audio_box.add_child(song_lbl)

	var ch_song_w := 136.0 if is_mob else 118.0
	_song_name_label = Label.new()
	_song_name_label.text = AudioManager.get_current_song_name()
	_song_name_label.position = Vector2(sl_x + 4.0, row_y + 2.0)
	_song_name_label.size = Vector2(audio_box.size.x - (sl_x + 4.0) - ch_song_w - 22.0, 22.0)
	_song_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_song_name_label.clip_text = true
	_song_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_song_name_label.add_theme_font_override("font", FONT_SMALL)
	_song_name_label.add_theme_font_size_override("font_size", val_fs)
	_song_name_label.add_theme_color_override("font_color", COLOR_VALUE)
	_song_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	audio_box.add_child(_song_name_label)

	_change_song_button = _make_seal_button("CHANGE SONG", Vector2(audio_box.size.x - ch_song_w - 16.0, row_y + 1.0), Vector2(ch_song_w, 26.0 if is_mob else 24.0), small_btn_fs, FONT_PIXEL)
	_apply_seal_style(_change_song_button, UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE)
	_change_song_button.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		AudioManager.next_song()
		_refresh_controls()
	)
	audio_box.add_child(_change_song_button)

	# --- Gameplay recessed chamber ---
	var game_box := _make_chamber_panel(Vector2(34.0, 224.0 if is_mob else 222.0), Vector2(ps.x - 68.0, 208.0 if is_mob else 198.0))
	_panel.add_child(game_box)

	var g_title := _make_section_label("GAMEPLAY", Vector2(16.0, 8.0), Vector2(160.0, 22.0))
	game_box.add_child(g_title)

	var rst_sz := Vector2(172.0, 24.0) if is_mob else Vector2(154.0, 22.0)
	var reset_btn := _make_seal_button("RESET DEFAULTS", Vector2(game_box.size.x - rst_sz.x - 16.0, 7.0), rst_sz, small_btn_fs, FONT_PIXEL)
	_apply_seal_style(reset_btn, UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE)
	reset_btn.pressed.connect(_reset_gameplay_defaults)
	game_box.add_child(reset_btn)
	reset_btn.set_deferred("size", rst_sz)

	var gy := 42.0
	var toggles := [
		{"id": "auto_start", "label": "AUTO-START WAVES"},
		{"id": "minimap", "label": "SHOW MINIMAP"},
		{"id": "damage_numbers", "label": "DAMAGE NUMBERS"},
		{"id": "vignette", "label": "LOW-HP WARNING"},
		{"id": "tooltips", "label": "CARD TOOLTIPS"},
	]
	for t in toggles:
		var id: String = t["id"]
		var lbl := Label.new()
		lbl.text = t["label"]
		lbl.position = Vector2(16.0, gy)
		lbl.size = Vector2(300.0 if is_mob else 280.0, 22.0 if is_mob else 20.0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_PIXEL)
		lbl.add_theme_font_size_override("font_size", lbl_fs)
		lbl.add_theme_color_override("font_color", COLOR_LABEL)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		game_box.add_child(lbl)

		var t_btn_sz := Vector2(96.0, 24.0) if is_mob else Vector2(86.0, 22.0)
		var btn := _make_seal_button("ON", Vector2(game_box.size.x - t_btn_sz.x - 16.0, gy - 1.0), t_btn_sz, btn_fs, FONT_PIXEL)
		btn.name = "Toggle_" + id
		btn.pressed.connect(_on_toggle_pressed.bind(id))
		game_box.add_child(btn)
		_gameplay_toggles[id] = btn
		gy += 27.0 if is_mob else 26.0

	var ps_lbl := Label.new()
	ps_lbl.text = "PREP TIMER (SEC)"
	ps_lbl.position = Vector2(16.0, gy + 4.0)
	ps_lbl.size = Vector2(174.0 if is_mob else 148.0, 20.0)
	ps_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ps_lbl.add_theme_font_override("font", FONT_PIXEL)
	ps_lbl.add_theme_font_size_override("font_size", lbl_fs)
	ps_lbl.add_theme_color_override("font_color", COLOR_LABEL)
	ps_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_box.add_child(ps_lbl)

	var ps_sl_x := 196.0 if is_mob else 170.0
	_prep_seconds_slider = HSlider.new()
	_prep_seconds_slider.position = Vector2(ps_sl_x, gy + 5.0)
	_prep_seconds_slider.size = Vector2(game_box.size.x - ps_sl_x - 92.0, 20.0 if is_mob else 18.0)
	_prep_seconds_slider.min_value = 10.0
	_prep_seconds_slider.max_value = 90.0
	_prep_seconds_slider.step = 5.0
	_prep_seconds_slider.focus_mode = Control.FOCUS_NONE
	_prep_seconds_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_slider(_prep_seconds_slider, grabber_tex, grabber_hi)
	_prep_seconds_slider.value_changed.connect(_on_prep_seconds_changed)
	game_box.add_child(_prep_seconds_slider)

	_prep_seconds_label = Label.new()
	_prep_seconds_label.add_theme_font_override("font", FONT_SMALL)
	_prep_seconds_label.add_theme_font_size_override("font_size", val_fs)
	_prep_seconds_label.add_theme_color_override("font_color", COLOR_VALUE)
	_prep_seconds_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prep_seconds_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prep_seconds_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_box.add_child(_prep_seconds_label)
	_prep_seconds_label.position = Vector2(game_box.size.x - 84.0, gy + 4.0)
	_prep_seconds_label.size = Vector2(68.0, 20.0)

	# --- Footer: Auto-save note & Quit/Return button ---
	var note := Label.new()
	note.text = "Audio & gameplay preferences save automatically."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.add_theme_font_override("font", FONT_SMALL)
	note.add_theme_font_size_override("font_size", 11 if is_mob else 10)
	note.add_theme_color_override("font_color", COLOR_SUBTLE)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(note)
	note.position = Vector2(34.0, 434.0 if is_mob else 424.0)
	note.size = Vector2(ps.x - 68.0, 18.0 if is_mob else 16.0)

	var q_sz := Vector2(360.0, 38.0) if is_mob else Vector2(320.0, 34.0)
	_quit_btn = Button.new()
	_quit_btn.name = "QuitGameButton"
	_quit_btn.text = "EXIT GAME"
	_quit_btn.position = Vector2((ps.x - q_sz.x) * 0.5, 453.0 if is_mob else 444.0)
	_quit_btn.custom_minimum_size = q_sz
	_quit_btn.size = q_sz
	UITheme.style_medieval_button(_quit_btn, 13 if is_mob else 11, Color(1.0, 0.45, 0.40))
	_quit_btn.pivot_offset = _quit_btn.size * 0.5
	_bind_button_anim(_quit_btn, 1.03, 0.96)
	_quit_btn.pressed.connect(_on_quit_game_pressed)
	_panel.add_child(_quit_btn)

	_quit_note = Label.new()
	_quit_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quit_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_quit_note.add_theme_font_override("font", FONT_SMALL)
	_quit_note.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	_quit_note.add_theme_color_override("font_color", COLOR_SUBTLE)
	_quit_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quit_note.position = Vector2(34.0, 490.0 if is_mob else 480.0)
	_quit_note.size = Vector2(ps.x - 68.0, 18.0 if is_mob else 16.0)
	_panel.add_child(_quit_note)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE
	close_btn.expand_icon = true
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.position = Vector2(ps.x - 48.0, 6.0)
	close_btn.size = Vector2(40.0, 40.0)
	close_btn.pivot_offset = Vector2(20.0, 20.0)
	close_btn.tooltip_text = "Close settings (Esc)"
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_bind_button_anim(close_btn, 1.10, 0.94)
	close_btn.pressed.connect(close)
	_panel.add_child(close_btn)

	_refresh_quit_copy()
	_load_gameplay_settings()
	_refresh_gameplay_controls()
	AudioManager.settings_changed.connect(_refresh_controls)
	_refresh_controls()

func _make_chamber_panel(pos: Vector2, rect_size: Vector2) -> Panel:
	var box := Panel.new()
	box.position = pos
	box.size = rect_size
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.065, 0.042, 0.036, 0.88), UITheme.GOLD_BORDER_SUBTLE, 1, 8))
	return box

func _make_section_label(text: String, pos: Vector2, rect_size: Vector2) -> Label:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.size = rect_size
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	lbl.add_theme_color_override("font_color", COLOR_GOLD)
	lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl

func _make_seal_button(text: String, pos: Vector2, btn_size: Vector2, font_size: int, font_res: Font = FONT_PIXEL) -> Button:
	var btn := Button.new()
	btn.add_theme_font_override("font", font_res)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.text = text
	btn.clip_text = true
	btn.position = pos
	btn.custom_minimum_size = btn_size
	btn.size = btn_size
	btn.pivot_offset = btn_size * 0.5
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.92))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.88, 0.54))
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	btn.add_theme_constant_override("outline_size", 2)
	_apply_seal_style(btn, Color(0.16, 0.11, 0.09, 0.96), Color(0.70, 0.54, 0.24, 0.92))
	_bind_button_anim(btn, 1.04, 0.95)
	return btn

func _apply_seal_style(btn: Button, bg: Color, border: Color) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg.lightened(0.10) if state == "hover" else (bg.darkened(0.14) if state == "pressed" else bg)
		sb.border_color = border.lightened(0.16) if state == "hover" else border
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 6.0
		sb.content_margin_right = 6.0
		sb.content_margin_top = 1.0
		sb.content_margin_bottom = 2.0
		btn.add_theme_stylebox_override(state, sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _style_slider(slider: HSlider, grabber_tex: Texture2D, grabber_hi: Texture2D) -> void:
	slider.add_theme_stylebox_override("slider", _make_track_sb())
	slider.add_theme_stylebox_override("grabber_area", _make_fill_sb(Color(0.78, 0.55, 0.18)))
	slider.add_theme_stylebox_override("grabber_area_highlight", _make_fill_sb(Color(0.92, 0.68, 0.24)))
	slider.add_theme_icon_override("grabber", grabber_tex)
	slider.add_theme_icon_override("grabber_highlight", grabber_hi)
	slider.add_theme_icon_override("grabber_disabled", grabber_tex)

func _make_track_sb() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.045, 0.028, 0.022, 0.96)
	sb.border_color = Color(0.56, 0.42, 0.20, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	return sb

func _make_fill_sb(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(0.98, 0.84, 0.44, 0.95)
	sb.border_width_right = 1
	sb.set_corner_radius_all(5)
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	return sb

func _make_grabber_texture(tex_size: int, highlight: bool) -> ImageTexture:
	var img := Image.create(tex_size, tex_size, false, Image.FORMAT_RGBA8)
	var c := (tex_size - 1) * 0.5
	for y in range(tex_size):
		for x in range(tex_size):
			var d := Vector2(x - c, y - c).length()
			if d > c + 0.3:
				continue
			var col := Color(0.18, 0.10, 0.04)
			if d <= c - 4.0:
				var t := clampf(d / maxf(1.0, c - 4.0), 0.0, 1.0)
				col = Color(0.96, 0.72, 0.26).lerp(Color(0.56, 0.18, 0.10), t)
				if highlight:
					col = col.lightened(0.16)
			elif d <= c - 1.4:
				var g_t := clampf((d - (c - 4.0)) / 2.6, 0.0, 1.0)
				col = Color(1.0, 0.90, 0.54).lerp(Color(0.76, 0.52, 0.16), g_t)
				if highlight:
					col = col.lightened(0.12)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _bind_button_anim(btn: Button, hover_scale: float = 1.04, press_scale: float = 0.96) -> void:
	btn.set_meta("_hovered", false)
	btn.mouse_entered.connect(func():
		btn.set_meta("_hovered", true)
		AudioManager.play("ui_hover", 0.05, -13.0)
		_animate_button(btn, hover_scale, Color(1.06, 1.04, 1.0), 0.12)
	)
	btn.mouse_exited.connect(func():
		btn.set_meta("_hovered", false)
		_animate_button(btn, 1.0, Color.WHITE, 0.14)
	)
	btn.button_down.connect(func():
		_animate_button(btn, press_scale, Color(0.92, 0.89, 0.86), 0.06)
	)
	btn.button_up.connect(func():
		var hovered: bool = bool(btn.get_meta("_hovered", false))
		_animate_button(
			btn,
			hover_scale if hovered else 1.0,
			Color(1.06, 1.04, 1.0) if hovered else Color.WHITE,
			0.11
		)
	)

func _animate_button(btn: Control, target_scale: float, target_mod: Color, duration: float) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	if btn.has_meta("_anim_tween"):
		var old_tw := btn.get_meta("_anim_tween") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var tw := btn.create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	tw.tween_property(btn, "scale", Vector2(target_scale, target_scale), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "modulate", target_mod, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	btn.set_meta("_anim_tween", tw)

func _on_slider_changed(value: float, channel: String) -> void:
	AudioManager.set_channel(channel, value / 100.0)

func _on_mute_pressed(channel: String) -> void:
	var now_muted := not AudioManager.is_channel_muted(channel)
	AudioManager.set_channel_muted(channel, now_muted)
	if not now_muted:
		AudioManager.play("ui_toggle", 0.04, -5.0)

func _on_mute_all_pressed() -> void:
	var mute := not AudioManager.is_all_muted()
	AudioManager.set_mute_all(mute)
	if not mute:
		AudioManager.play("ui_toggle", 0.04, -5.0)

func _refresh_controls() -> void:
	for ch in CHANNELS:
		var id: String = ch["id"]
		var vol := AudioManager.get_channel(id)
		var muted := AudioManager.is_channel_muted(id)
		var slider: HSlider = _sliders.get(id)
		if slider != null:
			slider.set_value_no_signal(vol * 100.0)
		var is_mob_c := GameConfig != null and GameConfig.is_mobile_layout()
		var val: Label = _value_labels.get(id)
		if val != null:
			val.text = "MUTE" if muted else "%d%%" % roundi(vol * 100.0)
			val.add_theme_font_size_override("font_size", (11 if muted else 13) if is_mob_c else (9 if muted else 11))
			val.add_theme_color_override("font_color", COLOR_MUTED if muted else COLOR_VALUE)
		var mb: Button = _mute_buttons.get(id)
		if mb != null:
			mb.text = "MUTED" if muted else "ON"
			if muted:
				_apply_seal_style(mb, UITheme.BURGUNDY_BG, UITheme.BURGUNDY_BORDER)
			else:
				_apply_seal_style(mb, UITheme.GREEN_BG, UITheme.GREEN_BORDER)
	if _mute_all_button != null:
		var all_muted := AudioManager.is_all_muted()
		_mute_all_button.text = "UNMUTE ALL" if all_muted else "MUTE ALL"
		if all_muted:
			_apply_seal_style(_mute_all_button, UITheme.BURGUNDY_BG, UITheme.BURGUNDY_BORDER)
		else:
			_apply_seal_style(_mute_all_button, UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE)
	if _song_name_label != null:
		_song_name_label.text = AudioManager.get_current_song_name()

func _load_gameplay_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://game_settings.cfg") == OK:
		auto_start_enabled = bool(cfg.get_value("gameplay", "auto_start", false))
		prep_timer_seconds = float(cfg.get_value("gameplay", "prep_timer", 30.0))
		show_minimap = bool(cfg.get_value("gameplay", "minimap", true))
		show_damage_numbers = bool(cfg.get_value("gameplay", "damage_numbers", true))
		show_vignette = bool(cfg.get_value("gameplay", "vignette", true))
		show_tooltips = bool(cfg.get_value("gameplay", "tooltips", true))

func _save_gameplay_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gameplay", "auto_start", auto_start_enabled)
	cfg.set_value("gameplay", "prep_timer", prep_timer_seconds)
	cfg.set_value("gameplay", "minimap", show_minimap)
	cfg.set_value("gameplay", "damage_numbers", show_damage_numbers)
	cfg.set_value("gameplay", "vignette", show_vignette)
	cfg.set_value("gameplay", "tooltips", show_tooltips)
	cfg.save("user://game_settings.cfg")

func _refresh_gameplay_controls() -> void:
	for id in _gameplay_toggles.keys():
		var btn: Button = _gameplay_toggles[id]
		var val := _gameplay_value(id)
		btn.text = "ON" if val else "OFF"
		if val:
			_apply_seal_style(btn, UITheme.GREEN_BG, UITheme.GREEN_BORDER)
		else:
			_apply_seal_style(btn, UITheme.BURGUNDY_BG, UITheme.BURGUNDY_BORDER)
	if _prep_seconds_slider != null:
		_prep_seconds_slider.set_value_no_signal(prep_timer_seconds)
	if _prep_seconds_label != null:
		_prep_seconds_label.text = "%ds" % roundi(prep_timer_seconds)

func _gameplay_value(id: String) -> bool:
	match id:
		"auto_start": return auto_start_enabled
		"minimap": return show_minimap
		"damage_numbers": return show_damage_numbers
		"vignette": return show_vignette
		"tooltips": return show_tooltips
	return true

func _set_gameplay_value(id: String, v: bool) -> void:
	match id:
		"auto_start": auto_start_enabled = v
		"minimap": show_minimap = v
		"damage_numbers": show_damage_numbers = v
		"vignette": show_vignette = v
		"tooltips": show_tooltips = v

func _on_toggle_pressed(id: String) -> void:
	_set_gameplay_value(id, not _gameplay_value(id))
	_save_gameplay_settings()
	_refresh_gameplay_controls()
	gameplay_changed.emit()
	AudioManager.play("ui_toggle", 0.04, -5.0)

func _on_prep_seconds_changed(value: float) -> void:
	prep_timer_seconds = value
	if _prep_seconds_label != null:
		_prep_seconds_label.text = "%ds" % roundi(value)
	_save_gameplay_settings()
	gameplay_changed.emit()

func _reset_gameplay_defaults() -> void:
	auto_start_enabled = false
	prep_timer_seconds = 30.0
	show_minimap = true
	show_damage_numbers = true
	show_vignette = true
	show_tooltips = true
	_save_gameplay_settings()
	_refresh_gameplay_controls()
	gameplay_changed.emit()
	AudioManager.play("ui_toggle", 0.04, -5.0)

func _on_quit_game_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -4.0)
	_open_exit_confirm()

func _ensure_in_game_confirm_overlay() -> void:
	if _in_game_confirm_overlay != null and is_instance_valid(_in_game_confirm_overlay):
		return
	_in_game_confirm_overlay = Control.new()
	_in_game_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_in_game_confirm_overlay.visible = false
	_in_game_confirm_overlay.z_index = 20
	_in_game_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_in_game_confirm_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.005, 0.02, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_exit_confirm()
	)
	_in_game_confirm_overlay.add_child(dim)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var pw := 604.0 if is_mob else 540.0
	var ph := 328.0 if is_mob else 304.0
	_in_game_confirm_panel = Panel.new()
	_in_game_confirm_panel.set_anchors_preset(Control.PRESET_CENTER)
	_in_game_confirm_panel.size = Vector2(pw, ph)
	_in_game_confirm_panel.offset_left = -pw * 0.5
	_in_game_confirm_panel.offset_top = -ph * 0.5
	_in_game_confirm_panel.offset_right = pw * 0.5
	_in_game_confirm_panel.offset_bottom = ph * 0.5
	_in_game_confirm_panel.pivot_offset = _in_game_confirm_panel.size * 0.5
	_in_game_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_in_game_confirm_panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_in_game_confirm_overlay.add_child(_in_game_confirm_panel)

	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(270, 44, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((pw - 270.0) * 0.5, 16.0)
	ribbon.size = Vector2(270.0, 44.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_in_game_confirm_panel.add_child(ribbon)

	var title := Label.new()
	title.text = "EXIT TO MENU"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon.size.x, 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 17 if is_mob else 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	UITheme.add_panel_divider(_in_game_confirm_panel, Vector2((pw - 210.0) * 0.5, 62.0), 210.0)

	var inner := VBoxContainer.new()
	inner.position = Vector2(52.0, 78.0)
	inner.size = Vector2(pw - 104.0, ph - 122.0)
	inner.add_theme_constant_override("separation", 12)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_in_game_confirm_panel.add_child(inner)

	var chamber := PanelContainer.new()
	chamber.custom_minimum_size = Vector2(0.0, 74.0)
	chamber.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chamber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ch_sb := UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 8, 10)
	chamber.add_theme_stylebox_override("panel", ch_sb)
	inner.add_child(chamber)

	_in_game_confirm_body = Label.new()
	_in_game_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_in_game_confirm_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_in_game_confirm_body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_in_game_confirm_body.add_theme_font_override("font", FONT_SMALL)
	_in_game_confirm_body.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	_in_game_confirm_body.add_theme_color_override("font_color", COLOR_LABEL)
	_in_game_confirm_body.add_theme_constant_override("line_spacing", 3)
	chamber.add_child(_in_game_confirm_body)

	var top_btns := HBoxContainer.new()
	top_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	top_btns.add_theme_constant_override("separation", 16)
	inner.add_child(top_btns)

	var save_btn := Button.new()
	save_btn.text = "SAVE & EXIT"
	save_btn.custom_minimum_size = Vector2(226.0, 46.0) if is_mob else Vector2(204.0, 42.0)
	save_btn.size = save_btn.custom_minimum_size
	save_btn.pivot_offset = save_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(save_btn, 13 if is_mob else 11)
	_bind_button_anim(save_btn, 1.04, 0.96)
	save_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -3.0)
		_in_game_confirm_overlay.visible = false
		save_and_quit_requested.emit()
	)
	top_btns.add_child(save_btn)

	var nosave_btn := Button.new()
	nosave_btn.text = "DON'T SAVE"
	nosave_btn.custom_minimum_size = Vector2(226.0, 46.0) if is_mob else Vector2(204.0, 42.0)
	nosave_btn.size = nosave_btn.custom_minimum_size
	nosave_btn.pivot_offset = nosave_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(nosave_btn, 13 if is_mob else 11, Color(1.0, 0.45, 0.40))
	_bind_button_anim(nosave_btn, 1.04, 0.96)
	nosave_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		_in_game_confirm_overlay.visible = false
		quit_game_requested.emit()
	)
	top_btns.add_child(nosave_btn)

	var bot_row := HBoxContainer.new()
	bot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_child(bot_row)

	var stay_btn := Button.new()
	stay_btn.text = "KEEP PLAYING"
	stay_btn.custom_minimum_size = Vector2(246.0, 42.0) if is_mob else Vector2(220.0, 38.0)
	stay_btn.size = stay_btn.custom_minimum_size
	stay_btn.pivot_offset = stay_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(stay_btn, 12 if is_mob else 10, Color(0.84, 0.82, 0.86))
	_bind_button_anim(stay_btn, 1.04, 0.96)
	stay_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -5.0)
		_close_exit_confirm()
	)
	bot_row.add_child(stay_btn)


func _ensure_menu_exit_confirm_overlay() -> void:
	if _menu_exit_confirm_overlay != null and is_instance_valid(_menu_exit_confirm_overlay):
		return
	_menu_exit_confirm_overlay = Control.new()
	_menu_exit_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_exit_confirm_overlay.visible = false
	_menu_exit_confirm_overlay.z_index = 20
	_menu_exit_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_menu_exit_confirm_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.005, 0.02, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_exit_confirm()
	)
	_menu_exit_confirm_overlay.add_child(dim)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var pw := 524.0 if is_mob else 464.0
	var ph := 272.0 if is_mob else 248.0
	_menu_exit_confirm_panel = Panel.new()
	_menu_exit_confirm_panel.set_anchors_preset(Control.PRESET_CENTER)
	_menu_exit_confirm_panel.size = Vector2(pw, ph)
	_menu_exit_confirm_panel.offset_left = -pw * 0.5
	_menu_exit_confirm_panel.offset_top = -ph * 0.5
	_menu_exit_confirm_panel.offset_right = pw * 0.5
	_menu_exit_confirm_panel.offset_bottom = ph * 0.5
	_menu_exit_confirm_panel.pivot_offset = _menu_exit_confirm_panel.size * 0.5
	_menu_exit_confirm_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_menu_exit_confirm_panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_menu_exit_confirm_overlay.add_child(_menu_exit_confirm_panel)

	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(240, 44, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((pw - 240.0) * 0.5, 16.0)
	ribbon.size = Vector2(240.0, 44.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_exit_confirm_panel.add_child(ribbon)

	var title := Label.new()
	title.text = "EXIT GAME?"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon.size.x, 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 17 if is_mob else 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	UITheme.add_panel_divider(_menu_exit_confirm_panel, Vector2((pw - 180.0) * 0.5, 62.0), 180.0)

	var inner := VBoxContainer.new()
	inner.position = Vector2(52.0, 78.0)
	inner.size = Vector2(pw - 104.0, ph - 122.0)
	inner.add_theme_constant_override("separation", 14)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_exit_confirm_panel.add_child(inner)

	var chamber := PanelContainer.new()
	chamber.custom_minimum_size = Vector2(0.0, 62.0)
	chamber.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chamber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chamber.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 8, 10))
	inner.add_child(chamber)

	var body := Label.new()
	body.text = "Close RoyalSquad and return to desktop?"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body.add_theme_font_override("font", FONT_SMALL)
	body.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	body.add_theme_color_override("font_color", COLOR_LABEL)
	body.add_theme_constant_override("line_spacing", 3)
	chamber.add_child(body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	inner.add_child(btn_row)

	var exit_btn := Button.new()
	exit_btn.text = "EXIT GAME"
	exit_btn.custom_minimum_size = Vector2(190.0, 46.0) if is_mob else Vector2(170.0, 42.0)
	exit_btn.size = exit_btn.custom_minimum_size
	exit_btn.pivot_offset = exit_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(exit_btn, 13 if is_mob else 11, Color(1.0, 0.45, 0.40))
	_bind_button_anim(exit_btn, 1.04, 0.96)
	exit_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -3.0)
		_menu_exit_confirm_overlay.visible = false
		quit_game_requested.emit()
	)
	btn_row.add_child(exit_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCEL"
	cancel_btn.custom_minimum_size = Vector2(190.0, 46.0) if is_mob else Vector2(170.0, 42.0)
	cancel_btn.size = cancel_btn.custom_minimum_size
	cancel_btn.pivot_offset = cancel_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(cancel_btn, 13 if is_mob else 11, Color(0.84, 0.82, 0.86))
	_bind_button_anim(cancel_btn, 1.04, 0.96)
	cancel_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -5.0)
		_close_exit_confirm()
	)
	btn_row.add_child(cancel_btn)


func _open_exit_confirm() -> void:
	var target_overlay: Control
	var target_panel: Panel
	if _in_game_mode:
		_ensure_in_game_confirm_overlay()
		var wave_note := (
			"Wave %d is active — squad will save at Wave %d start." % [_current_wave_hint, _current_wave_hint]
			if _wave_active_hint
			else "Wave %d progress will overwrite the %s save slot." % [_current_wave_hint, GameConfig.mode_label()]
		)
		_in_game_confirm_body.text = "Save your %s run before returning to the main menu?\n%s\n(DON'T SAVE discards the saved run.)" % [GameConfig.mode_label(), wave_note]
		target_overlay = _in_game_confirm_overlay
		target_panel = _in_game_confirm_panel
	else:
		_ensure_menu_exit_confirm_overlay()
		target_overlay = _menu_exit_confirm_overlay
		target_panel = _menu_exit_confirm_panel
	target_overlay.visible = true
	target_overlay.move_to_front()
	target_panel.scale = Vector2(0.90, 0.90)
	target_panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	tw.tween_property(target_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(target_panel, "modulate:a", 1.0, 0.14)


func _close_exit_confirm() -> void:
	if _in_game_confirm_overlay != null:
		_in_game_confirm_overlay.visible = false
	if _menu_exit_confirm_overlay != null:
		_menu_exit_confirm_overlay.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var any_confirm := (_in_game_confirm_overlay != null and _in_game_confirm_overlay.visible) or (_menu_exit_confirm_overlay != null and _menu_exit_confirm_overlay.visible)
		if any_confirm:
			_close_exit_confirm()
		else:
			close()
		get_viewport().set_input_as_handled()

func open() -> void:
	if visible:
		move_to_front()
		return
	visible = true
	add_to_group("modal_open")
	move_to_front()
	_refresh_controls()
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var target_sc := Vector2.ONE if is_mob else Vector2(0.88, 0.88)
	_panel.scale = target_sc * 0.93
	_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(_panel, "scale", target_sc, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.16)
	_tween.tween_property(_dim, "color", DIM_COLOR, 0.2)
	AudioManager.play("ui_click", 0.04, -4.0)

func close() -> void:
	if not visible:
		return
	remove_from_group("modal_open")
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var target_sc := Vector2.ONE if is_mob else Vector2(0.88, 0.88)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(_panel, "scale", target_sc * 0.94, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.15)
	_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.15)
	_tween.chain().tween_callback(func():
		visible = false
		_panel.scale = target_sc
		_panel.modulate = Color.WHITE
		AudioManager.play("ui_click", 0.04, -6.0)
		settings_closed.emit()
	)
