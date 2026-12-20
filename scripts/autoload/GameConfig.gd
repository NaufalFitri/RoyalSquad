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
