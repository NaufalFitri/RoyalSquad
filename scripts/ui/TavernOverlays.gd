# res://scripts/ui/TavernOverlays.gd
class_name TavernOverlays
extends RefCounted

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CARD_TEX_DIR := "res://assets/sprites/cards/RoyalSquad_pixel/native_64x96/"
const RES_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const RES_SHIELD := preload("res://assets/sprites/ui/codex_sheet/res_shield.png")
const RES_COINS := preload("res://assets/sprites/ui/codex_sheet/res_coins.png")
const TEX_SEAL := preload("res://assets/sprites/ui/codex_sheet/shield.png")
const TEX_FRAME := preload("res://assets/sprites/ui/cards/CardFrame.png")
const TEX_CARD_BACK := preload("res://assets/sprites/ui/codex_sheet/card_back.png")

const RARITY_TIERS := [
	{"id": "common", "label": "COMMON", "color": Color(0.62, 0.66, 0.74)},
	{"id": "uncommon", "label": "UNCOMMON", "color": Color(0.32, 0.85, 0.50)},
	{"id": "rare", "label": "RARE", "color": Color(0.30, 0.68, 1.0)},
	{"id": "epic", "label": "EPIC", "color": Color(0.76, 0.42, 1.0)},
	{"id": "legendary", "label": "LEGENDARY", "color": Color(1.0, 0.82, 0.24)},
	{"id": "mythic", "label": "MYTHIC", "color": Color(1.0, 0.36, 0.56)},
]

const SUIT_TEXTURES := {
	"S": preload("res://assets/sprites/ui/cards/Spade.png"),
	"H": preload("res://assets/sprites/ui/cards/Heart.png"),
	"C": preload("res://assets/sprites/ui/cards/Club.png"),
	"D": preload("res://assets/sprites/ui/cards/Diamond.png"),
}

const SUIT_META := {
	CardData.Suit.SPADE: {
		"slug": "wyvern",
		"unit_pascal": "Wyvern",
		"faction": "WYVERN",
		"suit": "SPADE",
		"role": "Assassin",
		"skill": "Shadow Blink",
		"hp": 85.0,
		"atk": 24.0,
		"range": 42,
		"atk_cd": 0.55,
		"speed": 125,
		"stam": 25,
		"cd": 6.0,
		"tactic": "Dashes behind low-HP enemies to execute priority targets.",
		"icon": preload("res://assets/sprites/ui/codex_sheet/suit_spade.png"),
		"unit_tex": preload("res://assets/sprites/units/Wyvern.png"),
		"tavern_tex": preload("res://assets/sprites/ui/tavern/wyvern_tavern.png"),
	},
	CardData.Suit.HEART: {
		"slug": "phoenix",
		"unit_pascal": "Phoenix",
		"faction": "PHOENIX",
		"suit": "HEART",
		"role": "Medic",
		"skill": "Solar Pulse",
		"hp": 90.0,
		"atk": 14.0,
		"range": 85,
		"atk_cd": 0.75,
		"speed": 105,
		"stam": 30,
		"cd": 7.0,
		"tactic": "Prioritizes healing the most injured ally and pulses solar AoE.",
		"icon": preload("res://assets/sprites/ui/codex_sheet/suit_heart.png"),
		"unit_tex": preload("res://assets/sprites/units/Phoenix.png"),
		"tavern_tex": preload("res://assets/sprites/ui/tavern/phoenix_tavern.png"),
	},
	CardData.Suit.CLUB: {
		"slug": "golem",
		"unit_pascal": "Golem",
		"faction": "GOLEM",
		"suit": "CLUB",
		"role": "Bruiser",
		"skill": "Seismic Slam",
		"hp": 165.0,
		"atk": 22.0,
		"range": 38,
		"atk_cd": 0.90,
		"speed": 75,
		"stam": 25,
		"cd": 6.0,
		"tactic": "Holds the frontline, absorbs heavy damage, and slams groups.",
		"icon": preload("res://assets/sprites/ui/codex_sheet/suit_club.png"),
		"unit_tex": preload("res://assets/sprites/units/BaseGolem.png"),
		"tavern_tex": preload("res://assets/sprites/units/BaseGolem.png"),
	},
	CardData.Suit.DIAMOND: {
		"slug": "archer",
		"unit_pascal": "Elf",
		"faction": "ARCHER",
		"suit": "DIAMOND",
		"role": "Marksman",
		"skill": "Piercing Volley",
		"hp": 80.0,
		"atk": 26.0,
		"range": 140,
		"atk_cd": 0.85,
		"speed": 95,
		"stam": 25,
		"cd": 5.0,
		"tactic": "Maintains safe distance while firing piercing volleys downrange.",
		"icon": preload("res://assets/sprites/ui/codex_sheet/suit_diamond.png"),
		"unit_tex": preload("res://assets/sprites/units/BaseElf.png"),
		"tavern_tex": preload("res://assets/sprites/ui/tavern/archer_tavern.png"),
	},
}
const ICON_JOKER := preload("res://assets/sprites/ui/codex_sheet/suit_jester.png")

const FORGE_TIERS := [
	{"id": "base", "label": "Base Form", "tier": 1, "ascended": CardData.AscendedForm.NONE, "inherit": "—", "hand": "Single Card"},
	{"id": "pair", "label": "Pair ★2", "tier": 2, "ascended": CardData.AscendedForm.NONE, "inherit": "+15% (1 unit)", "hand": "Pair"},
	{"id": "two_pair", "label": "Two Pair ★3", "tier": 3, "ascended": CardData.AscendedForm.NONE, "inherit": "+12% (3 units)", "hand": "Two Pair"},
	{"id": "three_kind", "label": "3-of-a-Kind ★4", "tier": 4, "ascended": CardData.AscendedForm.NONE, "inherit": "+15% (2 units)", "hand": "3 of a Kind"},
	{"id": "straight", "label": "Ascended ★3", "tier": 3, "ascended": CardData.AscendedForm.STRAIGHT_AVATAR, "inherit": "+15% (4 units)", "hand": "Straight"},
	{"id": "flush", "label": "Greater ★4", "tier": 4, "ascended": CardData.AscendedForm.GREATER_FLUSH, "inherit": "+18% (4 units)", "hand": "Flush"},
	{"id": "full_house", "label": "Paragon ★4", "tier": 4, "ascended": CardData.AscendedForm.FULL_HOUSE_PARAGON, "inherit": "+20% (4 units)", "hand": "Full House"},
	{"id": "four_kind", "label": "4-of-a-Kind ★5", "tier": 5, "ascended": CardData.AscendedForm.NONE, "inherit": "+22% (3 units)", "hand": "4 of a Kind"},
	{"id": "straight_flush", "label": "Sovereign ★6", "tier": 6, "ascended": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "inherit": "+28% (4 units)", "hand": "Straight Flush (Locked)"},
	{"id": "royal_flush", "label": "Monarch ★7", "tier": 7, "ascended": CardData.AscendedForm.ROYAL_MONARCH, "inherit": "+35% (4 units)", "hand": "Royal Flush (Locked)"},
]

const POKER_HAND_ENTRIES := [
	{"name": "Royal Flush", "inherit": "+35% Stats (4 Sacrificed)", "reward": "Monarch ★7 (Fusion Locked)", "cards": ["10:S", "J:S", "Q:S", "K:S", "A:S"]},
	{"name": "Straight Flush", "inherit": "+28% Stats (4 Sacrificed)", "reward": "Sovereign ★6 (Fusion Locked)", "cards": ["5:H", "6:H", "7:H", "8:H", "9:H"]},
	{"name": "4 of a Kind", "inherit": "+22% Stats (3 Sacrificed)", "reward": "Anchor ★5 Evolution", "cards": ["A:S", "A:H", "A:C", "A:D"]},
	{"name": "Full House", "inherit": "+20% Stats (4 Sacrificed)", "reward": "Hybrid Paragon ★4", "cards": ["K:C", "K:D", "K:S", "7:H", "7:C"]},
	{"name": "Flush", "inherit": "+18% Stats (4 Sacrificed)", "reward": "Greater [Suit] ★4", "cards": ["2:D", "5:D", "7:D", "J:D", "A:D"]},
	{"name": "Straight", "inherit": "+15% Stats (4 Sacrificed)", "reward": "Ascended [Suit] ★3", "cards": ["4:S", "5:H", "6:C", "7:D", "8:S"]},
	{"name": "3 of a Kind", "inherit": "+15% Stats (2 Sacrificed)", "reward": "Anchor ★4 Evolution", "cards": ["Q:S", "Q:H", "Q:D"]},
	{"name": "Two Pair", "inherit": "+12% Stats (3 Sacrificed)", "reward": "Anchor ★3 (Tier Cap)", "cards": ["9:S", "9:C", "4:H", "4:D"]},
	{"name": "Pair", "inherit": "+15% Stats (1 Sacrificed)", "reward": "Anchor ★2 (Tier Cap)", "cards": ["J:H", "J:S"]},
]

const ENEMY_BESTIARY := [
	{
		"name": "Goblin Raider",
		"tag": "SWARM RUSHER",
		"tex": "res://assets/sprites/enemies/goblin.png",
		"hp": 40.0,
		"dmg": 8.0,
		"speed": 65,
		"bounty": 45,
		"desc": "Fast vanguard skirmishers that pressure backline Marksmen and Medics in numbers.",
	},
	{
		"name": "Skeleton Knight",
		"tag": "ARMORED VANGUARD",
		"tex": "res://assets/sprites/enemies/skeleton_knight.png",
		"hp": 110.0,
		"dmg": 18.0,
		"speed": 38,
		"bounty": 95,
		"desc": "Heavy undead swordsman with high durability and punishing melee strikes.",
	},
	{
		"name": "Goblin Golem",
		"tag": "SIEGE COLOSSUS",
		"tex": "res://assets/sprites/enemies/EnemyGolem.png",
		"hp": 155.0,
		"dmg": 22.0,
		"speed": 32,
		"bounty": 135,
		"desc": "Towering siege brute with massive health pool and devastating slams against towers and tanks.",
	},
]

const HEARTH_HEROES := [
	{
		"id": "Wyvern",
		"title": "Wyvern",
		"sub": "Spade · Assassin",
		"suit": CardData.Suit.SPADE,
		"tex": "res://assets/sprites/ui/tavern/wyvern_tavern.png",
		"role_desc": "High-mobility flanker that darts across the arena to finish weakened targets.",
		"stats_line": "85 HP · 24 ATK · 0.55s Attack · 125 Speed",
		"skill_line": "Shadow Blink (25 Stamina · 6s CD)",
	},
	{
		"id": "Phoenix",
		"title": "Phoenix",
		"sub": "Heart · Medic",
		"suit": CardData.Suit.HEART,
		"tex": "res://assets/sprites/ui/tavern/phoenix_tavern.png",
		"role_desc": "Sustain anchor who mends injured squadmates and unleashes healing Solar Pulses.",
		"stats_line": "90 HP · 14 ATK · 0.75s Attack · 105 Speed",
		"skill_line": "Solar Pulse (30 Stamina · 7s CD)",
	},
	{
		"id": "Golem",
		"title": "Golem",
		"sub": "Club · Bruiser",
		"suit": CardData.Suit.CLUB,
		"tex": "res://assets/sprites/units/BaseGolem.png",
		"role_desc": "Unshakeable frontline guardian with high HP and crowd-control Seismic Slams.",
		"stats_line": "165 HP · 22 ATK · 0.90s Attack · 75 Speed",
		"skill_line": "Seismic Slam (25 Stamina · 6s CD)",
	},
	{
		"id": "Archer",
		"title": "Archer",
		"sub": "Diamond · Marksman",
		"suit": CardData.Suit.DIAMOND,
		"tex": "res://assets/sprites/ui/tavern/archer_tavern.png",
		"role_desc": "Long-range sharpshooter dealing reliable sustained damage from 140px range.",
		"stats_line": "80 HP · 26 ATK · 0.85s Attack · 95 Speed",
		"skill_line": "Piercing Volley (25 Stamina · 5s CD)",
	},
	{
		"id": "Sun Joker",
		"title": "Sun Joker",
		"sub": "Wildcard · Solar",
		"suit": -1,
		"tex": "res://assets/sprites/ui/tavern/sun_joker_tavern.png",
		"role_desc": "Counts as any suit or rank in Poker Fusion; transforms into the hand's champion.",
		"stats_line": "Wildcard · Rank 14 Equivalent",
		"skill_line": "Completes Royal Flushes & Straight Flushes",
	},
	{
		"id": "Moon Joker",
		"title": "Moon Joker",
		"sub": "Wildcard · Lunar",
		"suit": -1,
		"tex": "res://assets/sprites/ui/tavern/moon_joker_tavern.png",
		"role_desc": "Bends suit synergies on any pedestal. Totally not the Arcane Emporium shopkeeper.",
		"stats_line": "Wildcard · Rank 14 Equivalent",
		"skill_line": "Completes Any Poker Hand Combination",
	},
]

static func _card_rarity_info(c: CardData) -> Dictionary:
	if c == null:
		return RARITY_TIERS[0]
	if c.ascended_form != CardData.AscendedForm.NONE:
		match c.ascended_form:
			CardData.AscendedForm.ROYAL_MONARCH:
				return RARITY_TIERS[5] # Mythic
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				return RARITY_TIERS[5] if c.is_joker else RARITY_TIERS[4] # Mythic Joker / Legendary
			CardData.AscendedForm.GREATER_FLUSH, CardData.AscendedForm.FULL_HOUSE_PARAGON:
				return RARITY_TIERS[4] if c.is_joker else RARITY_TIERS[3] # Legendary Joker / Epic
			CardData.AscendedForm.STRAIGHT_AVATAR:
				return RARITY_TIERS[4] if c.is_joker else RARITY_TIERS[2] # Legendary Joker / Rare
	if c.is_joker:
		return RARITY_TIERS[4] # Legendary
	if c.rank >= 14:
		return RARITY_TIERS[3] # Epic (Ace)
	if c.rank >= 11:
		return RARITY_TIERS[2] # Rare (J/Q/K)
	if c.rank >= 7:
		return RARITY_TIERS[1] # Uncommon (7-10)
	return RARITY_TIERS[0] # Common (2-6)


static func _evolution_portrait_texture(c: CardData) -> Texture2D:
	if c == null or c.ascended_form == CardData.AscendedForm.NONE:
		return null
	var prefix := ""
	match c.ascended_form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			prefix = "Ascend"
		CardData.AscendedForm.GREATER_FLUSH:
			prefix = "Greater"
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			prefix = "Paragon"
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			prefix = "Sovereign"
		CardData.AscendedForm.ROYAL_MONARCH:
			prefix = "Monarch"
	if prefix == "":
		return null
	var pascal := ("MoonJoker" if c.is_moon_joker() else "SunJoker") if c.is_joker else str(SUIT_META.get(c.suit, {}).get("unit_pascal", "Wyvern"))
	var path := "res://assets/sprites/units/%s%s.png" % [prefix, pascal]
	if ResourceLoader.exists(path):
		return _first_sheet_frame(load(path) as Texture2D)
	return null


static func _card_texture_path(suit: int, rank: int, is_joker: bool, card_name: String) -> String:
	if is_joker:
		return CARD_TEX_DIR + ("joker_moon.png" if card_name.to_lower().contains("moon") else "joker_sun.png")
	var slug: String = str(SUIT_META.get(suit, {}).get("slug", "wyvern"))
	var suffix: String = str(rank)
	match rank:
		11: suffix = "jack"
		12: suffix = "queen"
		13: suffix = "king"
		14: suffix = "ace"
	return "%s%s_%s.png" % [CARD_TEX_DIR, slug, suffix]

static func _first_sheet_frame(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	if tex.get_width() <= 84 and tex.get_height() <= 84:
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(0, 0, int(tex.get_width() / 4), int(tex.get_height() / 4))
	return atlas

static func _rank_label(rank: int) -> String:
	match rank:
		11: return "J"
		12: return "Q"
		13: return "K"
		14: return "A"
	return str(rank)

static func _normalize_label_sizes(root: Node) -> void:
	for n in root.find_children("*", "Label", true, false):
		var l := n as Label
		if l != null and l.has_meta("_wsize"):
			l.size = l.get_meta("_wsize")
	for n in root.find_children("*", "Button", true, false):
		var b := n as Button
		if b != null and b.has_meta("_bsize"):
			b.size = b.get_meta("_bsize")

static func _make_side_panel(host: Control, panel_pos: Vector2, panel_size: Vector2, on_close: Callable) -> Dictionary:
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.visible = false
	host.z_index = 110
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var panel := Panel.new()
	panel.size = panel_size
	panel.position = panel_pos
	panel.pivot_offset = panel_size * 0.5
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	host.add_child(panel)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.position = Vector2(panel_size.x - 44.0, 8.0)
	close_btn.size = Vector2(36.0, 36.0)
	close_btn.pivot_offset = Vector2(18.0, 18.0)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = "Back to tavern (Esc)"
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var close_ico := TextureRect.new()
	close_ico.texture = UITheme.TEX_CLOSE_BTN
	close_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	close_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	close_ico.position = Vector2.ZERO
	close_ico.size = Vector2(36.0, 36.0)
	close_ico.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_btn.add_child(close_ico)
	close_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2(1.08, 1.08), 0.12)
	)
	close_btn.mouse_exited.connect(func():
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2.ONE, 0.12)
	)
	close_btn.pressed.connect(on_close)
	panel.add_child(close_btn)
	return {"panel": panel}

static func _animate_side_open(host: Control, panel: Control, slide_x: float, dur: float = 0.28) -> void:
	host.visible = true
	var home_x: float = panel.position.x
	panel.set_meta("_side_home_x", home_x)
	if panel.has_meta("_side_tw"):
		var old_tw := panel.get_meta("_side_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	panel.position.x = home_x + slide_x
	panel.modulate.a = 0.0
	var tw := host.create_tween().set_parallel(true)
	tw.tween_property(panel, "position:x", home_x, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, dur * 0.7)
	panel.set_meta("_side_tw", tw)

static func _animate_side_close(host: Control, panel: Control, slide_x: float, on_done: Callable, dur: float = 0.18) -> void:
	if not host.visible:
		on_done.call()
		return
	var home_x: float = float(panel.get_meta("_side_home_x", panel.position.x))
	if panel.has_meta("_side_tw"):
		var old_tw := panel.get_meta("_side_tw") as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	var tw := host.create_tween().set_parallel(true)
	tw.tween_property(panel, "position:x", home_x + slide_x, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(panel, "modulate:a", 0.0, dur)
	tw.chain().tween_callback(func():
		host.visible = false
		panel.position.x = home_x
		panel.modulate.a = 1.0
		on_done.call()
	)
	panel.set_meta("_side_tw", tw)

static func _add_ribbon_header(panel: Control, panel_w: float, text: String, ribbon_w: float = 300.0) -> void:
	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.TEX_RIBBON_GOLD
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((panel_w - ribbon_w) * 0.5, 14.0)
	ribbon.size = Vector2(ribbon_w, 44.0)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(ribbon)

	var title := Label.new()
	title.text = text
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon_w, 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)


# ---------------------------------------------------------------------------
# 1. BLACKSMITH FORGE · FUSION & ASCENSION WORKSHOP
# ---------------------------------------------------------------------------
class BlacksmithPanel extends Control:
	signal closed

	const PANEL_W := 536.0
	const PANEL_H := 472.0

	var _panel: Panel
	var _selected_suit: int = CardData.Suit.SPADE
	var _selected_tier_idx: int = 0
	var _selected_rank: int = 14
	var _suit_btns: Dictionary = {}
	var _tier_btns: Array[Button] = []
	var _rank_lbl: Label
	var _preview_tex: TextureRect
	var _preview_title: Label
	var _preview_sub: Label
	var _preview_skill: Label
	var _preview_stats: Array[Label] = []
	var _preview_note: Label

	func _ready() -> void:
		var parts := TavernOverlays._make_side_panel(self, Vector2(14.0, 34.0), Vector2(PANEL_W, PANEL_H), close)
		_panel = parts["panel"]
		TavernOverlays._add_ribbon_header(_panel, PANEL_W, "BLACKSMITH FORGE", 300.0)

		var sub := Label.new()
		sub.text = "ROYAL FUSION & ASCENSION WORKSHOP"
		sub.position = Vector2(20.0, 62.0)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		sub.set_meta("_wsize", Vector2(PANEL_W - 40.0, 18.0))
		sub.size = Vector2(PANEL_W - 40.0, 18.0)
		_panel.add_child(sub)

		# Suit Selector Row
		var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
		var sw := 118.0
		var sx0 := (PANEL_W - (sw * 4.0 + 8.0 * 3.0)) * 0.5
		for i in range(suits.size()):
			var s: int = suits[i]
			var meta: Dictionary = TavernOverlays.SUIT_META[s]
			var sbtn := Button.new()
			sbtn.text = str(meta["faction"])
			sbtn.icon = meta["icon"]
			sbtn.expand_icon = true
			sbtn.position = Vector2(sx0 + (sw + 8.0) * i, 86.0)
			sbtn.size = Vector2(sw, 28.0)
			UITheme.style_tab_button(sbtn, s == _selected_suit, 10)
			sbtn.pressed.connect(func():
				AudioManager.play("draw_weapon", 0.05, -6.0)
				_selected_suit = s
				_refresh_preview()
			)
			_panel.add_child(sbtn)
			_suit_btns[s] = sbtn

		# Left Column: Tier Selection & Card Rank Stepper
		var left_box := Panel.new()
		left_box.position = Vector2(20.0, 122.0)
		left_box.size = Vector2(228.0, 326.0)
		left_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
		_panel.add_child(left_box)

		var tier_hd := Label.new()
		tier_hd.text = "FUSION TIER"
		tier_hd.position = Vector2(10.0, 8.0)
		tier_hd.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		tier_hd.add_theme_font_size_override("font_size", 10)
		tier_hd.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		tier_hd.set_meta("_wsize", Vector2(208.0, 16.0))
		tier_hd.size = Vector2(208.0, 16.0)
		left_box.add_child(tier_hd)

		var sc := ScrollContainer.new()
		sc.position = Vector2(8.0, 28.0)
		sc.size = Vector2(212.0, 232.0)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		left_box.add_child(sc)
		UITheme.style_scrollbar(sc)

		var tvbox := VBoxContainer.new()
		tvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvbox.add_theme_constant_override("separation", 4)
		sc.add_child(tvbox)

		for i in range(TavernOverlays.FORGE_TIERS.size()):
			var td: Dictionary = TavernOverlays.FORGE_TIERS[i]
			var tbtn := Button.new()
			tbtn.text = "%s  (%s)" % [str(td["label"]), str(td["hand"])]
			tbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			tbtn.custom_minimum_size = Vector2(194.0, 24.0)
			UITheme.style_tab_button(tbtn, i == _selected_tier_idx, 9)
			var idx := i
			tbtn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_selected_tier_idx = idx
				_refresh_preview()
			)
			tvbox.add_child(tbtn)
			_tier_btns.append(tbtn)

		# Rank Stepper at bottom of left box
		var rank_box := Panel.new()
		rank_box.position = Vector2(8.0, 268.0)
		rank_box.size = Vector2(212.0, 48.0)
		rank_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		left_box.add_child(rank_box)

		var rank_cap := Label.new()
		rank_cap.text = "CARD RANK"
		rank_cap.position = Vector2(10.0, 4.0)
		rank_cap.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		rank_cap.add_theme_font_size_override("font_size", 9)
		rank_cap.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		rank_cap.set_meta("_wsize", Vector2(100.0, 14.0))
		rank_cap.size = Vector2(100.0, 14.0)
		rank_box.add_child(rank_cap)

		var minus_btn := Button.new()
		minus_btn.text = "-"
		minus_btn.position = Vector2(10.0, 20.0)
		minus_btn.size = Vector2(36.0, 22.0)
		UITheme.style_tab_button(minus_btn, false, 11)
		minus_btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -6.0)
			_selected_rank = 14 if _selected_rank <= 2 else _selected_rank - 1
			_refresh_preview()
		)
		rank_box.add_child(minus_btn)

		_rank_lbl = Label.new()
		_rank_lbl.position = Vector2(50.0, 18.0)
		_rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_rank_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_rank_lbl.add_theme_font_size_override("font_size", 11)
		_rank_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_rank_lbl.set_meta("_wsize", Vector2(112.0, 24.0))
		_rank_lbl.size = Vector2(112.0, 24.0)
		rank_box.add_child(_rank_lbl)

		var plus_btn := Button.new()
		plus_btn.text = "+"
		plus_btn.position = Vector2(166.0, 20.0)
		plus_btn.size = Vector2(36.0, 22.0)
		UITheme.style_tab_button(plus_btn, false, 11)
		plus_btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.05, -6.0)
			_selected_rank = 2 if _selected_rank >= 14 else _selected_rank + 1
			_refresh_preview()
		)
		rank_box.add_child(plus_btn)

		# Right Column: Unit Preview & Stat Breakdown
		var right_box := Panel.new()
		right_box.position = Vector2(256.0, 122.0)
		right_box.size = Vector2(260.0, 326.0)
		right_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 7))
		_panel.add_child(right_box)

		var spr_frame := Panel.new()
		spr_frame.position = Vector2(16.0, 12.0)
		spr_frame.size = Vector2(82.0, 82.0)
		spr_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 1, 7))
		right_box.add_child(spr_frame)

		_preview_tex = TextureRect.new()
		_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_preview_tex.position = Vector2(7.0, 7.0)
		_preview_tex.size = Vector2(68.0, 68.0)
		_preview_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_frame.add_child(_preview_tex)

		_preview_title = Label.new()
		_preview_title.position = Vector2(106.0, 14.0)
		_preview_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_preview_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_preview_title.add_theme_font_size_override("font_size", 11)
		_preview_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_preview_title.set_meta("_wsize", Vector2(144.0, 34.0))
		_preview_title.size = Vector2(144.0, 34.0)
		right_box.add_child(_preview_title)

		_preview_sub = Label.new()
		_preview_sub.position = Vector2(106.0, 48.0)
		_preview_sub.add_theme_font_override("font", UITheme.FONT_BODY)
		_preview_sub.add_theme_font_size_override("font_size", 11)
		_preview_sub.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		_preview_sub.set_meta("_wsize", Vector2(144.0, 18.0))
		_preview_sub.size = Vector2(144.0, 18.0)
		right_box.add_child(_preview_sub)

		_preview_skill = Label.new()
		_preview_skill.position = Vector2(106.0, 68.0)
		_preview_skill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_preview_skill.add_theme_font_override("font", UITheme.FONT_BODY)
		_preview_skill.add_theme_font_size_override("font_size", 11)
		_preview_skill.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_preview_skill.set_meta("_wsize", Vector2(144.0, 32.0))
		_preview_skill.size = Vector2(144.0, 32.0)
		right_box.add_child(_preview_skill)

		UITheme.add_panel_divider(right_box, Vector2(20.0, 102.0), 220.0)

		var stat_keys := ["HEALTH", "ATTACK", "RANGE / SPD", "ATK INTERVAL", "FUSION BONUS", "SELL VALUE"]
		var sy := 118.0
		for k in stat_keys:
			var kl := Label.new()
			kl.text = k
			kl.position = Vector2(14.0, sy)
			kl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			kl.add_theme_font_size_override("font_size", 9)
			kl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			kl.set_meta("_wsize", Vector2(106.0, 18.0))
			kl.size = Vector2(106.0, 18.0)
			right_box.add_child(kl)

			var vl := Label.new()
			vl.position = Vector2(120.0, sy)
			vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			vl.add_theme_font_override("font", UITheme.FONT_BODY)
			vl.add_theme_font_size_override("font_size", 11)
			vl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
			vl.set_meta("_wsize", Vector2(126.0, 18.0))
			vl.size = Vector2(126.0, 18.0)
			right_box.add_child(vl)
			_preview_stats.append(vl)
			sy += 23.0

		var note_box := Panel.new()
		note_box.position = Vector2(12.0, 260.0)
		note_box.size = Vector2(236.0, 56.0)
		note_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		right_box.add_child(note_box)

		_preview_note = Label.new()
		_preview_note.position = Vector2(8.0, 5.0)
		_preview_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_preview_note.add_theme_font_override("font", UITheme.FONT_BODY)
		_preview_note.add_theme_font_size_override("font_size", 10)
		_preview_note.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		_preview_note.set_meta("_wsize", Vector2(220.0, 46.0))
		_preview_note.size = Vector2(220.0, 46.0)
		note_box.add_child(_preview_note)

		_refresh_preview()
		TavernOverlays._normalize_label_sizes.call_deferred(_panel)

	func _refresh_preview() -> void:
		for s in _suit_btns.keys():
			UITheme.style_tab_button(_suit_btns[s], int(s) == _selected_suit, 10)
		for i in range(_tier_btns.size()):
			UITheme.style_tab_button(_tier_btns[i], i == _selected_tier_idx, 9)

		var meta: Dictionary = TavernOverlays.SUIT_META[_selected_suit]
		var td: Dictionary = TavernOverlays.FORGE_TIERS[_selected_tier_idx]
		var tier: int = int(td["tier"])
		var asc: int = int(td["ascended"])
		var rank_mult: float = 1.0 + float(_selected_rank - 2) * 0.06
		var tier_mult: float = 1.0 + float(tier - 1) * 0.45

		_rank_lbl.text = "%s (%.2fx)" % [TavernOverlays._rank_label(_selected_rank), rank_mult]

		var sim_card := CardData.new()
		sim_card.suit = _selected_suit
		sim_card.rank = _selected_rank
		sim_card.evolution_tier = tier
		sim_card.ascended_form = asc

		var form_prefix := ""
		var title_prefix := ""
		match asc:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				form_prefix = "Ascend"
				title_prefix = "Ascended "
			CardData.AscendedForm.GREATER_FLUSH:
				form_prefix = "Greater"
				title_prefix = "Greater "
			CardData.AscendedForm.FULL_HOUSE_PARAGON:
				form_prefix = "Paragon"
				title_prefix = "Paragon "
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				form_prefix = "Sovereign"
				title_prefix = "Sovereign "
			CardData.AscendedForm.ROYAL_MONARCH:
				form_prefix = "Monarch"
				title_prefix = "Monarch "

		var tex: Texture2D = meta["unit_tex"]
		if form_prefix != "":
			var p := "res://assets/sprites/units/%s%s.png" % [form_prefix, str(meta["unit_pascal"])]
			if ResourceLoader.exists(p):
				tex = TavernOverlays._first_sheet_frame(load(p) as Texture2D)
		_preview_tex.texture = tex

		_preview_title.text = "%s%s ★%d" % [title_prefix, str(meta["faction"]).capitalize(), tier]
		_preview_sub.text = "%s · %s" % [str(meta["role"]), str(td["hand"])]
		_preview_skill.text = "Skill: %s (%d Stam)" % [BaseUnit.get_card_skill_name(sim_card), int(meta["stam"])]

		var calc_hp: int = roundi(float(meta["hp"]) * rank_mult * tier_mult)
		var calc_atk: int = roundi(float(meta["atk"]) * rank_mult * tier_mult)
		_preview_stats[0].text = "%d HP" % calc_hp
		_preview_stats[1].text = "%d ATK" % calc_atk
		_preview_stats[2].text = "%dpx / %d" % [int(meta["range"]), int(meta["speed"])]
		_preview_stats[3].text = "%.2fs (%.1fs CD)" % [float(meta["atk_cd"]), float(meta["cd"])]
		_preview_stats[4].text = str(td["inherit"])
		_preview_stats[5].text = "%d Gold" % (60 * tier)
		_preview_note.text = "Formula: Base × Rank(%.2fx) × Tier(%.2fx). Sacrificed allies also donate %s stats." % [rank_mult, tier_mult, str(td["inherit"])]

	func open() -> void:
		AudioManager.play("draw_weapon", 0.04, -4.0)
		_refresh_preview()
		TavernOverlays._animate_side_open(self, _panel, -70.0)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		TavernOverlays._animate_side_close(self, _panel, -70.0, func(): closed.emit())


# ---------------------------------------------------------------------------
# 2. CARD TABLE PANEL (docked on the left, 54-Card Tactical Deck & Stats)
# ---------------------------------------------------------------------------
class CardTablePanel extends Control:
	signal closed

	const PANEL_W := 608.0
	const PANEL_H := 472.0

	var _panel: Panel
	var _header_lbl: Label
	var _grid: GridContainer
	var _filter_btns: Array[Button] = []
	var _active_filter: int = -2 # -2 = ALL, -1 = JOKER, 0..3 = Suit
	var _insp_frame: Panel
	var _insp_tex: TextureRect
	var _insp_q_lbl: Label
	var _insp_rarity: Label
	var _insp_name: Label
	var _insp_role: Label
	var _insp_skill: Label
	var _insp_stats: Label
	var _insp_note: Label
	var _pool: Array[CardData] = []
	var _selected_card: CardData = null

	func _ready() -> void:
		var parts := TavernOverlays._make_side_panel(self, Vector2(14.0, 34.0), Vector2(PANEL_W, PANEL_H), close)
		_panel = parts["panel"]
		TavernOverlays._add_ribbon_header(_panel, PANEL_W, "CARD DECK", 320.0)
		for lbl_node in _panel.find_children("*", "Label", true, false):
			var l := lbl_node as Label
			if l != null and l.text == "CARD DECK":
				_header_lbl = l
				break

		# Emerald felt table surface
		var felt := Panel.new()
		felt.position = Vector2(16.0, 64.0)
		felt.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.GREEN_BG, UITheme.GOLD_BORDER, 2, 10))
		felt.size = Vector2(346.0, 392.0)
		_panel.add_child(felt)

		var filters := [
			{"id": -2, "label": "ALL (84)"},
			{"id": CardData.Suit.SPADE, "label": "WYVERN"},
			{"id": CardData.Suit.HEART, "label": "PHOENIX"},
			{"id": CardData.Suit.CLUB, "label": "GOLEM"},
			{"id": CardData.Suit.DIAMOND, "label": "ARCHER"},
			{"id": -1, "label": "JOKERS"},
		]
		for i in range(filters.size()):
			var f: Dictionary = filters[i]
			var fbtn := Button.new()
			fbtn.text = str(f["label"])
			fbtn.position = Vector2(10.0 + float(i % 3) * 110.0, 10.0 + float(i / 3) * 30.0)
			fbtn.size = Vector2(104.0, 26.0)
			UITheme.style_tab_button(fbtn, false, 9)
			var fid: int = int(f["id"])
			fbtn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_set_filter(fid)
			)
			felt.add_child(fbtn)
			_filter_btns.append(fbtn)

		var sc := ScrollContainer.new()
		sc.position = Vector2(10.0, 72.0)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		sc.size = Vector2(326.0, 286.0)
		felt.add_child(sc)
		UITheme.style_scrollbar(sc)

		_grid = GridContainer.new()
		_grid.columns = 4
		_grid.add_theme_constant_override("h_separation", 8)
		_grid.add_theme_constant_override("v_separation", 8)
		sc.add_child(_grid)

		# Rarity Color Legend strip along bottom of felt
		var legend := Panel.new()
		legend.position = Vector2(10.0, 362.0)
		legend.size = Vector2(326.0, 22.0)
		legend.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 4))
		felt.add_child(legend)

		var leg_row := HBoxContainer.new()
		leg_row.position = Vector2(6.0, 0.0)
		leg_row.size = Vector2(314.0, 22.0)
		leg_row.alignment = BoxContainer.ALIGNMENT_CENTER
		leg_row.add_theme_constant_override("separation", 6)
		legend.add_child(leg_row)

		var leg_short := ["COM", "UNC", "RARE", "EPIC", "LEG", "MYTH"]
		for ri in range(TavernOverlays.RARITY_TIERS.size()):
			var rinfo: Dictionary = TavernOverlays.RARITY_TIERS[ri]
			var rcol: Color = rinfo["color"]
			var item := HBoxContainer.new()
			item.add_theme_constant_override("separation", 3)
			var sw := ColorRect.new()
			sw.custom_minimum_size = Vector2(7.0, 7.0)
			sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sw.color = rcol
			item.add_child(sw)
			var rl := Label.new()
			rl.text = leg_short[ri]
			rl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			rl.add_theme_font_size_override("font_size", 7)
			rl.add_theme_color_override("font_color", rcol)
			item.add_child(rl)
			leg_row.add_child(item)

		# Right-side Card Inspector
		var insp := Panel.new()
		insp.position = Vector2(372.0, 64.0)
		insp.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 8))
		insp.size = Vector2(220.0, 392.0)
		_panel.add_child(insp)

		_insp_frame = Panel.new()
		_insp_frame.position = Vector2(54.0, 12.0)
		_insp_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER, 2, 6))
		_insp_frame.size = Vector2(112.0, 146.0)
		insp.add_child(_insp_frame)

		_insp_tex = TextureRect.new()
		_insp_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_insp_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_insp_tex.position = Vector2(8.0, 7.0)
		_insp_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_insp_tex.size = Vector2(96.0, 132.0)
		_insp_frame.add_child(_insp_tex)

		_insp_q_lbl = Label.new()
		_insp_q_lbl.text = "?"
		_insp_q_lbl.position = Vector2.ZERO
		_insp_q_lbl.size = _insp_frame.size
		_insp_q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_insp_q_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_insp_q_lbl.add_theme_font_size_override("font_size", 42)
		_insp_q_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		_insp_q_lbl.add_theme_constant_override("outline_size", 5)
		_insp_q_lbl.visible = false
		_insp_frame.add_child(_insp_q_lbl)

		_insp_rarity = Label.new()
		_insp_rarity.position = Vector2(8.0, 162.0)
		_insp_rarity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_rarity.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_insp_rarity.add_theme_font_size_override("font_size", 8)
		_insp_rarity.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_rarity.set_meta("_wsize", Vector2(204.0, 14.0))
		_insp_rarity.size = Vector2(204.0, 14.0)
		insp.add_child(_insp_rarity)

		_insp_name = Label.new()
		_insp_name.position = Vector2(8.0, 178.0)
		_insp_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_name.clip_text = true
		_insp_name.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_insp_name.add_theme_font_size_override("font_size", 11)
		_insp_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_name.set_meta("_wsize", Vector2(204.0, 22.0))
		_insp_name.size = Vector2(204.0, 22.0)
		insp.add_child(_insp_name)

		_insp_role = Label.new()
		_insp_role.position = Vector2(8.0, 202.0)
		_insp_role.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_role.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_role.add_theme_font_size_override("font_size", 11)
		_insp_role.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		_insp_role.set_meta("_wsize", Vector2(204.0, 18.0))
		_insp_role.size = Vector2(204.0, 18.0)
		insp.add_child(_insp_role)

		_insp_skill = Label.new()
		_insp_skill.position = Vector2(8.0, 222.0)
		_insp_skill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_skill.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_skill.add_theme_font_size_override("font_size", 11)
		_insp_skill.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_insp_skill.set_meta("_wsize", Vector2(204.0, 20.0))
		_insp_skill.size = Vector2(204.0, 20.0)
		insp.add_child(_insp_skill)

		var stat_panel := Panel.new()
		stat_panel.position = Vector2(12.0, 248.0)
		stat_panel.size = Vector2(196.0, 60.0)
		stat_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		insp.add_child(stat_panel)

		_insp_stats = Label.new()
		_insp_stats.position = Vector2(8.0, 5.0)
		_insp_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_insp_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_insp_stats.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_stats.add_theme_font_size_override("font_size", 10)
		_insp_stats.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_stats.set_meta("_wsize", Vector2(180.0, 50.0))
		_insp_stats.size = Vector2(180.0, 50.0)
		stat_panel.add_child(_insp_stats)

		_insp_note = Label.new()
		_insp_note.position = Vector2(12.0, 316.0)
		_insp_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_insp_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_note.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_note.add_theme_font_size_override("font_size", 10)
		_insp_note.add_theme_constant_override("line_spacing", 2)
		_insp_note.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		_insp_note.set_meta("_wsize", Vector2(196.0, 68.0))
		_insp_note.size = Vector2(196.0, 68.0)
		insp.add_child(_insp_note)

		_build_deck_pool()
		_set_filter(-2)
		TavernOverlays._normalize_label_sizes.call_deferred(_panel)

	func _build_deck_pool() -> void:
		_pool.clear()
		var rank_order := [14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]
		var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
		var evo_forms := [
			{"form": CardData.AscendedForm.STRAIGHT_AVATAR, "tier": 3},
			{"form": CardData.AscendedForm.GREATER_FLUSH, "tier": 4},
			{"form": CardData.AscendedForm.FULL_HOUSE_PARAGON, "tier": 4},
			{"form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "tier": 6},
			{"form": CardData.AscendedForm.ROYAL_MONARCH, "tier": 7},
		]
		# Base 54 playing cards
		for r in rank_order:
			for suit in suits:
				var meta: Dictionary = TavernOverlays.SUIT_META[suit]
				var c := CardData.new()
				c.suit = suit
				c.rank = r
				c.card_name = str(meta["faction"]).capitalize()
				_pool.append(c)
			if r == 14:
				for jn in ["Sun Joker", "Moon Joker"]:
					var j := CardData.new()
					j.is_joker = true
					j.is_moon_variant = (jn == "Moon Joker")
					j.rank = 14
					j.card_name = jn
					_pool.append(j)
		# Evolved / Ascended card forms for all 4 suits + 2 Jokers (30 forms)
		for ef in evo_forms:
			var f_val: CardData.AscendedForm = ef["form"]
			var t_val: int = int(ef["tier"])
			for suit in suits:
				var ec := CardData.new()
				ec.suit = suit
				ec.rank = 14
				ec.evolution_tier = t_val
				ec.ascended_form = f_val
				ec.card_name = CardData.get_creature_name_for(suit, f_val, false, false)
				_pool.append(ec)
			for is_moon in [false, true]:
				var ej := CardData.new()
				ej.is_joker = true
				ej.is_moon_variant = is_moon
				ej.rank = 14
				ej.evolution_tier = t_val
				ej.ascended_form = f_val
				ej.card_name = CardData.get_creature_name_for(CardData.Suit.SPADE, f_val, true, is_moon)
				_pool.append(ej)

	func _update_header_count() -> void:
		if _header_lbl == null:
			return
		var found := 0
		for c in _pool:
			if GameConfig.is_card_discovered(c):
				found += 1
		_header_lbl.text = "CARD DECK · %d / %d" % [found, _pool.size()]

	func _set_filter(fid: int) -> void:
		_active_filter = fid
		_update_header_count()
		for i in range(_filter_btns.size()):
			var btn := _filter_btns[i]
			var active: bool = false
			if fid == -2:
				active = (i == 0)
			elif fid == -1:
				active = (i == 5)
			else:
				active = (i == fid + 1)
			UITheme.style_tab_button(btn, active, 9)
		for child in _grid.get_children():
			_grid.remove_child(child)
			child.queue_free()
		var first_shown: CardData = null
		for c in _pool:
			var matches: bool = false
			if fid == -2:
				matches = true
			elif fid == -1:
				matches = c.is_joker
			else:
				matches = (not c.is_joker and c.suit == fid)
			if not matches:
				continue
			if first_shown == null:
				first_shown = c
			var found := GameConfig.is_card_discovered(c)
			var rinfo := TavernOverlays._card_rarity_info(c)
			var rcol: Color = rinfo["color"]
			var border_col := rcol if found else Color(rcol.r * 0.65, rcol.g * 0.65, rcol.b * 0.65, 0.85)
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(71.0, 104.0)
			btn.focus_mode = Control.FOCUS_NONE
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_DARK if found else UITheme.OAK_MUTED, border_col, 2 if found else 1, 5))
			btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_HOVER, rcol.lightened(0.22), 2, 5))
			btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(UITheme.OAK_MID, rcol, 2, 5))
			btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

			var rarity_bar := ColorRect.new()
			rarity_bar.position = Vector2(4.0, 3.0)
			rarity_bar.size = Vector2(63.0, 3.0)
			rarity_bar.color = rcol if found else Color(rcol.r, rcol.g, rcol.b, 0.55)
			rarity_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(rarity_bar)

			if found:
				var tex: Texture2D = null
				if c.ascended_form != CardData.AscendedForm.NONE:
					tex = TavernOverlays._evolution_portrait_texture(c)
				else:
					var tex_path := TavernOverlays._card_texture_path(c.suit, c.rank, c.is_joker, c.card_name)
					tex = load(tex_path) as Texture2D
				var tr := TextureRect.new()
				tr.texture = tex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.position = Vector2(5.0, 8.0)
				tr.size = Vector2(61.0, 88.0)
				tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(tr)
				if c.ascended_form != CardData.AscendedForm.NONE:
					var tier_lbl := Label.new()
					tier_lbl.text = "★%d" % c.evolution_tier
					tier_lbl.position = Vector2(4.0, 84.0)
					tier_lbl.size = Vector2(63.0, 14.0)
					tier_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					tier_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
					tier_lbl.add_theme_font_size_override("font_size", 8)
					tier_lbl.add_theme_color_override("font_color", rcol.lightened(0.2))
					tier_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
					tier_lbl.add_theme_constant_override("outline_size", 3)
					tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
					btn.add_child(tier_lbl)
			else:
				var back := TextureRect.new()
				back.texture = TavernOverlays.TEX_CARD_BACK
				back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				back.position = Vector2(7.0, 9.0)
				back.size = Vector2(57.0, 86.0)
				back.modulate = Color(0.55, 0.52, 0.60, 0.85)
				back.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				back.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(back)

				var q := Label.new()
				q.text = "?"
				q.position = Vector2(0.0, 6.0)
				q.size = Vector2(71.0, 92.0)
				q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				q.add_theme_font_override("font", UITheme.FONT_DISPLAY)
				q.add_theme_font_size_override("font_size", 24)
				q.add_theme_color_override("font_color", rcol.lightened(0.22))
				q.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
				q.add_theme_constant_override("outline_size", 4)
				q.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(q)

			var card_ref := c
			btn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -6.0)
				_inspect_card(card_ref)
			)
			btn.mouse_entered.connect(func():
				AudioManager.play("ui_hover", 0.05, -15.0)
			)
			_grid.add_child(btn)
		if first_shown != null:
			_inspect_card(first_shown)

	func _inspect_card(c: CardData) -> void:
		_selected_card = c
		var found := GameConfig.is_card_discovered(c)
		var rinfo := TavernOverlays._card_rarity_info(c)
		var rcol: Color = rinfo["color"]
		var rlabel: String = str(rinfo["label"])
		_insp_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, rcol, 2, 6))
		_insp_rarity.text = rlabel
		_insp_rarity.add_theme_color_override("font_color", rcol.lightened(0.15))

		if not found:
			_insp_tex.texture = TavernOverlays.TEX_CARD_BACK
			_insp_tex.modulate = Color(0.55, 0.52, 0.60, 0.85)
			_insp_q_lbl.visible = true
			_insp_q_lbl.add_theme_color_override("font_color", rcol.lightened(0.25))
			_insp_name.text = "??? · UNDISCOVERED"
			_insp_name.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			_insp_role.text = "Not Found Yet"
			_insp_skill.text = "Skill: ???"
			_insp_stats.text = "HP: ???  ·  ATK: ???\nRarity: %s" % rlabel
			if c.ascended_form != CardData.AscendedForm.NONE:
				_insp_note.text = "Forge this evolved form via Poker Fusion in battle to unlock its entry."
			else:
				_insp_note.text = "Draw or summon this card in battle to reveal it in your deck."
			return

		_insp_tex.modulate = Color.WHITE
		_insp_q_lbl.visible = false
		_insp_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		if c.ascended_form != CardData.AscendedForm.NONE:
			_insp_tex.texture = TavernOverlays._evolution_portrait_texture(c)
			_insp_name.text = "%s ★%d" % [c.card_name, c.evolution_tier]
			if c.is_joker:
				_insp_role.text = "Evolved Wildcard"
				_insp_skill.text = "Skill: %s" % BaseUnit.get_card_skill_name(c)
				_insp_stats.text = "Ascended Tier ★%d\nInherits Anchor & Synergy" % c.evolution_tier
				_insp_note.text = "Forged by fusing a Joker into a high-tier Poker hand."
			else:
				var meta: Dictionary = TavernOverlays.SUIT_META[c.suit]
				var tier_mult: float = 1.0 + float(c.evolution_tier - 1) * 0.45
				var rank_mult: float = 1.0 + float(c.rank - 2) * 0.06
				var hp_val: int = roundi(float(meta["hp"]) * rank_mult * tier_mult)
				var atk_val: int = roundi(float(meta["atk"]) * rank_mult * tier_mult)
				_insp_role.text = "%s (%s)" % [str(meta["role"]), str(meta["suit"]).capitalize()]
				_insp_skill.text = "%s (%d Stam)" % [BaseUnit.get_card_skill_name(c), int(meta["stam"])]
				_insp_stats.text = "HP: %d  ·  ATK: %d  (★%d)\nRange: %dpx  ·  Speed: %d" % [hp_val, atk_val, c.evolution_tier, int(meta["range"]), int(meta["speed"])]
				_insp_note.text = "Forged via Poker Fusion in battle. Inherits %s stats from allies." % str(meta["faction"]).capitalize()
			return

		var tex_path := TavernOverlays._card_texture_path(c.suit, c.rank, c.is_joker, c.card_name)
		_insp_tex.texture = load(tex_path) as Texture2D
		if c.is_joker:
			_insp_name.text = c.card_name.to_upper()
			_insp_role.text = "Wildcard Champion"
			_insp_skill.text = "Skill: Adopts Anchored Suit"
			_insp_stats.text = "Wild Suit & Rank\nCounts as any card in Poker Fusion"
			_insp_note.text = "Place Jokers on pedestals to complete Straights, Flushes, or Royal Flushes."
		else:
			var meta: Dictionary = TavernOverlays.SUIT_META[c.suit]
			var rank_mult: float = 1.0 + float(c.rank - 2) * 0.06
			var hp_val: int = roundi(float(meta["hp"]) * rank_mult)
			var atk_val: int = roundi(float(meta["atk"]) * rank_mult)
			_insp_name.text = "%s · %s" % [c.get_rank_label(), str(meta["faction"])]
			_insp_role.text = "%s (%s)" % [str(meta["role"]), str(meta["suit"]).capitalize()]
			_insp_skill.text = "%s (%d Stam)" % [BaseUnit.get_card_skill_name(c), int(meta["stam"])]
			_insp_stats.text = "HP: %d  ·  ATK: %d  (%.2fx)\nRange: %dpx  ·  Speed: %d" % [hp_val, atk_val, rank_mult, int(meta["range"]), int(meta["speed"])]
			_insp_note.text = "Draw cards in battle and fuse matching hands into higher evolutions."

	func open() -> void:
		AudioManager.play("book_page", 0.05, -4.0)
		_set_filter(_active_filter)
		TavernOverlays._animate_side_open(self, _panel, -70.0)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		TavernOverlays._animate_side_close(self, _panel, -70.0, func(): closed.emit())


# ---------------------------------------------------------------------------
# 3. ROYAL NOTICE BOARD PANEL (Poker Fusion Hands & Enemy Bestiary)
# ---------------------------------------------------------------------------
class NoticeBoardPanel extends Control:
	signal closed

	const PANEL_W := 564.0
	const PANEL_H := 472.0

	var _panel: Panel
	var _tab_btns: Array[Button] = []
	var _tab_pages: Array[Control] = []
	var _active_tab: int = 0
	var _diff_banner_lbl: Label

	func _ready() -> void:
		var parts := TavernOverlays._make_side_panel(self, Vector2(14.0, 34.0), Vector2(PANEL_W, PANEL_H), close)
		_panel = parts["panel"]
		TavernOverlays._add_ribbon_header(_panel, PANEL_W, "ROYAL NOTICE BOARD", 300.0)

		var tab_titles := ["POKER FUSION HANDS (9)", "ENEMY BESTIARY (3)"]
		var tw := 248.0
		var tx0 := (PANEL_W - (tw * 2.0 + 14.0)) * 0.5
		for i in range(tab_titles.size()):
			var tbtn := Button.new()
			tbtn.text = tab_titles[i]
			tbtn.position = Vector2(tx0 + (tw + 14.0) * i, 66.0)
			tbtn.size = Vector2(tw, 28.0)
			tbtn.custom_minimum_size = Vector2(tw, 28.0)
			tbtn.set_meta("_bsize", Vector2(tw, 28.0))
			UITheme.style_tab_button(tbtn, i == 0, 9)
			var idx := i
			tbtn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_set_tab(idx)
			)
			_panel.add_child(tbtn)
			_tab_btns.append(tbtn)

		_build_hands_tab()
		_build_bestiary_tab()
		_set_tab(0)
		TavernOverlays._normalize_label_sizes.call_deferred(_panel)

	func _build_hands_tab() -> void:
		var page := Control.new()
		page.position = Vector2(16.0, 102.0)
		page.size = Vector2(PANEL_W - 32.0, 354.0)
		_panel.add_child(page)
		_tab_pages.append(page)

		var rule_box := Panel.new()
		rule_box.position = Vector2.ZERO
		rule_box.size = Vector2(page.size.x, 34.0)
		rule_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		page.add_child(rule_box)

		var rule_lbl := Label.new()
		rule_lbl.text = "Deploy matching suits or ranks on pedestals, then press ROYAL FUSION to ascend!"
		rule_lbl.position = Vector2(10.0, 4.0)
		rule_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rule_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rule_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
		rule_lbl.add_theme_font_size_override("font_size", 11)
		rule_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		rule_lbl.set_meta("_wsize", Vector2(page.size.x - 20.0, 26.0))
		rule_lbl.size = Vector2(page.size.x - 20.0, 26.0)
		rule_box.add_child(rule_lbl)

		var sc := ScrollContainer.new()
		sc.position = Vector2(0.0, 42.0)
		sc.size = Vector2(page.size.x, 312.0)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.add_child(sc)
		UITheme.style_scrollbar(sc)

		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 6)
		sc.add_child(vbox)

		for h in TavernOverlays.POKER_HAND_ENTRIES:
			var row := Panel.new()
			row.custom_minimum_size = Vector2(page.size.x - 16.0, 56.0)
			row.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
			vbox.add_child(row)

			var title := Label.new()
			title.text = str(h["name"]).to_upper()
			title.position = Vector2(10.0, 6.0)
			title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			title.add_theme_font_size_override("font_size", 11)
			title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
			title.set_meta("_wsize", Vector2(180.0, 18.0))
			title.size = Vector2(180.0, 18.0)
			row.add_child(title)

			var rew := Label.new()
			rew.text = str(h["reward"])
			rew.position = Vector2(10.0, 28.0)
			rew.add_theme_font_override("font", UITheme.FONT_BODY)
			rew.add_theme_font_size_override("font_size", 10)
			rew.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
			rew.set_meta("_wsize", Vector2(210.0, 18.0))
			rew.size = Vector2(210.0, 18.0)
			row.add_child(rew)

			var inh := Label.new()
			inh.text = str(h["inherit"])
			inh.position = Vector2(204.0, 6.0)
			inh.add_theme_font_override("font", UITheme.FONT_BODY)
			inh.add_theme_font_size_override("font_size", 10)
			inh.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
			inh.set_meta("_wsize", Vector2(170.0, 18.0))
			inh.size = Vector2(170.0, 18.0)
			row.add_child(inh)

			var cards: Array = h["cards"]
			var cx: float = page.size.x - 24.0 - float(cards.size()) * 27.0
			for ccode in cards:
				var parts := str(ccode).split(":")
				var card_bg := TextureRect.new()
				card_bg.texture = TavernOverlays.TEX_FRAME
				card_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				card_bg.stretch_mode = TextureRect.STRETCH_SCALE
				card_bg.position = Vector2(cx, 10.0)
				card_bg.size = Vector2(24.0, 34.0)
				card_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				row.add_child(card_bg)

				var r_lbl := Label.new()
				r_lbl.text = parts[0]
				r_lbl.position = Vector2(0.0, 2.0)
				r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				r_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
				r_lbl.add_theme_font_size_override("font_size", 8)
				var is_red := (parts[1] == "H" or parts[1] == "D")
				r_lbl.add_theme_color_override("font_color", Color(0.68, 0.14, 0.18) if is_red else Color(0.16, 0.14, 0.18))
				r_lbl.set_meta("_wsize", Vector2(24.0, 12.0))
				r_lbl.size = Vector2(24.0, 12.0)
				card_bg.add_child(r_lbl)

				var s_ico := TextureRect.new()
				s_ico.texture = TavernOverlays.SUIT_TEXTURES.get(parts[1])
				s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				s_ico.position = Vector2(6.0, 16.0)
				s_ico.size = Vector2(12.0, 12.0)
				s_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				card_bg.add_child(s_ico)
				cx += 27.0

	func _build_bestiary_tab() -> void:
		var page := Control.new()
		page.position = Vector2(16.0, 102.0)
		page.size = Vector2(PANEL_W - 32.0, 354.0)
		_panel.add_child(page)
		_tab_pages.append(page)

		var diff_box := Panel.new()
		diff_box.position = Vector2.ZERO
		diff_box.size = Vector2(page.size.x, 34.0)
		diff_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		page.add_child(diff_box)

		_diff_banner_lbl = Label.new()
		_diff_banner_lbl.position = Vector2(10.0, 4.0)
		_diff_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_diff_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_diff_banner_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
		_diff_banner_lbl.add_theme_font_size_override("font_size", 11)
		_diff_banner_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_diff_banner_lbl.set_meta("_wsize", Vector2(page.size.x - 20.0, 26.0))
		_diff_banner_lbl.size = Vector2(page.size.x - 20.0, 26.0)
		diff_box.add_child(_diff_banner_lbl)

		var ey := 44.0
		for e in TavernOverlays.ENEMY_BESTIARY:
			var card := Panel.new()
			card.position = Vector2(0.0, ey)
			card.size = Vector2(page.size.x, 96.0)
			card.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
			page.add_child(card)

			var ico_box := Panel.new()
			ico_box.position = Vector2(12.0, 12.0)
			ico_box.size = Vector2(72.0, 72.0)
			ico_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER, 1, 6))
			card.add_child(ico_box)

			var ico := TextureRect.new()
			ico.texture = load(str(e["tex"])) as Texture2D
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.position = Vector2(6.0, 6.0)
			ico.size = Vector2(60.0, 60.0)
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico_box.add_child(ico)

			var name_lbl := Label.new()
			name_lbl.text = "%s  ·  %s" % [str(e["name"]).to_upper(), str(e["tag"])]
			name_lbl.position = Vector2(96.0, 10.0)
			name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			name_lbl.add_theme_font_size_override("font_size", 11)
			name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
			name_lbl.set_meta("_wsize", Vector2(420.0, 18.0))
			name_lbl.size = Vector2(420.0, 18.0)
			card.add_child(name_lbl)

			var stats_lbl := Label.new()
			stats_lbl.text = "Base HP: %d  ·  DMG: %d  ·  Speed: %d  ·  Bounty: %d Gold" % [int(e["hp"]), int(e["dmg"]), int(e["speed"]), int(e["bounty"])]
			stats_lbl.position = Vector2(96.0, 31.0)
			stats_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
			stats_lbl.add_theme_font_size_override("font_size", 11)
			stats_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
			stats_lbl.set_meta("_wsize", Vector2(420.0, 18.0))
			stats_lbl.size = Vector2(420.0, 18.0)
			card.add_child(stats_lbl)

			var desc_lbl := Label.new()
			desc_lbl.text = str(e["desc"])
			desc_lbl.position = Vector2(96.0, 52.0)
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
			desc_lbl.add_theme_font_size_override("font_size", 10)
			desc_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
			desc_lbl.set_meta("_wsize", Vector2(420.0, 36.0))
			desc_lbl.size = Vector2(420.0, 36.0)
			card.add_child(desc_lbl)
			ey += 104.0

	func _set_tab(idx: int) -> void:
		_active_tab = clampi(idx, 0, _tab_pages.size() - 1)
		for i in range(_tab_btns.size()):
			UITheme.style_tab_button(_tab_btns[i], i == _active_tab, 9)
		for i in range(_tab_pages.size()):
			_tab_pages[i].visible = (i == _active_tab)
		if _diff_banner_lbl != null:
			_diff_banner_lbl.text = "Active Difficulty: %s (%.2fx Enemy HP & DMG) · Wave Clear Bonus: 120 + 40 × Wave Gold" % [GameConfig.difficulty_label(), GameConfig.enemy_scale()]

	func open() -> void:
		AudioManager.play("book_page", 0.05, -4.0)
		_set_tab(_active_tab)
		TavernOverlays._animate_side_open(self, _panel, -70.0)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		TavernOverlays._animate_side_close(self, _panel, -70.0, func(): closed.emit())


# ---------------------------------------------------------------------------
# 4. THE HEARTH PANEL (Squad Quarters, Roles & Banter)
# ---------------------------------------------------------------------------
class HearthPanel extends Control:
	signal closed
	signal quote_requested(char_name: String)

	const PANEL_W := 544.0
	const PANEL_H := 472.0

	var _panel: Panel
	var _selected_idx: int = 0
	var _hero_btns: Array[Button] = []
	var _insp_tex: TextureRect
	var _insp_name: Label
	var _insp_sub: Label
	var _insp_stats: Label
	var _insp_skill: Label
	var _insp_desc: Label

	func _ready() -> void:
		var parts := TavernOverlays._make_side_panel(self, Vector2(14.0, 34.0), Vector2(PANEL_W, PANEL_H), close)
		_panel = parts["panel"]
		TavernOverlays._add_ribbon_header(_panel, PANEL_W, "THE HEARTH · SQUAD", 300.0)

		var sub := Label.new()
		sub.text = "CLICK A HERO TO INSPECT COMBAT ROLE & TAVERN BANTER"
		sub.position = Vector2(20.0, 62.0)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		sub.add_theme_font_size_override("font_size", 9)
		sub.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		sub.set_meta("_wsize", Vector2(PANEL_W - 40.0, 16.0))
		sub.size = Vector2(PANEL_W - 40.0, 16.0)
		_panel.add_child(sub)

		var list_box := Panel.new()
		list_box.position = Vector2(18.0, 86.0)
		list_box.size = Vector2(216.0, 366.0)
		list_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
		_panel.add_child(list_box)

		var hy := 10.0
		for i in range(TavernOverlays.HEARTH_HEROES.size()):
			var h: Dictionary = TavernOverlays.HEARTH_HEROES[i]
			var btn := Button.new()
			btn.text = "%s  (%s)" % [str(h["title"]).to_upper(), str(h["sub"]).split(" · ")[1]]
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.position = Vector2(10.0, hy)
			btn.size = Vector2(196.0, 48.0)
			btn.custom_minimum_size = Vector2(196.0, 48.0)
			btn.set_meta("_bsize", Vector2(196.0, 48.0))
			var suit_id: int = int(h["suit"])
			btn.icon = TavernOverlays.SUIT_META[suit_id]["icon"] if suit_id >= 0 else TavernOverlays.ICON_JOKER
			btn.expand_icon = true
			UITheme.style_tab_button(btn, i == _selected_idx, 8)
			var idx := i
			btn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_select_hero(idx)
			)
			list_box.add_child(btn)
			_hero_btns.append(btn)
			hy += 58.0

		var insp := Panel.new()
		insp.position = Vector2(244.0, 86.0)
		insp.size = Vector2(282.0, 366.0)
		insp.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 7))
		_panel.add_child(insp)

		var spr_frame := Panel.new()
		spr_frame.position = Vector2(85.0, 14.0)
		spr_frame.size = Vector2(112.0, 112.0)
		spr_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 1, 8))
		insp.add_child(spr_frame)

		_insp_tex = TextureRect.new()
		_insp_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_insp_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_insp_tex.position = Vector2(10.0, 10.0)
		_insp_tex.size = Vector2(92.0, 92.0)
		_insp_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_frame.add_child(_insp_tex)

		_insp_name = Label.new()
		_insp_name.position = Vector2(12.0, 134.0)
		_insp_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_name.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_insp_name.add_theme_font_size_override("font_size", 14)
		_insp_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_name.set_meta("_wsize", Vector2(258.0, 22.0))
		_insp_name.size = Vector2(258.0, 22.0)
		insp.add_child(_insp_name)

		_insp_sub = Label.new()
		_insp_sub.position = Vector2(12.0, 158.0)
		_insp_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_sub.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_sub.add_theme_font_size_override("font_size", 11)
		_insp_sub.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		_insp_sub.set_meta("_wsize", Vector2(258.0, 18.0))
		_insp_sub.size = Vector2(258.0, 18.0)
		insp.add_child(_insp_sub)

		var stat_box := Panel.new()
		stat_box.position = Vector2(14.0, 184.0)
		stat_box.size = Vector2(254.0, 56.0)
		stat_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		insp.add_child(stat_box)

		_insp_stats = Label.new()
		_insp_stats.position = Vector2(8.0, 4.0)
		_insp_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_stats.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_stats.add_theme_font_size_override("font_size", 10)
		_insp_stats.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_insp_stats.set_meta("_wsize", Vector2(238.0, 20.0))
		_insp_stats.size = Vector2(238.0, 20.0)
		stat_box.add_child(_insp_stats)

		_insp_skill = Label.new()
		_insp_skill.position = Vector2(8.0, 26.0)
		_insp_skill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_skill.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_skill.add_theme_font_size_override("font_size", 10)
		_insp_skill.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_skill.set_meta("_wsize", Vector2(238.0, 22.0))
		_insp_skill.size = Vector2(238.0, 22.0)
		stat_box.add_child(_insp_skill)

		_insp_desc = Label.new()
		_insp_desc.position = Vector2(16.0, 248.0)
		_insp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_insp_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_desc.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_desc.add_theme_font_size_override("font_size", 11)
		_insp_desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_insp_desc.set_meta("_wsize", Vector2(250.0, 62.0))
		_insp_desc.size = Vector2(250.0, 62.0)
		insp.add_child(_insp_desc)

		var quote_btn := Button.new()
		quote_btn.text = "HEAR TAVERN BANTER"
		quote_btn.position = Vector2(36.0, 316.0)
		quote_btn.size = Vector2(210.0, 34.0)
		quote_btn.custom_minimum_size = Vector2(210.0, 34.0)
		quote_btn.clip_text = true
		quote_btn.set_meta("_bsize", Vector2(210.0, 34.0))
		UITheme.style_medieval_button(quote_btn, 10)
		quote_btn.pressed.connect(func():
			AudioManager.play("ui_click", 0.04, -4.0)
			var h: Dictionary = TavernOverlays.HEARTH_HEROES[_selected_idx]
			quote_requested.emit(str(h["id"]))
		)
		insp.add_child(quote_btn)

		_select_hero(0)
		TavernOverlays._normalize_label_sizes.call_deferred(_panel)

	func _select_hero(idx: int) -> void:
		_selected_idx = clampi(idx, 0, TavernOverlays.HEARTH_HEROES.size() - 1)
		for i in range(_hero_btns.size()):
			UITheme.style_tab_button(_hero_btns[i], i == _selected_idx, 8)
		var h: Dictionary = TavernOverlays.HEARTH_HEROES[_selected_idx]
		_insp_tex.texture = load(str(h["tex"])) as Texture2D
		_insp_name.text = str(h["title"]).to_upper()
		_insp_sub.text = str(h["sub"])
		_insp_stats.text = str(h["stats_line"])
		_insp_skill.text = str(h["skill_line"])
		_insp_desc.text = str(h["role_desc"])

	func open() -> void:
		AudioManager.play("ui_click", 0.04, -4.0)
		_select_hero(_selected_idx)
		TavernOverlays._animate_side_open(self, _panel, -70.0)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		TavernOverlays._animate_side_close(self, _panel, -70.0, func(): closed.emit())
