# res://scripts/ui/TavernOverlays.gd
class_name TavernOverlays
extends RefCounted

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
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
		"range": 46,
		"atk_cd": 0.55,
		"speed": 125,
		"stam": 25,
		"cd": 6.0,
		"tactic": "Dashes behind low-HP enemies to execute priority targets.",
		"icon": preload("res://assets/sprites/ui/codex_sheet/suit_spade.png"),
		"unit_tex": preload("res://assets/sprites/units/Wyvern.png"),
		"tavern_tex": preload("res://assets/sprites/units/Wyvern.png"),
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
		"tavern_tex": preload("res://assets/sprites/units/Phoenix.png"),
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
		"range": 44,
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
		"tavern_tex": preload("res://assets/sprites/units/BaseElf.png"),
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
	{"id": "four_kind", "label": "Champion ★5", "tier": 5, "ascended": CardData.AscendedForm.FOUR_KIND_CHAMPION, "inherit": "+22% (3 units)", "hand": "4 of a Kind"},
	{"id": "straight_flush", "label": "Sovereign ★6", "tier": 6, "ascended": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "inherit": "+28% (4 units)", "hand": "Straight Flush"},
	{"id": "royal_flush", "label": "Monarch ★7", "tier": 7, "ascended": CardData.AscendedForm.ROYAL_MONARCH, "inherit": "+35% (4 units)", "hand": "Royal Flush"},
	{"id": "myth_five", "label": "Myth Five ★8", "tier": 8, "ascended": CardData.AscendedForm.MYTH_FIVE_KIND, "inherit": "+40% (4 units)", "hand": "Myth: 5 of a Kind"},
	{"id": "myth_four_flush", "label": "Myth 4-Flush ★9", "tier": 9, "ascended": CardData.AscendedForm.MYTH_FOUR_FLUSH, "inherit": "+45% (3 units)", "hand": "Myth: 4 of a Kind Flush"},
	{"id": "myth_flush_house", "label": "Myth House ★9", "tier": 9, "ascended": CardData.AscendedForm.MYTH_FLUSH_HOUSE, "inherit": "+48% (4 units)", "hand": "Myth: Flush House"},
	{"id": "myth_apex", "label": "Myth Apex ★10", "tier": 10, "ascended": CardData.AscendedForm.MYTH_FIVE_FLUSH, "inherit": "+55% (4 units)", "hand": "Myth: 5 of a Kind Flush"},
	{"id": "imp_celestial", "label": "Celestial ★11", "tier": 11, "ascended": CardData.AscendedForm.IMPOSSIBLE_CELESTIAL, "inherit": "+62% (5 units)", "hand": "Impossible: Twin Trips / 6 of a Kind"},
	{"id": "imp_divine", "label": "Divine ★13", "tier": 13, "ascended": CardData.AscendedForm.IMPOSSIBLE_DIVINE, "inherit": "+76% (7 units)", "hand": "Impossible: Full Mansion / 7K / Octet"},
]

const POKER_HAND_ENTRIES := [
	{"name": "Royal Flush", "inherit": "+35% Stats (4 Sacrificed)", "reward": "Monarch ★7", "cards": ["10:S", "J:S", "Q:S", "K:S", "A:S"]},
	{"name": "Straight Flush", "inherit": "+28% Stats (4 Sacrificed)", "reward": "Sovereign ★6", "cards": ["5:H", "6:H", "7:H", "8:H", "9:H"]},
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
		"type": 0,
		"name": "Goblin Raider",
		"tier": "COMMON",
		"tag": "SWARM RUSHER",
		"tex": "res://assets/sprites/enemies/goblin.png",
		"hp": 40.0,
		"dmg": 8.0,
		"speed": 65,
		"range": "Melee (34px)",
		"bounty": 45,
		"orbs": 0,
		"hint": "Appears from Wave 1.",
		"desc": "Fast vanguard skirmisher that rushes in numbers to flank backline Marksmen and Medics.",
		"traits": "High Move Speed (65) · Swarm Packs (+2 extra spawns on Goblin Horde waves) · Weak solo HP.",
	},
	{
		"type": 1,
		"name": "Skeleton Knight",
		"tier": "COMMON",
		"tag": "ARMORED VANGUARD",
		"tex": "res://assets/sprites/enemies/skeleton_knight.png",
		"hp": 110.0,
		"dmg": 18.0,
		"speed": 38,
		"range": "Melee (34px)",
		"bounty": 95,
		"orbs": 0,
		"hint": "Appears from Wave 2.",
		"desc": "Heavy undead swordsman with high durability and punishing melee strikes.",
		"traits": "Sturdy Frontliner · Relentless march · Chance to drop Common/Rare Vault relics.",
	},
	{
		"type": 11,
		"name": "Skeleton Crossbowman",
		"tier": "COMMON",
		"tag": "RANGED MARKSMAN",
		"tex": "res://assets/sprites/enemies/skeleton_crossbow.png",
		"hp": 58.0,
		"dmg": 14.0,
		"speed": 50,
		"range": "Ranged (105px)",
		"bounty": 68,
		"orbs": 0,
		"hint": "Appears from Wave 2.",
		"desc": "Undead sharpshooter that halts at medium range to fire bone bolts across the battlefield.",
		"traits": "105px Ranged Attacks · Snipes behind vanguards · Fragile when flanked by Assassins.",
	},
	{
		"type": 2,
		"name": "Goblin Golem",
		"tier": "COMMON",
		"tag": "SIEGE COLOSSUS",
		"tex": "res://assets/sprites/enemies/EnemyGolem.png",
		"hp": 155.0,
		"dmg": 22.0,
		"speed": 32,
		"range": "Melee (38px)",
		"bounty": 135,
		"orbs": 0,
		"hint": "Appears from Wave 3.",
		"desc": "Towering siege brute with massive HP and devastating slams against frontline defenders.",
		"traits": "High HP & Base DMG · Slow Advance (32) · High Castle/Tower siege threat.",
	},
	{
		"type": 3,
		"name": "Elite Dread Knight",
		"tier": "ELITE",
		"tag": "ELITE VANGUARD",
		"tex": "res://assets/sprites/enemies/elite_knight.png",
		"hp": 270.0,
		"dmg": 34.0,
		"speed": 46,
		"range": "Melee (40px)",
		"bounty": 220,
		"orbs": 1,
		"hint": "Appears in Wave 5+ Elite & Boss waves.",
		"desc": "Black-armored champion commanding lethal heavy cleaves and relentless frontline pressure.",
		"traits": "Drops +1 Energy Orb · Tough Armored HP (270) · High single-target burst.",
	},
	{
		"type": 5,
		"name": "Elite Goblin Warboss",
		"tier": "ELITE",
		"tag": "ELITE BERSERKER",
		"tex": "res://assets/sprites/enemies/elite_goblin_warboss.png",
		"hp": 235.0,
		"dmg": 30.0,
		"speed": 56,
		"range": "Melee (38px)",
		"bounty": 210,
		"orbs": 1,
		"hint": "Appears in Wave 5+ Elite & Boss waves.",
		"desc": "Ferocious chieftain combining rapid pursuit speed with brutal warblade strikes.",
		"traits": "Fast Elite Speed (56) · Drops +1 Energy Orb · Relic drop chance.",
	},
	{
		"type": 6,
		"name": "Elite Siege Ogre",
		"tier": "ELITE",
		"tag": "ELITE JUGGERNAUT",
		"tex": "res://assets/sprites/enemies/elite_siege_ogre.png",
		"hp": 335.0,
		"dmg": 38.0,
		"speed": 36,
		"range": "Melee (42px)",
		"bounty": 240,
		"orbs": 1,
		"hint": "Appears in Wave 5+ Elite & Boss waves.",
		"desc": "Massive battering juggernaut built to shatter frontline tanks and fortifications.",
		"traits": "Highest Non-Boss HP (335) & DMG (38) · Drops +1 Energy Orb · Relic drop chance.",
	},
	{
		"type": 4,
		"name": "Abyssal Overlord",
		"tier": "BOSS",
		"tag": "BOSS WARLORD",
		"tex": "res://assets/sprites/enemies/boss_overlord.png",
		"hp": 680.0,
		"dmg": 33.0,
		"speed": 36,
		"range": "Melee (46px)",
		"bounty": 680,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Supreme abyssal warlord whose warcry shakes the arena before erupting a shockwave.",
		"traits": "Skill: Abyssal Nova (92px AoE 1.4x DMG + 18px knockback) · Drops +10 Orbs & high relic chance.",
	},
	{
		"type": 7,
		"name": "Malakor, Bone Summoner",
		"tier": "BOSS",
		"tag": "BOSS NECROMANCER",
		"tex": "res://assets/sprites/enemies/boss_necromancer.png",
		"hp": 590.0,
		"dmg": 28.0,
		"speed": 32,
		"range": "Ranged (122px)",
		"bounty": 700,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Dark ritualist who stays at range, heals himself, and raises skeletal reinforcements.",
		"traits": "Skill: Summoner Rite (Heals 6% Max HP + raises 3 Skeleton/Goblin minions) · 122px Ranged.",
	},
	{
		"type": 8,
		"name": "Vaelen, Crimson Archmage",
		"tier": "BOSS",
		"tag": "BOSS SORCERER",
		"tex": "res://assets/sprites/enemies/boss_archmage.png",
		"hp": 540.0,
		"dmg": 34.0,
		"speed": 34,
		"range": "Ranged (142px)",
		"bounty": 720,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Long-range crimson spellcaster who marks unit positions with explosive arcane sigils.",
		"traits": "Skill: Arcane Tempest (3 targeted 58px sigil blasts dealing 1.25x DMG) · 142px Ranged.",
	},
	{
		"type": 9,
		"name": "Vexor, Blood Sovereign",
		"tier": "BOSS",
		"tag": "BOSS VAMPIRE",
		"tex": "res://assets/sprites/enemies/boss_blood_lord.png",
		"hp": 640.0,
		"dmg": 36.0,
		"speed": 44,
		"range": "Melee (46px)",
		"bounty": 740,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Swift bloodlord that dives into squads and drains life force from every unit caught near him.",
		"traits": "Skill: Crimson Siphon (92px AoE 1.25x DMG, steals 65% damage dealt up to 14% Max HP).",
	},
	{
		"type": 10,
		"name": "Kraeg, Frost Colossus",
		"tier": "BOSS",
		"tag": "BOSS TITAN",
		"tex": "res://assets/sprites/enemies/boss_frost_colossus.png",
		"hp": 820.0,
		"dmg": 40.0,
		"speed": 30,
		"range": "Melee (50px)",
		"bounty": 760,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Titanic glacier brute boasting the highest base HP and punishing wide frost shockwaves.",
		"traits": "Skill: Glacial Shatter (112px AoE 1.35x DMG + 22px knockback) · Highest Boss HP (820).",
	},
	{
		"type": 12,
		"name": "Khalor, Void Arbalest",
		"tier": "BOSS",
		"tag": "BOSS ARTILLERY",
		"tex": "res://assets/sprites/enemies/boss_void_arbalest.png",
		"hp": 610.0,
		"dmg": 31.0,
		"speed": 34,
		"range": "Ranged (132px)",
		"bounty": 750,
		"orbs": 10,
		"hint": "Wave 10+ Boss rotation.",
		"desc": "Void artillery commander firing multi-target explosive bolts across the battlefield.",
		"traits": "Skill: Void Barrage (3 splash void bolts up to 210px, 42px AoE 1.15x DMG) · 132px Ranged.",
	},
]

const HEARTH_HEROES := [
	{
		"id": "Footpad",
		"title": "Footpad",
		"sub": "Spade · Assassin",
		"suit": CardData.Suit.SPADE,
		"tex": "res://assets/sprites/units/Wyvern.png",
		"role_desc": "High-mobility flanker that darts across the arena to finish weakened targets.",
		"stats_line": "85 HP · 24 ATK · 0.55s Attack · 125 Speed",
		"skill_line": "Shadow Blink (25 Stamina · 6s CD)",
	},
	{
		"id": "Herbalist Monk",
		"title": "Herbalist Monk",
		"sub": "Heart · Medic",
		"suit": CardData.Suit.HEART,
		"tex": "res://assets/sprites/units/Phoenix.png",
		"role_desc": "Sustain anchor who mends injured squadmates and unleashes healing Solar Pulses.",
		"stats_line": "90 HP · 14 ATK · 0.75s Attack · 105 Speed",
		"skill_line": "Solar Pulse (30 Stamina · 7s CD)",
	},
	{
		"id": "Militia Woodsman",
		"title": "Militia Woodsman",
		"sub": "Club · Bruiser",
		"suit": CardData.Suit.CLUB,
		"tex": "res://assets/sprites/units/BaseGolem.png",
		"role_desc": "Unshakeable frontline guardian with high HP and crowd-control Seismic Slams.",
		"stats_line": "165 HP · 22 ATK · 0.90s Attack · 75 Speed",
		"skill_line": "Seismic Slam (25 Stamina · 6s CD)",
	},
	{
		"id": "Village Hunter",
		"title": "Village Hunter",
		"sub": "Diamond · Marksman",
		"suit": CardData.Suit.DIAMOND,
		"tex": "res://assets/sprites/units/BaseElf.png",
		"role_desc": "Long-range sharpshooter dealing reliable sustained damage from 140px range.",
		"stats_line": "80 HP · 26 ATK · 0.85s Attack · 95 Speed",
		"skill_line": "Piercing Volley (25 Stamina · 5s CD)",
	},
	{
		"id": "Sun Joker",
		"title": "Sun Joker",
		"sub": "Wildcard · Solar",
		"suit": -1,
		"tex": "res://assets/sprites/units/sunJoker.png",
		"role_desc": "Wildcard hero who counts as any suit or rank in Poker Fusion while scorching foes and inspiring allies.",
		"stats_line": "92 HP · 22 ATK · 0.72s Attack · 112 Speed",
		"skill_line": "Sunfire Card (25 Stamina · 5.5s CD)",
	},
	{
		"id": "Moon Joker",
		"title": "Moon Joker",
		"sub": "Wildcard · Lunar",
		"suit": -1,
		"tex": "res://assets/sprites/units/moonJoker.png",
		"role_desc": "Mystic wildcard who bends Poker synergies and hexes foes. Totally not the Arcane Emporium shopkeeper.",
		"stats_line": "92 HP · 22 ATK · 0.72s Attack · 112 Speed",
		"skill_line": "Lunar Jinx (25 Stamina · 5.5s CD)",
	},
]

static func _card_rarity_info(c: CardData) -> Dictionary:
	if c == null:
		return RARITY_TIERS[0]
	if c.ascended_form != CardData.AscendedForm.NONE:
		match c.ascended_form:
			CardData.AscendedForm.ROYAL_MONARCH, CardData.AscendedForm.MYTH_FIVE_KIND, CardData.AscendedForm.MYTH_FOUR_FLUSH, CardData.AscendedForm.MYTH_FLUSH_HOUSE, CardData.AscendedForm.MYTH_FIVE_FLUSH, CardData.AscendedForm.IMPOSSIBLE_CELESTIAL, CardData.AscendedForm.IMPOSSIBLE_DIVINE:
				return RARITY_TIERS[5] # Mythic
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, CardData.AscendedForm.FOUR_KIND_CHAMPION:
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
	var prefix := CardData.get_form_portrait_prefix(c.ascended_form)
	if prefix == "":
		return null
	var pascal := ("MoonJoker" if c.is_moon_joker() else "SunJoker") if c.is_joker else str(SUIT_META.get(c.suit, {}).get("unit_pascal", "Wyvern"))
	var path := "res://assets/sprites/units/%s%s.png" % [prefix, pascal]
	if ResourceLoader.exists(path):
		return _first_sheet_frame(load(path) as Texture2D)
	return null


static func _card_texture(c: CardData) -> Texture2D:
	return CardArt.get_card_texture(c)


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

const TEX_NOTICE_BG := preload("res://assets/sprites/ui/tavern/workstations/notice_board_bg.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")

static func _make_floating_window(host: Control, win_size: Vector2, bg_color: Color, border_color: Color, on_close: Callable, y_bias: float = 18.0, frame_tex: Texture2D = null, frame_cavity: Rect2 = Rect2()) -> Dictionary:
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.visible = false
	host.z_index = 110
	host.mouse_filter = Control.MOUSE_FILTER_STOP
	host.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var dim := ColorRect.new()
	dim.color = Color(UITheme.DIM_COLOR.r, UITheme.DIM_COLOR.g, UITheme.DIM_COLOR.b, 0.0)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			on_close.call()
	)
	host.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var eff_bias: float = minf(y_bias, 12.0) if UITheme._is_mobile_layout() else y_bias
	var panel := Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -win_size.x * 0.5
	panel.offset_right = win_size.x * 0.5
	panel.offset_top = -win_size.y * 0.5 + eff_bias
	panel.offset_bottom = win_size.y * 0.5 + eff_bias
	panel.size = win_size
	panel.pivot_offset = win_size * 0.5
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	if frame_tex != null and frame_cavity.size.x > 0.0:
		UITheme.attach_shaped_frame(panel, frame_tex, frame_cavity, win_size)
	else:
		panel.clip_contents = true
		panel.add_theme_stylebox_override("panel", UITheme.make_workstation_sb(bg_color, border_color, 3, 10))
	host.add_child(panel)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.position = Vector2(win_size.x - 42.0, 8.0)
	close_btn.size = Vector2(34.0, 34.0)
	close_btn.pivot_offset = Vector2(17.0, 17.0)
	close_btn.z_index = 6
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.tooltip_text = "Close (Esc)"
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var close_ico := TextureRect.new()
	close_ico.texture = UITheme.TEX_CLOSE_BTN
	close_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	close_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	close_ico.position = Vector2.ZERO
	close_ico.size = Vector2(34.0, 34.0)
	close_ico.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_btn.add_child(close_ico)
	close_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2(1.10, 1.10), 0.12)
	)
	close_btn.mouse_exited.connect(func():
		var tw := close_btn.create_tween()
		tw.tween_property(close_btn, "scale", Vector2.ONE, 0.12)
	)
	close_btn.pressed.connect(on_close)
	panel.add_child(close_btn)
	return {"dim": dim, "panel": panel}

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
	ribbon.texture = UITheme.make_hd_ribbon_texture(int(ribbon_w), 44, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((panel_w - ribbon_w) * 0.5, 14.0)
	ribbon.size = Vector2(ribbon_w, 44.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(ribbon)

	var title := Label.new()
	title.clip_text = true
	title.text = text
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon_w, 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	title.add_theme_font_size_override("font_size", UITheme.mob_font(15, 17))
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)


# ---------------------------------------------------------------------------
# 1. ROYAL BOUNTIES PANEL (Discovered Enemy Bestiary & Characteristics)
# ---------------------------------------------------------------------------
class NoticeBoardPanel extends Control:
	signal closed

	const PANEL_W := 632.0
	const PANEL_H := 380.0

	var _dim: ColorRect
	var _panel: Panel
	var _panel_w: float = PANEL_W
	var _panel_h: float = PANEL_H
	var _tab_btns: Array[Button] = []
	var _active_filter: int = 0
	var _diff_banner_lbl: Label
	var _bestiary_vbox: VBoxContainer
	var _bestiary_page_w: float = 590.0

	func _ready() -> void:
		var is_mob := UITheme._is_mobile_layout()
		_panel_w = 804.0 if is_mob else PANEL_W
		_panel_h = 396.0 if is_mob else PANEL_H
		var parts := TavernOverlays._make_floating_window(self, Vector2(_panel_w, _panel_h), Color(0.16, 0.095, 0.052, 0.98), Color(0.62, 0.44, 0.24, 0.95), close, 10.0 if is_mob else 34.0, UITheme.TEX_FRAME_NOTICE_BOARD, Rect2(19.0, 31.0, 293.0, 174.0))
		_dim = parts["dim"]
		_panel = parts["panel"]

		var board_bg := TextureRect.new()
		board_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		board_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		board_bg.texture = TavernOverlays.TEX_NOTICE_BG
		board_bg.position = Vector2(2.0, 2.0)
		board_bg.size = Vector2(_panel_w - 4.0, _panel_h - 4.0)
		board_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		board_bg.modulate = Color(0.62, 0.54, 0.48, 0.42)
		board_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(board_bg)

		TavernOverlays._add_ribbon_header(_panel, _panel_w, "ROYAL BOUNTIES", 310.0 if is_mob else 280.0)

		var tab_titles := ["ALL FOES (13)", "DISCOVERED (0)", "ELITES & BOSSES (9)"]
		var tw := 230.0 if is_mob else 176.0
		var th := 28.0 if is_mob else 24.0
		var tx0 := (_panel_w - (tw * 3.0 + 20.0)) * 0.5
		for i in range(tab_titles.size()):
			var tbtn := Button.new()
			UITheme.style_tab_button(tbtn, i == 0, UITheme.mob_font(8, 10))
			tbtn.text = tab_titles[i]
			tbtn.position = Vector2(tx0 + (tw + 10.0) * i, 60.0)
			tbtn.size = Vector2(tw, th)
			tbtn.custom_minimum_size = Vector2(tw, th)
			tbtn.clip_text = true
			tbtn.set_meta("_bsize", Vector2(tw, th))
			var idx := i
			tbtn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_set_filter(idx)
			)
			_panel.add_child(tbtn)
			_tab_btns.append(tbtn)

		_build_bestiary_body()
		if GameConfig != null and not GameConfig.discovery_changed.is_connected(_on_discovery_changed):
			GameConfig.discovery_changed.connect(_on_discovery_changed)
		_set_filter(0)
		TavernOverlays._normalize_label_sizes.call_deferred(_panel)

	func _build_bestiary_body() -> void:
		var is_mob := UITheme._is_mobile_layout()
		var top_y := 92.0 if is_mob else 88.0
		var page := Control.new()
		page.position = Vector2(14.0, top_y)
		page.size = Vector2(_panel_w - 28.0, _panel_h - top_y - 10.0)
		_panel.add_child(page)
		_bestiary_page_w = page.size.x

		var diff_box := Panel.new()
		diff_box.position = Vector2.ZERO
		diff_box.size = Vector2(page.size.x, 30.0 if is_mob else 26.0)
		diff_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		page.add_child(diff_box)

		_diff_banner_lbl = Label.new()
		_diff_banner_lbl.position = Vector2(10.0, 2.0)
		_diff_banner_lbl.clip_text = true
		_diff_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_diff_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_diff_banner_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
		_diff_banner_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
		_diff_banner_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_diff_banner_lbl.set_meta("_wsize", Vector2(page.size.x - 20.0, diff_box.size.y - 4.0))
		_diff_banner_lbl.size = Vector2(page.size.x - 20.0, diff_box.size.y - 4.0)
		diff_box.add_child(_diff_banner_lbl)

		var sc_b := ScrollContainer.new()
		sc_b.position = Vector2(0.0, diff_box.size.y + 6.0)
		sc_b.size = Vector2(page.size.x, page.size.y - (diff_box.size.y + 6.0))
		sc_b.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.add_child(sc_b)
		UITheme.style_scrollbar(sc_b)

		_bestiary_vbox = VBoxContainer.new()
		_bestiary_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_bestiary_vbox.add_theme_constant_override("separation", 7)
		sc_b.add_child(_bestiary_vbox)

	func _rebuild_bestiary_list() -> void:
		if _bestiary_vbox == null:
			return
		for ch in _bestiary_vbox.get_children():
			_bestiary_vbox.remove_child(ch)
			ch.queue_free()

		var is_mob := UITheme._is_mobile_layout()
		var total_count := TavernOverlays.ENEMY_BESTIARY.size()
		var disc_count := 0
		var elite_boss_count := 0
		for e in TavernOverlays.ENEMY_BESTIARY:
			var etype := int(e.get("type", -1))
			if GameConfig != null and GameConfig.is_enemy_discovered(etype):
				disc_count += 1
			var tier_s := str(e.get("tier", "COMMON"))
			if tier_s == "ELITE" or tier_s == "BOSS":
				elite_boss_count += 1

		if _tab_btns.size() >= 3:
			_tab_btns[0].text = "ALL FOES (%d)" % total_count
			_tab_btns[1].text = "DISCOVERED (%d)" % disc_count
			_tab_btns[2].text = "ELITES & BOSSES (%d)" % elite_boss_count

		if _diff_banner_lbl != null:
			_diff_banner_lbl.text = "Discovered: %d / %d  ·  Active Difficulty: %s (%.2fx HP & DMG)  ·  Wave Bonus: 120 + 40 × Wave G" % [
				disc_count, total_count, GameConfig.difficulty_label(), GameConfig.enemy_scale()
			]

		var shown := 0
		var card_w := _bestiary_page_w - 14.0
		var txt_w := _bestiary_page_w - 114.0
		for e in TavernOverlays.ENEMY_BESTIARY:
			var etype := int(e.get("type", -1))
			var tier_s := str(e.get("tier", "COMMON"))
			var is_disc := GameConfig != null and GameConfig.is_enemy_discovered(etype)
			if _active_filter == 1 and not is_disc:
				continue
			if _active_filter == 2 and tier_s != "ELITE" and tier_s != "BOSS":
				continue
			shown += 1
			var kills := GameConfig.get_enemy_kill_count(etype) if GameConfig != null else 0
			var card_h := 106.0 if is_mob else 98.0
			if not is_disc:
				card_h = 74.0 if is_mob else 66.0

			var border_col := UITheme.GOLD_BORDER_SUBTLE
			var tier_col := UITheme.CREAM_TEXT
			if tier_s == "ELITE":
				border_col = Color(0.76, 0.42, 1.0, 0.85)
				tier_col = Color(0.84, 0.62, 1.0)
			elif tier_s == "BOSS":
				border_col = Color(0.95, 0.34, 0.28, 0.90)
				tier_col = Color(1.0, 0.46, 0.38)

			var card := Panel.new()
			card.custom_minimum_size = Vector2(card_w, card_h)
			card.clip_contents = true
			card.add_theme_stylebox_override("panel", UITheme.make_box_sb(
				UITheme.OAK_DARK if is_disc else Color(0.08, 0.055, 0.045, 0.92),
				border_col if is_disc else Color(0.36, 0.26, 0.18, 0.65),
				1, 7
			))
			_bestiary_vbox.add_child(card)

			var ico_box := Panel.new()
			ico_box.position = Vector2(10.0, (card_h - 58.0) * 0.5)
			ico_box.size = Vector2(58.0, 58.0)
			ico_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, border_col if is_disc else Color(0.35, 0.26, 0.18, 0.5), 1, 6))
			card.add_child(ico_box)

			var ico := TextureRect.new()
			ico.texture = load(str(e["tex"])) as Texture2D
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.position = Vector2(5.0, 5.0)
			ico.size = Vector2(48.0, 48.0)
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.modulate = Color.WHITE if is_disc else Color(0.08, 0.07, 0.09, 0.85)
			ico_box.add_child(ico)

			var name_lbl := Label.new()
			name_lbl.position = Vector2(80.0, 6.0)
			name_lbl.size = Vector2(txt_w - 116.0, 18.0)
			name_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			name_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(10, 13))
			name_lbl.clip_text = true
			if is_disc:
				name_lbl.text = "%s  ·  %s" % [str(e["name"]).to_upper(), str(e["tag"])]
				name_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if tier_s != "BOSS" else tier_col)
			else:
				name_lbl.text = "???  ·  UNDISCOVERED %s" % tier_s
				name_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			card.add_child(name_lbl)

			var right_badge := Label.new()
			right_badge.position = Vector2(card_w - 112.0, 6.0)
			right_badge.size = Vector2(100.0, 18.0)
			right_badge.clip_text = true
			right_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			right_badge.add_theme_font_override("font", UITheme.FONT_DISPLAY)
			right_badge.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
			if is_disc:
				right_badge.text = "%s · %d SLAIN" % [tier_s, kills]
				right_badge.add_theme_color_override("font_color", tier_col)
			else:
				right_badge.text = tier_s
				right_badge.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			card.add_child(right_badge)

			if is_disc:
				var orbs_txt := ("  ·  +%d Orbs" % int(e.get("orbs", 0))) if int(e.get("orbs", 0)) > 0 else ""
				var stats_lbl := Label.new()
				stats_lbl.text = "HP: %d  ·  DMG: %d  ·  SPD: %d  ·  %s  ·  %d G%s" % [
					int(e["hp"]), int(e["dmg"]), int(e["speed"]), str(e.get("range", "Melee")), int(e["bounty"]), orbs_txt
				]
				stats_lbl.position = Vector2(80.0, 26.0)
				stats_lbl.size = Vector2(txt_w, 16.0)
				stats_lbl.clip_text = true
				stats_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
				stats_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
				stats_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
				card.add_child(stats_lbl)

				var desc_lbl := Label.new()
				desc_lbl.text = str(e["desc"])
				desc_lbl.position = Vector2(80.0, 44.0)
				desc_lbl.size = Vector2(txt_w, 24.0)
				desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				desc_lbl.clip_text = true
				desc_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
				desc_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 10))
				desc_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
				card.add_child(desc_lbl)

				var traits_lbl := Label.new()
				traits_lbl.text = str(e.get("traits", ""))
				traits_lbl.position = Vector2(80.0, 70.0 if is_mob else 67.0)
				traits_lbl.size = Vector2(txt_w, 30.0)
				traits_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				traits_lbl.clip_text = true
				traits_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
				traits_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
				traits_lbl.add_theme_color_override("font_color", Color(0.95, 0.80, 0.44))
				card.add_child(traits_lbl)
			else:
				var hint_lbl := Label.new()
				hint_lbl.text = "%s Encounter this enemy in battle to unlock bounty stats and combat characteristics." % str(e.get("hint", ""))
				hint_lbl.position = Vector2(80.0, 28.0)
				hint_lbl.size = Vector2(txt_w, 34.0)
				hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				hint_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
				hint_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(9, 11))
				hint_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
				card.add_child(hint_lbl)

		if shown == 0:
			var empty_lbl := Label.new()
			empty_lbl.text = "No enemies discovered yet. Enter battle to record foes in your Royal Bounties!"
			empty_lbl.custom_minimum_size = Vector2(card_w, 120.0)
			empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			empty_lbl.add_theme_font_override("font", UITheme.FONT_BODY)
			empty_lbl.add_theme_font_size_override("font_size", UITheme.mob_font(11, 13))
			empty_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
			_bestiary_vbox.add_child(empty_lbl)

	func _set_filter(idx: int) -> void:
		_active_filter = clampi(idx, 0, maxi(0, _tab_btns.size() - 1))
		for i in range(_tab_btns.size()):
			UITheme.style_tab_button(_tab_btns[i], i == _active_filter, UITheme.mob_font(8, 10))
		_rebuild_bestiary_list()

	func _on_discovery_changed() -> void:
		if visible:
			_rebuild_bestiary_list()

	func open() -> void:
		AudioManager.play("book_page", 0.05, -4.0)
		_set_filter(_active_filter)
		UITheme.animate_floating_open(self, _dim, _panel, 0.52)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		UITheme.animate_floating_close(self, _dim, _panel, func(): closed.emit())


# ---------------------------------------------------------------------------
# 4. THE HEARTH PANEL (Squad Quarters, Roles & Banter)
# ---------------------------------------------------------------------------
class HearthPanel extends Control:
	signal closed
	signal quote_requested(char_name: String)

	const PANEL_W := 592.0
	const PANEL_H := 356.0

	var _dim: ColorRect
	var _panel: Panel
	var _panel_w: float = PANEL_W
	var _panel_h: float = PANEL_H
	var _selected_idx: int = 0
	var _hero_btns: Array[Button] = []
	var _insp_tex: TextureRect
	var _insp_name: Label
	var _insp_sub: Label
	var _insp_stats: Label
	var _insp_skill: Label
	var _insp_desc: Label

	func _ready() -> void:
		var is_mob := UITheme._is_mobile_layout()
		_panel_w = 768.0 if is_mob else PANEL_W
		_panel_h = 394.0 if is_mob else PANEL_H
		var parts := TavernOverlays._make_floating_window(self, Vector2(_panel_w, _panel_h), Color(0.085, 0.044, 0.032, 0.98), Color(0.82, 0.48, 0.22, 0.95), close, 20.0 if is_mob else 42.0, UITheme.TEX_FRAME_HEARTH, Rect2(27.0, 37.0, 282.0, 170.0))
		_dim = parts["dim"]
		_panel = parts["panel"]
		TavernOverlays._add_ribbon_header(_panel, _panel_w, "THE HEARTH - SQUAD", 320.0 if is_mob else 304.0)

		var sub := Label.new()
		sub.text = "SELECT A SQUAD HERO TO INSPECT COMBAT ROLE & HEAR TAVERN BANTER"
		sub.position = Vector2(20.0, 56.0 if is_mob else 54.0)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		sub.add_theme_font_size_override("font_size", UITheme.mob_font(8, 10))
		sub.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		sub.set_meta("_wsize", Vector2(_panel_w - 40.0, 16.0))
		sub.size = Vector2(_panel_w - 40.0, 16.0)
		_panel.add_child(sub)

		var list_w := 262.0 if is_mob else 218.0
		var list_top := 78.0 if is_mob else 72.0
		var list_box := Panel.new()
		list_box.position = Vector2(12.0, list_top)
		list_box.size = Vector2(list_w, _panel_h - list_top - 10.0)
		list_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 7))
		_panel.add_child(list_box)

		var hy := 8.0 if is_mob else 7.0
		var hbtn_h := 43.0 if is_mob else 38.0
		var hbtn_gap := 48.0 if is_mob else 43.0
		for i in range(TavernOverlays.HEARTH_HEROES.size()):
			var h: Dictionary = TavernOverlays.HEARTH_HEROES[i]
			var btn := Button.new()
			UITheme.style_tab_button(btn, i == _selected_idx, UITheme.mob_font(8, 11))
			btn.text = "%s (%s)" % [str(h["title"]).to_upper(), str(h["sub"]).split(" · ")[1]]
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.position = Vector2(8.0, hy)
			btn.size = Vector2(list_w - 16.0, hbtn_h)
			btn.custom_minimum_size = Vector2(list_w - 16.0, hbtn_h)
			btn.set_meta("_bsize", Vector2(list_w - 16.0, hbtn_h))
			var suit_id: int = int(h["suit"])
			btn.icon = TavernOverlays.SUIT_META[suit_id]["icon"] if suit_id >= 0 else TavernOverlays.ICON_JOKER
			btn.expand_icon = true
			var idx := i
			btn.pressed.connect(func():
				AudioManager.play("ui_click", 0.05, -5.0)
				_select_hero(idx)
			)
			list_box.add_child(btn)
			_hero_btns.append(btn)
			hy += hbtn_gap

		var insp_x := 12.0 + list_w + 10.0
		var insp := Panel.new()
		insp.position = Vector2(insp_x, list_top)
		insp.size = Vector2(_panel_w - insp_x - 12.0, _panel_h - list_top - 10.0)
		insp.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 7))
		_panel.add_child(insp)

		var spr_frame := Panel.new()
		spr_frame.position = Vector2((insp.size.x - 84.0) * 0.5, 8.0)
		spr_frame.size = Vector2(84.0, 84.0)
		spr_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 1, 8))
		insp.add_child(spr_frame)

		_insp_tex = TextureRect.new()
		_insp_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_insp_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_insp_tex.position = Vector2(7.0, 7.0)
		_insp_tex.size = Vector2(70.0, 70.0)
		_insp_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr_frame.add_child(_insp_tex)

		_insp_name = Label.new()
		_insp_name.position = Vector2(12.0, 96.0)
		_insp_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_name.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		_insp_name.add_theme_font_size_override("font_size", UITheme.mob_font(13, 16))
		_insp_name.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_name.set_meta("_wsize", Vector2(insp.size.x - 24.0, 22.0))
		_insp_name.size = Vector2(insp.size.x - 24.0, 22.0)
		insp.add_child(_insp_name)

		_insp_sub = Label.new()
		_insp_sub.position = Vector2(12.0, 120.0 if is_mob else 117.0)
		_insp_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_sub.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_sub.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
		_insp_sub.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
		_insp_sub.clip_text = true
		_insp_sub.set_meta("_wsize", Vector2(insp.size.x - 24.0, 18.0))
		_insp_sub.size = Vector2(insp.size.x - 24.0, 18.0)
		insp.add_child(_insp_sub)

		var stat_box := Panel.new()
		stat_box.position = Vector2(12.0, 140.0 if is_mob else 136.0)
		stat_box.size = Vector2(insp.size.x - 24.0, 48.0 if is_mob else 44.0)
		stat_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 6))
		insp.add_child(stat_box)

		_insp_stats = Label.new()
		_insp_stats.position = Vector2(8.0, 3.0)
		_insp_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_stats.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_stats.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
		_insp_stats.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_insp_stats.set_meta("_wsize", Vector2(stat_box.size.x - 16.0, 20.0))
		_insp_stats.size = Vector2(stat_box.size.x - 16.0, 20.0)
		stat_box.add_child(_insp_stats)

		_insp_skill = Label.new()
		_insp_skill.position = Vector2(8.0, 24.0 if is_mob else 21.0)
		_insp_skill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_skill.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_skill.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
		_insp_skill.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
		_insp_skill.set_meta("_wsize", Vector2(stat_box.size.x - 16.0, 22.0))
		_insp_skill.size = Vector2(stat_box.size.x - 16.0, 22.0)
		stat_box.add_child(_insp_skill)

		_insp_desc = Label.new()
		_insp_desc.position = Vector2(14.0, 192.0 if is_mob else 184.0)
		_insp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_insp_desc.clip_text = true
		_insp_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_insp_desc.add_theme_font_override("font", UITheme.FONT_BODY)
		_insp_desc.add_theme_font_size_override("font_size", UITheme.mob_font(10, 12))
		_insp_desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		_insp_desc.set_meta("_wsize", Vector2(insp.size.x - 28.0, 56.0 if is_mob else 48.0))
		_insp_desc.size = Vector2(insp.size.x - 28.0, 56.0 if is_mob else 48.0)
		insp.add_child(_insp_desc)

		var qbtn_w := 248.0 if is_mob else 210.0
		var qbtn_h := 38.0 if is_mob else 32.0
		var quote_btn := Button.new()
		quote_btn.text = "HEAR TAVERN BANTER"
		quote_btn.position = Vector2((insp.size.x - qbtn_w) * 0.5, insp.size.y - qbtn_h - 6.0)
		quote_btn.size = Vector2(qbtn_w, qbtn_h)
		quote_btn.custom_minimum_size = Vector2(qbtn_w, qbtn_h)
		quote_btn.clip_text = true
		quote_btn.set_meta("_bsize", Vector2(qbtn_w, qbtn_h))
		UITheme.style_medieval_button(quote_btn, UITheme.mob_font(10, 12))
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
			UITheme.style_tab_button(_hero_btns[i], i == _selected_idx, UITheme.mob_font(8, 11))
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
		UITheme.animate_floating_open(self, _dim, _panel, 0.52)

	func close() -> void:
		if not visible:
			return
		AudioManager.play("ui_click", 0.04, -4.0)
		UITheme.animate_floating_close(self, _dim, _panel, func(): closed.emit())
