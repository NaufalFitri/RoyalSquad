class_name BaseEnemy
extends CharacterBody2D

signal enemy_died(drop_pos: Vector2, chip_value: int)

enum EnemyType { GOBLIN, SKELETON_KNIGHT }

@export var tex_goblin: Texture2D = preload("res://assets/sprites/enemies/goblin.png")
@export var tex_skeleton: Texture2D = preload("res://assets/sprites/enemies/skeleton_knight.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_cooldown: Timer = $AttackCooldown

var enemy_type: EnemyType = EnemyType.GOBLIN
var max_hp: float = 45.0
var hp: float = 45.0
var move_speed: float = 55.0
var damage: float = 10.0
var attack_range: float = 26.0
var chip_reward: int = 5

func _ready() -> void:
	add_to_group("enemies")

func setup(type: EnemyType, wave_scale: float = 1.0) -> void:
	enemy_type = type
	if type == EnemyType.GOBLIN:
		sprite.texture = tex_goblin
		max_hp = 40.0 * wave_scale
		move_speed = 65.0
		damage = 8.0 * wave_scale
		chip_reward = 5
	else:
		sprite.texture = tex_skeleton
		max_hp = 110.0 * wave_scale
		move_speed = 38.0
		damage = 18.0 * wave_scale
		chip_reward = 12
	hp = max_hp

func _physics_process(delta: float) -> void:
	var target := _find_nearest_unit()
	if not target:
		return

	var to_target := target.global_position - global_position
	var dist := to_target.length()

	if dist > attack_range:
		var dir := to_target.normalized()
		# 2:1 Isometric Y-axis scaling
		velocity = Vector2(dir.x, dir.y * 0.5) * move_speed
		move_and_slide()
		if absf(dir.x) > 0.1:
			sprite.flip_h = dir.x < 0.0
		sprite.rotation = sin(Time.get_ticks_msec() * 0.015) * 0.08
	else:
		velocity = Vector2.ZERO
		sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 10.0)
		if attack_cooldown.is_stopped():
			attack_cooldown.start()
			if target.has_method("take_damage"):
				target.take_damage(damage)

func take_damage(amount: float) -> bool:
	hp -= amount
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.95, 0.75))
	
	if hp <= 0.0:
		enemy_died.emit(global_position, chip_reward)
		queue_free()
		return true
	
	sprite.modulate = Color(2.0, 2.0, 2.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.08)
	return false

func _find_nearest_unit() -> Node2D:
	var nearest: Node2D = null
	var best_dist := INF
	for unit in get_tree().get_nodes_in_group("player_units"):
		var d := global_position.distance_to(unit.global_position)
		if d < best_dist:
			best_dist = d
			nearest = unit
	return nearest
