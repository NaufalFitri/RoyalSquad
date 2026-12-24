# res://scripts/ui/MainMenu.gd
extends Control

const TEX_BG := preload("res://assets/sprites/ui/main_menu_medieval_bg.png")
const TEX_LOGO: Texture2D = preload("res://assets/sprites/HUD/royalsquadlogo_clean.png")
const TEX_PANEL_BG := preload("res://assets/sprites/ui/settings_panel_bg.png")
const TEX_CLOSE := preload("res://assets/sprites/ui/medieval_close_btn.png")
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const FONT_PIXEL := preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const SettingsPanelScript := preload("res://scripts/ui/SettingsPanel.gd")

const COLOR_GOLD := Color(1.0, 0.87, 0.46)
const COLOR_TEXT := Color(1.0, 0.94, 0.80)
const PANEL_SIZE := Vector2(580.0, 512.0)
const DIFFICULTIES := [
	{"id": "easy", "label": "EASY"},
	{"id": "normal", "label": "NORMAL"},
	{"id": "hard", "label": "HARD"},
]

var _mode_overlay: Control
var _guide_overlay: Control
var _settings_panel: Control
var _menu_root: Control
var _diff_buttons := {}
var _logo_rect: TextureRect
var _logo_tween: Tween

func _ready() -> void:
	var all_args := " ".join(OS.get_cmdline_args()) + " " + " ".join(OS.get_cmdline_user_args())
	if "--suit=" in all_args:
		get_tree().change_scene_to_file.call_deferred("res://scenes/arena/main_arena.tscn")
		return

	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	AudioManager.set_music_mode("prep")
	AudioManager.set_ambient_mode("menu")
	_build_background()
	_build_ambient_motes()
	_build_menu()
	_build_mode_overlay()
	_build_guide_overlay()
	_settings_panel = SettingsPanelScript.new()
	add_child(_settings_panel)
	_settings_panel.settings_closed.connect(func(): _set_menu_visible(true))
	_settings_panel.quit_game_requested.connect(func(): get_tree().quit())
	_play_entrance_anim()

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = TEX_BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(960.0, 540.0)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Subtle radial edge vignette so the glowing card, tower, and characters pop.
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.02, 0.05, 0.0))
	grad.set_color(1, Color(0.01, 0.01, 0.04, 0.28))
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.48)
	grad_tex.fill_to = Vector2(1.0, 1.0)
	grad_tex.width = 64
	grad_tex.height = 36
	var shade := TextureRect.new()
	shade.texture = grad_tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.position = Vector2.ZERO
	shade.size = Vector2(960.0, 540.0)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

func _build_ambient_motes() -> void:
	var card_sparks := CPUParticles2D.new()
	card_sparks.position = Vector2(372.0, 226.0)
	card_sparks.amount = 14
	card_sparks.lifetime = 2.4
	card_sparks.preprocess = 1.2
	card_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	card_sparks.emission_sphere_radius = 22.0
	card_sparks.direction = Vector2(0.15, -1.0)
	card_sparks.spread = 40.0
	card_sparks.gravity = Vector2(0.0, -4.0)
	card_sparks.initial_velocity_min = 8.0
	card_sparks.initial_velocity_max = 18.0
	card_sparks.scale_amount_min = 1.6
	card_sparks.scale_amount_max = 3.2
	card_sparks.color = Color(1.0, 0.86, 0.42, 0.72)
	add_child(card_sparks)

	var sky_motes := CPUParticles2D.new()
	sky_motes.position = Vector2(620.0, 320.0)
	sky_motes.amount = 18
	sky_motes.lifetime = 5.0
	sky_motes.preprocess = 2.0
	sky_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sky_motes.emission_rect_extents = Vector2(280.0, 190.0)
	sky_motes.direction = Vector2(-0.2, -1.0)
	sky_motes.spread = 35.0
	sky_motes.gravity = Vector2(0.0, -1.5)
	sky_motes.initial_velocity_min = 4.0
	sky_motes.initial_velocity_max = 10.0
	sky_motes.scale_amount_min = 1.2
	sky_motes.scale_amount_max = 2.4
	sky_motes.color = Color(0.85, 0.92, 1.0, 0.35)
	add_child(sky_motes)

func _make_medieval_sb(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 32
	sb.texture_margin_right = 32
	sb.texture_margin_top = 11
	sb.texture_margin_bottom = 11
	sb.modulate_color = tint
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _apply_medieval_styles(btn: Button, tint: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", _make_medieval_sb(TEX_BTN_NORMAL, tint))
	btn.add_theme_stylebox_override("hover", _make_medieval_sb(TEX_BTN_HOVER, tint))
	btn.add_theme_stylebox_override("pressed", _make_medieval_sb(TEX_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("disabled", _make_medieval_sb(TEX_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _make_button(text: String, pos: Vector2, btn_size: Vector2, font_size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = btn_size
	btn.pivot_offset = btn_size * 0.5
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", FONT_PIXEL)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", COLOR_TEXT)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.92))
	btn.add_theme_color_override("font_pressed_color", Color(0.95, 0.85, 0.62))
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.02))
	btn.add_theme_constant_override("outline_size", 3)
	_apply_medieval_styles(btn)
	_bind_button_anim(btn, 1.035, 0.97)
	return btn

func _bind_button_anim(btn: Button, hover_scale: float = 1.035, press_scale: float = 0.97) -> void:
	btn.set_meta("_hovered", false)
	btn.mouse_entered.connect(func():
		btn.set_meta("_hovered", true)
		AudioManager.play("ui_hover", 0.05, -13.0)
		_animate_button(btn, hover_scale, Color(1.07, 1.04, 1.0), 0.14)
	)
	btn.mouse_exited.connect(func():
		btn.set_meta("_hovered", false)
		_animate_button(btn, 1.0, Color.WHITE, 0.16)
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
			0.12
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

func _set_menu_visible(v: bool) -> void:
	if _menu_root != null:
		_menu_root.visible = v
		if v:
			for child in _menu_root.get_children():
				if child is Button:
					child.scale = Vector2.ONE
					child.modulate = Color.WHITE
					child.set_meta("_hovered", false)

func _build_menu() -> void:
	_menu_root = Control.new()
	_menu_root.position = Vector2.ZERO
	_menu_root.size = Vector2(960.0, 540.0)
	_menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_menu_root)

	# Positioned in the upper-center valley sky so the tower commander (left) and units (right) stay unobstructed.
	_logo_rect = TextureRect.new()
	_logo_rect.texture = TEX_LOGO
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.position = Vector2(385.0, 14.0)
	_logo_rect.size = Vector2(300.0, 169.0)
	_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(_logo_rect)

	var subtitle := Label.new()
	subtitle.text = "A MEDIEVAL CARD DEFENSE"
	subtitle.position = Vector2(385.0, 186.0)
	subtitle.size = Vector2(300.0, 22.0)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", FONT_PIXEL)
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.96, 0.88, 0.68))
	subtitle.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.09))
	subtitle.add_theme_constant_override("outline_size", 4)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(subtitle)

	var menu_frame := Panel.new()
	menu_frame.position = Vector2(420.0, 218.0)
	menu_frame.size = Vector2(230.0, 256.0)
	menu_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_sb := StyleBoxFlat.new()
	frame_sb.bg_color = Color(0.05, 0.04, 0.10, 0.56)
	frame_sb.border_color = Color(0.78, 0.62, 0.30, 0.72)
	frame_sb.set_border_width_all(2)
	frame_sb.set_corner_radius_all(10)
	frame_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	frame_sb.shadow_size = 8
	frame_sb.shadow_offset = Vector2(0.0, 4.0)
	menu_frame.add_theme_stylebox_override("panel", frame_sb)
	_menu_root.add_child(menu_frame)

	var btn_size := Vector2(200.0, 48.0)
	var bx := menu_frame.position.x + (menu_frame.size.x - btn_size.x) * 0.5
	var start_btn := _make_button("START", Vector2(bx, 234.0), btn_size, 19)
	start_btn.pressed.connect(_on_start_pressed)
	_menu_root.add_child(start_btn)

	var settings_btn := _make_button("SETTINGS", Vector2(bx, 292.0), btn_size, 19)
	settings_btn.pressed.connect(_on_settings_pressed)
	_menu_root.add_child(settings_btn)

	var guide_btn := _make_button("GUIDE", Vector2(bx, 350.0), btn_size, 19)
	guide_btn.pressed.connect(_on_guide_pressed)
	_menu_root.add_child(guide_btn)

	var exit_btn := _make_button("EXIT", Vector2(bx, 408.0), btn_size, 19)
	exit_btn.pressed.connect(_on_exit_pressed)
	_menu_root.add_child(exit_btn)

func _play_entrance_anim() -> void:
	if _menu_root == null:
		return
	_menu_root.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_menu_root, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _logo_rect != null:
		var base_y := _logo_rect.position.y
		if _logo_tween != null and _logo_tween.is_valid():
			_logo_tween.kill()
		_logo_tween = create_tween().set_loops()
		_logo_tween.tween_property(_logo_rect, "position:y", base_y - 3.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_logo_tween.tween_property(_logo_rect, "position:y", base_y + 2.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _make_overlay(title_text: String) -> Control:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	overlay.z_index = 110
	add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.005, 0.02, 0.7)
	dim.position = Vector2.ZERO
	dim.size = Vector2(960.0, 540.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)

	var panel := Control.new()
	panel.size = PANEL_SIZE
	panel.position = Vector2((960.0 - PANEL_SIZE.x) * 0.5, (540.0 - PANEL_SIZE.y) * 0.5)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(panel)

	var bg := TextureRect.new()
	bg.texture = TEX_PANEL_BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.position = Vector2.ZERO
	bg.size = PANEL_SIZE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(bg)

	var title := Label.new()
	title.text = title_text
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
	panel.add_child(title)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE
	close_btn.expand_icon = true
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.position = Vector2(527.0, 81.0)
	close_btn.size = Vector2(42.0, 42.0)
	close_btn.pivot_offset = Vector2(21.0, 21.0)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_bind_button_anim(close_btn, 1.10, 0.94)
	close_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		_close_overlay(overlay)
	)
	panel.add_child(close_btn)
	return overlay

func _open_overlay(overlay: Control) -> void:
	if overlay == null or overlay.visible:
		return
	overlay.visible = true
	var dim := overlay.get_child(0) as ColorRect
	var panel := _panel_of(overlay)
	if dim != null:
		dim.color = Color(0.01, 0.005, 0.02, 0.0)
	if panel != null:
		panel.pivot_offset = PANEL_SIZE * 0.5
		panel.scale = Vector2(0.93, 0.93)
		panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	if dim != null:
		tw.tween_property(dim, "color", Color(0.01, 0.005, 0.02, 0.7), 0.18)
	if panel != null:
		tw.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(panel, "modulate:a", 1.0, 0.16)

func _close_overlay(overlay: Control) -> void:
	if overlay == null or not overlay.visible:
		return
	overlay.visible = false
	_set_menu_visible(true)

func _panel_of(overlay: Control) -> Control:
	return overlay.get_child(1) as Control

func _add_panel_label(panel: Control, text: String, pos: Vector2, lbl_size: Vector2, font_size: int, color: Color = COLOR_TEXT) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.size = lbl_size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(lbl)
	return lbl

func _add_separator(panel: Control, y: float) -> void:
	var line := ColorRect.new()
	line.color = Color(0.62, 0.46, 0.24, 0.55)
	line.position = Vector2(72.0, y)
	line.size = Vector2(436.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)

	var gem := ColorRect.new()
	gem.color = Color(0.86, 0.70, 0.30, 0.95)
	gem.size = Vector2(8.0, 8.0)
	gem.position = Vector2((PANEL_SIZE.x - 8.0) * 0.5, y - 3.5)
	gem.rotation = 0.785398
	gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(gem)

func _build_mode_overlay() -> void:
	_mode_overlay = _make_overlay("CHOOSE MODE")
	var panel := _panel_of(_mode_overlay)

	_add_panel_label(panel, "NORMAL MODE  -  10 WAVES", Vector2(60.0, 138.0), Vector2(460.0, 22.0), 12, COLOR_GOLD)

	var diff_x := 118.0
	for d in DIFFICULTIES:
		var id: String = d["id"]
		var label: String = d["label"]
		var btn := _make_button(label, Vector2(diff_x, 164.0), Vector2(108.0, 32.0), 11)
		btn.pressed.connect(_on_difficulty_pressed.bind(id))
		panel.add_child(btn)
		_diff_buttons[id] = btn
		diff_x += 118.0

	var play_normal := _make_button("PLAY NORMAL", Vector2(190.0, 202.0), Vector2(200.0, 40.0), 14)
	play_normal.pressed.connect(_start_mode.bind(GameConfig.MODE_NORMAL))
	panel.add_child(play_normal)

	_add_separator(panel, 250.0)

	_add_panel_label(panel, "INFINITY MODE  -  ENDLESS WAVES", Vector2(60.0, 256.0), Vector2(460.0, 22.0), 12, COLOR_GOLD)
	var play_inf := _make_button("PLAY INFINITY", Vector2(190.0, 284.0), Vector2(200.0, 40.0), 14)
	play_inf.pressed.connect(_start_mode.bind(GameConfig.MODE_INFINITY))
	panel.add_child(play_inf)

	_add_separator(panel, 334.0)

	_add_panel_label(panel, "PROTECT THE TOWER  -  KEEP IT ALIVE", Vector2(60.0, 340.0), Vector2(460.0, 22.0), 12, COLOR_GOLD)
	var play_tower := _make_button("PLAY TOWER", Vector2(190.0, 368.0), Vector2(200.0, 40.0), 14)
	play_tower.pressed.connect(_start_mode.bind(GameConfig.MODE_TOWER))
	panel.add_child(play_tower)

	var back := _make_button("BACK", Vector2(215.0, 428.0), Vector2(150.0, 36.0), 13)
	back.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		_close_overlay(_mode_overlay)
	)
	panel.add_child(back)

	_refresh_difficulty_buttons()

func _build_guide_overlay() -> void:
	_guide_overlay = _make_overlay("GUIDE")
	var panel := _panel_of(_guide_overlay)

	var body := Label.new()
	body.position = Vector2(72.0, 130.0)
	body.size = Vector2(436.0, 294.0)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	body.add_theme_font_override("font", FONT_PIXEL)
	body.add_theme_font_size_override("font_size", 10)
	body.add_theme_color_override("font_color", COLOR_TEXT)
	body.add_theme_constant_override("line_spacing", 5)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.text = (
		"GOAL\n"
		+ "Defend the royal line. Survive every wave to win.\n"
		+ "\nHOW TO PLAY\n"
		+ "1. Draw cards and drag them onto the five board slots.\n"
		+ "2. Click a glowing unit to fuse it when a poker hand is ready.\n"
		+ "3. Press the wave banner to start combat. Units fight on their own.\n"
		+ "4. Earn gold each wave. Spend it on cards, shop rerolls and relics.\n"
		+ "\nMODES\n"
		+ "NORMAL: 10 waves. Pick EASY, NORMAL or HARD.\n"
		+ "INFINITY: Endless waves. Survive as long as you can.\n"
		+ "TOWER: Keep the Royal Tower alive for 10 waves.\n"
		+ "\nCAMERA\n"
		+ "WASD or arrow keys pan. Mouse wheel zooms. ESC closes panels."
	)
	panel.add_child(body)

	var back := _make_button("BACK", Vector2(215.0, 428.0), Vector2(150.0, 36.0), 13)
	back.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		_close_overlay(_guide_overlay)
	)
	panel.add_child(back)

func _refresh_difficulty_buttons() -> void:
	for id in _diff_buttons.keys():
		var btn: Button = _diff_buttons[id]
		var selected: bool = id == GameConfig.difficulty
		btn.add_theme_stylebox_override("normal", _make_medieval_sb(TEX_BTN_HOVER if selected else TEX_BTN_NORMAL, Color(0.80, 1.0, 0.82) if selected else Color.WHITE))
		btn.add_theme_stylebox_override("hover", _make_medieval_sb(TEX_BTN_HOVER, Color(0.90, 1.0, 0.90) if selected else Color.WHITE))
		btn.add_theme_stylebox_override("pressed", _make_medieval_sb(TEX_BTN_PRESSED, Color.WHITE))

func _on_difficulty_pressed(id: String) -> void:
	GameConfig.difficulty = id
	AudioManager.play("ui_toggle", 0.04, -5.0)
	_refresh_difficulty_buttons()

func _on_start_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	_refresh_difficulty_buttons()
	_set_menu_visible(false)
	_open_overlay(_mode_overlay)

func _on_settings_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	if _settings_panel != null:
		_set_menu_visible(false)
		_settings_panel.open()

func _on_guide_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	_set_menu_visible(false)
	_open_overlay(_guide_overlay)

func _on_exit_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	get_tree().quit()

func _start_mode(mode: String) -> void:
	GameConfig.mode = mode
	AudioManager.play("draw_weapon", 0.04, -4.0)
	get_tree().change_scene_to_file("res://scenes/arena/main_arena.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _mode_overlay != null and _mode_overlay.visible:
			_close_overlay(_mode_overlay)
		elif _guide_overlay != null and _guide_overlay.visible:
			_close_overlay(_guide_overlay)
