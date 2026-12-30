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

const TOOLTIP_FONT := preload("res://assets/fonts/LinLibertine_RB_G.ttf")
const DISCOVERY_SAVE_PATH := "user://discovered_cards.cfg"
const PROFILE_SAVE_PATH := "user://player_profile.cfg"
const RUN_SAVE_FMT := "user://save_run_%s.cfg"
const MAX_CARD_UPGRADE_LEVEL := 5
const MAX_ACTIVE_RELICS_PER_RUN := 6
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
	for raw_id in relic_ids:
		var rid := str(raw_id)
		if rid == "" or not RelicCatalog.is_valid_vault_relic(rid):
			return false
		if unique_batch.has(rid) or prepared_relics.has(rid):
			return false
		if not vault_relics.has(rid):
			return false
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
	for rid in prepared_relics:
		if RelicCatalog.is_valid_vault_relic(rid) and not out.has(rid):
			out.append(rid)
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


func load_player_profile() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PROFILE_SAVE_PATH) != OK:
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
	var raw_prep: Variant = cfg.get_value("relics", "prepared_relics", [])
	if raw_prep is Array:
		for raw_id in raw_prep:
			var rid := str(raw_id)
			if RelicCatalog.is_valid_vault_relic(rid) and not prepared_relics.has(rid) and not vault_relics.has(rid):
				if prepared_relics.size() < MAX_ACTIVE_RELICS_PER_RUN:
					prepared_relics.append(rid)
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
	cfg.save(PROFILE_SAVE_PATH)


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
	tt.set_font_size("font_size", "TooltipLabel", 14 if is_mob else 11)
	tt.set_color("font_color", "TooltipLabel", Color(0.97, 0.91, 0.75))
	tt.set_color("font_shadow_color", "TooltipLabel", Color(0.04, 0.02, 0.02, 0.9))
	tt.set_constant("shadow_offset_x", "TooltipLabel", 1)
	tt.set_constant("shadow_offset_y", "TooltipLabel", 1)
	var tt_sb := StyleBoxFlat.new()
	tt_sb.bg_color = Color(0.09, 0.06, 0.05, 0.96)
	tt_sb.border_color = Color(0.76, 0.58, 0.24, 0.96)
	tt_sb.set_border_width_all(1)
	tt_sb.set_corner_radius_all(6 if is_mob else 4)
	tt_sb.set_content_margin_all(8 if is_mob else 5)
	tt.set_stylebox("panel", "TooltipPanel", tt_sb)
	if is_mob:
		_tooltip_theme_mob = tt
	else:
		_tooltip_theme = tt
	return tt


func ensure_tooltip_theme() -> void:
	if get_tree() == null or get_tree().root == null:
		return
	get_tree().root.theme = get_tooltip_theme()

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
