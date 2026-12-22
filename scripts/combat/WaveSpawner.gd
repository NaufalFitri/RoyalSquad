# res://scripts/systems/WaveSpawner.gd
class_name WaveSpawner
extends Node

signal wave_changed(current_wave: int, max_waves: int)
signal chips_changed(new_chips: int)
signal prep_phase_started(next_wave: int)
signal combat_phase_started(active_wave: int)
signal wave_cleared(cleared_wave: int)
signal tower_destroyed

@export var enemy_scene: PackedScene
@export var enemies_container: Node2D
@export var board_manager: ArenaBoardManager
@export var max_waves: int = 10
@export var starting_chips: int = 360

var current_wave: int = 0
var chips: int = 30
var is_wave_active: bool = false
var tower: RoyalTower = null
var tower_lost: bool = false

var _enemies_to_spawn: int = 0
var _spawn_timer: float = 0.0
var _spawn_interval: float = 1.15

func _ready() -> void:
	if board_manager and board_manager.training_mode:
		current_wave = 1
		is_wave_active = true
		_spawn_timer = 0.2
	else:
		# Read the mode chosen on the main menu.
		match GameConfig.mode:
			GameConfig.MODE_INFINITY:
				max_waves = 99999
			GameConfig.MODE_TOWER:
				max_waves = 10
				_spawn_royal_tower()
			_:
				max_waves = 10
		# Normal player mode: start in Prep Phase before Wave 1
		chips = starting_chips
		chips_changed.emit(chips)
		wave_changed.emit(1, max_waves)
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


func _process(delta: float) -> void:
	if board_manager and board_manager.training_mode:
		_process_training_spawns(delta)
		return

	if tower_lost or not is_wave_active:
		return

	if _enemies_to_spawn > 0:
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_timer = _spawn_interval
			_spawn_one_enemy()
			_enemies_to_spawn -= 1
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		_finish_current_wave()

func start_next_wave() -> bool:
	if is_wave_active or current_wave >= max_waves:
		return false
	current_wave += 1
	is_wave_active = true
	_enemies_to_spawn = 3 + current_wave * 2
	_spawn_interval = maxf(0.45, 1.2 - current_wave * 0.06)
	_spawn_timer = 0.2
	wave_changed.emit(current_wave, max_waves)
	combat_phase_started.emit(current_wave)
	AudioManager.play("draw_weapon", 0.06, -4.0)
	return true

func _finish_current_wave() -> void:
	is_wave_active = false
	var clear_bonus := 120 + current_wave * 40
	add_chips(clear_bonus)
	wave_cleared.emit(current_wave)
	AudioManager.play("wave_clear", 0.0, -1.0)
	AudioManager.play("coin_bag", 0.06, -4.0)
	if current_wave < max_waves:
		if GameConfig.mode == GameConfig.MODE_INFINITY and current_wave > 0 and current_wave % 10 == 0:
			var map_node := get_tree().get_first_node_in_group("arena_map")
			if map_node and map_node.has_method("generate_map"):
				var next_paths: int = clampi(2 + int(current_wave / 10), 3, 4)
				map_node.generate_map(0, next_paths)
		wave_changed.emit(current_wave + 1, max_waves)
		prep_phase_started.emit(current_wave + 1)

func add_chips(amount: int) -> void:
	chips += amount
	chips_changed.emit(chips)

func spend_chips(amount: int) -> bool:
	if chips < amount:
		return false
	chips -= amount
	chips_changed.emit(chips)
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

	if not path_spawns.is_empty():
		var base_pt: Vector2 = path_spawns[randi() % path_spawns.size()]
		var jitter := Vector2(randf_range(-12.0, 12.0), randf_range(-8.0, 8.0))
		enemy.global_position = Vector2(
			clampf(base_pt.x + jitter.x, 30.0, 930.0),
			clampf(base_pt.y + jitter.y, 75.0, 465.0)
		)
	else:
		# Fallback if no procedural map exists
		var edge := randi() % 4
		match edge:
			0: # Right
				enemy.global_position = Vector2(924.0, randf_range(90.0, 450.0))
			1: # Left
				enemy.global_position = Vector2(36.0, randf_range(90.0, 450.0))
			2: # Top
				enemy.global_position = Vector2(randf_range(50.0, 910.0), 82.0)
			3: # Bottom
				enemy.global_position = Vector2(randf_range(50.0, 910.0), 456.0)

	enemies_container.add_child(enemy)
	var wave_scale := (1.0 + (current_wave - 1) * 0.22) * GameConfig.enemy_scale()
	var roll := randf()
	var type := BaseEnemy.EnemyType.GOBLIN
	if current_wave >= 3 and roll < 0.2:
		type = BaseEnemy.EnemyType.GOBLIN_GOLEM
	elif current_wave >= 2 and roll < 0.48:
		type = BaseEnemy.EnemyType.SKELETON_KNIGHT
	enemy.setup(type, wave_scale)
	enemy.enemy_died.connect(func(_pos, reward): add_chips(reward))

func _process_training_spawns(delta: float) -> void:
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and get_tree().get_nodes_in_group("enemies").size() < 5:
		_spawn_timer = 1.1
		_spawn_one_enemy()

func reset_for_training() -> void:
	current_wave = randi_range(1, 4)
	_spawn_timer = 0.25
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
