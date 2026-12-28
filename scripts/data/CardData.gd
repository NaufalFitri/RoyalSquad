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

# Add to CardData.gd:
enum AscendedForm { NONE, STRAIGHT_AVATAR, GREATER_FLUSH, FULL_HOUSE_PARAGON, STRAIGHT_FLUSH_SOVEREIGN, ROYAL_MONARCH }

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

static func get_creature_name_for(suit_val: int, form_val: AscendedForm, joker_flag: bool = false, moon_flag: bool = false) -> String:
	if joker_flag:
		match form_val:
			AscendedForm.STRAIGHT_AVATAR:
				return "Cloaked Hermit" if moon_flag else "Royal Squire"
			AscendedForm.GREATER_FLUSH:
				return "Tower Mage" if moon_flag else "Merchant Baron"
			AscendedForm.FULL_HOUSE_PARAGON:
				return "Court Astrologer" if moon_flag else "Fur-Mantled Duke"
			AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				return "Royal Archwizard" if moon_flag else "Grand Marshal"
			AscendedForm.ROYAL_MONARCH:
				return "Warlock Regent" if moon_flag else "Sovereign King"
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
