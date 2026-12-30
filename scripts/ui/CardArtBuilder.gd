# res://scripts/ui/CardArtBuilder.gd
class_name CardArtBuilder
extends RefCounted

const CARD_W := 64
const CARD_H := 96

const PORTRAIT_X0 := 5
const PORTRAIT_Y0 := 5
const PORTRAIT_W := 54
const PORTRAIT_H := 75
const FLOOR_Y := 77

const NAME_BAR_Y := 81
const NAME_BAR_H := 11

static var _card_cache: Dictionary = {}
static var _portrait_cache: Dictionary = {}

const BASE_UNIT_PATHS := {
	CardData.Suit.SPADE: "res://assets/sprites/units/Wyvern.png",
	CardData.Suit.HEART: "res://assets/sprites/units/Phoenix.png",
	CardData.Suit.CLUB: "res://assets/sprites/units/BaseGolem.png",
	CardData.Suit.DIAMOND: "res://assets/sprites/units/BaseElf.png",
}

const SUIT_PASCAL := {
	CardData.Suit.SPADE: "Wyvern",
	CardData.Suit.HEART: "Phoenix",
	CardData.Suit.CLUB: "Golem",
	CardData.Suit.DIAMOND: "Elf",
}

const SHORT_NAME_OVERRIDES := {
	"Herbalist Monk": "HERB MONK",
	"Militia Woodsman": "WOODSMAN",
	"Village Hunter": "HUNTER",
	"Apprentice Seer": "MOON SEER",
	"Town Halberdier": "HALBERDIER",
	"Forester Bowman": "BOWMAN",
	"Cloaked Hermit": "HERMIT",
	"Brigandine Guard": "BRIG. GUARD",
	"Merchant Baron": "BARON",
	"Court Minstrel": "MINSTREL",
	"Highland Berserker": "BERSERKER",
	"Siege Arbalest": "ARBALEST",
	"Fur-Mantled Duke": "ROYAL DUKE",
	"Court Astrologer": "ASTROLOGER",
	"Shadow Brigand": "BRIGAND",
	"Knight Hospitaller": "HOSPITALLER",
	"Crusader Knight": "CRUSADER",
	"Royal Archwizard": "ARCHWIZARD",
	"Longbow Captain": "LONGBOW CPT",
	"Sovereign King": "SOVEREIGN",
	"Warlock Regent": "WARLOCK",
	# Four-of-a-Kind Champion
	"High Chamberlain": "CHAMBERLAIN",
	"Runic Enchanter": "ENCHANTER",
	"Ironclad Champion": "IRON CHAMP",
	"Crown Marksman": "CROWN MARK",
	# Myth Tier 8 (Five of a Kind)
	"Grand Marshal": "MARSHAL",
	"Imperial Elector": "ELECTOR",
	"Dread Inquisitor": "INQUISITOR",
	"Seraphic Canon": "SERAPH CANON",
	"Bastion Warden": "BASTION WRD",
	"Hawk-Eye Falconer": "FALCONER",
	# Myth Tier 9 (Four of a Kind Flush / Flush House)
	"Eclipse Hierophant": "HIEROPHANT",
	"Solar Augustus": "AUGUSTUS",
	"Phantom Templar": "TEMPLAR",
	"Siege Juggernaut": "JUGGERNAUT",
	"Storm Arbalest": "STORM ARB",
	"Abyssal Sovereign": "ABYSS SOV",
	"Sacred Patriarch": "PATRIARCH",
	"Highland Warlord": "WARLORD",
	"Starlight Warden": "STAR WARDEN",
	# Myth Tier 10 (Five of a Kind Flush)
	"God-Emperor Sol": "EMPEROR SOL",
	"Astral Demigod": "DEMIGOD",
	"Eternal Nightlord": "NIGHTLORD",
	"Radiant Archangel": "ARCHANGEL",
	"Immortal Paladin": "IMMORTAL",
	"Celestial Ranger": "CELESTIAL",
	# Impossible Celestial (Tier 11)
	"Astral Seraph-Blade": "SERAPH BLADE",
	"Seraphic Archbishop": "ARCHBISHOP",
	"Astral Titan Paladin": "TITAN PALADIN",
	"Star-Bow Sovereign": "STARBOW SOV",
	"Void Astral Oracle": "VOID ORACLE",
	"Cosmic Emperor Sol": "COSMIC SOL",
	# Impossible Divine (Tier 12-13)
	"Cosmic God-Slayer": "GOD-SLAYER",
	"Immortal Arch-Seraph": "ARCH-SERAPH",
	"Eternal Citadel": "CITADEL",
	"Orion Transcendent": "ORION",
	"Eternity Weaver": "ETERNITY",
	"Sol Invictus Deity": "SOL INVICTUS",
}

# 3x5 micro pixel font (each string is 5 rows of 3-4 bits using '#' and '.')
const GLYPHS := {
	"A": [".#.", "#.#", "###", "#.#", "#.#"],
	"B": ["##.", "#.#", "##.", "#.#", "##."],
	"C": [".##", "#..", "#..", "#..", ".##"],
	"D": ["##.", "#.#", "#.#", "#.#", "##."],
	"E": ["###", "#..", "##.", "#..", "###"],
	"F": ["###", "#..", "##.", "#..", "#.."],
	"G": [".##", "#..", "#.#", "#.#", ".##"],
	"H": ["#.#", "#.#", "###", "#.#", "#.#"],
	"I": ["#", "#", "#", "#", "#"],
	"J": ["..#", "..#", "..#", "#.#", ".#."],
	"K": ["#.#", "#.#", "##.", "#.#", "#.#"],
	"L": ["#..", "#..", "#..", "#..", "###"],
	"M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"],
	"N": ["###", "#.#", "#.#", "#.#", "#.#"],
	"O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"P": ["##.", "#.#", "##.", "#..", "#.."],
	"Q": [".##.", "#..#", "#..#", "#.#.", ".#.#"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"S": [".##", "#..", ".#.", "..#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."],
	"W": ["#...#", "#...#", "#.#.#", "##.##", "#...#"],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
	"Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
	"Z": ["###", "..#", ".#.", "#..", "###"],
	"0": ["###", "#.#", "#.#", "#.#", "###"],
	"1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["##.", "..#", ".#.", "#..", "###"],
	"3": ["##.", "..#", ".#.", "..#", "##."],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"5": ["###", "#..", "##.", "..#", "##."],
	"6": [".##", "#..", "###", "#.#", "###"],
	"7": ["###", "..#", ".#.", ".#.", ".#."],
	"8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "##."],
	".": ["...", "...", "...", "...", ".#."],
	"-": ["...", "...", "###", "...", "..."],
	"+": ["...", ".#.", "###", ".#.", "..."],
	"*": ["..#..", "#.#.#", ".###.", "#.#.#", "..#.."],
	" ": ["..", "..", "..", "..", ".."],
}

const SUIT_PIPS := {
	CardData.Suit.SPADE: [
		"...#...",
		"..###..",
		".#####.",
		"#######",
		"#######",
		".##.##.",
		"..###..",
	],
	CardData.Suit.HEART: [
		".##.##.",
		"#######",
		"#######",
		"#######",
		".#####.",
		"..###..",
		"...#...",
	],
	CardData.Suit.CLUB: [
		"..###..",
		"..###..",
		".#.#.#.",
		"#######",
		"##.#.##",
		"...#...",
		"..###..",
	],
	CardData.Suit.DIAMOND: [
		"...#...",
		"..###..",
		".#####.",
		"#######",
		".#####.",
		"..###..",
		"...#...",
	],
}

const MINI_SUIT_PIPS := {
	CardData.Suit.SPADE: [
		"..#..",
		".###.",
		"#####",
		".#.#.",
		"..#..",
	],
	CardData.Suit.HEART: [
		".#.#.",
		"#####",
		"#####",
		".###.",
		"..#..",
	],
	CardData.Suit.CLUB: [
		"..#..",
		".###.",
		"##.##",
		"..#..",
		".###.",
	],
	CardData.Suit.DIAMOND: [
		"..#..",
		".###.",
		"#####",
		".###.",
		"..#..",
	],
}

const SUN_PIP := [
	"#..#..#",
	"..###..",
	".#####.",
	"#######",
	".#####.",
	"..###..",
	"#..#..#",
]

const MOON_PIP := [
	"..####.",
	".###...",
	"###....",
	"###....",
	"###....",
	".###...",
	"..####.",
]


static func get_card_key(card: CardData) -> String:
	if card == null:
		return "null"
	var inh_mask := 0
	for s in card.inherited_suits:
		var si := int(s)
		if si >= 0 and si < 4:
			inh_mask |= (1 << si)
	return "%d_%d_%d_%d_%d_%d_%d" % [
		int(card.suit),
		int(card.rank),
		1 if card.is_joker else 0,
		1 if card.is_moon_joker() else 0,
		int(card.ascended_form),
		int(card.evolution_tier),
		inh_mask,
	]


static func make_card(
	suit: int,
	rank: int = 14,
	is_joker: bool = false,
	is_moon: bool = false,
	ascended_form: CardData.AscendedForm = CardData.AscendedForm.NONE,
	evolution_tier: int = 1
) -> CardData:
	var c := CardData.new()
	c.suit = suit as CardData.Suit
	c.rank = clampi(rank, 2, 14)
	c.is_joker = is_joker
	c.is_moon_variant = is_moon
	c.ascended_form = ascended_form
	c.evolution_tier = maxi(1, evolution_tier)
	c.card_name = CardData.get_creature_name_for(suit, ascended_form, is_joker, is_moon)
	return c


static func get_representative_card_texture(
	suit: int,
	rank: int = 14,
	is_joker: bool = false,
	is_moon: bool = false,
	ascended_form: CardData.AscendedForm = CardData.AscendedForm.NONE,
	evolution_tier: int = 1
) -> Texture2D:
	return get_card_texture(make_card(suit, rank, is_joker, is_moon, ascended_form, evolution_tier))


static func load_icon_spec(spec: String) -> Texture2D:
	if spec.begins_with("card:"):
		var parts := spec.split(":")
		if parts.size() >= 2:
			var kind := parts[1]
			var form := CardData.AscendedForm.NONE
			var evo_tier := 1
			if parts.size() >= 4:
				match parts[3]:
					"straight_avatar": form = CardData.AscendedForm.STRAIGHT_AVATAR; evo_tier = 3
					"greater_flush": form = CardData.AscendedForm.GREATER_FLUSH; evo_tier = 4
					"full_house_paragon": form = CardData.AscendedForm.FULL_HOUSE_PARAGON; evo_tier = 4
					"champion": form = CardData.AscendedForm.FOUR_KIND_CHAMPION; evo_tier = 5
					"sovereign": form = CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN; evo_tier = 6
					"monarch": form = CardData.AscendedForm.ROYAL_MONARCH; evo_tier = 7
					"myth_five": form = CardData.AscendedForm.MYTH_FIVE_KIND; evo_tier = 8
					"myth_four_flush": form = CardData.AscendedForm.MYTH_FOUR_FLUSH; evo_tier = 9
					"myth_flush_house": form = CardData.AscendedForm.MYTH_FLUSH_HOUSE; evo_tier = 9
					"myth_five_flush": form = CardData.AscendedForm.MYTH_FIVE_FLUSH; evo_tier = 10
					"imp_celestial": form = CardData.AscendedForm.IMPOSSIBLE_CELESTIAL; evo_tier = 11
					"imp_divine": form = CardData.AscendedForm.IMPOSSIBLE_DIVINE; evo_tier = 13
			if kind == "joker_sun":
				return get_representative_card_texture(CardData.Suit.SPADE, 14, true, false, form, evo_tier)
			if kind == "joker_moon":
				return get_representative_card_texture(CardData.Suit.SPADE, 14, true, true, form, evo_tier)
			var rank := int(parts[2]) if parts.size() >= 3 else 14
			match kind:
				"spade": return get_representative_card_texture(CardData.Suit.SPADE, rank, false, false, form, evo_tier)
				"heart": return get_representative_card_texture(CardData.Suit.HEART, rank, false, false, form, evo_tier)
				"club": return get_representative_card_texture(CardData.Suit.CLUB, rank, false, false, form, evo_tier)
				"diamond": return get_representative_card_texture(CardData.Suit.DIAMOND, rank, false, false, form, evo_tier)
	if spec != "" and ResourceLoader.exists(spec):
		return load(spec) as Texture2D
	return null


static func get_card_texture(card: CardData) -> Texture2D:
	if card == null:
		return null
	var key := get_card_key(card)
	if _card_cache.has(key):
		return _card_cache[key] as Texture2D
	var img := _render_card_image(card)
	var tex := ImageTexture.create_from_image(img)
	tex.resource_name = "card_%s" % key
	_card_cache[key] = tex
	return tex


static func _get_unit_sprite_path(card: CardData) -> String:
	var form_prefix := CardData.get_form_portrait_prefix(card.ascended_form)
	if card.is_joker:
		if form_prefix != "":
			var j_pascal := "MoonJoker" if card.is_moon_joker() else "SunJoker"
			var j_path := "res://assets/sprites/units/%s%s.png" % [form_prefix, j_pascal]
			if ResourceLoader.exists(j_path):
				return j_path
		return "res://assets/sprites/units/moonJoker.png" if card.is_moon_joker() else "res://assets/sprites/units/sunJoker.png"

	if form_prefix != "":
		var s_pascal := str(SUIT_PASCAL.get(card.suit, "Wyvern"))
		var evo_path := "res://assets/sprites/units/%s%s.png" % [form_prefix, s_pascal]
		if ResourceLoader.exists(evo_path):
			return evo_path

	return str(BASE_UNIT_PATHS.get(card.suit, "res://assets/sprites/units/Wyvern.png"))


static func _get_trimmed_portrait(path: String) -> Image:
	if _portrait_cache.has(path):
		return _portrait_cache[path] as Image
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var src := tex.get_image()
	if src == null or src.is_empty():
		return null
	if src.is_compressed():
		src.decompress()
	if src.get_format() != Image.FORMAT_RGBA8:
		src.convert(Image.FORMAT_RGBA8)

	var w := src.get_width()
	var h := src.get_height()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for y in range(h):
		for x in range(w):
			if src.get_pixel(x, y).a > 0.08:
				if x < min_x: min_x = x
				if y < min_y: min_y = y
				if x > max_x: max_x = x
				if y > max_y: max_y = y
	if max_x < min_x or max_y < min_y:
		return null
	var region := Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)
	var cropped := src.get_region(region)
	_portrait_cache[path] = cropped
	return cropped


static func _resolve_theme(card: CardData) -> Dictionary:
	var tier := maxi(1, card.evolution_tier)
	var is_merged := tier >= 2 or card.ascended_form != CardData.AscendedForm.NONE
	var is_moon := card.is_moon_joker()

	var bg_top := Color("121426")
	var bg_bot := Color("202442")
	var brick_col := Color("2a2f56")
	var mote_col := Color("9ab0ff")
	var pillar_col := Color("1b1e3b")

	if card.is_joker:
		if is_moon:
			bg_top = Color("131028")
			bg_bot = Color("292050")
			brick_col = Color("3a2f70")
			mote_col = Color("cbb8ff")
			pillar_col = Color("1f1940")
		else:
			bg_top = Color("28120c")
			bg_bot = Color("4a2214")
			brick_col = Color("64311c")
			mote_col = Color("ffda6b")
			pillar_col = Color("381910")
	else:
		match card.suit:
			CardData.Suit.SPADE:
				bg_top = Color("121324")
				bg_bot = Color("22243e")
				brick_col = Color("2f3354")
				mote_col = Color("b69cff")
				pillar_col = Color("191b30")
			CardData.Suit.HEART:
				bg_top = Color("241015")
				bg_bot = Color("421b22")
				brick_col = Color("5a262e")
				mote_col = Color("ffc978")
				pillar_col = Color("32141a")
			CardData.Suit.CLUB:
				bg_top = Color("131d17")
				bg_bot = Color("223328")
				brick_col = Color("304738")
				mote_col = Color("9cd698")
				pillar_col = Color("1a2720")
			CardData.Suit.DIAMOND:
				bg_top = Color("0d2022")
				bg_bot = Color("1a3b3b")
				brick_col = Color("25504f")
				mote_col = Color("7ce8dc")
				pillar_col = Color("142c2d")

	# Border & metallic accent scale with merge tier (or card rarity when unmerged)
	var frame_hi := Color("d49a52")
	var frame_mid := Color("9a622a")
	var frame_lo := Color("5a3414")
	var trim_col := Color("cfa054")
	var aura_col := Color(0.0, 0.0, 0.0, 0.0)
	var gem_col := Color("b88b48")

	if is_merged:
		var eff_tier := tier
		var form := card.ascended_form
		match form:
			CardData.AscendedForm.STRAIGHT_AVATAR: eff_tier = maxi(eff_tier, 3)
			CardData.AscendedForm.GREATER_FLUSH, CardData.AscendedForm.FULL_HOUSE_PARAGON: eff_tier = maxi(eff_tier, 4)
			CardData.AscendedForm.FOUR_KIND_CHAMPION: eff_tier = maxi(eff_tier, 5)
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: eff_tier = maxi(eff_tier, 6)
			CardData.AscendedForm.ROYAL_MONARCH: eff_tier = maxi(eff_tier, 7)
			CardData.AscendedForm.MYTH_FIVE_KIND: eff_tier = maxi(eff_tier, 8)
			CardData.AscendedForm.MYTH_FOUR_FLUSH, CardData.AscendedForm.MYTH_FLUSH_HOUSE: eff_tier = maxi(eff_tier, 9)
			CardData.AscendedForm.MYTH_FIVE_FLUSH: eff_tier = maxi(eff_tier, 10)
			CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: eff_tier = maxi(eff_tier, 11)
			CardData.AscendedForm.IMPOSSIBLE_DIVINE: eff_tier = maxi(eff_tier, 13)

		if form == CardData.AscendedForm.IMPOSSIBLE_DIVINE or eff_tier >= 12:
			bg_top = Color("071528")
			bg_bot = Color("123254")
			brick_col = Color("1c4a76")
			pillar_col = Color("0b223e")
			mote_col = Color("a6ffff")
			frame_hi = Color("ffffff")
			frame_mid = Color("46e6ff")
			frame_lo = Color("184e7a")
			trim_col = Color("ffe875")
			aura_col = Color(0.45, 0.96, 1.0, 0.62)
			gem_col = Color("ffe869")
		elif form == CardData.AscendedForm.IMPOSSIBLE_CELESTIAL or eff_tier >= 11:
			bg_top = Color("09142c")
			bg_bot = Color("182e56")
			brick_col = Color("244278")
			pillar_col = Color("102042")
			mote_col = Color("86e8ff")
			frame_hi = Color("e0fcff")
			frame_mid = Color("36b8e8")
			frame_lo = Color("1a4270")
			trim_col = Color("ffd864")
			aura_col = Color(0.36, 0.86, 1.0, 0.56)
			gem_col = Color("6cf2ff")
		elif form == CardData.AscendedForm.MYTH_FIVE_FLUSH or eff_tier >= 10:
			bg_top = Color("160a2c")
			bg_bot = Color("2e144a")
			brick_col = Color("441c68")
			pillar_col = Color("220f3c")
			mote_col = Color("96fff8")
			frame_hi = Color("fff8c4")
			frame_mid = Color("f04892")
			frame_lo = Color("4a165e")
			trim_col = Color("fff080")
			aura_col = Color(1.0, 0.82, 0.45, 0.54)
			gem_col = Color("72fff4")
		elif form == CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			bg_top = Color("2a0812")
			bg_bot = Color("4c1222")
			brick_col = Color("681c30")
			pillar_col = Color("390c18")
			mote_col = Color("ffd868")
			frame_hi = Color("ffea7a")
			frame_mid = Color("d91c38")
			frame_lo = Color("600818")
			trim_col = Color("ffe05c")
			aura_col = Color(1.0, 0.24, 0.36, 0.48)
			gem_col = Color("ff2e52")
		elif form == CardData.AscendedForm.MYTH_FOUR_FLUSH or eff_tier == 9:
			bg_top = Color("1e092a")
			bg_bot = Color("3b1256")
			brick_col = Color("521c74")
			pillar_col = Color("2b0e3e")
			mote_col = Color("ffa8f4")
			frame_hi = Color("ffa6f4")
			frame_mid = Color("c22bd8")
			frame_lo = Color("4c106e")
			trim_col = Color("ff7ae4")
			aura_col = Color(1.0, 0.25, 0.85, 0.46)
			gem_col = Color("ff3fd6")
		elif form == CardData.AscendedForm.MYTH_FIVE_KIND or eff_tier == 8:
			bg_top = Color("0a1c2e")
			bg_bot = Color("163d58")
			brick_col = Color("1f5274")
			pillar_col = Color("102d44")
			mote_col = Color("96ffff")
			frame_hi = Color("a6ffff")
			frame_mid = Color("26b8dc")
			frame_lo = Color("124468")
			trim_col = Color("ffe66d")
			aura_col = Color(0.24, 0.94, 1.0, 0.44)
			gem_col = Color("4ef6ff")
		elif eff_tier >= 7:
			frame_hi = Color("ffe67a")
			frame_mid = Color("d83a56")
			frame_lo = Color("6b1224")
			trim_col = Color("ffdf68")
			aura_col = Color(1.0, 0.78, 0.28, 0.42)
			gem_col = Color("ff4d6d")
		elif eff_tier == 6:
			frame_hi = Color("9ef5ff")
			frame_mid = Color("9052e0")
			frame_lo = Color("3c1c72")
			trim_col = Color("7af2ff")
			aura_col = Color(0.55, 0.85, 1.0, 0.38)
			gem_col = Color("5ef2ff")
		elif eff_tier == 5:
			frame_hi = Color("ffd166")
			frame_mid = Color("e06626")
			frame_lo = Color("6e280b")
			trim_col = Color("ffae42")
			aura_col = Color(1.0, 0.56, 0.18, 0.34)
			gem_col = Color("ff8038")
		elif eff_tier == 4:
			frame_hi = Color("e0b2ff")
			frame_mid = Color("8c48c8")
			frame_lo = Color("421b6b")
			trim_col = Color("d59cff")
			aura_col = Color(0.75, 0.45, 1.0, 0.32)
			gem_col = Color("c57bff")
		elif eff_tier == 3:
			frame_hi = Color("9ef2de")
			frame_mid = Color("34968c")
			frame_lo = Color("164a46")
			trim_col = Color("78ecd4")
			aura_col = Color(0.36, 0.90, 0.80, 0.28)
			gem_col = Color("5ae6cf")
		else:
			frame_hi = Color("e4ecf5")
			frame_mid = Color("8a9ab0")
			frame_lo = Color("424c5c")
			trim_col = Color("cfdceb")
			aura_col = Color(0.74, 0.84, 0.98, 0.24)
			gem_col = Color("a6c8f0")
	elif card.is_joker:
		if is_moon:
			frame_hi = Color("c7b3ff")
			frame_mid = Color("6a50a8")
			frame_lo = Color("32225a")
			trim_col = Color("b69eff")
			aura_col = Color(0.58, 0.48, 0.98, 0.26)
			gem_col = Color("9a82ff")
		else:
			frame_hi = Color("ffe272")
			frame_mid = Color("c85c28")
			frame_lo = Color("662210")
			trim_col = Color("ffd252")
			aura_col = Color(1.0, 0.72, 0.24, 0.26)
			gem_col = Color("ffbe3d")
	elif card.rank >= 14:
		frame_hi = Color("ffe272")
		frame_mid = Color("c88d2c")
		frame_lo = Color("6e4410")
		trim_col = Color("ffd65c")
		gem_col = Color("ffcf48")
	elif card.rank >= 11:
		frame_hi = Color("e2ba64")
		frame_mid = Color("4a74b8")
		frame_lo = Color("243c6a")
		trim_col = Color("76a8ec")
		gem_col = Color("5e9cf0")
	elif card.rank >= 7:
		frame_hi = Color("d8aa58")
		frame_mid = Color("4a885c")
		frame_lo = Color("224a30")
		trim_col = Color("74c488")
		gem_col = Color("58b872")

	return {
		"bg_top": bg_top,
		"bg_bot": bg_bot,
		"brick_col": brick_col,
		"mote_col": mote_col,
		"pillar_col": pillar_col,
		"frame_hi": frame_hi,
		"frame_mid": frame_mid,
		"frame_lo": frame_lo,
		"trim_col": trim_col,
		"aura_col": aura_col,
		"gem_col": gem_col,
		"is_merged": is_merged,
	}


static func _render_card_image(card: CardData) -> Image:
	var img := Image.create(CARD_W, CARD_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var theme := _resolve_theme(card)
	var ink := Color("120b09")

	# 1. Portrait backdrop + stone floor + atmospheric details inside (5..58, 5..79)
	_draw_backdrop(img, card, theme)

	# 2. Radiant halo behind merged or Joker characters
	var aura_col: Color = theme["aura_col"]
	if aura_col.a > 0.01:
		var is_myth := card.ascended_form in [
			CardData.AscendedForm.MYTH_FIVE_KIND,
			CardData.AscendedForm.MYTH_FOUR_FLUSH,
			CardData.AscendedForm.MYTH_FLUSH_HOUSE,
			CardData.AscendedForm.MYTH_FIVE_FLUSH,
			CardData.AscendedForm.IMPOSSIBLE_CELESTIAL,
			CardData.AscendedForm.IMPOSSIBLE_DIVINE,
		]
		_draw_aura(img, Vector2(31.5, 49.0), 26.0 if is_myth else 23.0, aura_col)

	# 3. Ground shadow + real medieval pixel unit portrait
	_draw_unit_portrait(img, card)

	# 4. Nameplate bar at the bottom (y = 80..91)
	_draw_nameplate(img, card, theme)

	# 5. Sculpted outer card frame & corner rivets
	_draw_frame(img, card, theme, ink)

	# 6. Top-left rank & suit badge + top-right mirror/merge-tier badge
	_draw_corner_badges(img, card, theme)

	return img


static func _draw_backdrop(img: Image, card: CardData, theme: Dictionary) -> void:
	var bg_top: Color = theme["bg_top"]
	var bg_bot: Color = theme["bg_bot"]
	var brick_col: Color = theme["brick_col"]
	var pillar_col: Color = theme["pillar_col"]
	var mote_col: Color = theme["mote_col"]

	for y in range(PORTRAIT_Y0, PORTRAIT_Y0 + PORTRAIT_H):
		var t := float(y - PORTRAIT_Y0) / float(PORTRAIT_H - 1)
		var base_c := bg_top.lerp(bg_bot, t)
		for x in range(PORTRAIT_X0, PORTRAIT_X0 + PORTRAIT_W):
			var c := base_c
			# Subtle dithered bands
			if (y == 18 or y == 19 or y == 42 or y == 43) and ((x + y) % 2 == 0):
				c = c.darkened(0.14)
			# Side stone/forest pillars for depth
			if (x >= 8 and x <= 11) or (x >= 52 and x <= 55):
				if y >= 16 and y < 70:
					c = c.lerp(pillar_col, 0.55)
					if y % 8 == 0:
						c = c.darkened(0.16)
			img.set_pixel(x, y, c)

	# Stone brick floor at y = 71..79
	var mortar := bg_bot.darkened(0.38)
	for y in range(71, 80):
		for x in range(PORTRAIT_X0, PORTRAIT_X0 + PORTRAIT_W):
			var is_mortar := (y == 71 or y == 74 or y == 77)
			if not is_mortar:
				var shift := 0 if ((y - 71) / 3) % 2 == 0 else 4
				if ((x + shift) % 8) == 0:
					is_mortar = true
			img.set_pixel(x, y, mortar if is_mortar else brick_col)

	# Ground oval shadow under unit feet
	for dy in range(-2, 3):
		for dx in range(-12, 13):
			var d := (float(dx * dx) / 144.0) + (float(dy * dy) / 5.0)
			if d <= 1.0:
				var px := 32 + dx
				var py := FLOOR_Y + dy
				if px >= PORTRAIT_X0 and px < PORTRAIT_X0 + PORTRAIT_W and py >= 70 and py < 80:
					var old_c := img.get_pixel(px, py)
					img.set_pixel(px, py, old_c.lerp(Color(0.03, 0.02, 0.04, 1.0), 0.58))

	# Subtle atmospheric motes
	var motes := [Vector2i(14, 34), Vector2i(49, 28), Vector2i(12, 58), Vector2i(50, 56)]
	if bool(theme["is_merged"]) or card.is_joker:
		motes.append_array([Vector2i(21, 24), Vector2i(43, 25), Vector2i(16, 46), Vector2i(47, 45)])
	for m in motes:
		if m.x >= PORTRAIT_X0 and m.x < PORTRAIT_X0 + PORTRAIT_W and m.y >= PORTRAIT_Y0 and m.y < 70:
			img.set_pixel(m.x, m.y, mote_col)


static func _draw_aura(img: Image, center: Vector2, radius: float, aura_col: Color) -> void:
	for y in range(PORTRAIT_Y0, 76):
		for x in range(PORTRAIT_X0, PORTRAIT_X0 + PORTRAIT_W):
			var dist := Vector2(float(x), float(y)).distance_to(center)
			if dist < radius:
				var falloff := 1.0 - (dist / radius)
				var strength := falloff * falloff * aura_col.a
				# Subtle pixel dither on outer edge
				if falloff < 0.45 and ((x + y) % 2 == 0):
					strength *= 0.55
				var bg := img.get_pixel(x, y)
				img.set_pixel(x, y, bg.lerp(Color(aura_col.r, aura_col.g, aura_col.b, 1.0), strength))


static func _draw_unit_portrait(img: Image, card: CardData) -> void:
	var path := _get_unit_sprite_path(card)
	var sprite_img := _get_trimmed_portrait(path)
	if sprite_img == null or sprite_img.is_empty():
		return

	var sw := sprite_img.get_width()
	var sh := sprite_img.get_height()
	var max_w := 52.0
	var max_h := 58.0
	if sw > int(max_w) or sh > int(max_h):
		var sc := minf(max_w / float(sw), max_h / float(sh))
		var nw := maxi(1, int(floor(float(sw) * sc)))
		var nh := maxi(1, int(floor(float(sh) * sc)))
		sprite_img = sprite_img.duplicate()
		sprite_img.resize(nw, nh, Image.INTERPOLATE_NEAREST)
		sw = nw
		sh = nh

	var dst_x := (CARD_W - sw) / 2
	var dst_y := FLOOR_Y - sh + 1
	dst_y = maxi(PORTRAIT_Y0 + 3, dst_y)

	for sy in range(sh):
		var py := dst_y + sy
		if py < PORTRAIT_Y0 or py >= NAME_BAR_Y - 1:
			continue
		for sx in range(sw):
			var px := dst_x + sx
			if px < PORTRAIT_X0 or px >= PORTRAIT_X0 + PORTRAIT_W:
				continue
			var sp := sprite_img.get_pixel(sx, sy)
			if sp.a <= 0.05:
				continue
			if sp.a >= 0.98:
				img.set_pixel(px, py, sp)
			else:
				var bg := img.get_pixel(px, py)
				img.set_pixel(px, py, bg.blend(sp))


static func _get_display_name(card: CardData) -> String:
	var raw := card.card_name.strip_edges()
	if raw == "":
		raw = CardData.get_creature_name_for(card.suit, card.ascended_form, card.is_joker, card.is_moon_joker())
	if card.ascended_form != CardData.AscendedForm.NONE:
		raw = CardData.get_creature_name_for(card.suit, card.ascended_form, card.is_joker, card.is_moon_joker())
	if SHORT_NAME_OVERRIDES.has(raw):
		return str(SHORT_NAME_OVERRIDES[raw])
	return raw.to_upper()


static func _draw_nameplate(img: Image, card: CardData, theme: Dictionary) -> void:
	var trim_col: Color = theme["trim_col"]
	var plate_bg := Color("161015")
	var plate_hi := Color("241a22")
	for x in range(PORTRAIT_X0, PORTRAIT_X0 + PORTRAIT_W):
		img.set_pixel(x, NAME_BAR_Y - 1, trim_col)
		for y in range(NAME_BAR_Y, NAME_BAR_Y + NAME_BAR_H):
			img.set_pixel(x, y, plate_hi if y == NAME_BAR_Y else plate_bg)

	var label := _get_display_name(card)
	# Ensure label fits inside 52px width; truncate gracefully if custom name is long
	while label.length() > 4 and _measure_pixel_text(label) > 52:
		label = label.substr(0, label.length() - 1)
	var tw := _measure_pixel_text(label)
	var tx := (CARD_W - tw) / 2
	var ty := NAME_BAR_Y + 3
	var text_col := Color("ffe270") if (bool(theme["is_merged"]) or card.is_joker) else Color("f7ecd0")
	_draw_pixel_text(img, label, tx, ty, text_col)


static func _draw_frame(img: Image, card: CardData, theme: Dictionary, ink: Color) -> void:
	var hi: Color = theme["frame_hi"]
	var mid: Color = theme["frame_mid"]
	var lo: Color = theme["frame_lo"]
	var gem: Color = theme["gem_col"]

	for y in range(CARD_H):
		for x in range(CARD_W):
			# Chamfered 2px outer corners
			if (x == 0 or x == CARD_W - 1) and (y <= 1 or y >= CARD_H - 2):
				continue
			if (x == 1 or x == CARD_W - 2) and (y == 0 or y == CARD_H - 1):
				continue

			var is_outer := (x == 0 or x == CARD_W - 1 or y == 0 or y == CARD_H - 1)
			if not is_outer:
				if (x == 1 or x == CARD_W - 2) and (y == 1 or y == CARD_H - 2):
					is_outer = true
			if is_outer:
				img.set_pixel(x, y, ink)
				continue

			var in_border := (x <= 4 or x >= CARD_W - 5 or y <= 4 or y >= CARD_H - 5)
			if not in_border:
				continue

			if x == 4 or x == CARD_W - 5 or y == 4 or y == CARD_H - 5:
				img.set_pixel(x, y, ink)
			elif x == 1 or y == 1:
				img.set_pixel(x, y, hi)
			elif x == CARD_W - 2 or y == CARD_H - 2:
				img.set_pixel(x, y, lo)
			elif x == 2 or y == 2:
				img.set_pixel(x, y, mid)
			else:
				img.set_pixel(x, y, lo.lerp(mid, 0.45))

	# 4 corner metallic studs / gems
	for pt in [Vector2i(2, 2), Vector2i(CARD_W - 4, 2), Vector2i(2, CARD_H - 4), Vector2i(CARD_W - 4, CARD_H - 4)]:
		img.set_pixel(pt.x, pt.y, gem.lightened(0.25))
		img.set_pixel(pt.x + 1, pt.y, gem)
		img.set_pixel(pt.x, pt.y + 1, gem)
		img.set_pixel(pt.x + 1, pt.y + 1, gem.darkened(0.25))

	# Top center jewel/crown accent on Ace, Joker, or Merged Tier >= 3
	var eff_tier := maxi(1, card.evolution_tier)
	var is_crowned_form := card.ascended_form in [
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN,
		CardData.AscendedForm.ROYAL_MONARCH,
		CardData.AscendedForm.MYTH_FIVE_KIND,
		CardData.AscendedForm.MYTH_FOUR_FLUSH,
		CardData.AscendedForm.MYTH_FLUSH_HOUSE,
		CardData.AscendedForm.MYTH_FIVE_FLUSH,
		CardData.AscendedForm.IMPOSSIBLE_CELESTIAL,
		CardData.AscendedForm.IMPOSSIBLE_DIVINE,
	]
	if eff_tier >= 6 or is_crowned_form:
		# Tiny golden crown at top center (with center gem on Myth forms)
		var crown := [
			"#.#.#",
			"#####",
			"#####",
		]
		var is_myth_crown := eff_tier >= 8 or card.ascended_form in [
			CardData.AscendedForm.MYTH_FIVE_KIND,
			CardData.AscendedForm.MYTH_FOUR_FLUSH,
			CardData.AscendedForm.MYTH_FLUSH_HOUSE,
			CardData.AscendedForm.MYTH_FIVE_FLUSH,
			CardData.AscendedForm.IMPOSSIBLE_CELESTIAL,
			CardData.AscendedForm.IMPOSSIBLE_DIVINE,
		]
		for cy in range(crown.size()):
			var row: String = crown[cy]
			for cx in range(row.length()):
				if row[cx] == "#":
					var px := 29 + cx
					var py := 1 + cy
					var px_col := Color("ffe869") if cy < 2 else Color("d99826")
					if is_myth_crown and cy == 1 and cx == 2:
						px_col = gem.lightened(0.3)
					img.set_pixel(px, py, px_col)
	elif card.rank >= 14 or card.is_joker or bool(theme["is_merged"]):
		for dy in range(-1, 2):
			for dx in range(-2, 3):
				if abs(dx) + abs(dy) <= 2:
					img.set_pixel(31 + dx, 2 + dy, gem.lightened(0.25) if dy <= 0 else gem)


static func _draw_corner_badges(img: Image, card: CardData, theme: Dictionary) -> void:
	# Top-left parchment rank+suit corner tab (always visible in hand fan)
	_draw_parchment_tab(img, 3, 3, card)

	var tier := maxi(1, card.evolution_tier)
	var is_merged := bool(theme["is_merged"])

	if is_merged:
		# Top-right dark-gold tier pill: e.g. "*3" .. "*10"
		var pill_w := 21 if tier >= 10 else 18
		var pill_x := CARD_W - 4 - pill_w
		var pill_y := 3
		var pill_h := 11
		var trim: Color = theme["trim_col"]
		for py in range(pill_y, pill_y + pill_h):
			for px in range(pill_x, pill_x + pill_w):
				var is_edge := (px == pill_x or px == pill_x + pill_w - 1 or py == pill_y or py == pill_y + pill_h - 1)
				img.set_pixel(px, py, trim if is_edge else Color("160e18"))
		var tier_str := "*%d" % clampi(tier, 2, 13)
		var tw := _measure_pixel_text(tier_str)
		_draw_pixel_text(img, tier_str, pill_x + (pill_w - tw) / 2, pill_y + 3, Color("ffe364"))

		# Inherited secondary suits (if fused via Full House / multi-suit merge)
		var extra_suits: Array[int] = []
		for s in card.inherited_suits:
			var si := int(s)
			if (card.is_joker or si != int(card.suit)) and not extra_suits.has(si) and si >= 0 and si <= 3:
				extra_suits.append(si)
		for idx in range(mini(extra_suits.size(), 3)):
			var sx := 54 - idx * 6
			var sy := 15
			var s_id := extra_suits[idx]
			var s_col := Color("ff5c6a") if (s_id == CardData.Suit.HEART or s_id == CardData.Suit.DIAMOND) else Color("d8deef")
			_draw_pip_pattern(img, MINI_SUIT_PIPS.get(s_id, []), sx, sy, s_col, Color("120b09"))
	else:
		# Top-right mirrored parchment corner tab for classic playing-card balance
		_draw_parchment_tab(img, 47, 3, card)


static func _draw_parchment_tab(img: Image, x0: int, y0: int, card: CardData) -> void:
	var tab_w := 15 if card.is_joker else 14
	if card.is_joker and x0 > 30:
		x0 = CARD_W - 3 - tab_w
	var tab_h := 18
	var border_col := Color("2b1c12")
	var face_col := Color("f5e7c6")
	var shade_col := Color("d9c598")

	for py in range(y0, y0 + tab_h):
		for px in range(x0, x0 + tab_w):
			var edge := (px == x0 or px == x0 + tab_w - 1 or py == y0 or py == y0 + tab_h - 1)
			if edge:
				img.set_pixel(px, py, border_col)
			elif px == x0 + tab_w - 2 or py == y0 + tab_h - 2:
				img.set_pixel(px, py, shade_col)
			else:
				img.set_pixel(px, py, face_col)

	if card.is_joker:
		var j_txt := "JOK"
		var tw := _measure_pixel_text(j_txt)
		var j_col := Color("4b3598") if card.is_moon_joker() else Color("a83228")
		_draw_pixel_text(img, j_txt, x0 + (tab_w - tw) / 2, y0 + 2, j_col)
		var pip := MOON_PIP if card.is_moon_joker() else SUN_PIP
		var p_col := Color("5642b8") if card.is_moon_joker() else Color("d87a1c")
		_draw_pip_pattern(img, pip, x0 + (tab_w - 7) / 2, y0 + 9, p_col)
		return

	var r_txt := card.get_rank_label()
	var is_red := (card.suit == CardData.Suit.HEART or card.suit == CardData.Suit.DIAMOND)
	var ink_col := Color("ad222e") if is_red else Color("1d1924")
	var tw := _measure_pixel_text(r_txt)
	_draw_pixel_text(img, r_txt, x0 + (tab_w - tw) / 2, y0 + 2, ink_col)
	_draw_pip_pattern(img, SUIT_PIPS.get(card.suit, []), x0 + 3, y0 + 9, ink_col)


static func _draw_pip_pattern(img: Image, pattern: Array, x0: int, y0: int, col: Color, outline_col: Color = Color(0, 0, 0, 0)) -> void:
	if outline_col.a > 0.01:
		for ry in range(pattern.size()):
			var row: String = pattern[ry]
			for rx in range(row.length()):
				if row[rx] == "#":
					for oy in range(-1, 2):
						for ox in range(-1, 2):
							if ox == 0 and oy == 0:
								continue
							var px := x0 + rx + ox
							var py := y0 + ry + oy
							if px >= 1 and px < CARD_W - 1 and py >= 1 and py < CARD_H - 1:
								img.set_pixel(px, py, outline_col)
	for ry in range(pattern.size()):
		var row: String = pattern[ry]
		for rx in range(row.length()):
			if row[rx] == "#":
				var px := x0 + rx
				var py := y0 + ry
				if px >= 1 and px < CARD_W - 1 and py >= 1 and py < CARD_H - 1:
					img.set_pixel(px, py, col)


static func _measure_pixel_text(txt: String) -> int:
	var up := txt.to_upper()
	var total := 0
	for i in range(up.length()):
		var ch := up[i]
		var pat: Array = GLYPHS.get(ch, GLYPHS[" "])
		var gw: int = pat[0].length()
		total += gw
		if i < up.length() - 1:
			total += 1
	return total


static func _draw_pixel_text(img: Image, txt: String, x0: int, y0: int, col: Color) -> void:
	var up := txt.to_upper()
	var cx := x0
	for i in range(up.length()):
		var ch := up[i]
		var pat: Array = GLYPHS.get(ch, GLYPHS[" "])
		var gw: int = pat[0].length()
		for ry in range(pat.size()):
			var row: String = pat[ry]
			for rx in range(row.length()):
				if row[rx] == "#":
					var px := cx + rx
					var py := y0 + ry
					if px >= 1 and px < CARD_W - 1 and py >= 1 and py < CARD_H - 1:
						img.set_pixel(px, py, col)
		cx += gw + 1
