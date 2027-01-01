extends Node

# res://scripts/autoload/AudioManager.gd

const SFX := {
	# Original core SFX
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
	# Free Sounds Pack — UI, Book, Shop & Economy
	"bag_handle": preload("res://assets/audio/Free Sounds Pack/Bag Handle 1-5.wav"),
	"book_handle": preload("res://assets/audio/Free Sounds Pack/Book Handle 1-5.wav"),
	"book_page": preload("res://assets/audio/Free Sounds Pack/Book Page 1-2.wav"),
	"shop_purchase": preload("res://assets/audio/Free Sounds Pack/Cash Register 1-2.wav"),
	"coin_bag": preload("res://assets/audio/Free Sounds Pack/Coin Bag 3-1.wav"),
	"coins_clink": preload("res://assets/audio/Free Sounds Pack/Coins 2-1.wav"),
	"door_close": preload("res://assets/audio/Free Sounds Pack/Door Close 4-1.wav"),
	"door_open": preload("res://assets/audio/Free Sounds Pack/Door Open 4-1.wav"),
	"door_creak": preload("res://assets/audio/Free Sounds Pack/Wood and Door Creak 01.wav"),
	"ui_interface_1": preload("res://assets/audio/Free Sounds Pack/Interface 1-1.wav"),
	"ui_interface_2": preload("res://assets/audio/Free Sounds Pack/Interface 3-3.wav"),
	"magic_ui_1": preload("res://assets/audio/Free Sounds Pack/Magical Interface 5-1.wav"),
	"magic_ui_2": preload("res://assets/audio/Free Sounds Pack/Magical Interface 8-1.wav"),
	"scroll_ping": preload("res://assets/audio/Free Sounds Pack/Sci-Fi Interface 8-1.wav"),
	# Free Sounds Pack — Combat, Skills, Magic & Enemies
	"draw_weapon": preload("res://assets/audio/Free Sounds Pack/Draw Weapon Metal 1-1.wav"),
	"explosion_large": preload("res://assets/audio/Free Sounds Pack/Explosion Large 1-1.wav"),
	"explosion_med": preload("res://assets/audio/Free Sounds Pack/Explosion Medium 2-1.wav"),
	"fire_whoosh": preload("res://assets/audio/Free Sounds Pack/Fire Whoosh 2-15.wav"),
	"bow_snap_1": preload("res://assets/audio/Free Sounds Pack/Gunshot 1-1.wav"),
	"bow_snap_2": preload("res://assets/audio/Free Sounds Pack/Gunshot 7-1.wav"),
	"hit_generic_1": preload("res://assets/audio/Free Sounds Pack/Hit Generic 2-1.wav"),
	"hit_generic_2": preload("res://assets/audio/Free Sounds Pack/Hit Generic 5-1.wav"),
	"hit_punch": preload("res://assets/audio/Free Sounds Pack/Punch 2-1.wav"),
	"rock_impact_1": preload("res://assets/audio/Free Sounds Pack/Rock Impact 11.wav"),
	"rock_impact_2": preload("res://assets/audio/Free Sounds Pack/Rock Impact 37.wav"),
	"rock_debris": preload("res://assets/audio/Free Sounds Pack/Rock Large Debris 1-3.wav"),
	"arcane_charge": preload("res://assets/audio/Free Sounds Pack/Sci-Fi Gun 1 Reload.wav"),
	"arcane_shot": preload("res://assets/audio/Free Sounds Pack/Sci-Fi Gun 1-1.wav"),
	"shield_metal": preload("res://assets/audio/Free Sounds Pack/Shield Metal Impact 1-3.wav"),
	"stab": preload("res://assets/audio/Free Sounds Pack/Stab 4-1.wav"),
	"mystic_submerge": preload("res://assets/audio/Free Sounds Pack/Underwater 01.wav"),
	"water_splash": preload("res://assets/audio/Free Sounds Pack/Water Splash 5-2.wav"),
	"whoosh_1": preload("res://assets/audio/Free Sounds Pack/Whoosh 1-1.wav"),
	"whoosh_2": preload("res://assets/audio/Free Sounds Pack/Whoosh 4-1.wav"),
	"creature_cry": preload("res://assets/audio/Free Sounds Pack/Creature 1-21.wav"),
	"zombie_groan": preload("res://assets/audio/Free Sounds Pack/Zombie 1 - Short 1-01.wav"),
	# Combination chants (v1 only)
	"chant_pair": preload("res://assets/audio/Combination_chant/PAIR.mp3"),
	"chant_two_pair": preload("res://assets/audio/Combination_chant/TWO_PAIR.mp3"),
	"chant_three_kind": preload("res://assets/audio/Combination_chant/3_OF_A_KIND.mp3"),
	"chant_straight": preload("res://assets/audio/Combination_chant/STRAIGHT.mp3"),
	"chant_flush": preload("res://assets/audio/Combination_chant/FLUSH.mp3"),
	"chant_full_house": preload("res://assets/audio/Combination_chant/FULL_HOUSE.mp3"),
	"chant_four_kind": preload("res://assets/audio/Combination_chant/4_OF_A_KIND.mp3"),
	"chant_straight_flush": preload("res://assets/audio/Combination_chant/STRAIGHT_FLUSH.mp3"),
	"chant_royal_fusion": preload("res://assets/audio/Combination_chant/ROYAL_FUSION.mp3"),
	"chant_impossible": preload("res://assets/audio/Combination_chant/IMPOSSIBLE.mp3"),
}
const COMBINATION_CHANT_BY_HAND := {
	PokerEvaluator.HandType.PAIR: "chant_pair",
	PokerEvaluator.HandType.TWO_PAIR: "chant_two_pair",
	PokerEvaluator.HandType.THREE_OF_A_KIND: "chant_three_kind",
	PokerEvaluator.HandType.STRAIGHT: "chant_straight",
	PokerEvaluator.HandType.FLUSH: "chant_flush",
	PokerEvaluator.HandType.FULL_HOUSE: "chant_full_house",
	PokerEvaluator.HandType.FOUR_OF_A_KIND: "chant_four_kind",
	PokerEvaluator.HandType.STRAIGHT_FLUSH: "chant_straight_flush",
	PokerEvaluator.HandType.ROYAL_FLUSH: "chant_royal_fusion",
	PokerEvaluator.HandType.FIVE_OF_A_KIND: "chant_royal_fusion",
	PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH: "chant_royal_fusion",
	PokerEvaluator.HandType.FLUSH_HOUSE: "chant_royal_fusion",
	PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH: "chant_royal_fusion",
	PokerEvaluator.HandType.DOUBLE_TRIPS: "chant_impossible",
	PokerEvaluator.HandType.SIX_OF_A_KIND: "chant_impossible",
	PokerEvaluator.HandType.FULL_MANSION: "chant_impossible",
	PokerEvaluator.HandType.SEVEN_OF_A_KIND: "chant_impossible",
	PokerEvaluator.HandType.OCTET_FLUSH: "chant_impossible",
}

# Ambient atmosphere loops from Free Sounds Pack.
const AMBIENT_TRACKS := {
	"amb_wind": preload("res://assets/audio/Free Sounds Pack/Ambient Wind Loop 1.wav"),
	"amb_birds": preload("res://assets/audio/Free Sounds Pack/Ambient Birds Loop 04.wav"),
	"amb_stream": preload("res://assets/audio/Free Sounds Pack/Ambient Water Stream Calm 3.wav"),
	"amb_rain": preload("res://assets/audio/Free Sounds Pack/Ambient Rain Moderate Loop 1.wav"),
	"amb_fire": preload("res://assets/audio/Free Sounds Pack/Fire Burning Loop 2.wav"),
}
const AMBIENT_LEVEL_DB := {
	"amb_wind": -20.0,
	"amb_birds": -22.0,
	"amb_stream": -24.0,
	"amb_rain": -21.0,
	"amb_fire": -19.0,
}
const AMBIENT_MODES := {
	"menu": ["amb_wind"],
	"prep": ["amb_birds", "amb_stream"],
	"battle": ["amb_fire"],
	"storm": ["amb_fire", "amb_rain", "amb_wind"],
}

# Background music: calm song during Prep, battle song during a wave.
# Three new prep tracks rotate each time the game is opened (normal mode only).
const PREP_TRACKS_NORMAL := [
	preload("res://assets/audio/Background_song/blendertimer-medieval-kingdoms-598387.mp3"),
	preload("res://assets/audio/Background_song/kiravale-medieval-music-593694.mp3"),
	preload("res://assets/audio/Background_song/tunetank-medieval-waltz-music-412748.mp3"),
]
const PREP_TRACK_DEFAULT := preload("res://assets/audio/Background_song/song1.mp3")
const BATTLE_TRACK := preload("res://assets/audio/Background_song/battle_song1.mp3")
const MUSIC_PLAYLIST := [
	{"name": "Medieval Kingdoms", "stream": preload("res://assets/audio/Background_song/blendertimer-medieval-kingdoms-598387.mp3")},
	{"name": "Kiravale", "stream": preload("res://assets/audio/Background_song/kiravale-medieval-music-593694.mp3")},
	{"name": "Medieval Waltz", "stream": preload("res://assets/audio/Background_song/tunetank-medieval-waltz-music-412748.mp3")},
	{"name": "Royal Tavern", "stream": preload("res://assets/audio/Background_song/song1.mp3")},
	{"name": "Battle March", "stream": preload("res://assets/audio/Background_song/battle_song1.mp3")},
]
var MUSIC_TRACKS := {}
const MUSIC_LEVEL_DB := {"prep": -6.0, "battle": -4.0}
const MUSIC_TRIM_DB := -4.0
const SILENT_DB := -60.0
const CHANT_START_OFFSET_SEC := 0.38

const SETTINGS_PATH := "user://audio_settings.cfg"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"
const SFX_POOL_SIZE := 20
const SFX_VARIANTS := {
	"card_flip": ["card_flip_1", "card_flip_2"],
	"hit_melee": ["hit_normal", "hit_generic_1", "hit_generic_2", "hit_punch"],
	"rock_impact": ["rock_impact_1", "rock_impact_2"],
	"whoosh": ["whoosh_1", "whoosh_2"],
	"bow_snap": ["bow_snap_1", "bow_snap_2", "shoot_arrow"],
	"ui_hover": ["ui_interface_1"],
	"ui_toggle": ["ui_interface_2"],
}
const SFX_BASE_PITCH := {
	"bow_snap_1": 1.45,
	"bow_snap_2": 1.35,
	"arcane_shot": 0.78,
	"arcane_charge": 0.85,
	"scroll_ping": 0.72,
}
const SFX_THROTTLE_MS := {
	"hit_normal": 60,
	"hit_generic_1": 60,
	"hit_generic_2": 60,
	"hit_punch": 60,
	"shield_metal": 70,
	"rock_impact_1": 75,
	"rock_impact_2": 75,
	"bow_snap_1": 55,
	"bow_snap_2": 55,
	"shoot_arrow": 55,
	"shoot_magic": 65,
	"stab": 60,
	"fire_whoosh": 70,
	"arcane_shot": 70,
	"creature_cry": 180,
	"zombie_groan": 180,
	"enemy_die": 60,
	"coin_pickup": 50,
	"ui_interface_1": 45,
}

signal settings_changed

var master_volume: float = 1.0
var music_volume: float = 0.7
var sfx_volume: float = 1.0
var master_muted: bool = false
var music_muted: bool = false
var sfx_muted: bool = false

var _players: Array[AudioStreamPlayer] = []
var _chant_player: AudioStreamPlayer = null
var _next_idx := 0
var _last_play_ms := {}
var _music_players := {}
var _music_tweens := {}
var _music_mode := ""
var _selected_song_idx: int = -1
var _ambient_players := {}
var _ambient_tweens := {}
var _ambient_mode := ""
var _active_ambient_keys: Array[String] = []

func _ready() -> void:
	_ensure_buses()
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_players.append(p)
	_chant_player = AudioStreamPlayer.new()
	_chant_player.bus = BUS_SFX
	add_child(_chant_player)
	# Pick the prep track for this session.
	var cfg := ConfigFile.new()
	var prep_stream: AudioStream = PREP_TRACK_DEFAULT
	if cfg.load(SETTINGS_PATH) == OK:
		_selected_song_idx = int(cfg.get_value("music", "selected_song_idx", -1))
	if _selected_song_idx >= 0 and _selected_song_idx < MUSIC_PLAYLIST.size():
		prep_stream = MUSIC_PLAYLIST[_selected_song_idx]["stream"]
	elif GameConfig.mode == GameConfig.MODE_NORMAL:
		var idx := 0
		if cfg.load(SETTINGS_PATH) == OK:
			idx = int(cfg.get_value("music", "prep_track_index", 0))
		idx = posmod(idx, PREP_TRACKS_NORMAL.size())
		prep_stream = PREP_TRACKS_NORMAL[idx]
		_selected_song_idx = idx
		cfg.set_value("music", "prep_track_index", (idx + 1) % PREP_TRACKS_NORMAL.size())
		cfg.save(SETTINGS_PATH)
	else:
		_selected_song_idx = 3
	MUSIC_TRACKS["prep"] = prep_stream
	MUSIC_TRACKS["battle"] = MUSIC_PLAYLIST[_selected_song_idx]["stream"] if (_selected_song_idx >= 0 and _selected_song_idx < MUSIC_PLAYLIST.size() and cfg.has_section_key("music", "selected_song_idx")) else BATTLE_TRACK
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
	for key in AMBIENT_TRACKS.keys():
		var ap := AudioStreamPlayer.new()
		ap.bus = BUS_SFX
		ap.stream = AMBIENT_TRACKS[key]
		ap.volume_db = SILENT_DB
		ap.finished.connect(_on_ambient_finished.bind(key))
		add_child(ap)
		_ambient_players[key] = ap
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
	if SFX_VARIANTS.has(sfx_name):
		var variants: Array = SFX_VARIANTS[sfx_name]
		resolved_name = str(variants.pick_random())

	if not SFX.has(resolved_name):
		return

	var cooldown_ms: int = int(SFX_THROTTLE_MS.get(resolved_name, 0))
	if cooldown_ms > 0:
		var now_ms := Time.get_ticks_msec()
		var last_ms: int = int(_last_play_ms.get(resolved_name, -99999))
		if now_ms - last_ms < cooldown_ms:
			return
		_last_play_ms[resolved_name] = now_ms

	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	var base_pitch: float = float(SFX_BASE_PITCH.get(resolved_name, 1.0))
	p.stream = SFX[resolved_name]
	p.pitch_scale = base_pitch * randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.volume_db = volume_db
	p.play()

func play_combination_chant(hand_type: int, volume_db: float = 0.0) -> void:
	if sfx_muted or _chant_player == null:
		return
	var chant_key := str(COMBINATION_CHANT_BY_HAND.get(hand_type, ""))
	if chant_key == "" or not SFX.has(chant_key):
		return
	# Restart cleanly on a dedicated player and skip the ~380ms MP3 pre-roll silence so voice lands with the banner.
	_chant_player.stop()
	_chant_player.stream = SFX[chant_key]
	_chant_player.pitch_scale = 1.0
	_chant_player.volume_db = volume_db
	_chant_player.play(CHANT_START_OFFSET_SEC)

# ---------- Ambient soundscapes ----------

func _on_ambient_finished(key: String) -> void:
	if _active_ambient_keys.has(key):
		var ap: AudioStreamPlayer = _ambient_players.get(key)
		if ap != null and not ap.playing:
			ap.play()

func set_ambient_mode(mode: String) -> void:
	if mode != "" and not AMBIENT_MODES.has(mode):
		mode = ""
	if mode == _ambient_mode:
		for key in _active_ambient_keys:
			var ap: AudioStreamPlayer = _ambient_players.get(key)
			if ap != null and not ap.playing:
				ap.volume_db = SILENT_DB
				ap.play()
				_fade_ambient(key, float(AMBIENT_LEVEL_DB.get(key, -20.0)), 1.4, false)
		return
	_ambient_mode = mode
	_active_ambient_keys.clear()
	if mode != "":
		for k in AMBIENT_MODES[mode]:
			_active_ambient_keys.append(str(k))
	for key in _ambient_players.keys():
		if _active_ambient_keys.has(key):
			var ap: AudioStreamPlayer = _ambient_players[key]
			if not ap.playing:
				ap.volume_db = SILENT_DB
				ap.play()
			_fade_ambient(key, float(AMBIENT_LEVEL_DB.get(key, -20.0)), 1.4, false)
		else:
			_fade_ambient(key, SILENT_DB, 1.0, true)

func stop_ambient() -> void:
	set_ambient_mode("")

func _fade_ambient(key: String, target_db: float, dur: float, stop_after: bool) -> void:
	var ap: AudioStreamPlayer = _ambient_players.get(key)
	if ap == null:
		return
	var old: Tween = _ambient_tweens.get(key)
	if old != null and old.is_valid():
		old.kill()
	var tw := create_tween()
	tw.tween_property(ap, "volume_db", target_db, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if stop_after:
		tw.tween_callback(ap.stop)
	_ambient_tweens[key] = tw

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


func get_current_song_name() -> String:
	if _music_mode == "battle" and _selected_song_idx < 0:
		return "Battle March"
	var idx := clampi(_selected_song_idx, 0, MUSIC_PLAYLIST.size() - 1)
	return str(MUSIC_PLAYLIST[idx]["name"])


func next_song() -> String:
	if _selected_song_idx < 0 or _selected_song_idx >= MUSIC_PLAYLIST.size():
		_selected_song_idx = 0
	else:
		_selected_song_idx = (_selected_song_idx + 1) % MUSIC_PLAYLIST.size()
	var entry: Dictionary = MUSIC_PLAYLIST[_selected_song_idx]
	var base_stream: AudioStream = entry["stream"]
	var target_mode := _music_mode if _music_mode != "" else "prep"
	for key in _music_players.keys():
		var mp: AudioStreamPlayer = _music_players[key]
		if mp == null:
			continue
		var track := base_stream.duplicate() if (base_stream is AudioStreamMP3 or base_stream is AudioStreamOggVorbis or base_stream is AudioStreamWAV) else base_stream
		if track is AudioStreamMP3 or track is AudioStreamOggVorbis or track is AudioStreamWAV:
			track.set("loop", true)
		mp.stream = track
		if key == target_mode:
			mp.volume_db = SILENT_DB
			mp.play()
			_fade_music(key, float(MUSIC_LEVEL_DB.get(key, -6.0)), 0.7, false)
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("music", "selected_song_idx", _selected_song_idx)
	cfg.save(SETTINGS_PATH)
	settings_changed.emit()
	return str(entry["name"])


func _fade_music(key: String, target_db: float, dur: float, stop_after: bool) -> void:
	var p: AudioStreamPlayer = _music_players.get(key)
	if p == null:
		return
	var old: Tween = _music_tweens.get(key)
	if old != null and old.is_valid():
		old.kill()
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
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
