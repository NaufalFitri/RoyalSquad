class_name CardData
extends Resource

enum Suit { SPADE, HEART, CLUB, DIAMOND }

@export var card_name: String = "Footpad"
@export var suit: Suit = Suit.SPADE
@export_range(2, 14) var rank: int = 2 # 11=Jack, 12=Queen, 13=King, 14=Ace
@export var is_joker: bool = false
@export var is_moon_variant: bool = false
@export var evolution_tier: int = 1 # Increases when merged (e.g., Pair -> Tier 2)
@export var exclude_from_fusion: bool = false
var awakened_this_prep: bool = false

# Append new forms at the end to preserve saved integer enum values (0..5).
enum AscendedForm { NONE, STRAIGHT_AVATAR, GREATER_FLUSH, FULL_HOUSE_PARAGON, STRAIGHT_FLUSH_SOVEREIGN, ROYAL_MONARCH, FOUR_KIND_CHAMPION, MYTH_FIVE_KIND, MYTH_FOUR_FLUSH, MYTH_FLUSH_HOUSE, MYTH_FIVE_FLUSH, IMPOSSIBLE_CELESTIAL, IMPOSSIBLE_DIVINE }

@export var ascended_form: AscendedForm = AscendedForm.NONE
@export var is_fusion_locked: bool = false
@export var highest_fusion_hand: int = 0

# MUST be @export so CardData.duplicate() preserves them across multiple fusions!
@export var bonus_hp: float = 0.0
@export var bonus_atk: float = 0.0
@export var spawn_hp_ratio: float = 1.0
@export var inherited_suits: Array[int] = []
@export var merge_history: Array[String] = []
@export var combat_stance: int = 0 # 0 = ATTACK, 1 = DEFENSE
@export var is_staying: bool = false
@export var has_order_point: bool = false
@export var order_target_pos: Vector2 = Vector2.ZERO

func is_moon_joker() -> bool:
	if not is_joker:
		return false
	if is_moon_variant:
		return true
	var low := card_name.to_lower()
	return low.contains("moon") or low.contains("lunar") or low.contains("umbral") or low.contains("nightfall") or low.contains("eclipse")

static func get_form_portrait_prefix(form_val: AscendedForm) -> String:
	match form_val:
		AscendedForm.STRAIGHT_AVATAR: return "Ascend"
		AscendedForm.GREATER_FLUSH: return "Greater"
		AscendedForm.FULL_HOUSE_PARAGON: return "Paragon"
		AscendedForm.FOUR_KIND_CHAMPION: return "Champion"
		AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: return "Sovereign"
		AscendedForm.ROYAL_MONARCH: return "Monarch"
		AscendedForm.MYTH_FIVE_KIND: return "MythFive"
		AscendedForm.MYTH_FOUR_FLUSH: return "MythFourFlush"
		AscendedForm.MYTH_FLUSH_HOUSE: return "MythFlushHouse"
		AscendedForm.MYTH_FIVE_FLUSH: return "MythApex"
		AscendedForm.IMPOSSIBLE_CELESTIAL: return "ImpCelestial"
		AscendedForm.IMPOSSIBLE_DIVINE: return "ImpDivine"
	return ""


static func get_form_sheet_prefix(form_val: AscendedForm) -> String:
	match form_val:
		AscendedForm.STRAIGHT_AVATAR: return "ascend"
		AscendedForm.GREATER_FLUSH: return "greater"
		AscendedForm.FULL_HOUSE_PARAGON: return "paragon"
		AscendedForm.FOUR_KIND_CHAMPION: return "champion"
		AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: return "sovereign"
		AscendedForm.ROYAL_MONARCH: return "monarch"
		AscendedForm.MYTH_FIVE_KIND: return "myth5k"
		AscendedForm.MYTH_FOUR_FLUSH: return "myth4f"
		AscendedForm.MYTH_FLUSH_HOUSE: return "mythfh"
		AscendedForm.MYTH_FIVE_FLUSH: return "myth5f"
		AscendedForm.IMPOSSIBLE_CELESTIAL: return "imp6"
		AscendedForm.IMPOSSIBLE_DIVINE: return "imp8"
	return ""


static func get_form_short_title(form_val: AscendedForm) -> String:
	match form_val:
		AscendedForm.STRAIGHT_AVATAR: return "Ascend"
		AscendedForm.GREATER_FLUSH: return "Greater"
		AscendedForm.FULL_HOUSE_PARAGON: return "Paragon"
		AscendedForm.FOUR_KIND_CHAMPION: return "Champion"
		AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: return "Sovereign"
		AscendedForm.ROYAL_MONARCH: return "Monarch"
		AscendedForm.MYTH_FIVE_KIND: return "Myth 5K"
		AscendedForm.MYTH_FOUR_FLUSH: return "Myth 4F"
		AscendedForm.MYTH_FLUSH_HOUSE: return "Myth FH"
		AscendedForm.MYTH_FIVE_FLUSH: return "Myth Apex"
		AscendedForm.IMPOSSIBLE_CELESTIAL: return "Celestial"
		AscendedForm.IMPOSSIBLE_DIVINE: return "Divine"
	return ""


static func get_creature_name_for(suit_val: int, form_val: AscendedForm, joker_flag: bool = false, moon_flag: bool = false) -> String:
	if joker_flag:
		match form_val:
			AscendedForm.STRAIGHT_AVATAR:
				return "Cloaked Hermit" if moon_flag else "Royal Squire"
			AscendedForm.GREATER_FLUSH:
				return "Tower Mage" if moon_flag else "Merchant Baron"
			AscendedForm.FULL_HOUSE_PARAGON:
				return "Court Astrologer" if moon_flag else "Fur-Mantled Duke"
			AscendedForm.FOUR_KIND_CHAMPION:
				return "Runic Enchanter" if moon_flag else "High Chamberlain"
			AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				return "Royal Archwizard" if moon_flag else "Grand Marshal"
			AscendedForm.ROYAL_MONARCH:
				return "Warlock Regent" if moon_flag else "Sovereign King"
			AscendedForm.MYTH_FIVE_KIND:
				return "Astral Sage" if moon_flag else "Imperial Elector"
			AscendedForm.MYTH_FOUR_FLUSH:
				return "Eclipse Hierophant" if moon_flag else "Solar Augustus"
			AscendedForm.MYTH_FLUSH_HOUSE:
				return "Void Oracle" if moon_flag else "Crown Regent"
			AscendedForm.MYTH_FIVE_FLUSH:
				return "Astral Demigod" if moon_flag else "God-Emperor Sol"
			AscendedForm.IMPOSSIBLE_CELESTIAL:
				return "Void Astral Oracle" if moon_flag else "Cosmic Emperor Sol"
			AscendedForm.IMPOSSIBLE_DIVINE:
				return "Eternity Weaver" if moon_flag else "Sol Invictus Deity"
			_:
				return "Apprentice Seer" if moon_flag else "Court Jester"
	match form_val:
		AscendedForm.STRAIGHT_AVATAR:
			match suit_val:
				Suit.SPADE: return "Forest Rogue"
				Suit.HEART: return "Abbey Friar"
				Suit.CLUB: return "Town Halberdier"
				Suit.DIAMOND: return "Forester Bowman"
		AscendedForm.GREATER_FLUSH:
			match suit_val:
				Suit.SPADE: return "Witch Hunter"
				Suit.HEART: return "Battle Cleric"
				Suit.CLUB: return "Brigandine Guard"
				Suit.DIAMOND: return "Elven Ranger"
		AscendedForm.FULL_HOUSE_PARAGON:
			match suit_val:
				Suit.SPADE: return "Executioner"
				Suit.HEART: return "Court Minstrel"
				Suit.CLUB: return "Highland Berserker"
				Suit.DIAMOND: return "Siege Arbalest"
		AscendedForm.FOUR_KIND_CHAMPION:
			match suit_val:
				Suit.SPADE: return "Ravenblade"
				Suit.HEART: return "Golden Abbot"
				Suit.CLUB: return "Ironclad Champion"
				Suit.DIAMOND: return "Crown Marksman"
		AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			match suit_val:
				Suit.SPADE: return "Shadow Brigand"
				Suit.HEART: return "Knight Hospitaller"
				Suit.CLUB: return "Crusader Knight"
				Suit.DIAMOND: return "Royal Yeoman"
		AscendedForm.ROYAL_MONARCH:
			match suit_val:
				Suit.SPADE: return "Black Knight"
				Suit.HEART: return "High Prelate"
				Suit.CLUB: return "Royal Lancer"
				Suit.DIAMOND: return "Longbow Captain"
		AscendedForm.MYTH_FIVE_KIND:
			match suit_val:
				Suit.SPADE: return "Dread Inquisitor"
				Suit.HEART: return "Seraphic Canon"
				Suit.CLUB: return "Bastion Warden"
				Suit.DIAMOND: return "Hawk-Eye Falconer"
		AscendedForm.MYTH_FOUR_FLUSH:
			match suit_val:
				Suit.SPADE: return "Phantom Templar"
				Suit.HEART: return "Aureole Saint"
				Suit.CLUB: return "Siege Juggernaut"
				Suit.DIAMOND: return "Storm Arbalest"
		AscendedForm.MYTH_FLUSH_HOUSE:
			match suit_val:
				Suit.SPADE: return "Abyssal Sovereign"
				Suit.HEART: return "Sacred Patriarch"
				Suit.CLUB: return "Highland Warlord"
				Suit.DIAMOND: return "Starlight Warden"
		AscendedForm.MYTH_FIVE_FLUSH:
			match suit_val:
				Suit.SPADE: return "Eternal Nightlord"
				Suit.HEART: return "Radiant Archangel"
				Suit.CLUB: return "Immortal Paladin"
				Suit.DIAMOND: return "Celestial Ranger"
		AscendedForm.IMPOSSIBLE_CELESTIAL:
			match suit_val:
				Suit.SPADE: return "Astral Seraph-Blade"
				Suit.HEART: return "Seraphic Archbishop"
				Suit.CLUB: return "Astral Titan Paladin"
				Suit.DIAMOND: return "Star-Bow Sovereign"
		AscendedForm.IMPOSSIBLE_DIVINE:
			match suit_val:
				Suit.SPADE: return "Cosmic God-Slayer"
				Suit.HEART: return "Immortal Arch-Seraph"
				Suit.CLUB: return "Eternal Citadel"
				Suit.DIAMOND: return "Orion Transcendent"
		_:
			match suit_val:
				Suit.SPADE: return "Footpad"
				Suit.HEART: return "Herbalist Monk"
				Suit.CLUB: return "Militia Woodsman"
				Suit.DIAMOND: return "Village Hunter"
	return "Footpad"

func get_rank_label() -> String:
	if is_joker:
		return "JOKER"
	match rank:
		11: return "J"
		12: return "Q"
		13: return "K"
		14: return "A"
		_: return str(rank)

static func format_short_label(c: CardData) -> String:
	if c == null:
		return "?"
	if c.is_joker:
		return "Moon★" if c.is_moon_joker() else "Sun★"
	return "%s%s" % [c.get_rank_label(), c.get_suit_symbol()]

func get_suit_symbol() -> String:
	match suit:
		Suit.SPADE: return "♠"
		Suit.HEART: return "♥"
		Suit.CLUB: return "♣"
		Suit.DIAMOND: return "♦"
	return ""
