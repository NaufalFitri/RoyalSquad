class_name CardData
extends Resource

enum Suit { SPADE, HEART, CLUB, DIAMOND }

@export var card_name: String = "Shadow Wyvern"
@export var suit: Suit = Suit.SPADE
@export_range(2, 14) var rank: int = 2 # 11=Jack, 12=Queen, 13=King, 14=Ace
@export var is_joker: bool = false
@export var evolution_tier: int = 1 # Increases when merged (e.g., Pair -> Tier 2)

func get_rank_label() -> String:
	if is_joker:
		return "JOKER"
	match rank:
		11: return "J"
		12: return "Q"
		13: return "K"
		14: return "A"
		_: return str(rank)

func get_suit_symbol() -> String:
	match suit:
		Suit.SPADE: return "♠"
		Suit.HEART: return "♥"
		Suit.CLUB: return "♣"
		Suit.DIAMOND: return "♦"
	return ""
