# res://scripts/data/RelicCatalog.gd
# Single source of truth for the 15 RoyalSquad relics, rarities,
# factions, and enemy/boss drop associations.
class_name RelicCatalog
extends RefCounted

const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"

const ACTIVE_USE_RELIC_IDS: Array[String] = [
	"twinsoul_mirror_prism",
	"sacred_bastion_chalice",
	"judgement_cataclysm_seal",
	"bastion_lion_aegis",
	"chronos_sandglass",
	"seers_tactical_spyglass",
	"sun_joker_relic",
]

const LOADOUT_SLOT_LABELS := [
	"COMMON / UNCOMMON",
	"RARE / EPIC",
	"LEGENDARY",
]

const LOADOUT_SLOT_SHORT_LABELS := [
	"COM/UNC",
	"RARE/EPIC",
	"LEGEND",
]

const RARITY_STYLES := {
	"COMMON": {"color": Color(0.62, 0.66, 0.74), "rank": 0, "treasury_price": 60, "shard_price": 1},
	"UNCOMMON": {"color": Color(0.32, 0.85, 0.50), "rank": 1, "treasury_price": 80, "shard_price": 2},
	"RARE": {"color": Color(0.30, 0.68, 1.0), "rank": 2, "treasury_price": 110, "shard_price": 3},
	"EPIC": {"color": Color(0.76, 0.42, 1.0), "rank": 3, "treasury_price": 150, "shard_price": 4},
	"LEGENDARY": {"color": Color(1.0, 0.82, 0.24), "rank": 4, "treasury_price": 200, "shard_price": 6},
}

const RELICS: Array[Dictionary] = [
	{
		"id": "silverwing_legion_whistle",
		"name": "Silverwing Legion Whistle",
		"file": "silverwing_summon_whistle.png",
		"faction": "Squad / Deployment",
		"rarity": "EPIC",
		"category": "Deployment Cap",
		"desc": "Adds +3 extra card slots into battle (increases maximum deployed squad size by +3).",
	},
	{
		"id": "arcane_deck_satchel",
		"name": "Arcane Deck Satchel",
		"file": "arcane_deck_satchel.png",
		"faction": "Neutral",
		"rarity": "EPIC",
		"category": "Hand Expansion",
		"desc": "Increases maximum hand size by +3 cards (from 5 up to 8).",
	},
	{
		"id": "sovereigns_courier_scroll",
		"name": "Sovereign's Courier Scroll",
		"file": "sovereigns_courier_scroll.png",
		"faction": "Deck Supply",
		"rarity": "RARE",
		"category": "Free Card Draw",
		"desc": "Receive 1 card from your deck for free (0 Gold) at the start of every round.",
	},
	{
		"id": "twinsoul_mirror_prism",
		"name": "Twinsoul Mirror Prism",
		"file": "twinsoul_mirror_prism.png",
		"faction": "Arcane / Prep",
		"rarity": "EPIC",
		"category": "Card Copy",
		"desc": "Active (USE in Prep, 1x/run): Pick any normal card in your hand to create an exact copy in your hand.",
	},
	{
		"id": "phoenix_ash_urn",
		"name": "Phoenix Ash Urn",
		"file": "phoenix_ash_urn.png",
		"faction": "Resurrection",
		"rarity": "RARE",
		"category": "Unit Revive",
		"desc": "Once per wave, the first allied unit slain revives back onto the battlefield at 100% HP with flame armor.",
	},
	{
		"id": "sacred_bastion_chalice",
		"name": "Sacred Bastion Chalice",
		"file": "royal_fusion_chalice.png",
		"faction": "Fortress / Heal",
		"rarity": "RARE",
		"category": "Tower & Castle Mend",
		"desc": "Active (USE anytime, 2 charges/run): Restores 35% Max HP to your Royal Castle, Tower, or Heart Fountain.",
	},
	{
		"id": "runic_aspect_tablet",
		"name": "Runic Aspect Tablet",
		"file": "stone_oath_tablet.png",
		"faction": "All Classes",
		"rarity": "EPIC",
		"category": "Attribute Mastery",
		"desc": "Empowers each card's class role: Hearts +35% Heal, Spades +25% ASPD & Pierce, Clubs +30% HP & +15% DR, Diamonds +25% Range & ATK, Jokers +25% Skill DMG & -20% Stamina.",
	},
	{
		"id": "judgement_cataclysm_seal",
		"name": "Judgement Cataclysm Seal",
		"file": "judgement_cataclysm_seal.png",
		"faction": "Cataclysm",
		"rarity": "LEGENDARY",
		"category": "Wave Purge",
		"desc": "Active (USE in Combat, 1x/run): Instantly clears the entire wave, obliterating all enemies except Bosses.",
	},
	{
		"id": "warhorn_of_fury",
		"name": "Warhorn of Fury",
		"file": "crimson_warhorn.png",
		"faction": "Neutral",
		"rarity": "COMMON",
		"category": "Battle Momentum",
		"desc": "Whenever an enemy is slain or a Royal Fusion completes, all allies gain +12% Attack Speed and Move Speed for 5s.",
	},
	{
		"id": "bastion_lion_aegis",
		"name": "Bastion Lion Aegis",
		"file": "lionheart_aegis.png",
		"faction": "Neutral",
		"rarity": "COMMON",
		"category": "Squad Shield",
		"desc": "Active (USE in Combat, 1x — consumed on use): Grants all living allies a 25% Max HP Shield and 40% Damage Reduction for 5s.",
	},
	{
		"id": "chronos_sandglass",
		"name": "Chronos Sandglass",
		"file": "hourglass_of_tides.png",
		"faction": "Arcane / Time",
		"rarity": "RARE",
		"category": "Time Control",
		"desc": "Active (USE in Combat, 1x/wave): Freezes all enemies for 2.5s, resets ally skill cooldowns, and refills 100% Stamina.",
	},
	{
		"id": "sovereigns_gold_pouch",
		"name": "Sovereign's Gold Pouch",
		"file": "sovereigns_gold_pouch.png",
		"faction": "Economy",
		"rarity": "COMMON",
		"category": "Economy",
		"desc": "Earn +35% bonus Battle Gold from wave clears & enemy kills, plus +30 Treasury Gold each cleared wave.",
	},
	{
		"id": "seers_tactical_spyglass",
		"name": "Seer's Tactical Spyglass",
		"file": "eagle_eye_spyglass.png",
		"faction": "Foresight",
		"rarity": "RARE",
		"category": "Deck Sight",
		"desc": "Reduces card Draw cost by 25%. Active (USE in Prep, 1x/wave): Peek at the top 3 deck cards and pick 1 to draw free.",
	},
	{
		"id": "jesters_miracle_bell",
		"name": "Jester's Miracle Bell",
		"file": "jesters_chaos_bell.png",
		"faction": "Joker (Wildcard)",
		"rarity": "LEGENDARY",
		"category": "Wildcard / Fusion",
		"desc": "Jokers gain all 4 class buffs from Runic Aspect Tablet when deployed, and every Royal Fusion refunds +30 Battle Gold.",
	},
	{
		"id": "grand_reliquary_belt",
		"name": "Grand Reliquary Belt",
		"file": "grand_reliquary_belt.png",
		"faction": "Vault / Capacity",
		"rarity": "LEGENDARY",
		"category": "Relic Capacity",
		"desc": "Increases maximum held relics in a run by +2 (up to 7) and adds +1 active Passive slot (up to 3). Must stay active while holding 6-7 relics.",
	},
]

# Drop pools mapped strictly to existing BaseEnemy.EnemyType entities.
const ENEMY_DROP_TABLES := {
	BaseEnemy.EnemyType.BOSS_OVERLORD: {
		"chance": 1.0,
		"label": "Abyssal Overlord",
		"pool": ["judgement_cataclysm_seal", "jesters_miracle_bell", "silverwing_legion_whistle", "twinsoul_mirror_prism", "phoenix_ash_urn", "chronos_sandglass", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT: {
		"chance": 0.38,
		"label": "Dread Knight",
		"pool": ["runic_aspect_tablet", "bastion_lion_aegis", "warhorn_of_fury"],
	},
	BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS: {
		"chance": 0.38,
		"label": "Goblin Warboss",
		"pool": ["sovereigns_courier_scroll", "silverwing_legion_whistle", "sovereigns_gold_pouch", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.ELITE_SIEGE_OGRE: {
		"chance": 0.38,
		"label": "Siege Ogre",
		"pool": ["sacred_bastion_chalice", "phoenix_ash_urn", "chronos_sandglass", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.GOBLIN_GOLEM: {
		"chance": 0.035,
		"label": "Goblin Golem",
		"pool": ["sacred_bastion_chalice", "bastion_lion_aegis", "warhorn_of_fury"],
	},
	BaseEnemy.EnemyType.SKELETON_KNIGHT: {
		"chance": 0.025,
		"label": "Skeleton Knight",
		"pool": ["seers_tactical_spyglass", "arcane_deck_satchel", "phoenix_ash_urn", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.SKELETON_CROSSBOW: {
		"chance": 0.03,
		"label": "Skeleton Crossbowman",
		"pool": ["seers_tactical_spyglass", "jesters_miracle_bell", "runic_aspect_tablet"],
	},
	BaseEnemy.EnemyType.BOSS_VOID_ARBALEST: {
		"chance": 1.0,
		"label": "Void Arbalest",
		"pool": ["judgement_cataclysm_seal", "jesters_miracle_bell", "chronos_sandglass", "runic_aspect_tablet"],
	},
	BaseEnemy.EnemyType.BOSS_NECROMANCER: {
		"chance": 1.0,
		"label": "Malakor, Bone Summoner",
		"pool": ["phoenix_ash_urn", "arcane_deck_satchel", "twinsoul_mirror_prism", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.BOSS_ARCHMAGE: {
		"chance": 1.0,
		"label": "Vaelen, Crimson Archmage",
		"pool": ["runic_aspect_tablet", "seers_tactical_spyglass", "chronos_sandglass", "judgement_cataclysm_seal"],
	},
	BaseEnemy.EnemyType.BOSS_BLOOD_LORD: {
		"chance": 1.0,
		"label": "Vexor, Blood Sovereign",
		"pool": ["sacred_bastion_chalice", "warhorn_of_fury", "phoenix_ash_urn", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.BOSS_FROST_COLOSSUS: {
		"chance": 1.0,
		"label": "Kraeg, Frost Colossus",
		"pool": ["bastion_lion_aegis", "silverwing_legion_whistle", "sacred_bastion_chalice", "grand_reliquary_belt"],
	},
	BaseEnemy.EnemyType.GOBLIN: {
		"chance": 0.015,
		"label": "Goblin Raider",
		"pool": ["sovereigns_gold_pouch", "sovereigns_courier_scroll", "arcane_deck_satchel"],
	},
}


static func get_all_relics() -> Array[Dictionary]:
	return RELICS


static func get_relic(relic_id: String) -> Dictionary:
	for r in RELICS:
		if str(r.get("id", "")) == relic_id:
			return r
	return {}


static func is_valid_vault_relic(relic_id: String) -> bool:
	return not get_relic(relic_id).is_empty()


static func is_passive_relic(relic_id: String) -> bool:
	if relic_id == "":
		return false
	return not ACTIVE_USE_RELIC_IDS.has(relic_id)


static func get_loadout_slot_index_for_rarity(rarity: String) -> int:
	match rarity.to_upper():
		"COMMON", "UNCOMMON":
			return 0
		"RARE", "EPIC":
			return 1
		"LEGENDARY":
			return 2
	return 1


static func get_loadout_slot_index(relic_id: String) -> int:
	var r := get_relic(relic_id)
	if r.is_empty():
		return -1
	return get_loadout_slot_index_for_rarity(str(r.get("rarity", "RARE")))


static func get_loadout_slot_label(slot_idx: int) -> String:
	if slot_idx >= 0 and slot_idx < LOADOUT_SLOT_LABELS.size():
		return LOADOUT_SLOT_LABELS[slot_idx]
	return ""


static func get_loadout_slot_short_label(slot_idx: int) -> String:
	if slot_idx >= 0 and slot_idx < LOADOUT_SLOT_SHORT_LABELS.size():
		return LOADOUT_SLOT_SHORT_LABELS[slot_idx]
	return ""


static func get_loadout_slot_color(slot_idx: int) -> Color:
	match slot_idx:
		0:
			return RARITY_STYLES["UNCOMMON"]["color"] as Color
		1:
			return RARITY_STYLES["EPIC"]["color"] as Color
		2:
			return RARITY_STYLES["LEGENDARY"]["color"] as Color
	return RARITY_STYLES["RARE"]["color"] as Color


static func get_rarity_color(rarity: String) -> Color:
	var entry: Dictionary = RARITY_STYLES.get(rarity.to_upper(), RARITY_STYLES["RARE"])
	return entry["color"] as Color


static func get_treasury_price(relic_id: String) -> int:
	var r := get_relic(relic_id)
	if r.is_empty():
		return 0
	var rarity := str(r.get("rarity", "RARE")).to_upper()
	var entry: Dictionary = RARITY_STYLES.get(rarity, RARITY_STYLES["RARE"])
	return int(entry.get("treasury_price", 110))


static func get_shard_price(relic_id: String) -> int:
	var r := get_relic(relic_id)
	if r.is_empty():
		return 0
	var rarity := str(r.get("rarity", "RARE")).to_upper()
	var entry: Dictionary = RARITY_STYLES.get(rarity, RARITY_STYLES["RARE"])
	return int(entry.get("shard_price", 3))


static func get_icon_path(relic_id: String) -> String:
	var r := get_relic(relic_id)
	if r.is_empty():
		return ""
	return RELIC_DIR + str(r.get("file", ""))


static func load_icon(relic_id: String) -> Texture2D:
	var p := get_icon_path(relic_id)
	if p != "" and ResourceLoader.exists(p):
		return load(p) as Texture2D
	return null


static func get_enemy_drop_config(enemy_type: int) -> Dictionary:
	return ENEMY_DROP_TABLES.get(enemy_type, {}) as Dictionary


static func roll_drop_for_enemy(enemy_type: int, exclude_ids: Array[String]) -> Dictionary:
	var cfg: Dictionary = get_enemy_drop_config(enemy_type)
	if cfg.is_empty():
		return {}
	var chance := float(cfg.get("chance", 0.0))
	if randf() > chance:
		return {}
	var pool: Array = cfg.get("pool", [])
	var candidates: Array[String] = []
	for raw_id in pool:
		var rid := str(raw_id)
		if not exclude_ids.has(rid) and is_valid_vault_relic(rid):
			candidates.append(rid)
	# If the enemy's signature pool is already collected, fall back to any unowned GDD relic on bosses/elites
	var is_boss := enemy_type in [
		BaseEnemy.EnemyType.BOSS_OVERLORD,
		BaseEnemy.EnemyType.BOSS_NECROMANCER,
		BaseEnemy.EnemyType.BOSS_ARCHMAGE,
		BaseEnemy.EnemyType.BOSS_BLOOD_LORD,
		BaseEnemy.EnemyType.BOSS_FROST_COLOSSUS,
		BaseEnemy.EnemyType.BOSS_VOID_ARBALEST,
	]
	if candidates.is_empty() and (is_boss or enemy_type in [BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT, BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS, BaseEnemy.EnemyType.ELITE_SIEGE_OGRE]):
		for r in RELICS:
			var rid := str(r.get("id", ""))
			if not exclude_ids.has(rid):
				candidates.append(rid)
	if candidates.is_empty():
		# All 15 relics already owned; still allow the boss to drop its signature relic so the player can view/decline or see "Already Owned"
		if is_boss and not pool.is_empty():
			candidates.append(str(pool[randi() % pool.size()]))
		else:
			return {}
	var picked_id: String = candidates[randi() % candidates.size()]
	var relic := get_relic(picked_id).duplicate(true)
	if relic.is_empty():
		return {}
	relic["source_name"] = str(cfg.get("label", "Defeated Foe"))
	return relic
