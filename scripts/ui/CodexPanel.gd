# res://scripts/ui/CodexPanel.gd
extends Control

signal codex_opened
signal codex_closed

const TEX_BOOK := preload("res://assets/sprites/ui/royal_codex_book.png")
const TEX_CLOSE := preload("res://assets/sprites/ui/codex_close.png")
const TEX_LEAF := preload("res://assets/sprites/ui/codex_leaf.png")
const FONT_PIXEL := preload("res://assets/fonts/medieval-pixel.ttf")
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"

# Book art is a 998x519 cutout of the open royal codex (frame, lanterns, candles removed).
const BOOK_NATIVE := Vector2(998.0, 519.0)
const BOOK_SCALE := 0.7595
const BOOK_SIZE := Vector2(758.0, 394.0)
const BOOK_Y := 34.0
const DRAWER_SIZE := Vector2(758.0, 428.0)
const DRAWER_HOME := Vector2(202.0, 56.0)
const SLIDE_DISTANCE := 838.0
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.72)

const TABS := ["PROFILE", "CARDS", "RELICS", "STATISTICS", "POKER RECORDS"]
# Tab button rects, in book pixel space (before scale).
const TAB_BOOK_RECTS := [
	Rect2(83.0, 7.0, 150.5, 80.5),
	Rect2(252.75, 12.5, 161.0, 61.25),
	Rect2(419.0, 12.5, 154.0, 61.25),
	Rect2(580.0, 12.5, 159.25, 61.25),
	Rect2(749.75, 12.5, 154.0, 63.0),
]
const TAB_FONT_SIZES := [14, 13, 13, 12, 11]
const LEFT_PAGE_BOOK := Rect2(65.5, 114.0, 396.0, 322.0)
const RIGHT_PAGE_BOOK := Rect2(520.5, 114.0, 392.0, 322.0)
const LEAF_BOOK := Rect2(47.0, 90.0, 897.0, 350.0)
const SPINE_BOOK_X := 500.0
const CLOSE_BOOK := Rect2(924.0, 2.0, 58.0, 58.0)

const COLOR_HEADING := Color(0.30, 0.14, 0.42)
const COLOR_BODY := Color(0.24, 0.15, 0.08)
const COLOR_VALUE := Color(0.42, 0.16, 0.10)
const COLOR_DIM := Color(0.48, 0.38, 0.28)
const COLOR_GOOD := Color(0.16, 0.38, 0.16)
const COLOR_GOLD := Color(1.0, 0.86, 0.45)

const SUIT_ROWS := [
	{"suit": CardData.Suit.SPADE, "faction": "WYVERN", "role": "Assassin", "skill": "Shadow Blink"},
	{"suit": CardData.Suit.HEART, "faction": "PHOENIX", "role": "Medic", "skill": "Solar Pulse"},
	{"suit": CardData.Suit.CLUB, "faction": "GOLEM", "role": "Bruiser", "skill": "Seismic Slam"},
	{"suit": CardData.Suit.DIAMOND, "faction": "ARCHER", "role": "Marksman", "skill": "Piercing Volley"},
]
const RECORD_HANDS := [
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

var hud: CanvasLayer
var wave_spawner: WaveSpawner
var board_manager: ArenaBoardManager
var shop_panel: Control
var relics: Array = []

var active_tab: int = 0
var selected_relic_id: String = ""
var _last_relic_count: int = -1

var _content: Control
var _dim: ColorRect
var _left_page: Control
var _right_page: Control
var _flip: FlipLeaf
var _tab_buttons: Array[Button] = []
var _slide_tween: Tween
var _flip_tween: Tween
var _flip_active: bool = false
var _flip_swap_done: bool = false
var _pending_tab: int = 0
var _refresh_t: float = 0.0

var _suit_tex := {}
var _sb_tab_sel: StyleBoxFlat
var _sb_tab_idle: StyleBoxFlat
var _sb_tab_hover: StyleBoxFlat
var _sb_tab_pressed: StyleBoxFlat
var _sb_row_idle: StyleBox
var _sb_row_hover: StyleBoxFlat
var _sb_row_sel: StyleBoxFlat

func _bp(x: float, y: float) -> Vector2:
	return Vector2(x * BOOK_SCALE, y * BOOK_SCALE + BOOK_Y)

func _br(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(x * BOOK_SCALE, y * BOOK_SCALE + BOOK_Y, w * BOOK_SCALE, h * BOOK_SCALE)

func setup(hud_node: CanvasLayer, spawner: WaveSpawner, board: ArenaBoardManager, shop: Control, relic_list: Array) -> void:
	hud = hud_node
	wave_spawner = spawner
	board_manager = board
	shop_panel = shop
	relics = relic_list

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 115
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_suit_tex = {
		CardData.Suit.SPADE: preload("res://assets/sprites/ui/suit_spade.png"),
		CardData.Suit.HEART: preload("res://assets/sprites/ui/suit_heart.png"),
		CardData.Suit.CLUB: preload("res://assets/sprites/ui/suit_club.png"),
		CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/suit_diamond.png"),
	}
	_build_styles()

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(_dim)

	_content = Control.new()
	_content.size = DRAWER_SIZE
	_content.position = Vector2(DRAWER_HOME.x + SLIDE_DISTANCE, DRAWER_HOME.y)
	_content.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_content)

	var bg := TextureRect.new()
	bg.texture = TEX_BOOK
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2(0.0, BOOK_Y)
	bg.size = BOOK_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bg)

	_left_page = _make_page(_br(LEFT_PAGE_BOOK.position.x, LEFT_PAGE_BOOK.position.y, LEFT_PAGE_BOOK.size.x, LEFT_PAGE_BOOK.size.y))
	_right_page = _make_page(_br(RIGHT_PAGE_BOOK.position.x, RIGHT_PAGE_BOOK.position.y, RIGHT_PAGE_BOOK.size.x, RIGHT_PAGE_BOOK.size.y))

	_build_leaf()
	_build_title()
	_build_tabs()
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
	_flip.tex = TEX_LEAF
	_flip.position = _bp(LEAF_BOOK.position.x, LEAF_BOOK.position.y)
	_flip.size = Vector2(LEAF_BOOK.size.x * BOOK_SCALE, LEAF_BOOK.size.y * BOOK_SCALE)
	_flip.spine_x = (SPINE_BOOK_X - LEAF_BOOK.position.x) * BOOK_SCALE
	_flip.left_w = _flip.spine_x
	_flip.right_w = _flip.size.x - _flip.spine_x
	_content.add_child(_flip)

func _build_title() -> void:
	var ribbon := Panel.new()
	var w := 236.0
	var h := 32.0
	ribbon.position = Vector2(DRAWER_SIZE.x * 0.5 - w * 0.5, 2.0)
	ribbon.size = Vector2(w, h)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.29, 0.15, 0.46, 1.0)
	sb.border_color = Color(0.96, 0.80, 0.40, 1.0)
	sb.set_border_width_all(2)
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 2.0)
	ribbon.add_theme_stylebox_override("panel", sb)
	_content.add_child(ribbon)

	# Small swallow-tail ends behind the ribbon.
	for side in [-1.0, 1.0]:
		var tail := Panel.new()
		tail.size = Vector2(22.0, 22.0)
		tail.position = Vector2(DRAWER_SIZE.x * 0.5 + side * (w * 0.5 + 6.0) - 11.0, 8.0)
		tail.rotation = PI * 0.25
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = Color(0.22, 0.11, 0.36, 1.0)
		tsb.border_color = Color(0.96, 0.80, 0.40, 1.0)
		tsb.set_border_width_all(2)
		tsb.set_corner_radius_all(2)
		tail.add_theme_stylebox_override("panel", tsb)
		tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(tail)
		_content.move_child(tail, ribbon.get_index())

	var lbl := Label.new()
	lbl.name = "TitleLbl"
	lbl.text = "ROYAL CODEX"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL)
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", COLOR_GOLD)
	lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.05, 0.22))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(lbl)
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	_sb_row_sel.bg_color = Color(0.45, 0.25, 0.60, 0.24)
	_sb_row_sel.border_color = Color(0.72, 0.55, 0.20, 0.95)
	_sb_row_sel.set_border_width_all(1)
	_sb_row_sel.set_corner_radius_all(3)
	_sb_row_sel.content_margin_left = 4
	_sb_row_sel.content_margin_right = 4
	_sb_row_sel.content_margin_top = 0
	_sb_row_sel.content_margin_bottom = 0

func _build_tabs() -> void:
	for i in range(TABS.size()):
		var brect: Rect2 = TAB_BOOK_RECTS[i]
		var rect := _br(brect.position.x, brect.position.y, brect.size.x, brect.size.y)
		var btn := Button.new()
		btn.position = rect.position
		btn.size = rect.size
		btn.text = ""
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		btn.pressed.connect(_on_tab_pressed.bind(i))
		_content.add_child(btn)

		var lbl := Label.new()
		lbl.name = "Lbl"
		lbl.text = ("POKER\nRECORDS" if i == 4 else TABS[i])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_PIXEL)
		lbl.add_theme_font_size_override("font_size", TAB_FONT_SIZES[i])
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(lbl)
		lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		_tab_buttons.append(btn)
	_update_tab_styles()

func _update_tab_styles() -> void:
	for i in range(_tab_buttons.size()):
		var btn := _tab_buttons[i]
		var sel := i == active_tab
		var lbl: Label = btn.get_node_or_null("Lbl")
		btn.add_theme_stylebox_override("normal", _sb_tab_sel if sel else _sb_tab_idle)
		btn.add_theme_stylebox_override("hover", _sb_tab_sel if sel else _sb_tab_hover)
		btn.add_theme_stylebox_override("pressed", _sb_tab_sel if sel else _sb_tab_pressed)
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80) if sel else Color(0.25, 0.14, 0.07))

func _build_close_button() -> void:
	var rect := _br(CLOSE_BOOK.position.x, CLOSE_BOOK.position.y, CLOSE_BOOK.size.x, CLOSE_BOOK.size.y)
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
	tw.tween_property(btn, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_tab_pressed(index: int) -> void:
	AudioManager.play("ui_click", 0.04, -5.0)
	_turn_to_tab(index)

func _turn_to_tab(index: int) -> void:
	index = clampi(index, 0, TABS.size() - 1)
	if index == active_tab and not _flip_active:
		return
	if _flip_active:
		_finish_flip()
	_pending_tab = index
	_active_swap_pending = true
	_start_flip(0.0, 1.0, 0.44)

var _active_swap_pending: bool = false

func _start_flip(from_p: float, to_p: float, dur: float) -> void:
	if _flip_tween and _flip_tween.is_valid():
		_flip_tween.kill()
	_flip_active = true
	_flip_swap_done = from_p >= 0.5
	_flip.set_progress(from_p)
	_flip_tween = create_tween()
	_flip_tween.tween_method(_on_flip_step, from_p, to_p, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_flip_tween.tween_callback(_finish_flip)

func _on_flip_step(p: float) -> void:
	_flip.set_progress(p)
	if p >= 0.5 and not _flip_swap_done:
		_flip_swap_done = true
		if _active_swap_pending:
			_active_swap_pending = false
			active_tab = _pending_tab
			_update_tab_styles()
			_rebuild_pages()
			_fade_pages_in()

func _finish_flip() -> void:
	_flip_active = false
	_flip_swap_done = false
	_active_swap_pending = false
	if _flip != null:
		_flip.set_progress(0.0)

func _fade_pages_in() -> void:
	for page in [_left_page, _right_page]:
		if page == null:
			continue
		page.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var tw := create_tween()
		tw.tween_property(page, "modulate:a", 1.0, 0.16)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_t += delta
	if _refresh_t < 0.25:
		return
	_refresh_t = 0.0
	# Live tabs rebuild while open; the relic tab only rebuilds when ownership changes.
	if active_tab != 2:
		_rebuild_pages()
	elif shop_panel != null and shop_panel.owned_relic_ids.size() != _last_relic_count:
		_rebuild_pages()

func open() -> void:
	visible = true
	_refresh_t = 0.0
	_last_relic_count = -1
	_finish_flip()
	_update_tab_styles()
	_rebuild_pages()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = Vector2(DRAWER_HOME.x + SLIDE_DISTANCE, DRAWER_HOME.y)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", DRAWER_HOME, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_dim, "color", DIM_COLOR, 0.26)
	# First page settles onto the left page as the book arrives.
	_start_flip(0.5, 1.0, 0.34)
	AudioManager.play("card_flip", 0.05, -4.0)
	codex_opened.emit()

func close() -> void:
	if not visible:
		return
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", Vector2(DRAWER_HOME.x + SLIDE_DISTANCE, DRAWER_HOME.y), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_slide_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.2)
	_slide_tween.chain().tween_callback(func():
		visible = false
		_finish_flip()
		AudioManager.play("ui_click", 0.04, -6.0)
		codex_closed.emit()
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

func _make_label(parent: Control, text: String, px: Vector2, sz: Vector2, font_size: int, color: Color, pixel: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if pixel:
		l.add_theme_font_override("font", FONT_PIXEL)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	parent.add_child(l)
	l.position = px
	l.size = sz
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

func _heading(page: Control, text: String) -> void:
	var l := _make_label(page, text, Vector2(0, 0), Vector2(page.size.x, 24), 15, COLOR_HEADING, true, HORIZONTAL_ALIGNMENT_CENTER)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var y := 26.0
	var line := ColorRect.new()
	line.color = Color(0.55, 0.40, 0.22, 0.55)
	line.position = Vector2(8, y)
	line.size = Vector2(page.size.x - 16, 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(line)
	# Center diamond ornament on the divider.
	var dot := ColorRect.new()
	dot.color = COLOR_HEADING
	dot.size = Vector2(5, 5)
	dot.position = Vector2(page.size.x * 0.5 - 2.5, y - 2.0)
	dot.rotation = PI * 0.25
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(dot)

func _hint(page: Control, text: String, y: float = 70.0) -> void:
	var l := _make_label(page, text, Vector2(10, y), Vector2(page.size.x - 20, 90), 9, COLOR_DIM, false, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.add_theme_constant_override("line_spacing", 4)

func _stat_rows(page: Control, rows: Array, start_y: float = 36.0, row_h: float = 21.0, font_size: int = 11, value_w: float = 100.0) -> float:
	var y := start_y
	var vx := page.size.x - value_w - 6.0
	var nw := vx - 8.0
	for r in rows:
		_make_label(page, str(r[0]), Vector2(6, y), Vector2(nw, row_h), font_size, COLOR_BODY)
		_make_label(page, str(r[1]), Vector2(vx, y), Vector2(value_w, row_h), font_size, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
		y += row_h
	return y

func _divider(page: Control, y: float) -> void:
	var line := ColorRect.new()
	line.color = Color(0.55, 0.40, 0.22, 0.45)
	line.position = Vector2(10, y)
	line.size = Vector2(page.size.x - 20, 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(line)

func _current_wave() -> int:
	if wave_spawner == null:
		return 1
	if wave_spawner.is_wave_active:
		return maxi(1, wave_spawner.current_wave)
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
	var hand_max: int = hud.MAX_HAND_SIZE if hud != null else 5
	var deck_count: int = hud.deck.size() if hud != null else 0
	var phase := "COMBAT" if (wave_spawner != null and wave_spawner.is_wave_active) else "PREP"
	var wave_max: int = wave_spawner.max_waves if wave_spawner != null else 0
	_heading(_left_page, "COMMANDER")
	_stat_rows(_left_page, [
		["WAVE", "%d / %d" % [_current_wave(), wave_max]],
		["PHASE", phase],
		["GOLD", str(wave_spawner.chips if wave_spawner != null else 0)],
		["STAMINA", "%d / %d" % [roundi(board_manager.squad_stamina), roundi(board_manager.max_squad_stamina)]],
		["UNITS", "%d / 5" % _occupied_slots()],
		["HAND", "%d / %d" % [hand_count, hand_max]],
		["DECK", str(deck_count)],
		["RELICS", "%d / %d" % [_owned_relics().size(), relics.size()]],
	], 38.0, 24.0, 11, 106.0)

	_heading(_right_page, "SQUAD")
	var any := false
	var y := 36.0
	if board_manager != null:
		for i in range(board_manager.slot_cards.size()):
			var c: CardData = board_manager.slot_cards[i]
			if c == null:
				continue
			any = true
			if not c.is_joker and _suit_tex.has(c.suit):
				_make_icon(_right_page, _suit_tex[c.suit], Vector2(8, y + 2), 16.0)
			var txt := c.card_name.to_upper() if c.is_joker else "%s  %s" % [c.get_rank_label(), c.card_name.to_upper()]
			_make_label(_right_page, txt, Vector2(30, y), Vector2(_right_page.size.x - 30 - 46, 20), 11, COLOR_BODY)
			var tier_col := COLOR_VALUE if c.evolution_tier <= 1 else COLOR_GOOD
			_make_label(_right_page, "T%d" % c.evolution_tier, Vector2(_right_page.size.x - 44, y), Vector2(36, 20), 10, tier_col, false, HORIZONTAL_ALIGNMENT_RIGHT)
			y += 24.0
	if not any:
		_hint(_right_page, "No units on the board yet.\nPlace cards from your hand\nto form a poker hand.", 56.0)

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
	var y := 38.0
	for row in SUIT_ROWS:
		if _suit_tex.has(row["suit"]):
			_make_icon(_left_page, _suit_tex[row["suit"]], Vector2(8, y + 2), 16.0)
		_make_label(_left_page, "%s (%s)" % [row["faction"], _suit_name(row["suit"])], Vector2(30, y), Vector2(_left_page.size.x - 30 - 46, 22), 11, COLOR_BODY)
		_make_label(_left_page, "x%d" % counts[row["suit"]], Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 24.0
	_divider(_left_page, y + 3.0)
	y += 10.0
	_make_label(_left_page, "JOKERS", Vector2(30, y), Vector2(160, 22), 11, COLOR_BODY)
	_make_label(_left_page, "x%d" % jokers, Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_VALUE, false, HORIZONTAL_ALIGNMENT_RIGHT)
	y += 24.0
	_make_label(_left_page, "TOTAL CARDS", Vector2(8, y), Vector2(180, 22), 11, COLOR_BODY)
	_make_label(_left_page, "x%d" % total, Vector2(_left_page.size.x - 46, y), Vector2(38, 22), 11, COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)

	_heading(_right_page, "SUIT ROLES")
	y = 34.0
	for row in SUIT_ROWS:
		if _suit_tex.has(row["suit"]):
			_make_icon(_right_page, _suit_tex[row["suit"]], Vector2(8, y + 3), 17.0)
		_make_label(_right_page, "%s - %s" % [row["faction"], str(row["role"]).to_upper()], Vector2(31, y), Vector2(_right_page.size.x - 33, 20), 10, COLOR_BODY)
		_make_label(_right_page, "Skill: %s" % row["skill"], Vector2(31, y + 17.0), Vector2(_right_page.size.x - 33, 18), 9, COLOR_DIM)
		y += 46.0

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
		_hint(_left_page, "No relics yet.\nVisit the merchant\nduring Prep to buy\nyour first relic.", 58.0)
	else:
		if selected_relic_id == "" or not _owned_relics().any(func(e): return str(e.get("id", "")) == selected_relic_id):
			selected_relic_id = str(owned[0].get("id", ""))
		var sc := ScrollContainer.new()
		sc.position = Vector2(0, 32)
		sc.size = Vector2(_left_page.size.x, _left_page.size.y - 34)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_left_page.add_child(sc)
		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2(_left_page.size.x - 14, 0)
		vb.add_theme_constant_override("separation", 3)
		sc.add_child(vb)
		for entry in owned:
			var id := str(entry.get("id", ""))
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(_left_page.size.x - 16, 28)
			btn.focus_mode = Control.FOCUS_NONE
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.clip_text = true
			btn.text = " " + str(entry.get("name", ""))
			btn.expand_icon = true
			btn.add_theme_constant_override("icon_max_width", 22)
			var file := str(entry.get("file", ""))
			if file != "":
				btn.icon = load(RELIC_DIR + file) as Texture2D
			btn.add_theme_font_size_override("font_size", 10)
			btn.add_theme_color_override("font_color", COLOR_HEADING if id == selected_relic_id else COLOR_BODY)
			btn.add_theme_color_override("font_hover_color", COLOR_HEADING)
			btn.add_theme_color_override("font_pressed_color", COLOR_HEADING)
			btn.add_theme_stylebox_override("normal", _sb_row_sel if id == selected_relic_id else _sb_row_idle)
			btn.add_theme_stylebox_override("hover", _sb_row_sel if id == selected_relic_id else _sb_row_hover)
			btn.add_theme_stylebox_override("pressed", _sb_row_sel)
			btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			btn.pressed.connect(_on_relic_row_pressed.bind(id))
			vb.add_child(btn)

	_heading(_right_page, "RELIC LORE")
	var sel: Dictionary = {}
	for entry in owned:
		if str(entry.get("id", "")) == selected_relic_id:
			sel = entry
			break
	if sel.is_empty():
		_hint(_right_page, "Select a relic on the\nleft page to read its power.", 64.0)
		return
	var file_sel := str(sel.get("file", ""))
	var icon_y := 34.0
	if file_sel != "":
		var frame := Panel.new()
		frame.position = Vector2(_right_page.size.x * 0.5 - 36.0, icon_y)
		frame.size = Vector2(72.0, 72.0)
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0.45, 0.25, 0.60, 0.20)
		fsb.border_color = Color(0.72, 0.55, 0.20, 0.85)
		fsb.set_border_width_all(1)
		fsb.set_corner_radius_all(6)
		frame.add_theme_stylebox_override("panel", fsb)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_right_page.add_child(frame)
		var tex := load(RELIC_DIR + file_sel) as Texture2D
		if tex != null:
			var ic := _make_icon(frame, tex, Vector2(6, 6), 60.0)
			ic.size = Vector2(60, 60)
		icon_y += 80.0
	else:
		icon_y += 8.0
	_make_label(_right_page, str(sel.get("name", "")).to_upper(), Vector2(4, icon_y), Vector2(_right_page.size.x - 8, 22), 13, COLOR_VALUE, true, HORIZONTAL_ALIGNMENT_CENTER, true)
	var desc := _make_label(_right_page, str(sel.get("desc", "")), Vector2(14, icon_y + 32.0), Vector2(_right_page.size.x - 28, _right_page.size.y - icon_y - 40.0), 10, COLOR_BODY, false, HORIZONTAL_ALIGNMENT_LEFT, true)
	desc.add_theme_constant_override("line_spacing", 4)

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
		["UNITS IN PLAY", "%d / 5" % _occupied_slots()],
	], 36.0, 23.0, 10, 104.0)

	_heading(_right_page, "RECORD")
	var hand_counts: Dictionary = s.get("hand_counts", {})
	var fav := "-"
	var fav_n := 0
	for k in hand_counts.keys():
		if int(hand_counts[k]) > fav_n:
			fav_n = int(hand_counts[k])
			fav = str(k)
	_stat_rows(_right_page, [
		["BEST HAND", best],
		["TOP HAND", fav if fav_n > 0 else "-"],
		["FUSIONS", str(int(s.get("fusions", 0)))],
		["WAVE", "%d / %d" % [_current_wave(), wave_spawner.max_waves if wave_spawner != null else 0]],
		["GOLD", str(wave_spawner.chips if wave_spawner != null else 0)],
		["STAMINA", "%d / %d" % [roundi(board_manager.squad_stamina), roundi(board_manager.max_squad_stamina)]],
	], 36.0, 23.0, 10, 136.0)
	_hint(_right_page, "Stats count everything\nsince this run started.", 182.0)

func _build_records() -> void:
	var s: Dictionary = hud.codex_stats if hud != null else {}
	var hand_counts: Dictionary = s.get("hand_counts", {})
	_heading(_left_page, "FUSED HANDS")
	var y := 36.0
	var total := 0
	for hand_name in RECORD_HANDS:
		var n := int(hand_counts.get(hand_name, 0))
		total += n
		_make_label(_left_page, hand_name, Vector2(6, y), Vector2(_left_page.size.x - 62, 18), 10, COLOR_BODY if n == 0 else COLOR_VALUE)
		_make_label(_left_page, "x%d" % n, Vector2(_left_page.size.x - 52, y), Vector2(46, 18), 10, COLOR_DIM if n == 0 else COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 19.5
	_divider(_left_page, y + 3.0)
	_make_label(_left_page, "TOTAL FUSIONS", Vector2(6, y + 8.0), Vector2(170, 18), 10, COLOR_BODY)
	_make_label(_left_page, "x%d" % total, Vector2(_left_page.size.x - 52, y + 8.0), Vector2(46, 18), 10, COLOR_HEADING, false, HORIZONTAL_ALIGNMENT_RIGHT)

	_heading(_right_page, "BEST HAND")
	var best := str(s.get("best_hand", "No Hand"))
	_make_label(_right_page, best, Vector2(0, 60), Vector2(_right_page.size.x, 28), 15, COLOR_HEADING, true, HORIZONTAL_ALIGNMENT_CENTER)
	_make_label(_right_page, "Best hand seen on\nyour board.", Vector2(10, 100), Vector2(_right_page.size.x - 20, 36), 9, COLOR_DIM, false, HORIZONTAL_ALIGNMENT_CENTER, true)
	_hint(_right_page, "Fuse a poker hand between\nwaves to raise its tier\nand record it here.", 150.0)
