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
	DOUBLE_TRIPS,           # 14 (Impossible - 6 cards: 3+3)
	SIX_OF_A_KIND,          # 15 (Impossible - 6 cards)
	FULL_MANSION,           # 16 (Impossible - 7 cards: 4+3)
	SEVEN_OF_A_KIND,        # 17 (Impossible - 7 cards)
	OCTET_FLUSH,            # 18 (Impossible - 8 cards same suit)
}

const FUSION_META := {
	HandType.NONE:                  { "power": 0,  "name": "Base Card",                    "inherit": 0.15, "tier": 1,  "form": CardData.AscendedForm.NONE,                     "myth": false, "impossible": false },
	HandType.PAIR:                  { "power": 1,  "name": "Pair",                         "inherit": 0.15, "tier": 2,  "form": CardData.AscendedForm.NONE,                     "myth": false, "impossible": false },
	HandType.TWO_PAIR:              { "power": 2,  "name": "Two Pair",                     "inherit": 0.12, "tier": 3,  "form": CardData.AscendedForm.NONE,                     "myth": false, "impossible": false },
	HandType.THREE_OF_A_KIND:       { "power": 3,  "name": "Three of a Kind",              "inherit": 0.15, "tier": 4,  "form": CardData.AscendedForm.NONE,                     "myth": false, "impossible": false },
	HandType.STRAIGHT:              { "power": 4,  "name": "Straight",                     "inherit": 0.15, "tier": 3,  "form": CardData.AscendedForm.STRAIGHT_AVATAR,          "myth": false, "impossible": false },
	HandType.FLUSH:                 { "power": 5,  "name": "Flush",                        "inherit": 0.18, "tier": 4,  "form": CardData.AscendedForm.GREATER_FLUSH,            "myth": false, "impossible": false },
	HandType.FULL_HOUSE:            { "power": 6,  "name": "Full House",                   "inherit": 0.20, "tier": 4,  "form": CardData.AscendedForm.FULL_HOUSE_PARAGON,       "myth": false, "impossible": false },
	HandType.FOUR_OF_A_KIND:        { "power": 7,  "name": "Four of a Kind",               "inherit": 0.22, "tier": 5,  "form": CardData.AscendedForm.FOUR_KIND_CHAMPION,       "myth": false, "impossible": false },
	HandType.STRAIGHT_FLUSH:        { "power": 8,  "name": "Straight Flush",               "inherit": 0.28, "tier": 6,  "form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, "myth": false, "impossible": false },
	HandType.ROYAL_FLUSH:           { "power": 9,  "name": "Royal Flush",                  "inherit": 0.35, "tier": 7,  "form": CardData.AscendedForm.ROYAL_MONARCH,            "myth": false, "impossible": false },
	HandType.FIVE_OF_A_KIND:        { "power": 10, "name": "Myth: 5 of a Kind",            "inherit": 0.40, "tier": 8,  "form": CardData.AscendedForm.MYTH_FIVE_KIND,           "myth": true,  "impossible": false },
	HandType.FOUR_OF_A_KIND_FLUSH:  { "power": 11, "name": "Myth: 4 of a Kind Flush",      "inherit": 0.45, "tier": 9,  "form": CardData.AscendedForm.MYTH_FOUR_FLUSH,          "myth": true,  "impossible": false },
	HandType.FLUSH_HOUSE:           { "power": 12, "name": "Myth: Flush House",            "inherit": 0.48, "tier": 9,  "form": CardData.AscendedForm.MYTH_FLUSH_HOUSE,         "myth": true,  "impossible": false },
	HandType.FIVE_OF_A_KIND_FLUSH:  { "power": 13, "name": "Myth: 5 of a Kind Flush",      "inherit": 0.55, "tier": 10, "form": CardData.AscendedForm.MYTH_FIVE_FLUSH,          "myth": true,  "impossible": false },
	HandType.DOUBLE_TRIPS:          { "power": 14, "name": "Impossible: Twin Trips",       "inherit": 0.58, "tier": 11, "form": CardData.AscendedForm.IMPOSSIBLE_CELESTIAL,     "myth": true,  "impossible": true },
	HandType.SIX_OF_A_KIND:         { "power": 15, "name": "Impossible: 6 of a Kind",      "inherit": 0.62, "tier": 11, "form": CardData.AscendedForm.IMPOSSIBLE_CELESTIAL,     "myth": true,  "impossible": true },
	HandType.FULL_MANSION:          { "power": 16, "name": "Impossible: Full Mansion",     "inherit": 0.66, "tier": 12, "form": CardData.AscendedForm.IMPOSSIBLE_DIVINE,        "myth": true,  "impossible": true },
	HandType.SEVEN_OF_A_KIND:       { "power": 17, "name": "Impossible: 7 of a Kind",      "inherit": 0.70, "tier": 12, "form": CardData.AscendedForm.IMPOSSIBLE_DIVINE,        "myth": true,  "impossible": true },
	HandType.OCTET_FLUSH:           { "power": 18, "name": "Impossible: Octet Imperial",   "inherit": 0.76, "tier": 13, "form": CardData.AscendedForm.IMPOSSIBLE_DIVINE,        "myth": true,  "impossible": true },
}


static func get_fusion_meta(hand_type: int) -> Dictionary:
	return FUSION_META.get(hand_type, FUSION_META[HandType.NONE])


static func hand_power_rank(hand_type: int) -> int:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return int(meta.get("power", 0))


static func is_myth_hand(hand_type: int) -> bool:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return bool(meta.get("myth", false))


static func is_impossible_hand(hand_type: int) -> bool:
	var meta: Dictionary = FUSION_META.get(hand_type, {})
	return bool(meta.get("impossible", false))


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

	var sorted_ranks := rank_groups.keys()
	sorted_ranks.sort_custom(func(a, b):
		if rank_groups[a].size() == rank_groups[b].size():
			return a > b
		return rank_groups[a].size() > rank_groups[b].size()
	)
	var sorted_suits := suit_groups.keys()
	sorted_suits.sort_custom(func(a, b):
		return (suit_groups[a] as Array).size() > (suit_groups[b] as Array).size()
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

	# --- IMPOSSIBLE COMBINATIONS (6-8 cards; requires +3 Hand Satchel) ---
	# I1. Impossible: Octet Imperial (8 cards of the exact same suit)
	if count >= 8:
		for s in sorted_suits:
			var scards: Array = suit_groups[s]
			if scards.size() + j_count >= 8:
				return { "hand_type": HandType.OCTET_FLUSH, "name": "IMPOSSIBLE: OCTET IMPERIAL", "slot_indices": _take_slots(scards, joker_indices, 8) }
		if sorted_suits.is_empty() and j_count >= 8:
			return { "hand_type": HandType.OCTET_FLUSH, "name": "IMPOSSIBLE: OCTET IMPERIAL", "slot_indices": joker_indices.slice(0, 8) }

	# I2. Impossible: 7 of a Kind
	if count >= 7 and top_count >= 7:
		var rslots7: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.SEVEN_OF_A_KIND, "name": "IMPOSSIBLE: 7 OF A KIND", "slot_indices": _take_slots(rslots7, joker_indices, 7) }

	# I3. Impossible: Full Mansion (4 of a Kind + 3 of a Kind across 7 cards)
	if count >= 7:
		var mansion := _find_paired_group_indices(rank_groups, sorted_ranks, joker_indices, 4, 3)
		if not mansion.is_empty():
			return { "hand_type": HandType.FULL_MANSION, "name": "IMPOSSIBLE: FULL MANSION", "slot_indices": mansion }

	# I4. Impossible: 6 of a Kind
	if count >= 6 and top_count >= 6:
		var rslots6: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.SIX_OF_A_KIND, "name": "IMPOSSIBLE: 6 OF A KIND", "slot_indices": _take_slots(rslots6, joker_indices, 6) }

	# I5. Impossible: Twin Trips (Two 3-of-a-Kinds across 6 cards)
	if count >= 6:
		var trips := _find_paired_group_indices(rank_groups, sorted_ranks, joker_indices, 3, 3)
		if not trips.is_empty():
			return { "hand_type": HandType.DOUBLE_TRIPS, "name": "IMPOSSIBLE: TWIN TRIPS", "slot_indices": trips }

	# --- MYTH & STANDARD COMBINATIONS (supports 5-8 cards in hand) ---
	# 1. Myth: Five of a Kind Flush (5 same rank & same suit)
	if count >= 5 and top_sr_count >= 5:
		var sr5: Array = sr_groups[sorted_sr[0]] if sorted_sr.size() > 0 else []
		return { "hand_type": HandType.FIVE_OF_A_KIND_FLUSH, "name": "MYTH: 5 OF A KIND FLUSH", "slot_indices": _take_slots(sr5, joker_indices, 5) }

	# 2. Myth: Flush House (Full House where all 5 share 1 suit)
	if count >= 5:
		for s in sorted_suits:
			var scards: Array = suit_groups[s]
			if scards.size() + j_count < 5:
				continue
			var suit_rank_map: Dictionary = {}
			for slot_idx in scards:
				var r := slots[int(slot_idx)].rank
				if not suit_rank_map.has(r):
					suit_rank_map[r] = []
				suit_rank_map[r].append(slot_idx)
			var sranks := suit_rank_map.keys()
			sranks.sort_custom(func(a, b): return (suit_rank_map[a] as Array).size() > (suit_rank_map[b] as Array).size())
			var fhouse := _find_paired_group_indices(suit_rank_map, sranks, joker_indices, 3, 2)
			if not fhouse.is_empty():
				return {
					"hand_type": HandType.FLUSH_HOUSE,
					"name": "MYTH: FLUSH HOUSE",
					"slot_indices": fhouse,
					"three_suit": int(s),
					"pair_suit": int(s),
				}

	# 3. Myth: Four of a Kind Flush (4 same rank & same suit)
	if top_sr_count >= 4:
		var inv4: Array = sr_groups[sorted_sr[0]] if sorted_sr.size() > 0 else []
		return { "hand_type": HandType.FOUR_OF_A_KIND_FLUSH, "name": "MYTH: 4 OF A KIND FLUSH", "slot_indices": _take_slots(inv4, joker_indices, 4) }

	# 4. Myth: Five of a Kind (5 same rank, mixed suits)
	if count >= 5 and top_count >= 5:
		var rslots5: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.FIVE_OF_A_KIND, "name": "MYTH: 5 OF A KIND", "slot_indices": _take_slots(rslots5, joker_indices, 5) }

	# 5 & 6. Royal Flush / Straight Flush (best 5-card suited straight in hand)
	if count >= 5:
		var best_sf: Dictionary = {}
		for s in sorted_suits:
			var scards: Array = suit_groups[s]
			if scards.size() + j_count < 5:
				continue
			var suit_rank_map: Dictionary = {}
			for slot_idx in scards:
				var r := slots[int(slot_idx)].rank
				if not suit_rank_map.has(r):
					suit_rank_map[r] = []
				suit_rank_map[r].append(slot_idx)
			var sf_res := _find_best_5_straight(suit_rank_map, joker_indices)
			if not sf_res.is_empty():
				if best_sf.is_empty() or int(sf_res["top_rank"]) > int(best_sf["top_rank"]):
					best_sf = sf_res
		if best_sf.is_empty() and j_count >= 5:
			best_sf = { "top_rank": 14, "indices": joker_indices.slice(0, 5) }
		if not best_sf.is_empty():
			if int(best_sf["top_rank"]) == 14:
				return { "hand_type": HandType.ROYAL_FLUSH, "name": "ROYAL FLUSH", "slot_indices": best_sf["indices"] }
			return { "hand_type": HandType.STRAIGHT_FLUSH, "name": "STRAIGHT FLUSH", "slot_indices": best_sf["indices"] }

	# 7. Four of a Kind
	if top_count >= 4:
		var rslots4: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.FOUR_OF_A_KIND, "name": "FOUR OF A KIND", "slot_indices": _take_slots(rslots4, joker_indices, 4) }

	# 8. Full House (3 + 2 across 5 cards)
	if count >= 5:
		var fh := _find_paired_group_indices(rank_groups, sorted_ranks, joker_indices, 3, 2)
		if not fh.is_empty():
			var three_suit: int = slots[fh[0]].suit if slots[fh[0]] != null else CardData.Suit.SPADE
			var pair_suit: int = slots[fh[3]].suit if fh.size() > 3 and slots[fh[3]] != null else three_suit
			return {
				"hand_type": HandType.FULL_HOUSE,
				"name": "FULL HOUSE",
				"slot_indices": fh,
				"three_suit": three_suit,
				"pair_suit": pair_suit,
			}

	# 9. Flush (5 cards same suit)
	if count >= 5:
		for s in sorted_suits:
			var scards: Array = suit_groups[s]
			if scards.size() + j_count >= 5:
				return { "hand_type": HandType.FLUSH, "name": "FLUSH", "slot_indices": _take_slots(scards, joker_indices, 5) }
		if sorted_suits.is_empty() and j_count >= 5:
			return { "hand_type": HandType.FLUSH, "name": "FLUSH", "slot_indices": joker_indices.slice(0, 5) }

	# 10. Straight (best 5-card run)
	if count >= 5:
		var st_res := _find_best_5_straight(rank_groups, joker_indices)
		if not st_res.is_empty():
			return { "hand_type": HandType.STRAIGHT, "name": "STRAIGHT", "slot_indices": st_res["indices"] }

	# 11. Three of a Kind
	if top_count == 3:
		var rslots3: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.THREE_OF_A_KIND, "name": "THREE OF A KIND", "slot_indices": _take_slots(rslots3, joker_indices, 3) }

	# 12. Two Pair
	if top_count == 2 and second_count == 2:
		var involved2p: Array[int] = []
		involved2p.append_array(rank_groups[sorted_ranks[0]].slice(0, 2))
		involved2p.append_array(rank_groups[sorted_ranks[1]].slice(0, 2))
		return { "hand_type": HandType.TWO_PAIR, "name": "TWO PAIR", "slot_indices": involved2p }

	# 13. One Pair
	if top_count == 2:
		var rslots2: Array = rank_groups[sorted_ranks[0]] if sorted_ranks.size() > 0 else []
		return { "hand_type": HandType.PAIR, "name": "PAIR", "slot_indices": _take_slots(rslots2, joker_indices, 2) }

	return { "hand_type": HandType.NONE, "name": "No Hand", "slot_indices": [] }


func _take_slots(primary: Array, jokers: Array[int], target_len: int) -> Array[int]:
	var out: Array[int] = []
	for s in primary:
		if out.size() >= target_len:
			break
		out.append(int(s))
	for ji in jokers:
		if out.size() >= target_len:
			break
		if not out.has(ji):
			out.append(ji)
	return out


func _find_paired_group_indices(rank_map: Dictionary, sorted_ranks: Array, jokers: Array[int], need_a: int, need_b: int) -> Array[int]:
	var j_avail := jokers.size()
	for i in range(sorted_ranks.size()):
		var ra = sorted_ranks[i]
		var list_a: Array = rank_map[ra]
		var take_a := mini(list_a.size(), need_a)
		var miss_a := need_a - take_a
		if miss_a > j_avail:
			continue
		for j in range(sorted_ranks.size()):
			if i == j:
				continue
			var rb = sorted_ranks[j]
			var list_b: Array = rank_map[rb]
			var take_b := mini(list_b.size(), need_b)
			var miss_b := need_b - take_b
			if miss_a + miss_b <= j_avail:
				var out: Array[int] = []
				for k in range(take_a):
					out.append(int(list_a[k]))
				for k in range(take_b):
					out.append(int(list_b[k]))
				var used_j := 0
				for ji in jokers:
					if used_j >= miss_a + miss_b:
						break
					out.append(ji)
					used_j += 1
				return out
	return []


func _find_best_5_straight(rank_map: Dictionary, jokers: Array[int]) -> Dictionary:
	var windows: Array[Array] = []
	for high in range(14, 5, -1):
		windows.append([high - 4, high - 3, high - 2, high - 1, high])
	windows.append([14, 2, 3, 4, 5]) # Wheel straight (A-2-3-4-5)
	var j_avail := jokers.size()
	for win in windows:
		var picked: Array[int] = []
		for r in win:
			if rank_map.has(r) and not (rank_map[r] as Array).is_empty():
				picked.append(int(rank_map[r][0]))
		var missing := 5 - picked.size()
		if missing <= j_avail:
			for ji in range(missing):
				picked.append(jokers[ji])
			var top_r := 5 if int(win[0]) == 14 else int(win[4])
			return { "top_rank": top_r, "indices": picked }
	return {}
