class_name FloatingText
extends Label

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")

static var _dmg_numbers_enabled: bool = true
static var _cfg_checked_msec: int = -5000
static var _active_count: int = 0
const MAX_ACTIVE_LABELS: int = 24

static func spawn(parent: Node, world_pos: Vector2, text_value: String, color: Color = Color.WHITE, is_skill: bool = false) -> void:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var board := parent.get_tree().get_first_node_in_group("board_manager")
	if board and board.get("training_mode") == true:
		return
	var now_ms := Time.get_ticks_msec()
	if now_ms - _cfg_checked_msec >= 1500:
		_cfg_checked_msec = now_ms
		var cfg := ConfigFile.new()
		if cfg.load("user://game_settings.cfg") == OK:
			_dmg_numbers_enabled = bool(cfg.get_value("gameplay", "damage_numbers", true))
	if not _dmg_numbers_enabled:
		return
	if _active_count >= MAX_ACTIVE_LABELS and not is_skill:
		return
	
	var lbl := FloatingText.new()
	_active_count += 1
	lbl.tree_exited.connect(func(): _active_count = maxi(0, _active_count - 1))
	lbl.text = text_value
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 50
	lbl.modulate = color
	lbl.scale = Vector2(1.15, 1.15) if is_skill else Vector2(0.85, 0.85)
	
	# Crisp dark outline so numbers pop against the arena floor
	var gc := parent.get_tree().root.get_node_or_null("GameConfig")
	var is_mob := gc != null and bool(gc.call("is_mobile_layout"))
	lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	lbl.add_theme_constant_override("outline_size", 4 if is_mob else 3)
	lbl.add_theme_font_size_override("font_size", (15 if is_skill else 13) if is_mob else (12 if is_skill else 11))
	
	var jitter_x := randf_range(-8.0, 8.0)
	parent.add_child(lbl)
	lbl.reset_size()
	lbl.global_position = world_pos + Vector2(jitter_x - maxf(lbl.size.x, 24.0) * 0.5, -36.0 if is_skill else -28.0)
	
	var rise_dist := -28.0 if is_skill else -22.0
	var duration := 0.85 if is_skill else 0.52
	var tween := lbl.create_tween().set_parallel(true)
	tween.tween_property(lbl, "global_position:y", lbl.global_position.y + rise_dist, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, duration * 0.55).set_delay(duration * 0.45)
	tween.chain().tween_callback(lbl.queue_free)
