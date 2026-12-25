# res://scripts/autoload/GameConfig.gd
extends Node

# Stores the mode and difficulty chosen on the main menu.
const MODE_NORMAL := "normal"
const MODE_INFINITY := "infinity"
const MODE_TOWER := "tower"
const DIFF_EASY := "easy"
const DIFF_NORMAL := "normal"
const DIFF_HARD := "hard"

var mode: String = MODE_NORMAL
var difficulty: String = DIFF_NORMAL

const TOOLTIP_FONT := preload("res://assets/fonts/LinLibertine_RB_G.ttf")

var _tooltip_theme: Theme = null

func _ready() -> void:
	ensure_tooltip_theme()


func get_tooltip_theme() -> Theme:
	if _tooltip_theme != null:
		return _tooltip_theme
	var tt := Theme.new()
	tt.set_font("font", "TooltipLabel", TOOLTIP_FONT)
	tt.set_font_size("font_size", "TooltipLabel", 11)
	tt.set_color("font_color", "TooltipLabel", Color(0.97, 0.91, 0.75))
	tt.set_color("font_shadow_color", "TooltipLabel", Color(0.04, 0.02, 0.02, 0.9))
	tt.set_constant("shadow_offset_x", "TooltipLabel", 1)
	tt.set_constant("shadow_offset_y", "TooltipLabel", 1)
	var tt_sb := StyleBoxFlat.new()
	tt_sb.bg_color = Color(0.09, 0.06, 0.05, 0.96)
	tt_sb.border_color = Color(0.76, 0.58, 0.24, 0.96)
	tt_sb.set_border_width_all(1)
	tt_sb.set_corner_radius_all(4)
	tt_sb.set_content_margin_all(5)
	tt.set_stylebox("panel", "TooltipPanel", tt_sb)
	_tooltip_theme = tt
	return _tooltip_theme


func ensure_tooltip_theme() -> void:
	if get_tree() == null or get_tree().root == null:
		return
	get_tree().root.theme = get_tooltip_theme()

func enemy_scale() -> float:
	match difficulty:
		DIFF_EASY:
			return 0.8
		DIFF_HARD:
			return 1.35
	return 1.0

func difficulty_label() -> String:
	match difficulty:
		DIFF_EASY:
			return "EASY"
		DIFF_HARD:
			return "HARD"
	return "NORMAL"

func mode_label() -> String:
	match mode:
		MODE_INFINITY:
			return "INFINITY"
		MODE_TOWER:
			return "PROTECT THE TOWER"
	return "NORMAL"
