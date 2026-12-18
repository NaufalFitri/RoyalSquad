extends Control

@export var panel_width: float = 360.0
@export var slide_duration: float = 0.25

const TEX_FRAME: Texture2D = preload("res://assets/sprites/ui/cards/CardFrame.png")
const SUIT_TEXTURES := {
	"S": preload("res://assets/sprites/ui/cards/Spade.png"),
	"H": preload("res://assets/sprites/ui/cards/Heart.png"),
	"C": preload("res://assets/sprites/ui/cards/Club.png"),
	"D": preload("res://assets/sprites/ui/cards/Diamond.png"),
}

const SUIT_COLORS := {
	"S": Color("#2a2630"),
	"C": Color("#2a2630"),
	"H": Color("#a82c38"),
	"D": Color("#a82c38"),
}

# Format: "RANK:SUIT" — ordered highest to lowest
const COMBINATIONS := [
	{
		"name": "Royal Flush",
		"chance": "+35% Stats (4 Units)",
		"reward": "→ Mythic Monarch ★7 (Locked)",
		"cards": ["10:S", "J:S", "Q:S", "K:S", "A:S"],
	},
	{
		"name": "Straight Flush",
		"chance": "+28% Stats (4 Units)",
		"reward": "→ Apex Sovereign ★6 (Locked)",
		"cards": ["5:H", "6:H", "7:H", "8:H", "9:H"],
	},
	{
		"name": "4 of a Kind",
		"chance": "+22% Stats (3 Units)",
		"reward": "→ Anchor ★5",
		"cards": ["A:S", "A:H", "A:C", "A:D"],
	},
	{
		"name": "Full House",
		"chance": "+20% Stats (4 Units)",
		"reward": "→ Hybrid Paragon ★4",
		"cards": ["K:C", "K:D", "K:S", "7:H", "7:C"],
	},
	{
		"name": "Flush",
		"chance": "+18% Stats (4 Units)",
		"reward": "→ Greater [Suit] ★4",
		"cards": ["2:D", "5:D", "7:D", "J:D", "A:D"],
	},
	{
		"name": "Straight",
		"chance": "+15% Stats (4 Units)",
		"reward": "→ Ascended [Suit] ★3",
		"cards": ["4:S", "5:H", "6:C", "7:D", "8:S"],
	},
	{
		"name": "3 of a Kind",
		"chance": "+15% Stats (2 Units)",
		"reward": "→ Anchor ★4",
		"cards": ["Q:S", "Q:H", "Q:D"],
	},
	{
		"name": "Two Pair",
		"chance": "+12% Stats (3 Units)",
		"reward": "→ Anchor ★3 (Cap)",
		"cards": ["9:S", "9:C", "4:H", "4:D"],
	},
	{
		"name": "Pair",
		"chance": "+15% Stats (1 Unit)",
		"reward": "→ Anchor ★2 (Cap)",
		"cards": ["J:H", "J:S"],
	},
]

var _drawer: Control
var _toggle_btn: Button
var _is_open: bool = false
var _tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui() -> void:
	_drawer = Control.new()
	_drawer.anchor_left = 1.0
	_drawer.anchor_right = 1.0
	_drawer.anchor_top = 0.0
	_drawer.anchor_bottom = 1.0
	_drawer.offset_left = 0.0
	_drawer.offset_right = panel_width
	_drawer.z_index = 100
	_drawer.z_as_relative = false
	add_child(_drawer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.13, 0.94)
	style.border_width_left = 2
	style.border_color = Color(0.76, 0.56, 0.25)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	panel.add_theme_stylebox_override("panel", style)
	_drawer.add_child(panel)

	_toggle_btn = Button.new()
	_toggle_btn.text = "◀\nC\nO\nM\nB\nO"
	_toggle_btn.custom_minimum_size = Vector2(33, 138)
	_toggle_btn.add_theme_font_size_override("font_size", 12)
	_toggle_btn.anchor_left = 0.0
	_toggle_btn.anchor_right = 0.0
	_toggle_btn.anchor_top = 0.5
	_toggle_btn.anchor_bottom = 0.5
	_toggle_btn.offset_left = -33
	_toggle_btn.offset_right = 0
	_toggle_btn.offset_top = -69
	_toggle_btn.offset_bottom = 69
	_toggle_btn.pressed.connect(toggle_sidebar)
	_drawer.add_child(_toggle_btn)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "COMBINATIONS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.95, 0.80, 0.42))
	title.add_theme_font_size_override("font_size", 15)
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)

	for combo in COMBINATIONS:
		list.add_child(_create_combo_row(combo))

func _create_combo_row(combo: Dictionary) -> Control:
	var row_panel := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.18, 0.15, 0.21, 0.9)
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = Color(0.45, 0.35, 0.22)
	s.corner_radius_top_left = 4
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.corner_radius_bottom_right = 4
	s.content_margin_left = 7
	s.content_margin_right = 7
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	row_panel.add_theme_stylebox_override("panel", s)

	var row_hbox := HBoxContainer.new()
	row_hbox.add_theme_constant_override("separation", 9)
	row_hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	row_panel.add_child(row_hbox)

	# --- LEFT SIDE: Layered Mini Cards ---
	var card_w := 36.0
	var card_h := 51.0
	var spacing := 21.0
	var max_cards := 5
	var hand_container := Control.new()
	hand_container.custom_minimum_size = Vector2((max_cards - 1) * spacing + card_w, card_h + 6.0)
	hand_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row_hbox.add_child(hand_container)

	var cards_arr: Array = combo["cards"]
	var mid := (cards_arr.size() - 1) * 0.5
	for i in cards_arr.size():
		var parts: PackedStringArray = String(cards_arr[i]).split(":")
		var card := _create_mini_card(parts[0], parts[1], card_w, card_h)
		var offset_from_mid := float(i) - mid
		card.pivot_offset = Vector2(card_w * 0.5, card_h)
		card.position = Vector2(i * spacing, abs(offset_from_mid) * 1.8 + 1.5)
		card.rotation_degrees = offset_from_mid * 3.0
		hand_container.add_child(card)

	# --- RIGHT SIDE: Name, Stat %, and Reward ---
	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vbox.add_theme_constant_override("separation", 2)
	row_hbox.add_child(info_vbox)

	var name_lbl := Label.new()
	name_lbl.text = combo["name"]
	name_lbl.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	name_lbl.add_theme_font_size_override("font_size", 12)
	info_vbox.add_child(name_lbl)

	var chance_lbl := Label.new()
	chance_lbl.text = combo.get("chance", "")
	chance_lbl.add_theme_color_override("font_color", Color(0.95, 0.80, 0.42))
	chance_lbl.add_theme_font_size_override("font_size", 9)
	info_vbox.add_child(chance_lbl)

	var reward_lbl := Label.new()
	reward_lbl.text = combo["reward"]
	reward_lbl.add_theme_color_override("font_color", Color(0.75, 0.92, 0.65))
	reward_lbl.add_theme_font_size_override("font_size", 9)
	reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(reward_lbl)

	return row_panel

func _create_mini_card(rank: String, suit: String, card_w: float, card_h: float) -> Control:
	var card := Control.new()
	card.size = Vector2(card_w, card_h)

	var frame := TextureRect.new()
	frame.texture = TEX_FRAME
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.add_child(frame)

	# Rank nudged inside the cream inner face of the left strip
	var rank_lbl := Label.new()
	rank_lbl.text = rank
	rank_lbl.position = Vector2(6.5, 8.0)
	rank_lbl.size = Vector2(18, 15)
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	rank_lbl.add_theme_color_override("font_color", SUIT_COLORS.get(suit, Color.BLACK))
	rank_lbl.add_theme_font_size_override("font_size", 9)
	card.add_child(rank_lbl)

	# Suit icon aligned cleanly underneath the rank
	var pip := TextureRect.new()
	pip.texture = SUIT_TEXTURES.get(suit)
	pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var pip_size := 12.0
	pip.size = Vector2(pip_size, pip_size)
	pip.position = Vector2(6.5, 21.5)
	card.add_child(pip)

	return card

func toggle_sidebar() -> void:
	_is_open = not _is_open
	if _tween and _tween.is_valid():
		_tween.kill()

	var target_left := -panel_width if _is_open else 0.0
	var target_right := 0.0 if _is_open else panel_width

	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.set_parallel(true)
	_tween.tween_property(_drawer, "offset_left", target_left, slide_duration)
	_tween.tween_property(_drawer, "offset_right", target_right, slide_duration)

	_toggle_btn.text = "▶\nC\nL\nO\nS\nE" if _is_open else "◀\nC\nO\nM\nB\nO"
