class_name WaveSpawner
extends Node

signal wave_changed(current_wave: int, max_waves: int)
signal chips_changed(total_chips: int)
signal wave_cleared(wave_num: int)

@export var enemy_scene: PackedScene # Assign res://scenes/enemies/BaseEnemy.tscn
@export var chip_texture: Texture2D = preload("res://assets/sprites/props/gold_chip.png")
@export var enemies_container: Node2D # Assign Entities/Enemies
@export var pickups_container: Node2D # Assign Entities/Pickups

var current_wave: int = 0
var max_waves: int = 12
var chips: int = 50 # Starting gold to draw/reroll
var enemies_remaining_to_spawn: int = 0
var active_enemy_count: int = 0
var spawn_timer: float = 0.0

# Perimeter spawn points around the 640x360 isometric courtyard
var spawn_points: Array[Vector2] = [
	Vector2(110, 180), Vector2(530, 180),
	Vector2(220, 85),  Vector2(420, 85),
	Vector2(220, 275), Vector2(420, 275)
]

func _ready() -> void:
	chips_changed.emit(chips)
	start_next_wave()

func start_next_wave() -> void:
	current_wave += 1
	var wave_scale := 1.0 + (current_wave - 1) * 0.22
	enemies_remaining_to_spawn = 5 + current_wave * 3
	wave_changed.emit(current_wave, max_waves)

func _process(delta: float) -> void:
	if enemies_remaining_to_spawn > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_timer = maxf(0.45, 1.4 - current_wave * 0.08)
			_spawn_enemy()

func _spawn_enemy() -> void:
	enemies_remaining_to_spawn -= 1
	active_enemy_count += 1
	
	var enemy: BaseEnemy = enemy_scene.instantiate()
	enemy.global_position = spawn_points.pick_random() + Vector2(randf_range(-15, 15), randf_range(-10, 10))
	enemies_container.add_child(enemy)
	
	var type := BaseEnemy.EnemyType.SKELETON_KNIGHT if (current_wave >= 2 and randf() < 0.3) else BaseEnemy.EnemyType.GOBLIN
	enemy.setup(type, 1.0 + (current_wave - 1) * 0.2)
	enemy.enemy_died.connect(_on_enemy_died)

func reset_for_training() -> void:
	for enemy in enemies_container.get_children():
		enemy.queue_free()
	for pickup in pickups_container.get_children():
		pickup.queue_free()
	
	current_wave = 0
	active_enemy_count = 0
	start_next_wave()

func _on_enemy_died(drop_pos: Vector2, chip_value: int) -> void:
	active_enemy_count -= 1
	_spawn_chip_pickup(drop_pos, chip_value)
	
	if enemies_remaining_to_spawn <= 0 and active_enemy_count <= 0:
		wave_cleared.emit(current_wave)
		await get_tree().create_timer(2.5).timeout
		if is_instance_valid(self):
			start_next_wave()

func _spawn_chip_pickup(pos: Vector2, value: int) -> void:
	var coin := Sprite2D.new()
	coin.texture = chip_texture
	coin.global_position = pos
	pickups_container.add_child(coin)
	
	# Bind tween to coin so it auto-cancels if reset_for_training() frees coin early
	var tween := coin.create_tween()
	tween.tween_property(coin, "position:y", pos.y - 12.0, 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.4)
	tween.tween_property(coin, "global_position", Vector2(440, 20), 0.35).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func():
		if is_instance_valid(coin):
			add_chips(value)
			coin.queue_free()
	)

func add_chips(amount: int) -> void:
	chips += amount
	chips_changed.emit(chips)

func spend_chips(cost: int) -> bool:
	if chips < cost:
		return false
	chips -= cost
	chips_changed.emit(chips)
	return true
