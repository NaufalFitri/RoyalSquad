extends Control

const TEX_BANNER := preload("res://assets/sprites/shop/shop_banner_clean.png")
const TEX_MERCHANT := preload("res://assets/sprites/shop/merchant.png")
const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"

const RELIC_PRICE := 5
const REROLL_COST := 2
const OFFER_COUNT := 3

# Stand PNG (1024x1536) scaled up. Its visible art starts at native x=163,
# so the image is shifted left to make the shop touch the left screen edge.
const STAND_SCALE := 272.0 / 1024.0
const STAND_RECT := Rect2(-163.0 * STAND_SCALE, -24.0, 1024.0 * STAND_SCALE, 1536.0 * STAND_SCALE)
const SLIDE_DISTANCE := 300.0

# Inner rectangles of the 3 relic shelves in the stand PNG (native pixels).
const SLOT_NATIVE := [
	Rect2(358, 585, 352, 137),
	Rect2(358, 768, 352, 135),
	Rect2(358, 950, 352, 137),
]
# Outer plate of the REROLL sign in the stand PNG (native pixels).
const REROLL_NATIVE := Rect2(388, 1192, 295, 150)

# Merchant sits inside the top display alcove, behind the counter shelf (native pixels).
const MERCHANT_NATIVE := Rect2(307, 100, 461, 482)

# Right side of the sidebar: medieval chat box, gold, buy button.
const RIGHT_X := 200.0
const RIGHT_W := 404.0
const BUBBLE_RECT := Rect2(RIGHT_X, 14, 360, 104)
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
var merchant: TextureRect
var bubble_label: Label
var buy_button: Button
var reroll_button: Button
var close_button: Button
var _offer_cards: Array[PanelContainer] = []

var offers: Array[Dictionary] = []
var owned_relic_ids: Array[String] = []
var selected_offer: int = -1

var _dim: ColorRect
var _content: Control
var _slide_tween: Tween
var _merchant_base_pos: Vector2 = Vector2.ZERO
var _anim_time: float = 0.0
var _speak_tween: Tween

func setup(spawner: WaveSpawner) -> void:
	wave_spawner = spawner
	if wave_spawner and not wave_spawner.chips_changed.is_connected(_on_chips_changed):
		wave_spawner.chips_changed.connect(_on_chips_changed)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 100
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	# Darker backdrop behind the open shop; it blocks clicks on the battlefield.
	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)

	# Everything in the shop lives in this layer so it can slide in from the left.
	_content = Control.new()
	_content.position = Vector2(-SLIDE_DISTANCE, 0)
	_content.size = Vector2(640, 360)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)

	_build_sidebar_stand()
	_build_merchant()
	_build_relic_cards()
	_build_reroll_hotspot()
	_build_right_side_ui()

func _build_sidebar_stand() -> void:
	var stand := TextureRect.new()
	stand.texture = TEX_BANNER
	stand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stand.stretch_mode = TextureRect.STRETCH_SCALE
	stand.position = STAND_RECT.position
	stand.size = STAND_RECT.size
	stand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(stand)

func _native_to_screen(native_rect: Rect2) -> Rect2:
	return Rect2(STAND_RECT.position + native_rect.position * STAND_SCALE, native_rect.size * STAND_SCALE)

func _build_merchant() -> void:
	merchant = TextureRect.new()
	merchant.texture = TEX_MERCHANT
	merchant.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	merchant.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var rect := _native_to_screen(MERCHANT_NATIVE)
	_merchant_base_pos = rect.position
	merchant.position = _merchant_base_pos
	merchant.size = rect.size
	merchant.pivot_offset = Vector2(rect.size.x * 0.5, rect.size.y)
	merchant.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	merchant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(merchant)

func _build_relic_cards() -> void:
	var empty_sb := StyleBoxEmpty.new()

	for i in range(OFFER_COUNT):
		var rect := _native_to_screen(SLOT_NATIVE[i]).grow(3.0)
		var card := PanelContainer.new()
		card.position = rect.position
		card.size = rect.size
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", empty_sb)
		card.gui_input.connect(_on_card_gui_input.bind(i))
		card.mouse_entered.connect(_on_card_mouse_entered.bind(i))
		_content.add_child(card)
		_offer_cards.append(card)

		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(holder)

		# Big relic icon centered in the shelf slot
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = Vector2(42, 42)
		icon.position = Vector2((rect.size.x - 42.0) * 0.5, (rect.size.y - 42.0) * 0.5)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(icon)

		# Price at the bottom-right corner of the slot
		var price_lbl := Label.new()
		price_lbl.name = "Price"
		price_lbl.position = Vector2(rect.size.x - 42.0, rect.size.y - 14.0)
		price_lbl.size = Vector2(40, 13)
		price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		price_lbl.add_theme_font_size_override("font_size", 9)
		price_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.04))
		price_lbl.add_theme_constant_override("outline_size", 3)
		price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(price_lbl)

	_refresh_offer_ui()
	_refresh_selection_highlight()

func _build_reroll_hotspot() -> void:
	# The REROLL sign is already drawn in the stand PNG. This button sits on top of it.
	var rect := _native_to_screen(REROLL_NATIVE)
	reroll_button = Button.new()
	reroll_button.position = rect.position
	reroll_button.size = rect.size
	reroll_button.text = ""
	reroll_button.tooltip_text = "Reroll relics (%dG)" % REROLL_COST
	reroll_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	reroll_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reroll_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	reroll_button.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	reroll_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color(1.0, 0.9, 0.45, 0.16)
	hover_sb.border_color = Color(1.0, 0.9, 0.45, 0.85)
	hover_sb.set_border_width_all(1)
	reroll_button.add_theme_stylebox_override("hover", hover_sb)
	reroll_button.add_theme_stylebox_override("pressed", hover_sb)
	reroll_button.pressed.connect(_on_reroll_pressed)
	reroll_button.mouse_entered.connect(func():
		if reroll_button and not reroll_button.disabled:
			_set_bubble(REROLL_HINT, false)
	)
	_content.add_child(reroll_button)

func _build_right_side_ui() -> void:
	var panel_sb := _make_pixel_stylebox(6)
	var btn_sb := _make_pixel_stylebox(4)

	# Close button
	close_button = Button.new()
	close_button.text = "X"
	close_button.position = Vector2(606, 8)
	close_button.size = Vector2(28, 24)
	close_button.add_theme_font_size_override("font_size", 8)
	for state in ["normal", "hover", "pressed"]:
		close_button.add_theme_stylebox_override(state, btn_sb)
	close_button.pressed.connect(close)
	_content.add_child(close_button)

	# --- Medieval merchant chat box ---
	var bx := BUBBLE_RECT.position.x
	var by := BUBBLE_RECT.position.y
	var bw := BUBBLE_RECT.size.x
	var bh := BUBBLE_RECT.size.y

	# Speech tail pointing left toward the merchant
	var tail_gold := Polygon2D.new()
	tail_gold.polygon = PackedVector2Array([
		Vector2(bx + 2, by + 44), Vector2(bx - 14, by + 56), Vector2(bx + 2, by + 68)
	])
	tail_gold.color = Color(0.74, 0.54, 0.24)
	tail_gold.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_content.add_child(tail_gold)
	var tail_dark := Polygon2D.new()
	tail_dark.polygon = PackedVector2Array([
		Vector2(bx + 2, by + 48), Vector2(bx - 9, by + 56), Vector2(bx + 2, by + 64)
	])
	tail_dark.color = Color(0.10, 0.055, 0.085)
	tail_dark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_content.add_child(tail_dark)

	# Outer gold frame
	var outer := PanelContainer.new()
	outer.position = BUBBLE_RECT.position
	outer.size = BUBBLE_RECT.size
	outer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var outer_sb := StyleBoxFlat.new()
	outer_sb.bg_color = Color(0.74, 0.54, 0.24)
	outer_sb.border_color = Color(0.16, 0.09, 0.05)
	outer_sb.set_border_width_all(1)
	outer_sb.set_corner_radius_all(2)
	outer_sb.shadow_color = Color(0, 0, 0, 0.5)
	outer_sb.shadow_size = 4
	outer_sb.set_content_margin_all(2)
	outer.add_theme_stylebox_override("panel", outer_sb)
	_content.add_child(outer)

	# Thin dark gap
	var mid := PanelContainer.new()
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mid_sb := StyleBoxFlat.new()
	mid_sb.bg_color = Color(0.16, 0.09, 0.05)
	mid_sb.set_content_margin_all(1)
	mid.add_theme_stylebox_override("panel", mid_sb)
	outer.add_child(mid)

	# Dark parchment fill
	var inner := PanelContainer.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_sb := StyleBoxFlat.new()
	inner_sb.bg_color = Color(0.10, 0.055, 0.085, 0.97)
	inner_sb.set_content_margin_all(5)
	inner.add_theme_stylebox_override("panel", inner_sb)
	mid.add_child(inner)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(vbox)

	var header := Label.new()
	header.text = "- THE MERCHANT -"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 7)
	header.add_theme_color_override("font_color", Color(0.95, 0.76, 0.36))
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(header)

	var rule := HSeparator.new()
	var rule_sb := StyleBoxLine.new()
	rule_sb.color = Color(0.62, 0.45, 0.2, 0.9)
	rule_sb.thickness = 1
	rule.add_theme_stylebox_override("separator", rule_sb)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(rule)

	bubble_label = Label.new()
	bubble_label.text = GREETING
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bubble_label.add_theme_font_size_override("font_size", 8)
	bubble_label.add_theme_color_override("font_color", Color(0.96, 0.9, 0.74))
	bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bubble_label)

	# Gold and cost label
	gold_label = Label.new()
	gold_label.position = Vector2(RIGHT_X, by + bh + 6)
	gold_label.size = Vector2(RIGHT_W, 14)
	gold_label.add_theme_font_size_override("font_size", 8)
	gold_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_content.add_child(gold_label)

	# Buy button
	buy_button = Button.new()
	buy_button.text = "SELECT A RELIC"
	buy_button.position = Vector2(RIGHT_X, by + bh + 26)
	buy_button.size = Vector2(210, 34)
	buy_button.disabled = true
	buy_button.add_theme_font_size_override("font_size", 8)
	for state in ["normal", "hover", "pressed", "disabled"]:
		buy_button.add_theme_stylebox_override(state, btn_sb)
	buy_button.pressed.connect(_on_buy_pressed)
	_content.add_child(buy_button)

	# Short hint
	var hint := Label.new()
	hint.text = "Click a relic on the shelf to hear the merchant. Click the REROLL sign on the stand to get new relics."
	hint.position = Vector2(RIGHT_X + 218, by + bh + 26)
	hint.size = Vector2(RIGHT_W - 218, 54)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 7)
	hint.add_theme_color_override("font_color", Color(0.72, 0.68, 0.78))
	_content.add_child(hint)

func _make_pixel_stylebox(margin: int = 6) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_PANEL
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	return sb

func open() -> void:
	add_to_group("modal_open")
	visible = true
	if offers.is_empty():
		roll_offers()
	selected_offer = -1
	_refresh_offer_ui()
	_refresh_selection_highlight()
	_refresh_gold_label()
	_refresh_buttons()
	_play_slide_in()
	_set_bubble(GREETING, true)
	AudioManager.play("ui_click", 0.04, -2.0)

func close() -> void:
	remove_from_group("modal_open")
	if not visible:
		return
	selected_offer = -1
	_play_slide_out()
	AudioManager.play("ui_click", 0.04, -4.0)

func _play_slide_in() -> void:
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = Vector2(-SLIDE_DISTANCE, 0)
	_slide_tween = create_tween().set_parallel(true)
	_slide_tween.tween_property(_content, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_dim, "color:a", DIM_COLOR.a, 0.28)

func _play_slide_out() -> void:
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween().set_parallel(true)
	_slide_tween.tween_property(_content, "position:x", -SLIDE_DISTANCE, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_slide_tween.tween_property(_dim, "color:a", 0.0, 0.2)
	_slide_tween.chain().tween_callback(func():
		visible = false
		_content.position = Vector2(-SLIDE_DISTANCE, 0)
	)

func refresh_for_round() -> void:
	selected_offer = -1
	roll_offers()
	_set_bubble(GREETING, false)
	_refresh_offer_ui()
	_refresh_selection_highlight()
	_refresh_gold_label()
	_refresh_buttons()

func roll_offers() -> void:
	var pool := RELICS.filter(func(r): return not owned_relic_ids.has(str(r["id"])))
	if pool.size() < OFFER_COUNT:
		pool = RELICS.duplicate()
	offers.clear()
	while offers.size() < OFFER_COUNT and not pool.is_empty():
		var pick_idx := randi() % pool.size()
		offers.append(pool[pick_idx].duplicate())
		pool.remove_at(pick_idx)

func _refresh_gold_label() -> void:
	var gold := wave_spawner.chips if wave_spawner else 0
	gold_label.text = "GOLD: %d    RELIC: %dG    REROLL: %dG" % [gold, RELIC_PRICE, REROLL_COST]
	if reroll_button:
		reroll_button.disabled = wave_spawner == null or wave_spawner.chips < REROLL_COST

func _on_chips_changed(_new_chips: int) -> void:
	if visible:
		_refresh_gold_label()
		_refresh_buttons()

func _refresh_offer_ui() -> void:
	for i in range(_offer_cards.size()):
		var card := _offer_cards[i]
		if not is_instance_valid(card):
			continue
		if i >= offers.size():
			card.visible = false
			continue
		card.visible = true
		var relic: Dictionary = offers[i]
		var sold: bool = bool(relic.get("sold", false))
		var is_owned: bool = owned_relic_ids.has(str(relic["id"]))
		var icon := card.find_child("Icon", true, false) as TextureRect
		var price_lbl := card.find_child("Price", true, false) as Label
		if icon:
			icon.texture = load(RELIC_DIR + str(relic["file"])) as Texture2D
			icon.modulate = Color(0.4, 0.4, 0.45) if (sold or is_owned) else Color.WHITE
		if price_lbl:
			if is_owned:
				price_lbl.text = "OWNED"
				price_lbl.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65))
			elif sold:
				price_lbl.text = "SOLD"
				price_lbl.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65))
			else:
				price_lbl.text = "%dG" % RELIC_PRICE
				price_lbl.add_theme_color_override("font_color", Color(0.75, 1.0, 0.75))

func _on_card_mouse_entered(idx: int) -> void:
	if idx < 0 or idx >= offers.size():
		return
	if bool(offers[idx].get("sold", false)) or owned_relic_ids.has(str(offers[idx]["id"])):
		return
	if selected_offer != idx:
		_set_bubble("%s - click for details." % str(offers[idx]["name"]).to_upper(), false)

func _on_card_gui_input(event: InputEvent, idx: int) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if idx < 0 or idx >= offers.size():
		return
	var relic: Dictionary = offers[idx]
	if bool(relic.get("sold", false)) or owned_relic_ids.has(str(relic["id"])):
		_set_bubble(GONE_LINE, true)
		return
	selected_offer = idx
	AudioManager.play("ui_click", 0.05, -3.0)
	_set_bubble("%s: %s" % [str(relic["name"]).to_upper(), str(relic["desc"])], true)
	_refresh_selection_highlight()
	_refresh_buttons()

func _refresh_selection_highlight() -> void:
	var selected_sb := StyleBoxFlat.new()
	selected_sb.bg_color = Color(1.0, 0.85, 0.35, 0.14)
	selected_sb.border_color = Color(1.0, 0.88, 0.4, 1.0)
	selected_sb.set_border_width_all(1)
	var empty_sb := StyleBoxEmpty.new()
	for i in range(_offer_cards.size()):
		var card := _offer_cards[i]
		if not is_instance_valid(card):
			continue
		card.add_theme_stylebox_override("panel", selected_sb if i == selected_offer else empty_sb)

func _refresh_buttons() -> void:
	var gold := wave_spawner.chips if wave_spawner else 0
	var can_buy := selected_offer >= 0 and selected_offer < offers.size() and not bool(offers[selected_offer].get("sold", false))
	buy_button.disabled = not can_buy or gold < RELIC_PRICE
	if can_buy:
		buy_button.text = "BUY %s %dG" % [str(offers[selected_offer]["name"]).split(" ")[0].to_upper(), RELIC_PRICE]
	else:
		buy_button.text = "SELECT A RELIC"

func _on_buy_pressed() -> void:
	if selected_offer < 0 or selected_offer >= offers.size():
		return
	var relic: Dictionary = offers[selected_offer]
	if bool(relic.get("sold", false)) or owned_relic_ids.has(str(relic["id"])):
		return
	if wave_spawner == null or not wave_spawner.spend_chips(RELIC_PRICE):
		_set_bubble(NO_GOLD_LINE, true)
		AudioManager.play("ui_click", 0.05, -4.0)
		return
	relic["sold"] = true
	owned_relic_ids.append(str(relic["id"]))
	AudioManager.play("coin_pickup", 0.05, -1.0)
	_set_bubble(BOUGHT_LINE, true)
	selected_offer = -1
	_refresh_offer_ui()
	_refresh_selection_highlight()
	_refresh_gold_label()
	_refresh_buttons()

func _on_reroll_pressed() -> void:
	if wave_spawner == null or not wave_spawner.spend_chips(REROLL_COST):
		_set_bubble(NO_GOLD_LINE, true)
		AudioManager.play("ui_click", 0.05, -4.0)
		return
	AudioManager.play("shop_reroll", 0.04, -1.5)
	selected_offer = -1
	roll_offers()
	_set_bubble(REROLL_LINE, true)
	_refresh_offer_ui()
	_refresh_selection_highlight()
	_refresh_gold_label()
	_refresh_buttons()

func _set_bubble(text: String, speak: bool) -> void:
	bubble_label.text = text
	bubble_label.modulate = Color(1.5, 1.4, 1.0) if speak else Color.WHITE
	var tw := create_tween()
	tw.tween_property(bubble_label, "modulate", Color.WHITE, 0.25)
	if speak:
		_play_merchant_speak()

func _play_merchant_speak() -> void:
	if merchant == null:
		return
	if _speak_tween and _speak_tween.is_valid():
		_speak_tween.kill()
	merchant.scale = Vector2.ONE
	merchant.rotation_degrees = 0.0
	_speak_tween = create_tween()
	_speak_tween.tween_property(merchant, "scale", Vector2(1.1, 0.9), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_speak_tween.tween_property(merchant, "scale", Vector2(0.95, 1.06), 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_speak_tween.tween_property(merchant, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_speak_tween.parallel().tween_property(merchant, "rotation_degrees", 5.0, 0.1)
	_speak_tween.tween_property(merchant, "rotation_degrees", -4.0, 0.12)
	_speak_tween.tween_property(merchant, "rotation_degrees", 0.0, 0.12)

func _process(delta: float) -> void:
	if not visible or merchant == null:
		return
	_anim_time += delta
	# Idle breathing bob while the shop is open
	merchant.position.y = _merchant_base_pos.y + sin(_anim_time * 2.2) * 1.5
