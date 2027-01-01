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
const TEX_BTN_NORMAL := preload("res://assets/sprites/ui/buttons/btn_primary_normal.png")
const TEX_BTN_HOVER := preload("res://assets/sprites/ui/buttons/btn_primary_hover.png")
const TEX_BTN_PRESSED := preload("res://assets/sprites/ui/buttons/btn_primary_pressed.png")
const TEX_BTN_DISABLED := preload("res://assets/sprites/ui/buttons/btn_primary_disabled.png")

const TEX_BTN_SEC_NORMAL := preload("res://assets/sprites/ui/buttons/btn_secondary_normal.png")
const TEX_BTN_SEC_HOVER := preload("res://assets/sprites/ui/buttons/btn_secondary_hover.png")
const TEX_BTN_SEC_PRESSED := preload("res://assets/sprites/ui/buttons/btn_secondary_pressed.png")
const TEX_BTN_SEC_DISABLED := preload("res://assets/sprites/ui/buttons/btn_secondary_disabled.png")

const TEX_BTN_CONF_NORMAL := preload("res://assets/sprites/ui/buttons/btn_confirm_normal.png")
const TEX_BTN_CONF_HOVER := preload("res://assets/sprites/ui/buttons/btn_confirm_hover.png")
const TEX_BTN_CONF_PRESSED := preload("res://assets/sprites/ui/buttons/btn_confirm_pressed.png")
const TEX_BTN_CONF_DISABLED := preload("res://assets/sprites/ui/buttons/btn_confirm_disabled.png")

const TEX_BTN_TAB_NORMAL := preload("res://assets/sprites/ui/buttons/btn_tab_normal.png")
const TEX_BTN_TAB_HOVER := preload("res://assets/sprites/ui/buttons/btn_tab_hover.png")
const TEX_BTN_TAB_ACTIVE := preload("res://assets/sprites/ui/buttons/btn_tab_active.png")

const TEX_BTN_SQ_NORMAL := preload("res://assets/sprites/ui/buttons/btn_square_normal.png")
const TEX_BTN_SQ_HOVER := preload("res://assets/sprites/ui/buttons/btn_square_hover.png")
const TEX_BTN_SQ_PRESSED := preload("res://assets/sprites/ui/buttons/btn_square_pressed.png")
const TEX_BTN_SQ_DISABLED := preload("res://assets/sprites/ui/buttons/btn_square_disabled.png")
const TEX_CLOSE_BTN := preload("res://assets/sprites/ui/medieval_close_btn.png")
const TouchScrollScript := preload("res://scripts/ui/TouchScrollController.gd")

const TEX_FRAME_BLACKSMITH := preload("res://assets/sprites/ui/tavern/workstations/frame_blacksmith.png")
const TEX_FRAME_CARD_ARCHIVE := preload("res://assets/sprites/ui/tavern/workstations/frame_card_archive.png")
const TEX_FRAME_RELIC_EMPORIUM := preload("res://assets/sprites/ui/tavern/workstations/frame_relic_emporium.png")
const TEX_FRAME_PROFILE_DOSSIER := preload("res://assets/sprites/ui/tavern/workstations/frame_profile_dossier.png")
const TEX_FRAME_NOTICE_BOARD := preload("res://assets/sprites/ui/tavern/workstations/frame_notice_board.png")
const TEX_FRAME_HEARTH := preload("res://assets/sprites/ui/tavern/workstations/frame_hearth.png")
const TEX_FRAME_WAR_TABLE := preload("res://assets/sprites/ui/tavern/workstations/frame_war_table.png")
const TEX_FRAME_SKIN_ATELIER := preload("res://assets/sprites/ui/tavern/workstations/frame_skin_atelier.png")
const TEX_ATELIER_STAGE_BG := preload("res://assets/sprites/ui/tavern/workstations/atelier_stage_bg.png")
const TEX_FRAME_HALL_LEGENDS := preload("res://assets/sprites/ui/tavern/workstations/frame_hall_legends.png")
const TEX_FRAME_WAR_GATE := preload("res://assets/sprites/ui/tavern/workstations/frame_war_gate.png")
const TEX_FRAME_IN_GAME_RELICS := preload("res://assets/sprites/ui/tavern/workstations/frame_in_game_relics.png")
const TEX_FRAME_IN_GAME_RELICS_SLIM := preload("res://assets/sprites/ui/frame_in_game_relics_slim.png")
const TEX_NB_TUTORIAL_FRAME := preload("res://assets/sprites/ui/ui_nb_tutorial_frame.png")
const TEX_NB_RELIC_STRIP_FRAME := preload("res://assets/sprites/ui/ui_nb_relic_strip_frame.png")
const TEX_NB_RELIC_CARD_FRAME := preload("res://assets/sprites/ui/ui_nb_relic_card_frame.png")
const TEX_ICON_RELIC_SATCHEL := preload("res://assets/sprites/ui/icon_relic_satchel.png")

const FONT_DISPLAY := preload("res://assets/fonts/medieval-pixel.ttf")
const FONT_BODY := preload("res://assets/fonts/smallburg-Regular.ttf")

# Core materials & text hierarchy
const DIM_COLOR := Color(0.015, 0.010, 0.008, 0.52)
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

static func make_tutorial_frame_sb() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_NB_TUTORIAL_FRAME
	sb.texture_margin_left = 48.0
	sb.texture_margin_right = 48.0
	sb.texture_margin_top = 48.0
	sb.texture_margin_bottom = 48.0
	sb.content_margin_left = 22.0
	sb.content_margin_right = 22.0
	sb.content_margin_top = 20.0
	sb.content_margin_bottom = 20.0
	return sb

static func make_relic_strip_sb() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_NB_RELIC_STRIP_FRAME
	sb.texture_margin_left = 24.0
	sb.texture_margin_right = 24.0
	sb.texture_margin_top = 32.0
	sb.texture_margin_bottom = 32.0
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	return sb

static func make_relic_card_sb() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_NB_RELIC_CARD_FRAME
	sb.texture_margin_left = 36.0
	sb.texture_margin_right = 36.0
	sb.texture_margin_top = 36.0
	sb.texture_margin_bottom = 36.0
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	return sb

static func make_medieval_btn_sb(tex: Texture2D, tint: Color = Color.WHITE, left_margin: float = 8.0, right_margin: float = 8.0, top_margin: float = 3.0, bottom_margin: float = 3.0, slice_h: float = 10.0, slice_v: float = 8.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = slice_h
	sb.texture_margin_right = slice_h
	sb.texture_margin_top = slice_v
	sb.texture_margin_bottom = slice_v
	sb.modulate_color = tint
	sb.content_margin_left = left_margin
	sb.content_margin_right = right_margin
	sb.content_margin_top = top_margin
	sb.content_margin_bottom = bottom_margin
	return sb

static func _apply_button_family(btn: Button, font_size: int, n_tex: Texture2D, h_tex: Texture2D, p_tex: Texture2D, d_tex: Texture2D, fg: Color, fg_hover: Color, slice_h: float = 10.0, slice_v: float = 8.0, pad_h: float = 8.0) -> void:
	var prev_sz := btn.size
	btn.clip_text = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", FONT_DISPLAY)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg_hover)
	btn.add_theme_color_override("font_pressed_color", GOLD_TEXT)
	btn.add_theme_color_override("font_disabled_color", Color(0.76, 0.74, 0.70))
	btn.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.03))
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_stylebox_override("normal", make_medieval_btn_sb(n_tex, Color.WHITE, pad_h, pad_h, 2.0, 2.0, slice_h, slice_v))
	btn.add_theme_stylebox_override("hover", make_medieval_btn_sb(h_tex, Color.WHITE, pad_h, pad_h, 2.0, 2.0, slice_h, slice_v))
	btn.add_theme_stylebox_override("pressed", make_medieval_btn_sb(p_tex, Color.WHITE, pad_h, pad_h, 3.0, 1.0, slice_h, slice_v))
	btn.add_theme_stylebox_override("disabled", make_medieval_btn_sb(d_tex, Color.WHITE, pad_h, pad_h, 2.0, 2.0, slice_h, slice_v))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if prev_sz.x > 0.0 and prev_sz.y > 0.0:
		var min_sz := btn.get_combined_minimum_size()
		var target_w := maxf(btn.custom_minimum_size.x, min_sz.x) if btn.custom_minimum_size.x > 0.0 else maxf(prev_sz.x, min_sz.x)
		var target_h := maxf(btn.custom_minimum_size.y, min_sz.y) if btn.custom_minimum_size.y > 0.0 else maxf(prev_sz.y, min_sz.y)
		btn.size = Vector2(target_w, target_h)

static func style_primary_button(btn: Button, font_size: int = 11) -> void:
	_apply_button_family(btn, font_size, TEX_BTN_NORMAL, TEX_BTN_HOVER, TEX_BTN_PRESSED, TEX_BTN_DISABLED, GOLD_TEXT, Color(1.0, 0.96, 0.80))

static func style_secondary_button(btn: Button, font_size: int = 10) -> void:
	_apply_button_family(btn, font_size, TEX_BTN_SEC_NORMAL, TEX_BTN_SEC_HOVER, TEX_BTN_SEC_PRESSED, TEX_BTN_SEC_DISABLED, CREAM_TEXT, Color(0.92, 0.96, 1.0))

static func style_compact_button(btn: Button, font_size: int = 8, is_primary: bool = false, tint: Color = Color.WHITE) -> void:
	if tint.g > tint.r * 1.15 and tint.g > tint.b * 1.15:
		_apply_button_family(btn, font_size, TEX_BTN_CONF_NORMAL, TEX_BTN_CONF_HOVER, TEX_BTN_CONF_PRESSED, TEX_BTN_CONF_DISABLED, Color(0.92, 1.0, 0.88), Color(1.0, 0.98, 0.84), 6.0, 4.0, 6.0)
	elif tint.r > tint.g * 1.20 and tint.r > tint.b * 1.20:
		_apply_button_family(btn, font_size, TEX_BTN_NORMAL, TEX_BTN_HOVER, TEX_BTN_PRESSED, TEX_BTN_DISABLED, Color(1.0, 0.88, 0.84), Color(1.0, 0.96, 0.92), 6.0, 4.0, 6.0)
		btn.add_theme_color_override("font_outline_color", Color(0.14, 0.03, 0.03))
		btn.add_theme_stylebox_override("normal", make_medieval_btn_sb(TEX_BTN_NORMAL, Color(1.0, 0.56, 0.52), 6.0, 6.0, 2.0, 2.0, 6.0, 4.0))
		btn.add_theme_stylebox_override("hover", make_medieval_btn_sb(TEX_BTN_HOVER, Color(1.08, 0.64, 0.58), 6.0, 6.0, 2.0, 2.0, 6.0, 4.0))
		btn.add_theme_stylebox_override("pressed", make_medieval_btn_sb(TEX_BTN_PRESSED, Color(0.92, 0.48, 0.46), 6.0, 6.0, 3.0, 1.0, 6.0, 4.0))
		btn.add_theme_stylebox_override("disabled", make_medieval_btn_sb(TEX_BTN_DISABLED, Color(0.86, 0.76, 0.76), 6.0, 6.0, 2.0, 2.0, 6.0, 4.0))
	else:
		var n_t := TEX_BTN_NORMAL if is_primary else TEX_BTN_SEC_NORMAL
		var h_t := TEX_BTN_HOVER if is_primary else TEX_BTN_SEC_HOVER
		var p_t := TEX_BTN_PRESSED if is_primary else TEX_BTN_SEC_PRESSED
		var d_t := TEX_BTN_DISABLED if is_primary else TEX_BTN_SEC_DISABLED
		var fg := GOLD_TEXT if is_primary else CREAM_TEXT
		var fg_h := Color(1.0, 0.96, 0.80) if is_primary else Color(0.92, 0.96, 1.0)
		_apply_button_family(btn, font_size, n_t, h_t, p_t, d_t, fg, fg_h, 6.0, 4.0, 6.0)
		if tint != Color.WHITE:
			btn.add_theme_color_override("font_color", tint)
	btn.clip_text = true

static func style_confirm_button(btn: Button, font_size: int = 10) -> void:
	_apply_button_family(btn, font_size, TEX_BTN_CONF_NORMAL, TEX_BTN_CONF_HOVER, TEX_BTN_CONF_PRESSED, TEX_BTN_CONF_DISABLED, Color(0.92, 1.0, 0.88), Color(1.0, 0.98, 0.84))

static func style_tab_pill(btn: Button, active: bool, font_size: int = 9) -> void:
	var n_t := TEX_BTN_TAB_ACTIVE if active else TEX_BTN_TAB_NORMAL
	var h_t := TEX_BTN_TAB_ACTIVE if active else TEX_BTN_TAB_HOVER
	_apply_button_family(btn, font_size, n_t, h_t, TEX_BTN_TAB_ACTIVE, TEX_BTN_TAB_NORMAL, GOLD_TEXT if active else SUBTLE_TEXT, CREAM_TEXT, 8.0, 6.0, 6.0)

static func style_square_button(btn: Button, font_size: int = 10) -> void:
	_apply_button_family(btn, font_size, TEX_BTN_SQ_NORMAL, TEX_BTN_SQ_HOVER, TEX_BTN_SQ_PRESSED, TEX_BTN_SQ_DISABLED, GOLD_TEXT, CREAM_TEXT, 7.0, 7.0, 4.0)

static func style_danger_button(btn: Button, font_size: int = 10) -> void:
	var prev_sz := btn.size
	btn.clip_text = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", FONT_DISPLAY)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.84))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.92))
	btn.add_theme_color_override("font_pressed_color", GOLD_TEXT)
	btn.add_theme_color_override("font_disabled_color", Color(0.76, 0.70, 0.70))
	btn.add_theme_color_override("font_outline_color", Color(0.14, 0.03, 0.03))
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_stylebox_override("normal", make_medieval_btn_sb(TEX_BTN_NORMAL, Color(1.0, 0.56, 0.52), 8.0, 8.0, 2.0, 2.0, 10.0, 8.0))
	btn.add_theme_stylebox_override("hover", make_medieval_btn_sb(TEX_BTN_HOVER, Color(1.08, 0.64, 0.58), 8.0, 8.0, 2.0, 2.0, 10.0, 8.0))
	btn.add_theme_stylebox_override("pressed", make_medieval_btn_sb(TEX_BTN_PRESSED, Color(0.92, 0.48, 0.46), 8.0, 8.0, 3.0, 1.0, 10.0, 8.0))
	btn.add_theme_stylebox_override("disabled", make_medieval_btn_sb(TEX_BTN_DISABLED, Color(0.86, 0.76, 0.76), 8.0, 8.0, 2.0, 2.0, 10.0, 8.0))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if prev_sz.x > 0.0 and prev_sz.y > 0.0:
		var min_sz := btn.get_combined_minimum_size()
		var target_w := maxf(btn.custom_minimum_size.x, min_sz.x) if btn.custom_minimum_size.x > 0.0 else maxf(prev_sz.x, min_sz.x)
		var target_h := maxf(btn.custom_minimum_size.y, min_sz.y) if btn.custom_minimum_size.y > 0.0 else maxf(prev_sz.y, min_sz.y)
		btn.size = Vector2(target_w, target_h)

static func style_medieval_button(btn: Button, font_size: int = 11, tint: Color = Color.WHITE) -> void:
	# Route existing callers cleanly to bespoke non-stretched button assets by semantic color
	if tint.g > tint.r * 1.15 and tint.g > tint.b * 1.15:
		style_confirm_button(btn, font_size)
	elif tint.r > tint.g * 1.20 and tint.r > tint.b * 1.20:
		style_danger_button(btn, font_size)
	elif tint.b >= tint.r * 0.98 and tint != Color.WHITE and tint.b > 0.72:
		style_secondary_button(btn, font_size)
	elif tint == Color(0.84, 0.82, 0.86) or tint == Color(0.84, 0.80, 0.82) or tint == Color(0.86, 0.80, 0.78) or tint == SUBTLE_TEXT:
		style_secondary_button(btn, font_size)
	else:
		style_primary_button(btn, font_size)

static func style_scrollbar(scroll: ScrollContainer) -> void:
	if scroll == null:
		return
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size = Vector2(14.0 if _is_mobile_layout() else 10.0, 0.0)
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
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	btn.add_theme_stylebox_override("disabled", make_box_sb(OAK_MUTED, BRONZE_MUTED, 1, 6, 4))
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

static var _hd_parchment_cache: Dictionary = {}

static func make_hd_parchment_texture(w: int, h: int, ruled: bool = true) -> ImageTexture:
	var key := "%dx%d_%s" % [w, h, str(ruled)]
	if _hd_parchment_cache.has(key):
		return _hd_parchment_cache[key]
	# Generate exact 2x HD parchment using native C++ fill_rect so lines and corners are razor-sharp.
	var pw: int = maxi(w * 2, 64)
	var ph: int = maxi(h * 2, 64)
	var img := Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	var base_col := Color(0.92, 0.85, 0.70, 1.0)
	img.fill(base_col)

	# Subtle warm edge bevels (crisp tonal frame, zero smudged low-res bitmap stretching)
	img.fill_rect(Rect2i(0, 0, pw, 16), Color(0.84, 0.75, 0.58, 1.0))
	img.fill_rect(Rect2i(0, ph - 16, pw, 16), Color(0.81, 0.71, 0.54, 1.0))
	img.fill_rect(Rect2i(0, 0, 16, ph), Color(0.84, 0.75, 0.58, 1.0))
	img.fill_rect(Rect2i(pw - 16, 0, 16, ph), Color(0.81, 0.71, 0.54, 1.0))

	# Warm sunlit parchment center band
	img.fill_rect(Rect2i(16, 16, pw - 32, ph - 32), Color(0.935, 0.875, 0.735, 1.0))

	# Crisp horizontal faint ledger lines
	if ruled:
		var line_col := Color(0.76, 0.66, 0.49, 0.42)
		var ry: int = 84
		while ry < ph - 32:
			img.fill_rect(Rect2i(36, ry, pw - 72, 2), line_col)
			ry += 42

	# Crisp outer & inner double-ink guild ledger border
	var ink_outer := Color(0.36, 0.22, 0.11, 0.92)
	var ink_inner := Color(0.56, 0.39, 0.20, 0.72)
	# Outer 3px rule at inset 14px
	img.fill_rect(Rect2i(14, 14, pw - 28, 3), ink_outer)
	img.fill_rect(Rect2i(14, ph - 17, pw - 28, 3), ink_outer)
	img.fill_rect(Rect2i(14, 14, 3, ph - 28), ink_outer)
	img.fill_rect(Rect2i(pw - 17, 14, 3, ph - 28), ink_outer)
	# Inner 2px rule at inset 24px
	img.fill_rect(Rect2i(24, 24, pw - 48, 2), ink_inner)
	img.fill_rect(Rect2i(24, ph - 26, pw - 48, 2), ink_inner)
	img.fill_rect(Rect2i(24, 24, 2, ph - 50), ink_inner)
	img.fill_rect(Rect2i(pw - 26, 24, 2, ph - 50), ink_inner)

	# Sharp corner square medallions
	for cx in [12, pw - 30]:
		for cy in [12, ph - 30]:
			img.fill_rect(Rect2i(cx, cy, 18, 18), ink_outer)
			img.fill_rect(Rect2i(cx + 3, cy + 3, 12, 12), Color(0.88, 0.78, 0.56, 1.0))
			img.fill_rect(Rect2i(cx + 6, cy + 6, 6, 6), ink_outer)

	var tex := ImageTexture.create_from_image(img)
	_hd_parchment_cache[key] = tex
	return tex

static var _hd_ribbon_cache: Dictionary = {}
static var _radial_glow_cache: Dictionary = {}

static func make_radial_glow_texture(sz: int = 64) -> ImageTexture:
	if _radial_glow_cache.has(sz):
		return _radial_glow_cache[sz]
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := float(sz - 1) * 0.5
	var max_r := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var d := Vector2(float(x) - c, float(y) - c).length() / maxf(max_r, 1.0)
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 2.1)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_radial_glow_cache[sz] = tex
	return tex

static func make_hd_ribbon_texture(w: int, h: int, purple: bool = false) -> ImageTexture:
	var key := "%dx%d_%s" % [w, h, str(purple)]
	if _hd_ribbon_cache.has(key):
		return _hd_ribbon_cache[key]
	# 2x HD medieval heraldic banner ribbon with swallowtail wings and crisp ink borders.
	var rw: int = maxi(w * 2, 128)
	var rh: int = maxi(h * 2, 48)
	var img := Image.create(rw, rh, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var ink := Color(0.11, 0.05, 0.03, 1.0)
	var face_top := Color(0.45, 0.25, 0.68, 1.0) if purple else Color(0.84, 0.62, 0.22, 1.0)
	var face_mid := Color(0.32, 0.16, 0.50, 1.0) if purple else Color(0.71, 0.49, 0.15, 1.0)
	var face_bot := Color(0.22, 0.10, 0.36, 1.0) if purple else Color(0.52, 0.34, 0.09, 1.0)
	var hi_line := Color(0.74, 0.56, 0.94, 0.85) if purple else Color(0.99, 0.88, 0.54, 0.90)
	var trim_col := Color(0.90, 0.72, 0.30, 1.0)
	var wing_dark := Color(0.18, 0.08, 0.30, 1.0) if purple else Color(0.44, 0.28, 0.07, 1.0)
	var wing_mid := Color(0.26, 0.13, 0.42, 1.0) if purple else Color(0.58, 0.39, 0.11, 1.0)

	var body_x0 := maxi(28, int(round(float(rw) * 0.11)))
	var body_x1 := rw - body_x0
	var body_y0 := 4
	var body_y1 := rh - 10

	# Left & right swallowtail wings tucked slightly below the center banner
	var wy0 := 12
	var wy1 := rh - 4
	var wmid := (wy0 + wy1) / 2
	for y in range(wy0, wy1):
		var notch := int(round(float(14) * (1.0 - absf(float(y - wmid)) / maxf(1.0, float(wy1 - wmid)))))
		var lx_start := 4 + notch
		var rx_end := rw - 4 - notch
		var is_edge_y := (y <= wy0 + 2 or y >= wy1 - 3)
		var w_col := wing_dark if y > wmid + 4 else wing_mid
		for x in range(lx_start, body_x0 + 8):
			var is_border := is_edge_y or (x <= lx_start + 2)
			img.set_pixel(x, y, ink if is_border else w_col)
		for x in range(body_x1 - 8, rx_end):
			var is_border := is_edge_y or (x >= rx_end - 3)
			img.set_pixel(x, y, ink if is_border else w_col)

	# Drop shadow under main banner
	img.fill_rect(Rect2i(body_x0 + 2, body_y1, body_x1 - body_x0 - 4, 4), Color(0.04, 0.02, 0.01, 0.55))

	# Main ribbon plaque with smooth vertical gradient and crisp inner gold trim
	for y in range(body_y0, body_y1):
		var t := float(y - body_y0) / maxf(1.0, float(body_y1 - body_y0 - 1))
		var col := face_top.lerp(face_mid, minf(t * 2.0, 1.0)) if t < 0.5 else face_mid.lerp(face_bot, (t - 0.5) * 2.0)
		img.fill_rect(Rect2i(body_x0, y, body_x1 - body_x0, 1), col)

	# Highlight & inner frame line
	img.fill_rect(Rect2i(body_x0 + 6, body_y0 + 5, body_x1 - body_x0 - 12, 2), hi_line)
	img.fill_rect(Rect2i(body_x0 + 6, body_y1 - 7, body_x1 - body_x0 - 12, 2), trim_col)
	img.fill_rect(Rect2i(body_x0 + 6, body_y0 + 5, 2, body_y1 - body_y0 - 10), trim_col)
	img.fill_rect(Rect2i(body_x1 - 8, body_y0 + 5, 2, body_y1 - body_y0 - 10), trim_col)

	# Crisp outer ink outline
	img.fill_rect(Rect2i(body_x0, body_y0, body_x1 - body_x0, 3), ink)
	img.fill_rect(Rect2i(body_x0, body_y1 - 3, body_x1 - body_x0, 3), ink)
	img.fill_rect(Rect2i(body_x0, body_y0, 3, body_y1 - body_y0), ink)
	img.fill_rect(Rect2i(body_x1 - 3, body_y0, 3, body_y1 - body_y0), ink)

	# Brass corner rivets
	for rx in [body_x0 + 11, body_x1 - 15]:
		for ry in [body_y0 + 10, body_y1 - 14]:
			img.fill_rect(Rect2i(rx, ry, 4, 4), hi_line)

	var tex := ImageTexture.create_from_image(img)
	_hd_ribbon_cache[key] = tex
	return tex

static func add_panel_divider(parent: Control, pos: Vector2, width: float, tint: Color = Color(1.0, 0.92, 0.72, 0.85)) -> TextureRect:
	var div := TextureRect.new()
	div.texture = TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = pos
	div.size = Vector2(width, 12.0)
	div.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	div.modulate = tint
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(div)
	return div


static func make_workstation_sb(bg: Color, border: Color, border_w: int = 3, radius: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.78)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0.0, 8.0)
	return sb


static func mob_font(desktop_sz: int, mob_sz: int = -1) -> int:
	if not _is_mobile_layout():
		return desktop_sz
	if mob_sz > 0:
		return mob_sz
	return maxi(desktop_sz + 3, roundi(float(desktop_sz) * 1.35))


static func _is_mobile_layout() -> bool:
	var ml := Engine.get_main_loop() as SceneTree
	if ml != null and ml.root != null:
		var gc := ml.root.get_node_or_null("GameConfig")
		if gc != null and gc.has_method("is_mobile_layout"):
			return bool(gc.call("is_mobile_layout"))
	return OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")


static func mobile_window_scale(win_size: Vector2, max_w: float = 820.0, max_h: float = 460.0) -> float:
	if not _is_mobile_layout():
		return 1.0
	return clampf(minf(max_w / maxf(win_size.x, 1.0), max_h / maxf(win_size.y, 1.0)), 0.84, 1.28)


static func attach_shaped_frame(win: Panel, tex: Texture2D, tex_cavity: Rect2, win_size: Vector2) -> TextureRect:
	win.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	win.clip_contents = false
	var tex_size: Vector2 = tex.get_size()
	var sx: float = win_size.x / maxf(tex_cavity.size.x, 1.0)
	var sy: float = win_size.y / maxf(tex_cavity.size.y, 1.0)
	var shell := TextureRect.new()
	shell.name = "ShapedShell"
	shell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shell.stretch_mode = TextureRect.STRETCH_SCALE
	shell.texture = tex
	shell.position = Vector2(-tex_cavity.position.x * sx, -tex_cavity.position.y * sy)
	shell.size = Vector2(tex_size.x * sx, tex_size.y * sy)
	shell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.show_behind_parent = true
	win.add_child(shell)
	win.move_child(shell, 0)
	win.set_meta("_shell_tex", shell)
	win.set_meta("_mobile_scale", mobile_window_scale(shell.size, 924.0, 516.0))
	return shell


static func _get_floating_target_scale(window: Control) -> Vector2:
	if not _is_mobile_layout():
		return Vector2.ONE
	var ms: float = float(window.get_meta("_mobile_scale", mobile_window_scale(window.size)))
	return Vector2(ms, ms)


static func animate_floating_open(host: Control, dim: ColorRect, window: Control, target_dim_alpha: float = 0.52, dur: float = 0.24) -> void:
	host.visible = true
	if window.has_meta("_float_tw"):
		var old_tw := window.get_meta("_float_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var target_sc := _get_floating_target_scale(window)
	window.pivot_offset = window.size * 0.5
	window.scale = target_sc * 0.91
	window.modulate.a = 0.0
	if dim != null:
		dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	var tw := host.create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	if dim != null:
		tw.tween_property(dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, target_dim_alpha), dur * 0.85)
	tw.tween_property(window, "scale", target_sc, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(window, "modulate:a", 1.0, dur * 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	window.set_meta("_float_tw", tw)


static func animate_floating_close(host: Control, dim: ColorRect, window: Control, on_done: Callable, dur: float = 0.17) -> void:
	if not host.visible:
		if on_done.is_valid():
			on_done.call()
		return
	if window.has_meta("_float_tw"):
		var old_tw := window.get_meta("_float_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var target_sc := _get_floating_target_scale(window)
	window.pivot_offset = window.size * 0.5
	var tw := host.create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	if dim != null:
		tw.tween_property(dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), dur)
	tw.tween_property(window, "scale", target_sc * 0.93, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(window, "modulate:a", 0.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		host.visible = false
		window.scale = target_sc
		window.modulate.a = 1.0
		if on_done.is_valid():
			on_done.call()
	)
	window.set_meta("_float_tw", tw)
