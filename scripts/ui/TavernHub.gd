# res://scripts/ui/TavernHub.gd
# Interactive tavern hub: a single painted room with a camera that pushes in on
# each object (merchant counter, forge, card table, codex book, guide book,
# notice board, hearth, entrance) and returns to the wide hub view.
class_name TavernHub
extends Control

signal station_activated(station_id: String)
signal back_requested
signal camera_settled(station_id: String)
signal returned_to_hub
signal room_changed(room_id: String)

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")

const TEX_TAVERN_BG := preload("res://assets/sprites/ui/tavern/tavern_hub_bg.png")
const TEX_GUILD_HALL_BG := preload("res://assets/sprites/ui/tavern/tavern_guild_hall_bg.png")
const TEX_GUILD_BANQUET_FG := preload("res://assets/sprites/ui/tavern/guild_banquet_table_fg.png")
const TEX_GUILD_CHESS_FG := preload("res://assets/sprites/ui/tavern/guild_chess_table_fg.png")
const SHADER_TAVERN_BG := preload("res://shaders/tavern_bg.gdshader")
const SHADER_GUILD_HALL_BG := preload("res://shaders/guild_hall_bg.gdshader")
const TEX_LOGO := preload("res://assets/sprites/HUD/royalsquadlogo_clean.png")
const TEX_SETTINGS_BTN := preload("res://assets/sprites/HUD/settings_button_hd.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_EMBER := preload("res://assets/sprites/ui/tavern/workstations/forge_ember.png")
const TEX_PORTRAIT := preload("res://assets/sprites/ui/tavern/workstations/adventurer_portrait.png")
const TEX_RESOURCE_PLAQUE := preload("res://assets/sprites/ui/tavern/workstations/tavern_resource_plaque.png")
const TEX_PROFILE_PLAQUE := preload("res://assets/sprites/ui/tavern/workstations/tavern_profile_plaque.png")

const TEX_FOOTPAD_TAVERN := preload("res://assets/sprites/ui/tavern/footpad_tavern.png")
const TEX_HERBALIST_MONK_TAVERN := preload("res://assets/sprites/ui/tavern/herbalist_monk_tavern.png")
const TEX_MILITIA_WOODSMAN_TAVERN := preload("res://assets/sprites/ui/tavern/militia_woodsman_tavern.png")
const TEX_VILLAGE_HUNTER_TAVERN := preload("res://assets/sprites/ui/tavern/village_hunter_tavern.png")

const TEX_JOKER_IDLE := preload("res://assets/sprites/ui/tavern/moon_joker_disguised_idle_sheet.png")
const TEX_JOKER_SKILL := preload("res://assets/sprites/ui/tavern/moon_joker_disguised_skill_sheet.png")
const TEX_JOKER_DENY := preload("res://assets/sprites/ui/tavern/moon_joker_disguised_deny_sheet.png")
const TEX_BLACKSMITH_SHEET := preload("res://assets/sprites/ui/tavern/workstations/blacksmith_sheet/Master_Blacksmith-Idle.png")

const TEX_COUNTER_FG := preload("res://assets/sprites/ui/tavern/merchant_counter_fg.png")
const TEX_HOT_BLADE := preload("res://assets/sprites/ui/tavern/anvil_hot_blade.png")
const TEX_SWORDS := preload("res://assets/sprites/ui/codex_sheet/res_swords.png")
const TEX_MAILMAN_TAVERN := preload("res://assets/sprites/ui/tavern/medieval_mailman_tavern.png")
const TEX_MAILBOX_ICON := preload("res://assets/sprites/ui/tavern/medieval_mailbox_icon.png")
const TEX_WAX_SEAL := preload("res://assets/sprites/ui/tavern/workstations/wax_seal_gold.png")
const SHADER_UNIT_OUTLINE := preload("res://shaders/unit_hover_outline.gdshader")

const WORLD_SIZE := Vector2(960.0, 540.0)
const CAM_TIME := 0.68
const CAM_TIME_RETURN := 0.58
# Door-leaf curtain used for every station move (no camera zoom sweep).
const CURTAIN_LEFT_CLOSED := -2.0
const CURTAIN_RIGHT_CLOSED := 480.0
const CURTAIN_LEFT_OPEN := -482.0
const CURTAIN_RIGHT_OPEN := 962.0

# Merchant (Arcane Joker) standing solidly BEHIND the counter rim (between scales and coins).
const MERCHANT_POS := Vector2(294.0, 289.0)
const MERCHANT_SCALE := 1.94
const MERCHANT_HEAD_WORLD := Vector2(294.0, 236.0)
const MERCHANT_CAST_WORLD := Vector2(325.0, 270.0)
const MERCHANT_BROW_WORLD := Vector2(300.0, 252.0)

const ROOM_MAIN := "main_hall"
const ROOM_GUILD := "guild_hall"

const MERGED_HALL_HEROES := [
	{
		"id": "paragon_golem",
		"suit": CardData.Suit.CLUB,
		"form": CardData.AscendedForm.FULL_HOUSE_PARAGON,
		"is_joker": false,
		"moon": false,
		"sheet": "res://assets/sprites/ui/tavern/guild_paragon_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Bastion Paragon",
		"title": "Full House Paragon",
		"role": "tavern_loop",
		"z_index": 2,
		"pos": Vector2(256.0, 368.0),
		"draw_size": Vector2(164.0, 164.0),
		"flip_h": false,
		"lean_deg": 0.0,
		"shadow_scale": 0.42,
		"quote": "A Full House beats any bluff on this table!",
	},
	{
		"id": "greater_phoenix",
		"suit": CardData.Suit.HEART,
		"form": CardData.AscendedForm.GREATER_FLUSH,
		"is_joker": false,
		"moon": false,
		"sheet": "res://assets/sprites/units/greater_phoenix_idle_sheet.png",
		"skill_sheet": "res://assets/sprites/units/greater_phoenix_skill_sheet.png",
		"name": "Solaris Phoenix",
		"title": "Greater Flush",
		"role": "poker_flame",
		"z_index": 2,
		"pos": Vector2(374.0, 386.0),
		"draw_size": Vector2(154.0, 154.0),
		"flip_h": true,
		"lean_deg": -2.0,
		"shadow_scale": 0.42,
		"quote": "Raise a glass! A Flush warms the whole hall.",
	},
	{
		"id": "ascend_wyvern",
		"suit": CardData.Suit.SPADE,
		"form": CardData.AscendedForm.STRAIGHT_AVATAR,
		"is_joker": false,
		"moon": false,
		"sheet": "res://assets/sprites/ui/tavern/guild_wyvern_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Tempest Wyvern",
		"title": "Straight Avatar",
		"role": "tavern_loop",
		"z_index": 4,
		"pos": Vector2(298.0, 454.0),
		"draw_size": Vector2(152.0, 152.0),
		"flip_h": false,
		"lean_deg": 0.0,
		"shadow_scale": 0.0,
		"quote": "Shh—my Ace-King Straight stays hidden under my cloak!",
	},
	{
		"id": "sovereign_archer",
		"suit": CardData.Suit.DIAMOND,
		"form": CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN,
		"is_joker": false,
		"moon": false,
		"sheet": "res://assets/sprites/ui/tavern/guild_archer_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Astral Sovereign",
		"title": "Straight Flush Sovereign",
		"role": "tavern_loop",
		"z_index": 4,
		"pos": Vector2(419.0, 470.0),
		"draw_size": Vector2(146.0, 146.0),
		"flip_h": true,
		"lean_deg": 0.0,
		"shadow_scale": 0.0,
		"quote": "Stack the chips high—precision always wins the pot.",
	},
	{
		"id": "monarch_sun_joker",
		"suit": CardData.Suit.SPADE,
		"form": CardData.AscendedForm.ROYAL_MONARCH,
		"is_joker": true,
		"moon": false,
		"sheet": "res://assets/sprites/ui/tavern/guild_sun_monarch_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Sun Monarch",
		"title": "Royal Flush",
		"role": "tavern_loop",
		"z_index": 4,
		"pos": Vector2(748.0, 440.0),
		"draw_size": Vector2(156.0, 156.0),
		"flip_h": false,
		"lean_deg": 0.0,
		"shadow_scale": 0.0,
		"quote": "Hold your nerve—a Sun Joker turns any busted draw into a Royal Flush!",
	},
	{
		"id": "monarch_wyvern",
		"suit": CardData.Suit.SPADE,
		"form": CardData.AscendedForm.ROYAL_MONARCH,
		"is_joker": false,
		"moon": false,
		"sheet": "res://assets/sprites/ui/tavern/guild_eclipse_monarch_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Eclipse Monarch",
		"title": "Royal Flush",
		"role": "tavern_loop",
		"z_index": 4,
		"pos": Vector2(632.0, 426.0),
		"draw_size": Vector2(158.0, 158.0),
		"flip_h": false,
		"lean_deg": 0.0,
		"shadow_scale": 0.0,
		"quote": "A bold sacrifice... wait until you see my queen's gambit.",
	},
	{
		"id": "monarch_moon_joker",
		"suit": CardData.Suit.SPADE,
		"form": CardData.AscendedForm.ROYAL_MONARCH,
		"is_joker": true,
		"moon": true,
		"sheet": "res://assets/sprites/ui/tavern/guild_moon_regent_tavern_sheet.png",
		"skill_sheet": "",
		"name": "Moon Regent",
		"title": "Royal Flush",
		"role": "tavern_loop",
		"z_index": 2,
		"pos": Vector2(590.0, 366.0),
		"draw_size": Vector2(172.0, 172.0),
		"flip_h": true,
		"lean_deg": 0.0,
		"shadow_scale": 0.36,
		"quote": "Both monarchs blind themselves to the pawn advancing on d4!",
	},
]

# Camera viewpoints: world.position + zoom (world is 960x540 hub space).
# Every view fills the screen (pos is clamped to the world bounds).
const STATIONS := {
	"entrance": {
		"room": ROOM_MAIN,
		"label": "PLAY",
		"nav_label": "PLAY",
		"shader_param": "hover_entrance",
		"hit": Rect2(40.0, 148.0, 114.0, 232.0),
		"badge": Vector2(98.0, 362.0),
		"glow": Vector2(102.0, 288.0),
		"glow_radius": 58.0,
		"glow_color": Color(1.0, 0.82, 0.42),
		"pos": Vector2(0.0, -218.0),
		"zoom": 1.9,
		"hint": "",
	},
	"merchant": {
		"room": ROOM_MAIN,
		"label": "EMPORIUM",
		"nav_label": "EMPORIUM",
		"shader_param": "hover_merchant",
		"hit": Rect2(158.0, 200.0, 224.0, 184.0),
		"badge": Vector2(298.0, 198.0),
		"glow": Vector2(292.0, 270.0),
		"glow_radius": 66.0,
		"glow_color": Color(1.0, 0.80, 0.44),
		"pos": Vector2(-415.0, -315.0),
		"zoom": 2.2,
		"hint": "",
	},
	"guide_book": {
		"room": ROOM_MAIN,
		"label": "CODEX",
		"nav_label": "CODEX",
		"shader_param": "hover_ledger",
		"hit": Rect2(220.0, 394.0, 168.0, 146.0),
		"badge": Vector2(298.0, 514.0),
		"glow": Vector2(296.0, 438.0),
		"glow_radius": 40.0,
		"glow_color": Color(0.78, 0.86, 1.0),
		"pos": Vector2(-320.4, -728.4),
		"zoom": 2.4,
		"hint": "",
	},
	"notice_board": {
		"room": ROOM_MAIN,
		"label": "BOUNTIES",
		"nav_label": "BOUNTIES",
		"shader_param": "hover_notice",
		"hit": Rect2(582.0, 172.0, 118.0, 96.0),
		"badge": Vector2(637.0, 166.0),
		"glow": Vector2(637.0, 232.0),
		"glow_radius": 48.0,
		"glow_color": Color(1.0, 0.86, 0.48),
		"pos": Vector2(-1558.4, -481.2),
		"zoom": 3.2,
		"hint": "",
	},
	"blacksmith": {
		"room": ROOM_MAIN,
		"label": "BLACKSMITH",
		"nav_label": "BLACKSMITH",
		"shader_param": "hover_blacksmith",
		"hit": Rect2(782.0, 134.0, 172.0, 216.0),
		"badge": Vector2(858.0, 350.0),
		"glow": Vector2(844.0, 278.0),
		"glow_radius": 70.0,
		"glow_color": Color(1.0, 0.56, 0.22),
		"pos": Vector2(-1248.0, -420.0),
		"zoom": 2.3,
		"hint": "",
	},
	"card_table": {
		"room": ROOM_MAIN,
		"label": "CARDS",
		"nav_label": "CARDS",
		"shader_param": "hover_cards",
		"hit": Rect2(734.0, 384.0, 216.0, 152.0),
		"badge": Vector2(840.0, 496.0),
		"glow": Vector2(826.0, 420.0),
		"glow_radius": 62.0,
		"glow_color": Color(1.0, 0.86, 0.46),
		"pos": Vector2(-720.0, -405.0),
		"zoom": 1.75,
		"hint": "",
	},
	"fireplace": {
		"room": ROOM_MAIN,
		"label": "THE HEARTH",
		"nav_label": "SQUAD",
		"shader_param": "hover_fireplace",
		"hit": Rect2(436.0, 210.0, 88.0, 126.0),
		"badge": Vector2(492.0, 196.0),
		"glow": Vector2(492.0, 284.0),
		"glow_radius": 60.0,
		"glow_color": Color(1.0, 0.58, 0.22),
		"pos": Vector2(-799.2, -466.0),
		"zoom": 2.6,
		"hint": "",
	},
	"back_to_main": {
		"room": ROOM_GUILD,
		"label": "← MAIN TAVERN",
		"nav_label": "MAIN TAVERN",
		"shader_param": "hover_back",
		"hit": Rect2(42.0, 170.0, 96.0, 224.0),
		"badge": Vector2(90.0, 160.0),
		"glow": Vector2(90.0, 275.0),
		"glow_radius": 62.0,
		"glow_color": Color(1.0, 0.80, 0.40),
		"pos": Vector2.ZERO,
		"zoom": 1.0,
		"hint": "",
	},
	"ranking_board": {
		"room": ROOM_GUILD,
		"label": "RANKINGS",
		"nav_label": "RANKINGS",
		"shader_param": "hover_rankings",
		"hit": Rect2(158.0, 162.0, 108.0, 94.0),
		"badge": Vector2(212.0, 152.0),
		"glow": Vector2(212.0, 208.0),
		"glow_radius": 50.0,
		"glow_color": Color(1.0, 0.86, 0.46),
		"pos": Vector2.ZERO,
		"zoom": 1.0,
		"hint": "",
	},
	"skin_shop": {
		"room": ROOM_GUILD,
		"label": "ROYAL ATELIER",
		"nav_label": "ATELIER",
		"shader_param": "hover_atelier",
		"hit": Rect2(176.0, 244.0, 152.0, 92.0),
		"badge": Vector2(318.0, 222.0),
		"glow": Vector2(252.0, 316.0),
		"glow_radius": 62.0,
		"glow_color": Color(1.0, 0.78, 0.36),
		"pos": Vector2.ZERO,
		"zoom": 1.0,
		"hint": "",
	},
	"relic_vault": {
		"room": ROOM_GUILD,
		"label": "RELIC VAULT",
		"nav_label": "VAULT",
		"shader_param": "hover_vault",
		"hit": Rect2(408.0, 150.0, 184.0, 206.0),
		"badge": Vector2(496.0, 140.0),
		"glow": Vector2(498.0, 252.0),
		"glow_radius": 92.0,
		"glow_color": Color(1.0, 0.82, 0.38),
		"pos": Vector2.ZERO,
		"zoom": 1.0,
		"hint": "",
	},
	"multiplayer_door": {
		"room": ROOM_GUILD,
		"label": "WAR GATE",
		"nav_label": "WAR GATE",
		"shader_param": "hover_wargate",
		"hit": Rect2(764.0, 134.0, 152.0, 256.0),
		"badge": Vector2(842.0, 128.0),
		"glow": Vector2(842.0, 266.0),
		"glow_radius": 76.0,
		"glow_color": Color(0.62, 0.84, 1.0),
		"pos": Vector2.ZERO,
		"zoom": 1.0,
		"hint": "",
	},
}
const STATION_ORDER := [
	"entrance", "merchant", "guide_book", "notice_board", "blacksmith", "card_table", "fireplace",
	"back_to_main", "ranking_board", "skin_shop", "relic_vault", "multiplayer_door",
]

var _current_room: String = ROOM_MAIN
var _stage: Control
var _world: Control
var _guild_world: Control
var _guild_bg_rect: TextureRect
var _guild_shader_mat: ShaderMaterial
var _merged_heroes_layer: Control
var _left_room_arrow_btn: TextureButton
var _bg_rect: TextureRect
var _bg_shader_mat: ShaderMaterial
var _badges_layer: Control
var _shade_overlay: TextureRect

var _hotspots: Dictionary = {}
var _badge_nodes: Dictionary = {}
var _hover_station: String = ""
var _hover_glow: TextureRect
var _hover_glow_tw: Tween
var _pulse_nodes: Array[Dictionary] = []
var _glow_nodes: Array[Dictionary] = []

var _cam_pos: Vector2 = Vector2.ZERO
var _cam_zoom: float = 1.0
var _cam_tween: Tween
var _cam_busy: bool = false
var _current_station: String = ""
var _on_arrived_cb: Callable = Callable()
var _on_returned_cb: Callable = Callable()

var _curtain: Control
var _curtain_left: TextureRect
var _curtain_right: TextureRect
var _curtain_mark: TextureRect
var _enter_veil: ColorRect

var _chrome_layer: Control
var _logo: TextureRect
var _resource_pill: PanelContainer
var _gold_hud_lbl: Label
var _ember_hud_lbl: Label
var _profile_btn: Button
var _profile_frame: Panel
var _profile_img: TextureRect
var _profile_lbl: Label
var _settings_btn: Button
var _mailbox_btn: Button
var _mailbox_badge: Panel
var _mailbox_badge_lbl: Label
var _mailman_holder: Control
var _mailman_badge: PanelContainer
var _back_btn: Button
var _back_tw: Tween
var _hint_panel: PanelContainer
var _hint_title: Label
var _hint_body: Label
var _hint_tw: Tween
var _badges_tw: Tween
var _chrome_tw: Tween
var _shader_hover_tw: Tween
var _squad_holders: Dictionary = {}

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _speech_panel: PanelContainer
var _speech_label: Label
var _speech_tween: Tween

var _merchant_sprite: AnimatedSprite2D
var _merchant_deny_tw: Tween
var _merchant_cast_particles: CPUParticles2D
var _merchant_deny_particles: CPUParticles2D
var _merchant_pop: Label
var _merchant_pop_tw: Tween
var _merchant_pop_rise: float = 0.0
var _merchant_pop_a: float = 0.0

var _forge_sparks: CPUParticles2D
var _hearth_sparks: CPUParticles2D
var _hot_blade_glow: TextureRect
var _cabinet_outline_mat: ShaderMaterial
var _cabinet_relics_layer: Control
var _cabinet_hover_tw: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_build_stage()
	_build_backdrop()
	_build_atmosphere()
	_build_card_table_dressing()
	_build_blacksmith_dressing()
	_build_guide_dressing()
	_build_guild_hall_world()
	_build_relic_cabinet()
	_build_merchant()
	_build_squad()
	_build_hover_glow()
	_build_hotspots()
	_build_mailman()
	_build_badges()
	_build_chrome()
	_build_transit_curtain()
	_build_feedback_popups()
	_build_closeup_chrome()

	if GameConfig != null and not GameConfig.mail_changed.is_connected(_refresh_mail_indicators):
		GameConfig.mail_changed.connect(_refresh_mail_indicators)
	_refresh_mail_indicators()

	_apply_room_visibility(false)
	_apply_camera(Vector2.ZERO, 1.0)

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func play_enter_from_outside() -> void:
	_cam_busy = true
	_current_station = ""
	_set_hub_hotspots_enabled(false)
	_clear_hover()
	# Settle into the wide tavern room smoothly as the dark doorway threshold parts.
	_apply_camera(Vector2(-28.0, -16.0), 1.06)
	_badges_layer.modulate.a = 0.0
	if _chrome_layer != null:
		_chrome_layer.modulate.a = 0.0
	if _back_btn != null:
		_back_btn.visible = false
		_back_btn.modulate.a = 0.0
	_hide_hint()
	if _enter_veil != null and is_instance_valid(_enter_veil):
		_enter_veil.visible = true
		_enter_veil.modulate.a = 0.45
		var vtw := create_tween()
		vtw.tween_property(_enter_veil, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		vtw.tween_callback(func() -> void:
			if is_instance_valid(_enter_veil):
				_enter_veil.visible = false
		)
	_start_camera_tween(Vector2.ZERO, 1.0, 0.46, func() -> void:
		_cam_busy = false
		_set_hub_hotspots_enabled(true)
		_tween_badges(1.0, 0.38, 0.0)
		_tween_hub_chrome(true)
	)

func reset_interactions() -> void:
	_clear_hover()

func set_back_button_visible(show_btn: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	if _back_tw != null and _back_tw.is_valid():
		_back_tw.kill()
	_back_btn.visible = show_btn
	_back_btn.modulate.a = 1.0 if show_btn else 0.0
	_back_btn.scale = Vector2.ONE

func set_back_button_on_top(on_top: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	_back_btn.z_index = 118 if on_top else 0

func is_busy() -> bool:
	return _cam_busy

func focus_station(station_id: String, on_arrived: Callable = Callable()) -> void:
	if _speech_panel != null and is_instance_valid(_speech_panel):
		_speech_panel.visible = false
	# Only the Moon Joker ("merchant") zooms in like the original tavern counter close-up;
	# all other stations remain unzoomed behind their floating workstation windows.
	if station_id == "merchant" and STATIONS.has("merchant"):
		var st: Dictionary = STATIONS["merchant"]
		_current_station = "merchant"
		_cam_busy = true
		_on_arrived_cb = on_arrived
		_clear_hover()
		_set_hub_hotspots_enabled(false)
		_tween_badges(0.0, 0.16)
		_tween_hub_chrome(false)
		_hide_hint()
		_tween_back_button(true)
		_tween_shade(1.0)
		AudioManager.play("whoosh_2", 0.045, -13.0)
		_start_camera_tween(st["pos"], float(st["zoom"]), CAM_TIME, _on_camera_arrived)
		return
	_current_station = station_id
	_cam_busy = false
	_apply_camera(Vector2.ZERO, 1.0)
	_clear_hover()
	_set_hub_hotspots_enabled(false)
	_tween_badges(0.28, 0.18)
	_tween_hub_chrome(true)
	_hide_hint()
	set_back_button_visible(false)
	camera_settled.emit(_current_station)
	if on_arrived.is_valid():
		on_arrived.call()

func return_to_hub(on_done: Callable = Callable()) -> void:
	if _current_station == "merchant" or _cam_zoom > 1.01:
		_cam_busy = true
		_on_returned_cb = on_done
		_on_arrived_cb = Callable()
		_current_station = ""
		_clear_hover()
		_hide_hint()
		_tween_back_button(false)
		_tween_hub_chrome(true)
		_tween_shade(0.0)
		AudioManager.play("whoosh_2", 0.035, -16.0)
		_start_camera_tween(Vector2.ZERO, 1.0, CAM_TIME_RETURN, _on_return_hub_arrived)
		return
	_cam_busy = false
	_on_returned_cb = Callable()
	_on_arrived_cb = Callable()
	_current_station = ""
	_apply_camera(Vector2.ZERO, 1.0)
	_clear_hover()
	_hide_hint()
	set_back_button_visible(false)
	_tween_hub_chrome(true)
	_tween_badges(1.0, 0.22)
	_set_hub_hotspots_enabled(true)
	returned_to_hub.emit()
	if on_done.is_valid():
		on_done.call()

func show_station_hint(text: String) -> void:
	if _hint_panel == null:
		return
	var vp := _vp_size()
	var parts := text.split("\n")
	_hint_title.text = parts[0] if parts.size() > 0 else text
	_hint_body.text = parts[1] if parts.size() > 1 else ""
	_hint_panel.visible = true
	_hint_panel.modulate.a = 0.0
	_hint_panel.reset_size()
	_hint_panel.position = Vector2((vp.x - _hint_panel.size.x) * 0.5, vp.y - 78.0)
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	_hint_tw = create_tween().set_parallel(true)
	_hint_tw.tween_property(_hint_panel, "modulate:a", 1.0, 0.22).set_delay(0.08)
	_hint_tw.tween_property(_hint_panel, "position:y", vp.y - 86.0, 0.26).from(vp.y - 78.0).set_delay(0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func trigger_forge_burst() -> void:
	AudioManager.play("draw_weapon", 0.05, -2.0)
	if _forge_sparks != null:
		_forge_sparks.restart()
		_forge_sparks.emitting = true
	if _hot_blade_glow != null:
		var tw := _hot_blade_glow.create_tween()
		tw.tween_property(_hot_blade_glow, "modulate", Color(1.0, 0.62, 0.24, 0.95), 0.12)
		tw.tween_property(_hot_blade_glow, "modulate", Color(1.0, 0.58, 0.20, 0.50), 0.55)

func trigger_hearth_burst() -> void:
	AudioManager.play("ui_click", 0.04, -4.0)
	if _hearth_sparks != null:
		_hearth_sparks.restart()
		_hearth_sparks.emitting = true

func play_merchant_cast() -> void:
	if _merchant_sprite == null or not is_instance_valid(_merchant_sprite):
		return
	_reset_merchant_pose()
	_merchant_sprite.play("cast")
	if _merchant_cast_particles != null:
		_merchant_cast_particles.restart()
		_merchant_cast_particles.emitting = true

func play_merchant_deny(pop_text: String = "NOT ME!") -> void:
	if _merchant_sprite == null or not is_instance_valid(_merchant_sprite):
		return
	_reset_merchant_pose()
	_merchant_sprite.play("deny")
	if _merchant_deny_particles != null:
		_merchant_deny_particles.restart()
		_merchant_deny_particles.emitting = true
	AudioManager.play("whoosh_1", 0.14, -11.0)
	_merchant_deny_tw = create_tween()
	_merchant_deny_tw.set_parallel(true)
	_merchant_deny_tw.tween_property(_merchant_sprite, "position:y", MERCHANT_POS.y - 8.0, 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merchant_deny_tw.tween_property(_merchant_sprite, "rotation", deg_to_rad(-6.0), 0.09).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merchant_deny_tw.tween_property(_merchant_sprite, "scale", Vector2(MERCHANT_SCALE * 1.06, MERCHANT_SCALE * 0.94), 0.09)
	_merchant_deny_tw.chain().tween_property(_merchant_sprite, "position:y", MERCHANT_POS.y, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_merchant_deny_tw.parallel().tween_property(_merchant_sprite, "rotation", deg_to_rad(5.0), 0.11).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_merchant_deny_tw.parallel().tween_property(_merchant_sprite, "scale", Vector2(MERCHANT_SCALE, MERCHANT_SCALE), 0.11)
	_merchant_deny_tw.chain().tween_property(_merchant_sprite, "rotation", 0.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_show_merchant_pop(pop_text)

func reset_merchant_pose() -> void:
	_reset_merchant_pose()

func show_toast(text: String) -> void:
	if _toast_panel == null or _toast_label == null:
		return
	var vp := _vp_size()
	_toast_label.text = text
	_toast_panel.visible = true
	_toast_panel.reset_size()
	_toast_panel.position.x = (vp.x - _toast_panel.size.x) * 0.5
	_toast_panel.modulate.a = 0.0
	_toast_panel.position.y = vp.y - 54.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_parallel(true)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)
	_toast_tween.tween_property(_toast_panel, "position:y", vp.y - 68.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_toast_tween.chain().tween_interval(2.4)
	_toast_tween.chain().tween_property(_toast_panel, "modulate:a", 0.0, 0.28)
	_toast_tween.chain().tween_callback(func():
		if is_instance_valid(_toast_panel):
			_toast_panel.visible = false
	)

# ---------------------------------------------------------------------------
# Camera
# ---------------------------------------------------------------------------

func _vp_size() -> Vector2:
	var vp := get_viewport_rect().size
	return vp if (vp.x > 0.0 and vp.y > 0.0) else WORLD_SIZE


func _cover_scale() -> float:
	var vp := _vp_size()
	return maxf(vp.x / WORLD_SIZE.x, vp.y / WORLD_SIZE.y)


func _world_screen_pos(pos: Vector2, zoom: float) -> Vector2:
	var vp := _vp_size()
	var cov := _cover_scale()
	var eff_z := zoom * cov
	var base_off := (vp - WORLD_SIZE * cov) * 0.5
	var raw := pos * cov + base_off
	var min_p := Vector2(minf(0.0, vp.x - WORLD_SIZE.x * eff_z), minf(0.0, vp.y - WORLD_SIZE.y * eff_z))
	return Vector2(clampf(raw.x, min_p.x, 0.0), clampf(raw.y, min_p.y, 0.0))


func _clamp_cam(pos: Vector2, zoom: float) -> Vector2:
	return Vector2(clampf(pos.x, WORLD_SIZE.x * (1.0 - zoom), 0.0), clampf(pos.y, WORLD_SIZE.y * (1.0 - zoom), 0.0))


func _apply_camera(pos: Vector2, zoom: float) -> void:
	_cam_zoom = zoom
	_cam_pos = _clamp_cam(pos, zoom)
	var eff_z := zoom * _cover_scale()
	if _world != null:
		_world.position = _world_screen_pos(_cam_pos, zoom)
		_world.scale = Vector2(eff_z, eff_z)
	if _guild_world != null:
		_guild_world.position = _world.position if _world != null else _world_screen_pos(_cam_pos, zoom)
		_guild_world.scale = Vector2(eff_z, eff_z)
	_update_badges()


func _screen_of(world_pt: Vector2) -> Vector2:
	var eff_z := _cam_zoom * _cover_scale()
	var origin := _world.position if _world != null else _world_screen_pos(_cam_pos, _cam_zoom)
	return world_pt * eff_z + origin

func _start_camera_tween(target_pos: Vector2, target_zoom: float, dur: float, on_done: Callable) -> void:
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	var from_pos := _cam_pos
	var from_zoom := _cam_zoom
	var zoom_delta: float = absf(log(target_zoom / from_zoom))
	_cam_tween = create_tween()
	_cam_tween.tween_method(func(u: float) -> void:
		var s: float = u * u * (3.0 - 2.0 * u)
		var z: float = from_zoom * pow(target_zoom / from_zoom, s)
		# Small pull-back arc in the middle of the move gives the push-in a deliberate camera feel.
		z *= 1.0 - 0.03 * sin(PI * u) * clampf(zoom_delta, 0.0, 1.0)
		var p: Vector2 = from_pos.lerp(target_pos, s)
		_apply_camera(p, z)
	, 0.0, 1.0, dur).set_trans(Tween.TRANS_LINEAR)
	_cam_tween.tween_callback(on_done)

func _start_curtain_transition(target_pos: Vector2, target_zoom: float, dur: float, on_done: Callable) -> void:
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	var from_pos := _cam_pos
	var from_zoom := _cam_zoom
	var close_t: float = minf(0.20, dur * 0.34)
	var open_t: float = maxf(0.26, dur - close_t)
	# The current view drifts a little toward the destination while the leaves close (zoom stays still).
	var drift_pos: Vector2 = _clamp_cam(from_pos.lerp(target_pos, 0.06), from_zoom)
	# The next view starts slightly toward the room centre and glides into the station framing.
	var neutral := Vector2(WORLD_SIZE.x * (1.0 - target_zoom), WORLD_SIZE.y * (1.0 - target_zoom))
	var off: Vector2 = target_pos - neutral
	var settle_start: Vector2 = target_pos
	if off.length() > 1.0:
		settle_start = _clamp_cam(target_pos - off.normalized() * minf(22.0, off.length()), target_zoom)

	var vp_c := _vp_size()
	var half_w := vp_c.x * 0.5 + 2.0
	var left_open := -half_w
	var left_closed := -2.0
	var right_closed := vp_c.x * 0.5
	var right_open := vp_c.x + 2.0
	_curtain_left.size = Vector2(half_w, vp_c.y)
	_curtain_right.size = Vector2(half_w, vp_c.y)
	_curtain_mark.position = Vector2((vp_c.x - 168.0) * 0.5, (vp_c.y - 88.0) * 0.5)
	_curtain.visible = true
	_curtain_mark.modulate.a = 0.0
	_cam_tween = create_tween()
	# Phase 1: leaves slide shut over the old view.
	_cam_tween.tween_property(_curtain_left, "position:x", left_closed, close_t).from(left_open).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.parallel().tween_property(_curtain_right, "position:x", right_closed, close_t).from(right_open).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.parallel().tween_method(func(u: float) -> void:
		_apply_camera(from_pos.lerp(drift_pos, u), from_zoom)
	, 0.0, 1.0, close_t)
	_cam_tween.parallel().tween_property(_curtain_mark, "modulate:a", 1.0, close_t * 0.6).from(0.0).set_delay(close_t * 0.4)
	# Phase 2: hidden cut to the new framing, then the leaves part and the view settles in.
	_cam_tween.chain().tween_callback(func() -> void:
		_apply_camera(settle_start, target_zoom)
	)
	_cam_tween.chain().tween_property(_curtain_left, "position:x", left_open, open_t).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_cam_tween.parallel().tween_property(_curtain_right, "position:x", right_open, open_t).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_cam_tween.parallel().tween_property(_curtain_mark, "modulate:a", 0.0, open_t * 0.45).from(1.0)
	_cam_tween.parallel().tween_method(func(u: float) -> void:
		var s: float = u * u * (3.0 - 2.0 * u)
		_apply_camera(settle_start.lerp(target_pos, s), target_zoom)
	, 0.0, 1.0, open_t)
	_cam_tween.chain().tween_callback(func() -> void:
		_curtain.visible = false
		on_done.call()
	)

func _build_transit_curtain() -> void:
	var vp_c := _vp_size()
	_curtain = Control.new()
	_curtain.name = "DoorCurtain"
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain.visible = false
	# Above every hub node (squad, merchant, counter) so nothing peeks through while it closes.
	_curtain.z_index = 100
	add_child(_curtain)

	for side in range(2):
		var is_left: bool = side == 0
		var leaf := TextureRect.new()
		leaf.texture = _make_curtain_grad_tex()
		leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		leaf.stretch_mode = TextureRect.STRETCH_SCALE
		leaf.size = Vector2(vp_c.x * 0.5 + 2.0, vp_c.y)
		leaf.position = Vector2((-vp_c.x * 0.5 - 2.0) if is_left else vp_c.x * 0.5, 0.0)
		leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_curtain.add_child(leaf)
		# Carved dark groove and gold seam along the meeting edge.
		var groove := ColorRect.new()
		groove.color = Color(0.030, 0.016, 0.010, 0.72)
		groove.size = Vector2(6.0, vp_c.y)
		groove.position = Vector2(leaf.size.x - 8.0 if is_left else 2.0, 0.0)
		groove.mouse_filter = Control.MOUSE_FILTER_IGNORE
		leaf.add_child(groove)
		var seam := ColorRect.new()
		seam.color = Color(0.82, 0.61, 0.26, 0.88)
		seam.size = Vector2(2.0, vp_c.y)
		seam.position = Vector2(leaf.size.x - 2.0 if is_left else 0.0, 0.0)
		seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		leaf.add_child(seam)
		if is_left:
			_curtain_left = leaf
		else:
			_curtain_right = leaf

	_curtain_mark = TextureRect.new()
	_curtain_mark.texture = TEX_LOGO
	_curtain_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_curtain_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_curtain_mark.position = Vector2((vp_c.x - 168.0) * 0.5, (vp_c.y - 88.0) * 0.5)
	_curtain_mark.size = Vector2(168.0, 88.0)
	_curtain_mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_curtain_mark.modulate.a = 0.0
	_curtain_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_curtain.add_child(_curtain_mark)

	# Dark-warm threshold veil used when stepping into the tavern or switching halls.
	_enter_veil = ColorRect.new()
	_enter_veil.name = "TavernEnterVeil"
	_enter_veil.color = Color(0.035, 0.020, 0.014, 1.0)
	_enter_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_enter_veil.modulate.a = 0.0
	_enter_veil.visible = false
	_enter_veil.z_index = 128
	_enter_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_enter_veil)

func _make_curtain_grad_tex() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([
		Color(0.120, 0.074, 0.046, 1.0),
		Color(0.086, 0.052, 0.032, 1.0),
		Color(0.045, 0.026, 0.018, 1.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 8
	tex.height = 64
	return tex

func _on_camera_arrived() -> void:
	_cam_busy = false
	var st: Dictionary = STATIONS.get(_current_station, {}) as Dictionary
	var hint: String = str(st.get("hint", ""))
	if hint != "":
		show_station_hint(hint)
	var cb := _on_arrived_cb
	_on_arrived_cb = Callable()
	camera_settled.emit(_current_station)
	if cb.is_valid():
		cb.call()

func _on_return_hub_arrived() -> void:
	_cam_busy = false
	_apply_camera(Vector2.ZERO, 1.0)
	_set_hub_hotspots_enabled(true)
	_tween_badges(1.0, 0.24, 0.12)
	var cb := _on_returned_cb
	_on_returned_cb = Callable()
	returned_to_hub.emit()
	if cb.is_valid():
		cb.call()

func _process(delta: float) -> void:
	for entry in _pulse_nodes:
		var node: TextureRect = entry["node"]
		if not is_instance_valid(node):
			continue
		var a: float = float(entry["base"]) + (sin(_anim_time * float(entry["speed"]) + float(entry["phase"])) * 0.5 + sin(_anim_time * float(entry["speed"]) * 1.71 + float(entry["phase"]) * 1.4) * 0.5) * float(entry["amp"])
		var c: Color = entry["color"]
		node.modulate = Color(c.r, c.g, c.b, clampf(a, 0.0, 0.92))
	_anim_time += delta
	if _merchant_pop != null and _merchant_pop_a > 0.001:
		var sp := _screen_of(MERCHANT_HEAD_WORLD)
		_merchant_pop.position = sp - Vector2(_merchant_pop.size.x * 0.5, 44.0 + _merchant_pop_rise)
		_merchant_pop.modulate.a = _merchant_pop_a

var _anim_time: float = 0.0

# ---------------------------------------------------------------------------
# World building
# ---------------------------------------------------------------------------

func _build_stage() -> void:
	_stage = Control.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	_world = Control.new()
	_world.position = Vector2.ZERO
	_world.size = WORLD_SIZE
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_world)

	_guild_world = Control.new()
	_guild_world.name = "GuildHallWorld"
	_guild_world.position = Vector2.ZERO
	_guild_world.size = WORLD_SIZE
	_guild_world.visible = false
	_guild_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_guild_world)

	_badges_layer = Control.new()
	_badges_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_badges_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_badges_layer)

	_shade_overlay = _make_vignette_rect(0.42)
	_shade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade_overlay.modulate.a = 0.0
	_shade_overlay.visible = false
	add_child(_shade_overlay)

func _make_vignette_rect(edge_alpha: float) -> TextureRect:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.012, 0.01, 0.0))
	grad.add_point(0.58, Color(0.02, 0.012, 0.01, 0.0))
	grad.set_color(grad.get_point_count() - 1, Color(0.015, 0.008, 0.006, edge_alpha))
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.48)
	grad_tex.fill_to = Vector2(1.05, 1.05)
	grad_tex.width = 128
	grad_tex.height = 72
	var rect := TextureRect.new()
	rect.texture = grad_tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.position = Vector2.ZERO
	rect.size = WORLD_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func _build_backdrop() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.texture = TEX_TAVERN_BG
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bg_rect.position = Vector2.ZERO
	_bg_rect.size = WORLD_SIZE
	_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_shader_mat = ShaderMaterial.new()
	_bg_shader_mat.shader = SHADER_TAVERN_BG
	for p in ["hover_entrance", "hover_merchant", "hover_ledger", "hover_fireplace", "hover_notice", "hover_blacksmith", "hover_cards", "hover_guild_door"]:
		_bg_shader_mat.set_shader_parameter(p, 0.0)
	_bg_rect.material = _bg_shader_mat
	_world.add_child(_bg_rect)

	# Warm corner vignette that frames the room without darkening the interior.
	var vignette := _make_vignette_rect(0.34)
	_world.add_child(vignette)

func _make_tex_rect(tex: Texture2D, pos: Vector2, sz: Vector2, filter: int = CanvasItem.TEXTURE_FILTER_LINEAR, parent: Node = null) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = pos
	tr.size = sz
	tr.texture_filter = filter
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(tr)
	return tr

func _make_glow_dot_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.add_point(0.38, Color(1.0, 1.0, 1.0, 0.52))
	grad.add_point(0.72, Color(1.0, 1.0, 1.0, 0.14))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex

func _make_ground_shadow_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(0.05, 0.025, 0.012, 0.62))
	grad.add_point(0.55, Color(0.05, 0.025, 0.012, 0.30))
	grad.set_color(grad.get_point_count() - 1, Color(0.05, 0.025, 0.012, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 32
	tex.height = 16
	return tex

func _add_world_glow(pos: Vector2, radius: float, color: Color, base_alpha: float, amp: float, speed: float, phase: float, register_pulse: bool = true) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = _make_glow_dot_texture()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.position = pos - Vector2(radius, radius)
	rect.size = Vector2(radius * 2.0, radius * 2.0)
	rect.modulate = Color(color.r, color.g, color.b, base_alpha)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rect.material = mat
	_world.add_child(rect)
	if register_pulse:
		_pulse_nodes.append({
			"node": rect,
			"base": base_alpha,
			"amp": amp,
			"speed": speed,
			"phase": phase,
			"color": color,
		})
	return rect

func _spawn_ember_particles(pos: Vector2, amount: int, peak_color: Color, extent_x: float, extent_y: float = 6.0, one_shot: bool = false, is_mote: bool = false) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = _make_glow_dot_texture()
	p.position = pos
	p.amount = amount
	p.lifetime = 3.2 if is_mote else (1.5 if not one_shot else 0.75)
	p.preprocess = 2.0 if not one_shot else 0.0
	p.one_shot = one_shot
	p.explosiveness = 0.85 if one_shot else 0.0
	p.emitting = not one_shot
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(extent_x, extent_y)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 80.0 if is_mote else (54.0 if one_shot else 26.0)
	p.gravity = Vector2(0.0, -4.0 if is_mote else (95.0 if one_shot else -16.0))
	p.initial_velocity_min = 4.0 if is_mote else (46.0 if one_shot else 12.0)
	p.initial_velocity_max = 12.0 if is_mote else (96.0 if one_shot else 26.0)
	p.scale_amount_min = 0.07 if is_mote else 0.08
	p.scale_amount_max = 0.16 if is_mote else 0.18
	var fade := Gradient.new()
	fade.set_color(0, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	fade.add_point(0.22, peak_color)
	fade.add_point(0.72, peak_color)
	fade.set_color(fade.get_point_count() - 1, Color(peak_color.r, peak_color.g, peak_color.b, 0.0))
	p.color_ramp = fade
	_world.add_child(p)
	return p

func _build_atmosphere() -> void:
	# Hearth, forge, chandelier and hall light pools.
	_add_world_glow(Vector2(492.0, 284.0), 120.0, Color(1.0, 0.56, 0.18), 0.17, 0.04, 4.8, 0.0)
	_add_world_glow(Vector2(836.0, 264.0), 96.0, Color(1.0, 0.48, 0.16), 0.15, 0.035, 5.6, 1.3)
	_add_world_glow(Vector2(610.0, 140.0), 108.0, Color(1.0, 0.72, 0.34), 0.10, 0.02, 3.9, 2.1)

	# Ambient embers + drifting golden dust motes in the main hall.
	_spawn_ember_particles(Vector2(492.0, 280.0), 12, Color(1.0, 0.68, 0.24, 0.85), 18.0, 5.0, false, false)
	_spawn_ember_particles(Vector2(821.0, 264.0), 10, Color(1.0, 0.54, 0.18, 0.82), 12.0, 4.0, false, false)
	_spawn_ember_particles(Vector2(480.0, 300.0), 16, Color(1.0, 0.86, 0.54, 0.36), 220.0, 110.0, false, true)

	# Interactive burst emitters.
	_hearth_sparks = _spawn_ember_particles(Vector2(492.0, 282.0), 22, Color(1.0, 0.78, 0.30, 0.95), 16.0, 5.0, true, false)

func _build_card_table_dressing() -> void:
	# Warm candle shimmer over the painted isometric card table.
	_add_world_glow(Vector2(838.0, 390.0), 46.0, Color(1.0, 0.72, 0.32), 0.12, 0.035, 5.0, 0.4)

func _build_blacksmith_dressing() -> void:
	# Glowing blade resting on the anvil, plus forge light and sparks.
	var blade := _make_tex_rect(TEX_HOT_BLADE, Vector2(848.0, 294.0), Vector2(50.0, 13.5), CanvasItem.TEXTURE_FILTER_NEAREST, _world)
	blade.name = "AnvilHotBlade"

	_hot_blade_glow = _add_world_glow(Vector2(876.0, 301.0), 34.0, Color(1.0, 0.56, 0.20), 0.50, 0.16, 5.8, 0.3, false)
	_hot_blade_glow.modulate = Color(1.0, 0.58, 0.20, 0.50)

	_forge_sparks = _spawn_ember_particles(Vector2(858.0, 298.0), 24, Color(1.0, 0.74, 0.26, 0.96), 14.0, 4.0, true, false)

	# Small steady glow spots along the forge mouth.
	_add_world_glow(Vector2(820.0, 266.0), 40.0, Color(1.0, 0.60, 0.20), 0.28, 0.08, 6.2, 0.9)

func _build_guide_dressing() -> void:
	# Arcane shimmer and rising motes from the open Guide Book on the lectern.
	_add_world_glow(Vector2(296.0, 438.0), 62.0, Color(0.78, 0.86, 1.0), 0.20, 0.05, 2.6, 0.2)
	_add_world_glow(Vector2(296.0, 438.0), 34.0, Color(1.0, 0.88, 0.60), 0.16, 0.05, 3.4, 1.7)

	var motes := CPUParticles2D.new()
	motes.texture = _make_glow_dot_texture()
	motes.position = Vector2(296.0, 432.0)
	motes.amount = 14
	motes.lifetime = 2.8
	motes.preprocess = 2.6
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(34.0, 8.0)
	motes.direction = Vector2(0.0, -1.0)
	motes.spread = 22.0
	motes.gravity = Vector2(0.0, -9.0)
	motes.initial_velocity_min = 7.0
	motes.initial_velocity_max = 16.0
	motes.scale_amount_min = 0.08
	motes.scale_amount_max = 0.2
	var fade := Gradient.new()
	fade.set_color(0, Color(0.72, 0.86, 1.0, 0.0))
	fade.add_point(0.25, Color(0.80, 0.90, 1.0, 0.72))
	fade.add_point(0.7, Color(1.0, 0.90, 0.62, 0.6))
	fade.set_color(fade.get_point_count() - 1, Color(1.0, 0.9, 0.6, 0.0))
	motes.color_ramp = fade
	_world.add_child(motes)

func _build_guild_hall_world() -> void:
	_guild_bg_rect = TextureRect.new()
	_guild_bg_rect.texture = TEX_GUILD_HALL_BG
	_guild_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_guild_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_guild_bg_rect.position = Vector2.ZERO
	_guild_bg_rect.size = WORLD_SIZE
	_guild_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_guild_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guild_shader_mat = ShaderMaterial.new()
	_guild_shader_mat.shader = SHADER_GUILD_HALL_BG
	for gp in ["hover_back", "hover_rankings", "hover_atelier", "hover_vault", "hover_wargate"]:
		_guild_shader_mat.set_shader_parameter(gp, 0.0)
	_guild_bg_rect.material = _guild_shader_mat
	_guild_world.add_child(_guild_bg_rect)

	var gv := _make_vignette_rect(0.32)
	_guild_world.add_child(gv)

	# Warm lantern, candle, chandelier & archway glow pools matched to the painted Guild Wing
	for glow_spec in [
		[Vector2(98.0, 144.0), 56.0, Color(1.0, 0.72, 0.28), 0.24, 0.06, 4.4, 0.2],
		[Vector2(90.0, 290.0), 58.0, Color(1.0, 0.64, 0.24), 0.16, 0.04, 3.2, 0.8],
		[Vector2(314.0, 214.0), 46.0, Color(1.0, 0.74, 0.30), 0.22, 0.06, 5.1, 1.3],
		[Vector2(404.0, 224.0), 38.0, Color(1.0, 0.76, 0.32), 0.22, 0.06, 5.8, 0.7],
		[Vector2(498.0, 252.0), 68.0, Color(1.0, 0.78, 0.38), 0.14, 0.03, 3.0, 1.6],
		[Vector2(616.0, 228.0), 38.0, Color(1.0, 0.76, 0.32), 0.22, 0.06, 5.5, 2.4],
		[Vector2(604.0, 136.0), 74.0, Color(1.0, 0.74, 0.32), 0.18, 0.05, 4.2, 1.0],
		[Vector2(944.0, 214.0), 66.0, Color(1.0, 0.56, 0.18), 0.26, 0.08, 5.4, 1.9],
	]:
		var gr := TextureRect.new()
		gr.texture = _make_glow_dot_texture()
		gr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gr.stretch_mode = TextureRect.STRETCH_SCALE
		var rad := float(glow_spec[1])
		gr.position = (glow_spec[0] as Vector2) - Vector2(rad, rad)
		gr.size = Vector2(rad * 2.0, rad * 2.0)
		var gcol: Color = glow_spec[2]
		gr.modulate = Color(gcol.r, gcol.g, gcol.b, float(glow_spec[3]))
		gr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		gr.material = mat
		_guild_world.add_child(gr)
		_pulse_nodes.append({
			"node": gr,
			"base": float(glow_spec[3]),
			"amp": float(glow_spec[4]),
			"speed": float(glow_spec[5]),
			"phase": float(glow_spec[6]),
			"color": gcol,
		})

	var gmotes := _spawn_ember_particles(Vector2(490.0, 260.0), 14, Color(1.0, 0.88, 0.58, 0.44), 340.0, 110.0, false, true)
	if gmotes.get_parent() == _world:
		_world.remove_child(gmotes)
	_guild_world.add_child(gmotes)

	# Foreground tabletop cutouts at z_index = 3 so heroes behind tables (z=2) tuck behind mugs/chessboard,
	# while heroes seated on front stools (z=4) layer naturally in front!
	var banquet_fg := _make_tex_rect(TEX_GUILD_BANQUET_FG, Vector2(198.0, 314.0), Vector2(272.0, 114.0), CanvasItem.TEXTURE_FILTER_LINEAR, _guild_world)
	banquet_fg.name = "BanquetTableForeground"
	banquet_fg.z_index = 3

	var chess_fg := _make_tex_rect(TEX_GUILD_CHESS_FG, Vector2(626.0, 326.0), Vector2(116.0, 66.0), CanvasItem.TEXTURE_FILTER_LINEAR, _guild_world)
	chess_fg.name = "ChessTableForeground"
	chess_fg.z_index = 3

	_merged_heroes_layer = Control.new()
	_merged_heroes_layer.name = "UnlockedMergedHeroesLayer"
	_merged_heroes_layer.size = WORLD_SIZE
	_merged_heroes_layer.z_index = 0
	_merged_heroes_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guild_world.add_child(_merged_heroes_layer)
	refresh_unlocked_merged_heroes()
	if GameConfig != null and not GameConfig.discovery_changed.is_connected(refresh_unlocked_merged_heroes):
		GameConfig.discovery_changed.connect(refresh_unlocked_merged_heroes)


func refresh_unlocked_merged_heroes() -> void:
	if _merged_heroes_layer == null or not is_instance_valid(_merged_heroes_layer):
		return
	for ch in _merged_heroes_layer.get_children():
		_merged_heroes_layer.remove_child(ch)
		ch.queue_free()
	if GameConfig == null:
		return

	for spec in MERGED_HALL_HEROES:
		var suit := int(spec["suit"])
		var form := int(spec["form"])
		var is_joker := bool(spec["is_joker"])
		var is_moon := bool(spec["moon"])
		if not GameConfig.is_merged_form_unlocked(suit, form, is_joker, is_moon):
			continue
		var sheet_path := str(spec["sheet"])
		if not ResourceLoader.exists(sheet_path):
			continue
		var tex := load(sheet_path) as Texture2D
		if tex == null:
			continue

		var pos: Vector2 = spec["pos"]
		var draw_size: Vector2 = spec["draw_size"]
		var holder := Control.new()
		holder.name = "MergedHero_" + str(spec["id"])
		holder.position = (pos - Vector2(draw_size.x * 0.5, draw_size.y * 0.88)).round()
		holder.size = draw_size
		holder.pivot_offset = Vector2(draw_size.x * 0.5, draw_size.y * 0.88)
		holder.z_index = int(spec.get("z_index", 4))
		holder.rotation = deg_to_rad(float(spec.get("lean_deg", 0.0)))
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_merged_heroes_layer.add_child(holder)

		var hit_sz := Vector2(draw_size.x * 0.44, draw_size.y * 0.58).round()
		var hit_area := Control.new()
		hit_area.name = "HitArea"
		hit_area.position = ((draw_size - hit_sz) * 0.5).round()
		hit_area.size = hit_sz
		hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
		hit_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit_area.tooltip_text = "%s (%s · Unlocked)" % [str(spec["name"]), str(spec["title"])]
		holder.add_child(hit_area)

		var shadow_scale := float(spec.get("shadow_scale", 0.42))
		if shadow_scale > 0.0:
			var shadow := TextureRect.new()
			shadow.texture = _make_ground_shadow_texture()
			shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			shadow.stretch_mode = TextureRect.STRETCH_SCALE
			var sw := draw_size.x * shadow_scale
			var sh := sw * 0.32
			shadow.position = Vector2((draw_size.x - sw) * 0.5, draw_size.y * 0.86 - sh * 0.45)
			shadow.size = Vector2(sw, sh)
			shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(shadow)

		var idle_fps := 6.5 if str(spec.get("role", "")) == "tavern_loop" else 8.0
		var sf := _build_idle_sprite_frames(tex, idle_fps)
		var skill_path := str(spec.get("skill_sheet", ""))
		if skill_path != "" and ResourceLoader.exists(skill_path):
			var stex := load(skill_path) as Texture2D
			if stex != null:
				_append_sheet_animation(sf, "gesture", stex, 9.0, false)
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = sf
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var first_tex := sf.get_frame_texture("idle", 0)
		var fw := float(first_tex.get_width()) if first_tex != null else 64.0
		var fh := float(first_tex.get_height()) if first_tex != null else 64.0
		var sc := minf(draw_size.x / maxf(1.0, fw), draw_size.y / maxf(1.0, fh))
		anim.scale = Vector2(sc, sc)
		anim.position = draw_size * 0.5
		anim.flip_h = bool(spec["flip_h"])
		var outline_mat := ShaderMaterial.new()
		outline_mat.shader = SHADER_UNIT_OUTLINE
		outline_mat.set_shader_parameter("hover_strength", 0.0)
		anim.material = outline_mat
		anim.play("idle")
		var idle_count := sf.get_frame_count("idle")
		if idle_count > 1:
			anim.frame = abs(str(spec["id"]).hash()) % idle_count
		holder.add_child(anim)
		_setup_hero_table_choreography(holder, anim, spec)

		var h_name := str(spec["name"])
		_squad_holders[h_name] = {
			"holder": holder,
			"base_y": holder.position.y,
			"quote_anchor": pos + Vector2(0.0, -draw_size.y * 0.85),
			"lines": [str(spec["quote"]), "Forged via %s! Ready for your next battle." % str(spec["title"])],
		}
		hit_area.mouse_entered.connect(func():
			if not _can_use_hub() or _current_room != ROOM_GUILD:
				return
			AudioManager.play("ui_hover", 0.05, -15.0)
			var tw := holder.create_tween()
			tw.tween_property(holder, "scale", Vector2(1.06, 1.06), 0.14)
			outline_mat.set_shader_parameter("hover_strength", 0.78)
		)
		hit_area.mouse_exited.connect(func():
			var tw := holder.create_tween()
			tw.tween_property(holder, "scale", Vector2.ONE, 0.14)
			outline_mat.set_shader_parameter("hover_strength", 0.0)
		)
		hit_area.gui_input.connect(func(ev: InputEvent):
			if not _can_use_hub() or _current_room != ROOM_GUILD:
				return
			var clicked: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
			if clicked:
				_trigger_character_quote(h_name)
		)

	if _guild_world != null and is_instance_valid(_merged_heroes_layer):
		_guild_world.move_child(_merged_heroes_layer, maxi(0, _guild_world.get_child_count() - 1))


func _build_idle_sprite_frames(sheet: Texture2D, fps: float = 8.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	_append_sheet_animation(sf, "idle", sheet, fps, true)
	return sf


func _append_sheet_animation(sf: SpriteFrames, anim_name: String, sheet: Texture2D, fps: float, loop_anim: bool) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_loop(anim_name, loop_anim)
	sf.set_animation_speed(anim_name, fps)
	var w := sheet.get_width()
	var h := sheet.get_height()
	var cols := clampi(int(round(float(w) / maxf(1.0, float(h)))), 1, 16)
	var rows := 1
	if cols == 1 and w == h and w >= 192:
		cols = 4
		rows = 4
	var fw := int(w / cols)
	var fh := int(h / rows)
	for row in range(rows):
		for col in range(cols):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(col * fw, row * fh, fw, fh)
			sf.add_frame(anim_name, atlas)


func _make_mini_poker_cards_prop() -> TextureRect:
	var img := Image.create(18, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outline := Color(0.10, 0.05, 0.03, 1.0)
	var cream := Color(0.96, 0.92, 0.82, 1.0)
	var gold := Color(0.86, 0.68, 0.24, 1.0)
	var pip_red := Color(0.76, 0.14, 0.16, 1.0)
	var pip_blk := Color(0.16, 0.14, 0.18, 1.0)
	for c_off in [[1, 3, pip_blk], [7, 1, pip_red]]:
		var ox: int = c_off[0]
		var oy: int = c_off[1]
		var pip: Color = c_off[2]
		for y in range(10):
			for x in range(8):
				var edge := (x == 0 or x == 7 or y == 0 or y == 9)
				img.set_pixel(ox + x, oy + y, outline if edge else (gold if (x == 1 or y == 1) else cream))
		img.set_pixel(ox + 3, oy + 4, pip)
		img.set_pixel(ox + 4, oy + 4, pip)
		img.set_pixel(ox + 3, oy + 5, pip)
		img.set_pixel(ox + 4, oy + 5, pip)
	var tr := TextureRect.new()
	tr.texture = ImageTexture.create_from_image(img)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _setup_hero_table_choreography(holder: Control, anim: AnimatedSprite2D, spec: Dictionary) -> void:
	var role := str(spec.get("role", ""))
	var base_rot := deg_to_rad(float(spec.get("lean_deg", 0.0)))
	var has_gesture := anim.sprite_frames != null and anim.sprite_frames.has_animation("gesture")
	if has_gesture:
		anim.animation_finished.connect(func():
			if is_instance_valid(anim) and anim.animation == "gesture":
				anim.play("idle")
		)

	if role == "tavern_loop":
		return
	if role in ["chess_white", "chess_black", "poker_toast", "poker_flame", "poker_chips"]:
		var phase_delay := 0.8
		var lean_dir := 1.0
		match role:
			"chess_white":
				phase_delay = 1.6
				lean_dir = 1.0
			"chess_black":
				phase_delay = 3.8
				lean_dir = -1.0
			"poker_toast":
				phase_delay = 2.2
				lean_dir = 0.8
			"poker_flame":
				phase_delay = 4.4
				lean_dir = -0.6
			"poker_chips":
				phase_delay = 3.1
				lean_dir = -0.9
		var tw := holder.create_tween().set_loops()
		tw.tween_interval(phase_delay)
		tw.tween_property(holder, "rotation", base_rot + deg_to_rad(4.2 * lean_dir), 0.35).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func():
			if is_instance_valid(anim) and has_gesture and _current_room == ROOM_GUILD:
				anim.play("gesture")
		)
		tw.tween_interval(0.85)
		tw.tween_property(holder, "rotation", base_rot, 0.4).set_trans(Tween.TRANS_SINE)
		tw.tween_interval(2.6)
	elif role == "chess_watch":
		# Spectator leans slightly left & right watching each chess player's move
		var watch_tw := holder.create_tween().set_loops()
		watch_tw.tween_property(holder, "rotation", deg_to_rad(-3.2), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		watch_tw.tween_property(holder, "rotation", deg_to_rad(3.2), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if has_gesture:
			var gtw := holder.create_tween().set_loops()
			gtw.tween_interval(5.2)
			gtw.tween_callback(func():
				if is_instance_valid(anim) and _current_room == ROOM_GUILD:
					anim.play("gesture")
			)


func _build_relic_cabinet() -> void:
	# The 3-Bay Mahogany Relic Vault Cabinet is placed in the center of the Guild Wing (Rect2(408, 150, 184, 206)).
	_cabinet_relics_layer = Control.new()
	_cabinet_relics_layer.name = "RelicCabinetShelves"
	_cabinet_relics_layer.position = Vector2(408.0, 150.0)
	_cabinet_relics_layer.size = Vector2(184.0, 206.0)
	_cabinet_relics_layer.z_index = 2
	_cabinet_relics_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guild_world.add_child(_cabinet_relics_layer)

	_refresh_relic_cabinet_display()
	if GameConfig != null and not GameConfig.profile_changed.is_connected(_refresh_relic_cabinet_display):
		GameConfig.profile_changed.connect(_refresh_relic_cabinet_display)


func refresh_relic_cabinet() -> void:
	_refresh_relic_cabinet_display()


func _refresh_relic_cabinet_display() -> void:
	if _cabinet_relics_layer == null or not is_instance_valid(_cabinet_relics_layer):
		return
	for ch in _cabinet_relics_layer.get_children():
		_cabinet_relics_layer.remove_child(ch)
		ch.queue_free()

	if GameConfig == null:
		return
	var vault_ids := GameConfig.get_vault_relics()
	# 3 arched bays in the Relic Vault Cabinet (4 columns x 4 shelf rows = 16 display slots for all 15 relics):
	# Bay 1 (left, x=43..83) holds 2 columns; Bay 2 (middle, x=94..128) & Bay 3 (right, x=140..169) hold 1 centered column each.
	var icon_sz := 16.0
	var bay_xs: Array[float] = [54.5, 73.0, 111.0, 154.5]
	var shelf_bottoms: Array = [
		[73.0, 73.0, 73.0, 74.0],
		[102.0, 102.0, 101.0, 99.0],
		[130.0, 130.0, 126.0, 123.0],
		[156.0, 156.0, 152.0, 147.0],
	]
	for idx in range(mini(vault_ids.size(), 16)):
		var rid := vault_ids[idx]
		var tex := RelicCatalog.load_icon(rid)
		if tex == null:
			continue
		var row_i := int(idx / 4)
		var col_i := idx % 4
		var px := bay_xs[col_i] - icon_sz * 0.5
		var py := float(shelf_bottoms[row_i][col_i]) - icon_sz
		var ico := TextureRect.new()
		ico.texture = tex
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.position = Vector2(px, py)
		ico.size = Vector2(icon_sz, icon_sz)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cabinet_relics_layer.add_child(ico)

		var shadow := ColorRect.new()
		shadow.color = Color(0.04, 0.015, 0.01, 0.48)
		shadow.position = Vector2(2.0, icon_sz - 2.0)
		shadow.size = Vector2(icon_sz - 4.0, 2.0)
		shadow.show_behind_parent = true
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.add_child(shadow)


func get_current_room() -> String:
	return _current_room


func switch_room(target_room: String, immediate: bool = false) -> void:
	if target_room != ROOM_MAIN and target_room != ROOM_GUILD:
		return
	if _current_room == target_room and not immediate:
		return
	_clear_hover()
	_current_room = target_room
	if immediate or _enter_veil == null or not is_instance_valid(_enter_veil):
		_apply_room_visibility(true)
		room_changed.emit(_current_room)
		return
	AudioManager.play("whoosh_2", 0.04, -12.0)
	_cam_busy = true
	_set_hub_hotspots_enabled(false)
	_enter_veil.visible = true
	_enter_veil.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_enter_veil, "modulate:a", 0.65, 0.14).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		_apply_room_visibility(true)
	)
	tw.tween_property(_enter_veil, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		if is_instance_valid(_enter_veil):
			_enter_veil.visible = false
		_cam_busy = false
		_set_hub_hotspots_enabled(true)
		room_changed.emit(_current_room)
	)


func _apply_room_visibility(enable_hotspots: bool) -> void:
	var in_main := _current_room == ROOM_MAIN
	if _world != null:
		_world.visible = in_main
	if _guild_world != null:
		_guild_world.visible = not in_main
	if _hover_glow != null and is_instance_valid(_hover_glow):
		var target_parent := _world if in_main else _guild_world
		if _hover_glow.get_parent() != target_parent:
			_hover_glow.reparent(target_parent)
	if not in_main:
		refresh_unlocked_merged_heroes()
		_refresh_relic_cabinet_display()
	if _left_room_arrow_btn != null and is_instance_valid(_left_room_arrow_btn):
		_left_room_arrow_btn.visible = in_main
	_update_badges()
	if enable_hotspots:
		_set_hub_hotspots_enabled(true)

func _build_joker_sprite_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 10.0)
	var iw: int = TEX_JOKER_IDLE.get_width() / 4
	var ih: int = TEX_JOKER_IDLE.get_height() / 4
	for i in range(16):
		var col: int = i % 4
		var row: int = i / 4
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_IDLE
		atlas.region = Rect2(col * iw, row * ih, iw, ih)
		sf.add_frame("idle", atlas)

	sf.add_animation("cast")
	sf.set_animation_loop("cast", false)
	sf.set_animation_speed("cast", 13.0)
	var sw: int = TEX_JOKER_SKILL.get_width() / 9
	var sh: int = TEX_JOKER_SKILL.get_height()
	for i in range(9):
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_SKILL
		atlas.region = Rect2(i * sw, 0, sw, sh)
		sf.add_frame("cast", atlas)

	sf.add_animation("deny")
	sf.set_animation_loop("deny", false)
	sf.set_animation_speed("deny", 12.0)
	var dw: int = TEX_JOKER_DENY.get_width() / 12
	var dh: int = TEX_JOKER_DENY.get_height()
	for i in range(12):
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_JOKER_DENY
		atlas.region = Rect2(i * dw, 0, dw, dh)
		sf.add_frame("deny", atlas)
	return sf

func _reset_merchant_pose() -> void:
	if _merchant_deny_tw != null and _merchant_deny_tw.is_valid():
		_merchant_deny_tw.kill()
	if _merchant_sprite != null and is_instance_valid(_merchant_sprite):
		_merchant_sprite.position = MERCHANT_POS
		_merchant_sprite.rotation = 0.0
		_merchant_sprite.scale = Vector2(MERCHANT_SCALE, MERCHANT_SCALE)

func _build_merchant() -> void:
	# Arcane Joker merchant standing BEHIND the counter. His lower body is
	# hidden by the counter foreground cut-out added after him.
	_merchant_sprite = AnimatedSprite2D.new()
	_merchant_sprite.name = "MerchantJoker"
	_merchant_sprite.sprite_frames = _build_joker_sprite_frames()
	_merchant_sprite.position = MERCHANT_POS
	_merchant_sprite.scale = Vector2(MERCHANT_SCALE, MERCHANT_SCALE)
	_merchant_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_merchant_sprite.play("idle")
	_merchant_sprite.animation_finished.connect(func():
		if _merchant_sprite != null and is_instance_valid(_merchant_sprite) and (_merchant_sprite.animation == "cast" or _merchant_sprite.animation == "deny"):
			_reset_merchant_pose()
			_merchant_sprite.play("idle")
	)
	_world.add_child(_merchant_sprite)

	# Soft arcane halo behind the merchant.
	_add_world_glow(Vector2(276.0, 236.0), 54.0, Color(0.58, 0.70, 1.0), 0.10, 0.03, 2.9, 1.1)

	# Spell burst from the staff orb above the counter.
	var dot_tex := _make_glow_dot_texture()
	_merchant_cast_particles = CPUParticles2D.new()
	_merchant_cast_particles.texture = dot_tex
	_merchant_cast_particles.position = MERCHANT_CAST_WORLD
	_merchant_cast_particles.amount = 22
	_merchant_cast_particles.lifetime = 0.75
	_merchant_cast_particles.one_shot = true
	_merchant_cast_particles.explosiveness = 0.85
	_merchant_cast_particles.emitting = false
	_merchant_cast_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_merchant_cast_particles.emission_sphere_radius = 9.0
	_merchant_cast_particles.direction = Vector2(0.0, -1.0)
	_merchant_cast_particles.spread = 180.0
	_merchant_cast_particles.gravity = Vector2(0.0, 14.0)
	_merchant_cast_particles.initial_velocity_min = 18.0
	_merchant_cast_particles.initial_velocity_max = 58.0
	_merchant_cast_particles.scale_amount_min = 0.10
	_merchant_cast_particles.scale_amount_max = 0.26
	var cast_fade := Gradient.new()
	cast_fade.set_color(0, Color(1.0, 0.88, 0.44, 0.0))
	cast_fade.add_point(0.2, Color(1.0, 0.90, 0.50, 0.95))
	cast_fade.add_point(0.7, Color(1.0, 0.70, 0.30, 0.85))
	cast_fade.set_color(cast_fade.get_point_count() - 1, Color(1.0, 0.6, 0.2, 0.0))
	_merchant_cast_particles.color_ramp = cast_fade
	_world.add_child(_merchant_cast_particles)

	# Cool sweat spray from the joker's brow during his "not me!" head-shake.
	_merchant_deny_particles = CPUParticles2D.new()
	_merchant_deny_particles.texture = dot_tex
	_merchant_deny_particles.position = MERCHANT_BROW_WORLD
	_merchant_deny_particles.amount = 12
	_merchant_deny_particles.lifetime = 0.6
	_merchant_deny_particles.one_shot = true
	_merchant_deny_particles.explosiveness = 0.9
	_merchant_deny_particles.emitting = false
	_merchant_deny_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_merchant_deny_particles.emission_sphere_radius = 6.0
	_merchant_deny_particles.direction = Vector2(0.0, -1.0)
	_merchant_deny_particles.spread = 110.0
	_merchant_deny_particles.gravity = Vector2(0.0, 120.0)
	_merchant_deny_particles.initial_velocity_min = 14.0
	_merchant_deny_particles.initial_velocity_max = 34.0
	_merchant_deny_particles.scale_amount_min = 0.07
	_merchant_deny_particles.scale_amount_max = 0.15
	var deny_fade := Gradient.new()
	deny_fade.set_color(0, Color(0.62, 0.90, 1.0, 0.0))
	deny_fade.add_point(0.2, Color(0.64, 0.92, 1.0, 0.95))
	deny_fade.add_point(0.7, Color(0.62, 0.88, 1.0, 0.85))
	deny_fade.set_color(deny_fade.get_point_count() - 1, Color(0.6, 0.85, 1.0, 0.0))
	_merchant_deny_particles.color_ramp = deny_fade
	_world.add_child(_merchant_deny_particles)

	# Counter foreground cut-out with transparent top above the counter rim and around coins.
	var counter_fg := _make_tex_rect(TEX_COUNTER_FG, Vector2(140.0, 238.5714), Vector2(257.1429, 155.7143), CanvasItem.TEXTURE_FILTER_LINEAR, _world)
	counter_fg.name = "MerchantCounterForeground"
	counter_fg.z_index = 2

func _can_use_hub() -> bool:
	return _current_station == "" and not _cam_busy

func _trigger_character_quote(char_name: String) -> void:
	if not _squad_holders.has(char_name):
		return
	var info: Dictionary = _squad_holders[char_name]
	var holder: Control = info["holder"]
	if not is_instance_valid(holder):
		return
	var base_y: float = float(info["base_y"])
	var quote_anchor: Vector2 = info["quote_anchor"]
	var lines: Array = info["lines"]
	AudioManager.play("ui_click", 0.06, -8.0)
	var tw := holder.create_tween()
	tw.tween_property(holder, "position:y", base_y - 6.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(holder, "position:y", base_y, 0.14).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if not lines.is_empty():
		var line: String = str(lines[randi() % lines.size()])
		_show_speech_bubble(quote_anchor, "%s: %s" % [char_name, line])

const LEGACY_HERO_ALIASES := {
	"Wyvern": "Footpad",
	"Phoenix": "Herbalist Monk",
	"Golem": "Militia Woodsman",
	"Archer": "Village Hunter",
}

const EXTRA_BANTER := {
	"Sun Joker": [
		"Sunfire burns bright—pair me with any four cards for a Royal Flush!",
		"A golden jest wins half the battle before steel is drawn.",
	],
	"Moon Joker": [
		"Moonlight bends fate... and no, I am definitely not the Emporium shopkeeper.",
		"Keep your potions dry and your Jokers ready for an Eclipse!",
	],
}

func play_character_quote(char_name: String) -> void:
	var key: String = LEGACY_HERO_ALIASES.get(char_name, char_name) if not _squad_holders.has(char_name) else char_name
	if _squad_holders.has(key):
		var info: Dictionary = _squad_holders[key]
		var lines: Array = info["lines"]
		if not lines.is_empty():
			show_toast("%s: \"%s\"" % [key, str(lines[randi() % lines.size()])])
	elif EXTRA_BANTER.has(char_name):
		var lines: Array = EXTRA_BANTER[char_name]
		if not lines.is_empty():
			show_toast("%s: \"%s\"" % [char_name, str(lines[randi() % lines.size()])])

func _spawn_tavern_pose_character(char_name: String, tex: Texture2D, pos: Vector2, draw_size: Vector2, flip_h: bool, shadow_w: float, feet_ratio: float, lines: Array) -> void:
	var holder := Control.new()
	holder.position = (pos - Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)).round()
	holder.size = draw_size
	holder.pivot_offset = Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)
	holder.z_index = 4
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	holder.tooltip_text = char_name
	_world.add_child(holder)

	var shadow := TextureRect.new()
	shadow.texture = _make_ground_shadow_texture()
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	var sh: float = shadow_w * 0.34
	shadow.position = Vector2(draw_size.x * 0.5 - shadow_w * 0.5, draw_size.y * feet_ratio - sh * 0.45)
	shadow.size = Vector2(shadow_w, sh)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(shadow)

	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = SHADER_UNIT_OUTLINE
	outline_mat.set_shader_parameter("hover_strength", 0.0)

	var spr := TextureRect.new()
	spr.texture = tex
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.position = Vector2.ZERO
	spr.size = draw_size
	spr.flip_h = flip_h
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.material = outline_mat
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(spr)

	# Subtle calm breathing motion so relaxed sprites feel alive.
	var breath_tw := spr.create_tween().set_loops()
	var delay_s: float = float(randi() % 10) * 0.22
	breath_tw.tween_interval(delay_s)
	breath_tw.tween_property(spr, "position:y", -1.4, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	breath_tw.tween_property(spr, "position:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var base_holder_y: float = holder.position.y
	_squad_holders[char_name] = {
		"holder": holder,
		"base_y": base_holder_y,
		"quote_anchor": pos + Vector2(0.0, -draw_size.y * feet_ratio),
		"lines": lines,
	}
	holder.mouse_entered.connect(func():
		if not _can_use_hub():
			return
		AudioManager.play("ui_hover", 0.05, -15.0)
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2(1.025, 1.025), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.78, 0.14)
	)
	holder.mouse_exited.connect(func():
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.0, 0.16)
	)
	holder.gui_input.connect(func(ev: InputEvent):
		if not _can_use_hub():
			return
		var is_click: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		var is_touch: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if is_click or is_touch:
			_trigger_character_quote(char_name)
	)

func _build_squad() -> void:
	# Footpad seated casually on the round wooden stool at the end of the dining table, tossing a silver dagger.
	_spawn_tavern_pose_character("Footpad", TEX_FOOTPAD_TAVERN, Vector2(474.0, 449.0), Vector2(128.0, 128.0), false, 0.0, 0.90625, [
		"Keep your blades oiled and your coin pouch close.",
		"The stone hearth hides my shadow well enough.",
	])
	# Herbalist Monk leaning gently on his lantern staff beside the hearth with steaming tea.
	_spawn_tavern_pose_character("Herbalist Monk", TEX_HERBALIST_MONK_TAVERN, Vector2(454.0, 356.0), Vector2(128.0, 128.0), false, 56.0, 0.90625, [
		"Warm tea and steady hands mend any battered squad.",
		"Keep your allies close and your lantern bright!",
	])
	# Militia Woodsman raising a foamy ale tankard by the notice board in Sun Joker's old spot.
	_spawn_tavern_pose_character("Militia Woodsman", TEX_MILITIA_WOODSMAN_TAVERN, Vector2(656.0, 334.0), Vector2(114.0, 114.0), true, 54.0, 0.90625, [
		"An axe stays sharp when you tend the forge.",
		"No goblin makes it past my timber wall.",
	])
	# Village Hunter standing beside the Card Table studying a fanned hand of playing cards.
	_spawn_tavern_pose_character("Village Hunter", TEX_VILLAGE_HUNTER_TAVERN, Vector2(660.0, 474.0), Vector2(128.0, 128.0), false, 58.0, 0.90625, [
		"Care for a round at the card table?",
		"My bowstring is dry and ready for the next wave.",
	])
	# Master Blacksmith tending the forge beside the glowing anvil (proportion-matched with crisp 1px dark outline to blend with tavern squad).
	var smith_tex := _make_outlined_smith_texture()
	_spawn_tavern_pose_character("Blacksmith", smith_tex, Vector2(822.0, 334.0), Vector2(64.0, 90.0), false, 56.0, 0.94, [
		"Bring me your Aces and Shards—I'll temper 'em sharp!",
		"Mind the glowing blade; that's Golem-grade folded steel.",
		"Forge Shards turn tavern scraps into battle legends.",
		"Click the glowing anvil beside me whenever you're ready to forge!",
	])

func _make_outlined_smith_texture() -> ImageTexture:
	var src_img: Image = TEX_BLACKSMITH_SHEET.get_image()
	var smith_fw: int = int(src_img.get_width() / 8)
	var smith_fh: int = int(src_img.get_height() / 3)
	# Tightly frame visible blacksmith sprite (27,23 36x52) with 2px padding for a clean 1.6x-matched outline.
	var region := Rect2i(1 * smith_fw + 25, 21, 40, 56)
	var sub: Image = src_img.get_region(region)
	sub.convert(Image.FORMAT_RGBA8)
	var w: int = sub.get_width()
	var h: int = sub.get_height()
	var out := sub.duplicate() as Image
	var ink := Color(0.08, 0.04, 0.03, 1.0)
	for y in range(h):
		for x in range(w):
			if sub.get_pixel(x, y).a < 0.2:
				var hit := false
				if x > 0 and sub.get_pixel(x - 1, y).a > 0.5:
					hit = true
				elif x < w - 1 and sub.get_pixel(x + 1, y).a > 0.5:
					hit = true
				elif y > 0 and sub.get_pixel(x, y - 1).a > 0.5:
					hit = true
				elif y < h - 1 and sub.get_pixel(x, y + 1).a > 0.5:
					hit = true
				if hit:
					out.set_pixel(x, y, ink)
	return ImageTexture.create_from_image(out)

# ---------------------------------------------------------------------------
# Hover glow, hotspots and nameplates
# ---------------------------------------------------------------------------

func _build_hover_glow() -> void:
	_hover_glow = TextureRect.new()
	_hover_glow.texture = _make_glow_dot_texture()
	_hover_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hover_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_hover_glow.position = Vector2.ZERO
	_hover_glow.size = Vector2(100.0, 100.0)
	_hover_glow.modulate = Color(1.0, 0.8, 0.4, 0.0)
	_hover_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_hover_glow.material = mat
	_hover_glow.z_index = 6
	_world.add_child(_hover_glow)

func _build_hotspots() -> void:
	for id in STATION_ORDER:
		var st: Dictionary = STATIONS[id]
		var hit: Rect2 = st["hit"]
		var room_id: String = str(st.get("room", ROOM_MAIN))
		var target_world := _guild_world if room_id == ROOM_GUILD else _world
		var btn := Button.new()
		btn.name = "Station_" + id
		btn.text = ""
		btn.position = hit.position
		btn.size = hit.size
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		btn.mouse_entered.connect(func():
			if not _can_use_hub() or _current_room != room_id:
				return
			_set_hover_station(id, true)
		)
		btn.mouse_exited.connect(func():
			_set_hover_station(id, false)
		)
		btn.pressed.connect(func():
			if not _can_use_hub() or _current_room != room_id:
				return
			AudioManager.play("ui_click", 0.05, -4.0)
			station_activated.emit(id)
		)
		target_world.add_child(btn)
		_hotspots[id] = btn
	if _guild_world != null and _merged_heroes_layer != null and is_instance_valid(_merged_heroes_layer):
		_guild_world.move_child(_merged_heroes_layer, maxi(0, _guild_world.get_child_count() - 1))


func _build_mailman() -> void:
	var pos := Vector2(174.0, 434.0)
	var draw_size := Vector2(114.0, 114.0)
	var feet_ratio := 0.90625

	_mailman_holder = Control.new()
	_mailman_holder.name = "MedievalMailman"
	_mailman_holder.position = (pos - Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)).round()
	_mailman_holder.size = draw_size
	_mailman_holder.pivot_offset = Vector2(draw_size.x * 0.5, draw_size.y * feet_ratio)
	_mailman_holder.z_index = 5
	_mailman_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(_mailman_holder)

	var shadow := TextureRect.new()
	shadow.texture = _make_ground_shadow_texture()
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	var sw := 56.0
	var sh := sw * 0.34
	shadow.position = Vector2(draw_size.x * 0.5 - sw * 0.5, draw_size.y * feet_ratio - sh * 0.45)
	shadow.size = Vector2(sw, sh)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailman_holder.add_child(shadow)

	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = SHADER_UNIT_OUTLINE
	outline_mat.set_shader_parameter("hover_strength", 0.0)

	var spr := TextureRect.new()
	spr.texture = TEX_MAILMAN_TAVERN
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.position = Vector2.ZERO
	spr.size = draw_size
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.material = outline_mat
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailman_holder.add_child(spr)

	var breath_tw := spr.create_tween().set_loops()
	breath_tw.tween_property(spr, "position:y", -1.6, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	breath_tw.tween_property(spr, "position:y", 0.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Floating medieval "MAIL!" badge above the courier's cap
	_mailman_badge = PanelContainer.new()
	_mailman_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailman_badge.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.28, 0.07, 0.09, 0.96), UITheme.GOLD_BORDER_BRIGHT, 1, 5, 4))
	_mailman_holder.add_child(_mailman_badge)

	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 4)
	b_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailman_badge.add_child(b_row)

	var b_ico := TextureRect.new()
	b_ico.texture = TEX_WAX_SEAL
	b_ico.custom_minimum_size = Vector2(12.0, 12.0)
	b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_row.add_child(b_ico)

	var b_lbl := Label.new()
	b_lbl.text = "MAIL!"
	b_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	b_lbl.add_theme_font_size_override("font_size", 9)
	b_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_row.add_child(b_lbl)

	_mailman_badge.reset_size()
	_mailman_badge.position = Vector2((draw_size.x - _mailman_badge.size.x) * 0.5, -14.0)
	var bob_tw := _mailman_badge.create_tween().set_loops()
	bob_tw.tween_property(_mailman_badge, "position:y", -18.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tw.tween_property(_mailman_badge, "position:y", -14.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var hit_area := Control.new()
	hit_area.name = "MailmanHitArea"
	hit_area.position = Vector2(22.0, 4.0)
	hit_area.size = Vector2(70.0, 102.0)
	hit_area.mouse_filter = Control.MOUSE_FILTER_STOP
	hit_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hit_area.tooltip_text = "Royal Courier — Click to open your mail!"
	_mailman_holder.add_child(hit_area)

	hit_area.mouse_entered.connect(func() -> void:
		if not _can_use_hub() or _current_room != ROOM_MAIN:
			return
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _mailman_holder.create_tween().set_parallel(true)
		tw.tween_property(_mailman_holder, "scale", Vector2(1.04, 1.04), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float) -> void: outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.85, 0.14)
	)
	hit_area.mouse_exited.connect(func() -> void:
		var tw := _mailman_holder.create_tween().set_parallel(true)
		tw.tween_property(_mailman_holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float) -> void: outline_mat.set_shader_parameter("hover_strength", v), float(outline_mat.get_shader_parameter("hover_strength")), 0.0, 0.16)
	)
	hit_area.gui_input.connect(func(ev: InputEvent) -> void:
		if not _can_use_hub() or _current_room != ROOM_MAIN:
			return
		var clicked: bool = (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed)
		if clicked:
			AudioManager.play("ui_click", 0.05, -4.0)
			station_activated.emit("mailman")
	)


func _refresh_mail_indicators() -> void:
	var unread := GameConfig.get_unread_mail_count() if GameConfig != null else 0
	var has_delivery := unread > 0
	if _mailman_holder != null and is_instance_valid(_mailman_holder):
		_mailman_holder.visible = has_delivery
	if _mailbox_badge != null and is_instance_valid(_mailbox_badge):
		_mailbox_badge.visible = has_delivery
		if _mailbox_badge_lbl != null and is_instance_valid(_mailbox_badge_lbl):
			_mailbox_badge_lbl.text = str(unread) if unread <= 9 else "9+"

func _set_hub_hotspots_enabled(enabled: bool) -> void:
	for id in _hotspots.keys():
		var btn: Button = _hotspots[id]
		if is_instance_valid(btn):
			var st_room: String = str(STATIONS.get(id, {}).get("room", ROOM_MAIN))
			var active := enabled and (st_room == _current_room)
			btn.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
			btn.visible = (st_room == _current_room)

func _build_badges() -> void:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var empty_sb := StyleBoxEmpty.new()
	for id in STATION_ORDER:
		var st: Dictionary = STATIONS[id]
		var is_play: bool = (id == "entrance")

		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", empty_sb)
		_badges_layer.add_child(badge)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6 if is_mob else 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(row)

		if is_play:
			var ico := TextureRect.new()
			ico.texture = TEX_SWORDS
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.custom_minimum_size = Vector2(24.0, 24.0) if is_mob else Vector2(15.0, 15.0)
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(ico)

		var lbl := Label.new()
		lbl.text = str(st["label"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
		lbl.add_theme_font_size_override("font_size", (20 if is_play else 16) if is_mob else (13 if is_play else 11))
		lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if is_play else UITheme.CREAM_TEXT)
		lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		lbl.add_theme_constant_override("outline_size", 5)
		lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.005, 0.92))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		badge.reset_size()
		badge.pivot_offset = badge.size * 0.5
		_badge_nodes[id] = {"panel": badge, "label": lbl, "anchor": st["badge"], "hovered": false, "is_play": is_play, "room": str(st.get("room", ROOM_MAIN))}
	_update_badges()

func _update_badges() -> void:
	var vp := _vp_size()
	for id in _badge_nodes.keys():
		var entry: Dictionary = _badge_nodes[id]
		var badge: PanelContainer = entry["panel"]
		if not is_instance_valid(badge):
			continue
		var in_room := str(entry.get("room", ROOM_MAIN)) == _current_room
		badge.visible = in_room
		if not in_room:
			continue
		var anchor: Vector2 = entry["anchor"]
		var sp := _screen_of(anchor)
		badge.position = Vector2(clampf(sp.x - badge.size.x * 0.5, 6.0, vp.x - badge.size.x - 6.0), clampf(sp.y - badge.size.y * 0.5, 58.0, vp.y - badge.size.y - 6.0))

func _style_badge(id: String, hovered: bool) -> void:
	if not _badge_nodes.has(id):
		return
	var entry: Dictionary = _badge_nodes[id]
	entry["hovered"] = hovered
	var badge: PanelContainer = entry["panel"]
	var lbl: Label = entry["label"]
	var is_play: bool = bool(entry.get("is_play", false))
	if not is_instance_valid(badge) or not is_instance_valid(lbl):
		return
	lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if (hovered or is_play) else UITheme.CREAM_TEXT)
	var tw := badge.create_tween()
	tw.tween_property(badge, "scale", Vector2(1.07, 1.07) if hovered else Vector2.ONE, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _tween_shader_hover(active_id: String) -> void:
	if _bg_shader_mat == null and _guild_shader_mat == null:
		return
	var active_param: String = ""
	var active_room: String = ""
	if active_id != "" and STATIONS.has(active_id):
		active_param = str(STATIONS[active_id].get("shader_param", ""))
		active_room = str(STATIONS[active_id].get("room", ROOM_MAIN))
	if _shader_hover_tw != null and _shader_hover_tw.is_valid():
		_shader_hover_tw.kill()
	var main_changes: Array = []
	if _bg_shader_mat != null:
		for p in ["hover_entrance", "hover_merchant", "hover_ledger", "hover_fireplace", "hover_notice", "hover_blacksmith", "hover_cards", "hover_guild_door"]:
			var raw_v: Variant = _bg_shader_mat.get_shader_parameter(p)
			var cur: float = float(raw_v) if (raw_v is float or raw_v is int) else 0.0
			var tgt: float = 1.0 if (active_room == ROOM_MAIN and p == active_param) else 0.0
			if absf(cur - tgt) > 0.005:
				main_changes.append([p, cur, tgt])
	var guild_changes: Array = []
	if _guild_shader_mat != null:
		for p in ["hover_back", "hover_rankings", "hover_atelier", "hover_vault", "hover_wargate"]:
			var raw_gv: Variant = _guild_shader_mat.get_shader_parameter(p)
			var cur: float = float(raw_gv) if (raw_gv is float or raw_gv is int) else 0.0
			var tgt: float = 1.0 if (active_room == ROOM_GUILD and p == active_param) else 0.0
			if absf(cur - tgt) > 0.005:
				guild_changes.append([p, cur, tgt])
	if main_changes.is_empty() and guild_changes.is_empty():
		return
	_shader_hover_tw = create_tween().set_parallel(true)
	for entry in main_changes:
		var p_name: String = entry[0]
		_shader_hover_tw.tween_method(func(v: float) -> void:
			if _bg_shader_mat != null:
				_bg_shader_mat.set_shader_parameter(p_name, v),
			float(entry[1]), float(entry[2]), 0.18
		)
	for entry in guild_changes:
		var gp_name: String = entry[0]
		_shader_hover_tw.tween_method(func(v: float) -> void:
			if _guild_shader_mat != null:
				_guild_shader_mat.set_shader_parameter(gp_name, v),
			float(entry[1]), float(entry[2]), 0.18
		)

func _set_hover_station(id: String, hovered: bool) -> void:
	if hovered:
		if not _can_use_hub():
			return
		if _hover_station == id:
			return
		if _hover_station != "":
			_style_badge(_hover_station, false)
		_hover_station = id
		_style_badge(id, true)
		_tween_shader_hover(id)
		AudioManager.play("ui_hover", 0.05, -14.0)
		var st: Dictionary = STATIONS[id]
		var r: float = float(st["glow_radius"])
		var glow_pos: Vector2 = st["glow"]
		_hover_glow.position = glow_pos - Vector2(r, r)
		_hover_glow.size = Vector2(r * 2.0, r * 2.0)
		var gc: Color = st["glow_color"]
		if _hover_glow_tw != null and _hover_glow_tw.is_valid():
			_hover_glow_tw.kill()
		_hover_glow_tw = _hover_glow.create_tween()
		_hover_glow_tw.tween_property(_hover_glow, "modulate", Color(gc.r, gc.g, gc.b, 0.07), 0.16).from(Color(gc.r, gc.g, gc.b, _hover_glow.modulate.a))
		_tween_cabinet_outline(1.0 if id == "relic_vault" else 0.0)
	else:
		if _hover_station != id:
			return
		_hover_station = ""
		_style_badge(id, false)
		_tween_shader_hover("")
		_clear_hover_glow()
		_tween_cabinet_outline(0.0)

func _tween_cabinet_outline(target_v: float) -> void:
	if _cabinet_outline_mat == null:
		return
	if _cabinet_hover_tw != null and _cabinet_hover_tw.is_valid():
		_cabinet_hover_tw.kill()
	_cabinet_hover_tw = create_tween()
	_cabinet_hover_tw.tween_method(func(v: float) -> void:
		if _cabinet_outline_mat != null:
			_cabinet_outline_mat.set_shader_parameter("hover_strength", v),
		float(_cabinet_outline_mat.get_shader_parameter("hover_strength")), target_v, 0.15
	)

func _clear_hover() -> void:
	if _hover_station != "":
		_style_badge(_hover_station, false)
		_hover_station = ""
	_tween_shader_hover("")
	_clear_hover_glow()
	_tween_cabinet_outline(0.0)

func _clear_hover_glow() -> void:
	if _hover_glow == null or not is_instance_valid(_hover_glow):
		return
	if _hover_glow_tw != null and _hover_glow_tw.is_valid():
		_hover_glow_tw.kill()
	_hover_glow_tw = _hover_glow.create_tween()
	_hover_glow_tw.tween_property(_hover_glow, "modulate:a", 0.0, 0.18)

# ---------------------------------------------------------------------------
# Chrome (hub logo/settings, close-up back button, hints, toasts, bubbles)
# ---------------------------------------------------------------------------

func _build_chrome() -> void:
	_chrome_layer = Control.new()
	_chrome_layer.name = "HubHUD"
	_chrome_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chrome_layer.z_index = 106
	add_child(_chrome_layer)
	_chrome_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	_logo = TextureRect.new()
	_logo.texture = TEX_LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.position = Vector2(12.0, 6.0)
	_logo.size = Vector2(128.0, 72.0) if is_mob else Vector2(114.0, 64.0)
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chrome_layer.add_child(_logo)

	# Persistent Treasury & Forge Ember purse in the top-right HUD.
	_resource_pill = PanelContainer.new()
	_resource_pill.name = "TreasuryHUD"
	_resource_pill.anchor_left = 1.0
	_resource_pill.anchor_right = 1.0
	_resource_pill.offset_left = -542.0 if is_mob else -456.0
	_resource_pill.offset_right = -242.0 if is_mob else -194.0
	_resource_pill.offset_top = 8.0 if is_mob else 10.0
	_resource_pill.offset_bottom = 56.0 if is_mob else 52.0
	_resource_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var res_sb := StyleBoxTexture.new()
	res_sb.texture = TEX_RESOURCE_PLAQUE
	res_sb.texture_margin_left = 24.0
	res_sb.texture_margin_right = 24.0
	res_sb.texture_margin_top = 12.0
	res_sb.texture_margin_bottom = 12.0
	res_sb.content_margin_left = 18.0 if is_mob else 14.0
	res_sb.content_margin_right = 18.0 if is_mob else 14.0
	res_sb.content_margin_top = 6.0
	res_sb.content_margin_bottom = 6.0
	_resource_pill.add_theme_stylebox_override("panel", res_sb)
	_chrome_layer.add_child(_resource_pill)

	var res_row := HBoxContainer.new()
	res_row.alignment = BoxContainer.ALIGNMENT_CENTER
	res_row.add_theme_constant_override("separation", 10 if is_mob else 8)
	res_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resource_pill.add_child(res_row)

	var g_box := HBoxContainer.new()
	g_box.add_theme_constant_override("separation", 6 if is_mob else 5)
	g_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_row.add_child(g_box)

	var g_ico := TextureRect.new()
	g_ico.texture = TEX_COIN
	g_ico.custom_minimum_size = Vector2(28.0, 28.0) if is_mob else Vector2(23.0, 23.0)
	g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g_box.add_child(g_ico)

	_gold_hud_lbl = Label.new()
	_gold_hud_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_gold_hud_lbl.add_theme_font_size_override("font_size", 16 if is_mob else 12)
	_gold_hud_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_gold_hud_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	_gold_hud_lbl.add_theme_constant_override("outline_size", 3)
	_gold_hud_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_hud_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g_box.add_child(_gold_hud_lbl)

	var res_div := ColorRect.new()
	res_div.color = Color(0.78, 0.58, 0.24, 0.45)
	res_div.custom_minimum_size = Vector2(1.5, 22.0 if is_mob else 18.0)
	res_div.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	res_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_row.add_child(res_div)

	var e_box := HBoxContainer.new()
	e_box.add_theme_constant_override("separation", 6 if is_mob else 5)
	e_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_row.add_child(e_box)

	var e_ico := TextureRect.new()
	e_ico.texture = TEX_EMBER
	e_ico.custom_minimum_size = Vector2(28.0, 28.0) if is_mob else Vector2(23.0, 23.0)
	e_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	e_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	e_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	e_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e_box.add_child(e_ico)

	_ember_hud_lbl = Label.new()
	_ember_hud_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_ember_hud_lbl.add_theme_font_size_override("font_size", 16 if is_mob else 12)
	_ember_hud_lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.34))
	_ember_hud_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	_ember_hud_lbl.add_theme_constant_override("outline_size", 3)
	_ember_hud_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ember_hud_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e_box.add_child(_ember_hud_lbl)

	_refresh_resource_hud()
	if not GameConfig.profile_changed.is_connected(_refresh_resource_hud):
		GameConfig.profile_changed.connect(_refresh_resource_hud)

	# Royal Mailbox button placed neatly beside the Treasury purse in top-right HUD.
	var mb_sz := 48.0 if is_mob else 42.0
	_mailbox_btn = Button.new()
	_mailbox_btn.name = "MailboxButton"
	_mailbox_btn.text = ""
	_mailbox_btn.anchor_left = 1.0
	_mailbox_btn.anchor_right = 1.0
	_mailbox_btn.offset_left = (-550.0 - mb_sz) if is_mob else (-464.0 - mb_sz)
	_mailbox_btn.offset_right = -550.0 if is_mob else -464.0
	_mailbox_btn.offset_top = 8.0 if is_mob else 10.0
	_mailbox_btn.offset_bottom = (8.0 + mb_sz) if is_mob else (10.0 + mb_sz)
	_mailbox_btn.pivot_offset = Vector2(mb_sz * 0.5, mb_sz * 0.5)
	_mailbox_btn.tooltip_text = "Royal Mailbox — Read & Delete Notifications"
	UITheme.style_square_button(_mailbox_btn, 10)
	_chrome_layer.add_child(_mailbox_btn)

	var mb_ico := TextureRect.new()
	mb_ico.texture = TEX_MAILBOX_ICON
	mb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mb_ico.position = Vector2(6.0, 6.0)
	mb_ico.size = Vector2(mb_sz - 12.0, mb_sz - 12.0)
	mb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mb_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailbox_btn.add_child(mb_ico)

	_mailbox_badge = Panel.new()
	_mailbox_badge.position = Vector2(mb_sz - 16.0, -4.0)
	_mailbox_badge.size = Vector2(18.0, 18.0)
	_mailbox_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailbox_badge.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.76, 0.14, 0.16, 0.98), UITheme.GOLD_BORDER_BRIGHT, 1, 9))
	_mailbox_badge.visible = false
	_mailbox_btn.add_child(_mailbox_badge)

	_mailbox_badge_lbl = Label.new()
	_mailbox_badge_lbl.text = "1"
	_mailbox_badge_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mailbox_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mailbox_badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mailbox_badge_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_mailbox_badge_lbl.add_theme_font_size_override("font_size", 9)
	_mailbox_badge_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_mailbox_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mailbox_badge.add_child(_mailbox_badge_lbl)

	_mailbox_btn.mouse_entered.connect(func() -> void:
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _mailbox_btn.create_tween()
		tw.tween_property(_mailbox_btn, "scale", Vector2(1.07, 1.07), 0.12)
	)
	_mailbox_btn.mouse_exited.connect(func() -> void:
		var tw := _mailbox_btn.create_tween()
		tw.tween_property(_mailbox_btn, "scale", Vector2.ONE, 0.12)
	)
	_mailbox_btn.pressed.connect(func() -> void:
		AudioManager.play("ui_click", 0.05, -4.0)
		station_activated.emit("mailbox")
	)
	_refresh_mail_indicators()

	# Single clean arrow on the left side of Room 1 to enter the Guild Wing (Room 2)
	_left_room_arrow_btn = _build_left_room_arrow_button(is_mob)
	_chrome_layer.add_child(_left_room_arrow_btn)

	# Adventurer Profile / Dossier button in top-right HUD.
	_profile_btn = Button.new()
	_profile_btn.name = "ProfileButton"
	_profile_btn.text = ""
	_profile_btn.anchor_left = 1.0
	_profile_btn.anchor_right = 1.0
	_profile_btn.offset_left = -234.0 if is_mob else -188.0
	_profile_btn.offset_right = -72.0 if is_mob else -62.0
	_profile_btn.offset_top = 8.0 if is_mob else 10.0
	_profile_btn.offset_bottom = 56.0 if is_mob else 52.0
	_profile_btn.pivot_offset = Vector2(81.0, 24.0) if is_mob else Vector2(63.0, 21.0)
	_profile_btn.focus_mode = Control.FOCUS_NONE
	_profile_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_profile_btn.tooltip_text = "Adventurer Profile & Records"
	_profile_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for st_idx in 3:
		var prof_sb := StyleBoxTexture.new()
		prof_sb.texture = TEX_PROFILE_PLAQUE
		prof_sb.texture_margin_left = 18.0
		prof_sb.texture_margin_right = 18.0
		prof_sb.texture_margin_top = 12.0
		prof_sb.texture_margin_bottom = 12.0
		prof_sb.content_margin_left = 12.0
		prof_sb.content_margin_right = 12.0
		prof_sb.content_margin_top = 5.0
		prof_sb.content_margin_bottom = 5.0
		match st_idx:
			0:
				prof_sb.modulate_color = Color.WHITE
				_profile_btn.add_theme_stylebox_override("normal", prof_sb)
			1:
				prof_sb.modulate_color = Color(1.16, 1.12, 1.04)
				_profile_btn.add_theme_stylebox_override("hover", prof_sb)
			2:
				prof_sb.modulate_color = Color(0.88, 0.85, 0.82)
				_profile_btn.add_theme_stylebox_override("pressed", prof_sb)
	_profile_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var p_row := HBoxContainer.new()
	p_row.alignment = BoxContainer.ALIGNMENT_CENTER
	p_row.add_theme_constant_override("separation", 7 if is_mob else 6)
	p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_btn.add_child(p_row)
	p_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var p_frame := Panel.new()
	var pf_sz := 36.0 if is_mob else 30.0
	p_frame.custom_minimum_size = Vector2(pf_sz, pf_sz)
	p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.06, 0.035, 0.028, 0.96), UITheme.GOLD_BORDER_BRIGHT, 2, 6))
	p_row.add_child(p_frame)
	_profile_frame = p_frame

	var p_img := TextureRect.new()
	p_img.texture = TEX_PORTRAIT
	p_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_img.offset_left = 2.0
	p_img.offset_right = -2.0
	p_img.offset_top = 2.0
	p_img.offset_bottom = -2.0
	p_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_frame.add_child(p_img)
	_profile_img = p_img

	var p_lbl := Label.new()
	p_lbl.text = "PROFILE"
	p_lbl.clip_text = true
	p_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_lbl.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	p_lbl.add_theme_font_size_override("font_size", 14 if is_mob else 10)
	p_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	p_lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	p_lbl.add_theme_constant_override("outline_size", 3)
	p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_row.add_child(p_lbl)
	_profile_lbl = p_lbl

	_refresh_profile_hud()
	if not GameConfig.profile_changed.is_connected(_refresh_profile_hud):
		GameConfig.profile_changed.connect(_refresh_profile_hud)

	_profile_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _profile_btn.create_tween()
		tw.tween_property(_profile_btn, "scale", Vector2(1.05, 1.05), 0.12)
	)
	_profile_btn.mouse_exited.connect(func():
		var tw := _profile_btn.create_tween()
		tw.tween_property(_profile_btn, "scale", Vector2.ONE, 0.12)
	)
	_profile_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -4.0)
		station_activated.emit("profile")
	)
	_chrome_layer.add_child(_profile_btn)

	var set_sz := 54.0 if is_mob else 46.0
	_settings_btn = Button.new()
	_settings_btn.name = "SettingsButton"
	_settings_btn.text = ""
	_settings_btn.anchor_left = 1.0
	_settings_btn.anchor_right = 1.0
	_settings_btn.offset_left = -(set_sz + 8.0)
	_settings_btn.offset_right = -8.0
	_settings_btn.offset_top = 8.0
	_settings_btn.offset_bottom = 8.0 + set_sz
	_settings_btn.pivot_offset = Vector2(set_sz * 0.5, set_sz * 0.5)
	_settings_btn.focus_mode = Control.FOCUS_NONE
	_settings_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_settings_btn.tooltip_text = "Settings (Esc)"
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_settings_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var icon := TextureRect.new()
	icon.texture = TEX_SETTINGS_BTN
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2.ZERO
	icon.size = Vector2(set_sz, set_sz)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings_btn.add_child(icon)
	_settings_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _settings_btn.create_tween()
		tw.tween_property(_settings_btn, "scale", Vector2(1.08, 1.08), 0.12)
	)
	_settings_btn.mouse_exited.connect(func():
		var tw := _settings_btn.create_tween()
		tw.tween_property(_settings_btn, "scale", Vector2.ONE, 0.12)
	)
	_settings_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.05, -4.0)
		station_activated.emit("settings")
	)
	_chrome_layer.add_child(_settings_btn)


func _refresh_resource_hud() -> void:
	if _gold_hud_lbl != null and is_instance_valid(_gold_hud_lbl):
		_gold_hud_lbl.text = "%d G" % GameConfig.treasury_gold
	if _ember_hud_lbl != null and is_instance_valid(_ember_hud_lbl):
		_ember_hud_lbl.text = "%d" % GameConfig.forge_embers


func _refresh_profile_hud() -> void:
	if GameConfig == null:
		return
	if _profile_img != null and is_instance_valid(_profile_img):
		_profile_img.texture = GameConfig.get_profile_avatar_texture()
	var pname := GameConfig.get_profile_display_name()
	var ptitle := GameConfig.get_profile_display_title()
	var banner := GameConfig.get_profile_banner_spec()
	if _profile_frame != null and is_instance_valid(_profile_frame):
		_profile_frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(
			banner.get("bg", Color(0.06, 0.035, 0.028, 0.96)),
			banner.get("border", UITheme.GOLD_BORDER_BRIGHT),
			2, 6
		))
	if _profile_lbl != null and is_instance_valid(_profile_lbl):
		_profile_lbl.text = "PROFILE" if pname == GameConfig.DEFAULT_PROFILE_NAME else pname
		_profile_lbl.add_theme_color_override("font_color", banner.get("accent", UITheme.GOLD_TEXT))
	if _profile_btn != null and is_instance_valid(_profile_btn):
		_profile_btn.tooltip_text = "%s · %s (Click to open & customize Dossier)" % [pname, ptitle]


func _make_left_arrow_badge_tex(bright: bool) -> ImageTexture:
	var w := 28
	var h := 34
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outline := Color(0.08, 0.04, 0.02, 1.0)
	var wood_bg := Color(0.24, 0.13, 0.07, 0.96) if not bright else Color(0.32, 0.18, 0.10, 0.98)
	var gold_rim := Color(0.76, 0.56, 0.22, 1.0) if not bright else Color(0.98, 0.80, 0.36, 1.0)
	var chev_fill := Color(0.95, 0.80, 0.38, 1.0) if not bright else Color(1.0, 0.94, 0.62, 1.0)
	var chev_dark := Color(0.54, 0.36, 0.12, 1.0)

	# Medieval notched shield/tab pinned on the left edge
	for y in range(2, h - 2):
		var inset := 0
		if y <= 5:
			inset = 6 - y
		elif y >= h - 6:
			inset = y - (h - 7)
		for x in range(1, w - 2 - inset):
			var is_outer := (x == 1 or x == w - 3 - inset or y == 2 or y == h - 3)
			var is_rim := (x == 2 or x == w - 4 - inset or y == 3 or y == h - 4)
			if is_outer:
				img.set_pixel(x, y, outline)
			elif is_rim:
				img.set_pixel(x, y, gold_rim)
			else:
				img.set_pixel(x, y, wood_bg)

	# Crisp bold golden left-pointing double chevron inside the shield
	var cy := h / 2
	for dy in range(-7, 8):
		var ady := absi(dy)
		var tip_x := 6 + ady
		for dx in range(4):
			var px := tip_x + dx
			if px >= 4 and px < w - 5:
				img.set_pixel(px, cy + dy, chev_fill if dy <= 0 else chev_dark)
		var tip2_x := 13 + ady
		if tip2_x + 2 < w - 5:
			for dx in range(3):
				img.set_pixel(tip2_x + dx, cy + dy, chev_fill if dy <= 1 else chev_dark)
	return ImageTexture.create_from_image(img)


func _build_left_room_arrow_button(is_mob: bool) -> TextureButton:
	var b := TextureButton.new()
	b.name = "LeftGuildArrowBtn"
	var w := 52.0 if is_mob else 42.0
	var h := 62.0 if is_mob else 52.0
	b.texture_normal = _make_left_arrow_badge_tex(false)
	b.texture_hover = _make_left_arrow_badge_tex(true)
	b.texture_pressed = _make_left_arrow_badge_tex(false)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.anchor_left = 0.0
	b.anchor_right = 0.0
	b.anchor_top = 0.5
	b.anchor_bottom = 0.5
	b.offset_left = 6.0
	b.offset_right = 6.0 + w
	b.offset_top = -h * 0.5 - 6.0
	b.offset_bottom = h * 0.5 - 6.0
	b.pivot_offset = Vector2(w * 0.5, h * 0.5)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.tooltip_text = "Enter Guild Wing (Relic Vault, Rankings, Skins & Multiplayer)"

	var bob_tw := b.create_tween().set_loops()
	bob_tw.tween_property(b, "offset_left", 2.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tw.parallel().tween_property(b, "offset_right", 2.0 + w, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tw.tween_property(b, "offset_left", 7.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tw.parallel().tween_property(b, "offset_right", 7.0 + w, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	b.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2(1.10, 1.10), 0.12)
	)
	b.mouse_exited.connect(func():
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE, 0.12)
	)
	b.pressed.connect(func():
		if not _can_use_hub():
			return
		AudioManager.play("ui_click", 0.05, -4.0)
		switch_room(ROOM_GUILD)
	)
	return b

func _build_closeup_chrome() -> void:
	var is_mob_c := GameConfig != null and GameConfig.is_mobile_layout()
	var back_sz := 58.0 if is_mob_c else 48.0
	_back_btn = Button.new()
	_back_btn.name = "TavernBackButton"
	_back_btn.text = ""
	_back_btn.icon = UITheme.TEX_CLOSE_BTN
	_back_btn.expand_icon = true
	_back_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_back_btn.position = Vector2(10.0, 8.0)
	_back_btn.size = Vector2(back_sz, back_sz)
	_back_btn.pivot_offset = Vector2(back_sz * 0.5, back_sz * 0.5)
	_back_btn.focus_mode = Control.FOCUS_NONE
	_back_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_back_btn.tooltip_text = "Return to tavern (Esc)"
	_back_btn.visible = false
	_back_btn.modulate.a = 0.0
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		_back_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_back_btn.mouse_entered.connect(func():
		AudioManager.play("ui_hover", 0.05, -14.0)
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2(1.09, 1.09), 0.12)
	)
	_back_btn.mouse_exited.connect(func():
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2.ONE, 0.12)
	)
	_back_btn.button_down.connect(func():
		var tw := _back_btn.create_tween()
		tw.tween_property(_back_btn, "scale", Vector2(0.93, 0.93), 0.06)
	)
	_back_btn.pressed.connect(func():
		AudioManager.play("ui_click", 0.04, -4.0)
		back_requested.emit()
	)
	add_child(_back_btn)

	# Hint plaque shown in close-up views that have no interface panel.
	_hint_panel = PanelContainer.new()
	_hint_panel.visible = false
	_hint_panel.z_index = 55
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.032, 0.024, 0.92), UITheme.GOLD_BORDER, 2, 8, 12))
	add_child(_hint_panel)

	var hint_box := VBoxContainer.new()
	hint_box.add_theme_constant_override("separation", 3)
	hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(hint_box)

	_hint_title = Label.new()
	_hint_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_title.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_hint_title.add_theme_font_size_override("font_size", 17 if is_mob_c else 12)
	_hint_title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_hint_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_box.add_child(_hint_title)

	_hint_body = Label.new()
	_hint_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_body.add_theme_font_override("font", UITheme.FONT_BODY)
	_hint_body.add_theme_font_size_override("font_size", 15 if is_mob_c else 12)
	_hint_body.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_hint_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_box.add_child(_hint_body)

func _hide_hint() -> void:
	if _hint_panel == null or not is_instance_valid(_hint_panel):
		return
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	if _hint_panel.visible:
		_hint_tw = create_tween()
		_hint_tw.tween_property(_hint_panel, "modulate:a", 0.0, 0.14)
		_hint_tw.tween_callback(func():
			if is_instance_valid(_hint_panel):
				_hint_panel.visible = false
		)

func _tween_badges(target_a: float, dur: float, delay: float = 0.0) -> void:
	if _badges_tw != null and _badges_tw.is_valid():
		_badges_tw.kill()
	_badges_tw = create_tween()
	if delay > 0.0:
		_badges_tw.tween_interval(delay)
	_badges_tw.tween_property(_badges_layer, "modulate:a", target_a, dur).from(_badges_layer.modulate.a)

func _tween_hub_chrome(show_hub: bool) -> void:
	if _chrome_layer == null or not is_instance_valid(_chrome_layer):
		return
	if _chrome_tw != null and _chrome_tw.is_valid():
		_chrome_tw.kill()
	if show_hub:
		_chrome_layer.visible = true
	_chrome_tw = create_tween()
	_chrome_tw.tween_property(_chrome_layer, "modulate:a", 1.0 if show_hub else 0.0, 0.2)
	_chrome_tw.tween_callback(func():
		if is_instance_valid(_chrome_layer):
			_chrome_layer.visible = show_hub
	)

func _tween_back_button(show_btn: bool) -> void:
	if _back_btn == null or not is_instance_valid(_back_btn):
		return
	if _back_tw != null and _back_tw.is_valid():
		_back_tw.kill()
	if show_btn:
		_back_btn.visible = true
		_back_btn.modulate.a = 0.0
		_back_btn.scale = Vector2(0.82, 0.82)
		_back_tw = create_tween().set_parallel(true)
		_back_tw.tween_property(_back_btn, "modulate:a", 1.0, 0.18)
		_back_tw.tween_property(_back_btn, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_back_tw = create_tween().set_parallel(true)
		_back_tw.tween_property(_back_btn, "modulate:a", 0.0, 0.14)
		_back_tw.tween_property(_back_btn, "scale", Vector2(0.86, 0.86), 0.14)
		_back_tw.chain().tween_callback(func():
			if is_instance_valid(_back_btn):
				_back_btn.visible = false
		)

func _tween_shade(v: float) -> void:
	if _shade_overlay == null or not is_instance_valid(_shade_overlay):
		return
	if v > 0.01:
		_shade_overlay.visible = true
	var tw := _shade_overlay.create_tween()
	tw.tween_property(_shade_overlay, "modulate:a", v, 0.4)
	if v <= 0.01:
		tw.tween_callback(func():
			if is_instance_valid(_shade_overlay):
				_shade_overlay.visible = false
		)

func _build_feedback_popups() -> void:
	var is_mob_p := GameConfig != null and GameConfig.is_mobile_layout()
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.z_index = 126
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.position = Vector2(210.0, 468.0) if is_mob_p else Vector2(240.0, 472.0)
	_toast_panel.custom_minimum_size = Vector2(480.0, 38.0) if is_mob_p else Vector2(420.0, 32.0)
	var toast_sb := UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 2, 7, 8)
	_toast_panel.add_theme_stylebox_override("panel", toast_sb)
	add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_override("font", UITheme.FONT_BODY)
	_toast_label.add_theme_font_size_override("font_size", 15 if is_mob_p else 11)
	_toast_label.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast_label)

	_speech_panel = PanelContainer.new()
	_speech_panel.visible = false
	_speech_panel.z_index = 75
	_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var speech_sb := UITheme.make_box_sb(Color(0.95, 0.89, 0.74, 0.96), UITheme.GOLD_BORDER, 1, 6, 6)
	_speech_panel.add_theme_stylebox_override("panel", speech_sb)
	add_child(_speech_panel)

	_speech_label = Label.new()
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.add_theme_font_override("font", UITheme.FONT_BODY)
	_speech_label.add_theme_font_size_override("font_size", 11 if is_mob_p else 9)
	_speech_label.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	_speech_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech_panel.add_child(_speech_label)

	# "NOT ME!" pop that flies up from the merchant's head during his denial.
	_merchant_pop = Label.new()
	_merchant_pop.text = "NOT ME!"
	_merchant_pop.position = Vector2.ZERO
	_merchant_pop.size = Vector2(210.0, 32.0) if is_mob_p else Vector2(180.0, 28.0)
	_merchant_pop.pivot_offset = _merchant_pop.size * 0.5
	_merchant_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_merchant_pop.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_merchant_pop.add_theme_font_override("font", UITheme.FONT_DISPLAY)
	_merchant_pop.add_theme_font_size_override("font_size", 19 if is_mob_p else 16)
	_merchant_pop.add_theme_color_override("font_color", Color(1.0, 0.93, 0.62))
	_merchant_pop.add_theme_color_override("font_outline_color", Color(0.10, 0.03, 0.18))
	_merchant_pop.add_theme_constant_override("outline_size", 6)
	_merchant_pop.modulate.a = 0.0
	_merchant_pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merchant_pop.z_index = 80
	add_child(_merchant_pop)

func _show_merchant_pop(text: String) -> void:
	if _merchant_pop == null or not is_instance_valid(_merchant_pop):
		return
	if _merchant_pop_tw != null and _merchant_pop_tw.is_valid():
		_merchant_pop_tw.kill()
	_merchant_pop.text = text
	_merchant_pop.modulate.a = 0.0
	_merchant_pop.scale = Vector2(0.6, 0.6)
	_merchant_pop_rise = 0.0
	_merchant_pop_a = 0.0
	_merchant_pop.position = _screen_of(MERCHANT_HEAD_WORLD) - Vector2(_merchant_pop.size.x * 0.5, 44.0)
	_merchant_pop_tw = _merchant_pop.create_tween()
	_merchant_pop_tw.set_parallel(true)
	_merchant_pop_tw.tween_method(func(v: float) -> void:
		_merchant_pop_a = v
		if is_instance_valid(_merchant_pop):
			_merchant_pop.modulate.a = v
	, 0.0, 1.0, 0.10)
	_merchant_pop_tw.tween_property(_merchant_pop, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_merchant_pop_tw.tween_method(func(v: float) -> void:
		_merchant_pop_rise = v
	, 0.0, 16.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_merchant_pop_tw.chain().tween_interval(0.62)
	_merchant_pop_tw.chain().tween_method(func(v: float) -> void:
		_merchant_pop_a = v
		if is_instance_valid(_merchant_pop):
			_merchant_pop.modulate.a = v
	, 1.0, 0.0, 0.24)

func _show_speech_bubble(world_anchor: Vector2, text: String) -> void:
	if _speech_panel == null or _speech_label == null:
		return
	var sf := _speech_label.get_theme_font("font")
	var sfs := _speech_label.get_theme_font_size("font_size")
	var max_text_w: float = 210.0 if sfs >= 11 else 178.0
	var single_w: float = sf.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x + 4.0 if sf != null else 150.0
	var sw: float = clampf(single_w, 68.0, max_text_w)
	var text_sz: Vector2 = sf.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, sw, sfs) if sf != null else Vector2(sw, 22.0)
	var text_h: float = maxf(14.0, ceilf(text_sz.y) + 2.0)
	_speech_label.custom_minimum_size = Vector2(sw, text_h)
	_speech_label.size = Vector2(sw, text_h)
	_speech_label.text = text
	_speech_panel.visible = true
	_speech_panel.custom_minimum_size = Vector2(sw + 14.0, text_h + 12.0)
	_speech_panel.size = _speech_panel.custom_minimum_size
	var vp := _vp_size()
	var sp := _screen_of(world_anchor)
	var px: float = clampf(sp.x - _speech_panel.size.x * 0.5, 12.0, maxf(12.0, vp.x - _speech_panel.size.x - 12.0))
	var py: float = clampf(sp.y - _speech_panel.size.y, 12.0, maxf(12.0, vp.y - _speech_panel.size.y - 12.0))
	_speech_panel.position = Vector2(px, py)
	_speech_panel.modulate.a = 0.0
	if _speech_tween != null and _speech_tween.is_valid():
		_speech_tween.kill()
	_speech_tween = create_tween()
	_speech_tween.tween_property(_speech_panel, "modulate:a", 1.0, 0.14)
	_speech_tween.tween_interval(2.0)
	_speech_tween.tween_property(_speech_panel, "modulate:a", 0.0, 0.25)
	_speech_tween.tween_callback(func():
		if is_instance_valid(_speech_panel):
			_speech_panel.visible = false
	)
