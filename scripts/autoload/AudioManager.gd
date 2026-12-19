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
	"shop_bell": preload("res://assets/audio/sfx/shop.mp3"),
	"wave_clear": preload("res://assets/audio/sfx/wave_clear.wav"),
	"game_over": preload("res://assets/audio/sfx/game_over.wav"),
}

# Background music: calm song during Prep, battle song during a wave.
const MUSIC_TRACKS := {
	"prep": preload("res://assets/audio/Background_song/song1.mp3"),
	"battle": preload("res://assets/audio/Background_song/battle_song1.mp3"),
}
const MUSIC_LEVEL_DB := {"prep": -6.0, "battle": -4.0}
const MUSIC_TRIM_DB := -4.0
const SILENT_DB := -60.0

const SETTINGS_PATH := "user://audio_settings.cfg"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"
const CARD_VARIANTS := ["card_flip_1", "card_flip_2"]

signal settings_changed

var master_volume: float = 1.0
var music_volume: float = 0.7
var sfx_volume: float = 1.0
var master_muted: bool = false
var music_muted: bool = false
var sfx_muted: bool = false

var _players: Array[AudioStreamPlayer] = []
var _next_idx := 0
var _music_players := {}
var _music_tweens := {}
var _music_mode := ""

func _ready() -> void:
	_ensure_buses()
	for i in range(12):
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_players.append(p)
	for key in MUSIC_TRACKS.keys():
		var mp := AudioStreamPlayer.new()
		mp.bus = BUS_MUSIC
		var track: AudioStream = MUSIC_TRACKS[key]
		if track is AudioStreamMP3 or track is AudioStreamOggVorbis or track is AudioStreamWAV:
			track = track.duplicate()
			track.set("loop", true)
		mp.stream = track
		mp.volume_db = SILENT_DB
		add_child(mp)
		_music_players[key] = mp
	load_settings()
	_apply_volumes(false)

func _ensure_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_SFX]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, str(bus_name))
			AudioServer.set_bus_send(idx, &"Master")

func play(sfx_name: String, pitch_jitter: float = 0.08, volume_db: float = -4.0) -> void:
	if sfx_muted:
		return
	var resolved_name := sfx_name
	if sfx_name == "card_flip":
		resolved_name = CARD_VARIANTS.pick_random()

	if not SFX.has(resolved_name):
		return

	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = SFX[resolved_name]
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.volume_db = volume_db
	p.play()

# ---------- Background music ----------

func set_music_mode(mode: String) -> void:
	if mode != "" and not _music_players.has(mode):
		mode = ""
	if mode == _music_mode:
		# Resume the current track if it stopped for any reason.
		if mode != "":
			var cur: AudioStreamPlayer = _music_players[mode]
			if not cur.playing:
				cur.volume_db = SILENT_DB
				cur.play()
				_fade_music(mode, float(MUSIC_LEVEL_DB.get(mode, -6.0)), 1.2, false)
		return
	_music_mode = mode
	for key in _music_players.keys():
		if key == mode:
			var p: AudioStreamPlayer = _music_players[key]
			if not p.playing:
				p.volume_db = SILENT_DB
				p.play()
			_fade_music(key, float(MUSIC_LEVEL_DB.get(key, -6.0)), 1.2, false)
		else:
			_fade_music(key, SILENT_DB, 0.9, true)

func stop_music() -> void:
	set_music_mode("")

func _fade_music(key: String, target_db: float, dur: float, stop_after: bool) -> void:
	var p: AudioStreamPlayer = _music_players.get(key)
	if p == null:
		return
	var old: Tween = _music_tweens.get(key)
	if old != null and old.is_valid():
		old.kill()
	var tw := create_tween()
	tw.tween_property(p, "volume_db", target_db, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if stop_after:
		tw.tween_callback(p.stop)
	_music_tweens[key] = tw

# ---------- Audio settings ----------

func get_channel(channel: String) -> float:
	match channel:
		"master": return master_volume
		"music": return music_volume
		"sfx": return sfx_volume
	return 1.0

func is_channel_muted(channel: String) -> bool:
	match channel:
		"master": return master_muted
		"music": return music_muted
		"sfx": return sfx_muted
	return false

func is_all_muted() -> bool:
	return master_muted and music_muted and sfx_muted

func set_channel(channel: String, volume: float) -> void:
	var v := clampf(volume, 0.0, 1.0)
	match channel:
		"master": master_volume = v
		"music": music_volume = v
		"sfx": sfx_volume = v
		_: return
	_apply_volumes()
	save_settings()

func set_channel_muted(channel: String, muted: bool) -> void:
	match channel:
		"master": master_muted = muted
		"music": music_muted = muted
		"sfx": sfx_muted = muted
		_: return
	_apply_volumes()
	save_settings()

func set_mute_all(muted: bool) -> void:
	master_muted = muted
	music_muted = muted
	sfx_muted = muted
	_apply_volumes()
	save_settings()

func _apply_volumes(emit: bool = true) -> void:
	_apply_bus(&"Master", master_volume, master_muted, 0.0)
	_apply_bus(BUS_MUSIC, music_volume, music_muted, MUSIC_TRIM_DB)
	_apply_bus(BUS_SFX, sfx_volume, sfx_muted, 0.0)
	if emit:
		settings_changed.emit()

func _apply_bus(bus_name: StringName, volume: float, muted: bool, trim_db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var v := clampf(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.0001)) + trim_db)
	AudioServer.set_bus_mute(idx, muted or v <= 0.001)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", master_volume)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)
	master_muted = bool(cfg.get_value("audio", "master_muted", master_muted))
	music_muted = bool(cfg.get_value("audio", "music_muted", music_muted))
	sfx_muted = bool(cfg.get_value("audio", "sfx_muted", sfx_muted))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "master_muted", master_muted)
	cfg.set_value("audio", "music_muted", music_muted)
	cfg.set_value("audio", "sfx_muted", sfx_muted)
	cfg.save(SETTINGS_PATH)
