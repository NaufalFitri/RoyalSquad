# res://scripts/ui/ShopPanel.gd
extends Control

signal shop_opened
signal shop_closed

const TEX_SHOP := preload("res://assets/sprites/shop/shopV3.png")
const TEX_PARCHMENT_MED := preload("res://assets/sprites/ui/codex_sheet/parchment_medium.png")
const TEX_RIBBON_PURPLE := preload("res://assets/sprites/ui/codex_sheet/ribbon_purple.png")
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_CLOSE_MEDAL := preload("res://assets/sprites/ui/codex_close.png")
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"
const RELIC_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const FONT_TITLE := preload("res://assets/fonts/medieval-pixel.ttf")
const FONT_SHOP := preload("res://assets/fonts/smallburg-Regular.ttf")

const RELIC_PRICE := 160
const REROLL_COST := 50
const OFFER_COUNT := 3

const NATIVE_SIZE := Vector2(1672.0, 941.0)
const PANEL_SIZE := Vector2(736.0, 414.0)
const PANEL_HOME := Vector2((960.0 - PANEL_SIZE.x) * 0.5, (540.0 - PANEL_SIZE.y) * 0.5)
const SLIDE_DISTANCE := 860.0
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.76)

# Native pixel bounding boxes of the 3 dark display plaques in shopV3.png (1672x941)
const PLAQUE_NATIVE := [
	Rect2(705.0, 399.0, 155.0, 126.0),
	Rect2(1014.0, 395.0, 157.0, 130.0),
	Rect2(1322.0, 394.0, 156.0, 131.0),
]

# Native lantern flame centers in shopV3.png for subtle ambient embers
const LANTERN_NATIVE := [
	Vector2(130.0, 560.0),
	Vector2(720.0, 185.0),
	Vector2(1555.0, 185.0),
]

const COLOR_GOLD := Color(1.0, 0.87, 0.46)
const COLOR_TEXT := Color(0.98, 0.93, 0.80)
const COLOR_INK := Color(0.22, 0.13, 0.07)

const RELICS := [
	{
		"id": "wyvern_spade_crest",
		"name": "Wyvern Spade Crest",
		"file": "wyvern_spade_crest.png",
		"desc": "Wyvern units gain +1 Attack for the wave. With 3 or more Wyverns, their attacks pierce armor.",
	},
	{
		"id": "phoenix_ash_urn",
		"name": "Phoenix Ash Urn",
		"file": "phoenix_ash_urn.png",
		"desc": "The first Phoenix card destroyed each wave returns to your hand at 0 cost with +1 Power.",
	},
	{
		"id": "stone_oath_tablet",
		"name": "Stone Oath Tablet",
		"file": "stone_oath_tablet.png",
		"desc": "Golem units gain +2 Shield on summon. Unspent Shield carries over up to 50% each wave.",
	},
	{
		"id": "eagle_eye_spyglass",
		"name": "Eagle-Eye Spyglass",
		"file": "eagle_eye_spyglass.png",
		"desc": "Before each wave, look at the top 3 cards of your deck and reorder them. Archer cards cost 1 less Gold.",
	},
	{
		"id": "royal_fusion_chalice",
		"name": "Royal Fusion Chalice",
		"file": "royal_fusion_chalice.png",
		"desc": "Performing a Royal Fusion refunds 2 Gold and raises the fused unit's base tier by +1.",
	},
	{
		"id": "jesters_chaos_bell",
		"name": "Jester's Chaos Bell",
		"file": "jesters_chaos_bell.png",
		"desc": "Jokers count as any faction. Playing a Joker triggers a random bonus from all four factions.",
	},
	{
		"id": "sovereigns_gold_pouch",
		"name": "Sovereign's Gold Pouch",
		"file": "sovereigns_gold_pouch.png",
		"desc": "Gain +2 Gold at the end of every wave. Gain +1 more Gold for every 5 Gold saved, up to +5.",
	},
	{
		"id": "lionheart_aegis",
		"name": "Lionheart Aegis",
		"file": "lionheart_aegis.png",
		"desc": "At wave start, all front-row units gain +1 Damage Reduction for the first 2 turns of combat.",
	},
	{
		"id": "crimson_warhorn",
		"name": "Crimson Warhorn",
		"file": "crimson_warhorn.png",
		"desc": "When you summon 3 or more units in one wave, all allied units gain +2 Attack until the wave ends.",
	},
	{
		"id": "arcane_deck_satchel",
		"name": "Arcane Deck Satchel",
		"file": "arcane_deck_satchel.png",
		"desc": "Maximum hand size is +1. Once per wave, swap up to 2 cards from your hand for new cards.",
	},
	{
		"id": "silverwing_summon_whistle",
		"name": "Silverwing Summon Whistle",
		"file": "silverwing_summon_whistle.png",
		"desc": "The first unit you summon each wave costs 1 less Gold and triggers its on-summon effect twice.",
	},
	{
		"id": "hourglass_of_tides",
		"name": "Hourglass of Tides",
		"file": "hourglass_of_tides.png",
		"desc": "At the start of every 3rd wave, draw 2 extra cards and refresh all once-per-wave relic cooldowns.",
	},
]

const GREETING := "Welcome, commander! Hover a relic to inspect it, and double-click to claim its power."
const BOUGHT_LINE := "A fine choice! May its blessing turn the tide of battle."
const NO_GOLD_LINE := "Your treasury lacks the coin, friend. Return with a fuller pouch."
const REROLL_LINE := "Fresh relics drawn from the royal vault! Take a look."
const REROLL_HINT := "Reroll all 3 relic offers for 2 gold."
const GONE_LINE := "That relic has already been claimed, commander."
const INSPECT_LINES := [
	"Ah, %s! Double-click its pedestal to claim it for %d gold.",
	"An astute eye, commander! %s will serve your squad well.",
	"Forged in arcane fire: %s, yours for %d gold.",
]

var wave_spawner: WaveSpawner
var gold_label: Label
var owned_label: Label
var bubble_label: Label
var detail_title_label: Label
var detail_desc_label: Label
var reroll_button: Button
var reroll_cost_icon: TextureRect
var reroll_cost_label: Label
var close_button: Button
var _offer_cards: Array[PanelContainer] = []

var offers: Array[Dictionary] = []
var owned_relic_ids: Array[String] = []
var selected_offer: int = -1
var hovered_offer: int = -1

var _dim: ColorRect
var _content: Panel
var _relic_outline_mat: ShaderMaterial
var _slide_tween: Tween
var _bubble_tween: Tween

var _last_click_slot: int = -1
var _last_click_time: int = 0

func setup(spawner: WaveSpawner) -> void:
	wave_spawner = spawner
	if wave_spawner and not wave_spawner.chips_changed.is_connected(_on_chips_changed):
		wave_spawner.chips_changed.connect(_on_chips_changed)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 114
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.position = Vector2.ZERO
	_dim.size = Vector2(960.0, 540.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and visible:
			close()
	)
	add_child(_dim)

	_content = Panel.new()
	_content.size = PANEL_SIZE
	_content.position = Vector2(PANEL_HOME.x - SLIDE_DISTANCE, PANEL_HOME.y)
	_content.pivot_offset = PANEL_SIZE * 0.5
	_content.mouse_filter = Control.MOUSE_FILTER_STOP
	var outer_sb := StyleBoxFlat.new()
	outer_sb.bg_color = Color(0.06, 0.04, 0.04, 1.0)
	outer_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.78)
	outer_sb.shadow_size = 18
	outer_sb.set_corner_radius_all(4)
	_content.add_theme_stylebox_override("panel", outer_sb)
	add_child(_content)

	_build_background()
	_build_atmosphere()
	_build_header()
	_build_relic_cards()
	_build_merchant_dialogue()
	_build_detail_plaque()
	_build_action_row()
	_build_close_button()
	_build_outer_frame()

func _native_to_panel(rect: Rect2) -> Rect2:
	var scale_v := Vector2(PANEL_SIZE.x / NATIVE_SIZE.x, PANEL_SIZE.y / NATIVE_SIZE.y)
	return Rect2(rect.position * scale_v, rect.size * scale_v)

func _native_point(pt: Vector2) -> Vector2:
	return Vector2(pt.x * (PANEL_SIZE.x / NATIVE_SIZE.x), pt.y * (PANEL_SIZE.y / NATIVE_SIZE.y))

func _make_pill_sb(bg: Color, border: Color, border_w: int = 1, radius: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	return sb

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = TEX_SHOP
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = PANEL_SIZE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bg)

func _build_outer_frame() -> void:
	var border := Panel.new()
	border.position = Vector2.ZERO
	border.size = PANEL_SIZE
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.border_color = Color(0.76, 0.58, 0.25, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	border.add_theme_stylebox_override("panel", sb)
	_content.add_child(border)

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

func _build_atmosphere() -> void:
	var dot_tex := _make_glow_dot_texture()
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.78, 0.32, 0.0))
	fade.add_point(0.3, Color(1.0, 0.78, 0.32, 0.42))
	fade.set_color(fade.get_point_count() - 1, Color(1.0, 0.78, 0.32, 0.0))

	for pt in LANTERN_NATIVE:
		var motes := CPUParticles2D.new()
		motes.texture = dot_tex
		motes.position = _native_point(pt)
		motes.amount = 6
		motes.lifetime = 2.2
		motes.preprocess = 2.2
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		motes.emission_sphere_radius = 14.0
		motes.direction = Vector2(0.0, -1.0)
		motes.spread = 32.0
		motes.gravity = Vector2(0.0, -5.0)
		motes.initial_velocity_min = 4.0
		motes.initial_velocity_max = 10.0
		motes.scale_amount_min = 0.12
		motes.scale_amount_max = 0.24
		motes.color_ramp = fade
		_content.add_child(motes)

func _build_header() -> void:
	# Gold badge (top-left, seated on upper wooden rafter)
	var gold_pill := Panel.new()
	gold_pill.position = Vector2(14.0, 8.0)
	gold_pill.size = Vector2(128.0, 26.0)
	gold_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.08, 0.05, 0.04, 0.92), Color(0.76, 0.58, 0.24, 0.88)))
	_content.add_child(gold_pill)

	var coin := TextureRect.new()
	coin.texture = TEX_COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.position = Vector2(7.0, 5.0)
	coin.size = Vector2(16.0, 16.0)
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold_pill.add_child(coin)

	gold_label = Label.new()
	var current_chips: int = wave_spawner.chips if wave_spawner != null else 0
	gold_label.text = "GOLD: %d" % current_chips
	gold_label.position = Vector2(27.0, 0.0)
	gold_label.size = Vector2(95.0, 26.0)
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gold_label.add_theme_font_override("font", FONT_TITLE)
	gold_label.add_theme_font_size_override("font_size", 10)
	gold_label.add_theme_color_override("font_color", COLOR_GOLD)
	gold_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	gold_label.add_theme_constant_override("outline_size", 2)
	gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold_pill.add_child(gold_label)

	# Title ribbon (top-center, above the arched stone window)
	var ribbon := TextureRect.new()
	ribbon.texture = TEX_RIBBON_PURPLE
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((PANEL_SIZE.x - 236.0) * 0.5, 4.0)
	ribbon.size = Vector2(236.0, 32.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(ribbon)

	var title := Label.new()
	title.text = "ROYAL RELIC VAULT"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(236.0, 24.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_TITLE)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", COLOR_GOLD)
	title.add_theme_color_override("font_outline_color", Color(0.10, 0.03, 0.18))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	# Relics owned pill (top-right, left of close button)
	var owned_pill := Panel.new()
	owned_pill.position = Vector2(PANEL_SIZE.x - 170.0, 8.0)
	owned_pill.size = Vector2(122.0, 26.0)
	owned_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owned_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.08, 0.05, 0.10, 0.92), Color(0.68, 0.50, 0.24, 0.88)))
	_content.add_child(owned_pill)

	owned_label = Label.new()
	owned_label.position = Vector2(6.0, 0.0)
	owned_label.size = Vector2(110.0, 26.0)
	owned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	owned_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	owned_label.add_theme_font_override("font", FONT_TITLE)
	owned_label.add_theme_font_size_override("font_size", 9)
	owned_label.add_theme_color_override("font_color", COLOR_TEXT)
	owned_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	owned_label.add_theme_constant_override("outline_size", 2)
	owned_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owned_pill.add_child(owned_label)
	_update_owned_label()

func _build_merchant_dialogue() -> void:
	# Seated neatly below the wizard merchant's counter edge so the wizard stays 100% visible
	var scroll := TextureRect.new()
	scroll.texture = TEX_PARCHMENT_MED
	scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll.stretch_mode = TextureRect.STRETCH_SCALE
	scroll.position = Vector2(14.0, 300.0)
	scroll.size = Vector2(266.0, 100.0)
	scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(scroll)

	var speaker_pill := Panel.new()
	speaker_pill.position = Vector2(72.0, 291.0)
	speaker_pill.size = Vector2(150.0, 18.0)
	speaker_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speaker_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.28, 0.07, 0.09, 0.96), Color(0.84, 0.66, 0.28, 0.95), 1, 5))
	_content.add_child(speaker_pill)

	var merch_lbl := Label.new()
	merch_lbl.text = "ROYAL MERCHANT"
	merch_lbl.position = Vector2.ZERO
	merch_lbl.size = speaker_pill.size
	merch_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	merch_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	merch_lbl.add_theme_font_override("font", FONT_TITLE)
	merch_lbl.add_theme_font_size_override("font_size", 8)
	merch_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	merch_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02))
	merch_lbl.add_theme_constant_override("outline_size", 2)
	merch_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speaker_pill.add_child(merch_lbl)

	bubble_label = Label.new()
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.text = GREETING
	bubble_label.position = Vector2(19.0, 17.0)
	bubble_label.size = Vector2(228.0, 68.0)
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	bubble_label.add_theme_font_override("font", FONT_SHOP)
	bubble_label.add_theme_font_size_override("font_size", 10)
	bubble_label.add_theme_color_override("font_color", COLOR_INK)
	bubble_label.add_theme_constant_override("line_spacing", 2)
	bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(bubble_label)

func _make_plaque_glow_sb(hovered: bool, gone: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if gone:
		sb.bg_color = Color(0.02, 0.015, 0.03, 0.45)
		sb.set_border_width_all(0)
	elif hovered:
		sb.bg_color = Color(0.46, 0.28, 0.78, 0.16)
		sb.border_color = Color(1.0, 0.85, 0.36, 0.90)
		sb.set_border_width_all(1)
		sb.shadow_color = Color(1.0, 0.82, 0.26, 0.32)
		sb.shadow_size = 5
	else:
		sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		sb.set_border_width_all(0)
	sb.set_corner_radius_all(4)
	return sb

func _build_relic_cards() -> void:
	_relic_outline_mat = ShaderMaterial.new()
	_relic_outline_mat.shader = RELIC_OUTLINE_SHADER
	_relic_outline_mat.set_shader_parameter("outline_color", Color(1.0, 0.84, 0.22, 1.0))
	_relic_outline_mat.set_shader_parameter("outline_width", 5.0)

	var empty_sb := StyleBoxEmpty.new()
	empty_sb.set_content_margin_all(0)

	var card_w := 120.0
	var card_h := 112.0

	for i in range(OFFER_COUNT):
		var plaque := _native_to_panel(PLAQUE_NATIVE[i])
		var plaque_cx := plaque.position.x + plaque.size.x * 0.5

		var card := PanelContainer.new()
		card.position = Vector2(plaque_cx - card_w * 0.5, plaque.position.y - 2.0)
		card.size = Vector2(card_w, card_h)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", empty_sb)
		card.gui_input.connect(_on_card_gui_input.bind(i))
		card.mouse_entered.connect(_on_card_mouse_entered.bind(i))
		card.mouse_exited.connect(_on_card_mouse_exited.bind(i))
		_content.add_child(card)
		_offer_cards.append(card)

		var holder := Control.new()
		holder.name = "Holder"
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(holder)

		var plaque_x := (card_w - plaque.size.x) * 0.5
		var plaque_y := 2.0

		var plaque_glow := Panel.new()
		plaque_glow.name = "PlaqueGlow"
		plaque_glow.position = Vector2(plaque_x + 4.0, plaque_y + 4.0)
		plaque_glow.size = Vector2(plaque.size.x - 8.0, plaque.size.y - 8.0)
		plaque_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plaque_glow.add_theme_stylebox_override("panel", _make_plaque_glow_sb(false, false))
		holder.add_child(plaque_glow)

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = Vector2(48.0, 48.0)
		icon.pivot_offset = icon.size * 0.5
		var icon_home_y := plaque_y + (plaque.size.y - icon.size.y) * 0.5
		icon.position = Vector2((card_w - icon.size.x) * 0.5, icon_home_y)
		icon.set_meta("_home_y", icon_home_y)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(icon)

		var state_label := Label.new()
		state_label.name = "State"
		state_label.position = Vector2(plaque_x, plaque_y)
		state_label.size = plaque.size
		state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		state_label.add_theme_font_override("font", FONT_TITLE)
		state_label.add_theme_font_size_override("font_size", 12)
		state_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.36))
		state_label.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.02))
		state_label.add_theme_constant_override("outline_size", 4)
		state_label.visible = false
		state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(state_label)

		var name_plaque := Panel.new()
		name_plaque.name = "NamePlaque"
		name_plaque.position = Vector2(0.0, plaque_y + plaque.size.y + 3.0)
		name_plaque.size = Vector2(card_w, 25.0)
		name_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.06, 0.038, 0.048, 0.92), Color(0.68, 0.50, 0.24, 0.85), 1, 5))
		holder.add_child(name_plaque)

		var name_label := Label.new()
		name_label.name = "Name"
		name_label.position = Vector2(4.0, 1.0)
		name_label.size = Vector2(card_w - 8.0, 23.0)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.add_theme_font_override("font", FONT_TITLE)
		name_label.add_theme_font_size_override("font_size", 8)
		name_label.add_theme_color_override("font_color", COLOR_TEXT)
		name_label.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
		name_label.add_theme_constant_override("outline_size", 2)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_plaque.add_child(name_label)

		var price_pill := Panel.new()
		price_pill.name = "PricePill"
		price_pill.position = Vector2((card_w - 64.0) * 0.5, plaque_y + plaque.size.y + 30.0)
		price_pill.size = Vector2(64.0, 18.0)
		price_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.14, 0.085, 0.045, 0.94), Color(0.78, 0.60, 0.24, 0.88), 1, 5))
		holder.add_child(price_pill)

		var p_coin := TextureRect.new()
		p_coin.texture = TEX_COIN
		p_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_coin.position = Vector2(6.0, 2.0)
		p_coin.size = Vector2(13.0, 13.0)
		p_coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price_pill.add_child(p_coin)

		var p_lbl := Label.new()
		p_lbl.text = "%d GOLD" % RELIC_PRICE
		p_lbl.position = Vector2(21.0, 0.0)
		p_lbl.size = Vector2(price_pill.size.x - 24.0, 18.0)
		p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		p_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p_lbl.add_theme_font_override("font", FONT_TITLE)
		p_lbl.add_theme_font_size_override("font_size", 8)
		p_lbl.add_theme_color_override("font_color", COLOR_GOLD)
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price_pill.add_child(p_lbl)

func _build_detail_plaque() -> void:
	# Counter front below the 3 pedestals, leaving the barrel & treasure chest visible on the right
	var plaque := Panel.new()
	plaque.position = Vector2(292.0, 300.0)
	plaque.size = Vector2(382.0, 58.0)
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.055, 0.036, 0.050, 0.92), Color(0.72, 0.54, 0.24, 0.86)))
	_content.add_child(plaque)

	detail_title_label = Label.new()
	detail_title_label.text = "HOVER A RELIC PEDESTAL"
	detail_title_label.position = Vector2(12.0, 4.0)
	detail_title_label.size = Vector2(358.0, 16.0)
	detail_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail_title_label.add_theme_font_override("font", FONT_TITLE)
	detail_title_label.add_theme_font_size_override("font_size", 10)
	detail_title_label.add_theme_color_override("font_color", COLOR_GOLD)
	detail_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(detail_title_label)

	detail_desc_label = Label.new()
	detail_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_desc_label.position = Vector2(12.0, 21.0)
	detail_desc_label.size = Vector2(358.0, 34.0)
	detail_desc_label.custom_minimum_size = Vector2(358.0, 34.0)
	detail_desc_label.text = "Hover a relic above to read its enchantment, and double-click it to buy."
	detail_desc_label.add_theme_font_override("font", FONT_SHOP)
	detail_desc_label.add_theme_font_size_override("font_size", 10)
	detail_desc_label.add_theme_color_override("font_color", COLOR_TEXT)
	detail_desc_label.add_theme_constant_override("line_spacing", 2)
	detail_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(detail_desc_label)

func _make_medieval_btn_sb(tex: Texture2D, tint: Color = Color.WHITE, right_margin: float = 12.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 32.0
	sb.texture_margin_right = 32.0
	sb.texture_margin_top = 10.0
	sb.texture_margin_bottom = 10.0
	sb.modulate_color = tint
	sb.content_margin_left = 12.0
	sb.content_margin_right = right_margin
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _bind_btn_anim(btn: Button) -> void:
	btn.pivot_offset = btn.size * 0.5
	btn.mouse_entered.connect(func():
		if btn.disabled:
			return
		AudioManager.play("ui_hover", 0.05, -13.0)
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func():
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)

func _build_action_row() -> void:
	var hint_pill := Panel.new()
	hint_pill.position = Vector2(292.0, 367.0)
	hint_pill.size = Vector2(194.0, 30.0)
	hint_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.06, 0.04, 0.05, 0.86), Color(0.58, 0.44, 0.22, 0.72), 1, 5))
	_content.add_child(hint_pill)

	var hint_lbl := Label.new()
	hint_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hint_lbl.offset_left = 6.0
	hint_lbl.offset_right = -6.0
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_override("font", FONT_SHOP)
	hint_lbl.add_theme_font_size_override("font_size", 10)
	hint_lbl.add_theme_color_override("font_color", Color(0.95, 0.86, 0.62))
	hint_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	hint_lbl.add_theme_constant_override("outline_size", 2)
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_lbl.text = "Double-click a relic to buy"
	hint_pill.add_child(hint_lbl)

	reroll_button = Button.new()
	reroll_button.position = Vector2(496.0, 364.0)
	reroll_button.size = Vector2(178.0, 36.0)
	reroll_button.text = "REROLL WARES"
	reroll_button.tooltip_text = REROLL_HINT
	reroll_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	reroll_button.focus_mode = Control.FOCUS_NONE
	reroll_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	reroll_button.add_theme_font_override("font", FONT_TITLE)
	reroll_button.add_theme_font_size_override("font_size", 9)
	reroll_button.add_theme_color_override("font_color", Color(0.96, 0.90, 1.0))
	reroll_button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 1.0))
	reroll_button.add_theme_color_override("font_pressed_color", COLOR_GOLD)
	reroll_button.add_theme_color_override("font_disabled_color", Color(0.58, 0.54, 0.58))
	reroll_button.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.18))
	reroll_button.add_theme_constant_override("outline_size", 3)
	var purple_tint := Color(0.76, 0.72, 1.18)
	reroll_button.add_theme_stylebox_override("normal", _make_medieval_btn_sb(TEX_BTN_NORMAL, purple_tint, 48.0))
	reroll_button.add_theme_stylebox_override("hover", _make_medieval_btn_sb(TEX_BTN_HOVER, purple_tint, 48.0))
	reroll_button.add_theme_stylebox_override("pressed", _make_medieval_btn_sb(TEX_BTN_PRESSED, purple_tint, 48.0))
	reroll_button.add_theme_stylebox_override("disabled", _make_medieval_btn_sb(TEX_BTN_PRESSED, Color(0.52, 0.48, 0.62), 48.0))
	reroll_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	reroll_button.pressed.connect(_on_reroll_pressed)
	_bind_btn_anim(reroll_button)
	_content.add_child(reroll_button)

	reroll_cost_icon = TextureRect.new()
	reroll_cost_icon.texture = TEX_COIN
	reroll_cost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	reroll_cost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	reroll_cost_icon.size = Vector2(14.0, 14.0)
	reroll_cost_icon.position = Vector2(reroll_button.size.x - 32.0, (reroll_button.size.y - 14.0) * 0.5)
	reroll_cost_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reroll_cost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reroll_button.add_child(reroll_cost_icon)

	reroll_cost_label = Label.new()
	reroll_cost_label.text = "%d" % REROLL_COST
	reroll_cost_label.position = Vector2(reroll_button.size.x - 50.0, 0.0)
	reroll_cost_label.size = Vector2(16.0, reroll_button.size.y)
	reroll_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	reroll_cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reroll_cost_label.add_theme_font_override("font", FONT_TITLE)
	reroll_cost_label.add_theme_font_size_override("font_size", 10)
	reroll_cost_label.add_theme_color_override("font_color", COLOR_GOLD)
	reroll_cost_label.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.18))
	reroll_cost_label.add_theme_constant_override("outline_size", 2)
	reroll_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reroll_button.add_child(reroll_cost_label)

func _build_close_button() -> void:
	close_button = Button.new()
	close_button.text = ""
	close_button.icon = TEX_CLOSE_MEDAL
	close_button.expand_icon = true
	close_button.position = Vector2(PANEL_SIZE.x - 42.0, 4.0)
	close_button.size = Vector2(36.0, 36.0)
	close_button.custom_minimum_size = close_button.size
	close_button.pivot_offset = close_button.size * 0.5
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_button.mouse_filter = Control.MOUSE_FILTER_STOP
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.tooltip_text = "Close the shop (Esc)"
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	close_button.mouse_entered.connect(func(): _tween_close_scale(1.12))
	close_button.mouse_exited.connect(func(): _tween_close_scale(1.0))
	close_button.pressed.connect(_close)
	_content.add_child(close_button)

func _tween_close_scale(target: float) -> void:
	if close_button == null or not is_instance_valid(close_button):
		return
	var tw := create_tween()
	tw.tween_property(close_button, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _refresh_offers() -> void:
	var used_ids: Array[String] = []
	for o in offers:
		if o.has("id") and o["id"] != null:
			used_ids.append(str(o["id"]))

	offers.clear()
	var pool := RELICS.duplicate(true)
	pool = pool.filter(func(e): return not owned_relic_ids.has(str(e.get("id", ""))))
	if pool.is_empty():
		pool = RELICS.duplicate(true)
	pool.shuffle()
	var chosen: Array[Dictionary] = []
	for entry in pool:
		var id_: String = str(entry["id"])
		if not used_ids.has(id_):
			chosen.append(entry)
			used_ids.append(id_)
			if chosen.size() == OFFER_COUNT:
				break
	for i in range(OFFER_COUNT):
		if i < chosen.size():
			offers.append(chosen[i])
		else:
			offers.append({
				"id": "",
				"name": "No wares",
				"file": "",
				"desc": "No wares available on this pedestal.",
			})
	selected_offer = -1
	hovered_offer = -1
	_update_cards()
	_update_detail_plaque()
	_update_buttons()
	if bubble_label != null:
		_set_bubble_text(GREETING)

func refresh_for_round() -> void:
	_refresh_offers()

func _update_owned_label() -> void:
	if owned_label != null and is_instance_valid(owned_label):
		owned_label.text = "RELICS %d/%d" % [owned_relic_ids.size(), RELICS.size()]

func _update_detail_plaque() -> void:
	if detail_title_label == null or detail_desc_label == null:
		return
	var active_idx := hovered_offer if hovered_offer >= 0 else selected_offer
	if active_idx >= 0 and active_idx < offers.size():
		var offer := offers[active_idx]
		detail_title_label.text = str(offer.get("name", "")).to_upper()
		detail_desc_label.text = str(offer.get("desc", ""))
	else:
		detail_title_label.text = "HOVER A RELIC PEDESTAL"
		detail_desc_label.text = "Hover a relic above to read its enchantment, and double-click it to buy."

func _update_cards() -> void:
	for i in range(OFFER_COUNT):
		var card := _offer_cards[i]
		if card == null or i >= offers.size():
			continue
		var offer := offers[i]
		var plaque_glow: Panel = card.get_node_or_null("Holder/PlaqueGlow")
		var icon: TextureRect = card.get_node_or_null("Holder/Icon")
		var name_plaque: Panel = card.get_node_or_null("Holder/NamePlaque")
		var name_label: Label = card.get_node_or_null("Holder/NamePlaque/Name")
		var price_pill: Control = card.get_node_or_null("Holder/PricePill")
		var state_label: Label = card.get_node_or_null("Holder/State")
		var sold := bool(offer.get("sold", false))
		var owned := owned_relic_ids.has(str(offer.get("id", "")))
		var gone := sold or owned
		var hovered := i == hovered_offer and not gone
		if icon != null:
			if offer.has("file") and offer["file"] != "":
				var path := RELIC_DIR + str(offer["file"])
				icon.texture = load(path) as Texture2D
			else:
				icon.texture = null
			icon.modulate = Color(0.35, 0.35, 0.42, 0.72) if gone else Color.WHITE
			icon.material = _relic_outline_mat if hovered else null
		if plaque_glow != null:
			plaque_glow.add_theme_stylebox_override("panel", _make_plaque_glow_sb(hovered, gone))
		if name_plaque != null:
			if gone:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.04, 0.03, 0.045, 0.80), Color(0.34, 0.28, 0.22, 0.60), 1, 5))
			elif hovered:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.12, 0.07, 0.16, 0.96), Color(1.0, 0.85, 0.36, 0.98), 2, 5))
			else:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.06, 0.038, 0.048, 0.92), Color(0.68, 0.50, 0.24, 0.85), 1, 5))
		if name_label != null:
			name_label.text = str(offer.get("name", ""))
			if gone:
				name_label.add_theme_color_override("font_color", Color(0.54, 0.52, 0.58))
			elif hovered:
				name_label.add_theme_color_override("font_color", COLOR_GOLD)
			else:
				name_label.add_theme_color_override("font_color", COLOR_TEXT)
		if price_pill != null:
			price_pill.visible = not gone
		if state_label != null:
			state_label.visible = gone
			state_label.text = "OWNED" if owned else "SOLD"

func _inspect_offer(slot_index: int, play_sound: bool = false) -> void:
	if slot_index < 0 or slot_index >= offers.size():
		return
	var changed := selected_offer != slot_index
	selected_offer = slot_index
	var offer := offers[slot_index]
	if changed:
		var relic_name := str(offer.get("name", "this relic"))
		var sold := bool(offer.get("sold", false))
		var owned := owned_relic_ids.has(str(offer.get("id", "")))
		if sold or owned:
			_set_bubble_text(GONE_LINE)
		else:
			var tmpl: String = INSPECT_LINES[slot_index % INSPECT_LINES.size()]
			if tmpl.count("%") == 2:
				_set_bubble_text(tmpl % [relic_name, RELIC_PRICE])
			else:
				_set_bubble_text(tmpl % relic_name)
	if play_sound:
		AudioManager.play("ui_click", 0.04, -5.0)
	_update_cards()
	_update_detail_plaque()

func _on_card_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var now := Time.get_ticks_msec()
			if event.double_click or (_last_click_slot == slot_index and now - _last_click_time < 450):
				_buy(slot_index)
				_last_click_slot = -1
				_last_click_time = 0
			else:
				_inspect_offer(slot_index, true)
				_last_click_slot = slot_index
				_last_click_time = now

func _buy(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= offers.size():
		return
	selected_offer = slot_index
	var offer := offers[slot_index]
	if bool(offer.get("sold", false)) or owned_relic_ids.has(str(offer.get("id", ""))):
		_set_bubble_text(GONE_LINE)
		return
	if wave_spawner == null or not wave_spawner.spend_chips(RELIC_PRICE):
		_set_bubble_text(NO_GOLD_LINE)
		return
	offers[slot_index]["sold"] = true
	owned_relic_ids.append(str(offer.get("id", "")))
	AudioManager.play("shop_purchase", 0.04, -3.0)
	AudioManager.play("coins_clink", 0.06, -5.0)
	_update_cards()
	_update_detail_plaque()
	_update_owned_label()
	_update_buttons()
	_set_bubble_text(BOUGHT_LINE)

func _update_buttons() -> void:
	if reroll_button != null:
		reroll_button.disabled = wave_spawner == null or wave_spawner.chips < REROLL_COST

func _on_card_mouse_entered(slot_index: int) -> void:
	hovered_offer = slot_index
	var card := _offer_cards[slot_index] if slot_index >= 0 and slot_index < _offer_cards.size() else null
	if card != null:
		var icon: Control = card.get_node_or_null("Holder/Icon")
		if icon != null:
			var offer := offers[slot_index] if slot_index < offers.size() else {}
			var gone := bool(offer.get("sold", false)) or owned_relic_ids.has(str(offer.get("id", "")))
			if not gone:
				AudioManager.play("ui_hover", 0.05, -14.0)
				_tween_icon(icon, 1.10, float(icon.get_meta("_home_y", icon.position.y)) - 3.0)
	_inspect_offer(slot_index)

func _on_card_mouse_exited(slot_index: int) -> void:
	if hovered_offer == slot_index:
		hovered_offer = -1
	var card := _offer_cards[slot_index] if slot_index >= 0 and slot_index < _offer_cards.size() else null
	if card != null:
		var icon: Control = card.get_node_or_null("Holder/Icon")
		if icon != null:
			_tween_icon(icon, 1.0, float(icon.get_meta("_home_y", icon.position.y)))
	_update_cards()
	_update_detail_plaque()

func _on_reroll_pressed() -> void:
	if wave_spawner == null or not wave_spawner.spend_chips(REROLL_COST):
		_set_bubble_text(NO_GOLD_LINE)
		return
	AudioManager.play("shop_reroll", 0.06, -3.0)
	AudioManager.play("coins_clink", 0.06, -6.0)
	_refresh_offers()
	_set_bubble_text(REROLL_LINE)

func _on_merge_executed(hand_name: String) -> void:
	if bubble_label != null:
		bubble_label.text = "FUSION EXECUTED: " + hand_name + "!"
	AudioManager.play("ui_click", 0.03, -10.0)

func _close() -> void:
	close()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func _set_bubble_text(text: String) -> void:
	if bubble_label == null:
		return
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	bubble_label.text = ""
	_bubble_tween = create_tween()
	for i in range(text.length()):
		_bubble_tween.tween_callback(func():
			if bubble_label != null and is_instance_valid(bubble_label):
				bubble_label.text = text.substr(0, bubble_label.text.length() + 1)
		)
		_bubble_tween.tween_interval(0.015)

func _tween_icon(icon: Control, scale_val: float, target_y: float) -> void:
	if icon == null or not is_instance_valid(icon):
		return
	var tw := icon.create_tween().set_parallel(true)
	tw.tween_property(icon, "scale", Vector2(scale_val, scale_val), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon, "position:y", target_y, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func open() -> void:
	if visible:
		return
	move_to_front()
	visible = true
	if offers.is_empty():
		_refresh_offers()
	selected_offer = -1
	hovered_offer = -1
	_update_cards()
	_update_detail_plaque()
	_update_owned_label()
	_update_buttons()
	if gold_label != null and wave_spawner != null:
		gold_label.text = "GOLD: %d" % wave_spawner.chips
	if bubble_label != null:
		_set_bubble_text(GREETING)
	if _dim != null:
		_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = Vector2(PANEL_HOME.x - SLIDE_DISTANCE, PANEL_HOME.y)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", PANEL_HOME, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _dim != null:
		_slide_tween.tween_property(_dim, "color", DIM_COLOR, 0.24)
	AudioManager.play("shop_bell", 0.0, -3.0)
	AudioManager.play("door_open", 0.04, -6.0)
	shop_opened.emit()

func close() -> void:
	if not visible:
		return
	hovered_offer = -1
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", Vector2(PANEL_HOME.x - SLIDE_DISTANCE, PANEL_HOME.y), 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if _dim != null:
		_slide_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.2)
	_slide_tween.chain().tween_callback(func():
		visible = false
		AudioManager.play("door_close", 0.04, -6.0)
		AudioManager.play("shop_bell", 0.0, -4.0)
		shop_closed.emit()
	)

func _on_chips_changed(new_chips: int) -> void:
	if gold_label != null:
		gold_label.text = "GOLD: %d" % new_chips
		_update_buttons()
