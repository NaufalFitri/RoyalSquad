# res://scripts/ui/ShopPanel.gd
extends Control

signal shop_opened
signal shop_closed

const TEX_SHOP := preload("res://assets/sprites/shop/shopV2.png")
const TEX_MERCHANT := preload("res://assets/sprites/shop/merchantV2.png")
const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"

const RELIC_PRICE := 5
const REROLL_COST := 2
const OFFER_COUNT := 3

const SHOP_SCALE := 960.0 / 1344.0
const VIEW_SCALE := 0.8
const VIEW_OFFSET := Vector2((960.0 - 960.0 * VIEW_SCALE) * 0.5, (540.0 - 540.0 * VIEW_SCALE) * 0.5)
const SLIDE_DISTANCE := 860.0

const SLOT_NATIVE := [
	Rect2(415, 314, 180, 164),
	Rect2(713, 314, 171, 164),
	Rect2(1000, 314, 175, 164),
]
const REROLL_NATIVE := Rect2(1030, 552, 236, 104)
const MERCHANT_NATIVE := Rect2(114.6, 125.5, 180.1, 180.1)
const WINDOW_CLIP_NATIVE := Rect2(124.0, 132.0, 173.0, 161.0)
const GOLD_NATIVE := Rect2(482, 116, 170, 44)

const BUBBLE_RECT := Rect2(300, 60, 250, 120)
const BUY_RECT := Rect2(476, 428, 188, 28)
const HINT_RECT := Rect2(390, 456, 356, 38)
const CLOSE_RECT := Rect2(910, 70, 34, 32)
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
var _voice_seq: int = 0

func setup(spawner: WaveSpawner) -> void:
	wave_spawner = spawner
	if wave_spawner and not wave_spawner.chips_changed.is_connected(_on_chips_changed):
		wave_spawner.chips_changed.connect(_on_chips_changed)

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 100
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	merchant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(merchant)

func _build_relic_cards() -> void:
	var empty_sb := StyleBoxEmpty.new()

	for i in range(OFFER_COUNT):
		var rect := _native_to_screen(SLOT_NATIVE[i])
		var card := PanelContainer.new()
		card.position = rect.position
		card.size = rect.size
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", empty_sb)
		card.gui_input.connect(_on_card_gui_input.bind(i))
		card.mouse_entered.connect(_on_card_mouse_entered.bind(i))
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
		icon.size = Vector2(56, 56)
		icon.position = Vector2((rect.size.x - 56.0) * 0.5, (rect.size.y - 56.0) * 0.5 - 12.0)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(icon)


func _build_reroll_hotspot() -> void:
	var rrect := _native_to_screen(REROLL_NATIVE)
	var hotspot := PanelContainer.new()
	hotspot.position = rrect.position
	hotspot.size = rrect.size
	hotspot.mouse_filter = Control.MOUSE_FILTER_STOP
	hotspot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hotspot.mouse_entered.connect(func(): AudioManager.play("ui_click", 0.04, -5.0))
	hotspot.gui_input.connect(func(event): if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: _on_reroll_pressed())
	_content.add_child(hotspot)

	var rrect_label := Label.new()
	rrect_label.text = "RE-ROLL"
	rrect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rrect_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rrect_label.size = Vector2(hotspot.size.x, hotspot.size.y)
	rrect_label.add_theme_font_size_override("font_size", 8)
	rrect_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	rrect_label.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.1))
	rrect_label.add_theme_constant_override("outline_size", 2)
	rrect_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotspot.add_child(rrect_label)

func _build_gold_label() -> void:
	var gold_rect := _native_to_screen(GOLD_NATIVE)
	gold_label = Label.new()
	gold_label.text = "GOLD: %d" % wave_spawner.chips
	gold_label.position = gold_rect.position
	gold_label.size = gold_rect.size
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gold_label.add_theme_font_size_override("font_size", 10)
	gold_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	gold_label.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.05))
	gold_label.add_theme_constant_override("outline_size", 2)
	gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(gold_label)

func _build_dialogue_bubble() -> void:
	var bubble_bg := ColorRect.new()
	bubble_bg.position = BUBBLE_RECT.position
	bubble_bg.size = BUBBLE_RECT.size
	bubble_bg.color = Color(0.0, 0.0, 0.0, 0.55)
	bubble_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bubble_bg)

	bubble_label = Label.new()
	bubble_label.text = GREETING
	bubble_label.position = BUBBLE_RECT.position + Vector2(4.0, 4.0)
	bubble_label.size = BUBBLE_RECT.size - Vector2(8.0, 8.0)
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.add_theme_font_size_override("font_size", 9)
	bubble_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	bubble_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0))
	bubble_label.add_theme_constant_override("outline_size", 2)
	bubble_label.z_index = 6
	bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bubble_label)

func _build_buy_button() -> void:
	var buy_rect := _native_to_screen(BUY_RECT)
	buy_button = Button.new()
	buy_button.position = Vector2((_content.size.x - buy_rect.size.x) * 0.5, buy_rect.position.y)
	buy_button.size = buy_rect.size
	buy_button.custom_minimum_size = buy_rect.size
	buy_button.text = "BUY"
	buy_button.text = "SELECT A RELIC"
	buy_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	buy_button.add_theme_font_size_override("font_size", 9)
	buy_button.add_theme_color_override("font_color", Color(0.95, 0.95, 0.6))
	buy_button.add_theme_color_override("font_outline_color", Color(0.2, 0.15, 0.1))
	buy_button.add_theme_constant_override("outline_size", 2)
	buy_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	buy_button.mouse_filter = Control.MOUSE_FILTER_STOP
	buy_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	buy_button.pressed.connect(_buy, false)
	_content.add_child(buy_button)

	var buy_cost_icon := TextureRect.new()
	buy_cost_icon.texture = TEX_COIN
	buy_cost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	buy_cost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	buy_cost_icon.size = Vector2(18, 18)
	buy_cost_icon.position = Vector2(buy_rect.size.x - buy_cost_icon.size.x - 6.0, (buy_rect.size.y - buy_cost_icon.size.y) * 0.5 - 2.0)
	buy_cost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_cost_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	buy_button.add_child(buy_cost_icon)

	var buy_cost_label := Label.new()
	buy_cost_label.text = "%d" % RELIC_PRICE
	buy_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy_cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	buy_cost_label.size = Vector2(22.0, buy_rect.size.y)
	buy_cost_label.position = Vector2(buy_rect.size.x - 32.0, 0.0)
	buy_cost_label.add_theme_font_size_override("font_size", 7)
	buy_cost_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.6))
	buy_cost_label.add_theme_color_override("font_outline_color", Color(0.2, 0.15, 0.1))
	buy_cost_label.add_theme_constant_override("outline_size", 2)
	buy_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buy_button.add_child(buy_cost_label)

func _build_close_button() -> void:
	var close_rect := _native_to_screen(CLOSE_RECT)
	close_button = Button.new()
	close_button.position = Vector2(_content.size.x - close_rect.size.x - 8.0, 8.0)
	close_button.size = close_rect.size
	close_button.custom_minimum_size = close_rect.size
	close_button.text = "X"
	close_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_button.add_theme_font_size_override("font_size", 11)
	close_button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.7))
	close_button.add_theme_color_override("font_outline_color", Color(0.4, 0.2, 0.1))
	close_button.add_theme_constant_override("outline_size", 2)
	close_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	close_button.mouse_filter = Control.MOUSE_FILTER_STOP
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.pressed.connect(_close)
	close_button.focus_mode = Control.FOCUS_NONE
	_content.add_child(close_button)

func _build_hint() -> void:
	var hint := Label.new()
	hint.text = REROLL_HINT
	hint.position = HINT_RECT.position
	hint.size = HINT_RECT.size
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hint.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color(0.7, 0.7, 0.85))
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
	if selected_offer == -1:
		bubble_label.text = GREETING
		_voice_seq += 1
		_play_merchant_voice(_voice_seq, 3)
	else:
		bubble_label.text = offers[selected_offer].get("desc", "")
		_voice_seq += 1
		_play_merchant_voice(_voice_seq, 4)

func refresh_for_round() -> void:
	_refresh_offers()

func _update_cards() -> void:
	for i in range(OFFER_COUNT):
		var card := _offer_cards[i]
		if card == null:
			continue
		var offer := offers[i]
		var icon: TextureRect = card.get_node("Holder/Icon")
		if icon != null:
			if offer.has("file") and offer["file"] != "":
				var path := RELIC_DIR + str(offer["file"])
				var tex := load(path) as Texture2D
				icon.texture = tex
			else:
				icon.texture = null
			var sold := bool(offer.get("sold", false))
			var owned := owned_relic_ids.has(str(offer.get("id", "")))
			if sold or owned:
				icon.modulate = Color(0.4, 0.4, 0.45)
			else:
				icon.modulate = Color.WHITE

func _on_card_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			selected_offer = slot_index
			var offer := offers[slot_index]
			bubble_label.text = offer.get("desc", "")
			AudioManager.play("ui_click", 0.04, -5.0)
			_update_buttons()

func _buy() -> void:
	if selected_offer < 0 or selected_offer >= offers.size():
		return
	var offer := offers[selected_offer]
	if bool(offer.get("sold", false)):
		bubble_label.text = GONE_LINE
		return
	if owned_relic_ids.has(str(offer.get("id", ""))):
		bubble_label.text = GONE_LINE
		return
	if wave_spawner == null or not wave_spawner.spend_chips(RELIC_PRICE):
		bubble_label.text = NO_GOLD_LINE
		_voice_seq += 1
		_play_merchant_voice(_voice_seq, 2)
		return
	offers[selected_offer]["sold"] = true
	owned_relic_ids.append(str(offer.get("id", "")))
	_update_cards()
	_update_buttons()
	bubble_label.text = BOUGHT_LINE
	_voice_seq += 1
	_play_merchant_voice(_voice_seq, 2)

func _update_buttons() -> void:
	var can_buy := false
	if selected_offer >= 0 and selected_offer < offers.size():
		var offer := offers[selected_offer]
		var sold := bool(offer.get("sold", false))
		var owned := owned_relic_ids.has(str(offer.get("id", "")))
		can_buy = not sold and not owned
	if can_buy:
		buy_button.disabled = wave_spawner == null or wave_spawner.chips < RELIC_PRICE
		buy_button.text = "BUY %s %dG" % [str(offers[selected_offer]["name"]).split(" ")[0].to_upper(), RELIC_PRICE]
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

func _on_card_mouse_entered(slot_index: int) -> void:
	selected_offer = slot_index
	var offer := offers[slot_index]
	bubble_label.text = offer.get("desc", "")
	AudioManager.play("ui_click", 0.03, -5.0)

func _on_reroll_pressed() -> void:
	if wave_spawner == null or not wave_spawner.spend_chips(REROLL_COST):
		bubble_label.text = NO_GOLD_LINE
		_voice_seq += 1
		_play_merchant_voice(_voice_seq, 2)
		return
	_refresh_offers()
	bubble_label.text = REROLL_LINE
	_voice_seq += 1
	_play_merchant_voice(_voice_seq, 2)

func _on_merge_executed(hand_name: String) -> void:
	bubble_label.text = "FUSION EXECUTED: " + hand_name + "!"
	AudioManager.play("ui_click", 0.03, -10.0)

func _close() -> void:
	close()

func open() -> void:
	visible = true
	_content.position = VIEW_OFFSET - Vector2(SLIDE_DISTANCE, 0.0)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.tween_property(_content, "position", VIEW_OFFSET, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	shop_opened.emit()

func close() -> void:
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.tween_property(_content, "position", VIEW_OFFSET - Vector2(SLIDE_DISTANCE, 0.0), 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_slide_tween.tween_callback(func():
		visible = false
		shop_closed.emit()
	)

func _on_chips_changed(new_chips: int) -> void:
	if gold_label != null:
		gold_label.text = "GOLD: %d" % new_chips
	_update_buttons()

func _set_bubble(text: String, speak: bool) -> void:
	var tw := create_tween()
	tw.tween_property(bubble_label, "modulate", Color.WHITE, 0.25)
	if speak:
		_voice_seq += 1
		_play_merchant_voice(_voice_seq, clampi(2 + text.length() / 30, 2, 5))
	else:
		_voice_seq += 1

func _play_merchant_voice(seq: int, blips: int) -> void:
	for i in range(blips):
		if seq != _voice_seq or not is_inside_tree():
			return
		AudioManager.play("merchant_voice", 0.14, -8.0)
		await get_tree().create_timer(0.12).timeout