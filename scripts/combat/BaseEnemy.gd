class_name BaseEnemy
extends CharacterBody2D

signal enemy_died(drop_pos: Vector2, chip_value: int)

enum EnemyType { GOBLIN, SKELETON_KNIGHT, GOBLIN_GOLEM }

# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0

const GOBLIN_WALK_SHEET := preload("res://assets/sprites/enemies/goblin_walk_sheet.png")
const SKELETON_WALK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_walk_sheet.png")
const GOBLIN_GOLEM_WALK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_walk_sheet.png")
const GOBLIN_ATTACK_SHEET := preload("res://assets/sprites/enemies/goblin_attack_sheet.png")
const SKELETON_ATTACK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_attack_sheet.png")
const GOBLIN_GOLEM_ATTACK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_attack_sheet.png")

@export var tex_goblin: Texture2D = preload("res://assets/sprites/enemies/goblin.png")
@export var tex_skeleton: Texture2D = preload("res://assets/sprites/enemies/skeleton_knight.png")
@export var tex_goblin_golem: Texture2D = preload("res://assets/sprites/enemies/EnemyGolem.png")

const ATTACK_SYNC_META_PATH: String = "res://assets/sprites/attack_sync_meta.json"
static var _attack_sync_cache: Dictionary = {}

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_cooldown: Timer = $AttackCooldown
# 1. Add member variable at top of BaseEnemy.gd:
var _hp_bar: PixelHealthBar
var _anim_sprite: AnimatedSprite2D
var _is_attacking_anim: bool = false
var _attack_anim_timer: float = 0.0
var _attack_strike_delay: float = 0.25
var _attack_duration: float = 0.48
var _attack_hit_tween: Tween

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
	scale = Vector2.ONE * ARENA_ACTOR_SCALE
	var walk_sheet: Texture2D
	var attack_sheet: Texture2D
	var walk_fps: float = 10.0
	match type:
		EnemyType.GOBLIN:
			sprite.texture = tex_goblin
			walk_sheet = GOBLIN_WALK_SHEET
			attack_sheet = GOBLIN_ATTACK_SHEET
			walk_fps = 12.0
			max_hp = 40.0 * wave_scale
			move_speed = 65.0
			damage = 8.0 * wave_scale
			attack_range = 26.0
			chip_reward = 5
		EnemyType.SKELETON_KNIGHT:
			sprite.texture = tex_skeleton
			walk_sheet = SKELETON_WALK_SHEET
			attack_sheet = SKELETON_ATTACK_SHEET
			walk_fps = 9.5
			max_hp = 110.0 * wave_scale
			move_speed = 38.0
			damage = 18.0 * wave_scale
			attack_range = 26.0
			chip_reward = 12
		EnemyType.GOBLIN_GOLEM:
			sprite.texture = tex_goblin_golem
			walk_sheet = GOBLIN_GOLEM_WALK_SHEET
			attack_sheet = GOBLIN_GOLEM_ATTACK_SHEET
			walk_fps = 8.5
			max_hp = 155.0 * wave_scale
			move_speed = 32.0
			damage = 22.0 * wave_scale
			attack_range = 30.0
			chip_reward = 16
	_setup_animations(walk_sheet, attack_sheet, walk_fps)
	hp = max_hp
	if type == EnemyType.SKELETON_KNIGHT:
		AudioManager.play("zombie_groan", 0.12, -11.0)
	elif randf() < 0.45:
		AudioManager.play("creature_cry", 0.12, -11.0)
	if _hp_bar:
		var top_y := -16.0
		if sprite and sprite.texture:
			var tex_h := sprite.texture.get_height() * absf(sprite.scale.y)
			top_y = sprite.position.y - (tex_h * 0.5 if sprite.centered else tex_h)
		_hp_bar.position = Vector2(0.0, top_y - 8.0)
		if type == EnemyType.GOBLIN_GOLEM:
			_hp_bar.scale.x = 1.35
		elif type == EnemyType.SKELETON_KNIGHT:
			_hp_bar.scale.x = 1.25
		else:
			_hp_bar.scale.x = 1.0
		_hp_bar.set_hp(hp, max_hp, true)

func _setup_animations(walk_sheet: Texture2D, attack_sheet: Texture2D, walk_fps: float) -> void:
	if walk_sheet == null and attack_sheet == null:
		return
	var sf := SpriteFrames.new()
	if walk_sheet != null:
		_add_sheet_anim(sf, "walk", walk_sheet, 3, 3, 9, walk_fps, true)
	if attack_sheet != null:
		var slug: String = {
			EnemyType.GOBLIN: "goblin",
			EnemyType.SKELETON_KNIGHT: "skeleton_knight",
			EnemyType.GOBLIN_GOLEM: "enemy_golem",
		}.get(enemy_type, "goblin")
		var meta: Dictionary = _get_attack_sync_meta(slug)
		var frame_count: int = clampi(int(meta.get("count", 9)), 2, 9)
		var strike_frame: int = clampi(int(meta.get("strike", 4)), 1, frame_count - 1)
		var atk_fps: float = 16.0
		_attack_duration = float(frame_count) / atk_fps
		_attack_strike_delay = float(strike_frame) / atk_fps
		_add_sheet_anim(sf, "attack", attack_sheet, 9, 1, frame_count, atk_fps, false)
	if _anim_sprite == null:
		_anim_sprite = AnimatedSprite2D.new()
		_anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_anim_sprite.position = sprite.position
		_anim_sprite.offset = sprite.offset
		_anim_sprite.scale = sprite.scale
		_anim_sprite.animation_finished.connect(_on_anim_finished)
		add_child(_anim_sprite)
	_is_attacking_anim = false
	_anim_sprite.sprite_frames = sf
	_anim_sprite.visible = true
	if sf.has_animation("walk"):
		_anim_sprite.play("walk")
	sprite.visible = false


static func _get_attack_sync_meta(key: String) -> Dictionary:
	if _attack_sync_cache.is_empty() and FileAccess.file_exists(ATTACK_SYNC_META_PATH):
		var raw := FileAccess.get_file_as_string(ATTACK_SYNC_META_PATH)
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) == TYPE_DICTIONARY:
			_attack_sync_cache = parsed
	return _attack_sync_cache.get(key, {})


func _add_sheet_anim(sf: SpriteFrames, anim_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, should_loop)
	var frame_w := int(sheet.get_width() / hframes)
	var frame_h := int(sheet.get_height() / vframes)
	for i in range(frame_count):
		var col := i % hframes
		var row := int(i / hframes)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
		sf.add_frame(anim_name, atlas)


func _on_anim_finished() -> void:
	if _anim_sprite != null and _anim_sprite.animation == "attack":
		_is_attacking_anim = false
		_attack_anim_timer = 0.0
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation("walk"):
			_anim_sprite.play("walk")
			if velocity.length() < 1.0:
				_anim_sprite.pause()
				_anim_sprite.frame = 0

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
	if _is_attacking_anim:
		_attack_anim_timer -= delta
		if _attack_anim_timer <= 0.0:
			_is_attacking_anim = false
		else:
			velocity = Vector2.ZERO
			sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 12.0)
			if _anim_sprite:
				_anim_sprite.rotation = sprite.rotation
			return

	var target := _find_nearest_unit()
	if not target:
		return

	var to_target := target.global_position - global_position
	var dist := to_target.length()
	var eff_range := _effective_attack_range_for(target)

	if dist > eff_range:
		var dir := (to_target.normalized() + _get_separation_force("enemies", 18.0) * 0.7).normalized()
		# 2:1 Isometric Y-axis scaling
		velocity = Vector2(dir.x, dir.y * 0.5) * move_speed
		move_and_slide()
		if absf(dir.x) > 0.1:
			var flipped := dir.x < 0.0
			sprite.flip_h = flipped
			if _anim_sprite:
				_anim_sprite.flip_h = flipped
		var walk_rot := sin(Time.get_ticks_msec() * 0.015) * 0.08
		sprite.rotation = walk_rot
		if _anim_sprite:
			_anim_sprite.rotation = walk_rot
			if _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("walk"):
				if not _anim_sprite.is_playing() or _anim_sprite.animation != "walk":
					_anim_sprite.play("walk")
	else:
		velocity = Vector2.ZERO
		sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 10.0)
		if _anim_sprite:
			_anim_sprite.rotation = sprite.rotation
			if _anim_sprite.is_playing() and _anim_sprite.animation == "walk":
				_anim_sprite.stop()
				_anim_sprite.frame = 0
		if attack_cooldown.is_stopped():
			attack_cooldown.start()
			if absf(to_target.x) > 1.0:
				var flipped_atk := to_target.x < 0.0
				sprite.flip_h = flipped_atk
				if _anim_sprite:
					_anim_sprite.flip_h = flipped_atk
			if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("attack"):
				_is_attacking_anim = true
				_attack_anim_timer = _attack_duration + 0.08
				_anim_sprite.frame = 0
				_anim_sprite.play("attack")
				if _attack_hit_tween and _attack_hit_tween.is_valid():
					_attack_hit_tween.kill()
				_attack_hit_tween = create_tween()
				_attack_hit_tween.tween_interval(_attack_strike_delay)
				_attack_hit_tween.tween_callback(_apply_synced_enemy_strike.bind(target.get_instance_id()))
			elif target.has_method("take_damage"):
				target.take_damage(damage)


func _effective_attack_range_for(target: Node2D, grace: float = 0.0) -> float:
	var r := attack_range + grace
	if target != null and is_instance_valid(target) and target.has_method("get_edge_inset"):
		r += float(target.get_edge_inset(global_position))
	return r

func _apply_synced_enemy_strike(target_id: int) -> void:
	if hp <= 0.0:
		return
	var strike_target: Node2D = instance_from_id(target_id) as Node2D if is_instance_id_valid(target_id) else null
	if strike_target == null or not is_instance_valid(strike_target) or strike_target.get("is_dead") == true or global_position.distance_to(strike_target.global_position) > _effective_attack_range_for(strike_target, 26.0):
		strike_target = _find_nearest_unit()
	if strike_target != null and is_instance_valid(strike_target) and global_position.distance_to(strike_target.global_position) <= _effective_attack_range_for(strike_target, 26.0):
		if strike_target.has_method("take_damage"):
			strike_target.take_damage(damage)

func take_damage(amount: float) -> bool:
	hp -= amount
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.95, 0.75))
	
	if hp <= 0.0:
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		if enemy_type == EnemyType.GOBLIN_GOLEM:
			AudioManager.play("explosion_med", 0.10, -5.0)
			AudioManager.play("creature_cry", 0.12, -8.0)
		elif enemy_type == EnemyType.SKELETON_KNIGHT:
			AudioManager.play("zombie_groan", 0.12, -6.0)
			AudioManager.play("enemy_die", 0.14, -5.0)
		else:
			AudioManager.play("enemy_die", 0.14, -4.0)
		if chip_reward > 0:
			AudioManager.play("coins_clink" if chip_reward >= 10 else "coin_pickup", 0.06, -6.0)
		FloatingText.spawn(get_parent(), global_position, "VANQUISHED", Color(1.0, 0.85, 0.4), true)
		enemy_died.emit(global_position, chip_reward)
		queue_free()
		return true
	
	match enemy_type:
		EnemyType.SKELETON_KNIGHT:
			AudioManager.play("shield_metal", 0.14, -7.0)
		EnemyType.GOBLIN_GOLEM:
			AudioManager.play("rock_impact", 0.14, -7.0)
		_:
			AudioManager.play("hit_melee", 0.16, -7.0)
	sprite.modulate = Color(2.0, 2.0, 2.0)
	if _anim_sprite:
		_anim_sprite.modulate = Color(2.0, 2.0, 2.0)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.08)
	if _anim_sprite:
		tween.tween_property(_anim_sprite, "modulate", Color.WHITE, 0.08)
	return false

func _find_nearest_unit() -> Node2D:
	var nearest: Node2D = null
	var best_dist := INF
	for unit in get_tree().get_nodes_in_group("player_units"):
		if unit.get("stationed_on_tower") == true:
			continue
		var d := global_position.distance_to(unit.global_position)
		if d < best_dist:
			best_dist = d
			nearest = unit
	for tower_node in get_tree().get_nodes_in_group("tower"):
		var td := global_position.distance_to(tower_node.global_position)
		if tower_node.has_method("get_edge_inset"):
			td = maxf(0.0, td - float(tower_node.get_edge_inset(global_position)))
		if td < best_dist:
			best_dist = td
			nearest = tower_node as Node2D
	return nearest
