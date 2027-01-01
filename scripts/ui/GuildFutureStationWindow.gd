# res://scripts/ui/GuildFutureStationWindow.gd
class_name GuildFutureStationWindow
extends Control

signal closed
signal future_action_requested(station_key: String, metadata: Dictionary)

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const RelicCatalog := preload("res://scripts/data/RelicCatalog.gd")

const TEX_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const SUIT_ICONS := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/codex_sheet/suit_spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/codex_sheet/suit_heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/codex_sheet/suit_club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/codex_sheet/suit_diamond.png"),
}

const SKIN_PREVIEW_HEROES := [
	{
		"name": "Shadow Wyvern",
		"suit_label": "SPADE ASSASSIN",
		"sheet": "res://assets/sprites/units/wyvern_idle_sheet.png",
		"skins": [
			{"label": "Classic Midnight", "tint": Color(1.0, 1.0, 1.0), "rarity": "BASE", "cost": "Owned"},
			{"label": "Gilded Sovereign", "tint": Color(1.18, 1.02, 0.68), "rarity": "ROYAL", "cost": "Future · 3 Shards"},
			{"label": "Crimson Phantom", "tint": Color(1.22, 0.68, 0.72), "rarity": "EPIC", "cost": "Future · 4 Shards"},
		],
	},
	{
		"name": "Solar Phoenix",
		"suit_label": "HEART MEDIC",
		"sheet": "res://assets/sprites/units/phoenix_idle_sheet.png",
		"skins": [
			{"label": "Sunfire Plume", "tint": Color(1.0, 1.0, 1.0), "rarity": "BASE", "cost": "Owned"},
			{"label": "Celestial Ivory", "tint": Color(1.16, 1.16, 1.24), "rarity": "ROYAL", "cost": "Future · 3 Shards"},
			{"label": "Azure Flame", "tint": Color(0.72, 1.04, 1.28), "rarity": "EPIC", "cost": "Future · 4 Shards"},
		],
	},
	{
		"name": "Bastion Golem",
		"suit_label": "CLUB BRUISER",
		"sheet": "res://assets/sprites/units/golem_idle_sheet.png",
		"skins": [
			{"label": "Ancient Granite", "tint": Color(1.0, 1.0, 1.0), "rarity": "BASE", "cost": "Owned"},
			{"label": "Obsidian Gold", "tint": Color(1.10, 0.94, 0.64), "rarity": "ROYAL", "cost": "Future · 3 Shards"},
			{"label": "Verdant Moss", "tint": Color(0.78, 1.16, 0.80), "rarity": "RARE", "cost": "Future · 2 Shards"},
		],
	},
	{
		"name": "Sylvan Archer",
		"suit_label": "DIAMOND MARKSMAN",
		"sheet": "res://assets/sprites/units/elf_idle_sheet.png",
		"skins": [
			{"label": "Emerald Ranger", "tint": Color(1.0, 1.0, 1.0), "rarity": "BASE", "cost": "Owned"},
			{"label": "Starlight Silver", "tint": Color(0.92, 1.06, 1.26), "rarity": "ROYAL", "cost": "Future · 3 Shards"},
			{"label": "Autumn Amber", "tint": Color(1.20, 0.92, 0.68), "rarity": "RARE", "cost": "Future · 2 Shards"},
		],
	},
	{
		"name": "Sun & Moon Jokers",
		"suit_label": "WILDCARD ROYALS",
		"sheet": "res://assets/sprites/units/ascend_sun_joker_idle_sheet.png",
		"skins": [
			{"label": "Arcane Regalia", "tint": Color(1.0, 1.0, 1.0), "rarity": "BASE", "cost": "Owned"},
			{"label": "Royal Foil Gold", "tint": Color(1.22, 1.08, 0.64), "rarity": "MYTHIC", "cost": "Future · Ladder"},
			{"label": "Twilight Velvet", "tint": Color(0.96, 0.80, 1.22), "rarity": "EPIC", "cost": "Future · 5 Shards"},
		],
	},
]

const ATELIER_EXTRAS := {
	"CARDS": [
		{"name": "Royal Gold-Foil Back", "tag": "FUTURE CARD FINISH", "desc": "Burnished gold filigree diamond backing with shardlight shimmer on Royal Fusion draws."},
		{"name": "Crimson Velvet Deck", "tag": "FUTURE CARD FINISH", "desc": "Deep velvet suit pips and antique brass borders matched to the Guild Wing cabinet."},
		{"name": "Moonlit Arcane Back", "tag": "FUTURE CARD FINISH", "desc": "Celestial silver trim reserved for unlocking every Joker & Straight Flush Sovereign form."},
	],
	"ARENA": [
		{"name": "Gilded Felt Poker Table", "tag": "FUTURE TABLE TRIM", "desc": "Replaces the prep-phase emerald cloth with woven crimson & gold championship felt."},
		{"name": "Oak & Brass Pedestals", "tag": "FUTURE ARENA SKIN", "desc": "Carved guild crests inlaid around all 5 squad pedestals on the battlefield."},
	],
}

const MULTIPLAYER_MODES := [
	{
		"id": "coop_citadel",
		"tab": "2P CO-OP CITADEL",
		"title": "2-Player Co-Op Citadel Defense",
		"tag": "CO-OP · FUTURE MODE",
		"players": "2 Commanders · Shared Fortress Wall",
		"rules": "Defend twin lane gates side by side across 10 escalating waves + combined Mega-Bosses.\n• Share tactical target pings & assist ally pedestals.\n• Trigger synchronized Cross-Board Poker Combos when allies align suits.\n• Bring up to 3 single-use Relic Vault treasures per match.",
	},
	{
		"id": "pvp_draft",
		"tab": "ROYAL ARENA PVP",
		"title": "Royal Arena PvP Tactical Draft",
		"tag": "1V1 PVP · FUTURE MODE",
		"players": "1v1 Head-to-Head · Ranked Ladder",
		"rules": "Draft your 22-card Royal Squad & lock secret Poker Fusion lineups before each clash.\n• Win best-of-5 skirmish rounds with mirrored wave pressure.\n• Risk Relic Vault treasures for double Seasonal Crown Points.\n• Live replay & Hall of Legends match ledger integration.",
	},
	{
		"id": "guild_raids",
		"tab": "BOUNTY TRIALS",
		"title": "Weekly Boss Gauntlet & Seeded Trials",
		"tag": "ASYNC · FUTURE MODE",
		"players": "Shared Seed · Leaderboard Compete",
		"rules": "Challenge an identical weekly boss & deck seed against all Tavern commanders.\n• Equal starting decks—victory depends purely on Fusion efficiency & Relic choices.\n• Top finishers earn exclusive Atelier Emblems & Relic Cache spoils.",
	},
]

var _dim: ColorRect
var _win: Panel
var _frame_sprite: TextureRect
var _ribbon_rect: TextureRect
var _title_lbl: Label
var _badge_lbl: Label
var _sub_lbl: Label
var _tabs_bar: HBoxContainer
var _content_root: Control
var _mannequin_anim: AnimatedSprite2D
var _active_key: String = ""
var _sub_tab: String = ""
var _hero_idx: int = 0
var _skin_idx: int = 0
var _mp_mode_idx: int = 0
var _win_w: float = 630.0
var _win_h: float = 368.0
var _is_mob: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	z_index = 114
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_is_mob = GameConfig != null and GameConfig.is_mobile_layout()
	_win_w = 676.0 if _is_mob else 634.0
	_win_h = 374.0 if _is_mob else 366.0

	_dim = ColorRect.new()
	_dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent):
		var tapped: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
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
	_win.size = Vector2(_win_w, _win_h)
	_win.pivot_offset = _win.size * 0.5
	_win.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame_sprite = UITheme.attach_shaped_frame(_win, UITheme.TEX_FRAME_HALL_LEGENDS, Rect2(31.0, 59.0, 418.0, 230.0), Vector2(_win_w, _win_h))
	add_child(_win)

	_ribbon_rect = TextureRect.new()
	_ribbon_rect.texture = UITheme.make_hd_ribbon_texture(270, 34, false)
	_ribbon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ribbon_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_ribbon_rect.position = Vector2((_win_w - 270.0) * 0.5, 4.0)
	_ribbon_rect.size = Vector2(270.0, 34.0)
	_ribbon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ribbon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(_ribbon_rect)

	_title_lbl = Label.new()
	_title_lbl.position = Vector2(0.0, 2.0)
	_title_lbl.size = Vector2(270.0, 26.0)
	_title_lbl.custom_minimum_size = _title_lbl.size
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_title_lbl.add_theme_font_size_override("font_size", 12)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	_title_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.08, 0.02))
	_title_lbl.add_theme_constant_override("outline_size", 4)
	_ribbon_rect.add_child(_title_lbl)

	var close_btn := TextureButton.new()
	close_btn.texture_normal = UITheme.TEX_CLOSE_BTN
	close_btn.texture_hover = UITheme.TEX_CLOSE_BTN
	close_btn.texture_pressed = UITheme.TEX_CLOSE_BTN
	close_btn.ignore_texture_size = true
	close_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	close_btn.position = Vector2(_win_w - 40.0, 4.0)
	close_btn.size = Vector2(32.0, 32.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.pressed.connect(close)
	_win.add_child(close_btn)

	_badge_lbl = Label.new()
	_badge_lbl.position = Vector2(24.0, 39.0)
	_badge_lbl.size = Vector2(_win_w - 48.0, 15.0)
	_badge_lbl.custom_minimum_size = _badge_lbl.size
	_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_badge_lbl.add_theme_font_size_override("font_size", 9)
	_badge_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_win.add_child(_badge_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.position = Vector2(28.0, 54.0)
	_sub_lbl.size = Vector2(_win_w - 56.0, 18.0)
	_sub_lbl.custom_minimum_size = _sub_lbl.size
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	_sub_lbl.add_theme_font_size_override("font_size", 10)
	_sub_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_win.add_child(_sub_lbl)

	_tabs_bar = HBoxContainer.new()
	_tabs_bar.position = Vector2(24.0, 74.0)
	_tabs_bar.size = Vector2(_win_w - 48.0, 26.0)
	_tabs_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_tabs_bar.add_theme_constant_override("separation", 8)
	_win.add_child(_tabs_bar)

	_content_root = Control.new()
	_content_root.position = Vector2(24.0, 106.0)
	_content_root.size = Vector2(_win_w - 48.0, _win_h - 148.0)
	_win.add_child(_content_root)

	var ok_btn := Button.new()
	ok_btn.text = "CLOSE"
	ok_btn.position = Vector2((_win_w - 156.0) * 0.5, _win_h - 38.0)
	ok_btn.size = Vector2(156.0, 28.0)
	ok_btn.clip_text = true
	UITheme.style_secondary_button(ok_btn, 10)
	ok_btn.pressed.connect(close)
	_win.add_child(ok_btn)


func open_station(station_key: String) -> void:
	if not station_key in ["skin_shop", "ranking_board", "multiplayer_door"]:
		return
	_active_key = station_key
	_skin_idx = 0
	var y_bias := 36.0
	match station_key:
		"skin_shop":
			y_bias = 26.0 if _is_mob else 30.0
			_apply_station_frame(UITheme.TEX_FRAME_SKIN_ATELIER, Rect2(33.0, 48.0, 414.0, 250.0))
			_ribbon_rect.texture = UITheme.make_hd_ribbon_texture(270, 34, true)
			_title_lbl.text = "ROYAL ATELIER"
			_badge_lbl.add_theme_color_override("font_color", Color(0.98, 0.78, 0.86))
			_badge_lbl.text = "COMING SOON"
			_sub_lbl.text = "Tailor cosmetics & skins are in development."
		"ranking_board":
			y_bias = 30.0 if _is_mob else 34.0
			_apply_station_frame(UITheme.TEX_FRAME_HALL_LEGENDS, Rect2(31.0, 59.0, 418.0, 230.0))
			_ribbon_rect.texture = UITheme.make_hd_ribbon_texture(270, 34, false)
			_title_lbl.text = "RANKINGS"
			_badge_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
			_badge_lbl.text = "COMING SOON"
			_sub_lbl.text = "Online leaderboards will unlock alongside multiplayer."
		"multiplayer_door":
			y_bias = 42.0
			_apply_station_frame(UITheme.TEX_FRAME_WAR_GATE, Rect2(26.0, 72.0, 427.0, 219.0))
			_ribbon_rect.texture = UITheme.make_hd_ribbon_texture(270, 34, false)
			_title_lbl.text = "WAR GATE"
			_badge_lbl.add_theme_color_override("font_color", Color(0.74, 0.88, 1.0))
			_badge_lbl.text = "COMING SOON"
			_sub_lbl.text = "Online multiplayer modes are not yet confirmed."

	_win.offset_left = -_win_w * 0.5
	_win.offset_right = _win_w * 0.5
	_win.offset_top = -_win_h * 0.5 + y_bias
	_win.offset_bottom = _win_h * 0.5 + y_bias

	_rebuild_active_view()
	UITheme.animate_floating_open(self, _dim, _win, UITheme.DIM_COLOR.a)
	future_action_requested.emit(_active_key, {"status": "opened"})


func _apply_station_frame(tex: Texture2D, tex_cavity: Rect2) -> void:
	if _frame_sprite == null or not is_instance_valid(_frame_sprite) or tex == null:
		return
	var tex_size := tex.get_size()
	var sx := _win_w / maxf(tex_cavity.size.x, 1.0)
	var sy := _win_h / maxf(tex_cavity.size.y, 1.0)
	_frame_sprite.texture = tex
	_frame_sprite.position = Vector2(-tex_cavity.position.x * sx, -tex_cavity.position.y * sy)
	_frame_sprite.size = Vector2(tex_size.x * sx, tex_size.y * sy)
	_win.set_meta("_mobile_scale", UITheme.mobile_window_scale(_frame_sprite.size, 924.0, 516.0))


func _clear_container(node: Node) -> void:
	for ch in node.get_children():
		node.remove_child(ch)
		ch.queue_free()


func _make_tab_button(txt: String, active: bool, _accent_bg: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(142.0, 26.0)
	b.clip_text = true
	UITheme.style_tab_pill(b, active, 9)
	b.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		cb.call()
	)
	return b


func _rebuild_active_view() -> void:
	_clear_container(_tabs_bar)
	_clear_container(_content_root)
	_mannequin_anim = null
	_tabs_bar.visible = false
	_build_coming_soon_view()


func _build_coming_soon_view() -> void:
	var cw := _content_root.size.x
	var ch := _content_root.size.y
	var body_txt := ""
	var title_txt := ""
	var accent := UITheme.GOLD_TEXT
	var bg_col := Color(0.10, 0.075, 0.052, 0.96)
	var br_col := UITheme.GOLD_BORDER
	match _active_key:
		"skin_shop":
			title_txt = "ROYAL ATELIER - COMING SOON"
			body_txt = "Hero skins, card backs, and custom arena cosmetics are planned for a future update.\nCheck back after core combat and shop features are finalized!"
			accent = Color(0.98, 0.78, 0.86)
			bg_col = Color(0.11, 0.04, 0.058, 0.96)
			br_col = Color(0.84, 0.44, 0.52, 0.92)
		"ranking_board":
			title_txt = "ONLINE RANKINGS - COMING SOON"
			body_txt = "Leaderboards and seasonal divisions are built for Online Multiplayer and will open once online play launches."
			accent = UITheme.GOLD_TEXT
			bg_col = Color(0.11, 0.08, 0.048, 0.96)
			br_col = UITheme.GOLD_BORDER
		_:
			title_txt = "WAR GATE - COMING SOON"
			body_txt = "Online Multiplayer modes are not yet finalized and are currently in early design.\nWhen servers and multiplayer rules are ready, the War Gate will open here."
			accent = Color(0.74, 0.88, 1.0)
			bg_col = Color(0.08, 0.095, 0.125, 0.96)
			br_col = Color(0.56, 0.68, 0.86, 0.92)

	var card := Panel.new()
	card.position = Vector2(24.0, 10.0)
	card.size = Vector2(cw - 48.0, ch - 24.0)
	card.add_theme_stylebox_override("panel", UITheme.make_box_sb(bg_col, br_col, 2, 8, 12))
	_content_root.add_child(card)

	var emblem := TextureRect.new()
	emblem.texture = TEX_SWORDS
	emblem.position = Vector2((card.size.x - 42.0) * 0.5, 22.0)
	emblem.size = Vector2(42.0, 42.0)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.add_child(emblem)

	var h_lbl := Label.new()
	h_lbl.text = title_txt
	h_lbl.position = Vector2(20.0, 74.0)
	h_lbl.size = Vector2(card.size.x - 40.0, 24.0)
	h_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	h_lbl.add_theme_font_size_override("font_size", 13)
	h_lbl.add_theme_color_override("font_color", accent)
	card.add_child(h_lbl)

	var b_lbl := Label.new()
	b_lbl.text = body_txt
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_lbl.position = Vector2(28.0, 108.0)
	b_lbl.size = Vector2(card.size.x - 56.0, card.size.y - 122.0)
	b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	b_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	b_lbl.add_theme_font_size_override("font_size", 11)
	b_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	b_lbl.add_theme_constant_override("line_spacing", 4)
	card.add_child(b_lbl)


# ---------------------------------------------------------------------------
# 1. SKINS SHOP — Royal Atelier (Curtained Fitting Stage + Velvet Catalog)
# ---------------------------------------------------------------------------

func _build_skin_shop_view() -> void:
	for tab_spec in [["HEROES", "HERO ATTIRE"], ["CARDS", "CARD BACKS"], ["ARENA", "TABLE & ARENA"]]:
		var tid := str(tab_spec[0])
		_tabs_bar.add_child(_make_tab_button(str(tab_spec[1]), _sub_tab == tid, Color(0.32, 0.08, 0.14, 0.98), func():
			_sub_tab = tid
			_rebuild_active_view()
		))

	var cw := _content_root.size.x
	var ch := _content_root.size.y
	var left_w := 214.0

	# Left Tailor Fitting Alcove with custom pixel-art curtained stage backdrop
	var dais := Panel.new()
	dais.position = Vector2.ZERO
	dais.size = Vector2(left_w, ch)
	dais.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.10, 0.036, 0.052, 0.96), UITheme.GOLD_BORDER, 2, 8, 6
	))
	_content_root.add_child(dais)

	var h_spec: Dictionary = SKIN_PREVIEW_HEROES[_hero_idx % SKIN_PREVIEW_HEROES.size()]
	var skins: Array = h_spec.get("skins", [])
	var s_spec: Dictionary = skins[_skin_idx % maxi(1, skins.size())]

	var stage_bg := TextureRect.new()
	stage_bg.texture = UITheme.TEX_ATELIER_STAGE_BG
	stage_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage_bg.stretch_mode = TextureRect.STRETCH_SCALE
	stage_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_bg.position = Vector2(10.0, 8.0)
	stage_bg.size = Vector2(left_w - 20.0, ch - 68.0)
	dais.add_child(stage_bg)

	var suit_lbl := Label.new()
	suit_lbl.position = Vector2(6.0, 6.0)
	suit_lbl.size = Vector2(stage_bg.size.x - 12.0, 14.0)
	suit_lbl.custom_minimum_size = suit_lbl.size
	suit_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	suit_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	suit_lbl.add_theme_font_size_override("font_size", 8)
	suit_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	suit_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.03))
	suit_lbl.add_theme_constant_override("outline_size", 3)
	suit_lbl.text = str(h_spec.get("suit_label", ""))
	stage_bg.add_child(suit_lbl)

	var hero_lbl := Label.new()
	hero_lbl.position = Vector2(6.0, 20.0)
	hero_lbl.size = Vector2(stage_bg.size.x - 12.0, 18.0)
	hero_lbl.custom_minimum_size = hero_lbl.size
	hero_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	hero_lbl.add_theme_font_size_override("font_size", 11)
	hero_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	hero_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.03))
	hero_lbl.add_theme_constant_override("outline_size", 4)
	hero_lbl.text = str(h_spec.get("name", ""))
	stage_bg.add_child(hero_lbl)

	var sheet_path := str(h_spec.get("sheet", ""))
	if ResourceLoader.exists(sheet_path):
		var tex := load(sheet_path) as Texture2D
		if tex != null:
			var sf := _build_unit_idle_frames(tex)
			_mannequin_anim = AnimatedSprite2D.new()
			_mannequin_anim.sprite_frames = sf
			_mannequin_anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var ftex := sf.get_frame_texture("idle", 0)
			var fw := float(ftex.get_width()) if ftex != null else 64.0
			var fh := float(ftex.get_height()) if ftex != null else 64.0
			var sc := minf(98.0 / maxf(1.0, fw), 98.0 / maxf(1.0, fh))
			_mannequin_anim.scale = Vector2(sc, sc)
			# Stand cleanly on top of the crimson velvet dais plinth inside atelier_stage_bg.png
			_mannequin_anim.position = Vector2(stage_bg.size.x * 0.5, stage_bg.size.y * 0.64)
			_mannequin_anim.modulate = s_spec.get("tint", Color.WHITE)
			_mannequin_anim.play("idle")
			stage_bg.add_child(_mannequin_anim)

	var prev_btn := Button.new()
	prev_btn.text = "◀"
	prev_btn.position = Vector2(10.0, ch - 56.0)
	prev_btn.size = Vector2(32.0, 28.0)
	UITheme.style_square_button(prev_btn, 9)
	prev_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		_hero_idx = (_hero_idx + SKIN_PREVIEW_HEROES.size() - 1) % SKIN_PREVIEW_HEROES.size()
		_skin_idx = 0
		_rebuild_active_view()
	)
	dais.add_child(prev_btn)

	var next_btn := Button.new()
	next_btn.text = "▶"
	next_btn.position = Vector2(left_w - 42.0, ch - 56.0)
	next_btn.size = Vector2(32.0, 28.0)
	UITheme.style_square_button(next_btn, 9)
	next_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -5.0)
		_hero_idx = (_hero_idx + 1) % SKIN_PREVIEW_HEROES.size()
		_skin_idx = 0
		_rebuild_active_view()
	)
	dais.add_child(next_btn)

	var skin_name_lbl := Label.new()
	skin_name_lbl.position = Vector2(46.0, ch - 54.0)
	skin_name_lbl.size = Vector2(left_w - 92.0, 20.0)
	skin_name_lbl.custom_minimum_size = skin_name_lbl.size
	skin_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skin_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	skin_name_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	skin_name_lbl.add_theme_font_size_override("font_size", 10)
	skin_name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	skin_name_lbl.text = str(s_spec.get("label", ""))
	dais.add_child(skin_name_lbl)

	var status_lbl := Label.new()
	status_lbl.position = Vector2(10.0, ch - 26.0)
	status_lbl.size = Vector2(left_w - 20.0, 18.0)
	status_lbl.custom_minimum_size = status_lbl.size
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	status_lbl.add_theme_font_size_override("font_size", 8)
	status_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	status_lbl.text = "%s · %s" % [str(s_spec.get("rarity", "BASE")), str(s_spec.get("cost", "Future"))]
	dais.add_child(status_lbl)

	var right_x := left_w + 12.0
	var right_w := cw - right_x
	var list_box := VBoxContainer.new()
	list_box.position = Vector2(right_x, 0.0)
	list_box.size = Vector2(right_w, ch)
	list_box.add_theme_constant_override("separation", 8)
	_content_root.add_child(list_box)

	if _sub_tab == "HEROES":
		for i in range(skins.size()):
			var sk: Dictionary = skins[i]
			var is_sel := (i == _skin_idx)
			var card := Button.new()
			card.text = ""
			card.custom_minimum_size = Vector2(right_w, 64.0)
			card.focus_mode = Control.FOCUS_NONE
			card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var bg_col := Color(0.28, 0.08, 0.12, 0.96) if is_sel else Color(0.11, 0.04, 0.055, 0.94)
			var br_col := UITheme.GOLD_BORDER_BRIGHT if is_sel else Color(0.68, 0.34, 0.38, 0.85)
			card.add_theme_stylebox_override("normal", UITheme.make_box_sb(bg_col, br_col, 2 if is_sel else 1, 6, 8))
			card.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.24, 0.07, 0.10, 0.98), UITheme.GOLD_BORDER_BRIGHT, 2, 6, 8))
			card.add_theme_stylebox_override("pressed", UITheme.make_box_sb(bg_col, UITheme.GOLD_BORDER, 2, 6, 8))

			var row := HBoxContainer.new()
			row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			row.offset_left = 12.0
			row.offset_top = 8.0
			row.offset_right = -12.0
			row.offset_bottom = -8.0
			row.add_theme_constant_override("separation", 12)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(row)

			var swatch_box := Panel.new()
			swatch_box.custom_minimum_size = Vector2(30.0, 30.0)
			swatch_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			swatch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			swatch_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				sk.get("tint", Color.WHITE), UITheme.GOLD_BORDER, 1, 4, 2
			))
			row.add_child(swatch_box)

			var txt_v := VBoxContainer.new()
			txt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			txt_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			txt_v.add_theme_constant_override("separation", 2)
			txt_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(txt_v)

			var nm := Label.new()
			nm.text = str(sk.get("label", ""))
			nm.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			nm.add_theme_font_size_override("font_size", 10)
			nm.add_theme_color_override("font_color", UITheme.GOLD_TEXT if is_sel else UITheme.CREAM_TEXT)
			txt_v.add_child(nm)

			var sub := Label.new()
			sub.text = "%s Finish · %s" % [str(sk.get("rarity", "")), str(sk.get("cost", ""))]
			sub.add_theme_font_override("font", UITheme.FONT_BODY)
			sub.add_theme_font_size_override("font_size", 9)
			sub.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			txt_v.add_child(sub)

			var idx_copy := i
			card.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_skin_idx = idx_copy
				_rebuild_active_view()
			)
			list_box.add_child(card)
	else:
		var extra_rows: Array = ATELIER_EXTRAS.get(_sub_tab, [])
		for r in extra_rows:
			list_box.add_child(_make_info_card(
				str(r.get("name", "")),
				str(r.get("tag", "")),
				str(r.get("desc", "")),
				Color(0.12, 0.04, 0.058, 0.94),
				Color(0.68, 0.34, 0.38, 0.85)
			))


# ---------------------------------------------------------------------------
# 2. RANKINGS — Hall of Legends (Limestone & Trophy Laurel Style)
# ---------------------------------------------------------------------------

func _build_ranking_view() -> void:
	for tab_spec in [["MILESTONES", "CAREER & GOALS"], ["LADDER", "SEASON LADDER"], ["MASTERY", "SUIT MASTERY"]]:
		var tid := str(tab_spec[0])
		_tabs_bar.add_child(_make_tab_button(str(tab_spec[1]), _sub_tab == tid, Color(0.24, 0.16, 0.07, 0.98), func():
			_sub_tab = tid
			_rebuild_active_view()
		))

	var cw := _content_root.size.x
	var ch := _content_root.size.y
	var st := GameConfig.career_stats if GameConfig != null else {}
	var played := int(st.get("runs_played", 0))
	var won := int(st.get("victories", 0))
	var win_pct := int(round(100.0 * float(won) / float(played))) if played > 0 else 0
	var vault_cnt := GameConfig.get_vault_relics().size() if GameConfig != null else 0

	var scroll_bg := TextureRect.new()
	scroll_bg.position = Vector2.ZERO
	scroll_bg.size = Vector2(cw, 62.0)
	scroll_bg.texture = UITheme.make_hd_parchment_texture(int(cw), 62, true)
	scroll_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_content_root.add_child(scroll_bg)

	var rec_lbl := Label.new()
	rec_lbl.position = Vector2(18.0, 6.0)
	rec_lbl.size = Vector2(cw - 36.0, 50.0)
	rec_lbl.custom_minimum_size = rec_lbl.size
	rec_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rec_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rec_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	rec_lbl.add_theme_font_size_override("font_size", 10)
	rec_lbl.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	rec_lbl.add_theme_constant_override("line_spacing", 2)
	rec_lbl.text = "CAREER:  Wins %d / %d (%d%%)   ·   Best Wave %d   ·   Best Score %d\nBest Hand: %s   ·   Royal Fusions: %d   ·   Relic Vault: %d / %d" % [
		won, played, win_pct,
		int(st.get("best_wave", 0)),
		int(st.get("best_score", 0)),
		str(st.get("best_hand", "No Hand")),
		int(st.get("total_fusions", 0)),
		vault_cnt,
		RelicCatalog.get_all_relics().size(),
	]
	scroll_bg.add_child(rec_lbl)

	var sc := ScrollContainer.new()
	sc.position = Vector2(0.0, 68.0)
	sc.size = Vector2(cw, ch - 68.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content_root.add_child(sc)
	UITheme.style_scrollbar(sc)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	sc.add_child(vb)

	var card_bg := Color(0.11, 0.08, 0.052, 0.95)
	var card_br := UITheme.GOLD_BORDER_SUBTLE
	if _sub_tab == "MILESTONES":
		var best_w := int(st.get("best_wave", 0))
		var fusions := int(st.get("total_fusions", 0))
		var kills := 0
		if GameConfig != null:
			for k_entry in GameConfig.discovered_enemies.values():
				if k_entry is Dictionary:
					kills += int(k_entry.get("kills", 0))
		for m in [
			["First Royal Triumph", "COMPLETE" if won >= 1 else "LOCKED", "Win 1 full run (%d / 1 runs won)." % mini(won, 1)],
			["Siege Veteran", "COMPLETE" if best_w >= 10 else "WAVE %d / 10" % best_w, "Reach Wave 10 against the Final Sovereign."],
			["Master Tactician", "COMPLETE" if fusions >= 10 else "%d / 10 FUSIONS" % fusions, "Forge 10 Poker Hands into evolved champions (%d foes slain)." % kills],
		]:
			vb.add_child(_make_info_card(m[0], m[1], m[2], card_bg, card_br))
	elif _sub_tab == "LADDER":
		for l in [
			["Iron -> Gold Divisions", "ONLINE · COMING SOON", "Earn Crown Points per victory across Normal, Infinity, and Protect Tower brackets."],
			["Royal Sovereign Top 100", "SEASONAL REWARDS", "End-of-season champions unlock mythic Atelier foils and Guild Wall crests."],
			["Friends Poker Ledger", "SOCIAL · COMING SOON", "Compare highest Royal Flush streak, fastest clear time, and Vault collection size."],
		]:
			vb.add_child(_make_info_card(l[0], l[1], l[2], card_bg, card_br))
	else:
		for s_info in [
			["Spades — Wyvern Guild", CardData.Suit.SPADE, [CardData.AscendedForm.GREATER_FLUSH, CardData.AscendedForm.STRAIGHT_AVATAR, CardData.AscendedForm.ROYAL_MONARCH]],
			["Hearts — Phoenix Order", CardData.Suit.HEART, [CardData.AscendedForm.GREATER_FLUSH, CardData.AscendedForm.FULL_HOUSE_PARAGON, CardData.AscendedForm.ROYAL_MONARCH]],
			["Clubs — Golem Bulwark", CardData.Suit.CLUB, [CardData.AscendedForm.FULL_HOUSE_PARAGON, CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, CardData.AscendedForm.ROYAL_MONARCH]],
			["Diamonds — Archer Vanguard", CardData.Suit.DIAMOND, [CardData.AscendedForm.GREATER_FLUSH, CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, CardData.AscendedForm.ROYAL_MONARCH]],
		]:
			var unlocked_n := 0
			var suit_id := int(s_info[1])
			var forms: Array = s_info[2]
			for f in forms:
				if GameConfig != null and GameConfig.is_merged_form_unlocked(suit_id, int(f), false, false):
					unlocked_n += 1
			vb.add_child(_make_info_card(str(s_info[0]), "%d / %d UNLOCKED" % [unlocked_n, forms.size()], "Unlocked merged champions gather inside your Guild Wing Hall.", card_bg, card_br, SUIT_ICONS.get(suit_id)))


# ---------------------------------------------------------------------------
# 3. MULTIPLAYER — War Gate & Arena (Steel & Oak Fortress Style)
# ---------------------------------------------------------------------------

func _build_multiplayer_view() -> void:
	for i in range(MULTIPLAYER_MODES.size()):
		var m: Dictionary = MULTIPLAYER_MODES[i]
		var idx_copy := i
		_tabs_bar.add_child(_make_tab_button(str(m.get("tab", "")), _mp_mode_idx == i, Color(0.14, 0.17, 0.24, 0.98), func():
			_mp_mode_idx = idx_copy
			_rebuild_active_view()
		))

	var cw := _content_root.size.x
	var ch := _content_root.size.y
	var spec: Dictionary = MULTIPLAYER_MODES[_mp_mode_idx % MULTIPLAYER_MODES.size()]
	var left_w := cw * 0.58

	var folio := TextureRect.new()
	folio.position = Vector2.ZERO
	folio.size = Vector2(left_w, ch)
	folio.texture = UITheme.make_hd_parchment_texture(int(left_w), int(ch), true)
	folio.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	folio.stretch_mode = TextureRect.STRETCH_SCALE
	_content_root.add_child(folio)

	var hdr_row := HBoxContainer.new()
	hdr_row.position = Vector2(20.0, 10.0)
	hdr_row.size = Vector2(left_w - 40.0, 22.0)
	hdr_row.add_theme_constant_override("separation", 8)
	folio.add_child(hdr_row)

	var sw_ico := TextureRect.new()
	sw_ico.texture = TEX_SWORDS
	sw_ico.custom_minimum_size = Vector2(18.0, 18.0)
	sw_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sw_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sw_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sw_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hdr_row.add_child(sw_ico)

	var m_title := Label.new()
	m_title.clip_text = true
	m_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	m_title.add_theme_font_size_override("font_size", 11)
	m_title.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	m_title.text = str(spec.get("title", ""))
	hdr_row.add_child(m_title)

	var m_pl := Label.new()
	m_pl.clip_text = true
	m_pl.position = Vector2(20.0, 34.0)
	m_pl.size = Vector2(left_w - 40.0, 16.0)
	m_pl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	m_pl.add_theme_font_size_override("font_size", 8)
	m_pl.add_theme_color_override("font_color", UITheme.GREEN_INK)
	m_pl.text = "%s   ·   %s" % [str(spec.get("players", "")), str(spec.get("tag", ""))]
	folio.add_child(m_pl)

	var m_rules := Label.new()
	m_rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m_rules.position = Vector2(20.0, 56.0)
	m_rules.size = Vector2(left_w - 40.0, ch - 68.0)
	m_rules.custom_minimum_size = Vector2(left_w - 40.0, 40.0)
	m_rules.add_theme_font_override("font", UITheme.FONT_BODY)
	m_rules.add_theme_font_size_override("font_size", 10)
	m_rules.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	m_rules.add_theme_constant_override("line_spacing", 3)
	m_rules.text = str(spec.get("rules", ""))
	folio.add_child(m_rules)

	# Right Steel-and-Oak Gate Readiness & Armed Relic Panel
	var right_x := left_w + 12.0
	var right_w := cw - right_x
	var side := Panel.new()
	side.position = Vector2(right_x, 0.0)
	side.size = Vector2(right_w, ch)
	side.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.08, 0.095, 0.125, 0.96), Color(0.56, 0.64, 0.78, 0.92), 2, 8, 10
	))
	_content_root.add_child(side)

	var l_hdr := Label.new()
	l_hdr.position = Vector2(10.0, 10.0)
	l_hdr.size = Vector2(right_w - 20.0, 18.0)
	l_hdr.custom_minimum_size = l_hdr.size
	l_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_hdr.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	l_hdr.add_theme_font_size_override("font_size", 9)
	l_hdr.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	l_hdr.text = "ARMED RELIC LOADOUT"
	side.add_child(l_hdr)

	var prep := GameConfig.get_prepared_relics() if GameConfig != null else []
	var slots_row := HBoxContainer.new()
	slots_row.position = Vector2(12.0, 34.0)
	slots_row.size = Vector2(right_w - 24.0, 54.0)
	slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slots_row.add_theme_constant_override("separation", 10)
	side.add_child(slots_row)

	for s_i in range(3):
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(50.0, 50.0)
		var has_r := s_i < prep.size()
		slot.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			Color(0.16, 0.14, 0.18, 0.96) if has_r else Color(0.05, 0.06, 0.08, 0.90),
			UITheme.GOLD_BORDER if has_r else Color(0.36, 0.42, 0.52, 0.82), 1, 6, 4
		))
		slots_row.add_child(slot)
		if has_r:
			var rtex := RelicCatalog.load_icon(str(prep[s_i]))
			if rtex != null:
				var tr := TextureRect.new()
				tr.texture = rtex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				tr.offset_left = 6.0
				tr.offset_top = 6.0
				tr.offset_right = -6.0
				tr.offset_bottom = -6.0
				tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				slot.add_child(tr)

	var note_lbl := Label.new()
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_lbl.position = Vector2(14.0, 96.0)
	note_lbl.size = Vector2(right_w - 28.0, 66.0)
	note_lbl.custom_minimum_size = Vector2(right_w - 28.0, 40.0)
	note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
	note_lbl.add_theme_font_size_override("font_size", 9)
	note_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	note_lbl.text = "Arm single-use relics in the Relic Vault before stepping through the Arena Gate once online servers open."
	side.add_child(note_lbl)

	var queue_btn := Button.new()
	queue_btn.text = "ONLINE GATE · COMING SOON"
	queue_btn.position = Vector2(16.0, ch - 40.0)
	queue_btn.size = Vector2(right_w - 32.0, 30.0)
	queue_btn.disabled = true
	queue_btn.clip_text = true
	UITheme.style_secondary_button(queue_btn, 9)
	side.add_child(queue_btn)


func _make_info_card(title_txt: String, tag_txt: String, desc_txt: String, bg_col: Color, br_col: Color, icon_tex: Texture2D = null) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.make_box_sb(bg_col, br_col, 1, 6, 8))
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	card.add_child(hbox)

	if icon_tex != null:
		var ico := TextureRect.new()
		ico.texture = icon_tex
		ico.custom_minimum_size = Vector2(24.0, 24.0)
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbox.add_child(ico)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	hbox.add_child(vb)

	var top_row := HBoxContainer.new()
	vb.add_child(top_row)
	var r_title := Label.new()
	r_title.text = title_txt
	r_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	r_title.add_theme_font_size_override("font_size", 10)
	r_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	top_row.add_child(r_title)

	var r_tag := Label.new()
	r_tag.text = tag_txt
	r_tag.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	r_tag.add_theme_font_size_override("font_size", 8)
	r_tag.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	top_row.add_child(r_tag)

	var r_desc := Label.new()
	r_desc.text = desc_txt
	r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_desc.add_theme_font_override("font", UITheme.FONT_BODY)
	r_desc.add_theme_font_size_override("font_size", 9)
	r_desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	vb.add_child(r_desc)
	return card


func _build_unit_idle_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 8.0)
	var w := sheet.get_width()
	var h := sheet.get_height()
	var cols := clampi(int(round(float(w) / maxf(1.0, float(h)))), 1, 16)
	var rows := 1
	if cols == 1 and w == h and w >= 192:
		cols = 4
		rows = 4
	var fw := int(w / cols)
	var fh := int(h / rows)
	for row in range(rows):
		for col in range(cols):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(col * fw, row * fh, fw, fh)
			sf.add_frame("idle", atlas)
	return sf


func close() -> void:
	if not visible:
		return
	AudioManager.play("ui_click", 0.04, -4.0)
	UITheme.animate_floating_close(self, _dim, _win, func(): closed.emit())
