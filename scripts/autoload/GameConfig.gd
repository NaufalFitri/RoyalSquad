# res://scripts/autoload/GameConfig.gd
extends Node

# Stores the mode and difficulty chosen on the main menu.
const MODE_NORMAL := "normal"
const MODE_INFINITY := "infinity"
const MODE_TOWER := "tower"
const DIFF_EASY := "easy"
const DIFF_NORMAL := "normal"
const DIFF_HARD := "hard"

var mode: String = MODE_NORMAL
var difficulty: String = DIFF_NORMAL

signal profile_changed
signal discovery_changed
signal mail_changed

const TOOLTIP_FONT := preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const DISCOVERY_SAVE_PATH := "user://discovered_cards.cfg"
const PROFILE_SAVE_PATH := "user://player_profile.cfg"
const LOCAL_GRANT_PATH := "user://local_grant.cfg"
const RUN_SAVE_FMT := "user://save_run_%s.cfg"
const MAX_CARD_UPGRADE_LEVEL := 5
const MAX_ACTIVE_RELICS_PER_RUN := 3
const BASE_MAX_HELD_RELICS_PER_RUN := 5
const RELIC_CAPACITY_RELIC_ID := "grand_reliquary_belt"
const RELIC_CAPACITY_BONUS := 2
const PASSIVE_CAPACITY_BONUS := 1
const MAX_ACTIVE_PASSIVE_RELICS := 2
const MAX_DEPOSITED_RUN_GOLD := 1000
const DEPOSIT_FEE_PCT := 10
const MERGED_SHOP_STOCK_LIMIT := 6
const MERGED_SHOP_REROLL_GOLD := 50
const MERGED_SHOP_TIERS := [
	{
		"id": "straight",
		"name": "Ascended (Straight)",
		"tag": "UNCOMMON · ★3",
		"rarity": "UNCOMMON",
		"form": CardData.AscendedForm.STRAIGHT_AVATAR,
		"tier": 3,
		"hand_type": 4,
		"price": 100,
		"icon": "res://assets/sprites/units/AscendWyvern.png",
		"desc": "Rolls a random Straight-tier Ascended card you have already discovered in battle (★3). Equip 1 in your Run Loadout.",
	},
	{
		"id": "flush",
		"name": "Greater (Flush)",
		"tag": "RARE · ★4",
		"rarity": "RARE",
		"form": CardData.AscendedForm.GREATER_FLUSH,
		"tier": 4,
		"hand_type": 5,
		"price": 130,
		"icon": "res://assets/sprites/units/GreaterPhoenix.png",
		"desc": "Rolls a random Flush-tier Greater card you have already discovered in battle (★4). Equip 1 in your Run Loadout.",
	},
	{
		"id": "full_house",
		"name": "Paragon (Full House)",
		"tag": "RARE · ★4",
		"rarity": "RARE",
		"form": CardData.AscendedForm.FULL_HOUSE_PARAGON,
		"tier": 4,
		"hand_type": 6,
		"price": 165,
		"icon": "res://assets/sprites/units/ParagonGolem.png",
		"desc": "Rolls a random Full House Paragon card you have already discovered in battle (★4). Equip 1 in your Run Loadout.",
	},
	{
		"id": "four_kind",
		"name": "Champion (4 of a Kind)",
		"tag": "EPIC · ★5",
		"rarity": "EPIC",
		"form": CardData.AscendedForm.FOUR_KIND_CHAMPION,
		"tier": 5,
		"hand_type": 7,
		"price": 210,
		"icon": "res://assets/sprites/units/ChampionElf.png",
		"desc": "Rolls a random 4-of-a-Kind Champion card you have already discovered in battle (★5). Equip 1 in your Run Loadout.",
	},
	{
		"id": "straight_flush",
		"name": "Sovereign (Str. Flush)",
		"tag": "EPIC+ · ★6",
		"rarity": "EPIC",
		"form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN,
		"tier": 6,
		"hand_type": 8,
		"price": 260,
		"icon": "res://assets/sprites/units/SovereignWyvern.png",
		"desc": "Rolls a random Straight Flush Sovereign card you have already discovered in battle (★6). Equip 1 in your Run Loadout.",
	},
]
const BASE_CARD_STATS := {
	CardData.Suit.SPADE: {"hp": 85.0, "atk": 24.0},
	CardData.Suit.HEART: {"hp": 90.0, "atk": 14.0},
	CardData.Suit.CLUB: {"hp": 165.0, "atk": 22.0},
	CardData.Suit.DIAMOND: {"hp": 80.0, "atk": 26.0},
}

var _tooltip_theme: Theme = null
var discovered_card_ids: Dictionary = {}
var seen_evolution_showcases: Dictionary = {}
var pending_loaded_run: Dictionary = {}

var treasury_gold: int = 120
var forge_embers: int = 3
var card_upgrades: Dictionary = {}
var discovered_relic_counts: Dictionary = {}
var arena_tutorial_done: bool = false
var vault_relics: Array[String] = []
var prepared_relics: Array[String] = []
var pending_new_run_relics: Array[String] = []
var deposited_run_gold: int = 0
var owned_merged_cards: Array[Dictionary] = []
var prepared_merged_card: Dictionary = {}
var pending_new_run_merged_card: Dictionary = {}
var merged_shop_stock: Array[Dictionary] = []
var mails: Array[Dictionary] = []
var deleted_mail_ids: Array[String] = []
var discovered_enemies: Dictionary = {}

const DEFAULT_PROFILE_NAME := "ROYAL COMMANDER"
const DEFAULT_PROFILE_MOTTO := "Forge your hand, command the squad."
const PROFILE_AVATARS := [
	{"id": "adventurer", "label": "Guild Captain", "tex": "res://assets/sprites/ui/tavern/workstations/adventurer_portrait.png"},
	{"id": "wyvern", "label": "Wyvern Assassin", "tex": "res://assets/sprites/units/Wyvern.png"},
	{"id": "phoenix", "label": "Phoenix Medic", "tex": "res://assets/sprites/units/Phoenix.png"},
	{"id": "golem", "label": "Iron Golem", "tex": "res://assets/sprites/units/BaseGolem.png"},
	{"id": "archer", "label": "Elven Marksman", "tex": "res://assets/sprites/units/BaseElf.png"},
	{"id": "sun_joker", "label": "Sun Jester", "tex": "res://assets/sprites/units/sunJoker.png"},
	{"id": "moon_joker", "label": "Moon Oracle", "tex": "res://assets/sprites/units/moonJoker.png"},
	{"id": "royal_seal", "label": "Royal Crest", "tex": "res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png"},
]
const PROFILE_TITLES := [
	"",
	"Royal Strategist",
	"Poker Sovereign",
	"Tavern Legend",
	"Relic Seeker",
	"Shadow Tactician",
	"Guild Founder",
]
const PROFILE_BANNERS := [
	{"id": "royal_gold", "label": "Royal Gold", "border": Color(0.95, 0.78, 0.28, 1.0), "bg": Color(0.11, 0.055, 0.044, 0.96), "accent": Color(1.0, 0.86, 0.36, 1.0)},
	{"id": "crimson_guard", "label": "Crimson Guard", "border": Color(0.88, 0.28, 0.28, 1.0), "bg": Color(0.14, 0.04, 0.045, 0.96), "accent": Color(1.0, 0.56, 0.48, 1.0)},
	{"id": "emerald_warden", "label": "Emerald Warden", "border": Color(0.30, 0.84, 0.52, 1.0), "bg": Color(0.04, 0.11, 0.07, 0.96), "accent": Color(0.54, 0.96, 0.68, 1.0)},
	{"id": "sapphire_arcane", "label": "Arcane Sapphire", "border": Color(0.36, 0.68, 1.0, 1.0), "bg": Color(0.04, 0.07, 0.14, 0.96), "accent": Color(0.58, 0.84, 1.0, 1.0)},
	{"id": "obsidian_crown", "label": "Abyssal Violet", "border": Color(0.76, 0.44, 1.0, 1.0), "bg": Color(0.09, 0.045, 0.13, 0.96), "accent": Color(0.88, 0.68, 1.0, 1.0)},
]
const ENEMY_KEYS := {
	0: "GOBLIN",
	1: "SKELETON_KNIGHT",
	2: "GOBLIN_GOLEM",
	3: "ELITE_DREAD_KNIGHT",
	4: "BOSS_OVERLORD",
	5: "ELITE_GOBLIN_WARBOSS",
	6: "ELITE_SIEGE_OGRE",
	7: "BOSS_NECROMANCER",
	8: "BOSS_ARCHMAGE",
	9: "BOSS_BLOOD_LORD",
	10: "BOSS_FROST_COLOSSUS",
	11: "SKELETON_CROSSBOW",
	12: "BOSS_VOID_ARBALEST",
}

var profile_name: String = DEFAULT_PROFILE_NAME
var profile_avatar_id: String = "adventurer"
var profile_title: String = ""
var profile_banner_id: String = "royal_gold"
var profile_motto: String = DEFAULT_PROFILE_MOTTO
var career_stats: Dictionary = {
	"runs_played": 0,
	"victories": 0,
	"best_score": 0,
	"best_wave": 0,
	"total_gold_earned": 0,
	"total_waves_cleared": 0,
	"total_fusions": 0,
	"total_units_summoned": 0,
	"total_cards_drawn": 0,
	"total_cards_sold": 0,
	"best_hand": "No Hand",
	"best_hand_type": -1,
	"hand_counts": {},
}
var run_history: Array[Dictionary] = []


static func get_run_save_path(mode_id: String) -> String:
	var clean := mode_id if mode_id in [MODE_NORMAL, MODE_INFINITY, MODE_TOWER] else MODE_NORMAL
	return RUN_SAVE_FMT % clean


static func haptic(ms: int = 16) -> void:
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or DisplayServer.is_touchscreen_available():
		Input.vibrate_handheld(clampi(ms, 8, 80))


static func serialize_card(card: CardData) -> Dictionary:
	if card == null:
		return {}
	return {
		"card_name": card.card_name,
		"suit": int(card.suit),
		"rank": int(card.rank),
		"is_joker": card.is_joker,
		"is_moon_variant": card.is_moon_variant,
		"evolution_tier": int(card.evolution_tier),
		"exclude_from_fusion": card.exclude_from_fusion,
		"ascended_form": int(card.ascended_form),
		"is_fusion_locked": card.is_fusion_locked,
		"highest_fusion_hand": int(card.highest_fusion_hand),
		"bonus_hp": card.bonus_hp,
		"bonus_atk": card.bonus_atk,
		"spawn_hp_ratio": card.spawn_hp_ratio,
		"inherited_suits": card.inherited_suits.duplicate(),
		"merge_history": card.merge_history.duplicate(),
		"combat_stance": int(card.combat_stance),
		"is_staying": bool(card.is_staying),
		"has_order_point": card.has_order_point,
		"order_target_x": card.order_target_pos.x,
		"order_target_y": card.order_target_pos.y,
	}


static func deserialize_card(data: Dictionary) -> CardData:
	if data.is_empty():
		return null
	var c := CardData.new()
	c.card_name = str(data.get("card_name", "Wyvern"))
	c.suit = int(data.get("suit", CardData.Suit.SPADE)) as CardData.Suit
	c.rank = clampi(int(data.get("rank", 2)), 2, 14)
	c.is_joker = bool(data.get("is_joker", false))
	c.is_moon_variant = bool(data.get("is_moon_variant", false))
	c.evolution_tier = maxi(1, int(data.get("evolution_tier", 1)))
	c.exclude_from_fusion = bool(data.get("exclude_from_fusion", false))
	c.ascended_form = int(data.get("ascended_form", CardData.AscendedForm.NONE)) as CardData.AscendedForm
	c.is_fusion_locked = bool(data.get("is_fusion_locked", false))
	c.highest_fusion_hand = int(data.get("highest_fusion_hand", 0))
	c.bonus_hp = float(data.get("bonus_hp", 0.0))
	c.bonus_atk = float(data.get("bonus_atk", 0.0))
	c.spawn_hp_ratio = clampf(float(data.get("spawn_hp_ratio", 1.0)), 0.05, 1.0)
	c.inherited_suits.clear()
	var inh: Variant = data.get("inherited_suits", [])
	if inh is Array:
		for s in inh:
			c.inherited_suits.append(int(s))
	c.merge_history.clear()
	var hist: Variant = data.get("merge_history", [])
	if hist is Array:
		for h in hist:
			c.merge_history.append(str(h))
	var raw_stance := int(data.get("combat_stance", 0))
	var legacy_stay := (raw_stance == 2)
	c.combat_stance = 0 if legacy_stay else clampi(raw_stance, 0, 1)
	c.is_staying = bool(data.get("is_staying", legacy_stay))
	c.has_order_point = bool(data.get("has_order_point", false))
	c.order_target_pos = Vector2(float(data.get("order_target_x", 0.0)), float(data.get("order_target_y", 0.0)))
	return c


func has_saved_run(mode_id: String) -> bool:
	var path := get_run_save_path(mode_id)
	if not FileAccess.file_exists(path):
		return false
	var cfg := ConfigFile.new()
	return cfg.load(path) == OK and cfg.has_section_key("run", "state")


func get_saved_run_summary(mode_id: String) -> Dictionary:
	var state := load_run_state(mode_id)
	if state.is_empty():
		return {}
	return {
		"exists": true,
		"wave": int(state.get("display_wave", 1)),
		"gold": int(state.get("chips", 0)),
		"chips": int(state.get("chips", 0)),
		"difficulty": str(state.get("difficulty", DIFF_NORMAL)),
		"units_count": int(state.get("units_count", 0)),
	}


func save_run_state(mode_id: String, state: Dictionary) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("run", "state", state)
	return cfg.save(get_run_save_path(mode_id)) == OK


func load_run_state(mode_id: String) -> Dictionary:
	var path := get_run_save_path(mode_id)
	if not FileAccess.file_exists(path):
		return {}
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return {}
	var raw: Variant = cfg.get_value("run", "state", {})
	if raw is Dictionary:
		return (raw as Dictionary).duplicate(true)
	return {}


func clear_saved_run(mode_id: String) -> void:
	var path := get_run_save_path(mode_id)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _ready() -> void:
	ensure_tooltip_theme()
	load_discovered_cards()
	load_player_profile()
	_ensure_default_mails()


static func get_card_base_id(card: CardData) -> String:
	if card == null:
		return ""
	if card.is_joker:
		return "joker_" + ("moon" if card.is_moon_joker() else "sun")
	return "s%d_r%d" % [int(card.suit), int(card.rank)]


func get_card_upgrade_level(card: CardData) -> int:
	return get_card_upgrade_level_by_id(get_card_base_id(card))


func get_card_upgrade_level_by_id(cid: String) -> int:
	if cid == "":
		return 0
	return clampi(int(card_upgrades.get(cid, 0)), 0, MAX_CARD_UPGRADE_LEVEL)


func get_card_upgrade_cost(current_level: int) -> Dictionary:
	var lvl := clampi(current_level, 0, MAX_CARD_UPGRADE_LEVEL - 1)
	return {
		"gold": 40 + lvl * 35,
		"embers": 1 + int(lvl / 2),
	}


func can_upgrade_card(card: CardData) -> bool:
	if card == null:
		return false
	var lvl := get_card_upgrade_level(card)
	if lvl >= MAX_CARD_UPGRADE_LEVEL:
		return false
	var cost := get_card_upgrade_cost(lvl)
	return treasury_gold >= int(cost["gold"]) and forge_embers >= int(cost["embers"])


func upgrade_card(card: CardData) -> bool:
	if not can_upgrade_card(card):
		return false
	var cid := get_card_base_id(card)
	var lvl := get_card_upgrade_level_by_id(cid)
	var cost := get_card_upgrade_cost(lvl)
	treasury_gold -= int(cost["gold"])
	forge_embers -= int(cost["embers"])
	card_upgrades[cid] = lvl + 1
	discover_card(card)
	save_player_profile()
	profile_changed.emit()
	return true


static func get_card_upgrade_bonus(suit: int, is_joker: bool, level: int) -> Dictionary:
	if level <= 0:
		return {"hp": 0.0, "atk": 0.0}
	var base_hp := 92.0 if is_joker else float(BASE_CARD_STATS.get(suit, {"hp": 90.0})["hp"])
	var base_atk := 22.0 if is_joker else float(BASE_CARD_STATS.get(suit, {"atk": 20.0})["atk"])
	var mult := 0.12 * float(level)
	return {
		"hp": float(roundi(base_hp * mult)),
		"atk": float(roundi(base_atk * mult)),
	}


func get_total_card_upgrades() -> int:
	var total := 0
	for k in card_upgrades.keys():
		total += clampi(int(card_upgrades[k]), 0, MAX_CARD_UPGRADE_LEVEL)
	return total


func discover_relic(relic_id: String) -> void:
	if relic_id == "":
		return
	discovered_relic_counts[relic_id] = int(discovered_relic_counts.get(relic_id, 0)) + 1
	save_player_profile()
	profile_changed.emit()


func is_relic_discovered(relic_id: String) -> bool:
	return relic_id != "" and int(discovered_relic_counts.get(relic_id, 0)) > 0


func get_relic_acquire_count(relic_id: String) -> int:
	return int(discovered_relic_counts.get(relic_id, 0))


func get_vault_relics() -> Array[String]:
	return vault_relics.duplicate()


func get_prepared_relics() -> Array[String]:
	return prepared_relics.duplicate()


func owns_relic_in_vault(relic_id: String) -> bool:
	return relic_id != "" and vault_relics.has(relic_id)


func is_relic_prepared_for_run(relic_id: String) -> bool:
	return relic_id != "" and prepared_relics.has(relic_id)


func get_remaining_prep_slots() -> int:
	return maxi(0, MAX_ACTIVE_RELICS_PER_RUN - prepared_relics.size())


static func get_max_held_relics_for_active(active_ids: Array[String]) -> int:
	return BASE_MAX_HELD_RELICS_PER_RUN + (RELIC_CAPACITY_BONUS if active_ids.has(RELIC_CAPACITY_RELIC_ID) else 0)


static func get_max_active_passives_for_active(active_passive_ids: Array[String]) -> int:
	return MAX_ACTIVE_PASSIVE_RELICS + (PASSIVE_CAPACITY_BONUS if active_passive_ids.has(RELIC_CAPACITY_RELIC_ID) else 0)


func get_prepared_slot_occupant(slot_idx: int, extra_ids: Array[String] = []) -> String:
	for rid in prepared_relics:
		if RelicCatalog.get_loadout_slot_index(rid) == slot_idx:
			return rid
	for rid in extra_ids:
		if RelicCatalog.get_loadout_slot_index(rid) == slot_idx:
			return rid
	return ""


func can_prepare_relic_with_batch(relic_id: String, extra_ids: Array[String] = []) -> Dictionary:
	if relic_id == "" or not RelicCatalog.is_valid_vault_relic(relic_id):
		return {"ok": false, "reason": "invalid", "slot_idx": -1, "slot_label": ""}
	var slot_idx := RelicCatalog.get_loadout_slot_index(relic_id)
	var slot_label := RelicCatalog.get_loadout_slot_short_label(slot_idx)
	if prepared_relics.has(relic_id) or extra_ids.has(relic_id):
		return {"ok": false, "reason": "already_selected", "slot_idx": slot_idx, "slot_label": slot_label}
	if not vault_relics.has(relic_id):
		return {"ok": false, "reason": "not_owned", "slot_idx": slot_idx, "slot_label": slot_label}
	if prepared_relics.size() + extra_ids.size() >= MAX_ACTIVE_RELICS_PER_RUN:
		return {"ok": false, "reason": "satchel_full", "slot_idx": slot_idx, "slot_label": slot_label}
	var occupant := get_prepared_slot_occupant(slot_idx, extra_ids)
	if occupant != "":
		return {"ok": false, "reason": "tier_taken", "slot_idx": slot_idx, "slot_label": slot_label, "occupant": occupant}
	return {"ok": true, "reason": "", "slot_idx": slot_idx, "slot_label": slot_label}


func add_relic_to_vault(relic_id: String) -> bool:
	if relic_id == "" or not RelicCatalog.is_valid_vault_relic(relic_id):
		return false
	if vault_relics.has(relic_id) or prepared_relics.has(relic_id):
		return false
	vault_relics.append(relic_id)
	discovered_relic_counts[relic_id] = int(discovered_relic_counts.get(relic_id, 0)) + 1
	save_player_profile()
	profile_changed.emit()
	return true


func purchase_relic_with_treasury(relic_id: String) -> Dictionary:
	if relic_id == "" or not RelicCatalog.is_valid_vault_relic(relic_id):
		return {"ok": false, "reason": "invalid"}
	if vault_relics.has(relic_id) or prepared_relics.has(relic_id):
		return {"ok": false, "reason": "owned"}
	var price := RelicCatalog.get_shard_price(relic_id)
	if price <= 0:
		return {"ok": false, "reason": "invalid"}
	if forge_embers < price:
		return {"ok": false, "reason": "no_shards", "price": price, "missing": price - forge_embers}
	forge_embers -= price
	vault_relics.append(relic_id)
	discovered_relic_counts[relic_id] = int(discovered_relic_counts.get(relic_id, 0)) + 1
	save_player_profile()
	profile_changed.emit()
	return {"ok": true, "price": price, "remaining_shards": forge_embers, "remaining_gold": treasury_gold}


func commit_relics_for_run(relic_ids: Array[String]) -> bool:
	var unique_batch: Array[String] = []
	var used_slots: Array[int] = []
	for pid in prepared_relics:
		var pslot := RelicCatalog.get_loadout_slot_index(pid)
		if pslot >= 0 and not used_slots.has(pslot):
			used_slots.append(pslot)
	for raw_id in relic_ids:
		var rid := str(raw_id)
		if rid == "" or not RelicCatalog.is_valid_vault_relic(rid):
			return false
		if unique_batch.has(rid) or prepared_relics.has(rid):
			return false
		if not vault_relics.has(rid):
			return false
		var slot_idx := RelicCatalog.get_loadout_slot_index(rid)
		if slot_idx < 0 or used_slots.has(slot_idx):
			return false
		used_slots.append(slot_idx)
		unique_batch.append(rid)
	if unique_batch.is_empty():
		return false
	if prepared_relics.size() + unique_batch.size() > MAX_ACTIVE_RELICS_PER_RUN:
		return false
	for rid in unique_batch:
		vault_relics.erase(rid)
		prepared_relics.append(rid)
	save_player_profile()
	profile_changed.emit()
	return true


func consume_prepared_relics_for_new_run() -> Array[String]:
	var out: Array[String] = []
	var used_slots: Array[int] = []
	for rid in prepared_relics:
		var slot_idx := RelicCatalog.get_loadout_slot_index(rid)
		if RelicCatalog.is_valid_vault_relic(rid) and not out.has(rid) and slot_idx >= 0 and not used_slots.has(slot_idx):
			out.append(rid)
			used_slots.append(slot_idx)
		if out.size() >= MAX_ACTIVE_RELICS_PER_RUN:
			break
	pending_new_run_relics = out.duplicate()
	if not prepared_relics.is_empty():
		prepared_relics.clear()
		save_player_profile()
		profile_changed.emit()
	return out


func take_pending_new_run_relics() -> Array[String]:
	var out := pending_new_run_relics.duplicate()
	pending_new_run_relics.clear()
	return out


func get_deposit_cost(amount: int) -> int:
	if amount <= 0:
		return 0
	return amount + int(round(float(amount) * float(DEPOSIT_FEE_PCT) / 100.0))


func get_remaining_deposit_capacity() -> int:
	return maxi(0, MAX_DEPOSITED_RUN_GOLD - deposited_run_gold)


func deposit_treasury_to_run(amount: int) -> Dictionary:
	var clean_amt := mini(amount, get_remaining_deposit_capacity())
	if clean_amt <= 0:
		return {"ok": false, "reason": "cap_reached", "cap": MAX_DEPOSITED_RUN_GOLD}
	var total_cost := get_deposit_cost(clean_amt)
	if treasury_gold < total_cost:
		return {"ok": false, "reason": "no_gold", "cost": total_cost, "missing": total_cost - treasury_gold}
	treasury_gold -= total_cost
	deposited_run_gold = mini(MAX_DEPOSITED_RUN_GOLD, deposited_run_gold + clean_amt)
	save_player_profile()
	profile_changed.emit()
	return {"ok": true, "deposited": clean_amt, "cost": total_cost, "banked": deposited_run_gold, "remaining_gold": treasury_gold}


func take_deposited_run_gold() -> int:
	var amt := maxi(0, deposited_run_gold)
	if amt > 0:
		deposited_run_gold = 0
		save_player_profile()
		profile_changed.emit()
	return amt


func get_discovered_merged_candidates_for_tier(tier_spec: Dictionary) -> Array[Dictionary]:
	var form_val: CardData.AscendedForm = int(tier_spec.get("form", CardData.AscendedForm.NONE)) as CardData.AscendedForm
	var evo_tier: int = int(tier_spec.get("tier", 3))
	var hand_type: int = int(tier_spec.get("hand_type", 4))
	var out: Array[Dictionary] = []
	for s in [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]:
		if is_merged_form_unlocked(s, form_val, false, false):
			var cname := CardData.get_creature_name_for(s, form_val, false, false)
			out.append({
				"id": "evo_s%d_%d" % [int(s), int(form_val)],
				"suit": int(s),
				"is_joker": false,
				"is_moon": false,
				"form": int(form_val),
				"tier": evo_tier,
				"hand_type": hand_type,
				"name": cname,
				"rarity": str(tier_spec.get("rarity", "RARE")),
			})
	for moon_f in [false, true]:
		if is_merged_form_unlocked(0, form_val, true, moon_f):
			var jname := CardData.get_creature_name_for(0, form_val, true, moon_f)
			out.append({
				"id": "evo_%s_%d" % ["moon" if moon_f else "sun", int(form_val)],
				"suit": 0,
				"is_joker": true,
				"is_moon": moon_f,
				"form": int(form_val),
				"tier": evo_tier,
				"hand_type": hand_type,
				"name": jname,
				"rarity": str(tier_spec.get("rarity", "RARE")),
			})
	return out


func get_all_discovered_merged_cards_up_to_epic() -> Array[Dictionary]:
	var all_cards: Array[Dictionary] = []
	for tier_spec in MERGED_SHOP_TIERS:
		var cands := get_discovered_merged_candidates_for_tier(tier_spec)
		for c in cands:
			var entry := c.duplicate(true)
			entry["price"] = int(tier_spec.get("price", 100))
			entry["tier_name"] = str(tier_spec.get("name", ""))
			entry["desc"] = str(tier_spec.get("desc", ""))
			all_cards.append(entry)
	return all_cards


func is_merged_card_armed(card_id: String) -> bool:
	return card_id != "" and str(prepared_merged_card.get("id", "")) == card_id


func is_merged_card_owned(card_id: String) -> bool:
	if is_merged_card_armed(card_id):
		return true
	for oc in owned_merged_cards:
		if str(oc.get("id", "")) == card_id:
			return true
	return false


func roll_merged_shop_stock() -> Array[Dictionary]:
	var pool := get_all_discovered_merged_cards_up_to_epic()
	merged_shop_stock.clear()
	if pool.is_empty():
		return []
	pool.shuffle()
	var take_n := mini(MERGED_SHOP_STOCK_LIMIT, pool.size())
	for i in range(take_n):
		merged_shop_stock.append(pool[i].duplicate(true))
	return get_merged_shop_stock()


func get_merged_shop_stock() -> Array[Dictionary]:
	var valid_pool := get_all_discovered_merged_cards_up_to_epic()
	if valid_pool.is_empty():
		merged_shop_stock.clear()
		return []
	if merged_shop_stock.is_empty():
		return roll_merged_shop_stock()
	var out: Array[Dictionary] = []
	for item in merged_shop_stock:
		out.append(item.duplicate(true))
	return out


func buy_specific_merged_card(entry: Dictionary) -> Dictionary:
	var cid := str(entry.get("id", ""))
	if cid == "":
		return {"ok": false, "reason": "invalid"}
	if is_merged_card_owned(cid):
		return {"ok": false, "reason": "owned"}
	var price := int(entry.get("price", 100))
	if forge_embers < price:
		return {"ok": false, "reason": "no_shards", "price": price, "missing": price - forge_embers}
	forge_embers -= price
	var clean_card := {
		"id": cid,
		"suit": int(entry.get("suit", 0)),
		"is_joker": bool(entry.get("is_joker", false)),
		"is_moon": bool(entry.get("is_moon", false)),
		"form": int(entry.get("form", CardData.AscendedForm.NONE)),
		"tier": int(entry.get("tier", 3)),
		"hand_type": int(entry.get("hand_type", 4)),
		"name": str(entry.get("name", "Champion")),
		"rarity": str(entry.get("rarity", "RARE")),
	}
	if prepared_merged_card.is_empty():
		prepared_merged_card = clean_card.duplicate(true)
	else:
		owned_merged_cards.append(clean_card.duplicate(true))
	save_player_profile()
	profile_changed.emit()
	return {"ok": true, "card": clean_card, "armed": str(prepared_merged_card.get("id", "")) == cid, "price": price, "remaining_shards": forge_embers}


func arm_merged_card_by_id(card_id: String) -> bool:
	for i in range(owned_merged_cards.size()):
		if str(owned_merged_cards[i].get("id", "")) == card_id:
			return arm_merged_card_from_owned(i)
	return false


func buy_random_merged_card_for_tier(tier_spec: Dictionary) -> Dictionary:
	var candidates := get_discovered_merged_candidates_for_tier(tier_spec)
	if candidates.is_empty():
		return {"ok": false, "reason": "undiscovered"}
	var price := int(tier_spec.get("price", 100))
	if forge_embers < price:
		return {"ok": false, "reason": "no_shards", "price": price, "missing": price - forge_embers}
	var owned_ids := {}
	for oc in owned_merged_cards:
		owned_ids[str(oc.get("id", ""))] = true
	if not prepared_merged_card.is_empty():
		owned_ids[str(prepared_merged_card.get("id", ""))] = true
	var unowned: Array[Dictionary] = []
	for c in candidates:
		if not owned_ids.has(str(c.get("id", ""))):
			unowned.append(c)
	var pool: Array[Dictionary] = unowned if not unowned.is_empty() else candidates
	var picked: Dictionary = pool[randi() % pool.size()].duplicate(true)
	forge_embers -= price
	if prepared_merged_card.is_empty():
		prepared_merged_card = picked.duplicate(true)
	else:
		owned_merged_cards.append(picked.duplicate(true))
	save_player_profile()
	profile_changed.emit()
	return {"ok": true, "card": picked, "armed": prepared_merged_card.get("id", "") == picked.get("id", ""), "price": price, "remaining_shards": forge_embers}


func arm_merged_card_from_owned(idx: int) -> bool:
	if idx < 0 or idx >= owned_merged_cards.size():
		return false
	var chosen: Dictionary = owned_merged_cards[idx].duplicate(true)
	owned_merged_cards.remove_at(idx)
	if not prepared_merged_card.is_empty():
		owned_merged_cards.append(prepared_merged_card.duplicate(true))
	prepared_merged_card = chosen
	save_player_profile()
	profile_changed.emit()
	return true


func unarm_merged_card() -> bool:
	if prepared_merged_card.is_empty():
		return false
	owned_merged_cards.append(prepared_merged_card.duplicate(true))
	prepared_merged_card.clear()
	save_player_profile()
	profile_changed.emit()
	return true


func consume_prepared_merged_card_for_new_run() -> Dictionary:
	var out: Dictionary = {}
	if not prepared_merged_card.is_empty():
		out = prepared_merged_card.duplicate(true)
		pending_new_run_merged_card = out.duplicate(true)
		prepared_merged_card.clear()
		save_player_profile()
		profile_changed.emit()
	return out


func take_pending_new_run_merged_card() -> Dictionary:
	var out := pending_new_run_merged_card.duplicate(true)
	pending_new_run_merged_card.clear()
	return out


func award_wave_clear_resources(wave_num: int, wave_gold: int) -> void:
	var earned_treasury := maxi(10, roundi(float(wave_gold) * 0.15))
	var earned_embers := 2 if (wave_num > 0 and wave_num % 10 == 0) else 1
	treasury_gold += earned_treasury
	forge_embers += earned_embers
	career_stats["total_gold_earned"] = int(career_stats.get("total_gold_earned", 0)) + wave_gold
	career_stats["total_waves_cleared"] = int(career_stats.get("total_waves_cleared", 0)) + 1
	career_stats["best_wave"] = maxi(int(career_stats.get("best_wave", 0)), wave_num)
	save_player_profile()
	profile_changed.emit()


func record_completed_run(victory: bool, mode_id: String, diff_id: String, stats: Dictionary, _owned_relics: Array = []) -> void:
	var waves := int(stats.get("waves_cleared", 0))
	var gold_peak := int(stats.get("gold_peak", 0))
	var fusions := int(stats.get("fusions", 0))
	var summoned := int(stats.get("units_summoned", 0))
	var drawn := int(stats.get("cards_drawn", 0))
	var sold := int(stats.get("cards_sold", 0))
	var best_h := str(stats.get("best_hand", "No Hand"))
	var best_ht := int(stats.get("best_hand_type", -1))
	var score := waves * 250 + gold_peak + fusions * 120 + summoned * 25 + (1000 if victory else 0)

	career_stats["runs_played"] = int(career_stats.get("runs_played", 0)) + 1
	if victory:
		career_stats["victories"] = int(career_stats.get("victories", 0)) + 1
		treasury_gold += 80
		forge_embers += 2
	career_stats["best_score"] = maxi(int(career_stats.get("best_score", 0)), score)
	career_stats["best_wave"] = maxi(int(career_stats.get("best_wave", 0)), waves)
	career_stats["total_gold_earned"] = int(career_stats.get("total_gold_earned", 0)) + (100 if victory else 0)
	career_stats["total_fusions"] = int(career_stats.get("total_fusions", 0)) + fusions
	career_stats["total_units_summoned"] = int(career_stats.get("total_units_summoned", 0)) + summoned
	career_stats["total_cards_drawn"] = int(career_stats.get("total_cards_drawn", 0)) + drawn
	career_stats["total_cards_sold"] = int(career_stats.get("total_cards_sold", 0)) + sold
	if best_ht > int(career_stats.get("best_hand_type", -1)):
		career_stats["best_hand_type"] = best_ht
		career_stats["best_hand"] = best_h

	var career_hc: Dictionary = career_stats.get("hand_counts", {})
	var run_hc: Variant = stats.get("hand_counts", {})
	if run_hc is Dictionary:
		for k in (run_hc as Dictionary).keys():
			career_hc[str(k)] = int(career_hc.get(str(k), 0)) + int(run_hc[k])
	career_stats["hand_counts"] = career_hc

	var entry := {
		"victory": victory,
		"mode": mode_id,
		"difficulty": diff_id,
		"wave": waves,
		"score": score,
		"gold_peak": gold_peak,
		"fusions": fusions,
		"best_hand": best_h,
	}
	run_history.insert(0, entry)
	if run_history.size() > 12:
		run_history.resize(12)

	save_player_profile()
	profile_changed.emit()


func get_adventurer_rank_title() -> String:
	var wins := int(career_stats.get("victories", 0))
	var best_w := int(career_stats.get("best_wave", 0))
	if wins >= 5 or best_w >= 25:
		return "Grand Sovereign"
	if wins >= 2 or best_w >= 15:
		return "Royal Commander"
	if wins >= 1 or best_w >= 8:
		return "Iron Vanguard"
	if best_w >= 3:
		return "Tavern Tactician"
	return "Initiate Squire"


func get_profile_display_name() -> String:
	var clean := profile_name.strip_edges()
	return clean if clean != "" else DEFAULT_PROFILE_NAME


func get_profile_display_title() -> String:
	var clean := profile_title.strip_edges()
	return clean if clean != "" else get_adventurer_rank_title()


func get_profile_display_motto() -> String:
	var clean := profile_motto.strip_edges()
	return clean if clean != "" else DEFAULT_PROFILE_MOTTO


func get_profile_avatar_path(avatar_id: String = profile_avatar_id) -> String:
	for a in PROFILE_AVATARS:
		if str(a.get("id", "")) == avatar_id:
			return str(a.get("tex", ""))
	return str(PROFILE_AVATARS[0]["tex"])


func get_profile_avatar_texture(avatar_id: String = profile_avatar_id) -> Texture2D:
	var p := get_profile_avatar_path(avatar_id)
	return load(p) as Texture2D


func get_profile_banner_spec(banner_id: String = profile_banner_id) -> Dictionary:
	for b in PROFILE_BANNERS:
		if str(b.get("id", "")) == banner_id:
			return b
	return PROFILE_BANNERS[0]


func set_profile_customization(new_name: String, new_avatar_id: String, new_title: String, new_banner_id: String, new_motto: String) -> void:
	var clean_name := new_name.strip_edges().substr(0, 20)
	profile_name = clean_name if clean_name != "" else DEFAULT_PROFILE_NAME

	var valid_avatar := "adventurer"
	for a in PROFILE_AVATARS:
		if str(a.get("id", "")) == new_avatar_id:
			valid_avatar = new_avatar_id
			break
	profile_avatar_id = valid_avatar

	var clean_title := new_title.strip_edges().substr(0, 24)
	profile_title = clean_title if PROFILE_TITLES.has(clean_title) else ""

	var valid_banner := "royal_gold"
	for b in PROFILE_BANNERS:
		if str(b.get("id", "")) == new_banner_id:
			valid_banner = new_banner_id
			break
	profile_banner_id = valid_banner

	var clean_motto := new_motto.strip_edges().substr(0, 48)
	profile_motto = clean_motto if clean_motto != "" else DEFAULT_PROFILE_MOTTO

	save_player_profile()
	profile_changed.emit()


static func get_enemy_key(enemy_type: int) -> String:
	return str(ENEMY_KEYS.get(enemy_type, ""))


func record_enemy_encountered(enemy_type: int) -> void:
	var key := get_enemy_key(enemy_type)
	if key == "":
		return
	var entry: Dictionary = discovered_enemies.get(key, {})
	if not bool(entry.get("seen", false)):
		discovered_enemies[key] = {
			"seen": true,
			"kills": int(entry.get("kills", 0)),
		}
		save_player_profile()
		discovery_changed.emit()


func record_enemy_killed(enemy_type: int) -> void:
	var key := get_enemy_key(enemy_type)
	if key == "":
		return
	var entry: Dictionary = discovered_enemies.get(key, {})
	var was_seen := bool(entry.get("seen", false))
	var kills := int(entry.get("kills", 0)) + 1
	discovered_enemies[key] = {
		"seen": true,
		"kills": kills,
	}
	if not was_seen or enemy_type >= 3:
		save_player_profile()
		if not was_seen:
			discovery_changed.emit()


func is_enemy_discovered(enemy_type: int) -> bool:
	var key := get_enemy_key(enemy_type)
	if key == "":
		return false
	var entry: Variant = discovered_enemies.get(key, {})
	return entry is Dictionary and bool((entry as Dictionary).get("seen", false))


func get_enemy_kill_count(enemy_type: int) -> int:
	var key := get_enemy_key(enemy_type)
	if key == "":
		return 0
	var entry: Variant = discovered_enemies.get(key, {})
	if entry is Dictionary:
		return maxi(0, int((entry as Dictionary).get("kills", 0)))
	return 0


func get_discovered_enemy_count() -> int:
	var cnt := 0
	for k in ENEMY_KEYS.values():
		var entry: Variant = discovered_enemies.get(str(k), {})
		if entry is Dictionary and bool((entry as Dictionary).get("seen", false)):
			cnt += 1
	return cnt


func apply_pending_local_grant() -> bool:
	if not FileAccess.file_exists(LOCAL_GRANT_PATH):
		return false
	var gcfg := ConfigFile.new()
	if gcfg.load(LOCAL_GRANT_PATH) != OK:
		return false
	var applied := false
	if gcfg.has_section_key("grant", "treasury_gold"):
		treasury_gold = maxi(0, int(gcfg.get_value("grant", "treasury_gold", treasury_gold)))
		applied = true
	if gcfg.has_section_key("grant", "forge_embers"):
		forge_embers = maxi(0, int(gcfg.get_value("grant", "forge_embers", forge_embers)))
		applied = true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LOCAL_GRANT_PATH))
	if applied:
		save_player_profile()
		profile_changed.emit()
	return applied


func load_player_profile() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PROFILE_SAVE_PATH) != OK:
		apply_pending_local_grant()
		return
	treasury_gold = maxi(0, int(cfg.get_value("resources", "treasury_gold", 120)))
	forge_embers = maxi(0, int(cfg.get_value("resources", "forge_embers", 3)))
	var upg: Variant = cfg.get_value("forge", "card_upgrades", {})
	if upg is Dictionary:
		card_upgrades = (upg as Dictionary).duplicate(true)
	var rel: Variant = cfg.get_value("relics", "discovered_counts", {})
	if rel is Dictionary:
		discovered_relic_counts = (rel as Dictionary).duplicate(true)
	vault_relics.clear()
	var raw_vault: Variant = cfg.get_value("relics", "vault_relics", [])
	if raw_vault is Array:
		for raw_id in raw_vault:
			var rid := str(raw_id)
			if RelicCatalog.is_valid_vault_relic(rid) and not vault_relics.has(rid):
				vault_relics.append(rid)
	prepared_relics.clear()
	var used_prep_slots: Array[int] = []
	var raw_prep: Variant = cfg.get_value("relics", "prepared_relics", [])
	if raw_prep is Array:
		for raw_id in raw_prep:
			var rid := str(raw_id)
			if RelicCatalog.is_valid_vault_relic(rid) and not prepared_relics.has(rid) and not vault_relics.has(rid):
				var pslot := RelicCatalog.get_loadout_slot_index(rid)
				if prepared_relics.size() < MAX_ACTIVE_RELICS_PER_RUN and pslot >= 0 and not used_prep_slots.has(pslot):
					prepared_relics.append(rid)
					used_prep_slots.append(pslot)
				elif not vault_relics.has(rid):
					vault_relics.append(rid)
	var cstats: Variant = cfg.get_value("career", "stats", {})
	if cstats is Dictionary:
		for k in (cstats as Dictionary).keys():
			career_stats[k] = cstats[k]
	var hist: Variant = cfg.get_value("career", "run_history", [])
	run_history.clear()
	if hist is Array:
		for item in hist:
			if item is Dictionary:
				run_history.append((item as Dictionary).duplicate(true))
	arena_tutorial_done = bool(cfg.get_value("tutorial", "arena_tutorial_done", false))
	mails.clear()
	var raw_mails: Variant = cfg.get_value("mail", "items", [])
	if raw_mails is Array:
		for item in raw_mails:
			if item is Dictionary:
				mails.append((item as Dictionary).duplicate(true))
	deleted_mail_ids.clear()
	var raw_del: Variant = cfg.get_value("mail", "deleted_ids", [])
	if raw_del is Array:
		for raw_did in raw_del:
			var did := str(raw_did)
			if did != "" and not deleted_mail_ids.has(did):
				deleted_mail_ids.append(did)
	profile_name = str(cfg.get_value("profile", "name", DEFAULT_PROFILE_NAME)).strip_edges().substr(0, 20)
	if profile_name == "":
		profile_name = DEFAULT_PROFILE_NAME
	profile_avatar_id = str(cfg.get_value("profile", "avatar_id", "adventurer"))
	if get_profile_avatar_path(profile_avatar_id) == "":
		profile_avatar_id = "adventurer"
	profile_title = str(cfg.get_value("profile", "title", "")).strip_edges().substr(0, 24)
	if not PROFILE_TITLES.has(profile_title):
		profile_title = ""
	profile_banner_id = str(cfg.get_value("profile", "banner_id", "royal_gold"))
	profile_motto = str(cfg.get_value("profile", "motto", DEFAULT_PROFILE_MOTTO)).strip_edges().substr(0, 48)
	if profile_motto == "":
		profile_motto = DEFAULT_PROFILE_MOTTO
	discovered_enemies.clear()
	var raw_en: Variant = cfg.get_value("bestiary", "discovered_enemies", {})
	if raw_en is Dictionary:
		discovered_enemies = (raw_en as Dictionary).duplicate(true)
	deposited_run_gold = clampi(int(cfg.get_value("emporium", "deposited_run_gold", 0)), 0, MAX_DEPOSITED_RUN_GOLD)
	owned_merged_cards.clear()
	var raw_mc: Variant = cfg.get_value("emporium", "owned_merged_cards", [])
	if raw_mc is Array:
		for item in raw_mc:
			if item is Dictionary:
				owned_merged_cards.append((item as Dictionary).duplicate(true))
	prepared_merged_card.clear()
	var raw_pmc: Variant = cfg.get_value("emporium", "prepared_merged_card", {})
	if raw_pmc is Dictionary:
		prepared_merged_card = (raw_pmc as Dictionary).duplicate(true)
	apply_pending_local_grant()


func save_player_profile() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("resources", "treasury_gold", treasury_gold)
	cfg.set_value("resources", "forge_embers", forge_embers)
	cfg.set_value("forge", "card_upgrades", card_upgrades)
	cfg.set_value("relics", "discovered_counts", discovered_relic_counts)
	cfg.set_value("relics", "vault_relics", vault_relics)
	cfg.set_value("relics", "prepared_relics", prepared_relics)
	cfg.set_value("career", "stats", career_stats)
	cfg.set_value("career", "run_history", run_history)
	cfg.set_value("tutorial", "arena_tutorial_done", arena_tutorial_done)
	cfg.set_value("mail", "items", mails)
	cfg.set_value("mail", "deleted_ids", deleted_mail_ids)
	cfg.set_value("profile", "name", profile_name)
	cfg.set_value("profile", "avatar_id", profile_avatar_id)
	cfg.set_value("profile", "title", profile_title)
	cfg.set_value("profile", "banner_id", profile_banner_id)
	cfg.set_value("profile", "motto", profile_motto)
	cfg.set_value("bestiary", "discovered_enemies", discovered_enemies)
	cfg.set_value("emporium", "deposited_run_gold", deposited_run_gold)
	cfg.set_value("emporium", "owned_merged_cards", owned_merged_cards)
	cfg.set_value("emporium", "prepared_merged_card", prepared_merged_card)
	cfg.save(PROFILE_SAVE_PATH)


func _has_mail_id(mail_id: String) -> bool:
	for m in mails:
		if str(m.get("id", "")) == mail_id:
			return true
	return false


func _ensure_default_mails() -> void:
	var welcome_id := "royal_welcome_v1"
	if not _has_mail_id(welcome_id) and not deleted_mail_ids.has(welcome_id):
		mails.insert(0, {
			"id": welcome_id,
			"title": "Royal Guild Dispatch",
			"sender": "Royal Courier Guild",
			"body": "Hail, Commander!\n\nWelcome to the Royal Squad Tavern. Prepare your 54-card deck at the War Table, temper champions at the Blacksmith Forge, and inspect Relic Vault treasures in the Arcane Emporium.\n\nOur medieval courier has delivered a sealed Royal Supply Box to aid your first campaign. Open it below!",
			"date": "Royal Decree",
			"read": false,
			"has_box": true,
			"box_claimed": false,
			"reward_gold": 50,
			"reward_embers": 2,
			"reward_label": "50 Treasury Gold & 2 Forge Shards",
		})
		save_player_profile()
		mail_changed.emit()


func get_mails() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in mails:
		out.append(m.duplicate(true))
	return out


func get_mail(mail_id: String) -> Dictionary:
	for m in mails:
		if str(m.get("id", "")) == mail_id:
			return m.duplicate(true)
	return {}


func is_mail_pending(m: Dictionary) -> bool:
	if not bool(m.get("read", false)):
		return true
	if bool(m.get("has_box", false)) and not bool(m.get("box_claimed", false)):
		return true
	return false


func get_unread_mail_count() -> int:
	var cnt := 0
	for m in mails:
		if is_mail_pending(m):
			cnt += 1
	return cnt


func has_pending_mailman_delivery() -> bool:
	return get_unread_mail_count() > 0


func get_next_pending_mail() -> Dictionary:
	for m in mails:
		if is_mail_pending(m):
			return m.duplicate(true)
	return {}


func add_mail(mail: Dictionary) -> bool:
	var mid := str(mail.get("id", ""))
	if mid == "":
		mid = "mail_%d_%d" % [Time.get_unix_time_from_system(), mails.size()]
	if _has_mail_id(mid) or deleted_mail_ids.has(mid):
		return false
	var entry := mail.duplicate(true)
	entry["id"] = mid
	if not entry.has("read"):
		entry["read"] = false
	if not entry.has("has_box"):
		entry["has_box"] = false
	if not entry.has("box_claimed"):
		entry["box_claimed"] = false
	mails.insert(0, entry)
	save_player_profile()
	mail_changed.emit()
	return true


func mark_mail_read(mail_id: String) -> void:
	for i in range(mails.size()):
		if str(mails[i].get("id", "")) == mail_id:
			if not bool(mails[i].get("read", false)):
				mails[i]["read"] = true
				save_player_profile()
				mail_changed.emit()
			return


func claim_mail_box(mail_id: String) -> Dictionary:
	for i in range(mails.size()):
		if str(mails[i].get("id", "")) == mail_id:
			var m: Dictionary = mails[i]
			if not bool(m.get("has_box", false)) or bool(m.get("box_claimed", false)):
				return {"ok": false, "reason": "already_claimed"}
			var g := maxi(0, int(m.get("reward_gold", 0)))
			var e := maxi(0, int(m.get("reward_embers", 0)))
			treasury_gold += g
			forge_embers += e
			m["box_claimed"] = true
			m["read"] = true
			mails[i] = m
			save_player_profile()
			profile_changed.emit()
			mail_changed.emit()
			return {"ok": true, "gold": g, "embers": e}
	return {"ok": false, "reason": "not_found"}


func delete_mail(mail_id: String) -> void:
	for i in range(mails.size()):
		if str(mails[i].get("id", "")) == mail_id:
			mails.remove_at(i)
			if mail_id != "" and not deleted_mail_ids.has(mail_id):
				deleted_mail_ids.append(mail_id)
			save_player_profile()
			mail_changed.emit()
			return


func delete_read_mails() -> int:
	var kept: Array[Dictionary] = []
	var removed := 0
	for m in mails:
		if not is_mail_pending(m):
			var mid := str(m.get("id", ""))
			if mid != "" and not deleted_mail_ids.has(mid):
				deleted_mail_ids.append(mid)
			removed += 1
		else:
			kept.append(m)
	if removed > 0:
		mails = kept
		save_player_profile()
		mail_changed.emit()
	return removed


static func get_card_discovery_id(card: CardData) -> String:
	if card == null:
		return ""
	if card.ascended_form != CardData.AscendedForm.NONE:
		if card.is_joker:
			return "evo_%s_%d" % ["moon" if card.is_moon_joker() else "sun", int(card.ascended_form)]
		return "evo_s%d_%d" % [int(card.suit), int(card.ascended_form)]
	if card.is_joker:
		return "joker_" + ("moon" if card.is_moon_joker() else "sun")
	return "s%d_r%d" % [int(card.suit), int(card.rank)]


func load_discovered_cards() -> void:
	discovered_card_ids.clear()
	seen_evolution_showcases.clear()
	var cfg := ConfigFile.new()
	if cfg.load(DISCOVERY_SAVE_PATH) == OK:
		var saved: Variant = cfg.get_value("cards", "discovered_ids", [])
		if saved is Array:
			for cid in saved:
				var key := str(cid)
				if key != "":
					discovered_card_ids[key] = true
		var seen: Variant = cfg.get_value("cards", "showcase_seen_ids", [])
		if seen is Array:
			for sid in seen:
				var skey := str(sid)
				if skey != "":
					seen_evolution_showcases[skey] = true


func save_discovered_cards() -> void:
	var cfg := ConfigFile.new()
	var list: Array[String] = []
	for k in discovered_card_ids.keys():
		list.append(str(k))
	list.sort()
	cfg.set_value("cards", "discovered_ids", list)
	var seen_list: Array[String] = []
	for k in seen_evolution_showcases.keys():
		seen_list.append(str(k))
	seen_list.sort()
	cfg.set_value("cards", "showcase_seen_ids", seen_list)
	cfg.save(DISCOVERY_SAVE_PATH)


func mark_evolution_showcase_seen(card: CardData) -> bool:
	if card == null or card.ascended_form == CardData.AscendedForm.NONE:
		return false
	var cid := get_card_discovery_id(card)
	if cid == "" or seen_evolution_showcases.has(cid):
		return false
	seen_evolution_showcases[cid] = true
	save_discovered_cards()
	return true


func discover_card(card: CardData) -> void:
	var cid := get_card_discovery_id(card)
	if cid == "":
		return
	var changed := false
	if not discovered_card_ids.has(cid):
		discovered_card_ids[cid] = true
		changed = true
	if card.ascended_form != CardData.AscendedForm.NONE:
		var base_cid := "joker_" + ("moon" if card.is_moon_joker() else "sun") if card.is_joker else "s%d_r%d" % [int(card.suit), int(card.rank)]
		if not discovered_card_ids.has(base_cid):
			discovered_card_ids[base_cid] = true
			changed = true
	if changed:
		save_discovered_cards()
		discovery_changed.emit()


func is_card_discovered(card: CardData) -> bool:
	var cid := get_card_discovery_id(card)
	return cid != "" and discovered_card_ids.has(cid)


func is_merged_form_unlocked(suit: int, ascended_form: int, is_joker: bool = false, is_moon: bool = false) -> bool:
	if ascended_form == CardData.AscendedForm.NONE:
		return false
	var cid := ""
	if is_joker:
		cid = "evo_%s_%d" % ["moon" if is_moon else "sun", ascended_form]
	else:
		cid = "evo_s%d_%d" % [suit, ascended_form]
	return discovered_card_ids.has(cid)


var _tooltip_theme_mob: Theme = null

func get_tooltip_theme() -> Theme:
	var is_mob := is_mobile_layout()
	if is_mob and _tooltip_theme_mob != null:
		return _tooltip_theme_mob
	if not is_mob and _tooltip_theme != null:
		return _tooltip_theme
	var tt := Theme.new()
	tt.set_font("font", "TooltipLabel", TOOLTIP_FONT)
	tt.set_font_size("font_size", "TooltipLabel", 9 if is_mob else 7)
	tt.set_color("font_color", "TooltipLabel", Color(0.97, 0.91, 0.75))
	tt.set_color("font_shadow_color", "TooltipLabel", Color(0.04, 0.02, 0.02, 0.9))
	tt.set_constant("shadow_offset_x", "TooltipLabel", 1)
	tt.set_constant("shadow_offset_y", "TooltipLabel", 1)
	var tt_sb := StyleBoxFlat.new()
	tt_sb.bg_color = Color(0.09, 0.06, 0.05, 0.96)
	tt_sb.border_color = Color(0.76, 0.58, 0.24, 0.96)
	tt_sb.set_border_width_all(1)
	tt_sb.set_corner_radius_all(3)
	tt_sb.set_content_margin_all(3 if is_mob else 2)
	tt.set_stylebox("panel", "TooltipPanel", tt_sb)
	if is_mob:
		_tooltip_theme_mob = tt
	else:
		_tooltip_theme = tt
	return tt


var _tooltip_hooked: bool = false

func _apply_tooltip_theme_to_control(node: Node) -> void:
	if node is Control:
		var ctrl := node as Control
		var parent := ctrl.get_parent()
		if ctrl.theme == null and (parent == null or parent is Window or parent is CanvasLayer or parent is SubViewport):
			ctrl.theme = get_tooltip_theme()
	elif node is CanvasLayer or node is SubViewport:
		for ch in node.get_children():
			_apply_tooltip_theme_to_control(ch)


func ensure_tooltip_theme() -> void:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	var tt := get_tooltip_theme()
	tree.root.theme = tt
	if not _tooltip_hooked:
		_tooltip_hooked = true
		tree.node_added.connect(_apply_tooltip_theme_to_control)
	for ch in tree.root.get_children():
		_apply_tooltip_theme_to_control(ch)

func enemy_scale() -> float:
	match difficulty:
		DIFF_EASY:
			return 0.8
		DIFF_HARD:
			return 1.35
	return 1.0

func difficulty_label() -> String:
	match difficulty:
		DIFF_EASY:
			return "EASY"
		DIFF_HARD:
			return "HARD"
	return "NORMAL"

func mode_label() -> String:
	match mode:
		MODE_INFINITY:
			return "INFINITY"
		MODE_TOWER:
			return "PROTECT THE TOWER"
	return "NORMAL"

var _transition_layer: CanvasLayer = null
var _transition_veil: ColorRect = null
var _transition_running: bool = false

func _ensure_transition_veil() -> void:
	if _transition_layer != null and is_instance_valid(_transition_layer) and _transition_veil != null and is_instance_valid(_transition_veil):
		return
	_transition_layer = CanvasLayer.new()
	_transition_layer.name = "SceneTransitionLayer"
	_transition_layer.layer = 128
	add_child(_transition_layer)

	_transition_veil = ColorRect.new()
	_transition_veil.name = "TransitionVeil"
	_transition_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transition_veil.color = Color(0.024, 0.016, 0.032, 0.0)
	_transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_veil.visible = false
	_transition_layer.add_child(_transition_veil)

func transition_to_scene(target: Variant, fade_out_s: float = 0.34, fade_in_s: float = 0.52) -> void:
	var tree := get_tree()
	if tree == null or _transition_running:
		return
	_transition_running = true
	_ensure_transition_veil()
	_transition_veil.visible = true
	_transition_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_transition_veil.color.a = 0.0

	if fade_out_s > 0.0:
		var out_tw := create_tween()
		out_tw.tween_property(_transition_veil, "color:a", 1.0, fade_out_s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await out_tw.finished
	else:
		_transition_veil.color.a = 1.0

	tree = get_tree()
	if tree == null or not is_instance_valid(self):
		return
	if target is PackedScene:
		tree.change_scene_to_packed(target as PackedScene)
	else:
		tree.change_scene_to_file(str(target))

	# Wait for the new scene's _ready() and deferred setup to complete behind the veil.
	for _i in range(2):
		tree = get_tree()
		if tree == null or not is_instance_valid(self):
			return
		await tree.process_frame

	if is_instance_valid(_transition_veil):
		_transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if fade_in_s > 0.0 and is_instance_valid(_transition_veil):
		var in_tw := create_tween()
		in_tw.tween_property(_transition_veil, "color:a", 0.0, fade_in_s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await in_tw.finished

	if is_instance_valid(_transition_veil):
		_transition_veil.color.a = 0.0
		_transition_veil.visible = false
		_transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_running = false

var mobile_layout_override: int = -1 # -1 = auto-detect mobile OS, 0 = force PC, 1 = force mobile

func is_mobile_layout() -> bool:
	if mobile_layout_override == 0:
		return false
	if mobile_layout_override == 1:
		return true
	return OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
