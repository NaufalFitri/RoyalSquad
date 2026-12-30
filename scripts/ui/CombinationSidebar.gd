extends Control

@export var panel_width: float = 360.0
@export var slide_duration: float = 0.25

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const FONT_PIXEL: Font = UITheme.FONT_DISPLAY
const FONT_BODY: Font = UITheme.FONT_BODY
const TEX_COMBO_BUTTON: Texture2D = preload("res://assets/sprites/HUD/combo_button_hd.png")
const TEX_COMBO_BG: Texture2D = UITheme.TEX_FRAME_BG
const TEX_FRAME: Texture2D = preload("res://assets/sprites/ui/cards/CardFrame.png")
const BookmarkFlagBgScript := preload("res://scripts/ui/BookmarkFlagBg.gd")
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.68)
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

const COLOR_TITLE := UITheme.GOLD_TEXT
const COLOR_NAME := UITheme.CREAM_TEXT
const COLOR_MYTH_NAME := Color(1.0, 0.46, 0.76)
const COLOR_IMPOSSIBLE_NAME := Color(0.45, 0.96, 1.0)
const COLOR_PROB := Color(0.56, 0.92, 1.0)
const COLOR_CHANCE := Color(0.98, 0.80, 0.40)
const COLOR_REWARD := UITheme.GREEN_TEXT
const COLOR_BORDER := UITheme.GOLD_BORDER

# Format: "RANK:SUIT" — ordered highest to lowest
const IMPOSSIBLE_COMBINATIONS := [
	{
		"name": "Octet Imperial (8)",
		"prob": "~0.0004% (Needs +3 Hand)",
		"stats": "+76% Stats (7 Units)",
		"reward": "→ Impossible Divine ★13",
		"cards": ["2:S", "3:S", "4:S", "5:S", "6:S", "J:S", "K:S", "A:S"],
		"myth": true,
		"impossible": true,
	},
	{
		"name": "7 of a Kind (7)",
		"prob": "~0.0008% (Needs +3 Hand)",
		"stats": "+70% Stats (6 Units)",
		"reward": "→ Impossible Divine ★12",
		"cards": ["A:S", "A:H", "A:C", "A:D", "A:S", "JK:S", "JK:D"],
		"myth": true,
		"impossible": true,
	},
	{
		"name": "Full Mansion (4+3)",
		"prob": "~0.003% (Needs +3 Hand)",
		"stats": "+66% Stats (6 Units)",
		"reward": "→ Impossible Divine ★12",
		"cards": ["A:S", "A:H", "A:C", "A:D", "K:S", "K:H", "K:C"],
		"myth": true,
		"impossible": true,
	},
	{
		"name": "6 of a Kind (6)",
		"prob": "~0.006% (Needs +3 Hand)",
		"stats": "+62% Stats (5 Units)",
		"reward": "→ Impossible Celestial ★11",
		"cards": ["K:S", "K:H", "K:C", "K:D", "JK:S", "JK:H"],
		"myth": true,
		"impossible": true,
	},
	{
		"name": "Twin Trips (3+3)",
		"prob": "~0.012% (Needs +3 Hand)",
		"stats": "+58% Stats (5 Units)",
		"reward": "→ Impossible Celestial ★11",
		"cards": ["Q:S", "Q:H", "Q:C", "9:S", "9:H", "9:D"],
		"myth": true,
		"impossible": true,
	},
]

const MYTH_COMBINATIONS := [
	{
		"name": "5 of a Kind Flush",
		"prob": "~0.01% (Merges + Jokers)",
		"stats": "+55% Stats (4 Units)",
		"reward": "→ Myth Apex ★10",
		"cards": ["A:S", "A:S", "A:S", "A:S", "JK:S"],
		"myth": true,
	},
	{
		"name": "Flush House",
		"prob": "~0.02% (Merges + Jokers)",
		"stats": "+48% Stats (4 Units)",
		"reward": "→ Myth Flush House ★9",
		"cards": ["K:H", "K:H", "K:H", "7:H", "7:H"],
		"myth": true,
	},
	{
		"name": "4 of a Kind Flush",
		"prob": "~0.04% (Merges + Jokers)",
		"stats": "+45% Stats (3 Units)",
		"reward": "→ Myth Four Flush ★9",
		"cards": ["Q:D", "Q:D", "Q:D", "JK:D"],
		"myth": true,
	},
	{
		"name": "5 of a Kind",
		"prob": "0.0025% (Base + Joker)",
		"stats": "+40% Stats (4 Units)",
		"reward": "→ Myth Five ★8",
		"cards": ["A:S", "A:H", "A:C", "A:D", "JK:S"],
		"myth": true,
	},
]

const COMBINATIONS := [
	{
		"name": "Royal Flush",
		"prob": "0.0020%",
		"stats": "+35% Stats (4 Units)",
		"reward": "→ Mythic Monarch ★7",
		"cards": ["10:S", "J:S", "Q:S", "K:S", "A:S"],
	},
	{
		"name": "Straight Flush",
		"prob": "0.015%",
		"stats": "+28% Stats (4 Units)",
		"reward": "→ Apex Sovereign ★6",
		"cards": ["5:H", "6:H", "7:H", "8:H", "9:H"],
	},
	{
		"name": "4 of a Kind",
		"prob": "0.30%",
		"stats": "+22% Stats (3 Units)",
		"reward": "→ Champion [Suit] ★5",
		"cards": ["A:S", "A:H", "A:C", "A:D"],
	},
	{
		"name": "Full House",
		"prob": "0.29%",
		"stats": "+20% Stats (4 Units)",
		"reward": "→ Hybrid Paragon ★4",
		"cards": ["K:C", "K:D", "K:S", "7:H", "7:C"],
	},
	{
		"name": "Flush",
		"prob": "0.33%",
		"stats": "+18% Stats (4 Units)",
		"reward": "→ Greater [Suit] ★4",
		"cards": ["2:D", "5:D", "7:D", "J:D", "A:D"],
	},
	{
		"name": "Straight",
		"prob": "1.01%",
		"stats": "+15% Stats (4 Units)",
		"reward": "→ Ascended [Suit] ★3",
		"cards": ["4:S", "5:H", "6:C", "7:D", "8:S"],
	},
	{
		"name": "3 of a Kind",
		"prob": "6.91%",
		"stats": "+15% Stats (2 Units)",
		"reward": "→ Anchor ★4",
		"cards": ["Q:S", "Q:H", "Q:D"],
	},
	{
		"name": "Two Pair",
		"prob": "3.90%",
		"stats": "+12% Stats (3 Units)",
		"reward": "→ Anchor ★3",
		"cards": ["9:S", "9:C", "4:H", "4:D"],
	},
	{
		"name": "Pair",
		"prob": "45.4%",
		"stats": "+15% Stats (1 Unit)",
		"reward": "→ Anchor ★2",
		"cards": ["J:H", "J:S"],
	},
]

var _dim: ColorRect
var _dim_tween: Tween
var _drawer: Control
var _toggle_btn: Button
var _toggle_lbl: Label
var _is_open: bool = false
var _tween: Tween

signal sidebar_opened

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _make_panel_sb(bg: Color, border: Color, radius: int, border_w: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb

func _build_ui() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.visible = false
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.z_index = 107
	_dim.z_as_relative = false
	_dim.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _is_open:
			toggle_sidebar()
	)
	add_child(_dim)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var d_w := 436.0 if is_mob else panel_width
	panel_width = d_w
	_drawer = Control.new()
	_drawer.anchor_left = 1.0
	_drawer.anchor_right = 1.0
	_drawer.anchor_top = 0.0
	_drawer.anchor_bottom = 1.0
	_drawer.offset_left = 0.0
	_drawer.offset_right = panel_width
	# Above HUD plaques & corner bookmarks (100), below _dim (107) and active drawers/modals.
	_drawer.z_index = 102
	_drawer.z_as_relative = false
	add_child(_drawer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxTexture.new()
	style.texture = TEX_COMBO_BG
	style.texture_margin_left = 54.0
	style.texture_margin_right = 54.0
	style.texture_margin_top = 56.0
	style.texture_margin_bottom = 56.0
	style.content_margin_left = 26.0
	style.content_margin_right = 26.0
	style.content_margin_top = 26.0
	style.content_margin_bottom = 26.0
	panel.add_theme_stylebox_override("panel", style)
	_drawer.add_child(panel)

	var btn_w := 96.0 if is_mob else 78.0
	var btn_h := 84.0 if is_mob else 70.0
	var notch_d := 10.0 if is_mob else 8.0
	var top_y := 177.0 if is_mob else 173.0

	_toggle_btn = Button.new()
	_toggle_btn.text = ""
	_toggle_btn.tooltip_text = "Combinations"
	_toggle_btn.focus_mode = Control.FOCUS_NONE
	_toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_toggle_btn.custom_minimum_size = Vector2(btn_w, btn_h)
	_toggle_btn.anchor_left = 0.0
	_toggle_btn.anchor_right = 0.0
	_toggle_btn.anchor_top = 0.0
	_toggle_btn.anchor_bottom = 0.0
	_toggle_btn.offset_left = -btn_w
	_toggle_btn.offset_right = 0.0
	_toggle_btn.offset_top = top_y
	_toggle_btn.offset_bottom = top_y + btn_h
	_toggle_btn.pivot_offset = Vector2(btn_w, btn_h * 0.5)
	_toggle_btn.clip_contents = false
	_toggle_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_toggle_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_toggle_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_toggle_btn.pressed.connect(toggle_sidebar)
	_toggle_btn.mouse_entered.connect(func():
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_toggle_btn, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	_toggle_btn.mouse_exited.connect(func():
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(_toggle_btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	_drawer.add_child(_toggle_btn)

	var flag := BookmarkFlagBgScript.new()
	flag.attach_side = "right"
	flag.notch_depth = notch_d
	flag.ribbon_color = Color(0.11, 0.28, 0.25, 0.96)
	flag.inner_color = Color(0.20, 0.42, 0.37, 0.92)
	flag.border_color = Color(0.94, 0.76, 0.34, 0.98)
	_toggle_btn.add_child(flag)

	var center_x := ((notch_d + 4.0) + (btn_w - 4.0)) * 0.5
	var icon_sz := 42.0 if is_mob else 36.0
	var icon_x := roundf(center_x - icon_sz * 0.5)
	var icon_y := 12.0 if is_mob else 10.0
	var toggle_icon := TextureRect.new()
	toggle_icon.texture = TEX_COMBO_BUTTON
	toggle_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	toggle_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	toggle_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	toggle_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toggle_icon.position = Vector2(icon_x, icon_y)
	toggle_icon.size = Vector2(icon_sz, icon_sz)
	_toggle_btn.add_child(toggle_icon)

	var lbl_w := btn_w - notch_d - 6.0
	var combo_lbl := Label.new()
	combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	combo_lbl.add_theme_font_override("font", FONT_PIXEL)
	combo_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 8)
	combo_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	combo_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	combo_lbl.add_theme_constant_override("outline_size", 3)
	combo_lbl.text = "COMBO"
	combo_lbl.clip_text = true
	combo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle_btn.add_child(combo_lbl)
	combo_lbl.size = Vector2(lbl_w, 14.0)
	combo_lbl.position = Vector2(roundf(center_x - lbl_w * 0.5), icon_y + icon_sz + 1.0)

	_toggle_lbl = Label.new()
	_toggle_lbl.text = "◀"
	_toggle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toggle_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toggle_lbl.add_theme_font_override("font", FONT_PIXEL)
	_toggle_lbl.add_theme_font_size_override("font_size", 8)
	_toggle_lbl.add_theme_color_override("font_color", COLOR_TITLE)
	_toggle_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_toggle_lbl.add_theme_constant_override("outline_size", 2)
	_toggle_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle_lbl.position = Vector2(-11.0, (btn_h - 18.0) * 0.5)
	_toggle_lbl.size = Vector2(12.0, 18.0)
	_toggle_btn.add_child(_toggle_lbl)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "COMBINATIONS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_PIXEL)
	title.add_theme_font_size_override("font_size", 24 if is_mob else 22)
	title.add_theme_color_override("font_color", COLOR_TITLE)
	title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	title.add_theme_constant_override("outline_size", 4)
	vbox.add_child(title)

	var divider := TextureRect.new()
	divider.texture = UITheme.TEX_DIVIDER
	divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	divider.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	divider.custom_minimum_size = Vector2(0, 10)
	divider.modulate = Color(1.0, 0.92, 0.72, 0.88)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(divider)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)
	UITheme.style_scrollbar(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)

	list.add_child(_create_section_header("IMPOSSIBLE COMBINATIONS", COLOR_IMPOSSIBLE_NAME, "6-8 card hands (Needs +3 Hand Satchel relic)", true, true))
	for imp_combo in IMPOSSIBLE_COMBINATIONS:
		list.add_child(_create_combo_row(imp_combo))

	list.add_child(_create_section_header("MYTH COMBINATIONS", Color(1.0, 0.44, 0.76), "Secret high-tier Joker & merged hands", true))
	for m_combo in MYTH_COMBINATIONS:
		list.add_child(_create_combo_row(m_combo))

	list.add_child(_create_section_header("STANDARD COMBINATIONS", COLOR_TITLE, "5-card draw odds (54-card deck)", false))
	for combo in COMBINATIONS:
		list.add_child(_create_combo_row(combo))


func _create_section_header(title_text: String, accent_col: Color, sub_text: String, is_myth: bool, is_impossible: bool = false) -> Control:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var hdr := PanelContainer.new()
	var bg := Color(0.06, 0.16, 0.24, 0.96) if is_impossible else (Color(0.24, 0.08, 0.16, 0.94) if is_myth else Color(0.14, 0.11, 0.08, 0.90))
	var br := Color(0.45, 0.96, 1.0, 0.94) if is_impossible else (Color(1.0, 0.42, 0.72, 0.88) if is_myth else UITheme.GOLD_BORDER_SUBTLE)
	var sb := _make_panel_sb(bg, br, 5, 1, 6)
	hdr.add_theme_stylebox_override("panel", sb)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 1)
	hdr.add_child(vb)

	var lbl := Label.new()
	lbl.text = ("✧ %s ✧" % title_text) if is_impossible else (("✦ %s ✦" % title_text) if is_myth else title_text)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 14 if is_mob else 12)
	lbl.add_theme_color_override("font_color", accent_col)
	lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	lbl.add_theme_constant_override("outline_size", 3)
	vb.add_child(lbl)

	if sub_text != "":
		var sub := Label.new()
		sub.text = sub_text
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_font_override("font", FONT_BODY)
		sub.add_theme_font_size_override("font_size", 10 if is_mob else 8)
		sub.add_theme_color_override("font_color", Color(0.92, 0.86, 0.80, 0.85))
		vb.add_child(sub)

	return hdr


func _create_combo_row(combo: Dictionary) -> Control:
	var is_myth := bool(combo.get("myth", false))
	var is_impossible := bool(combo.get("impossible", false))
	var row_panel := PanelContainer.new()
	var base_bg := Color(0.08, 0.14, 0.21, 0.95) if is_impossible else (Color(0.20, 0.09, 0.15, 0.94) if is_myth else UITheme.OAK_MID)
	var base_br := Color(0.38, 0.90, 1.0, 0.82) if is_impossible else (Color(0.94, 0.42, 0.72, 0.72) if is_myth else UITheme.GOLD_BORDER_SUBTLE)
	var hov_bg := Color(0.12, 0.21, 0.30, 0.98) if is_impossible else (Color(0.28, 0.12, 0.21, 0.98) if is_myth else UITheme.OAK_HOVER)
	var hov_br := Color(0.65, 1.0, 1.0, 0.98) if is_impossible else (Color(1.0, 0.62, 0.86, 0.98) if is_myth else UITheme.GOLD_BORDER_BRIGHT)
	var s := _make_panel_sb(base_bg, base_br, 5, 1, 6)
	s.content_margin_left = 7
	s.content_margin_right = 7
	row_panel.add_theme_stylebox_override("panel", s)
	row_panel.pivot_offset = Vector2(0, 0)
	row_panel.mouse_entered.connect(func():
		var sh := _make_panel_sb(hov_bg, hov_br, 5, 1, 6)
		sh.content_margin_left = 7
		sh.content_margin_right = 7
		row_panel.add_theme_stylebox_override("panel", sh)
	)
	row_panel.mouse_exited.connect(func():
		row_panel.add_theme_stylebox_override("panel", s)
	)

	var row_hbox := HBoxContainer.new()
	row_hbox.add_theme_constant_override("separation", 9)
	row_hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	row_panel.add_child(row_hbox)

	# --- LEFT SIDE: Layered Mini Cards ---
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var card_w := 42.0 if is_mob else 36.0
	var card_h := 59.0 if is_mob else 51.0
	var spacing := 23.0 if is_mob else 21.0
	var max_cards := 5
	var cards_arr: Array = combo["cards"]
	var hand_w := (max_cards - 1) * spacing + card_w
	var row_spacing := spacing if cards_arr.size() <= max_cards else ((hand_w - card_w) / float(maxi(1, cards_arr.size() - 1)))
	var hand_container := Control.new()
	hand_container.custom_minimum_size = Vector2(hand_w, card_h + 6.0)
	hand_container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row_hbox.add_child(hand_container)

	var mid := (cards_arr.size() - 1) * 0.5
	for i in cards_arr.size():
		var parts: PackedStringArray = String(cards_arr[i]).split(":")
		var card := _create_mini_card(parts[0], parts[1], card_w, card_h)
		var offset_from_mid := float(i) - mid
		card.pivot_offset = Vector2(card_w * 0.5, card_h)
		card.position = Vector2(i * row_spacing, abs(offset_from_mid) * (1.2 if cards_arr.size() > 5 else 1.8) + 1.5)
		card.rotation_degrees = offset_from_mid * (1.8 if cards_arr.size() > 5 else 3.0)
		hand_container.add_child(card)

	# --- RIGHT SIDE: Name, Probability, Stats, and Reward ---
	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vbox.add_theme_constant_override("separation", 2)
	row_hbox.add_child(info_vbox)

	var name_lbl := Label.new()
	name_lbl.text = str(combo["name"]).to_upper()
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.clip_text = true
	name_lbl.add_theme_font_override("font", FONT_PIXEL)
	name_lbl.add_theme_color_override("font_color", COLOR_IMPOSSIBLE_NAME if is_impossible else (COLOR_MYTH_NAME if is_myth else COLOR_NAME))
	name_lbl.add_theme_font_size_override("font_size", 15 if is_mob else 13)
	info_vbox.add_child(name_lbl)

	var prob_txt := str(combo.get("prob", ""))
	if prob_txt != "":
		var prob_lbl := Label.new()
		prob_lbl.text = "Odds: %s" % prob_txt
		prob_lbl.add_theme_font_override("font", FONT_BODY)
		prob_lbl.add_theme_color_override("font_color", COLOR_PROB)
		prob_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 8)
		prob_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vbox.add_child(prob_lbl)

	var chance_lbl := Label.new()
	chance_lbl.text = str(combo.get("stats", combo.get("chance", "")))
	chance_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chance_lbl.add_theme_font_override("font", FONT_BODY)
	chance_lbl.add_theme_color_override("font_color", COLOR_CHANCE)
	chance_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	info_vbox.add_child(chance_lbl)

	var reward_lbl := Label.new()
	reward_lbl.text = combo["reward"]
	reward_lbl.add_theme_font_override("font", FONT_BODY)
	reward_lbl.add_theme_color_override("font_color", COLOR_REWARD)
	reward_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(reward_lbl)

	return row_panel

func _create_mini_card(rank: String, suit: String, card_w: float, card_h: float) -> Control:
	var card := Control.new()
	card.size = Vector2(card_w, card_h)
	var is_jk := (rank == "JK")

	var frame := TextureRect.new()
	frame.texture = TEX_FRAME
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	if is_jk:
		frame.modulate = Color(1.05, 0.88, 1.25)
	card.add_child(frame)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	# Rank nudged inside the cream inner face of the left strip
	var rank_lbl := Label.new()
	rank_lbl.text = rank
	rank_lbl.position = Vector2(5.5 if is_jk else 6.5, 8.0)
	rank_lbl.size = Vector2(20 if is_jk else 18, 15)
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	rank_lbl.add_theme_font_override("font", FONT_PIXEL)
	rank_lbl.add_theme_color_override("font_color", Color(0.56, 0.14, 0.78) if is_jk else SUIT_COLORS.get(suit, Color.BLACK))
	rank_lbl.add_theme_font_size_override("font_size", 10 if (is_jk and not is_mob) else (12 if is_mob else 10))
	card.add_child(rank_lbl)

	# Suit icon aligned cleanly underneath the rank
	var pip := TextureRect.new()
	pip.texture = SUIT_TEXTURES.get(suit)
	pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var pip_size := 14.0 if is_mob else 12.0
	pip.size = Vector2(pip_size, pip_size)
	pip.position = Vector2(6.5, 23.0 if is_mob else 21.5)
	if is_jk:
		pip.modulate = Color(0.95, 0.75, 1.25)
	card.add_child(pip)

	return card

func toggle_sidebar() -> void:
	_is_open = not _is_open
	AudioManager.play("book_page" if _is_open else "ui_click", 0.05, -5.0)
	if _tween and _tween.is_valid():
		_tween.kill()

	# The Royal Codex takes the same right edge, so close it when the combos open.
	if _is_open:
		_drawer.z_index = 108
		add_to_group("modal_open")
		move_to_front()
		sidebar_opened.emit()
		var parent := get_parent()
		if parent != null:
			var codex = parent.get("codex_panel")
			if codex != null and is_instance_valid(codex) and codex.visible:
				codex.close()
	else:
		_drawer.z_index = 102
		remove_from_group("modal_open")

	var target_left := -panel_width if _is_open else 0.0
	var target_right := 0.0 if _is_open else panel_width

	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.set_ignore_time_scale(true)
	_tween.set_parallel(true)
	_tween.tween_property(_drawer, "offset_left", target_left, slide_duration)
	_tween.tween_property(_drawer, "offset_right", target_right, slide_duration)

	if _dim != null:
		if _dim_tween and _dim_tween.is_valid():
			_dim_tween.kill()
		if _is_open:
			_dim.visible = true
			_dim.mouse_filter = Control.MOUSE_FILTER_STOP
			_dim_tween = create_tween()
			_dim_tween.set_ignore_time_scale(true)
			_dim_tween.tween_property(_dim, "color", DIM_COLOR, 0.20)
		else:
			_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_dim_tween = create_tween()
			_dim_tween.set_ignore_time_scale(true)
			_dim_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.18)
			_dim_tween.tween_callback(func():
				if not _is_open and is_instance_valid(_dim):
					_dim.visible = false
			)

	_toggle_lbl.text = "▶" if _is_open else "◀"
	_toggle_btn.tooltip_text = "Close Combinations" if _is_open else "Combinations"
