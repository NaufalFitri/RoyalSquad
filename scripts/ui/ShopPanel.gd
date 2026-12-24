# res://scripts/ui/ShopPanel.gd
extends Control

signal shop_opened
signal shop_closed

const TEX_SHOP := preload("res://assets/sprites/shop/shop_medieval.png")
const TEX_MERCHANT := preload("res://assets/sprites/shop/merchant_medieval.png")
const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"
const RELIC_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const FONT_SHOP := preload("res://assets/fonts/smallburg-Regular.ttf")

const RELIC_PRICE := 160
const REROLL_COST := 50
const OFFER_COUNT := 3

const SHOP_SCALE := 960.0 / 1344.0
const VIEW_SCALE := 0.8
const VIEW_OFFSET := Vector2((960.0 - 960.0 * VIEW_SCALE) * 0.5, (540.0 - 540.0 * VIEW_SCALE) * 0.5)
const SLIDE_DISTANCE := 860.0

const SLOT_NATIVE := [
	Rect2(478, 305, 186, 172),
	Rect2(698, 305, 186, 172),
	Rect2(920, 305, 186, 172),
]
const REROLL_NATIVE := Rect2(1034, 558, 240, 96)
const MERCHANT_NATIVE := Rect2(118.0, 144.0, 186.0, 186.0)
const WINDOW_CLIP_NATIVE := Rect2(112.0, 128.0, 198.0, 168.0)
const GOLD_NATIVE := Rect2(482, 122, 174, 42)

const BUBBLE_RECT := Rect2(478, 48, 350, 68)
const HINT_RECT := Rect2(200, 458, 480, 40)
const TEX_CLOSE_MEDAL := preload("res://assets/sprites/ui/codex_close.png")
const DIM_COLOR := Color(0.02, 0.01, 0.035, 0.8)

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

const GREETING := "Welcome, commander. Click a relic on the shelf and I will tell you its power."
const BOUGHT_LINE := "A fine choice! May it serve you well."
const NO_GOLD_LINE := "Not enough gold, friend. Come back with a fuller pouch."
const REROLL_LINE := "New wares for you! Take a look."
const REROLL_HINT := "Reroll all 3 relics for a new set. It costs 2 gold."
const GONE_LINE := "That one is already gone, commander."

var wave_spawner: WaveSpawner
var gold_label: Label
var owned_label: Label
var merchant: TextureRect
var bubble_label: Label
var buy_button: Button
var buy_cost_icon: TextureRect
var buy_cost_label: Label
var reroll_button: Button
var close_button: Button
var _offer_cards: Array[PanelContainer] = []

var offers: Array[Dictionary] = []
var owned_relic_ids: Array[String] = []
var selected_offer: int = -1

var _dim: ColorRect
var _card_normal_sb: StyleBoxEmpty
var _relic_outline_mat: ShaderMaterial
var _buy_disabled_sb: StyleBoxFlat
var _content: Control
var _slide_tween: Tween
var _bubble_tween: Tween
var _merchant_tween: Tween

func setup(spawner: WaveSpawner) -> void:
	wave_spawner = spawner
	if wave_spawner and not wave_spawner.chips_changed.is_connected(_on_chips_changed):
		wave_spawner.chips_changed.connect(_on_chips_changed)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(960.0, 540.0)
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

	_content = Control.new()
	_content.size = Vector2(960, 540)
	_content.scale = Vector2(VIEW_SCALE, VIEW_SCALE)
	_content.position = Vector2(VIEW_OFFSET.x - SLIDE_DISTANCE, VIEW_OFFSET.y)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)

	_build_background()
	_build_merchant()
	_build_relic_cards()
	_build_reroll_hotspot()
	_build_gold_label()
	_build_dialogue_bubble()
	_build_buy_button()
	_build_close_button()
	_build_hint()

	_start_merchant_idle()

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = TEX_SHOP
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = Vector2(960, 540)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bg)

func _native_to_screen(native_rect: Rect2) -> Rect2:
	return Rect2(native_rect.position * SHOP_SCALE, native_rect.size * SHOP_SCALE)

func _build_merchant() -> void:
	var clip_rect := _native_to_screen(WINDOW_CLIP_NATIVE)
	var clip := Control.new()
	clip.position = clip_rect.position
	clip.size = clip_rect.size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(clip)

	merchant = TextureRect.new()
	merchant.texture = TEX_MERCHANT
	merchant.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	merchant.stretch_mode = TextureRect.STRETCH_SCALE
	var m_rect := _native_to_screen(MERCHANT_NATIVE)
	merchant.position = m_rect.position - clip_rect.position
	merchant.size = m_rect.size
	merchant.modulate = Color(0.95, 0.92, 0.88, 1.0)
	merchant.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	merchant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(merchant)

func _build_relic_cards() -> void:
	_card_normal_sb = StyleBoxEmpty.new()
	_card_normal_sb.set_content_margin_all(0)
	_relic_outline_mat = ShaderMaterial.new()
	_relic_outline_mat.shader = RELIC_OUTLINE_SHADER
	_relic_outline_mat.set_shader_parameter("outline_color", Color(1.0, 0.84, 0.22, 1.0))
	_relic_outline_mat.set_shader_parameter("outline_width", 6.0)

	for i in range(OFFER_COUNT):
		var rect := _native_to_screen(SLOT_NATIVE[i])
		var card := PanelContainer.new()
		card.position = rect.position
		card.size = rect.size
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", _card_normal_sb)
		card.gui_input.connect(_on_card_gui_input.bind(i))
		card.mouse_entered.connect(_on_card_mouse_entered.bind(i))
		card.pivot_offset = rect.size * 0.5
		card.mouse_entered.connect(func(): _tween_card(card, 1.04, -4.0))
		card.mouse_exited.connect(func(): _tween_card(card, 1.0, 0.0))
		_content.add_child(card)
		_offer_cards.append(card)

		var holder := Control.new()
		holder.name = "Holder"
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(holder)

		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = Vector2(74, 74)
		icon.position = Vector2((rect.size.x - 74.0) * 0.5, (rect.size.y - 74.0) * 0.5 - 4.0)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(icon)

		var name_label := Label.new()
		name_label.name = "Name"
		name_label.position = Vector2(4.0, rect.size.y - 34.0)
		name_label.size = Vector2(rect.size.x - 8.0, 30.0)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.add_theme_font_override("font", FONT_SHOP)
		name_label.add_theme_font_size_override("font_size", 9)
		name_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
		name_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
		name_label.add_theme_constant_override("outline_size", 3)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(name_label)

		var state_label := Label.new()
		state_label.name = "State"
		state_label.position = Vector2.ZERO
		state_label.size = rect.size
		state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		state_label.add_theme_font_override("font", FONT_SHOP)
		state_label.add_theme_font_size_override("font_size", 20)
		state_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
		state_label.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.02))
		state_label.add_theme_constant_override("outline_size", 5)
		state_label.visible = false
		state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(state_label)


func _build_reroll_hotspot() -> void:
	var rrect := _native_to_screen(REROLL_NATIVE)
	var hotspot := PanelContainer.new()
	hotspot.position = rrect.position
	hotspot.size = rrect.size
	hotspot.mouse_filter = Control.MOUSE_FILTER_STOP
	hotspot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hotspot.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	hotspot.tooltip_text = REROLL_HINT
	hotspot.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: _on_reroll_pressed())
	_content.add_child(hotspot)

func _build_gold_label() -> void:
	var gold_rect := _native_to_screen(GOLD_NATIVE)
	gold_label = Label.new()
	gold_label.text = "GOLD: %d" % wave_spawner.chips
	gold_label.position = gold_rect.position
	gold_label.size = gold_rect.size
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gold_label.add_theme_font_override("font", FONT_SHOP)
	gold_label.add_theme_font_size_override("font_size", 13)
	gold_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	gold_label.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.05))
	gold_label.add_theme_constant_override("outline_size", 2)
	gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(gold_label)

	owned_label = Label.new()
	owned_label.position = Vector2(gold_rect.position.x + gold_rect.size.x + 8.0, gold_rect.position.y)
	owned_label.size = Vector2(110.0, gold_rect.size.y)
	owned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	owned_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	owned_label.add_theme_font_override("font", FONT_SHOP)
	owned_label.add_theme_font_size_override("font_size", 11)
	owned_label.add_theme_color_override("font_color", Color(0.98, 0.89, 0.65))
	owned_label.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.05))
	owned_label.add_theme_constant_override("outline_size", 2)
	owned_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(owned_label)
	_update_owned_label()

func _build_dialogue_bubble() -> void:
	var bubble_bg := Panel.new()
	bubble_bg.position = BUBBLE_RECT.position
	bubble_bg.size = BUBBLE_RECT.size
	var bubble_sb := StyleBoxFlat.new()
	bubble_sb.bg_color = Color(0.06, 0.035, 0.025, 0.88)
	bubble_sb.border_color = Color(0.72, 0.56, 0.30, 0.95)
	bubble_sb.set_border_width_all(2)
	bubble_sb.set_corner_radius_all(8)
	bubble_bg.add_theme_stylebox_override("panel", bubble_sb)
	bubble_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bubble_bg)

	bubble_label = Label.new()
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.text = GREETING
	bubble_label.position = BUBBLE_RECT.position + Vector2(12.0, 8.0)
	bubble_label.size = BUBBLE_RECT.size - Vector2(24.0, 16.0)
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	bubble_label.add_theme_font_override("font", FONT_SHOP)
	bubble_label.add_theme_font_size_override("font_size", 11)
	bubble_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	bubble_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0))
	bubble_label.add_theme_constant_override("outline_size", 2)
	bubble_label.z_index = 6
	bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bubble_label)

func _make_button_sb(bg: Color, border: Color, right_margin: float = 8.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8.0
	sb.content_margin_right = right_margin
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

func _build_buy_button() -> void:
	buy_button = Button.new()
	buy_button.size = Vector2(190.0, 26.0)
	buy_button.position = Vector2((_content.size.x - buy_button.size.x) * 0.5, 386.0)
	buy_button.custom_minimum_size = buy_button.size
	buy_button.text = "SELECT A RELIC"
	buy_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy_button.focus_mode = Control.FOCUS_NONE
	buy_button.add_theme_font_override("font", FONT_SHOP)
	buy_button.add_theme_font_size_override("font_size", 11)
	buy_button.add_theme_color_override("font_color", Color(1.0, 0.93, 0.7))
	buy_button.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.85))
	buy_button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.4))
	buy_button.add_theme_color_override("font_disabled_color", Color(0.62, 0.58, 0.5))
	buy_button.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03))
	buy_button.add_theme_constant_override("outline_size", 2)
	buy_button.add_theme_stylebox_override("normal", _make_button_sb(Color(0.24, 0.13, 0.08, 0.95), Color(0.85, 0.68, 0.32), 36.0))
	buy_button.add_theme_stylebox_override("hover", _make_button_sb(Color(0.34, 0.19, 0.10, 0.98), Color(1.0, 0.85, 0.45), 36.0))
	buy_button.add_theme_stylebox_override("pressed", _make_button_sb(Color(0.18, 0.10, 0.06, 0.98), Color(0.7, 0.55, 0.25), 36.0))
	_buy_disabled_sb = _make_button_sb(Color(0.20, 0.13, 0.09, 0.9), Color(0.5, 0.4, 0.28), 8.0)
	buy_button.add_theme_stylebox_override("disabled", _buy_disabled_sb)
	buy_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	buy_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	buy_button.mouse_filter = Control.MOUSE_FILTER_STOP
	buy_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	buy_button.pressed.connect(_buy, false)
	_content.add_child(buy_button)

	buy_cost_icon = TextureRect.new()
	buy_cost_icon.texture = TEX_COIN
	buy_cost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	buy_cost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	buy_cost_icon.size = Vector2(14, 14)
	buy_cost_icon.position = Vector2(buy_button.size.x - 18.0, (buy_button.size.y - 14.0) * 0.5)
	buy_cost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_cost_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	buy_button.add_child(buy_cost_icon)

	buy_cost_label = Label.new()
	buy_cost_label.text = "%d" % RELIC_PRICE
	buy_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy_cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	buy_cost_label.size = Vector2(18.0, buy_button.size.y)
	buy_cost_label.position = Vector2(buy_button.size.x - 40.0, 0.0)
	buy_cost_label.add_theme_font_override("font", FONT_SHOP)
	buy_cost_label.add_theme_font_size_override("font_size", 11)
	buy_cost_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.6))
	buy_cost_label.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03))
	buy_cost_label.add_theme_constant_override("outline_size", 2)
	buy_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_button.add_child(buy_cost_label)

func _build_close_button() -> void:
	close_button = Button.new()
	close_button.text = ""
	close_button.icon = TEX_CLOSE_MEDAL
	close_button.expand_icon = true
	# Seated on the shop frame's top-right corner ornament instead of floating above it.
	close_button.position = Vector2(_content.size.x - 60.0, 74.0)
	close_button.size = Vector2(48.0, 48.0)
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

func _build_hint() -> void:
	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.text = REROLL_HINT
	hint.position = HINT_RECT.position
	hint.size = HINT_RECT.size
	hint.add_theme_font_override("font", FONT_SHOP)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color(0.88, 0.82, 0.68))
	hint.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.05))
	hint.add_theme_constant_override("outline_size", 1)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(hint)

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
				"desc": "No wares available on this shelf.",
			})
	selected_offer = -1
	_update_cards()
	_update_buttons()
	if bubble_label != null:
		if selected_offer == -1:
			_set_bubble_text(GREETING)
		else:
			_set_bubble_text(str(offers[selected_offer].get("desc", "")))


func refresh_for_round() -> void:
	_refresh_offers()

func _update_owned_label() -> void:
	if owned_label != null and is_instance_valid(owned_label):
		owned_label.text = "RELICS %d/%d" % [owned_relic_ids.size(), RELICS.size()]

func _update_cards() -> void:
	for i in range(OFFER_COUNT):
		var card := _offer_cards[i]
		if card == null:
			continue
		var offer := offers[i]
		var icon: TextureRect = card.get_node_or_null("Holder/Icon")
		var name_label: Label = card.get_node_or_null("Holder/Name")
		var state_label: Label = card.get_node_or_null("Holder/State")
		var sold := bool(offer.get("sold", false))
		var owned := owned_relic_ids.has(str(offer.get("id", "")))
		var gone := sold or owned
		var selected := i == selected_offer and not gone
		if icon != null:
			if offer.has("file") and offer["file"] != "":
				var path := RELIC_DIR + str(offer["file"])
				icon.texture = load(path) as Texture2D
			else:
				icon.texture = null
			icon.modulate = Color(0.4, 0.4, 0.45) if gone else Color.WHITE
			icon.material = _relic_outline_mat if selected else null
		if name_label != null:
			name_label.text = str(offer.get("name", ""))
			if gone:
				name_label.add_theme_color_override("font_color", Color(0.55, 0.55, 0.6))
			elif selected:
				name_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
			else:
				name_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
		if state_label != null:
			state_label.visible = gone
			state_label.text = "OWNED" if owned else "SOLD"
		card.add_theme_stylebox_override("panel", _card_normal_sb)

func _select_offer(slot_index: int, play_sound: bool = false) -> void:
	if slot_index < 0 or slot_index >= offers.size():
		return
	selected_offer = slot_index
	var offer := offers[slot_index]
	_set_bubble_text(str(offer.get("desc", "")))
	if play_sound:
		AudioManager.play("ui_click", 0.04, -5.0)
	_update_cards()
	_update_buttons()

var _last_click_slot: int = -1
var _last_click_time: int = 0

func _on_card_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var now := Time.get_ticks_msec()
			if selected_offer == slot_index and _last_click_slot == slot_index and now - _last_click_time < 420:
				_buy()
			else:
				_select_offer(slot_index, true)
			_last_click_slot = slot_index
			_last_click_time = now

func _buy() -> void:
	if selected_offer < 0 or selected_offer >= offers.size():
		return
	var offer := offers[selected_offer]
	if bool(offer.get("sold", false)):
		_set_bubble_text(GONE_LINE)
		return
	if owned_relic_ids.has(str(offer.get("id", ""))):
		_set_bubble_text(GONE_LINE)
		return
	if wave_spawner == null or not wave_spawner.spend_chips(RELIC_PRICE):
		_set_bubble_text(NO_GOLD_LINE)
		return
	offers[selected_offer]["sold"] = true
	owned_relic_ids.append(str(offer.get("id", "")))
	AudioManager.play("shop_purchase", 0.04, -3.0)
	AudioManager.play("coins_clink", 0.06, -5.0)
	_update_cards()
	_update_owned_label()
	_update_buttons()
	_set_bubble_text(BOUGHT_LINE)

func _update_buttons() -> void:
	if buy_button == null:
		return
	var can_buy := false
	if selected_offer >= 0 and selected_offer < offers.size():
		var offer := offers[selected_offer]
		var sold := bool(offer.get("sold", false))
		var owned := owned_relic_ids.has(str(offer.get("id", "")))
		can_buy = not sold and not owned
	if can_buy:
		buy_button.disabled = wave_spawner == null or wave_spawner.chips < RELIC_PRICE
		buy_button.text = "BUY %s" % str(offers[selected_offer]["name"]).split(" ")[0].to_upper()
	else:
		buy_button.disabled = true
		if selected_offer >= 0 and selected_offer < offers.size():
			var offer := offers[selected_offer]
			if owned_relic_ids.has(str(offer.get("id", ""))):
				buy_button.text = "OWNED"
			elif bool(offer.get("sold", false)):
				buy_button.text = "SOLD"
			else:
				buy_button.text = "SELECT A RELIC"
		else:
			buy_button.text = "SELECT A RELIC"
	if buy_cost_icon != null:
		buy_cost_icon.visible = can_buy
	if buy_cost_label != null:
		buy_cost_label.visible = can_buy
	if _buy_disabled_sb != null:
		_buy_disabled_sb.content_margin_right = 36.0 if can_buy else 8.0

func _on_card_mouse_entered(slot_index: int) -> void:
	_select_offer(slot_index)

func _on_reroll_pressed() -> void:
	if wave_spawner == null or not wave_spawner.spend_chips(REROLL_COST):
		_set_bubble_text(NO_GOLD_LINE)
		return
	AudioManager.play("shop_reroll", 0.06, -3.0)
	AudioManager.play("coins_clink", 0.06, -6.0)
	_refresh_offers()
	_set_bubble_text(REROLL_LINE)

func _on_merge_executed(hand_name: String) -> void:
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
		_bubble_tween.tween_interval(0.016)

func _start_merchant_idle() -> void:
	if merchant == null:
		return
	var base_y := merchant.position.y
	if _merchant_tween != null and _merchant_tween.is_valid():
		_merchant_tween.kill()
	_merchant_tween = create_tween().set_loops()
	_merchant_tween.tween_property(merchant, "position:y", base_y - 4.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_merchant_tween.tween_property(merchant, "position:y", base_y + 4.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _tween_card(card: Control, scale: float, _y_off: float) -> void:
	if card == null or not is_instance_valid(card):
		return
	var tw := card.create_tween()
	tw.tween_property(card, "scale", Vector2(scale, scale), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func open() -> void:
	if visible:
		return
	move_to_front()
	visible = true
	selected_offer = -1
	_update_cards()
	_update_owned_label()
	_update_buttons()
	if bubble_label != null:
		_set_bubble_text(GREETING)
	if _dim != null:
		_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = VIEW_OFFSET - Vector2(SLIDE_DISTANCE, 0.0)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", VIEW_OFFSET, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _dim != null:
		_slide_tween.tween_property(_dim, "color", DIM_COLOR, 0.25)
	AudioManager.play("shop_bell", 0.0, -3.0)
	AudioManager.play("door_open", 0.04, -6.0)
	shop_opened.emit()

func close() -> void:
	if not visible:
		return
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", VIEW_OFFSET - Vector2(SLIDE_DISTANCE, 0.0), 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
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
