# res://scripts/ui/MainMenu.gd
extends Control

const TEX_BG := preload("res://assets/sprites/ui/main_,menu2.png")
const SHADER_BG := preload("res://shaders/main_menu_bg.gdshader")
const TEX_TOWER_BG := preload("res://assets/sprites/ui/tower_interior_bg.png")
const SHADER_TOWER_BG := preload("res://shaders/tower_interior_bg.gdshader")
const TEX_LOGO: Texture2D = preload("res://assets/sprites/HUD/royalsquadlogo_clean.png")
const TEX_CLOSE := preload("res://assets/sprites/ui/codex_sheet/close_x.png")
const TEX_BOOKMARK_TAB := preload("res://assets/sprites/ui/codex_sheet/bookmark_tab.png")
const TEX_DIVIDER := preload("res://assets/sprites/ui/codex_sheet/divider.png")
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const TEX_SET_BTN_NORMAL := preload("res://assets/sprites/ui/settings_btn_normal.png")
const TEX_SET_BTN_HOVER := preload("res://assets/sprites/ui/settings_btn_hover.png")
const TEX_SET_BTN_PRESSED := preload("res://assets/sprites/ui/settings_btn_pressed.png")
const TEX_CARD_WYVERN := preload("res://assets/sprites/cards/RoyalSquad_pixel/wyvern_ace.png")
const TEX_CARD_PHOENIX := preload("res://assets/sprites/cards/RoyalSquad_pixel/phoenix_ace.png")
const TEX_CARD_GOLEM := preload("res://assets/sprites/cards/RoyalSquad_pixel/golem_ace.png")
const TEX_CARD_ARCHER := preload("res://assets/sprites/cards/RoyalSquad_pixel/archer_ace.png")
const TEX_MODE_NORMAL_BG := preload("res://assets/sprites/ui/menu/mode_normal_bg.jpg")
const TEX_MODE_INFINITY_BG := preload("res://assets/sprites/ui/menu/mode_infinity_bg.jpg")
const TEX_MODE_TOWER_BG := preload("res://assets/sprites/ui/menu/mode_tower_bg.jpg")
const TEX_SETTINGS_BOARD := preload("res://assets/sprites/ui/menu/settings_board_bg.jpg")
const TEX_BACK_DOWN := preload("res://assets/sprites/ui/menu/back_down_btn.png")
const FONT_PIXEL := preload("res://assets/fonts/medieval-pixel.ttf")
const SettingsPanelScript := preload("res://scripts/ui/SettingsPanel.gd")

const COLOR_GOLD := Color(1.0, 0.87, 0.46)
const COLOR_TEXT := Color(1.0, 0.94, 0.80)
const COLOR_BOOK_HEAD := Color(0.32, 0.13, 0.42)
const COLOR_BOOK_INK := Color(0.22, 0.13, 0.07)
const COLOR_BOOK_SUB := Color(0.46, 0.34, 0.24)

const DIFFICULTIES := [
	{"id": "easy", "label": "EASY"},
	{"id": "normal", "label": "NORMAL"},
	{"id": "hard", "label": "HARD"},
]

const ARCH_PIVOT := Vector2(158.0, 195.0)
const ARCH_TARGET_OFFSET := Vector2(322.0, 75.0)
const ARCH_MAX_SCALE := 3.85
const INTERIOR_START_SCALE := 1.42

const ACHIEVEMENT_PIVOT := Vector2(393.0, 218.0)
const ACHIEVEMENT_TARGET_OFFSET := Vector2(87.0, 52.0)
const ACHIEVEMENT_MAX_SCALE := 2.58

const BOOK_FRAME_PATH_FMT := "res://assets/sprites/HUD/book/open/frames/open_%02d.png"
const BOOK_FRAME_COUNT := 16
const BOOK_POS := Vector2(150.0, 56.0)
const BOOK_SIZE := Vector2(660.0, 452.0)

enum TowerView {
	EXTERIOR,
	HUB,
	BOOK,
	CARDS,
	ACHIEVEMENT_BOARD,
	SHOP,
}

var _view: TowerView = TowerView.EXTERIOR
var _is_transitioning: bool = false

var _settings_panel: Control
var _exterior_stage: Control
var _interior_stage: Control
var _exterior_bg: TextureRect
var _interior_bg: TextureRect
var _transition_veil: TextureRect
var _title_root: Control
var _tower_hub_root: Control
var _book_overlay: Control
var _cards_overlay: Control
var _achievements_root: Control
var _shop_overlay: Control
var _shop_panel: Control
var _down_back_btn: Button
var _shop_btn: Button
var _settings_btn: Button

var _start_prompt_lbl: Label
var _start_prompt_plate: Panel
var _logo_rect: TextureRect
var _logo_tween: Tween
var _prompt_tween: Tween
var _transition_tween: Tween
var _hover_tweens := {}
var _prop_labels: Array[Dictionary] = []

# Book state
var _book_frame_textures: Array[Texture2D] = []
var _book_sprite: TextureRect
var _book_content_root: Control
var _book_tab_buttons: Array[Button] = []
var _book_pages: Array[Control] = []
var _book_page_label: Label
var _book_prev_btn: Button
var _book_next_btn: Button
var _book_page_idx: int = 0
var _book_anim_tween: Tween
var _book_page_tween: Tween

# Mode cards state
var _mode_cards: Array[Control] = []
var _diff_buttons := {}

func _ready() -> void:
	var all_args := " ".join(OS.get_cmdline_args()) + " " + " ".join(OS.get_cmdline_user_args())
	if "--suit=" in all_args:
		get_tree().change_scene_to_file.call_deferred("res://scenes/arena/main_arena.tscn")
		return

	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	AudioManager.set_music_mode("prep")
	AudioManager.set_ambient_mode("menu")
	_settings_panel = SettingsPanelScript.new()
	_settings_panel.visible = false
	_settings_panel.quit_game_requested.connect(_on_exit_pressed)
	_settings_panel.settings_closed.connect(_on_settings_closed)
	add_child(_settings_panel)

	_build_background()
	_build_ambient_motes()
	_build_title_menu()
	_build_tower_hub()
	_build_book_overlay()
	_build_cards_overlay()
	_build_achievements_overlay()
	_build_shop_overlay()
	_build_down_back_button()
	_play_entrance_anim()

func _make_vignette_rect(edge_alpha: float = 0.30, center_offset: float = 0.0) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.015, 0.03, 0.0))
	if center_offset > 0.0:
		grad.add_point(center_offset, Color(0.02, 0.015, 0.03, 0.0))
	grad.set_color(grad.get_point_count() - 1, Color(0.01, 0.01, 0.03, edge_alpha))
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
	return shade

func _make_bg_layer(tex: Texture2D, bg_shader: Shader) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(960.0, 540.0)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_mat := ShaderMaterial.new()
	bg_mat.shader = bg_shader
	bg.material = bg_mat
	return bg

func _build_background() -> void:
	_exterior_stage = Control.new()
	_exterior_stage.position = Vector2.ZERO
	_exterior_stage.size = Vector2(960.0, 540.0)
	_exterior_stage.pivot_offset = ARCH_PIVOT
	_exterior_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_exterior_stage)
	_exterior_bg = _make_bg_layer(TEX_BG, SHADER_BG)
	_exterior_stage.add_child(_exterior_bg)
	_exterior_stage.add_child(_make_vignette_rect())

	_interior_stage = Control.new()
	_interior_stage.position = Vector2.ZERO
	_interior_stage.size = Vector2(960.0, 540.0)
	_interior_stage.pivot_offset = Vector2(480.0, 270.0)
	_interior_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interior_stage.visible = false
	_interior_stage.modulate.a = 0.0
	add_child(_interior_stage)
	_interior_bg = _make_bg_layer(TEX_TOWER_BG, SHADER_TOWER_BG)
	_interior_stage.add_child(_interior_bg)
	_interior_stage.add_child(_make_vignette_rect())

	_transition_veil = _make_vignette_rect(0.86, 0.28)
	_transition_veil.modulate.a = 0.0
	_transition_veil.z_index = 40
	add_child(_transition_veil)

func _make_glow_dot_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.add_point(0.45, Color(1.0, 1.0, 1.0, 0.45))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 16
	tex.height = 16
	return tex

func _make_particle_fade(peak_color: Color) -> Gradient:
	var fade := Gradient.new()
	fade.set_color(0, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	fade.add_point(0.22, peak_color)
	fade.add_point(0.68, peak_color)
	fade.set_color(fade.get_point_count() - 1, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	return fade

func _spawn_mote_emitter(parent: Node, dot_tex: Texture2D, pos: Vector2, amount: int, lifetime: float, shape: CPUParticles2D.EmissionShape, extent: Variant, dir: Vector2, spread: float, gravity_vec: Vector2, vel_min: float, vel_max: float, scale_min: float, scale_max: float, peak_color: Color) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot_tex
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = lifetime
	p.emission_shape = shape
	if shape == CPUParticles2D.EMISSION_SHAPE_SPHERE and extent is float:
		p.emission_sphere_radius = extent
	elif shape == CPUParticles2D.EMISSION_SHAPE_RECTANGLE and extent is Vector2:
		p.emission_rect_extents = extent
	p.direction = dir
	p.spread = spread
	p.gravity = gravity_vec
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.scale_amount_min = scale_min
	p.scale_amount_max = scale_max
	p.color_ramp = _make_particle_fade(peak_color)
	parent.add_child(p)

func _build_ambient_motes() -> void:
	var dot_tex := _make_glow_dot_texture()
	_spawn_mote_emitter(_exterior_stage, dot_tex, Vector2(106.0, 182.0), 10, 2.0, CPUParticles2D.EMISSION_SHAPE_SPHERE, 8.0, Vector2(0.05, -1.0), 28.0, Vector2(0.0, -8.0), 10.0, 22.0, 0.16, 0.34, Color(1.0, 0.68, 0.24, 0.85))
	_spawn_mote_emitter(_exterior_stage, dot_tex, Vector2(372.0, 232.0), 16, 2.6, CPUParticles2D.EMISSION_SHAPE_SPHERE, 24.0, Vector2(0.15, -1.0), 42.0, Vector2(0.0, -4.0), 7.0, 16.0, 0.18, 0.38, Color(1.0, 0.86, 0.42, 0.80))
	_spawn_mote_emitter(_exterior_stage, dot_tex, Vector2(854.0, 134.0), 14, 2.4, CPUParticles2D.EMISSION_SHAPE_SPHERE, 22.0, Vector2(-0.85, -0.35), 32.0, Vector2(-4.0, -3.0), 10.0, 22.0, 0.16, 0.34, Color(1.0, 0.58, 0.18, 0.82))
	_spawn_mote_emitter(_exterior_stage, dot_tex, Vector2(894.0, 428.0), 8, 2.0, CPUParticles2D.EMISSION_SHAPE_SPHERE, 12.0, Vector2(0.0, -1.0), 60.0, Vector2(0.0, -2.0), 4.0, 10.0, 0.14, 0.28, Color(0.32, 0.94, 1.0, 0.75))
	_spawn_mote_emitter(_exterior_stage, dot_tex, Vector2(600.0, 280.0), 22, 5.5, CPUParticles2D.EMISSION_SHAPE_RECTANGLE, Vector2(300.0, 200.0), Vector2(-0.25, -0.8), 30.0, Vector2(0.0, -1.2), 4.0, 9.0, 0.14, 0.30, Color(0.84, 0.92, 1.0, 0.38))

	_spawn_mote_emitter(_interior_stage, dot_tex, Vector2(118.0, 174.0), 10, 2.1, CPUParticles2D.EMISSION_SHAPE_SPHERE, 8.0, Vector2(0.0, -1.0), 28.0, Vector2(0.0, -7.0), 9.0, 20.0, 0.16, 0.34, Color(1.0, 0.68, 0.24, 0.85))
	_spawn_mote_emitter(_interior_stage, dot_tex, Vector2(879.0, 171.0), 10, 2.1, CPUParticles2D.EMISSION_SHAPE_SPHERE, 8.0, Vector2(0.0, -1.0), 28.0, Vector2(0.0, -7.0), 9.0, 20.0, 0.16, 0.34, Color(1.0, 0.68, 0.24, 0.85))
	_spawn_mote_emitter(_interior_stage, dot_tex, Vector2(311.0, 416.0), 12, 2.6, CPUParticles2D.EMISSION_SHAPE_SPHERE, 18.0, Vector2(0.05, -1.0), 40.0, Vector2(0.0, -3.5), 5.0, 12.0, 0.14, 0.30, Color(1.0, 0.86, 0.42, 0.78))
	_spawn_mote_emitter(_interior_stage, dot_tex, Vector2(610.0, 310.0), 18, 5.2, CPUParticles2D.EMISSION_SHAPE_RECTANGLE, Vector2(180.0, 150.0), Vector2(-0.3, -0.7), 32.0, Vector2(0.0, -1.0), 3.0, 8.0, 0.14, 0.28, Color(0.78, 0.88, 1.0, 0.34))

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

func _make_compact_sb(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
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

func _apply_medieval_styles(btn: Button, tint: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", _make_medieval_sb(TEX_BTN_NORMAL, tint))
	btn.add_theme_stylebox_override("hover", _make_medieval_sb(TEX_BTN_HOVER, tint))
	btn.add_theme_stylebox_override("pressed", _make_medieval_sb(TEX_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("disabled", _make_medieval_sb(TEX_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _apply_compact_styles(btn: Button, tint: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", _make_compact_sb(TEX_SET_BTN_NORMAL, tint))
	btn.add_theme_stylebox_override("hover", _make_compact_sb(TEX_SET_BTN_HOVER, tint))
	btn.add_theme_stylebox_override("pressed", _make_compact_sb(TEX_SET_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("disabled", _make_compact_sb(TEX_SET_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _make_close_medallion(parent: Control, pos: Vector2, tooltip: String, on_press: Callable) -> Button:
	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE
	close_btn.expand_icon = true
	close_btn.add_theme_constant_override("icon_max_width", 22)
	close_btn.position = pos
	close_btn.size = Vector2(42.0, 42.0)
	close_btn.pivot_offset = Vector2(21.0, 21.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = tooltip
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var cb_norm := StyleBoxFlat.new()
	cb_norm.bg_color = Color(0.10, 0.06, 0.13, 0.94)
	cb_norm.border_color = Color(0.84, 0.66, 0.30, 0.92)
	cb_norm.set_border_width_all(2)
	cb_norm.set_corner_radius_all(21)
	cb_norm.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	cb_norm.shadow_size = 5
	cb_norm.shadow_offset = Vector2(0.0, 2.0)
	var cb_hover := cb_norm.duplicate() as StyleBoxFlat
	cb_hover.bg_color = Color(0.19, 0.11, 0.22, 0.97)
	cb_hover.border_color = Color(1.0, 0.88, 0.48, 1.0)
	var cb_press := cb_norm.duplicate() as StyleBoxFlat
	cb_press.bg_color = Color(0.06, 0.03, 0.08, 0.97)
	close_btn.add_theme_stylebox_override("normal", cb_norm)
	close_btn.add_theme_stylebox_override("hover", cb_hover)
	close_btn.add_theme_stylebox_override("pressed", cb_press)
	close_btn.add_theme_stylebox_override("disabled", cb_norm)
	close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_bind_button_anim(close_btn, 1.10, 0.94)
	close_btn.pressed.connect(on_press)
	parent.add_child(close_btn)
	return close_btn

func _make_vertical_gradient_rect(stops: Array, pos: Vector2, rect_size: Vector2) -> TextureRect:
	var grad := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for s in stops:
		offs.append(float(s[0]))
		cols.append(s[1])
	grad.offsets = offs
	grad.colors = cols
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 8
	tex.height = 64
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.position = pos
	rect.size = rect_size
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func _make_compact_button(text: String, pos: Vector2, btn_size: Vector2, font_size: int, tint: Color = Color.WHITE) -> Button:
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
	_apply_compact_styles(btn, tint)
	_bind_button_anim(btn, 1.04, 0.96)
	return btn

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

func _reset_buttons_recursive(node: Node) -> void:
	if node == null:
		return
	for child in node.get_children():
		if child is Button:
			child.scale = Vector2.ONE
			child.modulate = Color.WHITE
			child.set_meta("_hovered", false)
		else:
			_reset_buttons_recursive(child)

func _build_title_menu() -> void:
	_title_root = Control.new()
	_title_root.position = Vector2.ZERO
	_title_root.size = Vector2(960.0, 540.0)
	_title_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_root)

	_logo_rect = TextureRect.new()
	_logo_rect.texture = TEX_LOGO
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.position = Vector2(385.0, 14.0)
	_logo_rect.size = Vector2(300.0, 169.0)
	_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.add_child(_logo_rect)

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
	_title_root.add_child(subtitle)

	var title_div := TextureRect.new()
	title_div.texture = TEX_DIVIDER
	title_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_div.position = Vector2(430.0, 208.0)
	title_div.size = Vector2(210.0, 14.0)
	title_div.modulate = Color(1.0, 0.92, 0.72, 0.85)
	title_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.add_child(title_div)

	_start_prompt_plate = Panel.new()
	_start_prompt_plate.position = Vector2(385.0, 236.0)
	_start_prompt_plate.size = Vector2(300.0, 44.0)
	_start_prompt_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_sb := StyleBoxFlat.new()
	plate_sb.bg_color = Color(0.07, 0.04, 0.11, 0.76)
	plate_sb.border_color = Color(0.86, 0.68, 0.32, 0.88)
	plate_sb.set_border_width_all(2)
	plate_sb.set_corner_radius_all(9)
	plate_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	plate_sb.shadow_size = 8
	plate_sb.shadow_offset = Vector2(0.0, 3.0)
	_start_prompt_plate.add_theme_stylebox_override("panel", plate_sb)
	_title_root.add_child(_start_prompt_plate)

	_start_prompt_lbl = Label.new()
	_start_prompt_lbl.text = "CLICK ANYWHERE TO START"
	_start_prompt_lbl.position = Vector2(345.0, 242.0)
	_start_prompt_lbl.size = Vector2(380.0, 34.0)
	_start_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_start_prompt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_start_prompt_lbl.add_theme_font_override("font", FONT_PIXEL)
	_start_prompt_lbl.add_theme_font_size_override("font_size", 14)
	_start_prompt_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	_start_prompt_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.09))
	_start_prompt_lbl.add_theme_constant_override("outline_size", 4)
	_start_prompt_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	_start_prompt_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_start_prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_root.add_child(_start_prompt_lbl)

func _make_world_hotspot(hitbox_rect: Rect2, label_pos: Vector2, label_size: Vector2, label_text: String, shader_param: String, on_click: Callable) -> void:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.position = label_pos
	lbl.size = label_size
	lbl.pivot_offset = label_size * 0.5
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", COLOR_GOLD)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.07))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.modulate.a = 0.72

	var plaque := Panel.new()
	plaque.position = label_pos - Vector2(10.0, 3.0)
	plaque.size = label_size + Vector2(20.0, 6.0)
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plaque_sb := StyleBoxFlat.new()
	plaque_sb.bg_color = Color(0.05, 0.03, 0.08, 0.62)
	plaque_sb.border_color = Color(0.78, 0.62, 0.30, 0.55)
	plaque_sb.set_border_width_all(1)
	plaque_sb.set_corner_radius_all(8)
	plaque_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.4)
	plaque_sb.shadow_size = 4
	plaque.add_theme_stylebox_override("panel", plaque_sb)
	_tower_hub_root.add_child(plaque)

	_tower_hub_root.add_child(lbl)
	_prop_labels.append({"lbl": lbl, "plaque": plaque, "base_y": label_pos.y})

	var hit := Button.new()
	hit.text = ""
	hit.position = hitbox_rect.position
	hit.size = hitbox_rect.size
	hit.focus_mode = Control.FOCUS_NONE
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		hit.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	hit.mouse_entered.connect(func():
		if _view != TowerView.HUB or _is_transitioning:
			return
		AudioManager.play("ui_hover", 0.05, -13.0)
		_tween_prop_highlight(shader_param, lbl, plaque, label_pos.y - 6.0, Vector2(1.06, 1.06), 1.0)
	)
	hit.mouse_exited.connect(func():
		if _view != TowerView.HUB or _is_transitioning:
			return
		_tween_prop_highlight(shader_param, lbl, plaque, label_pos.y, Vector2(0.95, 0.95), 0.72)
	)
	hit.pressed.connect(func():
		if _view != TowerView.HUB or _is_transitioning:
			return
		on_click.call()
	)
	_tower_hub_root.add_child(hit)

func _tween_prop_highlight(shader_param: String, lbl: Control, plaque: Control, target_y: float, target_scale: Vector2, target_alpha: float) -> void:
	if _hover_tweens.has(shader_param):
		var old_tw: Tween = _hover_tweens[shader_param]
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var mat := _interior_bg.material as ShaderMaterial
	var start_val: float = 0.0
	if mat != null:
		var raw_val: Variant = mat.get_shader_parameter(shader_param)
		if raw_val != null:
			start_val = float(raw_val)
	var end_val: float = 1.0 if target_alpha > 0.5 else 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", target_y, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "scale", target_scale, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", target_alpha, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if plaque != null and is_instance_valid(plaque):
		var plaque_target := Color(1.18, 1.10, 0.92, 1.0) if target_alpha > 0.5 else Color.WHITE
		tw.tween_property(plaque, "modulate", plaque_target, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if mat != null:
		tw.tween_method(func(v: float) -> void:
			mat.set_shader_parameter(shader_param, v),
			start_val, end_val, 0.18
		)
	_hover_tweens[shader_param] = tw

func _clear_all_prop_highlights() -> void:
	for param in _hover_tweens.keys():
		var old_tw: Tween = _hover_tweens[param]
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	_hover_tweens.clear()
	for entry in _prop_labels:
		var lbl: Label = entry["lbl"]
		if is_instance_valid(lbl):
			lbl.modulate.a = 0.72
			lbl.position.y = float(entry["base_y"])
			lbl.scale = Vector2.ONE
		var plaque: Control = entry.get("plaque")
		if plaque != null and is_instance_valid(plaque):
			plaque.modulate = Color.WHITE
	var mat := _interior_bg.material as ShaderMaterial
	if mat == null:
		return
	for param in ["hover_book", "hover_card", "hover_board"]:
		mat.set_shader_parameter(param, 0.0)

func _build_tower_hub() -> void:
	_tower_hub_root = Control.new()
	_tower_hub_root.position = Vector2.ZERO
	_tower_hub_root.size = Vector2(960.0, 540.0)
	_tower_hub_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tower_hub_root.visible = false
	_tower_hub_root.modulate.a = 0.0
	add_child(_tower_hub_root)

	# 1. Open Book on oak table -> Guide Book
	_make_world_hotspot(Rect2(104.0, 396.0, 174.0, 78.0), Vector2(112.0, 366.0), Vector2(108.0, 26.0), "GUIDE", "hover_book", _open_guide_book)
	# 2. Glowing Arcane Card on oak table -> Mode Selection Cards
	_make_world_hotspot(Rect2(272.0, 396.0, 78.0, 48.0), Vector2(252.0, 366.0), Vector2(88.0, 26.0), "PLAY", "hover_card", _open_mode_cards)
	# 3. Carved Oak Board on back wall -> Achievements (empty for now)
	_make_world_hotspot(Rect2(320.0, 112.0, 146.0, 212.0), Vector2(313.0, 82.0), Vector2(160.0, 26.0), "ACHIEVEMENTS", "hover_board", _open_achievements)
	_clear_all_prop_highlights()

	# Top-right quick buttons: Shop and Settings.
	_shop_btn = _make_button("SHOP", Vector2(708.0, 16.0), Vector2(96.0, 36.0), 12)
	_shop_btn.tooltip_text = "Royal Shop"
	_shop_btn.pressed.connect(_open_shop)
	_tower_hub_root.add_child(_shop_btn)

	_settings_btn = _make_button("SETTINGS", Vector2(816.0, 16.0), Vector2(130.0, 36.0), 12)
	_settings_btn.tooltip_text = "Settings"
	_settings_btn.pressed.connect(_open_settings_panel)
	_tower_hub_root.add_child(_settings_btn)

func _build_down_back_button() -> void:
	_down_back_btn = Button.new()
	_down_back_btn.text = ""
	_down_back_btn.icon = TEX_BACK_DOWN
	_down_back_btn.expand_icon = true
	_down_back_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_down_back_btn.position = Vector2(876.0, 456.0)
	_down_back_btn.size = Vector2(68.0, 68.0)
	_down_back_btn.pivot_offset = Vector2(34.0, 34.0)
	_down_back_btn.focus_mode = Control.FOCUS_NONE
	_down_back_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_down_back_btn.tooltip_text = "Back (Esc)"
	_down_back_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_down_back_btn.z_index = 130
	_down_back_btn.visible = false
	_down_back_btn.modulate.a = 0.0
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		_down_back_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_bind_button_anim(_down_back_btn, 1.08, 0.93)
	_down_back_btn.pressed.connect(_on_down_back_pressed)
	add_child(_down_back_btn)

func _build_book_overlay() -> void:
	for i in range(BOOK_FRAME_COUNT):
		var path := BOOK_FRAME_PATH_FMT % i
		_book_frame_textures.append(load(path) as Texture2D)

	_book_overlay = Control.new()
	_book_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_book_overlay.visible = false
	_book_overlay.z_index = 110
	add_child(_book_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.005, 0.02, 0.72)
	dim.position = Vector2.ZERO
	dim.size = Vector2(960.0, 540.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_book()
	)
	_book_overlay.add_child(dim)

	var book_wrap := Control.new()
	book_wrap.position = BOOK_POS
	book_wrap.size = BOOK_SIZE
	book_wrap.pivot_offset = BOOK_SIZE * 0.5
	book_wrap.mouse_filter = Control.MOUSE_FILTER_STOP
	_book_overlay.add_child(book_wrap)

	# Tuck bookmark tabs behind the top edge of the open book.
	var tabs_back := Control.new()
	tabs_back.position = Vector2.ZERO
	tabs_back.size = BOOK_SIZE
	tabs_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book_wrap.add_child(tabs_back)

	_book_sprite = TextureRect.new()
	_book_sprite.texture = _book_frame_textures[BOOK_FRAME_COUNT - 1]
	_book_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_book_sprite.stretch_mode = TextureRect.STRETCH_SCALE
	_book_sprite.position = Vector2.ZERO
	_book_sprite.size = BOOK_SIZE
	_book_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book_wrap.add_child(_book_sprite)

	_book_content_root = Control.new()
	_book_content_root.position = Vector2.ZERO
	_book_content_root.size = BOOK_SIZE
	_book_content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book_wrap.add_child(_book_content_root)

	var tab_names := ["HOW TO PLAY", "CARDS", "FUSION"]
	var tab_w := 124.0
	var tab_gap := 12.0
	var tab_start_x := (BOOK_SIZE.x - (tab_w * 3.0 + tab_gap * 2.0)) * 0.5
	for i in range(tab_names.size()):
		var tab := Button.new()
		tab.text = tab_names[i]
		tab.position = Vector2(tab_start_x + (tab_w + tab_gap) * i, 20.0)
		tab.size = Vector2(tab_w, 34.0)
		tab.pivot_offset = tab.size * 0.5
		tab.focus_mode = Control.FOCUS_NONE
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.add_theme_font_override("font", FONT_PIXEL)
		tab.add_theme_font_size_override("font_size", 10)
		tab.add_theme_color_override("font_color", COLOR_TEXT)
		tab.add_theme_color_override("font_hover_color", COLOR_GOLD)
		var tab_sb := StyleBoxTexture.new()
		tab_sb.texture = TEX_BOOKMARK_TAB
		tab_sb.texture_margin_left = 10
		tab_sb.texture_margin_right = 10
		tab_sb.texture_margin_top = 6
		tab_sb.texture_margin_bottom = 6
		tab.add_theme_stylebox_override("normal", tab_sb)
		tab.add_theme_stylebox_override("hover", tab_sb)
		tab.add_theme_stylebox_override("pressed", tab_sb)
		tab.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var idx := i
		tab.set_meta("_hovered", false)
		tab.pressed.connect(func():
			AudioManager.play("book_page", 0.04, -6.0)
			_set_book_page(idx)
		)
		tab.mouse_entered.connect(func():
			if _view != TowerView.BOOK:
				return
			tab.set_meta("_hovered", true)
			AudioManager.play("ui_hover", 0.05, -13.0)
			_animate_book_tab(tab, idx, true)
		)
		tab.mouse_exited.connect(func():
			tab.set_meta("_hovered", false)
			_animate_book_tab(tab, idx, false)
		)
		tabs_back.add_child(tab)
		_book_tab_buttons.append(tab)

	# Round medallion close button at the top-right corner of the book.
	_make_close_medallion(_book_content_root, Vector2(BOOK_SIZE.x - 66.0, 32.0), "Close book (Esc)", _close_book)

	# Build 3 double-page spreads inside left (72..314) and right (346..588) parchment pages.
	_build_book_spread_howto()
	_build_book_spread_cards()
	_build_book_spread_fusion()

	# Page navigation footer seated inside the parchment bottom margin
	_book_prev_btn = _make_compact_button("< PREV", Vector2(78.0, 356.0), Vector2(96.0, 28.0), 10, Color(1.0, 0.95, 0.85))
	_book_prev_btn.pressed.connect(func():
		AudioManager.play("book_page", 0.04, -6.0)
		_set_book_page(maxi(0, _book_page_idx - 1))
	)
	_book_content_root.add_child(_book_prev_btn)

	_book_page_label = Label.new()
	_book_page_label.position = Vector2(270.0, 358.0)
	_book_page_label.size = Vector2(120.0, 24.0)
	_book_page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_book_page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_book_page_label.add_theme_font_override("font", FONT_PIXEL)
	_book_page_label.add_theme_font_size_override("font_size", 10)
	_book_page_label.add_theme_color_override("font_color", COLOR_BOOK_SUB)
	_book_page_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_content_root.add_child(_book_page_label)

	_book_next_btn = _make_compact_button("NEXT >", Vector2(486.0, 356.0), Vector2(96.0, 28.0), 10, Color(1.0, 0.95, 0.85))
	_book_next_btn.pressed.connect(func():
		AudioManager.play("book_page", 0.04, -6.0)
		_set_book_page(mini(_book_pages.size() - 1, _book_page_idx + 1))
	)
	_book_content_root.add_child(_book_next_btn)

func _add_book_heading(parent: Control, text: String, x: float, y: float, w: float) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.size = Vector2(w, 24.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)

	var div := TextureRect.new()
	div.texture = TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = Vector2(x + 24.0, y + 24.0)
	div.size = Vector2(w - 48.0, 10.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(div)

func _add_book_body(parent: Control, text: String, x: float, y: float, w: float, h: float, font_size: int = 10) -> void:
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", FONT_PIXEL)
	body.add_theme_font_size_override("font_size", font_size)
	body.add_theme_color_override("font_color", COLOR_BOOK_INK)
	body.add_theme_constant_override("line_spacing", 5)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.position = Vector2(x, y)
	body.size = Vector2(w, h)
	parent.add_child(body)

func _add_book_panel(parent: Control, x: float, y: float, w: float, h: float) -> Panel:
	var panel := Panel.new()
	panel.position = Vector2(x, y)
	panel.size = Vector2(w, h)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.34, 0.20, 0.08, 0.07)
	sb.border_color = Color(0.44, 0.29, 0.14, 0.34)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)
	return panel

func _add_book_note_box(parent: Control, text: String, x: float, y: float, w: float, h: float, bg: Color, border: Color, font_size: int = 9, text_color: Color = COLOR_BOOK_INK) -> Panel:
	var panel := Panel.new()
	panel.position = Vector2(x, y)
	panel.size = Vector2(w, h)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)
	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", text_color)
	lbl.add_theme_constant_override("line_spacing", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.position = Vector2(8.0, 6.0)
	lbl.size = Vector2(w - 16.0, h - 10.0)
	panel.add_child(lbl)
	return panel

func _add_book_subheading(parent: Control, text: String, x: float, y: float, w: float) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.size = Vector2(w, 18.0)
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)

func _build_book_spread_howto() -> void:
	var page := Control.new()
	page.size = BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_content_root.add_child(page)
	_book_pages.append(page)

	_add_book_heading(page, "HOW TO PLAY", 72.0, 74.0, 240.0)
	_add_book_note_box(page, "GOAL\nDefend the royal line and survive every wave.", 76.0, 110.0, 232.0, 46.0, Color(0.58, 0.38, 0.12, 0.12), Color(0.58, 0.38, 0.14, 0.48), 9)
	_add_book_panel(page, 76.0, 164.0, 232.0, 178.0)
	_add_book_subheading(page, "BATTLE LOOP", 86.0, 172.0, 212.0)
	_add_book_body(page,
		"1. Draw cards from your deck.\n"
		+ "2. Drag cards onto the 5 arena pedestals.\n"
		+ "3. Form Poker hands to fuse & empower units.\n"
		+ "4. Press the wave banner to launch combat.\n"
		+ 		"5. Spend gold on cards & Merchant Relics.",
		86.0, 196.0, 212.0, 100.0, 9
	)
	_add_book_body(page, "TIP: Matching suits & ranks triggers Royal Fusion.", 86.0, 304.0, 212.0, 30.0, 8)

	_add_book_heading(page, "MODES & CONTROLS", 348.0, 74.0, 240.0)
	_add_book_panel(page, 352.0, 108.0, 232.0, 118.0)
	_add_book_subheading(page, "GAME MODES", 362.0, 114.0, 212.0)
	_add_book_body(page,
		"- NORMAL: 10 waves (Easy, Normal, Hard).\n"
		+ "- INFINITY: Endless scaling waves.\n"
		+ 		"- TOWER: Guard the Royal Tower for 10 waves.",
		362.0, 136.0, 212.0, 60.0, 9
	)
	_add_book_body(page, "Pick a mode card to begin your run.", 362.0, 194.0, 212.0, 22.0, 8)
	_add_book_panel(page, 352.0, 236.0, 232.0, 106.0)
	_add_book_subheading(page, "CONTROLS", 362.0, 242.0, 212.0)
	_add_book_body(page,
		"- Drag & drop cards to summon or swap.\n"
		+ "- Click a glowing unit to trigger Fusion.\n"
		+ "- WASD / Arrows pan camera.\n"
		+ "- Mouse wheel zooms. Esc closes panels.",
		362.0, 264.0, 212.0, 74.0, 9
	)

func _add_book_card_entry(page: Control, tex: Texture2D, title: String, desc: String, x: float, y: float) -> void:
	_add_book_panel(page, x - 4.0, y - 6.0, 236.0, 106.0)
	var card_img := TextureRect.new()
	card_img.texture = tex
	card_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_img.position = Vector2(x, y)
	card_img.size = Vector2(62.0, 92.0)
	card_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(card_img)

	var t_lbl := Label.new()
	t_lbl.text = title
	t_lbl.position = Vector2(x + 70.0, y + 4.0)
	t_lbl.size = Vector2(162.0, 20.0)
	t_lbl.add_theme_font_override("font", FONT_PIXEL)
	t_lbl.add_theme_font_size_override("font_size", 11)
	t_lbl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(t_lbl)

	_add_book_body(page, desc, x + 70.0, y + 26.0, 162.0, 70.0, 9)

func _build_book_spread_cards() -> void:
	var page := Control.new()
	page.size = BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	_add_book_heading(page, "ROYAL SQUAD CARDS", 72.0, 74.0, 240.0)
	_add_book_card_entry(page, TEX_CARD_WYVERN, "SPADE - WYVERN", "Assassin\nSkill: Shadow Blink\nStrikes high-priority foes.", 76.0, 118.0)
	_add_book_card_entry(page, TEX_CARD_PHOENIX, "HEART - PHOENIX", "Medic\nSkill: Solar Pulse\nHeals allies & burns foes.", 76.0, 232.0)

	_add_book_heading(page, "SUITS & WILDCARDS", 348.0, 74.0, 240.0)
	_add_book_card_entry(page, TEX_CARD_GOLEM, "CLUB - GOLEM", "Bruiser\nSkill: Seismic Slam\nHeavy frontline tank.", 352.0, 118.0)
	_add_book_card_entry(page, TEX_CARD_ARCHER, "DIAMOND - ARCHER", "Marksman\nSkill: Piercing Volley\nLong-range precision.", 352.0, 222.0)
	_add_book_note_box(page, "JOKERS act as wildcards for any Poker Fusion hand.", 352.0, 326.0, 232.0, 20.0, Color(0.58, 0.38, 0.12, 0.12), Color(0.58, 0.38, 0.14, 0.45), 8)

func _build_book_spread_fusion() -> void:
	var page := Control.new()
	page.size = BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	_add_book_heading(page, "POKER HANDS", 72.0, 74.0, 240.0)
	_add_book_panel(page, 76.0, 110.0, 232.0, 236.0)
	_add_book_body(page,
		"- PAIR: Two cards of the same rank.\n\n"
		+ "- TWO PAIR: Two distinct pairs.\n\n"
		+ "- THREE OF A KIND: Three matching ranks.\n\n"
		+ "- STRAIGHT: Five consecutive ranks.\n\n"
		+ "- FLUSH: Five cards of the same suit.",
		86.0, 122.0, 212.0, 214.0, 10
	)

	_add_book_heading(page, "ROYAL FUSION", 348.0, 74.0, 240.0)
	_add_book_panel(page, 352.0, 110.0, 232.0, 152.0)
	_add_book_body(page,
		"- FULL HOUSE: Three of a kind + Pair.\n"
		+ "- FOUR OF A KIND: Four matching ranks.\n"
		+ "- STRAIGHT FLUSH: Straight + Flush.\n"
		+ "- ROYAL FLUSH: 10-J-Q-K-A same suit.",
		362.0, 122.0, 212.0, 132.0, 9
	)
	_add_book_note_box(page, "Stronger hands inherit more stats, fuse multiple suits, and awaken Ascended Sovereign forms!", 352.0, 274.0, 232.0, 72.0, Color(0.62, 0.40, 0.10, 0.14), Color(0.62, 0.40, 0.12, 0.55), 9)

func _animate_book_tab(tab: Button, idx: int, hovered: bool) -> void:
	if tab == null or not is_instance_valid(tab):
		return
	if tab.has_meta("_tab_tw"):
		var old_tw := tab.get_meta("_tab_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var active := idx == _book_page_idx
	var target_mod := Color(1.12, 1.04, 0.86) if active else (Color(0.98, 0.90, 0.78) if hovered else Color(0.70, 0.64, 0.58))
	var target_scale := Vector2(1.06, 1.06) if hovered else Vector2.ONE
	var tw := tab.create_tween().set_parallel(true)
	tw.tween_property(tab, "modulate", target_mod, 0.12)
	tw.tween_property(tab, "scale", target_scale, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tab.set_meta("_tab_tw", tw)

func _set_book_page(idx: int) -> void:
	_book_page_idx = clampi(idx, 0, _book_pages.size() - 1)
	for i in range(_book_pages.size()):
		_book_pages[i].visible = (i == _book_page_idx)
	for i in range(_book_tab_buttons.size()):
		var active := (i == _book_page_idx)
		_book_tab_buttons[i].position.y = 12.0 if active else 22.0
		_animate_book_tab(_book_tab_buttons[i], i, bool(_book_tab_buttons[i].get_meta("_hovered", false)))
	_book_page_label.text = "PAGE %d OF %d" % [_book_page_idx + 1, _book_pages.size()]

	_book_prev_btn.visible = _book_page_idx > 0
	_book_next_btn.visible = _book_page_idx < _book_pages.size() - 1

	# Soft page-turn entrance for the selected spread.
	if _book_page_idx < _book_pages.size():
		var page: Control = _book_pages[_book_page_idx]
		if _book_page_tween != null and _book_page_tween.is_valid():
			_book_page_tween.kill()
		page.position = Vector2(5.0, 0.0)
		page.modulate.a = 0.0
		_book_page_tween = create_tween().set_parallel(true)
		_book_page_tween.tween_property(page, "position:x", 0.0, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_book_page_tween.tween_property(page, "modulate:a", 1.0, 0.16)

func _open_guide_book() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_view = TowerView.BOOK
	_clear_all_prop_highlights()
	_tower_hub_root.visible = false
	AudioManager.play("ui_click", 0.04, -3.0)
	_set_book_page(0)
	_book_overlay.visible = true

	var dim := _book_overlay.get_child(0) as ColorRect
	var wrap := _book_overlay.get_child(1) as Control
	dim.color = Color(0.01, 0.005, 0.02, 0.0)
	wrap.scale = Vector2(0.86, 0.86)
	wrap.modulate.a = 0.0
	_book_content_root.modulate.a = 0.0
	_book_sprite.texture = _book_frame_textures[0]

	if _book_anim_tween != null and _book_anim_tween.is_valid():
		_book_anim_tween.kill()
	_book_anim_tween = create_tween().set_parallel(true)
	_book_anim_tween.tween_property(dim, "color", Color(0.01, 0.005, 0.02, 0.72), 0.24)
	_book_anim_tween.tween_property(wrap, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_book_anim_tween.tween_property(wrap, "modulate:a", 1.0, 0.20)
	_book_anim_tween.tween_method(func(f: float) -> void:
		var idx := clampi(roundi(f), 0, BOOK_FRAME_COUNT - 1)
		_book_sprite.texture = _book_frame_textures[idx],
		0.0, float(BOOK_FRAME_COUNT - 1), 0.34
	)
	_book_anim_tween.tween_property(_book_content_root, "modulate:a", 1.0, 0.22).set_delay(0.28)

func _close_book() -> void:
	if _view != TowerView.BOOK or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	if _book_anim_tween != null and _book_anim_tween.is_valid():
		_book_anim_tween.kill()
	_book_overlay.visible = false
	_view = TowerView.HUB
	_tower_hub_root.visible = true
	_reset_buttons_recursive(_tower_hub_root)

func _build_cards_overlay() -> void:
	_cards_overlay = Control.new()
	_cards_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cards_overlay.visible = false
	_cards_overlay.z_index = 110
	add_child(_cards_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.005, 0.02, 0.70)
	dim.position = Vector2.ZERO
	dim.size = Vector2(960.0, 540.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_mode_cards()
	)
	_cards_overlay.add_child(dim)

	var header := Label.new()
	header.text = "CHOOSE YOUR BATTLE"
	header.position = Vector2(230.0, 26.0)
	header.size = Vector2(500.0, 34.0)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_override("font", FONT_PIXEL)
	header.add_theme_font_size_override("font_size", 20)
	header.add_theme_color_override("font_color", COLOR_GOLD)
	header.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.12))
	header.add_theme_constant_override("outline_size", 5)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards_overlay.add_child(header)

	var header_div := TextureRect.new()
	header_div.texture = TEX_DIVIDER
	header_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header_div.position = Vector2(375.0, 62.0)
	header_div.size = Vector2(210.0, 14.0)
	header_div.modulate = Color(1.0, 0.92, 0.72, 0.85)
	header_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards_overlay.add_child(header_div)

	var card_specs := [
		{
			"mode": GameConfig.MODE_NORMAL,
			"title": "NORMAL MODE",
			"tag": "10 WAVES",
			"desc": "Survive 10 escalating waves and defeat the final assault.",
			"bg_tex": TEX_MODE_NORMAL_BG,
			"border": Color(0.50, 0.66, 1.0),
			"bg": Color(0.07, 0.08, 0.16, 0.96),
			"has_diff": true,
		},
		{
			"mode": GameConfig.MODE_INFINITY,
			"title": "INFINITY MODE",
			"tag": "ENDLESS",
			"desc": "Face endless scaling waves. Push your squad as far as it goes.",
			"bg_tex": TEX_MODE_INFINITY_BG,
			"border": Color(1.0, 0.58, 0.28),
			"bg": Color(0.14, 0.06, 0.07, 0.96),
			"has_diff": false,
		},
		{
			"mode": GameConfig.MODE_TOWER,
			"title": "PROTECT TOWER",
			"tag": "DEFENSE",
			"desc": "Guard the Royal Tower for 10 waves. If the tower falls, you lose.",
			"bg_tex": TEX_MODE_TOWER_BG,
			"border": Color(0.48, 0.92, 0.62),
			"bg": Color(0.06, 0.12, 0.09, 0.96),
			"has_diff": false,
		},
	]

	var card_w := 228.0
	var card_h := 356.0
	var gap := 24.0
	var start_x := (960.0 - (card_w * 3.0 + gap * 2.0)) * 0.5
	var base_y := 86.0

	for i in range(card_specs.size()):
		var spec: Dictionary = card_specs[i]
		var card := Panel.new()
		card.size = Vector2(card_w, card_h)
		card.position = Vector2(start_x + (card_w + gap) * i, base_y)
		card.pivot_offset = Vector2(card_w * 0.5, card_h * 0.5)
		card.set_meta("_home_y", base_y)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := StyleBoxFlat.new()
		sb.bg_color = spec["bg"]
		sb.border_color = spec["border"]
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(12)
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
		sb.shadow_size = 12
		sb.shadow_offset = Vector2(0.0, 6.0)
		card.add_theme_stylebox_override("panel", sb)
		_cards_overlay.add_child(card)
		_mode_cards.append(card)

		var bg_tex := TextureRect.new()
		bg_tex.texture = spec["bg_tex"]
		bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_tex.position = Vector2.ZERO
		bg_tex.size = Vector2(card_w, card_h)
		bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(bg_tex)

		card.add_child(_make_vertical_gradient_rect([
			[0.0, Color(0.02, 0.02, 0.05, 0.72)],
			[0.2, Color(0.02, 0.02, 0.05, 0.08)],
			[0.42, Color(0.02, 0.015, 0.04, 0.18)],
			[0.55, Color(0.02, 0.015, 0.04, 0.62)],
			[1.0, Color(0.02, 0.015, 0.04, 0.96)],
		], Vector2.ZERO, Vector2(card_w, card_h)))

		var on_card_leave := func():
			if card.get_global_rect().has_point(get_global_mouse_position()):
				return
			_animate_card_hover(card, base_y, Vector2.ONE)
		card.mouse_entered.connect(func():
			AudioManager.play("ui_hover", 0.05, -13.0)
			_animate_card_hover(card, base_y - 10.0, Vector2(1.04, 1.04))
		)
		card.mouse_exited.connect(on_card_leave)

		var tag_pill := Panel.new()
		tag_pill.position = Vector2(58.0, 10.0)
		tag_pill.size = Vector2(card_w - 116.0, 22.0)
		tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pill_sb := StyleBoxFlat.new()
		pill_sb.bg_color = Color(0.03, 0.02, 0.05, 0.74)
		var border_col: Color = spec["border"]
		pill_sb.border_color = Color(border_col.r, border_col.g, border_col.b, 0.72)
		pill_sb.set_border_width_all(1)
		pill_sb.set_corner_radius_all(11)
		tag_pill.add_theme_stylebox_override("panel", pill_sb)
		card.add_child(tag_pill)

		var tag_lbl := Label.new()
		tag_lbl.text = spec["tag"]
		tag_lbl.position = Vector2(58.0, 12.0)
		tag_lbl.size = Vector2(card_w - 116.0, 18.0)
		tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag_lbl.add_theme_font_override("font", FONT_PIXEL)
		tag_lbl.add_theme_font_size_override("font_size", 9)
		tag_lbl.add_theme_color_override("font_color", spec["border"])
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tag_lbl)

		var title_lbl := Label.new()
		title_lbl.text = spec["title"]
		title_lbl.position = Vector2(10.0, 36.0)
		title_lbl.size = Vector2(card_w - 20.0, 28.0)
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_lbl.add_theme_font_override("font", FONT_PIXEL)
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.add_theme_color_override("font_color", COLOR_GOLD)
		title_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
		title_lbl.add_theme_constant_override("outline_size", 4)
		title_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
		title_lbl.add_theme_constant_override("shadow_offset_y", 2)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(title_lbl)

		var card_div := TextureRect.new()
		card_div.texture = TEX_DIVIDER
		card_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card_div.position = Vector2(card_w * 0.5 - 54.0, 66.0)
		card_div.size = Vector2(108.0, 12.0)
		card_div.modulate = Color(1.0, 0.94, 0.78, 0.85)
		card_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(card_div)

		var desc := Label.new()
		desc.text = spec["desc"]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.add_theme_font_override("font", FONT_PIXEL)
		desc.add_theme_font_size_override("font_size", 10)
		desc.add_theme_color_override("font_color", COLOR_TEXT)
		desc.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.9))
		desc.add_theme_constant_override("outline_size", 2)
		desc.add_theme_constant_override("line_spacing", 4)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc.position = Vector2(16.0, 188.0)
		desc.size = Vector2(card_w - 32.0, 60.0)
		card.add_child(desc)

		if bool(spec["has_diff"]):
			var dx := 12.0
			for d in DIFFICULTIES:
				var did: String = d["id"]
				var dlabel: String = d["label"]
				var dbtn := _make_compact_button(dlabel, Vector2(dx, 256.0), Vector2(66.0, 28.0), 9)
				dbtn.pressed.connect(_on_difficulty_pressed.bind(did))
				dbtn.mouse_exited.connect(on_card_leave)
				card.add_child(dbtn)
				_diff_buttons[did] = dbtn
				dx += 68.0

		# The whole card is the play target; the bottom shows only the word PLAY.
		var play_lbl := Label.new()
		play_lbl.text = "PLAY"
		play_lbl.position = Vector2(0.0, 294.0)
		play_lbl.size = Vector2(card_w, 40.0)
		play_lbl.pivot_offset = Vector2(card_w * 0.5, 20.0)
		play_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		play_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		play_lbl.add_theme_font_override("font", FONT_PIXEL)
		play_lbl.add_theme_font_size_override("font_size", 18)
		play_lbl.add_theme_color_override("font_color", COLOR_GOLD)
		play_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
		play_lbl.add_theme_constant_override("outline_size", 5)
		play_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
		play_lbl.add_theme_constant_override("shadow_offset_y", 2)
		play_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(play_lbl)
		card.set_meta("_play_lbl", play_lbl)

		var mode_id: String = spec["mode"]
		card.gui_input.connect(func(ev: InputEvent):
			if _view != TowerView.CARDS or _is_transitioning:
				return
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				AudioManager.play("ui_click", 0.04, -4.0)
				_start_mode(mode_id)
		)

	_refresh_difficulty_buttons()

func _animate_card_hover(card: Control, target_y: float, target_scale: Vector2) -> void:
	if card.has_meta("_card_tw"):
		var old_tw := card.get_meta("_card_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var hovered: bool = target_scale.x > 1.0
	var tw := card.create_tween().set_parallel(true)
	tw.tween_property(card, "position:y", target_y, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "scale", target_scale, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "modulate", Color(1.08, 1.05, 1.0, 1.0) if hovered else Color.WHITE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var play_lbl: Label = card.get_meta("_play_lbl", null)
	if play_lbl != null and is_instance_valid(play_lbl):
		tw.tween_property(play_lbl, "scale", Vector2(1.10, 1.10) if hovered else Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(play_lbl, "modulate", Color(1.25, 1.14, 0.92) if hovered else Color.WHITE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	card.set_meta("_card_tw", tw)

func _open_mode_cards() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_view = TowerView.CARDS
	_clear_all_prop_highlights()
	_tower_hub_root.visible = false
	_refresh_difficulty_buttons()
	AudioManager.play("ui_click", 0.04, -3.0)
	_cards_overlay.visible = true

	var dim := _cards_overlay.get_child(0) as ColorRect
	dim.color = Color(0.01, 0.005, 0.02, 0.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dim, "color", Color(0.01, 0.005, 0.02, 0.70), 0.22)
	for i in range(_mode_cards.size()):
		var card := _mode_cards[i]
		var home_y: float = float(card.get_meta("_home_y", 86.0))
		card.position.y = home_y + 120.0
		card.scale = Vector2(0.75, 0.75)
		card.modulate.a = 0.0
		var delay := i * 0.06
		tw.tween_property(card, "position:y", home_y, 0.34).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(card, "scale", Vector2.ONE, 0.32).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(card, "modulate:a", 1.0, 0.22).set_delay(delay)

func _close_mode_cards() -> void:
	if _view != TowerView.CARDS or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	_cards_overlay.visible = false
	_view = TowerView.HUB
	_tower_hub_root.visible = true
	_reset_buttons_recursive(_tower_hub_root)

func _make_board_title(text: String) -> Label:
	var title := Label.new()
	title.text = text
	title.position = Vector2(0.0, 46.0)
	title.size = Vector2(304.0, 24.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
	title.add_theme_constant_override("outline_size", 3)
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return title

func _build_achievements_overlay() -> void:
	_achievements_root = Control.new()
	_achievements_root.position = Vector2(328.0, 48.0)
	_achievements_root.size = Vector2(304.0, 440.0)
	_achievements_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_achievements_root.visible = false
	_achievements_root.modulate.a = 0.0
	_achievements_root.z_index = 60
	add_child(_achievements_root)

	var board_bg := TextureRect.new()
	board_bg.texture = TEX_SETTINGS_BOARD
	board_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	board_bg.position = Vector2.ZERO
	board_bg.size = Vector2(304.0, 440.0)
	board_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	board_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_achievements_root.add_child(board_bg)

	var inner := Panel.new()
	inner.position = Vector2(12.0, 40.0)
	inner.size = Vector2(280.0, 392.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_sb := StyleBoxFlat.new()
	inner_sb.bg_color = Color(0.05, 0.032, 0.02, 0.66)
	inner_sb.border_color = Color(0.48, 0.34, 0.16, 0.45)
	inner_sb.set_border_width_all(1)
	inner_sb.set_corner_radius_all(5)
	inner.add_theme_stylebox_override("panel", inner_sb)
	_achievements_root.add_child(inner)

	_achievements_root.add_child(_make_board_title("ACHIEVEMENTS"))

	var line := ColorRect.new()
	line.color = Color(0.68, 0.52, 0.26, 0.55)
	line.position = Vector2(16.0, 72.0)
	line.size = Vector2(272.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_achievements_root.add_child(line)

	# Empty shelf for now. Entries come later.
	var empty_lbl := Label.new()
	empty_lbl.text = "NOTHING HERE YET"
	empty_lbl.position = Vector2(12.0, 196.0)
	empty_lbl.size = Vector2(280.0, 24.0)
	empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty_lbl.add_theme_font_override("font", FONT_PIXEL)
	empty_lbl.add_theme_font_size_override("font_size", 10)
	empty_lbl.add_theme_color_override("font_color", Color(0.68, 0.60, 0.48, 0.85))
	empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_achievements_root.add_child(empty_lbl)

func _build_shop_overlay() -> void:
	_shop_overlay = Control.new()
	_shop_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop_overlay.visible = false
	_shop_overlay.z_index = 115
	add_child(_shop_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.005, 0.02, 0.72)
	dim.position = Vector2.ZERO
	dim.size = Vector2(960.0, 540.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_shop()
	)
	_shop_overlay.add_child(dim)

	var panel_w := 560.0
	var panel_h := 376.0
	_shop_panel = Panel.new()
	_shop_panel.position = Vector2((960.0 - panel_w) * 0.5, (540.0 - panel_h) * 0.5)
	_shop_panel.size = Vector2(panel_w, panel_h)
	_shop_panel.pivot_offset = Vector2(panel_w * 0.5, panel_h * 0.5)
	_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.09, 0.055, 0.115, 0.98)
	panel_sb.border_color = Color(0.84, 0.66, 0.30, 0.95)
	panel_sb.set_border_width_all(3)
	panel_sb.set_corner_radius_all(14)
	panel_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	panel_sb.shadow_size = 16
	panel_sb.shadow_offset = Vector2(0.0, 8.0)
	_shop_panel.add_theme_stylebox_override("panel", panel_sb)
	_shop_overlay.add_child(_shop_panel)

	var inner := Panel.new()
	inner.position = Vector2(14.0, 14.0)
	inner.size = Vector2(panel_w - 28.0, panel_h - 28.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_sb := StyleBoxFlat.new()
	inner_sb.bg_color = Color(0.04, 0.025, 0.06, 0.55)
	inner_sb.border_color = Color(0.60, 0.45, 0.22, 0.50)
	inner_sb.set_border_width_all(1)
	inner_sb.set_corner_radius_all(9)
	inner.add_theme_stylebox_override("panel", inner_sb)
	_shop_panel.add_child(inner)

	var header := Label.new()
	header.text = "ROYAL SHOP"
	header.position = Vector2(0.0, 30.0)
	header.size = Vector2(panel_w, 36.0)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_override("font", FONT_PIXEL)
	header.add_theme_font_size_override("font_size", 22)
	header.add_theme_color_override("font_color", COLOR_GOLD)
	header.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
	header.add_theme_constant_override("outline_size", 5)
	header.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	header.add_theme_constant_override("shadow_offset_y", 2)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(header)

	var header_div := TextureRect.new()
	header_div.texture = TEX_DIVIDER
	header_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header_div.position = Vector2(panel_w * 0.5 - 90.0, 68.0)
	header_div.size = Vector2(180.0, 14.0)
	header_div.modulate = Color(1.0, 0.92, 0.72, 0.85)
	header_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(header_div)

	var sub := Label.new()
	sub.text = "SKINS & MORE"
	sub.position = Vector2(0.0, 86.0)
	sub.size = Vector2(panel_w, 20.0)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", FONT_PIXEL)
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", Color(0.92, 0.84, 0.68))
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(sub)

	var slot_w := 140.0
	var slot_h := 168.0
	var slot_gap := 20.0
	var slot_x0 := (panel_w - (slot_w * 3.0 + slot_gap * 2.0)) * 0.5
	var slot_labels := ["WARRIOR SKIN", "TOWER SKIN", "CARD BACK"]
	for i in range(3):
		var slot := Panel.new()
		slot.position = Vector2(slot_x0 + (slot_w + slot_gap) * i, 118.0)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var slot_sb := StyleBoxFlat.new()
		slot_sb.bg_color = Color(0.07, 0.045, 0.095, 0.92)
		slot_sb.border_color = Color(0.66, 0.52, 0.28, 0.62)
		slot_sb.set_border_width_all(1)
		slot_sb.set_corner_radius_all(8)
		slot_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
		slot_sb.shadow_size = 5
		slot.add_theme_stylebox_override("panel", slot_sb)
		_shop_panel.add_child(slot)

		var q := Label.new()
		q.text = "?"
		q.position = Vector2(0.0, 34.0)
		q.size = Vector2(slot_w, 52.0)
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.add_theme_font_override("font", FONT_PIXEL)
		q.add_theme_font_size_override("font_size", 34)
		q.add_theme_color_override("font_color", Color(0.80, 0.68, 0.42, 0.55))
		q.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.06))
		q.add_theme_constant_override("outline_size", 4)
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(q)

		var soon := Label.new()
		soon.text = "COMING SOON"
		soon.position = Vector2(0.0, 94.0)
		soon.size = Vector2(slot_w, 16.0)
		soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		soon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		soon.add_theme_font_override("font", FONT_PIXEL)
		soon.add_theme_font_size_override("font_size", 9)
		soon.add_theme_color_override("font_color", COLOR_GOLD)
		soon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(soon)

		var kind := Label.new()
		kind.text = slot_labels[i]
		kind.position = Vector2(0.0, 122.0)
		kind.size = Vector2(slot_w, 24.0)
		kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kind.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		kind.add_theme_font_override("font", FONT_PIXEL)
		kind.add_theme_font_size_override("font_size", 8)
		kind.add_theme_color_override("font_color", Color(0.86, 0.78, 0.64))
		kind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(kind)

	var note := Label.new()
	note.text = "New skins and wares arrive in a future update."
	note.position = Vector2(0.0, 306.0)
	note.size = Vector2(panel_w, 22.0)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	note.add_theme_font_override("font", FONT_PIXEL)
	note.add_theme_font_size_override("font_size", 9)
	note.add_theme_color_override("font_color", Color(0.76, 0.68, 0.56))
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(note)

	_make_close_medallion(_shop_panel, Vector2(panel_w - 54.0, 6.0), "Close shop (Esc)", _close_shop)

func _play_entrance_anim() -> void:
	if _title_root != null:
		_title_root.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_title_root, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _logo_rect != null:
		var base_y := _logo_rect.position.y
		if _logo_tween != null and _logo_tween.is_valid():
			_logo_tween.kill()
		_logo_tween = create_tween().set_loops()
		_logo_tween.tween_method(
			func(t: float) -> void:
				if is_instance_valid(_logo_rect):
					_logo_rect.position.y = base_y - 2.5 * sin(t * TAU),
			0.0, 1.0, 4.4
		).set_trans(Tween.TRANS_LINEAR)
	if _start_prompt_lbl != null:
		if _prompt_tween != null and _prompt_tween.is_valid():
			_prompt_tween.kill()
		_prompt_tween = create_tween().set_loops()
		_prompt_tween.tween_method(
			func(t: float) -> void:
				var wave: float = 0.5 + 0.5 * sin(t * TAU)
				if is_instance_valid(_start_prompt_lbl):
					_start_prompt_lbl.modulate.a = 0.78 + 0.22 * wave
				if is_instance_valid(_start_prompt_plate):
					_start_prompt_plate.modulate = Color(1.0 + 0.10 * wave, 1.0 + 0.06 * wave, 1.0, 1.0),
			0.0, 1.0, 2.6
		).set_trans(Tween.TRANS_LINEAR)

func _refresh_difficulty_buttons() -> void:
	for id in _diff_buttons.keys():
		var btn: Button = _diff_buttons[id]
		var selected: bool = id == GameConfig.difficulty
		btn.add_theme_stylebox_override("normal", _make_compact_sb(TEX_SET_BTN_HOVER if selected else TEX_SET_BTN_NORMAL, Color(0.80, 1.0, 0.82) if selected else Color.WHITE))
		btn.add_theme_stylebox_override("hover", _make_compact_sb(TEX_SET_BTN_HOVER, Color(0.90, 1.0, 0.90) if selected else Color.WHITE))
		btn.add_theme_stylebox_override("pressed", _make_compact_sb(TEX_SET_BTN_PRESSED, Color.WHITE))
		btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.78) if selected else COLOR_TEXT)
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.92))

func _on_difficulty_pressed(id: String) -> void:
	GameConfig.difficulty = id
	AudioManager.play("ui_toggle", 0.04, -5.0)
	_refresh_difficulty_buttons()

func _set_shader_blur(bg: TextureRect, amount: float, focus: Vector2) -> void:
	if bg != null and bg.material is ShaderMaterial:
		var mat := bg.material as ShaderMaterial
		mat.set_shader_parameter("enter_blur", amount)
		mat.set_shader_parameter("enter_focus", focus)

func _apply_dolly_progress(u: float) -> void:
	var s: float = u * u * (3.0 - 2.0 * u)
	var zoom_t: float = pow(s, 1.35)

	var ext_scale_val: float = lerpf(1.0, ARCH_MAX_SCALE, zoom_t)
	_exterior_stage.visible = u < 0.76
	_exterior_stage.scale = Vector2(ext_scale_val, ext_scale_val)
	_exterior_stage.position = ARCH_TARGET_OFFSET * zoom_t + Vector2(0.0, -sin(u * PI) * 5.0 * zoom_t)
	_exterior_stage.modulate.a = 1.0 - smoothstep(0.36, 0.74, u)
	_set_shader_blur(_exterior_bg, sin(clampf(u / 0.78, 0.0, 1.0) * PI) * 0.75, Vector2(0.1646, 0.3611))

	var int_vis: bool = u >= 0.34
	_interior_stage.visible = int_vis
	_interior_stage.pivot_offset = Vector2(480.0, 270.0)
	_interior_stage.position = Vector2.ZERO
	_interior_stage.modulate.a = smoothstep(0.34, 0.76, u)
	var k: float = clampf((u - 0.34) / 0.66, 0.0, 1.0)
	var int_ease: float = 1.0 - pow(1.0 - k, 2.3)
	var int_scale_val: float = lerpf(INTERIOR_START_SCALE, 1.0, int_ease)
	_interior_stage.scale = Vector2(int_scale_val, int_scale_val)
	_set_shader_blur(_interior_bg, (1.0 - int_ease) * 0.55 if int_vis else 0.0, Vector2(0.5, 0.5))

	_transition_veil.modulate.a = sin(clampf((u - 0.18) / 0.62, 0.0, 1.0) * PI)

	var title_fade: float = 1.0 - smoothstep(0.0, 0.24, u)
	_title_root.visible = title_fade > 0.001
	_title_root.modulate.a = title_fade
	_title_root.position.y = -12.0 * (1.0 - title_fade)

	var hub_t: float = smoothstep(0.72, 1.0, u)
	_tower_hub_root.visible = hub_t > 0.001
	_tower_hub_root.modulate.a = hub_t
	_down_back_btn.visible = hub_t > 0.001
	_down_back_btn.modulate.a = hub_t

func _enter_tower() -> void:
	if _view != TowerView.EXTERIOR or _is_transitioning:
		return
	_is_transitioning = true
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()

	var tw := create_tween()
	_transition_tween = tw
	tw.tween_method(_apply_dolly_progress, 0.0, 1.0, 1.35).set_trans(Tween.TRANS_LINEAR)
	tw.finished.connect(func():
		_apply_dolly_progress(1.0)
		_view = TowerView.HUB
		_is_transitioning = false
		_reset_buttons_recursive(_tower_hub_root)
	)

func _exit_tower() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_is_transitioning = true
	_clear_all_prop_highlights()
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()

	var tw := create_tween()
	_transition_tween = tw
	tw.tween_method(_apply_dolly_progress, 1.0, 0.0, 1.10).set_trans(Tween.TRANS_LINEAR)
	tw.finished.connect(func():
		_apply_dolly_progress(0.0)
		_view = TowerView.EXTERIOR
		_is_transitioning = false
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	)

func _apply_achievement_zoom(u: float) -> void:
	var s: float = u * u * (3.0 - 2.0 * u)
	_interior_stage.pivot_offset = ACHIEVEMENT_PIVOT
	var scale_val: float = lerpf(1.0, ACHIEVEMENT_MAX_SCALE, s)
	_interior_stage.scale = Vector2(scale_val, scale_val)
	_interior_stage.position = ACHIEVEMENT_TARGET_OFFSET * s
	_set_shader_blur(_interior_bg, sin(s * PI) * 0.35, Vector2(0.4094, 0.4037))

	var hub_fade: float = 1.0 - smoothstep(0.0, 0.35, u)
	_tower_hub_root.visible = hub_fade > 0.001
	_tower_hub_root.modulate.a = hub_fade

	var board_t: float = smoothstep(0.60, 1.0, u)
	_achievements_root.visible = board_t > 0.001
	_achievements_root.modulate.a = board_t

func _open_achievements() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_is_transitioning = true
	_clear_all_prop_highlights()
	AudioManager.play("ui_click", 0.04, -3.0)
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()

	var tw := create_tween()
	_transition_tween = tw
	tw.tween_method(_apply_achievement_zoom, 0.0, 1.0, 0.85).set_trans(Tween.TRANS_LINEAR)
	tw.finished.connect(func():
		_apply_achievement_zoom(1.0)
		_view = TowerView.ACHIEVEMENT_BOARD
		_is_transitioning = false
	)

func _close_achievements() -> void:
	if _view != TowerView.ACHIEVEMENT_BOARD or _is_transitioning:
		return
	_is_transitioning = true
	AudioManager.play("ui_click", 0.04, -4.0)
	if _transition_tween != null and _transition_tween.is_valid():
		_transition_tween.kill()

	var tw := create_tween()
	_transition_tween = tw
	tw.tween_method(_apply_achievement_zoom, 1.0, 0.0, 0.78).set_trans(Tween.TRANS_LINEAR)
	tw.finished.connect(func():
		_apply_achievement_zoom(0.0)
		_interior_stage.pivot_offset = Vector2(480.0, 270.0)
		_view = TowerView.HUB
		_is_transitioning = false
		_reset_buttons_recursive(_tower_hub_root)
	)

func _open_shop() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_view = TowerView.SHOP
	_clear_all_prop_highlights()
	_tower_hub_root.visible = false
	AudioManager.play("ui_click", 0.04, -3.0)
	_shop_overlay.visible = true
	var dim := _shop_overlay.get_child(0) as ColorRect
	dim.color = Color(0.01, 0.005, 0.02, 0.0)
	_shop_panel.scale = Vector2(0.88, 0.88)
	_shop_panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(dim, "color", Color(0.01, 0.005, 0.02, 0.72), 0.20)
	tw.tween_property(_shop_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_shop_panel, "modulate:a", 1.0, 0.18)

func _close_shop() -> void:
	if _view != TowerView.SHOP or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	_shop_overlay.visible = false
	_view = TowerView.HUB
	_tower_hub_root.visible = true
	_reset_buttons_recursive(_tower_hub_root)

func _open_settings_panel() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	if _down_back_btn != null:
		_down_back_btn.visible = false
	_settings_panel.open()

func _on_settings_closed() -> void:
	if _down_back_btn != null and _view == TowerView.HUB:
		_down_back_btn.visible = true
		_down_back_btn.modulate.a = 1.0
	_reset_buttons_recursive(_tower_hub_root)

func _on_start_pressed() -> void:
	if _view != TowerView.EXTERIOR or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -3.0)
	_enter_tower()

func _on_down_back_pressed() -> void:
	if _is_transitioning:
		return
	match _view:
		TowerView.BOOK:
			_close_book()
		TowerView.CARDS:
			_close_mode_cards()
		TowerView.ACHIEVEMENT_BOARD:
			_close_achievements()
		TowerView.SHOP:
			_close_shop()
		TowerView.HUB:
			AudioManager.play("ui_click", 0.04, -4.0)
			_exit_tower()

func _on_exit_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	get_tree().quit()

func _start_mode(mode: String) -> void:
	if _is_transitioning:
		return
	GameConfig.mode = mode
	AudioManager.play("draw_weapon", 0.04, -4.0)
	get_tree().change_scene_to_file("res://scenes/arena/main_arena.tscn")

func _gui_input(event: InputEvent) -> void:
	if _view != TowerView.EXTERIOR or _is_transitioning:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_on_start_pressed()

func _unhandled_input(event: InputEvent) -> void:
	if _settings_panel != null and _settings_panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _view == TowerView.EXTERIOR and not _is_transitioning and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE):
			get_viewport().set_input_as_handled()
			_on_start_pressed()
		elif event.keycode == KEY_ESCAPE and not _is_transitioning and _view != TowerView.EXTERIOR:
			get_viewport().set_input_as_handled()
			_on_down_back_pressed()
