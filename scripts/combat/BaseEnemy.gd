class_name BaseEnemy
extends CharacterBody2D

signal enemy_died(drop_pos: Vector2, chip_value: int)

enum EnemyType { GOBLIN, SKELETON_KNIGHT, GOBLIN_GOLEM, ELITE_DREAD_KNIGHT, BOSS_OVERLORD, ELITE_GOBLIN_WARBOSS, ELITE_SIEGE_OGRE }

# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0

const GOBLIN_WALK_SHEET := preload("res://assets/sprites/enemies/goblin_walk_sheet.png")
const SKELETON_WALK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_walk_sheet.png")
const GOBLIN_GOLEM_WALK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_walk_sheet.png")
const ELITE_KNIGHT_WALK_SHEET := preload("res://assets/sprites/enemies/elite_knight_walk_sheet.png")
const ELITE_GOBLIN_WALK_SHEET := preload("res://assets/sprites/enemies/elite_goblin_warboss_walk_sheet.png")
const ELITE_OGRE_WALK_SHEET := preload("res://assets/sprites/enemies/elite_siege_ogre_walk_sheet.png")
const BOSS_OVERLORD_WALK_SHEET := preload("res://assets/sprites/enemies/boss_overlord_walk_sheet.png")
const GOBLIN_ATTACK_SHEET := preload("res://assets/sprites/enemies/goblin_attack_sheet.png")
const SKELETON_ATTACK_SHEET := preload("res://assets/sprites/enemies/skeleton_knight_attack_sheet.png")
const GOBLIN_GOLEM_ATTACK_SHEET := preload("res://assets/sprites/enemies/enemy_golem_attack_sheet.png")
const ELITE_KNIGHT_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_knight_attack_sheet.png")
const ELITE_GOBLIN_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_goblin_warboss_attack_sheet.png")
const ELITE_OGRE_ATTACK_SHEET := preload("res://assets/sprites/enemies/elite_siege_ogre_attack_sheet.png")
const BOSS_OVERLORD_ATTACK_SHEET := preload("res://assets/sprites/enemies/boss_overlord_attack_sheet.png")
const BOSS_OVERLORD_SKILL_SHEET := preload("res://assets/sprites/enemies/boss_overlord_skill_sheet.png")
const VFX_BOSS_ABYSSAL_NOVA := preload("res://assets/sprites/vfx/vfx_boss_abyssal_nova.png")
const ENEMY_DEATH_SMOKE_SHEET := preload("res://assets/sprites/vfx/enemy_death_smoke.png")

@export var tex_goblin: Texture2D = preload("res://assets/sprites/enemies/goblin.png")
@export var tex_skeleton: Texture2D = preload("res://assets/sprites/enemies/skeleton_knight.png")
@export var tex_goblin_golem: Texture2D = preload("res://assets/sprites/enemies/EnemyGolem.png")
@export var tex_elite_knight: Texture2D = preload("res://assets/sprites/enemies/elite_knight.png")
@export var tex_elite_goblin_warboss: Texture2D = preload("res://assets/sprites/enemies/elite_goblin_warboss.png")
@export var tex_elite_siege_ogre: Texture2D = preload("res://assets/sprites/enemies/elite_siege_ogre.png")
@export var tex_boss_overlord: Texture2D = preload("res://assets/sprites/enemies/boss_overlord.png")

const ATTACK_SYNC_META_PATH: String = "res://assets/sprites/attack_sync_meta.json"
static var _attack_sync_cache: Dictionary = {}
static var _enemy_sf_cache: Dictionary = {}
static var _enemy_timing_cache: Dictionary = {}
static var _death_smoke_frames: SpriteFrames = null
static var _boss_nova_frames: SpriteFrames = null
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
			var boss_ramp := 1.0 + float(maxi(0, boss_cycle - 1)) * 0.22
			max_hp = 520.0 * wave_scale * boss_ramp
			move_speed = 32.0
			damage = 28.0 * wave_scale * boss_ramp
			attack_range = 46.0
			chip_reward = 680
			scale = Vector2.ONE * ARENA_ACTOR_SCALE * 1.25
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
	if type == EnemyType.BOSS_OVERLORD:
		shadow_rx = maxf(shadow_rx, 17.5)
	elif _is_elite_type(type) or type == EnemyType.GOBLIN_GOLEM:
		shadow_rx = maxf(shadow_rx, 15.0)
	_rebuild_shadow_shape(shadow_rx)
	_sync_shadow_position()
	hp = max_hp
	if type == EnemyType.BOSS_OVERLORD:
		AudioManager.play("explosion_large", 0.08, -5.0)
	elif type == EnemyType.SKELETON_KNIGHT or type == EnemyType.ELITE_DREAD_KNIGHT:
		AudioManager.play("zombie_groan", 0.12, -11.0)
	elif randf() < 0.45:
		AudioManager.play("creature_cry", 0.12, -11.0)
	if _hp_bar:
		if type == EnemyType.BOSS_OVERLORD:
			_hp_bar.scale = Vector2(2.35, 1.35)
		elif _is_elite_type(type):
			_hp_bar.scale = Vector2(1.6, 1.0)
		elif type == EnemyType.GOBLIN_GOLEM:
			_hp_bar.scale = Vector2(1.35, 1.0)
		elif type == EnemyType.SKELETON_KNIGHT:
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
		}.get(type, "goblin")
		var meta: Dictionary = _get_attack_sync_meta(slug)
		var atk_cols := clampi(int(round(float(attack_sheet.get_width()) / maxf(1.0, float(attack_sheet.get_height())))), 1, 16)
		var frame_count: int = clampi(int(meta.get("count", atk_cols)), 2, atk_cols)
		var strike_frame: int = clampi(int(meta.get("strike", 4)), 1, frame_count - 1)
		var atk_fps: float = 14.0 if type == EnemyType.BOSS_OVERLORD else 16.0
		dur = float(frame_count) / atk_fps
		strike_d = float(strike_frame) / atk_fps
		_add_sheet_anim_static(sf, "attack", attack_sheet, atk_cols, 1, frame_count, atk_fps, false)
	if type == EnemyType.BOSS_OVERLORD and BOSS_OVERLORD_SKILL_SHEET != null:
		var sk_cols := clampi(int(round(float(BOSS_OVERLORD_SKILL_SHEET.get_width()) / maxf(1.0, float(BOSS_OVERLORD_SKILL_SHEET.get_height())))), 1, 16)
		_add_sheet_anim_static(sf, "skill", BOSS_OVERLORD_SKILL_SHEET, sk_cols, 1, sk_cols, 12.0, false)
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

func _get_separation_force(group_name: String, min_dist: float = 38.0) -> Vector2:
	var push := Vector2.ZERO
	for other in get_tree().get_nodes_in_group(group_name):
		if other == self or not is_instance_valid(other):
			continue
		if other.get("is_dead") == true or other.get("stationed_on_tower") == true:
			continue
		var diff: Vector2 = global_position - other.global_position
		if absf(diff.x) > min_dist or absf(diff.y) > min_dist:
			continue
		var iso_diff := Vector2(diff.x, diff.y * 1.15)
		var d2 := iso_diff.length_squared()
		if d2 > 0.0001 and d2 < min_dist * min_dist:
			var d := sqrt(d2)
			push += diff.normalized() * ((min_dist - d) / min_dist)
	return push

func _is_inside_visible_frame() -> bool:
	var vp := get_viewport()
	if vp == null:
		return Rect2(20.0, 68.0, 920.0, 404.0).has_point(global_position)
	var screen_pos: Vector2 = vp.get_canvas_transform() * global_position
	# Match the visible combat HUD opening inside the thin outer pillars (58..902, 32..464) so sprites appear on screen before aggro.
	return Rect2(68.0, 40.0, 824.0, 424.0).has_point(screen_pos)


func set_approach_path(pts: Array, bridge_out: Vector2, gate_anc: Vector2) -> void:
	approach_waypoints.clear()
	_bridge_outer_pos = bridge_out
	_gate_anchor_pos = gate_anc
	_bridge_cross_started = false
	for i in range(pts.size()):
		if pts[i] is Vector2:
			var pt := pts[i] as Vector2
			if i == 0 and pt.distance_to(global_position) > 90.0:
				continue
			approach_waypoints.append(pt)
	if approach_waypoints.is_empty() and bridge_out != Vector2.ZERO:
		approach_waypoints.append(bridge_out)
	if gate_anc != Vector2.ZERO and (approach_waypoints.is_empty() or approach_waypoints[approach_waypoints.size() - 1].distance_to(gate_anc) > 10.0):
		approach_waypoints.append(gate_anc)
	_waypoint_index = 0
	while _waypoint_index < approach_waypoints.size() - 1 and global_position.distance_to(approach_waypoints[_waypoint_index]) < 36.0:
		_waypoint_index += 1


func _resolve_safe_move_goal(target: Node2D, raw_target_pos: Vector2) -> Vector2:
	if _bridge_outer_pos == Vector2.ZERO and approach_waypoints.is_empty():
		return raw_target_pos
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if _bridge_outer_pos != Vector2.ZERO and global_position.distance_to(_bridge_outer_pos) <= 28.0:
		_bridge_cross_started = true
	if map_node != null and map_node.has_method("is_on_any_bridge") and bool(map_node.is_on_any_bridge(global_position, 22.0)):
		_bridge_cross_started = true

	# Follow road waypoints strictly until near defenders or on bridge approach
	while _waypoint_index < approach_waypoints.size() - 1 and global_position.distance_to(approach_waypoints[_waypoint_index]) <= 34.0:
		_waypoint_index += 1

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
	var steer := Vector2.ZERO
	for obs in get_tree().get_nodes_in_group("map_obstacles"):
		if not (obs is Node2D) or not is_instance_valid(obs):
			continue
		var obs_node := obs as Node2D
		var obs_r := float(obs_node.get_meta("obstacle_radius", 10.0))
		var clear_r := obs_r + 20.0
		var diff := global_position - obs_node.global_position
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

	if enemy_type == EnemyType.BOSS_OVERLORD and _boss_skill_cooldown <= 0.0 and dist <= 96.0:
		_trigger_boss_abyssal_nova(to_target)
		return

	if dist > eff_range:
		var safe_goal := _resolve_safe_move_goal(target, target_pos)
		var enemy_min := 64.0 if enemy_type == EnemyType.BOSS_OVERLORD else (58.0 if (_is_elite_type(enemy_type) or enemy_type == EnemyType.GOBLIN_GOLEM) else 54.0)
		var sep := _get_separation_force("enemies", enemy_min) * 2.15 + _get_separation_force("player_units", 30.0) * 0.75
		var base_dir := (safe_goal - global_position).normalized()
		var prop_avoid := _get_prop_avoidance_dir(base_dir)
		var dir := (base_dir + sep + prop_avoid).normalized()
		# 2:1 Isometric Y-axis scaling
		velocity = Vector2(dir.x, dir.y * 0.5) * (move_speed * _slow_factor)
		move_and_slide()
		if _cached_map == null or not is_instance_valid(_cached_map):
			_cached_map = get_tree().get_first_node_in_group("arena_map")
		var map_node := _cached_map
		if map_node != null and map_node.has_method("push_outside_moat"):
			global_position = map_node.push_outside_moat(global_position, 10.0)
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
			if enemy_type == EnemyType.GOBLIN_GOLEM or _is_elite_type(enemy_type) or enemy_type == EnemyType.BOSS_OVERLORD:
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
	_boss_skill_cooldown = 6.5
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
		var slam_r := 62.0 if enemy_type == EnemyType.BOSS_OVERLORD else 44.0
		var hit_any_unit := false
		for u in get_tree().get_nodes_in_group("player_units"):
			if is_instance_valid(u) and not u.get("is_dead") and u.get("stationed_on_tower") != true:
				hit_any_unit = true
				if global_position.distance_to(u.global_position) <= slam_r:
					if u.has_method("take_damage"):
						u.take_damage(damage * (1.45 if enemy_type == EnemyType.BOSS_OVERLORD else 1.35))
		if not hit_any_unit:
			_damage_objective_in_radius(slam_r, 1.45 if enemy_type == EnemyType.BOSS_OVERLORD else 1.35)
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
	var nearest: Node2D = null
	var best_dist := INF
	var has_alive_units := false
	var has_castle := not get_tree().get_nodes_in_group("royal_castle").is_empty()
	for unit in get_tree().get_nodes_in_group("player_units"):
		if unit.get("is_dead") == true or unit.get("stationed_on_tower") == true:
			continue
		var unit_gate := str(unit.get("assigned_gate_id")) if unit.get("assigned_gate_id") != null else ""
		var d := global_position.distance_to(unit.global_position)
		if has_castle and target_gate_id != "" and unit_gate != "" and unit_gate != target_gate_id and d > 165.0:
			continue
		has_alive_units = true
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
	return nearest


func _spawn_death_smoke() -> void:
	if ENEMY_DEATH_SMOKE_SHEET == null:
		return
	var scene := get_tree().current_scene
	var layer: Node = scene.get_node_or_null("GroundVFX") if scene else null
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
	if layer == get_parent():
		vfx.z_index = -1
	layer.add_child(vfx)
	vfx.play("smoke")
	vfx.animation_finished.connect(func():
		if is_instance_valid(vfx):
			vfx.queue_free()
	)
