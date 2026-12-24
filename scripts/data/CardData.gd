class_name CardData
extends Resource

enum Suit { SPADE, HEART, CLUB, DIAMOND }

@export var card_name: String = "Shadow Wyvern"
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
@export var inherited_suits: Array[int] = []
@export var merge_history: Array[String] = []
@export var combat_stance: int = 0 # 0 = ATTACK, 1 = DEFENSE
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
				return "Ascended Lunar Trickster" if moon_flag else "Ascended Sun Jester"
			AscendedForm.GREATER_FLUSH:
				return "Greater Eclipse Jester" if moon_flag else "Greater Flame Fool"
			AscendedForm.FULL_HOUSE_PARAGON:
				return "Paragon Umbral Harlequin" if moon_flag else "Paragon Dawn Harlequin"
			AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				return "Sovereign Nightfall Fool" if moon_flag else "Sovereign Helios Jester"
			AscendedForm.ROYAL_MONARCH:
				return "Monarch Eclipse Clown" if moon_flag else "Monarch Astral Sun"
			_:
				return "Moon Joker" if moon_flag else "Sun Joker"
	match form_val:
		AscendedForm.STRAIGHT_AVATAR:
			match suit_val:
				Suit.SPADE: return "Ascended Obsidian Dragon"
				Suit.HEART: return "Ascended Sun Griffin"
				Suit.CLUB: return "Ascended Runic Sentinel"
				Suit.DIAMOND: return "Ascended Frost Ranger"
		AscendedForm.GREATER_FLUSH:
			match suit_val:
				Suit.SPADE: return "Greater Void Leviathan"
				Suit.HEART: return "Greater Emerald Qilin"
				Suit.CLUB: return "Greater Brass Minotaur"
				Suit.DIAMOND: return "Greater Astral Huntsman"
		AscendedForm.FULL_HOUSE_PARAGON:
			match suit_val:
				Suit.SPADE: return "Paragon Mantis Reaper"
				Suit.HEART: return "Paragon Sun Peacock"
				Suit.CLUB: return "Paragon Elder Treant"
				Suit.DIAMOND: return "Paragon Spellbow"
		AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			match suit_val:
				Suit.SPADE: return "Sovereign Astral Chimera"
				Suit.HEART: return "Sovereign Solar Seraph"
				Suit.CLUB: return "Sovereign Magma Titan"
				Suit.DIAMOND: return "Sovereign Valkyrie Archer"
		AscendedForm.ROYAL_MONARCH:
			match suit_val:
				Suit.SPADE: return "Monarch Void Bahamut"
				Suit.HEART: return "Monarch Cosmic Garuda"
				Suit.CLUB: return "Monarch Celestial Atlas"
				Suit.DIAMOND: return "Monarch Crown Sniper"
		_:
			match suit_val:
				Suit.SPADE: return "Wyvern"
				Suit.HEART: return "Phoenix"
				Suit.CLUB: return "Golem"
				Suit.DIAMOND: return "Archer"
	return "Wyvern"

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
