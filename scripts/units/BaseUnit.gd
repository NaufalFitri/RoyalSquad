class_name BaseUnit
extends CharacterBody2D

signal unit_died

var anim_sprite: AnimatedSprite2D
# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0
const PHOENIX_IDLE_SHEET := preload("res://assets/sprites/units/phoenix_idle_sheet.png")
const WYVERN_IDLE_SHEET := preload("res://assets/sprites/units/wyvern_idle_sheet.png")
const GOLEM_IDLE_SHEET := preload("res://assets/sprites/units/golem_idle_sheet.png")
const ELF_IDLE_SHEET := preload("res://assets/sprites/units/elf_idle_sheet.png")
const SUN_JOKER_IDLE_SHEET := preload("res://assets/sprites/units/sun_joker_idle_sheet.png")
const MOON_JOKER_IDLE_SHEET := preload("res://assets/sprites/units/moon_joker_idle_sheet.png")

const BASE_IDLE_SHEETS := {
	CardData.Suit.SPADE: WYVERN_IDLE_SHEET,
	CardData.Suit.HEART: PHOENIX_IDLE_SHEET,
	CardData.Suit.CLUB: GOLEM_IDLE_SHEET,
	CardData.Suit.DIAMOND: ELF_IDLE_SHEET,
}
const ASCENDED_FORM_PREFIX := {
	CardData.AscendedForm.STRAIGHT_AVATAR: "ascend",
	CardData.AscendedForm.GREATER_FLUSH: "greater",
	CardData.AscendedForm.FULL_HOUSE_PARAGON: "paragon",
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "sovereign",
	CardData.AscendedForm.ROYAL_MONARCH: "monarch",
}
const SUIT_SHEET_SLUG := {
	CardData.Suit.SPADE: "wyvern",
	CardData.Suit.HEART: "phoenix",
	CardData.Suit.CLUB: "golem",
	CardData.Suit.DIAMOND: "elf",
}

@export var tex_spade: Texture2D = preload("res://assets/sprites/units/Wyvern.png")
@export var tex_heart: Texture2D = preload("res://assets/sprites/units/Phoenix.png")
@export var tex_club: Texture2D = preload("res://assets/sprites/units/BaseGolem.png")
@export var tex_diamond: Texture2D = preload("res://assets/sprites/units/BaseElf.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var ai_controller: Node = $AIController2D

@export var arena_min: Vector2 = Vector2(180.0, 145.0)
@export var arena_max: Vector2 = Vector2(780.0, 418.0)

const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const PHOENIX_HEAL_AURA_SHEET := preload("res://assets/sprites/vfx/phoenix_heal_aura.png")
const SHADOW_BLINK_VFX_SHEET := preload("res://assets/sprites/vfx/shadow_blink_vfx.png")
const SEISMIC_SLAM_VFX_SHEET := preload("res://assets/sprites/vfx/seismic_slam_vfx.png")
const PIERCING_VOLLEY_VFX_SHEET := preload("res://assets/sprites/vfx/piercing_volley_vfx.png")
const PROJECTILE_BOLT_VFX_SHEET := preload("res://assets/sprites/vfx/projectile_bolt_vfx.png")
const ARCHER_ARROW_TEX := preload("res://assets/sprites/vfx/archer_arrow_vfx.png")
const PROJECTILE_ORB_VFX_SHEET := preload("res://assets/sprites/vfx/projectile_orb_vfx.png")
const IMPACT_BURST_VFX_SHEET := preload("res://assets/sprites/vfx/impact_burst_vfx.png")
const ATTACK_SYNC_META_PATH := "res://assets/sprites/attack_sync_meta.json"
static var _unit_attack_sync_cache: Dictionary = {}
const ASCENDED_NOVA_VFX_SHEET := preload("res://assets/sprites/vfx/ascended_nova_vfx.png")
const GREATER_TEMPEST_VFX_SHEET := preload("res://assets/sprites/vfx/greater_tempest_vfx.png")
const PARAGON_CONVERGENCE_VFX_SHEET := preload("res://assets/sprites/vfx/paragon_convergence_vfx.png")
const SOVEREIGN_DECREE_VFX_SHEET := preload("res://assets/sprites/vfx/sovereign_decree_vfx.png")
const MONARCH_CATACLYSM_VFX_SHEET := preload("res://assets/sprites/vfx/monarch_cataclysm_vfx.png")

const EVOLUTION_SKILL_NAMES := {
	CardData.AscendedForm.STRAIGHT_AVATAR: {
		CardData.Suit.SPADE: "Nightblade Lunge",
		CardData.Suit.HEART: "Sunburst Mending",
		CardData.Suit.CLUB: "Tectonic Crag",
		CardData.Suit.DIAMOND: "Gale Twinshot",
	},
	CardData.AscendedForm.GREATER_FLUSH: {
		CardData.Suit.SPADE: "Abyssal Ambush",
		CardData.Suit.HEART: "Verdant Renewal",
		CardData.Suit.CLUB: "Ironclad Quake",
		CardData.Suit.DIAMOND: "Starfall Barrage",
	},
	CardData.AscendedForm.FULL_HOUSE_PARAGON: {
		CardData.Suit.SPADE: "Twinfang Eclipse",
		CardData.Suit.HEART: "Harmonic Choir",
		CardData.Suit.CLUB: "Bastion Vortex",
		CardData.Suit.DIAMOND: "Prism Volley",
	},
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: {
		CardData.Suit.SPADE: "Phantom Guillotine",
		CardData.Suit.HEART: "Celestial Halo",
		CardData.Suit.CLUB: "Titan Rupture",
		CardData.Suit.DIAMOND: "Skyline Railshot",
	},
	CardData.AscendedForm.ROYAL_MONARCH: {
		CardData.Suit.SPADE: "Eclipse Execution",
		CardData.Suit.HEART: "Eternal Sunrise",
		CardData.Suit.CLUB: "Worldbreaker Slam",
		CardData.Suit.DIAMOND: "Crown Meteor Volley",
	},
}

const SUIT_VFX_TINT := {
	CardData.Suit.SPADE: Color(0.85, 0.55, 1.35, 1.0),
	CardData.Suit.HEART: Color(1.15, 0.95, 0.45, 1.0),
	CardData.Suit.CLUB: Color(1.2, 0.8, 0.4, 1.0),
	CardData.Suit.DIAMOND: Color(0.55, 1.15, 1.35, 1.0),
}

static func get_card_skill_name(data: CardData) -> String:
	if data == null:
		return "Shadow Blink"
	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_map: Dictionary = EVOLUTION_SKILL_NAMES.get(data.ascended_form, {})
		if form_map.has(data.suit):
			return str(form_map[data.suit])
	match data.suit:
		CardData.Suit.SPADE: return "Shadow Blink"
		CardData.Suit.HEART: return "Solar Pulse"
		CardData.Suit.CLUB: return "Seismic Slam"
		CardData.Suit.DIAMOND: return "Piercing Volley"
	return "Shadow Blink"
var _level_label: Label
var _hp_bar: PixelHealthBar
var _shadow_poly: Polygon2D
var _wave_signals_bound: bool = false
var _action_anim: String = ""
var _action_anim_timer: float = 0.0
var _attack_strike_delay: float = 0.24
var _attack_duration: float = 0.45
var _attack_hit_tween: Tween

var card_data: CardData
var slot_index: int = 0
var max_hp: float = 100.0
var hp: float = 100.0
var move_speed: float = 95.0
var attack_damage: float = 18.0
var attack_range: float = 70.0
var hive_link_active: bool = false

# Action inputs set by UnitAIController2D (or heuristic fallback)
var desired_move_dir: Vector2 = Vector2.ZERO
var dash_cooldown: float = 0.0
var skill_cooldown: float = 0.0
var skill_max_cooldown: float = 6.0

var is_dead: bool = false
var is_training_unit: bool = false
var stationed_on_tower: bool = false
var _respawn_timer: float = 0.0
const TRAINING_RESPAWN_DELAY: float = 2.0

signal unit_clicked(slot_index: int)

const DASH_STAMINA_COST := 15.0
var skill_stamina_cost: float = 35.0

var _dash_tween: Tween

var ring_state: String = "normal" # "normal", "hand", "fusion", "off"
var _rank_badge: PanelContainer

var is_hovered: bool = false
var _show_badge: bool = true

const BADGE_SUIT_TEXTURES := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/cards/Spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/cards/Heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/cards/Club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/cards/Diamond.png"),
}
const JOKER_SYM_PATH := "res://assets/sprites/ui/cards/jokerSym.png"
const STAR_SYM_PATH := "res://assets/sprites/ui/cards/star.png"

func _clamp_to_arena(pos: Vector2, allow_tower: bool = false) -> Vector2:
	var clamped := Vector2(
		clampf(pos.x, arena_min.x, arena_max.x),
		clampf(pos.y, arena_min.y, arena_max.y)
	)
	if not allow_tower and is_inside_tree():
		var tower := get_tree().get_first_node_in_group("tower")
		if tower != null and is_instance_valid(tower) and tower.has_method("push_outside_tower"):
			clamped = tower.push_outside_tower(clamped, 10.0)
	return clamped

func set_tower_stationed(stationed: bool, perch_pos: Vector2 = Vector2.ZERO) -> void:
	stationed_on_tower = stationed
	var col_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if stationed:
		collision_mask = 0
		if col_shape != null:
			col_shape.set_deferred("disabled", true)
		z_index = 20
		if perch_pos != Vector2.ZERO:
			snap_to_pedestal(perch_pos)
	else:
		collision_mask = 1
		if col_shape != null:
			col_shape.set_deferred("disabled", false)
		z_index = 0

func _ready() -> void:
	add_to_group("player_units")
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	input_pickable = true
	mouse_entered.connect(func():
		is_hovered = true
		_update_fusion_visuals()
	)
	mouse_exited.connect(func():
		is_hovered = false
		_update_fusion_visuals()
	)
	_setup_ground_shadow()
	_setup_health_bar()


func _setup_ground_shadow() -> void:
	if _shadow_poly != null and is_instance_valid(_shadow_poly):
		return
	_shadow_poly = Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(16):
		var a := (TAU / 16.0) * i
		pts.append(Vector2(cos(a) * 12.0, sin(a) * 5.2))
	_shadow_poly.polygon = pts
	_shadow_poly.position = Vector2(0.0, 2.0)
	_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.44)
	_shadow_poly.z_index = -1
	add_child(_shadow_poly)
	
func _build_sheet_frames(sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float = 12.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	_add_sheet_animation(sf, "idle", sheet, hframes, vframes, frame_count, fps, true)
	return sf


func _add_sheet_animation(sf: SpriteFrames, anim_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool) -> void:
	if sheet == null:
		return
	if not sf.has_animation(anim_name):
		sf.add_animation(anim_name)
	else:
		sf.clear(anim_name)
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

func set_badge_visible(show: bool, duration: float = 0.25) -> void:
	_show_badge = show
	if _rank_badge == null or card_data == null:
		return

	if _badge_tween and _badge_tween.is_valid():
		_badge_tween.kill()

	_badge_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if show:
		_rank_badge.visible = true
		_badge_tween.tween_property(_rank_badge, "modulate:a", 1.0, duration)
	else:
		_badge_tween.tween_property(_rank_badge, "modulate:a", 0.0, duration)
		_badge_tween.tween_callback(func():
			if is_instance_valid(_rank_badge) and not _show_badge:
				_rank_badge.visible = false
		)

func _setup_rank_badge() -> void:
	if _rank_badge == null:
		_rank_badge = PanelContainer.new()
		_rank_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rank_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

		# Compact light-parchment box
		var box_style := StyleBoxFlat.new()
		box_style.bg_color = Color(0.95, 0.91, 0.82, 0.95)
		box_style.border_color = Color(0.32, 0.22, 0.14, 0.95)
		box_style.set_border_width_all(1)
		box_style.set_corner_radius_all(2)
		box_style.content_margin_left = 2.0
		box_style.content_margin_right = 2.0
		box_style.content_margin_top = 1.0
		box_style.content_margin_bottom = 1.0
		_rank_badge.add_theme_stylebox_override("panel", box_style)

		var row := HBoxContainer.new()
		row.name = "Row"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 1)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rank_badge.add_child(row)

		add_child(_rank_badge)

	var hbox := _rank_badge.get_node("Row") as HBoxContainer
	# remove_child() BEFORE queue_free() so old nodes don't inflate minimum width!
	for child in hbox.get_children():
		hbox.remove_child(child)
		child.queue_free()

	if card_data == null:
		_rank_badge.visible = false
		return

	var is_red := (card_data.suit == CardData.Suit.HEART or card_data.suit == CardData.Suit.DIAMOND)
	var text_col := Color(0.55, 0.34, 0.05) if card_data.is_joker else (Color(0.72, 0.14, 0.16) if is_red else Color(0.14, 0.12, 0.16))

	# 1. Rank label (or "J" for Joker)
	var rank_lbl := Label.new()
	rank_lbl.text = "J" if card_data.is_joker else card_data.get_rank_label()
	rank_lbl.add_theme_font_size_override("font_size", 7)
	rank_lbl.add_theme_color_override("font_color", text_col)
	rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(rank_lbl)

	# 2. Suit or Joker icon
	var sym_tex: Texture2D = null
	if card_data.is_joker:
		if ResourceLoader.exists(JOKER_SYM_PATH):
			sym_tex = load(JOKER_SYM_PATH) as Texture2D
	else:
		sym_tex = BADGE_SUIT_TEXTURES.get(card_data.suit)

	if sym_tex != null:
		var sym_icon := TextureRect.new()
		sym_icon.texture = sym_tex
		sym_icon.custom_minimum_size = Vector2(9.0, 9.0)
		sym_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sym_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sym_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sym_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sym_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sym_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(sym_icon)

	# 3. Star icon + tier number (when evolution_tier > 1)
	if card_data.evolution_tier > 1:
		if ResourceLoader.exists(STAR_SYM_PATH):
			var star_icon := TextureRect.new()
			star_icon.texture = load(STAR_SYM_PATH) as Texture2D
			star_icon.custom_minimum_size = Vector2(8.0, 8.0)
			star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			star_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			star_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hbox.add_child(star_icon)

		var tier_lbl := Label.new()
		tier_lbl.text = "%d" % card_data.evolution_tier
		tier_lbl.add_theme_font_size_override("font_size", 7)
		tier_lbl.add_theme_color_override("font_color", Color(0.62, 0.38, 0.04))
		tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(tier_lbl)

	# 4. Excluded from fusion indicator
	if card_data.exclude_from_fusion:
		var off_lbl := Label.new()
		off_lbl.text = "OFF"
		off_lbl.add_theme_font_size_override("font_size", 6)
		off_lbl.add_theme_color_override("font_color", Color(0.35, 0.35, 0.42))
		off_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(off_lbl)

	# Force shrink-to-fit immediately
	hbox.reset_size()
	_rank_badge.reset_size()
	var min_s := _rank_badge.get_combined_minimum_size()
	_rank_badge.size = min_s
	_rank_badge.position.x = -min_s.x * 0.5
	_rank_badge.visible = _show_badge
	_rank_badge.modulate.a = 1.0 if _show_badge else 0.0

var _badge_tween: Tween

func _setup_health_bar() -> void:
	_hp_bar = PixelHealthBar.new()
	_hp_bar.position = Vector2(0.0, -21.0) # Sits right below Lv.X badge (-34.0) and above sprite
	add_child(_hp_bar)

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board and board.is_selecting_fusion_target:
			var eligible: Array = board.current_hand_result.get("slot_indices", [])
			if slot_index in eligible:
				board.is_selecting_fusion_target = false
				board.execute_royal_fusion(slot_index)
				get_viewport().set_input_as_handled()
			return
		if event.double_click:
			unit_clicked.emit(slot_index)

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

func _resolve_visual_hand_rank() -> int:
	if card_data == null:
		return 0
	if card_data.highest_fusion_hand > 0:
		return card_data.highest_fusion_hand
	match card_data.ascended_form:
		CardData.AscendedForm.ROYAL_MONARCH: return 9
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: return 8
		CardData.AscendedForm.FULL_HOUSE_PARAGON: return 6
		CardData.AscendedForm.GREATER_FLUSH: return 5
		CardData.AscendedForm.STRAIGHT_AVATAR: return 4
	if card_data.evolution_tier >= 7: return 9
	if card_data.evolution_tier == 6: return 8
	if card_data.evolution_tier == 5: return 7
	if card_data.evolution_tier == 4: return 3
	if card_data.evolution_tier == 3: return 2
	if card_data.evolution_tier == 2: return 1
	return 0


func _update_fusion_visuals() -> void:
	if card_data == null:
		return

	var hand_rank := _resolve_visual_hand_rank()
	var show_outline := is_hovered or hand_rank > 0 or card_data.evolution_tier > 1
	var outline_col := Color(0.25, 0.85, 1.0, 1.0)
	var outline_col_b := Color(0.88, 0.28, 1.0, 1.0)
	var outline_mode := 0

	if is_hovered:
		outline_col = Color.WHITE
		outline_mode = 0
	elif hand_rank >= 9 or card_data.ascended_form == CardData.AscendedForm.ROYAL_MONARCH:
		outline_col = Color(1.0, 0.3, 0.4, 1.0)
		outline_mode = 2 # Animated moving rainbow for Monarch
	elif hand_rank == 8 or card_data.ascended_form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
		outline_col = Color(0.22, 0.92, 1.0, 1.0)
		outline_col_b = Color(0.88, 0.28, 1.0, 1.0)
		outline_mode = 1 # Two-color animated gradient for Sovereign
	elif hand_rank == 7:
		outline_col = Color(1.0, 0.48, 0.14, 1.0) # Four of a Kind: Flame Orange
	elif hand_rank == 6:
		outline_col = Color(1.0, 0.26, 0.56, 1.0) # Paragon: Crimson Rose
	elif hand_rank == 5:
		outline_col = Color(0.76, 0.34, 1.0, 1.0) # Greater: Vivid Violet
	elif hand_rank == 4 or hand_rank == 2:
		outline_col = Color(1.0, 0.82, 0.2, 1.0) # Straight / Two Pair: Radiant Gold
	elif hand_rank == 3:
		outline_col = Color(0.28, 0.94, 0.56, 1.0) # Three of a Kind: Emerald
	elif hand_rank == 1 or card_data.evolution_tier == 2:
		outline_col = Color(0.25, 0.85, 1.0, 1.0) # Pair: Cyan

	for target_node in [sprite, anim_sprite]:
		if target_node == null:
			continue
		var mat := target_node.material as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = FUSION_OUTLINE_SHADER
			target_node.material = mat
		mat.set_shader_parameter("outline_width", 1.0 if show_outline else 0.0)
		if show_outline:
			mat.set_shader_parameter("outline_color", outline_col)
			mat.set_shader_parameter("outline_color_b", outline_col_b)
			mat.set_shader_parameter("outline_mode", outline_mode)
		


func setup_from_card(data: CardData, assigned_slot: int) -> void:
	card_data = data
	slot_index = assigned_slot
	
	if sprite == null:
		sprite = $Sprite2D
	if attack_timer == null:
		attack_timer = $AttackTimer
	if ai_controller == null:
		ai_controller = get_node_or_null("AIController2D")
	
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
			skill_max_cooldown = 6.0
			skill_stamina_cost = 25.0
		CardData.Suit.HEART: # Medic (Golden Phoenix)
			sprite.texture = tex_heart
			max_hp = 90.0 * rank_mult * tier_mult
			move_speed = 105.0
			attack_damage = 14.0 * rank_mult * tier_mult
			attack_range = 85.0
			attack_timer.wait_time = 0.75
			skill_max_cooldown = 7.0
			skill_stamina_cost = 30.0
		CardData.Suit.CLUB: # Bruiser (Stone Golem)
			sprite.texture = tex_club
			max_hp = 165.0 * rank_mult * tier_mult
			move_speed = 75.0
			attack_damage = 22.0 * rank_mult * tier_mult
			attack_range = 38.0
			attack_timer.wait_time = 0.9
			skill_max_cooldown = 6.0
			skill_stamina_cost = 25.0
		CardData.Suit.DIAMOND: # Marksman (Arcane Archer)
			sprite.texture = tex_diamond
			max_hp = 80.0 * rank_mult * tier_mult
			move_speed = 95.0
			attack_damage = 26.0 * rank_mult * tier_mult
			attack_range = 140.0
			attack_timer.wait_time = 0.85
			skill_max_cooldown = 5.0
			skill_stamina_cost = 25.0
			
	max_hp += data.bonus_hp
	attack_damage += data.bonus_atk

	sprite.modulate = Color.WHITE
	var used_custom_sprite := false

	# --- 1. JOKER & ASCENDED FORM SPRITE OVERRIDES ---
	if data.is_joker:
		var joker_path := "res://assets/sprites/units/moonJoker.png" if data.card_name.to_lower().contains("moon") else "res://assets/sprites/units/sunJoker.png"
		if ResourceLoader.exists(joker_path):
			sprite.texture = load(joker_path) as Texture2D
			used_custom_sprite = true
		else:
			sprite.modulate = Color(1.4, 1.25, 0.5)
	elif data.ascended_form != CardData.AscendedForm.NONE:
		var suit_name: String = {
			CardData.Suit.SPADE: "Wyvern",
			CardData.Suit.HEART: "Phoenix",
			CardData.Suit.CLUB: "Golem",
			CardData.Suit.DIAMOND: "Elf",
		}.get(data.suit, "Wyvern")
		var form_prefix: String = {
			CardData.AscendedForm.STRAIGHT_AVATAR: "Ascend",
			CardData.AscendedForm.GREATER_FLUSH: "Greater",
			CardData.AscendedForm.FULL_HOUSE_PARAGON: "Paragon",
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "Sovereign",
			CardData.AscendedForm.ROYAL_MONARCH: "Monarch",
		}.get(data.ascended_form, "")

		if form_prefix != "":
			var path := "res://assets/sprites/units/%s%s.png" % [form_prefix, suit_name]
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				sprite.texture = _get_sheet_frame(tex, 4, 4, 0) # Frame 0 for 4x4 sheets, full image for 64x64 Elf
				used_custom_sprite = true

	# Fallback tint only if the custom sprite file isn't found yet
	if not used_custom_sprite and not data.is_joker:
		match data.ascended_form:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				sprite.modulate = Color(0.85, 1.25, 1.35)
			CardData.AscendedForm.GREATER_FLUSH:
				sprite.modulate = Color(1.25, 1.15, 0.75)
			CardData.AscendedForm.FULL_HOUSE_PARAGON:
				sprite.modulate = Color(1.25, 0.85, 1.35)
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				sprite.modulate = Color(1.45, 0.75, 1.45)
			CardData.AscendedForm.ROYAL_MONARCH:
				sprite.modulate = Color(1.6, 1.35, 0.5)
	
	# --- 2. IDLE ANIMATION SHEETS (base suits, jokers, and ascended forms) ---
	var idle_frames: SpriteFrames = _resolve_idle_frames(data)

	if idle_frames != null:
		if anim_sprite == null:
			anim_sprite = AnimatedSprite2D.new()
			anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim_sprite.position = sprite.position
			anim_sprite.offset = sprite.offset
			anim_sprite.scale = sprite.scale
			anim_sprite.animation_finished.connect(_on_anim_sprite_finished)
			add_child(anim_sprite)
		_action_anim = ""
		_action_anim_timer = 0.0
		anim_sprite.sprite_frames = idle_frames
		anim_sprite.modulate = sprite.modulate
		anim_sprite.visible = true
		anim_sprite.play("idle")
		sprite.visible = false
	else:
		if anim_sprite != null:
			anim_sprite.visible = false
		sprite.visible = true

	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	
	scale = Vector2.ONE * ARENA_ACTOR_SCALE * (1.0 + clampf(float(data.evolution_tier - 1), 0.0, 6.0) * 0.04)
	if _shadow_poly and is_instance_valid(_shadow_poly):
		if data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART:
			_shadow_poly.scale = Vector2(0.88, 0.88)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.36)
		elif data.suit == CardData.Suit.CLUB:
			_shadow_poly.scale = Vector2(1.18, 1.15)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.48)
		else:
			_shadow_poly.scale = Vector2(0.95, 0.95)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.42)
	if not _wave_signals_bound:
		var board_ref := get_tree().get_first_node_in_group("board_manager")
		if board_ref and board_ref.get("wave_spawner") != null:
			var ws: Node = board_ref.get("wave_spawner") as Node
			if ws:
				if ws.has_signal("combat_phase_started"):
					ws.combat_phase_started.connect(func(_w): queue_redraw())
				if ws.has_signal("prep_phase_started"):
					ws.prep_phase_started.connect(func(_w): queue_redraw())
				_wave_signals_bound = true
	if ai_controller and ai_controller.has_method("set_suit"):
		ai_controller.set_suit(data.suit)
		var board := get_tree().get_first_node_in_group("board_manager")
		if board == null or board.get("training_mode") != true:
			if ai_controller.has_method("load_suit_policy"):
				ai_controller.load_suit_policy(data.suit, "500k")
	_update_fusion_visuals()
	_setup_rank_badge()
	_align_head_ui()
	queue_redraw()

func _resolve_idle_frames(data: CardData) -> SpriteFrames:
	var sf: SpriteFrames = null
	if data.is_joker:
		var joker_sheet: Texture2D = MOON_JOKER_IDLE_SHEET if data.card_name.to_lower().contains("moon") else SUN_JOKER_IDLE_SHEET
		sf = _build_sheet_frames(joker_sheet, 5, 4, 17, 10.0)
	elif data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "")
		if form_prefix != "" and suit_slug != "":
			var sheet_path := "res://assets/sprites/units/%s_%s_idle_sheet.png" % [form_prefix, suit_slug]
			if ResourceLoader.exists(sheet_path):
				var tex := load(sheet_path) as Texture2D
				sf = _build_sheet_frames(tex, 3, 3, 9, 9.0)
	else:
		var base_sheet: Texture2D = BASE_IDLE_SHEETS.get(data.suit)
		if base_sheet != null:
			var fps := 12.0 if (data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART) else 10.0
			sf = _build_sheet_frames(base_sheet, 5, 4, 17, fps)

	if sf == null:
		return null

	var move_sheet := _resolve_action_sheet(data, "move")
	if move_sheet != null:
		var move_fps := 13.0 if (data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART) else 11.5
		_add_sheet_animation(sf, "move", move_sheet, 9, 1, 9, move_fps, true)

	var dash_sheet := _resolve_action_sheet(data, "dash")
	if dash_sheet != null:
		var dash_fps := 26.0 if data.ascended_form != CardData.AscendedForm.NONE else 20.0
		_add_sheet_animation(sf, "dash", dash_sheet, 9, 1, 9, dash_fps, false)

	var attack_sheet := _resolve_action_sheet(data, "attack")
	if attack_sheet != null:
		var atk_key := _get_attack_sheet_key(data)
		var sync_meta: Dictionary = _get_unit_attack_sync_meta(atk_key)
		var frame_count: int = clampi(int(sync_meta.get("count", 9)), 2, 9)
		var strike_frame: int = clampi(int(sync_meta.get("strike", 4)), 1, frame_count - 1)
		var wait_t: float = attack_timer.wait_time if attack_timer else 0.75
		var target_dur: float = clampf(wait_t * 0.72, 0.28, 0.46)
		var atk_fps: float = float(frame_count) / target_dur
		_attack_duration = target_dur
		_attack_strike_delay = float(strike_frame) / atk_fps
		_add_sheet_animation(sf, "attack", attack_sheet, 9, 1, frame_count, atk_fps, false)

	var skill_sheet := _resolve_action_sheet(data, "skill")
	if skill_sheet != null:
		_add_sheet_animation(sf, "skill", skill_sheet, 9, 1, 9, 16.0, false)

	return sf


func _get_attack_sheet_key(data: CardData) -> String:
	if data.is_joker:
		return "moon_joker" if data.card_name.to_lower().contains("moon") else "sun_joker"
	var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "wyvern")
	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		if form_prefix != "":
			var key := "%s_%s" % [form_prefix, suit_slug]
			var p := "res://assets/sprites/units/%s_attack_sheet.png" % key
			if ResourceLoader.exists(p):
				return key
	return suit_slug


static func _get_unit_attack_sync_meta(key: String) -> Dictionary:
	if _unit_attack_sync_cache.is_empty() and FileAccess.file_exists(ATTACK_SYNC_META_PATH):
		var raw := FileAccess.get_file_as_string(ATTACK_SYNC_META_PATH)
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) == TYPE_DICTIONARY:
			_unit_attack_sync_cache = parsed
	return _unit_attack_sync_cache.get(key, {})


func _resolve_action_sheet(data: CardData, action_slug: String) -> Texture2D:
	if data.is_joker:
		var joker_slug := "moon_joker" if data.card_name.to_lower().contains("moon") else "sun_joker"
		var j_path := "res://assets/sprites/units/%s_%s_sheet.png" % [joker_slug, action_slug]
		if ResourceLoader.exists(j_path):
			return load(j_path) as Texture2D
		return null

	var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "")
	if suit_slug == "":
		return null

	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		if form_prefix != "":
			var asc_path := "res://assets/sprites/units/%s_%s_%s_sheet.png" % [form_prefix, suit_slug, action_slug]
			if ResourceLoader.exists(asc_path):
				return load(asc_path) as Texture2D
			# Keep evolved unit silhouette intact during dash/skill instead of reverting to tier-1 base sprite.
			var fallback_action := "move" if action_slug == "dash" else "attack"
			var asc_fallback := "res://assets/sprites/units/%s_%s_%s_sheet.png" % [form_prefix, suit_slug, fallback_action]
			if ResourceLoader.exists(asc_fallback):
				return load(asc_fallback) as Texture2D

	var base_path := "res://assets/sprites/units/%s_%s_sheet.png" % [suit_slug, action_slug]
	if ResourceLoader.exists(base_path):
		return load(base_path) as Texture2D
	return null


func _play_action_anim(anim_name: String, duration_fallback: float = 0.6) -> void:
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	if not anim_sprite.sprite_frames.has_animation(anim_name):
		return
	_action_anim = anim_name
	_action_anim_timer = duration_fallback
	anim_sprite.play(anim_name)


func _on_anim_sprite_finished() -> void:
	if _action_anim == "":
		return
	_action_anim = ""
	_action_anim_timer = 0.0
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	if _is_combat_active() and velocity.length() > 5.0 and anim_sprite.sprite_frames.has_animation("move"):
		anim_sprite.play("move")
	elif anim_sprite.sprite_frames.has_animation("idle"):
		anim_sprite.play("idle")

func _set_visual_flip_h(flipped: bool) -> void:
	if sprite:
		sprite.flip_h = flipped
	if anim_sprite:
		anim_sprite.flip_h = flipped

func _set_visual_rotation(angle: float) -> void:
	if sprite:
		sprite.rotation = angle
	if anim_sprite:
		anim_sprite.rotation = angle

func _set_visual_modulate(col: Color) -> void:
	if sprite:
		sprite.modulate = col
	if anim_sprite:
		anim_sprite.modulate = col

func _get_sheet_frame(tex: Texture2D, hframes: int = 4, vframes: int = 4, index: int = 0) -> Texture2D:
	if tex == null:
		return null
	# If it's already a small 64x64 single sprite, return it as-is!
	if tex.get_width() <= 64 and tex.get_height() <= 64:
		return tex
	var frame_w := int(tex.get_width() / hframes)
	var frame_h := int(tex.get_height() / vframes)
	var col := index % hframes
	var row := int(index / hframes)
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
	return atlas

func _draw() -> void:
	if _is_combat_active() and not is_training_unit:
		return
	var ring_col := Color(0.45, 0.42, 0.55, 0.45) # Default subtle ground ring
	var width := 1.5
	if ring_state == "hand":
		ring_col = Color(1.0, 0.82, 0.25, 0.95)   # Gold = part of active poker hand
		width = 2.0
	elif ring_state == "fusion":
		ring_col = Color(0.3, 1.0, 0.9, 1.0)      # Cyan = clickable fusion target
		width = 2.5
	elif ring_state == "off":
		ring_col = Color(0.35, 0.35, 0.42, 0.45)  # Dimmed = excluded from fusion

	draw_set_transform(Vector2(0, 12), 0.0, Vector2(1.0, 0.42)) # Perspective oval
	draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 24, ring_col, width)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func activate_squad_awakening(hand_type: int) -> void:
	hive_link_active = true
	attack_damage *= 1.35
	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	_set_visual_modulate(Color(1.3, 1.2, 0.7))
	if not is_training_unit:
		AudioManager.play("wave_clear", 0.0, -2.0)
	_update_fusion_visuals()

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		if is_training_unit:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				_respawn_training_unit()
		return
		
	if not _is_combat_active():
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		_action_anim = ""
		_action_anim_timer = 0.0
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		return

	if stationed_on_tower:
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		global_position = _clamp_to_arena(global_position, true)
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		return
	
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	if _action_anim != "":
		_action_anim_timer -= delta
		if _action_anim_timer <= 0.0:
			_action_anim = ""
		elif _action_anim == "attack" or _action_anim == "skill":
			velocity = Vector2.ZERO
			_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 12.0))
			return
	
	if ai_controller == null or ai_controller.heuristic == "human":
		_apply_fallback_tactics()
	
	var ally_sep := _get_separation_force("player_units", 28.0) * 0.95
	var enemy_sep := _get_separation_force("enemies", 26.0) * 1.15
	var final_dir := (desired_move_dir + ally_sep + enemy_sep).limit_length(1.0)
	var iso_velocity := Vector2(final_dir.x, final_dir.y * 0.5) * move_speed
	velocity = iso_velocity
	move_and_slide()
	global_position = _clamp_to_arena(global_position)
	
	if absf(desired_move_dir.x) > 0.1 and _action_anim == "":
		_set_visual_flip_h(desired_move_dir.x < 0.0)
	
	var is_moving := velocity.length() > 5.0
	if anim_sprite and anim_sprite.sprite_frames and _action_anim == "":
		var desired_locomotion := "move" if (is_moving and anim_sprite.sprite_frames.has_animation("move")) else "idle"
		if anim_sprite.animation != desired_locomotion or not anim_sprite.is_playing():
			anim_sprite.play(desired_locomotion)

	var has_move_clip := anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("move")
	if is_moving:
		var lean_amp := 0.025 if has_move_clip else 0.07
		_set_visual_rotation(sin(Time.get_ticks_msec() * 0.015) * lean_amp)
	else:
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))

func _is_combat_active() -> bool:
	if is_training_unit:
		return true
	var board := get_tree().get_first_node_in_group("board_manager")
	if board and board.get("wave_spawner") != null:
		return board.wave_spawner.is_wave_active
	return true

func _on_attack_timer_timeout() -> void:
	if is_dead:
		return
	if not _is_combat_active():
		return
	if card_data and card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self and not injured.is_dead and injured.hp < injured.max_hp:
			_set_visual_flip_h((injured.global_position.x - global_position.x) < 0.0)
			if anim_sprite:
				anim_sprite.frame = 0
			_play_action_anim("attack", _attack_duration + 0.04)
			if _attack_hit_tween and _attack_hit_tween.is_valid():
				_attack_hit_tween.kill()
			_attack_hit_tween = create_tween()
			_attack_hit_tween.tween_interval(_attack_strike_delay)
			_attack_hit_tween.tween_callback(_apply_synced_unit_heal.bind(injured.get_instance_id()))
			return

	var target := _find_nearest_enemy()
	if target and global_position.distance_to(target.global_position) <= attack_range:
		_set_visual_flip_h((target.global_position.x - global_position.x) < 0.0)
		if anim_sprite:
			anim_sprite.frame = 0
		_play_action_anim("attack", _attack_duration + 0.04)
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		_attack_hit_tween = create_tween()
		_attack_hit_tween.tween_interval(_attack_strike_delay)
		_attack_hit_tween.tween_callback(_apply_synced_unit_attack.bind(target.get_instance_id()))


func _apply_synced_unit_heal(ally_id: int) -> void:
	if is_dead or not _is_combat_active():
		return
	var injured: BaseUnit = instance_from_id(ally_id) as BaseUnit if is_instance_id_valid(ally_id) else null
	if injured == null or not is_instance_valid(injured) or injured.is_dead or injured.hp >= injured.max_hp:
		injured = _find_lowest_hp_ally()
	if injured == null or injured == self or injured.is_dead or injured.hp >= injured.max_hp:
		return
	injured.heal(attack_damage * 1.2)
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		board.add_squad_stamina(5.0)
	if not is_training_unit:
		AudioManager.play("hand_synergy", 0.12, -8.0)
	_flash_attack_lunge(injured.global_position, Color(0.4, 1.0, 0.6))
	_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, global_position + Vector2(0.0, -14.0), injured.global_position + Vector2(0.0, -12.0), Color(0.55, 1.35, 0.75), 0.72, 3, 3, 8, 0.12)
	if ai_controller and ai_controller.has_method("reward_heal"):
		ai_controller.reward_heal()


func _apply_synced_unit_attack(target_id: int) -> void:
	if is_dead or not _is_combat_active():
		return
	var target: Node2D = instance_from_id(target_id) as Node2D if is_instance_id_valid(target_id) else null
	if target == null or not is_instance_valid(target) or global_position.distance_to(target.global_position) > attack_range + 30.0:
		target = _find_nearest_enemy()
	if target == null or not is_instance_valid(target) or global_position.distance_to(target.global_position) > attack_range + 30.0:
		return
	if not is_training_unit and card_data:
		if card_data.is_joker:
			AudioManager.play("arcane_shot", 0.10, -8.0)
		else:
			match card_data.suit:
				CardData.Suit.DIAMOND:
					AudioManager.play("bow_snap", 0.12, -6.0)
				CardData.Suit.SPADE:
					AudioManager.play("stab", 0.14, -6.0)
				CardData.Suit.CLUB:
					AudioManager.play("rock_impact", 0.14, -6.0)
				CardData.Suit.HEART:
					AudioManager.play("fire_whoosh", 0.12, -7.0)
	_flash_attack_lunge(target.global_position, Color.WHITE)
	if card_data:
		var from_p := global_position + Vector2(0.0, -14.0)
		var to_p := target.global_position + Vector2(0.0, -12.0)
		if card_data.suit == CardData.Suit.DIAMOND:
			var arrow_tint: Color = Color(1.25, 1.05, 0.55) if card_data.ascended_form != CardData.AscendedForm.NONE else Color(1.0, 1.15, 1.2)
			_spawn_projectile_vfx(ARCHER_ARROW_TEX, from_p, to_p, arrow_tint, 0.65, 1, 1, 1, 0.10)
		elif card_data.suit == CardData.Suit.HEART or card_data.is_joker:
			var orb_tint: Color = Color(0.95, 0.6, 1.35) if (card_data.is_joker and card_data.card_name.to_lower().contains("moon")) else Color(1.25, 1.05, 0.6)
			_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, from_p, to_p, orb_tint, 0.72, 3, 3, 8, 0.12)
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		board.add_squad_stamina(5.0)
	if target.has_method("take_damage"):
		var killed: bool = target.take_damage(attack_damage)
		if killed and ai_controller and ai_controller.has_method("reward_kill"):
			ai_controller.reward_kill()

func take_damage(amount: float) -> bool:
	if is_dead:
		return false
	hp -= amount
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	if ai_controller and ai_controller.has_method("reward_damage"):
		ai_controller.reward_damage(amount / max_hp)
	
	if hp <= 0.0:
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		if not is_training_unit:
			AudioManager.play("enemy_die", 0.12, -3.0)
		FloatingText.spawn(get_parent(), global_position, "FALLEN", Color(1.0, 0.4, 0.4), true)
		unit_died.emit()
		if is_training_unit:
			is_dead = true
			_respawn_timer = TRAINING_RESPAWN_DELAY
			visible = false
			set_collision_layer_value(2, false)
			remove_from_group("player_units")
			if ai_controller:
				ai_controller.reward -= 2.0 # Extra death penalty so it values survival!
				ai_controller.done = true
		else:
			queue_free()
		return true
	
	if not is_training_unit:
		if card_data != null and card_data.suit == CardData.Suit.CLUB:
			AudioManager.play("shield_metal", 0.12, -10.0)
		else:
			AudioManager.play("hit_melee", 0.14, -11.0)
	var base_color := Color(1.3, 1.2, 0.7) if hive_link_active else Color.WHITE
	_set_visual_modulate(Color(1.8, 0.4, 0.4))
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.35, 0.35))
	queue_redraw()
	var tween := create_tween().set_parallel(true)
	if sprite:
		tween.tween_property(sprite, "modulate", base_color, 0.08)
	if anim_sprite:
		tween.tween_property(anim_sprite, "modulate", base_color, 0.08)
	return false

func revive_at(pos: Vector2) -> void:
	is_dead = false
	visible = true
	global_position = pos
	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	dash_cooldown = 0.0
	skill_cooldown = 0.0
	set_collision_layer_value(2, true)
	if not is_in_group("player_units"):
		add_to_group("player_units")
		
# Add this helper in BaseUnit.gd:
func _align_head_ui() -> void:
	var top_y := -20.0
	if sprite and sprite.texture:
		var tex_h := sprite.texture.get_height() * absf(sprite.scale.y)
		top_y = sprite.position.y - (tex_h * 0.5 if sprite.centered else tex_h)

	if _hp_bar:
		_hp_bar.position = Vector2(0.0, top_y - 9.0) # 2px gap right above the sprite's head
	if _rank_badge:
		var badge_size := _rank_badge.get_combined_minimum_size()
		_rank_badge.size = badge_size
		_rank_badge.position = Vector2(-badge_size.x * 0.5, top_y - badge_size.y - 16.0)
		
func _respawn_training_unit() -> void:
	var spawn_pos := _clamp_to_arena(Vector2(480.0, 260.0))
	var board := get_tree().get_first_node_in_group("board_manager")
	if board and "pedestal_markers" in board and slot_index < board.pedestal_markers.size():
		spawn_pos = board.pedestal_markers[slot_index].global_position
	
	if ai_controller:
		ai_controller.reset()
	revive_at(spawn_pos)
	
func _exit_tree() -> void:
	if ai_controller:
		var sync_node := get_tree().root.find_child("Sync", true, false)
		if sync_node and "agents_inference" in sync_node:
			sync_node.agents_inference.erase(ai_controller)
	if is_training_unit:
		push_error("TRAINING UNIT FREED! Stack trace:")
		print_stack()

func trigger_dash() -> void:
	if stationed_on_tower or is_dead or not _is_combat_active() or dash_cooldown > 0.0 or desired_move_dir == Vector2.ZERO:
		return

	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		var nearest_enemy_dist := _get_nearest_enemy_distance()
		if not board.spend_stamina(DASH_STAMINA_COST):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("dash", false)
			return
		if ai_controller and is_training_unit:
			ai_controller.notify_stamina_attempt("dash", true, nearest_enemy_dist)

	dash_cooldown = 2.2
	var start_pos := global_position
	var dash_dir := Vector2(desired_move_dir.x, desired_move_dir.y * 0.5).normalized()
	var target_pos := _clamp_to_arena(global_position + dash_dir * 38.0)
	var actual_dist := start_pos.distance_to(target_pos)

	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	_dash_tween = create_tween()
	_dash_tween.tween_property(self, "global_position", target_pos, 0.12)
	if absf(dash_dir.x) > 0.05:
		_set_visual_flip_h(dash_dir.x < 0.0)
	_play_action_anim("dash", 0.36)
	_spawn_dash_afterimages(start_pos, target_pos)
	
	# Reward/penalize dash timing during training!
	if ai_controller and is_training_unit:
		var enemy := _find_nearest_enemy()
		if actual_dist < 15.0:
			ai_controller.reward -= 0.30 # Dashed straight into arena wall!
		elif enemy:
			var dist_before := global_position.distance_to(enemy.global_position)
			var dist_after := target_pos.distance_to(enemy.global_position)
			var is_ranged := (card_data.suit == CardData.Suit.DIAMOND or card_data.suit == CardData.Suit.HEART)
			
			if is_ranged and dist_before < 48.0 and dist_after > dist_before:
				ai_controller.reward += 0.45 # Clean kite/peel away from melee threat!
			elif not is_ranged and dist_before > 50.0 and dist_before <= 130.0 and dist_after < dist_before:
				ai_controller.reward += 0.35 # Clean gap-closer!
			elif (hp / maxf(1.0, max_hp)) < 0.45 and dist_after > dist_before:
				ai_controller.reward += 0.40 # Low-HP retreat!
			else:
				ai_controller.reward -= 0.25 # Pointless dash!
		else:
			ai_controller.reward -= 0.25 # Dashing with no enemies around!
	
	if not is_training_unit:
		AudioManager.play("dash" if randf() < 0.5 else "whoosh", 0.10, -4.0)

func snap_to_pedestal(pos: Vector2) -> void:
	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	if _attack_hit_tween and _attack_hit_tween.is_valid():
		_attack_hit_tween.kill()
	desired_move_dir = Vector2.ZERO
	velocity = Vector2.ZERO
	global_position = pos
	_set_visual_flip_h(false)
	_set_visual_rotation(0.0)
	if sprite:
		sprite.position = Vector2.ZERO
	if anim_sprite:
		anim_sprite.position = Vector2.ZERO
	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
		
# 4. Update reset_units_to_pedestals() in ArenaBoardManager.gd:

func _get_nearest_enemy_distance() -> float:
	var min_dist := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var d := global_position.distance_to(enemy.global_position)
		if d < min_dist:
			min_dist = d
	return min_dist

func trigger_skill() -> void:
	if is_dead or not _is_combat_active() or skill_cooldown > 0.0 or card_data == null:
		return
	skill_cooldown = skill_max_cooldown
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		if not board.spend_stamina(skill_stamina_cost):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("skill", false)
			return
		# After executing the suit skill and counting `targets_affected`:
	
	_play_action_anim("skill", 0.62)
	var targets_affected: int = 0
	if card_data.ascended_form != CardData.AscendedForm.NONE:
		targets_affected = _trigger_ascended_skill(card_data.ascended_form)
	else:
		match card_data.suit:
			CardData.Suit.SPADE:
				if not is_training_unit:
					AudioManager.play("whoosh_2", 0.08, -3.0)
					AudioManager.play("stab", 0.08, -2.0)
				FloatingText.spawn(get_parent(), global_position, "SHADOW BLINK!", Color(0.8, 0.45, 1.0), true)
				targets_affected = _skill_shadow_blink()
			CardData.Suit.HEART:
				if not is_training_unit:
					AudioManager.play("fire_whoosh", 0.08, -3.0)
					AudioManager.play("magic_ui_1", 0.05, -4.0)
				FloatingText.spawn(get_parent(), global_position, "SOLAR PULSE!", Color(1.0, 0.88, 0.35), true)
				targets_affected = _skill_solar_pulse()
			CardData.Suit.CLUB:
				if not is_training_unit:
					AudioManager.play("rock_debris", 0.08, -2.0)
					AudioManager.play("hit_crit", 0.10, -2.0)
				FloatingText.spawn(get_parent(), global_position, "SEISMIC SLAM!", Color(1.0, 0.65, 0.25), true)
				targets_affected = _skill_seismic_slam()
			CardData.Suit.DIAMOND:
				if not is_training_unit:
					AudioManager.play("bow_snap_1", 0.08, -3.0)
					AudioManager.play("whoosh_1", 0.08, -4.0)
				FloatingText.spawn(get_parent(), global_position, "PIERCING VOLLEY!", Color(0.4, 0.95, 1.0), true)
				targets_affected = _skill_piercing_volley()

	if ai_controller and is_training_unit:
		ai_controller.notify_stamina_attempt("skill", true, float(targets_affected))

func _trigger_ascended_skill(form: CardData.AscendedForm) -> int:
	if not is_training_unit:
		AudioManager.play("hand_synergy", 0.05, -3.0)
		match form:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				AudioManager.play("magic_ui_2", 0.06, -3.0)
				AudioManager.play("explosion_med", 0.08, -5.0)
			CardData.AscendedForm.GREATER_FLUSH:
				AudioManager.play("water_splash", 0.08, -3.0)
				AudioManager.play("mystic_submerge", 0.06, -5.0)
			CardData.AscendedForm.FULL_HOUSE_PARAGON:
				AudioManager.play("arcane_charge", 0.06, -5.0)
				AudioManager.play("explosion_med", 0.08, -5.0)
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				AudioManager.play("magic_ui_2", 0.06, -3.0)
				AudioManager.play("explosion_large", 0.06, -4.0)
			CardData.AscendedForm.ROYAL_MONARCH:
				AudioManager.play("explosion_large", 0.06, -3.0)
	var skill_title: String = get_card_skill_name(card_data)
	var tier_idx: int = {
		CardData.AscendedForm.STRAIGHT_AVATAR: 1,
		CardData.AscendedForm.GREATER_FLUSH: 2,
		CardData.AscendedForm.FULL_HOUSE_PARAGON: 3,
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: 4,
		CardData.AscendedForm.ROYAL_MONARCH: 5,
	}.get(form, 1)
	var banner_col: Color = SUIT_VFX_TINT.get(card_data.suit, Color(0.8, 0.9, 1.0))
	FloatingText.spawn(get_parent(), global_position, skill_title.to_upper() + "!", banner_col, true)
	match card_data.suit:
		CardData.Suit.SPADE:
			return _skill_evo_wyvern(tier_idx, form)
		CardData.Suit.HEART:
			return _skill_evo_phoenix(tier_idx, form)
		CardData.Suit.CLUB:
			return _skill_evo_golem(tier_idx, form)
		CardData.Suit.DIAMOND:
			return _skill_evo_archer(tier_idx, form)
	return 0


func _skill_evo_wyvern(tier_idx: int, form: CardData.AscendedForm) -> int:
	var candidates: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and global_position.distance_to(node.global_position) <= 165.0 + float(tier_idx) * 10.0:
			candidates.append(node as Node2D)
	if candidates.is_empty():
		return 0
	var primary: Node2D = candidates[candidates.size() - 1]
	var to_target: Vector2 = primary.global_position - global_position
	var dir: Vector2 = to_target.normalized() if to_target.length_squared() > 0.01 else Vector2.RIGHT
	var start_pos := global_position
	var blink_pos := _clamp_to_arena(primary.global_position + dir * 16.0)
	_spawn_dash_afterimages(start_pos, blink_pos)
	global_position = blink_pos
	_set_visual_flip_h((primary.global_position.x - global_position.x) < 0.0)

	var splash_r: float = 40.0 + float(tier_idx) * 12.0
	var dmg_mult: float = 2.0 + float(tier_idx) * 0.3
	_spawn_sheet_vfx(SHADOW_BLINK_VFX_SHEET, blink_pos, 3, 3, 7, 17.0, Vector2(0.0, -14.0), Vector2.ONE * (0.9 + float(tier_idx) * 0.1), false, Color(0.95, 0.75, 1.3))
	if form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, blink_pos, 4, 3, 12, 14.0, Vector2.ZERO, Vector2.ONE, true, Color(0.9, 0.6, 1.2, 0.55))
		var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.SPADE
		_spawn_vfx_beam(start_pos + Vector2(0.0, -12.0), blink_pos + Vector2(0.0, -12.0), SUIT_VFX_TINT.get(sec_suit, Color(0.8, 0.5, 1.0)))
	elif form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
		_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, blink_pos, 4, 4, 14, 17.0, Vector2(0.0, -38.0), Vector2.ONE * 0.9, false, Color(0.9, 0.65, 1.3))
	elif form == CardData.AscendedForm.ROYAL_MONARCH:
		_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, blink_pos, 6, 6, 32, 22.0, Vector2(0.0, -84.0), Vector2.ONE * 0.7, false, Color(0.9, 0.55, 1.35))

	var affected := 0
	for enemy in candidates:
		if is_instance_valid(enemy) and blink_pos.distance_to(enemy.global_position) <= splash_r:
			affected += 1
			if enemy.has_method("take_damage"):
				var killed: bool = enemy.take_damage(attack_damage * dmg_mult)
				if killed and ai_controller and ai_controller.has_method("reward_kill"):
					ai_controller.reward_kill()
	if form == CardData.AscendedForm.STRAIGHT_AVATAR or form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board:
			board.add_squad_stamina(12.0)
	return maxi(1, affected)


func _skill_evo_phoenix(tier_idx: int, form: CardData.AscendedForm) -> int:
	var radius: float = 95.0 + float(tier_idx) * 16.0
	var heal_mult: float = 1.6 + float(tier_idx) * 0.28
	var dmg_mult: float = 1.15 + float(tier_idx) * 0.22
	# Keep Phoenix ground heal rings softly translucent so units and isometric floor remain readable
	_spawn_phoenix_heal_vfx(global_position, radius)
	if form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, global_position, 4, 3, 12, 12.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color(1.0, 0.92, 0.75, 0.42))
	elif form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
		_spawn_sheet_vfx(ASCENDED_NOVA_VFX_SHEET, global_position, 6, 6, 32, 20.0, Vector2(0.0, -14.0), Vector2.ONE, false, Color(1.0, 0.92, 0.75, 0.6))
	elif form == CardData.AscendedForm.ROYAL_MONARCH:
		_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, global_position, 6, 6, 32, 20.0, Vector2(0.0, -84.0), Vector2.ONE * 0.8, false, Color(1.0, 0.92, 0.75, 0.55))

	var affected := 0
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= radius:
			affected += 1
			node.heal(attack_damage * heal_mult)
			if form == CardData.AscendedForm.FULL_HOUSE_PARAGON and node != self:
				var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.HEART
				_spawn_vfx_beam(global_position + Vector2(0.0, -14.0), node.global_position + Vector2(0.0, -12.0), SUIT_VFX_TINT.get(sec_suit, Color(1.0, 0.9, 0.5)))
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and global_position.distance_to(node.global_position) <= radius * 0.95:
			affected += 1
			_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, global_position + Vector2(0.0, -14.0), node.global_position + Vector2(0.0, -12.0), Color(1.15, 0.95, 0.5), 0.7, 3, 3, 8, 0.12)
			if node.has_method("take_damage"):
				var killed: bool = node.take_damage(attack_damage * dmg_mult)
				if killed and ai_controller and ai_controller.has_method("reward_kill"):
					ai_controller.reward_kill()
	if form == CardData.AscendedForm.GREATER_FLUSH or form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board:
			board.add_squad_stamina(12.0)
	return maxi(1, affected)


func _skill_evo_golem(tier_idx: int, form: CardData.AscendedForm) -> int:
	var radius: float = 65.0 + float(tier_idx) * 14.0
	var dmg_mult: float = 1.65 + float(tier_idx) * 0.32
	var push_dist: float = 22.0 + float(tier_idx) * 3.0
	_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, global_position, 3, 3, 8, 14.0, Vector2.ZERO, Vector2.ONE * (radius / 44.0), true, Color(1.0, 0.95, 0.8, 0.85))
	if form == CardData.AscendedForm.GREATER_FLUSH:
		_spawn_sheet_vfx(GREATER_TEMPEST_VFX_SHEET, global_position, 4, 3, 11, 16.0, Vector2(0.0, -10.0), Vector2.ONE * 1.15, false, SUIT_VFX_TINT[CardData.Suit.CLUB])
	elif form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, global_position, 4, 3, 12, 12.0, Vector2.ZERO, Vector2.ONE * 1.1, true, Color(1.1, 0.85, 0.5, 0.65))
	elif form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
		_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, global_position, 4, 4, 14, 16.0, Vector2(0.0, -38.0), Vector2.ONE, false, Color(1.2, 0.85, 0.45))
	elif form == CardData.AscendedForm.ROYAL_MONARCH:
		_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, global_position, 6, 6, 32, 20.0, Vector2(0.0, -84.0), Vector2.ONE * 0.9, false, Color(1.2, 0.85, 0.4))

	heal(max_hp * (0.12 + float(tier_idx) * 0.03))
	var affected := 1
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var to_enemy: Vector2 = node.global_position - global_position
			var d := to_enemy.length()
			if d <= radius:
				affected += 1
				var push_dir := to_enemy.normalized() if d > 0.01 else Vector2.RIGHT
				node.global_position = _clamp_to_arena(node.global_position + push_dir * push_dist)
				if node.has_method("take_damage"):
					var killed: bool = node.take_damage(attack_damage * dmg_mult)
					if killed and ai_controller and ai_controller.has_method("reward_kill"):
						ai_controller.reward_kill()
	if form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		for node in get_tree().get_nodes_in_group("player_units"):
			if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= radius:
				node.heal(attack_damage * 1.1)
	return affected


func _skill_evo_archer(tier_idx: int, form: CardData.AscendedForm) -> int:
	var max_range: float = 175.0 + float(tier_idx) * 10.0
	var max_targets: int = mini(6, 2 + tier_idx)
	var dmg_mult: float = 1.35 + float(tier_idx) * 0.22
	var arrow_tint: Color = Color(1.3, 1.05, 0.45) if tier_idx >= 5 else Color(0.65, 1.25, 1.35)
	var targets: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and global_position.distance_to(node.global_position) <= max_range:
			targets.append(node as Node2D)
	if targets.is_empty():
		return 0

	var affected := 0
	for i in range(max_targets):
		var enemy := targets[i % targets.size()]
		if not is_instance_valid(enemy):
			continue
		affected += 1
		var dest: Vector2 = enemy.global_position + Vector2(0.0, -12.0)
		_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), dest, arrow_tint, 0.72, 1, 1, 1, 0.10)
		if form == CardData.AscendedForm.FULL_HOUSE_PARAGON and i == 0:
			var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.DIAMOND
			_spawn_vfx_beam(global_position + Vector2(0.0, -14.0), dest, SUIT_VFX_TINT.get(sec_suit, Color(0.5, 0.95, 1.0)))
		elif form == CardData.AscendedForm.ROYAL_MONARCH and i == 0:
			_spawn_sheet_vfx(ASCENDED_NOVA_VFX_SHEET, enemy.global_position, 6, 6, 32, 20.0, Vector2(0.0, -10.0), Vector2.ONE * 0.8, false, Color(1.0, 0.9, 0.5))
		if enemy.has_method("take_damage"):
			var killed: bool = enemy.take_damage(attack_damage * dmg_mult)
			if killed and ai_controller and ai_controller.has_method("reward_kill"):
				ai_controller.reward_kill()
	if form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board:
			board.add_squad_stamina(12.0)
	return maxi(1, affected)

# --- 4 SUIT SIGNATURE SKILLS ---

# 1. SPADE: Shadow Blink (Teleport behind nearest enemy within 150px & deal 2.2x backstab)
func _skill_shadow_blink() -> int:
	if stationed_on_tower:
		return 0
	var target := _find_nearest_enemy()
	if not target:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0
	
	var dist := global_position.distance_to(target.global_position)
	if dist > 150.0 or dist < 35.0:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0

	var dir := (target.global_position - global_position).normalized()
	global_position = _clamp_to_arena(target.global_position + dir * 18.0)
	_spawn_sheet_vfx(SHADOW_BLINK_VFX_SHEET, global_position, 3, 3, 7, 16.0, Vector2(0.0, -14.0), Vector2.ONE, false, Color.WHITE)
	
	if target.has_method("take_damage"):
		var killed: bool = target.take_damage(attack_damage * 2.2)
		if ai_controller:
			# Bonus scaling for long-range gap-close assassination
			var range_bonus := clampf(dist / 150.0, 0.5, 1.0)
			if ai_controller.has_method("reward_skill_value"):
				ai_controller.reward_skill_value(0.8 * range_bonus)
			if killed and ai_controller.has_method("reward_kill"):
				ai_controller.reward_kill()
				
	# Whiff if target is out of range (>150px) OR wasted when already standing right in melee (<35px)
		
	return 0

# 2. HEART: Solar Pulse (AoE heal wave restoring HP to all allies within 90px)
func _skill_solar_pulse() -> int:
	_spawn_phoenix_heal_vfx(global_position, 90.0)
	var healed_count := 0
	var urgency_bonus := 0.0
	var heal_amount := attack_damage * 1.6
	
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit:
			var ally := node as BaseUnit
			if not ally.is_dead and global_position.distance_to(ally.global_position) <= 90.0:
				var missing_ratio := 1.0 - (ally.hp / maxf(1.0, ally.max_hp))
				# Only count meaningful heals (ally missing at least 10% HP)
				if missing_ratio >= 0.10:
					ally.heal(heal_amount)
					healed_count += 1
					# Extra credit for saving critically low-HP allies (<50% HP)
					urgency_bonus += 0.45 if missing_ratio > 0.50 else 0.0
	
	if ai_controller:
		if healed_count > 0 and ai_controller.has_method("reward_skill_value"):
			ai_controller.reward_skill_value((0.75 * healed_count) + urgency_bonus)
		elif healed_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.7)
			
	return 1

# 3. CLUB: Seismic Slam (AoE stun/knockback + 1.5x damage to all enemies within 50px)
func _skill_seismic_slam() -> int:
	_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, global_position, 3, 3, 8, 14.0, Vector2.ZERO, Vector2.ONE * (50.0 / 44.0), true, Color(1.0, 1.0, 1.0, 0.9))
	var hit_count := 0
	
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var enemy := node as Node2D
			var to_enemy: Vector2 = enemy.global_position - global_position
			if to_enemy.length() <= 50.0:
				hit_count += 1
				var push_dir := to_enemy.normalized() if to_enemy.length() > 0.01 else Vector2.RIGHT
				enemy.global_position += push_dir * 24.0
				if enemy.has_method("take_damage"):
					var killed: bool = enemy.take_damage(attack_damage * 1.5)
					if killed and ai_controller and ai_controller.has_method("reward_kill"):
						ai_controller.reward_kill()
	
	if ai_controller:
		if hit_count > 0 and ai_controller.has_method("reward_skill_value"):
			# Quadratic crowd bonus: hitting 3+ enemies pays way more than hitting 1 stray goblin
			var crowd_bonus := 0.25 * maxf(0, hit_count - 1)
			ai_controller.reward_skill_value((0.65 * hit_count) + crowd_bonus)
		elif hit_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
			
	return 1

# 4. DIAMOND: Piercing Volley (Line-piercing arcane shot hitting all enemies along a 170px beam)
func _skill_piercing_volley() -> int:
	var target := _find_nearest_enemy()
	if not target or global_position.distance_to(target.global_position) > 170.0:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0
	
	var aim_dir := (target.global_position - global_position).normalized()
	var end_pos := global_position + aim_dir * 170.0
	_spawn_vfx_beam(global_position, end_pos, Color(0.3, 0.9, 1.0, 0.9))
	
	var hit_count := 0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var enemy := node as Node2D
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(enemy.global_position, global_position, end_pos)
			if enemy.global_position.distance_to(closest) <= 18.0:
				hit_count += 1
				_spawn_sheet_vfx(PIERCING_VOLLEY_VFX_SHEET, enemy.global_position, 3, 3, 7, 18.0, Vector2(0.0, -14.0), Vector2.ONE, false, Color.WHITE)
				if enemy.has_method("take_damage"):
					var killed: bool = enemy.take_damage(attack_damage * 1.4)
					if killed and ai_controller and ai_controller.has_method("reward_kill"):
						ai_controller.reward_kill()
	
	if ai_controller:
		if hit_count > 0 and ai_controller.has_method("reward_skill_value"):
			# Multi-pierce bonus: rewards lining up 2-3 enemies in a straight line!
			var pierce_bonus := 0.35 * maxf(0, hit_count - 1)
			ai_controller.reward_skill_value((0.70 * hit_count) + pierce_bonus)
		elif hit_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
			
	return 1

func _spawn_phoenix_heal_vfx(center: Vector2, radius: float) -> void:
	# Dedicated 2:1 isometric golden aura rendered softly on GroundVFX behind all units
	var aura_scale: float = radius / 54.0
	_spawn_sheet_vfx(
		PHOENIX_HEAL_AURA_SHEET,
		center,
		4,
		3,
		12,
		12.0,
		Vector2(0.0, -16.0),
		Vector2.ONE * aura_scale,
		true,
		Color(1.0, 0.95, 0.78, 0.36)
	)


func _spawn_sheet_vfx(sheet: Texture2D, world_pos: Vector2, hframes: int, vframes: int, frame_count: int, fps: float, vfx_offset: Vector2, vfx_scale: Vector2, on_ground: bool, tint: Color) -> void:
	if sheet == null:
		return
	var target_layer: Node = null
	if on_ground:
		var scene := get_tree().current_scene
		if scene:
			target_layer = scene.get_node_or_null("GroundVFX")
		if target_layer == null:
			var ancestor: Node = get_parent()
			while ancestor != null:
				target_layer = ancestor.get_node_or_null("GroundVFX")
				if target_layer != null:
					break
				ancestor = ancestor.get_parent()
	if target_layer == null:
		target_layer = get_parent()
	if target_layer == null:
		return

	var sf := SpriteFrames.new()
	_add_sheet_animation(sf, "play", sheet, hframes, vframes, frame_count, fps, false)
	var vfx := AnimatedSprite2D.new()
	vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vfx.sprite_frames = sf
	vfx.offset = vfx_offset
	vfx.scale = vfx_scale
	vfx.modulate = tint
	if on_ground and target_layer == get_parent():
		vfx.z_index = -5
	elif not on_ground:
		vfx.z_index = 2
	vfx.global_position = world_pos
	target_layer.add_child(vfx)
	vfx.play("play")
	vfx.animation_finished.connect(func():
		if is_instance_valid(vfx):
			var fade := vfx.create_tween()
			fade.tween_property(vfx, "modulate:a", 0.0, 0.15)
			fade.tween_callback(vfx.queue_free)
	)


func _spawn_vfx_ring(center: Vector2, radius: float, color: Color) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(16):
		var angle := (TAU / 16.0) * i
		pts.append(Vector2(cos(angle) * radius, sin(angle) * radius * 0.5)) # 2:1 isometric ellipse!
	poly.polygon = pts
	poly.color = color
	poly.global_position = center
	get_parent().add_child(poly)
	var tween := poly.create_tween()
	tween.tween_property(poly, "modulate:a", 0.0, 0.25)
	tween.tween_callback(poly.queue_free)

func _spawn_vfx_beam(from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	var line := Line2D.new()
	line.add_point(from_pos)
	line.add_point(to_pos)
	line.width = 4.0
	line.default_color = color
	get_parent().add_child(line)
	var tween := line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.22)
	tween.tween_callback(line.queue_free)

# --- STANDALONE HEURISTIC FALLBACK ---

func _apply_fallback_tactics() -> void:
	if not card_data:
		desired_move_dir = Vector2.ZERO
		return
	
	var enemy := _find_nearest_enemy()
	match card_data.suit:
		CardData.Suit.CLUB:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				desired_move_dir = to_enemy.normalized() if to_enemy.length() > attack_range * 0.8 else Vector2.ZERO
				if skill_cooldown <= 0.0 and to_enemy.length() <= 48.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.SPADE:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				var dist := to_enemy.length()
				desired_move_dir = to_enemy.normalized() if dist > attack_range * 0.8 else Vector2.ZERO
				if skill_cooldown <= 0.0 and dist > 60.0 and dist <= 145.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.DIAMOND:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				var dist := to_enemy.length()
				if dist < 75.0:
					desired_move_dir = -to_enemy.normalized()
				elif dist > attack_range * 0.9:
					desired_move_dir = to_enemy.normalized()
				else:
					desired_move_dir = Vector2.ZERO
				if skill_cooldown <= 0.0 and dist <= 165.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.HEART:
			var ally := _find_lowest_hp_ally()
			if ally:
				var to_ally := ally.global_position - global_position
				desired_move_dir = to_ally.normalized() if to_ally.length() > 45.0 else Vector2.ZERO
				if skill_cooldown <= 0.0 and ally.hp < ally.max_hp * 0.85 and to_ally.length() <= 85.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
				
func heal(amount: float) -> void:
	var actual_heal := minf(max_hp - hp, amount)
	hp += actual_heal
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	if actual_heal >= 1.0:
		FloatingText.spawn(get_parent(), global_position, "+%d" % roundi(actual_heal), Color(0.35, 1.0, 0.55))
	queue_redraw()

func _spawn_projectile_vfx(sheet: Texture2D, from_pos: Vector2, to_pos: Vector2, tint: Color = Color.WHITE, scale_mult: float = 0.8, hframes: int = 2, vframes: int = 2, frame_count: int = 4, flight_time: float = 0.12) -> void:
	var parent_layer := get_parent()
	if parent_layer == null or sheet == null:
		return
	var dir := to_pos - from_pos
	var angle := dir.angle() if dir.length_squared() > 0.01 else 0.0

	var trail := Line2D.new()
	trail.add_point(from_pos)
	trail.add_point(to_pos)
	trail.width = 1.6 if (hframes == 1 and vframes == 1) else 2.4
	trail.default_color = Color(tint.r, tint.g, tint.b, 0.42)
	trail.z_index = 2
	parent_layer.add_child(trail)
	var trail_tw := trail.create_tween()
	trail_tw.tween_property(trail, "modulate:a", 0.0, flight_time + 0.08)
	trail_tw.tween_callback(trail.queue_free)

	var proj: Node2D
	if hframes == 1 and vframes == 1 and frame_count == 1:
		var spr := Sprite2D.new()
		spr.texture = sheet
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		proj = spr
	else:
		var sf := SpriteFrames.new()
		_add_sheet_animation(sf, "fly", sheet, hframes, vframes, frame_count, 16.0, true)
		var anim_proj := AnimatedSprite2D.new()
		anim_proj.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim_proj.sprite_frames = sf
		anim_proj.play("fly")
		proj = anim_proj

	proj.scale = Vector2.ONE * scale_mult
	proj.modulate = tint
	proj.rotation = angle
	proj.z_index = 3
	proj.global_position = from_pos
	parent_layer.add_child(proj)

	var tw := proj.create_tween()
	tw.tween_property(proj, "global_position", to_pos, flight_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if is_instance_valid(proj):
			proj.queue_free()
		_spawn_sheet_vfx(IMPACT_BURST_VFX_SHEET, to_pos, 3, 3, 7, 18.0, Vector2.ZERO, Vector2.ONE * 0.5, false, tint)
	)


func _spawn_dash_afterimages(from_pos: Vector2, to_pos: Vector2) -> void:
	var parent_layer := get_parent()
	if parent_layer == null:
		return
	var ghost_tex: Texture2D = null
	if anim_sprite != null and anim_sprite.visible and anim_sprite.sprite_frames != null:
		var anim_name := anim_sprite.animation
		if anim_sprite.sprite_frames.has_animation(anim_name) and anim_sprite.sprite_frames.get_frame_count(anim_name) > 0:
			ghost_tex = anim_sprite.sprite_frames.get_frame_texture(anim_name, 0)
	if ghost_tex == null and sprite != null:
		ghost_tex = sprite.texture
	if ghost_tex == null:
		return

	var facing_left := (anim_sprite.flip_h if anim_sprite else sprite.flip_h)
	for i in range(3):
		var t := 0.25 + 0.25 * float(i)
		var ghost := Sprite2D.new()
		ghost.texture = ghost_tex
		ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ghost.offset = sprite.offset if sprite else Vector2(0.0, -16.0)
		ghost.scale = scale
		ghost.flip_h = facing_left
		ghost.modulate = Color(0.55, 0.9, 1.35, 0.48 - 0.1 * float(i))
		ghost.global_position = from_pos.lerp(to_pos, t)
		ghost.z_index = -1
		parent_layer.add_child(ghost)
		var tw := ghost.create_tween()
		tw.tween_property(ghost, "modulate:a", 0.0, 0.18 + 0.04 * float(i))
		tw.tween_callback(ghost.queue_free)


func _flash_attack_lunge(target_pos: Vector2, _tint: Color) -> void:
	var dir := (target_pos - global_position).normalized()
	var active_node: Node2D = anim_sprite if (anim_sprite != null and anim_sprite.visible) else sprite
	if active_node == null:
		return
	var tween := create_tween()
	tween.tween_property(active_node, "position", dir * 2.5, 0.06)
	tween.tween_property(active_node, "position", Vector2.ZERO, 0.08)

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
