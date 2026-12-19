class_name BaseUnit
extends CharacterBody2D

signal unit_died

var anim_sprite: AnimatedSprite2D
const PHOENIX_IDLE_SHEET := preload("res://assets/sprites/units/phoenix_idle_sheet.png")
const WYVERN_IDLE_SHEET := preload("res://assets/sprites/units/wyvern_idle_sheet.png")

@export var tex_spade: Texture2D = preload("res://assets/sprites/units/Wyvern.png")
@export var tex_heart: Texture2D = preload("res://assets/sprites/units/Phoenix.png")
@export var tex_club: Texture2D = preload("res://assets/sprites/units/BaseGolem.png")
@export var tex_diamond: Texture2D = preload("res://assets/sprites/units/BaseElf.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var ai_controller: Node = $AIController2D

@export var arena_min: Vector2 = Vector2(-87.5, 18.75)
@export var arena_max: Vector2 = Vector2(887.5, 468.75)

const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
var _level_label: Label
var _hp_bar: PixelHealthBar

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

func _clamp_to_arena(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, arena_min.x, arena_max.x),
		clampf(pos.y, arena_min.y, arena_max.y)
	)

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
	_setup_health_bar()
	
func _build_sheet_frames(sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float = 12.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_speed("idle", fps)
	sf.set_animation_loop("idle", true)

	var frame_w := int(sheet.get_width() / hframes)
	var frame_h := int(sheet.get_height() / vframes)

	for i in range(frame_count):
		var col := i % hframes
		var row := int(i / hframes)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
		sf.add_frame("idle", atlas)
	return sf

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
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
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

func _update_fusion_visuals() -> void:
	if card_data == null:
		return
	
	# 2. Apply colored pixel outline shader when evolution_tier >= 2 (or Hive-Link active)
	if sprite:
		var tier := card_data.evolution_tier
		var show_outline := is_hovered or (tier > 1 or hive_link_active)
		var outline_col := Color.WHITE # Hover outline overrides to crisp white
		if not is_hovered:
			outline_col = Color(0.25, 0.85, 1.0, 1.0) # Tier 2: Cyan
			if tier == 3:
				outline_col = Color(1.0, 0.82, 0.2, 1.0) # Tier 3: Radiant Gold
			elif tier >= 4 or hive_link_active:
				outline_col = Color(0.9, 0.35, 1.0, 1.0) # Tier 4 / Squad Awakening: Arcane Magenta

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
	
	# --- 2. ANIMATED BASE PHOENIX (skip for Jokers & Ascended forms!) ---
	var idle_frames: SpriteFrames = null
	if not data.is_joker and data.ascended_form == CardData.AscendedForm.NONE:
		match data.suit:
			CardData.Suit.HEART:
				idle_frames = _build_sheet_frames(PHOENIX_IDLE_SHEET, 5, 4, 17, 12.0)
			CardData.Suit.SPADE:
				# Update (cols, rows, total_frames, fps) to match your wyvern sheet!
				idle_frames = _build_sheet_frames(WYVERN_IDLE_SHEET, 5, 4, 17, 12.0)

	if idle_frames != null:
		if anim_sprite == null:
			anim_sprite = AnimatedSprite2D.new()
			anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim_sprite.position = sprite.position
			anim_sprite.scale = sprite.scale
			add_child(anim_sprite)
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
	
	scale = Vector2.ONE * (1.0 + (data.evolution_tier - 1) * 0.15)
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
	sprite.modulate = Color(1.3, 1.2, 0.7)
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
		sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 10.0)
		return
	
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	
	if ai_controller == null or ai_controller.heuristic == "human":
		_apply_fallback_tactics()
	
	var ally_sep := _get_separation_force("player_units", 28.0) * 0.95
	var enemy_sep := _get_separation_force("enemies", 26.0) * 1.15
	var final_dir := (desired_move_dir + ally_sep + enemy_sep).limit_length(1.0)
	var iso_velocity := Vector2(final_dir.x, final_dir.y * 0.5) * move_speed
	velocity = iso_velocity
	
	velocity = iso_velocity
	move_and_slide()
	global_position = _clamp_to_arena(global_position)
	
	if absf(desired_move_dir.x) > 0.1:
		sprite.flip_h = desired_move_dir.x < 0.0
	
	if velocity.length() > 5.0:
		sprite.rotation = sin(Time.get_ticks_msec() * 0.015) * 0.07
	else:
		sprite.rotation = lerpf(sprite.rotation, 0.0, delta * 10.0)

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
			injured.heal(attack_damage * 1.2)
			var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if board:
				board.add_squad_stamina(5.0)
			if not is_training_unit:
				AudioManager.play("hand_synergy", 0.12, -8.0)
			_flash_attack_lunge(injured.global_position, Color(0.4, 1.0, 0.6))
			if ai_controller and ai_controller.has_method("reward_heal"):
				ai_controller.reward_heal()
			return

	var target := _find_nearest_enemy()
	if target and global_position.distance_to(target.global_position) <= attack_range:
		if not is_training_unit and card_data:
			match card_data.suit:
				CardData.Suit.DIAMOND:
					AudioManager.play("shoot_arrow", 0.12, -5.0)
				CardData.Suit.SPADE, CardData.Suit.CLUB:
					AudioManager.play("hit_normal", 0.15, -6.0)
		_flash_attack_lunge(target.global_position, Color.WHITE)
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
	
	var base_color := Color(1.3, 1.2, 0.7) if hive_link_active else Color.WHITE
	sprite.modulate = Color(1.8, 0.4, 0.4)
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.35, 0.35))
	queue_redraw()
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", base_color, 0.08)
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
	var spawn_pos := _clamp_to_arena(Vector2(400.0, 237.5))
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
	if is_dead or not _is_combat_active() or dash_cooldown > 0.0 or desired_move_dir == Vector2.ZERO:
		return
	dash_cooldown = 2.2
	
	var dash_dir := Vector2(desired_move_dir.x, desired_move_dir.y * 0.5).normalized()
	var target_pos := _clamp_to_arena(global_position + dash_dir * 38.0)
	var actual_dist := global_position.distance_to(target_pos)
	
	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	_dash_tween = create_tween()
	_dash_tween.tween_property(self, "global_position", target_pos, 0.12)
	
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		var nearest_enemy_dist := _get_nearest_enemy_distance()
		if not board.spend_stamina(DASH_STAMINA_COST):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("dash", false)
			return
		if ai_controller and is_training_unit:
			ai_controller.notify_stamina_attempt("dash", true, nearest_enemy_dist)
	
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
	
	var tween := create_tween()
	tween.tween_property(self, "global_position", target_pos, 0.12)
	if not is_training_unit:
		AudioManager.play("dash", 0.10, -3.0)

func snap_to_pedestal(pos: Vector2) -> void:
	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	desired_move_dir = Vector2.ZERO
	velocity = Vector2.ZERO
	global_position = pos
	if sprite:
		sprite.flip_h = false
		sprite.rotation = 0.0
		sprite.position = Vector2.ZERO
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
	
	var targets_affected: int = 0
	match card_data.suit:
		CardData.Suit.SPADE:
			if not is_training_unit:
				AudioManager.play("hit_crit", 0.08, -2.0)
			FloatingText.spawn(get_parent(), global_position, "SHADOW BLINK!", Color(0.8, 0.45, 1.0), true)
			targets_affected = _skill_shadow_blink()
		CardData.Suit.HEART:
			if not is_training_unit:
				AudioManager.play("hand_synergy", 0.0, -3.0)
			FloatingText.spawn(get_parent(), global_position, "SOLAR PULSE!", Color(1.0, 0.88, 0.35), true)
			targets_affected = _skill_solar_pulse()
		CardData.Suit.CLUB:
			if not is_training_unit:
				AudioManager.play("hit_crit", 0.10, -1.0)
			FloatingText.spawn(get_parent(), global_position, "SEISMIC SLAM!", Color(1.0, 0.65, 0.25), true)
			targets_affected = _skill_seismic_slam()
		CardData.Suit.DIAMOND:
			if not is_training_unit:
				AudioManager.play("shoot_magic", 0.06, -2.0)
			FloatingText.spawn(get_parent(), global_position, "PIERCING VOLLEY!", Color(0.4, 0.95, 1.0), true)
			targets_affected = _skill_piercing_volley()

	if ai_controller and is_training_unit:
		ai_controller.notify_stamina_attempt("skill", true, float(targets_affected))

# --- 4 SUIT SIGNATURE SKILLS ---

# 1. SPADE: Shadow Blink (Teleport behind nearest enemy within 150px & deal 2.2x backstab)
func _skill_shadow_blink() -> int:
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
	_spawn_vfx_ring(global_position, 22.0, Color(0.65, 0.25, 0.95, 0.8))
	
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
	_spawn_vfx_ring(global_position, 90.0, Color(1.0, 0.85, 0.25, 0.7))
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
	_spawn_vfx_ring(global_position, 50.0, Color(0.85, 0.55, 0.2, 0.85))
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
