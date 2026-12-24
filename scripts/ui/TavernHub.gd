# res://scripts/ui/TavernHub.gd
# Interactive tavern hub: a single painted room with a camera that pushes in on
# each object (merchant counter, forge, card table, codex book, guide book,
# notice board, hearth, entrance) and returns to the wide hub view.
class_name TavernHub
extends Control

signal station_activated(station_id: String)
signal back_requested
signal camera_settled(station_id: String)
signal returned_to_hub

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")

const TEX_TAVERN_BG := preload("res://assets/sprites/ui/tavern/tavern_hub_bg.png")
const SHADER_TAVERN_BG := preload("res://shaders/tavern_bg.gdshader")
const TEX_LOGO := preload("res://assets/sprites/HUD/royalsquadlogo_clean.png")
const TEX_SETTINGS_BTN := preload("res://assets/sprites/HUD/settings_button_hd.png")

const TEX_WYVERN_TAVERN := preload("res://assets/sprites/ui/tavern/wyvern_tavern.png")
const TEX_PHOENIX_TAVERN := preload("res://assets/sprites/ui/tavern/phoenix_tavern.png")
const TEX_ARCHER_TAVERN := preload("res://assets/sprites/ui/tavern/archer_tavern.png")
const TEX_SUN_JOKER_TAVERN := preload("res://assets/sprites/ui/tavern/sun_joker_tavern.png")
const SHEET_GOLEM := preload("res://assets/sprites/units/golem_idle_sheet.png")

const TEX_JOKER_IDLE := preload("res://assets/sprites/units/moon_joker_idle_sheet.png")
const TEX_JOKER_SKILL := preload("res://assets/sprites/units/moon_joker_skill_sheet.png")
const TEX_JOKER_DENY := preload("res://assets/sprites/units/moon_joker_deny_sheet.png")

const TEX_COUNTER_FG := preload("res://assets/sprites/ui/tavern/merchant_counter_fg.png")
const TEX_HOT_BLADE := preload("res://assets/sprites/ui/tavern/anvil_hot_blade.png")
const TEX_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const SHADER_UNIT_OUTLINE := preload("res://shaders/unit_hover_outline.gdshader")

const WORLD_SIZE := Vector2(960.0, 540.0)
const CAM_TIME := 0.68
const CAM_TIME_RETURN := 0.58

# Merchant (Arcane Joker) standing solidly BEHIND the counter rim (between scales and coins).
const MERCHANT_POS := Vector2(294.0, 289.0)
const MERCHANT_SCALE := 1.94
const MERCHANT_HEAD_WORLD := Vector2(294.0, 236.0)
const MERCHANT_CAST_WORLD := Vector2(325.0, 270.0)
const MERCHANT_BROW_WORLD := Vector2(300.0, 252.0)

# Camera viewpoints: world.position + zoom (world is 960x540 hub space).
# Every view fills the screen (pos is clamped to the world bounds).
const STATIONS := {
	"entrance": {
		"label": "PLAY",
		"nav_label": "PLAY",
		"shader_param": "hover_entrance",
		"hit": Rect2(40.0, 148.0, 114.0, 232.0),
		"badge": Vector2(98.0, 362.0),
		"glow": Vector2(102.0, 288.0),
		"glow_radius": 96.0,
		"glow_color": Color(1.0, 0.82, 0.42),
		"pos": Vector2(0.0, -218.0),
		"zoom": 1.9,
		"hint": "",
	},
	"merchant": {
		"label": "EMPORIUM",
		"nav_label": "EMPORIUM",
		"shader_param": "hover_merchant",
		"hit": Rect2(158.0, 200.0, 224.0, 184.0),
		"badge": Vector2(298.0, 198.0),
		"glow": Vector2(292.0, 270.0),
		"glow_radius": 110.0,
		"glow_color": Color(1.0, 0.80, 0.44),
		"pos": Vector2(-415.0, -315.0),
		"zoom": 2.2,
		"hint": "",
	},
	"guide_book": {
		"label": "GUIDE BOOK",
		"nav_label": "GUIDE",
		"shader_param": "hover_ledger",
		"hit": Rect2(220.0, 394.0, 168.0, 146.0),
		"badge": Vector2(298.0, 514.0),
		"glow": Vector2(296.0, 438.0),
		"glow_radius": 62.0,
		"glow_color": Color(0.78, 0.86, 1.0),
		"pos": Vector2(-320.4, -728.4),
		"zoom": 2.4,
		"hint": "",
	},
	"notice_board": {
		"label": "NOTICE BOARD",
		"nav_label": "NOTICES",
		"shader_param": "hover_notice",
		"hit": Rect2(582.0, 172.0, 118.0, 96.0),
		"badge": Vector2(637.0, 166.0),
		"glow": Vector2(637.0, 232.0),
		"glow_radius": 80.0,
		"glow_color": Color(1.0, 0.86, 0.48),
		"pos": Vector2(-1558.4, -481.2),
		"zoom": 3.2,
		"hint": "",
	},
	"blacksmith": {
		"label": "FORGE",
		"nav_label": "FORGE",
		"shader_param": "hover_blacksmith",
		"hit": Rect2(782.0, 134.0, 172.0, 216.0),
		"badge": Vector2(858.0, 350.0),
		"glow": Vector2(844.0, 278.0),
		"glow_radius": 118.0,
		"glow_color": Color(1.0, 0.56, 0.22),
		"pos": Vector2(-1248.0, -420.0),
		"zoom": 2.3,
		"hint": "",
	},
	"card_table": {
		"label": "CARD DECK",
		"nav_label": "DECK",
		"shader_param": "hover_cards",
		"hit": Rect2(734.0, 384.0, 216.0, 152.0),
		"badge": Vector2(840.0, 496.0),
		"glow": Vector2(826.0, 420.0),
		"glow_radius": 106.0,
		"glow_color": Color(1.0, 0.86, 0.46),
		"pos": Vector2(-720.0, -405.0),
		"zoom": 1.75,
		"hint": "",
	},
	"fireplace": {
		"label": "THE HEARTH",
		"nav_label": "SQUAD",
		"shader_param": "hover_fireplace",
		"hit": Rect2(436.0, 210.0, 88.0, 126.0),
		"badge": Vector2(492.0, 196.0),
		"glow": Vector2(492.0, 284.0),
		"glow_radius": 102.0,
		"glow_color": Color(1.0, 0.58, 0.22),
		"pos": Vector2(-799.2, -466.0),
		"zoom": 2.6,
		"hint": "",
	},
}
const STATION_ORDER := ["entrance", "merchant", "guide_book", "notice_board", "blacksmith", "card_table", "fireplace"]
const NAV_ORDER := ["entrance", "merchant", "blacksmith", "card_table", "guide_book", "notice_board", "fireplace"]

var _stage: Control
var _world: Control
var _bg_rect: TextureRect
var _bg_shader_mat: ShaderMaterial
var _badges_layer: Control
var _shade_overlay: TextureRect

var _hotspots: Dictionary = {}
var _badge_nodes: Dictionary = {}
var _hover_station: String = ""
var _hover_glow: TextureRect
var _hover_glow_tw: Tween
var _pulse_nodes: Array[Dictionary] = []
var _glow_nodes: Array[Dictionary] = []

var _cam_pos: Vector2 = Vector2.ZERO
var _cam_zoom: float = 1.0
var _cam_tween: Tween
var _cam_busy: bool = false
var _current_station: String = ""
var _on_arrived_cb: Callable = Callable()
var _on_returned_cb: Callable = Callable()

var _logo: TextureRect
var _nav_bar: PanelContainer
var _nav_buttons: Dictionary = {}
var _settings_btn: Button
var _back_btn: Button
var _back_tw: Tween
var _hint_panel: PanelContainer
var _hint_title: Label
var _hint_body: Label
var _hint_tw: Tween
var _badges_tw: Tween
var _chrome_tw: Tween
var _shader_hover_tw: Tween
var _squad_holders: Dictionary = {}

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _speech_panel: PanelContainer
var _speech_label: Label
var _speech_tween: Tween

var _merchant_sprite: AnimatedSprite2D
var _merchant_deny_tw: Tween
var _merchant_cast_particles: CPUParticles2D
var _merchant_deny_particles: CPUParticles2D
var _merchant_pop: Label
var _merchant_pop_tw: Tween
var _merchant_pop_rise: float = 0.0
var _merchant_pop_a: float = 0.0

var _forge_sparks: CPUParticles2D
var _hearth_sparks: CPUParticles2D
var _hot_blade_glow: TextureRect

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_build_stage()
	_build_backdrop()
	_build_atmosphere()
	_build_card_table_dressing()
	_build_blacksmith_dressing()
	_build_guide_dressing()
	_build_merchant()
	_build_squad()
	_build_hover_glow()
	_build_hotspots()
	_build_badges()
	_build_chrome()
	_build_feedback_popups()
	_build_closeup_chrome()

	_apply_camera(Vector2.ZERO, 1.0)

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func play_enter_from_outside() -> void:
	_cam_busy = true
	_current_station = ""
	_set_hub_hotspots_enabled(false)
	_apply_camera(Vector2(0.0, -48.0), 1.16)
	_badges_layer.modulate.a = 0.0
	if _logo != null:
		_logo.modulate.a = 0.0
	if _nav_bar != null:
		_nav_bar.modulate.a = 0.0
	if _settings_btn != null:
		_settings_btn.modulate.a = 0.0
	_start_camera_tween(Vector2.ZERO, 1.0, 0.72, func():
		_cam_busy = false
		_apply_camera(Vector2.ZERO, 1.0)
		_set_hub_hotspots_enabled(true)
		_tween_badges(1.0, 0.28, 0.0)
		_tween_hub_chrome(true)
	)

func reset_interactions() -> void:
	_clear_hover()

func set_back_button_visible(show_btn: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	if _back_tw != null and _back_tw.is_valid():
		_back_tw.kill()
	_back_btn.visible = show_btn
	_back_btn.modulate.a = 1.0 if show_btn else 0.0
	_back_btn.scale = Vector2.ONE

func set_back_button_on_top(on_top: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	_back_btn.z_index = 118 if on_top else 0

func is_busy() -> bool:
	return _cam_busy

func focus_station(station_id: String, on_arrived: Callable = Callable()) -> void:
	if not STATIONS.has(station_id):
		if on_arrived.is_valid():
			on_arrived.call()
		return
	var st: Dictionary = STATIONS[station_id]
	_current_station = station_id
	_cam_busy = true
	_on_arrived_cb = on_arrived
	_clear_hover()
	_set_hub_hotspots_enabled(false)
	_tween_badges(0.0, 0.16)
	_tween_hub_chrome(false)
	_hide_hint()
	_tween_back_button(true)
	_tween_shade(1.0)
	AudioManager.play("whoosh_2", 0.045, -13.0)
	_start_camera_tween(st["pos"], float(st["zoom"]), CAM_TIME, _on_camera_arrived)

func return_to_hub(on_done: Callable = Callable()) -> void:
	if _current_station == "" and not _cam_busy:
		if on_done.is_valid():
			on_done.call()
		return
	_cam_busy = true
	_on_returned_cb = on_done
	_on_arrived_cb = Callable()
	_current_station = ""
	_clear_hover()
	_hide_hint()
	_tween_back_button(false)
	_tween_hub_chrome(true)
	_tween_shade(0.0)
	AudioManager.play("whoosh_2", 0.035, -16.0)
	_start_camera_tween(Vector2.ZERO, 1.0, CAM_TIME_RETURN, _on_return_hub_arrived)

func show_station_hint(text: String) -> void:
	if _hint_panel == null:
		return
	var parts := text.split("\n")
	_hint_title.text = parts[0] if parts.size() > 0 else text
	_hint_body.text = parts[1] if parts.size() > 1 else ""
	_hint_panel.visible = true
	_hint_panel.modulate.a = 0.0
	_hint_panel.reset_size()
	_hint_panel.position = Vector2((960.0 - _hint_panel.size.x) * 0.5, 462.0)
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	_hint_tw = create_tween().set_parallel(true)
	_hint_tw.tween_property(_hint_panel, "modulate:a", 1.0, 0.22).set_delay(0.08)
	_hint_tw.tween_property(_hint_panel, "position:y", 454.0, 0.26).from(462.0).set_delay(0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func trigger_forge_burst() -> void:
	AudioManager.play("draw_weapon", 0.05, -2.0)
	if _forge_sparks != null:
		_forge_sparks.restart()
		_forge_sparks.emitting = true
	if _hot_blade_glow != null:
		var tw := _hot_blade_glow.create_tween()
		tw.tween_property(_hot_blade_glow, "modulate", Color(1.0, 0.62, 0.24, 0.95), 0.12)
		tw.tween_property(_hot_blade_glow, "modulate", Color(1.0, 0.58, 0.20, 0.50), 0.55)

func trigger_hearth_burst() -> void:
	AudioManager.play("ui_click", 0.04, -4.0)
	if _hearth_sparks != null:
		_hearth_sparks.restart()
		_hearth_sparks.emitting = true

func play_merchant_cast() -> void:
	if _merchant_sprite == null or not is_instance_valid(_merchant_sprite):
		return
	_reset_merchant_pose()
	_merchant_sprite.play("cast")
	if _merchant_cast_particles != null:
		_merchant_cast_particles.restart()
		_merchant_cast_particles.emitting = true

func play_merchant_deny(pop_text: String = "NOT ME!") -> void:
	if _merchant_sprite == null or not is_instance_valid(_merchant_sprite):
		return
	_reset_merchant_pose()
	_merchant_sprite.play("deny")
	if _merchant_deny_particles != null:
		_merchant_deny_particles.restart()
		_merchant_deny_particles.emitting = true
	AudioManager.play("whoosh_1", 0.14, -11.0)
	_merchant_deny_tw = create_tween()
	_merchant_deny_tw.set_parallel(true)
	_merchant_deny_tw.tween_property(_merchant_sprite, "position:y", MERCHANT_POS.y - 8.0, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merchant_deny_tw.tween_property(_merchant_sprite, "rotation", deg_to_rad(-6.0), 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merchant_deny_tw.tween_property(_merchant_sprite, "scale", Vector2(MERCHANT_SCALE * 1.06, MERCHANT_SCALE * 0.94), 0.09)
	_merchant_deny_tw.chain().tween_property(_merchant_sprite, "position:y", MERCHANT_POS.y, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_merchant_deny_tw.parallel().tween_property(_merchant_sprite, "rotation", deg_to_rad(5.0), 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_merchant_deny_tw.parallel().tween_property(_merchant_sprite, "scale", Vector2(MERCHANT_SCALE, MERCHANT_SCALE), 0.11)
	_merchant_deny_tw.chain().tween_property(_merchant_sprite, "rotation", 0.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_show_merchant_pop(pop_text)

func reset_merchant_pose() -> void:
	_reset_merchant_pose()

func show_toast(text: String) -> void:
	if _toast_panel == null or _toast_label == null:
		return
	_toast_label.text = text
	_toast_panel.visible = true
	_toast_panel.reset_size()
	_toast_panel.position.x = (960.0 - _toast_panel.size.x) * 0.5
	_toast_panel.modulate.a = 0.0
	_toast_panel.position.y = 486.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_parallel(true)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)
	_toast_tween.tween_property(_toast_panel, "position:y", 472.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_toast_tween.chain().tween_interval(2.4)
	_toast_tween.chain().tween_property(_toast_panel, "modulate:a", 0.0, 0.28)
	_toast_tween.chain().tween_callback(func():
		if is_instance_valid(_toast_panel):
			_toast_panel.visible = false
	)

# ---------------------------------------------------------------------------
# Camera
# ---------------------------------------------------------------------------

func _clamp_cam(pos: Vector2, zoom: float) -> Vector2:
	return Vector2(clampf(pos.x, WORLD_SIZE.x * (1.0 - zoom), 0.0), clampf(pos.y, WORLD_SIZE.y * (1.0 - zoom), 0.0))

func _apply_camera(pos: Vector2, zoom: float) -> void:
	_cam_zoom = zoom
	_cam_pos = _clamp_cam(pos, zoom)
	if _world != null:
		_world.position = _cam_pos
		_world.scale = Vector2(zoom, zoom)
	_update_badges()

func _screen_of(world_pt: Vector2) -> Vector2:
	return world_pt * _cam_zoom + _cam_pos

func _start_camera_tween(target_pos: Vector2, target_zoom: float, dur: float, on_done: Callable) -> void:
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	var from_pos := _cam_pos
	var from_zoom := _cam_zoom
	var zoom_delta: float = absf(log(target_zoom / from_zoom))
	_cam_tween = create_tween()
	_cam_tween.tween_method(func(u: float) -> void:
		var s: float = u * u * (3.0 - 2.0 * u)
		var z: float = from_zoom * pow(target_zoom / from_zoom, s)
		# Small pull-back arc in the middle of the move gives the push-in a deliberate camera feel.
		z *= 1.0 - 0.03 * sin(PI * u) * clampf(zoom_delta, 0.0, 1.0)
		var p: Vector2 = from_pos.lerp(target_pos, s)
		_apply_camera(p, z)
	, 0.0, 1.0, dur).set_trans(Tween.TRANS_LINEAR)
	_cam_tween.tween_callback(on_done)

func _on_camera_arrived() -> void:
	_cam_busy = false
	var st: Dictionary = STATIONS.get(_current_station, {}) as Dictionary
	var hint: String = str(st.get("hint", ""))
	if hint != "":
		show_station_hint(hint)
	var cb := _on_arrived_cb
	_on_arrived_cb = Callable()
	camera_settled.emit(_current_station)
	if cb.is_valid():
		cb.call()

func _on_return_hub_arrived() -> void:
	_cam_busy = false
	_apply_camera(Vector2.ZERO, 1.0)
	_set_hub_hotspots_enabled(true)
	_tween_badges(1.0, 0.24, 0.12)
	var cb := _on_returned_cb
	_on_returned_cb = Callable()
	returned_to_hub.emit()
	if cb.is_valid():
		cb.call()

func _process(delta: float) -> void:
	for entry in _pulse_nodes:
		var node: TextureRect = entry["node"]
		if not is_instance_valid(node):
			continue
		var a: float = float(entry["base"]) + (sin(_anim_time * float(entry["speed"]) + float(entry["phase"])) * 0.5 + sin(_anim_time * float(entry["speed"]) * 1.71 + float(entry["phase"]) * 1.4) * 0.5) * float(entry["amp"])
		var c: Color = entry["color"]
		node.modulate = Color(c.r, c.g, c.b, clampf(a, 0.0, 0.92))
	_anim_time += delta
	if _merchant_pop != null and _merchant_pop_a > 0.001:
		var sp := _screen_of(MERCHANT_HEAD_WORLD)
		_merchant_pop.position = sp - Vector2(_merchant_pop.size.x * 0.5, 44.0 + _merchant_pop_rise)
		_merchant_pop.modulate.a = _merchant_pop_a

var _anim_time: float = 0.0

# ---------------------------------------------------------------------------
# World building
# ---------------------------------------------------------------------------

func _build_stage() -> void:
	_stage = Control.new()
	_stage.position = Vector2.ZERO
	_stage.size = WORLD_SIZE
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	_world = Control.new()
	_world.position = Vector2.ZERO
	_world.size = WORLD_SIZE
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_world)

	_badges_layer = Control.new()
	_badges_layer.position = Vector2.ZERO
	_badges_layer.size = WORLD_SIZE
	_badges_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_badges_layer)

	_shade_overlay = _make_vignette_rect(0.42)
	_shade_overlay.modulate.a = 0.0
	_shade_overlay.visible = false
	add_child(_shade_overlay)

func _make_vignette_rect(edge_alpha: float) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.012, 0.01, 0.0))
	grad.add_point(0.58, Color(0.02, 0.012, 0.01, 0.0))
	grad.set_color(grad.get_point_count() - 1, Color(0.015, 0.008, 0.006, edge_alpha))
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.48)
	grad_tex.fill_to = Vector2(1.05, 1.05)
	grad_tex.width = 128
	grad_tex.height = 72
	var rect := TextureRect.new()
	rect.texture = grad_tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.position = Vector2.ZERO
	rect.size = WORLD_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func _build_backdrop() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.texture = TEX_TAVERN_BG
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bg_rect.position = Vector2.ZERO
	_bg_rect.size = WORLD_SIZE
	_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_shader_mat = ShaderMaterial.new()
	_bg_shader_mat.shader = SHADER_TAVERN_BG
	for p in ["hover_entrance", "hover_merchant", "hover_ledger", "hover_fireplace", "hover_notice", "hover_blacksmith", "hover_cards"]:
		_bg_shader_mat.set_shader_parameter(p, 0.0)
	_bg_rect.material = _bg_shader_mat
	_world.add_child(_bg_rect)

	# Warm corner vignette that frames the room without darkening the interior.
	var vignette := _make_vignette_rect(0.34)
	_world.add_child(vignette)

func _make_tex_rect(tex: Texture2D, pos: Vector2, sz: Vector2, filter: int = CanvasItem.TEXTURE_FILTER_LINEAR, parent: Node = null) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = pos
	tr.size = sz
	tr.texture_filter = filter
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(tr)
	return tr

func _make_glow_dot_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.add_point(0.38, Color(1.0, 1.0, 1.0, 0.52))
	grad.add_point(0.72, Color(1.0, 1.0, 1.0, 0.14))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex

func _make_ground_shadow_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.05, 0.025, 0.012, 0.62))
	grad.add_point(0.55, Color(0.05, 0.025, 0.012, 0.30))
	grad.set_color(grad.get_point_count() - 1, Color(0.05, 0.025, 0.012, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 32
	tex.height = 16
	return tex

func _add_world_glow(pos: Vector2, radius: float, color: Color, base_alpha: float, amp: float, speed: float, phase: float, register_pulse: bool = true) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = _make_glow_dot_texture()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.position = pos - Vector2(radius, radius)
	rect.size = Vector2(radius * 2.0, radius * 2.0)
	rect.modulate = Color(color.r, color.g, color.b, base_alpha)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rect.material = mat
	_world.add_child(rect)
	if register_pulse:
		_pulse_nodes.append({
			"node": rect,
			"base": base_alpha,
			"amp": amp,
			"speed": speed,
			"phase": phase,
			"color": color,
		})
	return rect

func _spawn_ember_particles(pos: Vector2, amount: int, peak_color: Color, extent_x: float, extent_y: float = 6.0, one_shot: bool = false, is_mote: bool = false) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = _make_glow_dot_texture()
	p.position = pos
	p.amount = amount
	p.lifetime = 3.2 if is_mote else (1.5 if not one_shot else 0.75)
	p.preprocess = 2.0 if not one_shot else 0.0
	p.one_shot = one_shot
	p.explosiveness = 0.85 if one_shot else 0.0
	p.emitting = not one_shot
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(extent_x, extent_y)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 80.0 if is_mote else (54.0 if one_shot else 26.0)
	p.gravity = Vector2(0.0, -4.0 if is_mote else (95.0 if one_shot else -16.0))
	p.initial_velocity_min = 4.0 if is_mote else (46.0 if one_shot else 12.0)
	p.initial_velocity_max = 12.0 if is_mote else (96.0 if one_shot else 26.0)
	p.scale_amount_min = 0.07 if is_mote else 0.08
	p.scale_amount_max = 0.16 if is_mote else 0.18
	var fade := Gradient.new()
	fade.set_color(0, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	fade.add_point(0.22, peak_color)
	fade.add_point(0.72, peak_color)
	fade.set_color(fade.get_point_count() - 1, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	p.color_ramp = fade
	_world.add_child(p)
	return p

func _build_atmosphere() -> void:
	# Hearth, forge, chandelier and hall light pools.
	_add_world_glow(Vector2(492.0, 284.0), 120.0, Color(1.0, 0.56, 0.18), 0.17, 0.04, 4.8, 0.0)
	_add_world_glow(Vector2(836.0, 264.0), 96.0, Color(1.0, 0.48, 0.16), 0.15, 0.035, 5.6, 1.3)
	_add_world_glow(Vector2(610.0, 140.0), 108.0, Color(1.0, 0.72, 0.34), 0.10, 0.02, 3.9, 2.1)

	# Ambient embers + drifting golden dust motes in the main hall.
	_spawn_ember_particles(Vector2(492.0, 280.0), 12, Color(1.0, 0.68, 0.24, 0.85), 18.0, 5.0, false, false)
	_spawn_ember_particles(Vector2(821.0, 264.0), 10, Color(1.0, 0.54, 0.18, 0.82), 12.0, 4.0, false, false)
	_spawn_ember_particles(Vector2(480.0, 300.0), 16, Color(1.0, 0.86, 0.54, 0.36), 220.0, 110.0, false, true)

	# Interactive burst emitters.
	_hearth_sparks = _spawn_ember_particles(Vector2(492.0, 282.0), 22, Color(1.0, 0.78, 0.30, 0.95), 16.0, 5.0, true, false)

func _build_card_table_dressing() -> void:
	# Warm candle shimmer over the painted isometric card table.
	_add_world_glow(Vector2(838.0, 390.0), 46.0, Color(1.0, 0.72, 0.32), 0.12, 0.035, 5.0, 0.4)

func _build_blacksmith_dressing() -> void:
	# Glowing blade resting on the anvil, plus forge light and sparks.
	var blade := _make_tex_rect(TEX_HOT_BLADE, Vector2(848.0, 294.0), Vector2(50.0, 13.5), CanvasItem.TEXTURE_FILTER_LINEAR, _world)
	blade.name = "AnvilHotBlade"

	_hot_blade_glow = _add_world_glow(Vector2(876.0, 301.0), 34.0, Color(1.0, 0.56, 0.20), 0.50, 0.16, 5.8, 0.3, false)
	_hot_blade_glow.modulate = Color(1.0, 0.58, 0.20, 0.50)

	_forge_sparks = _spawn_ember_particles(Vector2(858.0, 298.0), 24, Color(1.0, 0.74, 0.26, 0.96), 14.0, 4.0, true, false)

	# Small steady glow spots along the forge mouth.
	_add_world_glow(Vector2(820.0, 266.0), 40.0, Color(1.0, 0.60, 0.20), 0.28, 0.08, 6.2, 0.9)

func _build_guide_dressing() -> void:
	# Arcane shimmer and rising motes from the open Guide Book on the lectern.
	_add_world_glow(Vector2(296.0, 438.0), 62.0, Color(0.78, 0.86, 1.0), 0.20, 0.05, 2.6, 0.2)
	_add_world_glow(Vector2(296.0, 438.0), 34.0, Color(1.0, 0.88, 0.60), 0.16, 0.05, 3.4, 1.7)

	var motes := CPUParticles2D.new()
	motes.texture = _make_glow_dot_texture()
	motes.position = Vector2(296.0, 432.0)
	motes.amount = 14
	motes.lifetime = 2.8
	motes.preprocess = 2.6
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(34.0, 8.0)
	motes.direction = Vector2(0.0, -1.0)
	motes.spread = 22.0
	motes.gravity = Vector2(0.0, -9.0)
	motes.initial_velocity_min = 7.0
	motes.initial_velocity_max = 16.0
	motes.scale_amount_min = 0.08
	motes.scale_amount_max = 0.2
	var fade := Gradient.new()
	fade.set_color(0, Color(0.72, 0.86, 1.0, 0.0))
	fade.add_point(0.25, Color(0.80, 0.90, 1.0, 0.72))
	fade.add_point(0.7, Color(1.0, 0.90, 0.62, 0.6))
	fade.set_color(fade.get_point_count() - 1, Color(1.0, 0.9, 0.6, 0.0))
	motes.color_ramp = fade
	_world.add_child(motes)

func _build_joker_sprite_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 10.0)
	var iw: int = TEX_JOKER_IDLE.get_width() / 5
	var ih: int = TEX_JOKER_IDLE.get_height() / 4
	for i in range(17):
		var col: int = i % 5
		var row: int = i / 5
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_IDLE
		atlas.region = Rect2(col * iw, row * ih, iw, ih)
		sf.add_frame("idle", atlas)

	sf.add_animation("cast")
	sf.set_animation_loop("cast", false)
	sf.set_animation_speed("cast", 13.0)
	var sw: int = TEX_JOKER_SKILL.get_width() / 9
	var sh: int = TEX_JOKER_SKILL.get_height()
	for i in range(9):
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_SKILL
		atlas.region = Rect2(i * sw, 0, sw, sh)
		sf.add_frame("cast", atlas)

	sf.add_animation("deny")
	sf.set_animation_loop("deny", false)
	sf.set_animation_speed("deny", 12.0)
	var dw: int = TEX_JOKER_DENY.get_width() / 12
	var dh: int = TEX_JOKER_DENY.get_height()
	for i in range(12):
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_DENY
		atlas.region = Rect2(i * dw, 0, dw, dh)
		sf.add_frame("deny", atlas)
	return sf

func _reset_merchant_pose() -> void:
	if _merchant_deny_tw != null and _merchant_deny_tw.is_valid():
		_merchant_deny_tw.kill()
	if _merchant_sprite != null and is_instance_valid(_merchant_sprite):
		_merchant_sprite.position = MERCHANT_POS
		_merchant_sprite.rotation = 0.0
		_merchant_sprite.scale = Vector2(MERCHANT_SCALE, MERCHANT_SCALE)

func _build_merchant() -> void:
	# Arcane Joker merchant standing BEHIND the counter. His lower body is
	# hidden by the counter foreground cut-out added after him.
	_merchant_sprite = AnimatedSprite2D.new()
	_merchant_sprite.name = "MerchantJoker"
	_merchant_sprite.sprite_frames = _build_joker_sprite_frames()
	_merchant_sprite.position = MERCHANT_POS
	_merchant_sprite.scale = Vector2(MERCHANT_SCALE, MERCHANT_SCALE)
	_merchant_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_merchant_sprite.play("idle")
	_merchant_sprite.animation_finished.connect(func():
		if _merchant_sprite != null and is_instance_valid(_merchant_sprite) and (_merchant_sprite.animation == "cast" or _merchant_sprite.animation == "deny"):
			_reset_merchant_pose()
			_merchant_sprite.play("idle")
	)
	_world.add_child(_merchant_sprite)

	# Soft arcane halo behind the merchant.
	_add_world_glow(Vector2(276.0, 236.0), 54.0, Color(0.58, 0.70, 1.0), 0.10, 0.03, 2.9, 1.1)

	# Spell burst from the staff orb above the counter.
	var dot_tex := _make_glow_dot_texture()
	_merchant_cast_particles = CPUParticles2D.new()
	_merchant_cast_particles.texture = dot_tex
	_merchant_cast_particles.position = MERCHANT_CAST_WORLD
	_merchant_cast_particles.amount = 22
	_merchant_cast_particles.lifetime = 0.75
	_merchant_cast_particles.one_shot = true
	_merchant_cast_particles.explosiveness = 0.85
	_merchant_cast_particles.emitting = false
	_merchant_cast_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_merchant_cast_particles.emission_sphere_radius = 9.0
	_merchant_cast_particles.direction = Vector2(0.0, -1.0)
	_merchant_cast_particles.spread = 180.0
	_merchant_cast_particles.gravity = Vector2(0.0, 14.0)
	_merchant_cast_particles.initial_velocity_min = 18.0
	_merchant_cast_particles.initial_velocity_max = 58.0
	_merchant_cast_particles.scale_amount_min = 0.10
	_merchant_cast_particles.scale_amount_max = 0.26
	var cast_fade := Gradient.new()
	cast_fade.set_color(0, Color(1.0, 0.88, 0.44, 0.0))
	cast_fade.add_point(0.2, Color(1.0, 0.90, 0.50, 0.95))
	cast_fade.add_point(0.7, Color(1.0, 0.70, 0.30, 0.85))
	cast_fade.set_color(cast_fade.get_point_count() - 1, Color(1.0, 0.6, 0.2, 0.0))
	_merchant_cast_particles.color_ramp = cast_fade
	_world.add_child(_merchant_cast_particles)

	# Cool sweat spray from the joker's brow during his "not me!" head-shake.
	_merchant_deny_particles = CPUParticles2D.new()
	_merchant_deny_particles.texture = dot_tex
	_merchant_deny_particles.position = MERCHANT_BROW_WORLD
	_merchant_deny_particles.amount = 12
	_merchant_deny_particles.lifetime = 0.6
	_merchant_deny_particles.one_shot = true
	_merchant_deny_particles.explosiveness = 0.9
	_merchant_deny_particles.emitting = false
	_merchant_deny_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_merchant_deny_particles.emission_sphere_radius = 6.0
	_merchant_deny_particles.direction = Vector2(0.0, -1.0)
	_merchant_deny_particles.spread = 110.0
	_merchant_deny_particles.gravity = Vector2(0.0, 120.0)
	_merchant_deny_particles.initial_velocity_min = 14.0
	_merchant_deny_particles.initial_velocity_max = 34.0
	_merchant_deny_particles.scale_amount_min = 0.07
	_merchant_deny_particles.scale_amount_max = 0.15
	var deny_fade := Gradient.new()
	deny_fade.set_color(0, Color(0.62, 0.90, 1.0, 0.0))
	deny_fade.add_point(0.2, Color(0.64, 0.92, 1.0, 0.95))
	deny_fade.add_point(0.7, Color(0.62, 0.88, 1.0, 0.85))
	deny_fade.set_color(deny_fade.get_point_count() - 1, Color(0.6, 0.85, 1.0, 0.0))
	_merchant_deny_particles.color_ramp = deny_fade
	_world.add_child(_merchant_deny_particles)

	# Counter foreground cut-out with transparent top above the counter rim and around coins.
	var counter_fg := _make_tex_rect(TEX_COUNTER_FG, Vector2(140.0, 238.5714), Vector2(257.1429, 155.7143), CanvasItem.TEXTURE_FILTER_LINEAR, _world)
	counter_fg.name = "MerchantCounterForeground"
	counter_fg.z_index = 2

func _build_unit_idle_frames(sheet: Texture2D, hframes: int = 5, vframes: int = 4, frame_count: int = 17, fps: float = 10.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", fps)
	var fw: int = int(sheet.get_width() / hframes)
	var fh: int = int(sheet.get_height() / vframes)
	for i in range(frame_count):
		var col: int = i % hframes
		var row: int = int(i / hframes)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(col * fw, row * fh, fw, fh)
		sf.add_frame("idle", atlas)
	return sf

func _can_use_hub() -> bool:
	return _current_station == "" and not _cam_busy

func _trigger_character_quote(char_name: String) -> void:
	if not _squad_holders.has(char_name):
		return
	var info: Dictionary = _squad_holders[char_name]
	var holder: Control = info["holder"]
	if not is_instance_valid(holder):
		return
	var base_y: float = float(info["base_y"])
	var quote_anchor: Vector2 = info["quote_anchor"]
	var lines: Array = info["lines"]
	AudioManager.play("ui_click", 0.06, -8.0)
	var tw := holder.create_tween()
	tw.tween_property(holder, "position:y", base_y - 6.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "position:y", base_y, 0.14).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if not lines.is_empty():
		var line: String = str(lines[randi() % lines.size()])
		_show_speech_bubble(quote_anchor, "%s: %s" % [char_name, line])

func play_character_quote(char_name: String) -> void:
	if _squad_holders.has(char_name):
		var info: Dictionary = _squad_holders[char_name]
		var lines: Array = info["lines"]
		if not lines.is_empty():
			show_toast("%s: \"%s\"" % [char_name, str(lines[randi() % lines.size()])])

func _spawn_tavern_pose_character(char_name: String, tex: Texture2D, pos: Vector2, draw_size: Vector2, flip_h: bool, shadow_w: float, feet_ratio: float, lines: Array) -> void:
	var holder := Control.new()
	holder.position = pos - Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)
	holder.size = draw_size
	holder.pivot_offset = Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)
	holder.z_index = 4
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	holder.tooltip_text = char_name
	_world.add_child(holder)

	var shadow := TextureRect.new()
	shadow.texture = _make_ground_shadow_texture()
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	var sh: float = shadow_w * 0.34
	shadow.position = Vector2(draw_size.x * 0.5 - shadow_w * 0.5, draw_size.y * feet_ratio - sh * 0.45)
	shadow.size = Vector2(shadow_w, sh)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(shadow)

	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = SHADER_UNIT_OUTLINE
	outline_mat.set_shader_parameter("hover_strength", 0.0)

	var spr := TextureRect.new()
	spr.texture = tex
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.position = Vector2.ZERO
	spr.size = draw_size
	spr.flip_h = flip_h
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.material = outline_mat
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(spr)

	# Subtle calm breathing motion so relaxed sprites feel alive.
	var breath_tw := spr.create_tween().set_loops()
	var delay_s: float = float(randi() % 10) * 0.22
	breath_tw.tween_interval(delay_s)
	breath_tw.tween_property(spr, "position:y", -1.4, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	breath_tw.tween_property(spr, "position:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var base_holder_y: float = holder.position.y
	_squad_holders[char_name] = {
		"holder": holder,
		"base_y": base_holder_y,
		"quote_anchor": pos + Vector2(0.0, -draw_size.y * feet_ratio),
		"lines": lines,
	}
	holder.mouse_entered.connect(func():
		if not _can_use_hub():
			return
		AudioManager.play("ui_hover", 0.05, -15.0)
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 1.0, 0.14)
	)
	holder.mouse_exited.connect(func():
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.0, 0.16)
	)
	holder.gui_input.connect(func(ev: InputEvent):
		if not _can_use_hub():
			return
		var is_click: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		var is_touch: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if is_click or is_touch:
			_trigger_character_quote(char_name)
	)

func _spawn_tavern_character(char_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, pos: Vector2, fps: float, flip_h: bool, char_scale: float, feet_offset_px: float, lines: Array) -> void:
	var holder := Control.new()
	var fw: float = float(sheet.get_width()) / float(hframes)
	var fh: float = float(sheet.get_height()) / float(vframes)
	var box_w: float = fw * char_scale
	var box_h: float = fh * char_scale
	var feet_y: float = box_h * 0.5 + feet_offset_px * char_scale
	holder.position = pos - Vector2(box_w * 0.5, feet_y)
	holder.size = Vector2(box_w, box_h)
	holder.pivot_offset = Vector2(box_w * 0.5, feet_y)
	holder.z_index = 4
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	holder.tooltip_text = char_name
	_world.add_child(holder)

	var shadow := TextureRect.new()
	shadow.texture = _make_ground_shadow_texture()
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	var sw: float = 40.0 * char_scale
	var sh: float = 13.0 * char_scale
	shadow.position = Vector2(box_w * 0.5 - sw * 0.5, feet_y - sh * 0.45)
	shadow.size = Vector2(sw, sh)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(shadow)

	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = SHADER_UNIT_OUTLINE
	outline_mat.set_shader_parameter("hover_strength", 0.0)

	var anim := AnimatedSprite2D.new()
	anim.sprite_frames = _build_unit_idle_frames(sheet, hframes, vframes, frame_count, fps)
	anim.position = Vector2(box_w * 0.5, box_h * 0.5)
	anim.scale = Vector2(char_scale, char_scale)
	anim.flip_h = flip_h
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.material = outline_mat
	anim.play("idle")
	anim.frame = randi() % frame_count
	holder.add_child(anim)

	var base_holder_y: float = holder.position.y
	_squad_holders[char_name] = {
		"holder": holder,
		"base_y": base_holder_y,
		"quote_anchor": pos + Vector2(0.0, -feet_y * 0.85),
		"lines": lines,
	}
	holder.mouse_entered.connect(func():
		if not _can_use_hub():
			return
		AudioManager.play("ui_hover", 0.05, -15.0)
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 1.0, 0.14)
	)
	holder.mouse_exited.connect(func():
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.0, 0.16)
	)
	holder.gui_input.connect(func(ev: InputEvent):
		if not _can_use_hub():
			return
		var is_click: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		var is_touch: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if is_click or is_touch:
			_trigger_character_quote(char_name)
	)

func _build_squad() -> void:
	# Wyvern curled up peacefully warming by the hearth.
	_spawn_tavern_pose_character("Wyvern", TEX_WYVERN_TAVERN, Vector2(438.0, 360.0), Vector2(88.0, 88.0), false, 58.0, 0.78, [
		"*sleepy purr* ...Wake me when the next wave arrives.",
		"The stone hearth is the warmest spot in the whole hall.",
	])
	# Phoenix perched calmly with folded wings beside the hearth.
	_spawn_tavern_pose_character("Phoenix", TEX_PHOENIX_TAVERN, Vector2(552.0, 316.0), Vector2(92.0, 92.0), true, 40.0, 0.94, [
		"Even a firebird enjoys a quiet perch by the hearth.",
		"Keep your allies close and your flames bright!",
	])
	# Sun Joker relaxing on the bench near the notice board.
	_spawn_tavern_pose_character("Sun Joker", TEX_SUN_JOKER_TAVERN, Vector2(636.0, 332.0), Vector2(96.0, 96.0), false, 54.0, 0.89, [
		"A toast to our next Royal Flush!",
		"Pull up a bench and rest before the next run.",
	])
	# Golem standing grounded near the Blacksmith forge archway (3x3 idle sheet, 9 frames of 84x84).
	_spawn_tavern_character("Golem", SHEET_GOLEM, 3, 3, 9, Vector2(746.0, 358.0), 9.0, true, 1.56, 28.0, [
		"Stone holds steady. Even after three tankards.",
		"That forge keeps the whole hall warm.",
	])
	# Archer sitting comfortably on a stool beside the Card Table.
	_spawn_tavern_pose_character("Archer", TEX_ARCHER_TAVERN, Vector2(688.0, 444.0), Vector2(96.0, 96.0), false, 50.0, 0.89, [
		"Care for a round at the card table?",
		"Check the deck before we march out the tavern door.",
	])

# ---------------------------------------------------------------------------
# Hover glow, hotspots and nameplates
# ---------------------------------------------------------------------------

func _build_hover_glow() -> void:
	_hover_glow = TextureRect.new()
	_hover_glow.texture = _make_glow_dot_texture()
	_hover_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hover_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_hover_glow.position = Vector2.ZERO
	_hover_glow.size = Vector2(100.0, 100.0)
	_hover_glow.modulate = Color(1.0, 0.8, 0.4, 0.0)
	_hover_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_hover_glow.material = mat
	_hover_glow.z_index = 6
	_world.add_child(_hover_glow)

func _build_hotspots() -> void:
	for id in STATION_ORDER:
		var st: Dictionary = STATIONS[id]
		var hit: Rect2 = st["hit"]
		var btn := Button.new()
		btn.name = "Station_" + id
		btn.text = ""
		btn.position = hit.position
		btn.size = hit.size
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		btn.mouse_entered.connect(func():
			if not _can_use_hub():
				return
			_set_hover_station(id, true)
		)
		btn.mouse_exited.connect(func():
			_set_hover_station(id, false)
		)
		btn.pressed.connect(func():
			if not _can_use_hub():
				return
			AudioManager.play("ui_click", 0.05, -4.0)
			station_activated.emit(id)
		)
		_world.add_child(btn)
		_hotspots[id] = btn

func _set_hub_hotspots_enabled(enabled: bool) -> void:
	for id in _hotspots.keys():
		var btn: Button = _hotspots[id]
		if is_instance_valid(btn):
			btn.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE

func _build_badges() -> void:
	for id in STATION_ORDER:
		var st: Dictionary = STATIONS[id]
		var is_play: bool = (id == "entrance")
		var sb_idle := UITheme.make_box_sb(
			UITheme.BURGUNDY_BG if is_play else Color(0.05, 0.032, 0.024, 0.88),
			UITheme.GOLD_BORDER_BRIGHT if is_play else UITheme.GOLD_BORDER_SUBTLE,
			2 if is_play else 1,
			6 if is_play else 5,
			1
		)
		sb_idle.content_margin_left = 12.0 if is_play else 9.0
		sb_idle.content_margin_right = 12.0 if is_play else 9.0
		sb_idle.content_margin_top = 5.0 if is_play else 3.0
		sb_idle.content_margin_bottom = 5.0 if is_play else 3.0
		var sb_hover := UITheme.make_box_sb(
			Color(0.38, 0.10, 0.12, 0.98) if is_play else Color(0.14, 0.085, 0.045, 0.97),
			UITheme.GOLD_BORDER_BRIGHT,
			2,
			6 if is_play else 5,
			1
		)
		sb_hover.content_margin_left = sb_idle.content_margin_left
		sb_hover.content_margin_right = sb_idle.content_margin_right
		sb_hover.content_margin_top = sb_idle.content_margin_top
		sb_hover.content_margin_bottom = sb_idle.content_margin_bottom

		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", sb_idle)
		_badges_layer.add_child(badge)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(row)

		if is_play:
			var ico := TextureRect.new()
			ico.texture = TEX_SWORDS
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.custom_minimum_size = Vector2(15.0, 15.0)
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(ico)

		var lbl := Label.new()
		lbl.text = str(st["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		lbl.add_theme_font_size_override("font_size", 12 if is_play else 10)
		lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if is_play else UITheme.CREAM_TEXT)
		lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		badge.reset_size()
		badge.pivot_offset = badge.size * 0.5
		_badge_nodes[id] = {"panel": badge, "label": lbl, "sb_idle": sb_idle, "sb_hover": sb_hover, "anchor": st["badge"], "hovered": false, "is_play": is_play}
	_update_badges()

func _update_badges() -> void:
	for id in _badge_nodes.keys():
		var entry: Dictionary = _badge_nodes[id]
		var badge: PanelContainer = entry["panel"]
		if not is_instance_valid(badge):
			continue
		var anchor: Vector2 = entry["anchor"]
		var sp := _screen_of(anchor)
		badge.position = Vector2(clampf(sp.x - badge.size.x * 0.5, 4.0, 956.0 - badge.size.x), clampf(sp.y - badge.size.y * 0.5, 4.0, 536.0 - badge.size.y))

func _style_badge(id: String, hovered: bool) -> void:
	if not _badge_nodes.has(id):
		return
	var entry: Dictionary = _badge_nodes[id]
	entry["hovered"] = hovered
	var badge: PanelContainer = entry["panel"]
	var lbl: Label = entry["label"]
	var is_play: bool = bool(entry.get("is_play", false))
	if not is_instance_valid(badge) or not is_instance_valid(lbl):
		return
	badge.add_theme_stylebox_override("panel", entry["sb_hover"] if hovered else entry["sb_idle"])
	lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if (hovered or is_play) else UITheme.CREAM_TEXT)
	var tw := badge.create_tween()
	tw.tween_property(badge, "scale", Vector2(1.09, 1.09) if hovered else Vector2.ONE, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _nav_buttons.has(id):
		var nav_btn: Button = _nav_buttons[id]
		if is_instance_valid(nav_btn):
			var ntw := nav_btn.create_tween()
			ntw.tween_property(nav_btn, "scale", Vector2(1.06, 1.06) if hovered else Vector2.ONE, 0.12)

func _tween_shader_hover(active_id: String) -> void:
	if _bg_shader_mat == null:
		return
	var active_param: String = ""
	if active_id != "" and STATIONS.has(active_id):
		active_param = str(STATIONS[active_id].get("shader_param", ""))
	if _shader_hover_tw != null and _shader_hover_tw.is_valid():
		_shader_hover_tw.kill()
	var changes: Array = []
	for p in ["hover_entrance", "hover_merchant", "hover_ledger", "hover_fireplace", "hover_notice", "hover_blacksmith", "hover_cards"]:
		var cur: float = float(_bg_shader_mat.get_shader_parameter(p))
		var tgt: float = 1.0 if p == active_param else 0.0
		if absf(cur - tgt) > 0.005:
			changes.append([p, cur, tgt])
	if changes.is_empty():
		return
	_shader_hover_tw = create_tween().set_parallel(true)
	for entry in changes:
		var p_name: String = entry[0]
		_shader_hover_tw.tween_method(func(v: float) -> void:
			if _bg_shader_mat != null:
				_bg_shader_mat.set_shader_parameter(p_name, v),
			float(entry[1]), float(entry[2]), 0.18
		)

func _set_hover_station(id: String, hovered: bool) -> void:
	if hovered:
		if not _can_use_hub():
			return
		if _hover_station == id:
			return
		if _hover_station != "":
			_style_badge(_hover_station, false)
		_hover_station = id
		_style_badge(id, true)
		_tween_shader_hover(id)
		AudioManager.play("ui_hover", 0.05, -14.0)
		var st: Dictionary = STATIONS[id]
		var r: float = float(st["glow_radius"])
		var glow_pos: Vector2 = st["glow"]
		_hover_glow.position = glow_pos - Vector2(r, r)
		_hover_glow.size = Vector2(r * 2.0, r * 2.0)
		var gc: Color = st["glow_color"]
		if _hover_glow_tw != null and _hover_glow_tw.is_valid():
			_hover_glow_tw.kill()
		_hover_glow_tw = _hover_glow.create_tween()
		_hover_glow_tw.tween_property(_hover_glow, "modulate", Color(gc.r, gc.g, gc.b, 0.56), 0.16).from(Color(gc.r, gc.g, gc.b, _hover_glow.modulate.a))
	else:
		if _hover_station != id:
			return
		_hover_station = ""
		_style_badge(id, false)
		_tween_shader_hover("")
		_clear_hover_glow()

func _clear_hover() -> void:
	if _hover_station != "":
		_style_badge(_hover_station, false)
		_hover_station = ""
	_tween_shader_hover("")
	_clear_hover_glow()

func _clear_hover_glow() -> void:
	if _hover_glow == null or not is_instance_valid(_hover_glow):
		return
	if _hover_glow_tw != null and _hover_glow_tw.is_valid():
		_hover_glow_tw.kill()
	_hover_glow_tw = _hover_glow.create_tween()
	_hover_glow_tw.tween_property(_hover_glow, "modulate:a", 0.0, 0.18)

# ---------------------------------------------------------------------------
# Chrome (hub logo/settings, close-up back button, hints, toasts, bubbles)
# ---------------------------------------------------------------------------

func _build_chrome() -> void:
	_logo = TextureRect.new()
	_logo.texture = TEX_LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.position = Vector2(12.0, 6.0)
	_logo.size = Vector2(114.0, 64.0)
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo)

	# Sleek Top Tavern Command Dock for clear 1-click navigation alongside world hotspots.
	_nav_bar = PanelContainer.new()
	_nav_bar.name = "TavernQuickNav"
	_nav_bar.position = Vector2(142.0, 12.0)
	_nav_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	var nav_sb := UITheme.make_box_sb(Color(0.055, 0.036, 0.028, 0.90), UITheme.GOLD_BORDER_SUBTLE, 1, 8, 4)
	nav_sb.content_margin_left = 6.0
	nav_sb.content_margin_right = 6.0
	nav_sb.content_margin_top = 4.0
	nav_sb.content_margin_bottom = 4.0
	_nav_bar.add_theme_stylebox_override("panel", nav_sb)
	add_child(_nav_bar)

	var nav_row := HBoxContainer.new()
	nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_row.add_theme_constant_override("separation", 5)
	nav_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nav_bar.add_child(nav_row)

	for id in NAV_ORDER:
		var st: Dictionary = STATIONS[id]
		var is_play: bool = (id == "entrance")
		var btn := Button.new()
		btn.text = str(st.get("nav_label", st["label"]))
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.custom_minimum_size = Vector2(82.0 if is_play else 74.0, 28.0)
		btn.pivot_offset = btn.custom_minimum_size * 0.5
		btn.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		btn.add_theme_font_size_override("font_size", 10)
		btn.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		btn.add_theme_constant_override("outline_size", 3)
		if is_play:
			btn.icon = TEX_SWORDS
			btn.expand_icon = true
			btn.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.86))
			btn.add_theme_color_override("font_pressed_color", UITheme.GOLD_TEXT)
			btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.BURGUNDY_BG, UITheme.GOLD_BORDER_BRIGHT, 2, 5, 4))
			btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.38, 0.10, 0.12, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 5, 4))
			btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.22, 0.06, 0.08, 0.98), UITheme.GOLD_BORDER, 2, 5, 4))
		else:
			btn.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
			btn.add_theme_color_override("font_hover_color", UITheme.GOLD_TEXT)
			btn.add_theme_color_override("font_pressed_color", UITheme.GOLD_TEXT)
			btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 5, 4))
			btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_HOVER, UITheme.GOLD_BORDER_BRIGHT, 1, 5, 4))
			btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER, 1, 5, 4))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var sid: String = id
		btn.mouse_entered.connect(func(): _set_hover_station(sid, true))
		btn.mouse_exited.connect(func(): _set_hover_station(sid, false))
		btn.pressed.connect(func():
			if not _can_use_hub():
				return
			AudioManager.play("ui_click", 0.05, -4.0)
			station_activated.emit(sid)
		)
		nav_row.add_child(btn)
		_nav_buttons[sid] = btn

	_nav_bar.reset_size()
	_nav_bar.position.x = 136.0 + (756.0 - _nav_bar.size.x) * 0.5

	_settings_btn = Button.new()
	_settings_btn.name = "SettingsButton"
	_settings_btn.text = ""
	_settings_btn.position = Vector2(906.0, 8.0)
	_settings_btn.size = Vector2(46.0, 46.0)
	_settings_btn.pivot_offset = Vector2(23.0, 23.0)
	_settings_btn.focus_mode = Control.FOCUS_NONE
	_settings_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_settings_btn.tooltip_text = "Settings (Esc)"
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_settings_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var icon := TextureRect.new()
	icon.texture = TEX_SETTINGS_BTN
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2.ZERO
	icon.size = Vector2(46.0, 46.0)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings_btn.add_child(icon)
	_settings_btn.mouse_entered.connect(func():
		if not _can_use_hub():
			return
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _settings_btn.create_tween()
		tw.tween_property(_settings_btn, "scale", Vector2(1.08, 1.08), 0.12)
	)
	_settings_btn.mouse_exited.connect(func():
		var tw := _settings_btn.create_tween()
		tw.tween_property(_settings_btn, "scale", Vector2.ONE, 0.12)
	)
	_settings_btn.pressed.connect(func():
		if not _can_use_hub():
			return
		station_activated.emit("settings")
	)
	add_child(_settings_btn)

func _build_closeup_chrome() -> void:
	_back_btn = Button.new()
	_back_btn.name = "TavernBackButton"
	_back_btn.text = ""
	_back_btn.icon = UITheme.TEX_CLOSE_BTN
	_back_btn.expand_icon = true
	_back_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_back_btn.position = Vector2(10.0, 8.0)
	_back_btn.size = Vector2(48.0, 48.0)
	_back_btn.pivot_offset = Vector2(24.0, 24.0)
	_back_btn.focus_mode = Control.FOCUS_NONE
	_back_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_back_btn.tooltip_text = "Return to tavern (Esc)"
	_back_btn.visible = false
	_back_btn.modulate.a = 0.0
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_back_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_back_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2(1.09, 1.09), 0.12)
	)
	_back_btn.mouse_exited.connect(func():
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2.ONE, 0.12)
	)
	_back_btn.button_down.connect(func():
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2(0.93, 0.93), 0.06)
	)
	_back_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		back_requested.emit()
	)
	add_child(_back_btn)

	# Hint plaque shown in close-up views that have no interface panel.
	_hint_panel = PanelContainer.new()
	_hint_panel.visible = false
	_hint_panel.z_index = 55
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.032, 0.024, 0.92), UITheme.GOLD_BORDER, 2, 8, 12))
	add_child(_hint_panel)

	var hint_box := VBoxContainer.new()
	hint_box.add_theme_constant_override("separation", 3)
	hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(hint_box)

	_hint_title = Label.new()
	_hint_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_hint_title.add_theme_font_size_override("font_size", 12)
	_hint_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_hint_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_box.add_child(_hint_title)

	_hint_body = Label.new()
	_hint_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_body.add_theme_font_override("font", UITheme.FONT_BODY)
	_hint_body.add_theme_font_size_override("font_size", 12)
	_hint_body.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_hint_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_box.add_child(_hint_body)

func _hide_hint() -> void:
	if _hint_panel == null or not is_instance_valid(_hint_panel):
		return
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	if _hint_panel.visible:
		_hint_tw = create_tween()
		_hint_tw.tween_property(_hint_panel, "modulate:a", 0.0, 0.14)
		_hint_tw.tween_callback(func():
			if is_instance_valid(_hint_panel):
				_hint_panel.visible = false
		)

func _tween_badges(target_a: float, dur: float, delay: float = 0.0) -> void:
	if _badges_tw != null and _badges_tw.is_valid():
		_badges_tw.kill()
	_badges_tw = create_tween()
	if delay > 0.0:
		_badges_tw.tween_interval(delay)
	_badges_tw.tween_property(_badges_layer, "modulate:a", target_a, dur).from(_badges_layer.modulate.a)

func _tween_hub_chrome(show_hub: bool) -> void:
	if _chrome_tw != null and _chrome_tw.is_valid():
		_chrome_tw.kill()
	_chrome_tw = create_tween().set_parallel(true)
	_chrome_tw.tween_property(_logo, "modulate:a", 1.0 if show_hub else 0.0, 0.2)
	_chrome_tw.tween_property(_nav_bar, "modulate:a", 1.0 if show_hub else 0.0, 0.2)
	_chrome_tw.tween_property(_settings_btn, "modulate:a", 1.0 if show_hub else 0.0, 0.2)
	_chrome_tw.chain().tween_callback(func():
		if is_instance_valid(_logo):
			_logo.visible = show_hub
		if is_instance_valid(_nav_bar):
			_nav_bar.visible = show_hub
		if is_instance_valid(_settings_btn):
			_settings_btn.visible = show_hub
			_settings_btn.mouse_filter = Control.MOUSE_FILTER_STOP if show_hub else Control.MOUSE_FILTER_IGNORE
	)
	if show_hub:
		_logo.visible = true
		_nav_bar.visible = true
		_settings_btn.visible = true
		_settings_btn.mouse_filter = Control.MOUSE_FILTER_STOP

func _tween_back_button(show_btn: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	if _back_tw != null and _back_tw.is_valid():
		_back_tw.kill()
	if show_btn:
		_back_btn.visible = true
		_back_btn.modulate.a = 0.0
		_back_btn.scale = Vector2(0.82, 0.82)
		_back_tw = create_tween().set_parallel(true)
		_back_tw.tween_property(_back_btn, "modulate:a", 1.0, 0.18)
		_back_tw.tween_property(_back_btn, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_back_tw = create_tween().set_parallel(true)
		_back_tw.tween_property(_back_btn, "modulate:a", 0.0, 0.14)
		_back_tw.tween_property(_back_btn, "scale", Vector2(0.86, 0.86), 0.14)
		_back_tw.chain().tween_callback(func():
			if is_instance_valid(_back_btn):
				_back_btn.visible = false
		)

func _tween_shade(v: float) -> void:
	if _shade_overlay == null or not is_instance_valid(_shade_overlay):
		return
	if v > 0.01:
		_shade_overlay.visible = true
	var tw := _shade_overlay.create_tween()
	tw.tween_property(_shade_overlay, "modulate:a", v, 0.4)
	if v <= 0.01:
		tw.tween_callback(func():
			if is_instance_valid(_shade_overlay):
				_shade_overlay.visible = false
		)

func _build_feedback_popups() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.z_index = 70
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.position = Vector2(240.0, 472.0)
	_toast_panel.custom_minimum_size = Vector2(420.0, 32.0)
	var toast_sb := UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 2, 7, 8)
	_toast_panel.add_theme_stylebox_override("panel", toast_sb)
	add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_override("font", UITheme.FONT_BODY)
	_toast_label.add_theme_font_size_override("font_size", 11)
	_toast_label.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast_label)

	_speech_panel = PanelContainer.new()
	_speech_panel.visible = false
	_speech_panel.z_index = 75
	_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var speech_sb := UITheme.make_box_sb(Color(0.95, 0.89, 0.74, 0.96), UITheme.GOLD_BORDER, 1, 6, 6)
	_speech_panel.add_theme_stylebox_override("panel", speech_sb)
	add_child(_speech_panel)

	_speech_label = Label.new()
	_speech_label.add_theme_font_override("font", UITheme.FONT_BODY)
	_speech_label.add_theme_font_size_override("font_size", 10)
	_speech_label.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	_speech_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech_panel.add_child(_speech_label)

	# "NOT ME!" pop that flies up from the merchant's head during his denial.
	_merchant_pop = Label.new()
	_merchant_pop.text = "NOT ME!"
	_merchant_pop.position = Vector2.ZERO
	_merchant_pop.size = Vector2(180.0, 28.0)
	_merchant_pop.pivot_offset = Vector2(90.0, 14.0)
	_merchant_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_merchant_pop.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_merchant_pop.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_merchant_pop.add_theme_font_size_override("font_size", 16)
	_merchant_pop.add_theme_color_override("font_color", Color(1.0, 0.93, 0.62))
	_merchant_pop.add_theme_color_override("font_outline_color", Color(0.10, 0.03, 0.18))
	_merchant_pop.add_theme_constant_override("outline_size", 6)
	_merchant_pop.modulate.a = 0.0
	_merchant_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merchant_pop.z_index = 80
	add_child(_merchant_pop)

func _show_merchant_pop(text: String) -> void:
	if _merchant_pop == null or not is_instance_valid(_merchant_pop):
		return
	if _merchant_pop_tw != null and _merchant_pop_tw.is_valid():
		_merchant_pop_tw.kill()
	_merchant_pop.text = text
	_merchant_pop.modulate.a = 0.0
	_merchant_pop.scale = Vector2(0.6, 0.6)
	_merchant_pop_rise = 0.0
	_merchant_pop_a = 0.0
	_merchant_pop.position = _screen_of(MERCHANT_HEAD_WORLD) - Vector2(_merchant_pop.size.x * 0.5, 44.0)
	_merchant_pop_tw = _merchant_pop.create_tween()
	_merchant_pop_tw.set_parallel(true)
	_merchant_pop_tw.tween_method(func(v: float) -> void:
		_merchant_pop_a = v
		if is_instance_valid(_merchant_pop):
			_merchant_pop.modulate.a = v
	, 0.0, 1.0, 0.10)
	_merchant_pop_tw.tween_property(_merchant_pop, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_merchant_pop_tw.tween_method(func(v: float) -> void:
		_merchant_pop_rise = v
	, 0.0, 16.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_merchant_pop_tw.chain().tween_interval(0.62)
	_merchant_pop_tw.chain().tween_method(func(v: float) -> void:
		_merchant_pop_a = v
		if is_instance_valid(_merchant_pop):
			_merchant_pop.modulate.a = v
	, 1.0, 0.0, 0.24)

func _show_speech_bubble(world_anchor: Vector2, text: String) -> void:
	if _speech_panel == null or _speech_label == null:
		return
	_speech_label.text = text
	_speech_panel.visible = true
	_speech_panel.reset_size()
	var sp := _screen_of(world_anchor)
	var px: float = clampf(sp.x - _speech_panel.size.x * 0.5, 12.0, 948.0 - _speech_panel.size.x)
	var py: float = clampf(sp.y - _speech_panel.size.y, 12.0, 480.0)
	_speech_panel.position = Vector2(px, py)
	_speech_panel.modulate.a = 0.0
	if _speech_tween != null and _speech_tween.is_valid():
		_speech_tween.kill()
	_speech_tween = create_tween()
	_speech_tween.tween_property(_speech_panel, "modulate:a", 1.0, 0.14)
	_speech_tween.tween_interval(2.0)
	_speech_tween.tween_property(_speech_panel, "modulate:a", 0.0, 0.25)
	_speech_tween.tween_callback(func():
		if is_instance_valid(_speech_panel):
			_speech_panel.visible = false
	)
