# res://scripts/ui/MailboxWindow.gd
class_name MailboxWindow
extends Control

signal closed
signal box_claimed(gold: int, embers: int)

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const TEX_MAILBOX_ICO := preload("res://assets/sprites/ui/tavern/medieval_mailbox_icon.png")
const TEX_REWARD_BOX := preload("res://assets/sprites/ui/tavern/medieval_reward_box.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_EMBER := preload("res://assets/sprites/ui/tavern/workstations/forge_ember.png")

const MAILBOX_W := 660.0
const MAILBOX_H := 404.0
const DELIVERY_W := 520.0
const DELIVERY_H := 382.0

var _dim: ColorRect
var _win: Panel
var _ribbon: TextureRect
var _title_lbl: Label
var _header_ico: TextureRect
var _close_btn: Button

var _mailbox_root: Control
var _delivery_root: Control

# Mailbox widgets
var _list_vbox: VBoxContainer
var _count_lbl: Label
var _del_read_btn: Button
var _reader_empty: Control
var _reader_body_wrap: Control
var _reader_parchment: TextureRect
var _r_title: Label
var _r_meta: Label
var _r_body: Label
var _r_box_panel: Panel
var _r_box_ico: TextureRect
var _r_box_title: Label
var _r_box_desc: Label
var _r_claim_btn: Button
var _r_delete_btn: Button

# Courier delivery widgets
var _d_parchment: TextureRect
var _d_title: Label
var _d_meta: Label
var _d_body: Label
var _d_box_panel: Panel
var _d_box_ico: TextureRect
var _d_box_title: Label
var _d_box_desc: Label
var _d_claim_btn: Button
var _d_mailbox_btn: Button
var _d_ack_btn: Button

var _win_w: float = MAILBOX_W
var _win_h: float = MAILBOX_H
var _is_delivery_mode: bool = false
var _selected_mail_id: String = ""
var _delivery_mail_id: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	z_index = 114
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_dim = ColorRect.new()
	_dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent) -> void:
		var tapped := (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if tapped:
			close()
	)
	add_child(_dim)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_win = Panel.new()
	_win.anchor_left = 0.5
	_win.anchor_right = 0.5
	_win.anchor_top = 0.5
	_win.anchor_bottom = 0.5
	_win.mouse_filter = Control.MOUSE_FILTER_STOP
	_win.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	add_child(_win)

	_ribbon = TextureRect.new()
	_ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	_ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_ribbon)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	_title_lbl.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	_title_lbl.add_theme_constant_override("outline_size", 4)
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon.add_child(_title_lbl)

	_header_ico = TextureRect.new()
	_header_ico.texture = TEX_MAILBOX_ICO
	_header_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_header_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_header_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_header_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_header_ico)

	_close_btn = Button.new()
	_close_btn.text = ""
	_close_btn.icon = UITheme.TEX_CLOSE_BTN
	_close_btn.expand_icon = true
	_close_btn.size = Vector2(36.0, 36.0)
	_close_btn.pivot_offset = Vector2(18.0, 18.0)
	_close_btn.focus_mode = Control.FOCUS_NONE
	_close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_close_btn.tooltip_text = "Close (Esc)"
	_close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_close_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_close_btn.mouse_entered.connect(func() -> void:
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _close_btn.create_tween()
		tw.tween_property(_close_btn, "scale", Vector2(1.08, 1.08), 0.12)
	)
	_close_btn.mouse_exited.connect(func() -> void:
		var tw := _close_btn.create_tween()
		tw.tween_property(_close_btn, "scale", Vector2.ONE, 0.12)
	)
	_close_btn.pressed.connect(close)
	_win.add_child(_close_btn)

	_build_mailbox_view()
	_build_delivery_view()

	if GameConfig != null and not GameConfig.mail_changed.is_connected(_on_mail_changed):
		GameConfig.mail_changed.connect(_on_mail_changed)


func _apply_window_geometry(w: float, h: float, title_txt: String, icon_tex: Texture2D, y_bias: float = 10.0) -> void:
	_win_w = w
	_win_h = h
	_win.offset_left = -w * 0.5
	_win.offset_right = w * 0.5
	_win.offset_top = -h * 0.5 + y_bias
	_win.offset_bottom = h * 0.5 + y_bias
	_win.size = Vector2(w, h)
	_win.pivot_offset = Vector2(w * 0.5, h * 0.5)

	var rb_w := 280.0
	var rb_h := 42.0
	_ribbon.texture = UITheme.make_hd_ribbon_texture(int(rb_w), int(rb_h), false)
	_ribbon.position = Vector2((w - rb_w) * 0.5, 14.0)
	_ribbon.size = Vector2(rb_w, rb_h)
	_title_lbl.text = title_txt
	_title_lbl.position = Vector2(0.0, 2.0)
	_title_lbl.size = Vector2(rb_w, rb_h - 8.0)

	_header_ico.texture = icon_tex
	_header_ico.position = Vector2(22.0, 16.0)
	_header_ico.size = Vector2(34.0, 34.0)

	_close_btn.position = Vector2(w - 50.0, 16.0)


func _build_mailbox_view() -> void:
	_mailbox_root = Control.new()
	_mailbox_root.position = Vector2(22.0, 62.0)
	_mailbox_root.size = Vector2(MAILBOX_W - 44.0, MAILBOX_H - 80.0)
	_mailbox_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_mailbox_root)

	var rw := _mailbox_root.size.x
	var rh := _mailbox_root.size.y

	# Left column: notification inbox list
	var list_w := 228.0
	var list_panel := Panel.new()
	list_panel.position = Vector2.ZERO
	list_panel.size = Vector2(list_w, rh)
	list_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
	_mailbox_root.add_child(list_panel)

	var list_hdr := Label.new()
	list_hdr.clip_text = true
	list_hdr.text = "INBOX DISPATCHES"
	list_hdr.position = Vector2(10.0, 8.0)
	list_hdr.size = Vector2(list_w - 60.0, 18.0)
	list_hdr.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	list_hdr.add_theme_font_size_override("font_size", 10)
	list_hdr.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	list_panel.add_child(list_hdr)

	_count_lbl = Label.new()
	_count_lbl.text = "0"
	_count_lbl.position = Vector2(list_w - 52.0, 8.0)
	_count_lbl.size = Vector2(42.0, 18.0)
	_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_count_lbl.add_theme_font_size_override("font_size", 9)
	_count_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	list_panel.add_child(_count_lbl)

	var sc := ScrollContainer.new()
	sc.position = Vector2(8.0, 30.0)
	sc.size = Vector2(list_w - 16.0, rh - 72.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_panel.add_child(sc)
	UITheme.style_scrollbar(sc)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	sc.add_child(_list_vbox)

	_del_read_btn = Button.new()
	_del_read_btn.text = "DELETE READ"
	_del_read_btn.position = Vector2(8.0, rh - 36.0)
	_del_read_btn.size = Vector2(list_w - 16.0, 28.0)
	UITheme.style_secondary_button(_del_read_btn, 9)
	_del_read_btn.pressed.connect(_on_delete_read_pressed)
	list_panel.add_child(_del_read_btn)

	# Right column: crisp 2x HD parchment letter reader
	var right_x := list_w + 10.0
	var right_w := rw - right_x
	var reader_panel := Panel.new()
	reader_panel.position = Vector2(right_x, 0.0)
	reader_panel.size = Vector2(right_w, rh)
	reader_panel.clip_contents = true
	reader_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.92, 0.85, 0.70, 1.0), UITheme.GOLD_BORDER, 2, 8))
	_mailbox_root.add_child(reader_panel)

	_reader_parchment = TextureRect.new()
	_reader_parchment.texture = UITheme.make_hd_parchment_texture(int(right_w), int(rh), true)
	_reader_parchment.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reader_parchment.stretch_mode = TextureRect.STRETCH_SCALE
	_reader_parchment.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_reader_parchment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reader_panel.add_child(_reader_parchment)
	_reader_parchment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_reader_empty = Control.new()
	_reader_empty.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reader_empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reader_panel.add_child(_reader_empty)

	var empty_ico := TextureRect.new()
	empty_ico.texture = TEX_MAILBOX_ICO
	empty_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	empty_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	empty_ico.position = Vector2((right_w - 56.0) * 0.5, 86.0)
	empty_ico.size = Vector2(56.0, 56.0)
	empty_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	empty_ico.modulate = Color(1.0, 1.0, 1.0, 0.75)
	_reader_empty.add_child(empty_ico)

	var empty_lbl := Label.new()
	empty_lbl.text = "Your Royal Mailbox is empty.\nWhen new dispatches arrive, the Medieval Courier will appear in the tavern!"
	empty_lbl.position = Vector2(28.0, 152.0)
	empty_lbl.size = Vector2(right_w - 56.0, 80.0)
	empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	empty_lbl.add_theme_font_size_override("font_size", 12)
	empty_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_DIM)
	_reader_empty.add_child(empty_lbl)

	_reader_body_wrap = Control.new()
	_reader_body_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reader_body_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reader_panel.add_child(_reader_body_wrap)

	var seal := TextureRect.new()
	seal.texture = TEX_WAX_SEAL
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.position = Vector2(18.0, 14.0)
	seal.size = Vector2(30.0, 30.0)
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_reader_body_wrap.add_child(seal)

	_r_title = Label.new()
	_r_title.position = Vector2(54.0, 12.0)
	_r_title.size = Vector2(right_w - 74.0, 22.0)
	_r_title.clip_text = true
	_r_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_r_title.add_theme_font_size_override("font_size", 13)
	_r_title.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	_reader_body_wrap.add_child(_r_title)

	_r_meta = Label.new()
	_r_meta.position = Vector2(54.0, 34.0)
	_r_meta.size = Vector2(right_w - 74.0, 16.0)
	_r_meta.clip_text = true
	_r_meta.add_theme_font_override("font", UITheme.FONT_BODY)
	_r_meta.add_theme_font_size_override("font_size", 10)
	_r_meta.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_DIM)
	_reader_body_wrap.add_child(_r_meta)

	UITheme.add_panel_divider(_reader_body_wrap, Vector2(20.0, 52.0), right_w - 40.0, Color(0.55, 0.36, 0.18, 0.85))

	var body_sc := ScrollContainer.new()
	body_sc.position = Vector2(20.0, 68.0)
	body_sc.size = Vector2(right_w - 40.0, rh - 186.0)
	body_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_reader_body_wrap.add_child(body_sc)
	UITheme.style_scrollbar(body_sc)

	_r_body = Label.new()
	_r_body.custom_minimum_size = Vector2(right_w - 52.0, 0.0)
	_r_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_r_body.add_theme_font_override("font", UITheme.FONT_BODY)
	_r_body.add_theme_font_size_override("font_size", 12)
	_r_body.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	_r_body.add_theme_constant_override("line_spacing", 3)
	body_sc.add_child(_r_body)

	# Reward box strip inside reader
	_r_box_panel = Panel.new()
	_r_box_panel.position = Vector2(18.0, rh - 112.0)
	_r_box_panel.size = Vector2(right_w - 36.0, 62.0)
	_r_box_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.14, 0.09, 0.05, 0.94), UITheme.GOLD_BORDER_BRIGHT, 2, 7))
	_reader_body_wrap.add_child(_r_box_panel)

	_r_box_ico = TextureRect.new()
	_r_box_ico.texture = TEX_REWARD_BOX
	_r_box_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_r_box_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_r_box_ico.position = Vector2(10.0, 7.0)
	_r_box_ico.size = Vector2(48.0, 48.0)
	_r_box_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_r_box_panel.add_child(_r_box_ico)

	_r_box_title = Label.new()
	_r_box_title.position = Vector2(66.0, 10.0)
	_r_box_title.size = Vector2(right_w - 234.0, 18.0)
	_r_box_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_r_box_title.add_theme_font_size_override("font_size", 10)
	_r_box_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_r_box_panel.add_child(_r_box_title)

	_r_box_desc = Label.new()
	_r_box_desc.position = Vector2(66.0, 30.0)
	_r_box_desc.size = Vector2(right_w - 234.0, 22.0)
	_r_box_desc.clip_text = true
	_r_box_desc.add_theme_font_override("font", UITheme.FONT_BODY)
	_r_box_desc.add_theme_font_size_override("font_size", 10)
	_r_box_desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_r_box_panel.add_child(_r_box_desc)

	_r_claim_btn = Button.new()
	_r_claim_btn.text = "OPEN BOX"
	_r_claim_btn.position = Vector2(right_w - 160.0, 14.0)
	_r_claim_btn.size = Vector2(114.0, 34.0)
	_r_claim_btn.pivot_offset = Vector2(57.0, 17.0)
	UITheme.style_confirm_button(_r_claim_btn, 10)
	_r_claim_btn.pressed.connect(func() -> void:
		_claim_box_for(_selected_mail_id)
	)
	_r_box_panel.add_child(_r_claim_btn)

	_r_delete_btn = Button.new()
	_r_delete_btn.text = "DELETE LETTER"
	_r_delete_btn.position = Vector2(right_w - 154.0, rh - 42.0)
	_r_delete_btn.size = Vector2(136.0, 30.0)
	UITheme.style_secondary_button(_r_delete_btn, 9)
	_r_delete_btn.pressed.connect(func() -> void:
		if _selected_mail_id != "":
			AudioManager.play("ui_click", 0.04, -5.0)
			GameConfig.delete_mail(_selected_mail_id)
	)
	_reader_body_wrap.add_child(_r_delete_btn)


func _build_delivery_view() -> void:
	_delivery_root = Control.new()
	_delivery_root.position = Vector2(26.0, 64.0)
	_delivery_root.size = Vector2(DELIVERY_W - 52.0, DELIVERY_H - 84.0)
	_delivery_root.visible = false
	_delivery_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_delivery_root)

	var dw := _delivery_root.size.x
	var dh := _delivery_root.size.y

	var parch_panel := Panel.new()
	parch_panel.position = Vector2.ZERO
	parch_panel.size = Vector2(dw, dh - 44.0)
	parch_panel.clip_contents = true
	parch_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.92, 0.85, 0.70, 1.0), UITheme.GOLD_BORDER, 2, 8))
	_delivery_root.add_child(parch_panel)

	_d_parchment = TextureRect.new()
	_d_parchment.texture = UITheme.make_hd_parchment_texture(int(dw), int(dh - 44.0), true)
	_d_parchment.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_d_parchment.stretch_mode = TextureRect.STRETCH_SCALE
	_d_parchment.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_d_parchment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parch_panel.add_child(_d_parchment)
	_d_parchment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var seal := TextureRect.new()
	seal.texture = TEX_WAX_SEAL
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.position = Vector2(18.0, 14.0)
	seal.size = Vector2(30.0, 30.0)
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parch_panel.add_child(seal)

	_d_title = Label.new()
	_d_title.position = Vector2(54.0, 12.0)
	_d_title.size = Vector2(dw - 72.0, 22.0)
	_d_title.clip_text = true
	_d_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_d_title.add_theme_font_size_override("font_size", 14)
	_d_title.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	parch_panel.add_child(_d_title)

	_d_meta = Label.new()
	_d_meta.position = Vector2(54.0, 34.0)
	_d_meta.size = Vector2(dw - 72.0, 16.0)
	_d_meta.clip_text = true
	_d_meta.add_theme_font_override("font", UITheme.FONT_BODY)
	_d_meta.add_theme_font_size_override("font_size", 10)
	_d_meta.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_DIM)
	parch_panel.add_child(_d_meta)

	UITheme.add_panel_divider(parch_panel, Vector2(20.0, 52.0), dw - 40.0, Color(0.55, 0.36, 0.18, 0.85))

	var d_sc := ScrollContainer.new()
	d_sc.position = Vector2(20.0, 68.0)
	d_sc.size = Vector2(dw - 40.0, parch_panel.size.y - 146.0)
	d_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parch_panel.add_child(d_sc)
	UITheme.style_scrollbar(d_sc)

	_d_body = Label.new()
	_d_body.custom_minimum_size = Vector2(dw - 52.0, 0.0)
	_d_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_d_body.add_theme_font_override("font", UITheme.FONT_BODY)
	_d_body.add_theme_font_size_override("font_size", 12)
	_d_body.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	_d_body.add_theme_constant_override("line_spacing", 3)
	d_sc.add_child(_d_body)

	_d_box_panel = Panel.new()
	_d_box_panel.position = Vector2(18.0, parch_panel.size.y - 72.0)
	_d_box_panel.size = Vector2(dw - 36.0, 60.0)
	_d_box_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.14, 0.09, 0.05, 0.94), UITheme.GOLD_BORDER_BRIGHT, 2, 7))
	parch_panel.add_child(_d_box_panel)

	_d_box_ico = TextureRect.new()
	_d_box_ico.texture = TEX_REWARD_BOX
	_d_box_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_d_box_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_d_box_ico.position = Vector2(10.0, 6.0)
	_d_box_ico.size = Vector2(48.0, 48.0)
	_d_box_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_d_box_panel.add_child(_d_box_ico)

	_d_box_title = Label.new()
	_d_box_title.position = Vector2(66.0, 8.0)
	_d_box_title.size = Vector2(dw - 234.0, 18.0)
	_d_box_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_d_box_title.add_theme_font_size_override("font_size", 10)
	_d_box_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_d_box_panel.add_child(_d_box_title)

	_d_box_desc = Label.new()
	_d_box_desc.position = Vector2(66.0, 28.0)
	_d_box_desc.size = Vector2(dw - 234.0, 22.0)
	_d_box_desc.clip_text = true
	_d_box_desc.add_theme_font_override("font", UITheme.FONT_BODY)
	_d_box_desc.add_theme_font_size_override("font_size", 10)
	_d_box_desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_d_box_panel.add_child(_d_box_desc)

	_d_claim_btn = Button.new()
	_d_claim_btn.text = "OPEN BOX"
	_d_claim_btn.position = Vector2(dw - 160.0, 13.0)
	_d_claim_btn.size = Vector2(114.0, 34.0)
	_d_claim_btn.pivot_offset = Vector2(57.0, 17.0)
	UITheme.style_confirm_button(_d_claim_btn, 10)
	_d_claim_btn.pressed.connect(func() -> void:
		_claim_box_for(_delivery_mail_id)
	)
	_d_box_panel.add_child(_d_claim_btn)

	# Bottom action buttons
	var btn_y := dh - 36.0
	_d_mailbox_btn = Button.new()
	_d_mailbox_btn.text = "OPEN MAILBOX"
	_d_mailbox_btn.position = Vector2(0.0, btn_y)
	_d_mailbox_btn.size = Vector2(170.0, 34.0)
	UITheme.style_secondary_button(_d_mailbox_btn, 10)
	_d_mailbox_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click", 0.04, -4.0)
		_switch_to_mailbox(_delivery_mail_id)
	)
	_delivery_root.add_child(_d_mailbox_btn)

	_d_ack_btn = Button.new()
	_d_ack_btn.text = "ACKNOWLEDGE"
	_d_ack_btn.position = Vector2(dw - 170.0, btn_y)
	_d_ack_btn.size = Vector2(170.0, 34.0)
	UITheme.style_primary_button(_d_ack_btn, 10)
	_d_ack_btn.pressed.connect(func() -> void:
		if _delivery_mail_id != "":
			GameConfig.mark_mail_read(_delivery_mail_id)
		close()
	)
	_delivery_root.add_child(_d_ack_btn)


func open_delivery(mail_id: String = "") -> void:
	_is_delivery_mode = true
	var target: Dictionary = {}
	if mail_id != "":
		target = GameConfig.get_mail(mail_id)
	if target.is_empty():
		target = GameConfig.get_next_pending_mail()
	if target.is_empty():
		open_mailbox("")
		return
	_delivery_mail_id = str(target.get("id", ""))
	if not bool(target.get("has_box", false)) or bool(target.get("box_claimed", false)):
		GameConfig.mark_mail_read(_delivery_mail_id)
	_apply_window_geometry(DELIVERY_W, DELIVERY_H, "COURIER DISPATCH", TEX_WAX_SEAL, 8.0)
	_mailbox_root.visible = false
	_delivery_root.visible = true
	_refresh_delivery()
	AudioManager.play("book_page", 0.05, -5.0)
	UITheme.animate_floating_open(self, _dim, _win, UITheme.DIM_COLOR.a)


func open_mailbox(focus_id: String = "") -> void:
	_is_delivery_mode = false
	_selected_mail_id = focus_id
	_apply_window_geometry(MAILBOX_W, MAILBOX_H, "ROYAL MAILBOX", TEX_MAILBOX_ICO, 8.0)
	_delivery_root.visible = false
	_mailbox_root.visible = true
	_refresh_mailbox()
	AudioManager.play("book_page", 0.05, -5.0)
	UITheme.animate_floating_open(self, _dim, _win, UITheme.DIM_COLOR.a)


func _switch_to_mailbox(focus_id: String) -> void:
	_is_delivery_mode = false
	_selected_mail_id = focus_id
	_apply_window_geometry(MAILBOX_W, MAILBOX_H, "ROYAL MAILBOX", TEX_MAILBOX_ICO, 8.0)
	_delivery_root.visible = false
	_mailbox_root.visible = true
	_refresh_mailbox()


func close() -> void:
	if not visible:
		return
	AudioManager.play("ui_click", 0.04, -5.0)
	UITheme.animate_floating_close(self, _dim, _win, func() -> void:
		closed.emit()
	)


func _on_mail_changed() -> void:
	if not visible:
		return
	if _is_delivery_mode:
		_refresh_delivery()
	else:
		_refresh_mailbox()


func _refresh_delivery() -> void:
	var m := GameConfig.get_mail(_delivery_mail_id)
	if m.is_empty():
		_switch_to_mailbox("")
		return
	_d_title.text = str(m.get("title", "Royal Dispatch"))
	_d_meta.text = "From: %s  ·  %s" % [str(m.get("sender", "Royal Courier")), str(m.get("date", ""))]
	_d_body.text = str(m.get("body", ""))

	var has_box := bool(m.get("has_box", false))
	var claimed := bool(m.get("box_claimed", false))
	_d_box_panel.visible = has_box
	if has_box:
		var rew_txt := _format_reward_text(m)
		if claimed:
			_d_box_title.text = "ROYAL SUPPLY BOX · CLAIMED"
			_d_box_desc.text = "Received: %s" % rew_txt
			_d_claim_btn.disabled = true
			_d_claim_btn.text = "CLAIMED"
			_d_box_ico.modulate = Color(0.75, 0.72, 0.68, 0.85)
		else:
			_d_box_title.text = "ROYAL SUPPLY BOX"
			_d_box_desc.text = "Contains: %s" % rew_txt
			_d_claim_btn.disabled = false
			_d_claim_btn.text = "OPEN BOX"
			_d_box_ico.modulate = Color.WHITE


func _refresh_mailbox() -> void:
	for ch in _list_vbox.get_children():
		_list_vbox.remove_child(ch)
		ch.queue_free()

	var all_mails := GameConfig.get_mails()
	var unread := GameConfig.get_unread_mail_count()
	_count_lbl.text = "%d" % all_mails.size()
	if unread > 0:
		_count_lbl.text = "%d (%d)" % [all_mails.size(), unread]

	var read_count := 0
	var found_selected := false
	for m in all_mails:
		if not GameConfig.is_mail_pending(m):
			read_count += 1
		if str(m.get("id", "")) == _selected_mail_id:
			found_selected = true
	if not found_selected:
		_selected_mail_id = str(all_mails[0].get("id", "")) if not all_mails.is_empty() else ""

	_del_read_btn.disabled = (read_count == 0)

	for m in all_mails:
		var mid := str(m.get("id", ""))
		var selected := (mid == _selected_mail_id)
		var pending := GameConfig.is_mail_pending(m)
		var has_box := bool(m.get("has_box", false))
		var claimed := bool(m.get("box_claimed", false))

		var row := Panel.new()
		row.custom_minimum_size = Vector2(204.0, 56.0)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sb := UITheme.make_box_sb(
			Color(0.20, 0.12, 0.06, 0.98) if selected else UITheme.OAK_MID,
			UITheme.GOLD_BORDER_BRIGHT if selected else (UITheme.GOLD_BORDER if pending else UITheme.GOLD_BORDER_SUBTLE),
			2 if selected else 1,
			6
		)
		row.add_theme_stylebox_override("panel", sb)
		_list_vbox.add_child(row)

		var ico := TextureRect.new()
		ico.texture = TEX_REWARD_BOX if has_box else TEX_WAX_SEAL
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.position = Vector2(8.0, 14.0)
		ico.size = Vector2(26.0, 26.0)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.modulate = Color.WHITE if (not has_box or not claimed) else Color(0.75, 0.72, 0.68, 0.85)
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ico)

		var t_lbl := Label.new()
		t_lbl.text = str(m.get("title", "Mail"))
		t_lbl.position = Vector2(40.0, 7.0)
		t_lbl.size = Vector2(130.0, 18.0)
		t_lbl.clip_text = true
		t_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		t_lbl.add_theme_font_size_override("font_size", 9)
		t_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if pending else UITheme.CREAM_TEXT)
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(t_lbl)

		var sub_lbl := Label.new()
		var status_tag := "GIFT" if (has_box and not claimed) else ("NEW" if pending else "READ")
		sub_lbl.text = "%s · %s" % [status_tag, str(m.get("sender", ""))]
		sub_lbl.position = Vector2(40.0, 27.0)
		sub_lbl.size = Vector2(154.0, 16.0)
		sub_lbl.clip_text = true
		sub_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
		sub_lbl.add_theme_font_size_override("font_size", 9)
		sub_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT if (has_box and not claimed) else (UITheme.GOLD_TEXT if pending else UITheme.SUBTLE_TEXT))
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(sub_lbl)

		if pending:
			var dot := Panel.new()
			dot.position = Vector2(186.0, 10.0)
			dot.size = Vector2(8.0, 8.0)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.95, 0.28, 0.24), Color(1.0, 0.85, 0.45), 1, 4))
			row.add_child(dot)

		row.gui_input.connect(func(ev: InputEvent) -> void:
			var tapped := (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
			if tapped:
				AudioManager.play("book_page", 0.04, -6.0)
				_select_mail_in_mailbox(mid)
		)

	_refresh_mailbox_reader()


func _select_mail_in_mailbox(mail_id: String) -> void:
	_selected_mail_id = mail_id
	var m := GameConfig.get_mail(mail_id)
	if not m.is_empty() and (not bool(m.get("has_box", false)) or bool(m.get("box_claimed", false))):
		GameConfig.mark_mail_read(mail_id)
	_refresh_mailbox()


func _refresh_mailbox_reader() -> void:
	var m := GameConfig.get_mail(_selected_mail_id)
	if m.is_empty():
		_reader_empty.visible = true
		_reader_body_wrap.visible = false
		return

	_reader_empty.visible = false
	_reader_body_wrap.visible = true
	# Mark plain letters read as soon as viewed in the reader
	if not bool(m.get("has_box", false)) and not bool(m.get("read", false)):
		GameConfig.mark_mail_read(_selected_mail_id)

	_r_title.text = str(m.get("title", "Royal Dispatch"))
	_r_meta.text = "From: %s  ·  %s" % [str(m.get("sender", "Royal Courier")), str(m.get("date", ""))]
	_r_body.text = str(m.get("body", ""))

	var has_box := bool(m.get("has_box", false))
	var claimed := bool(m.get("box_claimed", false))
	_r_box_panel.visible = has_box
	if has_box:
		var rew_txt := _format_reward_text(m)
		if claimed:
			_r_box_title.text = "ROYAL SUPPLY BOX · CLAIMED"
			_r_box_desc.text = "Received: %s" % rew_txt
			_r_claim_btn.disabled = true
			_r_claim_btn.text = "CLAIMED"
			_r_box_ico.modulate = Color(0.75, 0.72, 0.68, 0.85)
		else:
			_r_box_title.text = "ROYAL SUPPLY BOX"
			_r_box_desc.text = "Contains: %s" % rew_txt
			_r_claim_btn.disabled = false
			_r_claim_btn.text = "OPEN BOX"
			_r_box_ico.modulate = Color.WHITE


func _format_reward_text(m: Dictionary) -> String:
	var custom := str(m.get("reward_label", ""))
	if custom != "":
		return custom
	var parts: Array[String] = []
	var g := int(m.get("reward_gold", 0))
	var e := int(m.get("reward_embers", 0))
	if g > 0:
		parts.append("%d Treasury Gold" % g)
	if e > 0:
		parts.append("%d Forge Shards" % e)
	return " & ".join(parts) if not parts.is_empty() else "Royal Gift"


func _claim_box_for(mail_id: String) -> void:
	if mail_id == "":
		return
	var res := GameConfig.claim_mail_box(mail_id)
	if not bool(res.get("ok", false)):
		return
	var g := int(res.get("gold", 0))
	var e := int(res.get("embers", 0))
	AudioManager.play("shop_purchase", 0.04, -3.0)
	AudioManager.play("coins_clink", 0.06, -4.0)
	var ico := _d_box_ico if _is_delivery_mode else _r_box_ico
	if ico != null and is_instance_valid(ico):
		ico.pivot_offset = ico.size * 0.5
		var tw := ico.create_tween()
		tw.tween_property(ico, "scale", Vector2(1.24, 1.24), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(ico, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE)
	box_claimed.emit(g, e)
	if _is_delivery_mode:
		_refresh_delivery()
	else:
		_refresh_mailbox()


func _on_delete_read_pressed() -> void:
	AudioManager.play("ui_click", 0.04, -5.0)
	GameConfig.delete_read_mails()
