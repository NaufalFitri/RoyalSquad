extends Node

# res://scripts/autoload/AudioManager.gd

const SFX := {
	"shoot_arrow": preload("res://assets/audio/sfx/shoot_arrow.wav"),
	"shoot_magic": preload("res://assets/audio/sfx/shoot_magic.wav"),
	"hit_normal": preload("res://assets/audio/sfx/hit_normal.wav"),
	"hit_crit": preload("res://assets/audio/sfx/hit_crit.wav"),
	"enemy_die": preload("res://assets/audio/sfx/enemy_die.wav"),
	"card_flip_1": preload("res://assets/audio/sfx/takeCard.mp3"),
	"card_flip_2": preload("res://assets/audio/sfx/takeCard2.mp3"),
	"dash": preload("res://assets/audio/sfx/Dash.mp3"),
	"ui_click": preload("res://assets/audio/sfx/ui_click.wav"),
	"hand_synergy": preload("res://assets/audio/sfx/hand_synergy.wav"),
	"coin_pickup": preload("res://assets/audio/sfx/coin_pickup.wav"),
	"shop_reroll": preload("res://assets/audio/sfx/shop_reroll.wav"),
	"wave_clear": preload("res://assets/audio/sfx/wave_clear.wav"),
	"game_over": preload("res://assets/audio/sfx/game_over.wav"),
	# Merchant voice blips: "Dialog vocal samples" by MirceaKitsune (OpenGameArt), CC0.
	"merchant_voice_1": preload("res://assets/audio/sfx/merchant_voice_1.ogg"),
	"merchant_voice_2": preload("res://assets/audio/sfx/merchant_voice_2.ogg"),
	"merchant_voice_3": preload("res://assets/audio/sfx/merchant_voice_3.ogg"),
	"merchant_voice_4": preload("res://assets/audio/sfx/merchant_voice_4.ogg"),
}

const CARD_VARIANTS := ["card_flip_1", "card_flip_2"]
const MERCHANT_VOICES := ["merchant_voice_1", "merchant_voice_2", "merchant_voice_3", "merchant_voice_4"]

var _players: Array[AudioStreamPlayer] = []
var _next_idx := 0

func _ready() -> void:
	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.bus = &"Master"
		add_child(p)
		_players.append(p)

func play(sfx_name: String, pitch_jitter: float = 0.08, volume_db: float = -4.0) -> void:
	var resolved_name := sfx_name
	if sfx_name == "card_flip":
		resolved_name = CARD_VARIANTS.pick_random()
	elif sfx_name == "merchant_voice":
		resolved_name = MERCHANT_VOICES.pick_random()

	if not SFX.has(resolved_name):
		return

	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = SFX[resolved_name]
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.volume_db = volume_db
	p.play()
