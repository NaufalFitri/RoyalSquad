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

@export var arena_min: Vector2 = Vector2(30.0, 75.0)
@export var arena_max: Vector2 = Vector2(930.0, 465.0)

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
static var _sprite_frames_cache: Dictionary = {}
static var _phoenix_aura_shader: Shader = null
static var _wing_wind_frames: SpriteFrames = null
const ASCENDED_NOVA_VFX_SHEET := preload("res://assets/sprites/vfx/ascended_nova_vfx.png")
const GREATER_TEMPEST_VFX_SHEET := preload("res://assets/sprites/vfx/greater_tempest_vfx.png")
const PARAGON_CONVERGENCE_VFX_SHEET := preload("res://assets/sprites/vfx/paragon_convergence_vfx.png")
const SOVEREIGN_DECREE_VFX_SHEET := preload("res://assets/sprites/vfx/sovereign_decree_vfx.png")
const PHOENIX_VFX_SUNBURST := preload("res://assets/sprites/vfx/phoenix_vfx_sunburst.png")
const PHOENIX_VFX_VERDANT := preload("res://assets/sprites/vfx/phoenix_vfx_verdant.png")
const PHOENIX_VFX_CHOIR := preload("res://assets/sprites/vfx/phoenix_vfx_choir.png")
const PHOENIX_VFX_HALO := preload("res://assets/sprites/vfx/phoenix_vfx_halo.png")
const PHOENIX_VFX_SUNRISE := preload("res://assets/sprites/vfx/phoenix_vfx_sunrise.png")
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

var _base_move_speed: float = 95.0
var _base_attack_wait: float = 0.8
var _damage_reduction: float = 0.0
var _dr_timer: float = 0.0
var _reflect_ratio: float = 0.0
var _reflect_timer: float = 0.0
var _lifesteal_ratio: float = 0.0
var _frenzy_timer: float = 0.0
var _shield_hp: float = 0.0
var _shield_timer: float = 0.0

# Action inputs set by UnitAIController2D (or heuristic fallback)
var desired_move_dir: Vector2 = Vector2.ZERO
var dash_cooldown: float = 0.0
var skill_cooldown: float = 0.0
var skill_max_cooldown: float = 6.0

var is_dead: bool = false
var is_training_unit: bool = false
var stationed_on_tower: bool = false
var _attack_ready: bool = false
var _skill_pending: bool = false
var _skill_pending_card: CardData = null
var _respawn_timer: float = 0.0
const TRAINING_RESPAWN_DELAY: float = 2.0

signal unit_clicked(slot_index: int)

const DASH_STAMINA_COST := 15.0
var skill_stamina_cost: float = 35.0

var _dash_tween: Tween
var _wing_wind_timer: float = 0.0
var _idle_hysteresis: float = 0.0
var _skill_tweens: Array[Tween] = []

var ring_state: String = "normal" # "normal", "hand", "fusion", "off"
var _rank_badge: PanelContainer
var _combat_arrow: Sprite2D = null
var _arrow_base_y: float = -22.0

var is_hovered: bool = false
var _show_badge: bool = true

const COMBAT_ARROW_TEX := preload("res://assets/sprites/ui/unit_combat_arrow.png")

const BADGE_SUIT_TEXTURES := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/cards/Spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/cards/Heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/cards/Club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/cards/Diamond.png"),
}
const JOKER_SYM_PATH := "res://assets/sprites/ui/cards/jokerSym.png"
const STAR_SYM_PATH := "res://assets/sprites/ui/cards/star.png"
const ROYAL_LABEL_TEX := preload("res://assets/sprites/ui/royal_unit_label.png")
const FONT_ROYAL := preload("res://assets/fonts/Silkscreen.ttf")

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

func _track_skill_tween(tw: Tween) -> Tween:
	tw.bind_node(self)
	_skill_tweens.append(tw)
	return tw

func get_visual_interaction_rect() -> Rect2:
	return Rect2(global_position + Vector2(-24.0, -48.0), Vector2(48.0, 58.0))

func is_point_in_interaction(world_pos: Vector2) -> bool:
	return get_visual_interaction_rect().has_point(world_pos)

func _setup_interaction_area() -> void:
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.input_pickable = true
	area.monitoring = false
	area.monitorable = false
	area.collision_layer = 0
	area.collision_mask = 0
	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 24.0
	cap.height = 56.0
	col.shape = cap
	col.position = Vector2(0.0, -18.0)
	area.add_child(col)
	area.mouse_entered.connect(func():
		is_hovered = true
		_update_fusion_visuals()
	)
	area.mouse_exited.connect(func():
		is_hovered = false
		_update_fusion_visuals()
	)
	add_child(area)

func _ready() -> void:
	add_to_group("player_units")
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	input_pickable = false
	_setup_interaction_area()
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
	if _combat_arrow != null and is_instance_valid(_combat_arrow):
		_combat_arrow.visible = (not show) and not is_training_unit
		_combat_arrow.modulate.a = 1.0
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
		_rank_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_rank_badge.z_index = 5

		var row := HBoxContainer.new()
		row.name = "Row"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 3)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rank_badge.add_child(row)

		add_child(_rank_badge)

	# Ornate crimson-navy & gold filigree royal banner frame (tinted slightly per star tier)
	var box_style := StyleBoxTexture.new()
	box_style.texture = ROYAL_LABEL_TEX
	box_style.texture_margin_left = 14.0
	box_style.texture_margin_right = 14.0
	box_style.texture_margin_top = 6.0
	box_style.texture_margin_bottom = 6.0
	box_style.content_margin_left = 9.0
	box_style.content_margin_right = 9.0
	box_style.content_margin_top = 5.0
	box_style.content_margin_bottom = 5.0
	box_style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	box_style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	if card_data != null and card_data.exclude_from_fusion:
		box_style.modulate_color = Color(0.75, 0.75, 0.82, 0.92)
	elif card_data != null and card_data.evolution_tier >= 4:
		box_style.modulate_color = Color(1.14, 1.06, 0.90, 1.0)
	elif card_data != null and card_data.evolution_tier >= 2:
		box_style.modulate_color = Color(1.05, 1.03, 0.98, 1.0)
	else:
		box_style.modulate_color = Color.WHITE
	_rank_badge.add_theme_stylebox_override("panel", box_style)

	var hbox := _rank_badge.get_node("Row") as HBoxContainer
	# remove_child() BEFORE queue_free() so old nodes don't inflate minimum width!
	for child in hbox.get_children():
		hbox.remove_child(child)
		child.queue_free()

	if card_data == null:
		_rank_badge.visible = false
		return

	var is_red := (card_data.suit == CardData.Suit.HEART or card_data.suit == CardData.Suit.DIAMOND)
	var text_col := Color(1.0, 0.90, 0.38) if card_data.is_joker else (Color(1.0, 0.86, 0.86) if is_red else Color(1.0, 1.0, 1.0))
	var outline_col := Color(0.05, 0.03, 0.08, 1.0)

	# 1. Rank label (or "J" for Joker) in bold pixel font for high contrast
	var rank_lbl := Label.new()
	rank_lbl.text = "J" if card_data.is_joker else card_data.get_rank_label()
	rank_lbl.add_theme_font_override("font", FONT_ROYAL)
	rank_lbl.add_theme_font_size_override("font_size", 9)
	rank_lbl.add_theme_color_override("font_color", text_col)
	rank_lbl.add_theme_color_override("font_outline_color", outline_col)
	rank_lbl.add_theme_constant_override("outline_size", 2)
	rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(rank_lbl)

	# 2. Suit or Joker icon seated inside a cream-gold royal seal medallion for contrast
	var sym_tex: Texture2D = null
	if card_data.is_joker:
		if ResourceLoader.exists(JOKER_SYM_PATH):
			sym_tex = load(JOKER_SYM_PATH) as Texture2D
	else:
		sym_tex = BADGE_SUIT_TEXTURES.get(card_data.suit)

	if sym_tex != null:
		var seal := PanelContainer.new()
		seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var seal_sb := StyleBoxFlat.new()
		seal_sb.bg_color = Color(0.97, 0.92, 0.80, 0.96)
		seal_sb.border_color = Color(0.84, 0.65, 0.24, 0.95)
		seal_sb.set_border_width_all(1)
		seal_sb.set_corner_radius_all(5)
		seal_sb.set_content_margin_all(1)
		seal.add_theme_stylebox_override("panel", seal_sb)

		var sym_icon := TextureRect.new()
		sym_icon.texture = sym_tex
		sym_icon.custom_minimum_size = Vector2(8.0, 8.0)
		sym_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sym_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sym_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sym_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sym_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sym_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.add_child(sym_icon)
		hbox.add_child(seal)

	# 3. PixelLab golden Star icon + tier number (when evolution_tier > 1)
	if card_data.evolution_tier > 1:
		if ResourceLoader.exists(STAR_SYM_PATH):
			var star_icon := TextureRect.new()
			star_icon.texture = load(STAR_SYM_PATH) as Texture2D
			star_icon.custom_minimum_size = Vector2(10.0, 10.0)
			star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			star_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			star_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hbox.add_child(star_icon)

		var tier_lbl := Label.new()
		tier_lbl.text = "%d" % card_data.evolution_tier
		tier_lbl.add_theme_font_override("font", FONT_ROYAL)
		tier_lbl.add_theme_font_size_override("font_size", 9)
		tier_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
		tier_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.06, 1.0))
		tier_lbl.add_theme_constant_override("outline_size", 2)
		tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(tier_lbl)

	# 4. Excluded from fusion indicator
	if card_data.exclude_from_fusion:
		var off_lbl := Label.new()
		off_lbl.text = "OFF"
		off_lbl.add_theme_font_override("font", FONT_ROYAL)
		off_lbl.add_theme_font_size_override("font_size", 7)
		off_lbl.add_theme_color_override("font_color", Color(0.72, 0.72, 0.80))
		off_lbl.add_theme_color_override("font_outline_color", outline_col)
		off_lbl.add_theme_constant_override("outline_size", 2)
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
	if _combat_arrow == null:
		_combat_arrow = Sprite2D.new()
		_combat_arrow.texture = COMBAT_ARROW_TEX
		_combat_arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_combat_arrow.scale = Vector2(0.75, 0.75)
		_combat_arrow.z_index = 6
		add_child(_combat_arrow)
	_combat_arrow.visible = (not _show_badge) and not is_training_unit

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
	_base_move_speed = move_speed
	_base_attack_wait = attack_timer.wait_time
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0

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
				ai_controller.load_suit_policy(data.suit, "800k")
	_update_fusion_visuals()
	_setup_rank_badge()
	_align_head_ui()
	queue_redraw()

func _resolve_idle_frames(data: CardData) -> SpriteFrames:
	var wait_t: float = attack_timer.wait_time if attack_timer else 0.75
	var cache_key := "%s_%s_%s_%d" % [
		str(data.suit),
		str(data.ascended_form),
		("moon" if data.card_name.to_lower().contains("moon") else "sun") if data.is_joker else "norm",
		int(round(wait_t * 100.0)),
	]
	if _sprite_frames_cache.has(cache_key):
		var atk_cached_key := _get_attack_sheet_key(data)
		var sync_cached: Dictionary = _get_unit_attack_sync_meta(atk_cached_key)
		var cached_fc: int = clampi(int(sync_cached.get("count", 9)), 2, 9)
		var cached_sf: int = clampi(int(sync_cached.get("strike", 4)), 1, cached_fc - 1)
		var cached_dur: float = clampf(wait_t * 0.62, 0.26, 0.42)
		_attack_duration = cached_dur
		_attack_strike_delay = float(cached_sf) / (float(cached_fc) / cached_dur)
		return _sprite_frames_cache[cache_key]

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
			if data.suit == CardData.Suit.DIAMOND or data.suit == CardData.Suit.CLUB:
				sf = _build_sheet_frames(base_sheet, 3, 3, 9, 9.5)
			else:
				var fps := 12.0 if (data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART) else 10.0
				sf = _build_sheet_frames(base_sheet, 5, 4, 17, fps)

	if sf == null:
		return null

	var move_sheet := _resolve_action_sheet(data, "move")
	if move_sheet != null:
		var move_cols := clampi(int(round(float(move_sheet.get_width()) / maxf(1.0, float(move_sheet.get_height())))), 1, 16)
		var move_fps := 14.5 if (data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART) else 13.0
		_add_sheet_animation(sf, "move", move_sheet, move_cols, 1, move_cols, move_fps, true)

	var dash_sheet := _resolve_action_sheet(data, "dash")
	if dash_sheet != null:
		var dash_cols := clampi(int(round(float(dash_sheet.get_width()) / maxf(1.0, float(dash_sheet.get_height())))), 1, 16)
		var dash_fps := 26.0 if data.ascended_form != CardData.AscendedForm.NONE else 20.0
		_add_sheet_animation(sf, "dash", dash_sheet, dash_cols, 1, dash_cols, dash_fps, false)

	var attack_sheet := _resolve_action_sheet(data, "attack")
	if attack_sheet != null:
		var atk_key := _get_attack_sheet_key(data)
		var sync_meta: Dictionary = _get_unit_attack_sync_meta(atk_key)
		var atk_cols := clampi(int(round(float(attack_sheet.get_width()) / maxf(1.0, float(attack_sheet.get_height())))), 1, 16)
		var frame_count: int = clampi(int(sync_meta.get("count", atk_cols)), 2, atk_cols)
		var strike_frame: int = clampi(int(sync_meta.get("strike", 4)), 1, frame_count - 1)
		var target_dur: float = clampf(wait_t * 0.62, 0.26, 0.42)
		var atk_fps: float = float(frame_count) / target_dur
		_attack_duration = target_dur
		_attack_strike_delay = float(strike_frame) / atk_fps
		_add_sheet_animation(sf, "attack", attack_sheet, atk_cols, 1, frame_count, atk_fps, false)

	var skill_sheet := _resolve_action_sheet(data, "skill")
	if skill_sheet != null:
		var skill_cols := clampi(int(round(float(skill_sheet.get_width()) / maxf(1.0, float(skill_sheet.get_height())))), 1, 16)
		_add_sheet_animation(sf, "skill", skill_sheet, skill_cols, 1, skill_cols, 17.5, false)

	_sprite_frames_cache[cache_key] = sf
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


func _is_action_locked() -> bool:
	if _action_anim == "attack" or _action_anim == "skill":
		return true
	if anim_sprite != null and anim_sprite.is_playing():
		return anim_sprite.animation == "attack" or anim_sprite.animation == "skill"
	return false


func _play_action_anim(anim_name: String, duration_fallback: float = 0.6) -> void:
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	if not anim_sprite.sprite_frames.has_animation(anim_name):
		return
	if (anim_name == "attack" or anim_name == "skill") and _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	_action_anim = anim_name
	var clip_len := duration_fallback
	var fps: float = anim_sprite.sprite_frames.get_animation_speed(anim_name)
	var frames: int = anim_sprite.sprite_frames.get_frame_count(anim_name)
	if fps > 0.0 and frames > 0:
		clip_len = maxf(clip_len, float(frames) / fps + 0.08)
	_action_anim_timer = clip_len
	anim_sprite.stop()
	anim_sprite.frame = 0
	anim_sprite.play(anim_name)


func _on_anim_sprite_finished() -> void:
	if _action_anim == "":
		return
	var finished_action := _action_anim
	_action_anim = ""
	_action_anim_timer = 0.0
	if finished_action == "skill" and _skill_pending:
		_flush_pending_skill()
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
		_skill_pending = false
		_skill_pending_card = null
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		_update_wing_wind(delta)
		return

	if stationed_on_tower:
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		global_position = _clamp_to_arena(global_position, true)
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		_update_wing_wind(delta)
		return
	
	if _combat_arrow != null and _combat_arrow.visible:
		_combat_arrow.position.y = _arrow_base_y + sin(Time.get_ticks_msec() * 0.008) * 1.5

	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	_tick_unit_buffs(delta)
	if _action_anim != "":
		_action_anim_timer -= delta
		if _action_anim_timer <= 0.0:
			var timed_out_action := _action_anim
			_action_anim = ""
			if timed_out_action == "skill" and _skill_pending:
				_flush_pending_skill()
		elif _action_anim == "attack" or _action_anim == "skill":
			velocity = Vector2.ZERO
			desired_move_dir = Vector2.ZERO
			_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
			_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 12.0))
			_update_wing_wind(delta)
			return
	elif anim_sprite != null and anim_sprite.is_playing() and (anim_sprite.animation == "attack" or anim_sprite.animation == "skill"):
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 12.0))
		_update_wing_wind(delta)
		return
	
	if _attack_ready:
		if _try_perform_attack():
			_attack_ready = false
			if attack_timer:
				attack_timer.start()

	if ai_controller == null or ai_controller.heuristic == "human":
		_apply_fallback_tactics()
	
	var ally_sep := _get_separation_force("player_units", 28.0) * 0.95
	var enemy_sep := _get_separation_force("enemies", 18.0) * 0.55
	var final_dir := (desired_move_dir + ally_sep + enemy_sep).limit_length(1.0)
	var iso_velocity := Vector2(final_dir.x, final_dir.y * 0.5) * move_speed
	velocity = iso_velocity
	move_and_slide()
	global_position = _clamp_to_arena(global_position)
	
	if absf(desired_move_dir.x) > 0.1 and _action_anim == "":
		_set_visual_flip_h(desired_move_dir.x < 0.0)
	
	var speed := velocity.length()
	if speed > 8.5:
		_idle_hysteresis = 0.14
	elif speed <= 4.0:
		_idle_hysteresis = maxf(0.0, _idle_hysteresis - delta)
	var is_moving := speed > 8.5 or (_idle_hysteresis > 0.0 and speed > 2.0)
	if anim_sprite and anim_sprite.sprite_frames and _action_anim == "":
		var desired_locomotion := "move" if (is_moving and anim_sprite.sprite_frames.has_animation("move")) else "idle"
		if anim_sprite.animation != desired_locomotion or not anim_sprite.is_playing():
			anim_sprite.play(desired_locomotion)

	var has_move_clip := anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("move")
	var is_flying_wyvern := card_data != null and card_data.suit == CardData.Suit.SPADE and not card_data.is_joker
	if is_flying_wyvern:
		var dashing := (_action_anim == "dash") or (_dash_tween != null and _dash_tween.is_valid())
		_update_wyvern_flight_visual(is_moving or dashing, final_dir, delta)
	elif is_moving:
		var lean_amp := 0.025 if has_move_clip else 0.07
		_set_visual_rotation(sin(Time.get_ticks_msec() * 0.015) * lean_amp)
	else:
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
	_update_wing_wind(delta)


func _update_wyvern_flight_visual(is_flying: bool, move_dir: Vector2, delta: float) -> void:
	if card_data == null or card_data.suit != CardData.Suit.SPADE or card_data.is_joker:
		return
	var target_offset := Vector2.ZERO
	var target_rot := 0.0
	if is_flying:
		var hover_y := -6.5 + sin(Time.get_ticks_msec() * 0.013) * 1.8
		target_offset = Vector2(clampf(move_dir.x, -1.0, 1.0) * 2.5, hover_y)
		target_rot = clampf(move_dir.x, -1.0, 1.0) * 0.14 + sin(Time.get_ticks_msec() * 0.016) * 0.035
	var base_pos := sprite.position if sprite != null else Vector2.ZERO
	if anim_sprite != null and is_instance_valid(anim_sprite):
		anim_sprite.position = anim_sprite.position.lerp(base_pos + target_offset, minf(1.0, delta * 12.0))
	_set_visual_rotation(lerpf(sprite.rotation if sprite != null else 0.0, target_rot, minf(1.0, delta * 12.0)))
	if _shadow_poly != null and is_instance_valid(_shadow_poly):
		var target_shadow_scale := Vector2(0.70, 0.70) if is_flying else Vector2(0.88, 0.88)
		var target_shadow_alpha := 0.24 if is_flying else 0.36
		_shadow_poly.scale = _shadow_poly.scale.lerp(target_shadow_scale, minf(1.0, delta * 10.0))
		_shadow_poly.color.a = lerpf(_shadow_poly.color.a, target_shadow_alpha, minf(1.0, delta * 10.0))

func _is_combat_active() -> bool:
	if is_training_unit:
		return true
	var board := get_tree().get_first_node_in_group("board_manager")
	if board and board.get("wave_spawner") != null:
		return board.wave_spawner.is_wave_active
	return true

func _try_perform_attack() -> bool:
	if is_dead or not _is_combat_active() or _is_action_locked():
		return false
	if card_data and card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self and not injured.is_dead and injured.hp < injured.max_hp:
			_set_visual_flip_h((injured.global_position.x - global_position.x) < 0.0)
			_play_action_anim("attack", _attack_duration + 0.08)
			if _attack_hit_tween and _attack_hit_tween.is_valid():
				_attack_hit_tween.kill()
			_attack_hit_tween = create_tween()
			_attack_hit_tween.tween_interval(_attack_strike_delay)
			_attack_hit_tween.tween_callback(_apply_synced_unit_heal.bind(injured.get_instance_id()))
			return true

	var target := _find_priority_enemy()
	if target and global_position.distance_to(target.global_position) <= attack_range:
		_set_visual_flip_h((target.global_position.x - global_position.x) < 0.0)
		_play_action_anim("attack", _attack_duration + 0.08)
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		_attack_hit_tween = create_tween()
		_attack_hit_tween.tween_interval(_attack_strike_delay)
		_attack_hit_tween.tween_callback(_apply_synced_unit_attack.bind(target.get_instance_id()))
		return true
	return false


func _on_attack_timer_timeout() -> void:
	if is_dead or not _is_combat_active():
		return
	if _try_perform_attack():
		_attack_ready = false
	else:
		_attack_ready = true
		if attack_timer:
			attack_timer.stop()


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
		if _lifesteal_ratio > 0.0 and not is_dead:
			heal(attack_damage * _lifesteal_ratio)
		if killed and ai_controller and ai_controller.has_method("reward_kill"):
			ai_controller.reward_kill()

func _tick_unit_buffs(delta: float) -> void:
	if _dr_timer > 0.0:
		_dr_timer -= delta
		if _dr_timer <= 0.0:
			_damage_reduction = 0.0
	if _reflect_timer > 0.0:
		_reflect_timer -= delta
		if _reflect_timer <= 0.0:
			_reflect_ratio = 0.0
	if _shield_timer > 0.0:
		_shield_timer -= delta
		if _shield_timer <= 0.0:
			_shield_hp = 0.0
	if _frenzy_timer > 0.0:
		_frenzy_timer -= delta
		if _frenzy_timer <= 0.0:
			_lifesteal_ratio = 0.0
			move_speed = _base_move_speed
			if attack_timer and _base_attack_wait > 0.0:
				attack_timer.wait_time = _base_attack_wait

func apply_defense_buff(dr: float, duration: float) -> void:
	_damage_reduction = maxf(_damage_reduction, clampf(dr, 0.0, 0.75))
	_dr_timer = maxf(_dr_timer, duration)

func apply_thorns_shield(shield_amount: float, reflect_ratio: float, duration: float) -> void:
	_shield_hp = maxf(_shield_hp, shield_amount)
	_shield_timer = maxf(_shield_timer, duration)
	_reflect_ratio = maxf(_reflect_ratio, reflect_ratio)
	_reflect_timer = maxf(_reflect_timer, duration)
	apply_defense_buff(0.30, duration)

func apply_frenzy_buff(spd_mult: float, atk_rate_mult: float, lifesteal: float, duration: float) -> void:
	_frenzy_timer = maxf(_frenzy_timer, duration)
	_lifesteal_ratio = maxf(_lifesteal_ratio, lifesteal)
	if _base_move_speed > 0.0:
		move_speed = maxf(move_speed, _base_move_speed * spd_mult)
	if attack_timer and _base_attack_wait > 0.0:
		attack_timer.wait_time = minf(attack_timer.wait_time, _base_attack_wait / maxf(1.0, atk_rate_mult))

func take_damage(amount: float) -> bool:
	if is_dead:
		return false
	var dmg := amount * (1.0 - _damage_reduction)
	if _shield_hp > 0.0:
		var absorbed := minf(_shield_hp, dmg)
		_shield_hp -= absorbed
		dmg -= absorbed
	if _reflect_ratio > 0.0 and dmg > 0.0 and is_inside_tree():
		var thorn_dmg := maxf(2.0, amount * _reflect_ratio)
		for en in get_tree().get_nodes_in_group("enemies"):
			if en is Node2D and is_instance_valid(en) and global_position.distance_to(en.global_position) <= 52.0:
				if en.has_method("take_damage"):
					en.take_damage(thorn_dmg)
	hp -= dmg
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	if ai_controller and ai_controller.has_method("reward_damage"):
		ai_controller.reward_damage(dmg / max_hp)
	
	if hp <= 0.0:
		_skill_pending = false
		_skill_pending_card = null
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
	_action_anim = ""
	_action_anim_timer = 0.0
	_skill_pending = false
	_skill_pending_card = null
	_attack_ready = false
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0
	if _base_move_speed > 0.0:
		move_speed = _base_move_speed
	if attack_timer:
		if _base_attack_wait > 0.0:
			attack_timer.wait_time = _base_attack_wait
		attack_timer.start()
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
	_arrow_base_y = top_y - 19.0
	if _combat_arrow:
		_combat_arrow.position = Vector2(0.0, _arrow_base_y)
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
	for tw in _skill_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_skill_tweens.clear()
	if ai_controller:
		var sync_node := get_tree().root.find_child("Sync", true, false)
		if sync_node and "agents_inference" in sync_node:
			sync_node.agents_inference.erase(ai_controller)
	if is_training_unit:
		push_error("TRAINING UNIT FREED! Stack trace:")
		print_stack()

func trigger_dash() -> void:
	if stationed_on_tower or is_dead or not _is_combat_active() or _is_action_locked() or dash_cooldown > 0.0 or desired_move_dir == Vector2.ZERO:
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
	_attack_ready = false
	_skill_pending = false
	_skill_pending_card = null
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0
	if _base_move_speed > 0.0:
		move_speed = _base_move_speed
	if attack_timer:
		if _base_attack_wait > 0.0:
			attack_timer.wait_time = _base_attack_wait
		attack_timer.start()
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
	if is_dead or not _is_combat_active() or _is_action_locked() or _skill_pending or skill_cooldown > 0.0 or card_data == null:
		return
	skill_cooldown = skill_max_cooldown
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		if not board.spend_stamina(skill_stamina_cost):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("skill", false)
			return

	# Face intended target cleanly during the wind-up animation
	if card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self:
			_set_visual_flip_h((injured.global_position.x - global_position.x) < 0.0)
	else:
		var look_target := _find_priority_enemy()
		if look_target:
			_set_visual_flip_h((look_target.global_position.x - global_position.x) < 0.0)

	if anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("skill"):
		_skill_pending = true
		_skill_pending_card = card_data
		_play_action_anim("skill", 0.62)
		return

	_execute_skill_payload(card_data)


func _flush_pending_skill() -> void:
	var data := _skill_pending_card if _skill_pending_card != null else card_data
	_skill_pending = false
	_skill_pending_card = null
	if is_dead or not _is_combat_active() or data == null:
		return
	_execute_skill_payload(data)


func _execute_skill_payload(data: CardData) -> void:
	var targets_affected: int = 0
	if data.ascended_form != CardData.AscendedForm.NONE:
		targets_affected = _trigger_ascended_skill(data.ascended_form)
	else:
		match data.suit:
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


func _collect_enemies_in_range(max_range: float) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and global_position.distance_to(node.global_position) <= max_range:
			out.append(node as Node2D)
	return out

func _hit_enemy_node(enemy: Node2D, dmg: float) -> bool:
	if enemy == null or not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
		return false
	var killed: bool = enemy.take_damage(dmg)
	if killed and ai_controller and ai_controller.has_method("reward_kill"):
		ai_controller.reward_kill()
	return killed

func _find_densest_enemy_center(max_range: float, cluster_r: float = 70.0) -> Vector2:
	var enemies := _collect_enemies_in_range(max_range)
	if enemies.is_empty():
		return Vector2.ZERO
	var best_pos: Vector2 = enemies[0].global_position
	var best_cnt := -1
	for anchor in enemies:
		var cnt := 0
		for other in enemies:
			if anchor.global_position.distance_to(other.global_position) <= cluster_r:
				cnt += 1
		if cnt > best_cnt:
			best_cnt = cnt
			best_pos = anchor.global_position
	return best_pos

func _skill_evo_wyvern(tier_idx: int, form: CardData.AscendedForm) -> int:
	var enemies := _collect_enemies_in_range(260.0)
	if enemies.is_empty():
		return 0
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Nightblade Lunge: Carve a 155px razor wind corridor, slicing all enemies touched + Shadow Bleed DoT.
			var target := _find_nearest_enemy()
			if target == null:
				target = enemies[0]
			var start_p := global_position
			var aim_dir := (target.global_position - start_p).normalized() if start_p.distance_to(target.global_position) > 1.0 else Vector2.RIGHT
			var end_p := _clamp_to_arena(start_p + aim_dir * 155.0)
			_spawn_dash_afterimages(start_p, end_p)
			_spawn_vfx_beam(start_p + Vector2(0.0, -12.0), end_p + Vector2(0.0, -12.0), Color(0.55, 0.95, 1.1))
			global_position = end_p
			_set_visual_flip_h(aim_dir.x < 0.0)
			for en in enemies:
				if is_instance_valid(en):
					var closest := Geometry2D.get_closest_point_to_segment(en.global_position, start_p, end_p)
					if en.global_position.distance_to(closest) <= 28.0:
						affected += 1
						_spawn_sheet_vfx(SHADOW_BLINK_VFX_SHEET, en.global_position, 3, 3, 7, 18.0, Vector2(0.0, -14.0), Vector2.ONE * 0.85, false, Color(0.75, 1.05, 1.25))
						_hit_enemy_node(en, attack_damage * 1.95)
						if is_instance_valid(en) and en.has_method("apply_dot"):
							en.apply_dot(attack_damage * 0.65, 2.5, Color(0.75, 0.45, 1.2))
			var b1 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if b1:
				b1.add_squad_stamina(10.0)

		CardData.AscendedForm.GREATER_FLUSH:
			# Abyssal Ambush: Summon 3 shadow clones striking 3 separate enemies simultaneously across 240px.
			var hits_list: Array[Node2D] = _collect_enemies_in_range(240.0)
			hits_list.sort_custom(func(a, b): return a.get("hp") < b.get("hp"))
			var strikes := mini(3, hits_list.size())
			for i in range(strikes):
				var en := hits_list[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_dash_afterimages(global_position, en.global_position)
					_spawn_sheet_vfx(SHADOW_BLINK_VFX_SHEET, en.global_position, 3, 3, 7, 18.0, Vector2(0.0, -14.0), Vector2.ONE * 1.0, false, Color(0.85, 0.55, 1.35))
					if en.has_method("apply_slow"):
						en.apply_slow(0.50, 1.6)
					_hit_enemy_node(en, attack_damage * 1.9)

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Twinfang Eclipse: Tether the 2 highest-HP enemies with twin chains, draining 35% of total damage as HP.
			var sorted := _collect_enemies_in_range(210.0)
			if sorted.is_empty():
				return 0
			sorted.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var t1 := sorted[0]
			var t2 := sorted[1] if sorted.size() > 1 else sorted[0]
			var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.SPADE
			var link_col: Color = SUIT_VFX_TINT.get(sec_suit, Color(0.95, 0.55, 1.25))
			_spawn_vfx_beam(global_position + Vector2(0.0, -12.0), t1.global_position + Vector2(0.0, -12.0), link_col)
			if t2 != t1:
				_spawn_vfx_beam(t1.global_position + Vector2(0.0, -12.0), t2.global_position + Vector2(0.0, -12.0), link_col)
			var total_dmg := 0.0
			for target_n in ([t1, t2] if t2 != t1 else [t1]):
				if is_instance_valid(target_n):
					affected += 1
					_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, target_n.global_position, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 0.85, true, link_col)
					if target_n.has_method("apply_slow"):
						target_n.apply_slow(0.45, 2.0)
					var dealt := attack_damage * 2.35
					total_dmg += dealt
					_hit_enemy_node(target_n, dealt)
			heal(total_dmg * 0.35)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Phantom Guillotine: Execute dive onto the highest-HP enemy (+missing HP execute) + vortex pull + dash reset.
			var pool := _collect_enemies_in_range(250.0)
			if pool.is_empty():
				return 0
			pool.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var boss := pool[0]
			var dive_pos := _clamp_to_arena(boss.global_position + Vector2(12.0, 0.0))
			_spawn_dash_afterimages(global_position, dive_pos)
			global_position = dive_pos
			_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, dive_pos, 4, 4, 14, 18.0, Vector2(0.0, -34.0), Vector2.ONE * 0.95, false, Color(0.9, 0.65, 1.35))
			for en in pool:
				if is_instance_valid(en) and dive_pos.distance_to(en.global_position) <= 85.0:
					affected += 1
					en.global_position = _clamp_to_arena(en.global_position.lerp(dive_pos, 0.45))
					var e_hp := float(en.get("hp"))
					var e_max := maxf(1.0, float(en.get("max_hp")))
					var missing_ratio := clampf(1.0 - (e_hp / e_max), 0.0, 1.0)
					_hit_enemy_node(en, attack_damage * (2.25 + missing_ratio * 1.45))
			dash_cooldown = 0.0

		CardData.AscendedForm.ROYAL_MONARCH:
			# Eclipse Execution: Meteor void slashes on densest enemy cluster + Eclipse Frenzy (speed, atk rate, lifesteal).
			var center := _find_densest_enemy_center(260.0, 75.0)
			_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, center, 6, 6, 32, 22.0, Vector2(0.0, -84.0), Vector2.ONE * 0.8, false, Color(0.95, 0.6, 1.4))
			for en in _collect_enemies_in_range(280.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 95.0:
					affected += 1
					var killed := _hit_enemy_node(en, attack_damage * 3.1)
					if killed:
						var bm := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
						if bm:
							bm.add_squad_stamina(18.0)
			apply_frenzy_buff(1.30, 1.35, 0.30, 4.0)
			dash_cooldown = 0.0
	return maxi(1, affected)


func _skill_evo_phoenix(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Sunburst Mending: Global-range homing Sun Lance saving the lowest-HP ratio ally + sunburst dome VFX.
			var target_ally: BaseUnit = _find_lowest_hp_ally()
			if target_ally == null or target_ally.is_dead:
				target_ally = self
			_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, global_position + Vector2(0.0, -14.0), target_ally.global_position + Vector2(0.0, -12.0), Color(1.25, 0.95, 0.45), 0.95, 3, 3, 8, 0.14)
			target_ally.heal(attack_damage * 2.55)
			_spawn_sheet_vfx(PHOENIX_VFX_SUNBURST, target_ally.global_position, 9, 1, 9, 15.0, Vector2(0.0, -18.0), Vector2.ONE * 1.15, false, Color.WHITE)
			_spawn_vfx_ring(target_ally.global_position, 68.0, Color(1.0, 0.85, 0.35, 0.22))
			affected += 1
			for en in get_tree().get_nodes_in_group("enemies"):
				if en is Node2D and is_instance_valid(en) and target_ally.global_position.distance_to(en.global_position) <= 70.0:
					affected += 1
					_hit_enemy_node(en as Node2D, attack_damage * 1.4)

		CardData.AscendedForm.GREATER_FLUSH:
			# Verdant Renewal: Plant a 4-second Emerald Lotus Sanctuary Garden pulsing 4 healing waves + hasting allies inside.
			var squad_pos := Vector2.ZERO
			var allies: Array[BaseUnit] = []
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					allies.append(node as BaseUnit)
					squad_pos += node.global_position
			var garden_center := (squad_pos / float(allies.size())) if not allies.is_empty() else global_position
			_spawn_sheet_vfx(PHOENIX_VFX_VERDANT, garden_center, 9, 1, 9, 11.0, Vector2.ZERO, Vector2.ONE * 1.5, true, Color(1.0, 1.0, 1.0, 0.86))
			for ally in allies:
				if ally.global_position.distance_to(garden_center) <= 125.0:
					affected += 1
					ally.apply_frenzy_buff(1.25, 1.22, 0.0, 4.0)
			var tw_g := _track_skill_tween(create_tween())
			for tick in range(4):
				if tick > 0:
					tw_g.tween_interval(0.95)
				tw_g.tween_callback(_tick_verdant_renewal.bind(garden_center))

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Harmonic Choir: Equalize all living allies' HP upward, surge +22 Squad Stamina, with prismatic chime VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_CHOIR, global_position, 9, 1, 9, 15.0, Vector2(0.0, -16.0), Vector2.ONE * 1.25, false, Color.WHITE)
			var best_ratio := 0.0
			var choir_allies: Array[BaseUnit] = []
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					var u := node as BaseUnit
					choir_allies.append(u)
					best_ratio = maxf(best_ratio, u.hp / maxf(1.0, u.max_hp))
			for u in choir_allies:
				affected += 1
				var target_hp := maxf(u.hp, u.max_hp * best_ratio)
				u.heal(maxf(attack_damage * 1.4, target_hp - u.hp))
				if u != self:
					_spawn_vfx_beam(global_position + Vector2(0.0, -14.0), u.global_position + Vector2(0.0, -12.0), Color(0.95, 0.72, 1.0))
				var near_e := _find_nearest_enemy_from(u.global_position, 95.0)
				if near_e != null:
					_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, u.global_position + Vector2(0.0, -12.0), near_e.global_position + Vector2(0.0, -12.0), Color(0.85, 1.1, 1.25), 0.65, 3, 3, 8, 0.12)
					_hit_enemy_node(near_e, attack_damage * 1.25)
			var b3 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if b3:
				b3.add_squad_stamina(22.0)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Celestial Halo: Wrap nearby allies in absorbing Flame Barriers + 45% fire reflect thorns with seraph halo VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_HALO, global_position, 9, 1, 9, 15.0, Vector2(0.0, -20.0), Vector2.ONE * 1.25, false, Color(1.0, 1.0, 1.0, 0.92))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 150.0:
					affected += 1
					node.apply_thorns_shield(attack_damage * 2.4, 0.45, 4.5)
					node.heal(attack_damage * 1.1)
					_spawn_vfx_ring(node.global_position, 28.0, Color(1.0, 0.85, 0.4, 0.35))

		CardData.AscendedForm.ROYAL_MONARCH:
			# Eternal Sunrise: Arena-wide ally restoration + attack haste + lingering solar burn DoT with cosmic sunrise circle VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_SUNRISE, global_position, 9, 1, 9, 13.5, Vector2.ZERO, Vector2.ONE * 2.0, true, Color(1.0, 1.0, 1.0, 0.85))
			_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, global_position, 6, 6, 32, 20.0, Vector2(0.0, -84.0), Vector2.ONE * 0.85, false, Color(1.0, 0.92, 0.65, 0.65))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 2.2)
					node.apply_frenzy_buff(1.18, 1.25, 0.0, 4.5)
			for en in _collect_enemies_in_range(240.0):
				if is_instance_valid(en):
					affected += 1
					_hit_enemy_node(en, attack_damage * 1.75)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.75, 3.0, Color(1.25, 0.85, 0.35))
	return maxi(1, affected)

func _find_nearest_enemy_from(pos: Vector2, max_r: float) -> Node2D:
	var best: Node2D = null
	var best_d := max_r
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var d := pos.distance_to(node.global_position)
			if d < best_d:
				best_d = d
				best = node as Node2D
	return best


func _skill_evo_golem(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 1
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Tectonic Crag: Directional 165px seismic fissure spike wave toward enemies, damaging & rooting them.
			var target := _find_nearest_enemy()
			var start_p := global_position
			var aim_dir := (target.global_position - start_p).normalized() if (target != null and start_p.distance_to(target.global_position) > 1.0) else Vector2.RIGHT
			var end_p := start_p + aim_dir * 165.0
			_spawn_vfx_beam(start_p, end_p, Color(1.0, 0.68, 0.25, 0.9))
			for step_i in range(1, 5):
				_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, start_p + aim_dir * (36.0 * step_i), 3, 3, 8, 16.0, Vector2.ZERO, Vector2.ONE * 0.65, true, Color(1.0, 0.82, 0.45, 0.8))
			for en in _collect_enemies_in_range(185.0):
				if is_instance_valid(en):
					var closest := Geometry2D.get_closest_point_to_segment(en.global_position, start_p, end_p)
					if en.global_position.distance_to(closest) <= 30.0:
						affected += 1
						if en.has_method("apply_slow"):
							en.apply_slow(0.0, 1.6)
						_hit_enemy_node(en, attack_damage * 1.95)

		CardData.AscendedForm.GREATER_FLUSH:
			# Ironclad Quake: Taunt magnetic shock-roar (145px) forcing enemies onto Golem + 45% Damage Reduction (4s).
			_spawn_sheet_vfx(GREATER_TEMPEST_VFX_SHEET, global_position, 4, 3, 11, 16.0, Vector2(0.0, -10.0), Vector2.ONE * 1.2, false, SUIT_VFX_TINT[CardData.Suit.CLUB])
			heal(max_hp * 0.20)
			apply_defense_buff(0.45, 4.0)
			for en in _collect_enemies_in_range(145.0):
				if is_instance_valid(en):
					affected += 1
					if en.has_method("apply_taunt"):
						en.apply_taunt(self, 3.5)
					en.global_position = _clamp_to_arena(en.global_position.lerp(global_position, 0.25))
					_hit_enemy_node(en, attack_damage * 1.55)

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Bastion Vortex: Reverse implosion pulling enemies INWARD to center + converting hits to ally healing.
			_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, global_position, 4, 3, 12, 14.0, Vector2.ZERO, Vector2.ONE * 1.2, true, Color(1.1, 0.85, 0.5, 0.72))
			var pulled_hits := 0
			for en in _collect_enemies_in_range(140.0):
				if is_instance_valid(en):
					affected += 1
					pulled_hits += 1
					en.global_position = _clamp_to_arena(global_position + (en.global_position - global_position).limit_length(16.0))
					if en.has_method("apply_slow"):
						en.apply_slow(0.30, 1.8)
					_hit_enemy_node(en, attack_damage * 2.1)
			var ally_heal := attack_damage * (0.9 + 0.25 * float(pulled_hits))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 115.0:
					node.heal(ally_heal)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Titan Rupture: 3 sequential expanding tremor rings (60 -> 105 -> 150px) crushing elites & knocking outward.
			_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, global_position, 4, 4, 14, 16.0, Vector2(0.0, -38.0), Vector2.ONE, false, Color(1.2, 0.85, 0.45))
			heal(max_hp * 0.18)
			var radii := [62.0, 108.0, 152.0]
			var tw_r := _track_skill_tween(create_tween())
			for r_idx in range(radii.size()):
				var ring_r: float = radii[r_idx]
				var mult := 1.15 + float(r_idx) * 0.30
				if r_idx > 0:
					tw_r.tween_interval(0.24)
				tw_r.tween_callback(_tick_titan_rupture.bind(ring_r, mult))
			affected += _collect_enemies_in_range(152.0).size()

		CardData.AscendedForm.ROYAL_MONARCH:
			# Worldbreaker Slam: Meteor leap onto densest enemy cluster within 195px + massive crater + 60% Monolith Armor.
			var center := _find_densest_enemy_center(195.0, 80.0)
			if center == Vector2.ZERO:
				center = global_position
			var land_pos := _clamp_to_arena(center)
			_spawn_dash_afterimages(global_position, land_pos)
			global_position = land_pos
			_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, land_pos, 6, 6, 32, 20.0, Vector2(0.0, -84.0), Vector2.ONE * 0.95, false, Color(1.2, 0.85, 0.4))
			_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, land_pos, 3, 3, 8, 14.0, Vector2.ZERO, Vector2.ONE * 2.8, true, Color(1.0, 0.9, 0.65, 0.85))
			heal(max_hp * 0.25)
			apply_defense_buff(0.60, 4.0)
			for en in _collect_enemies_in_range(140.0):
				if is_instance_valid(en):
					affected += 1
					var away := (en.global_position - land_pos)
					var ad := away.normalized() if away.length_squared() > 0.01 else Vector2.RIGHT
					en.global_position = _clamp_to_arena(en.global_position + ad * 32.0)
					if en.has_method("apply_slow"):
						en.apply_slow(0.25, 2.4)
					_hit_enemy_node(en, attack_damage * 3.15)
	return affected


func _skill_evo_archer(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Gale Twinshot: 5-arrow fan cone volley + tactical backstep vault away from nearest enemy.
			var target := _find_nearest_enemy()
			if target == null:
				return 0
			var aim_dir := (target.global_position - global_position).normalized() if global_position.distance_to(target.global_position) > 0.1 else Vector2.RIGHT
			var spread := [-0.36, -0.18, 0.0, 0.18, 0.36]
			var all_enemies := _collect_enemies_in_range(195.0)
			var hit_set := {}
			for ang_off in spread:
				var ray_dir := aim_dir.rotated(ang_off)
				var ray_end := global_position + ray_dir * 185.0
				_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), ray_end + Vector2(0.0, -12.0), Color(0.55, 1.35, 1.25), 0.72, 1, 1, 1, 0.11)
				for en in all_enemies:
					if is_instance_valid(en) and not hit_set.has(en.get_instance_id()):
						var cp := Geometry2D.get_closest_point_to_segment(en.global_position, global_position, ray_end)
						if en.global_position.distance_to(cp) <= 22.0:
							hit_set[en.get_instance_id()] = true
							affected += 1
							_hit_enemy_node(en, attack_damage * 1.6)
			# Kite vault backward safely inside deploy bounds
			var hop_pos := _clamp_to_arena(global_position - aim_dir * 38.0)
			_spawn_dash_afterimages(global_position, hop_pos)
			global_position = hop_pos

		CardData.AscendedForm.GREATER_FLUSH:
			# Starfall Barrage: 4 timed waves of sky-raining AoE arrows over 1.8s onto enemy cluster.
			var drop_center := _find_densest_enemy_center(260.0, 85.0)
			if drop_center == Vector2.ZERO:
				return 0
			var tw_s := _track_skill_tween(create_tween())
			for w in range(4):
				if w > 0:
					tw_s.tween_interval(0.45)
				tw_s.tween_callback(_tick_starfall_barrage.bind(drop_center))
			affected = maxi(1, _collect_enemies_in_range(260.0).size())

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Prism Volley: Chain-ricochet crystal beam hopping across up to 6 distinct enemies + heal lowest ally.
			var pool := _collect_enemies_in_range(260.0)
			if pool.is_empty():
				return 0
			var cur_pos := global_position + Vector2(0.0, -14.0)
			var used := {}
			var max_bounces := mini(6, pool.size())
			var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.DIAMOND
			var beam_col: Color = SUIT_VFX_TINT.get(sec_suit, Color(0.75, 0.55, 1.35))
			for b in range(max_bounces):
				var next_e: Node2D = null
				var best_d := INF
				for cand in pool:
					if is_instance_valid(cand) and not used.has(cand.get_instance_id()):
						var d := cur_pos.distance_to(cand.global_position)
						if d < best_d:
							best_d = d
							next_e = cand
				if next_e == null:
					break
				used[next_e.get_instance_id()] = true
				affected += 1
				var next_p := next_e.global_position + Vector2(0.0, -12.0)
				_spawn_vfx_beam(cur_pos, next_p, beam_col)
				_spawn_projectile_vfx(ARCHER_ARROW_TEX, cur_pos, next_p, Color(1.15, 0.85, 1.35), 0.72, 1, 1, 1, 0.08)
				_hit_enemy_node(next_e, attack_damage * (1.45 + 0.16 * float(b)))
				cur_pos = next_p
			var needy := _find_lowest_hp_ally()
			if needy != null and not needy.is_dead:
				needy.heal(attack_damage * 1.15)
			var bm4 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm4:
				bm4.add_squad_stamina(12.0)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Skyline Railshot: Global-range boss sniper beam targeting highest-HP enemy + 35% Vulnerability mark (4.5s).
			var all_e := _collect_enemies_in_range(999.0)
			if all_e.is_empty():
				return 0
			all_e.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var boss := all_e[0]
			affected = 1
			var from_p := global_position + Vector2(0.0, -14.0)
			var to_p := boss.global_position + Vector2(0.0, -12.0)
			_spawn_vfx_beam(from_p, to_p, Color(0.6, 0.95, 1.4, 1.0))
			_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, boss.global_position, 4, 4, 14, 18.0, Vector2(0.0, -30.0), Vector2.ONE * 0.8, false, Color(0.6, 0.95, 1.4))
			if boss.has_method("apply_vulnerable"):
				boss.apply_vulnerable(1.35, 4.5)
			_hit_enemy_node(boss, attack_damage * 3.35)

		CardData.AscendedForm.ROYAL_MONARCH:
			# Crown Meteor Volley: 7 rapid homing crown arrows with 48px star-nova splash + 35% attack speed frenzy (4s).
			var targets := _collect_enemies_in_range(340.0)
			if targets.is_empty():
				return 0
			apply_frenzy_buff(1.15, 1.35, 0.0, 4.0)
			affected = targets.size()
			var tw_m := _track_skill_tween(create_tween())
			for idx in range(7):
				if idx > 0:
					tw_m.tween_interval(0.11)
				tw_m.tween_callback(_tick_crown_meteor.bind(idx))
	return maxi(1, affected)


func _tick_verdant_renewal(garden_center: Vector2) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(garden_center, 118.0, Color(0.55, 1.0, 0.72, 0.25))
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and not node.is_dead and node.global_position.distance_to(garden_center) <= 125.0:
			node.heal(attack_damage * 0.95)


func _tick_titan_rupture(ring_r: float, mult: float) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(global_position, ring_r, Color(1.0, 0.72, 0.3, 0.35))
	_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, global_position, 3, 3, 8, 16.0, Vector2.ZERO, Vector2.ONE * (ring_r / 50.0), true, Color(1.0, 0.85, 0.5, 0.7))
	for en in _collect_enemies_in_range(ring_r):
		if is_instance_valid(en):
			var push := (en.global_position - global_position)
			var pd := push.normalized() if push.length_squared() > 0.01 else Vector2.RIGHT
			en.global_position = _clamp_to_arena(en.global_position + pd * 16.0)
			var elite_bonus := 1.35 if float(en.get("max_hp")) >= 90.0 else 1.0
			_hit_enemy_node(en, attack_damage * mult * elite_bonus)


func _tick_starfall_barrage(drop_center: Vector2) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(drop_center, 85.0, Color(0.55, 0.9, 1.0, 0.28))
	for arrow_i in range(3):
		var off := Vector2(randf_range(-42.0, 42.0), randf_range(-20.0, 20.0))
		_spawn_projectile_vfx(ARCHER_ARROW_TEX, drop_center + off + Vector2(-12.0, -90.0), drop_center + off, Color(0.8, 1.25, 1.4), 0.72, 1, 1, 1, 0.12)
	for en in get_tree().get_nodes_in_group("enemies"):
		if en is Node2D and is_instance_valid(en) and drop_center.distance_to(en.global_position) <= 88.0:
			_hit_enemy_node(en as Node2D, attack_damage * 0.95)


func _tick_crown_meteor(idx: int) -> void:
	if is_dead or not is_inside_tree():
		return
	var live := _collect_enemies_in_range(340.0)
	if live.is_empty():
		return
	var pick := live[idx % live.size()]
	var dest := pick.global_position + Vector2(0.0, -12.0)
	_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), dest, Color(1.35, 1.05, 0.45), 0.82, 1, 1, 1, 0.10)
	_spawn_sheet_vfx(ASCENDED_NOVA_VFX_SHEET, pick.global_position, 6, 6, 32, 24.0, Vector2(0.0, -10.0), Vector2.ONE * 0.55, false, Color(1.0, 0.9, 0.5))
	for near_en in live:
		if is_instance_valid(near_en) and near_en.global_position.distance_to(pick.global_position) <= 50.0:
			_hit_enemy_node(near_en, attack_damage * (1.2 if near_en == pick else 0.72))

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
	if dist > 172.0 or dist < 24.0:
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
	return 1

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
			
	return healed_count

# 3. CLUB: Seismic Slam (AoE stun/knockback + 1.5x damage to all enemies within 60px)
func _skill_seismic_slam() -> int:
	_spawn_sheet_vfx(SEISMIC_SLAM_VFX_SHEET, global_position, 3, 3, 8, 14.0, Vector2.ZERO, Vector2.ONE * (60.0 / 44.0), true, Color(1.0, 1.0, 1.0, 0.9))
	var hit_count := 0
	
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var enemy := node as Node2D
			var to_enemy: Vector2 = enemy.global_position - global_position
			if to_enemy.length() <= 60.0:
				hit_count += 1
				var push_dir := to_enemy.normalized() if to_enemy.length() > 0.01 else Vector2.RIGHT
				enemy.global_position += push_dir * 24.0
				if enemy.has_method("apply_slow"):
					enemy.apply_slow(0.55, 1.8)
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
			
	return hit_count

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
			
	return hit_count

func _spawn_phoenix_heal_vfx(center: Vector2, radius: float) -> void:
	# Dedicated 2:1 isometric golden aura rendered softly on GroundVFX behind all units,
	# with a crisp opaque black outer border shader while keeping the interior dim.
	var aura_scale: float = radius / 54.0
	var vfx := _spawn_sheet_vfx(
		PHOENIX_HEAL_AURA_SHEET,
		center,
		4,
		3,
		12,
		12.0,
		Vector2(0.0, -16.0),
		Vector2.ONE * aura_scale,
		true,
		Color(1.15, 1.04, 0.84, 0.52)
	)
	if vfx != null:
		if _phoenix_aura_shader == null:
			_phoenix_aura_shader = Shader.new()
			_phoenix_aura_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.05) {
		discard;
	}
	vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
	float edge = min(
		min(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a),
		min(texture(TEXTURE, UV + vec2(0.0, px.y)).a, texture(TEXTURE, UV - vec2(0.0, px.y)).a)
	);
	if (edge < 0.08) {
		float fade = clamp(COLOR.a / 0.52, 0.0, 1.0);
		COLOR = vec4(0.03, 0.02, 0.03, 0.95 * fade);
	} else {
		COLOR = tex * COLOR;
	}
}
"""
		var mat := ShaderMaterial.new()
		mat.shader = _phoenix_aura_shader
		vfx.material = mat


func _resolve_ground_vfx_layer() -> Node:
	var scene := get_tree().current_scene
	if scene:
		var layer := scene.get_node_or_null("GroundVFX")
		if layer != null:
			return layer
	var ancestor: Node = get_parent()
	while ancestor != null:
		var layer := ancestor.get_node_or_null("GroundVFX")
		if layer != null:
			return layer
		ancestor = ancestor.get_parent()
	return null


func _update_wing_wind(delta: float) -> void:
	if is_dead or is_training_unit or card_data == null:
		return
	var is_phoenix := (card_data.suit == CardData.Suit.HEART)
	var is_wyvern := (card_data.suit == CardData.Suit.SPADE)
	if not is_phoenix and not is_wyvern:
		return

	var is_dashing := (_action_anim == "dash") or (_dash_tween != null and _dash_tween.is_valid())
	var is_flying_move := (velocity.length() > 5.0) or is_dashing
	if is_wyvern and not is_flying_move:
		# Reset so the next takeoff wingbeat puffs immediately.
		_wing_wind_timer = 0.0
		return

	_wing_wind_timer -= delta
	if _wing_wind_timer <= 0.0:
		_wing_wind_timer = 0.26 if is_flying_move else 0.42
		_spawn_wing_wind_gust(is_wyvern)


func _get_wing_wind_frames() -> SpriteFrames:
	if _wing_wind_frames != null:
		return _wing_wind_frames
	var sf := SpriteFrames.new()
	sf.add_animation("gust")
	sf.set_animation_speed("gust", 18.0)
	sf.set_animation_loop("gust", false)
	var w := 56
	var h := 28
	var cx := 28.0
	var cy := 14.0
	# 3 staggered isometric wind arcs (front-right, front-left, back-top)
	var arc_spans := [
		[0.25, 1.35],
		[1.95, 3.05],
		[3.90, 5.45],
	]
	for f in range(8):
		var t := float(f) / 7.0
		var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		var rx := lerpf(9.0, 24.0, t)
		var ry := rx * 0.5
		var alpha := (1.0 - t * 0.85) * 0.85
		var rim_col := Color(0.16, 0.20, 0.28, alpha * 0.55)
		var main_col := Color(1.0, 1.0, 1.0, alpha)
		var soft_col := Color(0.92, 0.96, 1.0, alpha * 0.65)
		# Pass 1: subtle 1px shadow rim below the wind arcs for crispness over pale stone
		for span in arc_spans:
			var a0: float = float(span[0]) + t * 0.18
			var a1: float = float(span[1]) + t * 0.18
			var steps := 24
			for s in range(steps + 1):
				var frac := float(s) / float(steps)
				var ang := lerpf(a0, a1, frac)
				var px := int(round(cx + cos(ang) * rx))
				var py := int(round(cy + sin(ang) * ry)) + 1
				if px >= 0 and px < w and py >= 0 and py < h:
					img.set_pixel(px, py, rim_col)
		# Pass 2: bright outer wind streaks + trailing secondary inner streaks
		for idx in range(arc_spans.size()):
			var span: Array = arc_spans[idx]
			var a0: float = float(span[0]) + t * 0.18
			var a1: float = float(span[1]) + t * 0.18
			var steps := 28
			for s in range(steps + 1):
				var frac := float(s) / float(steps)
				var ang := lerpf(a0, a1, frac)
				var px := int(round(cx + cos(ang) * rx))
				var py := int(round(cy + sin(ang) * ry))
				if px >= 0 and px < w and py >= 0 and py < h:
					# Taper ends of each wind arc for sharp brushstroke tips
					var is_tip := (s <= 2 or s >= steps - 2)
					img.set_pixel(px, py, soft_col if is_tip else main_col)
				if f >= 1 and rx > 12.0 and s >= 4 and s <= steps - 4:
					var irx := rx - 4.0
					var iry := irx * 0.5
					var ipx := int(round(cx + cos(ang + 0.12) * irx))
					var ipy := int(round(cy + sin(ang + 0.12) * iry))
					if ipx >= 0 and ipx < w and ipy >= 0 and ipy < h:
						img.set_pixel(ipx, ipy, soft_col)
		var tex := ImageTexture.create_from_image(img)
		sf.add_frame("gust", tex)
	_wing_wind_frames = sf
	return _wing_wind_frames


func _spawn_wing_wind_gust(is_wyvern: bool) -> void:
	var target_layer: Node = _resolve_ground_vfx_layer()
	if target_layer == null:
		target_layer = get_parent()
	if target_layer == null:
		return

	var gust := AnimatedSprite2D.new()
	gust.set_meta("wing_wind_gust", true)
	gust.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gust.sprite_frames = _get_wing_wind_frames()
	var gust_scale := clampf(scale.x / ARENA_ACTOR_SCALE, 0.85, 1.35)
	gust.scale = Vector2.ONE * gust_scale
	gust.flip_h = randf() < 0.5
	gust.modulate = Color(0.86, 0.92, 1.0, 0.82) if is_wyvern else Color(1.0, 0.96, 0.82, 0.82)
	if target_layer == get_parent():
		gust.z_index = -5
	gust.global_position = global_position + Vector2(randf_range(-1.5, 1.5), 3.0 + randf_range(-0.8, 0.8))
	target_layer.add_child(gust)
	gust.play("gust")
	gust.animation_finished.connect(func():
		if is_instance_valid(gust):
			gust.queue_free()
	)


func _spawn_sheet_vfx(sheet: Texture2D, world_pos: Vector2, hframes: int, vframes: int, frame_count: int, fps: float, vfx_offset: Vector2, vfx_scale: Vector2, on_ground: bool, tint: Color) -> AnimatedSprite2D:
	if sheet == null:
		return null
	var target_layer: Node = _resolve_ground_vfx_layer() if on_ground else null
	if target_layer == null:
		target_layer = get_parent()
	if target_layer == null:
		return null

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
	return vfx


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


func _find_priority_enemy() -> Node2D:
	var nearest := _find_nearest_enemy()
	if card_data == null or card_data.suit != CardData.Suit.SPADE:
		return nearest
	var best: Node2D = nearest
	var best_score := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var d := global_position.distance_to(enemy.global_position)
		if d > attack_range + 45.0:
			continue
		var e_hp := float(enemy.get("hp")) if enemy.get("hp") != null else 50.0
		var finish_bonus := 30.0 if e_hp <= attack_damage * 1.6 else 0.0
		var score := d - finish_bonus
		if score < best_score:
			best_score = score
			best = enemy
	return best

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
