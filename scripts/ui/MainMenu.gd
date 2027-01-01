# res://scripts/ui/MainMenu.gd
extends Control

const TEX_LOGO: Texture2D = preload("res://assets/sprites/HUD/royalsquadlogo_clean.png")
const TEX_CLOSE := preload("res://assets/sprites/ui/medieval_close_btn.png")
const TEX_BOOKMARK_TAB := preload("res://assets/sprites/ui/codex_sheet/bookmark_tab.png")
const TEX_DIVIDER := preload("res://assets/sprites/ui/codex_sheet/divider.png")
const TEX_MODE_NORMAL_BG := preload("res://assets/sprites/ui/menu/mode_normal_bg.jpg")
const TEX_MODE_INFINITY_BG := preload("res://assets/sprites/ui/menu/mode_infinity_bg.jpg")
const TEX_MODE_TOWER_BG := preload("res://assets/sprites/ui/menu/mode_tower_bg.jpg")
const TEX_PARCHMENT_MED := preload("res://assets/sprites/ui/codex_sheet/parchment_medium.png")
const TEX_RIBBON_GOLD := preload("res://assets/sprites/ui/codex_sheet/ribbon_gold.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_COIN_EATER_CLOSED := preload("res://assets/sprites/shop/coin_eater_closed.png")
const TEX_COIN_EATER_OPEN := preload("res://assets/sprites/shop/coin_eater_open.png")
const TEX_BANNER_SMALL := preload("res://assets/sprites/ui/codex_sheet/banner_small.png")
const TEX_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const TEX_GUIDE_SCREENSHOT := preload("res://assets/sprites/ui/menu/game_screen_guide.jpg")
const TEX_EXTERIOR_BG := preload("res://assets/sprites/ui/tavern/tavern_exterior_bg.png")
const SHADER_TITLE_DOOR := preload("res://shaders/title_door_arch.gdshader")
# Position of the wooden door leaf inside tavern_exterior_bg.png (1344x756 source pixels).
const TITLE_DOOR_SRC_RECT := Rect2(625.0, 418.0, 95.0, 171.0)
const TITLE_DOOR_SCALE := 960.0 / 1344.0
const TITLE_DOOR_GLOW_CENTER := Vector2(480.4, 359.3)

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const FONT_PIXEL := UITheme.FONT_DISPLAY
const FONT_CODEX := UITheme.FONT_BODY
const SettingsPanelScript := preload("res://scripts/ui/SettingsPanel.gd")
const TavernHubScript := preload("res://scripts/ui/TavernHub.gd")
const TavernOverlaysScript := preload("res://scripts/ui/TavernOverlays.gd")
const ShopPanelScript := preload("res://scripts/ui/ShopPanel.gd")
const BlacksmithWindowScript := preload("res://scripts/ui/BlacksmithWindow.gd")
const CardArchiveWindowScript := preload("res://scripts/ui/CardArchiveWindow.gd")
const ProfileDossierWindowScript := preload("res://scripts/ui/ProfileDossierWindow.gd")
const RelicVaultWindowScript := preload("res://scripts/ui/RelicVaultWindow.gd")
const RelicCatalogScript := preload("res://scripts/data/RelicCatalog.gd")
const GuildFutureStationWindowScript := preload("res://scripts/ui/GuildFutureStationWindow.gd")
const MailboxWindowScript := preload("res://scripts/ui/MailboxWindow.gd")

const COLOR_GOLD := UITheme.GOLD_TEXT
const COLOR_TEXT := UITheme.CREAM_TEXT
const COLOR_BOOK_HEAD := UITheme.PARCHMENT_INK_HEAD
const COLOR_BOOK_ARCANE := UITheme.PURPLE_INK
const COLOR_BOOK_INK := UITheme.PARCHMENT_INK
const COLOR_BOOK_SUB := UITheme.PARCHMENT_INK_DIM

const DIFFICULTIES := [
	{"id": "easy", "label": "EASY", "scale": "0.80x"},
	{"id": "normal", "label": "NORMAL", "scale": "1.00x"},
	{"id": "hard", "label": "HARD", "scale": "1.35x"},
]

# Guide book uses the physical open medieval book centered over the dimmed tavern.
const BOOK_FRAME_PATH_FMT := "res://assets/sprites/HUD/book/open/frames/open_%02d.png"
const BOOK_FRAME_COUNT := 16
const GUIDE_BOOK_SCALE := 1.25
const GUIDE_BOOK_REST_SCALE := 1.0
const GUIDE_BOOK_POS := Vector2(172.5, 80.0)
const GUIDE_BOOK_SIZE := Vector2(492.0, 336.0) * GUIDE_BOOK_SCALE
const GUIDE_SLIDE_DISTANCE := 0.0
const GUIDE_TAB_W := 94.0
const GUIDE_TAB_H := 34.0
const GUIDE_TAB_GAP := 6.0
const GUIDE_TAB_Y := 14.0
const GUIDE_TAB_HIDDEN_OFFSET := 38.0
const GUIDE_TAB_LABELS := ["HOW TO PLAY", "CARDS", "BESTIARY", "RELICS", "ARENA HUD"]

const LOADING_BAR_W := 432.0
const LOADING_MIN_SHOW := 0.9
const LOADING_TIPS := [
	"Matching suits and ranks trigger Royal Fusion.",
	"Drag cards onto the 5 arena pedestals to summon units.",
	"Press the START WAVE orb when your squad is ready.",
	"Spend gold on cards (10 G) and Merchant Relics (from 160 G) between waves.",
	"Only one troop can stand on a pedestal at a time.",
	"In Protect Tower, guard the Royal Tower for 10 waves.",
]

const EMPORIUM_CATEGORIES := [
	{
		"id": "relics",
		"label": "RELICS (15)",
		"greeting": "Unlock permanent Relic Vault treasures with Forge Shards! (Sun Joker offers run relics between waves.)",
	},
	{
		"id": "champions",
		"label": "MERGED CARDS",
		"greeting": "Buy a random discovered Merged Champion (up to Epic) directly with Shards! You may bring 1 per run.",
	},
	{
		"id": "deposit",
		"label": "COIN BANK",
		"greeting": "Feed Treasury Gold into the Coin-Eating Automaton! Max 1000 G for next run (+10% fee per 100 G).",
	},
]

const MOON_JOKER_DENIALS := [
	"Moon Joker? Arcane wildcard, very handsome... Never heard of him.",
	"That card is my cousin, Lunar Jester. We are estranged.",
	"Me, in a blue hat? Preposterous. This hat is midnight velvet. Probably.",
	"I was nowhere near that card. I was... buying milk. All month.",
	"That art is 64 pixels tall. I am clearly at least six feet.",
	"If I were the Moon Joker, would I showcase his card? ...Do not answer that.",
]
const MOON_JOKER_POPS := ["NOT ME!", "WHO, ME?", "NEVER MET HIM!"]

const STATION_VIEWS := {
	"entrance": TowerView.CARDS,
	"merchant": TowerView.SHOP,
	"blacksmith": TowerView.BLACKSMITH,
	"card_table": TowerView.CARD_TABLE,
	"guide_book": TowerView.BOOK,
	"notice_board": TowerView.NOTICE_BOARD,
	"fireplace": TowerView.HEARTH,
	"profile": TowerView.PROFILE,
	"relic_vault": TowerView.RELIC_VAULT,
	"ranking_board": TowerView.FUTURE_STATION,
	"skin_shop": TowerView.FUTURE_STATION,
	"multiplayer_door": TowerView.FUTURE_STATION,
}

enum TowerView {
	HUB,
	BOOK,
	CARDS,
	SHOP,
	BLACKSMITH,
	CARD_TABLE,
	NOTICE_BOARD,
	HEARTH,
	PROFILE,
	RELIC_VAULT,
	FUTURE_STATION,
	MAILBOX,
}

var _view: TowerView = TowerView.HUB
var _is_transitioning: bool = false

var _settings_panel: Control
var _tavern_hub: TavernHub
var _blacksmith_panel: Control
var _card_table_panel: Control
var _profile_panel: Control
var _notice_board_panel: Control
var _hearth_panel: Control
var _relic_vault_panel: RelicVaultWindow
var _future_station_panel: GuildFutureStationWindow
var _mailbox_panel: MailboxWindow
var _relic_prep_slots: Array[Dictionary] = []
var _merged_prep_slot: Dictionary = {}
var _merged_picker_overlay: Control
var _merged_picker_list: VBoxContainer
var _banked_gold_badge: Label
var _relic_prep_btn: Button
var _relic_prep_summary_lbl: Label
var _tower_hub_root: Control
var _book_overlay: Control
var _cards_overlay: Control
var _shop_overlay: Control
var _shop_panel: Control
var _shop_dialogue_panel: PanelContainer
var _shop_dialogue_lbl: Label
var _shop_dialogue_tw: Tween
var _shop_cat_idx: int = 0
var _shop_selected_idx: int = -1
var _shop_tab_buttons: Array[Button] = []
var _shop_scroll: ScrollContainer
var _shop_grid: GridContainer
var _shop_cards: Array[Panel] = []
var _shop_deny_idx: int = 0
var _shop_currency_ico: TextureRect
var _shop_treasury_lbl: Label
var _shop_buy_btn: Button
var _shop_vault_btn: Button
var _shop_foot_lbl: Label
var _shop_empty_lbl: Label
var _coin_machine_view: Control
var _coin_machine_sprite: TextureRect
var _coin_machine_banked_lbl: Label
var _coin_machine_bar_fill: ColorRect
var _coin_machine_cost_lbl: Label
var _coin_machine_amt_btns: Array[Button] = []
var _coin_machine_fx_layer: Control
var _coin_machine_chomp_tw: Tween
var _deposit_selected_amt: int = 100
var _cards_window: Panel
var _guide_relics_scroll: ScrollContainer
var _book_prev_btn: Button
var _book_next_btn: Button

# Book state
var _book_frame_textures: Array[Texture2D] = []
var _book_wrap: Control
var _book_sprite: TextureRect
var _book_content_root: Control
var _book_tab_buttons: Array[Button] = []
var _book_pages: Array[Control] = []
var _book_page_idx: int = 0
var _book_anim_tween: Tween
var _book_slide_tween: Tween
var _book_tabs_tween: Tween
var _book_tabs_progress: float = 0.0
var _book_close_frames: Array[Texture2D] = []
var _guide_flip_frames: Array[Texture2D] = []
var _book_flip_overlay: TextureRect
var _book_flip_tween: Tween
var _book_flip_active: bool = false
var _book_closing: bool = false
var _guide_pending_page: int = -1
var _guide_swap_done: bool = false
var _guide_dragging: bool = false
var _guide_drag_dir: int = 0
var _guide_drag_start_x: float = 0.0
var _guide_drag_progress: float = 0.0
var _guide_cards_scroll: ScrollContainer

# Mode cards state
var _mode_cards: Array[Control] = []
var _mode_save_controls := {}
var _overwrite_overlay: Control
var _overwrite_body_lbl: Label
var _pending_overwrite_mode: String = ""
var _pending_overwrite_card: Control = null
var _diff_buttons := {}
var _diff_scale_lbl: Label
var _mode_zoom_veil: ColorRect
var _loading_root: Control
var _loading_bg: TextureRect
var _loading_mode_lbl: Label
var _loading_status_lbl: Label
var _loading_tip_lbl: Label
var _loading_bar_fill: ColorRect
var _loading_bar_shine: ColorRect
var _loading_bar_edge: ColorRect
var _loading_pct_lbl: Label
var _loading_shown: float = 0.0
var _loading_bg_tween: Tween

# Press-to-Start tavern exterior title state
static var _entered_tavern_once: bool = false
var _title_overlay: Control
var _title_scene_wrap: Control
var _title_logo: TextureRect
var _title_prompt_panel: PanelContainer
var _title_logo_float: Tween
var _title_prompt_pulse: Tween
var _title_door_glow: TextureRect
var _title_door_bloom: TextureRect
var _title_door_light: TextureRect
var _title_door_leaf: TextureRect
var _title_door_leaf_mat: ShaderMaterial
var _title_veil: ColorRect
var _title_active: bool = false
var _title_entering: bool = false

func _ready() -> void:
	var all_args := " ".join(OS.get_cmdline_args()) + " " + " ".join(OS.get_cmdline_user_args())
	if "--suit=" in all_args:
		get_tree().change_scene_to_file.call_deferred("res://scenes/arena/main_arena.tscn")
		return

	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioManager.set_music_mode("prep")
	AudioManager.set_ambient_mode("menu")
	if GameConfig != null:
		GameConfig.apply_pending_local_grant()

	_settings_panel = SettingsPanelScript.new()
	_settings_panel.visible = false
	_settings_panel.z_index = 125
	_settings_panel.quit_game_requested.connect(_on_exit_pressed)
	_settings_panel.settings_closed.connect(_on_settings_closed)
	add_child(_settings_panel)

	_build_tower_hub()
	_build_book_overlay()
	_build_cards_overlay()
	_build_shop_overlay()

	_blacksmith_panel = BlacksmithWindowScript.new()
	_blacksmith_panel.closed.connect(_on_tavern_subpanel_closed)
	add_child(_blacksmith_panel)

	_card_table_panel = CardArchiveWindowScript.new()
	_card_table_panel.closed.connect(_on_tavern_subpanel_closed)
	add_child(_card_table_panel)

	_profile_panel = ProfileDossierWindowScript.new()
	_profile_panel.closed.connect(_on_tavern_subpanel_closed)
	add_child(_profile_panel)

	_notice_board_panel = TavernOverlaysScript.NoticeBoardPanel.new()
	_notice_board_panel.closed.connect(_on_tavern_subpanel_closed)
	add_child(_notice_board_panel)

	_hearth_panel = TavernOverlaysScript.HearthPanel.new()
	_hearth_panel.closed.connect(_on_tavern_subpanel_closed)
	_hearth_panel.quote_requested.connect(_tavern_hub.play_character_quote)
	add_child(_hearth_panel)

	_relic_vault_panel = RelicVaultWindowScript.new()
	_relic_vault_panel.closed.connect(_on_relic_vault_closed)
	_relic_vault_panel.preparation_confirmed.connect(_on_relic_vault_prepared)
	add_child(_relic_vault_panel)
	_relic_vault_panel.z_index = 120

	_future_station_panel = GuildFutureStationWindowScript.new()
	_future_station_panel.closed.connect(_on_future_station_closed)
	add_child(_future_station_panel)
	_future_station_panel.z_index = 120

	_mailbox_panel = MailboxWindowScript.new()
	_mailbox_panel.closed.connect(_on_mailbox_closed)
	_mailbox_panel.box_claimed.connect(_on_mail_box_claimed)
	add_child(_mailbox_panel)
	_mailbox_panel.z_index = 122

	_view = TowerView.HUB
	_tower_hub_root.visible = true
	if not _entered_tavern_once:
		_tower_hub_root.modulate.a = 1.0
		_build_title_overlay()
	else:
		_tower_hub_root.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_tower_hub_root, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _make_soft_glow_tex() -> Texture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.38, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 0.90, 0.72, 0.35),
		Color(1.0, 0.75, 0.45, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	return tex

func _vp_size() -> Vector2:
	var vp := get_viewport_rect().size
	return vp if (vp.x > 0.0 and vp.y > 0.0) else Vector2(960.0, 540.0)


func _build_title_overlay() -> void:
	_title_active = true
	_title_entering = false
	_title_overlay = Control.new()
	_title_overlay.name = "PressToStartOverlay"
	_title_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title_overlay.z_index = 135
	_title_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_title_overlay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_title_overlay.gui_input.connect(func(ev: InputEvent):
		if not _title_active or _title_entering:
			return
		var clicked: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if clicked:
			_enter_tavern_from_title()
	)
	add_child(_title_overlay)

	var vp_s := _vp_size()
	var title_cov := maxf(vp_s.x / 960.0, vp_s.y / 540.0)
	_title_scene_wrap = Control.new()
	_title_scene_wrap.position = (vp_s - Vector2(960.0, 540.0)) * 0.5
	_title_scene_wrap.size = Vector2(960.0, 540.0)
	_title_scene_wrap.pivot_offset = Vector2(480.0, 270.0)
	_title_scene_wrap.scale = Vector2(title_cov, title_cov)
	_title_scene_wrap.set_meta("_rest_scale", title_cov)
	_title_scene_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_overlay.add_child(_title_scene_wrap)

	var ext_bg := TextureRect.new()
	ext_bg.texture = TEX_EXTERIOR_BG
	ext_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ext_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ext_bg.position = Vector2.ZERO
	ext_bg.size = Vector2(960.0, 540.0)
	ext_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ext_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_scene_wrap.add_child(ext_bg)

	# Animated tavern door: warm interior light behind a door leaf cut from the same painting.
	var door_rect := Rect2(TITLE_DOOR_SRC_RECT.position * TITLE_DOOR_SCALE, TITLE_DOOR_SRC_RECT.size * TITLE_DOOR_SCALE)
	var door_arc_r: float = door_rect.size.x * 0.5
	var door_light_grad := Gradient.new()
	door_light_grad.offsets = PackedFloat32Array([0.0, 0.42, 0.78, 1.0])
	door_light_grad.colors = PackedColorArray([
		Color(0.32, 0.18, 0.09, 1.0),
		Color(0.18, 0.095, 0.048, 1.0),
		Color(0.08, 0.042, 0.024, 1.0),
		Color(0.035, 0.020, 0.014, 1.0),
	])
	var door_light_tex := GradientTexture2D.new()
	door_light_tex.gradient = door_light_grad
	door_light_tex.fill = GradientTexture2D.FILL_RADIAL
	door_light_tex.fill_from = Vector2(0.5, 0.54)
	door_light_tex.fill_to = Vector2(1.12, 0.54)
	door_light_tex.width = 96
	door_light_tex.height = 160
	_title_door_light = TextureRect.new()
	_title_door_light.texture = door_light_tex
	_title_door_light.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_door_light.stretch_mode = TextureRect.STRETCH_SCALE
	_title_door_light.position = door_rect.position
	_title_door_light.size = door_rect.size
	_title_door_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_door_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var door_light_mat := ShaderMaterial.new()
	door_light_mat.shader = SHADER_TITLE_DOOR
	door_light_mat.set_shader_parameter("rect_size", door_rect.size)
	door_light_mat.set_shader_parameter("arc_radius", door_arc_r)
	door_light_mat.set_shader_parameter("leaf_perspective", 0.0)
	door_light_mat.set_shader_parameter("leaf_far_darken", 0.0)
	door_light_mat.set_shader_parameter("open_amount", 0.0)
	_title_door_light.material = door_light_mat
	_title_scene_wrap.add_child(_title_door_light)

	var door_leaf_atlas := AtlasTexture.new()
	door_leaf_atlas.atlas = TEX_EXTERIOR_BG
	door_leaf_atlas.region = TITLE_DOOR_SRC_RECT
	door_leaf_atlas.filter_clip = true
	_title_door_leaf = TextureRect.new()
	_title_door_leaf.texture = door_leaf_atlas
	_title_door_leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_door_leaf.stretch_mode = TextureRect.STRETCH_SCALE
	_title_door_leaf.position = door_rect.position
	_title_door_leaf.size = door_rect.size
	_title_door_leaf.pivot_offset = Vector2.ZERO
	_title_door_leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_door_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_door_leaf_mat = ShaderMaterial.new()
	_title_door_leaf_mat.shader = SHADER_TITLE_DOOR
	_title_door_leaf_mat.set_shader_parameter("rect_size", door_rect.size)
	_title_door_leaf_mat.set_shader_parameter("arc_radius", door_arc_r)
	_title_door_leaf_mat.set_shader_parameter("leaf_perspective", 0.13)
	_title_door_leaf_mat.set_shader_parameter("leaf_far_darken", 0.55)
	_title_door_leaf_mat.set_shader_parameter("open_amount", 0.0)
	_title_door_leaf.material = _title_door_leaf_mat
	_title_scene_wrap.add_child(_title_door_leaf)

	var glow_tex := _make_soft_glow_tex()
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	# Warm lantern & leaded-glass window glow pools over the cozy exterior.
	var pools := [
		{"pos": Vector2(314.0, 312.0), "r": 76.0, "col": Color(1.0, 0.72, 0.30, 0.16), "dur": 1.8},
		{"pos": Vector2(646.0, 312.0), "r": 76.0, "col": Color(1.0, 0.72, 0.30, 0.16), "dur": 2.1},
		{"pos": Vector2(384.0, 294.0), "r": 46.0, "col": Color(1.0, 0.80, 0.36, 0.22), "dur": 1.25},
		{"pos": Vector2(576.0, 294.0), "r": 46.0, "col": Color(1.0, 0.80, 0.36, 0.22), "dur": 1.35},
	]
	for pl in pools:
		var g := TextureRect.new()
		g.texture = glow_tex
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.stretch_mode = TextureRect.STRETCH_SCALE
		var r: float = float(pl["r"])
		var p: Vector2 = pl["pos"]
		var c: Color = pl["col"]
		g.position = p - Vector2(r, r)
		g.size = Vector2(r * 2.0, r * 2.0)
		g.modulate = c
		g.material = add_mat
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_title_scene_wrap.add_child(g)
		var ptw := g.create_tween().set_loops()
		ptw.tween_property(g, "modulate:a", c.a * 1.28, float(pl["dur"])).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		ptw.tween_property(g, "modulate:a", c.a * 0.76, float(pl["dur"])).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_title_door_glow = TextureRect.new()
	_title_door_glow.texture = glow_tex
	_title_door_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_door_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_title_door_glow.position = Vector2(480.0 - 115.0, 355.0 - 115.0)
	_title_door_glow.size = Vector2(230.0, 230.0)
	_title_door_glow.modulate = Color(1.0, 0.78, 0.38, 0.14)
	_title_door_glow.material = add_mat
	_title_door_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_scene_wrap.add_child(_title_door_glow)

	# Bigger warm bloom that swells out of the doorway while the door opens.
	_title_door_bloom = TextureRect.new()
	_title_door_bloom.texture = glow_tex
	_title_door_bloom.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_door_bloom.stretch_mode = TextureRect.STRETCH_SCALE
	_title_door_bloom.position = TITLE_DOOR_GLOW_CENTER - Vector2(170.0, 170.0)
	_title_door_bloom.size = Vector2(340.0, 340.0)
	_title_door_bloom.modulate = Color(1.0, 0.82, 0.46, 0.0)
	_title_door_bloom.material = add_mat
	_title_door_bloom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_scene_wrap.add_child(_title_door_bloom)

	# Drifting golden fireflies in the evening courtyard.
	var fireflies := CPUParticles2D.new()
	fireflies.texture = glow_tex
	fireflies.position = Vector2(480.0, 350.0)
	fireflies.amount = 20
	fireflies.lifetime = 3.8
	fireflies.preprocess = 2.4
	fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fireflies.emission_rect_extents = Vector2(420.0, 150.0)
	fireflies.direction = Vector2(0.0, -1.0)
	fireflies.spread = 85.0
	fireflies.gravity = Vector2(0.0, -4.0)
	fireflies.initial_velocity_min = 4.0
	fireflies.initial_velocity_max = 12.0
	fireflies.scale_amount_min = 0.05
	fireflies.scale_amount_max = 0.13
	var ff_ramp := Gradient.new()
	ff_ramp.set_color(0, Color(1.0, 0.86, 0.45, 0.0))
	ff_ramp.add_point(0.28, Color(1.0, 0.88, 0.48, 0.65))
	ff_ramp.add_point(0.74, Color(1.0, 0.78, 0.38, 0.48))
	ff_ramp.set_color(ff_ramp.get_point_count() - 1, Color(1.0, 0.75, 0.35, 0.0))
	fireflies.color_ramp = ff_ramp
	_title_scene_wrap.add_child(fireflies)

	# Warm bottom gradient so the Press-to-Start plaque stands out against the cobblestones.
	var vp_t := _vp_size()
	var bottom_scrim := _make_vertical_gradient_rect([
		[0.0, Color(0.05, 0.03, 0.02, 0.0)],
		[0.55, Color(0.05, 0.03, 0.02, 0.45)],
		[1.0, Color(0.04, 0.025, 0.015, 0.84)],
	], Vector2(0.0, vp_t.y - 150.0), Vector2(vp_t.x, 150.0))
	_title_overlay.add_child(bottom_scrim)

	# Soft twilight halo behind the RoyalSquad logo on top.
	var logo_aura := TextureRect.new()
	logo_aura.texture = glow_tex
	logo_aura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_aura.stretch_mode = TextureRect.STRETCH_SCALE
	logo_aura.position = Vector2(vp_t.x * 0.5 - 200.0, 84.0 - 90.0)
	logo_aura.size = Vector2(400.0, 180.0)
	logo_aura.modulate = Color(1.0, 0.82, 0.44, 0.14)
	logo_aura.material = add_mat
	logo_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_overlay.add_child(logo_aura)

	_title_logo = TextureRect.new()
	_title_logo.texture = TEX_LOGO
	_title_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title_logo.position = Vector2((vp_t.x - 290.0) * 0.5, 10.0)
	_title_logo.size = Vector2(290.0, 152.0)
	_title_logo.pivot_offset = Vector2(145.0, 76.0)
	_title_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_overlay.add_child(_title_logo)

	_title_logo_float = _title_logo.create_tween().set_loops()
	_title_logo_float.tween_property(_title_logo, "position:y", 15.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_title_logo_float.tween_property(_title_logo, "position:y", 10.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Borderless floating medieval Press-to-Start text centered at bottom.
	_title_prompt_panel = PanelContainer.new()
	_title_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_prompt_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_title_overlay.add_child(_title_prompt_panel)

	var p_vbox := VBoxContainer.new()
	p_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	p_vbox.add_theme_constant_override("separation", 3)
	p_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_prompt_panel.add_child(p_vbox)

	var p_row := HBoxContainer.new()
	p_row.alignment = BoxContainer.ALIGNMENT_CENTER
	p_row.add_theme_constant_override("separation", 10)
	p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_vbox.add_child(p_row)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	for side in range(2):
		if side == 1:
			var p_lbl := Label.new()
			p_lbl.text = "PRESS TO START"
			p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p_lbl.add_theme_font_override("font", FONT_PIXEL)
			p_lbl.add_theme_font_size_override("font_size", 21 if is_mob else 16)
			p_lbl.add_theme_color_override("font_color", COLOR_GOLD)
			p_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
			p_lbl.add_theme_constant_override("outline_size", 5)
			p_lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.005, 0.94))
			p_lbl.add_theme_constant_override("shadow_offset_x", 0)
			p_lbl.add_theme_constant_override("shadow_offset_y", 2)
			p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p_row.add_child(p_lbl)
		var sw := TextureRect.new()
		sw.texture = TEX_SWORDS
		sw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sw.custom_minimum_size = Vector2(20.0, 20.0) if is_mob else Vector2(16.0, 16.0)
		sw.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(sw)

	var p_sub := Label.new()
	p_sub.text = "TAP ANYWHERE TO ENTER THE TAVERN" if is_mob else "CLICK OR PRESS ANY KEY TO ENTER THE TAVERN"
	p_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_sub.add_theme_font_override("font", FONT_CODEX)
	p_sub.add_theme_font_size_override("font_size", 13 if is_mob else 10)
	p_sub.add_theme_color_override("font_color", COLOR_TEXT)
	p_sub.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	p_sub.add_theme_constant_override("outline_size", 4)
	p_sub.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.005, 0.90))
	p_sub.add_theme_constant_override("shadow_offset_x", 0)
	p_sub.add_theme_constant_override("shadow_offset_y", 1)
	p_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_vbox.add_child(p_sub)

	var vp_p := _vp_size()
	_title_prompt_panel.reset_size()
	_title_prompt_panel.position = Vector2((vp_p.x - _title_prompt_panel.size.x) * 0.5, vp_p.y - 82.0)
	_title_prompt_panel.pivot_offset = _title_prompt_panel.size * 0.5

	_title_prompt_pulse = _title_prompt_panel.create_tween().set_loops()
	_title_prompt_pulse.tween_property(_title_prompt_panel, "scale", Vector2(1.03, 1.03), 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_title_prompt_pulse.parallel().tween_property(_title_prompt_panel, "modulate:a", 1.0, 1.05)
	_title_prompt_pulse.tween_property(_title_prompt_panel, "scale", Vector2.ONE, 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_title_prompt_pulse.parallel().tween_property(_title_prompt_panel, "modulate:a", 0.84, 1.05)

	_title_veil = ColorRect.new()
	_title_veil.color = Color(0.035, 0.020, 0.014, 0.0)
	_title_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_overlay.add_child(_title_veil)

func _enter_tavern_from_title() -> void:
	if not _title_active or _title_entering or _title_overlay == null:
		return
	_title_active = false
	_title_entering = true
	_entered_tavern_once = true
	_title_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Local sound pack: light creak, then the heavy tavern door swings open.
	AudioManager.play("door_creak", 0.02, -12.0)
	AudioManager.play("door_open", 0.02, -4.0)
	AudioManager.play("whoosh_2", 0.04, -15.0)

	if _title_logo_float != null and _title_logo_float.is_valid():
		_title_logo_float.kill()
	if _title_prompt_pulse != null and _title_prompt_pulse.is_valid():
		_title_prompt_pulse.kill()
	# Step through the doorway into the tavern room: door swings open, camera glides forward into the shadowed threshold, then opens onto the tavern hall.
	var tw := create_tween().set_parallel(true)
	if _title_logo != null:
		tw.tween_property(_title_logo, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(_title_logo, "position:y", _title_logo.position.y - 18.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _title_prompt_panel != null:
		tw.tween_property(_title_prompt_panel, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(_title_prompt_panel, "scale", Vector2(1.06, 1.06), 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 1) Smooth door swing around left hinge revealing the cozy shadowed doorway.
	if _title_door_leaf != null:
		tw.tween_property(_title_door_leaf, "scale:x", 0.04, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _title_door_leaf_mat != null:
		tw.tween_method(func(v: float) -> void:
			if _title_door_leaf_mat != null:
				_title_door_leaf_mat.set_shader_parameter("open_amount", v),
			0.0, 1.0, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	# 2) Glide forward through the doorway into the room.
	if _title_scene_wrap != null:
		var rest_sc := float(_title_scene_wrap.get_meta("_rest_scale", 1.0))
		var target_sc: float = rest_sc * 2.20
		var pivot: Vector2 = _title_scene_wrap.pivot_offset
		var target_pos: Vector2 = _vp_size() * 0.5 - pivot - (TITLE_DOOR_GLOW_CENTER - pivot) * target_sc
		tw.tween_property(_title_scene_wrap, "scale", Vector2(target_sc, target_sc), 0.58).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(_title_scene_wrap, "position", target_pos, 0.58).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	# 3) Gentle hearth warmth inside the doorway (no blinding flash) + dark threshold transition.
	if _title_door_bloom != null:
		tw.tween_property(_title_door_bloom, "modulate", Color(1.0, 0.76, 0.40, 0.24), 0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _title_door_glow != null:
		tw.tween_property(_title_door_glow, "modulate", Color(1.0, 0.78, 0.42, 0.28), 0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _title_veil != null:
		tw.tween_property(_title_veil, "color", Color(0.035, 0.020, 0.014, 1.0), 0.30).set_delay(0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	# 4) Hide exterior & open door completely, then glide-settle into the tavern interior room.
	tw.chain().tween_callback(func():
		if is_instance_valid(_title_scene_wrap):
			_title_scene_wrap.visible = false
		if is_instance_valid(_title_door_leaf):
			_title_door_leaf.visible = false
		if is_instance_valid(_title_door_light):
			_title_door_light.visible = false
		if _tavern_hub != null:
			_tavern_hub.play_enter_from_outside()
	)
	tw.chain().tween_property(_title_overlay, "modulate:a", 0.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		_title_entering = false
		if is_instance_valid(_title_overlay):
			_title_overlay.visible = false
	)

func _make_close_button(parent: Control, pos: Vector2, tooltip: String, on_press: Callable) -> Button:
	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE
	close_btn.expand_icon = true
	close_btn.position = pos
	close_btn.size = Vector2(40.0, 40.0)
	close_btn.pivot_offset = Vector2(20.0, 20.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = tooltip
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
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

func _build_tower_hub() -> void:
	_tower_hub_root = Control.new()
	_tower_hub_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tower_hub_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tower_hub_root.visible = true
	_tower_hub_root.modulate.a = 1.0
	add_child(_tower_hub_root)

	_tavern_hub = TavernHubScript.new()
	_tavern_hub.station_activated.connect(_on_tavern_station_activated)
	_tavern_hub.back_requested.connect(_on_down_back_pressed)
	_tower_hub_root.add_child(_tavern_hub)

func _force_close_active_overlay() -> void:
	if _settings_panel != null and _settings_panel.visible:
		_settings_panel.visible = false
	if _book_overlay != null and _book_overlay.visible:
		_book_closing = false
		_book_overlay.visible = false
	if _cards_overlay != null and _cards_overlay.visible:
		_close_overwrite_confirm()
		_cards_overlay.visible = false
	if _shop_overlay != null and _shop_overlay.visible:
		_shop_overlay.visible = false
	for p in [_blacksmith_panel, _card_table_panel, _profile_panel, _notice_board_panel, _hearth_panel, _relic_vault_panel, _future_station_panel, _mailbox_panel]:
		if p != null and p.visible:
			p.visible = false
	_view = TowerView.HUB


func _on_tavern_station_activated(station_id: String) -> void:
	if _is_transitioning:
		return
	if _view != TowerView.HUB:
		if station_id == "profile" or station_id == "settings":
			var was_same := (station_id == "profile" and _view == TowerView.PROFILE) or (station_id == "settings" and _settings_panel != null and _settings_panel.visible)
			_force_close_active_overlay()
			if was_same:
				_begin_return_to_hub()
				return
		else:
			return
	if _settings_panel != null and _settings_panel.visible:
		if station_id == "settings":
			_settings_panel.close()
			return
		_settings_panel.visible = false
	match station_id:
		"settings":
			_open_settings_panel()
		"entrance":
			_enter_station("entrance", _open_mode_cards)
		"merchant":
			_enter_station("merchant", _open_shop)
		"blacksmith":
			_enter_station("blacksmith", _open_blacksmith)
		"card_table":
			_enter_station("card_table", _open_card_table)
		"guide_book":
			_enter_station("guide_book", _open_guide_book)
		"notice_board":
			_enter_station("notice_board", _open_notice_board)
		"fireplace":
			_enter_station("fireplace", _open_hearth)
		"profile":
			_enter_station("profile", _open_profile)
		"relic_vault":
			_open_relic_vault_floating()
		"enter_guild_hall":
			if _tavern_hub != null:
				_tavern_hub.switch_room(TavernHub.ROOM_GUILD)
		"back_to_main":
			if _tavern_hub != null:
				_tavern_hub.switch_room(TavernHub.ROOM_MAIN)
		"ranking_board", "skin_shop", "multiplayer_door":
			_open_future_station(station_id)
		"mailman":
			_open_mailman_delivery()
		"mailbox":
			_open_mailbox()

func _enter_station(station_id: String, on_arrived: Callable = Callable()) -> void:
	if _view != TowerView.HUB or _is_transitioning or _tavern_hub == null:
		return
	if not STATION_VIEWS.has(station_id):
		return
	_is_transitioning = true
	_view = STATION_VIEWS[station_id]
	_tavern_hub.focus_station(station_id, func():
		_is_transitioning = false
		if station_id == "fireplace":
			_tavern_hub.trigger_hearth_burst()
		if on_arrived.is_valid():
			on_arrived.call()
	)

func _begin_return_to_hub() -> void:
	if _is_transitioning or _tavern_hub == null:
		return
	_is_transitioning = true
	_tavern_hub.return_to_hub(func():
		_is_transitioning = false
		_view = TowerView.HUB
		_tower_hub_root.visible = true
		_reset_buttons_recursive(_tower_hub_root)
		if _tavern_hub != null:
			_tavern_hub.reset_interactions()
	)

func _open_blacksmith() -> void:
	if _view != TowerView.BLACKSMITH or _blacksmith_panel == null:
		return
	_tavern_hub.trigger_forge_burst()
	_blacksmith_panel.open()

func _open_card_table() -> void:
	if _view != TowerView.CARD_TABLE or _card_table_panel == null:
		return
	_card_table_panel.open()

func _open_notice_board() -> void:
	if _view != TowerView.NOTICE_BOARD or _notice_board_panel == null:
		return
	_notice_board_panel.open()

func _open_hearth() -> void:
	if _view != TowerView.HEARTH or _hearth_panel == null:
		return
	_hearth_panel.open()

func _open_profile() -> void:
	if _view != TowerView.PROFILE or _profile_panel == null:
		return
	_profile_panel.open()

func _open_future_station(station_key: String) -> void:
	if _view != TowerView.HUB or _is_transitioning or _future_station_panel == null:
		return
	_view = TowerView.FUTURE_STATION
	if _tavern_hub != null:
		_tavern_hub.set_back_button_visible(false)
	_future_station_panel.open_station(station_key)

func _on_future_station_closed() -> void:
	if _view == TowerView.FUTURE_STATION:
		_view = TowerView.HUB
		if _tower_hub_root != null:
			_tower_hub_root.visible = true
			_reset_buttons_recursive(_tower_hub_root)
		if _tavern_hub != null:
			_tavern_hub.reset_interactions()


func _open_mailman_delivery() -> void:
	if _view != TowerView.HUB or _is_transitioning or _mailbox_panel == null:
		return
	_view = TowerView.MAILBOX
	if _tavern_hub != null:
		_tavern_hub.set_back_button_visible(false)
	_mailbox_panel.open_delivery()


func _open_mailbox() -> void:
	if _view != TowerView.HUB or _is_transitioning or _mailbox_panel == null:
		return
	_view = TowerView.MAILBOX
	if _tavern_hub != null:
		_tavern_hub.set_back_button_visible(false)
	_mailbox_panel.open_mailbox()


func _on_mailbox_closed() -> void:
	if _view == TowerView.MAILBOX:
		_view = TowerView.HUB
		if _tower_hub_root != null:
			_tower_hub_root.visible = true
			_reset_buttons_recursive(_tower_hub_root)
		if _tavern_hub != null:
			_tavern_hub.reset_interactions()


func _on_mail_box_claimed(gold: int, embers: int) -> void:
	if _tavern_hub != null and is_instance_valid(_tavern_hub):
		var parts: Array[String] = []
		if gold > 0:
			parts.append("+%d Treasury Gold" % gold)
		if embers > 0:
			parts.append("+%d Forge Shards" % embers)
		var msg := "Royal Supply Box opened! " + (" & ".join(parts) if not parts.is_empty() else "Claimed!")
		_tavern_hub.show_toast(msg)

func _open_relic_vault_floating() -> void:
	if _view != TowerView.HUB or _is_transitioning or _relic_vault_panel == null:
		return
	_view = TowerView.RELIC_VAULT
	if _tavern_hub != null:
		_tavern_hub.set_back_button_visible(false)
	_relic_vault_panel.open(false)

func _open_relic_vault() -> void:
	if _view != TowerView.RELIC_VAULT or _relic_vault_panel == null:
		return
	_relic_vault_panel.open(false)

func _on_relic_vault_prepared(_committed_ids: Array[String]) -> void:
	if _tavern_hub != null:
		_tavern_hub.refresh_relic_cabinet()
	_refresh_battle_relic_prep_strip()

func _on_relic_vault_closed() -> void:
	if _tavern_hub != null:
		_tavern_hub.refresh_relic_cabinet()
	_refresh_battle_relic_prep_strip()
	if _view == TowerView.SHOP and _shop_overlay != null and _shop_overlay.visible:
		_refresh_shop_treasury()
		_populate_shop_items(false)
		_refresh_shop_action_bar()
	if _view == TowerView.RELIC_VAULT:
		_view = TowerView.HUB
		if _tower_hub_root != null:
			_tower_hub_root.visible = true
			_reset_buttons_recursive(_tower_hub_root)
		if _tavern_hub != null:
			_tavern_hub.reset_interactions()

func _on_tavern_subpanel_closed() -> void:
	if _view in [TowerView.BLACKSMITH, TowerView.CARD_TABLE, TowerView.SHOP, TowerView.NOTICE_BOARD, TowerView.HEARTH, TowerView.PROFILE, TowerView.RELIC_VAULT]:
		_begin_return_to_hub()

func _load_png_sequence(dir_path: String, prefix: String) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	var names: Array[String] = []
	for f in d.get_files():
		if f.begins_with(prefix) and f.ends_with(".png") and not f.ends_with(".import"):
			names.append(f)
	names.sort()
	for f in names:
		var tex := load(dir_path + "/" + f) as Texture2D
		if tex != null:
			out.append(tex)
	return out

# ---------------------------------------------------------------------------
# GUIDE BOOK OVERLAY
# ---------------------------------------------------------------------------

func _build_book_overlay() -> void:
	_book_frame_textures.clear()
	for i in range(BOOK_FRAME_COUNT):
		var path := BOOK_FRAME_PATH_FMT % i
		_book_frame_textures.append(load(path) as Texture2D)
	_book_close_frames = _load_png_sequence("res://assets/sprites/HUD/book/close/frames", "close_")
	_guide_flip_frames = _load_png_sequence("res://assets/sprites/HUD/book/flip_forward/frames", "flip_forward_")

	_book_overlay = Control.new()
	_book_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_book_overlay.visible = false
	_book_overlay.z_index = 110
	add_child(_book_overlay)

	var dim := ColorRect.new()
	dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_book()
	)
	_book_overlay.add_child(dim)

	var is_mob_book := GameConfig != null and GameConfig.is_mobile_layout()
	var book_y_bias := 10.0 if is_mob_book else 28.0
	var book_rest_sc := 1.20 if is_mob_book else GUIDE_BOOK_REST_SCALE
	_book_wrap = Control.new()
	_book_wrap.anchor_left = 0.5
	_book_wrap.anchor_right = 0.5
	_book_wrap.anchor_top = 0.5
	_book_wrap.anchor_bottom = 0.5
	_book_wrap.offset_left = -GUIDE_BOOK_SIZE.x * 0.5
	_book_wrap.offset_right = GUIDE_BOOK_SIZE.x * 0.5
	_book_wrap.offset_top = -GUIDE_BOOK_SIZE.y * 0.5 + book_y_bias
	_book_wrap.offset_bottom = GUIDE_BOOK_SIZE.y * 0.5 + book_y_bias
	_book_wrap.size = GUIDE_BOOK_SIZE
	_book_wrap.pivot_offset = GUIDE_BOOK_SIZE * 0.5
	_book_wrap.scale = Vector2(book_rest_sc, book_rest_sc)
	_book_wrap.mouse_filter = Control.MOUSE_FILTER_STOP
	_book_overlay.add_child(_book_wrap)

	_build_guide_tabs()

	_book_sprite = TextureRect.new()
	_book_sprite.texture = _book_frame_textures[BOOK_FRAME_COUNT - 1]
	_book_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_book_sprite.stretch_mode = TextureRect.STRETCH_SCALE
	_book_sprite.position = Vector2.ZERO
	_book_sprite.size = GUIDE_BOOK_SIZE
	_book_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_wrap.add_child(_book_sprite)

	_book_content_root = Control.new()
	_book_content_root.position = Vector2.ZERO
	_book_content_root.size = GUIDE_BOOK_SIZE
	_book_content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_wrap.add_child(_book_content_root)

	var close_btn := _make_close_button(_book_content_root, Vector2(GUIDE_BOOK_SIZE.x - 46.0, 0.0), "Close book (Esc)", _close_book)
	close_btn.z_index = 5

	_build_book_spread_howto()
	_build_book_spread_cards()
	_build_book_spread_bestiary()
	_build_book_spread_relics()
	_build_book_spread_screen()
	_set_guide_page_visible(0)

	# Physical corner page-turn buttons at bottom corners of the open book
	var nav_sz := Vector2(94.0, 28.0) if is_mob_book else Vector2(74.0, 22.0)
	var nav_fs := 10 if is_mob_book else 8
	_book_prev_btn = Button.new()
	_book_prev_btn.text = "◀ PREV"
	_book_prev_btn.position = Vector2(64.0, GUIDE_BOOK_SIZE.y - 72.0 if is_mob_book else GUIDE_BOOK_SIZE.y - 68.0)
	_book_prev_btn.size = nav_sz
	_book_prev_btn.focus_mode = Control.FOCUS_NONE
	_book_prev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_tab_button(_book_prev_btn, false, nav_fs)
	_book_prev_btn.pressed.connect(func():
		if _view == TowerView.BOOK and not _book_closing and _book_page_idx > 0:
			AudioManager.play("book_page", 0.04, -5.0)
			_set_book_page(_book_page_idx - 1)
	)
	_book_content_root.add_child(_book_prev_btn)

	_book_next_btn = Button.new()
	_book_next_btn.text = "NEXT ▶"
	_book_next_btn.position = Vector2(GUIDE_BOOK_SIZE.x - (64.0 + nav_sz.x), GUIDE_BOOK_SIZE.y - 72.0 if is_mob_book else GUIDE_BOOK_SIZE.y - 68.0)
	_book_next_btn.size = nav_sz
	_book_next_btn.focus_mode = Control.FOCUS_NONE
	_book_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_tab_button(_book_next_btn, false, nav_fs)
	_book_next_btn.pressed.connect(func():
		if _view == TowerView.BOOK and not _book_closing and _book_page_idx < _book_pages.size() - 1:
			AudioManager.play("book_page", 0.04, -5.0)
			_set_book_page(_book_page_idx + 1)
	)
	_book_content_root.add_child(_book_next_btn)

	_book_flip_overlay = TextureRect.new()
	_book_flip_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_book_flip_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_book_flip_overlay.position = Vector2.ZERO
	_book_flip_overlay.size = GUIDE_BOOK_SIZE
	_book_flip_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book_flip_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_flip_overlay.visible = false
	_book_wrap.add_child(_book_flip_overlay)

	_update_guide_tabs_visibility(0.0)
	_refresh_guide_tabs()

func _build_guide_tabs() -> void:
	var total := GUIDE_TAB_W * float(GUIDE_TAB_LABELS.size()) + GUIDE_TAB_GAP * float(GUIDE_TAB_LABELS.size() - 1)
	var start_x := (GUIDE_BOOK_SIZE.x - total) * 0.5
	for i in range(GUIDE_TAB_LABELS.size()):
		var btn := Button.new()
		btn.position = Vector2(start_x + (GUIDE_TAB_W + GUIDE_TAB_GAP) * i, GUIDE_TAB_Y)
		btn.size = Vector2(GUIDE_TAB_W, GUIDE_TAB_H)
		btn.text = ""
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var idx := i
		btn.pressed.connect(func():
			if _view != TowerView.BOOK or _book_closing:
				return
			AudioManager.play("book_page", 0.04, -6.0)
			_set_book_page(idx)
		)
		btn.mouse_entered.connect(func():
			if _view != TowerView.BOOK or _book_tabs_progress < 0.99:
				return
			AudioManager.play("ui_hover", 0.05, -13.0)
			_animate_guide_tab_hover(btn, idx, true)
		)
		btn.mouse_exited.connect(func():
			_animate_guide_tab_hover(btn, idx, false)
		)
		_book_wrap.add_child(btn)

		var tab_bg := TextureRect.new()
		tab_bg.name = "Ribbon"
		tab_bg.texture = TEX_BOOKMARK_TAB
		tab_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tab_bg.stretch_mode = TextureRect.STRETCH_SCALE
		tab_bg.size = btn.size
		tab_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tab_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tab_bg)

		var lbl := Label.new()
		lbl.name = "Lbl"
		lbl.text = GUIDE_TAB_LABELS[i]
		var fs := 9
		while fs > 6 and FONT_CODEX.get_string_size(GUIDE_TAB_LABELS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > GUIDE_TAB_W - 14.0:
			fs -= 1
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_CODEX)
		lbl.add_theme_font_size_override("font_size", fs)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.87, 0.70))
		lbl.add_theme_color_override("font_shadow_color", Color(0.18, 0.05, 0.04, 0.95))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(lbl)
		lbl.position = Vector2(6.0, 9.0)
		lbl.size = Vector2(GUIDE_TAB_W - 12.0, GUIDE_TAB_H - 16.0)

		_book_tab_buttons.append(btn)

func _update_guide_tabs_visibility(progress: float) -> void:
	_book_tabs_progress = clampf(progress, 0.0, 1.0)
	var show_any := _book_tabs_progress > 0.01
	for i in range(_book_tab_buttons.size()):
		var btn := _book_tab_buttons[i]
		var stagger := float(_book_tab_buttons.size() - 1 - i) * 0.08
		var local_p := clampf((_book_tabs_progress - stagger) / maxf(0.001, 1.0 - 0.32), 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - local_p, 3.0)
		var target_y := GUIDE_TAB_Y - (6.0 if i == _book_page_idx else 0.0)
		btn.position.y = lerpf(GUIDE_TAB_Y + GUIDE_TAB_HIDDEN_OFFSET, target_y, eased)
		btn.modulate.a = clampf(local_p * 1.4, 0.0, 1.0)
		btn.visible = show_any and local_p > 0.02
		btn.mouse_filter = Control.MOUSE_FILTER_STOP if local_p > 0.85 else Control.MOUSE_FILTER_IGNORE

func _animate_guide_tabs_to(target: float, dur: float, delay: float = 0.0) -> void:
	if _book_tabs_tween != null and _book_tabs_tween.is_valid():
		_book_tabs_tween.kill()
	_book_tabs_tween = create_tween()
	if delay > 0.0:
		_book_tabs_tween.tween_interval(delay)
	_book_tabs_tween.tween_method(_update_guide_tabs_visibility, _book_tabs_progress, target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if target > 0.5 else Tween.EASE_IN)

func _refresh_guide_tabs() -> void:
	for i in range(_book_tab_buttons.size()):
		var btn := _book_tab_buttons[i]
		var sel := i == _book_page_idx
		var lbl: Label = btn.get_node_or_null("Lbl")
		var bg: TextureRect = btn.get_node_or_null("Ribbon")
		if bg != null:
			bg.modulate = Color(1.12, 1.06, 1.02) if sel else Color(0.76, 0.72, 0.70)
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.52) if sel else Color(0.95, 0.87, 0.70))
		if _book_tabs_progress >= 0.99 and not bool(btn.get_meta("_hovered", false)):
			btn.position.y = GUIDE_TAB_Y - (6.0 if sel else 0.0)

func _animate_guide_tab_hover(btn: Button, idx: int, entered: bool) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	btn.set_meta("_hovered", entered)
	if _book_tabs_progress < 0.99:
		return
	var lbl: Label = btn.get_node_or_null("Lbl")
	if idx != _book_page_idx:
		var tw := btn.create_tween()
		var target_y := GUIDE_TAB_Y - (3.0 if entered else 0.0)
		tw.tween_property(btn, "position:y", target_y, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.65) if entered else Color(0.95, 0.87, 0.70))
	elif lbl != null:
		lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.52))

func _play_guide_frames(frames: Array, fps: float, on_done: Callable = Callable(), start_delay: float = 0.0) -> void:
	if frames.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	if _book_anim_tween != null and _book_anim_tween.is_valid():
		_book_anim_tween.kill()
	_book_anim_tween = create_tween()
	var tw := _book_anim_tween
	var step := 1.0 / fps
	for i in range(frames.size()):
		tw.tween_callback(_set_guide_frame.bind(frames, i)).set_delay((step if i > 0 else 0.0) + (start_delay if i == 0 else 0.0))
	if on_done.is_valid():
		tw.tween_callback(on_done)

func _set_guide_frame(frames: Array, i: int) -> void:
	if _book_sprite != null and i >= 0 and i < frames.size():
		_book_sprite.texture = frames[i]

func _set_guide_page_visible(idx: int) -> void:
	for i in range(_book_pages.size()):
		_book_pages[i].visible = (i == idx)
	if _book_prev_btn != null:
		_book_prev_btn.visible = idx > 0
	if _book_next_btn != null:
		_book_next_btn.visible = idx < _book_pages.size() - 1

func _show_guide_pages(v: bool) -> void:
	for i in range(_book_pages.size()):
		_book_pages[i].visible = v and i == _book_page_idx
	if _book_prev_btn != null:
		_book_prev_btn.visible = v and _book_page_idx > 0
	if _book_next_btn != null:
		_book_next_btn.visible = v and _book_page_idx < _book_pages.size() - 1

func _fade_guide_pages_in() -> void:
	for page in _book_pages:
		if page != null and page.visible:
			page.modulate.a = 0.0
			var tw := create_tween()
			tw.tween_property(page, "modulate:a", 1.0, 0.16)

func _swap_guide_page(idx: int) -> void:
	_book_page_idx = clampi(idx, 0, _book_pages.size() - 1)
	_set_guide_page_visible(_book_page_idx)
	_refresh_guide_tabs()

func _apply_guide_flip_frame(p: float) -> void:
	if _book_flip_overlay == null or _guide_flip_frames.is_empty():
		return
	var idx := clampi(int(p * float(_guide_flip_frames.size() - 1)), 0, _guide_flip_frames.size() - 1)
	_book_flip_overlay.visible = p > 0.001 and p < 0.999
	_book_flip_overlay.texture = _guide_flip_frames[idx]

func _finish_guide_flip() -> void:
	_book_flip_active = false
	_guide_pending_page = -1
	_guide_swap_done = false
	_guide_drag_dir = 0
	if _book_flip_tween != null and _book_flip_tween.is_valid():
		_book_flip_tween.kill()
	if _book_flip_overlay != null:
		_book_flip_overlay.visible = false

func _start_guide_flip(from_p: float, to_p: float, dur: float, dir: int = 1) -> void:
	if _book_flip_tween != null and _book_flip_tween.is_valid():
		_book_flip_tween.kill()
	_book_flip_active = true
	_guide_swap_done = from_p >= 0.5
	_apply_guide_flip_frame(from_p)
	_book_flip_tween = create_tween()
	_book_flip_tween.tween_method(func(p: float):
		_apply_guide_flip_frame(p)
		var crossed := (dir == 1 and p >= 0.5) or (dir == -1 and p <= 0.5)
		if crossed and not _guide_swap_done:
			_guide_swap_done = true
			if _guide_pending_page >= 0:
				var target := _guide_pending_page
				_guide_pending_page = -1
				_swap_guide_page(target)
				_fade_guide_pages_in()
	, from_p, to_p, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_book_flip_tween.tween_callback(_finish_guide_flip)

func _set_book_page(idx: int, animate: bool = true) -> void:
	idx = clampi(idx, 0, _book_pages.size() - 1)
	if _book_flip_active:
		_finish_guide_flip()
	if idx == _book_page_idx:
		return
	if animate and not _guide_flip_frames.is_empty() and _view == TowerView.BOOK:
		_guide_pending_page = idx
		_guide_swap_done = false
		_start_guide_flip(0.0, 1.0, 0.44, 1)
	else:
		_swap_guide_page(idx)

func _input(event: InputEvent) -> void:
	var active_scroll: ScrollContainer = null
	if _book_page_idx == 1:
		active_scroll = _guide_cards_scroll
	elif _book_page_idx == 3:
		active_scroll = _guide_relics_scroll
	if _view == TowerView.BOOK and not _book_closing and active_scroll != null:
		if event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_DOWN or event.button_index == MOUSE_BUTTON_WHEEL_UP):
			if active_scroll.get_global_rect().has_point(event.position):
				var step := 72
				if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
					active_scroll.scroll_vertical += step
				else:
					active_scroll.scroll_vertical -= step
				get_viewport().set_input_as_handled()
				return
	if _view == TowerView.BOOK and not _book_closing and not _book_flip_active and _book_tabs_progress >= 0.99:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not _guide_dragging:
			var hovered := get_viewport().gui_get_hovered_control()
			if hovered is Button or hovered is ScrollBar:
				return
			var mb := event as InputEventMouseButton
			var local_pos: Vector2 = _book_wrap.get_local_mouse_position()
			if not Rect2(Vector2.ZERO, GUIDE_BOOK_SIZE).has_point(local_pos):
				return
			var local_x: float = local_pos.x
			if local_x > GUIDE_BOOK_SIZE.x * 0.5 and _book_page_idx < _book_pages.size() - 1:
				_guide_dragging = true
				_guide_drag_dir = 1
				_guide_drag_start_x = mb.position.x
				_guide_drag_progress = 0.0
				_guide_pending_page = _book_page_idx + 1
				_guide_swap_done = false
				_apply_guide_flip_frame(0.0)
				get_viewport().set_input_as_handled()
				return
			elif local_x < GUIDE_BOOK_SIZE.x * 0.5 and _book_page_idx > 0:
				_guide_dragging = true
				_guide_drag_dir = -1
				_guide_drag_start_x = mb.position.x
				_guide_drag_progress = 0.0
				_guide_pending_page = _book_page_idx - 1
				_guide_swap_done = false
				_apply_guide_flip_frame(1.0)
				get_viewport().set_input_as_handled()
				return
	if not _guide_dragging:
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var dx: float = mm.position.x - _guide_drag_start_x
		var span: float = maxf(140.0, GUIDE_BOOK_SIZE.x * 0.24)
		if _guide_drag_dir == 1:
			_guide_drag_progress = clampf(-dx / span, 0.0, 1.0)
			_apply_guide_flip_frame(_guide_drag_progress)
		elif _guide_drag_dir == -1:
			_guide_drag_progress = clampf(dx / span, 0.0, 1.0)
			_apply_guide_flip_frame(1.0 - _guide_drag_progress)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_release_guide_drag()
		get_viewport().set_input_as_handled()

func _release_guide_drag() -> void:
	var dir := _guide_drag_dir
	var prog := _guide_drag_progress
	_guide_dragging = false
	if prog >= 0.30 and dir != 0:
		AudioManager.play("book_page", 0.04, -5.0)
		_book_flip_active = true
		_guide_swap_done = false
		var from_p := prog if dir == 1 else (1.0 - prog)
		var to_p := 1.0 if dir == 1 else 0.0
		if _book_flip_tween != null and _book_flip_tween.is_valid():
			_book_flip_tween.kill()
		_book_flip_tween = create_tween()
		_book_flip_tween.tween_method(func(p: float):
			_apply_guide_flip_frame(p)
			var crossed := (dir == 1 and p >= 0.5) or (dir == -1 and p <= 0.5)
			if crossed and not _guide_swap_done:
				_guide_swap_done = true
				if _guide_pending_page >= 0:
					var target := _guide_pending_page
					_guide_pending_page = -1
					_swap_guide_page(target)
					_fade_guide_pages_in()
		, from_p, to_p, maxf(0.14, 0.30 * (1.0 - prog))).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_book_flip_tween.tween_callback(_finish_guide_flip)
	else:
		_finish_guide_flip()

func _open_guide_book() -> void:
	if _view != TowerView.BOOK or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -3.0)
	_book_closing = false
	_guide_dragging = false
	_finish_guide_flip()
	_book_page_idx = 0
	_swap_guide_page(0)
	_book_overlay.visible = true

	var dim := _book_overlay.get_child(0) as ColorRect
	dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	var book_rest_sc := 1.20 if (GameConfig != null and GameConfig.is_mobile_layout()) else GUIDE_BOOK_REST_SCALE
	_book_wrap.scale = Vector2(book_rest_sc * 0.88, book_rest_sc * 0.88)
	_book_wrap.modulate.a = 0.0
	_book_content_root.modulate.a = 1.0
	_show_guide_pages(false)
	_set_guide_frame(_book_frame_textures, 0)

	if _book_slide_tween != null and _book_slide_tween.is_valid():
		_book_slide_tween.kill()
	_book_slide_tween = create_tween().set_parallel(true)
	_book_slide_tween.tween_property(dim, "color", UITheme.DIM_COLOR, 0.24)
	_book_slide_tween.tween_property(_book_wrap, "scale", Vector2(book_rest_sc, book_rest_sc), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_book_slide_tween.tween_property(_book_wrap, "modulate:a", 1.0, 0.20)

	_update_guide_tabs_visibility(0.0)
	_refresh_guide_tabs()
	var open_anim_dur := float(maxi(_book_frame_textures.size(), 1)) / 24.0
	_animate_guide_tabs_to(1.0, maxf(0.24, open_anim_dur * 0.52), 0.06 + open_anim_dur * 0.36)
	_play_guide_frames(_book_frame_textures, 24.0, func():
		_set_guide_frame(_book_frame_textures, _book_frame_textures.size() - 1)
		_show_guide_pages(true)
		_fade_guide_pages_in()
		_update_guide_tabs_visibility(1.0)
		_refresh_guide_tabs()
	, 0.06)
	AudioManager.play("book_handle", 0.05, -3.0)

func _close_book() -> void:
	if _view != TowerView.BOOK or _is_transitioning or _book_closing:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	_book_closing = true
	_guide_dragging = false
	_finish_guide_flip()
	_show_guide_pages(false)
	_animate_guide_tabs_to(0.0, 0.16, 0.0)
	_set_guide_frame(_book_close_frames, 0)
	_play_guide_frames(_book_close_frames, 24.0, func():
		if _book_slide_tween != null and _book_slide_tween.is_valid():
			_book_slide_tween.kill()
		var dim := _book_overlay.get_child(0) as ColorRect
		_book_slide_tween = create_tween().set_parallel(true)
		var book_rest_sc := 1.20 if (GameConfig != null and GameConfig.is_mobile_layout()) else GUIDE_BOOK_REST_SCALE
		_book_slide_tween.tween_property(_book_wrap, "scale", Vector2(book_rest_sc * 0.88, book_rest_sc * 0.88), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_book_slide_tween.tween_property(_book_wrap, "modulate:a", 0.0, 0.16)
		_book_slide_tween.tween_property(dim, "color", Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0), 0.16)
		_book_slide_tween.chain().tween_callback(func():
			_book_closing = false
			_book_overlay.visible = false
			_book_wrap.scale = Vector2(book_rest_sc, book_rest_sc)
			_book_wrap.modulate.a = 1.0
			AudioManager.play("book_handle", 0.04, -4.0)
			_begin_return_to_hub()
		)
	)

func _add_book_heading(parent: Control, text: String, x: float, y: float, w: float) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.size = Vector2(w, 22.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)

	var div := TextureRect.new()
	div.texture = TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = Vector2(x + 26.0, y + 22.0)
	div.size = Vector2(w - 52.0, 10.0)
	div.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(div)

func _add_book_body(parent: Control, text: String, x: float, y: float, w: float, h: float, font_size: int = 10) -> void:
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", FONT_CODEX)
	body.add_theme_font_size_override("font_size", maxi(font_size, 10))
	body.add_theme_color_override("font_color", COLOR_BOOK_INK)
	body.add_theme_constant_override("line_spacing", 3)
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
	lbl.add_theme_font_override("font", FONT_CODEX)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", text_color)
	lbl.add_theme_constant_override("line_spacing", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.position = Vector2(8.0, 5.0)
	lbl.size = Vector2(w - 16.0, h - 8.0)
	panel.add_child(lbl)
	return panel

func _add_book_subheading(parent: Control, text: String, x: float, y: float, w: float) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.size = Vector2(w, 18.0)
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)

func _build_book_spread_howto() -> void:
	var page := Control.new()
	page.size = GUIDE_BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	_add_book_heading(page, "HOW TO PLAY", 70.0, 66.0, 226.0)
	_add_book_note_box(page, "GOAL\nDefend the royal line and survive every wave.", 74.0, 100.0, 218.0, 44.0, Color(0.58, 0.38, 0.12, 0.12), Color(0.58, 0.38, 0.14, 0.48), 10)
	_add_book_panel(page, 74.0, 150.0, 218.0, 198.0)
	_add_book_subheading(page, "BATTLE LOOP", 82.0, 156.0, 202.0)
	_add_book_body(page,
		"1. Draw cards (10 G, max 3) & summon heroes.\n"
		+ "2. Drag cards onto pedestals to deploy.\n"
		+ "3. Match Poker hands to fuse units.\n"
		+ "4. Hit START WAVE orb to begin combat.\n"
		+ "5. Buy Relics in Shop between waves.",
		82.0, 176.0, 202.0, 128.0, 9
	)
	_add_book_body(page, "TIP: Matching suits & ranks trigger Royal Fusion.", 82.0, 310.0, 202.0, 34.0, 9)

	_add_book_heading(page, "MODES & CONTROLS", 332.0, 66.0, 212.0)
	_add_book_panel(page, 334.0, 100.0, 210.0, 112.0)
	_add_book_subheading(page, "GAME MODES", 342.0, 106.0, 194.0)
	_add_book_body(page,
		"- NORMAL: 10 waves (Easy, Normal, Hard).\n"
		+ "- INFINITY: Endless scaling waves.\n"
		+ "- TOWER: Guard the Royal Tower (10 waves).",
		342.0, 128.0, 194.0, 56.0, 9
	)
	_add_book_body(page, "Enter the tavern door to pick your battle.", 342.0, 188.0, 194.0, 20.0, 9)
	_add_book_panel(page, 334.0, 220.0, 210.0, 126.0)
	_add_book_subheading(page, "CONTROLS", 342.0, 226.0, 194.0)
	_add_book_body(page,
		"- Drag & drop cards to summon or swap.\n"
		+ "- Click a glowing unit to trigger Fusion.\n"
		+ "- WASD / Arrows pan camera.\n"
		+ "- Mouse wheel zooms. Esc closes panels.\n"
		+ "- Open the ARENA HUD page for HUD help.",
		342.0, 248.0, 194.0, 92.0, 9
	)

func _make_guide_card_cell(tex: Texture2D, label_text: String, name_color: Color = COLOR_BOOK_INK) -> Control:
	var cell := VBoxContainer.new()
	cell.custom_minimum_size = Vector2(46.0, 82.0)
	cell.add_theme_constant_override("separation", 2)
	var img := TextureRect.new()
	img.texture = tex
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.custom_minimum_size = Vector2(46.0, 68.0)
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(img)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.clip_text = true
	lbl.add_theme_font_override("font", FONT_CODEX)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", name_color)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(lbl)
	return cell

func _build_book_spread_cards() -> void:
	var page := Control.new()
	page.size = GUIDE_BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	# Left Page: Overview of all 6 card kinds (4 Suits + 2 Joker Wildcards).
	_add_book_heading(page, "CARD KINDS", 68.0, 64.0, 224.0)
	var sub_l := Label.new()
	sub_l.add_theme_font_override("font", FONT_CODEX)
	sub_l.add_theme_font_size_override("font_size", 8)
	sub_l.add_theme_color_override("font_color", COLOR_BOOK_SUB)
	sub_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub_l.clip_text = true
	sub_l.position = Vector2(68.0, 94.0)
	sub_l.size = Vector2(224.0, 14.0)
	sub_l.text = "4 SUITS + 2 JOKER WILDCARDS"
	sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(sub_l)

	var kind_rows := [
		[CardArt.get_representative_card_texture(CardData.Suit.SPADE, 14), "FOOTPAD (SPADE)", "Assassin · Shadow Blink", COLOR_BOOK_HEAD],
		[CardArt.get_representative_card_texture(CardData.Suit.HEART, 14), "HERBALIST MONK (HEART)", "Medic · Solar Pulse", COLOR_BOOK_HEAD],
		[CardArt.get_representative_card_texture(CardData.Suit.CLUB, 14), "MILITIA WOODSMAN (CLUB)", "Bruiser · Seismic Slam", COLOR_BOOK_HEAD],
		[CardArt.get_representative_card_texture(CardData.Suit.DIAMOND, 14), "VILLAGE HUNTER (DIAMOND)", "Marksman · Piercing Volley", COLOR_BOOK_HEAD],
		[CardArt.get_representative_card_texture(CardData.Suit.SPADE, 14, true, false), "COURT JESTER (SUN)", "Wildcard · Any Suit or Rank", COLOR_BOOK_ARCANE],
		[CardArt.get_representative_card_texture(CardData.Suit.SPADE, 14, true, true), "APPRENTICE SEER (MOON)", "Wildcard · Any Suit or Rank", COLOR_BOOK_ARCANE],
	]
	var ky := 104.0
	for kr in kind_rows:
		var card_box := _add_book_panel(page, 72.0, ky, 216.0, 36.0)
		var ctex: Texture2D = kr[0] as Texture2D
		if ctex != null:
			var thumb := TextureRect.new()
			thumb.texture = ctex
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			thumb.position = Vector2(6.0, 2.0)
			thumb.size = Vector2(22.0, 32.0)
			thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_box.add_child(thumb)
		var t_lbl := Label.new()
		t_lbl.text = str(kr[1])
		t_lbl.position = Vector2(34.0, 3.0)
		t_lbl.size = Vector2(176.0, 15.0)
		t_lbl.clip_text = true
		t_lbl.add_theme_font_override("font", FONT_PIXEL)
		t_lbl.add_theme_font_size_override("font_size", 9)
		t_lbl.add_theme_color_override("font_color", kr[3])
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_box.add_child(t_lbl)
		var d_lbl := Label.new()
		d_lbl.text = str(kr[2])
		d_lbl.position = Vector2(34.0, 19.0)
		d_lbl.size = Vector2(176.0, 14.0)
		d_lbl.clip_text = true
		d_lbl.add_theme_font_override("font", FONT_CODEX)
		d_lbl.add_theme_font_size_override("font_size", 8)
		d_lbl.add_theme_color_override("font_color", COLOR_BOOK_INK)
		d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_box.add_child(d_lbl)
		ky += 38.0

	# Right Page: Full 54-card showcase sorted cleanly so all 6 kinds appear at the top.
	_add_book_heading(page, "FULL 54 CARDS", 322.0, 64.0, 224.0)
	var sub := Label.new()
	sub.add_theme_font_override("font", FONT_CODEX)
	sub.add_theme_font_size_override("font_size", 8)
	sub.add_theme_color_override("font_color", COLOR_BOOK_SUB)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub.clip_text = true
	sub.position = Vector2(322.0, 94.0)
	sub.size = Vector2(224.0, 14.0)
	sub.text = "ALL 54 CARDS · SCROLL TO BROWSE"
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(sub)

	var sc := ScrollContainer.new()
	sc.position = Vector2(322.0, 112.0)
	sc.size = Vector2(226.0, 238.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	page.add_child(sc)
	UITheme.style_scrollbar(sc)
	_guide_cards_scroll = sc

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 2)
	margin.add_theme_constant_override("margin_bottom", 8)
	sc.add_child(margin)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	margin.add_child(grid)

	var tiers := [
		{"suit": CardData.Suit.SPADE, "tag": "S"},
		{"suit": CardData.Suit.HEART, "tag": "H"},
		{"suit": CardData.Suit.CLUB, "tag": "C"},
		{"suit": CardData.Suit.DIAMOND, "tag": "D"},
	]
	var ranks := [
		[14, "A"], [13, "K"], [12, "Q"], [11, "J"],
		[10, "10"], [9, "9"], [8, "8"], [7, "7"],
		[6, "6"], [5, "5"], [4, "4"], [3, "3"], [2, "2"],
	]
	for r in ranks:
		for tier in tiers:
			var tex := CardArt.get_representative_card_texture(int(tier["suit"]), int(r[0]))
			if tex != null:
				grid.add_child(_make_guide_card_cell(tex, "%s %s" % [r[1], tier["tag"]]))
		if int(r[0]) == 14:
			for joker in [[false, "SUN"], [true, "MOON"]]:
				var jtex := CardArt.get_representative_card_texture(CardData.Suit.SPADE, 14, true, bool(joker[0]))
				if jtex != null:
					grid.add_child(_make_guide_card_cell(jtex, str(joker[1]), COLOR_BOOK_ARCANE))

func _build_book_spread_bestiary() -> void:
	var page := Control.new()
	page.size = GUIDE_BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	# Left Page: Enemies & Bosses Bestiary (scrollable so all entries stay inside page bounds)
	_add_book_heading(page, "ENEMY BESTIARY", 68.0, 64.0, 224.0)
	var enemy_sc := ScrollContainer.new()
	enemy_sc.position = Vector2(72.0, 96.0)
	enemy_sc.size = Vector2(222.0, 198.0)
	enemy_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	enemy_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	page.add_child(enemy_sc)
	UITheme.style_scrollbar(enemy_sc)

	var enemy_vb := VBoxContainer.new()
	enemy_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_vb.add_theme_constant_override("separation", 5)
	enemy_sc.add_child(enemy_vb)

	for e in TavernOverlaysScript.ENEMY_BESTIARY:
		var box := Panel.new()
		box.custom_minimum_size = Vector2(208.0, 64.0)
		box.clip_contents = true
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.34, 0.20, 0.08, 0.07)
		bsb.border_color = Color(0.44, 0.29, 0.14, 0.34)
		bsb.set_border_width_all(1)
		bsb.set_corner_radius_all(4)
		box.add_theme_stylebox_override("panel", bsb)
		enemy_vb.add_child(box)

		var etex := load(str(e["tex"])) as Texture2D
		if etex != null:
			var ico := TextureRect.new()
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.texture = etex
			ico.position = Vector2(6.0, 10.0)
			ico.size = Vector2(44.0, 44.0)
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(ico)
		var nl := Label.new()
		nl.text = str(e["name"]).to_upper()
		nl.position = Vector2(54.0, 4.0)
		nl.size = Vector2(148.0, 15.0)
		nl.clip_text = true
		nl.add_theme_font_override("font", FONT_PIXEL)
		nl.add_theme_font_size_override("font_size", 9)
		nl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(nl)

		var sl := Label.new()
		sl.text = "%d HP · %d DMG · %dG" % [int(e["hp"]), int(e["dmg"]), int(e["bounty"])]
		sl.position = Vector2(54.0, 18.0)
		sl.size = Vector2(148.0, 14.0)
		sl.clip_text = true
		sl.add_theme_font_override("font", FONT_CODEX)
		sl.add_theme_font_size_override("font_size", 9)
		sl.add_theme_color_override("font_color", UITheme.GREEN_INK)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(sl)

		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.clip_text = true
		dl.custom_minimum_size = Vector2(148.0, 28.0)
		dl.position = Vector2(54.0, 32.0)
		dl.size = Vector2(148.0, 28.0)
		dl.text = str(e["desc"])
		dl.add_theme_font_override("font", FONT_CODEX)
		dl.add_theme_font_size_override("font_size", 8)
		dl.add_theme_color_override("font_color", COLOR_BOOK_INK)
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(dl)

	_add_book_note_box(page, "BOSS WAVES (5, 10...)\nRotating bosses every 5 waves — Abyssal Overlord rules Wave 10!", 72.0, 300.0, 216.0, 44.0, Color(0.55, 0.20, 0.14, 0.12), Color(0.58, 0.24, 0.18, 0.45), 9, COLOR_BOOK_HEAD)

	# Right Page: Poker Fusion Hands Reference (scrollable)
	_add_book_heading(page, "POKER FUSIONS", 322.0, 64.0, 224.0)
	var hand_sc := ScrollContainer.new()
	hand_sc.position = Vector2(324.0, 98.0)
	hand_sc.size = Vector2(224.0, 248.0)
	hand_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	page.add_child(hand_sc)
	UITheme.style_scrollbar(hand_sc)

	var hand_vb := VBoxContainer.new()
	hand_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_vb.add_theme_constant_override("separation", 3)
	hand_sc.add_child(hand_vb)

	for h in TavernOverlaysScript.POKER_HAND_ENTRIES:
		var hbox := Panel.new()
		hbox.custom_minimum_size = Vector2(208.0, 26.0)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hsb := StyleBoxFlat.new()
		hsb.bg_color = Color(0.34, 0.20, 0.08, 0.07)
		hsb.border_color = Color(0.44, 0.29, 0.14, 0.34)
		hsb.set_border_width_all(1)
		hsb.set_corner_radius_all(4)
		hbox.add_theme_stylebox_override("panel", hsb)
		hand_vb.add_child(hbox)

		var hl := Label.new()
		hl.text = str(h["name"]).to_upper()
		hl.position = Vector2(6.0, 3.0)
		hl.size = Vector2(96.0, 20.0)
		hl.clip_text = true
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hl.add_theme_font_override("font", FONT_PIXEL)
		hl.add_theme_font_size_override("font_size", 8)
		hl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(hl)

		var rl := Label.new()
		rl.position = Vector2(102.0, 3.0)
		rl.size = Vector2(100.0, 20.0)
		rl.clip_text = true
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rl.text = str(h["reward"]).replace("★", "T")
		rl.add_theme_font_override("font", FONT_CODEX)
		rl.add_theme_font_size_override("font_size", 8)
		rl.add_theme_color_override("font_color", COLOR_BOOK_INK)
		rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(rl)


func _build_book_spread_relics() -> void:
	var page := Control.new()
	page.size = GUIDE_BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	# Left Page: Relic Lore & Merchant Guide
	_add_book_heading(page, "RELIC VAULT", 68.0, 64.0, 224.0)
	_add_book_note_box(page, "MERCHANT RELICS\nVisit the Shop between waves to buy Relics with Gold or Arcane Orbs.", 72.0, 102.0, 216.0, 56.0, Color(0.58, 0.38, 0.12, 0.12), Color(0.58, 0.38, 0.14, 0.48), 9)
	_add_book_panel(page, 72.0, 166.0, 216.0, 174.0)
	_add_book_subheading(page, "TAVERN & RUN SYNERGY", 80.0, 174.0, 200.0)
	_add_book_body(page,
		"- Relics grant passive powers for an entire run.\n"
		+ "- Reroll the 3 shop shelves (starts at 230 G).\n"
		+ "- Carry up to 5 relics (7 with Vault Relic; max 2 passive).\n"
		+ "- Any relic unlocked in the Relic Vault can join your run!",
		80.0, 198.0, 200.0, 134.0, 9
	)

	# Right Page: Scrollable Relic Encyclopedia
	_add_book_heading(page, "RELIC INDEX (%d)" % ShopPanelScript.RELICS.size(), 322.0, 64.0, 224.0)
	var sc := ScrollContainer.new()
	sc.position = Vector2(322.0, 100.0)
	sc.size = Vector2(226.0, 246.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	page.add_child(sc)
	UITheme.style_scrollbar(sc)
	_guide_relics_scroll = sc

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 5)
	sc.add_child(vb)

	for rel in ShopPanelScript.RELICS:
		var row := Panel.new()
		row.custom_minimum_size = Vector2(210.0, 64.0)
		row.clip_contents = true
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.34, 0.20, 0.08, 0.08)
		sb.border_color = Color(0.44, 0.29, 0.14, 0.36)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		row.add_theme_stylebox_override("panel", sb)
		vb.add_child(row)

		var ico := TextureRect.new()
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = ShopPanelScript.load_relic_icon_texture(str(rel["file"]))
		ico.position = Vector2(5.0, 12.0)
		ico.size = Vector2(34.0, 34.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ico)

		var nl := Label.new()
		nl.text = str(rel["name"]).to_upper()
		nl.position = Vector2(44.0, 3.0)
		nl.size = Vector2(160.0, 14.0)
		nl.clip_text = true
		nl.add_theme_font_override("font", FONT_PIXEL)
		nl.add_theme_font_size_override("font_size", 9)
		nl.add_theme_color_override("font_color", COLOR_BOOK_HEAD)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(nl)

		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.clip_text = true
		dl.custom_minimum_size = Vector2(160.0, 42.0)
		dl.position = Vector2(44.0, 17.0)
		dl.size = Vector2(160.0, 42.0)
		dl.text = str(rel["desc"])
		dl.add_theme_font_override("font", FONT_CODEX)
		dl.add_theme_font_size_override("font_size", 8)
		dl.add_theme_color_override("font_color", COLOR_BOOK_INK)
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dl)


func _build_book_spread_screen() -> void:
	var page := Control.new()
	page.size = GUIDE_BOOK_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.visible = false
	_book_content_root.add_child(page)
	_book_pages.append(page)

	_add_book_heading(page, "ARENA HUD", 70.0, 64.0, 470.0)

	var shot_x := 72.0
	var shot_y := 108.0
	var shot_w := 300.0
	var shot_h := 168.75

	var frame := Panel.new()
	frame.position = Vector2(shot_x - 3.0, shot_y - 3.0)
	frame.size = Vector2(shot_w + 6.0, shot_h + 6.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.10, 0.06, 0.03, 0.9)
	fsb.border_color = Color(0.55, 0.40, 0.18, 0.9)
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(3)
	frame.add_theme_stylebox_override("panel", fsb)
	page.add_child(frame)

	var shot := TextureRect.new()
	shot.texture = TEX_GUIDE_SCREENSHOT
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shot.stretch_mode = TextureRect.STRETCH_SCALE
	shot.position = Vector2(shot_x, shot_y)
	shot.size = Vector2(shot_w, shot_h)
	shot.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(shot)

	var callouts := [
		[1, 924.0, 164.0], [2, 938.0, 270.0], [3, 36.0, 164.0], [4, 929.0, 27.0],
		[5, 480.0, 52.0], [6, 190.0, 14.0], [7, 640.0, 52.0], [8, 480.0, 478.0],
		[9, 672.0, 490.0], [10, 912.0, 520.0],
	]
	for c in callouts:
		var bx := shot_x + float(c[1]) / 960.0 * shot_w
		var by := shot_y + float(c[2]) / 540.0 * shot_h
		var dot := Panel.new()
		dot.position = Vector2(clampf(bx, shot_x + 8.0, shot_x + shot_w - 8.0) - 8.0, clampf(by, shot_y + 8.0, shot_y + shot_h - 8.0) - 8.0)
		dot.size = Vector2(16.0, 16.0)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var dsb := StyleBoxFlat.new()
		dsb.bg_color = Color(1.0, 0.86, 0.42, 1.0)
		dsb.border_color = Color(0.22, 0.10, 0.03, 1.0)
		dsb.set_border_width_all(1)
		dsb.set_corner_radius_all(8)
		dot.add_theme_stylebox_override("panel", dsb)
		page.add_child(dot)
		var dl := Label.new()
		dl.text = str(c[0])
		dl.position = Vector2.ZERO
		dl.size = Vector2(16.0, 16.0)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dl.add_theme_font_override("font", FONT_CODEX)
		dl.add_theme_font_size_override("font_size", 10)
		dl.add_theme_color_override("font_color", Color(0.14, 0.06, 0.02))
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.add_child(dl)

	var legend := [
		["1", "CODEX", "profile, cards & relics"],
		["2", "COMBO", "poker hands & rewards"],
		["3", "SHOP", "merchant relics & buffs"],
		["4", "SETTINGS", "sound and display"],
		["5", "START WAVE", "begin the battle"],
		["6", "GOLD & ORBS", "coins & orb currency"],
		["7", "STAMINA", "squad energy meter"],
		["8", "CARDS", "drag to the pedestals"],
		["9", "MERGE / SELL", "fuse or burn cards"],
		["10", "MAP", "arena overview"],
	]
	var ly := 110.0
	for entry in legend:
		var n := Label.new()
		n.text = str(entry[0])
		n.position = Vector2(380.0, ly)
		n.size = Vector2(20.0, 16.0)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		n.add_theme_font_override("font", FONT_CODEX)
		n.add_theme_font_size_override("font_size", 11)
		n.add_theme_color_override("font_color", Color(0.52, 0.18, 0.10))
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(n)

		var row := Label.new()
		row.text = "%s - %s" % [str(entry[1]), str(entry[2])]
		row.position = Vector2(402.0, ly)
		row.size = Vector2(146.0, 16.0)
		row.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.clip_text = true
		row.add_theme_font_override("font", FONT_CODEX)
		row.add_theme_font_size_override("font_size", 10)
		row.add_theme_color_override("font_color", COLOR_BOOK_INK)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(row)
		ly += 23.0

# ---------------------------------------------------------------------------
# BATTLE MODE SELECT OVERLAY (PLAY)
# ---------------------------------------------------------------------------

func _build_cards_overlay() -> void:
	_cards_overlay = Control.new()
	_cards_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cards_overlay.visible = false
	_cards_overlay.z_index = 110
	add_child(_cards_overlay)

	var dim := ColorRect.new()
	dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_mode_cards()
	)
	_cards_overlay.add_child(dim)

	var is_mob := UITheme._is_mobile_layout()
	var win_w := 816.0 if is_mob else 640.0
	var win_h := 424.0 if is_mob else 392.0
	var cards_y_bias := 6.0 if is_mob else 26.0
	_cards_window = Panel.new()
	_cards_window.anchor_left = 0.5
	_cards_window.anchor_right = 0.5
	_cards_window.anchor_top = 0.5
	_cards_window.anchor_bottom = 0.5
	_cards_window.offset_left = -win_w * 0.5
	_cards_window.offset_right = win_w * 0.5
	_cards_window.offset_top = -win_h * 0.5 + cards_y_bias
	_cards_window.offset_bottom = win_h * 0.5 + cards_y_bias
	_cards_window.size = Vector2(win_w, win_h)
	_cards_window.pivot_offset = _cards_window.size * 0.5
	_cards_window.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.attach_shaped_frame(_cards_window, UITheme.TEX_FRAME_WAR_TABLE, Rect2(19.0, 50.0, 321.0, 182.0), Vector2(win_w, win_h))
	_cards_overlay.add_child(_cards_window)

	# Ornate Top Header Banner inside carved oak War Table
	var rib_w := 304.0 if is_mob else 264.0
	var rib_h := 40.0 if is_mob else 36.0
	var ribbon := TextureRect.new()
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.texture = UITheme.make_hd_ribbon_texture(int(rib_w), int(rib_h), false)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.position = Vector2((win_w - rib_w) * 0.5, 2.0)
	ribbon.size = Vector2(rib_w, rib_h)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards_window.add_child(ribbon)

	var header := Label.new()
	header.text = "CHOOSE YOUR BATTLE"
	header.position = Vector2(0.0, 2.0)
	header.size = Vector2(rib_w, 32.0 if is_mob else 28.0)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_override("font", FONT_PIXEL)
	header.add_theme_font_size_override("font_size", UITheme.mob_font(14, 17))
	header.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	header.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	header.add_theme_constant_override("outline_size", 4)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(header)

	var sub_hdr := Label.new()
	sub_hdr.text = "SELECT GAME MODE & DIFFICULTY TO ENTER THE ARENA"
	sub_hdr.position = Vector2(40.0, 42.0 if is_mob else 38.0)
	sub_hdr.set_meta("_wsize", Vector2(win_w - 80.0, 18.0))
	sub_hdr.size = Vector2(win_w - 80.0, 18.0)
	sub_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_hdr.add_theme_font_override("font", FONT_PIXEL)
	sub_hdr.add_theme_font_size_override("font_size", UITheme.mob_font(8, 11))
	sub_hdr.add_theme_color_override("font_color", COLOR_GOLD)
	sub_hdr.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	sub_hdr.add_theme_constant_override("outline_size", 3)
	sub_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cards_window.add_child(sub_hdr)

	_make_close_button(_cards_window, Vector2(win_w - 40.0, 2.0), "Back to tavern (Esc)", _close_mode_cards)

	var card_specs := [
		{
			"mode": GameConfig.MODE_NORMAL,
			"title": "NORMAL MODE",
			"tag": "10 WAVES - CAMPAIGN",
			"desc": "Survive 10 escalating waves and defeat the final assault.",
			"info": "360 Start Gold · Adjustable Difficulty",
			"bg_tex": TEX_MODE_NORMAL_BG,
			"border": UITheme.GOLD_BORDER_BRIGHT,
			"tag_color": UITheme.GOLD_TEXT,
			"has_diff": true,
		},
		{
			"mode": GameConfig.MODE_INFINITY,
			"title": "INFINITY MODE",
			"tag": "ENDLESS - SCALING",
			"desc": "Face endless scaling waves. Arena paths expand every 10 waves.",
			"info": "360 Start Gold · Endless Leaderboard Run",
			"bg_tex": TEX_MODE_INFINITY_BG,
			"border": Color(0.92, 0.52, 0.26),
			"tag_color": Color(1.0, 0.74, 0.44),
			"has_diff": false,
		},
		{
			"mode": GameConfig.MODE_TOWER,
			"title": "PROTECT TOWER",
			"tag": "10 WAVES - DEFENSE",
			"desc": "Guard the Royal Tower at the arena center. If it falls, you lose.",
			"info": "360 Start Gold · Central Tower Defense",
			"bg_tex": TEX_MODE_TOWER_BG,
			"border": UITheme.GREEN_BORDER,
			"tag_color": UITheme.GREEN_TEXT,
			"has_diff": false,
		},
	]

	var card_w := 250.0 if is_mob else 198.0
	var card_h := 296.0 if is_mob else 272.0
	var gap := 14.0 if is_mob else 11.0
	var start_x := (win_w - (card_w * 3.0 + gap * 2.0)) * 0.5
	var base_y := 60.0 if is_mob else 56.0

	for i in range(card_specs.size()):
		var spec: Dictionary = card_specs[i]
		var border_col: Color = spec["border"]
		var card := Panel.new()
		card.size = Vector2(card_w, card_h)
		card.position = Vector2(start_x + (card_w + gap) * i, base_y)
		card.pivot_offset = Vector2(card_w * 0.5, card_h * 0.5)
		card.set_meta("_home_y", base_y)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := StyleBoxFlat.new()
		sb.bg_color = UITheme.OAK_DARK
		sb.border_color = border_col
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(9)
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0.0, 4.0)
		card.add_theme_stylebox_override("panel", sb)
		_cards_window.add_child(card)
		_mode_cards.append(card)

		# Top Framed Artwork Window
		var art_frame := Panel.new()
		art_frame.position = Vector2(8.0, 7.0)
		art_frame.size = Vector2(card_w - 16.0, 76.0)
		art_frame.clip_contents = true
		art_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color.BLACK, Color(border_col.r, border_col.g, border_col.b, 0.75), 1, 6))
		card.add_child(art_frame)

		var bg_tex := TextureRect.new()
		bg_tex.texture = spec["bg_tex"]
		bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_tex.position = Vector2.ZERO
		bg_tex.size = art_frame.size
		bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_frame.add_child(bg_tex)

		art_frame.add_child(_make_vertical_gradient_rect([
			[0.0, Color(0.02, 0.02, 0.04, 0.45)],
			[0.45, Color(0.02, 0.02, 0.04, 0.0)],
			[1.0, Color(0.02, 0.02, 0.04, 0.65)],
		], Vector2.ZERO, art_frame.size))

		# Tag Pill tucked cleanly at top of artwork
		var tag_pill := Panel.new()
		tag_pill.position = Vector2(8.0, 6.0)
		tag_pill.size = Vector2(art_frame.size.x - 16.0, 18.0)
		tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.03, 0.03, 0.90), border_col, 1, 4))
		art_frame.add_child(tag_pill)

		var tag_lbl := Label.new()
		tag_lbl.text = spec["tag"]
		tag_lbl.position = Vector2(4.0, 0.0)
		tag_lbl.set_meta("_wsize", Vector2(tag_pill.size.x - 8.0, tag_pill.size.y))
		tag_lbl.size = Vector2(tag_pill.size.x - 8.0, tag_pill.size.y)
		tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag_lbl.add_theme_font_override("font", FONT_PIXEL)
		tag_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
		tag_lbl.add_theme_color_override("font_color", spec["tag_color"])
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag_pill.add_child(tag_lbl)

		var save_pill := Panel.new()
		save_pill.position = Vector2(8.0, art_frame.size.y - (24.0 if is_mob else 22.0))
		save_pill.size = Vector2(art_frame.size.x - 16.0, 20.0 if is_mob else 18.0)
		save_pill.visible = false
		save_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		save_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.06, 0.11, 0.08, 0.94), UITheme.GREEN_BORDER, 1, 4))
		art_frame.add_child(save_pill)

		var save_lbl := Label.new()
		save_lbl.text = ""
		save_lbl.position = Vector2(4.0, 0.0)
		save_lbl.set_meta("_wsize", Vector2(save_pill.size.x - 8.0, save_pill.size.y))
		save_lbl.size = Vector2(save_pill.size.x - 8.0, save_pill.size.y)
		save_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		save_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		save_lbl.clip_text = true
		save_lbl.add_theme_font_override("font", FONT_PIXEL)
		save_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(7, 9))
		save_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		save_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		save_pill.add_child(save_lbl)

		# Title + Divider
		var title_lbl := Label.new()
		title_lbl.text = spec["title"]
		title_lbl.position = Vector2(8.0, 86.0)
		title_lbl.set_meta("_wsize", Vector2(card_w - 16.0, 24.0 if is_mob else 20.0))
		title_lbl.size = Vector2(card_w - 16.0, 24.0 if is_mob else 20.0)
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_lbl.add_theme_font_override("font", FONT_PIXEL)
		title_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(12, 15))
		title_lbl.add_theme_color_override("font_color", COLOR_GOLD)
		title_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		title_lbl.add_theme_constant_override("outline_size", 4)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(title_lbl)

		UITheme.add_panel_divider(card, Vector2(card_w * 0.5 - 52.0, 110.0 if is_mob else 106.0), 104.0)

		var desc := Label.new()
		desc.text = spec["desc"]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.add_theme_font_override("font", FONT_CODEX)
		desc.add_theme_font_size_override("font_size", UITheme.mob_font(9, 12))
		desc.add_theme_color_override("font_color", COLOR_TEXT)
		desc.add_theme_constant_override("line_spacing", 2)
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc.position = Vector2(8.0, 118.0 if is_mob else 114.0)
		desc.set_meta("_wsize", Vector2(card_w - 16.0, 42.0 if is_mob else 34.0))
		desc.size = Vector2(card_w - 16.0, 42.0 if is_mob else 34.0)
		card.add_child(desc)

		var on_card_leave := func():
			if card.get_global_rect().has_point(get_global_mouse_position()):
				return
			_animate_card_hover(card, base_y, Vector2.ONE)
		card.mouse_entered.connect(func():
			AudioManager.play("ui_hover", 0.05, -13.0)
			_animate_card_hover(card, base_y - 5.0, Vector2(1.025, 1.025))
		)
		card.mouse_exited.connect(on_card_leave)

		# Mode-Specific Chamber (Difficulty buttons or Rule Summary)
		var chamber := Panel.new()
		chamber.position = Vector2(8.0, 162.0 if is_mob else 150.0)
		chamber.size = Vector2(card_w - 16.0, 56.0 if is_mob else 52.0)
		chamber.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chamber.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		card.add_child(chamber)

		if bool(spec["has_diff"]):
			var diff_row := HBoxContainer.new()
			diff_row.position = Vector2(4.0, 6.0)
			diff_row.size = Vector2(chamber.size.x - 8.0, 26.0 if is_mob else 24.0)
			diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
			diff_row.add_theme_constant_override("separation", 5 if is_mob else 4)
			diff_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chamber.add_child(diff_row)
			var dw := 72.0 if is_mob else 56.0
			var dh := 26.0 if is_mob else 22.0
			for d in DIFFICULTIES:
				var did: String = d["id"]
				var dbtn := _make_word_button(d["label"], Vector2.ZERO, Vector2(dw, dh), UITheme.mob_font(8, 10))
				dbtn.custom_minimum_size = Vector2(dw, dh)
				dbtn.clip_text = true
				dbtn.pressed.connect(_on_difficulty_pressed.bind(did))
				dbtn.mouse_exited.connect(on_card_leave)
				diff_row.add_child(dbtn)
				_diff_buttons[did] = dbtn

			_diff_scale_lbl = Label.new()
			_diff_scale_lbl.position = Vector2(4.0, 34.0 if is_mob else 32.0)
			_diff_scale_lbl.set_meta("_wsize", Vector2(chamber.size.x - 8.0, 18.0))
			_diff_scale_lbl.size = Vector2(chamber.size.x - 8.0, 18.0)
			_diff_scale_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_diff_scale_lbl.add_theme_font_override("font", FONT_CODEX)
			_diff_scale_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
			_diff_scale_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			_diff_scale_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chamber.add_child(_diff_scale_lbl)
		else:
			var info_lbl := Label.new()
			info_lbl.text = spec["info"]
			info_lbl.position = Vector2(6.0, 4.0)
			info_lbl.set_meta("_wsize", Vector2(chamber.size.x - 12.0, chamber.size.y - 6.0))
			info_lbl.size = Vector2(chamber.size.x - 12.0, chamber.size.y - 6.0)
			info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			info_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			info_lbl.add_theme_font_override("font", FONT_CODEX)
			info_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
			info_lbl.add_theme_color_override("font_color", spec["tag_color"])
			info_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chamber.add_child(info_lbl)

		var mode_id: String = spec["mode"]
		var play_btn := Button.new()
		play_btn.text = "ENTER BATTLE"
		play_btn.position = Vector2(12.0, 218.0)
		play_btn.size = Vector2(card_w - 24.0, 34.0)
		play_btn.pivot_offset = play_btn.size * 0.5
		UITheme.style_medieval_button(play_btn, 11)
		_bind_button_anim(play_btn, 1.04, 0.96)
		play_btn.pressed.connect(func():
			if _view != TowerView.CARDS or _is_transitioning:
				return
			AudioManager.play("ui_click", 0.04, -4.0)
			if GameConfig.has_saved_run(mode_id):
				_load_saved_mode(mode_id, card)
			else:
				_start_mode(mode_id, card, {})
		)
		play_btn.mouse_exited.connect(on_card_leave)
		card.add_child(play_btn)
		card.set_meta("_play_btn", play_btn)

		var new_btn := Button.new()
		new_btn.text = "NEW GAME"
		new_btn.position = Vector2(12.0, 236.0)
		new_btn.size = Vector2(card_w - 24.0, 28.0)
		new_btn.pivot_offset = new_btn.size * 0.5
		new_btn.visible = false
		UITheme.style_medieval_button(new_btn, 9, Color(1.0, 0.72, 0.68))
		_bind_button_anim(new_btn, 1.04, 0.96)
		new_btn.pressed.connect(func():
			if _view != TowerView.CARDS or _is_transitioning:
				return
			AudioManager.play("ui_click", 0.04, -4.0)
			_on_new_game_requested(mode_id, card)
		)
		new_btn.mouse_exited.connect(on_card_leave)
		card.add_child(new_btn)

		_mode_save_controls[mode_id] = {
			"card": card,
			"card_w": card_w,
			"save_pill": save_pill,
			"save_lbl": save_lbl,
			"play_btn": play_btn,
			"new_btn": new_btn,
		}

		card.gui_input.connect(func(ev: InputEvent):
			if _view != TowerView.CARDS or _is_transitioning:
				return
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				if not GameConfig.has_saved_run(mode_id):
					accept_event()
					AudioManager.play("ui_click", 0.04, -4.0)
					_start_mode(mode_id, card, {})
		)

	_build_battle_relic_prep_strip(win_w, win_h)
	_refresh_difficulty_buttons()
	_refresh_mode_save_states()
	_refresh_battle_relic_prep_strip()
	TavernOverlaysScript._normalize_label_sizes.call_deferred(_cards_overlay)

	_mode_zoom_veil = ColorRect.new()
	_mode_zoom_veil.color = Color(0.01, 0.005, 0.02, 0.0)
	_mode_zoom_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mode_zoom_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_zoom_veil.z_index = 20
	_cards_overlay.add_child(_mode_zoom_veil)

	_build_overwrite_confirm()
	_build_loading_screen()

func _build_loading_screen() -> void:
	var vp_l := _vp_size()
	_loading_root = Control.new()
	_loading_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_root.pivot_offset = vp_l * 0.5
	_loading_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_root.visible = false
	_loading_root.z_index = 21
	_cards_overlay.add_child(_loading_root)

	_loading_bg = TextureRect.new()
	_loading_bg.texture = TEX_MODE_NORMAL_BG
	_loading_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_loading_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_loading_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_bg.pivot_offset = vp_l * 0.5
	_loading_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_loading_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_root.add_child(_loading_bg)

	var shade := _make_vertical_gradient_rect([
		[0.0, Color(0.03, 0.02, 0.02, 0.84)],
		[0.30, Color(0.03, 0.02, 0.02, 0.32)],
		[0.58, Color(0.03, 0.02, 0.02, 0.28)],
		[0.80, Color(0.03, 0.02, 0.02, 0.62)],
		[1.0, Color(0.02, 0.015, 0.015, 0.92)],
	], Vector2.ZERO, vp_l)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_root.add_child(shade)

	var load_stage := Control.new()
	load_stage.anchor_left = 0.5
	load_stage.anchor_right = 0.5
	load_stage.anchor_top = 0.5
	load_stage.anchor_bottom = 0.5
	load_stage.offset_left = -480.0
	load_stage.offset_right = 480.0
	load_stage.offset_top = -270.0
	load_stage.offset_bottom = 270.0
	load_stage.size = Vector2(960.0, 540.0)
	load_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_root.add_child(load_stage)

	var logo := TextureRect.new()
	logo.texture = TEX_LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(350.0, 22.0)
	logo.size = Vector2(260.0, 146.0)
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_stage.add_child(logo)

	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(250, 44, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2(355.0, 166.0)
	ribbon.size = Vector2(250.0, 44.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_stage.add_child(ribbon)

	_loading_mode_lbl = Label.new()
	_loading_mode_lbl.text = "NORMAL"
	_loading_mode_lbl.position = Vector2(355.0, 164.0)
	_loading_mode_lbl.size = Vector2(250.0, 40.0)
	_loading_mode_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_mode_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_mode_lbl.add_theme_font_override("font", FONT_PIXEL)
	_loading_mode_lbl.add_theme_font_size_override("font_size", 14)
	_loading_mode_lbl.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	_loading_mode_lbl.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	_loading_mode_lbl.add_theme_constant_override("outline_size", 4)
	_loading_mode_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_stage.add_child(_loading_mode_lbl)

	for sx in [212.0, 712.0]:
		var swords := TextureRect.new()
		swords.texture = TEX_SWORDS
		swords.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		swords.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		swords.position = Vector2(sx, 228.0)
		swords.size = Vector2(36.0, 36.0)
		swords.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		swords.mouse_filter = Control.MOUSE_FILTER_IGNORE
		load_stage.add_child(swords)

	var bar := Panel.new()
	bar.position = Vector2(260.0, 232.0)
	bar.size = Vector2(440.0, 26.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar_sb := StyleBoxFlat.new()
	bar_sb.bg_color = Color(0.07, 0.05, 0.06, 0.96)
	bar_sb.border_color = Color(0.82, 0.64, 0.32, 0.95)
	bar_sb.set_border_width_all(2)
	bar_sb.set_corner_radius_all(6)
	bar_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	bar_sb.shadow_size = 6
	bar_sb.shadow_offset = Vector2(0.0, 2.0)
	bar.add_theme_stylebox_override("panel", bar_sb)
	load_stage.add_child(bar)

	var bar_clip := Control.new()
	bar_clip.position = Vector2(4.0, 4.0)
	bar_clip.size = Vector2(LOADING_BAR_W, 18.0)
	bar_clip.clip_contents = true
	bar_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_clip)

	_loading_bar_fill = ColorRect.new()
	_loading_bar_fill.position = Vector2.ZERO
	_loading_bar_fill.size = Vector2(0.0, 18.0)
	_loading_bar_fill.color = Color(0.92, 0.70, 0.28, 1.0)
	_loading_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_clip.add_child(_loading_bar_fill)

	_loading_bar_shine = ColorRect.new()
	_loading_bar_shine.position = Vector2(0.0, 1.5)
	_loading_bar_shine.size = Vector2(0.0, 5.0)
	_loading_bar_shine.color = Color(1.0, 0.94, 0.72, 0.5)
	_loading_bar_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_clip.add_child(_loading_bar_shine)

	_loading_bar_edge = ColorRect.new()
	_loading_bar_edge.position = Vector2(0.0, 2.0)
	_loading_bar_edge.size = Vector2(4.0, 14.0)
	_loading_bar_edge.color = Color(1.0, 0.97, 0.86, 0.95)
	_loading_bar_edge.visible = false
	_loading_bar_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_clip.add_child(_loading_bar_edge)

	_loading_pct_lbl = Label.new()
	_loading_pct_lbl.text = "0%"
	_loading_pct_lbl.position = Vector2.ZERO
	_loading_pct_lbl.size = Vector2(440.0, 26.0)
	_loading_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_pct_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_pct_lbl.add_theme_font_override("font", FONT_PIXEL)
	_loading_pct_lbl.add_theme_font_size_override("font_size", 12)
	_loading_pct_lbl.add_theme_color_override("font_color", COLOR_TEXT)
	_loading_pct_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.03))
	_loading_pct_lbl.add_theme_constant_override("outline_size", 4)
	_loading_pct_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(_loading_pct_lbl)

	_loading_status_lbl = Label.new()
	_loading_status_lbl.text = "SUMMONING THE ARENA"
	_loading_status_lbl.position = Vector2(280.0, 266.0)
	_loading_status_lbl.size = Vector2(400.0, 22.0)
	_loading_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_status_lbl.add_theme_font_override("font", FONT_CODEX)
	_loading_status_lbl.add_theme_font_size_override("font_size", 16)
	_loading_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
	_loading_status_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.05))
	_loading_status_lbl.add_theme_constant_override("outline_size", 3)
	_loading_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_stage.add_child(_loading_status_lbl)

	UITheme.add_panel_divider(load_stage, Vector2(375.0, 298.0), 210.0)

	_loading_tip_lbl = Label.new()
	_loading_tip_lbl.text = "TIP: " + str(LOADING_TIPS[0])
	_loading_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loading_tip_lbl.position = Vector2(150.0, 424.0)
	_loading_tip_lbl.size = Vector2(660.0, 68.0)
	_loading_tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_tip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_tip_lbl.add_theme_font_override("font", FONT_CODEX)
	_loading_tip_lbl.add_theme_font_size_override("font_size", 16)
	_loading_tip_lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
	_loading_tip_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.05))
	_loading_tip_lbl.add_theme_constant_override("outline_size", 3)
	_loading_tip_lbl.add_theme_constant_override("line_spacing", 3)
	_loading_tip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	load_stage.add_child(_loading_tip_lbl)

func _mode_bg_texture(mode: String) -> Texture2D:
	match mode:
		GameConfig.MODE_INFINITY:
			return TEX_MODE_INFINITY_BG
		GameConfig.MODE_TOWER:
			return TEX_MODE_TOWER_BG
	return TEX_MODE_NORMAL_BG

func _set_loading_progress(v: float) -> void:
	v = clampf(v, 0.0, 1.0)
	_loading_shown = v
	if _loading_bar_fill == null:
		return
	var w: float = LOADING_BAR_W * v
	_loading_bar_fill.size = Vector2(w, 18.0)
	_loading_bar_shine.size = Vector2(maxf(w - 5.0, 0.0), 5.0)
	_loading_bar_edge.position = Vector2(clampf(w - 4.0, 0.0, LOADING_BAR_W - 4.0), 2.0)
	_loading_bar_edge.visible = v > 0.005 and v < 0.999
	_loading_pct_lbl.text = "%d%%" % roundi(v * 100.0)

func _animate_card_hover(card: Control, target_y: float, target_scale: Vector2) -> void:
	if card.has_meta("_card_tw"):
		var old_tw := card.get_meta("_card_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var hovered: bool = target_scale.x > 1.0
	var tw := card.create_tween().set_parallel(true)
	tw.tween_property(card, "position:y", target_y, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "scale", target_scale, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "modulate", Color(1.06, 1.04, 1.0, 1.0) if hovered else Color.WHITE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	card.set_meta("_card_tw", tw)

func _refresh_mode_save_states() -> void:
	var is_mob := UITheme._is_mobile_layout()
	for mode_id in _mode_save_controls.keys():
		var ctrl: Dictionary = _mode_save_controls[mode_id]
		var card_w: float = float(ctrl["card_w"])
		var save_pill: Panel = ctrl["save_pill"]
		var save_lbl: Label = ctrl["save_lbl"]
		var play_btn: Button = ctrl["play_btn"]
		var new_btn: Button = ctrl["new_btn"]
		var summary := GameConfig.get_saved_run_summary(str(mode_id))
		var has_save := bool(summary.get("exists", false))
		save_pill.visible = has_save
		new_btn.visible = has_save
		if has_save:
			var wave_num := int(summary.get("wave", 1))
			var gold_num := int(summary.get("gold", 0))
			if str(mode_id) == GameConfig.MODE_NORMAL:
				save_lbl.text = "SAVED - W%d - %dG - %s" % [wave_num, gold_num, str(summary.get("difficulty", "normal")).to_upper()]
			else:
				save_lbl.text = "SAVED - WAVE %d - %d G" % [wave_num, gold_num]
			play_btn.text = "LOAD (WAVE %d)" % wave_num
			play_btn.position = Vector2(12.0, 222.0 if is_mob else 204.0)
			play_btn.custom_minimum_size = Vector2(card_w - 24.0, 34.0 if is_mob else 30.0)
			play_btn.size = play_btn.custom_minimum_size
			play_btn.pivot_offset = play_btn.size * 0.5
			if is_mob:
				UITheme.style_medieval_button(play_btn, 12)
			else:
				UITheme.style_compact_button(play_btn, 10)
			new_btn.text = "NEW GAME"
			new_btn.position = Vector2(12.0, 259.0 if is_mob else 236.0)
			new_btn.custom_minimum_size = Vector2(card_w - 24.0, 30.0 if is_mob else 28.0)
			new_btn.size = new_btn.custom_minimum_size
			new_btn.pivot_offset = new_btn.size * 0.5
			UITheme.style_compact_button(new_btn, UITheme.mob_font(9, 11), true, Color(1.0, 0.56, 0.52))
		else:
			play_btn.text = "ENTER BATTLE"
			play_btn.position = Vector2(12.0, 236.0 if is_mob else 218.0)
			play_btn.size = Vector2(card_w - 24.0, 38.0 if is_mob else 34.0)
			play_btn.pivot_offset = play_btn.size * 0.5
			UITheme.style_medieval_button(play_btn, UITheme.mob_font(11, 13))


func _build_overwrite_confirm() -> void:
	_overwrite_overlay = Control.new()
	_overwrite_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overwrite_overlay.visible = false
	_overwrite_overlay.z_index = 30
	_overwrite_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_cards_overlay.add_child(_overwrite_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.01, 0.01, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close_overwrite_confirm()
	)
	_overwrite_overlay.add_child(dim)

	var is_mob_ow := GameConfig != null and GameConfig.is_mobile_layout()
	var box_w := 580.0 if is_mob_ow else 504.0
	var box_h := 312.0 if is_mob_ow else 268.0
	var vp_ow := _vp_size()
	var box := Panel.new()
	box.name = "OverwriteBox"
	box.position = Vector2((vp_ow.x - box_w) * 0.5, (vp_ow.y - box_h) * 0.5)
	box.size = Vector2(box_w, box_h)
	box.pivot_offset = box.size * 0.5
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_overwrite_overlay.add_child(box)

	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(268, 44, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((box_w - 268.0) * 0.5, 16.0)
	ribbon.size = Vector2(268.0, 44.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(ribbon)

	var title := Label.new()
	title.text = "OVERWRITE SAVE?"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon.size.x, 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 18 if is_mob_ow else 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	UITheme.add_panel_divider(box, Vector2((box_w - 200.0) * 0.5, 62.0), 200.0)

	var inner := VBoxContainer.new()
	inner.position = Vector2(52.0, 78.0)
	inner.size = Vector2(box_w - 104.0, box_h - 122.0)
	inner.add_theme_constant_override("separation", 14)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(inner)

	var chamber := PanelContainer.new()
	chamber.custom_minimum_size = Vector2(0.0, 76.0)
	chamber.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chamber.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chamber.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 8, 10))
	inner.add_child(chamber)

	_overwrite_body_lbl = Label.new()
	_overwrite_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overwrite_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_overwrite_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overwrite_body_lbl.add_theme_font_override("font", FONT_CODEX)
	_overwrite_body_lbl.add_theme_font_size_override("font_size", 15 if is_mob_ow else 12)
	_overwrite_body_lbl.add_theme_color_override("font_color", COLOR_TEXT)
	_overwrite_body_lbl.add_theme_constant_override("line_spacing", 3)
	chamber.add_child(_overwrite_body_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	inner.add_child(btn_row)

	var ow_btn_sz := Vector2(216.0, 48.0) if is_mob_ow else Vector2(190.0, 42.0)
	var ow_btn_fs := 13 if is_mob_ow else 11
	var ok_btn := Button.new()
	ok_btn.text = "OVERWRITE"
	ok_btn.custom_minimum_size = ow_btn_sz
	ok_btn.size = ok_btn.custom_minimum_size
	ok_btn.pivot_offset = ok_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(ok_btn, ow_btn_fs, Color(1.0, 0.45, 0.40))
	_bind_button_anim(ok_btn, 1.04, 0.96)
	ok_btn.pressed.connect(_confirm_overwrite_start)
	btn_row.add_child(ok_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCEL"
	cancel_btn.custom_minimum_size = ow_btn_sz
	cancel_btn.size = cancel_btn.custom_minimum_size
	cancel_btn.pivot_offset = cancel_btn.custom_minimum_size * 0.5
	UITheme.style_medieval_button(cancel_btn, ow_btn_fs, Color(0.84, 0.82, 0.86))
	_bind_button_anim(cancel_btn, 1.04, 0.96)
	cancel_btn.pressed.connect(_close_overwrite_confirm)
	btn_row.add_child(cancel_btn)


func _on_new_game_requested(mode_id: String, card: Control) -> void:
	if not GameConfig.has_saved_run(mode_id):
		_start_mode(mode_id, card, {})
		return
	var summary := GameConfig.get_saved_run_summary(mode_id)
	var old_mode := GameConfig.mode
	GameConfig.mode = mode_id
	var label := GameConfig.mode_label()
	GameConfig.mode = old_mode
	_pending_overwrite_mode = mode_id
	_pending_overwrite_card = card
	if _overwrite_body_lbl != null:
		_overwrite_body_lbl.text = "Starting a new %s run will replace your saved Wave %d (%d G) progress. Continue?" % [
			label,
			int(summary.get("wave", 1)),
			int(summary.get("gold", 0)),
		]
	if _overwrite_overlay != null:
		_overwrite_overlay.visible = true
		var obox := _overwrite_overlay.get_node_or_null("OverwriteBox") as Control
		if obox != null:
			obox.scale = Vector2(0.90, 0.90)
			obox.modulate.a = 0.0
			var otw := create_tween().set_parallel(true)
			otw.set_ignore_time_scale(true)
			otw.tween_property(obox, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			otw.tween_property(obox, "modulate:a", 1.0, 0.14)


func _close_overwrite_confirm() -> void:
	_pending_overwrite_mode = ""
	_pending_overwrite_card = null
	if _overwrite_overlay != null:
		_overwrite_overlay.visible = false


func _confirm_overwrite_start() -> void:
	var mode_id := _pending_overwrite_mode
	var card := _pending_overwrite_card
	_close_overwrite_confirm()
	if mode_id != "":
		AudioManager.play("ui_click", 0.04, -3.0)
		_start_mode(mode_id, card, {})


func _load_saved_mode(mode_id: String, card: Control) -> void:
	var loaded := GameConfig.load_run_state(mode_id)
	if loaded.is_empty():
		_refresh_mode_save_states()
		_start_mode(mode_id, card, {})
		return
	_start_mode(mode_id, card, loaded)


func _build_battle_relic_prep_strip(win_w: float, win_h: float) -> void:
	var is_mob_strip := UITheme._is_mobile_layout()
	var strip := Panel.new()
	strip.position = Vector2(18.0, win_h - (58.0 if is_mob_strip else 56.0))
	strip.size = Vector2(win_w - 36.0, 42.0)
	strip.mouse_filter = Control.MOUSE_FILTER_STOP
	strip.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.08, 0.055, 0.04, 0.94), UITheme.GOLD_BORDER, 1, 6
	))
	_cards_window.add_child(strip)

	var title_lbl := Label.new()
	title_lbl.clip_text = true
	title_lbl.add_theme_font_override("font", FONT_PIXEL)
	title_lbl.add_theme_font_size_override("font_size", 8)
	title_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	title_lbl.text = "RUN RELICS"
	title_lbl.position = Vector2(10.0, 5.0)
	var title_sz := Vector2(116.0, 14.0)
	title_lbl.set_meta("_wsize", title_sz)
	title_lbl.size = title_sz
	strip.add_child(title_lbl)

	_relic_prep_summary_lbl = Label.new()
	_relic_prep_summary_lbl.clip_text = true
	_relic_prep_summary_lbl.add_theme_font_override("font", FONT_PIXEL)
	_relic_prep_summary_lbl.add_theme_font_size_override("font_size", 7)
	_relic_prep_summary_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	_relic_prep_summary_lbl.text = "0/%d ARMED" % GameConfig.MAX_ACTIVE_RELICS_PER_RUN
	_relic_prep_summary_lbl.position = Vector2(10.0, 22.0)
	var sum_w := 130.0 if is_mob_strip else 116.0
	_relic_prep_summary_lbl.set_meta("_wsize", Vector2(sum_w, 14.0))
	_relic_prep_summary_lbl.size = Vector2(sum_w, 14.0)
	strip.add_child(_relic_prep_summary_lbl)

	var slot_x0 := 146.0 if is_mob_strip else 132.0
	var slot_w := 32.0 if is_mob_strip else 30.0
	var slot_step := slot_w + 4.0
	_relic_prep_slots.clear()
	for i in range(GameConfig.MAX_ACTIVE_RELICS_PER_RUN):
		var slot := Panel.new()
		slot.position = Vector2(slot_x0 + float(i) * slot_step, 6.0)
		slot.size = Vector2(slot_w, 30.0)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			Color(0.05, 0.035, 0.025, 0.92), Color(0.38, 0.28, 0.16, 0.8), 1, 5
		))
		strip.add_child(slot)

		var tex := TextureRect.new()
		tex.position = Vector2((slot_w - 22.0) * 0.5, 4.0)
		tex.size = Vector2(22.0, 22.0)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(tex)

		var empty_lbl := Label.new()
		empty_lbl.clip_text = true
		empty_lbl.add_theme_font_override("font", FONT_PIXEL)
		empty_lbl.add_theme_font_size_override("font_size", 10)
		empty_lbl.add_theme_color_override("font_color", Color(0.55, 0.44, 0.28, 0.5))
		empty_lbl.text = "+"
		empty_lbl.position = Vector2(0.0, 4.0)
		empty_lbl.size = Vector2(slot_w, 22.0)
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.add_child(empty_lbl)

		_relic_prep_slots.append({"panel": slot, "tex": tex, "empty": empty_lbl})

	_relic_prep_btn = Button.new()
	var prep_btn_w := 98.0 if is_mob_strip else 88.0
	var prep_btn_h := 24.0
	var prep_btn_x := slot_x0 + float(GameConfig.MAX_ACTIVE_RELICS_PER_RUN) * slot_step + 6.0
	_relic_prep_btn.clip_text = true
	_relic_prep_btn.focus_mode = Control.FOCUS_NONE
	_relic_prep_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_relic_prep_btn.add_theme_font_override("font", FONT_PIXEL)
	_relic_prep_btn.add_theme_font_size_override("font_size", 7)
	_relic_prep_btn.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_relic_prep_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.80))
	_relic_prep_btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.32, 0.09, 0.09, 0.96), UITheme.GOLD_BORDER, 1, 5))
	_relic_prep_btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.44, 0.13, 0.12, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	_relic_prep_btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.24, 0.07, 0.07, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	_relic_prep_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_relic_prep_btn.text = "VAULT (0)"
	_relic_prep_btn.position = Vector2(prep_btn_x, (strip.size.y - prep_btn_h) * 0.5)
	_relic_prep_btn.custom_minimum_size = Vector2(prep_btn_w, prep_btn_h)
	_relic_prep_btn.set_meta("_bsize", Vector2(prep_btn_w, prep_btn_h))
	_relic_prep_btn.size = Vector2(prep_btn_w, prep_btn_h)
	_relic_prep_btn.pivot_offset = Vector2(prep_btn_w * 0.5, prep_btn_h * 0.5)
	_relic_prep_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -3.0)
		if _relic_vault_panel != null:
			_relic_vault_panel.open(true)
	)
	strip.add_child(_relic_prep_btn)

	var div1 := ColorRect.new()
	var div1_x := prep_btn_x + prep_btn_w + 8.0
	div1.position = Vector2(div1_x, 7.0)
	div1.size = Vector2(1.0, strip.size.y - 14.0)
	div1.color = Color(0.56, 0.42, 0.22, 0.45)
	div1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(div1)

	# Middle Compartment: Merged Champion Card (Max 1/run)
	var champ_x := div1_x + 9.0
	var champ_lbl := Label.new()
	champ_lbl.clip_text = true
	champ_lbl.add_theme_font_override("font", FONT_PIXEL)
	champ_lbl.add_theme_font_size_override("font_size", 8)
	champ_lbl.add_theme_color_override("font_color", Color(0.84, 0.68, 1.0))
	champ_lbl.text = "CHAMPION"
	champ_lbl.position = Vector2(champ_x, 6.0)
	champ_lbl.set_meta("_wsize", Vector2(72.0, 14.0))
	champ_lbl.size = Vector2(72.0, 14.0)
	strip.add_child(champ_lbl)

	var champ_sub := Label.new()
	champ_sub.clip_text = true
	champ_sub.add_theme_font_override("font", FONT_PIXEL)
	champ_sub.add_theme_font_size_override("font_size", 6)
	champ_sub.add_theme_color_override("font_color", Color(0.68, 0.56, 0.84))
	champ_sub.text = "1 MAX / RUN"
	champ_sub.position = Vector2(champ_x, 22.0)
	champ_sub.set_meta("_wsize", Vector2(72.0, 14.0))
	champ_sub.size = Vector2(72.0, 14.0)
	strip.add_child(champ_sub)

	var m_slot := Button.new()
	m_slot.clip_text = true
	m_slot.text = ""
	m_slot.position = Vector2(champ_x + 76.0, 6.0)
	m_slot.size = Vector2(34.0 if is_mob_strip else 32.0, 30.0)
	m_slot.focus_mode = Control.FOCUS_NONE
	m_slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	m_slot.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.06, 0.04, 0.08, 0.94), Color(0.56, 0.36, 0.78, 0.75), 1, 5))
	m_slot.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.12, 0.07, 0.16, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	m_slot.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.09, 0.05, 0.12, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 5))
	m_slot.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	m_slot.pressed.connect(_open_merged_card_picker)
	strip.add_child(m_slot)

	var m_tex := TextureRect.new()
	m_tex.position = Vector2((m_slot.size.x - 22.0) * 0.5, 4.0)
	m_tex.size = Vector2(22.0, 22.0)
	m_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	m_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	m_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	m_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_slot.add_child(m_tex)

	var m_empty := Label.new()
	m_empty.clip_text = true
	m_empty.add_theme_font_override("font", FONT_PIXEL)
	m_empty.add_theme_font_size_override("font_size", 6)
	m_empty.add_theme_color_override("font_color", Color(0.76, 0.62, 0.96, 0.78))
	m_empty.text = "PICK"
	m_empty.position = Vector2(0.0, 4.0)
	m_empty.size = Vector2(m_slot.size.x, 22.0)
	m_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	m_empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_slot.add_child(m_empty)
	_merged_prep_slot = {"btn": m_slot, "tex": m_tex, "empty": m_empty}

	var div2 := ColorRect.new()
	var div2_x := m_slot.position.x + m_slot.size.x + 10.0
	div2.position = Vector2(div2_x, 7.0)
	div2.size = Vector2(1.0, strip.size.y - 14.0)
	div2.color = Color(0.56, 0.42, 0.22, 0.45)
	div2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(div2)

	# Right Compartment: Banked Run Gold
	var bank_x := div2_x + 10.0
	var bank_w := maxf(80.0, strip.size.x - bank_x - 10.0)
	var bank_hdr := Label.new()
	bank_hdr.clip_text = true
	bank_hdr.add_theme_font_override("font", FONT_PIXEL)
	bank_hdr.add_theme_font_size_override("font_size", 7)
	bank_hdr.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	bank_hdr.text = "BANKED GOLD"
	bank_hdr.position = Vector2(bank_x, 6.0)
	bank_hdr.set_meta("_wsize", Vector2(bank_w, 13.0))
	bank_hdr.size = Vector2(bank_w, 13.0)
	strip.add_child(bank_hdr)

	_banked_gold_badge = Label.new()
	_banked_gold_badge.clip_text = true
	_banked_gold_badge.add_theme_font_override("font", FONT_PIXEL)
	_banked_gold_badge.add_theme_font_size_override("font_size", 8)
	_banked_gold_badge.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_banked_gold_badge.text = "0G BANKED"
	_banked_gold_badge.position = Vector2(bank_x, 21.0)
	_banked_gold_badge.set_meta("_wsize", Vector2(bank_w, 15.0))
	_banked_gold_badge.size = Vector2(bank_w, 15.0)
	_banked_gold_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banked_gold_badge.visible = true
	strip.add_child(_banked_gold_badge)

	_build_merged_picker_modal()

func _refresh_battle_relic_prep_strip() -> void:
	var prepared: Array[String] = GameConfig.get_prepared_relics()
	var vault_count: int = GameConfig.get_vault_relics().size()
	if _relic_prep_summary_lbl != null:
		var sum_sz := _relic_prep_summary_lbl.size
		if prepared.is_empty():
			_relic_prep_summary_lbl.text = "0/%d ARMED (1-RUN)" % GameConfig.MAX_ACTIVE_RELICS_PER_RUN
			_relic_prep_summary_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		else:
			_relic_prep_summary_lbl.text = "%d/%d ARMED (1-RUN)" % [prepared.size(), GameConfig.MAX_ACTIVE_RELICS_PER_RUN]
			_relic_prep_summary_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		_relic_prep_summary_lbl.size = Vector2(sum_sz.x if sum_sz.x > 10.0 else 118.0, 14.0)
	var slot_items: Array[String] = ["", "", ""]
	for rid in prepared:
		var s_idx := RelicCatalogScript.get_loadout_slot_index(rid)
		if s_idx >= 0 and s_idx < slot_items.size() and slot_items[s_idx] == "":
			slot_items[s_idx] = rid
	for i in range(_relic_prep_slots.size()):
		var slot: Dictionary = _relic_prep_slots[i]
		var panel: Panel = slot["panel"]
		var tex: TextureRect = slot["tex"]
		var empty_lbl: Label = slot["empty"]
		var rid := slot_items[i] if i < slot_items.size() else ""
		var tier_short := RelicCatalogScript.get_loadout_slot_short_label(i)
		var tier_full := RelicCatalogScript.get_loadout_slot_label(i)
		var tier_col := RelicCatalogScript.get_loadout_slot_color(i)
		if rid != "":
			var info: Dictionary = RelicCatalogScript.get_relic(rid)
			var col: Color = RelicCatalogScript.get_rarity_color(str(info.get("rarity", "Common")))
			tex.texture = RelicCatalogScript.load_icon(rid)
			tex.visible = true
			empty_lbl.visible = false
			panel.tooltip_text = "%s (%s)\n%s" % [str(info.get("name", rid)), str(info.get("rarity", "")), str(info.get("desc", ""))]
			panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				Color(0.11, 0.08, 0.04, 0.96), col, 2, 5
			))
		else:
			tex.texture = null
			tex.visible = false
			empty_lbl.visible = true
			empty_lbl.text = "+" if tier_short == "" else ("C/U" if i == 0 else ("R/E" if i == 1 else "LEG"))
			empty_lbl.add_theme_font_size_override("font_size", 7)
			empty_lbl.add_theme_color_override("font_color", Color(tier_col.r, tier_col.g, tier_col.b, 0.65))
			panel.tooltip_text = "Empty %s Slot — Open Relic Vault to bring 1 %s relic." % [tier_full, tier_full.to_lower()]
			panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				Color(0.05, 0.035, 0.025, 0.92), Color(tier_col.r, tier_col.g, tier_col.b, 0.45), 1, 5
			))
	if _relic_prep_btn != null:
		_relic_prep_btn.text = "VAULT (%d)" % vault_count
	_refresh_merged_prep_slot()


func _get_merged_card_icon_spec(mc: Dictionary) -> String:
	var form_val: CardData.AscendedForm = int(mc.get("form", CardData.AscendedForm.NONE)) as CardData.AscendedForm
	var is_j := bool(mc.get("is_joker", false))
	var is_m := bool(mc.get("is_moon", false))
	var s := int(mc.get("suit", 0))
	var prefix := CardData.get_form_portrait_prefix(form_val)
	if is_j:
		var j_var := "MoonJoker" if is_m else "SunJoker"
		var p := "res://assets/sprites/units/%s%s.png" % [prefix, j_var]
		if ResourceLoader.exists(p):
			return p
		return "card:joker_moon" if is_m else "card:joker_sun"
	var suit_name: String = {
		CardData.Suit.SPADE: "Wyvern",
		CardData.Suit.HEART: "Phoenix",
		CardData.Suit.CLUB: "Golem",
		CardData.Suit.DIAMOND: "Elf",
	}.get(s, "Wyvern")
	var spath := "res://assets/sprites/units/%s%s.png" % [prefix, suit_name]
	if ResourceLoader.exists(spath):
		return spath
	return "card:spade:14"


func _refresh_merged_prep_slot() -> void:
	if _merged_prep_slot.is_empty():
		return
	var btn: Button = _merged_prep_slot["btn"]
	var tex: TextureRect = _merged_prep_slot["tex"]
	var empty_lbl: Label = _merged_prep_slot["empty"]
	var armed: Dictionary = GameConfig.prepared_merged_card
	var owned_n := GameConfig.owned_merged_cards.size()
	if not armed.is_empty():
		var rarity := str(armed.get("rarity", "RARE"))
		var r_col := RelicCatalogScript.get_rarity_color(rarity)
		tex.texture = CardArt.load_icon_spec(_get_merged_card_icon_spec(armed))
		tex.visible = true
		empty_lbl.visible = false
		btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.10, 0.06, 0.14, 0.96), r_col, 2, 5))
		btn.tooltip_text = "Merged Champion: %s (%s)\nStarts in your Wave 1 hand! Click to swap or unequip." % [str(armed.get("name", "Champion")), rarity]
	else:
		tex.texture = null
		tex.visible = false
		empty_lbl.visible = true
		empty_lbl.text = "M(%d)" % owned_n if owned_n > 0 else "MERG"
		btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.06, 0.04, 0.08, 0.94), Color(0.56, 0.36, 0.78, 0.75), 1, 5))
		btn.tooltip_text = "Merged Champion Slot (Max 1/run) — Buy discovered Merged Cards in Moon Joker Shop!" if owned_n == 0 else "Click to equip 1 of your %d Merged Cards for this run!" % owned_n
	if _banked_gold_badge != null and is_instance_valid(_banked_gold_badge):
		_banked_gold_badge.visible = true
		if GameConfig.deposited_run_gold > 0:
			_banked_gold_badge.text = "+%dG READY" % GameConfig.deposited_run_gold
			_banked_gold_badge.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		else:
			_banked_gold_badge.text = "0G BANKED"
			_banked_gold_badge.add_theme_color_override("font_color", Color(0.55, 0.48, 0.36, 0.78))


func _build_merged_picker_modal() -> void:
	_merged_picker_overlay = Control.new()
	_merged_picker_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_merged_picker_overlay.visible = false
	_merged_picker_overlay.z_index = 132
	_merged_picker_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_cards_overlay.add_child(_merged_picker_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.01, 0.005, 0.02, 0.74)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_merged_picker_overlay.visible = false
	)
	_merged_picker_overlay.add_child(dim)

	var win := Panel.new()
	win.size = Vector2(360.0, 290.0)
	win.position = (_vp_size() - win.size) * 0.5
	win.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_BRIGHT, 2, 8))
	_merged_picker_overlay.add_child(win)

	var hdr := Label.new()
	hdr.text = "MERGED CHAMPION SLOT (MAX 1)"
	hdr.position = Vector2(12.0, 10.0)
	hdr.size = Vector2(win.size.x - 24.0, 20.0)
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_override("font", FONT_PIXEL)
	hdr.add_theme_font_size_override("font_size", 10)
	hdr.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	win.add_child(hdr)

	var sc := ScrollContainer.new()
	sc.position = Vector2(14.0, 38.0)
	sc.size = Vector2(win.size.x - 28.0, 200.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	win.add_child(sc)
	UITheme.style_scrollbar(sc)

	_merged_picker_list = VBoxContainer.new()
	_merged_picker_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_merged_picker_list.add_theme_constant_override("separation", 6)
	sc.add_child(_merged_picker_list)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.position = Vector2(win.size.x * 0.5 - 55.0, 246.0)
	close_btn.size = Vector2(110.0, 32.0)
	UITheme.style_primary_button(close_btn, 9)
	close_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -5.0)
		_merged_picker_overlay.visible = false
	)
	win.add_child(close_btn)


func _open_merged_card_picker() -> void:
	if _merged_picker_overlay == null or _merged_picker_list == null:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	for ch in _merged_picker_list.get_children():
		_merged_picker_list.remove_child(ch)
		ch.queue_free()

	var armed := GameConfig.prepared_merged_card
	if not armed.is_empty():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.text = "ARMED: %s (★%d)" % [str(armed.get("name", "Champion")), int(armed.get("tier", 3))]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_override("font", FONT_CODEX)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		row.add_child(lbl)
		var unbtn := Button.new()
		unbtn.text = "UNEQUIP"
		unbtn.custom_minimum_size = Vector2(84.0, 26.0)
		UITheme.style_compact_button(unbtn, 8, false, Color(1.0, 0.58, 0.48))
		unbtn.pressed.connect(func():
			AudioManager.play("ui_click", 0.04, -5.0)
			GameConfig.unarm_merged_card()
			_refresh_merged_prep_slot()
			_open_merged_card_picker()
		)
		row.add_child(unbtn)
		_merged_picker_list.add_child(row)

	var owned := GameConfig.owned_merged_cards
	if owned.is_empty() and armed.is_empty():
		var empty_l := Label.new()
		empty_l.text = "No Merged Cards in locker.\nBuy random discovered Merged Cards in Moon Joker Shop (100+ Shards)!"
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_l.add_theme_font_override("font", FONT_CODEX)
		empty_l.add_theme_font_size_override("font_size", 11)
		empty_l.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		_merged_picker_list.add_child(empty_l)
	else:
		for i in range(owned.size()):
			var mc := owned[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var ico := TextureRect.new()
			ico.texture = CardArt.load_icon_spec(_get_merged_card_icon_spec(mc))
			ico.custom_minimum_size = Vector2(28.0, 28.0)
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(ico)
			var lbl := Label.new()
			lbl.text = "%s (★%d)" % [str(mc.get("name", "Champion")), int(mc.get("tier", 3))]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.add_theme_font_override("font", FONT_CODEX)
			lbl.add_theme_font_size_override("font_size", 11)
			lbl.add_theme_color_override("font_color", RelicCatalogScript.get_rarity_color(str(mc.get("rarity", "RARE"))))
			row.add_child(lbl)
			var eqbtn := Button.new()
			eqbtn.text = "EQUIP"
			eqbtn.custom_minimum_size = Vector2(76.0, 26.0)
			UITheme.style_compact_button(eqbtn, 8, true)
			var idx := i
			eqbtn.pressed.connect(func():
				AudioManager.play("magic_ui_1", 0.04, -4.0)
				GameConfig.arm_merged_card_from_owned(idx)
				_refresh_merged_prep_slot()
				_merged_picker_overlay.visible = false
			)
			row.add_child(eqbtn)
			_merged_picker_list.add_child(row)
	_merged_picker_overlay.visible = true

func _open_mode_cards() -> void:
	if _view != TowerView.CARDS:
		return
	_close_overwrite_confirm()
	_refresh_difficulty_buttons()
	_refresh_mode_save_states()
	_refresh_battle_relic_prep_strip()
	TavernOverlaysScript._normalize_label_sizes.call_deferred(_cards_overlay)
	AudioManager.play("ui_click", 0.04, -3.0)
	for card in _mode_cards:
		var home_y: float = float(card.get_meta("_home_y", 74.0))
		card.position.y = home_y
		card.scale = Vector2.ONE
		card.modulate = Color.WHITE
	var dim := _cards_overlay.get_child(0) as ColorRect
	UITheme.animate_floating_open(_cards_overlay, dim, _cards_window, 0.52)

func _close_mode_cards() -> void:
	if _view != TowerView.CARDS or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	var dim := _cards_overlay.get_child(0) as ColorRect
	UITheme.animate_floating_close(_cards_overlay, dim, _cards_window, func(): _begin_return_to_hub())

func _make_word_button(text: String, pos: Vector2, btn_size: Vector2, font_size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = btn_size
	btn.pivot_offset = btn_size * 0.5
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.add_theme_font_override("font", FONT_PIXEL)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	btn.add_theme_constant_override("shadow_offset_y", 2)
	_apply_diff_pill_style(btn, UITheme.OAK_DARK, UITheme.BRONZE_MUTED)
	_bind_button_anim(btn, 1.06, 0.95)
	return btn

func _apply_diff_pill_style(btn: Button, bg: Color, border: Color) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg.lightened(0.10) if state == "hover" else (bg.darkened(0.12) if state == "pressed" else bg)
		sb.border_color = border.lightened(0.16) if state == "hover" else border
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 4.0
		sb.content_margin_right = 4.0
		sb.content_margin_top = 1.0
		sb.content_margin_bottom = 2.0
		btn.add_theme_stylebox_override(state, sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _refresh_difficulty_buttons() -> void:
	for id in _diff_buttons.keys():
		var btn: Button = _diff_buttons[id]
		var selected: bool = id == GameConfig.difficulty
		if selected:
			match id:
				"easy":
					_apply_diff_pill_style(btn, UITheme.GREEN_BG, UITheme.GREEN_BORDER)
					btn.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
				"hard":
					_apply_diff_pill_style(btn, UITheme.BURGUNDY_BG, UITheme.BURGUNDY_BORDER)
					btn.add_theme_color_override("font_color", Color(1.0, 0.80, 0.72))
				_:
					_apply_diff_pill_style(btn, Color(0.24, 0.16, 0.06, 0.96), UITheme.GOLD_BORDER_BRIGHT)
					btn.add_theme_color_override("font_color", COLOR_GOLD)
			btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
		else:
			_apply_diff_pill_style(btn, UITheme.OAK_DARK, UITheme.BRONZE_MUTED)
			btn.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			btn.add_theme_color_override("font_hover_color", COLOR_TEXT)
		btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.92, 0.60))
	if _diff_scale_lbl != null:
		_diff_scale_lbl.text = "Enemy HP & DMG Scale: %.2fx" % GameConfig.enemy_scale()

func _on_difficulty_pressed(id: String) -> void:
	GameConfig.difficulty = id
	AudioManager.play("ui_toggle", 0.04, -5.0)
	_refresh_difficulty_buttons()
	TavernOverlaysScript._normalize_label_sizes.call_deferred(_cards_overlay)

# ---------------------------------------------------------------------------
# ARCANE EMPORIUM OVERLAY (ZOOMED MOON JOKER SHOP)
# ---------------------------------------------------------------------------

func _set_shop_dialogue(text: String) -> void:
	if _shop_dialogue_lbl == null or not is_instance_valid(_shop_dialogue_lbl):
		return
	if _shop_dialogue_tw != null and _shop_dialogue_tw.is_valid():
		_shop_dialogue_tw.kill()
	var is_mob_dlg := GameConfig != null and GameConfig.is_mobile_layout()
	var dlg_w: float = 336.0 if is_mob_dlg else 376.0
	var dlg_font: Font = _shop_dialogue_lbl.get_theme_font("font")
	var dlg_fs: int = _shop_dialogue_lbl.get_theme_font_size("font_size")
	var dlg_h: float = dlg_font.get_height(dlg_fs)
	var wrapped: Vector2 = dlg_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, dlg_w, dlg_fs, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
	var lines_n: int = maxi(int(ceil(wrapped.y / maxf(dlg_h, 1.0))), 1)
	_shop_dialogue_lbl.text = ""
	_shop_dialogue_lbl.custom_minimum_size = Vector2(dlg_w, float(lines_n) * (dlg_h + 3.0) + 4.0)
	if _shop_dialogue_panel != null and is_instance_valid(_shop_dialogue_panel):
		_shop_dialogue_panel.reset_size()
	_shop_dialogue_tw = create_tween()
	var step: int = 2
	for i in range(0, text.length(), step):
		var next_len: int = mini(i + step, text.length())
		_shop_dialogue_tw.tween_callback(func():
			if _shop_dialogue_lbl != null and is_instance_valid(_shop_dialogue_lbl):
				_shop_dialogue_lbl.text = text.substr(0, next_len)
		)
		_shop_dialogue_tw.tween_interval(0.01)

func _play_shop_joker_cast() -> void:
	if _tavern_hub != null:
		_tavern_hub.play_merchant_cast()

func _play_shop_joker_deny() -> void:
	if _tavern_hub != null:
		_tavern_hub.play_merchant_deny(str(MOON_JOKER_POPS[_shop_deny_idx % MOON_JOKER_POPS.size()]))

func _build_shop_overlay() -> void:
	_shop_overlay = Control.new()
	_shop_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop_overlay.visible = false
	_shop_overlay.z_index = 115
	_shop_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shop_overlay)

	var vp_sh := _vp_size()
	var is_mob_shop := GameConfig != null and GameConfig.is_mobile_layout()
	var panel_w := 568.0 if is_mob_shop else 518.0
	var panel_h := 508.0 if is_mob_shop else 472.0
	var shop_x := maxf(vp_sh.x - panel_w - 14.0, 378.0) if is_mob_shop else maxf(vp_sh.x - panel_w - 14.0, 428.0)
	var shop_y := clampf((vp_sh.y - panel_h) * 0.5, 14.0, 34.0)
	_shop_panel = Panel.new()
	_shop_panel.position = Vector2(shop_x, shop_y)
	_shop_panel.pivot_offset = Vector2(panel_w * 0.5, panel_h * 0.5)
	_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_shop_panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_shop_panel.size = Vector2(panel_w, panel_h)
	_shop_panel.set_meta("_shop_home_x", shop_x)
	_shop_overlay.add_child(_shop_panel)

	# Merchant dialogue box anchored neatly below the counter close-up.
	_shop_dialogue_panel = PanelContainer.new()
	_shop_dialogue_panel.position = Vector2(maxf(12.0, shop_x - 368.0), vp_sh.y - 138.0) if is_mob_shop else Vector2(maxf(18.0, shop_x - 410.0), vp_sh.y - 128.0)
	_shop_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bubble_sb := UITheme.make_box_sb(Color(0.055, 0.035, 0.026, 0.94), UITheme.GOLD_BORDER, 2, 8, 10)
	bubble_sb.content_margin_left = 12.0
	bubble_sb.content_margin_right = 12.0
	bubble_sb.content_margin_top = 8.0
	bubble_sb.content_margin_bottom = 10.0
	_shop_dialogue_panel.add_theme_stylebox_override("panel", bubble_sb)
	_shop_overlay.add_child(_shop_dialogue_panel)

	var bubble_box := VBoxContainer.new()
	bubble_box.add_theme_constant_override("separation", 3)
	bubble_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_dialogue_panel.add_child(bubble_box)

	var bubble_head := Label.new()
	bubble_head.text = "ARCANE JOKER - EMPORIUM KEEPER"
	bubble_head.add_theme_font_override("font", FONT_PIXEL)
	bubble_head.add_theme_font_size_override("font_size", 11 if is_mob_shop else 9)
	bubble_head.add_theme_color_override("font_color", COLOR_GOLD)
	bubble_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_box.add_child(bubble_head)

	_shop_dialogue_lbl = Label.new()
	_shop_dialogue_lbl.text = ""
	_shop_dialogue_lbl.custom_minimum_size = Vector2(336.0 if is_mob_shop else 376.0, 52.0 if is_mob_shop else 40.0)
	_shop_dialogue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_dialogue_lbl.add_theme_font_override("font", FONT_CODEX)
	_shop_dialogue_lbl.add_theme_font_size_override("font_size", 14 if is_mob_shop else 11)
	_shop_dialogue_lbl.add_theme_color_override("font_color", COLOR_TEXT)
	_shop_dialogue_lbl.add_theme_constant_override("line_spacing", 3)
	_shop_dialogue_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_box.add_child(_shop_dialogue_lbl)

	TavernOverlaysScript._add_ribbon_header(_shop_panel, panel_w, "ARCANE EMPORIUM", 320.0 if is_mob_shop else 300.0)

	# 3 Category Tabs
	_shop_tab_buttons.clear()
	var tab_w := 170.0 if is_mob_shop else 152.0
	var tab_h := 34.0 if is_mob_shop else 28.0
	var tab_gap := 8.0
	var tab_x0 := (panel_w - (tab_w * 3.0 + tab_gap * 2.0)) * 0.5
	for i in range(EMPORIUM_CATEGORIES.size()):
		var cat: Dictionary = EMPORIUM_CATEGORIES[i]
		var tbtn := Button.new()
		tbtn.text = str(cat["label"])
		tbtn.position = Vector2(tab_x0 + (tab_w + tab_gap) * i, 66.0)
		tbtn.size = Vector2(tab_w, tab_h)
		tbtn.custom_minimum_size = Vector2(tab_w, tab_h)
		tbtn.set_meta("_bsize", Vector2(tab_w, tab_h))
		UITheme.style_tab_button(tbtn, i == 0, 12 if is_mob_shop else 9)
		var idx := i
		tbtn.pressed.connect(func(): _select_shop_category(idx, true))
		_shop_panel.add_child(tbtn)
		_shop_tab_buttons.append(tbtn)

	# Scrollable Catalog Grid inside recessed oak chamber
	var cat_h := 304.0 if is_mob_shop else 284.0
	var catalog_box := Panel.new()
	catalog_box.position = Vector2(18.0, 106.0 if is_mob_shop else 104.0)
	catalog_box.size = Vector2(panel_w - 36.0, cat_h)
	catalog_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
	_shop_panel.add_child(catalog_box)

	_shop_scroll = ScrollContainer.new()
	_shop_scroll.position = Vector2(10.0, 10.0)
	_shop_scroll.size = Vector2(catalog_box.size.x - 20.0, catalog_box.size.y - 20.0)
	_shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	catalog_box.add_child(_shop_scroll)
	UITheme.style_scrollbar(_shop_scroll)

	_shop_grid = GridContainer.new()
	_shop_grid.columns = 3
	_shop_grid.add_theme_constant_override("h_separation", 10)
	_shop_grid.add_theme_constant_override("v_separation", 10)
	_shop_scroll.add_child(_shop_grid)

	_shop_empty_lbl = Label.new()
	_shop_empty_lbl.text = "No Merged Champions discovered yet (Straight up to Straight Flush).\nFuse 5-card hands in battle first, then buy discovered champions here!"
	_shop_empty_lbl.position = Vector2(28.0, 74.0)
	_shop_empty_lbl.size = Vector2(catalog_box.size.x - 56.0, 120.0)
	_shop_empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shop_empty_lbl.add_theme_font_override("font", FONT_CODEX)
	_shop_empty_lbl.add_theme_font_size_override("font_size", 13 if is_mob_shop else 12)
	_shop_empty_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	_shop_empty_lbl.visible = false
	catalog_box.add_child(_shop_empty_lbl)

	_build_coin_machine_view(catalog_box)

	# Bottom Purchase & Treasury Bar
	var bar_y := 414.0 if is_mob_shop else 394.0
	var bar_h := 40.0 if is_mob_shop else 36.0
	var action_row := HBoxContainer.new()
	action_row.position = Vector2(18.0, bar_y)
	action_row.size = Vector2(panel_w - 36.0, bar_h)
	action_row.add_theme_constant_override("separation", 10)
	_shop_panel.add_child(action_row)

	var gold_pill := PanelContainer.new()
	gold_pill.custom_minimum_size = Vector2(132.0 if is_mob_shop else 122.0, bar_h)
	gold_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.11, 0.065, 0.038, 0.96), UITheme.GOLD_BORDER, 1, 5, 4))
	action_row.add_child(gold_pill)

	var g_hb := HBoxContainer.new()
	g_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	g_hb.add_theme_constant_override("separation", 5)
	gold_pill.add_child(g_hb)

	_shop_currency_ico = TextureRect.new()
	_shop_currency_ico.name = "EmporiumCurrencyIcon"
	_shop_currency_ico.texture = TavernHubScript.TEX_EMBER
	_shop_currency_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shop_currency_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_shop_currency_ico.custom_minimum_size = Vector2(16.0, 16.0)
	_shop_currency_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g_hb.add_child(_shop_currency_ico)

	_shop_treasury_lbl = Label.new()
	_shop_treasury_lbl.text = "%d SHARDS" % GameConfig.forge_embers
	_shop_treasury_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shop_treasury_lbl.add_theme_font_override("font", FONT_PIXEL)
	_shop_treasury_lbl.add_theme_font_size_override("font_size", 10 if is_mob_shop else 9)
	_shop_treasury_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	g_hb.add_child(_shop_treasury_lbl)

	_shop_buy_btn = Button.new()
	_shop_buy_btn.name = "EmporiumBuyBtn"
	_shop_buy_btn.text = "SELECT A RELIC"
	_shop_buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_buy_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_buy_btn.clip_text = true
	UITheme.style_confirm_button(_shop_buy_btn, 10 if is_mob_shop else 9)
	_shop_buy_btn.pressed.connect(_on_shop_buy_pressed)
	action_row.add_child(_shop_buy_btn)

	_shop_vault_btn = Button.new()
	_shop_vault_btn.name = "EmporiumRerollBtn"
	_shop_vault_btn.text = "REROLL (%dG)" % GameConfig.MERGED_SHOP_REROLL_GOLD
	_shop_vault_btn.custom_minimum_size = Vector2(138.0 if is_mob_shop else 128.0, bar_h)
	_shop_vault_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_vault_btn.clip_text = true
	_shop_vault_btn.visible = false
	UITheme.style_primary_button(_shop_vault_btn, 9 if is_mob_shop else 8)
	_shop_vault_btn.pressed.connect(_on_shop_reroll_merged_pressed)
	action_row.add_child(_shop_vault_btn)

	_shop_foot_lbl = Label.new()
	_shop_foot_lbl.text = "Purchases go permanently into your Relic Vault. Wave Shop also stocks relics mid-run."
	_shop_foot_lbl.position = Vector2(18.0, 462.0 if is_mob_shop else 438.0)
	_shop_foot_lbl.set_meta("_wsize", Vector2(panel_w - 36.0, 20.0))
	_shop_foot_lbl.size = Vector2(panel_w - 36.0, 20.0)
	_shop_foot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_foot_lbl.add_theme_font_override("font", FONT_CODEX)
	_shop_foot_lbl.add_theme_font_size_override("font_size", 10 if is_mob_shop else 9)
	_shop_foot_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	_shop_panel.add_child(_shop_foot_lbl)

	_make_close_button(_shop_panel, Vector2(panel_w - 46.0, 8.0), "Back to tavern (Esc)", _close_shop)
	_populate_shop_items(false)
	TavernOverlaysScript._normalize_label_sizes.call_deferred(_shop_panel)

func _current_shop_items() -> Array:
	match _shop_cat_idx:
		0:
			var out: Array = []
			for rel in RelicCatalogScript.get_all_relics():
				var rid := str(rel["id"])
				var owned_vault := GameConfig.owns_relic_in_vault(rid)
				var armed_run := GameConfig.is_relic_prepared_for_run(rid)
				var s_price := RelicCatalogScript.get_shard_price(rid)
				var price_txt := "ARMED" if armed_run else ("IN VAULT" if owned_vault else "%d SHARDS" % s_price)
				out.append({
					"id": rid,
					"is_vault_relic": true,
					"treasury_price": s_price,
					"owned_vault": owned_vault,
					"armed_run": armed_run,
					"name": str(rel["name"]),
					"tag": str(rel.get("rarity", "RARE")),
					"price": price_txt,
					"icon": RelicCatalogScript.get_icon_path(rid),
					"desc": str(rel["desc"]),
				})
			var sun_orbs := int(RelicCatalogScript.RARITY_STYLES["LEGENDARY"]["shard_price"])
			out.append({
				"id": ShopPanelScript.SUN_JOKER_RELIC_ID,
				"is_vault_relic": false,
				"treasury_price": 0,
				"owned_vault": false,
				"armed_run": false,
				"name": "Sun Joker",
				"tag": "LEGENDARY / BATTLE",
				"price": "%d ORBS" % sun_orbs,
				"icon": "card:joker_sun",
				"desc": "In-run Battle Shop exclusive (%d+ Energy Orbs): activate when hand has space to receive a radiant Sun Joker card + Draw discount for that run." % sun_orbs,
			})
			return out
		1:
			var m_out: Array = []
			var stock := GameConfig.get_merged_shop_stock()
			for mc in stock:
				var cid := str(mc.get("id", ""))
				var armed := GameConfig.is_merged_card_armed(cid)
				var owned := GameConfig.is_merged_card_owned(cid)
				var price := int(mc.get("price", 100))
				var rarity := str(mc.get("rarity", "RARE"))
				var tier_n := int(mc.get("tier", 3))
				var price_txt := "ARMED" if armed else ("IN LOCKER" if owned else "%d SHARDS" % price)
				m_out.append({
					"id": cid,
					"is_merged_card": true,
					"merged_entry": mc,
					"owned_locker": owned,
					"armed_run": armed,
					"treasury_price": price,
					"name": str(mc.get("name", "Champion")),
					"tag": "%s - T%d" % [rarity, tier_n],
					"price": price_txt,
					"icon": _get_merged_card_icon_spec(mc),
					"desc": str(mc.get("desc", "Discovered Merged Champion ready to deploy on Wave 1 (1 max per run).")),
				})
			return m_out
		2:
			return []
	return []

func _build_coin_machine_view(catalog_box: Control) -> void:
	_coin_machine_view = Control.new()
	_coin_machine_view.position = Vector2(10.0, 10.0)
	_coin_machine_view.size = Vector2(catalog_box.size.x - 20.0, catalog_box.size.y - 20.0)
	_coin_machine_view.visible = false
	catalog_box.add_child(_coin_machine_view)

	var left_stage := Panel.new()
	left_stage.position = Vector2(6.0, 6.0)
	left_stage.size = Vector2(180.0, _coin_machine_view.size.y - 12.0)
	left_stage.clip_contents = true
	left_stage.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.055, 0.035, 0.03, 0.96), UITheme.GOLD_BORDER_SUBTLE, 1, 6))
	_coin_machine_view.add_child(left_stage)

	var glow := TextureRect.new()
	glow.texture = UITheme.make_radial_glow_texture(64)
	glow.position = Vector2(16.0, 14.0)
	glow.size = Vector2(148.0, 148.0)
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.modulate = Color(1.0, 0.78, 0.24, 0.50)
	var gmat := CanvasItemMaterial.new()
	gmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = gmat
	left_stage.add_child(glow)

	_coin_machine_sprite = TextureRect.new()
	_coin_machine_sprite.texture = TEX_COIN_EATER_CLOSED
	_coin_machine_sprite.position = Vector2(22.0, 18.0)
	_coin_machine_sprite.size = Vector2(136.0, 136.0)
	_coin_machine_sprite.pivot_offset = Vector2(68.0, 96.0)
	_coin_machine_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin_machine_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_coin_machine_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_stage.add_child(_coin_machine_sprite)

	var m_title := Label.new()
	m_title.text = "COIN AUTOMATON"
	m_title.position = Vector2(8.0, 160.0)
	m_title.set_meta("_wsize", Vector2(164.0, 18.0))
	m_title.size = Vector2(164.0, 18.0)
	m_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_title.add_theme_font_override("font", FONT_PIXEL)
	m_title.add_theme_font_size_override("font_size", 9)
	m_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	left_stage.add_child(m_title)
	m_title.size = Vector2(164.0, 18.0)

	var m_sub := Label.new()
	m_sub.text = "10% fee per 100 G\n(100 -> 110 Treasury)"
	m_sub.position = Vector2(8.0, 182.0)
	m_sub.set_meta("_wsize", Vector2(164.0, 48.0))
	m_sub.custom_minimum_size = Vector2(164.0, 48.0)
	m_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_sub.add_theme_font_override("font", FONT_CODEX)
	m_sub.add_theme_font_size_override("font_size", 10)
	m_sub.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	left_stage.add_child(m_sub)
	m_sub.size = Vector2(164.0, 48.0)

	var rx := 198.0
	var rw := _coin_machine_view.size.x - rx - 8.0

	_coin_machine_banked_lbl = Label.new()
	_coin_machine_banked_lbl.text = "BANKED FOR NEXT RUN: 0 / 1000 G"
	_coin_machine_banked_lbl.position = Vector2(rx, 10.0)
	_coin_machine_banked_lbl.size = Vector2(rw, 18.0)
	_coin_machine_banked_lbl.add_theme_font_override("font", FONT_PIXEL)
	_coin_machine_banked_lbl.add_theme_font_size_override("font_size", 8)
	_coin_machine_banked_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_coin_machine_view.add_child(_coin_machine_banked_lbl)

	var bar_bg := Panel.new()
	bar_bg.position = Vector2(rx, 32.0)
	bar_bg.size = Vector2(rw, 18.0)
	bar_bg.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.03, 0.02, 0.96), UITheme.GOLD_BORDER, 1, 4))
	_coin_machine_view.add_child(bar_bg)

	_coin_machine_bar_fill = ColorRect.new()
	_coin_machine_bar_fill.position = Vector2(2.0, 2.0)
	_coin_machine_bar_fill.size = Vector2(0.0, 14.0)
	_coin_machine_bar_fill.color = Color(0.95, 0.74, 0.22, 1.0)
	bar_bg.add_child(_coin_machine_bar_fill)

	var pick_lbl := Label.new()
	pick_lbl.text = "SELECT DEPOSIT AMOUNT:"
	pick_lbl.position = Vector2(rx, 60.0)
	pick_lbl.size = Vector2(rw, 16.0)
	pick_lbl.add_theme_font_override("font", FONT_PIXEL)
	pick_lbl.add_theme_font_size_override("font_size", 8)
	pick_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_coin_machine_view.add_child(pick_lbl)

	var btn_grid := GridContainer.new()
	btn_grid.position = Vector2(rx, 80.0)
	btn_grid.size = Vector2(rw, 78.0)
	btn_grid.columns = 2
	btn_grid.add_theme_constant_override("h_separation", 8)
	btn_grid.add_theme_constant_override("v_separation", 8)
	_coin_machine_view.add_child(btn_grid)

	_coin_machine_amt_btns.clear()
	var amts := [100, 200, 500, 1000]
	for i in range(amts.size()):
		var amt := int(amts[i])
		var abtn := Button.new()
		abtn.text = "+%d G" % amt if amt < 1000 else "MAX 1000"
		abtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		abtn.custom_minimum_size = Vector2(0.0, 34.0)
		abtn.clip_text = true
		abtn.set_meta("deposit_amt", amt)
		UITheme.style_tab_button(abtn, amt == _deposit_selected_amt, 10)
		abtn.pressed.connect(func():
			AudioManager.play("ui_click", 0.04, -5.0)
			_deposit_selected_amt = amt
			_refresh_coin_machine_ui()
			_refresh_shop_action_bar()
		)
		btn_grid.add_child(abtn)
		_coin_machine_amt_btns.append(abtn)

	_coin_machine_cost_lbl = Label.new()
	_coin_machine_cost_lbl.text = ""
	_coin_machine_cost_lbl.position = Vector2(rx, 168.0)
	_coin_machine_cost_lbl.size = Vector2(rw, 82.0)
	_coin_machine_cost_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coin_machine_cost_lbl.add_theme_font_override("font", FONT_CODEX)
	_coin_machine_cost_lbl.add_theme_font_size_override("font_size", 11)
	_coin_machine_cost_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_coin_machine_cost_lbl.add_theme_constant_override("line_spacing", 3)
	_coin_machine_view.add_child(_coin_machine_cost_lbl)

	_coin_machine_fx_layer = Control.new()
	_coin_machine_fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coin_machine_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_machine_view.add_child(_coin_machine_fx_layer)


func _refresh_coin_machine_ui() -> void:
	if _coin_machine_view == null:
		return
	var banked := GameConfig.deposited_run_gold
	var cap := GameConfig.MAX_DEPOSITED_RUN_GOLD
	if _coin_machine_banked_lbl != null:
		_coin_machine_banked_lbl.text = "BANKED FOR NEXT RUN: %d / %d G" % [banked, cap]
	if _coin_machine_bar_fill != null:
		var bar_parent := _coin_machine_bar_fill.get_parent() as Control
		var max_w := (bar_parent.size.x - 4.0) if bar_parent != null else 240.0
		_coin_machine_bar_fill.size.x = max_w * clampf(float(banked) / float(cap), 0.0, 1.0)
	for abtn in _coin_machine_amt_btns:
		var amt := int(abtn.get_meta("deposit_amt", 100))
		UITheme.style_tab_button(abtn, amt == _deposit_selected_amt, 10)
	var rem := GameConfig.get_remaining_deposit_capacity()
	var eff_amt := mini(_deposit_selected_amt, rem)
	var cost := GameConfig.get_deposit_cost(eff_amt)
	var fee := cost - eff_amt
	if _coin_machine_cost_lbl != null:
		if rem <= 0:
			_coin_machine_cost_lbl.text = "VAULT FULL (%d/%d G)!\nYour deposited Battle Gold will be added on Wave 1 of your next run." % [banked, cap]
		else:
			_coin_machine_cost_lbl.text = "Feed %d G into next run\nFee (10%%): +%d G  |  Total Cost: %d Treasury Gold\nRemaining Vault Space: %d G" % [eff_amt, fee, cost, rem]


func _play_coin_machine_chomp_anim() -> void:
	if _coin_machine_sprite == null or not is_instance_valid(_coin_machine_sprite):
		return
	if _coin_machine_chomp_tw != null and _coin_machine_chomp_tw.is_valid():
		_coin_machine_chomp_tw.kill()
	if _coin_machine_fx_layer != null and is_instance_valid(_coin_machine_fx_layer):
		var target_pt := Vector2(88.0, 96.0)
		for ci in range(6):
			var c := TextureRect.new()
			c.texture = TavernHubScript.TEX_COIN
			c.size = Vector2(16.0, 16.0)
			c.pivot_offset = Vector2(8.0, 8.0)
			c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			c.position = Vector2(220.0 + float(ci % 3) * 28.0, 224.0)
			_coin_machine_fx_layer.add_child(c)
			var ctw := create_tween().set_parallel(true)
			ctw.tween_property(c, "position", target_pt + Vector2(randf_range(-8.0, 8.0), randf_range(-6.0, 6.0)), 0.24).set_delay(float(ci) * 0.04).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			ctw.tween_property(c, "scale", Vector2(0.25, 0.25), 0.24).set_delay(float(ci) * 0.04)
			ctw.chain().tween_callback(c.queue_free)

	_coin_machine_chomp_tw = create_tween()
	for _bite in range(3):
		_coin_machine_chomp_tw.tween_callback(func():
			if is_instance_valid(_coin_machine_sprite):
				_coin_machine_sprite.texture = TEX_COIN_EATER_OPEN
				_coin_machine_sprite.scale = Vector2(1.10, 0.92)
		)
		_coin_machine_chomp_tw.tween_property(_coin_machine_sprite, "scale", Vector2(0.96, 1.08), 0.08)
		_coin_machine_chomp_tw.tween_callback(func():
			if is_instance_valid(_coin_machine_sprite):
				_coin_machine_sprite.texture = TEX_COIN_EATER_CLOSED
		)
		_coin_machine_chomp_tw.tween_property(_coin_machine_sprite, "scale", Vector2.ONE, 0.08)

func _style_shop_ware_card(card: Panel, selected: bool) -> void:
	var sb := UITheme.make_card_sb(selected, UITheme.GOLD_BORDER_BRIGHT, 7)
	if selected:
		sb.bg_color = UITheme.PURPLE_ARCANE_BG
	card.add_theme_stylebox_override("panel", sb)

func _select_shop_category(cat_idx: int, animate_cast: bool = true) -> void:
	_shop_cat_idx = clampi(cat_idx, 0, EMPORIUM_CATEGORIES.size() - 1)
	_shop_selected_idx = -1
	var tab_fs := 12 if (GameConfig != null and GameConfig.is_mobile_layout()) else 9
	for i in range(_shop_tab_buttons.size()):
		UITheme.style_tab_button(_shop_tab_buttons[i], i == _shop_cat_idx, tab_fs)
	if animate_cast:
		AudioManager.play("magic_ui_1", 0.05, -5.0)
		_play_shop_joker_cast()
	var cat: Dictionary = EMPORIUM_CATEGORIES[_shop_cat_idx]
	_set_shop_dialogue(str(cat.get("greeting", "")))
	if _shop_scroll != null:
		_shop_scroll.visible = _shop_cat_idx != 2
	if _coin_machine_view != null:
		_coin_machine_view.visible = _shop_cat_idx == 2
	_refresh_shop_treasury()
	if _shop_cat_idx == 2:
		_refresh_coin_machine_ui()
	else:
		_populate_shop_items(animate_cast)
	_refresh_shop_action_bar()

func _populate_shop_items(conjure_anim: bool) -> void:
	for ch in _shop_grid.get_children():
		_shop_grid.remove_child(ch)
		ch.queue_free()
	_shop_cards.clear()

	var is_mob_items := GameConfig != null and GameConfig.is_mobile_layout()
	var items: Array = _current_shop_items()
	if _shop_empty_lbl != null:
		_shop_empty_lbl.visible = (_shop_cat_idx == 1 and items.is_empty())
	var card_w := 162.0 if is_mob_items else 144.0
	var card_h := 168.0 if is_mob_items else 148.0
	for i in range(items.size()):
		var item: Dictionary = items[i]
		var card := Panel.new()
		card.custom_minimum_size = Vector2(card_w, card_h)
		card.pivot_offset = Vector2(card_w * 0.5, card_h * 0.5)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_shop_ware_card(card, i == _shop_selected_idx)
		_shop_grid.add_child(card)
		_shop_cards.append(card)

		var tag := Label.new()
		tag.text = str(item.get("tag", ""))
		tag.position = Vector2(6.0, 6.0)
		tag.set_meta("_wsize", Vector2(card_w - 12.0, 14.0))
		tag.size = Vector2(card_w - 12.0, 14.0)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.add_theme_font_override("font", FONT_PIXEL)
		tag.add_theme_font_size_override("font_size", 11 if is_mob_items else 8)
		tag.add_theme_color_override("font_color", Color(0.76, 0.68, 0.96))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tag)

		var icon_frame := Panel.new()
		icon_frame.position = Vector2((card_w - 64.0) * 0.5, 24.0)
		icon_frame.size = Vector2(64.0, 64.0)
		icon_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		card.add_child(icon_frame)

		var icon := TextureRect.new()
		icon.texture = CardArt.load_icon_spec(str(item.get("icon", "")))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = Vector2(6.0, 6.0)
		icon.size = Vector2(52.0, 52.0)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_frame.add_child(icon)

		var title := Label.new()
		title.text = str(item.get("name", ""))
		title.position = Vector2(6.0, 92.0)
		title.set_meta("_wsize", Vector2(card_w - 12.0, 32.0 if is_mob_items else 28.0))
		title.size = Vector2(card_w - 12.0, 32.0 if is_mob_items else 28.0)
		title.clip_text = true
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.add_theme_font_override("font", FONT_CODEX)
		title.add_theme_font_size_override("font_size", 13 if is_mob_items else 10)
		title.add_theme_color_override("font_color", COLOR_TEXT)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(title)

		var pill := Panel.new()
		pill.position = Vector2(18.0 if is_mob_items else 20.0, 128.0 if is_mob_items else 122.0)
		pill.size = Vector2(card_w - (36.0 if is_mob_items else 40.0), 24.0 if is_mob_items else 20.0)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var is_owned_rel := bool(item.get("owned_vault", false)) or bool(item.get("owned_locker", false)) or bool(item.get("armed_run", false))
		var t_price_rel := int(item.get("treasury_price", 0))
		var is_merged_card := bool(item.get("is_merged_card", false))
		var can_buy_item := (bool(item.get("is_vault_relic", false)) and GameConfig.forge_embers >= t_price_rel) or (is_merged_card and GameConfig.forge_embers >= t_price_rel)
		var pill_col := UITheme.GREEN_TEXT if is_owned_rel else (COLOR_GOLD if (can_buy_item or (not bool(item.get("is_vault_relic", false)) and not is_merged_card)) else Color(1.0, 0.54, 0.44))
		var pill_border := UITheme.GREEN_BORDER if is_owned_rel else UITheme.GOLD_BORDER_SUBTLE
		pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.12, 0.08, 0.05, 0.94), pill_border, 1, 5))
		card.add_child(pill)

		var price_lbl := Label.new()
		price_lbl.text = str(item.get("price", ""))
		price_lbl.position = Vector2.ZERO
		price_lbl.set_meta("_wsize", pill.size)
		price_lbl.size = pill.size
		price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		price_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		price_lbl.add_theme_font_override("font", FONT_PIXEL)
		price_lbl.add_theme_font_size_override("font_size", 12 if is_mob_items else 9)
		price_lbl.add_theme_color_override("font_color", pill_col)
		price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(price_lbl)

		var idx := i
		card.gui_input.connect(func(ev: InputEvent):
			var tapped: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
			if tapped:
				_select_shop_ware(idx)
		)
		card.mouse_entered.connect(func():
			AudioManager.play("ui_hover", 0.05, -14.0)
			var tw := card.create_tween()
			tw.tween_property(card, "scale", Vector2(1.04, 1.04), 0.12)
		)
		card.mouse_exited.connect(func():
			var tw := card.create_tween()
			tw.tween_property(card, "scale", Vector2.ONE, 0.12)
		)

		if conjure_anim:
			card.modulate.a = 0.0
			var delay := minf(float(i) * 0.03, 0.25)
			var tw := card.create_tween()
			tw.tween_property(card, "modulate:a", 1.0, 0.20).set_delay(delay)
	TavernOverlaysScript._normalize_label_sizes.call_deferred(_shop_grid)

func _select_shop_ware(idx: int) -> void:
	var items: Array = _current_shop_items()
	if idx < 0 or idx >= items.size():
		return
	_shop_selected_idx = idx
	AudioManager.play("magic_ui_2", 0.05, -6.0)
	for i in range(_shop_cards.size()):
		_style_shop_ware_card(_shop_cards[i], i == _shop_selected_idx)
	var item: Dictionary = items[idx]
	var item_name := str(item.get("name", ""))
	_refresh_shop_action_bar()
	if item_name == "Moon Joker" or "Apprentice Seer" in item_name:
		var line := str(MOON_JOKER_DENIALS[_shop_deny_idx % MOON_JOKER_DENIALS.size()])
		_play_shop_joker_deny()
		_shop_deny_idx += 1
		_set_shop_dialogue(line)
		return
	if _shop_cat_idx == 0 and bool(item.get("is_vault_relic", false)):
		var price := int(item.get("treasury_price", 0))
		if bool(item.get("armed_run", false)):
			_set_shop_dialogue("%s — Already armed for your next run! %s" % [item_name, str(item.get("desc", ""))])
		elif bool(item.get("owned_vault", false)):
			_set_shop_dialogue("%s — Safely stored in your Relic Vault! %s" % [item_name, str(item.get("desc", ""))])
		else:
			_set_shop_dialogue("%s (%d Shards) — %s" % [item_name, price, str(item.get("desc", ""))])
		return
	_set_shop_dialogue("%s — %s" % [item_name, str(item.get("desc", ""))])


func _refresh_shop_treasury() -> void:
	if _shop_currency_ico != null and is_instance_valid(_shop_currency_ico):
		_shop_currency_ico.texture = TavernHubScript.TEX_COIN if _shop_cat_idx == 2 else TavernHubScript.TEX_EMBER
	if _shop_treasury_lbl != null and is_instance_valid(_shop_treasury_lbl):
		if _shop_cat_idx == 2:
			_shop_treasury_lbl.text = "%d G" % GameConfig.treasury_gold
		else:
			_shop_treasury_lbl.text = "%d SHARDS" % GameConfig.forge_embers


func _refresh_shop_action_bar() -> void:
	_refresh_shop_treasury()
	if _shop_empty_lbl != null and _shop_cat_idx != 1:
		_shop_empty_lbl.visible = false
	if _shop_vault_btn != null and is_instance_valid(_shop_vault_btn):
		var show_reroll := _shop_cat_idx == 1 and GameConfig.get_all_discovered_merged_cards_up_to_epic().size() > 0
		_shop_vault_btn.visible = show_reroll
		if show_reroll:
			var r_cost := GameConfig.MERGED_SHOP_REROLL_GOLD
			_shop_vault_btn.text = "REROLL (%dG)" % r_cost
			_shop_vault_btn.disabled = GameConfig.treasury_gold < r_cost
	if _shop_buy_btn == null or not is_instance_valid(_shop_buy_btn):
		return
	if _shop_cat_idx == 2:
		var rem := GameConfig.get_remaining_deposit_capacity()
		var eff_amt := mini(_deposit_selected_amt, rem)
		var cost := GameConfig.get_deposit_cost(eff_amt)
		if _shop_foot_lbl != null:
			_shop_foot_lbl.text = "Deposited Battle Gold starts on Wave 1 of your next run (Max 1000 G, +10% fee per 100 G)."
		if rem <= 0:
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "VAULT FULL (1000/1000 G)"
		elif GameConfig.treasury_gold < cost:
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "NEED %d G (%d SHORT)" % [cost, cost - GameConfig.treasury_gold]
		else:
			_shop_buy_btn.disabled = false
			_shop_buy_btn.text = "FEED %d G (COSTS %d G)" % [eff_amt, cost]
		return
	if _shop_cat_idx == 1:
		if _shop_foot_lbl != null:
			_shop_foot_lbl.text = "Random discovered Merged Cards (up to Epic). Buy one & bring max 1 in Run Loadout!"
		var m_items: Array = _current_shop_items()
		if m_items.is_empty():
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "NONE DISCOVERED YET"
			return
		if _shop_selected_idx < 0 or _shop_selected_idx >= m_items.size():
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "SELECT A MERGED CARD"
			return
		var m_item: Dictionary = m_items[_shop_selected_idx]
		var m_price := int(m_item.get("treasury_price", 100))
		if bool(m_item.get("armed_run", false)):
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "ARMED FOR NEXT RUN"
		elif bool(m_item.get("owned_locker", false)):
			_shop_buy_btn.disabled = false
			_shop_buy_btn.text = "EQUIP FOR NEXT RUN"
		elif GameConfig.forge_embers < m_price:
			_shop_buy_btn.disabled = true
			_shop_buy_btn.text = "NEED %d SHARDS (%d SHORT)" % [m_price, m_price - GameConfig.forge_embers]
		else:
			_shop_buy_btn.disabled = false
			_shop_buy_btn.text = "BUY (%d SHARDS)" % m_price
		return
	if _shop_foot_lbl != null:
		_shop_foot_lbl.text = "Relics cost Forge Shards and go into your Vault. Wave Shop uses Energy Orbs."
	var items: Array = _current_shop_items()
	if _shop_selected_idx < 0 or _shop_selected_idx >= items.size():
		_shop_buy_btn.disabled = true
		_shop_buy_btn.text = "SELECT A RELIC"
		return
	var item: Dictionary = items[_shop_selected_idx]
	if not bool(item.get("is_vault_relic", false)):
		_shop_buy_btn.disabled = true
		_shop_buy_btn.text = "BATTLE SHOP EXCLUSIVE"
		return
	if bool(item.get("armed_run", false)):
		_shop_buy_btn.disabled = true
		_shop_buy_btn.text = "ARMED FOR NEXT RUN"
		return
	if bool(item.get("owned_vault", false)):
		_shop_buy_btn.disabled = true
		_shop_buy_btn.text = "ALREADY IN VAULT"
		return
	var price := int(item.get("treasury_price", 0))
	if GameConfig.forge_embers < price:
		_shop_buy_btn.disabled = true
		_shop_buy_btn.text = "NEED %d SHARDS (%d SHORT)" % [price, price - GameConfig.forge_embers]
	else:
		_shop_buy_btn.disabled = false
		_shop_buy_btn.text = "BUY (%d SHARDS)" % price


func _on_shop_buy_pressed() -> void:
	if _shop_cat_idx == 2:
		var rem := GameConfig.get_remaining_deposit_capacity()
		var eff_amt := mini(_deposit_selected_amt, rem)
		var res_dep := GameConfig.deposit_treasury_to_run(eff_amt)
		if bool(res_dep.get("ok", false)):
			AudioManager.play("coins_clink", 0.05, -2.0)
			AudioManager.play("shop_purchase", 0.04, -4.0)
			_play_coin_machine_chomp_anim()
			_play_shop_joker_cast()
			_set_shop_dialogue("MUNCH! Banked +%d G for your next run (paid %d G). Total banked: %d / 1000 G!" % [int(res_dep["deposited"]), int(res_dep["cost"]), int(res_dep["banked"])])
			if _tavern_hub != null:
				_tavern_hub._refresh_resource_hud()
			_refresh_battle_relic_prep_strip()
			_refresh_coin_machine_ui()
			_refresh_shop_action_bar()
		else:
			AudioManager.play("ui_click", 0.04, -5.0)
			_refresh_coin_machine_ui()
			_refresh_shop_action_bar()
		return
	if _shop_cat_idx == 1:
		var m_items: Array = _current_shop_items()
		if _shop_selected_idx < 0 or _shop_selected_idx >= m_items.size():
			return
		var m_item: Dictionary = m_items[_shop_selected_idx]
		var cid := str(m_item.get("id", ""))
		if bool(m_item.get("armed_run", false)):
			AudioManager.play("ui_click", 0.04, -5.0)
			_set_shop_dialogue("%s is already equipped in your Run Loadout!" % str(m_item.get("name", "Champion")))
			return
		if bool(m_item.get("owned_locker", false)):
			if GameConfig.arm_merged_card_by_id(cid):
				AudioManager.play("magic_ui_1", 0.04, -4.0)
				_play_shop_joker_cast()
				_set_shop_dialogue("Equipped %s for your next battle!" % str(m_item.get("name", "Champion")))
				_refresh_battle_relic_prep_strip()
				_populate_shop_items(false)
				_refresh_shop_action_bar()
			return
		var res_m := GameConfig.buy_specific_merged_card(m_item.get("merged_entry", {}))
		if bool(res_m.get("ok", false)):
			var card_d: Dictionary = res_m.get("card", {})
			AudioManager.play("shop_purchase", 0.04, -3.0)
			AudioManager.play("magic_ui_2", 0.06, -4.0)
			_play_shop_joker_cast()
			var slot_note := "Armed in your Run Loadout!" if bool(res_m.get("armed", false)) else "Stored in your Locker (swap in Run Loadout or click EQUIP)!"
			_set_shop_dialogue("Purchased %s! %s (%d Shards left)." % [str(card_d.get("name", "Champion")), slot_note, int(res_m.get("remaining_shards", GameConfig.forge_embers))])
			if _tavern_hub != null:
				_tavern_hub._refresh_resource_hud()
			_refresh_battle_relic_prep_strip()
			_populate_shop_items(false)
			_refresh_shop_action_bar()
		else:
			AudioManager.play("ui_click", 0.04, -5.0)
			var m_reason := str(res_m.get("reason", ""))
			if m_reason == "no_shards":
				_set_shop_dialogue("Not enough Forge Shards! Need %d more." % int(res_m.get("missing", 0)))
			_refresh_shop_action_bar()
		return
	var items: Array = _current_shop_items()
	if _shop_selected_idx < 0 or _shop_selected_idx >= items.size():
		return
	var item: Dictionary = items[_shop_selected_idx]
	var rid := str(item.get("id", ""))
	var res := GameConfig.purchase_relic_with_treasury(rid)
	if bool(res.get("ok", false)):
		AudioManager.play("shop_purchase", 0.04, -3.0)
		AudioManager.play("coins_clink", 0.06, -5.0)
		_play_shop_joker_cast()
		_set_shop_dialogue("Sold! %s has been sealed into your Relic Vault (%d Shards left)." % [str(item.get("name", rid)), int(res.get("remaining_shards", GameConfig.forge_embers))])
		if _tavern_hub != null:
			_tavern_hub.refresh_relic_cabinet()
			_tavern_hub._refresh_resource_hud()
		_refresh_battle_relic_prep_strip()
		_populate_shop_items(false)
		_refresh_shop_action_bar()
	else:
		AudioManager.play("ui_click", 0.04, -5.0)
		var reason := str(res.get("reason", ""))
		if reason == "no_shards":
			_set_shop_dialogue("Not enough Forge Shards! Need %d more Shards (earned each wave & victory)." % int(res.get("missing", 0)))
		elif reason == "owned":
			_set_shop_dialogue("You already hold %s in your Relic Vault!" % str(item.get("name", rid)))
		_refresh_shop_action_bar()


func _on_shop_reroll_merged_pressed() -> void:
	var cost := GameConfig.MERGED_SHOP_REROLL_GOLD
	if GameConfig.treasury_gold < cost:
		AudioManager.play("ui_click", 0.04, -5.0)
		_set_shop_dialogue("Need %d Treasury Gold to reroll discovered Merged Cards!" % cost)
		return
	GameConfig.treasury_gold -= cost
	GameConfig.roll_merged_shop_stock()
	GameConfig.save_player_profile()
	GameConfig.profile_changed.emit()
	_shop_selected_idx = -1
	AudioManager.play("shop_reroll", 0.05, -4.0)
	_play_shop_joker_cast()
	_set_shop_dialogue("Fresh discovered Merged Champions drawn! Pick one to purchase.")
	if _tavern_hub != null:
		_tavern_hub._refresh_resource_hud()
	_populate_shop_items(true)
	_refresh_shop_action_bar()

func _open_shop() -> void:
	if _view != TowerView.SHOP:
		return
	AudioManager.play("shop_bell", 0.03, -4.0)
	if _tavern_hub != null:
		_tavern_hub.set_back_button_visible(false)
	GameConfig.roll_merged_shop_stock()
	var home_x := float(_shop_panel.get_meta("_shop_home_x", 428.0))
	_shop_overlay.visible = true
	_shop_panel.position.x = home_x + 12.0
	_shop_panel.modulate.a = 0.0
	_shop_dialogue_panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_shop_panel, "position:x", home_x, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_shop_panel, "modulate:a", 1.0, 0.22)
	tw.tween_property(_shop_dialogue_panel, "modulate:a", 1.0, 0.24).set_delay(0.10)
	_select_shop_category(_shop_cat_idx, true)

func _close_shop() -> void:
	if _view != TowerView.SHOP or _is_transitioning:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	_shop_overlay.visible = false
	_begin_return_to_hub()

# ---------------------------------------------------------------------------
# SETTINGS, BACK & MODE LAUNCH
# ---------------------------------------------------------------------------

func _open_settings_panel() -> void:
	if _view != TowerView.HUB or _is_transitioning:
		return
	_settings_panel.open()

func _on_settings_closed() -> void:
	_reset_buttons_recursive(_tower_hub_root)
	if _tavern_hub != null:
		_tavern_hub.reset_interactions()

func _on_down_back_pressed() -> void:
	if _is_transitioning:
		return
	match _view:
		TowerView.BOOK:
			_close_book()
		TowerView.CARDS:
			if _relic_vault_panel != null and _relic_vault_panel.visible:
				_relic_vault_panel.close()
			elif _overwrite_overlay != null and _overwrite_overlay.visible:
				_close_overwrite_confirm()
			else:
				_close_mode_cards()
		TowerView.SHOP:
			if _relic_vault_panel != null and _relic_vault_panel.visible:
				_relic_vault_panel.close()
			else:
				_close_shop()
		TowerView.BLACKSMITH:
			if _blacksmith_panel != null:
				_blacksmith_panel.close()
		TowerView.CARD_TABLE:
			if _card_table_panel != null:
				_card_table_panel.close()
		TowerView.NOTICE_BOARD:
			if _notice_board_panel != null:
				_notice_board_panel.close()
		TowerView.HEARTH:
			if _hearth_panel != null:
				_hearth_panel.close()
		TowerView.PROFILE:
			if _profile_panel != null:
				_profile_panel.close()
		TowerView.RELIC_VAULT:
			if _relic_vault_panel != null:
				_relic_vault_panel.close()
		TowerView.FUTURE_STATION:
			if _future_station_panel != null:
				_future_station_panel.close()
		TowerView.MAILBOX:
			if _mailbox_panel != null:
				_mailbox_panel.close()
		TowerView.HUB:
			if _tavern_hub != null and _tavern_hub.get_current_room() == TavernHub.ROOM_GUILD:
				AudioManager.play("ui_click", 0.04, -4.0)
				_tavern_hub.switch_room(TavernHub.ROOM_MAIN)
			else:
				AudioManager.play("ui_click", 0.04, -4.0)
				_open_settings_panel()

func _on_exit_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -3.0)
	get_tree().quit()

func _start_mode(mode: String, card: Control = null, loaded_state: Dictionary = {}) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	if _tavern_hub != null:
		_tavern_hub.set_back_button_on_top(false)
		_tavern_hub.set_back_button_visible(false)
	GameConfig.mode = mode
	if loaded_state.is_empty():
		GameConfig.pending_loaded_run = {}
		GameConfig.clear_saved_run(mode)
		GameConfig.consume_prepared_relics_for_new_run()
		GameConfig.consume_prepared_merged_card_for_new_run()
	else:
		GameConfig.pending_loaded_run = loaded_state.duplicate(true)
		var saved_diff := str(loaded_state.get("difficulty", ""))
		if saved_diff != "":
			GameConfig.difficulty = saved_diff
	AudioManager.play("draw_weapon", 0.04, -4.0)
	var arena_path := "res://scenes/arena/main_arena.tscn"
	var load_err := ResourceLoader.load_threaded_request(arena_path)
	if load_err != OK:
		get_tree().change_scene_to_file(arena_path)
		return

	if _loading_root != null:
		_set_loading_progress(0.0)
		_loading_mode_lbl.text = GameConfig.mode_label()
		_loading_status_lbl.text = "SUMMONING THE ARENA"
		_loading_tip_lbl.text = "TIP: " + str(LOADING_TIPS[randi() % LOADING_TIPS.size()])
		_loading_root.modulate.a = 0.0
		_loading_root.scale = Vector2.ONE
		_loading_root.visible = true
		if _loading_bg != null:
			_loading_bg.texture = _mode_bg_texture(mode)
			_loading_bg.scale = Vector2(1.08, 1.08)
		if _loading_bg_tween != null and _loading_bg_tween.is_valid():
			_loading_bg_tween.kill()
		_loading_bg_tween = create_tween()
		_loading_bg_tween.tween_property(_loading_bg, "scale", Vector2.ONE, 1.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		var lt := create_tween().set_parallel(true)
		lt.tween_property(_loading_root, "modulate:a", 1.0, 0.22).set_delay(0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if card != null:
		card.z_index = 10
		card.pivot_offset = card.size * 0.5
		for other in _mode_cards:
			if other != card and is_instance_valid(other):
				var ot := create_tween()
				ot.tween_property(other, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		var tw := create_tween().set_parallel(true)
		var win_sz: Vector2 = _cards_window.size if _cards_window != null else Vector2(960.0, 540.0)
		var center_pos := Vector2((win_sz.x - card.size.x) * 0.5, (win_sz.y - card.size.y) * 0.5 - 6.0)
		tw.tween_property(card, "position", center_pos, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(card, "scale", Vector2(4.2, 4.2), 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(card, "modulate", Color(1.10, 1.06, 1.0, 1.0), 0.62)
		if _mode_zoom_veil != null:
			_mode_zoom_veil.mouse_filter = Control.MOUSE_FILTER_STOP
			var vt := create_tween()
			vt.tween_interval(0.32)
			vt.tween_property(_mode_zoom_veil, "color:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await tw.finished
	else:
		await get_tree().create_timer(0.25).timeout

	var progress_arr: Array = []
	var t0 := Time.get_ticks_msec()
	var last_ms := t0
	while true:
		var status := ResourceLoader.load_threaded_get_status(arena_path, progress_arr)
		var now_ms := Time.get_ticks_msec()
		var dt: float = float(now_ms - last_ms) / 1000.0
		last_ms = now_ms
		var elapsed: float = float(now_ms - t0) / 1000.0
		if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			break
		var target: float = 0.0
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			target = 1.0
		elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS and not progress_arr.is_empty():
			target = clampf(float(progress_arr[0]), 0.0, 0.99)
		var time_cap: float = 1.0 if elapsed >= LOADING_MIN_SHOW else 0.12 + 0.82 * (elapsed / LOADING_MIN_SHOW)
		var want: float = minf(target, time_cap)
		var displayed: float = move_toward(_loading_shown, want, dt * 1.5)
		if displayed != _loading_shown:
			_set_loading_progress(displayed)
		if status == ResourceLoader.THREAD_LOAD_LOADED and elapsed >= LOADING_MIN_SHOW and _loading_shown >= 0.999:
			break
		await get_tree().process_frame

	if _loading_root != null:
		_loading_root.modulate.a = 1.0
		_loading_root.scale = Vector2.ONE
		_set_loading_progress(1.0)
		_loading_status_lbl.text = "ENTER THE ARENA"
	await get_tree().create_timer(0.16).timeout
	var packed := ResourceLoader.load_threaded_get(arena_path) as PackedScene
	GameConfig.transition_to_scene(packed if packed != null else arena_path, 0.34, 0.52)

func _unhandled_input(event: InputEvent) -> void:
	if _title_active:
		if not _title_entering and event is InputEventKey and event.pressed and not event.echo:
			var kc: int = (event as InputEventKey).keycode
			if kc != KEY_ESCAPE and kc != KEY_SHIFT and kc != KEY_CTRL and kc != KEY_ALT and kc != KEY_META:
				get_viewport().set_input_as_handled()
				_enter_tavern_from_title()
		return
	if _title_entering:
		get_viewport().set_input_as_handled()
		return
	if _settings_panel != null and _settings_panel.visible:
		return
	if _view == TowerView.BOOK and not _book_closing and _book_tabs_progress >= 0.99 and not _book_flip_active:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_RIGHT or event.keycode == KEY_PAGEDOWN:
				if _book_page_idx < _book_pages.size() - 1:
					AudioManager.play("book_page", 0.04, -5.0)
					_set_book_page(_book_page_idx + 1)
				get_viewport().set_input_as_handled()
				return
			elif event.keycode == KEY_LEFT or event.keycode == KEY_PAGEUP:
				if _book_page_idx > 0:
					AudioManager.play("book_page", 0.04, -5.0)
					_set_book_page(_book_page_idx - 1)
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and _book_page_idx < _book_pages.size() - 1:
				_set_book_page(_book_page_idx + 1)
				get_viewport().set_input_as_handled()
				return
			elif event.button_index == MOUSE_BUTTON_WHEEL_UP and _book_page_idx > 0:
				_set_book_page(_book_page_idx - 1)
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and not _is_transitioning:
			get_viewport().set_input_as_handled()
			_on_down_back_pressed()
