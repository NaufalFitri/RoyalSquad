class_name BaseEnemy
extends CharacterBody2D

signal enemy_died(drop_pos: Vector2, chip_value: int)

enum EnemyType { GOBLIN, SKELETON_KNIGHT }

@export var tex_goblin: Texture2D = preload("res://assets/sprites/enemies/goblin.png")
@export var tex_skeleton: Texture2D = preload("res://assets/sprites/enemies/skeleton_knight.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_cooldown: Timer = $AttackCooldown
# 1. Add member variable at top of BaseEnemy.gd:
var _hp_bar: PixelHealthBar

var enemy_type: EnemyType = EnemyType.GOBLIN
var max_hp: float = 45.0
var hp: float = 45.0
var move_speed: float = 55.0
var damage: float = 10.0
var attack_range: float = 26.0
var chip_reward: int = 5

func _ready() -> void:
	add_to_group("enemies")
	_hp_bar = PixelHealthBar.new()
	_hp_bar.is_enemy = true
	_hp_bar.position = Vector2(0.0, -18.0)
	add_child(_hp_bar)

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
	if _hp_bar:
		var top_y := -16.0
		if sprite and sprite.texture:
			var tex_h := sprite.texture.get_height() * absf(sprite.scale.y)
			top_y = sprite.position.y - (tex_h * 0.5 if sprite.centered else tex_h)
		_hp_bar.position = Vector2(0.0, top_y - 8.0)
		_hp_bar.scale.x = 1.25 if type == EnemyType.SKELETON_KNIGHT else 1.0
		_hp_bar.set_hp(hp, max_hp, true)

func _get_separation_force(group_name: String, min_dist: float = 22.0) -> Vector2:
	var push := Vector2.ZERO
	for other in get_tree().get_nodes_in_group(group_name):
		if other == self or not is_instance_valid(other):
			continue
		var diff: Vector2 = global_position - other.global_position
		var d := diff.length()
		if d > 0.01 and d < min_dist:
			push += diff.normalized() * ((min_dist - d) / min_dist)
	return push

func _physics_process(delta: float) -> void:
	var target := _find_nearest_unit()
	if not target:
		return

	var to_target := target.global_position - global_position
	var dist := to_target.length()

	if dist > attack_range:
		var dir := (to_target.normalized() + _get_separation_force("enemies", 18.0) * 0.7).normalized()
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
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.95, 0.75))
	
	if hp <= 0.0:
		AudioManager.play("enemy_die", 0.14, -4.0)
		if chip_reward > 0:
			AudioManager.play("coin_pickup", 0.06, -6.0)
		FloatingText.spawn(get_parent(), global_position, "VANQUISHED", Color(1.0, 0.85, 0.4), true)
		enemy_died.emit(global_position, chip_reward)
		queue_free()
		return true
	
	AudioManager.play("hit_normal", 0.16, -7.0)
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
