extends Node

enum HandType {
	NONE,                   # 0
	PAIR,                   # 1
	TWO_PAIR,               # 2
	THREE_OF_A_KIND,        # 3
	STRAIGHT,               # 4
	FLUSH,                  # 5
	FULL_HOUSE,             # 6
	FOUR_OF_A_KIND,         # 7
	STRAIGHT_FLUSH,         # 8
	ROYAL_FLUSH,            # 9
	FIVE_OF_A_KIND,         # 10 (Myth)
	FOUR_OF_A_KIND_FLUSH,   # 11 (Myth)
	FLUSH_HOUSE,            # 12 (Myth)
	FIVE_OF_A_KIND_FLUSH,   # 13 (Myth)
}

const FUSION_META := {
	HandType.NONE:                  { "power": 0,  "name": "Base Card",               "inherit": 0.15, "tier": 1,  "form": CardData.AscendedForm.NONE,                     "myth": false },
	HandType.PAIR:                  { "power": 1,  "name": "Pair",                    "inherit": 0.15, "tier": 2,  "form": CardData.AscendedForm.NONE,                     "myth": false },
	HandType.TWO_PAIR:              { "power": 2,  "name": "Two Pair",                "inherit": 0.12, "tier": 3,  "form": CardData.AscendedForm.NONE,                     "myth": false },
	HandType.THREE_OF_A_KIND:       { "power": 3,  "name": "Three of a Kind",         "inherit": 0.15, "tier": 4,  "form": CardData.AscendedForm.NONE,                     "myth": false },
	HandType.STRAIGHT:              { "power": 4,  "name": "Straight",                "inherit": 0.15, "tier": 3,  "form": CardData.AscendedForm.STRAIGHT_AVATAR,          "myth": false },
	HandType.FLUSH:                 { "power": 5,  "name": "Flush",                   "inherit": 0.18, "tier": 4,  "form": CardData.AscendedForm.GREATER_FLUSH,            "myth": false },
	HandType.FULL_HOUSE:            { "power": 6,  "name": "Full House",              "inherit": 0.20, "tier": 4,  "form": CardData.AscendedForm.FULL_HOUSE_PARAGON,       "myth": false },
	HandType.FOUR_OF_A_KIND:        { "power": 7,  "name": "Four of a Kind",          "inherit": 0.22, "tier": 5,  "form": CardData.AscendedForm.FOUR_KIND_CHAMPION,       "myth": false },
	HandType.STRAIGHT_FLUSH:        { "power": 8,  "name": "Straight Flush",          "inherit": 0.28, "tier": 6,  "form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "myth": false },
	HandType.ROYAL_FLUSH:           { "power": 9,  "name": "Royal Flush",             "inherit": 0.35, "tier": 7,  "form": CardData.AscendedForm.ROYAL_MONARCH,            "myth": false },
	HandType.FIVE_OF_A_KIND:        { "power": 10, "name": "Myth: 5 of a Kind",       "inherit": 0.40, "tier": 8,  "form": CardData.AscendedForm.MYTH_FIVE_KIND,           "myth": true },
	HandType.FOUR_OF_A_KIND_FLUSH:  { "power": 11, "name": "Myth: 4 of a Kind Flush", "inherit": 0.45, "tier": 9,  "form": CardData.AscendedForm.MYTH_FOUR_FLUSH,          "myth": true },
	HandType.FLUSH_HOUSE:           { "power": 12, "name": "Myth: Flush House",       "inherit": 0.48, "tier": 9,  "form": CardData.AscendedForm.MYTH_FLUSH_HOUSE,         "myth": true },
	HandType.FIVE_OF_A_KIND_FLUSH:  { "power": 13, "name": "Myth: 5 of a Kind Flush", "inherit": 0.55, "tier": 10, "form": CardData.AscendedForm.MYTH_FIVE_FLUSH,          "myth": true },
}


static func get_fusion_meta(hand_type: int) -> Dictionary:
	return FUSION_META.get(hand_type, FUSION_META[HandType.NONE])


static func hand_power_rank(hand_type: int) -> int:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return int(meta.get("power", 0))


static func is_myth_hand(hand_type: int) -> bool:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return bool(meta.get("myth", false))


static func get_display_name(hand_type: int) -> String:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return str(meta.get("name", "Base Card"))


# Returns Dictionary: { "hand_type": HandType, "name": String, "slot_indices": Array[int] }
func evaluate_board(slots: Array[CardData]) -> Dictionary:
	var active_indices: Array[int] = []
	var active_cards: Array[CardData] = []
	var joker_indices: Array[int] = []

	for i in range(slots.size()):
		if slots[i] != null and not slots[i].is_fusion_locked and not slots[i].exclude_from_fusion:
			active_indices.append(i)
			active_cards.append(slots[i])
			if slots[i].is_joker:
				joker_indices.append(i)

	var count := active_cards.size()
	if count < 2:
		return { "hand_type": HandType.NONE, "name": "No Hand", "slot_indices": [] }

	# Group non-joker cards by rank, suit, and exact (suit, rank)
	var rank_groups: Dictionary = {} # rank -> Array[int] (slot indices)
	var suit_groups: Dictionary = {} # suit -> Array[int] (slot indices)
	var sr_groups: Dictionary = {}   # "suit:rank" -> Array[int] (slot indices)

	for i in range(active_cards.size()):
		var card := active_cards[i]
		var slot_idx := active_indices[i]
		if card.is_joker:
			continue
		if not rank_groups.has(card.rank):
			rank_groups[card.rank] = []
		rank_groups[card.rank].append(slot_idx)

		if not suit_groups.has(card.suit):
			suit_groups[card.suit] = []
		suit_groups[card.suit].append(slot_idx)

		var sr_key := "%d:%d" % [int(card.suit), int(card.rank)]
		if not sr_groups.has(sr_key):
			sr_groups[sr_key] = []
		sr_groups[sr_key].append(slot_idx)

	var j_count := joker_indices.size()
	var is_flush := (count == 5 and suit_groups.size() <= 1)
	var is_straight := (count == 5 and _check_straight(rank_groups.keys(), j_count))

	var sorted_ranks := rank_groups.keys()
	sorted_ranks.sort_custom(func(a, b):
		if rank_groups[a].size() == rank_groups[b].size():
			return a > b
		return rank_groups[a].size() > rank_groups[b].size()
	)
	var sorted_sr := sr_groups.keys()
	sorted_sr.sort_custom(func(a, b):
		var sa := (sr_groups[a] as Array).size()
		var sb := (sr_groups[b] as Array).size()
		if sa == sb:
			var ra := int(String(a).split(":")[1])
			var rb := int(String(b).split(":")[1])
			return ra > rb
		return sa > sb
	)

	var top_count: int = (rank_groups[sorted_ranks[0]].size() if sorted_ranks.size() > 0 else 0) + j_count
	var second_count: int = rank_groups[sorted_ranks[1]].size() if sorted_ranks.size() > 1 else 0
	var top_sr_count: int = (sr_groups[sorted_sr[0]].size() if sorted_sr.size() > 0 else 0) + j_count

	# 1. Myth: Five of a Kind Flush (5 same rank & same suit across 5 cards)
	if count == 5 and top_sr_count >= 5:
		return { "hand_type": HandType.FIVE_OF_A_KIND_FLUSH, "name": "MYTH: 5 OF A KIND FLUSH", "slot_indices": active_indices }

	# 2. Myth: Flush House (Full House where all 5 share 1 suit)
	if count == 5 and is_flush and top_count == 3 and second_count == 2:
		var fh_three_suit: int = slots[rank_groups[sorted_ranks[0]][0]].suit if sorted_ranks.size() > 0 else CardData.Suit.SPADE
		return {
			"hand_type": HandType.FLUSH_HOUSE,
			"name": "MYTH: FLUSH HOUSE",
			"slot_indices": active_indices,
			"three_suit": fh_three_suit,
			"pair_suit": fh_three_suit,
		}

	# 3. Myth: Four of a Kind Flush (4 same rank & same suit)
	if top_sr_count >= 4:
		var inv4: Array[int] = []
		if sorted_sr.size() > 0:
			inv4.append_array(sr_groups[sorted_sr[0]])
		inv4.append_array(joker_indices)
		return { "hand_type": HandType.FOUR_OF_A_KIND_FLUSH, "name": "MYTH: 4 OF A KIND FLUSH", "slot_indices": inv4.slice(0, 4) }

	# 4. Myth: Five of a Kind (5 same rank, mixed suits)
	if count == 5 and top_count >= 5:
		return { "hand_type": HandType.FIVE_OF_A_KIND, "name": "MYTH: 5 OF A KIND", "slot_indices": active_indices }

	# 5 & 6. Royal Flush / Straight Flush
	if is_flush and is_straight:
		var non_joker_ranks: Array = rank_groups.keys()
		non_joker_ranks.sort()
		var is_royal: bool = non_joker_ranks.is_empty() or int(non_joker_ranks.front()) >= 10
		if is_royal:
			return { "hand_type": HandType.ROYAL_FLUSH, "name": "ROYAL FLUSH", "slot_indices": active_indices }
		return { "hand_type": HandType.STRAIGHT_FLUSH, "name": "STRAIGHT FLUSH", "slot_indices": active_indices }

	# 7. Four of a Kind
	if top_count >= 4:
		var involved: Array[int] = []
		if sorted_ranks.size() > 0:
			involved.append_array(rank_groups[sorted_ranks[0]])
		involved.append_array(joker_indices)
		return { "hand_type": HandType.FOUR_OF_A_KIND, "name": "FOUR OF A KIND", "slot_indices": involved.slice(0, 4) }

	# 8. Full House (3 + 2 across all 5 slots)
	if count == 5 and top_count == 3 and second_count == 2:
		var three_suit: int = slots[rank_groups[sorted_ranks[0]][0]].suit if sorted_ranks.size() > 0 else CardData.Suit.SPADE
		var pair_suit: int = slots[rank_groups[sorted_ranks[1]][0]].suit if sorted_ranks.size() > 1 else three_suit
		return {
			"hand_type": HandType.FULL_HOUSE,
			"name": "FULL HOUSE",
			"slot_indices": active_indices,
			"three_suit": three_suit,
			"pair_suit": pair_suit,
		}

	# 9. Flush
	if is_flush:
		return { "hand_type": HandType.FLUSH, "name": "FLUSH", "slot_indices": active_indices }

	# 10. Straight
	if is_straight:
		return { "hand_type": HandType.STRAIGHT, "name": "STRAIGHT", "slot_indices": active_indices }

	# 11. Three of a Kind
	if top_count == 3:
		var involved3: Array[int] = []
		if sorted_ranks.size() > 0:
			involved3.append_array(rank_groups[sorted_ranks[0]])
		involved3.append_array(joker_indices)
		return { "hand_type": HandType.THREE_OF_A_KIND, "name": "THREE OF A KIND", "slot_indices": involved3.slice(0, 3) }

	# 12. Two Pair
	if top_count == 2 and second_count == 2:
		var involved2p: Array[int] = []
		involved2p.append_array(rank_groups[sorted_ranks[0]])
		involved2p.append_array(rank_groups[sorted_ranks[1]])
		return { "hand_type": HandType.TWO_PAIR, "name": "TWO PAIR", "slot_indices": involved2p }

	# 13. One Pair
	if top_count == 2:
		var involved1p: Array[int] = []
		if sorted_ranks.size() > 0:
			involved1p.append_array(rank_groups[sorted_ranks[0]])
		involved1p.append_array(joker_indices)
		return { "hand_type": HandType.PAIR, "name": "PAIR", "slot_indices": involved1p.slice(0, 2) }

	return { "hand_type": HandType.NONE, "name": "No Hand", "slot_indices": [] }

func _check_straight(unique_ranks: Array, joker_count: int) -> bool:
	if unique_ranks.size() + joker_count < 5:
		return false
	unique_ranks.sort()
	# Standard straight check
	if unique_ranks.back() - unique_ranks.front() <= 4:
		return true
	# Ace-low straight check (A=14 treated as 1: A-2-3-4-5)
	if 14 in unique_ranks:
		var low_ace_ranks: Array = []
		for r in unique_ranks:
			low_ace_ranks.append(1 if r == 14 else r)
		low_ace_ranks.sort()
		if low_ace_ranks.back() - low_ace_ranks.front() <= 4:
			return true
	return false
