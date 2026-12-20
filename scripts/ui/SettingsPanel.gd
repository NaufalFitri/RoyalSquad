# res://scripts/ui/SettingsPanel.gd
extends Control

signal settings_closed
signal quit_game_requested

const PATH_PANEL_BG := "res://assets/sprites/ui/settings_panel_bg.png"
const TEX_CLOSE := preload("res://assets/sprites/ui/medieval_close_btn.png")
const TEX_MENU_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_MENU_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_MENU_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const TEX_SET_BTN_NORMAL := preload("res://assets/sprites/ui/settings_btn_normal.png")
const TEX_SET_BTN_HOVER := preload("res://assets/sprites/ui/settings_btn_hover.png")
const TEX_SET_BTN_PRESSED := preload("res://assets/sprites/ui/settings_btn_pressed.png")
const FONT_PIXEL := preload("res://assets/fonts/medieval-pixel.ttf")

const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.68)
# Matches cropped settings_panel_bg.png (843x744 -> 1.133:1 aspect ratio).
const PANEL_SIZE := Vector2(580.0, 512.0)
const COLOR_GOLD := Color(1.0, 0.87, 0.46)
const COLOR_LABEL := Color(0.98, 0.93, 0.82)
const COLOR_VALUE := Color(0.98, 0.80, 0.40)
const COLOR_MUTED := Color(0.92, 0.48, 0.42)
const COLOR_SUBTLE := Color(0.76, 0.68, 0.56)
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
var auto_start_enabled: bool = true
var prep_timer_seconds: float = 30.0
var show_minimap: bool = true
var show_damage_numbers: bool = true
var show_vignette: bool = true
var show_tooltips: bool = true
signal gameplay_changed
var _gameplay_toggles := {}
var _prep_seconds_slider: HSlider
var _prep_seconds_label: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(960.0, 540.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_index = 112
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.position = Vector2.ZERO
	_dim.size = Vector2(960.0, 540.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)

	_panel = Panel.new()
	_panel.size = PANEL_SIZE
	_panel.position = Vector2((960.0 - PANEL_SIZE.x) * 0.5, (540.0 - PANEL_SIZE.y) * 0.5)
	_panel.pivot_offset = PANEL_SIZE * 0.5
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	add_child(_panel)

	var bg := TextureRect.new()
	bg.name = "PanelBG"
	bg.texture = _load_panel_bg_texture()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.position = Vector2.ZERO
	bg.size = PANEL_SIZE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(bg)

	# Title centered on the purple top ribbon banner.
	var title := Label.new()
	title.text = "SETTINGS"
	title.position = Vector2(140.0, 62.0)
	title.size = Vector2(300.0, 32.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	title.add_theme_color_override("font_outline_color", Color(0.14, 0.04, 0.22))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(title)

	var grabber_tex := _make_grabber_texture(16, false)
	var grabber_hi := _make_grabber_texture(16, true)

	# --- Audio section (upper recessed chamber: y = 140..236) ---
	var a_title := Label.new()
	a_title.text = "AUDIO"
	a_title.position = Vector2(86.0, 146.0)
	a_title.size = Vector2(140.0, 20.0)
	a_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	a_title.add_theme_font_override("font", FONT_PIXEL)
	a_title.add_theme_font_size_override("font_size", 11)
	a_title.add_theme_color_override("font_color", COLOR_GOLD)
	a_title.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.16))
	a_title.add_theme_constant_override("outline_size", 2)
	a_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(a_title)

	_mute_all_button = Button.new()
	_mute_all_button.text = "MUTE ALL"
	_mute_all_button.position = Vector2(376.0, 146.0)
	_mute_all_button.size = Vector2(118.0, 22.0)
	_mute_all_button.focus_mode = Control.FOCUS_NONE
	_mute_all_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_mute_all_button.add_theme_font_override("font", FONT_PIXEL)
	_mute_all_button.add_theme_font_size_override("font_size", 8)
	_mute_all_button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	_mute_all_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
	_apply_compact_styles(_mute_all_button, Color.WHITE)
	_mute_all_button.pivot_offset = _mute_all_button.size * 0.5
	_bind_button_anim(_mute_all_button, 1.04, 0.96)
	_mute_all_button.pressed.connect(_on_mute_all_pressed)
	_panel.add_child(_mute_all_button)

	var row_y := 170.0
	for ch in CHANNELS:
		var id: String = ch["id"]
		var lbl := Label.new()
		lbl.name = "Lbl_" + id
		lbl.text = ch["label"]
		lbl.position = Vector2(86.0, row_y)
		lbl.size = Vector2(100.0, 20.0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_PIXEL)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", COLOR_LABEL)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(lbl)

		var slider := HSlider.new()
		slider.name = "Slider_" + id
		slider.position = Vector2(190.0, row_y + 2.0)
		slider.size = Vector2(198.0, 16.0)
		slider.min_value = 0.0
		slider.max_value = 100.0
		slider.step = 1.0
		slider.focus_mode = Control.FOCUS_NONE
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slider.add_theme_stylebox_override("slider", _make_track_sb())
		slider.add_theme_stylebox_override("grabber_area", _make_fill_sb(Color(0.55, 0.33, 0.78)))
		slider.add_theme_stylebox_override("grabber_area_highlight", _make_fill_sb(Color(0.66, 0.42, 0.88)))
		slider.add_theme_icon_override("grabber", grabber_tex)
		slider.add_theme_icon_override("grabber_highlight", grabber_hi)
		slider.add_theme_icon_override("grabber_disabled", grabber_tex)
		slider.value_changed.connect(_on_slider_changed.bind(id))
		_panel.add_child(slider)
		_sliders[id] = slider

		var val := Label.new()
		val.name = "Val_" + id
		val.position = Vector2(394.0, row_y)
		val.size = Vector2(44.0, 20.0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.add_theme_font_override("font", FONT_PIXEL)
		val.add_theme_font_size_override("font_size", 10)
		val.add_theme_color_override("font_color", COLOR_VALUE)
		val.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(val)
		_value_labels[id] = val

		var mute := Button.new()
		mute.name = "Mute_" + id
		mute.text = "ON"
		mute.position = Vector2(442.0, row_y)
		mute.size = Vector2(52.0, 22.0)
		mute.focus_mode = Control.FOCUS_NONE
		mute.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mute.add_theme_font_override("font", FONT_PIXEL)
		mute.add_theme_font_size_override("font_size", 8)
		mute.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
		mute.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
		mute.add_theme_color_override("font_pressed_color", Color(1.0, 0.90, 0.60))
		_apply_compact_styles(mute, Color(0.72, 1.15, 0.78))
		mute.pivot_offset = mute.size * 0.5
		_bind_button_anim(mute, 1.04, 0.95)
		mute.pressed.connect(_on_mute_pressed.bind(id))
		_panel.add_child(mute)
		_mute_buttons[id] = mute

		row_y += 23.0

	# --- Gameplay section (lower recessed chamber: y = 250..452) ---
	var g_title := Label.new()
	g_title.text = "GAMEPLAY"
	g_title.position = Vector2(86.0, 250.0)
	g_title.size = Vector2(200.0, 18.0)
	g_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	g_title.add_theme_font_override("font", FONT_PIXEL)
	g_title.add_theme_font_size_override("font_size", 11)
	g_title.add_theme_color_override("font_color", COLOR_GOLD)
	g_title.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.16))
	g_title.add_theme_constant_override("outline_size", 2)
	g_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(g_title)

	var gy := 272.0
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
		lbl.position = Vector2(86.0, gy)
		lbl.size = Vector2(290.0, 20.0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_PIXEL)
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", COLOR_LABEL)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(lbl)

		var btn := Button.new()
		btn.name = "Toggle_" + id
		btn.position = Vector2(398.0, gy)
		btn.size = Vector2(96.0, 22.0)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", FONT_PIXEL)
		btn.add_theme_font_size_override("font_size", 10)
		btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
		btn.pivot_offset = btn.size * 0.5
		_bind_button_anim(btn, 1.04, 0.96)
		btn.pressed.connect(_on_toggle_pressed.bind(id))
		_panel.add_child(btn)
		_gameplay_toggles[id] = btn
		gy += 24.0

	# Prep timer row.
	var ps_lbl := Label.new()
	ps_lbl.text = "PREP TIMER (SEC)"
	ps_lbl.position = Vector2(86.0, gy + 4.0)
	ps_lbl.size = Vector2(146.0, 20.0)
	ps_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ps_lbl.add_theme_font_override("font", FONT_PIXEL)
	ps_lbl.add_theme_font_size_override("font_size", 10)
	ps_lbl.add_theme_color_override("font_color", COLOR_LABEL)
	ps_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(ps_lbl)

	_prep_seconds_slider = HSlider.new()
	_prep_seconds_slider.position = Vector2(236.0, gy + 6.0)
	_prep_seconds_slider.size = Vector2(200.0, 16.0)
	_prep_seconds_slider.min_value = 10.0
	_prep_seconds_slider.max_value = 90.0
	_prep_seconds_slider.step = 5.0
	_prep_seconds_slider.focus_mode = Control.FOCUS_NONE
	_prep_seconds_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_prep_seconds_slider.add_theme_stylebox_override("slider", _make_track_sb())
	_prep_seconds_slider.add_theme_stylebox_override("grabber_area", _make_fill_sb(Color(0.55, 0.33, 0.78)))
	_prep_seconds_slider.add_theme_stylebox_override("grabber_area_highlight", _make_fill_sb(Color(0.66, 0.42, 0.88)))
	_prep_seconds_slider.add_theme_icon_override("grabber", grabber_tex)
	_prep_seconds_slider.add_theme_icon_override("grabber_highlight", grabber_hi)
	_prep_seconds_slider.add_theme_icon_override("grabber_disabled", grabber_tex)
	_prep_seconds_slider.value_changed.connect(_on_prep_seconds_changed)
	_panel.add_child(_prep_seconds_slider)

	_prep_seconds_label = Label.new()
	_prep_seconds_label.position = Vector2(442.0, gy + 4.0)
	_prep_seconds_label.size = Vector2(52.0, 20.0)
	_prep_seconds_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prep_seconds_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prep_seconds_label.add_theme_font_override("font", FONT_PIXEL)
	_prep_seconds_label.add_theme_font_size_override("font_size", 10)
	_prep_seconds_label.add_theme_color_override("font_color", COLOR_VALUE)
	_prep_seconds_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_prep_seconds_label)

	# Bottom bar: Reset button + auto-save note inside the lower gold frame.
	var reset_btn := Button.new()
	reset_btn.text = "RESET DEFAULTS"
	reset_btn.position = Vector2(86.0, 424.0)
	reset_btn.size = Vector2(146.0, 24.0)
	reset_btn.focus_mode = Control.FOCUS_NONE
	reset_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	reset_btn.add_theme_font_override("font", FONT_PIXEL)
	reset_btn.add_theme_font_size_override("font_size", 9)
	reset_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	reset_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
	_apply_compact_styles(reset_btn, Color.WHITE)
	reset_btn.pivot_offset = reset_btn.size * 0.5
	_bind_button_anim(reset_btn, 1.04, 0.96)
	reset_btn.pressed.connect(_reset_gameplay_defaults)
	_panel.add_child(reset_btn)

	var note := Label.new()
	note.text = "Saves automatically."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Set the font before the size so the label is not clamped to the larger default-font width.
	note.add_theme_font_override("font", FONT_PIXEL)
	note.add_theme_font_size_override("font_size", 8)
	note.add_theme_color_override("font_color", COLOR_SUBTLE)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(note)
	note.position = Vector2(218.0, 424.0)
	note.size = Vector2(214.0, 20.0)

	# Quit game (no save) button.
	var quit_btn := Button.new()
	quit_btn.text = "QUIT GAME"
	quit_btn.position = Vector2(86.0, 454.0)
	quit_btn.size = Vector2(398.0, 28.0)
	quit_btn.focus_mode = Control.FOCUS_NONE
	quit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	quit_btn.add_theme_font_override("font", FONT_PIXEL)
	quit_btn.add_theme_font_size_override("font_size", 10)
	quit_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
	quit_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
	quit_btn.add_theme_stylebox_override("normal", _make_menu_btn_sb(TEX_MENU_BTN_NORMAL))
	quit_btn.add_theme_stylebox_override("hover", _make_menu_btn_sb(TEX_MENU_BTN_HOVER))
	quit_btn.add_theme_stylebox_override("pressed", _make_menu_btn_sb(TEX_MENU_BTN_PRESSED))
	quit_btn.add_theme_stylebox_override("disabled", _make_menu_btn_sb(TEX_MENU_BTN_PRESSED))
	quit_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	quit_btn.pivot_offset = quit_btn.size * 0.5
	_bind_button_anim(quit_btn, 1.04, 0.96)
	quit_btn.pressed.connect(_on_quit_game_pressed)
	_panel.add_child(quit_btn)

	var quit_note := Label.new()
	quit_note.text = "Returns to main menu. Game progress is not saved."
	quit_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quit_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quit_note.add_theme_font_override("font", FONT_PIXEL)
	quit_note.add_theme_font_size_override("font_size", 7)
	quit_note.add_theme_color_override("font_color", COLOR_SUBTLE)
	quit_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quit_note.position = Vector2(86.0, 486.0)
	quit_note.size = Vector2(398.0, 16.0)
	_panel.add_child(quit_note)

	# Close medal seated in the top-right octagonal gold socket.
	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE
	close_btn.expand_icon = true
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.position = Vector2(527.0, 81.0)
	close_btn.size = Vector2(42.0, 42.0)
	close_btn.pivot_offset = Vector2(21.0, 21.0)
	close_btn.tooltip_text = "Close settings (Esc)"
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_bind_button_anim(close_btn, 1.10, 0.94)
	close_btn.pressed.connect(close)
	_panel.add_child(close_btn)

	_load_gameplay_settings()
	_refresh_gameplay_controls()
	AudioManager.settings_changed.connect(_refresh_controls)
	_refresh_controls()

func _load_panel_bg_texture() -> Texture2D:
	if ResourceLoader.exists(PATH_PANEL_BG):
		var tex := load(PATH_PANEL_BG) as Texture2D
		if tex != null:
			return tex
	var abs_path := ProjectSettings.globalize_path(PATH_PANEL_BG)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null

func _make_track_sb() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.035, 0.10, 0.95)
	sb.border_color = Color(0.55, 0.42, 0.22, 0.9)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	return sb

func _make_fill_sb(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(0.95, 0.80, 0.42, 0.9)
	sb.border_width_right = 1
	sb.set_corner_radius_all(5)
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	return sb

# Small round gold knob for the volume sliders.
func _make_grabber_texture(size: int, highlight: bool) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := (size - 1) * 0.5
	for y in range(size):
		for x in range(size):
			var d := Vector2(x - c, y - c).length()
			if d > c + 0.4:
				continue
			var col := Color(0.26, 0.15, 0.05)
			if d <= c - 2.4:
				var t := clampf(d / (c - 2.4), 0.0, 1.0)
				col = Color(1.0, 0.92, 0.58).lerp(Color(0.82, 0.55, 0.15), t)
				if highlight:
					col = col.lightened(0.14)
			elif d <= c - 1.0:
				col = Color(0.48, 0.30, 0.10)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _make_menu_btn_sb(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 32
	sb.texture_margin_right = 32
	sb.texture_margin_top = 10
	sb.texture_margin_bottom = 10
	sb.modulate_color = tint
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _make_compact_btn_sb(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 14
	sb.texture_margin_right = 14
	sb.texture_margin_top = 9
	sb.texture_margin_bottom = 9
	sb.modulate_color = tint
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 1.0
	sb.content_margin_bottom = 2.0
	return sb

func _apply_compact_styles(btn: Button, tint: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", _make_compact_btn_sb(TEX_SET_BTN_NORMAL, tint))
	btn.add_theme_stylebox_override("hover", _make_compact_btn_sb(TEX_SET_BTN_HOVER, tint))
	btn.add_theme_stylebox_override("pressed", _make_compact_btn_sb(TEX_SET_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("disabled", _make_compact_btn_sb(TEX_SET_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _bind_button_anim(btn: Button, hover_scale: float = 1.04, press_scale: float = 0.96) -> void:
	btn.set_meta("_hovered", false)
	btn.mouse_entered.connect(func():
		btn.set_meta("_hovered", true)
		AudioManager.play("ui_hover", 0.05, -13.0)
		_animate_button(btn, hover_scale, Color(1.07, 1.04, 1.0), 0.13)
	)
	btn.mouse_exited.connect(func():
		btn.set_meta("_hovered", false)
		_animate_button(btn, 1.0, Color.WHITE, 0.15)
	)
	btn.button_down.connect(func():
		_animate_button(btn, press_scale, Color(0.92, 0.89, 0.86), 0.06)
	)
	btn.button_up.connect(func():
		var hovered: bool = bool(btn.get_meta("_hovered", false))
		_animate_button(
			btn,
			hover_scale if hovered else 1.0,
			Color(1.07, 1.04, 1.0) if hovered else Color.WHITE,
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
		var val: Label = _value_labels.get(id)
		if val != null:
			val.text = "MUTE" if muted else "%d%%" % roundi(vol * 100.0)
			val.add_theme_font_size_override("font_size", 8 if muted else 10)
			val.add_theme_color_override("font_color", COLOR_MUTED if muted else COLOR_VALUE)
		var mb: Button = _mute_buttons.get(id)
		if mb != null:
			mb.text = "MUTED" if muted else "ON"
			_apply_compact_styles(mb, Color(1.20, 0.62, 0.58) if muted else Color(0.72, 1.15, 0.78))
	if _mute_all_button != null:
		var all_muted := AudioManager.is_all_muted()
		_mute_all_button.text = "UNMUTE ALL" if all_muted else "MUTE ALL"
		_apply_compact_styles(_mute_all_button, Color(1.20, 0.62, 0.58) if all_muted else Color.WHITE)

func _load_gameplay_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://game_settings.cfg") == OK:
		auto_start_enabled = bool(cfg.get_value("gameplay", "auto_start", true))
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
		_apply_compact_styles(btn, Color(0.72, 1.15, 0.78) if val else Color(1.20, 0.62, 0.58))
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
	auto_start_enabled = true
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
	quit_game_requested.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func open() -> void:
	if visible:
		return
	visible = true
	_refresh_controls()
	_panel.scale = Vector2(0.92, 0.92)
	_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.16)
	_tween.tween_property(_dim, "color", DIM_COLOR, 0.2)
	AudioManager.play("ui_click", 0.04, -4.0)

func close() -> void:
	if not visible:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_panel, "scale", Vector2(0.94, 0.94), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.15)
	_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.15)
	_tween.chain().tween_callback(func():
		visible = false
		_panel.scale = Vector2.ONE
		_panel.modulate = Color.WHITE
		AudioManager.play("ui_click", 0.04, -6.0)
		settings_closed.emit()
	)
