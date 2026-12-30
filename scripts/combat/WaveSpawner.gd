# res://scripts/systems/WaveSpawner.gd
class_name WaveSpawner
extends Node

const HeartFountainScript := preload("res://scripts/combat/HeartFountain.gd")
const RoyalCastleScript := preload("res://scripts/combat/RoyalCastle.gd")
const RelicCatalogScript := preload("res://scripts/data/RelicCatalog.gd")

signal wave_changed(current_wave: int, max_waves: int)
signal chips_changed(new_chips: int)
signal energy_orbs_changed(new_orbs: int)
signal energy_orbs_earned(amount: int, source_pos: Vector2, is_world_pos: bool)
signal prep_phase_started(next_wave: int)
signal combat_phase_started(active_wave: int)
signal wave_cleared(cleared_wave: int)
signal enemy_count_changed(alive_count: int, dead_count: int, spawned_total: int)
signal boss_buff_choice_requested(cleared_wave: int)
signal threatened_gates_changed(gate_ids: Array[String])
signal threatened_branches_changed(branches_map: Dictionary)
signal castle_damaged(current_hp: float, max_hp: float, gate_id: String)
signal tower_destroyed
signal heart_fountain_destroyed
signal relic_dropped(relic_data: Dictionary, enemy_type: int, drop_pos: Vector2)

@export var enemy_scene: PackedScene
@export var enemies_container: Node2D
@export var board_manager: ArenaBoardManager
@export var max_waves: int = 10
@export var starting_chips: int = 360

var current_wave: int = 0
var chips: int = 30
var energy_orbs: int = 0
var is_wave_active: bool = false
var tower: RoyalTower = null
var tower_lost: bool = false
var heart_fountain: HeartFountainScript = null
var heart_fountain_lost: bool = false
var royal_castle: RoyalCastleScript = null
var castle_lost: bool = false
var threatened_gate_ids: Array[String] = []
var threatened_branches: Dictionary = {}

var _enemies_to_spawn: int = 0
var _elite_quota: int = 0
var _spawn_timer: float = 0.0
var _spawn_interval: float = 1.15
var alive_enemy_count: int = 0
var wave_spawned_count: int = 0
var wave_dead_count: int = 0
var run_dropped_relic_ids: Array[String] = []
var non_boss_drops_this_run: int = 0

const BOSS_VARIANT_POOL: Array[BaseEnemy.EnemyType] = [
	BaseEnemy.EnemyType.BOSS_OVERLORD,
	BaseEnemy.EnemyType.BOSS_NECROMANCER,
	BaseEnemy.EnemyType.BOSS_ARCHMAGE,
	BaseEnemy.EnemyType.BOSS_BLOOD_LORD,
	BaseEnemy.EnemyType.BOSS_FROST_COLOSSUS,
	BaseEnemy.EnemyType.BOSS_VOID_ARBALEST,
]
enum WaveSquadTheme { MIXED, ONLY_GOBLIN, ONLY_SKELETON, ONLY_GOLEM }

var _used_boss_types: Array[int] = []
var current_boss_type: BaseEnemy.EnemyType = BaseEnemy.EnemyType.BOSS_OVERLORD
var current_wave_theme: WaveSquadTheme = WaveSquadTheme.ONLY_GOBLIN
var _last_pure_theme: int = -1
var _boss_spawned_this_wave: bool = false


func _pick_wave_theme(next_wave: int) -> void:
	if is_boss_wave(next_wave):
		current_wave_theme = WaveSquadTheme.MIXED
		return
	if next_wave <= 1:
		current_wave_theme = WaveSquadTheme.ONLY_GOBLIN
		_last_pure_theme = int(WaveSquadTheme.ONLY_GOBLIN)
		return
	if next_wave == 2:
		var r2 := randf()
		if r2 < 0.52:
			current_wave_theme = WaveSquadTheme.ONLY_SKELETON
		elif r2 < 0.82:
			current_wave_theme = WaveSquadTheme.MIXED
		else:
			current_wave_theme = WaveSquadTheme.ONLY_GOBLIN
		if current_wave_theme != WaveSquadTheme.MIXED:
			_last_pure_theme = int(current_wave_theme)
		return
	var roll := randf()
	if roll < 0.34:
		current_wave_theme = WaveSquadTheme.MIXED
		return
	var pure_choices: Array[int] = [
		int(WaveSquadTheme.ONLY_GOBLIN),
		int(WaveSquadTheme.ONLY_SKELETON),
		int(WaveSquadTheme.ONLY_GOLEM),
	]
	if _last_pure_theme != -1 and pure_choices.size() > 1:
		pure_choices.erase(_last_pure_theme)
	var picked: int = pure_choices[randi() % pure_choices.size()]
	current_wave_theme = picked as WaveSquadTheme
	_last_pure_theme = picked


func get_wave_theme_label(_wave: int = current_wave) -> String:
	match current_wave_theme:
		WaveSquadTheme.ONLY_GOBLIN:
			return "GOBLIN HORDE"
		WaveSquadTheme.ONLY_SKELETON:
			return "SKELETON LEGION"
		WaveSquadTheme.ONLY_GOLEM:
			return "GOLEM VANGUARD"
	return ""


func _get_boss_escort_elite_type() -> BaseEnemy.EnemyType:
	match current_boss_type:
		BaseEnemy.EnemyType.BOSS_NECROMANCER:
			return BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT
		BaseEnemy.EnemyType.BOSS_BLOOD_LORD:
			return BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS if randf() < 0.65 else BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT
		BaseEnemy.EnemyType.BOSS_FROST_COLOSSUS:
			return BaseEnemy.EnemyType.ELITE_SIEGE_OGRE
		BaseEnemy.EnemyType.BOSS_ARCHMAGE:
			return BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT if randf() < 0.5 else BaseEnemy.EnemyType.ELITE_SIEGE_OGRE
		BaseEnemy.EnemyType.BOSS_VOID_ARBALEST:
			return BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT if randf() < 0.55 else BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS
	var pool: Array[BaseEnemy.EnemyType] = [
		BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT,
		BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS,
		BaseEnemy.EnemyType.ELITE_SIEGE_OGRE,
	]
	return pool[randi() % pool.size()]


func _get_boss_underling_type() -> BaseEnemy.EnemyType:
	match current_boss_type:
		BaseEnemy.EnemyType.BOSS_NECROMANCER:
			return BaseEnemy.EnemyType.SKELETON_KNIGHT
		BaseEnemy.EnemyType.BOSS_BLOOD_LORD:
			return BaseEnemy.EnemyType.GOBLIN if randf() < 0.68 else BaseEnemy.EnemyType.GOBLIN_GOLEM
		BaseEnemy.EnemyType.BOSS_FROST_COLOSSUS:
			return BaseEnemy.EnemyType.GOBLIN_GOLEM if randf() < 0.62 else BaseEnemy.EnemyType.SKELETON_KNIGHT
		BaseEnemy.EnemyType.BOSS_ARCHMAGE:
			return BaseEnemy.EnemyType.SKELETON_CROSSBOW if randf() < 0.5 else BaseEnemy.EnemyType.GOBLIN_GOLEM
		BaseEnemy.EnemyType.BOSS_VOID_ARBALEST:
			return BaseEnemy.EnemyType.SKELETON_CROSSBOW if randf() < 0.65 else BaseEnemy.EnemyType.SKELETON_KNIGHT
	var r := randf()
	if r < 0.25:
		return BaseEnemy.EnemyType.GOBLIN_GOLEM
	elif r < 0.50:
		return BaseEnemy.EnemyType.SKELETON_CROSSBOW
	elif r < 0.78:
		return BaseEnemy.EnemyType.SKELETON_KNIGHT
	return BaseEnemy.EnemyType.GOBLIN


func _pick_next_boss_variant() -> BaseEnemy.EnemyType:
	var candidates: Array[BaseEnemy.EnemyType] = []
	for bt in BOSS_VARIANT_POOL:
		if not _used_boss_types.has(int(bt)):
			candidates.append(bt)
	if candidates.is_empty():
		_used_boss_types.clear()
		candidates = BOSS_VARIANT_POOL.duplicate()
	var chosen: BaseEnemy.EnemyType = candidates[randi() % candidates.size()]
	_used_boss_types.append(int(chosen))
	current_boss_type = chosen
	return chosen


func get_boss_banner_name(wave: int = current_wave) -> String:
	if is_boss_wave(wave):
		return BaseEnemy.get_boss_display_name(current_boss_type)
	return "ABYSSAL OVERLORD"

func _emit_enemy_count() -> void:
	enemy_count_changed.emit(alive_enemy_count, wave_dead_count, wave_spawned_count)

func _ready() -> void:
	add_to_group("wave_spawner")
	BaseEnemy.prewarm_assets()
	if board_manager and board_manager.training_mode:
		current_wave = 1
		is_wave_active = true
		_spawn_timer = 0.2
	else:
		# Read the mode chosen on the main menu.
		match GameConfig.mode:
			GameConfig.MODE_INFINITY:
				max_waves = -1
				_spawn_royal_castle()
			GameConfig.MODE_TOWER:
				max_waves = 10
				_spawn_royal_tower()
			_:
				max_waves = 10
				_spawn_royal_castle()
		# Normal player mode: start in Prep Phase before Wave 1
		chips = starting_chips
		chips_changed.emit(chips)
		wave_changed.emit(1, max_waves)
		_pick_wave_gates.call_deferred(1)
		prep_phase_started.emit(1)


func _spawn_royal_tower() -> void:
	if enemies_container == null:
		return
	tower = RoyalTower.new()
	tower.position = Vector2(480.0, 248.0)
	tower.tower_destroyed.connect(_on_tower_destroyed)
	enemies_container.add_child(tower)


func _on_tower_destroyed() -> void:
	tower_lost = true
	is_wave_active = false
	_enemies_to_spawn = 0
	tower_destroyed.emit()


func _spawn_heart_fountain() -> void:
	if enemies_container == null:
		return
	heart_fountain = HeartFountainScript.new()
	heart_fountain.position = Vector2(480.0, 142.0)
	heart_fountain.fountain_destroyed.connect(_on_heart_fountain_destroyed)
	enemies_container.add_child(heart_fountain)


func _spawn_royal_castle() -> void:
	if enemies_container == null or (royal_castle != null and is_instance_valid(royal_castle)):
		return
	royal_castle = RoyalCastleScript.new()
	royal_castle.position = ArenaMapGenerator.CASTLE_CENTER
	royal_castle.castle_destroyed.connect(_on_royal_castle_destroyed)
	royal_castle.castle_damaged.connect(func(cur: float, mx: float, gid: String): castle_damaged.emit(cur, mx, gid))
	enemies_container.add_child(royal_castle)


func _on_royal_castle_destroyed() -> void:
	castle_lost = true
	is_wave_active = false
	_enemies_to_spawn = 0
	heart_fountain_destroyed.emit()


func _pick_wave_gates(next_wave: int) -> void:
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node == null or not map_node.has_method("get_gate_configs"):
		return
	var gates: Array = map_node.get_gate_configs()
	if gates.is_empty():
		return

	var prev := threatened_gate_ids.duplicate()
	var candidates: Array[String] = []
	for g in gates:
		candidates.append(str(g.get("id", "")))
	candidates.shuffle()

	var chosen: Array[String] = []
	var desired_count := 1
	var boss_wave := is_boss_wave(next_wave)
	_pick_wave_theme(next_wave)
	if boss_wave:
		desired_count = 1
		_pick_next_boss_variant()
	elif next_wave <= 2:
		desired_count = 1
	elif next_wave <= 4:
		desired_count = 1 if randf() < 0.35 else 2
	else:
		var max_c := mini(candidates.size(), 3 if GameConfig.mode == GameConfig.MODE_INFINITY else 2)
		desired_count = randi_range(1, maxi(1, max_c))

	if desired_count == 1 and candidates.size() >= 2 and prev.size() == 1 and candidates[0] == prev[0] and randf() < 0.72:
		chosen.append(candidates[1])
	else:
		for i in range(mini(desired_count, candidates.size())):
			chosen.append(candidates[i])

	threatened_gate_ids = chosen
	threatened_branches.clear()
	for gid in threatened_gate_ids:
		var g_cfg: Dictionary = map_node.get_gate_by_id(gid)
		var br_list: Array = g_cfg.get("branches", [])
		if boss_wave:
			var boss_bi := (randi() % br_list.size()) if not br_list.is_empty() else 0
			threatened_branches[gid] = [boss_bi]
		elif br_list.size() >= 2:
			# Multi-branch wave: vary between 1 branch and up to all branches dynamically.
			var active_b: Array[int] = []
			if randf() < 0.35:
				active_b.append(randi() % br_list.size())
			else:
				var all_idx: Array[int] = []
				for bi in range(br_list.size()):
					all_idx.append(bi)
				all_idx.shuffle()
				var pick_n := randi_range(2, br_list.size())
				for bi in range(pick_n):
					active_b.append(all_idx[bi])
			threatened_branches[gid] = active_b
		else:
			threatened_branches[gid] = [0]
	threatened_gates_changed.emit(threatened_gate_ids.duplicate())
	threatened_branches_changed.emit(threatened_branches.duplicate(true))


func restore_threat_state(saved_gates: Variant, saved_branches: Variant, fallback_wave: int = 1) -> void:
	var map_node := get_tree().get_first_node_in_group("arena_map")
	var valid_gates: Dictionary = {}
	if map_node != null and map_node.has_method("get_gate_configs"):
		for g in map_node.get_gate_configs():
			var gid := str(g.get("id", ""))
			if gid != "":
				valid_gates[gid] = g

	var restored_gates: Array[String] = []
	if saved_gates is Array:
		for raw_gid in saved_gates:
			var gid := str(raw_gid)
			if gid == "" or (not valid_gates.is_empty() and not valid_gates.has(gid)):
				continue
			if not restored_gates.has(gid):
				restored_gates.append(gid)

	if restored_gates.is_empty():
		_pick_wave_gates(maxi(1, fallback_wave))
		return

	var restored_branches: Dictionary = {}
	for gid in restored_gates:
		var br_count := 1
		if valid_gates.has(gid):
			var br_list: Array = (valid_gates[gid] as Dictionary).get("branches", [])
			br_count = maxi(1, br_list.size())
		var active_b: Array[int] = []
		if saved_branches is Dictionary and (saved_branches as Dictionary).has(gid):
			var raw_list: Variant = (saved_branches as Dictionary).get(gid)
			if raw_list is Array:
				for raw_bi in raw_list:
					var bi := clampi(int(raw_bi), 0, br_count - 1)
					if not active_b.has(bi):
						active_b.append(bi)
		if active_b.is_empty():
			for bi in range(br_count):
				active_b.append(bi)
		restored_branches[gid] = active_b

	threatened_gate_ids = restored_gates
	threatened_branches = restored_branches
	threatened_gates_changed.emit(threatened_gate_ids.duplicate())
	threatened_branches_changed.emit(threatened_branches.duplicate(true))


func _on_heart_fountain_destroyed() -> void:
	heart_fountain_lost = true
	is_wave_active = false
	_enemies_to_spawn = 0
	heart_fountain_destroyed.emit()


func _process(delta: float) -> void:
	if board_manager and board_manager.training_mode:
		_process_training_spawns(delta)
		return

	if tower_lost or heart_fountain_lost or castle_lost or not is_wave_active:
		return

	if _enemies_to_spawn > 0:
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_timer = _spawn_interval
			_spawn_one_enemy()
			_enemies_to_spawn -= 1
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		_finish_current_wave()

func is_endless_mode() -> bool:
	return GameConfig.mode == GameConfig.MODE_INFINITY or max_waves <= 0


func start_next_wave() -> bool:
	if is_wave_active or (not is_endless_mode() and current_wave >= max_waves):
		return false
	if board_manager != null and not board_manager.training_mode:
		if board_manager.get_deployed_unit_count() > board_manager.get_max_deployed_units():
			return false
	current_wave += 1
	is_wave_active = true
	alive_enemy_count = 0
	wave_spawned_count = 0
	wave_dead_count = 0
	_emit_enemy_count()
	if is_boss_wave(current_wave):
		if not BOSS_VARIANT_POOL.has(current_boss_type):
			_pick_next_boss_variant()
		_boss_spawned_this_wave = false
		var boss_cycle := maxi(1, int(current_wave / 10))
		var escort_count := clampi(3 + boss_cycle * 2, 4, 9)
		_enemies_to_spawn = 1 + escort_count
		_elite_quota = clampi(1 + boss_cycle, 2, 4)
		_spawn_interval = 0.75
	else:
		var base_count := 3 + current_wave * 2
		if current_wave_theme == WaveSquadTheme.ONLY_GOBLIN:
			_enemies_to_spawn = base_count + 2
		elif current_wave_theme == WaveSquadTheme.ONLY_GOLEM:
			_enemies_to_spawn = maxi(3, int(round(float(base_count) * 0.72)))
		else:
			_enemies_to_spawn = base_count
		if is_elite_wave(current_wave):
			_elite_quota = clampi(1 + int(current_wave / 5), 2, 5)
		else:
			_elite_quota = 0
		_spawn_interval = maxf(0.45, 1.2 - current_wave * 0.06)
	_spawn_timer = 0.2
	wave_changed.emit(current_wave, max_waves)
	combat_phase_started.emit(current_wave)
	if board_manager == null or not board_manager.training_mode:
		add_energy_orbs(1)
		energy_orbs_earned.emit(1, Vector2.ZERO, false)
	AudioManager.play("draw_weapon", 0.06, -4.0)
	return true


func is_boss_wave(wave: int = current_wave) -> bool:
	return wave > 0 and wave % 10 == 0


func is_elite_wave(wave: int = current_wave) -> bool:
	return wave > 0 and wave % 5 == 0 and wave % 10 != 0

func _finish_current_wave() -> void:
	is_wave_active = false
	alive_enemy_count = 0
	_emit_enemy_count()
	var clear_bonus := 120 + current_wave * 40
	var gold_mult := 1.35 if (board_manager != null and board_manager.has_active_relic("sovereigns_gold_pouch")) else 1.0
	clear_bonus = roundi(float(clear_bonus) * gold_mult)
	add_chips(clear_bonus)
	if royal_castle != null and is_instance_valid(royal_castle) and not royal_castle.is_dead and royal_castle.has_method("heal"):
		var heal_amt := maxf(25.0, roundf(royal_castle.max_hp * 0.08))
		royal_castle.heal(heal_amt)
	if board_manager != null and board_manager.has_active_relic("sovereigns_gold_pouch"):
		board_manager.relic_triggered.emit("sovereigns_gold_pouch", "GOLD POUCH +35%", Color(1.0, 0.86, 0.30))
	if GameConfig != null:
		GameConfig.save_player_profile()
	wave_cleared.emit(current_wave)
	AudioManager.play("wave_clear", 0.0, -1.0)
	AudioManager.play("coin_bag", 0.06, -4.0)
	if is_endless_mode() or current_wave < max_waves:
		var next_wave := current_wave + 1
		var map_node := get_tree().get_first_node_in_group("arena_map")
		if map_node and map_node.has_method("generate_map"):
			var is_castle := map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
			if is_castle:
				if GameConfig.mode == GameConfig.MODE_INFINITY:
					var cur_tier: int = int(map_node.get_branch_tier()) if map_node.has_method("get_branch_tier") else 1
					var want_tier := clampi(1 + int(current_wave / 10), 1, ArenaMapGenerator.MAX_BRANCHES_PER_GATE)
					if want_tier > cur_tier:
						map_node.generate_map(0, want_tier)
			elif GameConfig.mode == GameConfig.MODE_INFINITY and current_wave > 0 and current_wave % 10 == 0:
				var cur_paths: int = int(map_node.get_path_count()) if map_node.has_method("get_path_count") else 2
				var next_paths: int = clampi(maxi(cur_paths + 1, 2 + int(current_wave / 10)), 2, 6)
				map_node.generate_map(0, next_paths)
		_pick_wave_gates(next_wave)
		wave_changed.emit(next_wave, max_waves)
		prep_phase_started.emit(next_wave)
		if is_boss_wave(current_wave):
			var won_wave := current_wave
			if is_inside_tree():
				get_tree().create_timer(1.35, true, false, true).timeout.connect(func():
					if is_instance_valid(self):
						boss_buff_choice_requested.emit(won_wave)
				, CONNECT_ONE_SHOT)
			else:
				boss_buff_choice_requested.emit(won_wave)

func add_chips(amount: int) -> void:
	chips += amount
	chips_changed.emit(chips)

func spend_chips(amount: int) -> bool:
	if chips < amount:
		return false
	chips -= amount
	chips_changed.emit(chips)
	return true


func add_energy_orbs(amount: int) -> void:
	if amount == 0:
		return
	energy_orbs = maxi(0, energy_orbs + amount)
	energy_orbs_changed.emit(energy_orbs)


func spend_energy_orbs(amount: int) -> bool:
	if energy_orbs < amount:
		return false
	energy_orbs -= amount
	energy_orbs_changed.emit(energy_orbs)
	return true

func _spawn_one_enemy() -> void:
	if not enemy_scene or not enemies_container:
		return
	var enemy := enemy_scene.instantiate() as BaseEnemy

	# Spawn only from the procedurally generated cobblestone paths when available
	var map_node := get_tree().get_first_node_in_group("arena_map")
	var path_spawns: Array[Vector2] = []
	if map_node != null and map_node.has_method("get_enemy_spawn_points"):
		path_spawns = map_node.get_enemy_spawn_points()

	var in_training := board_manager != null and board_manager.training_mode
	var assigned_gate_id := ""
	var assigned_branch_idx := 0
	var chosen_branch_pts: Array = []
	var chosen_bridge_outer := Vector2.ZERO
	var chosen_gate_anchor := Vector2.ZERO
	var is_castle_map := map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
	if in_training:
		var edge := randi() % 4
		match edge:
			0:
				enemy.global_position = Vector2(890.0, randf_range(115.0, 425.0))
			1:
				enemy.global_position = Vector2(70.0, randf_range(115.0, 425.0))
			2:
				enemy.global_position = Vector2(randf_range(110.0, 850.0), 95.0)
			3:
				enemy.global_position = Vector2(randf_range(110.0, 850.0), 440.0)
	elif is_castle_map:
		if threatened_gate_ids.is_empty():
			_pick_wave_gates(maxi(1, current_wave))
		if not threatened_gate_ids.is_empty():
			assigned_gate_id = threatened_gate_ids[randi() % threatened_gate_ids.size()]
			var gate_cfg: Dictionary = map_node.get_gate_by_id(assigned_gate_id)
			var branches: Array = gate_cfg.get("branches", [])
			var active_br_indices: Array = threatened_branches.get(assigned_gate_id, [])
			if active_br_indices.is_empty() and not branches.is_empty():
				active_br_indices = [0]
			assigned_branch_idx = clampi(int(active_br_indices[randi() % active_br_indices.size()]) if not active_br_indices.is_empty() else 0, 0, maxi(0, branches.size() - 1))
			var chosen_branch: Dictionary = branches[assigned_branch_idx] if not branches.is_empty() else {}
			var base_pt: Vector2 = chosen_branch.get("spawn_pos", gate_cfg.get("spawn_pos", ArenaMapGenerator.CASTLE_CENTER + Vector2(-960.0, 325.0)))
			var jitter := Vector2(randf_range(-14.0, 14.0), randf_range(-10.0, 10.0))
			enemy.global_position = base_pt + jitter
			chosen_branch_pts = chosen_branch.get("road_pts", [])
			chosen_bridge_outer = gate_cfg.get("bridge_outer", Vector2.ZERO)
			chosen_gate_anchor = gate_cfg.get("gate_anchor", Vector2.ZERO)
	elif not path_spawns.is_empty():
		var base_pt: Vector2 = path_spawns[randi() % path_spawns.size()]
		var jitter := Vector2(randf_range(-12.0, 12.0), randf_range(-8.0, 8.0))
		enemy.global_position = Vector2(
			clampf(base_pt.x + jitter.x, -210.0, 1170.0),
			clampf(base_pt.y + jitter.y, -95.0, 630.0)
		)
	else:
		# Fallback outside the visible combat HUD frame
		var edge := randi() % 4
		match edge:
			0: # Right
				enemy.global_position = Vector2(1058.0, randf_range(120.0, 410.0))
			1: # Left
				enemy.global_position = Vector2(-98.0, randf_range(120.0, 410.0))
			2: # Top
				enemy.global_position = Vector2(randf_range(185.0, 775.0), -18.0)
			3: # Bottom
				enemy.global_position = Vector2(randf_range(185.0, 775.0), 594.0)

	enemies_container.add_child(enemy)
	enemy.target_gate_id = assigned_gate_id
	enemy.target_branch_index = assigned_branch_idx
	if not chosen_branch_pts.is_empty() or chosen_bridge_outer != Vector2.ZERO:
		enemy.set_approach_path(chosen_branch_pts, chosen_bridge_outer, chosen_gate_anchor)
	var wave_scale := (1.0 + (current_wave - 1) * 0.22) * GameConfig.enemy_scale()
	var boss_cycle := maxi(1, int(current_wave / 10))
	var type := BaseEnemy.EnemyType.GOBLIN
	if is_boss_wave(current_wave):
		if not _boss_spawned_this_wave:
			_boss_spawned_this_wave = true
			type = current_boss_type
			GameConfig.haptic(34)
		elif _elite_quota > 0 and (_enemies_to_spawn <= _elite_quota or randf() < 0.45):
			type = _get_boss_escort_elite_type()
			_elite_quota -= 1
		else:
			type = _get_boss_underling_type()
	elif is_elite_wave(current_wave) and _elite_quota > 0 and (_enemies_to_spawn <= _elite_quota or randf() < 0.30):
		var elite_pool: Array[BaseEnemy.EnemyType] = [
			BaseEnemy.EnemyType.ELITE_DREAD_KNIGHT,
			BaseEnemy.EnemyType.ELITE_GOBLIN_WARBOSS,
			BaseEnemy.EnemyType.ELITE_SIEGE_OGRE,
		]
		type = elite_pool[randi() % elite_pool.size()]
		_elite_quota -= 1
	else:
		match current_wave_theme:
			WaveSquadTheme.ONLY_GOBLIN:
				type = BaseEnemy.EnemyType.GOBLIN
			WaveSquadTheme.ONLY_SKELETON:
				type = BaseEnemy.EnemyType.SKELETON_CROSSBOW if (current_wave >= 2 and randf() < 0.35) else BaseEnemy.EnemyType.SKELETON_KNIGHT
			WaveSquadTheme.ONLY_GOLEM:
				type = BaseEnemy.EnemyType.GOBLIN_GOLEM
			_:
				var roll := randf()
				if current_wave >= 3 and roll < 0.24:
					type = BaseEnemy.EnemyType.GOBLIN_GOLEM
				elif current_wave >= 2 and roll < 0.52:
					type = BaseEnemy.EnemyType.SKELETON_CROSSBOW
				elif current_wave >= 2 and roll < 0.78:
					type = BaseEnemy.EnemyType.SKELETON_KNIGHT
				else:
					type = BaseEnemy.EnemyType.GOBLIN
	enemy.setup(type, wave_scale, boss_cycle)
	enemy.has_entered_frame = in_training
	if not in_training and GameConfig != null:
		GameConfig.record_enemy_encountered(int(type))
	alive_enemy_count += 1
	wave_spawned_count += 1
	var death_tracked := [false]
	var is_boss_enemy := BaseEnemy._is_boss_type(type)
	var is_elite_enemy := BaseEnemy._is_elite_type(type)
	enemy.enemy_died.connect(func(pos, reward):
		if not in_training and GameConfig != null:
			GameConfig.record_enemy_killed(int(type))
		if is_boss_enemy:
			GameConfig.haptic(42)
		var kill_mult := 1.35 if (board_manager != null and board_manager.has_active_relic("sovereigns_gold_pouch")) else 1.0
		var final_reward := roundi(float(reward) * kill_mult)
		add_chips(final_reward)
		if not in_training:
			if is_boss_enemy:
				add_energy_orbs(10)
				energy_orbs_earned.emit(10, pos, true)
			elif is_elite_enemy:
				add_energy_orbs(1)
				energy_orbs_earned.emit(1, pos, true)
		if board_manager != null and board_manager.has_active_relic("warhorn_of_fury"):
			board_manager.trigger_warhorn_fury()
		if not death_tracked[0]:
			death_tracked[0] = true
			alive_enemy_count = maxi(0, alive_enemy_count - 1)
			wave_dead_count += 1
			_emit_enemy_count()
			if not in_training:
				_try_roll_enemy_relic_drop(type, pos)
	)
	enemy.tree_exited.connect(func():
		if not death_tracked[0]:
			death_tracked[0] = true
			alive_enemy_count = maxi(0, alive_enemy_count - 1)
			_emit_enemy_count()
	)
	_emit_enemy_count()

func _process_training_spawns(delta: float) -> void:
	_spawn_timer -= delta
	var cur_count := get_tree().get_nodes_in_group("enemies").size()
	if _spawn_timer <= 0.0 and cur_count < 8:
		_spawn_timer = 1.15
		# Spawn tight 3-enemy packs ~45% of the time so agents experience real crowd pressure.
		var pack_size := 3 if (cur_count <= 4 and randf() < 0.45) else 1
		var anchor_x := 890.0 if randf() < 0.5 else 70.0
		var anchor_y := randf_range(135.0, 405.0)
		if randf() < 0.5:
			anchor_x = randf_range(140.0, 820.0)
			anchor_y = 95.0 if randf() < 0.5 else 435.0
		for pi in range(pack_size):
			_spawn_one_enemy()
			var enemies_now := get_tree().get_nodes_in_group("enemies")
			if pack_size > 1 and not enemies_now.is_empty():
				var last_e := enemies_now[enemies_now.size() - 1] as Node2D
				if last_e != null and is_instance_valid(last_e):
					last_e.global_position = Vector2(anchor_x + randf_range(-24.0, 24.0), anchor_y + randf_range(-16.0, 16.0))

func reset_for_training() -> void:
	current_wave = randi_range(1, 4)
	energy_orbs = 0
	_spawn_timer = 0.25
	alive_enemy_count = 0
	wave_spawned_count = 0
	wave_dead_count = 0
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	_emit_enemy_count()

func _try_roll_enemy_relic_drop(enemy_type: int, drop_pos: Vector2) -> void:
	var is_boss := BaseEnemy._is_boss_type(enemy_type)
	if not is_boss and non_boss_drops_this_run >= 1:
		return
	var exclude_ids: Array[String] = []
	for rid in GameConfig.get_vault_relics():
		exclude_ids.append(rid)
	for rid in GameConfig.get_prepared_relics():
		if not exclude_ids.has(rid):
			exclude_ids.append(rid)
	for rid in run_dropped_relic_ids:
		if not exclude_ids.has(rid):
			exclude_ids.append(rid)
	var rolled: Dictionary = RelicCatalogScript.roll_drop_for_enemy(enemy_type, exclude_ids)
	if rolled.is_empty():
		return
	var dropped_id := str(rolled.get("id", ""))
	if dropped_id == "":
		return
	if not run_dropped_relic_ids.has(dropped_id):
		run_dropped_relic_ids.append(dropped_id)
	if not is_boss:
		non_boss_drops_this_run += 1
	relic_dropped.emit(rolled, enemy_type, drop_pos)


func heal_defended_structure(pct: float) -> float:
	if pct <= 0.0 or not is_inside_tree():
		return 0.0
	var candidates: Array[Node] = []
	for grp in ["royal_castle", "tower", "heart_fountain"]:
		for n in get_tree().get_nodes_in_group(grp):
			if n != null and is_instance_valid(n) and n.get("is_dead") != true and n.has_method("heal"):
				candidates.append(n)
	if candidates.is_empty():
		return 0.0
	candidates.sort_custom(func(a: Node, b: Node) -> bool:
		var ra := float(a.get("hp")) / maxf(1.0, float(a.get("max_hp")))
		var rb := float(b.get("hp")) / maxf(1.0, float(b.get("max_hp")))
		return ra < rb
	)
	var target: Node = candidates[0]
	var max_v := float(target.get("max_hp"))
	var healed := float(target.call("heal", max_v * pct))
	if healed > 0.0 and target is Node2D and board_manager != null:
		board_manager.relic_triggered.emit("sacred_bastion_chalice", "BASTION CHALICE +%d HP" % roundi(healed), Color(0.45, 1.0, 0.65))
	return healed


func purge_non_boss_wave() -> int:
	if not is_inside_tree():
		return 0
	var purged := 0
	var boss_alive := false
	var list := get_tree().get_nodes_in_group("enemies").duplicate()
	for node in list:
		if node == null or not is_instance_valid(node):
			continue
		if BaseEnemy._is_boss_type(int(node.get("enemy_type"))):
			boss_alive = true
			continue
		if node.has_method("take_damage"):
			var hp_val := float(node.get("hp")) if "hp" in node else 9999.0
			node.call("take_damage", hp_val + 9999.0, true)
			purged += 1
	if _enemies_to_spawn > 0:
		if is_boss_wave(current_wave) and not boss_alive:
			_enemies_to_spawn = 1
			_spawn_timer = 0.05
		else:
			purged += _enemies_to_spawn
			_enemies_to_spawn = 0
	if purged > 0 and board_manager != null:
		board_manager.relic_triggered.emit("judgement_cataclysm_seal", "JUDGEMENT! WAVE PURGED", Color(1.0, 0.78, 0.30))
	return purged
