# res://scripts/ui/CodexPanel.gd
extends Control

signal codex_opened
signal codex_closed

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const TEX_BOOK := preload("res://assets/sprites/HUD/book/open/frames/open_15.png")
const TEX_CLOSE := UITheme.TEX_CLOSE_BTN

const TEX_SEAL := preload("res://assets/sprites/ui/codex_sheet/shield.png")
const TEX_BOOKMARK_TAB := preload("res://assets/sprites/ui/codex_sheet/bookmark_tab.png")
const TEX_BAR_SMALL := preload("res://assets/sprites/ui/codex_sheet/bar_small.png")
const RES_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const RES_SHIELD := preload("res://assets/sprites/ui/codex_sheet/res_shield.png")
const RES_SKULL := preload("res://assets/sprites/ui/codex_sheet/res_skull.png")
const RES_POTION := preload("res://assets/sprites/ui/codex_sheet/res_potion.png")
const RES_COINS := preload("res://assets/sprites/ui/codex_sheet/res_coins.png")
const RES_BAG := preload("res://assets/sprites/ui/codex_sheet/res_bag.png")
const RES_CARDS := preload("res://assets/sprites/ui/codex_sheet/res_cards.png")
const RES_ANVIL := preload("res://assets/sprites/ui/codex_sheet/res_anvil.png")
const TEX_DIVIDER := preload("res://assets/sprites/ui/codex_sheet/divider.png")
const TEX_PARCHMENT_SMALL := preload("res://assets/sprites/ui/codex_sheet/parchment_small.png")
const TEX_PARCHMENT_MEDIUM := preload("res://assets/sprites/ui/codex_sheet/parchment_medium.png")

const TEX_CARD_BACK := preload("res://assets/sprites/ui/codex_sheet/card_back.png")
const FONT_PIXEL := UITheme.FONT_BODY
const FONT_DISPLAY := UITheme.FONT_DISPLAY
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"

# New book art: Pixel Journal (Antahonist). Frame 492x336.
# Measured parchment inside open_15.png: left X=46..241, right X=251..444, Y=45..288.
const BOOK_FRAME_W := 492.0
const BOOK_FRAME_H := 336.0
const BOOK_FRAME_SCALE := 1.25
const BOOK_FRAME_SIZE := Vector2(BOOK_FRAME_W, BOOK_FRAME_H) * BOOK_FRAME_SCALE
const BOOK_DISPLAY_POS := Vector2(172.0, 86.0)
const BOOK_RECT_IN_FRAME := Rect2(46.0, 45.0, 398.0, 243.0)
const BOOK_ORIGIN := BOOK_DISPLAY_POS + BOOK_RECT_IN_FRAME.position * BOOK_FRAME_SCALE
const BOOK_SIZE := BOOK_RECT_IN_FRAME.size * BOOK_FRAME_SCALE
const LEFT_PAGE_RECT := Rect2(
	BOOK_DISPLAY_POS.x + 50.0 * BOOK_FRAME_SCALE,
	BOOK_DISPLAY_POS.y + 49.0 * BOOK_FRAME_SCALE,
	187.0 * BOOK_FRAME_SCALE,
	235.0 * BOOK_FRAME_SCALE
)
const RIGHT_PAGE_RECT := Rect2(
	BOOK_DISPLAY_POS.x + 255.0 * BOOK_FRAME_SCALE,
	BOOK_DISPLAY_POS.y + 49.0 * BOOK_FRAME_SCALE,
	185.0 * BOOK_FRAME_SCALE,
	235.0 * BOOK_FRAME_SCALE
)
const BOOK_CENTER_X := BOOK_DISPLAY_POS.x + BOOK_FRAME_SIZE.x * 0.5
const BOOK_SPINE := 246.0 * BOOK_FRAME_SCALE
const DRAWER_SIZE := Vector2(960.0, 540.0)
const DRAWER_HOME := Vector2(0.0, 0.0)
const SLIDE_DISTANCE := 900.0
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.72)

const TABS := ["PROFILE", "CARDS", "RELICS", "STATS", "RECORDS"]
# 5 equal pixel-art bookmark tabs tucked behind the top edge of the open book (y=131).
const TAB_Y := 104.0
const TAB_H := 36.0
const TAB_W := 86.0
const TAB_GAP := 6.0
const TAB_START_X := BOOK_CENTER_X - (TAB_W * 5.0 + TAB_GAP * 4.0) * 0.5
const TAB_RECTS := [
	Rect2(TAB_START_X + (TAB_W + TAB_GAP) * 0.0, TAB_Y, TAB_W, TAB_H),
	Rect2(TAB_START_X + (TAB_W + TAB_GAP) * 1.0, TAB_Y, TAB_W, TAB_H),
	Rect2(TAB_START_X + (TAB_W + TAB_GAP) * 2.0, TAB_Y, TAB_W, TAB_H),
	Rect2(TAB_START_X + (TAB_W + TAB_GAP) * 3.0, TAB_Y, TAB_W, TAB_H),
	Rect2(TAB_START_X + (TAB_W + TAB_GAP) * 4.0, TAB_Y, TAB_W, TAB_H),
]
const TAB_FONT_SIZES := [8, 8, 8, 8, 8]

# Sits in the empty top-right corner, clear of the RECORDS tab (right edge 767.5)
# and of the book's gold corner bracket (visual right edge 742).
const CLOSE_RECT := Rect2(BOOK_DISPLAY_POS.x + BOOK_FRAME_SIZE.x - 9.0, BOOK_DISPLAY_POS.y, 36.0, 36.0)

const COLOR_HEADING := UITheme.PARCHMENT_INK_HEAD
const COLOR_HEADING_ARCANE := UITheme.PURPLE_INK
const COLOR_BODY := UITheme.PARCHMENT_INK
const COLOR_VALUE := Color(0.42, 0.16, 0.10)
const COLOR_DIM := UITheme.PARCHMENT_INK_DIM
const COLOR_GOOD := UITheme.GREEN_INK
const COLOR_GOLD := UITheme.GOLD_TEXT
const FLOURISH_W := 176.0
const FLOURISH_H := 39.0
const CONTENT_TOP := 62.0

# Closed-cover frames (frame pixels): cover center X and cover bottom Y.
# The small bookmark ribbon hangs from the bottom edge of the closed cover only.
# When the cover opens (open_03+) the frame is not listed, so the bookmark disappears.
const COVER_FRAME_ANCHORS := {
	"open_00": Vector2(353.5, 307.0),
	"open_01": Vector2(352.5, 303.0),
	"open_02": Vector2(351.0, 311.0),
	"close_06": Vector2(350.0, 313.0),
	"close_07": Vector2(353.0, 305.0),
	"close_08": Vector2(351.5, 302.0),
	"close_09": Vector2(351.0, 301.0),
	"close_10": Vector2(352.0, 302.0),
	"close_11": Vector2(351.0, 300.0),
}

const SUIT_ROWS := [
	{"suit": CardData.Suit.SPADE, "faction": "WYVERN", "role": "Assassin", "skill": "Shadow Blink"},
	{"suit": CardData.Suit.HEART, "faction": "PHOENIX", "role": "Medic", "skill": "Solar Pulse"},
	{"suit": CardData.Suit.CLUB, "faction": "GOLEM", "role": "Bruiser", "skill": "Seismic Slam"},
	{"suit": CardData.Suit.DIAMOND, "faction": "ARCHER", "role": "Marksman", "skill": "Piercing Volley"},
]
const RECORD_HANDS := [
	"IMPOSSIBLE: OCTET IMPERIAL", "IMPOSSIBLE: 7 OF A KIND", "IMPOSSIBLE: FULL MANSION",
	"IMPOSSIBLE: 6 OF A KIND", "IMPOSSIBLE: TWIN TRIPS",
	"MYTH: 5 OF A KIND FLUSH", "MYTH: FLUSH HOUSE", "MYTH: 4 OF A KIND FLUSH", "MYTH: 5 OF A KIND",
	"ROYAL FLUSH", "STRAIGHT FLUSH", "FOUR OF A KIND", "FULL HOUSE",
	"FLUSH", "STRAIGHT", "THREE OF A KIND", "TWO PAIR", "PAIR",
]

# A parchment leaf that sweeps across the spread when the page turns.
class FlipLeaf extends Control:
	var tex: Texture2D
	var progress: float = 0.0
	var spine_x: float = 0.0
	var left_w: float = 0.0
	var right_w: float = 0.0
	var lift: float = 1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func set_progress(p: float) -> void:
		progress = p
		visible = p > 0.0001 and p < 0.9999
		queue_redraw()

	func _draw() -> void:
		var p := progress
		if p <= 0.0 or p >= 1.0 or tex == null:
			return
		var h := size.y
		var arch := 22.0 * lift * sin(PI * p)
		var from_left := p >= 0.5
		var t := (p - 0.5) * 2.0 if from_left else p * 2.0
		var w := left_w * t if from_left else right_w * (1.0 - t)
		if w < 1.0:
			return
		var x_min := spine_x - w if from_left else spine_x
		var x_max := spine_x if from_left else spine_x + w
		var strips := 22
		for i in range(strips):
			var a := float(i) / strips
			var b := float(i + 1) / strips
			var xa := x_min + (x_max - x_min) * a
			var xb := x_min + (x_max - x_min) * b
			var ua := absf(spine_x - xa) / w
			var ub := absf(spine_x - xb) / w
			var top_a := -arch * pow(ua, 1.6)
			var top_b := -arch * pow(ub, 1.6)
			var bot_a := arch * 0.45 * pow(ua, 1.6)
			var bot_b := arch * 0.45 * pow(ub, 1.6)
			var pts := PackedVector2Array([
				Vector2(xa, top_a), Vector2(xb, top_b),
				Vector2(xb, h + bot_b), Vector2(xa, h + bot_a),
			])
			var sa := 0.70 + 0.34 * ua
			var sb := 0.70 + 0.34 * ub
			var cols := PackedColorArray([
				Color(sa, sa * 0.97, sa * 0.92, 1.0),
				Color(sb, sb * 0.97, sb * 0.92, 1.0),
				Color(sb, sb * 0.97, sb * 0.92, 1.0),
				Color(sa, sa * 0.97, sa * 0.92, 1.0),
			])
			var uvs := PackedVector2Array([
				Vector2(a, 0.0), Vector2(b, 0.0), Vector2(b, 1.0), Vector2(a, 1.0),
			])
			draw_polygon(pts, cols, uvs, tex)

var _bookmark: TextureRect
var _open_frames: Array[Texture2D] = []
var _close_frames: Array[Texture2D] = []
var _flip_frames: Array[Texture2D] = []
var _flip_overlay: TextureRect
var hud: CanvasLayer
var wave_spawner: WaveSpawner
var board_manager: ArenaBoardManager
var shop_panel: Control
var relics: Array = []

var active_tab: int = 0
var selected_relic_id: String = ""
var _last_relic_count: int = -1

var _content: Control
var _book_bg: TextureRect
var _dim: ColorRect
var _left_page: Control
var _right_page: Control
var _flip: FlipLeaf
var _tab_buttons: Array[Button] = []
var _tab_idle_tex: Array = []

var _slide_tween: Tween
var _flip_tween: Tween
var _frame_tween: Tween
var _flip_active: bool = false
var _flip_swap_done: bool = false
var _pending_tab: int = 0
var _refresh_t: float = 0.0
var _pages_dirty: bool = true
var _last_rebuild_ms: int = 0
var _last_hand_size: int = -1
var _last_deck_size: int = -1
var _last_occupied_slots: int = -1

var _suit_tex := {}
var _sb_tab_sel: StyleBoxFlat
var _sb_tab_idle: StyleBoxFlat
var _sb_tab_hover: StyleBoxFlat
var _sb_tab_pressed: StyleBoxFlat
var _sb_row_idle: StyleBox
var _sb_row_hover: StyleBoxFlat
var _sb_row_sel: StyleBoxFlat

func setup(hud_node: CanvasLayer, spawner: WaveSpawner, board: ArenaBoardManager, shop: Control, relic_list: Array) -> void:
	hud = hud_node
	wave_spawner = spawner
	board_manager = board
	shop_panel = shop
	relics = relic_list
	# Mark pages dirty when live data changes instead of rebuilding on a timer.
	if wave_spawner != null:
		wave_spawner.wave_changed.connect(func(_w, _m): _mark_pages_dirty())
		wave_spawner.chips_changed.connect(func(_c): _mark_pages_dirty())
		wave_spawner.prep_phase_started.connect(func(_w): _mark_pages_dirty())
		wave_spawner.combat_phase_started.connect(func(_w): _mark_pages_dirty())
		wave_spawner.wave_cleared.connect(func(_w): _mark_pages_dirty())
	if board_manager != null:
		board_manager.stamina_changed.connect(func(_a, _b): _mark_pages_dirty())
		board_manager.hand_evaluated.connect(func(_r): _mark_pages_dirty())
		board_manager.merge_executed.connect(func(_n): _mark_pages_dirty())

func _drawer_home() -> Vector2:
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return DRAWER_HOME
	return Vector2((vp.x - DRAWER_SIZE.x) * 0.5, (vp.y - DRAWER_SIZE.y) * 0.5)


func _offscreen_x() -> float:
	var vp := get_viewport_rect().size
	return maxf(_drawer_home().x + SLIDE_DISTANCE, vp.x + 40.0)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 115
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_suit_tex = {
		CardData.Suit.SPADE: preload("res://assets/sprites/ui/codex_sheet/suit_spade.png"),
		CardData.Suit.HEART: preload("res://assets/sprites/ui/codex_sheet/suit_heart.png"),
		CardData.Suit.CLUB: preload("res://assets/sprites/ui/codex_sheet/suit_club.png"),
		CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/codex_sheet/suit_diamond.png"),
		-1: preload("res://assets/sprites/ui/codex_sheet/suit_jester.png"),
	}
	_build_styles()
	_load_frames()

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)

	_content = Control.new()
	_content.size = DRAWER_SIZE
	var home := _drawer_home()
	_content.position = Vector2(_offscreen_x(), home.y)
	_content.pivot_offset = Vector2(BOOK_CENTER_X, 296.0)
	if GameConfig != null and GameConfig.is_mobile_layout():
		_content.scale = Vector2(1.13, 1.13)
	_content.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_content)

	# Add bookmark tabs before _book_bg so their flat bottom edge tucks cleanly behind the top cover.
	_build_tabs()

	_book_bg = TextureRect.new()
	_book_bg.name = "BookBg"
	_book_bg.texture = _open_frames.back() if not _open_frames.is_empty() else TEX_BOOK
	_book_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_book_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_book_bg.position = BOOK_DISPLAY_POS
	_book_bg.size = BOOK_FRAME_SIZE
	_book_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_book_bg)

	_left_page = _make_page(LEFT_PAGE_RECT)
	_right_page = _make_page(RIGHT_PAGE_RECT)

	_build_leaf()
	_build_close_button()

func _make_page(rect: Rect2) -> Control:
	var page := Control.new()
	page.position = rect.position
	page.size = rect.size
	page.mouse_filter = Control.MOUSE_FILTER_PASS
	page.clip_contents = true
	_content.add_child(page)
	return page

func _build_leaf() -> void:
	_flip = FlipLeaf.new()
	_flip.tex = preload("res://assets/sprites/ui/codex_leaf.png")
	_flip.position = BOOK_ORIGIN
	_flip.size = BOOK_SIZE
	_flip.spine_x = BOOK_SIZE.x * 0.5
	_flip.left_w = _flip.spine_x
	_flip.right_w = _flip.size.x - _flip.spine_x
	_content.add_child(_flip)

	_flip_overlay = TextureRect.new()
	_flip_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_flip_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_flip_overlay.position = BOOK_DISPLAY_POS
	_flip_overlay.size = BOOK_FRAME_SIZE
	_flip_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flip_overlay.visible = false
	_content.add_child(_flip_overlay)

	_bookmark = TextureRect.new()
	_bookmark.texture = preload("res://assets/sprites/ui/codex_sheet/ribbon_gold.png")
	_bookmark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bookmark.stretch_mode = TextureRect.STRETCH_SCALE
	_bookmark.size = Vector2(16.0, 6.0)
	_bookmark.position = Vector2(BOOK_DISPLAY_POS.x + 353.5 * BOOK_FRAME_SCALE - 8.0, BOOK_DISPLAY_POS.y + 307.0 * BOOK_FRAME_SCALE - 3.0)
	_bookmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bookmark.z_index = 2
	_bookmark.visible = false
	_content.add_child(_bookmark)

func _build_styles() -> void:
	_sb_tab_sel = StyleBoxFlat.new()
	_sb_tab_sel.bg_color = Color(0.33, 0.17, 0.52, 1.0)
	_sb_tab_sel.border_color = Color(0.98, 0.82, 0.40, 1.0)
	_sb_tab_sel.set_border_width_all(2)
	_sb_tab_sel.corner_radius_top_left = 7
	_sb_tab_sel.corner_radius_top_right = 7
	_sb_tab_sel.corner_radius_bottom_left = 3
	_sb_tab_sel.corner_radius_bottom_right = 3
	_sb_tab_sel.content_margin_left = 4
	_sb_tab_sel.content_margin_right = 4
	_sb_tab_sel.shadow_color = Color(0.0, 0.0, 0.0, 0.40)
	_sb_tab_sel.shadow_size = 3
	_sb_tab_sel.shadow_offset = Vector2(0.0, 2.0)

	_sb_tab_idle = StyleBoxFlat.new()
	_sb_tab_idle.bg_color = Color(0.86, 0.75, 0.56, 1.0)
	_sb_tab_idle.border_color = Color(0.45, 0.29, 0.13, 1.0)
	_sb_tab_idle.set_border_width_all(2)
	_sb_tab_idle.set_corner_radius_all(5)
	_sb_tab_idle.content_margin_left = 4
	_sb_tab_idle.content_margin_right = 4

	_sb_tab_hover = StyleBoxFlat.new()
	_sb_tab_hover.bg_color = Color(0.95, 0.86, 0.68, 1.0)
	_sb_tab_hover.border_color = Color(0.88, 0.68, 0.30, 1.0)
	_sb_tab_hover.set_border_width_all(2)
	_sb_tab_hover.set_corner_radius_all(5)
	_sb_tab_hover.content_margin_left = 4
	_sb_tab_hover.content_margin_right = 4

	_sb_tab_pressed = StyleBoxFlat.new()
	_sb_tab_pressed.bg_color = Color(0.76, 0.64, 0.45, 1.0)
	_sb_tab_pressed.border_color = Color(0.45, 0.29, 0.13, 1.0)
	_sb_tab_pressed.set_border_width_all(2)
	_sb_tab_pressed.set_corner_radius_all(5)

	_sb_row_idle = StyleBoxEmpty.new()
	_sb_row_idle.content_margin_left = 4
	_sb_row_idle.content_margin_right = 4
	_sb_row_idle.content_margin_top = 0
	_sb_row_idle.content_margin_bottom = 0

	_sb_row_hover = StyleBoxFlat.new()
	_sb_row_hover.bg_color = Color(0.55, 0.38, 0.20, 0.22)
	_sb_row_hover.set_corner_radius_all(3)
	_sb_row_hover.content_margin_left = 4
	_sb_row_hover.content_margin_right = 4
	_sb_row_hover.content_margin_top = 0
	_sb_row_hover.content_margin_bottom = 0

	_sb_row_sel = StyleBoxFlat.new()
	_sb_row_sel.bg_color = Color(0.62, 0.42, 0.16, 0.22)
	_sb_row_sel.border_color = UITheme.GOLD_BORDER
	_sb_row_sel.set_border_width_all(1)
	_sb_row_sel.set_corner_radius_all(3)
	_sb_row_sel.content_margin_left = 4
	_sb_row_sel.content_margin_right = 4
	_sb_row_sel.content_margin_top = 0
	_sb_row_sel.content_margin_bottom = 0

const TAB_HIDDEN_OFFSET := 38.0

var _tabs_open_progress: float = 0.0
var _tabs_tween: Tween

func _update_tabs_visibility(progress: float) -> void:
	_tabs_open_progress = clampf(progress, 0.0, 1.0)
	var show_any := _tabs_open_progress > 0.01
	for i in range(_tab_buttons.size()):
		var btn := _tab_buttons[i]
		# Stagger right-to-left slightly so tabs emerge naturally as the cover swings open from the right.
		var stagger := float(_tab_buttons.size() - 1 - i) * 0.08
		var local_p := clampf((_tabs_open_progress - stagger) / maxf(0.001, 1.0 - 0.32), 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - local_p, 3.0)
		var target_y := TAB_Y - (6.0 if i == active_tab else 0.0)
		btn.position.y = lerpf(TAB_Y + TAB_HIDDEN_OFFSET, target_y, eased)
		btn.modulate.a = clampf(local_p * 1.4, 0.0, 1.0)
		btn.visible = show_any and local_p > 0.02
		btn.mouse_filter = Control.MOUSE_FILTER_STOP if local_p > 0.85 else Control.MOUSE_FILTER_IGNORE

func _animate_tabs_to(target: float, dur: float, delay: float = 0.0) -> void:
	if _tabs_tween and _tabs_tween.is_valid():
		_tabs_tween.kill()
	_tabs_tween = create_tween()
	_tabs_tween.set_ignore_time_scale(true)
	if delay > 0.0:
		_tabs_tween.tween_interval(delay)
	_tabs_tween.tween_method(_update_tabs_visibility, _tabs_open_progress, target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if target > 0.5 else Tween.EASE_IN)

func _build_tabs() -> void:
	for i in range(TABS.size()):
		var rect: Rect2 = TAB_RECTS[i]
		var btn := Button.new()
		btn.position = rect.position
		btn.size = rect.size
		btn.text = ""
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		btn.pressed.connect(_on_tab_pressed.bind(i))
		btn.mouse_entered.connect(_on_tab_hover.bind(i, true))
		btn.mouse_exited.connect(_on_tab_hover.bind(i, false))
		_content.add_child(btn)

		var tab_bg := TextureRect.new()
		tab_bg.name = "Ribbon"
		tab_bg.texture = TEX_BOOKMARK_TAB
		tab_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tab_bg.stretch_mode = TextureRect.STRETCH_SCALE
		tab_bg.size = rect.size
		tab_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tab_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tab_bg)

		var lbl := Label.new()
		lbl.name = "Lbl"
		lbl.text = TABS[i]
		# Center label inside the flat crimson panel below the arched top peak.
		var label_x: float = 6.0
		var label_w: float = rect.size.x - 12.0
		var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
		var fs: int = (10 if is_mob else TAB_FONT_SIZES[i])
		while fs > 6 and FONT_DISPLAY.get_string_size(TABS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > label_w - 2.0:
			fs -= 1
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.clip_text = false
		# Set the font BEFORE the size so it isn't clamped to the default font's minimum width.
		lbl.add_theme_font_override("font", FONT_DISPLAY)
		lbl.add_theme_font_size_override("font_size", fs)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.87, 0.70))
		lbl.add_theme_color_override("font_shadow_color", Color(0.18, 0.05, 0.04, 0.95))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(lbl)
		lbl.position = Vector2(label_x, 9.0)
		lbl.size = Vector2(label_w, rect.size.y - 16.0)

		_tab_buttons.append(btn)
		_tab_idle_tex.append(TEX_BOOKMARK_TAB)
	_update_tab_styles()
	_update_tabs_visibility(0.0)

func _on_tab_hover(index: int, entered: bool) -> void:
	if index == active_tab or index >= _tab_buttons.size() or _tabs_open_progress < 0.99:
		return
	var btn := _tab_buttons[index]
	var bg: TextureRect = btn.get_node_or_null("Ribbon")
	var lbl: Label = btn.get_node_or_null("Lbl")
	if bg != null:
		bg.texture = _tab_idle_tex[index]
		bg.modulate = Color(1.02, 0.96, 0.92) if entered else Color(0.76, 0.72, 0.70)
	if lbl != null:
		lbl.add_theme_color_override("font_color", Color(1.0, 0.93, 0.65) if entered else Color(0.95, 0.87, 0.70))
	btn.position.y = TAB_Y - (3.0 if entered else 0.0)

func _update_tab_styles() -> void:
	for i in range(_tab_buttons.size()):
		var btn := _tab_buttons[i]
		var sel := i == active_tab
		var lbl: Label = btn.get_node_or_null("Lbl")
		var bg: TextureRect = btn.get_node_or_null("Ribbon")
		if bg != null:
			bg.texture = _tab_idle_tex[i]
			bg.modulate = Color(1.12, 1.06, 1.02) if sel else Color(0.76, 0.72, 0.70)
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.52) if sel else Color(0.95, 0.87, 0.70))
		if _tabs_open_progress >= 0.99:
			btn.position.y = TAB_Y - (6.0 if sel else 0.0)
	# The bookmark belongs to the closed cover only; it is hidden while the book is open.
	if _bookmark != null:
		_bookmark.visible = false

func _build_close_button() -> void:
	var rect := CLOSE_RECT
	var btn := Button.new()
	btn.position = rect.position
	btn.size = rect.size
	btn.text = ""
	btn.icon = TEX_CLOSE
	btn.expand_icon = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.tooltip_text = "Close the Royal Codex (Esc)"
	btn.pivot_offset = rect.size * 0.5
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	btn.mouse_entered.connect(func(): _scale_close(btn, 1.12))
	btn.mouse_exited.connect(func(): _scale_close(btn, 1.0))
	btn.pressed.connect(close)
	_content.add_child(btn)

func _scale_close(btn: Button, target: float) -> void:
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(btn, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_tab_pressed(index: int) -> void:
	if _is_closing:
		return
	AudioManager.play("ui_click", 0.04, -5.0)
	_turn_to_tab(index)

func _turn_to_tab(index: int) -> void:
	index = clampi(index, 0, TABS.size() - 1)
	if index == active_tab and not _flip_active:
		return
	if _flip_active:
		_finish_flip()
	AudioManager.play("book_page", 0.06, -4.0)
	_pending_tab = index
	_active_swap_pending = true
	_start_flip(0.0, 1.0, 0.44)

var _active_swap_pending: bool = false

func _start_flip(from_p: float, to_p: float, dur: float) -> void:
	if _flip_tween and _flip_tween.is_valid():
		_flip_tween.kill()
	_flip_active = true
	_flip_swap_done = from_p >= 0.5
	var use_sprite_flip := _flip_overlay != null and not _flip_frames.is_empty()
	if use_sprite_flip:
		_flip.set_progress(0.0)
		_flip_overlay.visible = true
		_flip_overlay.texture = _flip_frames[0]
	else:
		_flip.set_progress(from_p)
	_flip_tween = create_tween()
	_flip_tween.set_ignore_time_scale(true)
	_flip_tween.tween_method(_on_flip_step, from_p, to_p, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_flip_tween.tween_callback(_finish_flip)

func _on_flip_step(p: float) -> void:
	if _flip_overlay != null and not _flip_frames.is_empty():
		var idx := clampi(int(p * float(_flip_frames.size() - 1)), 0, _flip_frames.size() - 1)
		_flip_overlay.texture = _flip_frames[idx]
	else:
		_flip.set_progress(p)
	if p >= 0.5 and not _flip_swap_done:
		_flip_swap_done = true
		if _active_swap_pending:
			_active_swap_pending = false
			active_tab = _pending_tab
			_update_tab_styles()
			_pages_dirty = false
			_last_rebuild_ms = Time.get_ticks_msec()
			_rebuild_pages()
			_fade_pages_in()

func _finish_flip() -> void:
	_flip_active = false
	_flip_swap_done = false
	_active_swap_pending = false
	if _flip != null:
		_flip.set_progress(0.0)
	if _flip_overlay != null:
		_flip_overlay.visible = false

func _mark_pages_dirty() -> void:
	_pages_dirty = true

func _fade_pages_in() -> void:
	for page in [_left_page, _right_page]:
		if page == null:
			continue
		page.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var tw := create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(page, "modulate:a", 1.0, 0.16)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if not visible:
		return
	# Poll data that has no signal (hand, deck, occupied slots).
	var hand_size: int = hud.hand.size() if hud != null else 0
	var deck_size: int = hud.deck.size() if hud != null else 0
	var occupied := _occupied_slots()
	if hand_size != _last_hand_size or deck_size != _last_deck_size or occupied != _last_occupied_slots:
		_last_hand_size = hand_size
		_last_deck_size = deck_size
		_last_occupied_slots = occupied
		_pages_dirty = true
	if active_tab == 2 and shop_panel != null and shop_panel.owned_relic_ids.size() != _last_relic_count:
		_pages_dirty = true
	# Cards tab never rebuilds live, to keep scroll position and input.
	if active_tab == 1:
		_pages_dirty = false
		return
	if not _pages_dirty:
		return
	var now := Time.get_ticks_msec()
	if now - _last_rebuild_ms < 120:
		return
	_last_rebuild_ms = now
	_pages_dirty = false
	_rebuild_pages()

func _load_frames() -> void:
	_open_frames.clear()
	_flip_frames.clear()
	_close_frames.clear()
	_open_frames = _load_png_sequence("res://assets/sprites/HUD/book/open/frames", "open_")
	_flip_frames = _load_png_sequence("res://assets/sprites/HUD/book/flip_forward/frames", "flip_forward_")
	_close_frames = _load_png_sequence("res://assets/sprites/HUD/book/close/frames", "close_")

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

func _play_frames(frames: Array, fps: float, on_done: Callable = Callable(), start_delay: float = 0.0) -> void:
	if frames.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	if _frame_tween and _frame_tween.is_valid():
		_frame_tween.kill()
	_frame_tween = create_tween()
	_frame_tween.set_ignore_time_scale(true)
	var tw := _frame_tween
	var step := 1.0 / fps
	for i in range(frames.size()):
		tw.tween_callback(_set_book_frame.bind(frames, i)).set_delay((step if i > 0 else 0.0) + (start_delay if i == 0 else 0.0))
	if on_done.is_valid():
		tw.tween_callback(on_done)

func _set_book_frame(frames: Array, i: int) -> void:
	if _book_bg != null and i >= 0 and i < frames.size():
		var tex: Texture2D = frames[i]
		_book_bg.texture = tex
		_update_cover_bookmark(tex)

func _update_cover_bookmark(tex: Texture2D) -> void:
	if _bookmark == null:
		return
	var key := tex.resource_path.get_file().get_basename() if tex != null else ""
	if not COVER_FRAME_ANCHORS.has(key):
		_bookmark.visible = false
		return
	var anchor: Vector2 = COVER_FRAME_ANCHORS[key]
	_bookmark.position = Vector2(
		BOOK_DISPLAY_POS.x + anchor.x * BOOK_FRAME_SCALE - _bookmark.size.x * 0.5,
		BOOK_DISPLAY_POS.y + anchor.y * BOOK_FRAME_SCALE - _bookmark.size.y * 0.5
	)
	_bookmark.visible = true

func _set_pages_visible(v: bool) -> void:
	if _left_page != null:
		_left_page.visible = v
	if _right_page != null:
		_right_page.visible = v
	if _flip != null:
		_flip.visible = v

var _is_closing: bool = false

func open_to_tab(tab_idx: int) -> void:
	active_tab = clampi(tab_idx, 0, TABS.size() - 1)
	open()

func open() -> void:
	_is_closing = false
	visible = true
	add_to_group("modal_open")
	_refresh_t = 0.0
	_last_relic_count = -1
	_pages_dirty = true
	_last_hand_size = -1
	_last_deck_size = -1
	_last_occupied_slots = -1
	_finish_flip()
	_update_tab_styles()
	# Build content but keep it hidden until the book open animation finishes.
	_rebuild_pages()
	_set_pages_visible(false)
	_update_tab_styles()
	if _bookmark != null:
		_bookmark.visible = false
	var home := _drawer_home()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = Vector2(_offscreen_x(), home.y)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_ignore_time_scale(true)
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", home, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_dim, "color", DIM_COLOR, 0.26)
	# Play the book's open animation, then reveal text.
	_set_book_frame(_open_frames, 0)
	_update_tabs_visibility(0.0)
	# Start raising the bookmark tabs once the cover begins opening (after open_05 / ~0.50s),
	# so they rise out smoothly behind the book spread as it settles open.
	var open_anim_dur := float(maxi(_open_frames.size(), 1)) / 18.0
	_animate_tabs_to(1.0, maxf(0.28, open_anim_dur * 0.52), 0.22 + open_anim_dur * 0.36)
	# Hold the closed cover (RoyalSquad title + bookmark) briefly after the slide-in
	# so the cover is readable before the pages start to open.
	_play_frames(_open_frames, 18.0, func():
		_set_book_frame(_open_frames, _open_frames.size() - 1)
		_set_pages_visible(true)
		_fade_pages_in()
		_update_tabs_visibility(1.0)
		_update_tab_styles()
	, 0.22)
	AudioManager.play("book_handle", 0.05, -3.0)
	codex_opened.emit()

func close() -> void:
	if not visible or _is_closing:
		return
	_is_closing = true
	_set_pages_visible(false)
	if _flip_overlay != null:
		_flip_overlay.visible = false
	if _bookmark != null:
		_bookmark.visible = false
	_set_book_frame(_close_frames, 0)
	# Tuck the bookmark tabs smoothly back down into the top edge as the book closes.
	var close_anim_dur := float(maxi(_close_frames.size(), 1)) / 18.0
	_animate_tabs_to(0.0, maxf(0.18, close_anim_dur * 0.45), 0.0)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = null
	# Play the close frame sequence first; hide only after it finishes.
	_play_frames(_close_frames, 18.0, func():
		if _slide_tween and _slide_tween.is_valid():
			_slide_tween.kill()
		_slide_tween = create_tween()
		_slide_tween.set_ignore_time_scale(true)
		_slide_tween.set_parallel(true)
		_slide_tween.tween_property(_content, "position", Vector2(_offscreen_x(), _drawer_home().y), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_slide_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.2)
		_slide_tween.chain().tween_callback(func():
			_is_closing = false
			visible = false
			remove_from_group("modal_open")
			_finish_flip()
			AudioManager.play("book_handle", 0.04, -4.0)
			codex_closed.emit()
		)
	)

# ---------- Page building ----------

func _clear_page(page: Control) -> void:
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()

func _rebuild_pages() -> void:
	if _left_page == null or _right_page == null:
		return
	_clear_page(_left_page)
	_clear_page(_right_page)
	if shop_panel != null:
		_last_relic_count = shop_panel.owned_relic_ids.size()
	match active_tab:
		0: _build_profile()
		1: _build_cards()
		2: _build_relics()
		3: _build_statistics()
		4: _build_records()
	# Page footer with tab name and index.
	for pg in [_left_page, _right_page]:
		var foot := _make_label(pg, "%s  ·  %d / %d" % [TABS[active_tab], active_tab + 1, TABS.size()], Vector2(0.0, pg.size.y - 15.0), Vector2(pg.size.x, 13.0), 7, COLOR_DIM, true, HORIZONTAL_ALIGNMENT_CENTER)
		foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _make_label(parent: Control, text: String, px: Vector2, sz: Vector2, font_size: int, color: Color, pixel: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", FONT_DISPLAY if pixel else FONT_PIXEL)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	parent.add_child(l)
	l.position = px
	l.size = sz
	# Wrapped labels clamp their height to the tall "zero width" minimum on the
	# first size set. Re-apply the size once the label has re-measured its text.
	if wrap:
		l.call_deferred("set_size", sz)
	return l

func _make_icon(parent: Control, tex: Texture2D, px: Vector2, sz: float) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = tex
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = px
	icon.size = Vector2(sz, sz)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	return icon

func _heading(page: Control, text: String, arcane: bool = false) -> void:
	var head_col := COLOR_HEADING_ARCANE if arcane else COLOR_HEADING
	var l := _make_label(page, text, Vector2(0, 6), Vector2(page.size.x, 22), 14, head_col, true, HORIZONTAL_ALIGNMENT_CENTER)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var orn := TextureRect.new()
	if arcane:
		orn.texture = preload("res://assets/sprites/ui/codex_flourish.png")
		orn.position = Vector2(page.size.x * 0.5 - FLOURISH_W * 0.5, 26.0)
		orn.size = Vector2(FLOURISH_W, 34.0)
	else:
		orn.texture = TEX_DIVIDER
		orn.position = Vector2(page.size.x * 0.5 - 92.0, 31.0)
		orn.size = Vector2(184.0, 14.0)
		orn.modulate = Color(0.68, 0.50, 0.28, 0.92)
	orn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	orn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	orn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(orn)

func _seal(page: Control, y: float, sz: float = 54.0) -> float:
	_make_icon(page, TEX_SEAL, Vector2(page.size.x * 0.5 - sz * 0.5, y), sz)
	return y + sz

func _hint(page: Control, text: String, y: float = 70.0) -> void:
	# Parchment slip from hud_assets.png behind empty-state hints.
	# Wide and tall enough that the hint text never spills past the slip.
	var pw := page.size.x * 0.94
	var max_h: float = page.size.y - y - 24.0
	var ph := clampf(pw * 0.68, 62.0, maxf(62.0, max_h))
	var px := (page.size.x - pw) * 0.5
	var py := y - 2.0
	var slip := TextureRect.new()
	slip.texture = UITheme.make_hd_parchment_texture(int(pw), int(ph), false)
	slip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slip.stretch_mode = TextureRect.STRETCH_SCALE
	slip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	slip.position = Vector2(px, py)
	slip.size = Vector2(pw, ph)
	slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(slip)
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var l := _make_label(page, text, Vector2(px + 10.0, py + 8.0), Vector2(pw - 20.0, ph - 16.0), 10 if is_mob else 8, COLOR_BODY, false, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("line_spacing", 3)

func _style_scrollbar(sc: ScrollContainer) -> void:
	UITheme.style_scrollbar(sc)

func _stat_rows(page: Control, rows: Array, start_y: float = CONTENT_TOP, row_h: float = 21.0, font_size: int = 11, value_w: float = 100.0, icons: Array = []) -> float:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var actual_fs := font_size + (1 if is_mob else 0)
	var y := start_y
	var vx := page.size.x - value_w - 6.0
	for i in range(rows.size()):
		var r = rows[i]
		if i % 2 == 1:
			var band := ColorRect.new()
			band.color = Color(0.45, 0.30, 0.14, 0.06)
			band.position = Vector2(2, y - 1.0)
			band.size = Vector2(page.size.x - 4, row_h + 1.0)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			page.add_child(band)
		var label_x := 6.0
		if i < icons.size() and icons[i] != null:
			_make_icon(page, icons[i], Vector2(4, y + maxf(0.0, (row_h - 18.0) * 0.5)), 18.0)
			label_x = 26.0
		_make_label(page, str(r[0]), Vector2(label_x, y), Vector2(maxf(vx - label_x - 4.0, 20.0), row_h), actual_fs, COLOR_BODY)
		_make_label(page, str(r[1]), Vector2(vx, y), Vector2(value_w, row_h), actual_fs, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
		y += row_h
	return y

func _divider(page: Control, y: float) -> void:
	var orn := TextureRect.new()
	orn.texture = TEX_DIVIDER
	orn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	orn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	orn.position = Vector2(10, y - 8)
	orn.size = Vector2(page.size.x - 20, 18)
	orn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(orn)

func _current_wave() -> int:
	if wave_spawner == null:
		return 1
	if wave_spawner.is_wave_active:
		return maxi(1, wave_spawner.current_wave)
	if wave_spawner.has_method("is_endless_mode") and bool(wave_spawner.is_endless_mode()):
		return maxi(1, wave_spawner.current_wave + (0 if wave_spawner.is_wave_active else 1))
	return clampi(wave_spawner.current_wave + 1, 1, maxi(1, wave_spawner.max_waves))

func _occupied_slots() -> int:
	var n := 0
	if board_manager != null:
		for c in board_manager.slot_cards:
			if c != null:
				n += 1
	return n

func _owned_relics() -> Array:
	var out: Array = []
	if shop_panel == null:
		return out
	for entry in relics:
		if shop_panel.owned_relic_ids.has(str(entry.get("id", ""))):
			out.append(entry)
	return out

func _build_profile() -> void:
	var hand_count: int = hud.hand.size() if hud != null else 0
	var hand_max: int = hud._get_max_hand_size() if (hud != null and hud.has_method("_get_max_hand_size")) else (hud.MAX_HAND_SIZE if hud != null else 5)
	var deck_count: int = hud.deck.size() if hud != null else 0
	var phase := "COMBAT" if (wave_spawner != null and wave_spawner.is_wave_active) else "PREP"
	var wave_max: int = wave_spawner.max_waves if wave_spawner != null else 0
	var is_endless := wave_spawner != null and wave_spawner.has_method("is_endless_mode") and bool(wave_spawner.is_endless_mode())
	var wave_text := ("%d (INFINITY)" % _current_wave()) if is_endless else ("%d / %d" % [_current_wave(), wave_max])
	var stamina_cur: int = roundi(board_manager.squad_stamina) if board_manager != null else 100
	var stamina_max: int = roundi(board_manager.max_squad_stamina) if board_manager != null else 100
	_heading(_left_page, "COMMANDER")
	var ai_lvl: int = int(shop_panel.get("drl_relic_level")) if shop_panel != null and shop_panel.get("drl_relic_level") != null else 0
	var ai_var: String = str(board_manager.get_drl_policy_variant()).to_upper() if board_manager != null and board_manager.has_method("get_drl_policy_variant") else "200K"
	_stat_rows(_left_page, [
		["WAVE", wave_text],
		["PHASE", phase],
		["GOLD", str(wave_spawner.chips if wave_spawner != null else 0)],
		["STAMINA", "%d / %d" % [stamina_cur, stamina_max]],
		["UNITS", "%d / %d" % [_occupied_slots(), board_manager.get_max_deployed_units() if board_manager != null and board_manager.has_method("get_max_deployed_units") else 6]],
		["HAND", "%d / %d" % [hand_count, hand_max]],
		["DECK", str(deck_count)],
		["RELICS", "%d / %d" % [_owned_relics().size(), relics.size()]],
		["AI DOCTRINE", "LV.%d (%s)" % [ai_lvl, ai_var]],
	], 64.0, 21.0, 11, 106.0)

	_heading(_right_page, "SQUAD")
	var any := false
	if board_manager != null:
		var squad_sc := ScrollContainer.new()
		squad_sc.position = Vector2(4.0, 62.0)
		squad_sc.size = Vector2(_right_page.size.x - 8.0, _right_page.size.y - 84.0)
		squad_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		squad_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		_right_page.add_child(squad_sc)
		_style_scrollbar(squad_sc)

		var squad_vb := VBoxContainer.new()
		squad_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		squad_vb.add_theme_constant_override("separation", 2)
		squad_sc.add_child(squad_vb)

		var row_w := _right_page.size.x - 22.0
		for i in range(board_manager.slot_cards.size()):
			var c: CardData = board_manager.slot_cards[i]
			if c == null:
				continue
			any = true
			var row := Control.new()
			row.custom_minimum_size = Vector2(row_w, 22.0)
			squad_vb.add_child(row)
			if not c.is_joker and _suit_tex.has(c.suit):
				_make_icon(row, _suit_tex[c.suit], Vector2(4, 3), 16.0)
			var txt := c.card_name.to_upper() if c.is_joker else "%s  %s" % [c.get_rank_label(), c.card_name.to_upper()]
			var name_l := _make_label(row, txt, Vector2(26, 1), Vector2(row_w - 68.0, 20), 11, COLOR_BODY)
			name_l.clip_text = true
			var tier_col := COLOR_VALUE if c.evolution_tier <= 1 else COLOR_GOOD
			_make_label(row, "T%d" % c.evolution_tier, Vector2(row_w - 38.0, 1), Vector2(36, 20), 10, tier_col, false, HORIZONTAL_ALIGNMENT_RIGHT)
		if not any:
			squad_sc.queue_free()
	if not any:
		_seal(_right_page, 88.0, 56.0)
		_hint(_right_page, "No units placed yet.\nPlay cards from your\nhand to form a poker\nhand.", 154.0)

func _build_cards() -> void:
	var counts := {
		CardData.Suit.SPADE: 0,
		CardData.Suit.HEART: 0,
		CardData.Suit.CLUB: 0,
		CardData.Suit.DIAMOND: 0,
	}
	var jokers := 0
	var total := 0
	var all_cards: Array = []
	if hud != null:
		all_cards.append_array(hud.deck)
		all_cards.append_array(hud.hand)
	if board_manager != null:
		for c in board_manager.slot_cards:
			if c != null:
				all_cards.append(c)
	for c in all_cards:
		if c == null:
			continue
		total += 1
		if c.is_joker:
			jokers += 1
		elif counts.has(c.suit):
			counts[c.suit] += 1

	_heading(_left_page, "THE DECK")
	var y := 64.0
	for row in SUIT_ROWS:
		if _suit_tex.has(row["suit"]):
			_make_icon(_left_page, _suit_tex[row["suit"]], Vector2(8, y + 2), 16.0)
		_make_label(_left_page, "%s (%s)" % [row["faction"], _suit_name(row["suit"])], Vector2(30, y), Vector2(_left_page.size.x - 30 - 42, 22), 10, COLOR_BODY)
		_make_label(_left_page, "x%d" % counts[row["suit"]], Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 23.0
	_divider(_left_page, y + 3.0)
	y += 10.0
	if _suit_tex.has(-1):
		_make_icon(_left_page, _suit_tex[-1], Vector2(8, y + 2), 16.0)
	_make_label(_left_page, "JOKERS", Vector2(30, y), Vector2(160, 22), 11, COLOR_BODY)
	_make_label(_left_page, "x%d" % jokers, Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
	y += 23.0
	_make_label(_left_page, "TOTAL CARDS", Vector2(8, y), Vector2(180, 22), 11, COLOR_BODY)
	_make_label(_left_page, "x%d" % total, Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)

	_heading(_right_page, "CARD COLLECTION")
	var discovered: Array = hud.discovered_cards if (hud != null and hud.get("discovered_cards") != null) else []

	# Build the full 54-card pool (4 suits x Ace/2..10/J/Q/K + 2 Jokers).
	var suit_names := {CardData.Suit.SPADE: "Footpad", CardData.Suit.HEART: "Herbalist Monk", CardData.Suit.CLUB: "Militia Woodsman", CardData.Suit.DIAMOND: "Village Hunter"}
	var rank_order := [14, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]
	var pool: Array = []
	for suit in suit_names.keys():
		for rank in rank_order:
			var c := CardData.new()
			c.suit = suit
			c.rank = rank
			c.card_name = suit_names[suit]
			pool.append(c)
	for jn in ["Sun Joker", "Moon Joker"]:
		var j := CardData.new()
		j.is_joker = true
		j.rank = 14
		j.card_name = jn
		pool.append(j)

	# Discovered counter on a small bar from hud_assets.png (below the heading flourish).
	var found_count := 0
	for c in pool:
		var cid0: String = str(hud._card_id(c)) if (hud != null and hud.has_method("_card_id")) else ""
		if discovered.has(cid0):
			found_count += 1
	var bar := TextureRect.new()
	bar.texture = TEX_BAR_SMALL
	bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar.stretch_mode = TextureRect.STRETCH_SCALE
	bar.position = Vector2(_right_page.size.x * 0.5 - 86.0, 64.0)
	bar.size = Vector2(172.0, 22.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_page.add_child(bar)
	var bar_lbl := _make_label(_right_page, "DISCOVERED  %d / %d" % [found_count, pool.size()], bar.position, bar.size, 8, Color(0.98, 0.92, 0.74), true, HORIZONTAL_ALIGNMENT_CENTER)
	bar_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	# Scrollable 6-column grid inside the ~231px right parchment page for all 54 cards.
	var slot_w := 33.0
	var slot_h := 41.0
	var h_sep := 3
	var v_sep := 4
	var grid_w := slot_w * 6.0 + float(h_sep) * 5.0
	var sc := ScrollContainer.new()
	sc.position = Vector2(floorf((_right_page.size.x - (grid_w + 14.0)) * 0.5), 90.0)
	sc.size = Vector2(grid_w + 14.0, _right_page.size.y - 110.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_right_page.add_child(sc)
	_style_scrollbar(sc)

	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", h_sep)
	grid.add_theme_constant_override("v_separation", v_sep)
	sc.add_child(grid)

	for c in pool:
		var cid := ""
		if hud != null and hud.has_method("_card_id"):
			cid = hud._card_id(c)
		var found := discovered.has(cid)
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		var ssb := StyleBoxFlat.new()
		ssb.bg_color = UITheme.OAK_MID if found else UITheme.OAK_MUTED
		ssb.border_color = UITheme.GOLD_BORDER if found else UITheme.BRONZE_MUTED
		ssb.set_border_width_all(1)
		ssb.set_corner_radius_all(3)
		slot.add_theme_stylebox_override("panel", ssb)
		grid.add_child(slot)

		if found:
			var tex: Texture2D = null
			if hud != null and hud.has_method("_get_card_texture"):
				tex = hud._get_card_texture(c)
			if tex != null:
				var tr := TextureRect.new()
				tr.texture = tex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.position = Vector2(2, 2)
				tr.size = Vector2(slot_w - 4.0, slot_h - 14.0)
				tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot.add_child(tr)
			if c.is_joker and ResourceLoader.exists("res://assets/sprites/ui/cards/jokerSym.png"):
				var j_ico := TextureRect.new()
				j_ico.texture = load("res://assets/sprites/ui/cards/jokerSym.png") as Texture2D
				j_ico.position = Vector2((slot_w - 11.0) * 0.5, slot_h - 12.0)
				j_ico.size = Vector2(11.0, 11.0)
				j_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				j_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				j_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				j_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot.add_child(j_ico)
			else:
				var lbl := Label.new()
				lbl.text = c.get_rank_label()
				lbl.position = Vector2(1, slot_h - 12.0)
				lbl.size = Vector2(slot_w - 2.0, 11.0)
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.add_theme_font_override("font", FONT_DISPLAY)
				lbl.add_theme_font_size_override("font_size", 9 if (GameConfig != null and GameConfig.is_mobile_layout()) else 7)
				lbl.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75))
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot.add_child(lbl)
		else:
			var back := TextureRect.new()
			back.texture = TEX_CARD_BACK
			back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			back.position = Vector2(3, 3)
			back.size = Vector2(slot_w - 6.0, slot_h - 6.0)
			back.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(back)
			var q := Label.new()
			q.text = "?"
			q.position = Vector2(0, 0)
			q.size = Vector2(slot_w, slot_h)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			q.add_theme_font_override("font", FONT_DISPLAY)
			q.add_theme_font_size_override("font_size", 11)
			q.add_theme_color_override("font_color", Color(0.90, 0.80, 0.58))
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(q)

func _suit_name(suit: int) -> String:
	match suit:
		CardData.Suit.SPADE: return "SPADE"
		CardData.Suit.HEART: return "HEART"
		CardData.Suit.CLUB: return "CLUB"
		CardData.Suit.DIAMOND: return "DIAMOND"
	return ""

func _build_relics() -> void:
	var owned := _owned_relics()
	_heading(_left_page, "RELICS OWNED  %d / %d" % [owned.size(), relics.size()])
	if owned.is_empty():
		_seal(_left_page, 74.0, 56.0)
		_hint(_left_page, "No relics yet.\nVisit the merchant\nduring Prep to buy\nyour first relic.", 140.0)
	else:
		if selected_relic_id == "" or not _owned_relics().any(func(e): return str(e.get("id", "")) == selected_relic_id):
			selected_relic_id = str(owned[0].get("id", ""))
		# Scrollable single-column compact list supporting all vault/run relics cleanly above the footer.
		var rel_sc := ScrollContainer.new()
		rel_sc.position = Vector2(3.0, 61.0)
		rel_sc.size = Vector2(_left_page.size.x - 6.0, _left_page.size.y - 82.0)
		rel_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		rel_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		_left_page.add_child(rel_sc)
		_style_scrollbar(rel_sc)

		var grid := GridContainer.new()
		grid.columns = 1
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 0)
		grid.add_theme_constant_override("v_separation", 1)
		rel_sc.add_child(grid)
		var cell_w := _left_page.size.x - 20.0
		for entry in owned:
			var id := str(entry.get("id", ""))
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(cell_w, 17)
			btn.focus_mode = Control.FOCUS_NONE
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.clip_text = true
			btn.text = " " + str(entry.get("name", ""))
			btn.expand_icon = true
			btn.add_theme_constant_override("icon_max_width", 16)
			var file := str(entry.get("file", ""))
			if file != "":
				if file.begins_with("card:"):
					btn.icon = CardArt.load_icon_spec(file)
				else:
					var icon_path := file if file.begins_with("res://") else RELIC_DIR + file
					btn.icon = load(icon_path) as Texture2D
			btn.add_theme_font_override("font", FONT_PIXEL)
			btn.add_theme_font_size_override("font_size", 9 if (GameConfig != null and GameConfig.is_mobile_layout()) else 8)
			btn.add_theme_color_override("font_color", COLOR_HEADING if id == selected_relic_id else COLOR_BODY)
			btn.add_theme_color_override("font_hover_color", COLOR_HEADING)
			btn.add_theme_color_override("font_pressed_color", COLOR_HEADING)
			btn.add_theme_stylebox_override("normal", _sb_row_sel if id == selected_relic_id else _sb_row_idle)
			btn.add_theme_stylebox_override("hover", _sb_row_sel if id == selected_relic_id else _sb_row_hover)
			btn.add_theme_stylebox_override("pressed", _sb_row_sel)
			btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			btn.pressed.connect(_on_relic_row_pressed.bind(id))
			grid.add_child(btn)

	_heading(_right_page, "RELIC LORE", false)
	var sel: Dictionary = {}
	for entry in owned:
		if str(entry.get("id", "")) == selected_relic_id:
			sel = entry
			break
	if sel.is_empty():
		_seal(_right_page, 88.0, 56.0)
		_hint(_right_page, "Select a relic on the\nleft page to read its power.", 154.0)
		return
	var file_sel := str(sel.get("file", ""))
	var icon_y := 62.0
	if file_sel != "":
		# Relic art only, centered on the right page (no card border frame).
		var tex: Texture2D = null
		if file_sel.begins_with("card:"):
			tex = CardArt.load_icon_spec(file_sel)
		else:
			var icon_path_sel := file_sel if file_sel.begins_with("res://") else RELIC_DIR + file_sel
			tex = load(icon_path_sel) as Texture2D
		if tex != null:
			_make_icon(_right_page, tex, Vector2(_right_page.size.x * 0.5 - 28.0, icon_y), 56.0)
		icon_y += 60.0
	else:
		icon_y += 8.0
	var rel_title := _make_label(_right_page, str(sel.get("name", "")).to_upper(), Vector2(4, icon_y), Vector2(_right_page.size.x - 8, 18), 11, COLOR_VALUE, true, HORIZONTAL_ALIGNMENT_CENTER, false)
	rel_title.clip_text = true
	# Parchment panel from hud_assets.png behind the lore text, sized cleanly with scroll overflow support.
	var pw := _right_page.size.x * 0.92
	var px := (_right_page.size.x - pw) * 0.5
	var py := icon_y + 22.0
	var ph := minf(pw / 1.9, _right_page.size.y - 22.0 - py)
	ph = maxf(ph, 70.0)
	var paper := TextureRect.new()
	paper.texture = UITheme.make_hd_parchment_texture(int(pw), int(ph), false)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	paper.position = Vector2(px, py)
	paper.size = Vector2(pw, ph)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_page.add_child(paper)
	var desc_sc := ScrollContainer.new()
	desc_sc.position = Vector2(px + 10.0, py + 6.0)
	desc_sc.size = Vector2(pw - 20.0, ph - 12.0)
	desc_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	desc_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_right_page.add_child(desc_sc)
	_style_scrollbar(desc_sc)

	var desc := Label.new()
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(pw - 32.0, ph - 16.0)
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_override("font", FONT_PIXEL)
	desc.add_theme_font_size_override("font_size", 10 if (GameConfig != null and GameConfig.is_mobile_layout()) else 8)
	desc.add_theme_color_override("font_color", COLOR_BODY)
	desc.add_theme_constant_override("line_spacing", 3)
	desc.text = str(sel.get("desc", ""))
	desc_sc.add_child(desc)

func _on_relic_row_pressed(id: String) -> void:
	selected_relic_id = id
	AudioManager.play("ui_click", 0.04, -5.0)
	_rebuild_pages()
	_fade_pages_in()

func _build_statistics() -> void:
	var s: Dictionary = hud.codex_stats if hud != null else {}
	var best := str(s.get("best_hand", "No Hand"))
	_heading(_left_page, "BATTLE STATS")
	_stat_rows(_left_page, [
		["WAVES CLEARED", str(int(s.get("waves_cleared", 0)))],
		["UNITS PLACED", str(int(s.get("units_summoned", 0)))],
		["ROYAL FUSIONS", str(int(s.get("fusions", 0)))],
		["CARDS DRAWN", str(int(s.get("cards_drawn", 0)))],
		["CARDS SOLD", str(int(s.get("cards_sold", 0)))],
		["PEAK GOLD", str(int(s.get("gold_peak", 0)))],
		["RELICS OWNED", "%d / %d" % [_owned_relics().size(), relics.size()]],
		["UNITS IN PLAY", "%d / %d" % [_occupied_slots(), board_manager.get_max_deployed_units() if board_manager != null and board_manager.has_method("get_max_deployed_units") else 6]],
	], 64.0, 22.0, 10, 104.0, [RES_SKULL, RES_SWORDS, RES_ANVIL, RES_CARDS, RES_COINS, RES_BAG, RES_POTION, RES_SHIELD])

	_heading(_right_page, "RECORD")
	var hand_counts: Dictionary = s.get("hand_counts", {})
	var fav := "-"
	var fav_n := 0
	for k in hand_counts.keys():
		if int(hand_counts[k]) > fav_n:
			fav_n = int(hand_counts[k])
			fav = str(k)
	var stamina_cur: int = roundi(board_manager.squad_stamina) if board_manager != null else 100
	var stamina_max: int = roundi(board_manager.max_squad_stamina) if board_manager != null else 100
	_stat_rows(_right_page, [
		["BEST HAND", best],
		["TOP HAND", fav if fav_n > 0 else "-"],
		["FUSIONS", str(int(s.get("fusions", 0)))],
		["WAVE", ("%d (INFINITY)" % _current_wave()) if (wave_spawner != null and wave_spawner.has_method("is_endless_mode") and bool(wave_spawner.is_endless_mode())) else ("%d / %d" % [_current_wave(), wave_spawner.max_waves if wave_spawner != null else 0])],
		["GOLD", str(wave_spawner.chips if wave_spawner != null else 0)],
		["STAMINA", "%d / %d" % [stamina_cur, stamina_max]],
	], 64.0, 22.0, 10, 136.0)
	_hint(_right_page, "Stats count everything\nsince this run started.", 208.0)

func _build_records() -> void:
	var s: Dictionary = hud.codex_stats if hud != null else {}
	var hand_counts: Dictionary = s.get("hand_counts", {})
	_heading(_left_page, "FUSED HANDS")
	var rec_sc := ScrollContainer.new()
	rec_sc.position = Vector2(2.0, 60.0)
	rec_sc.size = Vector2(_left_page.size.x - 4.0, _left_page.size.y - 114.0)
	rec_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rec_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_left_page.add_child(rec_sc)
	_style_scrollbar(rec_sc)

	var rec_vb := VBoxContainer.new()
	rec_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rec_vb.add_theme_constant_override("separation", 1)
	rec_sc.add_child(rec_vb)

	var total := 0
	var row_w := _left_page.size.x - 18.0
	for i in range(RECORD_HANDS.size()):
		var hand_name: String = RECORD_HANDS[i]
		var n := int(hand_counts.get(hand_name, 0))
		total += n
		var r_ctrl := Control.new()
		r_ctrl.custom_minimum_size = Vector2(row_w, 17.5)
		rec_vb.add_child(r_ctrl)
		if i % 2 == 1:
			var band := ColorRect.new()
			band.color = Color(0.45, 0.30, 0.14, 0.06)
			band.position = Vector2(0.0, 0.0)
			band.size = Vector2(row_w, 17.5)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r_ctrl.add_child(band)
		var hl := _make_label(r_ctrl, hand_name, Vector2(4, 0), Vector2(row_w - 50.0, 17), 9, COLOR_BODY if n == 0 else COLOR_VALUE)
		hl.clip_text = true
		_make_label(r_ctrl, "x%d" % n, Vector2(row_w - 46.0, 0), Vector2(42, 17), 9, COLOR_DIM if n == 0 else COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)
	var foot_y := _left_page.size.y - 46.0
	_divider(_left_page, foot_y)
	_make_label(_left_page, "TOTAL FUSIONS", Vector2(6, foot_y + 5.0), Vector2(170, 17), 10, COLOR_BODY)
	_make_label(_left_page, "x%d" % total, Vector2(_left_page.size.x - 52, foot_y + 5.0), Vector2(46, 17), 10, COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)

	_heading(_right_page, "BEST HAND", true)
	var best := str(s.get("best_hand", "No Hand"))
	_make_icon(_right_page, preload("res://assets/sprites/ui/codex_sheet/shield.png"), Vector2(_right_page.size.x * 0.5 - 18.0, 64.0), 36.0)
	var best_lbl := _make_label(_right_page, best, Vector2(6, 102), Vector2(_right_page.size.x - 12.0, 32), 12, COLOR_HEADING, true, HORIZONTAL_ALIGNMENT_CENTER, true)
	best_lbl.clip_text = true
	_make_label(_right_page, "Best hand seen on\nyour board.", Vector2(10, 136), Vector2(_right_page.size.x - 20, 36), 9, COLOR_DIM, false, HORIZONTAL_ALIGNMENT_CENTER, true)
	_hint(_right_page, "Fuse a poker hand\nbetween waves to raise\nits tier and record it\nhere.", 178.0)
