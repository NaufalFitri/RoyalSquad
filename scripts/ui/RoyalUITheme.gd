# res://scripts/ui/RoyalUITheme.gd
class_name RoyalUITheme
extends RefCounted

# Shared visual identity tokens derived from ShopPanel (shopV3.png) and the
# medieval dark-oak, aged-parchment, antique-gold, weathered-metal palette.

const TEX_FRAME_BG := preload("res://assets/sprites/ui/combination_bg.png")
const TEX_PARCHMENT_MED := preload("res://assets/sprites/ui/codex_sheet/parchment_medium.png")
const TEX_PARCHMENT_SMALL := preload("res://assets/sprites/ui/codex_sheet/parchment_small.png")
const TEX_RIBBON_GOLD := preload("res://assets/sprites/ui/codex_sheet/ribbon_gold.png")
const TEX_RIBBON_PURPLE := preload("res://assets/sprites/ui/codex_sheet/ribbon_purple.png")
const TEX_DIVIDER := preload("res://assets/sprites/ui/codex_sheet/divider.png")
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/medieval_btn_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/medieval_btn_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/medieval_btn_pressed.png")
const TEX_CLOSE_BTN := preload("res://assets/sprites/ui/medieval_close_btn.png")
const TouchScrollScript := preload("res://scripts/ui/TouchScrollController.gd")

const FONT_DISPLAY := preload("res://assets/fonts/medieval-pixel.ttf")
const FONT_BODY := preload("res://assets/fonts/smallburg-Regular.ttf")

# Core materials & text hierarchy
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.74)
const OAK_DARK := Color(0.065, 0.042, 0.036, 0.94)
const OAK_MID := Color(0.095, 0.060, 0.044, 0.95)
const OAK_MUTED := Color(0.055, 0.040, 0.035, 0.80)
const OAK_HOVER := Color(0.145, 0.092, 0.056, 0.96)
const GOLD_TEXT := Color(1.0, 0.87, 0.46)
const GOLD_BORDER := Color(0.76, 0.58, 0.25, 0.92)
const GOLD_BORDER_SUBTLE := Color(0.62, 0.46, 0.22, 0.78)
const GOLD_BORDER_BRIGHT := Color(1.0, 0.85, 0.36, 0.98)
const BRONZE_MUTED := Color(0.44, 0.33, 0.18, 0.80)
const CREAM_TEXT := Color(0.98, 0.93, 0.80)
const SUBTLE_TEXT := Color(0.78, 0.70, 0.58)
const PARCHMENT_INK := Color(0.22, 0.13, 0.07)
const PARCHMENT_INK_HEAD := Color(0.38, 0.13, 0.10)
const PARCHMENT_INK_DIM := Color(0.48, 0.36, 0.24)
const OUTLINE_DARK := Color(0.08, 0.04, 0.02)

# Purpose-driven semantic accents
const BURGUNDY_BG := Color(0.28, 0.07, 0.09, 0.96)
const BURGUNDY_BORDER := Color(0.78, 0.36, 0.30, 0.92)
const BURGUNDY_TEXT := Color(1.0, 0.48, 0.40)
const GREEN_BG := Color(0.13, 0.24, 0.15, 0.96)
const GREEN_BORDER := Color(0.54, 0.74, 0.36, 0.92)
const GREEN_TEXT := Color(0.68, 0.92, 0.58)
const GREEN_INK := Color(0.16, 0.38, 0.16)
const PURPLE_ARCANE_BG := Color(0.14, 0.08, 0.20, 0.94)
const PURPLE_ARCANE_BORDER := Color(0.64, 0.42, 0.88, 0.90)
const PURPLE_INK := Color(0.32, 0.13, 0.44)

static func make_box_sb(bg: Color, border: Color, border_w: int = 1, radius: int = 6, margin: int = -1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	if margin >= 0:
		sb.set_content_margin_all(margin)
	return sb

static func make_frame_sb() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_FRAME_BG
	sb.texture_margin_left = 54.0
	sb.texture_margin_right = 54.0
	sb.texture_margin_top = 56.0
	sb.texture_margin_bottom = 56.0
	return sb

static func make_medieval_btn_sb(tex: Texture2D, tint: Color = Color.WHITE, left_margin: float = 12.0, right_margin: float = 12.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 32.0
	sb.texture_margin_right = 32.0
	sb.texture_margin_top = 10.0
	sb.texture_margin_bottom = 10.0
	sb.modulate_color = tint
	sb.content_margin_left = left_margin
	sb.content_margin_right = right_margin
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	return sb

static func style_medieval_button(btn: Button, font_size: int = 11, tint: Color = Color.WHITE) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", FONT_DISPLAY)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", CREAM_TEXT)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.90))
	btn.add_theme_color_override("font_pressed_color", GOLD_TEXT)
	btn.add_theme_color_override("font_disabled_color", Color(0.58, 0.54, 0.52))
	btn.add_theme_color_override("font_outline_color", Color(0.14, 0.04, 0.03))
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_stylebox_override("normal", make_medieval_btn_sb(TEX_BTN_NORMAL, tint))
	btn.add_theme_stylebox_override("hover", make_medieval_btn_sb(TEX_BTN_HOVER, tint))
	btn.add_theme_stylebox_override("pressed", make_medieval_btn_sb(TEX_BTN_PRESSED, tint))
	btn.add_theme_stylebox_override("disabled", make_medieval_btn_sb(TEX_BTN_PRESSED, Color(0.55, 0.50, 0.50)))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func style_scrollbar(scroll: ScrollContainer) -> void:
	if scroll == null:
		return
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size = Vector2(10.0, 0.0)
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.45, 0.32, 0.16, 0.14)
	sb_bg.set_corner_radius_all(4)
	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = Color(0.55, 0.36, 0.14, 0.85)
	sb_grab.border_color = Color(0.82, 0.64, 0.28, 0.90)
	sb_grab.set_border_width_all(1)
	sb_grab.set_corner_radius_all(4)
	var sb_grab_hi := sb_grab.duplicate() as StyleBoxFlat
	sb_grab_hi.bg_color = Color(0.68, 0.47, 0.18, 0.95)
	bar.add_theme_stylebox_override("scroll", sb_bg)
	bar.add_theme_stylebox_override("grabber", sb_grab)
	bar.add_theme_stylebox_override("grabber_highlight", sb_grab_hi)
	bar.add_theme_stylebox_override("grabber_pressed", sb_grab_hi)
	if scroll.get_node_or_null("TouchScrollController") == null:
		var tc := TouchScrollScript.new()
		tc.name = "TouchScrollController"
		scroll.add_child(tc)
		tc.attach(scroll)

static func style_tab_button(btn: Button, active: bool, font_size: int = 10) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.clip_text = true
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", FONT_DISPLAY)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_outline_color", OUTLINE_DARK)
	btn.add_theme_constant_override("outline_size", 3)
	if active:
		btn.add_theme_color_override("font_color", GOLD_TEXT)
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.78))
		btn.add_theme_color_override("font_pressed_color", GOLD_TEXT)
		var sb := make_box_sb(Color(0.24, 0.14, 0.07, 0.98), GOLD_BORDER_BRIGHT, 2, 6, 4)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", make_box_sb(Color(0.29, 0.17, 0.08, 0.98), GOLD_BORDER_BRIGHT, 2, 6, 4))
		btn.add_theme_stylebox_override("pressed", sb)
	else:
		btn.add_theme_color_override("font_color", SUBTLE_TEXT)
		btn.add_theme_color_override("font_hover_color", CREAM_TEXT)
		btn.add_theme_color_override("font_pressed_color", GOLD_TEXT)
		btn.add_theme_stylebox_override("normal", make_box_sb(OAK_DARK, GOLD_BORDER_SUBTLE, 1, 6, 4))
		btn.add_theme_stylebox_override("hover", make_box_sb(OAK_HOVER, GOLD_BORDER, 1, 6, 4))
		btn.add_theme_stylebox_override("pressed", make_box_sb(OAK_MID, GOLD_BORDER, 1, 6, 4))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func make_card_sb(selected: bool, accent_border: Color = GOLD_BORDER_BRIGHT, radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = OAK_HOVER if selected else OAK_MID
	sb.border_color = accent_border if selected else GOLD_BORDER_SUBTLE
	sb.set_border_width_all(2 if selected else 1)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 6 if selected else 3
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb

static func add_panel_divider(parent: Control, pos: Vector2, width: float, tint: Color = Color(1.0, 0.92, 0.72, 0.85)) -> TextureRect:
	var div := TextureRect.new()
	div.texture = TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = pos
	div.size = Vector2(width, 12.0)
	div.modulate = tint
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(div)
	return div
