class_name BaseEnemy
extends CharacterBody2D

signal enemy_died(drop_pos: Vector2, chip_value: int)

enum EnemyType {
	GOBLIN,
	SKELETON_KNIGHT,
	GOBLIN_GOLEM,
	ELITE_DREAD_KNIGHT,
	BOSS_OVERLORD,
	ELITE_GOBLIN_WARBOSS,
	ELITE_SIEGE_OGRE,
	BOSS_NECROMANCER,
	BOSS_ARCHMAGE,
	BOSS_BLOOD_LORD,
	BOSS_FROST_COLOSSUS,
	SKELETON_CROSSBOW,
	BOSS_VOID_ARBALEST,
}

# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0

const GOBLIN_WALK_SHEET := preload("res://assets/sprites/enemies/goblin_walk_sheet.png")
const SKELETON_WALK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_walk_sheet.png")
const GOBLIN_GOLEM_WALK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_walk_sheet.png")
const ELITE_KNIGHT_WALK_SHEET := preload("res://assets/sprites/enemies/elite_knight_walk_sheet.png")
const ELITE_GOBLIN_WALK_SHEET := preload("res://assets/sprites/enemies/elite_goblin_warboss_walk_sheet.png")
const ELITE_OGRE_WALK_SHEET := preload("res://assets/sprites/enemies/elite_siege_ogre_walk_sheet.png")
const BOSS_OVERLORD_WALK_SHEET := preload("res://assets/sprites/enemies/boss_overlord_walk_sheet.png")
const BOSS_NECROMANCER_WALK_SHEET := preload("res://assets/sprites/enemies/boss_necromancer_walk_sheet.png")
const BOSS_ARCHMAGE_WALK_SHEET := preload("res://assets/sprites/enemies/boss_archmage_walk_sheet.png")
const BOSS_BLOOD_LORD_WALK_SHEET := preload("res://assets/sprites/enemies/boss_blood_lord_walk_sheet.png")
const BOSS_FROST_COLOSSUS_WALK_SHEET := preload("res://assets/sprites/enemies/boss_frost_colossus_walk_sheet.png")
const SKELETON_CROSSBOW_WALK_SHEET := preload("res://assets/sprites/enemies/skeleton_crossbow_walk_sheet.png")
const BOSS_VOID_ARBALEST_WALK_SHEET := preload("res://assets/sprites/enemies/boss_void_arbalest_walk_sheet.png")
const GOBLIN_ATTACK_SHEET := preload("res://assets/sprites/enemies/goblin_attack_sheet.png")
const SKELETON_ATTACK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_attack_sheet.png")
const GOBLIN_GOLEM_ATTACK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_attack_sheet.png")
const ELITE_KNIGHT_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_knight_attack_sheet.png")
const ELITE_GOBLIN_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_goblin_warboss_attack_sheet.png")
const ELITE_OGRE_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_siege_ogre_attack_sheet.png")
const BOSS_OVERLORD_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_overlord_attack_sheet.png")
const BOSS_OVERLORD_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_overlord_skill_sheet.png")
const BOSS_NECROMANCER_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_necromancer_attack_sheet.png")
const BOSS_NECROMANCER_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_necromancer_skill_sheet.png")
const BOSS_ARCHMAGE_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_archmage_attack_sheet.png")
const BOSS_ARCHMAGE_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_archmage_skill_sheet.png")
const BOSS_BLOOD_LORD_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_blood_lord_attack_sheet.png")
const BOSS_BLOOD_LORD_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_blood_lord_skill_sheet.png")
const BOSS_FROST_COLOSSUS_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_frost_colossus_attack_sheet.png")
const BOSS_FROST_COLOSSUS_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_frost_colossus_skill_sheet.png")
const SKELETON_CROSSBOW_ATTACK_SHEET := preload("res://assets/sprites/enemies/skeleton_crossbow_attack_sheet.png")
const BOSS_VOID_ARBALEST_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_void_arbalest_attack_sheet.png")
const BOSS_VOID_ARBALEST_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_void_arbalest_skill_sheet.png")
const VFX_BOSS_ABYSSAL_NOVA := preload("res://assets/sprites/vfx/vfx_boss_abyssal_nova.png")
const VFX_BOSS_MAGIC_SIGIL := preload("res://assets/sprites/vfx/vfx_kingdom_astral_sigil.png")
const VFX_BOSS_ORB := preload("res://assets/sprites/vfx/projectile_orb_vfx.png")
const ENEMY_DEATH_SMOKE_SHEET := preload("res://assets/sprites/vfx/enemy_death_smoke.png")

@export var tex_goblin: Texture2D = preload("res://assets/sprites/enemies/goblin.png")
@export var tex_skeleton: Texture2D = preload("res://assets/sprites/enemies/skeleton_knight.png")
@export var tex_goblin_golem: Texture2D = preload("res://assets/sprites/enemies/EnemyGolem.png")
@export var tex_elite_knight: Texture2D = preload("res://assets/sprites/enemies/elite_knight.png")
@export var tex_elite_goblin_warboss: Texture2D = preload("res://assets/sprites/enemies/elite_goblin_warboss.png")
@export var tex_elite_siege_ogre: Texture2D = preload("res://assets/sprites/enemies/elite_siege_ogre.png")
@export var tex_boss_overlord: Texture2D = preload("res://assets/sprites/enemies/boss_overlord.png")
@export var tex_boss_necromancer: Texture2D = preload("res://assets/sprites/enemies/boss_necromancer.png")
@export var tex_boss_archmage: Texture2D = preload("res://assets/sprites/enemies/boss_archmage.png")
@export var tex_boss_blood_lord: Texture2D = preload("res://assets/sprites/enemies/boss_blood_lord.png")
@export var tex_boss_frost_colossus: Texture2D = preload("res://assets/sprites/enemies/boss_frost_colossus.png")
@export var tex_skeleton_crossbow: Texture2D = preload("res://assets/sprites/enemies/skeleton_crossbow.png")
@export var tex_boss_void_arbalest: Texture2D = preload("res://assets/sprites/enemies/boss_void_arbalest.png")

const ATTACK_SYNC_META_PATH: String = "res://assets/sprites/attack_sync_meta.json"
static var _attack_sync_cache: Dictionary = {}
static var _enemy_sf_cache: Dictionary = {}
static var _enemy_timing_cache: Dictionary = {}
static var _death_smoke_frames: SpriteFrames = null
static var _boss_nova_frames: SpriteFrames = null
static var _boss_magic_sigil_frames: SpriteFrames = null
static var _boss_orb_frames: SpriteFrames = null
static var _prewarmed: bool = false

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

var _shadow_poly: Polygon2D
var _shadow_foot_offset: Vector2 = Vector2(-3.0, 10.0)
var _shadow_frame_foot_ys: Array[float] = []
var _shadow_rx: float = 13.0
static var _enemy_foot_cache: Dictionary = {}
var _cached_ws: Node = null
var _cached_map: Node = null

var enemy_type: EnemyType = EnemyType.GOBLIN
var max_hp: float = 45.0
var hp: float = 45.0
var move_speed: float = 55.0
var damage: float = 10.0
var attack_range: float = 26.0
var chip_reward: int = 5
var _slow_timer: float = 0.0
var _slow_factor: float = 1.0
var _freeze_timer: float = 0.0
var _vuln_timer: float = 0.0
var _vuln_mult: float = 1.0
var _taunt_timer: float = 0.0
var _taunt_target: Node2D = null
var _dot_timer: float = 0.0
var _dot_dps: float = 0.0
var _dot_tick_acc: float = 0.0
var _dot_tint: Color = Color(0.85, 0.45, 1.0)
var _slam_counter: int = 0
var _is_telegraphing: bool = false
var _boss_skill_cooldown: float = 2.0
var last_damage_taken: float = 0.0
var has_entered_frame: bool = false
var target_gate_id: String = ""
var target_branch_index: int = 0
var approach_waypoints: Array[Vector2] = []
var _waypoint_index: int = 0
var _bridge_outer_pos: Vector2 = Vector2.ZERO
var _gate_anchor_pos: Vector2 = Vector2.ZERO
var _bridge_cross_started: bool = false
var _prop_slide_sign: float = 1.0
var _stuck_check_timer: float = 0.0
var _stuck_last_pos: Vector2 = Vector2.ZERO
var _unstick_timer: float = 0.0
var _unstick_dir: Vector2 = Vector2.ZERO
var _cached_target_unit: Node2D = null
var _cached_target_frame: int = -10
var _nav_cached_dir: Vector2 = Vector2.ZERO
var _nav_cached_time: float = -10.0
var _nav_cached_goal: Vector2 = Vector2.ZERO

func _ready() -> void:
	add_to_group("enemies")
	_prop_slide_sign = 1.0 if (get_instance_id() % 2 == 0) else -1.0
	_setup_ground_shadow()
	_hp_bar = PixelHealthBar.new()
	_hp_bar.is_enemy = true
	_hp_bar.position = Vector2(0.0, -18.0)
	add_child(_hp_bar)


func _setup_ground_shadow() -> void:
	if _shadow_poly != null and is_instance_valid(_shadow_poly):
		return
	_shadow_poly = Polygon2D.new()
	_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.50)
	_shadow_poly.z_index = -1
	_rebuild_shadow_shape(14.5)
	_shadow_poly.position = _shadow_foot_offset
	add_child(_shadow_poly)


func _rebuild_shadow_shape(rx: float) -> void:
	if _shadow_poly == null:
		return
	_shadow_rx = rx
	var ry := rx * 0.44
	var pts := PackedVector2Array()
	for i in range(18):
		var a := (TAU / 18.0) * i
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	_shadow_poly.polygon = pts


static func _measure_sheet_foot_metrics(sheet: Texture2D, hframes: int, vframes: int, frame_count: int, sprite_offset: Vector2) -> Dictionary:
	if sheet == null:
		return { "foot_cx": -3.0, "foot_y": 10.0, "head_y": -20.0, "span": 26.0, "frame_ys": [] }
	var key := "%s_%d_%d_%d_%d" % [sheet.resource_path, hframes, vframes, frame_count, int(round(sprite_offset.y))]
	if _enemy_foot_cache.has(key):
		return _enemy_foot_cache[key]
	var img: Image = sheet.get_image()
	if img == null:
		return { "foot_cx": -3.0, "foot_y": 10.0, "head_y": -20.0, "span": 26.0, "frame_ys": [] }
	if img.is_compressed():
		img.decompress()
	var fw := maxi(1, int(img.get_width() / maxi(1, hframes)))
	var fh := maxi(1, int(img.get_height() / maxi(1, vframes)))
	var frame_ys: Array[float] = []
	var min_top := fh
	var sum_x := 0.0
	var count_x := 0
	var sum_span := 0.0
	var span_frames := 0
	var total := clampi(frame_count, 1, hframes * vframes)
	for idx in range(total):
		var col := idx % hframes
		var row := int(idx / hframes)
		var ox := col * fw
		var oy := row * fh
		var frame_bot := -1
		for y in range(fh - 1, -1, -1):
			var row_has := false
			for x in range(fw):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					row_has = true
					break
			if row_has:
				frame_bot = y
				break
		if frame_bot < 0:
			frame_ys.append(10.0)
			continue
		# Tuck shadow ~3.5px up behind boot soles so enemies look firmly planted on the ground.
		var fy := float(frame_bot + 1) - float(fh) * 0.5 + sprite_offset.y - 3.5
		frame_ys.append(fy)
		for y in range(frame_bot + 1):
			var top_has := false
			for x in range(fw):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					top_has = true
					break
			if top_has:
				min_top = mini(min_top, y)
				break
		var f_min_x := fw
		var f_max_x := -1
		var start_y := maxi(0, frame_bot - 5)
		for y in range(start_y, frame_bot + 1):
			for x in range(0, fw, 2):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					sum_x += float(x)
					count_x += 1
					f_min_x = mini(f_min_x, x)
					f_max_x = maxi(f_max_x, x)
		if f_max_x >= f_min_x:
			sum_span += float(f_max_x - f_min_x + 1)
			span_frames += 1
	var foot_y := frame_ys[0] if not frame_ys.is_empty() else 10.0
	var head_y := (float(min_top) - float(fh) * 0.5 + sprite_offset.y) if min_top < fh else -20.0
	var foot_cx := ((sum_x / float(count_x)) - float(fw) * 0.5) if count_x > 0 else -3.0
	var span := (sum_span / float(span_frames)) if span_frames > 0 else 26.0
	var result := { "foot_cx": foot_cx, "foot_y": foot_y, "head_y": head_y, "span": span, "frame_ys": frame_ys }
	_enemy_foot_cache[key] = result
	return result


func _sync_shadow_position() -> void:
	if _shadow_poly == null or not is_instance_valid(_shadow_poly):
		return
	var flipped := _anim_sprite.flip_h if (_anim_sprite != null and is_instance_valid(_anim_sprite) and _anim_sprite.visible) else (sprite.flip_h if sprite else false)
	var fy := _shadow_foot_offset.y
	if _anim_sprite != null and is_instance_valid(_anim_sprite) and _anim_sprite.visible and _anim_sprite.animation == "walk":
		var fidx := _anim_sprite.frame
		if fidx >= 0 and fidx < _shadow_frame_foot_ys.size():
			fy = _shadow_frame_foot_ys[fidx]
	_shadow_poly.position = Vector2(-_shadow_foot_offset.x if flipped else _shadow_foot_offset.x, fy)

static func _is_elite_type(t: EnemyType) -> bool:
	return t == EnemyType.ELITE_DREAD_KNIGHT or t == EnemyType.ELITE_GOBLIN_WARBOSS or t == EnemyType.ELITE_SIEGE_OGRE


static func _is_boss_type(t: EnemyType) -> bool:
	return (
		t == EnemyType.BOSS_OVERLORD
		or t == EnemyType.BOSS_NECROMANCER
		or t == EnemyType.BOSS_ARCHMAGE
		or t == EnemyType.BOSS_BLOOD_LORD
		or t == EnemyType.BOSS_FROST_COLOSSUS
		or t == EnemyType.BOSS_VOID_ARBALEST
	)


static func _is_ranged_boss_type(t: EnemyType) -> bool:
	return t == EnemyType.BOSS_NECROMANCER or t == EnemyType.BOSS_ARCHMAGE or t == EnemyType.BOSS_VOID_ARBALEST


static func _is_ranged_enemy_type(t: EnemyType) -> bool:
	return t == EnemyType.SKELETON_CROSSBOW or _is_ranged_boss_type(t)


static func get_boss_display_name(t: EnemyType) -> String:
	match t:
		EnemyType.BOSS_NECROMANCER: return "MALAKOR, BONE SUMMONER"
		EnemyType.BOSS_ARCHMAGE: return "VAELEN, CRIMSON ARCHMAGE"
		EnemyType.BOSS_BLOOD_LORD: return "VEXOR, BLOOD SOVEREIGN"
		EnemyType.BOSS_FROST_COLOSSUS: return "KRAEG, FROST COLOSSUS"
		EnemyType.BOSS_VOID_ARBALEST: return "KHALOR, VOID ARBALEST"
		_: return "ABYSSAL OVERLORD"


func setup(type: EnemyType, wave_scale: float = 1.0, boss_cycle: int = 1) -> void:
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
			attack_range = 34.0
			chip_reward = 45
		EnemyType.SKELETON_KNIGHT:
			sprite.texture = tex_skeleton
			walk_sheet = SKELETON_WALK_SHEET
			attack_sheet = SKELETON_ATTACK_SHEET
			walk_fps = 9.5
			max_hp = 110.0 * wave_scale
			move_speed = 38.0
			damage = 18.0 * wave_scale
			attack_range = 34.0
			chip_reward = 95
		EnemyType.GOBLIN_GOLEM:
			sprite.texture = tex_goblin_golem
			walk_sheet = GOBLIN_GOLEM_WALK_SHEET
			attack_sheet = GOBLIN_GOLEM_ATTACK_SHEET
			walk_fps = 8.5
			max_hp = 155.0 * wave_scale
			move_speed = 32.0
			damage = 22.0 * wave_scale
			attack_range = 38.0
			chip_reward = 135
		EnemyType.ELITE_DREAD_KNIGHT:
			sprite.texture = tex_elite_knight
			walk_sheet = ELITE_KNIGHT_WALK_SHEET
			attack_sheet = ELITE_KNIGHT_ATTACK_SHEET
			walk_fps = 9.5
			max_hp = 270.0 * wave_scale
			move_speed = 46.0
			damage = 34.0 * wave_scale
			attack_range = 40.0
			chip_reward = 220
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.12
		EnemyType.ELITE_GOBLIN_WARBOSS:
			sprite.texture = tex_elite_goblin_warboss
			walk_sheet = ELITE_GOBLIN_WALK_SHEET
			attack_sheet = ELITE_GOBLIN_ATTACK_SHEET
			walk_fps = 11.0
			max_hp = 235.0 * wave_scale
			move_speed = 56.0
			damage = 30.0 * wave_scale
			attack_range = 38.0
			chip_reward = 210
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.10
		EnemyType.ELITE_SIEGE_OGRE:
			sprite.texture = tex_elite_siege_ogre
			walk_sheet = ELITE_OGRE_WALK_SHEET
			attack_sheet = ELITE_OGRE_ATTACK_SHEET
			walk_fps = 8.5
			max_hp = 335.0 * wave_scale
			move_speed = 36.0
			damage = 38.0 * wave_scale
			attack_range = 42.0
			chip_reward = 240
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.16
		EnemyType.BOSS_OVERLORD:
			sprite.texture = tex_boss_overlord
			walk_sheet = BOSS_OVERLORD_WALK_SHEET
			attack_sheet = BOSS_OVERLORD_ATTACK_SHEET
			walk_fps = 7.5
			var boss_ramp := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 680.0 * wave_scale * boss_ramp
			move_speed = 36.0
			damage = 33.0 * wave_scale * boss_ramp
			attack_range = 46.0
			chip_reward = 680
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.25
		EnemyType.BOSS_NECROMANCER:
			sprite.texture = tex_boss_necromancer
			walk_sheet = BOSS_NECROMANCER_WALK_SHEET
			attack_sheet = BOSS_NECROMANCER_ATTACK_SHEET
			walk_fps = 7.5
			var boss_ramp_n := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 590.0 * wave_scale * boss_ramp_n
			move_speed = 32.0
			damage = 28.0 * wave_scale * boss_ramp_n
			attack_range = 122.0
			chip_reward = 700
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.22
		EnemyType.BOSS_ARCHMAGE:
			sprite.texture = tex_boss_archmage
			walk_sheet = BOSS_ARCHMAGE_WALK_SHEET
			attack_sheet = BOSS_ARCHMAGE_ATTACK_SHEET
			walk_fps = 7.5
			var boss_ramp_m := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 540.0 * wave_scale * boss_ramp_m
			move_speed = 34.0
			damage = 34.0 * wave_scale * boss_ramp_m
			attack_range = 142.0
			chip_reward = 720
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.22
		EnemyType.BOSS_BLOOD_LORD:
			sprite.texture = tex_boss_blood_lord
			walk_sheet = BOSS_BLOOD_LORD_WALK_SHEET
			attack_sheet = BOSS_BLOOD_LORD_ATTACK_SHEET
			walk_fps = 9.0
			var boss_ramp_b := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 640.0 * wave_scale * boss_ramp_b
			move_speed = 44.0
			damage = 36.0 * wave_scale * boss_ramp_b
			attack_range = 46.0
			chip_reward = 740
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.25
		EnemyType.BOSS_FROST_COLOSSUS:
			sprite.texture = tex_boss_frost_colossus
			walk_sheet = BOSS_FROST_COLOSSUS_WALK_SHEET
			attack_sheet = BOSS_FROST_COLOSSUS_ATTACK_SHEET
			walk_fps = 7.0
			var boss_ramp_f := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 820.0 * wave_scale * boss_ramp_f
			move_speed = 30.0
			damage = 40.0 * wave_scale * boss_ramp_f
			attack_range = 50.0
			chip_reward = 760
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.32
		EnemyType.SKELETON_CROSSBOW:
			sprite.texture = tex_skeleton_crossbow
			walk_sheet = SKELETON_CROSSBOW_WALK_SHEET
			attack_sheet = SKELETON_CROSSBOW_ATTACK_SHEET
			walk_fps = 10.0
			max_hp = 58.0 * wave_scale
			move_speed = 50.0
			damage = 14.0 * wave_scale
			attack_range = 105.0
			chip_reward = 68
		EnemyType.BOSS_VOID_ARBALEST:
			sprite.texture = tex_boss_void_arbalest
			walk_sheet = BOSS_VOID_ARBALEST_WALK_SHEET
			attack_sheet = BOSS_VOID_ARBALEST_ATTACK_SHEET
			walk_fps = 8.0
			var boss_ramp_va := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.28
			max_hp = 610.0 * wave_scale * boss_ramp_va
			move_speed = 34.0
			damage = 31.0 * wave_scale * boss_ramp_va
			attack_range = 132.0
			chip_reward = 750
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.24
	_setup_animations(walk_sheet, attack_sheet, walk_fps)
	var foot_m: Dictionary
	if walk_sheet != null:
		if walk_sheet.get_width() > walk_sheet.get_height() * 2:
			var w_cols := clampi(int(round(float(walk_sheet.get_width()) / maxf(1.0, float(walk_sheet.get_height())))), 1, 16)
			foot_m = _measure_sheet_foot_metrics(walk_sheet, w_cols, 1, w_cols, sprite.offset)
		else:
			foot_m = _measure_sheet_foot_metrics(walk_sheet, 3, 3, 9, sprite.offset)
	else:
		foot_m = _measure_sheet_foot_metrics(sprite.texture, 1, 1, 1, sprite.offset)
	_shadow_foot_offset = Vector2(float(foot_m.get("foot_cx", -3.0)), float(foot_m.get("foot_y", 10.0)))
	_shadow_frame_foot_ys.clear()
	for fy_v in foot_m.get("frame_ys", []):
		_shadow_frame_foot_ys.append(float(fy_v))
	var shadow_rx := clampf(float(foot_m.get("span", 26.0)) * 0.54, 14.0, 22.0)
	if _is_boss_type(type):
		shadow_rx = maxf(shadow_rx, 17.5)
	elif _is_elite_type(type) or type == EnemyType.GOBLIN_GOLEM:
		shadow_rx = maxf(shadow_rx, 15.0)
	_rebuild_shadow_shape(shadow_rx)
	_sync_shadow_position()
	hp = max_hp
	if _is_boss_type(type):
		AudioManager.play("explosion_large", 0.08, -5.0)
	elif type == EnemyType.SKELETON_KNIGHT or type == EnemyType.ELITE_DREAD_KNIGHT:
		AudioManager.play("zombie_groan", 0.12, -11.0)
	elif randf() < 0.45:
		AudioManager.play("creature_cry", 0.12, -11.0)
	if _hp_bar:
		if _is_boss_type(type):
			_hp_bar.scale = Vector2(2.35, 1.35)
		elif _is_elite_type(type):
			_hp_bar.scale = Vector2(1.6, 1.0)
		elif type == EnemyType.GOBLIN_GOLEM:
			_hp_bar.scale = Vector2(1.35, 1.0)
		elif type == EnemyType.SKELETON_KNIGHT or type == EnemyType.SKELETON_CROSSBOW:
			_hp_bar.scale = Vector2(1.25, 1.0)
		else:
			_hp_bar.scale = Vector2.ONE
		var top_y := sprite.position.y + float(foot_m.get("head_y", -20.0)) * absf(sprite.scale.y)
		_hp_bar.position = Vector2(0.0, top_y - (4.0 + 7.0 * _hp_bar.scale.y))
		_hp_bar.set_hp(hp, max_hp, true)

func _setup_animations(walk_sheet: Texture2D, attack_sheet: Texture2D, walk_fps: float) -> void:
	if walk_sheet == null and attack_sheet == null:
		return
	var sf: SpriteFrames = _get_or_build_sprite_frames(enemy_type, walk_sheet, attack_sheet, walk_fps)
	var timing: Dictionary = _enemy_timing_cache.get(enemy_type, {})
	if not timing.is_empty():
		_attack_duration = float(timing["dur"])
		_attack_strike_delay = float(timing["strike"])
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


static func _get_or_build_sprite_frames(type: EnemyType, walk_sheet: Texture2D, attack_sheet: Texture2D, walk_fps: float) -> SpriteFrames:
	if _enemy_sf_cache.has(type):
		return _enemy_sf_cache[type]
	var sf := SpriteFrames.new()
	if walk_sheet != null:
		if walk_sheet.get_width() > walk_sheet.get_height() * 2:
			var w_cols := clampi(int(round(float(walk_sheet.get_width()) / maxf(1.0, float(walk_sheet.get_height())))), 1, 16)
			_add_sheet_anim_static(sf, "walk", walk_sheet, w_cols, 1, w_cols, walk_fps, true)
		else:
			_add_sheet_anim_static(sf, "walk", walk_sheet, 3, 3, 9, walk_fps, true)
	var dur := 0.48
	var strike_d := 0.25
	if attack_sheet != null:
		var slug: String = {
			EnemyType.GOBLIN: "goblin",
			EnemyType.SKELETON_KNIGHT: "skeleton_knight",
			EnemyType.GOBLIN_GOLEM: "enemy_golem",
			EnemyType.ELITE_DREAD_KNIGHT: "elite_knight",
			EnemyType.ELITE_GOBLIN_WARBOSS: "elite_goblin_warboss",
			EnemyType.ELITE_SIEGE_OGRE: "elite_siege_ogre",
			EnemyType.BOSS_OVERLORD: "boss_overlord",
			EnemyType.BOSS_NECROMANCER: "boss_necromancer",
			EnemyType.BOSS_ARCHMAGE: "boss_archmage",
			EnemyType.BOSS_BLOOD_LORD: "boss_blood_lord",
			EnemyType.BOSS_FROST_COLOSSUS: "boss_frost_colossus",
			EnemyType.SKELETON_CROSSBOW: "skeleton_crossbow",
			EnemyType.BOSS_VOID_ARBALEST: "boss_void_arbalest",
		}.get(type, "goblin")
		var meta: Dictionary = _get_attack_sync_meta(slug)
		var atk_cols := clampi(int(round(float(attack_sheet.get_width()) / maxf(1.0, float(attack_sheet.get_height())))), 1, 16)
		var frame_count: int = clampi(int(meta.get("count", atk_cols)), 2, atk_cols)
		var strike_frame: int = clampi(int(meta.get("strike", 4)), 1, frame_count - 1)
		var atk_fps: float = 14.0 if _is_boss_type(type) else 16.0
		dur = float(frame_count) / atk_fps
		strike_d = float(strike_frame) / atk_fps
		_add_sheet_anim_static(sf, "attack", attack_sheet, atk_cols, 1, frame_count, atk_fps, false)
	var skill_sheet: Texture2D = {
		EnemyType.BOSS_OVERLORD: BOSS_OVERLORD_SKILL_SHEET,
		EnemyType.BOSS_NECROMANCER: BOSS_NECROMANCER_SKILL_SHEET,
		EnemyType.BOSS_ARCHMAGE: BOSS_ARCHMAGE_SKILL_SHEET,
		EnemyType.BOSS_BLOOD_LORD: BOSS_BLOOD_LORD_SKILL_SHEET,
		EnemyType.BOSS_FROST_COLOSSUS: BOSS_FROST_COLOSSUS_SKILL_SHEET,
		EnemyType.BOSS_VOID_ARBALEST: BOSS_VOID_ARBALEST_SKILL_SHEET,
	}.get(type, null)
	if skill_sheet != null:
		var sk_cols := clampi(int(round(float(skill_sheet.get_width()) / maxf(1.0, float(skill_sheet.get_height())))), 1, 16)
		_add_sheet_anim_static(sf, "skill", skill_sheet, sk_cols, 1, sk_cols, 12.0, false)
	_enemy_timing_cache[type] = { "dur": dur, "strike": strike_d }
	_enemy_sf_cache[type] = sf
	return sf


static func prewarm_assets() -> void:
	if _prewarmed:
		return
	_prewarmed = true
	var specs := [
		[EnemyType.GOBLIN, GOBLIN_WALK_SHEET, GOBLIN_ATTACK_SHEET, 12.0],
		[EnemyType.SKELETON_KNIGHT, SKELETON_WALK_SHEET, SKELETON_ATTACK_SHEET, 9.5],
		[EnemyType.GOBLIN_GOLEM, GOBLIN_GOLEM_WALK_SHEET, GOBLIN_GOLEM_ATTACK_SHEET, 8.5],
		[EnemyType.ELITE_DREAD_KNIGHT, ELITE_KNIGHT_WALK_SHEET, ELITE_KNIGHT_ATTACK_SHEET, 9.5],
		[EnemyType.ELITE_GOBLIN_WARBOSS, ELITE_GOBLIN_WALK_SHEET, ELITE_GOBLIN_ATTACK_SHEET, 11.0],
		[EnemyType.ELITE_SIEGE_OGRE, ELITE_OGRE_WALK_SHEET, ELITE_OGRE_ATTACK_SHEET, 8.5],
		[EnemyType.BOSS_OVERLORD, BOSS_OVERLORD_WALK_SHEET, BOSS_OVERLORD_ATTACK_SHEET, 7.5],
		[EnemyType.BOSS_NECROMANCER, BOSS_NECROMANCER_WALK_SHEET, BOSS_NECROMANCER_ATTACK_SHEET, 7.5],
		[EnemyType.BOSS_ARCHMAGE, BOSS_ARCHMAGE_WALK_SHEET, BOSS_ARCHMAGE_ATTACK_SHEET, 7.5],
		[EnemyType.BOSS_BLOOD_LORD, BOSS_BLOOD_LORD_WALK_SHEET, BOSS_BLOOD_LORD_ATTACK_SHEET, 9.0],
		[EnemyType.BOSS_FROST_COLOSSUS, BOSS_FROST_COLOSSUS_WALK_SHEET, BOSS_FROST_COLOSSUS_ATTACK_SHEET, 7.0],
		[EnemyType.SKELETON_CROSSBOW, SKELETON_CROSSBOW_WALK_SHEET, SKELETON_CROSSBOW_ATTACK_SHEET, 10.0],
		[EnemyType.BOSS_VOID_ARBALEST, BOSS_VOID_ARBALEST_WALK_SHEET, BOSS_VOID_ARBALEST_ATTACK_SHEET, 8.0],
	]
	for sp in specs:
		var walk_s: Texture2D = sp[1]
		var atk_s: Texture2D = sp[2]
		_get_or_build_sprite_frames(sp[0], walk_s, atk_s, float(sp[3]))
		if walk_s != null:
			if walk_s.get_width() > walk_s.get_height() * 2:
				var w_cols := clampi(int(round(float(walk_s.get_width()) / maxf(1.0, float(walk_s.get_height())))), 1, 16)
				_measure_sheet_foot_metrics(walk_s, w_cols, 1, w_cols, Vector2(0.0, -16.0))
			else:
				_measure_sheet_foot_metrics(walk_s, 3, 3, 9, Vector2(0.0, -16.0))
	if _death_smoke_frames == null and ENEMY_DEATH_SMOKE_SHEET != null:
		var dsf := SpriteFrames.new()
		_add_sheet_anim_static(dsf, "smoke", ENEMY_DEATH_SMOKE_SHEET, 9, 1, 9, 15.0, false)
		_death_smoke_frames = dsf
	if _boss_nova_frames == null and VFX_BOSS_ABYSSAL_NOVA != null:
		var nsf := SpriteFrames.new()
		_add_sheet_anim_static(nsf, "nova", VFX_BOSS_ABYSSAL_NOVA, 6, 6, 32, 18.0, false)
		_boss_nova_frames = nsf


static func _get_attack_sync_meta(key: String) -> Dictionary:
	if _attack_sync_cache.is_empty() and FileAccess.file_exists(ATTACK_SYNC_META_PATH):
		var raw := FileAccess.get_file_as_string(ATTACK_SYNC_META_PATH)
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) == TYPE_DICTIONARY:
			_attack_sync_cache = parsed
	return _attack_sync_cache.get(key, {})


static func _add_sheet_anim_static(sf: SpriteFrames, anim_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool) -> void:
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
	if _anim_sprite != null and (_anim_sprite.animation == "attack" or _anim_sprite.animation == "skill"):
		_is_attacking_anim = false
		_attack_anim_timer = 0.0
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation("walk"):
			_anim_sprite.play("walk")
			if velocity.length() < 1.0:
				_anim_sprite.pause()
				_anim_sprite.frame = 0

static var _sep_cache_frame: int = -1
static var _sep_cache_enemies: Array = []
static var _sep_cache_units: Array = []

func _get_separation_force(group_name: String, min_dist: float = 38.0) -> Vector2:
	var fid := Engine.get_physics_frames()
	if _sep_cache_frame != fid:
		_sep_cache_frame = fid
		var p := get_parent()
		_sep_cache_enemies = p.get_children() if p != null else get_tree().get_nodes_in_group("enemies")
		_sep_cache_units = get_tree().get_nodes_in_group("player_units")
	var push := Vector2.ZERO
	var list: Array = _sep_cache_enemies if group_name == "enemies" else (_sep_cache_units if group_name == "player_units" else get_tree().get_nodes_in_group(group_name))
	var min_d2 := min_dist * min_dist
	for other in list:
		if other == self or not is_instance_valid(other):
			continue
		if other.get("is_dead") == true or other.get("stationed_on_tower") == true:
			continue
		var diff: Vector2 = global_position - other.global_position
		if absf(diff.x) > min_dist or absf(diff.y) > min_dist:
			continue
		var iso_diff := Vector2(diff.x, diff.y * 1.15)
		var d2 := iso_diff.length_squared()
		if d2 > 0.0001 and d2 < min_d2:
			var d := sqrt(d2)
			push += diff.normalized() * ((min_dist - d) / min_dist)
	return push

func _get_frame_clamp_bounds() -> Rect2:
	if _cached_map == null or not is_instance_valid(_cached_map):
		_cached_map = get_tree().get_first_node_in_group("arena_map")
	if _cached_map != null:
		if _cached_map.has_method("get_playable_unit_bounds"):
			return _cached_map.call("get_playable_unit_bounds") as Rect2
		if _cached_map.has_method("get_world_bounds"):
			return (_cached_map.call("get_world_bounds") as Rect2).grow(-76.0)
	return Rect2(68.0, 82.0, 824.0, 380.0)


func clamp_inside_frame() -> void:
	if not has_entered_frame or hp <= 0.0:
		return
	var fb := _get_frame_clamp_bounds()
	global_position = Vector2(
		clampf(global_position.x, fb.position.x, fb.end.x),
		clampf(global_position.y, fb.position.y, fb.end.y)
	)


func _is_inside_visible_frame() -> bool:
	var vp := get_viewport()
	if vp == null:
		return Rect2(68.0, 82.0, 824.0, 380.0).has_point(global_position)
	var vp_s := vp.get_visible_rect().size
	var screen_pos: Vector2 = vp.get_canvas_transform() * global_position
	var fb := _get_frame_clamp_bounds()
	# Match the visible interior inside the stone HUD frame (excluding offscreen world margins).
	if Rect2(62.0, 74.0, maxf(180.0, vp_s.x - 124.0), maxf(150.0, vp_s.y - 140.0)).has_point(screen_pos) and fb.grow(-14.0).has_point(global_position):
		return true
	if fb.grow(-32.0).has_point(global_position):
		return true
	return false


func set_approach_path(pts: Array, bridge_out: Vector2, gate_anc: Vector2) -> void:
	approach_waypoints.clear()
	_bridge_outer_pos = bridge_out
	_gate_anchor_pos = gate_anc
	_bridge_cross_started = false
	for i in range(pts.size()):
		if pts[i] is Vector2:
			var pt := pts[i] as Vector2
			# Drop the offscreen pre-spawn point if we spawned at or ahead of the spawn marker
			if i == 0 and pts.size() >= 2 and pts[1] is Vector2:
				var p1 := pts[1] as Vector2
				if global_position.distance_squared_to(p1) <= global_position.distance_squared_to(pt) + 1600.0:
					continue
			approach_waypoints.append(pt)
	if approach_waypoints.is_empty() and bridge_out != Vector2.ZERO:
		approach_waypoints.append(bridge_out)
	if gate_anc != Vector2.ZERO and (approach_waypoints.is_empty() or approach_waypoints[approach_waypoints.size() - 1].distance_to(gate_anc) > 10.0):
		approach_waypoints.append(gate_anc)
	_waypoint_index = 0
	while _waypoint_index < approach_waypoints.size() - 1:
		var wp := approach_waypoints[_waypoint_index]
		var wp_next := approach_waypoints[_waypoint_index + 1]
		if global_position.distance_to(wp) <= 44.0 or (wp_next - wp).dot(global_position - wp) > 0.0:
			_waypoint_index += 1
		else:
			break


func _resolve_safe_move_goal(target: Node2D, raw_target_pos: Vector2) -> Vector2:
	if _bridge_outer_pos == Vector2.ZERO and approach_waypoints.is_empty():
		return raw_target_pos
	if _cached_map == null or not is_instance_valid(_cached_map):
		_cached_map = get_tree().get_first_node_in_group("arena_map")
	var map_node := _cached_map
	if _bridge_outer_pos != Vector2.ZERO and global_position.distance_to(_bridge_outer_pos) <= 28.0:
		_bridge_cross_started = true
	if map_node != null and map_node.has_method("is_on_any_bridge") and bool(map_node.is_on_any_bridge(global_position, 22.0)):
		_bridge_cross_started = true

	# Follow road waypoints strictly until near defenders or on bridge approach (also advance if already past waypoint)
	while _waypoint_index < approach_waypoints.size() - 1:
		var cur_wp := approach_waypoints[_waypoint_index]
		var nxt_wp := approach_waypoints[_waypoint_index + 1]
		if global_position.distance_to(cur_wp) <= 40.0 or (nxt_wp - cur_wp).dot(global_position - cur_wp) > 8.0:
			_waypoint_index += 1
		else:
			break

	var is_castle_target := target != null and is_instance_valid(target) and target.is_in_group("royal_castle")
	if is_castle_target:
		if _bridge_cross_started:
			return _gate_anchor_pos if _gate_anchor_pos != Vector2.ZERO else raw_target_pos
		if _waypoint_index < approach_waypoints.size() - 1:
			return approach_waypoints[_waypoint_index]
		return _bridge_outer_pos if _bridge_outer_pos != Vector2.ZERO else raw_target_pos

	# Prevent chasing a unit in a straight line across open moat water
	if map_node != null and map_node.has_method("is_point_in_moat_water"):
		for f in [0.25, 0.5, 0.75]:
			if bool(map_node.is_point_in_moat_water(global_position.lerp(raw_target_pos, f), 4.0)):
				return _bridge_outer_pos if _bridge_outer_pos != Vector2.ZERO else approach_waypoints[mini(_waypoint_index, maxi(0, approach_waypoints.size() - 1))]

	# Keep enemies on the dirt road while still far away from their first defender contact
	if _waypoint_index < approach_waypoints.size() - 1 and global_position.distance_to(raw_target_pos) > 195.0:
		return approach_waypoints[_waypoint_index]
	return raw_target_pos


func _get_prop_avoidance_dir(move_dir: Vector2) -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	if _cached_map == null or not is_instance_valid(_cached_map):
		_cached_map = get_tree().get_first_node_in_group("arena_map")
	var steer := Vector2.ZERO
	var obs_list: Array = []
	if _cached_map != null and _cached_map.has_method("get_cached_obstacles"):
		obs_list = _cached_map.call("get_cached_obstacles")
	else:
		obs_list = get_tree().get_nodes_in_group("map_obstacles")
	for obs in obs_list:
		var obs_pos := Vector2.ZERO
		var obs_r := 10.0
		if obs is Dictionary:
			obs_pos = obs["pos"]
			obs_r = float(obs["radius"])
		elif obs is Node2D and is_instance_valid(obs):
			obs_pos = (obs as Node2D).global_position
			obs_r = float((obs as Node).get_meta("obstacle_radius", 10.0))
		else:
			continue
		var clear_r := obs_r + 20.0
		var diff := global_position - obs_pos
		if absf(diff.x) > clear_r or absf(diff.y) > clear_r:
			continue
		var iso_d2 := diff.x * diff.x + (diff.y * 1.45) * (diff.y * 1.45)
		if iso_d2 > 0.0001 and iso_d2 < clear_r * clear_r:
			var iso_d := sqrt(iso_d2)
			var away := diff.normalized()
			var strength := (clear_r - iso_d) / clear_r
			steer += away * strength * 1.25
			if move_dir.length() > 0.1 and move_dir.dot(-away) > 0.05:
				var tang := Vector2(-away.y, away.x)
				var side := tang.dot(move_dir)
				if absf(side) < 0.16:
					tang *= _prop_slide_sign
				elif side < 0.0:
					tang = -tang
				steer += tang * (0.85 + strength * 0.75)
	return steer


func _physics_process(delta: float) -> void:
	_sync_shadow_position()
	if not has_entered_frame and _is_inside_visible_frame():
		has_entered_frame = true
	if _cached_ws == null or not is_instance_valid(_cached_ws):
		_cached_ws = get_tree().get_first_node_in_group("wave_spawner")
	var ws := _cached_ws
	if ws != null and (ws.get("tower_lost") == true or ws.get("heart_fountain_lost") == true):
		velocity = Vector2.ZERO
		return
	if _freeze_timer > 0.0:
		_freeze_timer -= delta
		velocity = Vector2.ZERO
		if _freeze_timer <= 0.0:
			sprite.modulate = Color.WHITE
			if _anim_sprite:
				_anim_sprite.modulate = Color.WHITE
				if not _anim_sprite.is_playing():
					_anim_sprite.play("walk")
		return
	if _slow_timer > 0.0:
		_slow_timer -= delta
		if _slow_timer <= 0.0:
			_slow_factor = 1.0
	if _vuln_timer > 0.0:
		_vuln_timer -= delta
		if _vuln_timer <= 0.0:
			_vuln_mult = 1.0
	if _taunt_timer > 0.0:
		_taunt_timer -= delta
		if _taunt_timer <= 0.0:
			_taunt_target = null
	if _dot_timer > 0.0:
		_dot_timer -= delta
		_dot_tick_acc += delta
		if _dot_tick_acc >= 0.5:
			_dot_tick_acc -= 0.5
			var died_dot := take_damage(_dot_dps * 0.5)
			if died_dot:
				return
			modulate = _dot_tint
			var tw_dot := create_tween()
			tw_dot.tween_property(self, "modulate", Color.WHITE, 0.12)
		if _dot_timer <= 0.0:
			_dot_dps = 0.0
			_dot_tick_acc = 0.0
	if _boss_skill_cooldown > 0.0:
		_boss_skill_cooldown -= delta
	if _is_telegraphing:
		velocity = Vector2.ZERO
		return
	var still_playing_attack: bool = (
		_anim_sprite != null
		and _anim_sprite.is_playing()
		and (_anim_sprite.animation == "attack" or _anim_sprite.animation == "skill")
	)
	if _is_attacking_anim or still_playing_attack:
		_is_attacking_anim = true
		_attack_anim_timer -= delta
		if _attack_anim_timer <= 0.0 and not still_playing_attack:
			_is_attacking_anim = false
		else:
			var lock_sep := _get_separation_force("enemies", 50.0)
			if lock_sep.length() > 0.04:
				velocity = Vector2(lock_sep.x, lock_sep.y * 0.5) * 68.0
				move_and_slide()
			velocity = Vector2.ZERO
			sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 12.0)
			if _anim_sprite:
				_anim_sprite.rotation = sprite.rotation
			return

	var target := _find_nearest_unit()
	if not target:
		return

	var target_pos := _get_target_aim_pos(target)
	var to_target := target_pos - global_position
	var dist := to_target.length()
	var eff_range := _effective_attack_range_for(target)

	if _is_boss_type(enemy_type) and _boss_skill_cooldown <= 0.0:
		match enemy_type:
			EnemyType.BOSS_OVERLORD:
				if dist <= 96.0:
					_trigger_boss_abyssal_nova(to_target)
					return
			EnemyType.BOSS_NECROMANCER:
				if dist <= 230.0:
					_trigger_boss_summoner_rite(to_target)
					return
			EnemyType.BOSS_ARCHMAGE:
				if dist <= 250.0:
					_trigger_boss_arcane_tempest(to_target)
					return
			EnemyType.BOSS_BLOOD_LORD:
				if dist <= 96.0:
					_trigger_boss_crimson_siphon(to_target)
					return
			EnemyType.BOSS_FROST_COLOSSUS:
				if dist <= 112.0:
					_trigger_boss_glacial_shatter(to_target)
					return
			EnemyType.BOSS_VOID_ARBALEST:
				if dist <= 195.0:
					_trigger_boss_void_barrage(to_target)
					return

	if dist > eff_range:
		var safe_goal := _resolve_safe_move_goal(target, target_pos)
		var enemy_min := 64.0 if _is_boss_type(enemy_type) else (58.0 if (_is_elite_type(enemy_type) or enemy_type == EnemyType.GOBLIN_GOLEM) else 54.0)
		var raw_sep := _get_separation_force("enemies", enemy_min) * 2.15 + _get_separation_force("player_units", 30.0) * 0.75
		# On initial road march near spawn, cap lateral crowding separation so enemies keep advancing forward.
		var on_approach := not approach_waypoints.is_empty() and _waypoint_index < approach_waypoints.size() - 1 and dist > 200.0
		var sep := raw_sep.limit_length(0.75) if on_approach else raw_sep
		var base_dir := (safe_goal - global_position).normalized()
		if _cached_map == null or not is_instance_valid(_cached_map):
			_cached_map = get_tree().get_first_node_in_group("arena_map")
		if _cached_map != null and _cached_map.has_method("find_nav_direction") and (not on_approach or dist <= 260.0):
			var now_s := Time.get_ticks_msec() * 0.001
			var nav_ttl := 0.34 if dist > 110.0 else 0.24
			if now_s - _nav_cached_time >= nav_ttl or _nav_cached_goal.distance_squared_to(safe_goal) > 2500.0 or _nav_cached_dir == Vector2.ZERO:
				_nav_cached_dir = _cached_map.call("find_nav_direction", global_position, safe_goal)
				_nav_cached_time = now_s
				_nav_cached_goal = safe_goal
			if _nav_cached_dir.length_squared() > 0.01:
				base_dir = _nav_cached_dir
		var prop_avoid := _get_prop_avoidance_dir(base_dir)
		var unstick := _unstick_dir * 1.15 if _unstick_timer > 0.0 else Vector2.ZERO
		_unstick_timer = maxf(0.0, _unstick_timer - delta)
		var dir := (base_dir + sep + prop_avoid + unstick).normalized()
		# 2:1 Isometric Y-axis scaling
		velocity = Vector2(dir.x, dir.y * 0.5) * (move_speed * _slow_factor)
		move_and_slide()
		# Anti-stall watchdog: prevents enemies from ever getting pinned at spawn or obstacles
		if _stuck_last_pos == Vector2.ZERO:
			_stuck_last_pos = global_position
		_stuck_check_timer += delta
		if _stuck_check_timer >= 0.45:
			var moved_d := global_position.distance_to(_stuck_last_pos)
			if moved_d < 5.0:
				var tang := Vector2(-base_dir.y, base_dir.x) * _prop_slide_sign
				_unstick_dir = (base_dir + tang * 0.85).normalized()
				_unstick_timer = 0.40
				_prop_slide_sign = -_prop_slide_sign
			_stuck_check_timer = 0.0
			_stuck_last_pos = global_position
		var map_node := _cached_map
		if map_node != null and map_node.has_method("push_outside_moat"):
			global_position = map_node.push_outside_moat(global_position, 10.0)
		clamp_inside_frame()
		if absf(dir.x) > 0.1:
			var flipped := dir.x < 0.0
			sprite.flip_h = flipped
			if _anim_sprite:
				_anim_sprite.flip_h = flipped
			_sync_shadow_position()
		var has_walk_anim: bool = _anim_sprite != null and _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation("walk")
		var walk_rot := 0.0 if has_walk_anim else sin(Time.get_ticks_msec() * 0.015) * 0.08
		sprite.rotation = walk_rot
		if _anim_sprite:
			_anim_sprite.rotation = walk_rot
			if has_walk_anim:
				if not _anim_sprite.is_playing() or _anim_sprite.animation != "walk":
					_anim_sprite.play("walk")
	else:
		var idle_sep := _get_separation_force("enemies", 50.0) * 1.65
		if idle_sep.length() > 0.04 and dist <= eff_range - 1.0:
			velocity = Vector2(idle_sep.x, idle_sep.y * 0.5) * (move_speed * 0.75 * _slow_factor)
			move_and_slide()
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
			if not _is_ranged_boss_type(enemy_type) and (enemy_type == EnemyType.GOBLIN_GOLEM or _is_elite_type(enemy_type) or _is_boss_type(enemy_type)):
				_slam_counter += 1
				var slam_cadence := 3
				if _slam_counter % slam_cadence == 0:
					_trigger_telegraphed_slam(to_target)
					return
			if absf(to_target.x) > 1.0:
				var flipped_atk := to_target.x < 0.0
				sprite.flip_h = flipped_atk
				if _anim_sprite:
					_anim_sprite.flip_h = flipped_atk
				_sync_shadow_position()
			if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("attack"):
				_is_attacking_anim = true
				_attack_anim_timer = _attack_duration + 0.25
				_anim_sprite.stop()
				_anim_sprite.frame = 0
				_anim_sprite.play("attack")
				if _attack_hit_tween and _attack_hit_tween.is_valid():
					_attack_hit_tween.kill()
				_attack_hit_tween = create_tween()
				_attack_hit_tween.tween_interval(_attack_strike_delay)
				_attack_hit_tween.tween_callback(_apply_synced_enemy_strike.bind(target.get_instance_id()))
			elif target.has_method("take_damage"):
				target.take_damage(damage)


func apply_slow(factor: float, duration: float) -> void:
	_slow_factor = clampf(factor, 0.0, 1.0)
	_slow_timer = maxf(_slow_timer, duration)


func apply_vulnerable(mult: float, duration: float) -> void:
	_vuln_mult = maxf(_vuln_mult, mult)
	_vuln_timer = maxf(_vuln_timer, duration)


func apply_taunt(target_node: Node2D, duration: float) -> void:
	if target_node != null and is_instance_valid(target_node):
		_taunt_target = target_node
		_taunt_timer = maxf(_taunt_timer, duration)


func apply_dot(dps: float, duration: float, tint: Color = Color(0.85, 0.45, 1.0)) -> void:
	_dot_dps = maxf(_dot_dps, dps)
	_dot_timer = maxf(_dot_timer, duration)
	_dot_tint = tint


func _trigger_boss_abyssal_nova(to_target: Vector2) -> void:
	_boss_skill_cooldown = 5.2
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.92
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var nova_r := 92.0
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(24):
		var a := (TAU / 24.0) * i
		pts.append(Vector2(cos(a) * nova_r, sin(a) * (nova_r * 0.5)))
	ring.polygon = pts
	ring.color = Color(0.95, 0.14, 0.22, 0.26)
	ring.z_index = -1
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "color:a", 0.58, 0.55)
	tw.tween_callback(func():
		if is_instance_valid(ring):
			ring.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("explosion_large", 0.06, -3.0)
		_spawn_boss_nova_vfx()
		var hit_any_unit := false
		for u in get_tree().get_nodes_in_group("player_units"):
			if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
				hit_any_unit = true
				if global_position.distance_to(u.global_position) <= nova_r:
					var away: Vector2 = u.global_position - global_position
					var push_dir := away.normalized() if away.length_squared() > 0.01 else Vector2.LEFT
					u.global_position += push_dir * 18.0
					if u.has_method("take_damage"):
						u.take_damage(damage * 1.40)
		if not hit_any_unit:
			_damage_objective_in_radius(nova_r, 1.40)
	)


func _spawn_boss_sigil_vfx(pos: Vector2, tint: Color, vscale: float = 0.72) -> void:
	if VFX_BOSS_MAGIC_SIGIL == null or not is_inside_tree():
		return
	var host := get_tree().current_scene.get_node_or_null("GroundVFX") if get_tree().current_scene else null
	if host == null:
		host = get_parent()
	if host == null:
		return
	if _boss_magic_sigil_frames == null:
		_boss_magic_sigil_frames = SpriteFrames.new()
		_add_sheet_anim_static(_boss_magic_sigil_frames, "sigil", VFX_BOSS_MAGIC_SIGIL, 4, 4, 14, 18.0, false)
	var fx := AnimatedSprite2D.new()
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.sprite_frames = _boss_magic_sigil_frames
	fx.global_position = pos
	fx.scale = Vector2(vscale, vscale)
	fx.modulate = tint
	host.add_child(fx)
	fx.play("sigil")
	fx.animation_finished.connect(fx.queue_free)


func _spawn_boss_projectile(from_p: Vector2, to_p: Vector2, tint: Color) -> void:
	if VFX_BOSS_ORB == null or not is_inside_tree():
		return
	var host := get_tree().current_scene.get_node_or_null("GroundVFX") if get_tree().current_scene else null
	if host == null:
		host = get_parent()
	if host == null:
		return
	if _boss_orb_frames == null:
		_boss_orb_frames = SpriteFrames.new()
		_add_sheet_anim_static(_boss_orb_frames, "orb", VFX_BOSS_ORB, 3, 3, 8, 18.0, true)
	var fx := AnimatedSprite2D.new()
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.sprite_frames = _boss_orb_frames
	fx.global_position = from_p
	fx.scale = Vector2(0.95, 0.95)
	fx.modulate = tint
	fx.rotation = (to_p - from_p).angle()
	host.add_child(fx)
	fx.play("orb")
	var btw := fx.create_tween()
	btw.tween_property(fx, "global_position", to_p, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	btw.tween_callback(fx.queue_free)


func _trigger_boss_summoner_rite(to_target: Vector2) -> void:
	_boss_skill_cooldown = 7.4
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.92
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(22):
		var a := (TAU / 22.0) * i
		pts.append(Vector2(cos(a) * 62.0, sin(a) * 31.0))
	ring.polygon = pts
	ring.color = Color(0.24, 0.96, 0.56, 0.30)
	ring.z_index = -1
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "color:a", 0.62, 0.52)
	tw.tween_callback(func():
		if is_instance_valid(ring):
			ring.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("zombie_groan", 0.08, -2.0)
		AudioManager.play("magic_ui_2", 0.05, -4.0)
		_spawn_boss_sigil_vfx(global_position + Vector2(0.0, -14.0), Color(0.45, 1.35, 0.72, 0.95), 0.85)
		var heal_amt := max_hp * 0.06
		hp = minf(max_hp, hp + heal_amt)
		if _hp_bar:
			_hp_bar.set_hp(hp, max_hp)
		var spawn_parent := get_parent()
		var self_scene := load("res://scenes/enemies/base_enemy.tscn") as PackedScene
		if spawn_parent != null and self_scene != null and get_tree().get_nodes_in_group("enemies").size() < 16:
			var offsets := [Vector2(-32.0, 14.0), Vector2(32.0, 14.0), Vector2(0.0, -20.0)]
			var types := [EnemyType.SKELETON_KNIGHT, EnemyType.SKELETON_KNIGHT, EnemyType.GOBLIN]
			var summon_scale := maxf(1.0, (max_hp / 590.0) * 0.72)
			for i in range(3):
				var minion := self_scene.instantiate() as BaseEnemy
				if minion == null:
					continue
				minion.global_position = global_position + offsets[i]
				minion.target_gate_id = target_gate_id
				minion.target_branch_index = target_branch_index
				spawn_parent.add_child(minion)
				minion.setup(types[i], summon_scale, 1)
				minion.chip_reward = 0
				minion.has_entered_frame = true
				minion.clamp_inside_frame()
				if not approach_waypoints.is_empty():
					minion.set_approach_path(approach_waypoints, _bridge_outer_pos, _gate_anchor_pos)
				_spawn_boss_sigil_vfx(minion.global_position, Color(0.42, 1.3, 0.68, 0.9), 0.48)
		FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -22.0), "RISE, SERVANTS!", Color(0.42, 1.0, 0.62))
	)


func _trigger_boss_arcane_tempest(to_target: Vector2) -> void:
	_boss_skill_cooldown = 5.4
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.95
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var zone_centers: Array[Vector2] = []
	for u in get_tree().get_nodes_in_group("player_units"):
		if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
			zone_centers.append((u as Node2D).global_position)
			if zone_centers.size() >= 3:
				break
	if zone_centers.is_empty():
		zone_centers.append(global_position + to_target.limit_length(120.0))
	var host: Node = get_tree().current_scene.get_node_or_null("GroundVFX") if get_tree().current_scene else get_parent()
	if host == null:
		host = get_parent()
	var rings: Array[Polygon2D] = []
	var zone_r := 58.0
	for zpos in zone_centers:
		var ring := Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(20):
			var a := (TAU / 20.0) * i
			pts.append(Vector2(cos(a) * zone_r, sin(a) * (zone_r * 0.5)))
		ring.polygon = pts
		ring.color = Color(0.82, 0.24, 1.0, 0.28)
		ring.global_position = zpos
		host.add_child(ring)
		rings.append(ring)
		var rtw := ring.create_tween()
		rtw.tween_property(ring, "color:a", 0.62, 0.58)
	var tw := create_tween()
	tw.tween_interval(0.60)
	tw.tween_callback(func():
		for r in rings:
			if is_instance_valid(r):
				r.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("explosion_med", 0.06, -3.0)
		AudioManager.play("magic_ui_2", 0.05, -4.0)
		for zpos in zone_centers:
			_spawn_boss_sigil_vfx(zpos + Vector2(0.0, -8.0), Color(1.20, 0.52, 1.45, 0.96), 0.72)
			var hit_unit := false
			for u in get_tree().get_nodes_in_group("player_units"):
				if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
					if (u as Node2D).global_position.distance_to(zpos) <= zone_r:
						hit_unit = true
						if u.has_method("take_damage"):
							u.take_damage(damage * 1.25)
			if not hit_unit:
				for castle_node in get_tree().get_nodes_in_group("royal_castle"):
					if castle_node is Node2D and is_instance_valid(castle_node) and castle_node.get("is_dead") != true:
						if _get_target_aim_pos(castle_node as Node2D).distance_to(zpos) <= zone_r + 24.0:
							castle_node.take_damage(damage * 1.20, target_gate_id)
	)


func _trigger_boss_crimson_siphon(to_target: Vector2) -> void:
	_boss_skill_cooldown = 5.0
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.88
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var nova_r := 92.0
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(24):
		var a := (TAU / 24.0) * i
		pts.append(Vector2(cos(a) * nova_r, sin(a) * (nova_r * 0.5)))
	ring.polygon = pts
	ring.color = Color(0.95, 0.10, 0.20, 0.28)
	ring.z_index = -1
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "color:a", 0.60, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(ring):
			ring.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("stab", 0.06, -2.0)
		AudioManager.play("explosion_med", 0.08, -4.0)
		_spawn_boss_sigil_vfx(global_position + Vector2(0.0, -10.0), Color(1.45, 0.28, 0.35, 0.95), 0.90)
		var drained_total := 0.0
		var hit_any := false
		for u in get_tree().get_nodes_in_group("player_units"):
			if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
				if global_position.distance_to(u.global_position) <= nova_r:
					hit_any = true
					var d_amt := damage * 1.25
					drained_total += d_amt
					if u.has_method("take_damage"):
						u.take_damage(d_amt)
		if not hit_any:
			_damage_objective_in_radius(nova_r, 1.25)
			drained_total += damage * 1.25
		var heal_gain := minf(max_hp * 0.14, drained_total * 0.65)
		if heal_gain > 0.0:
			hp = minf(max_hp, hp + heal_gain)
			if _hp_bar:
				_hp_bar.set_hp(hp, max_hp)
			FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -18.0), "+%d" % roundi(heal_gain), Color(1.0, 0.32, 0.42))
	)


func _trigger_boss_glacial_shatter(to_target: Vector2) -> void:
	_boss_skill_cooldown = 5.8
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.96
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var frost_r := 112.0
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(24):
		var a := (TAU / 24.0) * i
		pts.append(Vector2(cos(a) * frost_r, sin(a) * (frost_r * 0.5)))
	ring.polygon = pts
	ring.color = Color(0.32, 0.85, 1.0, 0.28)
	ring.z_index = -1
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "color:a", 0.62, 0.55)
	tw.tween_callback(func():
		if is_instance_valid(ring):
			ring.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("rock_impact", 0.06, -2.0)
		AudioManager.play("explosion_large", 0.08, -4.0)
		_spawn_boss_sigil_vfx(global_position + Vector2(0.0, -8.0), Color(0.55, 1.25, 1.50, 0.96), 1.05)
		var hit_any := false
		for u in get_tree().get_nodes_in_group("player_units"):
			if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
				if global_position.distance_to(u.global_position) <= frost_r:
					hit_any = true
					var away: Vector2 = u.global_position - global_position
					var push_dir := away.normalized() if away.length_squared() > 0.01 else Vector2.LEFT
					u.global_position += push_dir * 22.0
					if u.has_method("take_damage"):
						u.take_damage(damage * 1.35)
		if not hit_any:
			_damage_objective_in_radius(frost_r, 1.35)
	)


func _trigger_boss_void_barrage(to_target: Vector2) -> void:
	_boss_skill_cooldown = 5.0
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = 0.86
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("skill"):
		_anim_sprite.stop()
		_anim_sprite.frame = 0
		_anim_sprite.play("skill")
	var bolt_targets: Array[Vector2] = []
	for u in get_tree().get_nodes_in_group("player_units"):
		if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
			if global_position.distance_to((u as Node2D).global_position) <= 210.0:
				bolt_targets.append((u as Node2D).global_position)
				if bolt_targets.size() >= 3:
					break
	if bolt_targets.is_empty():
		bolt_targets.append(global_position + to_target.limit_length(130.0))
	var host: Node = get_tree().current_scene.get_node_or_null("GroundVFX") if get_tree().current_scene else get_parent()
	if host == null:
		host = get_parent()
	var rings: Array[Polygon2D] = []
	var splash_r := 42.0
	for bpos in bolt_targets:
		var ring := Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(18):
			var a := (TAU / 18.0) * i
			pts.append(Vector2(cos(a) * splash_r, sin(a) * (splash_r * 0.5)))
		ring.polygon = pts
		ring.color = Color(0.72, 0.28, 1.0, 0.30)
		ring.global_position = bpos
		host.add_child(ring)
		rings.append(ring)
		var rtw := ring.create_tween()
		rtw.tween_property(ring, "color:a", 0.65, 0.50)
	var tw := create_tween()
	tw.tween_interval(0.52)
	tw.tween_callback(func():
		for r in rings:
			if is_instance_valid(r):
				r.queue_free()
		_is_telegraphing = false
		if hp <= 0.0 or not is_inside_tree():
			return
		AudioManager.play("bow_shoot", 0.04, -3.0)
		AudioManager.play("magic_ui_2", 0.06, -3.0)
		for bpos in bolt_targets:
			_spawn_boss_projectile(global_position + Vector2(0.0, -22.0), bpos + Vector2(0.0, -8.0), Color(0.92, 0.42, 1.65))
			_spawn_boss_sigil_vfx(bpos + Vector2(0.0, -6.0), Color(0.92, 0.44, 1.55, 0.95), 0.58)
			var hit_u := false
			for u in get_tree().get_nodes_in_group("player_units"):
				if u is Node2D and is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
					if (u as Node2D).global_position.distance_to(bpos) <= splash_r:
						hit_u = true
						if u.has_method("take_damage"):
							u.take_damage(damage * 1.15)
			if not hit_u:
				for castle_node in get_tree().get_nodes_in_group("royal_castle"):
					if castle_node is Node2D and is_instance_valid(castle_node) and castle_node.get("is_dead") != true:
						if _get_target_aim_pos(castle_node as Node2D).distance_to(bpos) <= splash_r + 24.0:
							castle_node.take_damage(damage * 1.10, target_gate_id)
	)


func _spawn_boss_nova_vfx() -> void:
	if VFX_BOSS_ABYSSAL_NOVA == null or not is_inside_tree():
		return
	var host := get_tree().current_scene.get_node_or_null("GroundVFX") if get_tree().current_scene else null
	if host == null:
		host = get_parent()
	if host == null:
		return
	if _boss_nova_frames == null:
		_boss_nova_frames = SpriteFrames.new()
		_add_sheet_anim_static(_boss_nova_frames, "nova", VFX_BOSS_ABYSSAL_NOVA, 6, 6, 32, 18.0, false)
	var fx := AnimatedSprite2D.new()
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.sprite_frames = _boss_nova_frames
	fx.global_position = global_position + Vector2(0.0, -28.0)
	fx.scale = Vector2(0.85, 0.85)
	fx.modulate = Color(1.0, 0.92, 0.95, 0.94)
	host.add_child(fx)
	fx.play("nova")
	fx.animation_finished.connect(fx.queue_free)


func _trigger_telegraphed_slam(to_target: Vector2) -> void:
	_is_telegraphing = true
	_is_attacking_anim = true
	_attack_anim_timer = _attack_duration + 0.65
	if absf(to_target.x) > 1.0:
		var flipped_atk := to_target.x < 0.0
		sprite.flip_h = flipped_atk
		if _anim_sprite:
			_anim_sprite.flip_h = flipped_atk
		_sync_shadow_position()
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(18):
		var a := (TAU / 18.0) * i
		pts.append(Vector2(cos(a) * 40.0, sin(a) * 20.0))
	ring.polygon = pts
	ring.color = Color(1.0, 0.25, 0.2, 0.28)
	ring.z_index = -1
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "color:a", 0.58, 0.36)
	tw.tween_callback(func():
		if is_instance_valid(ring):
			ring.queue_free()
		_is_telegraphing = false
		if hp <= 0.0:
			return
		if _anim_sprite and _anim_sprite.sprite_frames and _anim_sprite.sprite_frames.has_animation("attack"):
			_anim_sprite.stop()
			_anim_sprite.frame = 0
			_anim_sprite.play("attack")
		else:
			_is_attacking_anim = false
		AudioManager.play("rock_impact", 0.08, -4.0)
		var slam_r := 62.0 if _is_boss_type(enemy_type) else 44.0
		var hit_any_unit := false
		for u in get_tree().get_nodes_in_group("player_units"):
			if is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
				hit_any_unit = true
				if global_position.distance_to(u.global_position) <= slam_r:
					if u.has_method("take_damage"):
						u.take_damage(damage * (1.45 if _is_boss_type(enemy_type) else 1.35))
		if not hit_any_unit:
			_damage_objective_in_radius(slam_r, 1.45 if _is_boss_type(enemy_type) else 1.35)
	)


func _get_target_aim_pos(target: Node2D) -> Vector2:
	if target != null and is_instance_valid(target) and target.is_in_group("royal_castle") and target.has_method("get_gate_attack_pos"):
		return target.get_gate_attack_pos(target_gate_id)
	return target.global_position if (target != null and is_instance_valid(target)) else global_position


func _damage_objective_in_radius(radius: float, mult: float) -> void:
	for castle_node in get_tree().get_nodes_in_group("royal_castle"):
		if castle_node is Node2D and is_instance_valid(castle_node) and castle_node.get("is_dead") != true:
			var aim_p := _get_target_aim_pos(castle_node as Node2D)
			if global_position.distance_to(aim_p) <= _effective_attack_range_for(castle_node as Node2D, radius):
				castle_node.take_damage(damage * mult, target_gate_id)
				return
	for hf in get_tree().get_nodes_in_group("heart_fountain"):
		if hf is Node2D and is_instance_valid(hf) and hf.get("is_dead") != true and global_position.distance_to(hf.global_position) <= _effective_attack_range_for(hf, radius):
			if hf.has_method("take_damage"):
				hf.take_damage(damage * mult)


func _effective_attack_range_for(target: Node2D, grace: float = 0.0) -> float:
	var r := attack_range + grace
	if target != null and is_instance_valid(target):
		if target.is_in_group("royal_castle"):
			return r + 16.0
		if target.has_method("get_edge_inset"):
			r += float(target.get_edge_inset(global_position))
	return r

func _apply_synced_enemy_strike(target_id: int) -> void:
	if hp <= 0.0:
		return
	var strike_target: Node2D = instance_from_id(target_id) as Node2D if is_instance_id_valid(target_id) else null
	if strike_target == null or not is_instance_valid(strike_target) or strike_target.get("is_dead") == true or global_position.distance_to(_get_target_aim_pos(strike_target)) > _effective_attack_range_for(strike_target, 26.0):
		strike_target = _find_nearest_unit()
	if strike_target != null and is_instance_valid(strike_target) and global_position.distance_to(_get_target_aim_pos(strike_target)) <= _effective_attack_range_for(strike_target, 26.0):
		if _is_ranged_enemy_type(enemy_type):
			var b_tint := Color(1.0, 0.92, 0.65)
			if enemy_type == EnemyType.BOSS_NECROMANCER:
				b_tint = Color(0.45, 1.35, 0.72)
			elif enemy_type == EnemyType.BOSS_ARCHMAGE:
				b_tint = Color(1.15, 0.45, 1.40)
			elif enemy_type == EnemyType.BOSS_VOID_ARBALEST:
				b_tint = Color(0.88, 0.42, 1.55)
			_spawn_boss_projectile(global_position + Vector2(0.0, -20.0 if _is_boss_type(enemy_type) else -14.0), _get_target_aim_pos(strike_target) + Vector2(0.0, -10.0), b_tint)
			AudioManager.play("bow_shoot" if enemy_type == EnemyType.SKELETON_CROSSBOW else "fire_whoosh", 0.08, -5.0)
		if strike_target.is_in_group("royal_castle"):
			strike_target.take_damage(damage, target_gate_id)
		elif strike_target.has_method("take_damage"):
			strike_target.take_damage(damage)

func is_armored_enemy() -> bool:
	return enemy_type in [
		EnemyType.SKELETON_KNIGHT,
		EnemyType.GOBLIN_GOLEM,
		EnemyType.ELITE_DREAD_KNIGHT,
		EnemyType.ELITE_GOBLIN_WARBOSS,
		EnemyType.ELITE_SIEGE_OGRE,
		EnemyType.BOSS_OVERLORD,
		EnemyType.BOSS_VOID_ARBALEST,
	]

func take_damage(amount: float, armor_piercing: bool = false) -> bool:
	var final_amount := amount * _vuln_mult
	if armor_piercing and is_armored_enemy():
		final_amount *= 1.25
	last_damage_taken = final_amount
	hp -= final_amount
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(final_amount), Color(1.0, 0.34, 0.30))
	
	if hp <= 0.0:
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		if _is_boss_type(enemy_type):
			AudioManager.play("explosion_large", 0.0, -2.0)
			AudioManager.play("wave_clear", 0.0, -1.0)
			AudioManager.play("magic_ui_2", 0.05, -2.0)
			AudioManager.play("hand_synergy", 0.04, -2.0)
			AudioManager.play("coins_clink", 0.06, -2.0)
			FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -20.0), "BOSS SLAIN! +%dG" % chip_reward, Color(1.0, 0.90, 0.34), true)
			_spawn_boss_defeat_cinematic()
		else:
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
				FloatingText.spawn(get_parent(), global_position + Vector2(0.0, -8.0), "+%dG" % chip_reward, Color(1.0, 0.88, 0.32))
			_spawn_death_smoke()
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
	var end_tint := Color(0.62, 0.90, 1.25) if _freeze_timer > 0.0 else Color.WHITE
	tween.tween_property(sprite, "modulate", end_tint, 0.08)
	if _anim_sprite:
		tween.tween_property(_anim_sprite, "modulate", end_tint, 0.08)
	return false


func apply_freeze(duration: float) -> void:
	if duration <= 0.0 or hp <= 0.0:
		return
	_freeze_timer = maxf(_freeze_timer, duration)
	velocity = Vector2.ZERO
	sprite.modulate = Color(0.62, 0.90, 1.25)
	if _anim_sprite:
		_anim_sprite.modulate = Color(0.62, 0.90, 1.25)
		_anim_sprite.pause()

func _find_nearest_unit() -> Node2D:
	if _taunt_timer > 0.0 and _taunt_target != null and is_instance_valid(_taunt_target) and _taunt_target.get("is_dead") != true and _taunt_target.get("stationed_on_tower") != true:
		return _taunt_target
	var cur_frame := Engine.get_physics_frames()
	if (cur_frame - _cached_target_frame) < 9 and _cached_target_unit != null and is_instance_valid(_cached_target_unit) and _cached_target_unit.get("is_dead") != true and _cached_target_unit.get("stationed_on_tower") != true:
		return _cached_target_unit
	var nearest: Node2D = null
	var best_d2 := INF
	var has_alive_units := false
	var has_castle := not get_tree().get_nodes_in_group("royal_castle").is_empty()
	for unit in get_tree().get_nodes_in_group("player_units"):
		if unit.get("is_dead") == true or unit.get("stationed_on_tower") == true:
			continue
		var unit_gate := str(unit.get("assigned_gate_id")) if unit.get("assigned_gate_id") != null else ""
		var d2 := global_position.distance_squared_to(unit.global_position)
		if has_castle and target_gate_id != "" and unit_gate != "" and unit_gate != target_gate_id and d2 > 27225.0:
			continue
		has_alive_units = true
		if d2 < best_d2:
			best_d2 = d2
			nearest = unit
		if not has_entered_frame and d2 <= 44100.0:
			has_entered_frame = true
	var best_dist := sqrt(best_d2) if best_d2 < INF else INF
	for tower_node in get_tree().get_nodes_in_group("tower"):
		var td := global_position.distance_to(tower_node.global_position)
		if tower_node.has_method("get_edge_inset"):
			td = maxf(0.0, td - float(tower_node.get_edge_inset(global_position)))
		if td < best_dist:
			best_dist = td
			nearest = tower_node as Node2D
	for castle_node in get_tree().get_nodes_in_group("royal_castle"):
		if castle_node.get("is_dead") == true:
			continue
		var gate_pos := _get_target_aim_pos(castle_node as Node2D)
		var cd := maxf(0.0, global_position.distance_to(gate_pos) - 16.0)
		if not has_alive_units or cd < best_dist:
			if cd < best_dist:
				best_dist = cd
				nearest = castle_node as Node2D
	if not has_alive_units:
		for hf_node in get_tree().get_nodes_in_group("heart_fountain"):
			if hf_node.get("is_dead") == true:
				continue
			var fd := global_position.distance_to(hf_node.global_position)
			if hf_node.has_method("get_edge_inset"):
				fd = maxf(0.0, fd - float(hf_node.get_edge_inset(global_position)))
			if fd < best_dist:
				best_dist = fd
				nearest = hf_node as Node2D
	_cached_target_unit = nearest
	_cached_target_frame = cur_frame
	return nearest


func _spawn_boss_defeat_cinematic() -> void:
	if not is_inside_tree():
		return
	var scene := get_tree().current_scene
	if scene == null:
		scene = get_tree().root.find_child("MainArena", true, false)
	var layer: Node = scene.get_node_or_null("GroundVFX") if scene else null
	if layer == null and get_parent() != null and get_parent().get_parent() != null:
		layer = get_parent().get_parent().get_node_or_null("../GroundVFX")
	if layer == null:
		layer = get_parent()
	if layer == null:
		return

	# 1. Golden-crimson victory shockwave ring expanding across the ground
	var shock := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(28):
		var a := (TAU / 28.0) * float(i)
		pts.append(Vector2(cos(a) * 52.0, sin(a) * 26.0))
	shock.polygon = pts
	shock.color = Color(1.0, 0.86, 0.34, 0.88)
	shock.scale = Vector2(0.55, 0.55)
	shock.z_as_relative = false
	shock.z_index = 22
	shock.global_position = global_position + Vector2(0.0, -6.0)
	layer.add_child(shock)
	var stw := shock.create_tween().set_parallel(true)
	stw.set_ignore_time_scale(true)
	stw.tween_property(shock, "scale", Vector2(2.85, 2.85), 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	stw.tween_property(shock, "color:a", 0.0, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	stw.chain().tween_callback(shock.queue_free)

	# 2. Enlarged golden-violet nova burst + double smoke cloud (real-time playback ignoring game speed)
	if VFX_BOSS_ABYSSAL_NOVA != null:
		if _boss_nova_frames == null:
			_boss_nova_frames = SpriteFrames.new()
			_add_sheet_anim_static(_boss_nova_frames, "nova", VFX_BOSS_ABYSSAL_NOVA, 6, 6, 32, 18.0, false)
		var nova_fx := AnimatedSprite2D.new()
		nova_fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		nova_fx.sprite_frames = _boss_nova_frames
		nova_fx.animation = "nova"
		nova_fx.frame = 0
		nova_fx.z_as_relative = false
		nova_fx.z_index = 28
		nova_fx.global_position = global_position + Vector2(0.0, -32.0)
		nova_fx.scale = Vector2(1.55, 1.55)
		nova_fx.modulate = Color(1.30, 0.96, 0.60, 0.98)
		layer.add_child(nova_fx)
		var ntw := nova_fx.create_tween()
		ntw.set_ignore_time_scale(true)
		ntw.tween_method(func(f: float):
			if is_instance_valid(nova_fx):
				nova_fx.frame = clampi(int(f), 0, 31)
		, 0.0, 31.99, 1.28)
		ntw.tween_callback(nova_fx.queue_free)
	_spawn_death_smoke(true)

	# 3. Vanquished boss silhouette dissolving upward into golden ash
	var ghost_tex: Texture2D = null
	if _anim_sprite != null and _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(_anim_sprite.animation):
		ghost_tex = _anim_sprite.sprite_frames.get_frame_texture(_anim_sprite.animation, _anim_sprite.frame)
	if ghost_tex == null and sprite != null:
		ghost_tex = sprite.texture
	if ghost_tex != null:
		var ghost := Sprite2D.new()
		ghost.texture = ghost_tex
		ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ghost.flip_h = _anim_sprite.flip_h if _anim_sprite != null else sprite.flip_h
		ghost.centered = sprite.centered
		ghost.offset = sprite.offset
		ghost.scale = scale * (_anim_sprite.scale if _anim_sprite != null else sprite.scale)
		ghost.z_as_relative = false
		ghost.z_index = 26
		ghost.global_position = global_position
		ghost.modulate = Color(1.85, 1.45, 0.72, 0.95)
		layer.add_child(ghost)
		var gtw := ghost.create_tween().set_parallel(true)
		gtw.set_ignore_time_scale(true)
		gtw.tween_property(ghost, "global_position:y", global_position.y - 36.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		gtw.tween_property(ghost, "scale", ghost.scale * Vector2(1.25, 0.45), 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		gtw.tween_property(ghost, "modulate", Color(1.0, 0.65, 0.25, 0.0), 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		gtw.chain().tween_callback(ghost.queue_free)

	# 4. Celebratory golden & arcane sparks radiating outward
	for i in range(26):
		var spark := ColorRect.new()
		spark.size = Vector2(5.0, 5.0) if (i % 3 == 0) else Vector2(3.0, 3.0)
		spark.color = Color(1.0, 0.90, 0.34, 1.0) if (i % 2 == 0) else Color(0.96, 0.44, 1.0, 0.95)
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.z_as_relative = false
		spark.z_index = 29
		spark.global_position = global_position + Vector2(randf_range(-10.0, 10.0), -20.0 + randf_range(-12.0, 6.0))
		layer.add_child(spark)
		var ang := (float(i) / 26.0) * TAU + randf_range(-0.18, 0.18)
		var rad := randf_range(44.0, 118.0)
		var dest := spark.global_position + Vector2(cos(ang) * rad, sin(ang) * (rad * 0.55) - randf_range(16.0, 44.0))
		var ptw := spark.create_tween().set_parallel(true)
		ptw.set_ignore_time_scale(true)
		ptw.tween_property(spark, "global_position", dest, randf_range(0.60, 1.05)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		ptw.tween_property(spark, "modulate:a", 0.0, 1.02).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		ptw.chain().tween_callback(spark.queue_free)


func _spawn_death_smoke(realtime: bool = false) -> void:
	if ENEMY_DEATH_SMOKE_SHEET == null:
		return
	var scene := get_tree().current_scene
	if scene == null:
		scene = get_tree().root.find_child("MainArena", true, false)
	var layer: Node = scene.get_node_or_null("GroundVFX") if scene else null
	if layer == null and get_parent() != null and get_parent().get_parent() != null:
		layer = get_parent().get_parent().get_node_or_null("../GroundVFX")
	if layer == null:
		layer = get_parent()
	if layer == null:
		return

	if _death_smoke_frames == null:
		_death_smoke_frames = SpriteFrames.new()
		_add_sheet_anim_static(_death_smoke_frames, "smoke", ENEMY_DEATH_SMOKE_SHEET, 9, 1, 9, 15.0, false)
	var vfx := AnimatedSprite2D.new()
	vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vfx.sprite_frames = _death_smoke_frames
	vfx.offset = Vector2(0.0, -18.0)
	vfx.scale = Vector2.ONE * (0.9 if enemy_type != EnemyType.GOBLIN_GOLEM else 1.2)
	vfx.modulate = Color(1.0, 1.0, 1.0, 0.88)
	vfx.global_position = global_position
	if realtime:
		vfx.z_as_relative = false
		vfx.z_index = 27
	elif layer == get_parent():
		vfx.z_index = -1
	layer.add_child(vfx)
	if realtime:
		vfx.animation = "smoke"
		vfx.frame = 0
		var stw := vfx.create_tween()
		stw.set_ignore_time_scale(true)
		stw.tween_method(func(f: float):
			if is_instance_valid(vfx):
				vfx.frame = clampi(int(f), 0, 8)
		, 0.0, 8.99, 0.60)
		stw.tween_callback(vfx.queue_free)
	else:
		vfx.play("smoke")
		vfx.animation_finished.connect(func():
			if is_instance_valid(vfx):
				vfx.queue_free()
		)
