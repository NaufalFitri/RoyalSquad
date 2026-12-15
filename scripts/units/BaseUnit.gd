class_name BaseUnit
extends CharacterBody2D

signal unit_died

# Assign your 4 PixelLab unit sprites in the Inspector (or preload paths below)
@export var tex_spade: Texture2D = preload("res://assets/sprites/units/dragon.png")
@export var tex_heart: Texture2D = preload("res://assets/sprites/units/phoenix.png")
@export var tex_club: Texture2D = preload("res://assets/sprites/units/golem.png")
@export var tex_diamond: Texture2D = preload("res://assets/sprites/units/elf.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var ai_controller: Node = $AIController2D

var card_data: CardData
var slot_index: int = 0
var max_hp: float = 100.0
var hp: float = 100.0
var move_speed: float = 95.0
var attack_damage: float = 18.0
var attack_range: float = 70.0
var hive_link_active: bool = false

# Action inputs set by UnitAIController2D (5 Hz decision loop)
var desired_move_dir: Vector2 = Vector2.ZERO
var dash_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("player_units")
	attack_timer.timeout.connect(_on_attack_timer_timeout)

func setup_from_card(data: CardData, assigned_slot: int) -> void:
	card_data = data
	slot_index = assigned_slot
	
	# Scale base stats by Rank (2..14) and Evolution Tier (from Poker Merges)
	var rank_mult := 1.0 + (data.rank - 2) * 0.06
	var tier_mult := 1.0 + (data.evolution_tier - 1) * 0.45
	
	match data.suit:
		CardData.Suit.SPADE: # Assassin (Shadow Wyvern)
			sprite.texture = tex_spade
			max_hp = 85.0 * rank_mult * tier_mult
			move_speed = 125.0
			attack_damage = 24.0 * rank_mult * tier_mult
			attack_range = 42.0
			attack_timer.wait_time = 0.55
		CardData.Suit.HEART: # Medic (Golden Phoenix)
			sprite.texture = tex_heart
			max_hp = 90.0 * rank_mult * tier_mult
			move_speed = 105.0
			attack_damage = 14.0 * rank_mult * tier_mult # Also heals allies!
			attack_range = 85.0
			attack_timer.wait_time = 0.75
		CardData.Suit.CLUB: # Bruiser (Stone Golem)
			sprite.texture = tex_club
			max_hp = 165.0 * rank_mult * tier_mult
			move_speed = 75.0
			attack_damage = 22.0 * rank_mult * tier_mult
			attack_range = 38.0
			attack_timer.wait_time = 0.9
		CardData.Suit.DIAMOND: # Marksman (Arcane Archer)
			sprite.texture = tex_diamond
			max_hp = 80.0 * rank_mult * tier_mult
			move_speed = 95.0
			attack_damage = 26.0 * rank_mult * tier_mult
			attack_range = 140.0
			attack_timer.wait_time = 0.85
	
	hp = max_hp
	scale = Vector2.ONE * (1.0 + (data.evolution_tier - 1) * 0.15)
	if ai_controller and ai_controller.has_method("set_suit"):
		ai_controller.set_suit(data.suit)

func activate_squad_awakening(hand_type: int) -> void:
	hive_link_active = true
	attack_damage *= 1.35
	hp = max_hp
	sprite.modulate = Color(1.3, 1.2, 0.7) # Golden awakened aura

func _physics_process(delta: float) -> void:
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	
	# 2:1 Isometric movement scaling (Y axis moves at 0.5x screen speed)
	var iso_velocity := Vector2(desired_move_dir.x, desired_move_dir.y * 0.5) * move_speed
	velocity = iso_velocity
	move_and_slide()
	
	# Flip sprite horizontally based on movement direction (saves PixelLab rotations!)
	if absf(desired_move_dir.x) > 0.1:
		sprite.flip_h = desired_move_dir.x < 0.0
	
	# Procedural walk wobble juice
	if velocity.length() > 5.0:
		sprite.rotation = sin(Time.get_ticks_msec() * 0.015) * 0.07
	else:
		sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 10.0)

func trigger_dash() -> void:
	if dash_cooldown > 0.0 or desired_move_dir == Vector2.ZERO:
		return
	dash_cooldown = 2.2
	var dash_offset := Vector2(desired_move_dir.x, desired_move_dir.y * 0.5).normalized() * 38.0
	var tween := create_tween()
	tween.tween_property(self, "global_position", global_position + dash_offset, 0.12)

func _on_attack_timer_timeout() -> void:
	# Heart Suit prioritizes healing injured allies before attacking enemies
	if card_data and card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self and injured.hp < injured.max_hp:
			injured.heal(attack_damage * 1.2)
			_flash_attack_lunge(injured.global_position, Color(0.4, 1.0, 0.6))
			if ai_controller and ai_controller.has_method("reward_heal"):
				ai_controller.reward_heal()
			return

	var target := _find_nearest_enemy()
	if target and global_position.distance_to(target.global_position) <= attack_range:
		_flash_attack_lunge(target.global_position, Color.WHITE)
		if target.has_method("take_damage"):
			var killed: bool = target.take_damage(attack_damage)
			if killed and ai_controller and ai_controller.has_method("reward_kill"):
				ai_controller.reward_kill()

func take_damage(amount: float) -> bool:
	hp -= amount
	if ai_controller and ai_controller.has_method("reward_damage"):
		ai_controller.reward_damage(amount / max_hp)
	
	if hp <= 0.0:
		unit_died.emit()
		queue_free()
		return true
	
	# Synchronous red hit flash via Tween
	var base_color := Color(1.3, 1.2, 0.7) if hive_link_active else Color.WHITE
	sprite.modulate = Color(1.8, 0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", base_color, 0.08)
	return false

func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)

func _flash_attack_lunge(target_pos: Vector2, tint: Color) -> void:
	var dir := (target_pos - global_position).normalized()
	var tween := create_tween()
	tween.tween_property(sprite, "position", dir * 6.0, 0.06)
	tween.tween_property(sprite, "position", Vector2.ZERO, 0.08)

func _find_nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best_dist := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var d := global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			nearest = enemy
	return nearest

func _find_lowest_hp_ally() -> BaseUnit:
	var best_ally: BaseUnit = null
	var lowest_ratio: float = 1.0
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and node != self:
			var ally := node as BaseUnit
			var ratio: float = ally.hp / maxf(1.0, ally.max_hp)
			if ratio < lowest_ratio:
				lowest_ratio = ratio
				best_ally = ally
	return best_ally
