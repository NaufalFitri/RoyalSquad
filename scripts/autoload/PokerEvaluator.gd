extends Node

enum HandType {
	NONE,
	PAIR,
	TWO_PAIR,
	THREE_OF_A_KIND,
	STRAIGHT,
	FLUSH,
	FULL_HOUSE,
	FOUR_OF_A_KIND,
	STRAIGHT_FLUSH,
	ROYAL_FLUSH
}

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

	# Group non-joker cards by rank and suit
	var rank_groups: Dictionary = {} # rank -> Array[int] (slot indices)
	var suit_groups: Dictionary = {} # suit -> Array[int] (slot indices)
	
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

	var is_flush := false
	var is_straight := false
	
	# Check 5-card hands (Flush & Straight)
	if count == 5:
		# Flush: all non-jokers share 1 suit
		if suit_groups.size() <= 1:
			is_flush = true
		
		# Straight: 5 distinct ranks within a span of 4 (including Ace-low A-2-3-4-5)
		is_straight = _check_straight(rank_groups.keys(), joker_indices.size())
		
		if is_flush and is_straight:
			var non_joker_ranks: Array = rank_groups.keys()
			non_joker_ranks.sort()
			var is_royal: bool = non_joker_ranks.is_empty() or int(non_joker_ranks.front()) >= 10
			if is_royal:
				return { "hand_type": HandType.ROYAL_FLUSH, "name": "ROYAL FLUSH", "slot_indices": active_indices }
			return { "hand_type": HandType.STRAIGHT_FLUSH, "name": "STRAIGHT FLUSH", "slot_indices": active_indices }

	# Sort rank counts descending to detect 4-of-a-kind, Full House, 3-of-a-kind, Pairs
	var sorted_ranks := rank_groups.keys()
	sorted_ranks.sort_custom(func(a, b):
		if rank_groups[a].size() == rank_groups[b].size():
			return a > b # Prefer higher rank on ties
		return rank_groups[a].size() > rank_groups[b].size()
	)
	
	var top_count: int = (rank_groups[sorted_ranks[0]].size() if sorted_ranks.size() > 0 else 0) + joker_indices.size()
	var second_count: int = rank_groups[sorted_ranks[1]].size() if sorted_ranks.size() > 1 else 0

	# 1. Four of a Kind
	if top_count >= 4:
		var involved: Array[int] = []
		if sorted_ranks.size() > 0:
			involved.append_array(rank_groups[sorted_ranks[0]])
		involved.append_array(joker_indices)
		return { "hand_type": HandType.FOUR_OF_A_KIND, "name": "FOUR OF A KIND", "slot_indices": involved.slice(0, 4) }

	# 2. Full House (3 + 2 across all 5 slots)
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

	# 3. Flush
	if is_flush:
		return { "hand_type": HandType.FLUSH, "name": "FLUSH", "slot_indices": active_indices }

	# 4. Straight
	if is_straight:
		return { "hand_type": HandType.STRAIGHT, "name": "STRAIGHT", "slot_indices": active_indices }

	# 5. Three of a Kind
	if top_count == 3:
		var involved: Array[int] = []
		if sorted_ranks.size() > 0:
			involved.append_array(rank_groups[sorted_ranks[0]])
		involved.append_array(joker_indices)
		return { "hand_type": HandType.THREE_OF_A_KIND, "name": "THREE OF A KIND", "slot_indices": involved.slice(0, 3) }

	# 6. Two Pair
	if top_count == 2 and second_count == 2:
		var involved: Array[int] = []
		involved.append_array(rank_groups[sorted_ranks[0]])
		involved.append_array(rank_groups[sorted_ranks[1]])
		return { "hand_type": HandType.TWO_PAIR, "name": "TWO PAIR", "slot_indices": involved }

	# 7. One Pair
	if top_count == 2:
		var involved: Array[int] = []
		if sorted_ranks.size() > 0:
			involved.append_array(rank_groups[sorted_ranks[0]])
		involved.append_array(joker_indices)
		return { "hand_type": HandType.PAIR, "name": "PAIR", "slot_indices": involved.slice(0, 2) }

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
