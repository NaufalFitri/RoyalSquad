# res://scripts/ui/CombatHUD.gd
extends CanvasLayer

const BASE_DRAW_COST := 120
const BASE_DRAW_COST_PER_WAVE := 15
const DRAW_COST_GROWTH := 1.68
const MAX_HAND_SIZE := 5
const ARENA_DROP_Y_LIMIT := 388.0

func _get_wave_base_draw_cost(wave_num: int) -> int:
	return BASE_DRAW_COST + mini(maxi(0, wave_num - 1), 24) * BASE_DRAW_COST_PER_WAVE

func _get_discounted_draw_cost(raw_base: int) -> int:
	var discount: float = _get_total_draw_discount()
	return maxi(30, int(round(float(raw_base) * (1.0 - discount) / 5.0)) * 5)

const TEX_PANEL := preload("res://assets/sprites/ui/ui_panel_9patch.png")
const CARD_TEX_DIR := "res://assets/sprites/cards/RoyalSquad_pixel/native_64x96/"
const CARD_SUIT_PREFIX := {
	CardData.Suit.SPADE: "wyvern",
	CardData.Suit.HEART: "phoenix",
	CardData.Suit.CLUB: "golem",
	CardData.Suit.DIAMOND: "elf",
}
const CARD_RANK_SUFFIX := {
	11: "jack",
	12: "queen",
	13: "king",
	14: "ace",
}
const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const TEX_SHOP_BUTTON := preload("res://assets/sprites/shop/shop_buttonV2.png")
const TEX_CODEX_BUTTON := preload("res://assets/sprites/HUD/codex_button_hd.png")
const TEX_SETTINGS_BUTTON := preload("res://assets/sprites/HUD/settings_button_hd.png")
const TEX_DRAW_CARD := preload("res://assets/sprites/HUD/HUD_deck.png")
const TEX_FUSE_BUTTON := preload("res://assets/sprites/HUD/fuse_button.png")
const TEX_SELL_CARD := preload("res://assets/sprites/HUD/sell_card.png")
const TEX_SCROLL := preload("res://assets/sprites/HUD/scroll.png")
const SCROLL_UNROLL_DIR := "res://assets/sprites/HUD/paper/scroll_unroll/frames"
const SCROLL_ROLLUP_DIR := "res://assets/sprites/HUD/paper/scroll_roll_up/frames"
const TEX_TABLE := preload("res://assets/sprites/HUD/table.png")
const TEX_HUD_MERGE := preload("res://assets/sprites/HUD/HUD_merge.png")
const TEX_HUD_SELL := preload("res://assets/sprites/HUD/HUD_sell.png")
const TEX_HUD_DECK := preload("res://assets/sprites/HUD/HUD_card.png")
const TEX_HUD_CARD := preload("res://assets/sprites/HUD/HUD_card.png")
const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const TEX_HUD_FRAME := preload("res://assets/sprites/shop/HUD.png")
const TEX_CLOSE_MEDAL := UITheme.TEX_CLOSE_BTN
const FONT_HUD := UITheme.FONT_DISPLAY
const FONT_BODY := UITheme.FONT_BODY
const TEX_BORDER_DECK_PLAQUE := preload("res://assets/sprites/ui/ui_nb_plaque_wide.png")
const TEX_BORDER_SELECT_PANEL := preload("res://assets/sprites/ui/ui_nb_unit_modes_panel.png")
const TEX_BORDER_INSPECT_SLOT := preload("res://assets/sprites/ui/ui_nb_inspect_slot.png")
const TEX_NB_UNIT_MODES_BTN := preload("res://assets/sprites/ui/ui_nb_unit_modes_btn.png")
const TEX_NB_GATE_BTN_LEFT := preload("res://assets/sprites/ui/ui_nb_gate_btn_left.png")
const TEX_NB_GATE_BTN_RIGHT := preload("res://assets/sprites/ui/ui_nb_gate_btn_right.png")
const TEX_ENEMY_GATE_FLAG := preload("res://assets/sprites/ui/enemy_gate_flag.png")
const TEX_NB_BUFF_MODAL := preload("res://assets/sprites/ui/ui_nb_buff_modal.png")
const TEX_NB_BUFF_CARD := preload("res://assets/sprites/ui/ui_nb_buff_card.png")
const TEX_NB_BUFF_PILL := preload("res://assets/sprites/ui/ui_nb_buff_pill.png")
const TEX_NB_SPEED_BTN := preload("res://assets/sprites/ui/ui_nb_speed_btn.png")
const TEX_NB_HAND_BAR := preload("res://assets/sprites/ui/ui_nb_hand_bar.png")
const TEX_NB_SHOWCASE_FRAME := preload("res://assets/sprites/ui/ui_nb_showcase_frame.png")
const TEX_NB_CARDLET_FRAME := preload("res://assets/sprites/ui/ui_nb_cardlet_frame.png")
const TEX_STAMINA_LIGHTNING := preload("res://assets/sprites/ui/stamina_lightning.png")
const TEX_CASTLE_HEALTH_ICON := preload("res://assets/sprites/ui/castle_health_icon.png")

const HUD_WAVE_TYPE_RECT := Rect2(89, 41, 115, 24)
const HUD_ENEMY_FEED_RECT := Rect2(759, 41, 111, 24)
const HUD_WAVE_RECT := Rect2(252, 41, 151, 24)
const HUD_GOLD_RECT := Rect2(562, 41, 147, 24)
const HUD_BOARD_RECT := Rect2(252, 41, 151, 24)
const HUD_STAMINA_RECT := Rect2(562, 41, 147, 24)
const HUD_START_RECT := Rect2(427, 4, 108, 114)
const HUD_SHOP_RECT := Rect2(0, 128, 84, 72)
const HUD_CODEX_RECT := Rect2(876, 128, 84, 72)
const HUD_SETTINGS_RECT := Rect2(910, 3, 44, 44)

const TABLE_SCREEN_X := 131.7
const TABLE_SCREEN_W := 695.9
const TABLE_SCREEN_BOTTOM := 540.0

const TABLE_NATIVE := Vector2(1344.0, 756.0)
const TABLE_CARD_QUAD := [Vector2(167, 567), Vector2(252, 567), Vector2(214, 635), Vector2(120, 635)]
const TABLE_MERGE_QUAD := [Vector2(949, 561), Vector2(1028, 561), Vector2(1069, 639), Vector2(976, 643)]
const TABLE_SELL_QUAD := [Vector2(1076, 556), Vector2(1177, 557), Vector2(1234, 640), Vector2(1122, 642)]
const DECK_SRC_QUAD := [Vector2(106, 64), Vector2(322, 69), Vector2(250, 290), Vector2(5, 283)]
const SELL_IDLE_MOD := Color(1.0, 1.0, 1.0, 0.0)
const SELL_HOVER_MOD := Color(1.7, 0.2, 0.15, 0.6)
const MERGE_LIT_COLOR := Color(1.0, 0.82, 0.3, 0.32)
const MERGE_HOVER_COLOR := Color(1.0, 0.92, 0.5, 0.6)
const QUAD_SHADER_CODE := """
shader_type canvas_item;

uniform vec3 h0;
uniform vec3 h1;
uniform vec3 h2;
uniform vec2 node_size;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec2 px = UV * node_size;
	vec3 q = px.x * h0 + px.y * h1 + h2;
	if (q.z <= 0.0001) {
		discard;
	}
	vec2 st = q.xy / q.z;
	if (st.x < 0.0 || st.x > 1.0 || st.y < 0.0 || st.y > 1.0) {
		discard;
	}
	COLOR = texture(TEXTURE, st) * v_mod;
}
"""
const ShopPanelScript := preload("res://scripts/ui/ShopPanel.gd")
const CodexPanelScript := preload("res://scripts/ui/CodexPanel.gd")
const SettingsPanelScript := preload("res://scripts/ui/SettingsPanel.gd")
const LeaderboardSidebarScript := preload("res://scripts/ui/LeaderboardSidebar.gd")
const BookmarkFlagBgScript := preload("res://scripts/ui/BookmarkFlagBg.gd")
const RelicCatalogScript := preload("res://scripts/data/RelicCatalog.gd")

const SUIT_INFO := {
	CardData.Suit.SPADE: { "role": "Assassin", "skill": "Shadow Blink" },
	CardData.Suit.HEART: { "role": "Medic", "skill": "Solar Pulse" },
	CardData.Suit.CLUB: { "role": "Bruiser", "skill": "Seismic Slam" },
	CardData.Suit.DIAMOND: { "role": "Marksman", "skill": "Piercing Volley" },
}

var inspector_panel: Control
var _inspector_dim: ColorRect
var inspector_image: TextureRect
var inspector_title: Label
var inspector_stats: Label
var _selected_slot: int = -1

var _gallery_drag_slot: int = -1
var _gallery_drag_origin: Vector2 = Vector2.ZERO
var _gallery_did_drag: bool = false
var _inspector_tween: Tween
var _fx_tex_cache: Dictionary = {}
var _orb_pulse_t: float = 0.0
var minimap: Control
var minimap_bg: TextureRect
var _minimap_dots: Control
var _minimap_timer: float = 0.0
var _last_prep_timer_key: String = ""

var active_relic_ids: Array[String] = []
var active_passive_relic_ids: Array[String] = []
var pending_relic_drops: Array[Dictionary] = []
var _spyglass_used_this_wave: bool = false
var _mulligan_used_this_wave: bool = false
var _courier_last_wave_given: int = 1
var _bastion_chalice_charges: int = 2
var _cataclysm_seal_used: bool = false
var _aegis_used_this_wave: bool = false
var _chronos_used_this_wave: bool = false
var _mirror_used: bool = false
var _sun_joker_claimed: bool = false
var _relic_fx_toast: PanelContainer
var _relic_fx_icon: TextureRect
var _relic_fx_lbl: Label
var _relic_fx_tween: Tween
var _run_ended_and_consumed: bool = false
var _active_relic_panel: PanelContainer
var _active_relic_toggle_btn: Button
var _active_relic_toggle_lbl: Label
var _relic_panel_collapsed: bool = false
var _active_relic_shown_count: int = 0
var _active_relic_bar: GridContainer
var _active_relic_hdr: Label
var _active_passive_hdr: Label
var _relic_info_card: PanelContainer
var _relic_info_rid: String = ""
var _relic_info_hover_slot: Control = null
var _shop_orb_glow_ring: Panel
var _shop_orb_glow_tw: Tween
var _espresso_regen_active: bool = false
var _tutorial_root: Control
var _tutorial_backdrop: ColorRect
var _tutorial_panel: PanelContainer
var _tutorial_ring: Panel
var _tutorial_step_lbl: Label
var _tutorial_title_lbl: Label
var _tutorial_body_lbl: Label
var _tutorial_next_btn: Button
var _tutorial_idx: int = -1
var _tutorial_shown_this_run: bool = false
var _spyglass_btn: Button
var _mulligan_btn: Button
var _relic_prep_modal: Control
var _victory_parchment: Control
var _victory_play_btn: Button
var _victory_menu_btn: Button
var _reward_section: PanelContainer
var _reward_source_lbl: Label
var _reward_icon: TextureRect
var _reward_name_lbl: Label
var _reward_rarity_lbl: Label
var _reward_desc_lbl: Label
var _reward_keep_btn: Button
var _reward_decline_btn: Button
var _reward_status_lbl: Label
var _reward_index: int = 0
var _reward_resolved_indices: Dictionary = {}
const TEX_MINIMAP := preload("res://assets/sprites/map/arena_map_minimap.png")
const ARENA_WORLD := Rect2(20.0, 68.0, 920.0, 404.0)

class _MinimapDotsLayer extends Control:
	var unit_pts: PackedVector2Array = PackedVector2Array()
	var enemy_pts: PackedVector2Array = PackedVector2Array()
	var gate_markers: Array[Dictionary] = []
	var cam_box: Rect2 = Rect2()
	var castle_box: Rect2 = Rect2()
	var is_castle_mode: bool = false

	func _draw() -> void:
		if is_castle_mode:
			if castle_box.size.x > 1.0:
				draw_rect(castle_box.grow(2.0), Color(0.14, 0.38, 0.56, 0.72), true)
				draw_rect(castle_box, Color(0.62, 0.60, 0.58, 0.95), true)
				draw_rect(castle_box, Color(0.95, 0.80, 0.36, 0.9), false, 1.0)
			for gm in gate_markers:
				var gp: Vector2 = gm.get("pos", Vector2.ZERO)
				var is_active: bool = bool(gm.get("active", false))
				var is_attacked: bool = bool(gm.get("attacked", false))
				var is_threat: bool = bool(gm.get("threatened", false))
				var col := Color(0.98, 0.25, 0.24) if is_attacked else (Color(1.0, 0.72, 0.24) if is_threat else Color(0.48, 0.88, 0.54))
				var sz := 4.4 if (is_active or is_attacked) else 3.4
				draw_rect(Rect2(gp - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), col)
				if is_active:
					draw_rect(Rect2(gp - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color(1.0, 0.96, 0.68), false, 1.0)
			if cam_box.size.x > 1.0:
				draw_rect(cam_box, Color(1.0, 1.0, 1.0, 0.58), false, 1.0)
		for p in unit_pts:
			draw_rect(Rect2(p - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color(0.3, 0.7, 1.0))
		for p in enemy_pts:
			draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color(1.0, 0.3, 0.3))

var _castle_hp_panel: PanelContainer = null
var _castle_hp_icon: TextureRect = null
var _castle_hp_fill: ColorRect = null
var _castle_hp_lbl: Label = null
var _last_layout_vp: Vector2 = Vector2.ZERO
var _side_gate_left_btn: Button = null
var _side_gate_right_btn: Button = null
var _side_left_label: Label = null
var _side_right_label: Label = null
var _side_left_alert: Label = null
var _side_right_alert: Label = null
var _side_left_enemy_flags: Array[TextureButton] = []
var _side_right_enemy_flags: Array[TextureButton] = []
var _torch_flame_rect: ColorRect = null
var _torch_halo_rect: ColorRect = null
var _torch_flame_mat: ShaderMaterial = null
var _torch_halo_mat: ShaderMaterial = null
var _enemy_flag_fade_tween: Tween = null
var _last_flag_xform: Transform2D = Transform2D()
var _threatened_gate_ids: Array[String] = []
var _threatened_branches: Dictionary = {}
var _low_hp_vignette: ColorRect
var discovered_cards: Array = []
var auto_start_enabled: bool = false
var prep_timer_seconds: float = 30.0
var prep_countdown: float = 0.0
var _prep_timer_active: bool = false
var _prep_timer_pill: Panel
var prep_timer_label: Label
var wave_banner: Label
var wave_banner_tween: Tween
var victory_overlay: Control
var _victory_panel: Panel
var _victory_panel_sb: StyleBoxFlat
var _victory_title: Label
var _victory_subtitle: Label

@export var board_manager: ArenaBoardManager
@export var wave_spawner: WaveSpawner

@onready var wave_label: Label = $TopBar/WaveLabel
@onready var chips_label: Label = $TopBar/ChipsLabel
@onready var hand_status_label: Label = $TopBar/HandStatusLabel
@onready var draw_button: Button = $BottomBar/DrawButton
@onready var hand_container: Control = $BottomBar/HandContainer
@onready var fusion_button: Button = $BottomBar/FusionButton
const CARD_BORDER_SHADER := preload("res://shaders/card_border_outline.gdshader")

const GAME_SPEED_LEVELS: Array[float] = [1.0, 2.0, 3.0, 4.0]
var speed_button: Control = null
var _speed_dec_btn: Button = null
var _speed_inc_btn: Button = null
var _speed_val_lbl: Label = null
var _speed_index: int = 0
var start_wave_button: Button
var sell_zone_panel: TextureRect
var shop_button: Button
var shop_panel: Control
var codex_button: Button
var codex_panel: Control
var settings_button: Button
var settings_panel: Control
var leaderboard_sidebar: Control = null
var codex_stats := {
	"waves_cleared": 0,
	"units_summoned": 0,
	"fusions": 0,
	"cards_drawn": 0,
	"cards_sold": 0,
	"gold_peak": 0,
	"best_hand": "No Hand",
	"best_hand_type": -1,
	"hand_counts": {},
}

var deck: Array[CardData] = []
var hand: Array[CardData] = []
var card_nodes: Array[Control] = []

var current_draw_cost: int = BASE_DRAW_COST
var current_hand_result: Dictionary = {"hand_type": PokerEvaluator.HandType.NONE, "name": "No Hand", "slot_indices": [], "combo_suits": []}
var is_selecting_hand_fusion: bool = false
var is_prep_phase: bool = true

const CARD_PREVIEW_HOLD_SEC: float = 0.28
const CARD_FULL_INSPECT_HOLD_SEC: float = 0.72
const CARD_DOUBLE_TAP_MS: int = 340
const MERGE_HOLD_CHAIN_SEC: float = 0.38
const MERGE_CHAIN_DELAY_SEC: float = 0.58

var _drag_swap_slot: int = -1
var _hovered_idx: int = -1
var _dragging_idx: int = -1
var _drag_offset: Vector2 = Vector2.ZERO
var _error_toast_lbl: Label = null
var _error_toast_tween: Tween = null
var _drag_start_pos: Vector2 = Vector2.ZERO
var _did_drag_move: bool = false
var _card_hold_idx: int = -1
var _card_hold_press_msec: int = 0
var _card_hold_triggered: bool = false
var _card_hold_ready: bool = false
var _card_hold_preview_shown: bool = false
var _selected_deploy_card_idx: int = -1
var _mob_last_tap_idx: int = -1
var _mob_last_tap_msec: int = 0
var _best_anchor_idx: int = -1
var _merge_btn_held: bool = false
var _merge_hold_press_msec: int = 0
var _merge_chain_active: bool = false
var _merge_chain_next_msec: int = 0
var _merge_chain_did_merge: bool = false
var _suppress_next_fusion_click: bool = false
var _mobile_card_preview: PanelContainer = null
var _mobile_preview_icon: TextureRect = null
var _mobile_preview_title: Label = null
var _mobile_preview_sub: Label = null
var _mobile_preview_stats: Label = null
var _mobile_preview_skill: Label = null
var _mobile_preview_charge: ColorRect = null
var _mobile_preview_hint: Label = null
var _evo_showcase_panel: PanelContainer = null
var _evo_showcase_icon: TextureRect = null
var _evo_showcase_tier: Label = null
var _evo_showcase_name: Label = null
var _evo_showcase_meta: Label = null
var _evo_showcase_close_btn: Button = null
var _evo_showcase_tween: Tween = null
var _evo_showcase_closing: bool = false
var _cam_lock_pill: Button = null

var stamina_bar: ProgressBar
var stamina_label: Label
var _stamina_icon: TextureRect = null
var _stamina_energy_fx: ColorRect = null
var _stamina_energy_mat: ShaderMaterial = null

const ENERGY_BAR_SHADER_CODE := """
shader_type canvas_item;

uniform float fill_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float time_sec = 0.0;

void fragment() {
	float segs = 10.0;
	float skewed_x = UV.x;
	float cell_f = fract(skewed_x * segs);
	float is_divider = step(cell_f, 0.09) + step(0.96, cell_f);
	float is_border = step(UV.y, 0.09) + step(0.91, UV.y) + step(UV.x, 0.015) + step(0.985, UV.x);

	vec3 empty_bg = vec3(0.09, 0.07, 0.06);
	vec3 empty_cell = mix(empty_bg, vec3(0.14, 0.11, 0.09), smoothstep(0.15, 0.5, UV.y) * (1.0 - is_divider));

	// Core color shifts cleanly from electric gold -> amber orange -> critical red
	vec3 hi_col = vec3(1.0, 0.96, 0.62);
	vec3 mid_col = vec3(1.0, 0.78, 0.16);
	vec3 low_col = vec3(0.84, 0.44, 0.06);
	if (fill_ratio <= 0.25) {
		hi_col = vec3(1.0, 0.58, 0.46);
		mid_col = vec3(0.96, 0.24, 0.20);
		low_col = vec3(0.56, 0.08, 0.08);
	} else if (fill_ratio <= 0.50) {
		hi_col = vec3(1.0, 0.84, 0.48);
		mid_col = vec3(0.98, 0.56, 0.14);
		low_col = vec3(0.70, 0.28, 0.06);
	}

	float v_grad = UV.y;
	vec3 core = mix(hi_col, mid_col, smoothstep(0.12, 0.48, v_grad));
	core = mix(core, low_col, smoothstep(0.52, 0.92, v_grad));
	// Top glossy highlight strip inside each energy cell
	float spec = (1.0 - step(0.28, UV.y)) * smoothstep(0.10, 0.22, UV.y) * 0.32;
	// Flowing charge pulse across active cells (driven by unscaled UI time_sec)
	float wave = pow(sin(UV.x * 14.0 - time_sec * 4.2) * 0.5 + 0.5, 3.0) * 0.24;
	core += vec3(spec + wave);

	float filled = 1.0 - step(fill_ratio, UV.x);
	vec3 cell_col = mix(empty_cell, core, filled);
	// Darken cell notches slightly and draw dark energy bar border
	cell_col = mix(cell_col, vec3(0.05, 0.03, 0.02), clamp(is_divider, 0.0, 1.0) * 0.72);
	cell_col = mix(cell_col, vec3(0.03, 0.02, 0.02), clamp(is_border, 0.0, 1.0));
	COLOR = vec4(cell_col, 1.0);
}
"""

var draw_stack: Control
var draw_layers: Array[TextureRect] = []
var deck_count_label: Label
var _deck_anim_tween: Tween
var _shuffling: bool = false
var _deck_draw_count: int = 0
var _pending_draws: int = 0
var _shuffle_on_table_in: bool = false
var _needs_initial_hand_deal: bool = false
var _initial_deal_running: bool = false
var _in_flight_deals: Array[Dictionary] = []
const CARD_COMBO_SHEEN_SHADER := """
shader_type canvas_item;

varying vec4 v_mod;

uniform float sheen_strength : hint_range(0.0, 2.0) = 0.0;
uniform float sheen_speed : hint_range(0.1, 3.0) = 0.68;
uniform float phase_offset : hint_range(0.0, 6.28) = 0.0;
uniform float time_sec = 0.0;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec4 col = tex * v_mod;
	if (sheen_strength > 0.01 && tex.a > 0.05) {
		float sweep = fract(time_sec * sheen_speed + phase_offset) * 1.95 - 0.35;
		float coord = UV.y * 0.86 + UV.x * 0.32;
		float d = abs(coord - sweep);
		float core = exp(-pow(d / 0.048, 2.0));
		float halo = smoothstep(0.15, 0.0, d);
		float gleam = (core * 0.72 + halo * 0.24) * sheen_strength;
		col.rgb += vec3(1.0, 0.99, 0.94) * gleam * v_mod.a;
	}
	COLOR = col;
}
"""

var _card_mat: ShaderMaterial
var _combo_sheen_shader: Shader = null
var _card_box_size: Vector2 = Vector2.ZERO
var _shuffle_cards: Array[TextureRect] = []

var prep_gallery: Control
var gallery_slots: Array[PanelContainer] = []
const GALLERY_SLOT_COUNT := 5

var table_rect: TextureRect
var table_tween: Tween
var merge_hover: TextureRect
var _quad_shader: Shader
var _white_tex: ImageTexture

var hud_frame: Control
var _orb_dim: ColorRect
var _orb_fx_rect: ColorRect = null
var _orb_fx_mat: ShaderMaterial = null
var _orb_hover_amt: float = 0.0
var _orb_click_amt: float = 0.0
var _orb_click_elapsed: float = 1.0
var _orb_hover_tween: Tween = null
var _orb_pulse_scale: float = 1.0
var _table_offset: Vector2 = Vector2.ZERO
var _table_home: Vector2 = Vector2.ZERO
var _draw_home: Vector2 = Vector2.ZERO
var _fusion_home: Vector2 = Vector2.ZERO
var _sell_home: Vector2 = Vector2.ZERO
var _burn_frames: Array[Texture2D] = []
var _cast_frames: Array[Texture2D] = []
var _card_flip_frames: Array[Texture2D] = []
var _level_up_frames: Array[Texture2D] = []
var _scroll_unroll_frames: Array[Texture2D] = []
var _scroll_rollup_frames: Array[Texture2D] = []
var _inspector_scroll_tex: TextureRect = null
var _inspector_content: VBoxContainer = null
var _inspector_scroll_tween: Tween = null
var _inspector_blank_tex: Texture2D = null
var _inspector_closing: bool = false
var _last_inspector_select_ms: int = -1000
const PLACED_CARD_FX_SIZE := Vector2(30.0, 44.0)
var _unit_recall_preview: TextureRect = null
var _unit_recall_out_of_zone: bool = false
var _unit_recall_flip_tw: Tween = null
var _inspected_card: CardData = null
var _inspect_slot_card: CardData = null
var _inspect_slot_source: int = -1
var _inspect_source_pos: Vector2 = Vector2.ZERO
var _inspect_drag_active: bool = false
var _inspect_drag_moved: bool = false
var _inspect_drag_preview: TextureRect = null
var _inspect_drag_start: Vector2 = Vector2.ZERO
var _inspect_drag_swap_slot: int = -1
var _inspector_exclude_btn: Button = null
var _inspect_drop_slot: PanelContainer = null
var _inspect_slot_thumb: TextureRect = null
var _inspect_slot_lbl: Label = null
var _inspect_slot_hovered: bool = false
var _deck_badge_panel: PanelContainer = null
var _merge_combo_outline: Panel = null
var _unit_drag_hover_hand_idx: int = -1

var _dragging_prev_x: float = 0.0
var _tactical_map_scroll: Control = null
var _tactical_scroll_tex: TextureRect = null
var _tactical_scroll_content: Control = null
var _tactical_scroll_tween: Tween = null
var _tactical_scroll_closing: bool = false
var _atk_mode_btn: Button = null
var _def_mode_btn: Button = null
var _order_mode_btn: Button = null
var _order_clear_btn: Button = null
var _stay_mode_btn: Button = null
var _tactics_status_lbl: Label = null
var _active_tactical_tool: String = ""
var _order_unit_slot: int = -1 # -1 = selected units (or all if none), >=0 = specific unit slot
var _inspector_skill_box: PanelContainer = null
var _inspector_skill_icon: TextureRect = null
var _inspector_skill_name: Label = null
var _inspector_skill_desc: Label = null
var _inspector_combo_scroll: ScrollContainer = null
var _inspector_combo_list_lbl: Label = null
var _hand_status_panel: PanelContainer = null
var _stamina_panel: PanelContainer = null
var _stamina_home: Vector2 = Vector2(376.0, 332.0)
var _speed_home: Vector2 = Vector2(656.0, 365.0)
var _speed_down_pos: Vector2 = Vector2(702.0, 434.0)
var _hand_home: Vector2 = Vector2(300.0, 368.0)
var _hand_status_home: Vector2 = Vector2(320.0, 480.0)
var _merge_banner: Control = null
var _merge_banner_title: Label = null
var _merge_banner_sub: Label = null
var _merge_banner_tween: Tween = null
var _rmb_press_pos: Vector2 = Vector2.ZERO
var _boss_buff_overlay: Control = null
var _boss_buff_cards_row: HBoxContainer = null
var _boss_buff_title: Label = null
var wave_type_label: Label = null
var enemy_feed_label: Label = null
var _run_buffs_bar: HBoxContainer = null
var _last_inspector_stats_key: String = ""
var _fusion_confirm_overlay: Control = null
var _fusion_confirm_frame: Panel = null
var _fusion_confirm_headline: Label = null
var _fusion_confirm_detail: Label = null
var _fusion_confirm_compare: Label = null
var _fusion_confirm_cb: Callable = Callable()

const HAND_RANK_NAMES := {
	PokerEvaluator.HandType.NONE: "Base Card",
	PokerEvaluator.HandType.PAIR: "Pair",
	PokerEvaluator.HandType.TWO_PAIR: "Two Pair",
	PokerEvaluator.HandType.THREE_OF_A_KIND: "Three of a Kind",
	PokerEvaluator.HandType.STRAIGHT: "Straight",
	PokerEvaluator.HandType.FLUSH: "Flush",
	PokerEvaluator.HandType.FULL_HOUSE: "Full House",
	PokerEvaluator.HandType.FOUR_OF_A_KIND: "Four of a Kind",
	PokerEvaluator.HandType.STRAIGHT_FLUSH: "Straight Flush",
	PokerEvaluator.HandType.ROYAL_FLUSH: "Royal Flush",
	PokerEvaluator.HandType.FIVE_OF_A_KIND: "Myth: 5 of a Kind",
	PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH: "Myth: 4 of a Kind Flush",
	PokerEvaluator.HandType.FLUSH_HOUSE: "Myth: Flush House",
	PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH: "Myth: 5 of a Kind Flush",
	PokerEvaluator.HandType.DOUBLE_TRIPS: "Impossible: Twin Trips",
	PokerEvaluator.HandType.SIX_OF_A_KIND: "Impossible: 6 of a Kind",
	PokerEvaluator.HandType.FULL_MANSION: "Impossible: Full Mansion",
	PokerEvaluator.HandType.SEVEN_OF_A_KIND: "Impossible: 7 of a Kind",
	PokerEvaluator.HandType.OCTET_FLUSH: "Impossible: Octet Imperial",
}

const BUFF_BADGE_META := {
	"titan_vitality": { "short": "HP +35%", "color": Color(0.50, 1.0, 0.58) },
	"warlord_might": { "short": "ATK +30%", "color": Color(1.0, 0.55, 0.36) },
	"quicksilver_tempo": { "short": "SPD +24%", "color": Color(0.45, 0.90, 1.0) },
	"arcane_conduit": { "short": "STAM +45", "color": Color(1.0, 0.88, 0.40) },
	"commanders_banner": { "short": "CAP +1", "color": Color(0.92, 0.72, 1.0) },
	"vampiric_pact": { "short": "LEECH +16%", "color": Color(1.0, 0.44, 0.55) },
	"royal_treasury": { "short": "GOLD -25%", "color": Color(1.0, 0.84, 0.32) },
	"arcane_mastery": { "short": "SKILL +40%", "color": Color(0.78, 0.55, 1.0) },
	"iron_bulwark": { "short": "ARMOR +20%", "color": Color(0.68, 0.80, 1.0) },
	"thornmail_edict": { "short": "THORN +32%", "color": Color(1.0, 0.65, 0.42) },
	"crown_tactician": { "short": "CD -25%", "color": Color(0.55, 0.98, 0.86) },
	"castle_mason": { "short": "CASTLE +240", "color": Color(0.65, 0.86, 1.0) },
	"executioners_oath": { "short": "EXEC +35%", "color": Color(1.0, 0.40, 0.48) },
	"phoenix_blessing": { "short": "REVIVE 100%", "color": Color(1.0, 0.82, 0.45) },
	"chronicle_draw": { "short": "FREE DRAW", "color": Color(0.75, 0.92, 1.0) },
	"sovereign_forge": { "short": "EVO +30%", "color": Color(1.0, 0.72, 0.35) },
}

const JOKER_TRUE_CHANCE: float = 0.08

const BOSS_BUFF_POOL := [
	{ "id": "titan_vitality", "title": "TITAN VITALITY", "desc": "All deployed Heroes gain +35% Max HP and heal to full right now.", "curse": "All Heroes walk 12% slower." },
	{ "id": "warlord_might", "title": "WARLORD MIGHT", "desc": "All Heroes deal +30% basic & skill attack damage.", "curse": "All Heroes lose 15% Max HP." },
	{ "id": "quicksilver_tempo", "title": "QUICKSILVER TEMPO", "desc": "Heroes attack 24% faster and move 20% faster.", "curse": "Heroes take +12% more damage from enemies." },
	{ "id": "arcane_conduit", "title": "ARCANE CONDUIT", "desc": "+45 Max Squad Stamina & +50% faster Stamina recharge.", "curse": "Hero basic attacks deal 10% less damage." },
	{ "id": "commanders_banner", "title": "WAR BANNER", "desc": "Deploy +1 extra Hero unit onto the battlefield.", "curse": "All Heroes attack 15% slower." },
	{ "id": "vampiric_pact", "title": "VAMPIRIC PACT", "desc": "Heroes heal for 16% of all damage they deal to enemies.", "curse": "Your Royal Castle loses 100 Max HP." },
	{ "id": "royal_treasury", "title": "ROYAL TREASURY", "desc": "Gain +300 Gold now & Card Draws cost 25% less this run.", "curse": "Hero special skills deal 12% less damage." },
	{ "id": "arcane_mastery", "title": "ARCANE MASTERY", "desc": "All Hero special skills deal +40% bonus damage.", "curse": "Hero special skills cost 20% more Stamina." },
	{ "id": "iron_bulwark", "title": "IRON BULWARK", "desc": "All Heroes take 20% less damage from every enemy hit.", "curse": "All Heroes attack 14% slower." },
	{ "id": "thornmail_edict", "title": "THORNMAIL EDICT", "desc": "Heroes reflect 32% of incoming melee damage back at foes.", "curse": "All Heroes walk 15% slower." },
	{ "id": "crown_tactician", "title": "CROWN TACTICIAN", "desc": "Hero skills recharge 25% faster and cost 20% less Stamina.", "curse": "All Heroes lose 14% Max HP." },
	{ "id": "castle_mason", "title": "ROYAL MASONRY", "desc": "Royal Castle gains +240 Max HP and repairs +240 HP now.", "curse": "All Heroes deal 10% less Attack damage." },
	{ "id": "executioners_oath", "title": "EXECUTIONER OATH", "desc": "Heroes deal +35% bonus damage to enemies below 50% HP.", "curse": "Squad Stamina recharges 18% slower." },
	{ "id": "phoenix_blessing", "title": "PHOENIX REVIVAL", "desc": "Fallen Heroes revive next wave at 100% HP instead of 50%.", "curse": "All Heroes lose 15% Max HP." },
	{ "id": "chronicle_draw", "title": "ROYAL ARCHIVE", "desc": "Draw +1 free card now and +1 free card every Prep phase.", "curse": "-20 Max Squad Stamina." },
	{ "id": "sovereign_forge", "title": "SOVEREIGN FORGE", "desc": "Evolved Heroes (Tier 2+) gain +30% Max HP & Attack.", "curse": "Base Heroes (Tier 1) deal 15% less Attack." },
]

func _vp_size() -> Vector2:
	if is_inside_tree():
		var vp := get_viewport()
		if vp != null:
			var s := vp.get_visible_rect().size
			if s.x > 1.0 and s.y > 1.0:
				return s
	return Vector2(960.0, 540.0)


func _cx_off() -> Vector2:
	var vp := _vp_size()
	return Vector2(maxf(0.0, (vp.x - 960.0) * 0.5), 0.0)


func _bot_off() -> float:
	return maxf(0.0, _vp_size().y - 540.0)


func _center_off() -> Vector2:
	var vp := _vp_size()
	return Vector2((vp.x - 960.0) * 0.5, (vp.y - 540.0) * 0.5)


func _drop_y_limit() -> float:
	return _vp_size().y - (540.0 - ARENA_DROP_Y_LIMIT)


func _ready() -> void:
	add_to_group("combat_hud")
	_setup_extra_ui()
	_build_starter_deck()
	if "--mergeshot" in OS.get_cmdline_user_args():
		var shot_script = load("res://_tmp_merge_shot.gd")
		if shot_script != null:
			var sh = shot_script.new()
			sh.hud = self
			add_child(sh)

	draw_button.pressed.connect(_on_draw_pressed)
	fusion_button.pressed.connect(_on_fusion_pressed)
	fusion_button.button_down.connect(_on_fusion_button_down)
	fusion_button.button_up.connect(_on_fusion_button_up)

	board_manager.board_reordered.connect(_on_board_reordered)
	board_manager.board_changed.connect(_on_board_changed)
	if board_manager.has_signal("royal_fusion_completed"):
		board_manager.royal_fusion_completed.connect(_on_board_royal_fusion_completed)
	board_manager.unit_selected.connect(_on_unit_selected)
	board_manager.unit_deselected.connect(_close_inspector)
	board_manager.unit_recall_requested.connect(_on_unit_recall_requested)
	board_manager.unit_drag_started.connect(_on_unit_drag_started)
	board_manager.unit_drag_moved.connect(_on_unit_drag_moved)
	board_manager.unit_drag_ended.connect(_on_unit_drag_ended)
	board_manager.unit_phoenix_reborn.connect(_on_phoenix_ash_reborn)
	if board_manager.has_signal("relic_triggered"):
		board_manager.relic_triggered.connect(_play_relic_trigger_fx)
	if shop_panel != null and shop_panel.has_signal("relic_purchased"):
		shop_panel.relic_purchased.connect(_on_shop_relic_purchased)
	if wave_spawner != null and wave_spawner.has_signal("relic_dropped"):
		wave_spawner.relic_dropped.connect(_on_wave_spawner_relic_dropped)
	if wave_spawner != null and wave_spawner.has_signal("energy_orbs_earned"):
		wave_spawner.energy_orbs_earned.connect(_on_energy_orbs_earned)
	board_manager.unit_tactical_clicked.connect(func(_s): _refresh_tactics_dock())
	board_manager.arena_point_clicked.connect(_on_tactical_arena_point_clicked)
	board_manager.tactical_selection_changed.connect(func(slots: Array):
		_refresh_tactics_dock()
		if slots.is_empty():
			_close_tactical_map_scroll()
	)
	board_manager.tactical_scroll_requested.connect(_open_tactical_map_scroll)
	board_manager.tactical_scroll_closed.connect(_close_tactical_map_scroll)
	board_manager.stamina_changed.connect(func(cur: float, max_s: float):
		var ratio := clampf(cur / maxf(1.0, max_s), 0.0, 1.0)
		if stamina_bar:
			stamina_bar.max_value = max_s
			stamina_bar.value = cur
		if _stamina_energy_mat != null:
			_stamina_energy_mat.set_shader_parameter("fill_ratio", ratio)
		if stamina_label:
			stamina_label.text = "Stamina %d/%d" % [roundi(cur), roundi(max_s)]
			var scol := Color(1.0, 0.96, 0.84)
			if ratio <= 0.25:
				scol = Color(1.0, 0.40, 0.36)
			elif ratio <= 0.5:
				scol = Color(1.0, 0.80, 0.44)
			stamina_label.add_theme_color_override("font_color", scol)
	)
	_refresh_hand_poker_state()

	wave_spawner.wave_changed.connect(func(w, m):
		_update_wave_label(w, m)
		_update_wave_type_label(w)
	)
	wave_spawner.tower_destroyed.connect(func(): _show_defeat.call_deferred("The royal tower has fallen."))
	wave_spawner.heart_fountain_destroyed.connect(func():
		var map_node := get_tree().get_first_node_in_group("arena_map")
		var is_castle := map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
		_show_defeat.call_deferred("The Royal Castle has fallen!" if is_castle else "No defenders remained. The Heart Fountain was destroyed!")
	)
	wave_spawner.threatened_gates_changed.connect(_on_threatened_gates_changed)
	if wave_spawner.has_signal("threatened_branches_changed"):
		wave_spawner.threatened_branches_changed.connect(func(bm_map: Dictionary):
			_threatened_branches = bm_map.duplicate(true)
			_refresh_castle_siege_hud()
		)
	wave_spawner.castle_damaged.connect(_on_castle_hp_updated)
	board_manager.active_gate_changed.connect(func(_idx, _info): _refresh_castle_siege_hud())
	wave_spawner.chips_changed.connect(func(c):
		chips_label.text = "GOLD: %d" % c
		codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), c)
	)
	wave_spawner.wave_cleared.connect(func(w: int):
		codex_stats["waves_cleared"] = maxi(int(codex_stats["waves_cleared"]), w)
		var clear_bonus := 120 + w * 40
		if _has_active_relic("sovereigns_gold_pouch"):
			clear_bonus = roundi(float(clear_bonus) * 1.35)
			GameConfig.treasury_gold += 30
			GameConfig.save_player_profile()
			_play_relic_trigger_fx("sovereigns_gold_pouch", "+35% GOLD & +30 TREASURY", UITheme.GOLD_TEXT)
		GameConfig.award_wave_clear_resources(w, clear_bonus)
		if wave_spawner != null and wave_spawner.is_boss_wave(w):
			AudioManager.play("wave_clear", 0.0, -1.0)
			AudioManager.play("hand_synergy", 0.04, -2.0)
			AudioManager.play("magic_ui_2", 0.06, -3.0)
			_play_boss_victory_banner(w, clear_bonus)
		elif GameConfig.mode == GameConfig.MODE_INFINITY and w > 0 and w % 10 == 0:
			show_wave_banner("WAVE %d CLEARED — NEW REALM PATHS!" % w, Color(0.45, 0.95, 1.0), 2.4)
		else:
			show_wave_banner("WAVE %d CLEARED  +%d G" % [w, clear_bonus], Color(0.55, 1.0, 0.65), 2.2)
		FloatingText.spawn(self, Vector2(480.0, 342.0) + _center_off(), "+%d G" % clear_bonus, Color(1.0, 0.85, 0.3), true)
		if wave_spawner != null and (not wave_spawner.has_method("is_endless_mode") or not bool(wave_spawner.is_endless_mode())) and w >= wave_spawner.max_waves:
			_show_victory.call_deferred(w)
	)
	chips_label.text = "GOLD: %d" % wave_spawner.chips
	codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), wave_spawner.chips)
	wave_spawner.prep_phase_started.connect(_on_prep_phase_started)
	wave_spawner.combat_phase_started.connect(_on_combat_phase_started)
	wave_spawner.boss_buff_choice_requested.connect(_on_boss_buff_choice_requested)
	wave_spawner.enemy_count_changed.connect(_on_enemy_count_changed)
	wave_spawner.enemy_count_changed.connect(func(_a, _d, _s): _refresh_castle_siege_hud())
	_on_enemy_count_changed(wave_spawner.alive_enemy_count, wave_spawner.wave_dead_count, wave_spawner.wave_spawned_count)

	fusion_button.disabled = true
	fusion_button.modulate = Color(0.5, 0.5, 0.55, 0.9)
	var loaded_run: Dictionary = GameConfig.pending_loaded_run.duplicate(true)
	GameConfig.pending_loaded_run = {}
	var has_loaded := not loaded_run.is_empty() and str(loaded_run.get("mode", GameConfig.mode)) == GameConfig.mode
	if not has_loaded:
		if not (board_manager != null and board_manager.training_mode):
			var deposited_gold := GameConfig.take_deposited_run_gold()
			if deposited_gold > 0 and wave_spawner != null:
				wave_spawner.add_chips(deposited_gold)
				chips_label.text = "GOLD: %d" % wave_spawner.chips
				codex_stats["gold_peak"] = maxi(int(codex_stats["gold_peak"]), wave_spawner.chips)
				FloatingText.spawn.call_deferred(self, Vector2(260.0, 96.0) + _cx_off(), "+%d BANKED GOLD!" % deposited_gold, UITheme.GOLD_TEXT, true)
			if GameConfig.pending_new_run_relics.is_empty() and not GameConfig.get_prepared_relics().is_empty():
				GameConfig.consume_prepared_relics_for_new_run()
			active_relic_ids = GameConfig.take_pending_new_run_relics()
			active_passive_relic_ids.clear()
			for rid in active_relic_ids:
				_auto_activate_passive_if_room(rid, false)
			_sync_active_relics_everywhere()
			if GameConfig.pending_new_run_merged_card.is_empty() and not GameConfig.prepared_merged_card.is_empty():
				GameConfig.consume_prepared_merged_card_for_new_run()
			var merged_entry: Dictionary = GameConfig.take_pending_new_run_merged_card()
			if not merged_entry.is_empty():
				var mcard := _build_card_from_merged_entry(merged_entry)
				if mcard != null:
					hand.append(mcard)
					GameConfig.discover_card(mcard)
		if board_manager != null and board_manager.training_mode:
			for i in range(_get_max_hand_size()):
				_draw_one_card(true)
		else:
			_needs_initial_hand_deal = true
	_setup_wave_banner()
	_setup_evo_showcase()
	_setup_mobile_card_preview()
	_setup_cam_lock_pill()
	_connect_camera_signals.call_deferred()
	_setup_victory_overlay()
	_setup_prep_timer()
	_setup_minimap()
	_setup_low_hp_vignette()
	_apply_gameplay_settings()
	_last_layout_vp = _vp_size()
	var vp_root := get_viewport()
	if vp_root != null and not vp_root.size_changed.is_connected(_on_viewport_size_changed):
		vp_root.size_changed.connect(_on_viewport_size_changed)
	_relayout_hud.call_deferred()
	if has_loaded:
		_restore_loaded_run.call_deferred(loaded_run)
	else:
		_on_prep_phase_started.call_deferred(1)

func _is_mobile() -> bool:
	return GameConfig != null and GameConfig.is_mobile_layout()


func _get_hand_card_size() -> Vector2:
	return Vector2(78.0, 117.0) if _is_mobile() else Vector2(66.0, 99.0)


func _setup_stamina_bar() -> void:
	var is_mob := _is_mobile()
	var stam_size := Vector2(238.0, 32.0) if is_mob else Vector2(196.0, 26.0)
	_stamina_home = Vector2(716.0 - stam_size.x * 0.5, 76.0 if is_mob else 78.0) + _cx_off()
	_stamina_panel = PanelContainer.new()
	_stamina_panel.position = _stamina_home
	_stamina_panel.size = stam_size
	_stamina_panel.z_index = 14
	_stamina_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamina_panel.add_theme_stylebox_override("panel", _make_ornate_sb(TEX_BORDER_SELECT_PANEL, 14.0, 6.0, 14.0, 6.0, 5.0, 3.0, 5.0, 3.0))
	add_child(_stamina_panel)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamina_panel.add_child(row)

	var icon_badge := PanelContainer.new()
	icon_badge.custom_minimum_size = Vector2(26.0, 26.0) if is_mob else Vector2(22.0, 22.0)
	icon_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ib_sb := StyleBoxFlat.new()
	ib_sb.bg_color = Color(0.14, 0.10, 0.06, 0.95)
	ib_sb.border_color = Color(0.86, 0.66, 0.24, 0.9)
	ib_sb.set_border_width_all(1)
	ib_sb.set_corner_radius_all(4)
	ib_sb.set_content_margin_all(1)
	icon_badge.add_theme_stylebox_override("panel", ib_sb)
	row.add_child(icon_badge)

	_stamina_icon = TextureRect.new()
	_stamina_icon.texture = TEX_STAMINA_LIGHTNING
	_stamina_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stamina_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_stamina_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_stamina_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_badge.add_child(_stamina_icon)

	var container := Control.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(container)

	stamina_bar = ProgressBar.new()
	stamina_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	stamina_bar.max_value = 100.0
	stamina_bar.value = 100.0
	stamina_bar.show_percentage = false
	stamina_bar.visible = false
	stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(stamina_bar)

	_stamina_energy_fx = ColorRect.new()
	_stamina_energy_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stamina_energy_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var energy_sh := Shader.new()
	energy_sh.code = ENERGY_BAR_SHADER_CODE
	_stamina_energy_mat = ShaderMaterial.new()
	_stamina_energy_mat.shader = energy_sh
	_stamina_energy_mat.set_shader_parameter("fill_ratio", 1.0)
	_stamina_energy_fx.material = _stamina_energy_mat
	container.add_child(_stamina_energy_fx)

	stamina_label = Label.new()
	stamina_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	stamina_label.text = "Stamina 100/100"
	stamina_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamina_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamina_label.add_theme_font_override("font", FONT_HUD)
	stamina_label.add_theme_font_size_override("font_size", 13 if is_mob else 10)
	stamina_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	stamina_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	stamina_label.add_theme_constant_override("outline_size", 2)
	stamina_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(stamina_label)

func _setup_prep_gallery() -> void:
	prep_gallery = Control.new()
	prep_gallery.position = Vector2(120.0, 84.0)
	prep_gallery.size = Vector2(720.0, 258.0)
	prep_gallery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prep_gallery.visible = false
	add_child(prep_gallery)

	var hbox := HBoxContainer.new()
	hbox.size = prep_gallery.size
	hbox.add_theme_constant_override("separation", 10)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prep_gallery.add_child(hbox)

	for i in range(GALLERY_SLOT_COUNT):
		var slot_panel := PanelContainer.new()
		slot_panel.custom_minimum_size = Vector2(132.0, 240.0)
		slot_panel.size = Vector2(132.0, 240.0)
		slot_panel.clip_contents = true
		slot_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		slot_panel.gui_input.connect(_on_gallery_slot_gui_input.bind(i))
		hbox.add_child(slot_panel)
		gallery_slots.append(slot_panel)

		var vbox := VBoxContainer.new()
		vbox.name = "VBox"
		vbox.add_theme_constant_override("separation", 2)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(vbox)

		var title := Label.new()
		title.custom_minimum_size = Vector2(128.0 if _is_mobile() else 120.0, 34.0 if _is_mobile() else 30.0)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.clip_text = true
		title.name = "Title"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_override("font", FONT_HUD)
		title.add_theme_font_size_override("font_size", 10 if _is_mobile() else 8)
		title.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
		title.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
		title.add_theme_constant_override("outline_size", 2)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(title)

		var sprite_rect := TextureRect.new()
		sprite_rect.name = "UnitSprite"
		sprite_rect.custom_minimum_size = Vector2(108.0, 108.0)
		sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(sprite_rect)

		var stats := Label.new()
		stats.name = "Stats"
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stats.add_theme_font_override("font", FONT_BODY)
		stats.add_theme_font_size_override("font_size", 10 if _is_mobile() else 8)
		stats.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
		stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(stats)

	_refresh_prep_gallery()

func _create_playing_card_node(card: CardData, card_size: Vector2) -> Control:
	var panel := PanelContainer.new()
	panel.size = card_size
	panel.custom_minimum_size = card_size
	panel.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.96, 0.94, 0.88) if not card.is_joker else Color(0.22, 0.14, 0.30)
	sb.border_color = Color(0.20, 0.16, 0.14)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", sb)

	var is_red := (card.suit == CardData.Suit.HEART or card.suit == CardData.Suit.DIAMOND)
	var ink_col := Color(0.82, 0.16, 0.18) if is_red else Color(0.12, 0.12, 0.16)
	if card.is_joker:
		ink_col = Color(1.0, 0.85, 0.3)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(root)

	var top_lbl := Label.new()
	top_lbl.text = "%s\n%s" % [card.get_rank_label(), card.get_suit_symbol()] if not card.is_joker else "J\n★"
	top_lbl.position = Vector2(6.0, 4.0)
	top_lbl.add_theme_font_override("font", FONT_HUD)
	top_lbl.add_theme_font_size_override("font_size", 9)
	top_lbl.add_theme_color_override("font_color", ink_col)
	top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_lbl)

	var center_lbl := Label.new()
	center_lbl.text = "🃏" if card.is_joker else card.get_suit_symbol()
	center_lbl.position = Vector2.ZERO
	center_lbl.size = card_size
	center_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center_lbl.add_theme_font_override("font", FONT_HUD)
	center_lbl.add_theme_font_size_override("font_size", 28)
	center_lbl.add_theme_color_override("font_color", ink_col)
	center_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center_lbl)

	if _is_card_outline_eligible(card):
		panel.add_child(_build_card_border_fx_node(card, Vector2.ZERO, card_size, false))

	return panel


func _is_card_outline_eligible(card: CardData) -> bool:
	if card == null:
		return false
	return card.evolution_tier >= 2 or card.ascended_form != CardData.AscendedForm.NONE or card.highest_fusion_hand > 0 or card.is_joker


func _get_card_border_outset(card: CardData) -> float:
	# Visible overhang past the card edge is ~(pad - 1.0)px; shader border_width
	# reaches slightly underneath the card edge so there is never a gap/hole.
	if card.ascended_form != CardData.AscendedForm.NONE or card.evolution_tier >= 4 or card.highest_fusion_hand >= PokerEvaluator.HandType.THREE_OF_A_KIND:
		return 3.6
	if card.evolution_tier >= 2 or card.highest_fusion_hand > 0:
		return 3.0
	return 2.4


func _get_card_border_width(card: CardData, _is_compact: bool) -> float:
	return _get_card_border_outset(card) + 1.0


func _build_card_border_fx_node(card: CardData, base_pos: Vector2, base_size: Vector2, is_compact: bool) -> ColorRect:
	var pad := _get_card_border_outset(card)
	var fx_size := base_size + Vector2(pad * 2.0, pad * 2.0)

	var border_fx := ColorRect.new()
	border_fx.name = "CardBorderFX"
	border_fx.position = base_pos - Vector2(pad, pad)
	border_fx.size = fx_size
	border_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_fx.color = Color.WHITE
	border_fx.show_behind_parent = true

	var mat := ShaderMaterial.new()
	mat.shader = CARD_BORDER_SHADER
	mat.set_shader_parameter("card_size", fx_size)
	mat.set_shader_parameter("border_width", _get_card_border_width(card, is_compact))
	mat.set_shader_parameter("corner_radius", 4.0 + pad * 0.35)
	_apply_card_border_params(mat, card)
	border_fx.material = mat
	return border_fx


func _apply_card_border_params(mat: ShaderMaterial, card: CardData) -> void:
	var b_col := Color(0.25, 0.85, 1.0, 1.0)
	var b_col_b := Color(0.85, 0.25, 1.0, 1.0)
	var s_col := Color(0.8, 0.98, 1.0, 1.0)
	var speed := 2.0
	var mode := 0

	var hand_rank: int = card.highest_fusion_hand
	if hand_rank == 0:
		match card.ascended_form:
			CardData.AscendedForm.IMPOSSIBLE_DIVINE: hand_rank = PokerEvaluator.HandType.OCTET_FLUSH
			CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: hand_rank = PokerEvaluator.HandType.SIX_OF_A_KIND
			CardData.AscendedForm.MYTH_FIVE_FLUSH: hand_rank = PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH
			CardData.AscendedForm.MYTH_FLUSH_HOUSE: hand_rank = PokerEvaluator.HandType.FLUSH_HOUSE
			CardData.AscendedForm.MYTH_FOUR_FLUSH: hand_rank = PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH
			CardData.AscendedForm.MYTH_FIVE_KIND: hand_rank = PokerEvaluator.HandType.FIVE_OF_A_KIND
			CardData.AscendedForm.ROYAL_MONARCH: hand_rank = PokerEvaluator.HandType.ROYAL_FLUSH
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: hand_rank = PokerEvaluator.HandType.STRAIGHT_FLUSH
			CardData.AscendedForm.FOUR_KIND_CHAMPION: hand_rank = PokerEvaluator.HandType.FOUR_OF_A_KIND
			CardData.AscendedForm.FULL_HOUSE_PARAGON: hand_rank = PokerEvaluator.HandType.FULL_HOUSE
			CardData.AscendedForm.GREATER_FLUSH: hand_rank = PokerEvaluator.HandType.FLUSH
			CardData.AscendedForm.STRAIGHT_AVATAR: hand_rank = PokerEvaluator.HandType.STRAIGHT
			_:
				if card.evolution_tier >= 10: hand_rank = PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH
				elif card.evolution_tier == 9: hand_rank = PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH
				elif card.evolution_tier == 8: hand_rank = PokerEvaluator.HandType.FIVE_OF_A_KIND
				elif card.evolution_tier == 7: hand_rank = PokerEvaluator.HandType.ROYAL_FLUSH
				elif card.evolution_tier == 6: hand_rank = PokerEvaluator.HandType.STRAIGHT_FLUSH
				elif card.evolution_tier == 5: hand_rank = PokerEvaluator.HandType.FOUR_OF_A_KIND
				elif card.evolution_tier == 4: hand_rank = PokerEvaluator.HandType.THREE_OF_A_KIND
				elif card.evolution_tier == 3: hand_rank = PokerEvaluator.HandType.TWO_PAIR
				elif card.evolution_tier == 2: hand_rank = PokerEvaluator.HandType.PAIR

	if hand_rank >= 14 or card.ascended_form == CardData.AscendedForm.IMPOSSIBLE_CELESTIAL or card.ascended_form == CardData.AscendedForm.IMPOSSIBLE_DIVINE:
		b_col = Color(0.32, 0.96, 1.0, 1.0)
		b_col_b = Color(1.0, 0.88, 0.34, 1.0)
		s_col = Color(0.92, 1.0, 1.0, 1.0)
		speed = 5.8
		mode = 2
	elif hand_rank == PokerEvaluator.HandType.FIVE_OF_A_KIND_FLUSH or card.ascended_form == CardData.AscendedForm.MYTH_FIVE_FLUSH or card.evolution_tier >= 10:
		b_col = Color(1.0, 0.32, 0.62, 1.0)
		b_col_b = Color(1.0, 0.92, 0.34, 1.0)
		s_col = Color(1.0, 0.96, 0.72, 1.0)
		speed = 5.2
		mode = 2
	elif hand_rank == PokerEvaluator.HandType.FLUSH_HOUSE or card.ascended_form == CardData.AscendedForm.MYTH_FLUSH_HOUSE:
		b_col = Color(1.0, 0.18, 0.32, 1.0)
		b_col_b = Color(1.0, 0.88, 0.24, 1.0)
		s_col = Color(1.0, 0.95, 0.78, 1.0)
		speed = 4.6
		mode = 1
	elif hand_rank == PokerEvaluator.HandType.FOUR_OF_A_KIND_FLUSH or card.ascended_form == CardData.AscendedForm.MYTH_FOUR_FLUSH or card.evolution_tier == 9:
		b_col = Color(1.0, 0.22, 0.84, 1.0)
		b_col_b = Color(0.46, 0.28, 1.0, 1.0)
		s_col = Color(0.98, 0.86, 1.0, 1.0)
		speed = 4.4
		mode = 1
	elif hand_rank == PokerEvaluator.HandType.FIVE_OF_A_KIND or card.ascended_form == CardData.AscendedForm.MYTH_FIVE_KIND or card.evolution_tier == 8:
		b_col = Color(0.18, 0.96, 1.0, 1.0)
		b_col_b = Color(1.0, 0.86, 0.28, 1.0)
		s_col = Color(0.95, 0.99, 1.0, 1.0)
		speed = 4.2
		mode = 1
	elif hand_rank == PokerEvaluator.HandType.ROYAL_FLUSH or card.ascended_form == CardData.AscendedForm.ROYAL_MONARCH or card.evolution_tier == 7:
		b_col = Color(1.0, 0.3, 0.4, 1.0)
		s_col = Color(1.0, 0.98, 0.85, 1.0)
		speed = 4.0
		mode = 2
	elif hand_rank == PokerEvaluator.HandType.STRAIGHT_FLUSH or card.ascended_form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN or card.evolution_tier == 6:
		b_col = Color(0.22, 0.92, 1.0, 1.0)
		b_col_b = Color(0.88, 0.28, 1.0, 1.0)
		s_col = Color(0.92, 0.96, 1.0, 1.0)
		speed = 3.2
		mode = 1
	elif hand_rank == PokerEvaluator.HandType.FOUR_OF_A_KIND or card.ascended_form == CardData.AscendedForm.FOUR_KIND_CHAMPION or card.evolution_tier == 5:
		b_col = Color(1.0, 0.48, 0.14, 1.0)
		s_col = Color(1.0, 0.92, 0.65, 1.0)
		speed = 3.0
	elif hand_rank == PokerEvaluator.HandType.FULL_HOUSE or card.ascended_form == CardData.AscendedForm.FULL_HOUSE_PARAGON:
		b_col = Color(1.0, 0.26, 0.56, 1.0)
		s_col = Color(1.0, 0.84, 0.94, 1.0)
		speed = 2.8
	elif hand_rank == PokerEvaluator.HandType.FLUSH or card.ascended_form == CardData.AscendedForm.GREATER_FLUSH:
		b_col = Color(0.76, 0.34, 1.0, 1.0)
		s_col = Color(0.95, 0.82, 1.0, 1.0)
		speed = 2.8
	elif hand_rank == PokerEvaluator.HandType.STRAIGHT or card.ascended_form == CardData.AscendedForm.STRAIGHT_AVATAR or hand_rank == PokerEvaluator.HandType.TWO_PAIR or card.evolution_tier == 3:
		b_col = Color(1.0, 0.82, 0.2, 1.0)
		s_col = Color(1.0, 0.97, 0.75, 1.0)
		speed = 2.4
	elif hand_rank == PokerEvaluator.HandType.THREE_OF_A_KIND or card.evolution_tier == 4:
		b_col = Color(0.28, 0.94, 0.56, 1.0)
		s_col = Color(0.85, 1.0, 0.9, 1.0)
		speed = 2.6
	elif card.is_joker:
		b_col = Color(0.75, 0.35, 1.0, 1.0)
		s_col = Color(1.0, 0.95, 0.6, 1.0)
		speed = 2.6

	mat.set_shader_parameter("border_color", b_col)
	mat.set_shader_parameter("border_color_b", b_col_b)
	mat.set_shader_parameter("shimmer_color", s_col)
	mat.set_shader_parameter("shimmer_speed", speed)
	mat.set_shader_parameter("border_mode", mode)
	mat.set_shader_parameter("glow_intensity", 1.4 if (card.evolution_tier >= 2 or card.ascended_form != CardData.AscendedForm.NONE or card.highest_fusion_hand > 0) else 1.0)

func _on_gallery_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	if board_manager.is_selecting_fusion_target:
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed:
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				board_manager.cancel_fusion_selection()
			elif mb.button_index == MOUSE_BUTTON_LEFT and slot_index in board_manager.current_hand_result.get("slot_indices", []):
				try_execute_board_fusion(slot_index)
		return

	if not is_prep_phase:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var card := board_manager.slot_cards[slot_index]
		if card != null:
			card.exclude_from_fusion = not card.exclude_from_fusion
			AudioManager.play("ui_click", 0.05, -4.0)
			board_manager._refresh_board_state()
			_refresh_prep_gallery()
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if board_manager.slot_cards[slot_index] != null:
				_gallery_drag_slot = slot_index
				_gallery_drag_origin = get_viewport().get_mouse_position()
				_gallery_did_drag = false
		else:
			if _gallery_drag_slot == slot_index:
				var mouse_pos := get_viewport().get_mouse_position()
				var from_slot := _gallery_drag_slot
				var was_drag := _gallery_did_drag
				_gallery_drag_slot = -1
				_gallery_did_drag = false
				for s in gallery_slots:
					s.modulate = Color.WHITE

				if was_drag:
					for i in range(gallery_slots.size()):
						if gallery_slots[i].get_global_rect().has_point(mouse_pos):
							board_manager.swap_board_slots(from_slot, i)
							_refresh_prep_gallery()
							return
				else:
					if hand.size() < _get_max_hand_size():
						var recalled := board_manager.recall_unit_from_slot(from_slot)
						if recalled != null:
							hand.append(recalled)
							_update_draw_button_text()
							_rebuild_hand_ui()

	elif event is InputEventMouseMotion and _gallery_drag_slot == slot_index:
		var mouse_pos := get_viewport().get_mouse_position()
		if mouse_pos.distance_to(_gallery_drag_origin) > 6.0:
			_gallery_did_drag = true
		if _gallery_did_drag:
			for i in range(gallery_slots.size()):
				if i == _gallery_drag_slot:
					gallery_slots[i].modulate = Color(0.85, 0.85, 1.2)
				elif gallery_slots[i].get_global_rect().has_point(mouse_pos):
					gallery_slots[i].modulate = Color(1.3, 1.3, 0.9)
				else:
					gallery_slots[i].modulate = Color.WHITE

func _attach_card_border_fx(card_node: TextureRect, card: CardData, card_size: Vector2) -> void:
	var old_fx := card_node.get_node_or_null("CardBorderFX")
	if old_fx != null and is_instance_valid(old_fx):
		card_node.remove_child(old_fx)
		old_fx.queue_free()
	if not _is_card_outline_eligible(card):
		return

	var draw_size := card_size
	if card_node.texture != null:
		var tex_size := card_node.texture.get_size()
		var scale_factor := minf(card_size.x / tex_size.x, card_size.y / tex_size.y)
		draw_size = tex_size * scale_factor
	var draw_pos := (card_size - draw_size) * 0.5

	var fx_node := _build_card_border_fx_node(card, draw_pos, draw_size, true)
	fx_node.name = "CardBorderFX"
	card_node.add_child(fx_node)

func _refresh_prep_gallery() -> void:
	if prep_gallery == null or board_manager == null:
		return
	var highlighted: Array = board_manager.current_hand_result.get("slot_indices", [])
	var is_fusing: bool = board_manager.is_selecting_fusion_target

	for i in range(gallery_slots.size()):
		var panel := gallery_slots[i]
		var card: CardData = board_manager.slot_cards[i]
		var unit := board_manager.slot_units[i] as BaseUnit

		var title := panel.find_child("Title", true, false) as Label
		var spr := panel.find_child("UnitSprite", true, false) as TextureRect
		var stats := panel.find_child("Stats", true, false) as Label

		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(5)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(4)

		if card == null:
			sb.bg_color = UITheme.OAK_MUTED
			sb.border_color = UITheme.BRONZE_MUTED
			title.text = "SLOT %d" % (i + 1)
			spr.texture = null
			stats.text = "DROP CARD"
		else:
			sb.bg_color = UITheme.OAK_MID
			if card.exclude_from_fusion:
				sb.border_color = Color(0.42, 0.36, 0.32, 0.85)
			elif is_fusing and i in highlighted:
				sb.border_color = Color(0.38, 0.92, 0.64)
			elif i in highlighted:
				sb.border_color = UITheme.GOLD_BORDER_BRIGHT
			else:
				sb.border_color = UITheme.GOLD_BORDER_SUBTLE

			var star_str := "" if card.evolution_tier <= 1 else " ★%d" % card.evolution_tier
			var lock_str := " [LOCK]" if card.is_fusion_locked else ""
			title.text = "%s%s%s\n%s%s" % [card.get_rank_label(), card.get_suit_symbol(), star_str, card.card_name, lock_str]

			if unit and is_instance_valid(unit) and unit.sprite:
				spr.texture = _get_card_texture(card)
				spr.modulate = unit.sprite.modulate
			else:
				spr.texture = _get_card_texture(card)
				spr.modulate = Color.WHITE

			if unit and is_instance_valid(unit):
				var role: String = "Wild" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
				stats.text = "%s\nHP %d  ATK %d\nRNG %d  SPD %d" % [
					role, roundi(unit.max_hp), roundi(unit.attack_damage),
					roundi(unit.attack_range), roundi(unit.move_speed)
				]
			else:
				stats.text = ""

		panel.add_theme_stylebox_override("panel", sb)

func _on_unit_drag_started(slot_index: int) -> void:
	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	_unit_recall_out_of_zone = false
	var card := board_manager.slot_cards[slot_index]
	if card != null:
		sell_zone_panel.modulate = SELL_HOVER_MOD


func _hide_unit_recall_preview() -> void:
	if _unit_recall_flip_tw and _unit_recall_flip_tw.is_valid():
		_unit_recall_flip_tw.kill()
	_unit_recall_out_of_zone = false
	if _unit_recall_preview != null and is_instance_valid(_unit_recall_preview):
		_unit_recall_preview.queue_free()
	_unit_recall_preview = null


func _on_unit_drag_moved(slot_index: int, screen_pos: Vector2, in_deploy_zone: bool) -> void:
	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		_hide_unit_recall_preview()
		_set_inspect_slot_hover(false)
		_unit_drag_hover_hand_idx = -1
		return
	var card := board_manager.slot_cards[slot_index]
	if card == null:
		_hide_unit_recall_preview()
		_set_inspect_slot_hover(false)
		_unit_drag_hover_hand_idx = -1
		return

	if _inspect_drop_slot != null and _inspect_drop_slot.visible and _inspect_drop_slot.get_global_rect().has_point(screen_pos):
		_hide_unit_recall_preview()
		_unit_drag_hover_hand_idx = -1
		_set_inspect_slot_hover(true)
		hand_status_label.text = "DROP TO INSPECT %s!" % card.card_name.to_upper()
		hand_status_label.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
		return
	_set_inspect_slot_hover(false)

	var hover_hand_idx := _find_hand_card_at_screen_pos(screen_pos)
	if hover_hand_idx != -1 and hover_hand_idx < hand.size():
		_hide_unit_recall_preview()
		if hand[hover_hand_idx] != null and hand[hover_hand_idx].exclude_from_fusion:
			_unit_drag_hover_hand_idx = -1
			hand_status_label.text = "%s IS LOCKED!" % hand[hover_hand_idx].card_name.to_upper()
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
			return
		_unit_drag_hover_hand_idx = hover_hand_idx
		hand_status_label.text = "DROP TO SWAP UNIT WITH %s!" % hand[hover_hand_idx].card_name.to_upper()
		hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
		return
	if _unit_drag_hover_hand_idx != -1:
		_unit_drag_hover_hand_idx = -1
		_refresh_hand_poker_state()

	if in_deploy_zone:
		if _unit_recall_out_of_zone:
			_hide_unit_recall_preview()
			_refresh_hand_poker_state()
		return

	if _unit_recall_preview == null or not is_instance_valid(_unit_recall_preview):
		_unit_recall_preview = TextureRect.new()
		_unit_recall_preview.texture = TEX_DRAW_CARD
		_unit_recall_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_unit_recall_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_unit_recall_preview.size = PLACED_CARD_FX_SIZE
		_unit_recall_preview.pivot_offset = PLACED_CARD_FX_SIZE * 0.5
		_unit_recall_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_unit_recall_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_unit_recall_preview.z_index = 220
		add_child(_unit_recall_preview)

	_unit_recall_preview.position = screen_pos - PLACED_CARD_FX_SIZE * 0.5
	if not _unit_recall_out_of_zone:
		_unit_recall_out_of_zone = true
		var front_tex := _get_card_texture(card)
		_unit_recall_preview.scale = Vector2.ONE
		if _unit_recall_flip_tw and _unit_recall_flip_tw.is_valid():
			_unit_recall_flip_tw.kill()
		_unit_recall_flip_tw = create_tween()
		_unit_recall_flip_tw.set_ignore_time_scale(true)
		_unit_recall_flip_tw.tween_property(_unit_recall_preview, "scale:x", 0.05, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_unit_recall_flip_tw.tween_callback(func():
			if is_instance_valid(_unit_recall_preview) and front_tex != null:
				_unit_recall_preview.texture = front_tex
		)
		_unit_recall_flip_tw.tween_property(_unit_recall_preview, "scale:x", 1.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		if hand.size() >= _get_max_hand_size():
			hand_status_label.text = "HAND FULL (%d/%d)!" % [hand.size(), _get_max_hand_size()]
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.38))
		else:
			hand_status_label.text = "RELEASE TO RETURN CARD TO HAND!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))


func _on_unit_drag_ended(slot_index: int, screen_pos: Vector2) -> void:
	sell_zone_panel.modulate = SELL_IDLE_MOD
	_hide_unit_recall_preview()
	_set_inspect_slot_hover(false)
	_unit_drag_hover_hand_idx = -1

	if not is_prep_phase or slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return

	if _inspect_drop_slot != null and _inspect_drop_slot.visible and _inspect_drop_slot.get_global_rect().has_point(screen_pos):
		var slot_card := board_manager.slot_cards[slot_index]
		if slot_card != null:
			var keep_pos := board_manager._get_slot_home_position(slot_index)
			var recalled := board_manager.recall_unit_from_slot(slot_index)
			if recalled != null:
				_show_card_in_inspect_slot(recalled, slot_index, keep_pos)
		_refresh_hand_poker_state()
		return

	var target_hand_idx := _find_hand_card_at_screen_pos(screen_pos)
	if target_hand_idx != -1 and target_hand_idx < hand.size():
		var incoming_card := hand[target_hand_idx]
		if incoming_card == null or incoming_card.exclude_from_fusion:
			hand_status_label.text = "LOCKED CARD CANNOT ENTER ARENA!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
			AudioManager.play("ui_click", 0.0, -6.0)
			_refresh_hand_poker_state()
			return
		var old_unit_card := board_manager.swap_card_with_slot(incoming_card, slot_index)
		if old_unit_card != null:
			hand[target_hand_idx] = old_unit_card
			_play_card_place_flip(slot_index, incoming_card)
			AudioManager.play("card_flip", 0.04, -2.0)
			_update_draw_button_text()
			_rebuild_hand_ui()
			if _selected_slot == slot_index:
				_refresh_inspector()
			return

	if sell_zone_panel.get_global_rect().has_point(screen_pos):
		var _card := board_manager.slot_cards[slot_index] if slot_index >= 0 and slot_index < board_manager.slot_cards.size() else null
		var fx_at := _slot_fx_at(slot_index, PLACED_CARD_FX_SIZE)
		var refund := board_manager.sell_unit_from_slot(slot_index)
		if refund > 0:
			_play_card_to_center_then_burn(fx_at + PLACED_CARD_FX_SIZE * 0.5, _card)
			wave_spawner.add_chips(refund)
			AudioManager.play("coin_pickup", 0.05, -2.0)
			FloatingText.spawn(self, sell_zone_panel.global_position + Vector2(sell_zone_panel.size.x * 0.5, -20.0), "+%d G" % refund, Color(1.0, 0.85, 0.3))
			if _selected_slot == slot_index:
				_close_inspector()
		return

	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	if GameConfig.mode == GameConfig.MODE_TOWER:
		var tower_rect := Rect2(416.0, 128.0, 128.0, 165.0)
		if tower_rect.has_point(world_pos):
			board_manager.station_unit_on_tower(slot_index)
			if _selected_slot == slot_index:
				_close_inspector()
			return

	var is_group_move := board_manager != null and board_manager.last_drag_was_group
	if screen_pos.y >= _drop_y_limit() or (not is_group_move and not board_manager.is_in_deploy_zone(world_pos)):
		if hand.size() >= _get_max_hand_size():
			hand_status_label.text = "HAND FULL (%d/%d)!" % [hand.size(), _get_max_hand_size()]
			return
		var recalled := board_manager.recall_unit_from_slot(slot_index)
		if recalled != null:
			_play_card_flip(screen_pos - PLACED_CARD_FX_SIZE * 0.5, PLACED_CARD_FX_SIZE, recalled)
			hand.append(recalled)
			_update_draw_button_text()
			_rebuild_hand_ui()
			if _selected_slot == slot_index:
				_close_inspector()
		return
	_refresh_hand_poker_state()

func _on_board_reordered(slot_a: int, slot_b: int) -> void:
	if _selected_slot == slot_a:
		_selected_slot = slot_b
	elif _selected_slot == slot_b:
		_selected_slot = slot_a


func _on_board_changed() -> void:
	_refresh_hand_poker_state()
	_refresh_tactics_dock()
	if board_manager != null and (wave_spawner == null or not wave_spawner.is_wave_active):
		board_manager.sync_prewave_leaderboard_entries()


func _make_ornate_sb(tex: Texture2D, ml: float, mt: float, mr: float, mb: float, cl: float, ct: float, cr: float, cb: float, mod: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = ml
	sb.texture_margin_top = mt
	sb.texture_margin_right = mr
	sb.texture_margin_bottom = mb
	sb.content_margin_left = cl
	sb.content_margin_top = ct
	sb.content_margin_right = cr
	sb.content_margin_bottom = cb
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = mod
	return sb


func _make_nb_full_sb(tex: Texture2D, cl: float, ct: float, cr: float, cb: float, mod: Color = Color.WHITE) -> StyleBoxTexture:
	return _make_ornate_sb(tex, 0.0, 0.0, 0.0, 0.0, cl, ct, cr, cb, mod)


func _make_nb_wide_plaque_sb(cl: float = 10.0, ct: float = 3.0, cr: float = 10.0, cb: float = 3.0, mod: Color = Color.WHITE) -> StyleBoxTexture:
	return _make_ornate_sb(TEX_BORDER_DECK_PLAQUE, 42.0, 12.0, 42.0, 12.0, cl, ct, cr, cb, mod)


func _make_nb_buff_pill_sb(cl: float = 12.0, ct: float = 3.0, cr: float = 12.0, cb: float = 3.0, mod: Color = Color.WHITE) -> StyleBoxTexture:
	return _make_ornate_sb(TEX_NB_BUFF_PILL, 20.0, 10.0, 20.0, 10.0, cl, ct, cr, cb, mod)


func _setup_tooltip_theme() -> void:
	GameConfig.ensure_tooltip_theme()
	var tt: Theme = GameConfig.get_tooltip_theme()
	for ctrl in [hand_container, draw_button, fusion_button, sell_zone_panel, _tactical_map_scroll, _inspect_drop_slot, _inspector_skill_box]:
		if ctrl != null and is_instance_valid(ctrl):
			ctrl.theme = tt


func _setup_tactics_dock() -> void:
	_ensure_scroll_frames()
	var is_mob := _is_mobile()
	var scr_sz := Vector2(174.0, 212.0) if is_mob else Vector2(124.0, 154.0)
	var btn_h := 30.0 if is_mob else 22.0
	var f_sz := 12 if is_mob else 8
	_tactical_map_scroll = Control.new()
	_tactical_map_scroll.size = scr_sz
	_tactical_map_scroll.pivot_offset = scr_sz * 0.5
	_tactical_map_scroll.z_index = 104
	_tactical_map_scroll.visible = false
	_tactical_map_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_tactical_map_scroll.theme = GameConfig.get_tooltip_theme()
	add_child(_tactical_map_scroll)

	_tactical_scroll_tex = TextureRect.new()
	_tactical_scroll_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tactical_scroll_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tactical_scroll_tex.stretch_mode = TextureRect.STRETCH_SCALE
	_tactical_scroll_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tactical_scroll_tex.texture = _get_inspector_blank_scroll_tex()
	_tactical_scroll_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tactical_map_scroll.add_child(_tactical_scroll_tex)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22 if is_mob else 18)
	margin.add_theme_constant_override("margin_top", 26 if is_mob else 21)
	margin.add_theme_constant_override("margin_right", 22 if is_mob else 18)
	margin.add_theme_constant_override("margin_bottom", 24 if is_mob else 20)
	margin.mouse_filter = Control.MOUSE_FILTER_PASS
	_tactical_map_scroll.add_child(margin)
	_tactical_scroll_content = margin

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5 if is_mob else 4)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(vb)

	_tactics_status_lbl = Label.new()
	_tactics_status_lbl.text = "1 UNIT"
	_tactics_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tactics_status_lbl.clip_text = true
	_tactics_status_lbl.add_theme_font_override("font", FONT_HUD)
	_tactics_status_lbl.add_theme_font_size_override("font_size", f_sz)
	_tactics_status_lbl.add_theme_color_override("font_color", Color(0.20, 0.11, 0.05))
	vb.add_child(_tactics_status_lbl)

	_atk_mode_btn = Button.new()
	_atk_mode_btn.text = "ATTACK"
	_atk_mode_btn.clip_text = true
	_atk_mode_btn.custom_minimum_size = Vector2(0.0, btn_h)
	_atk_mode_btn.focus_mode = Control.FOCUS_NONE
	_atk_mode_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_atk_mode_btn.tooltip_text = "Assign Attack Mode to selected units (rush frontline)"
	_atk_mode_btn.add_theme_font_override("font", FONT_HUD)
	_atk_mode_btn.add_theme_font_size_override("font_size", f_sz)
	_atk_mode_btn.pressed.connect(func(): _apply_stance_to_selection(BaseUnit.CombatStance.ATTACK))
	vb.add_child(_atk_mode_btn)

	_def_mode_btn = Button.new()
	_def_mode_btn.text = "DEFENSE"
	_def_mode_btn.clip_text = true
	_def_mode_btn.custom_minimum_size = Vector2(0.0, btn_h)
	_def_mode_btn.focus_mode = Control.FOCUS_NONE
	_def_mode_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_def_mode_btn.tooltip_text = "Assign Defense Mode to selected units (stay behind frontline)"
	_def_mode_btn.add_theme_font_override("font", FONT_HUD)
	_def_mode_btn.add_theme_font_size_override("font_size", f_sz)
	_def_mode_btn.pressed.connect(func(): _apply_stance_to_selection(BaseUnit.CombatStance.DEFENSE))
	vb.add_child(_def_mode_btn)

	var ord_row := HBoxContainer.new()
	ord_row.add_theme_constant_override("separation", 3)
	vb.add_child(ord_row)

	_order_mode_btn = Button.new()
	_order_mode_btn.text = "ORDER"
	_order_mode_btn.clip_text = true
	_order_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_order_mode_btn.custom_minimum_size = Vector2(0.0, btn_h)
	_order_mode_btn.focus_mode = Control.FOCUS_NONE
	_order_mode_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_order_mode_btn.tooltip_text = "Toggle continuous rally orders until turned off"
	_order_mode_btn.add_theme_font_override("font", FONT_HUD)
	_order_mode_btn.add_theme_font_size_override("font_size", f_sz)
	_order_mode_btn.pressed.connect(func(): _toggle_tactical_tool("order"))
	ord_row.add_child(_order_mode_btn)

	_order_clear_btn = Button.new()
	_order_clear_btn.text = "CLR"
	_order_clear_btn.clip_text = true
	_order_clear_btn.custom_minimum_size = Vector2(40.0 if is_mob else 28.0, btn_h)
	_order_clear_btn.focus_mode = Control.FOCUS_NONE
	_order_clear_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_order_clear_btn.tooltip_text = "Clear rally orders on selected units"
	_order_clear_btn.add_theme_font_override("font", FONT_HUD)
	_order_clear_btn.add_theme_font_size_override("font_size", f_sz - 1)
	_order_clear_btn.pressed.connect(func():
		if board_manager != null:
			board_manager.clear_selected_orders()
		AudioManager.play("ui_click", 0.04, -5.0)
		_set_tactical_pick_mode("")
	)
	ord_row.add_child(_order_clear_btn)

	_stay_mode_btn = Button.new()
	_stay_mode_btn.text = "STAY"
	_stay_mode_btn.clip_text = true
	_stay_mode_btn.custom_minimum_size = Vector2(0.0, btn_h)
	_stay_mode_btn.focus_mode = Control.FOCUS_NONE
	_stay_mode_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_stay_mode_btn.tooltip_text = "Assign Stay Mode: units hold position until an enemy gets very close"
	_stay_mode_btn.add_theme_font_override("font", FONT_HUD)
	_stay_mode_btn.add_theme_font_size_override("font_size", f_sz)
	_stay_mode_btn.pressed.connect(func(): _apply_stance_to_selection(BaseUnit.CombatStance.STAY))
	vb.add_child(_stay_mode_btn)

	_style_tactics_buttons()
	_refresh_tactics_dock()


func _make_tactic_btn_sb(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(2)
	return sb


func _set_tactical_scroll_unroll_frame(idx: int) -> void:
	if is_instance_valid(_tactical_scroll_tex) and idx >= 0 and idx < _scroll_unroll_frames.size():
		_tactical_scroll_tex.texture = _scroll_unroll_frames[idx]


func _set_tactical_scroll_rollup_frame(idx: int) -> void:
	if is_instance_valid(_tactical_scroll_tex) and idx >= 0 and idx < _scroll_rollup_frames.size():
		_tactical_scroll_tex.texture = _scroll_rollup_frames[idx]


func _open_tactical_map_scroll(_slots: Array = []) -> void:
	if _tactical_map_scroll == null or not is_instance_valid(_tactical_map_scroll):
		return
	if board_manager == null or board_manager.selected_tactical_slots.is_empty():
		_close_tactical_map_scroll()
		return
	_ensure_scroll_frames()
	_refresh_tactics_dock()
	_update_tactical_scroll_position(true)

	var already_open := _tactical_map_scroll.visible and not _tactical_scroll_closing
	_tactical_scroll_closing = false
	if _tactical_scroll_tween and _tactical_scroll_tween.is_valid():
		_tactical_scroll_tween.kill()

	_tactical_map_scroll.visible = true
	if already_open or _scroll_unroll_frames.is_empty():
		if _tactical_scroll_tex != null:
			_tactical_scroll_tex.texture = _get_inspector_blank_scroll_tex()
		if _tactical_scroll_content != null:
			_tactical_scroll_content.modulate = Color.WHITE
		return

	if _tactical_scroll_content != null:
		_tactical_scroll_content.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_tactical_scroll_tex.texture = _scroll_unroll_frames[0]
	AudioManager.play("card_flip", 0.05, -4.0)
	_tactical_scroll_tween = _ui_tween()
	var step := 0.015
	for i in range(_scroll_unroll_frames.size()):
		_tactical_scroll_tween.tween_callback(_set_tactical_scroll_unroll_frame.bind(i)).set_delay(step if i > 0 else 0.0)
	if _tactical_scroll_content != null:
		_tactical_scroll_tween.tween_property(_tactical_scroll_content, "modulate:a", 1.0, 0.07)


func _close_tactical_map_scroll() -> void:
	if _active_tactical_tool == "order" or (board_manager != null and (board_manager.tactical_brush == "order" or board_manager.tactical_pick_mode == "order")):
		_set_tactical_pick_mode("")
	if _tactical_map_scroll == null or not is_instance_valid(_tactical_map_scroll):
		return
	if not _tactical_map_scroll.visible or _tactical_scroll_closing:
		return
	if _tactical_scroll_tween and _tactical_scroll_tween.is_valid():
		_tactical_scroll_tween.kill()
	_ensure_scroll_frames()
	if _tactical_scroll_content != null:
		_tactical_scroll_content.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _scroll_rollup_frames.is_empty() or _tactical_scroll_tex == null:
		_tactical_scroll_closing = false
		_tactical_map_scroll.visible = false
		return
	_tactical_scroll_closing = true
	_tactical_scroll_tex.texture = _scroll_rollup_frames[0]
	_tactical_scroll_tween = _ui_tween()
	var step := 0.012
	for i in range(_scroll_rollup_frames.size()):
		_tactical_scroll_tween.tween_callback(_set_tactical_scroll_rollup_frame.bind(i)).set_delay(step if i > 0 else 0.0)
	_tactical_scroll_tween.tween_callback(func():
		_tactical_scroll_closing = false
		if is_instance_valid(_tactical_map_scroll):
			_tactical_map_scroll.visible = false
	)


func _update_tactical_scroll_position(snap: bool = false) -> void:
	if _tactical_map_scroll == null or not is_instance_valid(_tactical_map_scroll) or board_manager == null:
		return
	var anchor := board_manager.get_selected_units_anchor_screen()
	if anchor.x < -1000.0:
		_close_tactical_map_scroll()
		return
	var vp := _vp_size()
	var max_y := (_drop_y_limit() if is_prep_phase else vp.y - 54.0) - _tactical_map_scroll.size.y - 6.0
	var target := Vector2(
		clampf(anchor.x, 130.0, vp.x - _tactical_map_scroll.size.x - 14.0),
		clampf(anchor.y, 62.0, max_y)
	)
	if snap:
		_tactical_map_scroll.position = target
	else:
		_tactical_map_scroll.position = _tactical_map_scroll.position.lerp(target, 0.35)


func _apply_stance_to_selection(new_stance: int) -> void:
	if board_manager == null or board_manager.selected_tactical_slots.is_empty():
		return
	AudioManager.play("ui_click", 0.05, -3.0)
	if new_stance == BaseUnit.CombatStance.STAY:
		board_manager.toggle_selected_stay()
	else:
		board_manager.set_selected_stance(new_stance)
	board_manager.set_tactical_brush("select")
	_active_tactical_tool = ""
	_refresh_tactics_dock()


func _style_tactics_buttons() -> void:
	var sel_slots: Array[int] = board_manager.selected_tactical_slots if board_manager != null else []
	var brush := board_manager.tactical_brush if board_manager != null else "select"
	var atk_count := 0
	var def_count := 0
	var stay_count := 0
	if board_manager != null:
		for s in sel_slots:
			if s >= 0 and s < board_manager.slot_cards.size() and board_manager.slot_cards[s] != null:
				var c_data := board_manager.slot_cards[s]
				if c_data.combat_stance == BaseUnit.CombatStance.DEFENSE:
					def_count += 1
				else:
					atk_count += 1
				if c_data.is_staying:
					stay_count += 1
	if _atk_mode_btn != null:
		var atk_active := atk_count > 0 and def_count == 0
		var bg := Color(0.68, 0.16, 0.14, 0.96) if atk_active else Color(0.45, 0.14, 0.13, 0.88)
		var bd := Color(1.0, 0.42, 0.36) if atk_active else Color(0.55, 0.22, 0.18)
		_atk_mode_btn.add_theme_stylebox_override("normal", _make_tactic_btn_sb(bg, bd))
		_atk_mode_btn.add_theme_stylebox_override("hover", _make_tactic_btn_sb(Color(0.76, 0.22, 0.18, 0.98), Color(1.0, 0.56, 0.44)))
		_atk_mode_btn.add_theme_stylebox_override("pressed", _make_tactic_btn_sb(Color(0.50, 0.12, 0.10, 0.98), bd))
		_atk_mode_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	if _def_mode_btn != null:
		var def_active := def_count > 0 and atk_count == 0
		var bg := Color(0.14, 0.34, 0.62, 0.96) if def_active else Color(0.13, 0.24, 0.42, 0.88)
		var bd := Color(0.42, 0.78, 1.0) if def_active else Color(0.24, 0.40, 0.58)
		_def_mode_btn.add_theme_stylebox_override("normal", _make_tactic_btn_sb(bg, bd))
		_def_mode_btn.add_theme_stylebox_override("hover", _make_tactic_btn_sb(Color(0.20, 0.44, 0.74, 0.98), Color(0.56, 0.88, 1.0)))
		_def_mode_btn.add_theme_stylebox_override("pressed", _make_tactic_btn_sb(Color(0.10, 0.22, 0.44, 0.98), bd))
		_def_mode_btn.add_theme_color_override("font_color", Color(0.84, 0.95, 1.0))
	if _order_mode_btn != null:
		var ord_on := brush == "order"
		_order_mode_btn.text = "ORDER: ON" if ord_on else "ORDER"
		var bg := Color(0.10, 0.48, 0.46, 0.98) if ord_on else Color(0.14, 0.34, 0.34, 0.88)
		var bd := Color(0.32, 0.98, 0.92) if ord_on else Color(0.24, 0.52, 0.50)
		_order_mode_btn.add_theme_stylebox_override("normal", _make_tactic_btn_sb(bg, bd))
		_order_mode_btn.add_theme_stylebox_override("hover", _make_tactic_btn_sb(Color(0.16, 0.56, 0.54, 0.98), Color(0.48, 1.0, 0.96)))
		_order_mode_btn.add_theme_stylebox_override("pressed", _make_tactic_btn_sb(Color(0.08, 0.34, 0.34, 0.98), bd))
		_order_mode_btn.add_theme_color_override("font_color", Color(0.82, 1.0, 0.96))
	if _order_clear_btn != null:
		_order_clear_btn.add_theme_stylebox_override("normal", _make_tactic_btn_sb(Color(0.28, 0.20, 0.16, 0.90), Color(0.48, 0.34, 0.24)))
		_order_clear_btn.add_theme_stylebox_override("hover", _make_tactic_btn_sb(Color(0.38, 0.28, 0.22, 0.96), Color(0.68, 0.50, 0.34)))
		_order_clear_btn.add_theme_stylebox_override("pressed", _make_tactic_btn_sb(Color(0.22, 0.14, 0.10, 0.96), Color(0.48, 0.34, 0.24)))
		_order_clear_btn.add_theme_color_override("font_color", Color(0.95, 0.86, 0.72))
	if _stay_mode_btn != null:
		var stay_active := stay_count > 0 and stay_count == sel_slots.size()
		var bg_s := Color(0.58, 0.40, 0.10, 0.96) if stay_active else Color(0.36, 0.26, 0.12, 0.90)
		var bd_s := Color(1.0, 0.80, 0.26) if stay_active else Color(0.64, 0.48, 0.20)
		_stay_mode_btn.visible = true
		_stay_mode_btn.add_theme_stylebox_override("normal", _make_tactic_btn_sb(bg_s, bd_s))
		_stay_mode_btn.add_theme_stylebox_override("hover", _make_tactic_btn_sb(Color(0.68, 0.48, 0.14, 0.98), Color(1.0, 0.88, 0.42)))
		_stay_mode_btn.add_theme_stylebox_override("pressed", _make_tactic_btn_sb(Color(0.42, 0.28, 0.08, 0.98), bd_s))
		_stay_mode_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))


func _toggle_tactical_tool(tool_name: String) -> void:
	AudioManager.play("ui_click", 0.04, -4.0)
	if board_manager == null:
		return
	var next_brush := "select" if board_manager.tactical_brush == tool_name else tool_name
	_set_tactical_pick_mode(next_brush if next_brush != "select" else "")


func _set_tactical_pick_mode(tool_name: String) -> void:
	_active_tactical_tool = tool_name
	if board_manager != null:
		board_manager.set_tactical_brush(tool_name if tool_name != "" else "select")
	_refresh_tactics_dock()


func _on_tactical_arena_point_clicked(world_pos: Vector2) -> void:
	if board_manager == null:
		return
	if not board_manager.selected_tactical_slots.is_empty():
		board_manager.set_selected_order(world_pos)
	elif _order_unit_slot >= 0 and _order_unit_slot < board_manager.slot_cards.size() and board_manager.slot_cards[_order_unit_slot] != null:
		board_manager.set_slot_order(_order_unit_slot, world_pos)
	else:
		board_manager.set_all_order(world_pos)
	AudioManager.play("ui_click", 0.05, -3.0)
	_refresh_tactics_dock()


func _refresh_tactics_dock() -> void:
	_style_tactics_buttons()
	if _tactics_status_lbl == null or board_manager == null:
		return
	var brush := board_manager.tactical_brush
	var sel_n := board_manager.selected_tactical_slots.size()
	if brush == "order":
		_tactics_status_lbl.add_theme_color_override("font_color", Color(0.06, 0.36, 0.36))
		_tactics_status_lbl.text = "ORDERING"
	elif sel_n == 1:
		var s0: int = board_manager.selected_tactical_slots[0]
		var cname := "UNIT"
		if s0 >= 0 and s0 < board_manager.slot_cards.size() and board_manager.slot_cards[s0] != null:
			cname = board_manager._get_suit_unit_name(board_manager.slot_cards[s0].suit).to_upper()
		_tactics_status_lbl.add_theme_color_override("font_color", Color(0.20, 0.11, 0.05))
		_tactics_status_lbl.text = cname
	elif sel_n > 1:
		_tactics_status_lbl.add_theme_color_override("font_color", Color(0.20, 0.11, 0.05))
		_tactics_status_lbl.text = "%d UNITS" % sel_n
	else:
		_tactics_status_lbl.add_theme_color_override("font_color", Color(0.20, 0.11, 0.05))
		_tactics_status_lbl.text = "TACTICS"


func _setup_boss_buff_modal() -> void:
	_boss_buff_overlay = Control.new()
	_boss_buff_overlay.name = "BossBuffOverlay"
	_boss_buff_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boss_buff_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_boss_buff_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_boss_buff_overlay.visible = false
	_boss_buff_overlay.z_index = 220
	add_child(_boss_buff_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.005, 0.02, 0.80)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_boss_buff_overlay.add_child(dim)

	var is_mob := _is_mobile()
	var frame_sz := Vector2(780.0, 428.0) if is_mob else Vector2(720.0, 358.0)
	var frame := Control.new()
	frame.size = frame_sz
	frame.position = (_vp_size() - frame_sz) * 0.5
	frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_boss_buff_overlay.add_child(frame)

	var frame_bg := TextureRect.new()
	frame_bg.texture = TEX_NB_BUFF_MODAL
	frame_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_bg.stretch_mode = TextureRect.STRETCH_SCALE
	frame_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(frame_bg)

	_boss_buff_title = Label.new()
	_boss_buff_title.text = "BOSS SLAIN — CHOOSE A BLESSING"
	_boss_buff_title.position = Vector2(28.0, 24.0)
	_boss_buff_title.size = Vector2(frame_sz.x - 56.0, 28.0)
	_boss_buff_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_buff_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_buff_title.add_theme_font_override("font", FONT_HUD)
	_boss_buff_title.add_theme_font_size_override("font_size", 21 if is_mob else 16)
	_boss_buff_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	_boss_buff_title.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.02))
	_boss_buff_title.add_theme_constant_override("outline_size", 4)
	_boss_buff_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_boss_buff_title)

	_boss_buff_cards_row = HBoxContainer.new()
	_boss_buff_cards_row.position = Vector2(22.0, 58.0)
	_boss_buff_cards_row.size = Vector2(frame_sz.x - 44.0, frame_sz.y - 82.0)
	_boss_buff_cards_row.add_theme_constant_override("separation", 10)
	_boss_buff_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	frame.add_child(_boss_buff_cards_row)


func _ui_tween(parallel: bool = false) -> Tween:
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	if parallel:
		tw.set_parallel(true)
	return tw


func _setup_fusion_confirm_modal() -> void:
	_fusion_confirm_overlay = Control.new()
	_fusion_confirm_overlay.name = "FusionConfirmOverlay"
	_fusion_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fusion_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_fusion_confirm_overlay.visible = false
	_fusion_confirm_overlay.z_index = 190
	add_child(_fusion_confirm_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(_ev: InputEvent):
		# Consume background pointer events so the game behind stays locked while open.
		get_viewport().set_input_as_handled()
	)
	_fusion_confirm_overlay.add_child(dim)

	var is_mob := _is_mobile()
	var fc_sz := Vector2(564.0, 336.0) if is_mob else Vector2(496.0, 292.0)
	_fusion_confirm_frame = Panel.new()
	_fusion_confirm_frame.size = fc_sz
	_fusion_confirm_frame.position = (_vp_size() - fc_sz) * 0.5
	_fusion_confirm_frame.pivot_offset = _fusion_confirm_frame.size * 0.5
	_fusion_confirm_frame.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_fusion_confirm_overlay.add_child(_fusion_confirm_frame)

	var rb_w := 288.0 if is_mob else 260.0
	var rb_h := 46.0 if is_mob else 44.0
	var ribbon := TextureRect.new()
	ribbon.texture = UITheme.make_hd_ribbon_texture(int(rb_w), int(rb_h), true)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((fc_sz.x - rb_w) * 0.5, 16.0)
	ribbon.size = Vector2(rb_w, rb_h)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fusion_confirm_frame.add_child(ribbon)

	var title := Label.new()
	title.text = "CONFIRM MERGE?"
	title.position = Vector2(0.0, 2.0)
	title.size = Vector2(ribbon.size.x, 36.0 if is_mob else 34.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", FONT_HUD)
	title.add_theme_font_size_override("font_size", 17 if is_mob else 15)
	title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.06, 0.22))
	title.add_theme_constant_override("outline_size", 4)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	UITheme.add_panel_divider(_fusion_confirm_frame, Vector2((fc_sz.x - 200.0) * 0.5, 62.0), 200.0)

	var inner_w := fc_sz.x - 104.0
	_fusion_confirm_headline = Label.new()
	_fusion_confirm_headline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fusion_confirm_headline.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fusion_confirm_headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fusion_confirm_headline.add_theme_font_override("font", FONT_HUD)
	_fusion_confirm_headline.add_theme_font_size_override("font_size", 14 if is_mob else 12)
	_fusion_confirm_headline.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
	_fusion_confirm_headline.custom_minimum_size = Vector2(inner_w, 30.0 if is_mob else 26.0)
	_fusion_confirm_headline.size = Vector2(inner_w, 30.0 if is_mob else 26.0)
	_fusion_confirm_headline.position = Vector2(52.0, 72.0)
	_fusion_confirm_frame.add_child(_fusion_confirm_headline)

	var box_h := 104.0 if is_mob else 84.0
	var box := Panel.new()
	box.position = Vector2(52.0, 106.0 if is_mob else 102.0)
	box.size = Vector2(inner_w, box_h)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = UITheme.OAK_MID
	bsb.border_color = UITheme.GOLD_BORDER_SUBTLE
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(8)
	box.add_theme_stylebox_override("panel", bsb)
	_fusion_confirm_frame.add_child(box)

	var text_w := inner_w - 24.0
	_fusion_confirm_detail = Label.new()
	_fusion_confirm_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fusion_confirm_detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fusion_confirm_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fusion_confirm_detail.add_theme_font_override("font", FONT_HUD)
	_fusion_confirm_detail.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	_fusion_confirm_detail.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	_fusion_confirm_detail.custom_minimum_size = Vector2(text_w, 40.0 if is_mob else 32.0)
	_fusion_confirm_detail.size = Vector2(text_w, 40.0 if is_mob else 32.0)
	_fusion_confirm_detail.position = Vector2(12.0, 8.0)
	box.add_child(_fusion_confirm_detail)

	_fusion_confirm_compare = Label.new()
	_fusion_confirm_compare.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fusion_confirm_compare.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fusion_confirm_compare.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fusion_confirm_compare.add_theme_font_override("font", FONT_HUD)
	_fusion_confirm_compare.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	_fusion_confirm_compare.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
	_fusion_confirm_compare.custom_minimum_size = Vector2(text_w, 44.0 if is_mob else 34.0)
	_fusion_confirm_compare.size = Vector2(text_w, 44.0 if is_mob else 34.0)
	_fusion_confirm_compare.position = Vector2(12.0, 50.0 if is_mob else 42.0)
	box.add_child(_fusion_confirm_compare)

	var btn_sz := Vector2(204.0, 48.0) if is_mob else Vector2(182.0, 42.0)
	var btn_y := 228.0 if is_mob else 200.0
	var btn_cancel := Button.new()
	btn_cancel.name = "CancelMergeBtn"
	btn_cancel.text = "CANCEL"
	btn_cancel.position = Vector2(56.0, btn_y)
	btn_cancel.size = btn_sz
	btn_cancel.pivot_offset = btn_cancel.size * 0.5
	btn_cancel.focus_mode = Control.FOCUS_NONE
	btn_cancel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_medieval_button(btn_cancel, 13 if is_mob else 11, Color(0.84, 0.82, 0.86))
	btn_cancel.mouse_entered.connect(func(): _tween_button_scale(btn_cancel, 1.04))
	btn_cancel.mouse_exited.connect(func(): _tween_button_scale(btn_cancel, 1.0))
	btn_cancel.pressed.connect(_close_fusion_confirm_modal)
	_fusion_confirm_frame.add_child(btn_cancel)

	var btn_confirm := Button.new()
	btn_confirm.name = "ConfirmMergeBtn"
	btn_confirm.text = "MERGE"
	btn_confirm.position = Vector2(fc_sz.x - 56.0 - btn_sz.x, btn_y)
	btn_confirm.size = btn_sz
	btn_confirm.pivot_offset = btn_confirm.size * 0.5
	btn_confirm.focus_mode = Control.FOCUS_NONE
	btn_confirm.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_medieval_button(btn_confirm, 13 if is_mob else 11, Color(1.0, 0.72, 0.68))
	btn_confirm.mouse_entered.connect(func(): _tween_button_scale(btn_confirm, 1.04))
	btn_confirm.mouse_exited.connect(func(): _tween_button_scale(btn_confirm, 1.0))
	btn_confirm.pressed.connect(_on_fusion_confirm_accepted)
	_fusion_confirm_frame.add_child(btn_confirm)

func _open_fusion_confirm_modal(info: Dictionary, on_confirm: Callable) -> void:
	if _fusion_confirm_overlay == null:
		_setup_fusion_confirm_modal()
	var is_mob := _is_mobile()
	var inner_w := (564.0 if is_mob else 496.0) - 104.0
	var text_w := inner_w - 24.0
	_fusion_confirm_cb = on_confirm
	_fusion_confirm_headline.text = str(info.get("headline", "Downgrade Detected"))
	_fusion_confirm_headline.size = Vector2(inner_w, 34.0 if is_mob else 32.0)
	_fusion_confirm_detail.text = str(info.get("detail", ""))
	_fusion_confirm_detail.size = Vector2(text_w, 42.0 if is_mob else 34.0)
	_fusion_confirm_compare.text = str(info.get("compare", ""))
	_fusion_confirm_compare.size = Vector2(text_w, 44.0 if is_mob else 36.0)
	_fusion_confirm_overlay.visible = true
	_fusion_confirm_overlay.move_to_front()
	if not _fusion_confirm_overlay.is_in_group("modal_open"):
		_fusion_confirm_overlay.add_to_group("modal_open")
	_hovered_idx = -1
	_dragging_idx = -1
	_card_hold_idx = -1
	AudioManager.play("ui_click", 0.04, -3.0)
	if _fusion_confirm_frame != null:
		_fusion_confirm_frame.scale = Vector2(0.92, 0.92)
		_fusion_confirm_frame.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var tw := _ui_tween(true)
		tw.tween_property(_fusion_confirm_frame, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_fusion_confirm_frame, "modulate:a", 1.0, 0.12)

func _close_fusion_confirm_modal() -> void:
	_fusion_confirm_cb = Callable()
	if _fusion_confirm_overlay != null:
		if _fusion_confirm_overlay.is_in_group("modal_open"):
			_fusion_confirm_overlay.remove_from_group("modal_open")
		_fusion_confirm_overlay.visible = false
	AudioManager.play("ui_click", 0.04, -6.0)

func _on_fusion_confirm_accepted() -> void:
	var cb := _fusion_confirm_cb
	_fusion_confirm_cb = Callable()
	if _fusion_confirm_overlay != null:
		if _fusion_confirm_overlay.is_in_group("modal_open"):
			_fusion_confirm_overlay.remove_from_group("modal_open")
		_fusion_confirm_overlay.visible = false
	if cb.is_valid():
		cb.call()

func _inspect_merge_downgrade(anchor_card: CardData, participants: Array, new_hand_type: int, new_hand_name: String) -> Dictionary:
	if anchor_card == null:
		return { "is_downgrade": false }
	var a_rank := board_manager._resolve_card_hand_rank(anchor_card) if board_manager != null else int(anchor_card.highest_fusion_hand)
	var a_power_rank := PokerEvaluator.hand_power_rank(a_rank)
	var a_tier := anchor_card.evolution_tier
	var a_est := _estimate_card_base_stats(anchor_card)
	var a_power := a_est.x + a_est.y * 3.0
	var a_bonus := anchor_card.bonus_hp + anchor_card.bonus_atk * 3.0
	var new_power_rank := PokerEvaluator.hand_power_rank(new_hand_type)
	var new_tier := int(PokerEvaluator.get_fusion_meta(new_hand_type)["tier"])
	var is_up := new_power_rank > a_power_rank
	var result_rank := new_hand_type if is_up else a_rank
	var result_power_rank := maxi(a_power_rank, new_power_rank)
	var result_tier := maxi(a_tier, new_tier) if is_up else a_tier

	var best_evo_card: CardData = null
	var best_evo_rank := 0
	var best_evo_power_rank := 0
	var best_evo_tier := 0
	var best_evo_est := Vector2.ZERO
	var best_evo_power := -1.0

	var best_stat_card: CardData = null
	var best_stat_rank := 0
	var best_stat_tier := 0
	var best_stat_est := Vector2.ZERO
	var best_stat_power := -1.0

	for p_raw in participants:
		var p := p_raw as CardData
		if p == null or p == anchor_card:
			continue
		var p_rank := board_manager._resolve_card_hand_rank(p) if board_manager != null else int(p.highest_fusion_hand)
		var p_power_rank := PokerEvaluator.hand_power_rank(p_rank)
		var p_est := _estimate_card_base_stats(p)
		var p_power := p_est.x + p_est.y * 3.0
		var p_bonus := p.bonus_hp + p.bonus_atk * 3.0
		var p_upgraded := (p_rank > 0 or p.evolution_tier > 1 or p_bonus > 1.0)
		if p_power_rank > best_evo_power_rank or (p_power_rank == best_evo_power_rank and p.evolution_tier > best_evo_tier) or (p_power_rank == best_evo_power_rank and p.evolution_tier == best_evo_tier and p_power > best_evo_power):
			best_evo_card = p
			best_evo_rank = p_rank
			best_evo_power_rank = p_power_rank
			best_evo_tier = p.evolution_tier
			best_evo_est = p_est
			best_evo_power = p_power

		# Check if clicking this sacrificed card would give the same or better evolution AND keep strictly higher stats
		var sac_result_power := maxi(p_power_rank, new_power_rank)
		var has_higher_stats := (p_bonus > a_bonus + 8.0 and p_power >= a_power - 5.0) or ((p_upgraded or p.suit == anchor_card.suit) and p_power > a_power + 10.0)
		if sac_result_power >= result_power_rank and has_higher_stats and p_power > best_stat_power:
			best_stat_card = p
			best_stat_rank = p_rank
			best_stat_tier = p.evolution_tier
			best_stat_est = p_est
			best_stat_power = p_power

	if best_evo_card != null:
		var loses_evolution := (result_power_rank < best_evo_power_rank) or (result_power_rank == best_evo_power_rank and result_tier < best_evo_tier)
		var wastes_royal := (best_evo_power_rank >= 11 and a_power_rank < best_evo_power_rank)
		if loses_evolution or wastes_royal:
			var sac_rank_name := PokerEvaluator.get_display_name(best_evo_rank)
			var res_rank_name := PokerEvaluator.get_display_name(result_rank) if result_rank > 0 else new_hand_name
			return {
				"is_downgrade": true,
				"headline": "Downgrades %s -> %s" % [sac_rank_name, res_rank_name],
				"detail": "Click %s to keep it." % best_evo_card.card_name,
				"compare": "Result: %s ★%d  |  Best: %s ★%d" % [
					anchor_card.card_name, result_tier,
					best_evo_card.card_name, best_evo_tier
				],
			}

	if best_stat_card != null:
		return {
			"is_downgrade": true,
			"headline": "Lower Stats Selected",
			"detail": "Click %s for higher stats." % best_stat_card.card_name,
			"compare": "Result: %s (%d/%d)  |  Best: %s (%d/%d)" % [
				anchor_card.card_name, roundi(a_est.x), roundi(a_est.y),
				best_stat_card.card_name, roundi(best_stat_est.x), roundi(best_stat_est.y)
			],
		}
	return { "is_downgrade": false }

func _try_execute_hand_fusion(anchor_idx: int) -> void:
	_resolve_all_joker_morphs_immediately()
	var hand_type: int = int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE))
	var indices: Array = current_hand_result.get("slot_indices", [])
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty() or not (anchor_idx in indices):
		return
	if anchor_idx < 0 or anchor_idx >= hand.size():
		return
	AudioManager.play_combination_chant(hand_type)
	var participants: Array = []
	for raw_i in indices:
		var ii := int(raw_i)
		if ii >= 0 and ii < hand.size() and hand[ii] != null:
			participants.append(hand[ii])
	var info := _inspect_merge_downgrade(hand[anchor_idx], participants, hand_type, str(current_hand_result.get("name", "Pair")))
	if bool(info.get("is_downgrade", false)):
		_open_fusion_confirm_modal(info, func(): _execute_hand_fusion(anchor_idx))
		return
	_execute_hand_fusion(anchor_idx)

func try_execute_board_fusion(slot_index: int) -> void:
	if board_manager == null:
		return
	var hr: Dictionary = board_manager.current_hand_result
	var hand_type: int = int(hr.get("hand_type", PokerEvaluator.HandType.NONE))
	var indices: Array = hr.get("slot_indices", [])
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty() or not (slot_index in indices):
		return
	if slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	var anchor_card: CardData = board_manager.slot_cards[slot_index]
	var participants: Array = []
	for raw_i in indices:
		var ii := int(raw_i)
		if ii >= 0 and ii < board_manager.slot_cards.size() and board_manager.slot_cards[ii] != null:
			participants.append(board_manager.slot_cards[ii])
	var info := _inspect_merge_downgrade(anchor_card, participants, hand_type, str(hr.get("name", "Pair")))
	if bool(info.get("is_downgrade", false)):
		_open_fusion_confirm_modal(info, func():
			if board_manager != null:
				board_manager.is_selecting_fusion_target = false
				board_manager.execute_royal_fusion(slot_index)
		)
		return
	board_manager.is_selecting_fusion_target = false
	board_manager.execute_royal_fusion(slot_index)


func _on_boss_buff_choice_requested(cleared_wave: int) -> void:
	if _boss_buff_overlay == null or _boss_buff_cards_row == null:
		return
	_close_inspector()
	_close_tactical_map_scroll()
	_close_combo_sidebar()
	_close_leaderboard_sidebar()
	if codex_panel != null and codex_panel.visible:
		codex_panel.close()
	if shop_panel != null and shop_panel.visible:
		shop_panel.close()
	if settings_panel != null and settings_panel.visible:
		settings_panel.close()
	if is_selecting_hand_fusion:
		_cancel_hand_fusion_selection()
	_close_fusion_confirm_modal()

	for ch in _boss_buff_cards_row.get_children():
		ch.queue_free()

	var has_phoenix := board_manager != null and bool(board_manager.active_run_buffs.get("full_respawn", false))
	var pool: Array = []
	for item in BOSS_BUFF_POOL:
		if has_phoenix and str(item.get("id", "")) == "phoenix_blessing":
			continue
		pool.append(item)
	pool.shuffle()
	var picks: Array = pool.slice(0, mini(4, pool.size()))

	if _boss_buff_title != null:
		_boss_buff_title.text = "WAVE %d BOSS SLAIN — CHOOSE 1 BLESSING" % cleared_wave

	var is_mob := _is_mobile()
	var card_sz := Vector2(172.0, 248.0) if is_mob else Vector2(160.0, 228.0)

	for b_info in picks:
		var card_btn := Button.new()
		card_btn.custom_minimum_size = card_sz
		card_btn.size = card_sz
		card_btn.pivot_offset = card_sz * 0.5
		card_btn.focus_mode = Control.FOCUS_NONE
		card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var card_sb := _make_nb_full_sb(TEX_NB_BUFF_CARD, 14.0, 18.0, 14.0, 14.0, Color.WHITE)
		var hover_sb := _make_nb_full_sb(TEX_NB_BUFF_CARD, 14.0, 18.0, 14.0, 14.0, Color(1.18, 1.14, 1.24))
		var press_sb := _make_nb_full_sb(TEX_NB_BUFF_CARD, 14.0, 18.0, 14.0, 14.0, Color(0.90, 0.88, 0.96))
		card_btn.add_theme_stylebox_override("normal", card_sb)
		card_btn.add_theme_stylebox_override("hover", hover_sb)
		card_btn.add_theme_stylebox_override("pressed", press_sb)
		card_btn.text = ""

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 14.0
		vb.offset_top = 18.0
		vb.offset_right = -14.0
		vb.offset_bottom = -14.0
		vb.add_theme_constant_override("separation", 5 if is_mob else 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_btn.add_child(vb)

		var t_lbl := Label.new()
		t_lbl.text = str(b_info["title"])
		t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.add_theme_font_override("font", FONT_HUD)
		t_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 10)
		t_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
		t_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
		t_lbl.add_theme_constant_override("outline_size", 3)
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.text = str(b_info["desc"])
		d_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		d_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.add_theme_font_override("font", FONT_BODY)
		d_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 9)
		d_lbl.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
		d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(d_lbl)

		var curse_txt := str(b_info.get("curse", ""))
		if curse_txt != "":
			var curse_box := PanelContainer.new()
			curse_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var c_sb := StyleBoxFlat.new()
			c_sb.bg_color = Color(0.24, 0.04, 0.04, 0.88)
			c_sb.border_color = Color(0.88, 0.24, 0.22, 0.90)
			c_sb.set_border_width_all(1)
			c_sb.set_corner_radius_all(3)
			c_sb.content_margin_left = 4.0
			c_sb.content_margin_right = 4.0
			c_sb.content_margin_top = 3.0
			c_sb.content_margin_bottom = 3.0
			curse_box.add_theme_stylebox_override("panel", c_sb)
			vb.add_child(curse_box)

			var c_lbl := Label.new()
			c_lbl.text = "CURSE: %s" % curse_txt
			c_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c_lbl.add_theme_font_override("font", FONT_BODY)
			c_lbl.add_theme_font_size_override("font_size", 9 if is_mob else 8)
			c_lbl.add_theme_color_override("font_color", Color(1.0, 0.56, 0.50))
			c_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02))
			c_lbl.add_theme_constant_override("outline_size", 2)
			c_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			curse_box.add_child(c_lbl)

		var s_lbl := Label.new()
		s_lbl.text = "CHOOSE"
		s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s_lbl.add_theme_font_override("font", FONT_HUD)
		s_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 9)
		s_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
		s_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08))
		s_lbl.add_theme_constant_override("outline_size", 3)
		s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(s_lbl)

		var bid: String = str(b_info["id"])
		var btitle: String = str(b_info["title"])
		card_btn.pressed.connect(func(): _pick_boss_buff(bid, btitle))
		_boss_buff_cards_row.add_child(card_btn)

	if not _boss_buff_overlay.is_in_group("modal_open"):
		_boss_buff_overlay.add_to_group("modal_open")
	_boss_buff_overlay.visible = true
	_boss_buff_overlay.move_to_front()
	get_tree().paused = true


func _pick_boss_buff(buff_id: String, buff_title: String) -> void:
	if _boss_buff_overlay != null:
		if _boss_buff_overlay.is_in_group("modal_open"):
			_boss_buff_overlay.remove_from_group("modal_open")
		_boss_buff_overlay.visible = false
	get_tree().paused = false
	if board_manager != null:
		board_manager.apply_run_buff(buff_id)
	if buff_id == "royal_treasury":
		if wave_spawner != null:
			wave_spawner.add_chips(300)
		var cur_prep_w := (wave_spawner.current_wave + 1) if wave_spawner != null else 1
		current_draw_cost = mini(current_draw_cost, _get_discounted_draw_cost(_get_wave_base_draw_cost(cur_prep_w)))
		_update_draw_button_text()
	elif buff_id == "castle_mason":
		if wave_spawner != null and wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle):
			wave_spawner.royal_castle.max_hp += 240.0
			wave_spawner.royal_castle.hp = minf(wave_spawner.royal_castle.max_hp, wave_spawner.royal_castle.hp + 240.0)
			wave_spawner.royal_castle._update_bar()
			_on_castle_hp_updated(wave_spawner.royal_castle.hp, wave_spawner.royal_castle.max_hp, "")
	elif buff_id == "vampiric_pact":
		if wave_spawner != null and wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle):
			wave_spawner.royal_castle.max_hp = maxf(150.0, wave_spawner.royal_castle.max_hp - 100.0)
			wave_spawner.royal_castle.hp = minf(wave_spawner.royal_castle.max_hp, wave_spawner.royal_castle.hp)
			wave_spawner.royal_castle._update_bar()
			_on_castle_hp_updated(wave_spawner.royal_castle.hp, wave_spawner.royal_castle.max_hp, "")
	elif buff_id == "chronicle_draw":
		if is_prep_phase and not _needs_initial_hand_deal and not _initial_deal_running:
			_deal_free_bonus_draws(1)
	AudioManager.play("wave_clear", 0.0, -1.0)
	show_wave_banner("BLESSING GAINED: %s!" % buff_title, Color(1.0, 0.88, 0.36), 2.0)
	_refresh_run_buffs_ui()
	_on_hand_evaluated(current_hand_result)

func _setup_inspector_sidebar() -> void:
	_inspector_dim = ColorRect.new()
	_inspector_dim.color = Color(0.0, 0.0, 0.0, 0.35)
	_inspector_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_inspector_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_inspector_dim.z_index = 104
	_inspector_dim.visible = false
	_inspector_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_close_inspector()
	)
	add_child(_inspector_dim)

	var is_mob := _is_mobile()
	inspector_panel = Control.new()
	inspector_panel.size = Vector2(416.0, 488.0) if is_mob else Vector2(364.0, 440.0)
	inspector_panel.position = (Vector2(476.0, 24.0) if is_mob else Vector2(524.0, 44.0)) + _center_off()
	inspector_panel.pivot_offset = inspector_panel.size * 0.5
	inspector_panel.visible = false
	inspector_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# Above HUD plaques so the scroll is never covered, below the Royal Codex (z 115).
	inspector_panel.z_index = 105
	add_child(inspector_panel)

	var scroll := TextureRect.new()
	scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll.stretch_mode = TextureRect.STRETCH_SCALE
	scroll.size = inspector_panel.size
	scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(scroll)
	_inspector_scroll_tex = scroll

	var content := VBoxContainer.new()
	_inspector_content = content
	content.position = Vector2(40.0, 62.0) if is_mob else Vector2(36.0, 56.0)
	content.size = Vector2(336.0, 364.0) if is_mob else Vector2(292.0, 326.0)
	content.add_theme_constant_override("separation", 4 if is_mob else 3)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector_panel.add_child(content)

	inspector_image = TextureRect.new()
	inspector_image.custom_minimum_size = Vector2(336.0, 56.0) if is_mob else Vector2(292.0, 48.0)
	inspector_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspector_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspector_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inspector_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_image)

	var is_mob_ins := _is_mobile()
	inspector_title = Label.new()
	inspector_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_title.add_theme_font_override("font", FONT_HUD)
	inspector_title.add_theme_font_size_override("font_size", 20 if is_mob_ins else 17)
	inspector_title.add_theme_color_override("font_color", UITheme.PARCHMENT_INK_HEAD)
	inspector_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_title)

	var divider := ColorRect.new()
	divider.color = Color(0.55, 0.40, 0.22, 0.6)
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)

	inspector_stats = Label.new()
	inspector_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspector_stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inspector_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_stats.add_theme_font_override("font", FONT_BODY)
	inspector_stats.add_theme_font_size_override("font_size", 12 if is_mob_ins else 9)
	inspector_stats.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	inspector_stats.add_theme_constant_override("line_spacing", 4)
	inspector_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(inspector_stats)

	_inspector_skill_box = PanelContainer.new()
	_inspector_skill_box.theme = GameConfig.get_tooltip_theme()
	_inspector_skill_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_inspector_skill_box.mouse_default_cursor_shape = Control.CURSOR_HELP
	var sk_sb := StyleBoxFlat.new()
	sk_sb.bg_color = Color(0.18, 0.11, 0.06, 0.18)
	sk_sb.border_color = Color(0.46, 0.31, 0.16, 0.55)
	sk_sb.set_border_width_all(1)
	sk_sb.set_corner_radius_all(4)
	sk_sb.set_content_margin_all(4)
	_inspector_skill_box.add_theme_stylebox_override("panel", sk_sb)
	content.add_child(_inspector_skill_box)

	var sk_row := HBoxContainer.new()
	sk_row.add_theme_constant_override("separation", 5)
	sk_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspector_skill_box.add_child(sk_row)

	_inspector_skill_icon = TextureRect.new()
	_inspector_skill_icon.custom_minimum_size = Vector2(28.0, 28.0) if is_mob_ins else Vector2(24.0, 24.0)
	_inspector_skill_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_inspector_skill_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_inspector_skill_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_inspector_skill_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_inspector_skill_icon.mouse_filter = Control.MOUSE_FILTER_PASS
	sk_row.add_child(_inspector_skill_icon)

	var sk_col := VBoxContainer.new()
	sk_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sk_col.add_theme_constant_override("separation", 1)
	sk_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sk_row.add_child(sk_col)

	_inspector_skill_name = Label.new()
	_inspector_skill_name.add_theme_font_override("font", FONT_HUD)
	_inspector_skill_name.add_theme_font_size_override("font_size", 13 if is_mob_ins else 11)
	_inspector_skill_name.add_theme_color_override("font_color", Color(0.32, 0.12, 0.44))
	_inspector_skill_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sk_col.add_child(_inspector_skill_name)

	_inspector_skill_desc = Label.new()
	_inspector_skill_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspector_skill_desc.add_theme_font_override("font", FONT_HUD)
	_inspector_skill_desc.add_theme_font_size_override("font_size", 12 if is_mob_ins else 10)
	_inspector_skill_desc.add_theme_color_override("font_color", Color(0.24, 0.14, 0.08))
	_inspector_skill_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sk_col.add_child(_inspector_skill_desc)

	_inspector_combo_scroll = ScrollContainer.new()
	_inspector_combo_scroll.custom_minimum_size = Vector2(336.0, 74.0) if is_mob_ins else Vector2(292.0, 68.0)
	_inspector_combo_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inspector_combo_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inspector_combo_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_inspector_combo_scroll.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_inspector_combo_scroll.scroll_vertical += 28
				_inspector_combo_scroll.accept_event()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_inspector_combo_scroll.scroll_vertical = maxi(0, _inspector_combo_scroll.scroll_vertical - 28)
				_inspector_combo_scroll.accept_event()
	)
	content.add_child(_inspector_combo_scroll)
	UITheme.style_scrollbar(_inspector_combo_scroll)

	_inspector_combo_list_lbl = Label.new()
	_inspector_combo_list_lbl.custom_minimum_size = Vector2(318.0, 0.0) if is_mob_ins else Vector2(276.0, 0.0)
	_inspector_combo_list_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspector_combo_list_lbl.add_theme_font_override("font", FONT_HUD)
	_inspector_combo_list_lbl.add_theme_font_size_override("font_size", 12 if is_mob_ins else 10)
	_inspector_combo_list_lbl.add_theme_color_override("font_color", Color(0.26, 0.16, 0.08))
	_inspector_combo_list_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspector_combo_scroll.add_child(_inspector_combo_list_lbl)

	_inspector_exclude_btn = Button.new()
	_inspector_exclude_btn.text = "LOCK CARD"
	_inspector_exclude_btn.custom_minimum_size = Vector2(216.0, 40.0) if is_mob_ins else Vector2(190.0, 34.0)
	_inspector_exclude_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UITheme.style_secondary_button(_inspector_exclude_btn, 14 if is_mob_ins else 12)
	_inspector_exclude_btn.pressed.connect(_on_inspector_exclude_pressed)
	content.add_child(_inspector_exclude_btn)

	var close_btn := Button.new()
	close_btn.name = "InspectorClose"
	close_btn.text = ""
	close_btn.icon = TEX_CLOSE_MEDAL
	close_btn.expand_icon = true
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.position = Vector2(inspector_panel.size.x - 50.0, 4.0)
	close_btn.size = Vector2(44.0, 44.0)
	close_btn.pivot_offset = Vector2(22.0, 22.0)
	close_btn.tooltip_text = "Close unit details"
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	close_btn.mouse_entered.connect(func(): _tween_button_scale(close_btn, 1.12))
	close_btn.mouse_exited.connect(func(): _tween_button_scale(close_btn, 1.0))
	close_btn.pressed.connect(_close_inspector)
	inspector_panel.add_child(close_btn)
	_ensure_scroll_frames()

func _open_inspector_common() -> void:
	_last_inspector_stats_key = ""
	var was_visible := inspector_panel.visible and not _inspector_closing
	_inspector_closing = false
	if _inspector_dim:
		_inspector_dim.visible = true
	inspector_panel.visible = true
	AudioManager.play("book_page", 0.05, -7.0)
	AudioManager.play("scroll_ping", 0.04, -10.0)
	if not was_visible:
		if _inspector_tween and _inspector_tween.is_valid():
			_inspector_tween.kill()
		if _inspector_scroll_tween and _inspector_scroll_tween.is_valid():
			_inspector_scroll_tween.kill()
		_ensure_scroll_frames()
		inspector_panel.scale = Vector2.ONE
		inspector_panel.modulate = Color.WHITE
		if _inspector_content != null:
			_inspector_content.modulate = Color(1, 1, 1, 0)
		if not _scroll_unroll_frames.is_empty() and _inspector_scroll_tex != null:
			_inspector_scroll_tex.texture = _scroll_unroll_frames[0]
			_inspector_scroll_tween = create_tween()
			_inspector_scroll_tween.set_ignore_time_scale(true)
			var step := 0.015
			for f_idx in range(_scroll_unroll_frames.size()):
				_inspector_scroll_tween.tween_callback(_set_inspector_scroll_frame.bind(f_idx)).set_delay(step if f_idx > 0 else 0.0)
			_inspector_scroll_tween.tween_callback(func():
				if (_selected_slot == -1 and _inspected_card == null) or _inspector_closing:
					return
				if is_instance_valid(_inspector_scroll_tex):
					_inspector_scroll_tex.texture = _get_inspector_blank_scroll_tex()
				if is_instance_valid(_inspector_content):
					var tw := create_tween()
					tw.set_ignore_time_scale(true)
					tw.tween_property(_inspector_content, "modulate:a", 1.0, 0.05)
			)
	_refresh_inspector()


func _on_unit_selected(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= board_manager.slot_cards.size():
		return
	if board_manager.slot_cards[slot_index] == null:
		_close_inspector()
		return
	# One click can arrive twice (unit hit shape + board click). Ignore the echo.
	var now := Time.get_ticks_msec()
	if slot_index == _selected_slot and inspector_panel.visible and not _inspector_closing and now - _last_inspector_select_ms < 180:
		return
	_close_tactical_map_scroll()
	_last_inspector_select_ms = now
	_selected_slot = slot_index
	_inspected_card = null
	_open_inspector_common()


func _open_card_inspector(card: CardData, slot_index: int = -1) -> void:
	if card == null:
		return
	if slot_index >= 0 and slot_index < board_manager.slot_cards.size() and board_manager.slot_cards[slot_index] == card:
		_selected_slot = slot_index
		_inspected_card = null
	else:
		_selected_slot = -1
		_inspected_card = card
	_open_inspector_common()

func _close_inspector() -> void:
	_selected_slot = -1
	_inspected_card = null
	_last_inspector_stats_key = ""
	_return_held_inspect_card()
	if inspector_panel == null:
		return
	if _inspector_dim:
		_inspector_dim.visible = false
	if not inspector_panel.visible:
		_inspector_closing = false
		return
	if _inspector_tween and _inspector_tween.is_valid():
		_inspector_tween.kill()
	if _inspector_scroll_tween and _inspector_scroll_tween.is_valid():
		_inspector_scroll_tween.kill()
	_ensure_scroll_frames()
	if _inspector_content != null:
		_inspector_content.modulate = Color(1, 1, 1, 0)
	if _scroll_rollup_frames.is_empty() or _inspector_scroll_tex == null:
		_inspector_closing = false
		inspector_panel.visible = false
		inspector_panel.scale = Vector2.ONE
		inspector_panel.modulate = Color.WHITE
		return
	_inspector_closing = true
	_inspector_scroll_tex.texture = _scroll_rollup_frames[0]
	_inspector_scroll_tween = create_tween()
	_inspector_scroll_tween.set_ignore_time_scale(true)
	var step := 0.014
	for f_idx in range(_scroll_rollup_frames.size()):
		_inspector_scroll_tween.tween_callback(_set_inspector_rollup_frame.bind(f_idx)).set_delay(step if f_idx > 0 else 0.0)
	_inspector_scroll_tween.tween_callback(func():
		_inspector_closing = false
		if is_instance_valid(inspector_panel) and _selected_slot == -1 and _inspected_card == null:
			inspector_panel.visible = false
			inspector_panel.scale = Vector2.ONE
			inspector_panel.modulate = Color.WHITE
	)

func _refresh_inspector() -> void:
	if (_selected_slot == -1 and _inspected_card == null) or inspector_panel == null or not inspector_panel.visible:
		return
	var card: CardData = null
	var unit: BaseUnit = null
	if _selected_slot != -1:
		card = board_manager.slot_cards[_selected_slot]
		unit = board_manager.slot_units[_selected_slot] as BaseUnit
		if card == null or unit == null or not is_instance_valid(unit) or unit.is_dead:
			_close_inspector()
			return
	else:
		card = _inspected_card
		if card == null:
			_close_inspector()
			return

	var tier_str := "" if card.evolution_tier <= 1 else " ★%d" % card.evolution_tier
	inspector_title.text = "%s%s" % [card.card_name.to_upper(), tier_str]
	inspector_title.add_theme_color_override(
		"font_color",
		UITheme.PURPLE_INK if (card.is_joker or card.is_fusion_locked) else UITheme.PARCHMENT_INK_HEAD
	)

	if unit != null and unit.sprite and unit.sprite.texture:
		inspector_image.texture = unit.sprite.texture
	else:
		inspector_image.texture = _get_card_texture(card)

	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var skill: String = BaseUnit.get_card_skill_name(card)

	var formatted := _format_unit_stats_text(card, unit, role)
	inspector_stats.text = formatted["text"]
	_last_inspector_stats_key = formatted["key"]
	var skill_desc := BaseUnit.get_card_skill_description(card)
	var skill_icon_path := BaseUnit.get_card_skill_icon_path(card)
	if _inspector_skill_icon != null and ResourceLoader.exists(skill_icon_path):
		_inspector_skill_icon.texture = load(skill_icon_path) as Texture2D
		_inspector_skill_icon.tooltip_text = "%s\n%s" % [skill, skill_desc]
	if _inspector_skill_box != null:
		_inspector_skill_box.tooltip_text = "%s\n%s" % [skill, skill_desc]
	if _inspector_skill_name != null:
		_inspector_skill_name.text = "%s  [?]" % skill
	if _inspector_skill_desc != null:
		_inspector_skill_desc.text = skill_desc
	if _inspector_combo_list_lbl != null:
		if card.merge_history.is_empty():
			_inspector_combo_list_lbl.text = "COMBINED: Base card (no merges yet)"
		else:
			_inspector_combo_list_lbl.text = "COMBINED:\n• " + "\n• ".join(card.merge_history)
	if _inspector_exclude_btn != null and is_instance_valid(_inspector_exclude_btn):
		_inspector_exclude_btn.visible = (_inspected_card != null and (hand.has(_inspected_card) or _inspected_card == _inspect_slot_card))
		_inspector_exclude_btn.text = "UNLOCK CARD" if card.exclude_from_fusion else "LOCK CARD"

func _format_unit_stats_text(card: CardData, unit: BaseUnit, role: String) -> Dictionary:
	var cur_hp: float
	var full_hp: float
	var atk_val: float
	var atk_spd: float
	var rng_val: float
	var spd_val: float
	if unit != null and is_instance_valid(unit):
		cur_hp = unit.hp
		full_hp = unit.max_hp
		atk_val = unit.attack_damage
		atk_spd = 1.0 / maxf(0.05, unit.attack_timer.wait_time)
		rng_val = unit.attack_range
		spd_val = unit.move_speed
	else:
		var est := _estimate_card_base_stats(card)
		full_hp = est.x
		cur_hp = maxf(1.0, est.x * clampf(card.spawn_hp_ratio, 0.05, 1.0))
		atk_val = est.y
		atk_spd = 1.35 if card.is_joker else (1.8 if card.suit == CardData.Suit.SPADE else (1.1 if card.suit == CardData.Suit.CLUB else 1.3))
		rng_val = 95.0 if card.is_joker else (140.0 if card.suit == CardData.Suit.DIAMOND else (85.0 if card.suit == CardData.Suit.HEART else 42.0))
		spd_val = 115.0 if card.is_joker else (75.0 if card.suit == CardData.Suit.CLUB else 118.0)

	var combo_state := "LOCKED" if card.exclude_from_fusion else "ACTIVE"
	var hp_i := roundi(cur_hp)
	var max_hp_i := roundi(full_hp)
	var atk_i := roundi(atk_val)
	var spd_i := roundi(atk_spd * 10.0)
	var rng_i := roundi(rng_val)
	var mv_i := roundi(spd_val)
	var cache_key := "%d_%s_%d_%d_%d_%d_%d_%d_%s" % [card.rank, role, hp_i, max_hp_i, atk_i, spd_i, rng_i, mv_i, combo_state]
	var txt := (
		"LV.%d  %s   ROLE: %s\n" +
		"HP: %d/%d   ATK: %d   SPD: %.1f/s\n" +
		"RNG: %d   MOVE: %d   STATUS: %s"
	) % [
		card.rank, card.get_suit_symbol(),
		role,
		hp_i, max_hp_i,
		atk_i, float(spd_i) / 10.0,
		rng_i, mv_i,
		combo_state,
	]
	return { "text": txt, "key": cache_key }

func _refresh_inspector_live() -> void:
	if _selected_slot == -1 or inspector_panel == null or not inspector_panel.visible or _inspector_closing:
		return
	if board_manager == null or _selected_slot < 0 or _selected_slot >= board_manager.slot_cards.size():
		return
	var card: CardData = board_manager.slot_cards[_selected_slot]
	var unit := board_manager.slot_units[_selected_slot] as BaseUnit
	if card == null or unit == null or not is_instance_valid(unit) or unit.is_dead:
		_close_inspector()
		return
	var role: String = "Wildcard" if card.is_joker else str(SUIT_INFO[card.suit]["role"])
	var formatted := _format_unit_stats_text(card, unit, role)
	if str(formatted["key"]) != _last_inspector_stats_key:
		_last_inspector_stats_key = str(formatted["key"])
		inspector_stats.text = str(formatted["text"])


func _on_inspector_exclude_pressed() -> void:
	var target_card: CardData = _inspected_card
	if target_card == null and _selected_slot >= 0 and _selected_slot < board_manager.slot_cards.size():
		target_card = board_manager.slot_cards[_selected_slot]
	if target_card == null:
		return
	target_card.exclude_from_fusion = not target_card.exclude_from_fusion
	AudioManager.play("ui_click", 0.05, -4.0)
	_rebuild_hand_ui()
	_refresh_inspect_slot_thumb()
	_refresh_inspector()

func _on_inspector_take_pressed() -> void:
	if not is_prep_phase or _selected_slot == -1 or hand.size() >= _get_max_hand_size():
		return
	var recalled := board_manager.recall_unit_from_slot(_selected_slot)
	if recalled != null:
		hand.append(recalled)
		_update_draw_button_text()
		_rebuild_hand_ui()
	_close_inspector()

func _on_inspector_sell_pressed() -> void:
	if not is_prep_phase or _selected_slot == -1:
		return
	var _card := board_manager.slot_cards[_selected_slot] if _selected_slot >= 0 and _selected_slot < board_manager.slot_cards.size() else null
	var fx_at := _slot_fx_at(_selected_slot, Vector2(60.0, 80.0))
	var refund := board_manager.sell_unit_from_slot(_selected_slot)
	if refund > 0:
		_play_card_to_center_then_burn(fx_at + Vector2(30.0, 40.0), _card)
		wave_spawner.add_chips(refund)
		AudioManager.play("fire_whoosh", 0.06, -9.0)
		AudioManager.play("coins_clink", 0.05, -3.0)
	_close_inspector()

func _ensure_burn_frames() -> void:
	if not _burn_frames.is_empty():
		return
	for i in range(16):
		var t := load("res://assets/sprites/HUD/cards/burn/frames/burn_%02d.png" % i) as Texture2D
		if t != null:
			_burn_frames.append(t)

func _ensure_scroll_frames() -> void:
	var keyframes := [0, 2, 4, 6, 8, 10, 12, 14, 16]
	if _scroll_unroll_frames.is_empty():
		for i in keyframes:
			var t := load("res://assets/sprites/HUD/paper/scroll_unroll/frames/unroll_%02d.png" % i) as Texture2D
			if t != null:
				_scroll_unroll_frames.append(t)
	if _scroll_rollup_frames.is_empty():
		for i in keyframes:
			var t := load("res://assets/sprites/HUD/paper/scroll_roll_up/frames/roll_up_%02d.png" % i) as Texture2D
			if t != null:
				_scroll_rollup_frames.append(t)

func _set_inspector_scroll_frame(idx: int) -> void:
	if is_instance_valid(_inspector_scroll_tex) and idx >= 0 and idx < _scroll_unroll_frames.size():
		_inspector_scroll_tex.texture = _scroll_unroll_frames[idx]

func _set_inspector_rollup_frame(idx: int) -> void:
	if is_instance_valid(_inspector_scroll_tex) and idx >= 0 and idx < _scroll_rollup_frames.size():
		_inspector_scroll_tex.texture = _scroll_rollup_frames[idx]

func _get_inspector_blank_scroll_tex() -> Texture2D:
	if _inspector_blank_tex != null:
		return _inspector_blank_tex
	_ensure_scroll_frames()
	if _scroll_unroll_frames.is_empty():
		return TEX_SCROLL
	# Use the clean redesigned blank parchment final frame.
	_inspector_blank_tex = _scroll_unroll_frames[_scroll_unroll_frames.size() - 1]
	return _inspector_blank_tex

func _slot_fx_at(slot_index: int, card_size: Vector2) -> Vector2:
	if board_manager != null and slot_index >= 0 and slot_index < board_manager.slot_cards.size():
		if slot_index < board_manager.slot_home_positions.size() and board_manager.slot_home_positions[slot_index] != Vector2.ZERO:
			var screen_pos: Vector2 = get_viewport().get_canvas_transform() * board_manager.slot_home_positions[slot_index]
			return screen_pos - card_size * 0.5
		if slot_index < board_manager.pedestal_markers.size():
			var world: Vector2 = board_manager.pedestal_markers[slot_index].global_position
			var screen: Vector2 = get_viewport().get_canvas_transform() * world
			return screen - card_size * 0.5
	return Vector2(480.0, 270.0) + _center_off() - card_size * 0.5

# Slides the card from `from_center` to the upper-right of the arena, then burns it there.
func _play_card_to_center_then_burn(from_center: Vector2, card: CardData = null) -> void:
	var card_size := Vector2(60.0, 80.0)
	var target_center := Vector2(760.0, 160.0)
	var target_at := target_center - card_size * 0.5
	var tex: Texture2D = _get_card_texture(card) if card != null else null
	if tex == null or from_center.distance_to(target_center) < 10.0:
		_play_card_burn(target_at, card_size, card)
		return
	var fly := TextureRect.new()
	fly.texture = tex
	fly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly.stretch_mode = TextureRect.STRETCH_SCALE
	fly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly.size = card_size
	fly.pivot_offset = card_size * 0.5
	fly.position = from_center - card_size * 0.5
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly.z_index = 299
	add_child(fly)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(fly, "position", target_at, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fly, "scale", Vector2(1.1, 1.1), 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		if is_instance_valid(fly):
			fly.queue_free()
		_play_card_burn(target_at, card_size, card)
	)

func _play_card_burn(at: Vector2, card_size: Vector2, card: CardData = null) -> void:
	var frames: Array = _burn_frames
	if card != null:
		var comp := _composite_burn_frames(card)
		if not comp.is_empty():
			frames = comp
	else:
		_ensure_burn_frames()
	if frames.is_empty():
		_ensure_burn_frames()
		frames = _burn_frames
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("hit_normal", 0.04, -8.0)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	var step := 0.055
	for i in range(frames.size()):
		tw.tween_callback(_burn_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _burn_frame_at_custom(overlay: TextureRect, frames: Array, i: int) -> void:
	if is_instance_valid(overlay) and i >= 0 and i < frames.size():
		overlay.texture = frames[i]

func _fx_frame_image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img

func _fx_key(c: Color) -> int:
	return (int(c.r * 31.0) << 10) | (int(c.g * 31.0) << 5) | int(c.b * 31.0)

# Places our own card art inside the 56x80 card area of an 88x112 effect frame,
# keeping the animation's shape and effects.
#  burn: card pixels (matching the frame-0 card palette) become our card; holes stay clear; fire and char stay.
#  cast: card body becomes our card and follows the animation's white-hot flash; pure-particle frames stay untouched.
#  flip: back-side frames stay as the crimson card back; front-side frames become our card, masked to the turning shape.
func _composite_card_frames(card: CardData, source_frames: Array, mode: String = "burn") -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	if card == null or source_frames.is_empty():
		return result
	var card_tex := _get_card_texture(card)
	if card_tex == null:
		return result
	var tex_id := CardArt.get_card_key(card) if card_tex.resource_path == "" else card_tex.resource_path
	var cache_key := "%s|%s" % [tex_id, mode]
	if _fx_tex_cache.has(cache_key):
		return _fx_tex_cache[cache_key]
	var card_img := _fx_frame_image(card_tex)
	if card_img == null:
		return result
	card_img = card_img.duplicate()
	card_img.resize(56, 80, Image.INTERPOLATE_BILINEAR)
	var cp := PackedColorArray()
	cp.resize(56 * 80)
	for cy in range(80):
		for cx in range(56):
			cp[cy * 56 + cx] = card_img.get_pixel(cx, cy)

	var n := source_frames.size()
	var palette := {}
	var frame_opaque: Array[int] = []
	var frame_sat: Array[float] = []
	var base_opaque := 0
	var base_sat := 0.0
	if mode == "burn" or mode == "cast":
		for i in range(n):
			var fimg := _fx_frame_image(source_frames[i])
			if fimg == null:
				continue
			if mode == "burn" and i == 0:
				for y in range(16, 96):
					for x in range(16, 72):
						var p0 := fimg.get_pixel(x, y)
						if p0.a > 0.1:
							palette[_fx_key(p0)] = true
			if mode == "cast":
				var cnt := 0
				var ssum := 0.0
				for y in range(16, 96):
					for x in range(16, 72):
						var p := fimg.get_pixel(x, y)
						if p.a > 0.1:
							cnt += 1
							var mx: float = maxf(p.r, maxf(p.g, p.b))
							var mn: float = minf(p.r, minf(p.g, p.b))
							ssum += (mx - mn) / maxf(mx, 0.001)
				frame_opaque.append(cnt)
				frame_sat.append(ssum / maxf(1.0, float(cnt)))
				if i == 0:
					base_opaque = cnt
					base_sat = frame_sat[i]

	var flip_front_start := n / 2 if mode == "flip" else 9999
	for i in range(n):
		var src: Texture2D = source_frames[i]
		if src == null:
			continue
		if mode == "flip" and i < flip_front_start:
			result.append(src)
			continue
		if mode == "cast" and i < frame_opaque.size() and frame_opaque[i] < int(base_opaque * 0.15):
			result.append(src)
			continue
		var bimg := _fx_frame_image(src)
		if bimg == null:
			result.append(src)
			continue
		var out: Image = bimg.duplicate()
		var flash := 0.0
		if mode == "cast" and i < frame_sat.size():
			flash = clampf((base_sat - frame_sat[i]) / maxf(0.05, base_sat * 0.62), 0.0, 1.0)
		for y in range(16, 96):
			for x in range(16, 72):
				var bp := bimg.get_pixel(x, y)
				var c := cp[(y - 16) * 56 + (x - 16)]
				if mode == "burn":
					if bp.a < 0.02:
						out.set_pixel(x, y, Color(0, 0, 0, 0))
					elif palette.has(_fx_key(bp)):
						out.set_pixel(x, y, Color(c.r, c.g, c.b, bp.a * c.a))
				else:
					if bp.a < 0.02:
						continue
					if mode == "cast" and flash > 0.001:
						out.set_pixel(x, y, Color(
							lerpf(c.r, bp.r, flash),
							lerpf(c.g, bp.g, flash),
							lerpf(c.b, bp.b, flash),
							bp.a * lerpf(c.a, 1.0, flash)
						))
					else:
						out.set_pixel(x, y, Color(c.r, c.g, c.b, bp.a * c.a))
		var tex_out := ImageTexture.create_from_image(out)
		result.append(tex_out)
	if _fx_tex_cache.size() > 16:
		_fx_tex_cache.clear()
	_fx_tex_cache[cache_key] = result
	return result

func _composite_burn_frames(card: CardData) -> Array[Texture2D]:
	_ensure_burn_frames()
	return _composite_card_frames(card, _burn_frames, "burn")

func _burn_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _burn_frames.size():
		overlay.texture = _burn_frames[i]

func _ensure_cast_frames() -> void:
	if not _cast_frames.is_empty():
		return
	for i in range(12):
		var t := load("res://assets/sprites/HUD/cards/cast/frames/cast_%02d.png" % i) as Texture2D
		if t != null:
			_cast_frames.append(t)

func _play_card_cast(at: Vector2, card_size: Vector2, card: CardData = null, step: float = 0.05) -> void:
	_ensure_cast_frames()
	var frames: Array = _cast_frames
	if card != null:
		var comp := _composite_card_frames(card, _cast_frames, "cast")
		if not comp.is_empty():
			frames = comp
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("shoot_magic", 0.05, -6.0)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	for i in range(frames.size()):
		tw.tween_callback(_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _frame_at_custom(overlay: TextureRect, frames: Array, i: int) -> void:
	if is_instance_valid(overlay) and i >= 0 and i < frames.size():
		overlay.texture = frames[i]

func _ensure_card_flip_frames() -> void:
	if not _card_flip_frames.is_empty():
		return
	for i in range(12):
		var t := load("res://assets/sprites/HUD/cards/flip_crimson/frames/flip_crimson_%02d.png" % i) as Texture2D
		if t != null:
			_card_flip_frames.append(t)

func _play_card_flip(at: Vector2, card_size: Vector2, card: CardData = null, step: float = 0.048) -> void:
	_ensure_card_flip_frames()
	var frames: Array = _card_flip_frames
	if card != null:
		var comp := _composite_card_frames(card, _card_flip_frames, "flip")
		if not comp.is_empty():
			frames = comp
	if frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_SCALE
	overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := card_size.x / 56.0
	overlay.size = Vector2(88.0, 112.0) * scale
	overlay.position = at - Vector2(16.0, 16.0) * scale
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300
	add_child(overlay)
	AudioManager.play("card_flip_1", 0.05, -5.0)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	for i in range(frames.size()):
		tw.tween_callback(_frame_at_custom.bind(overlay, frames, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _play_card_place_flip(placed_slot: int, card: CardData = null) -> void:
	var card_sz := PLACED_CARD_FX_SIZE
	var fx_at := _slot_fx_at(placed_slot, card_sz)
	_play_card_flip(fx_at, card_sz, card, 0.025)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_interval(0.28)
	tw.tween_callback(_play_card_cast.bind(fx_at, card_sz, card, 0.026))


func _card_flip_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _card_flip_frames.size():
		overlay.texture = _card_flip_frames[i]

func _ensure_level_up_frames() -> void:
	if not _level_up_frames.is_empty():
		return
	for i in range(8):
		var t := load("res://assets/sprites/HUD/notifications/level_up/frames/level_up_%02d.png" % i) as Texture2D
		if t != null:
			_level_up_frames.append(t)

func _play_level_up_banner() -> void:
	_ensure_level_up_frames()
	if _level_up_frames.is_empty():
		return
	var overlay := TextureRect.new()
	overlay.texture = _level_up_frames[0]
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var w := 400.0
	var h := 120.0
	overlay.size = Vector2(w, h)
	overlay.position = Vector2((_vp_size().x - w) * 0.5, 90.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 350
	add_child(overlay)
	AudioManager.play("wave_clear", 0.0, -4.0)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	var step := 0.07
	for i in range(_level_up_frames.size()):
		tw.tween_callback(_level_up_frame_at.bind(overlay, i)).set_delay(step if i > 0 else 0.0)
	tw.tween_interval(0.8)
	tw.tween_property(overlay, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

func _level_up_frame_at(overlay: TextureRect, i: int) -> void:
	if is_instance_valid(overlay) and i < _level_up_frames.size():
		overlay.texture = _level_up_frames[i]

func _setup_extra_ui() -> void:
	var panel_sb := _make_pixel_stylebox(TEX_PANEL, 4)
	_setup_active_relic_hud_bar()

	for lbl in [$TopBar/WaveLabel, $TopBar/ChipsLabel, $TopBar/HandStatusLabel]:
		lbl.add_theme_font_size_override("font_size", 8)

	var icon_empty_sb := StyleBoxEmpty.new()
	var icon_hover_sb := StyleBoxEmpty.new()

	draw_button.text = ""
	draw_button.icon = null
	draw_button.custom_minimum_size = Vector2(132.0, 168.0)
	draw_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(draw_button, icon_empty_sb, icon_hover_sb)
	draw_stack = Control.new()
	draw_stack.position = Vector2(3.0, 6.0)
	draw_stack.size = Vector2(126.0, 162.0)
	draw_stack.pivot_offset = Vector2(36.0, 48.0)
	draw_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_button.add_child(draw_stack)
	for i in range(1):
		var layer := TextureRect.new()
		layer.texture = TEX_HUD_DECK
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_SCALE
		layer.size = Vector2(108.0, 144.0)
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.visible = false
		layer.z_index = -i
		draw_stack.add_child(layer)
		draw_layers.append(layer)

	var is_mob_deck := _is_mobile()
	_deck_badge_panel = PanelContainer.new()
	_deck_badge_panel.position = Vector2(-10.0, -28.0) if is_mob_deck else Vector2(-4.0, -24.0)
	_deck_badge_panel.size = Vector2(146.0, 32.0) if is_mob_deck else Vector2(114.0, 24.0)
	_deck_badge_panel.z_index = 8
	_deck_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_deck_badge_panel.add_theme_stylebox_override("panel", _make_nb_wide_plaque_sb(8.0, 3.0, 8.0, 3.0))
	draw_button.add_child(_deck_badge_panel)

	deck_count_label = Label.new()
	deck_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deck_count_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	deck_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	deck_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	deck_count_label.add_theme_font_override("font", FONT_HUD)
	deck_count_label.add_theme_font_size_override("font_size", 14 if is_mob_deck else 11)
	deck_count_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.34))
	deck_count_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.01))
	deck_count_label.add_theme_constant_override("outline_size", 3)
	deck_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_deck_badge_panel.add_child(deck_count_label)

	fusion_button.text = ""
	fusion_button.icon = null
	fusion_button.expand_icon = false
	fusion_button.custom_minimum_size = Vector2(108.0, 144.0)
	fusion_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_icon_button_style(fusion_button, icon_empty_sb, icon_empty_sb)
	fusion_button.mouse_filter = Control.MOUSE_FILTER_PASS
	fusion_button.visible = true

	start_wave_button = Button.new()
	start_wave_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	start_wave_button.add_theme_font_size_override("font_size", 8)
	start_wave_button.pressed.connect(_on_start_wave_pressed)
	$TopBar.add_child(start_wave_button)
	
	sell_zone_panel = TextureRect.new()
	sell_zone_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sell_zone_panel.stretch_mode = TextureRect.STRETCH_SCALE
	sell_zone_panel.custom_minimum_size = Vector2(168.0, 168.0)
	sell_zone_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sell_zone_panel.tooltip_text = "Drop a card or unit here to sell for Gold (scales with Rank & Tier)"
	sell_zone_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	sell_zone_panel.modulate = SELL_IDLE_MOD
	sell_zone_panel.mouse_entered.connect(func(): sell_zone_panel.modulate = SELL_HOVER_MOD)
	sell_zone_panel.mouse_exited.connect(func():
		if _dragging_idx == -1:
			sell_zone_panel.modulate = SELL_IDLE_MOD
	)
	add_child(sell_zone_panel)

	var sell_lbl := Label.new()
	sell_lbl.text = ""
	sell_lbl.position = Vector2(0.0, 141.0)
	sell_lbl.size = Vector2(168.0, 24.0)
	sell_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sell_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sell_lbl.add_theme_font_size_override("font_size", 9)
	sell_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.4))
	sell_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03))
	sell_lbl.add_theme_constant_override("outline_size", 4)
	sell_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sell_zone_panel.add_child(sell_lbl)

	hand_container.custom_minimum_size = Vector2(346, 114)
	hand_container.size = Vector2(346, 114)
	hand_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand_container.z_index = 5

	_merge_combo_outline = Panel.new()
	_merge_combo_outline.visible = false
	_merge_combo_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_combo_outline.z_index = 20
	var merge_sb := StyleBoxFlat.new()
	merge_sb.bg_color = Color(1.0, 1.0, 1.0, 0.05)
	merge_sb.border_color = Color(1.0, 1.0, 1.0, 0.96)
	merge_sb.set_border_width_all(2)
	merge_sb.set_corner_radius_all(4)
	_merge_combo_outline.add_theme_stylebox_override("panel", merge_sb)
	hand_container.add_child(_merge_combo_outline)

	_setup_inspect_drop_slot()
	_setup_tactics_dock()
	_setup_inspector_sidebar()
	_setup_boss_buff_modal()
	_setup_fusion_confirm_modal()
	_setup_stamina_bar()
	_setup_table()
	_place_table_integrations()
	_setup_shop_sidebar()
	_setup_codex_sidebar()
	_setup_leaderboard_sidebar()
	_setup_settings_sidebar()
	_setup_hud_frame()
	_setup_speed_button()
	_setup_merge_banner()
	_setup_tooltip_theme()
	_layout_active_relic_panel()
	_setup_arena_tutorial()
	if table_rect and is_instance_valid(table_rect) and hud_frame and is_instance_valid(hud_frame):
		move_child(table_rect, hud_frame.get_index() + 1)

func _make_hud_slice(region: Rect2, dst_pos: Vector2, dst_size: Vector2) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = TEX_HUD_FRAME
	atlas.region = region
	var tr := TextureRect.new()
	tr.texture = atlas
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = dst_pos
	tr.size = dst_size
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _add_hud_band_slices(vp_w: float, nat_y: float, nat_h: float, dst_y: float, dst_h: float) -> void:
	if vp_w <= 962.0:
		_hud_add_row(Rect2(0.0, nat_y, TEX_HUD_FRAME.get_size().x, nat_h), Vector2(0.0, dst_y), Vector2(vp_w, dst_h))
	else:
		var ox := (vp_w - 960.0) * 0.5
		var nat_w := TEX_HUD_FRAME.get_size().x
		var sx := nat_w / 960.0
		var tx_l := roundf(55.0 * sx)
		var tx_br_l := roundf(84.0 * sx) - tx_l
		var tx_center := roundf(905.0 * sx) - tx_l
		var tx_br_rx := roundf(876.0 * sx)
		var tx_br_rw := roundf(905.0 * sx) - tx_br_rx
		var tx_rx := roundf(905.0 * sx)
		_hud_add_row(Rect2(0.0, nat_y, tx_l, nat_h), Vector2(0.0, dst_y), Vector2(55.0, dst_h))
		_hud_add_row(Rect2(tx_l, nat_y, tx_br_l, nat_h), Vector2(55.0, dst_y), Vector2(ox, dst_h))
		_hud_add_row(Rect2(tx_l, nat_y, tx_center, nat_h), Vector2(55.0 + ox, dst_y), Vector2(850.0, dst_h))
		_hud_add_row(Rect2(tx_br_rx, nat_y, tx_br_rw, nat_h), Vector2(905.0 + ox, dst_y), Vector2(ox, dst_h))
		_hud_add_row(Rect2(tx_rx, nat_y, nat_w - tx_rx, nat_h), Vector2(vp_w - 55.0, dst_y), Vector2(55.0, dst_h))


func _hud_add_row(region: Rect2, dst_pos: Vector2, dst_size: Vector2) -> void:
	if hud_frame == null or not is_instance_valid(hud_frame):
		return
	hud_frame.add_child(_make_hud_slice(region, dst_pos, dst_size))


func _rebuild_hud_frame_slices() -> void:
	var vp := _vp_size()
	if hud_frame == null or not is_instance_valid(hud_frame):
		hud_frame = Control.new()
		hud_frame.name = "HUDFrame"
		hud_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		hud_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_frame.z_index = 0
		add_child(hud_frame)
	for ch in hud_frame.get_children():
		ch.queue_free()

	var nat := TEX_HUD_FRAME.get_size()
	var sy := nat.y / 540.0
	if vp.y <= 542.0:
		_add_hud_band_slices(vp.x, 0.0, nat.y, 0.0, vp.y)
	else:
		# Keep top plaques/orb and bottom stone ledge at native 1:1 pixel height on taller tablet aspects; stretch only middle side-pillar stone courses.
		var n_top := roundf(182.0)
		var n_torch0 := roundf(258.0)
		var n_torch1 := roundf(410.0)
		var n_bot0 := roundf(690.0)
		var h_top := n_top / sy
		var h_torch := (n_torch1 - n_torch0) / sy
		var h_bot := (nat.y - n_bot0) / sy
		var torch_y := (n_torch0 / sy) + (vp.y - 540.0) * 0.5
		var bot_y := vp.y - h_bot
		_add_hud_band_slices(vp.x, 0.0, n_top, 0.0, h_top)
		_add_hud_band_slices(vp.x, n_top, n_torch0 - n_top, h_top, maxf(1.0, torch_y - h_top))
		_add_hud_band_slices(vp.x, n_torch0, n_torch1 - n_torch0, torch_y, h_torch)
		_add_hud_band_slices(vp.x, n_torch1, n_bot0 - n_torch1, torch_y + h_torch, maxf(1.0, bot_y - (torch_y + h_torch)))
		_add_hud_band_slices(vp.x, n_bot0, nat.y - n_bot0, bot_y, h_bot)


func _setup_hud_frame() -> void:
	var vp := _vp_size()
	var cx := _cx_off()
	var bot := _bot_off()
	_rebuild_hud_frame_slices()
	_setup_hud_torch_fx()

	var is_mob := _is_mobile()
	$TopBar.visible = false
	_place_label_in_rect(wave_label, Rect2(HUD_WAVE_RECT.position + cx, HUD_WAVE_RECT.size), 13 if is_mob else 11, Color(1.0, 0.93, 0.78))
	_place_label_in_rect(chips_label, Rect2(HUD_GOLD_RECT.position + cx, HUD_GOLD_RECT.size), 13 if is_mob else 11, Color(1.0, 0.86, 0.4))

	if wave_type_label == null or not is_instance_valid(wave_type_label):
		wave_type_label = Label.new()
		wave_type_label.z_index = 12
		add_child(wave_type_label)
	_place_label_in_rect(wave_type_label, Rect2(HUD_WAVE_TYPE_RECT.position + cx, HUD_WAVE_TYPE_RECT.size), 12 if is_mob else 10, Color(0.92, 0.90, 0.82))
	var init_wave := 1
	var init_max := 10
	if wave_spawner != null:
		init_wave = maxi(1, wave_spawner.current_wave if wave_spawner.is_wave_active else wave_spawner.current_wave + 1)
		init_max = wave_spawner.max_waves
	_update_wave_label(init_wave, init_max)
	_update_wave_type_label(init_wave)
	if enemy_feed_label == null or not is_instance_valid(enemy_feed_label):
		enemy_feed_label = Label.new()
		enemy_feed_label.z_index = 12
		enemy_feed_label.theme = GameConfig.get_tooltip_theme()
		add_child(enemy_feed_label)
	_place_label_in_rect(enemy_feed_label, Rect2(HUD_ENEMY_FEED_RECT.position + cx, HUD_ENEMY_FEED_RECT.size), 12 if is_mob else 10, Color(0.92, 0.88, 0.78))
	enemy_feed_label.mouse_filter = Control.MOUSE_FILTER_PASS
	if wave_spawner != null:
		_on_enemy_count_changed(wave_spawner.alive_enemy_count, wave_spawner.wave_dead_count, wave_spawner.wave_spawned_count)
	else:
		_on_enemy_count_changed(0, 0, 0)
	_setup_run_buffs_bar()
	_setup_castle_siege_hud()

	_hand_home = (Vector2(266.0, 338.0) if is_mob else Vector2(268.0, 368.0)) + cx + Vector2(0.0, bot)
	var hc_size_rel := Vector2(348.0, 128.0) if is_mob else Vector2(346.0, 114.0)
	if hand_container != null and is_instance_valid(hand_container):
		hand_container.custom_minimum_size = hc_size_rel
		hand_container.size = hc_size_rel
	_hand_status_home = (Vector2(290.0, 470.0) if is_mob else Vector2(320.0, 480.0)) + cx + Vector2(0.0, bot)
	var hs_size := Vector2(380.0, 36.0) if is_mob else Vector2(320.0, 28.0)
	var hs_font := 14 if is_mob else 11
	if _hand_status_panel == null or not is_instance_valid(_hand_status_panel):
		_hand_status_panel = PanelContainer.new()
		_hand_status_panel.position = _hand_status_home
		_hand_status_panel.size = hs_size
		_hand_status_panel.z_index = 15
		_hand_status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hand_status_panel.add_theme_stylebox_override("panel", _make_nb_full_sb(TEX_NB_HAND_BAR, 14.0, 3.0, 14.0, 3.0))
		add_child(_hand_status_panel)
	else:
		_hand_status_panel.position = _hand_status_home
		_hand_status_panel.size = hs_size
	if hand_status_label.get_parent() != _hand_status_panel:
		hand_status_label.reparent(_hand_status_panel)
	hand_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_status_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hand_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hand_status_label.add_theme_font_override("font", FONT_HUD)
	hand_status_label.add_theme_font_size_override("font_size", hs_font)
	hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	hand_status_label.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02))
	hand_status_label.add_theme_constant_override("outline_size", 3)
	hand_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand_status_label.clip_text = true
	hand_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	var hc_size := Vector2(348.0, 128.0) if is_mob else Vector2(346.0, 114.0)
	if hand_container.get_parent() != self:
		hand_container.reparent(self)
	hand_container.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hand_container.position = _hand_home
	hand_container.size = hc_size
	hand_container.custom_minimum_size = hc_size
	hand_container.z_index = 5

	if start_wave_button.get_parent() != self:
		start_wave_button.reparent(self)
	start_wave_button.position = HUD_START_RECT.position + cx
	start_wave_button.size = HUD_START_RECT.size
	start_wave_button.custom_minimum_size = HUD_START_RECT.size
	start_wave_button.pivot_offset = HUD_START_RECT.size * 0.5
	start_wave_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var orb_empty := StyleBoxEmpty.new()
	for state in ["normal", "pressed", "focus", "disabled", "hover"]:
		start_wave_button.add_theme_stylebox_override(state, orb_empty)
	_orb_dim = ColorRect.new()
	_orb_dim.position = Vector2(15.0, 10.0)
	_orb_dim.size = Vector2(78.0, 74.0)
	_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)
	_orb_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_wave_button.add_child(_orb_dim)
	_setup_start_orb_fx()
	start_wave_button.mouse_entered.connect(func():
		if start_wave_button.disabled or not is_prep_phase:
			return
		AudioManager.play("ui_hover", 0.04, -14.0)
		_tween_orb_hover(1.0, 0.16)
	)
	start_wave_button.mouse_exited.connect(func():
		_tween_orb_hover(0.0, 0.22)
	)

	shop_button.icon = null
	shop_button.text = ""
	shop_button.focus_mode = Control.FOCUS_NONE
	shop_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shop_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shop_button.mouse_entered.connect(func(): _tween_button_scale(shop_button, 1.06))
	shop_button.mouse_exited.connect(func(): _tween_button_scale(shop_button, 1.0))

func _setup_start_orb_fx() -> void:
	if _orb_fx_rect != null and is_instance_valid(_orb_fx_rect):
		_orb_fx_rect.queue_free()
	var orb_sh := Shader.new()
	orb_sh.code = """
shader_type canvas_item;
render_mode blend_add;

uniform float time_sec = 0.0;
uniform float prep_active = 1.0;
uniform float hover_amt = 0.0;
uniform float click_amt = 0.0;

void fragment() {
	vec2 d = (UV - vec2(0.5, 0.49)) * vec2(1.0, 0.95);
	float dist = length(d) * 2.0; // 0 center, ~0.76 orb glass rim, 1.0 outer halo
	float ang = atan(d.y, d.x);

	// Keep the central "START WAVE" lettering crisp by biasing swirl & glow toward the crystal perimeter
	float text_safe = smoothstep(0.24, 0.64, dist);
	float inside = smoothstep(0.84, 0.60, dist);
	float swirl_a = 0.5 + 0.5 * sin(ang * 3.0 - time_sec * (2.4 + hover_amt * 3.8) + dist * 7.0);
	float swirl_b = 0.5 + 0.5 * cos(ang * 5.0 + time_sec * (2.8 + hover_amt * 2.2) - dist * 5.0);
	float breath = 0.55 + 0.45 * sin(time_sec * 2.6);

	float amb = inside * text_safe * (0.05 + 0.06 * breath + 0.05 * swirl_a) * prep_active;
	float hov_swirl = inside * text_safe * hover_amt * (0.14 + 0.28 * swirl_a * swirl_b);

	// Crisp glowing cyan-gold arcane ring along the crystal edge + rotating sparkle glints
	float rim = exp(-pow((dist - 0.77) * 20.0, 2.0)) * (0.14 * breath * prep_active + hover_amt * 0.62);
	float outer_halo = exp(-pow((dist - 0.86) * 10.0, 2.0)) * hover_amt * 0.28;
	float glint = pow(max(0.0, sin(ang * 4.0 + time_sec * 4.4)), 8.0) * rim * (0.45 + hover_amt * 1.1);
	float opp_glint = pow(max(0.0, cos(ang * 6.0 - time_sec * 3.6)), 10.0) * hover_amt * rim * 0.75;

	// Click activation: crisp expanding shockwave ring + 8 radial starburst rays (click_amt: 1.0 -> 0.0)
	float progress = 1.0 - click_amt;
	float wave_r = mix(0.22, 1.05, progress);
	float shock = exp(-pow((dist - wave_r) * 16.0, 2.0)) * click_amt * 0.95;
	float wave_r2 = mix(0.10, 0.86, clamp(progress * 1.25, 0.0, 1.0));
	float shock2 = exp(-pow((dist - wave_r2) * 20.0, 2.0)) * click_amt * 0.60;
	float rays = pow(max(0.0, cos(ang * 8.0 + progress * 1.4)), 6.0) * smoothstep(0.18, 0.45, dist) * smoothstep(1.06, 0.62, dist) * click_amt * 0.75;

	float total = clamp(amb + hov_swirl + rim + outer_halo + glint + opp_glint + shock + shock2 + rays, 0.0, 1.0);
	if (total <= 0.005) {
		discard;
	}
	vec3 cyan_col = vec3(0.26, 0.88, 1.0);
	vec3 gold_col = vec3(1.0, 0.86, 0.36);
	vec3 col = mix(cyan_col, gold_col, clamp(rim * 0.85 + glint * 1.2 + shock * 0.75 + rays * 0.9, 0.0, 1.0));
	COLOR = vec4(col, total);
}
"""
	_orb_fx_rect = ColorRect.new()
	_orb_fx_rect.name = "StartOrbFX"
	_orb_fx_rect.position = Vector2(421.0, -2.0) + _cx_off()
	_orb_fx_rect.size = Vector2(120.0, 114.0)
	_orb_fx_rect.pivot_offset = Vector2(60.0, 55.0)
	_orb_fx_rect.color = Color.WHITE
	_orb_fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_orb_fx_rect.z_index = 2
	_orb_fx_mat = ShaderMaterial.new()
	_orb_fx_mat.shader = orb_sh
	_orb_fx_mat.set_shader_parameter("time_sec", 0.01)
	_orb_fx_mat.set_shader_parameter("prep_active", 1.0 if is_prep_phase else 0.0)
	_orb_fx_mat.set_shader_parameter("hover_amt", 0.0)
	_orb_fx_mat.set_shader_parameter("click_amt", 0.0)
	_orb_fx_rect.material = _orb_fx_mat
	add_child(_orb_fx_rect)


func _tween_orb_hover(target: float, dur: float) -> void:
	if _orb_hover_tween != null and _orb_hover_tween.is_valid():
		_orb_hover_tween.kill()
	var start_v := _orb_hover_amt
	_orb_hover_tween = create_tween()
	_orb_hover_tween.set_ignore_time_scale(true)
	_orb_hover_tween.tween_method(func(v: float):
		_orb_hover_amt = v
		if _orb_fx_mat != null:
			_orb_fx_mat.set_shader_parameter("hover_amt", v)
	, start_v, target, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _trigger_orb_click_fx() -> void:
	_orb_click_elapsed = 0.0
	_orb_click_amt = 1.0
	_orb_pulse_scale = 0.90
	if _orb_fx_mat != null:
		_orb_fx_mat.set_shader_parameter("click_amt", 1.0)


func _place_label_in_rect(lbl: Label, rect: Rect2, font_size: int, color: Color) -> void:
	if lbl.get_parent() != self:
		lbl.reparent(self)
	lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	lbl.position = rect.position
	lbl.size = rect.size
	lbl.custom_minimum_size = Vector2.ZERO
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _update_wave_label(w: int, m: int) -> void:
	if wave_label == null or not is_instance_valid(wave_label):
		return
	var mode_txt := ""
	if GameConfig.mode == GameConfig.MODE_INFINITY:
		mode_txt = "  -  INFINITY"
	elif GameConfig.mode == GameConfig.MODE_TOWER:
		mode_txt = "  -  TOWER"
	else:
		mode_txt = "  -  " + GameConfig.difficulty_label()
	if GameConfig.mode == GameConfig.MODE_INFINITY or m <= 0 or m > 1000:
		wave_label.text = "WAVE %d%s" % [maxi(1, w), mode_txt]
	else:
		wave_label.text = "WAVE %d/%d%s" % [maxi(1, w), m, mode_txt]


func _update_wave_type_label(wave_num: int) -> void:
	if wave_type_label == null or not is_instance_valid(wave_type_label):
		return
	var w := maxi(1, wave_num)
	if w % 10 == 0:
		wave_type_label.text = "BOSS"
		wave_type_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.30))
	elif w % 5 == 0:
		wave_type_label.text = "ELITES"
		wave_type_label.add_theme_color_override("font_color", Color(1.0, 0.68, 0.25))
	else:
		wave_type_label.text = "UNDERLINGS"
		wave_type_label.add_theme_color_override("font_color", Color(0.92, 0.90, 0.82))

func _on_enemy_count_changed(alive_count: int, dead_count: int, spawned_total: int) -> void:
	if enemy_feed_label == null or not is_instance_valid(enemy_feed_label):
		return
	enemy_feed_label.text = "ENEMIES: %d" % alive_count
	var col := Color(1.0, 0.72, 0.44) if alive_count > 0 else Color(0.92, 0.88, 0.78)
	enemy_feed_label.add_theme_color_override("font_color", col)
	enemy_feed_label.tooltip_text = "Live Enemies: %d\nSpawned: %d  |  Defeated: %d" % [alive_count, spawned_total, dead_count]

func _setup_run_buffs_bar() -> void:
	if _run_buffs_bar != null and is_instance_valid(_run_buffs_bar):
		_refresh_run_buffs_ui()
		return
	var is_mob_rb_init := _is_mobile()
	_run_buffs_bar = HBoxContainer.new()
	_run_buffs_bar.name = "RunBuffsBar"
	_run_buffs_bar.position = Vector2(562.0 if is_mob_rb_init else 566.0, 109.0) + _cx_off()
	_run_buffs_bar.size = Vector2(292.0 if is_mob_rb_init else 300.0, 24.0)
	_run_buffs_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_run_buffs_bar.add_theme_constant_override("separation", 5)
	_run_buffs_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_run_buffs_bar.z_index = 25
	_run_buffs_bar.visible = false
	add_child(_run_buffs_bar)
	_refresh_run_buffs_ui()

func _refresh_run_buffs_ui() -> void:
	if _run_buffs_bar == null or not is_instance_valid(_run_buffs_bar):
		return
	for ch in _run_buffs_bar.get_children():
		ch.queue_free()
	if board_manager == null:
		_run_buffs_bar.visible = false
		return
	var chosen: Array = board_manager.active_run_buffs.get("chosen_buffs", [])
	if chosen.is_empty():
		_run_buffs_bar.visible = false
		return
	var counts: Dictionary = {}
	var order: Array[String] = []
	for raw_id in chosen:
		var bid := str(raw_id)
		if not counts.has(bid):
			counts[bid] = 0
			order.append(bid)
		counts[bid] = int(counts[bid]) + 1
	var desc_by_id: Dictionary = {}
	for b in BOSS_BUFF_POOL:
		desc_by_id[str(b["id"])] = b
	var is_mob_rb := _is_mobile()
	_run_buffs_bar.visible = true
	for i in range(order.size()):
		if i >= 4 and order.size() > 4:
			var rem := order.size() - 4
			var extra_pill := PanelContainer.new()
			extra_pill.custom_minimum_size = Vector2(44.0, 28.0) if is_mob_rb else Vector2(38.0, 24.0)
			extra_pill.theme = GameConfig.get_tooltip_theme()
			extra_pill.mouse_filter = Control.MOUSE_FILTER_STOP
			extra_pill.add_theme_stylebox_override("panel", _make_nb_buff_pill_sb(9.0, 3.0, 9.0, 3.0, Color(1.06, 0.98, 0.80)))
			var tip_lines: Array[String] = []
			for j in range(4, order.size()):
				var obid := order[j]
				var ob: Dictionary = desc_by_id.get(obid, {})
				var cnt_j := int(counts[obid])
				tip_lines.append("%s%s: %s" % [str(ob.get("title", obid)), (" x%d" % cnt_j) if cnt_j > 1 else "", str(ob.get("desc", "")).replace("\n", " ")])
			extra_pill.tooltip_text = "\n".join(tip_lines)
			var elbl := Label.new()
			elbl.text = "+%d" % rem
			elbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			elbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			elbl.add_theme_font_override("font", FONT_HUD)
			elbl.add_theme_font_size_override("font_size", 11 if is_mob_rb else 9)
			elbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
			elbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			extra_pill.add_child(elbl)
			_run_buffs_bar.add_child(extra_pill)
			break
		var bid := order[i]
		var cnt := int(counts[bid])
		var meta: Dictionary = BUFF_BADGE_META.get(bid, { "short": bid.to_upper(), "color": Color(1.0, 0.90, 0.55) })
		var binfo: Dictionary = desc_by_id.get(bid, {})
		var pill := PanelContainer.new()
		pill.custom_minimum_size = Vector2(0.0, 28.0 if is_mob_rb else 24.0)
		pill.theme = GameConfig.get_tooltip_theme()
		pill.mouse_filter = Control.MOUSE_FILTER_STOP
		pill.add_theme_stylebox_override("panel", _make_nb_buff_pill_sb(14.0 if is_mob_rb else 12.0, 4.0 if is_mob_rb else 3.0, 14.0 if is_mob_rb else 12.0, 4.0 if is_mob_rb else 3.0, Color(1.06, 0.98, 0.82)))
		var title_s := str(binfo.get("title", bid))
		var desc_s := str(binfo.get("desc", "")).replace("\n", " ")
		var curse_s := str(binfo.get("curse", "")).replace("\n", " ")
		pill.tooltip_text = "%s%s\n%s%s" % [title_s, (" (x%d)" % cnt) if cnt > 1 else "", desc_s, ("\nCurse: %s" % curse_s) if curse_s != "" else ""]
		var lbl := Label.new()
		lbl.text = "%s%s" % [str(meta["short"]), (" x%d" % cnt) if cnt > 1 else ""]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_HUD)
		lbl.add_theme_font_size_override("font_size", 10 if is_mob_rb else 8)
		lbl.add_theme_color_override("font_color", meta["color"])
		lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
		lbl.add_theme_constant_override("outline_size", 2)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(lbl)
		_run_buffs_bar.add_child(pill)

func _setup_table() -> void:
	table_rect = TextureRect.new()
	table_rect.texture = TEX_TABLE
	table_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	table_rect.stretch_mode = TextureRect.STRETCH_SCALE
	var table_w := TABLE_SCREEN_W
	var table_h := table_w * (TABLE_NATIVE.y / TABLE_NATIVE.x) + 32.0
	var vp := _vp_size()
	_table_home = Vector2(TABLE_SCREEN_X + _cx_off().x, vp.y - table_h)
	table_rect.size = Vector2(table_w, table_h)
	table_rect.position = _table_home + Vector2(0.0, vp.y)
	table_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	table_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table_rect.z_index = 0
	table_rect.visible = true
	add_child(table_rect)
	_table_offset = Vector2(0.0, vp.y)

func _quad_to_screen(quad: Array, scale_vec: Vector2, origin: Vector2 = Vector2.ZERO) -> Array:
	var out: Array = []
	for p in quad:
		out.append(Vector2(p.x * scale_vec.x, p.y * scale_vec.y) + origin)
	return out

func _quad_bbox(pts: Array) -> Rect2:
	var min_p: Vector2 = pts[0]
	var max_p: Vector2 = pts[0]
	for p in pts:
		min_p = Vector2(minf(min_p.x, p.x), minf(min_p.y, p.y))
		max_p = Vector2(maxf(max_p.x, p.x), maxf(max_p.y, p.y))
	return Rect2(min_p, max_p - min_p)

func _set_quad_control(ctrl: Control, quad: Array, scale_vec: Vector2, origin: Vector2 = Vector2.ZERO) -> void:
	var box := _quad_bbox(_quad_to_screen(quad, scale_vec, origin))
	ctrl.rotation = 0.0
	ctrl.position = box.position
	ctrl.size = box.size
	ctrl.custom_minimum_size = box.size
	ctrl.pivot_offset = box.size * 0.5

func _get_quad_shader() -> Shader:
	if _quad_shader == null:
		_quad_shader = Shader.new()
		_quad_shader.code = QUAD_SHADER_CODE
	return _quad_shader

func _make_quad_material(pts: Array, origin: Vector2, node_size: Vector2) -> ShaderMaterial:
	var local: Array = []
	for p in pts:
		local.append(p - origin)
	var h := _homography_from_unit_square(local[0], local[1], local[2], local[3])
	var mat := ShaderMaterial.new()
	mat.shader = _get_quad_shader()
	var inv := _invert_3x3(h)
	mat.set_shader_parameter("h0", Vector3(inv[0], inv[1], inv[2]))
	mat.set_shader_parameter("h1", Vector3(inv[3], inv[4], inv[5]))
	mat.set_shader_parameter("h2", Vector3(inv[6], inv[7], inv[8]))
	mat.set_shader_parameter("node_size", node_size)
	return mat

func _homography_from_unit_square(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2) -> Array:
	var dx1 := p1.x - p2.x
	var dx2 := p3.x - p2.x
	var dx3 := p0.x - p1.x + p2.x - p3.x
	var dy1 := p1.y - p2.y
	var dy2 := p3.y - p2.y
	var dy3 := p0.y - p1.y + p2.y - p3.y
	var a: float
	var b: float
	var c: float
	var d: float
	var e: float
	var f: float
	var g := 0.0
	var h := 0.0
	if absf(dx3) < 0.00001 and absf(dy3) < 0.00001:
		a = p1.x - p0.x
		b = p3.x - p0.x
		c = p0.x
		d = p1.y - p0.y
		e = p3.y - p0.y
		f = p0.y
	else:
		var det := dx1 * dy2 - dx2 * dy1
		g = (dx3 * dy2 - dx2 * dy3) / det
		h = (dx1 * dy3 - dx3 * dy1) / det
		a = p1.x - p0.x + g * p1.x
		b = p3.x - p0.x + h * p3.x
		c = p0.x
		d = p1.y - p0.y + g * p1.y
		e = p3.y - p0.y + h * p3.y
		f = p0.y
	return [a, d, g, b, e, h, c, f, 1.0]

func _invert_3x3(m: Array) -> Array:
	var m00: float = m[0]
	var m01: float = m[3]
	var m02: float = m[6]
	var m10: float = m[1]
	var m11: float = m[4]
	var m12: float = m[7]
	var m20: float = m[2]
	var m21: float = m[5]
	var m22: float = m[8]
	var det := m00 * (m11 * m22 - m12 * m21) - m01 * (m10 * m22 - m12 * m20) + m02 * (m10 * m21 - m11 * m20)
	if absf(det) < 0.0000001:
		det = 0.0000001
	var i00 := (m11 * m22 - m12 * m21) / det
	var i01 := -(m01 * m22 - m02 * m21) / det
	var i02 := (m01 * m12 - m02 * m11) / det
	var i10 := -(m10 * m22 - m12 * m20) / det
	var i11 := (m00 * m22 - m02 * m20) / det
	var i12 := -(m00 * m12 - m02 * m10) / det
	var i20 := (m10 * m21 - m11 * m20) / det
	var i21 := -(m00 * m21 - m01 * m20) / det
	var i22 := (m00 * m11 - m01 * m10) / det
	return [i00, i10, i20, i01, i11, i21, i02, i12, i22]

func _mul_3x3(a: Array, b: Array) -> Array:
	var out: Array = []
	for col in range(3):
		for row in range(3):
			var v := 0.0
			for k in range(3):
				v += float(a[k * 3 + row]) * float(b[col * 3 + k])
			out.append(v)
	return out

func _apply_h(m: Array, p: Vector2) -> Vector2:
	var x: float = m[0] * p.x + m[3] * p.y + m[6]
	var y: float = m[1] * p.x + m[4] * p.y + m[7]
	var w: float = m[2] * p.x + m[5] * p.y + m[8]
	if absf(w) < 0.00001:
		w = 0.00001
	return Vector2(x / w, y / w)

func _place_table_integrations() -> void:
	var f := Vector2(table_rect.size.x / TABLE_NATIVE.x, table_rect.size.y / TABLE_NATIVE.y)
	var origin := _table_home
	if draw_button.get_parent() != self:
		draw_button.reparent(self)
	if fusion_button.get_parent() != self:
		fusion_button.reparent(self)
	if sell_zone_panel.get_parent() != self:
		sell_zone_panel.reparent(self)
	draw_button.z_index = 1
	fusion_button.z_index = 1
	sell_zone_panel.z_index = 1

	if _white_tex == null:
		var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white_tex = ImageTexture.create_from_image(img)

	var slot_pts := _quad_to_screen(TABLE_CARD_QUAD, f, origin)
	var deck_size := Vector2(TEX_HUD_DECK.get_width(), TEX_HUD_DECK.get_height())
	var h_tf := _homography_from_unit_square(DECK_SRC_QUAD[0], DECK_SRC_QUAD[1], DECK_SRC_QUAD[2], DECK_SRC_QUAD[3])
	var h_slot := _homography_from_unit_square(slot_pts[0], slot_pts[1], slot_pts[2], slot_pts[3])
	var tex_to_screen := _mul_3x3(h_slot, _invert_3x3(h_tf))
	var card_pts := [
		_apply_h(tex_to_screen, Vector2(0, 0)),
		_apply_h(tex_to_screen, Vector2(deck_size.x, 0)),
		_apply_h(tex_to_screen, Vector2(deck_size.x, deck_size.y)),
		_apply_h(tex_to_screen, Vector2(0, deck_size.y)),
	]
	var card_box := _quad_bbox(card_pts)
	var card_mat := _make_quad_material(card_pts, card_box.position, card_box.size)
	_card_mat = card_mat
	_card_box_size = card_box.size
	_draw_home = card_box.position
	draw_button.position = _draw_home
	draw_button.size = card_box.size
	draw_button.custom_minimum_size = card_box.size
	draw_button.pivot_offset = card_box.size * 0.5
	if _deck_badge_panel != null and is_instance_valid(_deck_badge_panel):
		var is_mob_tbl := _is_mobile()
		var bw := maxf(card_box.size.x + (32.0 if is_mob_tbl else 14.0), 146.0 if is_mob_tbl else 118.0)
		var bh := 32.0 if is_mob_tbl else 24.0
		_deck_badge_panel.position = Vector2((card_box.size.x - bw) * 0.5, -bh - 2.0)
		_deck_badge_panel.size = Vector2(bw, bh)
	draw_button.rotation = 0.0
	draw_button.clip_contents = false
	draw_stack.position = Vector2.ZERO
	draw_stack.size = card_box.size
	draw_stack.pivot_offset = card_box.size * 0.5
	draw_stack.rotation = 0.0
	draw_stack.clip_contents = false
	for layer in draw_layers:
		layer.position = Vector2.ZERO
		layer.size = card_box.size
		layer.material = card_mat

	_set_quad_control(fusion_button, TABLE_MERGE_QUAD, f, origin)
	_fusion_home = fusion_button.position
	if merge_hover == null or not is_instance_valid(merge_hover):
		merge_hover = TextureRect.new()
		merge_hover.texture = _white_tex
		merge_hover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		merge_hover.stretch_mode = TextureRect.STRETCH_SCALE
		merge_hover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		merge_hover.modulate = MERGE_LIT_COLOR
		merge_hover.visible = false
		fusion_button.add_child(merge_hover)
		fusion_button.mouse_entered.connect(func():
			merge_hover.modulate = MERGE_HOVER_COLOR
			merge_hover.visible = not fusion_button.disabled
		)
		fusion_button.mouse_exited.connect(func():
			merge_hover.modulate = MERGE_LIT_COLOR
			merge_hover.visible = not fusion_button.disabled
		)
	merge_hover.position = Vector2.ZERO
	merge_hover.size = fusion_button.size
	merge_hover.material = _make_quad_material(_quad_to_screen(TABLE_MERGE_QUAD, f, origin), fusion_button.position, fusion_button.size)

	sell_zone_panel.texture = _white_tex
	_set_quad_control(sell_zone_panel, TABLE_SELL_QUAD, f, origin)
	_sell_home = sell_zone_panel.position
	sell_zone_panel.modulate = SELL_IDLE_MOD
	var sell_pts := _quad_to_screen(TABLE_SELL_QUAD, f, origin)
	sell_zone_panel.material = _make_quad_material(sell_pts, sell_zone_panel.position, sell_zone_panel.size)
	for child in sell_zone_panel.get_children():
		if child is Label:
			child.position = Vector2.ZERO
			child.size = sell_zone_panel.size
	_sync_speed_button_home()


func _sync_speed_button_home() -> void:
	if fusion_button == null or sell_zone_panel == null:
		return
	var is_mob := _is_mobile()
	var btn_sz := speed_button.size if (speed_button != null and is_instance_valid(speed_button)) else (Vector2(116.0, 32.0) if is_mob else Vector2(102.0, 26.0))
	var f := Vector2(table_rect.size.x / TABLE_NATIVE.x, table_rect.size.y / TABLE_NATIVE.y) if (table_rect != null and is_instance_valid(table_rect)) else Vector2(TABLE_SCREEN_W / TABLE_NATIVE.x, (TABLE_SCREEN_W * (TABLE_NATIVE.y / TABLE_NATIVE.x) + 32.0) / TABLE_NATIVE.y)
	var m_pts := _quad_to_screen(TABLE_MERGE_QUAD, f, _table_home)
	var s_pts := _quad_to_screen(TABLE_SELL_QUAD, f, _table_home)
	var sell_top_cx := (float(s_pts[0].x) + float(s_pts[1].x)) * 0.5
	var target_cx := sell_top_cx + (20.0 if is_mob else 16.0)
	var table_rim_y := _table_home.y + 504.0 * f.y
	_speed_home = Vector2(target_cx - btn_sz.x * 0.5, table_rim_y - btn_sz.y - 8.0)
	_speed_down_pos = Vector2(_cx_off().x + (726.0 if is_mob else 748.0), 434.0 + _bot_off())
	if speed_button != null and is_instance_valid(speed_button):
		var k := clampf(_table_offset.y / 90.0, 0.0, 1.0)
		speed_button.position = _speed_home if is_prep_phase else _speed_home.lerp(_speed_down_pos, k)


func _setup_hud_torch_fx() -> void:
	for old_t in [_torch_halo_rect, _torch_flame_rect]:
		if old_t != null and is_instance_valid(old_t):
			old_t.queue_free()
	var flame_shader := Shader.new()
	flame_shader.code = """
shader_type canvas_item;
render_mode blend_add;

uniform float time_sec = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec2 puv = floor(UV * vec2(22.0, 38.0)) / vec2(22.0, 38.0);
	float t = floor(time_sec * 14.0) / 14.0;
	float sway = sin(t * 9.0 + puv.y * 6.5) * 0.14 * (1.0 - puv.y);
	float dx = (puv.x - 0.5 + sway) / mix(0.16, 0.44, puv.y);
	float dy = (1.0 - puv.y);
	float n = vnoise(vec2(puv.x * 5.5, puv.y * 6.0 + t * 5.8));
	float tongue = 1.0 - abs(dx) - dy * 0.72 + (n - 0.5) * 0.52;
	float flame = smoothstep(0.12, 0.46, tongue) * smoothstep(0.0, 0.18, puv.y) * smoothstep(1.0, 0.80, puv.y);

	// Rising glowing pixel sparks
	float spark = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float st = fract(time_sec * 1.15 + fi * 0.37);
		vec2 sp = vec2(0.5 + sin(fi * 4.1 + st * 6.0) * 0.22, 0.78 - st * 0.74);
		float sd = length((puv - sp) * vec2(1.0, 1.7));
		if (sd < 0.075) {
			spark = max(spark, sin(st * 3.14159) * 0.95);
		}
	}

	float val = clamp(flame + spark, 0.0, 1.0);
	if (val <= 0.02) {
		discard;
	}
	vec3 core = vec3(1.0, 0.95, 0.58);
	vec3 mid_c = vec3(1.0, 0.52, 0.12);
	vec3 edge_c = vec3(0.92, 0.18, 0.04);
	vec3 col = val > 0.68 ? mix(mid_c, core, (val - 0.68) / 0.32) : mix(edge_c, mid_c, val / 0.68);
	COLOR = vec4(col, val * 0.92);
}
"""
	var halo_shader := Shader.new()
	halo_shader.code = """
shader_type canvas_item;
render_mode blend_add;

uniform float time_sec = 0.0;

void fragment() {
	vec2 d = (UV - vec2(0.5, 0.52)) * vec2(1.15, 0.82);
	float dist = length(d);
	float flick = 0.80 + 0.14 * sin(time_sec * 11.3) + 0.06 * sin(time_sec * 23.7);
	float rad = clamp(1.0 - dist * 2.0, 0.0, 1.0);
	float glow = pow(rad, 2.2) * 0.36 * flick;
	if (glow <= 0.005) {
		discard;
	}
	COLOR = vec4(1.0, 0.48, 0.12, glow);
}
"""
	var torch_mid_off := maxf(0.0, (_vp_size().y - 540.0) * 0.5)
	_torch_halo_rect = ColorRect.new()
	_torch_halo_rect.position = Vector2(-14.0, 166.0 + torch_mid_off)
	_torch_halo_rect.size = Vector2(92.0, 134.0)
	_torch_halo_rect.color = Color.WHITE
	_torch_halo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_torch_halo_rect.z_index = 2
	_torch_halo_mat = ShaderMaterial.new()
	_torch_halo_mat.shader = halo_shader
	_torch_halo_mat.set_shader_parameter("time_sec", 0.01)
	_torch_halo_rect.material = _torch_halo_mat
	add_child(_torch_halo_rect)

	_torch_flame_rect = ColorRect.new()
	_torch_flame_rect.position = Vector2(18.0, 206.0 + torch_mid_off)
	_torch_flame_rect.size = Vector2(24.0, 44.0)
	_torch_flame_rect.color = Color.WHITE
	_torch_flame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_torch_flame_rect.z_index = 2
	_torch_flame_mat = ShaderMaterial.new()
	_torch_flame_mat.shader = flame_shader
	_torch_flame_mat.set_shader_parameter("time_sec", 0.01)
	_torch_flame_rect.material = _torch_flame_mat
	add_child(_torch_flame_rect)


func _on_viewport_size_changed() -> void:
	_relayout_hud()


func _relayout_hud() -> void:
	if not is_inside_tree():
		return
	var vp := _vp_size()
	var cx := _cx_off()
	var bot := _bot_off()
	var is_mob := _is_mobile()
	_last_layout_vp = vp

	_rebuild_hud_frame_slices()
	var torch_mid_off := maxf(0.0, (vp.y - 540.0) * 0.5)
	if _torch_halo_rect != null and is_instance_valid(_torch_halo_rect):
		_torch_halo_rect.position = Vector2(-14.0, 166.0 + torch_mid_off)
	if _torch_flame_rect != null and is_instance_valid(_torch_flame_rect):
		_torch_flame_rect.position = Vector2(18.0, 206.0 + torch_mid_off)

	if wave_label != null and is_instance_valid(wave_label):
		wave_label.position = HUD_WAVE_RECT.position + cx
	if chips_label != null and is_instance_valid(chips_label):
		chips_label.position = HUD_GOLD_RECT.position + cx
	if wave_type_label != null and is_instance_valid(wave_type_label):
		wave_type_label.position = HUD_WAVE_TYPE_RECT.position + cx
	if enemy_feed_label != null and is_instance_valid(enemy_feed_label):
		enemy_feed_label.position = HUD_ENEMY_FEED_RECT.position + cx
	if start_wave_button != null and is_instance_valid(start_wave_button):
		start_wave_button.position = HUD_START_RECT.position + cx
	if _orb_fx_rect != null and is_instance_valid(_orb_fx_rect):
		_orb_fx_rect.position = Vector2(421.0, -2.0) + cx
	if _run_buffs_bar != null and is_instance_valid(_run_buffs_bar):
		_run_buffs_bar.position = Vector2(562.0 if is_mob else 566.0, 109.0) + cx
		_run_buffs_bar.size = Vector2(292.0 if is_mob else 300.0, 24.0)
	if _stamina_panel != null and is_instance_valid(_stamina_panel):
		var stam_w := _stamina_panel.size.x
		_stamina_home = Vector2(716.0 - stam_w * 0.5, 76.0 if is_mob else 78.0) + cx
		_stamina_panel.position = _stamina_home
	if _castle_hp_panel != null and is_instance_valid(_castle_hp_panel):
		var castle_w := _castle_hp_panel.size.x
		_castle_hp_panel.position = Vector2(248.0 - castle_w * 0.5, 76.0 if is_mob else 78.0) + cx
	if codex_button != null and is_instance_valid(codex_button):
		codex_button.position = Vector2(vp.x - codex_button.size.x, 87.0 if is_mob else 97.0)
	if settings_button != null and is_instance_valid(settings_button):
		settings_button.position = Vector2(vp.x - settings_button.size.x - (4.0 if is_mob else 6.0), 2.0 if is_mob else HUD_SETTINGS_RECT.position.y)
	if shop_button != null and is_instance_valid(shop_button):
		shop_button.position = Vector2(0.0, 127.0 if is_mob else 135.0)
	_layout_active_relic_panel()
	_layout_arena_tutorial()

	if table_rect != null and is_instance_valid(table_rect):
		_table_home = Vector2(TABLE_SCREEN_X + cx.x, vp.y - table_rect.size.y)
		_place_table_integrations()
	_hand_home = (Vector2(266.0, 338.0) if is_mob else Vector2(268.0, 368.0)) + cx + Vector2(0.0, bot)
	var hc_size_rel := Vector2(348.0, 128.0) if is_mob else Vector2(346.0, 114.0)
	if hand_container != null and is_instance_valid(hand_container):
		hand_container.custom_minimum_size = hc_size_rel
		hand_container.size = hc_size_rel
	_hand_status_home = (Vector2(290.0, 470.0) if is_mob else Vector2(320.0, 480.0)) + cx + Vector2(0.0, bot)
	_apply_table_offset(_table_offset)
	if _inspect_drop_slot != null and is_instance_valid(_inspect_drop_slot):
		_inspect_drop_slot.position = (Vector2(20.0, 418.0) if is_mob else Vector2(34.0, 444.0)) + Vector2(0.0, bot)

	var bm_w := 96.0 if is_mob else 78.0
	var g_y := (214.0 if is_mob else 228.0) + maxf(0.0, (vp.y - 540.0) * 0.5)
	if _side_gate_left_btn != null and is_instance_valid(_side_gate_left_btn):
		_side_gate_left_btn.position = Vector2(64.0, g_y)
	if _side_gate_right_btn != null and is_instance_valid(_side_gate_right_btn):
		var right_btn_x := vp.x - bm_w - _side_gate_right_btn.size.x - (16.0 if is_mob else 6.0)
		_side_gate_right_btn.position = Vector2(right_btn_x, g_y)
	_update_enemy_flag_positions()

	if wave_banner != null and is_instance_valid(wave_banner):
		wave_banner.position = (vp - wave_banner.size) * 0.5
	if _error_toast_lbl != null and is_instance_valid(_error_toast_lbl):
		_error_toast_lbl.position = Vector2((vp.x - _error_toast_lbl.size.x) * 0.5, 148.0)
	if _prep_timer_pill != null and is_instance_valid(_prep_timer_pill):
		_prep_timer_pill.position = (Vector2(422.0, 100.0) if is_mob else Vector2(436.0, 100.0)) + cx
		_prep_timer_pill.size = Vector2(122.0, 24.0) if is_mob else Vector2(94.0, 20.0)
	if prep_timer_label != null and is_instance_valid(prep_timer_label):
		prep_timer_label.position = (Vector2(422.0, 100.0) if is_mob else Vector2(436.0, 100.0)) + cx
		prep_timer_label.size = Vector2(122.0, 24.0) if is_mob else Vector2(94.0, 20.0)
	if _cam_lock_pill != null and is_instance_valid(_cam_lock_pill):
		_cam_lock_pill.position = Vector2((vp.x - _cam_lock_pill.size.x) * 0.5, 124.0)
	_rebuild_hand_ui()

func _setup_shop_sidebar() -> void:
	var is_mob := _is_mobile()
	var btn_w := 88.0 if is_mob else 74.0
	var btn_h := 74.0 if is_mob else 64.0
	var notch_d := 10.0 if is_mob else 8.0
	var top_y := 127.0 if is_mob else 135.0

	shop_button = Button.new()
	shop_button.z_index = 100
	shop_button.text = ""
	shop_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shop_button.position = Vector2(0.0, top_y)
	shop_button.size = Vector2(btn_w, btn_h)
	shop_button.pivot_offset = Vector2(0.0, btn_h * 0.5)
	shop_button.tooltip_text = "Shop"
	var shop_empty_sb := StyleBoxEmpty.new()
	shop_button.add_theme_stylebox_override("normal", shop_empty_sb)
	shop_button.add_theme_stylebox_override("hover", shop_empty_sb)
	shop_button.add_theme_stylebox_override("pressed", shop_empty_sb)
	shop_button.add_theme_stylebox_override("focus", shop_empty_sb)
	var shop_flag := BookmarkFlagBgScript.new()
	shop_flag.attach_side = "left"
	shop_flag.notch_depth = notch_d
	shop_flag.ribbon_color = Color(0.32, 0.14, 0.36, 0.96)
	shop_flag.inner_color = Color(0.46, 0.24, 0.50, 0.92)
	shop_flag.border_color = Color(0.94, 0.76, 0.34, 0.98)
	shop_button.add_child(shop_flag)
	var center_x := (4.0 + (btn_w - notch_d - 4.0)) * 0.5
	var icon_sz := 48.0 if is_mob else 42.0
	var shop_icon := TextureRect.new()
	shop_icon.texture = TEX_SHOP_BUTTON
	shop_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shop_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shop_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shop_icon.position = Vector2(roundf(center_x - icon_sz * 0.5), (btn_h - icon_sz) * 0.5)
	shop_icon.size = Vector2(icon_sz, icon_sz)
	shop_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shop_button.add_child(shop_icon)
	_shop_orb_glow_ring = Panel.new()
	_shop_orb_glow_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop_orb_glow_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_orb_glow_ring.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var orb_glow_sb := StyleBoxFlat.new()
	orb_glow_sb.bg_color = Color(0.26, 0.82, 1.0, 0.34)
	orb_glow_sb.border_color = Color(0.62, 0.96, 1.0, 0.98)
	orb_glow_sb.set_border_width_all(3)
	orb_glow_sb.set_corner_radius_all(6)
	orb_glow_sb.shadow_color = Color(0.32, 0.86, 1.0, 0.85)
	orb_glow_sb.shadow_size = 10
	_shop_orb_glow_ring.add_theme_stylebox_override("panel", orb_glow_sb)
	shop_button.add_child(_shop_orb_glow_ring)
	shop_button.pressed.connect(_on_shop_button_pressed)
	add_child(shop_button)

	shop_panel = ShopPanelScript.new()
	shop_panel.setup(wave_spawner)
	shop_panel.shop_opened.connect(_on_shop_opened)
	shop_panel.shop_closed.connect(_on_shop_closed)
	shop_panel.drl_policy_upgraded.connect(_on_drl_policy_upgraded)
	if shop_panel.has_signal("wave_special_purchased"):
		shop_panel.wave_special_purchased.connect(_on_shop_wave_special_purchased)
	add_child(shop_panel)


func _on_energy_orbs_earned(amount: int, source_pos: Vector2, is_world_pos: bool) -> void:
	if amount <= 0 or not is_inside_tree() or shop_button == null or not is_instance_valid(shop_button):
		return
	var vp := _vp_size()
	var start_pt := Vector2(vp.x * 0.5, vp.y * 0.5)
	if is_world_pos:
		var vport := get_viewport()
		start_pt = (vport.get_canvas_transform() * source_pos) if vport != null else source_pos
	elif start_wave_button != null and is_instance_valid(start_wave_button):
		start_pt = start_wave_button.global_position + start_wave_button.size * 0.5
	start_pt = Vector2(clampf(start_pt.x, 16.0, vp.x - 16.0), clampf(start_pt.y, 16.0, vp.y - 16.0))
	var target_pt := shop_button.global_position + Vector2(shop_button.size.x * 0.44, shop_button.size.y * 0.5)
	var orb_burst := mini(amount, 5)
	for i in range(orb_burst):
		_spawn_flying_energy_orb(start_pt, target_pt, float(i) * 0.065)


func _spawn_flying_energy_orb(start_pt: Vector2, target_pt: Vector2, delay: float) -> void:
	if not is_inside_tree():
		return
	var orb_root := Control.new()
	orb_root.z_index = 140
	orb_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_root.position = start_pt
	orb_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(orb_root)

	var halo := Panel.new()
	halo.position = Vector2(-12.0, -12.0)
	halo.size = Vector2(24.0, 24.0)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.28, 0.86, 1.0, 0.55)
	hsb.border_color = Color(0.75, 0.97, 1.0, 0.90)
	hsb.set_border_width_all(1)
	hsb.set_corner_radius_all(12)
	hsb.shadow_color = Color(0.32, 0.88, 1.0, 0.85)
	hsb.shadow_size = 8
	halo.add_theme_stylebox_override("panel", hsb)
	orb_root.add_child(halo)

	var ico := TextureRect.new()
	ico.texture = ShopPanelScript.get_orb_icon_texture()
	ico.position = Vector2(-9.0, -9.0)
	ico.size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_root.add_child(ico)

	var mid := start_pt.lerp(target_pt, 0.45) + Vector2(randf_range(-24.0, 24.0), -36.0)
	var tw := orb_root.create_tween()
	tw.set_ignore_time_scale(true)
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(orb_root, "modulate:a", 1.0, 0.06)
	tw.tween_method(func(t: float):
		if is_instance_valid(orb_root):
			var a := start_pt.lerp(mid, t)
			var b := mid.lerp(target_pt, t)
			orb_root.position = a.lerp(b, t)
			var sc := 1.15 - 0.30 * t
			orb_root.scale = Vector2(sc, sc)
	, 0.0, 1.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func():
		if is_instance_valid(orb_root):
			orb_root.queue_free()
		_pulse_shop_orb_glow()
	)


func _pulse_shop_orb_glow() -> void:
	if shop_button == null or not is_instance_valid(shop_button):
		return
	AudioManager.play("magic_ui_1", 0.05, -8.0)
	if _shop_orb_glow_tw != null and _shop_orb_glow_tw.is_valid():
		_shop_orb_glow_tw.kill()
	shop_button.modulate = Color(0.82, 1.38, 1.68, 1.0)
	if _shop_orb_glow_ring != null and is_instance_valid(_shop_orb_glow_ring):
		_shop_orb_glow_ring.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_shop_orb_glow_tw = create_tween().set_parallel(true)
	_shop_orb_glow_tw.set_ignore_time_scale(true)
	_shop_orb_glow_tw.tween_property(shop_button, "modulate", Color.WHITE, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _shop_orb_glow_ring != null and is_instance_valid(_shop_orb_glow_ring):
		_shop_orb_glow_tw.tween_property(_shop_orb_glow_ring, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_drl_policy_upgraded(new_variant: String, new_level: int) -> void:
	if board_manager != null and board_manager.has_method("set_drl_policy_level"):
		var eff_lvl := new_level if _has_active_relic(ShopPanelScript.DRL_CODEX_RELIC_ID) else 0
		board_manager.set_drl_policy_level(eff_lvl)
	if _has_active_relic(ShopPanelScript.DRL_CODEX_RELIC_ID):
		show_wave_banner("AI DOCTRINE LV.%d — %s POLICY!" % [new_level, new_variant.to_upper()], Color(0.55, 0.96, 1.0), 2.0)
	else:
		show_wave_banner("AI DOCTRINE LV.%d UPGRADED (INACTIVE)" % new_level, Color(0.75, 0.78, 0.86), 2.0)

func _on_shop_button_pressed() -> void:
	_hide_relic_info_card()
	if shop_panel.visible:
		shop_panel.close()
	else:
		if settings_panel != null and settings_panel.visible:
			settings_panel.close()
		if codex_panel != null and codex_panel.visible:
			codex_panel.close()
		_close_combo_sidebar()
		_close_leaderboard_sidebar()
		shop_panel.open()

func _on_shop_opened() -> void:
	if _initial_deal_running:
		_finish_initial_hand_deal_immediately()
	_set_table_shown(false)

func _on_shop_closed() -> void:
	if is_prep_phase:
		_set_table_shown(true)

func _make_hud_side_button_sb(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb

func _tween_button_scale(btn: Button, target: float) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var tw := btn.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(btn, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _setup_codex_sidebar() -> void:
	var is_mob := _is_mobile()
	var btn_w := 96.0 if is_mob else 78.0
	var btn_h := 84.0 if is_mob else 70.0
	var notch_d := 10.0 if is_mob else 8.0
	var top_y := 87.0 if is_mob else 97.0

	codex_button = Button.new()
	codex_button.z_index = 100
	codex_button.text = ""
	codex_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	codex_button.position = Vector2(_vp_size().x - btn_w, top_y)
	codex_button.size = Vector2(btn_w, btn_h)
	codex_button.pivot_offset = Vector2(btn_w, btn_h * 0.5)
	codex_button.tooltip_text = "Royal Codex"
	codex_button.focus_mode = Control.FOCUS_NONE
	codex_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	codex_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	codex_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var codex_flag := BookmarkFlagBgScript.new()
	codex_flag.attach_side = "right"
	codex_flag.notch_depth = notch_d
	codex_flag.ribbon_color = Color(0.14, 0.22, 0.38, 0.96)
	codex_flag.inner_color = Color(0.24, 0.36, 0.54, 0.92)
	codex_flag.border_color = Color(0.94, 0.76, 0.34, 0.98)
	codex_button.add_child(codex_flag)

	var center_x := ((notch_d + 4.0) + (btn_w - 4.0)) * 0.5
	var icon_sz := 42.0 if is_mob else 36.0
	var icon_x := roundf(center_x - icon_sz * 0.5)
	var icon_y := 12.0 if is_mob else 10.0
	var icon := TextureRect.new()
	icon.texture = TEX_CODEX_BUTTON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(icon_x, icon_y)
	icon.size = Vector2(icon_sz, icon_sz)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	codex_button.add_child(icon)

	var lbl_w := btn_w - notch_d - 6.0
	var lbl := Label.new()
	lbl.name = "CodexLbl"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", 11 if is_mob else 8)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.text = "CODEX"
	lbl.clip_text = true
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	codex_button.add_child(lbl)
	lbl.size = Vector2(lbl_w, 14.0)
	lbl.position = Vector2(roundf(center_x - lbl_w * 0.5), icon_y + icon_sz + 1.0)

	codex_button.mouse_entered.connect(func(): _tween_button_scale(codex_button, 1.06))
	codex_button.mouse_exited.connect(func(): _tween_button_scale(codex_button, 1.0))
	codex_button.pressed.connect(_on_codex_button_pressed)
	add_child(codex_button)

	codex_panel = CodexPanelScript.new()
	codex_panel.setup(self, wave_spawner, board_manager, shop_panel, ShopPanelScript.RELICS)
	add_child(codex_panel)

func _close_combo_sidebar() -> void:
	var combo := get_node_or_null("CombinationSidebar")
	if combo != null and combo.get("_is_open") == true:
		combo.toggle_sidebar()

func _setup_leaderboard_sidebar() -> void:
	if leaderboard_sidebar != null and is_instance_valid(leaderboard_sidebar):
		return
	leaderboard_sidebar = LeaderboardSidebarScript.new()
	leaderboard_sidebar.name = "LeaderboardSidebar"
	add_child(leaderboard_sidebar)
	leaderboard_sidebar.setup(board_manager, wave_spawner)
	leaderboard_sidebar.sidebar_opened.connect(func():
		if settings_panel != null and settings_panel.visible:
			settings_panel.close()
		if shop_panel != null and shop_panel.visible:
			shop_panel.close()
		if codex_panel != null and codex_panel.visible:
			codex_panel.close()
		_close_combo_sidebar()
	)
	var combo := get_node_or_null("CombinationSidebar")
	if combo != null and combo.has_signal("sidebar_opened") and not combo.is_connected("sidebar_opened", _close_leaderboard_sidebar):
		combo.connect("sidebar_opened", _close_leaderboard_sidebar)

func _close_leaderboard_sidebar() -> void:
	if leaderboard_sidebar != null and is_instance_valid(leaderboard_sidebar) and leaderboard_sidebar.get("_is_open") == true:
		leaderboard_sidebar.close_sidebar()

func _on_codex_button_pressed() -> void:
	if codex_panel == null:
		return
	if codex_panel.visible:
		codex_panel.close()
	else:
		if settings_panel != null and settings_panel.visible:
			settings_panel.close()
		if shop_panel != null and shop_panel.visible:
			shop_panel.close()
		_close_combo_sidebar()
		_close_leaderboard_sidebar()
		codex_panel.move_to_front()
		codex_panel.open()

func _setup_settings_sidebar() -> void:
	var is_mob := _is_mobile()
	var s_rect := Rect2(904.0, 2.0, 52.0, 52.0) if is_mob else HUD_SETTINGS_RECT
	settings_button = Button.new()
	settings_button.z_index = 100
	settings_button.text = ""
	settings_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	settings_button.position = Vector2(_vp_size().x - s_rect.size.x - (4.0 if is_mob else 6.0), s_rect.position.y)
	settings_button.size = s_rect.size
	settings_button.pivot_offset = s_rect.size * 0.5
	settings_button.tooltip_text = "Settings"
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		settings_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())

	var icon := TextureRect.new()
	icon.texture = TEX_SETTINGS_BUTTON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.position = Vector2(2.0, 2.0)
	icon.size = s_rect.size - Vector2(4.0, 4.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_button.add_child(icon)

	settings_button.mouse_entered.connect(func(): _tween_button_scale(settings_button, 1.07))
	settings_button.mouse_exited.connect(func(): _tween_button_scale(settings_button, 1.0))
	settings_button.pressed.connect(_on_settings_button_pressed)
	add_child(settings_button)

	settings_panel = SettingsPanelScript.new()
	settings_panel.set_in_game_mode(true)
	add_child(settings_panel)
	settings_panel.gameplay_changed.connect(_apply_gameplay_settings)
	settings_panel.settings_closed.connect(_apply_gameplay_settings)
	settings_panel.save_and_quit_requested.connect(func():
		GameConfig.save_run_state(GameConfig.mode, export_run_state())
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
	settings_panel.quit_game_requested.connect(func():
		GameConfig.clear_saved_run(GameConfig.mode)
		Engine.time_scale = 1.0
		GameConfig.transition_to_scene("res://scenes/ui/main_menu.tscn", 0.28, 0.38)
	)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _make_speed_arrow_btn(arrow_txt: String, is_mob: bool, sz: Vector2, tip: String) -> Button:
	var btn := Button.new()
	btn.text = arrow_txt
	btn.custom_minimum_size = sz
	btn.size = sz
	btn.pivot_offset = sz * 0.5
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.theme = GameConfig.get_tooltip_theme()
	btn.tooltip_text = tip
	btn.add_theme_font_override("font", FONT_HUD)
	btn.add_theme_font_size_override("font_size", 11 if is_mob else 10)
	btn.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	btn.add_theme_color_override("font_disabled_color", Color(0.50, 0.48, 0.46, 0.55))
	btn.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_stylebox_override("normal", _make_nb_full_sb(TEX_NB_SPEED_BTN, 4.0, 2.0, 4.0, 2.0))
	btn.add_theme_stylebox_override("hover", _make_nb_full_sb(TEX_NB_SPEED_BTN, 4.0, 2.0, 4.0, 2.0, Color(1.18, 1.12, 0.96)))
	btn.add_theme_stylebox_override("pressed", _make_nb_full_sb(TEX_NB_SPEED_BTN, 4.0, 2.0, 4.0, 2.0, Color(0.88, 0.84, 0.76)))
	btn.add_theme_stylebox_override("disabled", _make_nb_full_sb(TEX_NB_SPEED_BTN, 4.0, 2.0, 4.0, 2.0, Color(0.62, 0.60, 0.58, 0.75)))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.mouse_entered.connect(func():
		if not btn.disabled:
			_tween_button_scale(btn, 1.07)
	)
	btn.mouse_exited.connect(func(): _tween_button_scale(btn, 1.0))
	return btn


func _setup_speed_button() -> void:
	if speed_button != null and is_instance_valid(speed_button):
		return
	var is_mob := _is_mobile()
	var total_sz := Vector2(116.0, 32.0) if is_mob else Vector2(102.0, 26.0)
	_speed_home = Vector2(735.0 - total_sz.x * 0.5, 365.0)
	_speed_down_pos = Vector2(746.0 if is_mob else 748.0, 434.0)
	var row := HBoxContainer.new()
	row.name = "GameSpeedButton"
	row.position = _speed_home
	row.size = total_sz
	row.z_index = 14
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 2)
	add_child(row)
	speed_button = row

	var arrow_w := 34.0 if is_mob else 29.0
	var val_w := total_sz.x - arrow_w * 2.0 - 4.0
	_speed_dec_btn = _make_speed_arrow_btn("<<", is_mob, Vector2(arrow_w, total_sz.y), "Decrease Game Speed")
	_speed_dec_btn.pressed.connect(func(): _step_game_speed(-1))
	row.add_child(_speed_dec_btn)

	var val_box := PanelContainer.new()
	val_box.custom_minimum_size = Vector2(val_w, total_sz.y)
	val_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	val_box.add_theme_stylebox_override("panel", _make_nb_full_sb(TEX_NB_SPEED_BTN, 4.0, 2.0, 4.0, 2.0, Color(0.86, 0.84, 0.82)))
	row.add_child(val_box)

	_speed_val_lbl = Label.new()
	_speed_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speed_val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speed_val_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_speed_val_lbl.add_theme_font_override("font", FONT_HUD)
	_speed_val_lbl.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	_speed_val_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	_speed_val_lbl.add_theme_constant_override("outline_size", 2)
	_speed_val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	val_box.add_child(_speed_val_lbl)

	_speed_inc_btn = _make_speed_arrow_btn(">>", is_mob, Vector2(arrow_w, total_sz.y), "Increase Game Speed")
	_speed_inc_btn.pressed.connect(func(): _step_game_speed(1))
	row.add_child(_speed_inc_btn)

	_sync_speed_button_home()
	_speed_index = 0
	_apply_speed_ui()


func _step_game_speed(delta_idx: int) -> void:
	var next_idx := clampi(_speed_index + delta_idx, 0, GAME_SPEED_LEVELS.size() - 1)
	if next_idx == _speed_index:
		return
	_speed_index = next_idx
	set_game_speed(GAME_SPEED_LEVELS[_speed_index])
	AudioManager.play("ui_click", 0.04, -4.0)


func cycle_game_speed() -> void:
	_speed_index = (_speed_index + 1) % GAME_SPEED_LEVELS.size()
	set_game_speed(GAME_SPEED_LEVELS[_speed_index])
	AudioManager.play("ui_click", 0.04, -4.0)


func set_game_speed(mult: float) -> void:
	var best_idx := 0
	var best_diff := INF
	for i in range(GAME_SPEED_LEVELS.size()):
		var d := absf(GAME_SPEED_LEVELS[i] - mult)
		if d < best_diff:
			best_diff = d
			best_idx = i
	_speed_index = best_idx
	var target_spd := GAME_SPEED_LEVELS[_speed_index]
	if board_manager == null or not board_manager.training_mode:
		Engine.time_scale = target_spd
	_apply_speed_ui()


func _apply_speed_ui() -> void:
	if speed_button == null or not is_instance_valid(speed_button):
		return
	var cur := int(round(GAME_SPEED_LEVELS[_speed_index]))
	var col := Color(0.96, 0.92, 0.80)
	match cur:
		2: col = Color(1.0, 0.88, 0.36)
		3: col = Color(1.0, 0.62, 0.24)
		4: col = Color(0.42, 0.98, 1.0)
	if _speed_val_lbl != null and is_instance_valid(_speed_val_lbl):
		_speed_val_lbl.text = "%dX" % cur
		_speed_val_lbl.add_theme_color_override("font_color", col)
	if _speed_dec_btn != null and is_instance_valid(_speed_dec_btn):
		_speed_dec_btn.disabled = _speed_index <= 0
	if _speed_inc_btn != null and is_instance_valid(_speed_inc_btn):
		_speed_inc_btn.disabled = _speed_index >= GAME_SPEED_LEVELS.size() - 1

func _setup_wave_banner() -> void:
	wave_banner = Label.new()
	wave_banner.text = ""
	wave_banner.size = Vector2(680.0, 54.0)
	wave_banner.position = (_vp_size() - wave_banner.size) * 0.5
	wave_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	wave_banner.add_theme_font_override("font", FONT_HUD)
	wave_banner.add_theme_font_size_override("font_size", 28)
	wave_banner.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	wave_banner.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	wave_banner.add_theme_constant_override("outline_size", 6)
	wave_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wave_banner.z_index = 95
	wave_banner.visible = false
	wave_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	wave_banner.pivot_offset = wave_banner.size * 0.5
	add_child(wave_banner)

func show_wave_banner(text: String, color: Color = Color(1.0, 0.92, 0.45), dur: float = 1.6) -> void:
	if wave_banner == null or not is_instance_valid(wave_banner):
		return
	wave_banner.text = text
	wave_banner.add_theme_color_override("font_color", color)
	wave_banner.visible = true
	wave_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	wave_banner.scale = Vector2(0.85, 0.85)
	if wave_banner_tween != null and wave_banner_tween.is_valid():
		wave_banner_tween.kill()
	wave_banner_tween = create_tween()
	wave_banner_tween.set_ignore_time_scale(true)
	wave_banner_tween.tween_property(wave_banner, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	wave_banner_tween.parallel().tween_property(wave_banner, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	wave_banner_tween.tween_interval(maxf(0.0, dur - 0.75))
	wave_banner_tween.tween_property(wave_banner, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	wave_banner_tween.tween_callback(func():
		if is_instance_valid(wave_banner):
			wave_banner.visible = false
	)


func _show_split_second_error(msg: String) -> void:
	if _error_toast_lbl == null or not is_instance_valid(_error_toast_lbl):
		_error_toast_lbl = Label.new()
		_error_toast_lbl.name = "SplitSecondErrorToast"
		_error_toast_lbl.position = Vector2((_vp_size().x - 600.0) * 0.5, 148.0)
		_error_toast_lbl.size = Vector2(600.0, 38.0)
		_error_toast_lbl.pivot_offset = Vector2(300.0, 19.0)
		_error_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_error_toast_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_error_toast_lbl.z_index = 148
		_error_toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_error_toast_lbl.add_theme_font_override("font", FONT_HUD)
		_error_toast_lbl.add_theme_font_size_override("font_size", 18 if _is_mobile() else 16)
		_error_toast_lbl.add_theme_color_override("font_color", Color(1.0, 0.34, 0.30))
		_error_toast_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.01, 0.02, 0.96))
		_error_toast_lbl.add_theme_constant_override("outline_size", 5)
		_error_toast_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
		_error_toast_lbl.add_theme_constant_override("shadow_offset_y", 2)
		add_child(_error_toast_lbl)
	_error_toast_lbl.text = msg
	_error_toast_lbl.visible = true
	_error_toast_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_error_toast_lbl.scale = Vector2(1.12, 1.12)
	if _error_toast_tween != null and _error_toast_tween.is_valid():
		_error_toast_tween.kill()
	_error_toast_tween = create_tween()
	_error_toast_tween.set_ignore_time_scale(true)
	_error_toast_tween.tween_property(_error_toast_lbl, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_error_toast_tween.tween_interval(0.38)
	_error_toast_tween.tween_property(_error_toast_lbl, "modulate:a", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_error_toast_tween.tween_callback(func():
		if is_instance_valid(_error_toast_lbl):
			_error_toast_lbl.visible = false
	)


func _setup_merge_banner() -> void:
	_merge_banner = Control.new()
	var mb_base := Vector2((_vp_size().x - 1320.0) * 0.5, 178.0 + _center_off().y)
	_merge_banner.position = mb_base
	_merge_banner.size = Vector2(1320.0, 146.0)
	_merge_banner.pivot_offset = Vector2(660.0, 73.0)
	_merge_banner.z_index = 140
	_merge_banner.visible = false
	_merge_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_merge_banner)

	var ribbon := ColorRect.new()
	ribbon.position = Vector2(0.0, 22.0)
	ribbon.size = Vector2(1320.0, 102.0)
	ribbon.color = Color(0.07, 0.02, 0.04, 0.72)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_banner.add_child(ribbon)

	var top_trim := ColorRect.new()
	top_trim.position = Vector2(0.0, 22.0)
	top_trim.size = Vector2(1320.0, 2.0)
	top_trim.color = Color(1.0, 0.84, 0.34, 0.92)
	top_trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_banner.add_child(top_trim)

	var bot_trim := ColorRect.new()
	bot_trim.position = Vector2(0.0, 122.0)
	bot_trim.size = Vector2(1320.0, 2.0)
	bot_trim.color = Color(1.0, 0.84, 0.34, 0.92)
	bot_trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_banner.add_child(bot_trim)

	_merge_banner_title = Label.new()
	_merge_banner_title.position = Vector2(200.0, 20.0)
	_merge_banner_title.size = Vector2(920.0, 76.0)
	_merge_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_merge_banner_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_merge_banner_title.add_theme_font_override("font", FONT_HUD)
	_merge_banner_title.add_theme_font_size_override("font_size", 52)
	_merge_banner_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	_merge_banner_title.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.02))
	_merge_banner_title.add_theme_constant_override("outline_size", 10)
	_merge_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_banner.add_child(_merge_banner_title)

	_merge_banner_sub = Label.new()
	_merge_banner_sub.position = Vector2(200.0, 90.0)
	_merge_banner_sub.size = Vector2(920.0, 32.0)
	_merge_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_merge_banner_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_merge_banner_sub.add_theme_font_override("font", FONT_HUD)
	_merge_banner_sub.add_theme_font_size_override("font_size", 19)
	_merge_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80))
	_merge_banner_sub.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02))
	_merge_banner_sub.add_theme_constant_override("outline_size", 5)
	_merge_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_merge_banner.add_child(_merge_banner_sub)


func _play_boss_victory_banner(wave_num: int, bonus_gold: int) -> void:
	if _merge_banner == null or not is_instance_valid(_merge_banner):
		show_wave_banner("BOSS VANQUISHED!  +%d G" % bonus_gold, Color(1.0, 0.88, 0.36), 2.4)
		return
	_merge_banner_title.text = "BOSS VANQUISHED!"
	if GameConfig.mode == GameConfig.MODE_INFINITY and wave_num > 0 and wave_num % 10 == 0:
		_merge_banner_sub.text = "WAVE %d CLEARED  +%d G  •  NEW REALM PATHS OPEN!" % [wave_num, bonus_gold]
	else:
		_merge_banner_sub.text = "WAVE %d CLEARED  •  +%d GOLD REWARD" % [wave_num, bonus_gold]
	_merge_banner_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.32))
	if _merge_banner_tween != null and _merge_banner_tween.is_valid():
		_merge_banner_tween.kill()
	var mb_base := Vector2((_vp_size().x - 1320.0) * 0.5, 178.0 + _center_off().y)
	_merge_banner.visible = true
	_merge_banner.position = mb_base
	_merge_banner.scale = Vector2(2.05, 2.05)
	_merge_banner.modulate = Color(1.5, 1.4, 1.0, 0.30)

	_merge_banner_tween = create_tween()
	_merge_banner_tween.set_ignore_time_scale(true)
	_merge_banner_tween.set_parallel(true)
	_merge_banner_tween.tween_property(_merge_banner, "scale", Vector2(0.98, 0.98), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.tween_property(_merge_banner, "modulate:a", 1.0, 0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.set_parallel(false)
	_merge_banner_tween.tween_property(_merge_banner, "modulate", Color.WHITE, 0.14)
	_merge_banner_tween.parallel().tween_property(_merge_banner, "scale", Vector2(1.04, 1.04), 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.tween_property(_merge_banner, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_merge_banner_tween.tween_callback(func():
		if is_instance_valid(_merge_banner):
			_merge_banner.visible = false
	)


func _play_massive_merge_banner(hand_name: String, result_card: CardData = null) -> void:
	if _merge_banner == null or not is_instance_valid(_merge_banner):
		return
	var clean_name := hand_name.strip_edges().to_upper()
	_merge_banner_title.text = clean_name + "!"
	if result_card != null:
		_merge_banner_sub.text = "COMBINED -> %s" % result_card.card_name.to_upper()
	else:
		_merge_banner_sub.text = "ROYAL COMBINATION FORGED"

	var col := Color(1.0, 0.88, 0.34)
	if "ROYAL" in clean_name or "STRAIGHT FLUSH" in clean_name:
		col = Color(1.0, 0.94, 0.48)
	elif "FOUR" in clean_name or "FULL HOUSE" in clean_name:
		col = Color(1.0, 0.72, 0.28)
	elif "FLUSH" in clean_name or "STRAIGHT" in clean_name:
		col = Color(0.54, 0.98, 0.82)
	_merge_banner_title.add_theme_color_override("font_color", col)

	if _merge_banner_tween != null and _merge_banner_tween.is_valid():
		_merge_banner_tween.kill()
	var mb_base := Vector2((_vp_size().x - 1320.0) * 0.5, 178.0 + _center_off().y)
	_merge_banner.visible = true
	_merge_banner.position = mb_base
	_merge_banner.scale = Vector2(2.15, 2.15)
	_merge_banner.modulate = Color(1.45, 1.38, 1.15, 0.28)

	_merge_banner_tween = create_tween()
	_merge_banner_tween.set_ignore_time_scale(true)
	_merge_banner_tween.set_parallel(true)
	_merge_banner_tween.tween_property(_merge_banner, "scale", Vector2(0.96, 0.96), 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.tween_property(_merge_banner, "modulate:a", 1.0, 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.set_parallel(false)
	_merge_banner_tween.tween_property(_merge_banner, "modulate", Color.WHITE, 0.12)
	_merge_banner_tween.parallel().tween_property(_merge_banner, "position", mb_base + Vector2(5.0, -3.0), 0.03)
	_merge_banner_tween.tween_property(_merge_banner, "position", mb_base + Vector2(-4.0, 3.0), 0.03)
	_merge_banner_tween.tween_property(_merge_banner, "position", mb_base, 0.03)
	_merge_banner_tween.parallel().tween_property(_merge_banner, "scale", Vector2(1.03, 1.03), 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merge_banner_tween.tween_property(_merge_banner, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_merge_banner_tween.tween_callback(func():
		if is_instance_valid(_merge_banner):
			_merge_banner.visible = false
	)

func _setup_victory_overlay() -> void:
	victory_overlay = Control.new()
	victory_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	victory_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	victory_overlay.visible = false
	victory_overlay.z_index = 200
	add_child(victory_overlay)

	var dim := ColorRect.new()
	dim.color = UITheme.DIM_COLOR
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	victory_overlay.add_child(dim)

	var panel := Panel.new()
	_victory_panel = panel
	panel.size = Vector2(490.0, 384.0)
	panel.position = (_vp_size() - panel.size) * 0.5
	panel.pivot_offset = panel.size * 0.5
	panel.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	victory_overlay.add_child(panel)

	var ribbon := TextureRect.new()
	ribbon.name = "ResultRibbon"
	ribbon.texture = UITheme.make_hd_ribbon_texture(270, 48, false)
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.position = Vector2((panel.size.x - 270.0) * 0.5, 16.0)
	ribbon.size = Vector2(270.0, 48.0)
	ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(ribbon)

	var title := Label.new()
	_victory_title = title
	title.text = "VICTORY"
	title.position = Vector2(0.0, 3.0)
	title.size = Vector2(ribbon.size.x, 38.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var is_mob_v := _is_mobile()
	title.add_theme_font_override("font", FONT_HUD)
	title.add_theme_font_size_override("font_size", 26 if is_mob_v else 24)
	title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	title.add_theme_constant_override("outline_size", 5)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(title)

	var subtitle := Label.new()
	_victory_subtitle = subtitle
	subtitle.text = "All waves cleared. The realm is safe."
	subtitle.position = Vector2(36.0, 68.0)
	subtitle.size = Vector2(panel.size.x - 72.0, 22.0)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", FONT_BODY)
	subtitle.add_theme_font_size_override("font_size", 13 if is_mob_v else 11)
	subtitle.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	subtitle.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	subtitle.add_theme_constant_override("outline_size", 2)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(subtitle)

	var div := TextureRect.new()
	div.texture = UITheme.TEX_DIVIDER
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div.position = Vector2((panel.size.x - 220.0) * 0.5, 92.0)
	div.size = Vector2(220.0, 12.0)
	div.modulate = Color(1.0, 0.92, 0.72, 0.85)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div)

	var parchment := TextureRect.new()
	_victory_parchment = parchment
	parchment.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parchment.stretch_mode = TextureRect.STRETCH_SCALE
	parchment.position = Vector2(54.0, 110.0)
	parchment.size = Vector2(panel.size.x - 108.0, 178.0)
	parchment.texture = UITheme.make_hd_parchment_texture(int(parchment.size.x), int(parchment.size.y), false)
	parchment.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parchment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(parchment)

	var stats := Label.new()
	stats.name = "VictoryStats"
	stats.position = Vector2(24.0, 18.0)
	stats.size = Vector2(parchment.size.x - 48.0, parchment.size.y - 36.0)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stats.add_theme_font_override("font", FONT_BODY)
	stats.add_theme_font_size_override("font_size", 14 if is_mob_v else 12)
	stats.add_theme_color_override("font_color", UITheme.PARCHMENT_INK)
	stats.add_theme_constant_override("line_spacing", 5)
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parchment.add_child(stats)

	_build_post_run_reward_section(panel)

	var btn := Button.new()
	_victory_play_btn = btn
	btn.text = "PLAY AGAIN"
	btn.position = Vector2(54.0, 304.0)
	btn.size = Vector2(182.0, 42.0)
	btn.pivot_offset = btn.size * 0.5
	UITheme.style_medieval_button(btn, 13)
	btn.mouse_entered.connect(func(): _tween_button_scale(btn, 1.04))
	btn.mouse_exited.connect(func(): _tween_button_scale(btn, 1.0))
	btn.pressed.connect(func():
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()
	)
	panel.add_child(btn)

	var menu_btn := Button.new()
	_victory_menu_btn = menu_btn
	menu_btn.text = "MAIN MENU"
	menu_btn.position = Vector2(panel.size.x - 54.0 - 182.0, 304.0)
	menu_btn.size = Vector2(182.0, 42.0)
	menu_btn.pivot_offset = menu_btn.size * 0.5
	UITheme.style_medieval_button(menu_btn, 13, Color(0.86, 0.80, 0.78))
	menu_btn.mouse_entered.connect(func(): _tween_button_scale(menu_btn, 1.04))
	menu_btn.mouse_exited.connect(func(): _tween_button_scale(menu_btn, 1.0))
	menu_btn.pressed.connect(func():
		Engine.time_scale = 1.0
		GameConfig.transition_to_scene("res://scenes/ui/main_menu.tscn", 0.28, 0.38)
	)
	panel.add_child(menu_btn)

func _show_victory(cleared_wave: int) -> void:
	Engine.time_scale = 1.0
	GameConfig.clear_saved_run(GameConfig.mode)
	var used_rel: Array = active_relic_ids.duplicate()
	_finalize_run_relic_consumption()
	GameConfig.record_completed_run(true, GameConfig.mode, GameConfig.difficulty, codex_stats, used_rel)
	if pending_relic_drops.is_empty() and cleared_wave >= 10:
		var fallback_drop := _roll_guaranteed_victory_boss_drop()
		if not fallback_drop.is_empty():
			pending_relic_drops.append(fallback_drop)
	if victory_overlay == null or not is_instance_valid(victory_overlay):
		return
	var ribbon := victory_overlay.find_child("ResultRibbon", true, false) as TextureRect
	if ribbon != null:
		ribbon.modulate = Color.WHITE
	if _victory_title != null:
		_victory_title.text = "VICTORY"
		_victory_title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
		_victory_title.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02))
	if _victory_subtitle != null:
		_victory_subtitle.text = "All waves cleared. Relics committed to this battle were consumed."
		_victory_subtitle.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	var stats: Label = victory_overlay.find_child("VictoryStats", true, false) as Label
	if stats != null:
		stats.text = "Waves cleared: %d\nPeak gold: %d\nRoyal fusions: %d\nUnits placed: %d\nBest hand: %s" % [
			int(codex_stats["waves_cleared"]),
			int(codex_stats["gold_peak"]),
			int(codex_stats["fusions"]),
			int(codex_stats["units_summoned"]),
			str(codex_stats["best_hand"]),
		]
	_reward_index = 0
	_reward_resolved_indices.clear()
	_refresh_post_run_reward_ui()
	AudioManager.stop_music()
	AudioManager.stop_ambient()
	AudioManager.play("wave_clear", 0.0, -1.0)
	_play_level_up_banner()
	victory_overlay.move_to_front()
	victory_overlay.visible = true
	victory_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _victory_panel != null:
		_victory_panel.scale = Vector2(0.88, 0.88)
	var tw := _ui_tween(true)
	tw.tween_property(victory_overlay, "modulate:a", 1.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _victory_panel != null:
		tw.tween_property(_victory_panel, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _show_defeat(reason: String) -> void:
	Engine.time_scale = 1.0
	GameConfig.clear_saved_run(GameConfig.mode)
	var used_rel: Array = active_relic_ids.duplicate()
	_finalize_run_relic_consumption()
	GameConfig.record_completed_run(false, GameConfig.mode, GameConfig.difficulty, codex_stats, used_rel)
	if victory_overlay == null or not is_instance_valid(victory_overlay):
		return
	var ribbon := victory_overlay.find_child("ResultRibbon", true, false) as TextureRect
	if ribbon != null:
		ribbon.modulate = Color(0.84, 0.42, 0.40)
	if _victory_title != null:
		_victory_title.text = "YOU LOST"
		_victory_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.78))
		_victory_title.add_theme_color_override("font_outline_color", Color(0.24, 0.04, 0.04))
	if _victory_subtitle != null:
		_victory_subtitle.text = reason
		_victory_subtitle.add_theme_color_override("font_color", Color(0.96, 0.78, 0.76))
	var stats: Label = victory_overlay.find_child("VictoryStats", true, false) as Label
	if stats != null:
		stats.text = "Waves survived: %d\nPeak gold: %d\nRoyal fusions: %d\nUnits placed: %d\nBest hand: %s" % [
			int(codex_stats["waves_cleared"]),
			int(codex_stats["gold_peak"]),
			int(codex_stats["fusions"]),
			int(codex_stats["units_summoned"]),
			str(codex_stats["best_hand"]),
		]
	_reward_index = 0
	_reward_resolved_indices.clear()
	_refresh_post_run_reward_ui()
	AudioManager.stop_music()
	AudioManager.stop_ambient()
	AudioManager.play("game_over", 0.0, -2.0)
	victory_overlay.move_to_front()
	victory_overlay.visible = true
	victory_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _victory_panel != null:
		_victory_panel.scale = Vector2(0.88, 0.88)
	var tw := create_tween().set_parallel(true)
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_ignore_time_scale(true)
	tw.tween_property(victory_overlay, "modulate:a", 1.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _victory_panel != null:
		tw.tween_property(_victory_panel, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _setup_prep_timer() -> void:
	var is_mob_pt := _is_mobile()
	_prep_timer_pill = Panel.new()
	_prep_timer_pill.position = Vector2(422.0, 100.0) if is_mob_pt else Vector2(436.0, 100.0)
	_prep_timer_pill.size = Vector2(122.0, 24.0) if is_mob_pt else Vector2(94.0, 20.0)
	_prep_timer_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prep_timer_pill.visible = false
	_prep_timer_pill.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER_SUBTLE, 1, 5))
	add_child(_prep_timer_pill)

	prep_timer_label = Label.new()
	prep_timer_label.position = Vector2(422.0, 100.0) if is_mob_pt else Vector2(436.0, 100.0)
	prep_timer_label.size = Vector2(122.0, 24.0) if is_mob_pt else Vector2(94.0, 20.0)
	prep_timer_label.visible = false
	prep_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prep_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prep_timer_label.add_theme_font_override("font", FONT_HUD)
	prep_timer_label.add_theme_font_size_override("font_size", 12 if is_mob_pt else 10)
	prep_timer_label.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	prep_timer_label.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	prep_timer_label.add_theme_constant_override("outline_size", 2)
	prep_timer_label.mouse_filter = Control.MOUSE_FILTER_STOP
	prep_timer_label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	prep_timer_label.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			prep_countdown = prep_timer_seconds
	)
	add_child(prep_timer_label)
func _setup_minimap() -> void:
	var vp := _vp_size()
	minimap = Control.new()
	minimap.position = Vector2(vp.x - 110.0, vp.y - 68.0)
	minimap.size = Vector2(100.0, 56.0)
	minimap.mouse_filter = Control.MOUSE_FILTER_STOP
	minimap.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	minimap.z_index = 5
	minimap.gui_input.connect(_on_minimap_gui_input)
	add_child(minimap)

	var frame := Panel.new()
	frame.position = Vector2(-2.0, -2.0)
	frame.size = minimap.size + Vector2(4.0, 4.0)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = -1
	frame.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 2, 4))
	minimap.add_child(frame)

	minimap_bg = TextureRect.new()
	minimap_bg.texture = TEX_MINIMAP
	minimap_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap_bg.stretch_mode = TextureRect.STRETCH_SCALE
	minimap_bg.size = minimap.size
	minimap_bg.modulate = Color(0.94, 0.90, 0.82, 0.96)
	minimap_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	minimap_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(minimap_bg)

	var lbl := Label.new()
	lbl.text = "MAP"
	lbl.position = Vector2(0.0, -16.0)
	lbl.size = Vector2(100.0, 14.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_HUD)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	lbl.add_theme_color_override("font_outline_color", UITheme.OUTLINE_DARK)
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(lbl)

	_minimap_dots = _MinimapDotsLayer.new()
	_minimap_dots.position = Vector2.ZERO
	_minimap_dots.size = minimap.size
	_minimap_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap_dots.z_index = 2
	minimap.add_child(_minimap_dots)

func _setup_castle_siege_hud() -> void:
	var map_node := get_tree().get_first_node_in_group("arena_map")
	var is_castle := map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
	if not is_castle:
		return

	for old_n in [_castle_hp_panel, _side_gate_left_btn, _side_gate_right_btn]:
		if old_n != null and is_instance_valid(old_n):
			old_n.queue_free()
	for old_fl in _side_left_enemy_flags + _side_right_enemy_flags:
		if old_fl != null and is_instance_valid(old_fl):
			old_fl.queue_free()
	_castle_hp_panel = null
	_side_gate_left_btn = null
	_side_gate_right_btn = null
	_side_left_enemy_flags.clear()
	_side_right_enemy_flags.clear()

	# Top-left Royal Castle HP bar matching Stamina's high-res crest badge styling
	var is_mob_c := _is_mobile()
	var castle_w := 238.0 if is_mob_c else 196.0
	var castle_h := 32.0 if is_mob_c else 26.0
	_castle_hp_panel = PanelContainer.new()
	_castle_hp_panel.position = Vector2(248.0 - castle_w * 0.5, 76.0 if is_mob_c else 78.0) + _cx_off()
	_castle_hp_panel.size = Vector2(castle_w, castle_h)
	_castle_hp_panel.z_index = 14
	_castle_hp_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_castle_hp_panel.add_theme_stylebox_override("panel", _make_ornate_sb(TEX_BORDER_SELECT_PANEL, 14.0, 6.0, 14.0, 6.0, 5.0, 3.0, 5.0, 3.0))
	add_child(_castle_hp_panel)

	var chp_row := HBoxContainer.new()
	chp_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chp_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chp_row.add_theme_constant_override("separation", 5)
	chp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_castle_hp_panel.add_child(chp_row)

	var chp_badge := PanelContainer.new()
	chp_badge.custom_minimum_size = Vector2(26.0, 26.0) if is_mob_c else Vector2(22.0, 22.0)
	chp_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chp_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chp_sb := StyleBoxFlat.new()
	chp_sb.bg_color = Color(0.14, 0.10, 0.06, 0.95)
	chp_sb.border_color = Color(0.86, 0.66, 0.24, 0.9)
	chp_sb.set_border_width_all(1)
	chp_sb.set_corner_radius_all(4)
	chp_sb.set_content_margin_all(1)
	chp_badge.add_theme_stylebox_override("panel", chp_sb)
	chp_row.add_child(chp_badge)

	_castle_hp_icon = TextureRect.new()
	_castle_hp_icon.texture = TEX_CASTLE_HEALTH_ICON
	_castle_hp_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_castle_hp_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_castle_hp_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_castle_hp_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chp_badge.add_child(_castle_hp_icon)

	var bar_wrap := Panel.new()
	bar_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bar_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track_sb := StyleBoxFlat.new()
	track_sb.bg_color = Color(0.08, 0.05, 0.09, 0.96)
	track_sb.border_color = Color(0.55, 0.44, 0.22, 0.90)
	track_sb.set_border_width_all(1)
	bar_wrap.add_theme_stylebox_override("panel", track_sb)
	chp_row.add_child(bar_wrap)

	_castle_hp_fill = ColorRect.new()
	_castle_hp_fill.position = Vector2(1.0, 1.0)
	_castle_hp_fill.size = Vector2(176.0, 14.0)
	_castle_hp_fill.color = Color(0.28, 0.78, 0.94, 0.95)
	_castle_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_wrap.add_child(_castle_hp_fill)
	bar_wrap.resized.connect(func():
		if wave_spawner != null and wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle):
			_on_castle_hp_updated(wave_spawner.royal_castle.hp, wave_spawner.royal_castle.max_hp, "")
	)

	_castle_hp_lbl = Label.new()
	_castle_hp_lbl.text = "CASTLE 500/500"
	_castle_hp_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_castle_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_castle_hp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_castle_hp_lbl.add_theme_font_override("font", FONT_HUD)
	_castle_hp_lbl.add_theme_font_size_override("font_size", 13 if is_mob_c else 10)
	_castle_hp_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80))
	_castle_hp_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	_castle_hp_lbl.add_theme_constant_override("outline_size", 3)
	_castle_hp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_wrap.add_child(_castle_hp_lbl)

	# Side Gate-Switch Buttons centered-middle-left / centered-middle-right inside friend HUD
	var is_mob := _is_mobile()
	var g_sz := Vector2(124.0, 46.0) if is_mob else Vector2(96.0, 34.0)
	var bm_w := 96.0 if is_mob else 78.0
	var g_y := 214.0 if is_mob else 228.0
	var g_font := 12 if is_mob else 9
	var alert_font := 24 if is_mob else 19
	var flag_sz := 48.0 if is_mob else 34.0
	var left_btn_x := 64.0
	var right_btn_x := _vp_size().x - bm_w - g_sz.x - (16.0 if is_mob else 6.0)

	_side_gate_left_btn = Button.new()
	_side_gate_left_btn.visible = false
	_side_gate_left_btn.text = ""
	_side_gate_left_btn.position = Vector2(left_btn_x, g_y)
	_side_gate_left_btn.custom_minimum_size = g_sz
	_side_gate_left_btn.size = g_sz
	_side_gate_left_btn.z_index = 14
	_side_gate_left_btn.focus_mode = Control.FOCUS_NONE
	_side_gate_left_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_side_gate_left_btn.tooltip_text = "Switch to Left Gate (Q)"
	_side_gate_left_btn.add_theme_stylebox_override("normal", _make_nb_full_sb(TEX_NB_GATE_BTN_LEFT, 14.0, 4.0, 14.0, 4.0))
	_side_gate_left_btn.add_theme_stylebox_override("hover", _make_nb_full_sb(TEX_NB_GATE_BTN_LEFT, 14.0, 4.0, 14.0, 4.0, Color(1.16, 1.12, 0.98)))
	_side_gate_left_btn.add_theme_stylebox_override("pressed", _make_nb_full_sb(TEX_NB_GATE_BTN_LEFT, 14.0, 4.0, 14.0, 4.0, Color(0.86, 0.82, 0.74)))
	_side_gate_left_btn.pressed.connect(func():
		if board_manager != null:
			board_manager.select_gate(0)
			AudioManager.play("ui_click", 0.04, -5.0)
			_refresh_castle_siege_hud()
	)
	add_child(_side_gate_left_btn)

	_side_left_label = Label.new()
	_side_left_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_side_left_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_left_label.add_theme_font_override("font", FONT_HUD)
	_side_left_label.add_theme_font_size_override("font_size", g_font)
	_side_left_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72))
	_side_left_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_side_left_label.add_theme_constant_override("outline_size", 3)
	_side_left_label.text = "SW GATE"
	_side_left_label.clip_text = true
	_side_left_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side_gate_left_btn.add_child(_side_left_label)
	_side_left_label.position = Vector2(22.0, 0.0)
	_side_left_label.size = Vector2(g_sz.x - 30.0, g_sz.y)

	_side_left_enemy_flags.clear()
	for fi in range(ArenaMapGenerator.MAX_BRANCHES_PER_GATE):
		_side_left_enemy_flags.append(_make_enemy_flag_btn(0, flag_sz, false, Vector2(left_btn_x + (g_sz.x - flag_sz) * 0.5 + float(fi) * 14.0, g_y - flag_sz - 2.0)))

	_side_left_alert = Label.new()
	_side_left_alert.text = "!"
	_side_left_alert.position = Vector2(g_sz.x - 24.0, 1.0)
	_side_left_alert.size = Vector2(20.0, g_sz.y - 2.0)
	_side_left_alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_side_left_alert.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_left_alert.add_theme_font_override("font", FONT_HUD)
	_side_left_alert.add_theme_font_size_override("font_size", alert_font)
	_side_left_alert.add_theme_color_override("font_color", Color(1.0, 0.24, 0.20))
	_side_left_alert.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.02))
	_side_left_alert.add_theme_constant_override("outline_size", 4)
	_side_left_alert.visible = false
	_side_gate_left_btn.add_child(_side_left_alert)

	_side_gate_right_btn = Button.new()
	_side_gate_right_btn.visible = false
	_side_gate_right_btn.text = ""
	_side_gate_right_btn.position = Vector2(right_btn_x, g_y)
	_side_gate_right_btn.custom_minimum_size = g_sz
	_side_gate_right_btn.size = g_sz
	_side_gate_right_btn.z_index = 14
	_side_gate_right_btn.focus_mode = Control.FOCUS_NONE
	_side_gate_right_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_side_gate_right_btn.tooltip_text = "Switch to Right Gate (E / Tab)"
	_side_gate_right_btn.add_theme_stylebox_override("normal", _make_nb_full_sb(TEX_NB_GATE_BTN_RIGHT, 14.0, 4.0, 14.0, 4.0))
	_side_gate_right_btn.add_theme_stylebox_override("hover", _make_nb_full_sb(TEX_NB_GATE_BTN_RIGHT, 14.0, 4.0, 14.0, 4.0, Color(1.16, 1.12, 0.98)))
	_side_gate_right_btn.add_theme_stylebox_override("pressed", _make_nb_full_sb(TEX_NB_GATE_BTN_RIGHT, 14.0, 4.0, 14.0, 4.0, Color(0.86, 0.82, 0.74)))
	_side_gate_right_btn.pressed.connect(func():
		if board_manager != null:
			board_manager.select_gate(1)
			AudioManager.play("ui_click", 0.04, -5.0)
			_refresh_castle_siege_hud()
	)
	add_child(_side_gate_right_btn)

	_side_right_label = Label.new()
	_side_right_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_side_right_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_right_label.add_theme_font_override("font", FONT_HUD)
	_side_right_label.add_theme_font_size_override("font_size", g_font)
	_side_right_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72))
	_side_right_label.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_side_right_label.add_theme_constant_override("outline_size", 3)
	_side_right_label.text = "SE GATE"
	_side_right_label.clip_text = true
	_side_right_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side_gate_right_btn.add_child(_side_right_label)
	_side_right_label.position = Vector2(8.0, 0.0)
	_side_right_label.size = Vector2(g_sz.x - 30.0, g_sz.y)

	_side_right_enemy_flags.clear()
	for fi in range(ArenaMapGenerator.MAX_BRANCHES_PER_GATE):
		_side_right_enemy_flags.append(_make_enemy_flag_btn(1, flag_sz, true, Vector2(right_btn_x + (g_sz.x - flag_sz) * 0.5 - float(fi) * 14.0, g_y - flag_sz - 2.0)))

	_side_right_alert = Label.new()
	_side_right_alert.text = "!"
	_side_right_alert.position = Vector2(4.0, 1.0)
	_side_right_alert.size = Vector2(20.0, g_sz.y - 2.0)
	_side_right_alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_side_right_alert.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_right_alert.add_theme_font_override("font", FONT_HUD)
	_side_right_alert.add_theme_font_size_override("font_size", alert_font)
	_side_right_alert.add_theme_color_override("font_color", Color(1.0, 0.24, 0.20))
	_side_right_alert.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.02))
	_side_right_alert.add_theme_constant_override("outline_size", 4)
	_side_right_alert.visible = false
	_side_gate_right_btn.add_child(_side_right_alert)

	if wave_spawner != null:
		_threatened_gate_ids = wave_spawner.threatened_gate_ids.duplicate()
		if "threatened_branches" in wave_spawner:
			_threatened_branches = wave_spawner.threatened_branches.duplicate(true)
		if wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle):
			_on_castle_hp_updated(wave_spawner.royal_castle.hp, wave_spawner.royal_castle.max_hp, "")
	_refresh_castle_siege_hud()


func _make_enemy_flag_btn(gate_idx: int, flag_sz: float, flip: bool, init_pos: Vector2) -> TextureButton:
	var btn := TextureButton.new()
	btn.texture_normal = TEX_ENEMY_GATE_FLAG
	btn.flip_h = flip
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.position = init_pos
	btn.size = Vector2(flag_sz, flag_sz)
	btn.pivot_offset = Vector2(flag_sz * 0.5, flag_sz)
	btn.z_index = 15
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.tooltip_text = "Click to switch to %s threat" % ("SW Gate" if gate_idx == 0 else "SE Gate")
	btn.visible = false
	btn.pressed.connect(func():
		if board_manager != null:
			board_manager.select_gate(gate_idx)
			AudioManager.play("ui_click", 0.04, -5.0)
			GameConfig.haptic(14)
			_refresh_castle_siege_hud()
	)
	add_child(btn)
	return btn


func _on_castle_hp_updated(cur_hp: float, max_hp: float, _gate_id: String) -> void:
	if _castle_hp_fill != null and is_instance_valid(_castle_hp_fill):
		var ratio := clampf(cur_hp / maxf(1.0, max_hp), 0.0, 1.0)
		var p := _castle_hp_fill.get_parent() as Control
		var bar_w := maxf(40.0, p.size.x - 2.0) if p != null else 176.0
		var bar_h := maxf(8.0, p.size.y - 2.0) if p != null else 14.0
		_castle_hp_fill.position = Vector2(1.0, 1.0)
		_castle_hp_fill.size = Vector2(bar_w * ratio, bar_h)
		_castle_hp_fill.color = Color(0.95, 0.28, 0.26, 0.95) if ratio <= 0.30 else (Color(0.96, 0.72, 0.28, 0.95) if ratio <= 0.60 else Color(0.28, 0.78, 0.94, 0.95))
	if _castle_hp_lbl != null and is_instance_valid(_castle_hp_lbl):
		_castle_hp_lbl.text = "CASTLE %d/%d" % [roundi(cur_hp), roundi(max_hp)]


func _on_threatened_gates_changed(gate_ids: Array[String]) -> void:
	_threatened_gate_ids = gate_ids.duplicate()
	_refresh_castle_siege_hud()
	var is_initial_wave := wave_spawner == null or wave_spawner.current_wave <= 0
	if is_initial_wave and is_prep_phase and not _threatened_gate_ids.is_empty() and board_manager != null:
		var active_g := board_manager.get_active_gate_config()
		var cur_id := str(active_g.get("id", ""))
		if not _threatened_gate_ids.has(cur_id):
			var map_node := get_tree().get_first_node_in_group("arena_map")
			if map_node != null and map_node.has_method("get_gate_configs"):
				var gates: Array = map_node.get_gate_configs()
				for i in range(gates.size()):
					if str(gates[i].get("id", "")) == _threatened_gate_ids[0]:
						board_manager.select_gate(i)
						break
	_update_minimap(true)


func _refresh_castle_siege_hud() -> void:
	if not is_inside_tree() or board_manager == null or _side_gate_left_btn == null or not is_instance_valid(_side_gate_left_btn):
		return
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node == null or not map_node.has_method("get_gate_configs"):
		return
	var gates: Array = map_node.get_gate_configs()
	if gates.is_empty():
		return
	var idx := clampi(board_manager.active_gate_index, 0, gates.size() - 1)
	var left_gid := str(gates[0].get("id", "sw_gate")) if gates.size() > 0 else "sw_gate"
	var right_gid := str(gates[1].get("id", "se_gate")) if gates.size() > 1 else "se_gate"
	var max_br := ArenaMapGenerator.MAX_BRANCHES_PER_GATE
	var sw_branches_on: Array[bool] = []
	var se_branches_on: Array[bool] = []
	sw_branches_on.resize(max_br)
	se_branches_on.resize(max_br)
	sw_branches_on.fill(false)
	se_branches_on.fill(false)
	var sw_cnt := mini(max_br, (gates[0].get("branches", []) as Array).size()) if gates.size() > 0 else 1
	var se_cnt := mini(max_br, (gates[1].get("branches", []) as Array).size()) if gates.size() > 1 else 1
	if not is_prep_phase:
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e):
				var eg := str(e.get("target_gate_id"))
				var eb := clampi(int(e.get("target_branch_index")) if e.get("target_branch_index") != null else 0, 0, max_br - 1)
				if eg == left_gid:
					sw_branches_on[mini(eb, sw_cnt - 1)] = true
				elif eg == right_gid:
					se_branches_on[mini(eb, se_cnt - 1)] = true
		if wave_spawner != null and wave_spawner.is_wave_active and int(wave_spawner.get("_enemies_to_spawn")) > 0:
			for gid_key in [left_gid, right_gid]:
				if not _threatened_gate_ids.has(gid_key):
					continue
				var brs: Array = _threatened_branches.get(gid_key, [0])
				if brs.is_empty():
					brs = [0]
				for bi in brs:
					var cbi := clampi(int(bi), 0, max_br - 1)
					if gid_key == left_gid:
						sw_branches_on[mini(cbi, sw_cnt - 1)] = true
					else:
						se_branches_on[mini(cbi, se_cnt - 1)] = true
	else:
		if _threatened_gate_ids.has(left_gid):
			var lbrs: Array = _threatened_branches.get(left_gid, [])
			if lbrs.is_empty():
				sw_branches_on[0] = true
			else:
				for bi in lbrs:
					sw_branches_on[clampi(int(bi), 0, sw_cnt - 1)] = true
		if _threatened_gate_ids.has(right_gid):
			var rbrs: Array = _threatened_branches.get(right_gid, [])
			if rbrs.is_empty():
				se_branches_on[0] = true
			else:
				for bi in rbrs:
					se_branches_on[clampi(int(bi), 0, se_cnt - 1)] = true

	var sw_threat := false
	for bi in range(sw_cnt):
		if sw_branches_on[bi]:
			sw_threat = true
			break
	var se_threat := false
	for bi in range(se_cnt):
		if se_branches_on[bi]:
			se_threat = true
			break
	var left_alert_on := is_prep_phase and (idx != 0 and sw_threat)
	var right_alert_on := is_prep_phase and (idx == 0 and se_threat)

	if _side_gate_left_btn != null:
		_side_gate_left_btn.visible = false
	if _side_gate_right_btn != null:
		_side_gate_right_btn.visible = false
	if _side_left_alert != null:
		_side_left_alert.visible = left_alert_on
	if _side_right_alert != null:
		_side_right_alert.visible = right_alert_on
	if _side_left_label != null and _side_gate_left_btn != null:
		var l_sz := _side_gate_left_btn.size
		_side_left_label.position = Vector2(22.0, 0.0)
		_side_left_label.size = Vector2(l_sz.x - 44.0, l_sz.y) if left_alert_on else Vector2(l_sz.x - 30.0, l_sz.y)
	if _side_right_label != null and _side_gate_right_btn != null:
		var r_sz := _side_gate_right_btn.size
		_side_right_label.position = Vector2(22.0, 0.0) if right_alert_on else Vector2(8.0, 0.0)
		_side_right_label.size = Vector2(r_sz.x - 44.0, r_sz.y) if right_alert_on else Vector2(r_sz.x - 30.0, r_sz.y)
	var flag_nodes: Array[TextureButton] = []
	var flag_states: Array[bool] = []
	for bi in range(mini(_side_left_enemy_flags.size(), max_br)):
		flag_nodes.append(_side_left_enemy_flags[bi])
		flag_states.append(sw_branches_on[bi] and bi < sw_cnt)
	for bi in range(mini(_side_right_enemy_flags.size(), max_br)):
		flag_nodes.append(_side_right_enemy_flags[bi])
		flag_states.append(se_branches_on[bi] and bi < se_cnt)
	if is_prep_phase:
		if _enemy_flag_fade_tween != null and _enemy_flag_fade_tween.is_valid():
			_enemy_flag_fade_tween.kill()
		for fi in range(flag_nodes.size()):
			var fl := flag_nodes[fi]
			if fl != null:
				fl.modulate.a = 1.0
				fl.visible = flag_states[fi]
		_update_enemy_flag_positions()
	elif _enemy_flag_fade_tween == null or not _enemy_flag_fade_tween.is_valid():
		for fl in flag_nodes:
			if fl != null:
				fl.visible = false


func _fade_out_enemy_flags() -> void:
	if _enemy_flag_fade_tween != null and _enemy_flag_fade_tween.is_valid():
		_enemy_flag_fade_tween.kill()
	var targets: Array[TextureButton] = []
	for fl in _side_left_enemy_flags + _side_right_enemy_flags:
		if fl != null and fl.visible:
			targets.append(fl)
	if targets.is_empty():
		return
	_enemy_flag_fade_tween = create_tween().set_parallel(true)
	_enemy_flag_fade_tween.set_ignore_time_scale(true)
	for fl in targets:
		_enemy_flag_fade_tween.tween_property(fl, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_enemy_flag_fade_tween.chain().tween_callback(func():
		for fl in targets:
			if is_instance_valid(fl):
				fl.visible = false
				fl.modulate.a = 1.0
	)


func _update_enemy_flag_positions() -> void:
	if not is_inside_tree():
		return
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node == null or not map_node.has_method("get_gate_configs"):
		return
	var gates: Array = map_node.get_gate_configs()
	if gates.is_empty():
		return
	var vp := get_viewport()
	if vp == null:
		return
	var xform := vp.get_canvas_transform()
	var is_mob := _is_mobile()
	var bm_w := 96.0 if is_mob else 78.0
	var flag_sz := 48.0 if is_mob else 34.0
	var vp_s := _vp_size()
	var left_edge_x := 64.0
	var right_edge_x := vp_s.x - bm_w - 14.0
	var min_y := 74.0
	var max_y := vp_s.y - 192.0
	var bottom_edge_y := vp_s.y - (190.0 if is_prep_phase else 82.0)

	var gate_flag_lists := [_side_left_enemy_flags, _side_right_enemy_flags]
	for gate_idx in range(mini(2, gates.size())):
		var g: Dictionary = gates[gate_idx]
		var branches: Array = g.get("branches", [])
		var pair: Array = gate_flag_lists[gate_idx]
		var edge_x := left_edge_x if gate_idx == 0 else right_edge_x
		for bi in range(mini(pair.size(), branches.size())):
			var flag := pair[bi] as TextureButton
			if flag == null or not is_instance_valid(flag) or not flag.visible:
				continue
			var road_pts: Array = (branches[bi] as Dictionary).get("road_pts", [])
			if road_pts.size() < 2:
				continue
			var road_screen := Vector2.ZERO
			var found := false
			var outer_seg_end := maxi(1, road_pts.size() - 3)
			# 1. Check left/right HUD border intersection first, then bottom HUD border for lower branches.
			for pi in range(outer_seg_end):
				var sa: Vector2 = xform * (road_pts[pi] as Vector2)
				var sb: Vector2 = xform * (road_pts[pi + 1] as Vector2)
				if (sa.x - edge_x) * (sb.x - edge_x) <= 0.0 and absf(sb.x - sa.x) > 0.5:
					var t := clampf((edge_x - sa.x) / (sb.x - sa.x), 0.0, 1.0)
					var iy := lerpf(sa.y, sb.y, t)
					if iy >= min_y and iy <= bottom_edge_y:
						road_screen = Vector2(edge_x, clampf(iy, min_y, max_y))
						found = true
						break
			if not found:
				for pi in range(outer_seg_end):
					var sa: Vector2 = xform * (road_pts[pi] as Vector2)
					var sb: Vector2 = xform * (road_pts[pi + 1] as Vector2)
					if (sa.y - bottom_edge_y) * (sb.y - bottom_edge_y) <= 0.0 and absf(sb.y - sa.y) > 0.5:
						var t := clampf((bottom_edge_y - sa.y) / (sb.y - sa.y), 0.0, 1.0)
						var ix := lerpf(sa.x, sb.x, t)
						if ix >= left_edge_x and ix <= right_edge_x:
							road_screen = Vector2(ix, bottom_edge_y)
							found = true
							break
			if found:
				var target_x := clampf(road_screen.x - (flag_sz * 0.25 if gate_idx == 0 else flag_sz * 0.75), left_edge_x - 2.0, right_edge_x - flag_sz + 8.0)
				var target_y := clampf(road_screen.y - flag_sz * 0.88, min_y - flag_sz * 0.5, bottom_edge_y - flag_sz * 0.75)
				flag.position = Vector2(target_x, target_y)
			else:
				var g_btn := _side_gate_left_btn if gate_idx == 0 else _side_gate_right_btn
				if g_btn != null and is_instance_valid(g_btn):
					var x_off := float(bi) * flag_sz * 0.85 * (1.0 if gate_idx == 0 else -1.0)
					flag.position = Vector2(g_btn.position.x + (g_btn.size.x - flag_sz) * 0.5 + x_off, g_btn.position.y - flag_sz - 2.0)


func _on_minimap_gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node == null or not map_node.has_method("is_castle_siege_map") or not bool(map_node.is_castle_siege_map()):
		return
	var bounds: Rect2 = map_node.get_world_bounds()
	var uv := Vector2(clampf(mb.position.x / maxf(1.0, minimap.size.x), 0.0, 1.0), clampf(mb.position.y / maxf(1.0, minimap.size.y), 0.0, 1.0))
	var click_world := bounds.position + Vector2(uv.x * bounds.size.x, uv.y * bounds.size.y)
	var gates: Array = map_node.get_gate_configs()
	if gates.is_empty() or board_manager == null:
		return
	var best_idx := 0
	var best_d := INF
	for i in range(gates.size()):
		var pc: Vector2 = gates[i].get("plaza_center", Vector2.ZERO)
		var d := click_world.distance_to(pc)
		if d < best_d:
			best_d = d
			best_idx = i
	board_manager.select_gate(best_idx)
	AudioManager.play("ui_click", 0.04, -5.0)
	_refresh_castle_siege_hud()
	minimap.accept_event()


func _update_minimap(force: bool = false) -> void:
	if _minimap_dots == null or not is_instance_valid(_minimap_dots) or (minimap != null and not minimap.visible):
		return
	var dots_layer := _minimap_dots as _MinimapDotsLayer
	if dots_layer == null:
		return
	var map_node := get_tree().get_first_node_in_group("arena_map")
	var is_castle := map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
	var world_rect: Rect2 = map_node.get_world_bounds() if (is_castle and map_node.has_method("get_world_bounds")) else ARENA_WORLD
	dots_layer.is_castle_mode = is_castle

	var u_pts := PackedVector2Array()
	if board_manager != null:
		for u in board_manager.slot_units:
			if u != null and is_instance_valid(u):
				var p: Vector2 = u.global_position
				u_pts.append(Vector2((p.x - world_rect.position.x) / world_rect.size.x * minimap.size.x, (p.y - world_rect.position.y) / world_rect.size.y * minimap.size.y))
	var e_pts := PackedVector2Array()
	var attacked_gates := {}
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e):
			var p: Vector2 = e.global_position
			e_pts.append(Vector2((p.x - world_rect.position.x) / world_rect.size.x * minimap.size.x, (p.y - world_rect.position.y) / world_rect.size.y * minimap.size.y))
			var eg := str(e.get("target_gate_id"))
			if eg != "":
				attacked_gates[eg] = true

	if is_castle and map_node != null and map_node.has_method("get_gate_configs"):
		var cc: Vector2 = map_node.get_castle_center()
		var c_min := cc - Vector2(180.0, 110.0)
		var c_max := cc + Vector2(180.0, 110.0)
		dots_layer.castle_box = Rect2(
			Vector2((c_min.x - world_rect.position.x) / world_rect.size.x * minimap.size.x, (c_min.y - world_rect.position.y) / world_rect.size.y * minimap.size.y),
			Vector2((c_max.x - c_min.x) / world_rect.size.x * minimap.size.x, (c_max.y - c_min.y) / world_rect.size.y * minimap.size.y)
		)
		var gm_arr: Array[Dictionary] = []
		var gates: Array = map_node.get_gate_configs()
		var active_idx := board_manager.active_gate_index if board_manager != null else 0
		for gi in range(gates.size()):
			var g: Dictionary = gates[gi]
			var gid := str(g.get("id", ""))
			var gp: Vector2 = g.get("plaza_center", cc)
			var mp := Vector2((gp.x - world_rect.position.x) / world_rect.size.x * minimap.size.x, (gp.y - world_rect.position.y) / world_rect.size.y * minimap.size.y)
			gm_arr.append({
				"pos": mp,
				"active": gi == active_idx,
				"threatened": _threatened_gate_ids.has(gid),
				"attacked": attacked_gates.has(gid),
			})
		dots_layer.gate_markers = gm_arr
		var cam := get_viewport().get_camera_2d()
		if cam != null:
			var half_w := (get_viewport().get_visible_rect().size * 0.5) / Vector2(maxf(0.01, cam.zoom.x), maxf(0.01, cam.zoom.y))
			var cam_tl := cam.get_screen_center_position() - half_w
			var cam_size := half_w * 2.0
			dots_layer.cam_box = Rect2(
				Vector2((cam_tl.x - world_rect.position.x) / world_rect.size.x * minimap.size.x, (cam_tl.y - world_rect.position.y) / world_rect.size.y * minimap.size.y),
				Vector2(cam_size.x / world_rect.size.x * minimap.size.x, cam_size.y / world_rect.size.y * minimap.size.y)
			)
		_refresh_castle_siege_hud()
	elif not force and u_pts == dots_layer.unit_pts and e_pts == dots_layer.enemy_pts:
		return

	dots_layer.unit_pts = u_pts
	dots_layer.enemy_pts = e_pts
	dots_layer.queue_redraw()

var _low_hp_target_alpha: float = 0.0

func _setup_low_hp_vignette() -> void:
	_low_hp_vignette = ColorRect.new()
	_low_hp_vignette.color = Color(0.9, 0.15, 0.15, 0.0)
	_low_hp_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_low_hp_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low_hp_vignette.z_index = 60
	add_child(_low_hp_vignette)

func _update_low_hp_vignette(rescan: bool = true) -> void:
	if _low_hp_vignette == null or not is_instance_valid(_low_hp_vignette) or not _low_hp_vignette.visible:
		return
	if rescan:
		var low := false
		if board_manager != null:
			for u in board_manager.slot_units:
				if u != null and is_instance_valid(u) and u.max_hp > 0 and (u.hp / u.max_hp) < 0.3:
					low = true
					break
		_low_hp_target_alpha = 0.22 if low else 0.0
	if absf(_low_hp_vignette.color.a - _low_hp_target_alpha) < 0.004:
		if _low_hp_vignette.color.a != _low_hp_target_alpha:
			_low_hp_vignette.color.a = _low_hp_target_alpha
		return
	_low_hp_vignette.color.a = lerpf(_low_hp_vignette.color.a, _low_hp_target_alpha, 0.15)

func _apply_gameplay_settings() -> void:
	if settings_panel == null or not is_instance_valid(settings_panel):
		return
	var prev_auto := auto_start_enabled
	auto_start_enabled = settings_panel.auto_start_enabled
	prep_timer_seconds = settings_panel.prep_timer_seconds
	if is_prep_phase:
		if auto_start_enabled and not prev_auto:
			_prep_timer_active = true
			prep_countdown = prep_timer_seconds
		elif not auto_start_enabled:
			_prep_timer_active = false
	if minimap != null:
		minimap.visible = settings_panel.show_minimap
	if _low_hp_vignette != null:
		_low_hp_vignette.visible = settings_panel.show_vignette
	_update_prep_timer_label()

func _update_prep_timer_label() -> void:
	if prep_timer_label == null or not is_instance_valid(prep_timer_label):
		return
	var show_timer := is_prep_phase and auto_start_enabled and _prep_timer_active
	prep_timer_label.visible = show_timer
	if _prep_timer_pill != null and is_instance_valid(_prep_timer_pill):
		_prep_timer_pill.visible = show_timer
	if not show_timer:
		_last_prep_timer_key = ""
		return
	var next_text := "AUTO %ds" % maxi(0, int(ceil(prep_countdown)))
	var next_color := UITheme.GOLD_TEXT if prep_countdown > 5.0 else UITheme.BURGUNDY_TEXT
	var cache_key := "%s_%s" % [next_text, next_color.to_html()]
	if cache_key == _last_prep_timer_key:
		return
	_last_prep_timer_key = cache_key
	prep_timer_label.text = next_text
	prep_timer_label.add_theme_color_override("font_color", next_color)

func _on_settings_button_pressed() -> void:
	if settings_panel == null:
		return
	if settings_panel.visible:
		settings_panel.close()
	else:
		if codex_panel != null and codex_panel.visible:
			codex_panel.close()
		if shop_panel != null and shop_panel.visible:
			shop_panel.close()
		_close_combo_sidebar()
		_close_leaderboard_sidebar()
		if settings_panel.has_method("set_exit_wave_context"):
			var active_w := wave_spawner != null and wave_spawner.is_wave_active
			var disp_w := wave_spawner.current_wave if active_w else (wave_spawner.current_wave + 1 if wave_spawner != null else 1)
			settings_panel.set_exit_wave_context(active_w, disp_w)
		settings_panel.open()


func export_run_state() -> Dictionary:
	_return_held_inspect_card()
	var completed_wave := 0
	if wave_spawner != null:
		completed_wave = maxi(0, wave_spawner.current_wave - 1) if wave_spawner.is_wave_active else wave_spawner.current_wave
	var serialized_deck: Array[Dictionary] = []
	for c in deck:
		if c != null:
			serialized_deck.append(GameConfig.serialize_card(c))
	var serialized_hand: Array[Dictionary] = []
	for c in hand:
		if c != null:
			serialized_hand.append(GameConfig.serialize_card(c))
	var serialized_slots: Array = []
	var serialized_homes: Array = []
	var unit_count := 0
	if board_manager != null:
		var fallen_map: Dictionary = board_manager.get("_fallen_slots") if board_manager.get("_fallen_slots") is Dictionary else {}
		for i in range(board_manager.slot_cards.size()):
			var sc: CardData = board_manager.slot_cards[i]
			var hp_pos: Vector2 = board_manager._get_slot_home_position(i)
			if sc == null and fallen_map.has(i):
				var f_info: Variant = fallen_map.get(i)
				if f_info is Dictionary:
					sc = (f_info as Dictionary).get("card") as CardData
					if (f_info as Dictionary).has("home"):
						hp_pos = (f_info as Dictionary).get("home")
			if sc != null:
				serialized_slots.append(GameConfig.serialize_card(sc))
				unit_count += 1
			else:
				serialized_slots.append({})
			serialized_homes.append([hp_pos.x, hp_pos.y])
	var state := {
		"mode": GameConfig.mode,
		"difficulty": GameConfig.difficulty,
		"completed_wave": completed_wave,
		"display_wave": completed_wave + 1,
		"chips": wave_spawner.chips if wave_spawner != null else 360,
		"energy_orbs": wave_spawner.energy_orbs if wave_spawner != null else 0,
		"current_draw_cost": current_draw_cost,
		"units_count": unit_count,
		"deck": serialized_deck,
		"hand": serialized_hand,
		"slot_cards": serialized_slots,
		"slot_homes": serialized_homes,
		"active_run_buffs": board_manager.active_run_buffs.duplicate(true) if board_manager != null else {},
		"owned_relic_ids": shop_panel.owned_relic_ids.duplicate() if shop_panel != null else [],
		"drl_relic_level": int(shop_panel.get("drl_relic_level")) if shop_panel != null else 0,
		"shop_rerolls_this_wave": int(shop_panel.get("rerolls_this_wave")) if shop_panel != null else 0,
		"shop_purchases_this_wave": int(shop_panel.get("purchases_this_wave")) if shop_panel != null else 0,
		"shop_last_refresh_wave": int(shop_panel.get("last_refresh_wave")) if shop_panel != null else 1,
		"active_relic_ids": active_relic_ids.duplicate(),
		"active_passive_relic_ids": active_passive_relic_ids.duplicate(),
		"pending_relic_drops": pending_relic_drops.duplicate(true),
		"run_dropped_relic_ids": wave_spawner.run_dropped_relic_ids.duplicate() if wave_spawner != null else [],
		"non_boss_drops_this_run": wave_spawner.non_boss_drops_this_run if wave_spawner != null else 0,
		"spyglass_used_this_wave": _spyglass_used_this_wave,
		"mulligan_used_this_wave": _mulligan_used_this_wave,
		"courier_last_wave_given": _courier_last_wave_given,
		"bastion_chalice_charges": _bastion_chalice_charges,
		"cataclysm_seal_used": _cataclysm_seal_used,
		"aegis_used_this_wave": _aegis_used_this_wave,
		"chronos_used_this_wave": _chronos_used_this_wave,
		"mirror_used": _mirror_used,
		"sun_joker_claimed": _sun_joker_claimed,
		"codex_stats": codex_stats.duplicate(true),
		"discovered_cards": discovered_cards.duplicate(),
		"speed_index": _speed_index,
	}
	var map_node := get_tree().get_first_node_in_group("arena_map")
	if map_node != null:
		if map_node.has_method("get_branch_tier"):
			state["map_branch_tier"] = int(map_node.get_branch_tier())
		if map_node.has_method("get_path_count"):
			state["map_path_count"] = int(map_node.get_path_count())
		if map_node.has_method("get_map_seed"):
			state["map_seed"] = int(map_node.get_map_seed())
	if wave_spawner != null:
		state["threatened_gate_ids"] = wave_spawner.threatened_gate_ids.duplicate()
		state["threatened_branches"] = wave_spawner.threatened_branches.duplicate(true)
		state["wave_squad_theme"] = int(wave_spawner.current_wave_theme)
		if wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle):
			state["castle_hp"] = wave_spawner.royal_castle.hp
			state["castle_max_hp"] = wave_spawner.royal_castle.max_hp
		if wave_spawner.tower != null and is_instance_valid(wave_spawner.tower):
			state["tower_hp"] = wave_spawner.tower.hp
			state["tower_max_hp"] = wave_spawner.tower.max_hp
		if wave_spawner.heart_fountain != null and is_instance_valid(wave_spawner.heart_fountain):
			state["fountain_hp"] = wave_spawner.heart_fountain.hp
			state["fountain_max_hp"] = wave_spawner.heart_fountain.max_hp
	return state


func _restore_loaded_run(state: Dictionary) -> void:
	GameConfig.difficulty = str(state.get("difficulty", GameConfig.difficulty))
	var completed_wave := maxi(0, int(state.get("completed_wave", 0)))
	var saved_chips := int(state.get("chips", wave_spawner.starting_chips if wave_spawner != null else 360))
	var saved_draw_cost := int(state.get("current_draw_cost", _get_wave_base_draw_cost(completed_wave + 1)))

	if wave_spawner != null:
		wave_spawner.current_wave = completed_wave
		wave_spawner.is_wave_active = false
		wave_spawner.chips = saved_chips
		wave_spawner.chips_changed.emit(wave_spawner.chips)
		wave_spawner.energy_orbs = maxi(0, int(state.get("energy_orbs", 0)))
		wave_spawner.energy_orbs_changed.emit(wave_spawner.energy_orbs)
		if wave_spawner.royal_castle != null and is_instance_valid(wave_spawner.royal_castle) and state.has("castle_hp"):
			wave_spawner.royal_castle.max_hp = float(state.get("castle_max_hp", wave_spawner.royal_castle.max_hp))
			wave_spawner.royal_castle.hp = clampf(float(state.get("castle_hp", wave_spawner.royal_castle.max_hp)), 1.0, wave_spawner.royal_castle.max_hp)
			wave_spawner.royal_castle._update_bar()
			_on_castle_hp_updated(wave_spawner.royal_castle.hp, wave_spawner.royal_castle.max_hp, "")
		if wave_spawner.tower != null and is_instance_valid(wave_spawner.tower) and state.has("tower_hp"):
			wave_spawner.tower.max_hp = float(state.get("tower_max_hp", wave_spawner.tower.max_hp))
			wave_spawner.tower.hp = clampf(float(state.get("tower_hp", wave_spawner.tower.max_hp)), 1.0, wave_spawner.tower.max_hp)
			wave_spawner.tower._update_bar()
		if wave_spawner.heart_fountain != null and is_instance_valid(wave_spawner.heart_fountain) and state.has("fountain_hp"):
			wave_spawner.heart_fountain.max_hp = float(state.get("fountain_max_hp", wave_spawner.heart_fountain.max_hp))
			wave_spawner.heart_fountain.hp = clampf(float(state.get("fountain_hp", wave_spawner.heart_fountain.max_hp)), 1.0, wave_spawner.heart_fountain.max_hp)
			wave_spawner.heart_fountain._update_bar()
		var map_node := get_tree().get_first_node_in_group("arena_map")
		if map_node != null and map_node.has_method("generate_map"):
			var saved_seed := int(state.get("map_seed", 0))
			var is_c := map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
			if is_c:
				var saved_tier := int(state.get("map_branch_tier", 0))
				if saved_tier <= 0:
					saved_tier = clampi(1 + int(completed_wave / 10), 1, ArenaMapGenerator.MAX_BRANCHES_PER_GATE) if GameConfig.mode == GameConfig.MODE_INFINITY else 1
				map_node.generate_map(saved_seed, saved_tier)
			elif GameConfig.mode == GameConfig.MODE_INFINITY:
				var saved_paths := int(state.get("map_path_count", 0))
				if saved_paths <= 0:
					saved_paths = clampi(2 + int(completed_wave / 10), 2, 6)
				map_node.generate_map(saved_seed, saved_paths)
		if wave_spawner.has_method("restore_threat_state"):
			wave_spawner.restore_threat_state(state.get("threatened_gate_ids", []), state.get("threatened_branches", {}), completed_wave + 1)
		_threatened_gate_ids = wave_spawner.threatened_gate_ids.duplicate()
		if "threatened_branches" in wave_spawner:
			_threatened_branches = wave_spawner.threatened_branches.duplicate(true)
		if map_node != null and map_node.has_method("update_threatened_paths"):
			map_node.update_threatened_paths(_threatened_gate_ids, _threatened_branches, true)
		wave_spawner.wave_changed.emit(completed_wave + 1, wave_spawner.max_waves)

	if board_manager != null:
		for i in range(board_manager.slot_cards.size()):
			board_manager._clear_slot(i)
		var raw_buffs: Variant = state.get("active_run_buffs", {})
		if raw_buffs is Dictionary and not (raw_buffs as Dictionary).is_empty():
			board_manager.active_run_buffs = (raw_buffs as Dictionary).duplicate(true)
			board_manager.max_squad_stamina = 100.0 + float(board_manager.active_run_buffs.get("stamina_bonus", 0.0))
			board_manager.squad_stamina = board_manager.max_squad_stamina
			board_manager.stamina_regen_per_sec = 16.0 * float(board_manager.active_run_buffs.get("stamina_regen_mult", 1.0))
			board_manager.stamina_changed.emit(board_manager.squad_stamina, board_manager.max_squad_stamina)
		var raw_homes: Variant = state.get("slot_homes", [])
		if raw_homes is Array:
			for i in range((raw_homes as Array).size()):
				var pair: Variant = raw_homes[i]
				if pair is Array and (pair as Array).size() >= 2:
					board_manager._set_slot_home_position(i, Vector2(float(pair[0]), float(pair[1])))
		var raw_slots: Variant = state.get("slot_cards", [])
		if raw_slots is Array:
			board_manager.suppress_relic_summon_triggers = true
			for i in range((raw_slots as Array).size()):
				var entry: Variant = raw_slots[i]
				if entry is Dictionary and not (entry as Dictionary).is_empty():
					var sc := GameConfig.deserialize_card(entry)
					if sc != null:
						board_manager.summon_card_to_slot(sc, i)
						GameConfig.discover_card(sc)
			board_manager.suppress_relic_summon_triggers = false
		board_manager.reset_units_to_pedestals()
		board_manager._refresh_board_state()

	deck.clear()
	var raw_deck: Variant = state.get("deck", [])
	if raw_deck is Array:
		for d in raw_deck:
			if d is Dictionary:
				var dc := GameConfig.deserialize_card(d)
				if dc != null:
					deck.append(dc)
	if deck.is_empty():
		_build_starter_deck()

	hand.clear()
	var raw_hand: Variant = state.get("hand", [])
	if raw_hand is Array:
		for h in raw_hand:
			if h is Dictionary:
				var hc := GameConfig.deserialize_card(h)
				if hc != null:
					hand.append(hc)
					GameConfig.discover_card(hc)

	var raw_stats: Variant = state.get("codex_stats", {})
	if raw_stats is Dictionary and not (raw_stats as Dictionary).is_empty():
		codex_stats = (raw_stats as Dictionary).duplicate(true)

	var raw_disc: Variant = state.get("discovered_cards", [])
	if raw_disc is Array:
		discovered_cards = (raw_disc as Array).duplicate()

	active_relic_ids.clear()
	var raw_active_relics: Variant = state.get("active_relic_ids", state.get("owned_relic_ids", []))
	if raw_active_relics is Array:
		for rid in raw_active_relics:
			var r_str := str(rid)
			if not active_relic_ids.has(r_str):
				active_relic_ids.append(r_str)
	active_passive_relic_ids.clear()
	if state.has("active_passive_relic_ids"):
		var raw_passive: Variant = state.get("active_passive_relic_ids", [])
		if raw_passive is Array:
			var max_restore_passives := GameConfig.MAX_ACTIVE_PASSIVE_RELICS + (GameConfig.PASSIVE_CAPACITY_BONUS if (raw_passive as Array).has(GameConfig.RELIC_CAPACITY_RELIC_ID) else 0)
			for pid in raw_passive:
				var p_str := str(pid)
				if active_relic_ids.has(p_str) and _is_passive_relic(p_str) and not active_passive_relic_ids.has(p_str):
					if active_passive_relic_ids.size() < max_restore_passives:
						active_passive_relic_ids.append(p_str)
	else:
		for rid in active_relic_ids:
			_auto_activate_passive_if_room(rid, false)
	if shop_panel != null:
		shop_panel.owned_relic_ids.clear()
		var raw_relics: Variant = state.get("owned_relic_ids", [])
		if raw_relics is Array:
			for rid in raw_relics:
				var r_str := str(rid)
				if not shop_panel.owned_relic_ids.has(r_str):
					shop_panel.owned_relic_ids.append(r_str)
		for rid in active_relic_ids:
			if not shop_panel.owned_relic_ids.has(rid):
				shop_panel.owned_relic_ids.append(rid)
		var saved_drl_lvl := int(state.get("drl_relic_level", 1 if shop_panel.owned_relic_ids.has(ShopPanelScript.DRL_CODEX_RELIC_ID) else 0))
		shop_panel.drl_relic_level = clampi(saved_drl_lvl, 0, ShopPanelScript.MAX_DRL_RELIC_LEVEL)
		if board_manager != null and board_manager.has_method("set_drl_policy_level"):
			board_manager.set_drl_policy_level(shop_panel.drl_relic_level if _has_active_relic(ShopPanelScript.DRL_CODEX_RELIC_ID) else 0)
		shop_panel.last_refresh_wave = maxi(1, int(state.get("shop_last_refresh_wave", 1)))
		shop_panel.sync_round_without_reset(completed_wave + 1)
		shop_panel.rerolls_this_wave = maxi(0, int(state.get("shop_rerolls_this_wave", 0)))
		shop_panel.purchases_this_wave = maxi(0, int(state.get("shop_purchases_this_wave", 0)))
		shop_panel._update_cards()
		shop_panel._update_buttons()
	pending_relic_drops.clear()
	var raw_drops: Variant = state.get("pending_relic_drops", [])
	if raw_drops is Array:
		for d in raw_drops:
			if d is Dictionary:
				pending_relic_drops.append((d as Dictionary).duplicate(true))
	if wave_spawner != null:
		wave_spawner.run_dropped_relic_ids.clear()
		var raw_dropped_ids: Variant = state.get("run_dropped_relic_ids", [])
		if raw_dropped_ids is Array:
			for did in raw_dropped_ids:
				wave_spawner.run_dropped_relic_ids.append(str(did))
		wave_spawner.non_boss_drops_this_run = int(state.get("non_boss_drops_this_run", 0))
	_spyglass_used_this_wave = bool(state.get("spyglass_used_this_wave", false))
	_mulligan_used_this_wave = bool(state.get("mulligan_used_this_wave", false))
	_courier_last_wave_given = int(state.get("courier_last_wave_given", 1))
	_bastion_chalice_charges = int(state.get("bastion_chalice_charges", 2))
	_cataclysm_seal_used = bool(state.get("cataclysm_seal_used", false))
	_aegis_used_this_wave = bool(state.get("aegis_used_this_wave", false))
	_chronos_used_this_wave = bool(state.get("chronos_used_this_wave", false))
	_mirror_used = bool(state.get("mirror_used", state.get("mirror_used_this_wave", false)))
	_sun_joker_claimed = bool(state.get("sun_joker_claimed", false))
	_sync_active_relics_everywhere()

	var spd_idx := clampi(int(state.get("speed_index", 0)), 0, GAME_SPEED_LEVELS.size() - 1)
	set_game_speed(GAME_SPEED_LEVELS[spd_idx])
	_on_prep_phase_started(completed_wave + 1)
	if wave_spawner != null and state.has("wave_squad_theme"):
		wave_spawner.current_wave_theme = clampi(int(state.get("wave_squad_theme", 0)), 0, 3) as WaveSpawner.WaveSquadTheme
	var cam := get_parent().get_node_or_null("Camera2D") if get_parent() != null else null
	if cam != null and cam.has_method("_on_prep_phase_started"):
		cam.call("_on_prep_phase_started", completed_wave + 1)
	current_draw_cost = maxi(30, saved_draw_cost)
	_update_draw_button_text()
	_refresh_run_buffs_ui()
	_rebuild_hand_ui()
	show_wave_banner("RESUMED WAVE %d" % (completed_wave + 1), UITheme.GOLD_TEXT, 1.8)

func _apply_icon_button_style(btn: Button, empty_sb: StyleBoxEmpty, hover_sb: StyleBox) -> void:
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("disabled", empty_sb)
	btn.add_theme_stylebox_override("focus", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)

func _make_pixel_stylebox(tex: Texture2D, margin: int = 6) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	return sb

func _on_prep_phase_started(next_wave: int) -> void:
	is_prep_phase = true
	_selected_deploy_card_idx = -1
	_hide_mobile_card_preview()
	_stop_merge_chain()
	if board_manager != null:
		board_manager.set_deploy_preview(false)
	var in_battle := wave_spawner != null and wave_spawner.is_wave_active
	AudioManager.set_music_mode("battle" if in_battle else "prep")
	AudioManager.set_ambient_mode("battle" if in_battle else "prep")
	_prep_timer_active = auto_start_enabled
	prep_countdown = prep_timer_seconds
	_update_prep_timer_label()
	_pending_draws = 0
	_spyglass_used_this_wave = false
	_mulligan_used_this_wave = false
	_aegis_used_this_wave = false
	_chronos_used_this_wave = false
	if _espresso_regen_active and board_manager != null:
		_espresso_regen_active = false
		var cur_st_mult := float(board_manager.active_run_buffs.get("stamina_regen_mult", 1.0))
		board_manager.active_run_buffs["stamina_regen_mult"] = maxf(1.0, cur_st_mult - 0.30)
	current_draw_cost = _get_discounted_draw_cost(_get_wave_base_draw_cost(next_wave))
	is_selecting_hand_fusion = false
	board_manager.reset_units_to_pedestals()
	if next_wave >= 2 and _courier_last_wave_given < next_wave and _has_active_relic("sovereigns_courier_scroll"):
		_courier_last_wave_given = next_wave
		if hand.size() < _get_max_hand_size():
			_draw_one_card(true)
			_play_relic_trigger_fx("sovereigns_courier_scroll", "COURIER +1 FREE CARD!", Color(0.96, 0.86, 0.48))
	if prep_gallery:
		prep_gallery.visible = false
	_shuffle_on_table_in = true
	_animate_table_in()
	start_wave_button.disabled = false
	start_wave_button.text = ""
	if _orb_dim:
		_orb_dim.visible = false
	sell_zone_panel.visible = true
	if shop_panel:
		shop_panel.close()
		if shop_panel.has_method("on_wave_prep_started"):
			shop_panel.call("on_wave_prep_started", next_wave)
		else:
			shop_panel.sync_round_without_reset(next_wave)
	_update_draw_button_text()
	_update_wave_type_label(next_wave)
	_set_all_unit_badges_visible(true)
	_refresh_tactics_dock()
	_refresh_castle_siege_hud()
	_resolve_all_joker_morphs_immediately()
	_refresh_active_relic_hud()
	_rebuild_hand_ui()
	if next_wave == 1 and not _tutorial_shown_this_run and not GameConfig.arena_tutorial_done and (board_manager == null or not board_manager.training_mode):
		_tutorial_shown_this_run = true
		_schedule_arena_tutorial_start()
	if board_manager != null and not _needs_initial_hand_deal and not _initial_deal_running:
		var bonus_draws := int(board_manager.active_run_buffs.get("free_draws", 0))
		if bonus_draws > 0:
			_deal_free_bonus_draws(bonus_draws)

func _on_combat_phase_started(active_wave: int) -> void:
	_return_held_inspect_card()
	_selected_deploy_card_idx = -1
	_hide_mobile_card_preview()
	_stop_merge_chain()
	GameConfig.haptic(20)
	if _relic_prep_modal != null and is_instance_valid(_relic_prep_modal):
		_relic_prep_modal.visible = false
	is_prep_phase = false
	is_selecting_hand_fusion = false
	board_manager.set_deploy_preview(false)
	_prep_timer_active = false
	board_manager.reset_wave_leaderboard()
	board_manager.apply_combat_start_relics()
	AudioManager.set_music_mode("battle")
	AudioManager.set_ambient_mode("storm" if active_wave >= 5 else "battle")
	_update_wave_type_label(active_wave)
	if active_wave > 0 and active_wave % 10 == 0:
		var bname: String = wave_spawner.get_boss_banner_name(active_wave) if (wave_spawner != null and wave_spawner.has_method("get_boss_banner_name")) else "ABYSSAL OVERLORD"
		show_wave_banner("BOSS WAVE %d — %s & ESCORTS!" % [active_wave, bname], Color(1.0, 0.36, 0.24), 2.4)
	elif active_wave > 0 and active_wave % 5 == 0:
		var eth := wave_spawner.get_wave_theme_label(active_wave) if (wave_spawner != null and wave_spawner.has_method("get_wave_theme_label")) else ""
		show_wave_banner(("ELITE WAVE %d — %s!" % [active_wave, eth]) if eth != "" else ("ELITE WAVE %d!" % active_wave), Color(1.0, 0.62, 0.25), 1.9)
	else:
		var wth := wave_spawner.get_wave_theme_label(active_wave) if (wave_spawner != null and wave_spawner.has_method("get_wave_theme_label")) else ""
		show_wave_banner(("WAVE %d — %s!" % [active_wave, wth]) if wth != "" else ("WAVE %d" % active_wave), Color(1.0, 0.92, 0.45), 1.6)
	_refresh_hand_poker_state()
	_refresh_active_relic_hud()
	_finish_initial_hand_deal_immediately()
	_resolve_all_joker_morphs_immediately()
	_shuffle_on_table_in = false
	_pending_draws = 0
	if _deck_anim_tween and _deck_anim_tween.is_valid():
		_deck_anim_tween.kill()
	_clear_shuffle_cards()
	_shuffling = false
	if prep_gallery:
		prep_gallery.visible = false
	_animate_table_out()
	_dragging_idx = -1
	_card_hold_idx = -1
	_card_hold_triggered = false
	sell_zone_panel.visible = false
	if merge_hover != null and is_instance_valid(merge_hover):
		merge_hover.visible = false
	start_wave_button.disabled = true
	start_wave_button.text = ""
	if _orb_dim:
		_orb_dim.visible = false
	_update_draw_button_text()
	_set_all_unit_badges_visible(false)
	_refresh_tactics_dock()
	_fade_out_enemy_flags()
	_refresh_castle_siege_hud()
	_refresh_active_relic_hud()
	_rebuild_hand_ui()

func _set_all_unit_badges_visible(show: bool) -> void:
	if board_manager == null:
		return
	for unit in board_manager.slot_units:
		if unit != null and is_instance_valid(unit):
			if unit.has_method("set_badge_visible"):
				unit.set_badge_visible(show)
			unit.queue_redraw()

func _apply_table_offset(offset: Vector2) -> void:
	_table_offset = offset
	if table_rect and is_instance_valid(table_rect):
		table_rect.position = _table_home + offset
	if draw_button and is_instance_valid(draw_button):
		draw_button.position = _draw_home + offset
	if fusion_button and is_instance_valid(fusion_button):
		fusion_button.position = _fusion_home + offset
	if sell_zone_panel and is_instance_valid(sell_zone_panel):
		sell_zone_panel.position = _sell_home + offset
	var max_drop: float = maxf(1.0, table_rect.size.y + 40.0) if (table_rect and is_instance_valid(table_rect)) else 460.0
	var t := clampf(offset.y / max_drop, 0.0, 1.0)
	if _stamina_panel and is_instance_valid(_stamina_panel):
		_stamina_panel.position = _stamina_home
	if speed_button and is_instance_valid(speed_button):
		var k := clampf(offset.y / 90.0, 0.0, 1.0)
		speed_button.position = _speed_home.lerp(_speed_down_pos, k)
	if hand_container and is_instance_valid(hand_container):
		var drop_y := 52.0 if _is_mobile() else 42.0
		hand_container.position = _hand_home + Vector2(0.0, lerpf(0.0, drop_y, t))
	if _hand_status_panel and is_instance_valid(_hand_status_panel):
		_hand_status_panel.position = _hand_status_home + Vector2(0.0, lerpf(0.0, 20.0, t))
		_hand_status_panel.modulate.a = clampf(1.0 - t * 1.35, 0.0, 1.0)
		_hand_status_panel.visible = t < 0.78

func _set_table_shown(shown: bool, instant: bool = false) -> void:
	if table_rect == null or not is_instance_valid(table_rect):
		return
	if table_tween and table_tween.is_valid():
		table_tween.kill()
	var target := Vector2.ZERO if shown else Vector2(0.0, table_rect.size.y + 40.0)
	if instant:
		_apply_table_offset(target)
		return
	var entry_delay := 0.18 if (shown and _needs_initial_hand_deal) else 0.0
	table_tween = create_tween()
	table_tween.set_ignore_time_scale(true)
	if entry_delay > 0.0:
		table_tween.tween_interval(entry_delay)
	table_tween.tween_callback(func(): AudioManager.play("card_flip", 0.05, -7.0))
	table_tween.tween_method(_apply_table_offset, _table_offset, target, 0.42 if shown else 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if shown else Tween.EASE_IN)
	if shown:
		table_tween.tween_callback(func():
			if _shuffle_on_table_in and is_prep_phase and (shop_panel == null or not shop_panel.visible):
				_shuffle_on_table_in = false
				var on_shuffle_done := Callable()
				if _needs_initial_hand_deal:
					_needs_initial_hand_deal = false
					on_shuffle_done = Callable(self, "_start_initial_hand_deal")
				_play_deck_shuffle(on_shuffle_done, false)
			elif _needs_initial_hand_deal and is_prep_phase:
				_needs_initial_hand_deal = false
				_start_initial_hand_deal()
		)

func _animate_table_in() -> void:
	_set_table_shown(true)

func _animate_table_out() -> void:
	_set_table_shown(false)

func _on_start_wave_pressed() -> void:
	if board_manager != null and not board_manager.training_mode:
		var deployed := board_manager.get_deployed_unit_count()
		var max_units := board_manager.get_max_deployed_units()
		if deployed > max_units:
			AudioManager.play("ui_click", 0.04, -6.0)
			_show_split_second_error("UNITS OVERLOADED (%d/%d)! RECALL OR SELL A UNIT" % [deployed, max_units])
			return
	if wave_spawner.start_next_wave():
		AudioManager.play("ui_click", 0.04, -2.0)
		_trigger_orb_click_fx()
		_tween_orb_hover(0.0, 0.20)
		if _orb_dim:
			_orb_dim.visible = false
			_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)
	else:
		if _orb_dim:
			_orb_dim.visible = false
			_orb_dim.color = Color(0.0, 0.05, 0.1, 0.6)

func _on_unit_recall_requested(slot_index: int) -> void:
	if not is_prep_phase:
		hand_status_label.text = "WAIT FOR WAVE END TO RECALL!"
		return
	if hand.size() >= _get_max_hand_size():
		hand_status_label.text = "HAND FULL (%d/%d)!" % [hand.size(), _get_max_hand_size()]
		return
	if _selected_slot == slot_index:
		_close_inspector()
	var recalled := board_manager.recall_unit_from_slot(slot_index)
	if recalled != null:
		hand.append(recalled)
		AudioManager.play("card_flip", 0.05, -4.0)
		hand_status_label.text = "RETURNED %s TO TABLE" % recalled.card_name.to_upper()
		_update_draw_button_text()
		_rebuild_hand_ui()

func _build_starter_deck() -> void:
	deck.clear()
	var suit_names := {
		CardData.Suit.SPADE: "Footpad",
		CardData.Suit.HEART: "Herbalist Monk",
		CardData.Suit.CLUB: "Militia Woodsman",
		CardData.Suit.DIAMOND: "Village Hunter"
	}
	for suit in suit_names.keys():
		for rank in range(2, 15):
			var c := CardData.new()
			c.suit = suit
			c.rank = rank
			c.card_name = suit_names[suit]
			var forge_lvl := GameConfig.get_card_upgrade_level(c)
			if forge_lvl > 0:
				var bonus := GameConfig.get_card_upgrade_bonus(c.suit, false, forge_lvl)
				c.bonus_hp += float(bonus["hp"])
				c.bonus_atk += float(bonus["atk"])
				c.merge_history.append("Forged +%d" % forge_lvl)
			deck.append(c)

	for joker_name in ["Sun Joker", "Moon Joker"]:
		var joker := CardData.new()
		joker.is_joker = true
		joker.is_moon_variant = (joker_name == "Moon Joker")
		joker.rank = 14
		joker.card_name = joker_name
		var j_lvl := GameConfig.get_card_upgrade_level(joker)
		if j_lvl > 0:
			var j_bonus := GameConfig.get_card_upgrade_bonus(joker.suit, true, j_lvl)
			joker.bonus_hp += float(j_bonus["hp"])
			joker.bonus_atk += float(j_bonus["atk"])
			joker.merge_history.append("Forged +%d" % j_lvl)
		deck.append(joker)
	deck.shuffle()
	_deck_draw_count = 0


func _setup_inspect_drop_slot() -> void:
	var is_mob := _is_mobile()
	_inspect_drop_slot = PanelContainer.new()
	_inspect_drop_slot.position = (Vector2(20.0, 418.0) if is_mob else Vector2(34.0, 444.0)) + Vector2(0.0, _bot_off())
	_inspect_drop_slot.size = Vector2(96.0, 112.0) if is_mob else Vector2(70.0, 88.0)
	_inspect_drop_slot.z_index = 106
	_inspect_drop_slot.tooltip_text = "Drop a card or unit here to hold & inspect (drag back to hand or close scroll to return)"
	_inspect_drop_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE if is_mob else Control.MOUSE_FILTER_STOP
	_inspect_drop_slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_inspect_drop_slot.visible = not is_mob
	_set_inspect_slot_hover(false)
	_inspect_drop_slot.gui_input.connect(_on_inspect_slot_gui_input)
	add_child(_inspect_drop_slot)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspect_drop_slot.add_child(vb)

	_inspect_slot_thumb = TextureRect.new()
	_inspect_slot_thumb.custom_minimum_size = Vector2(54.0, 74.0) if is_mob else Vector2(40.0, 56.0)
	_inspect_slot_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_inspect_slot_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_inspect_slot_thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_inspect_slot_thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_inspect_slot_thumb)

	_inspect_slot_lbl = Label.new()
	_inspect_slot_lbl.text = "INSPECT"
	_inspect_slot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inspect_slot_lbl.add_theme_font_override("font", FONT_HUD)
	_inspect_slot_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 7)
	_inspect_slot_lbl.add_theme_color_override("font_color", Color(0.95, 0.86, 0.56))
	_inspect_slot_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	_inspect_slot_lbl.add_theme_constant_override("outline_size", 2)
	_inspect_slot_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_inspect_slot_lbl)


func _set_inspect_slot_hover(hovered: bool) -> void:
	_inspect_slot_hovered = hovered
	if _inspect_drop_slot == null or not is_instance_valid(_inspect_drop_slot):
		return
	var tint := Color(0.70, 1.25, 1.35) if hovered else Color.WHITE
	_inspect_drop_slot.add_theme_stylebox_override("panel", _make_nb_full_sb(TEX_BORDER_INSPECT_SLOT, 8.0, 8.0, 8.0, 8.0, tint))


func _refresh_inspect_slot_thumb() -> void:
	if _inspect_slot_thumb == null or not is_instance_valid(_inspect_slot_thumb):
		return
	if _inspect_slot_card != null:
		_inspect_slot_thumb.texture = _get_card_texture(_inspect_slot_card)
		_inspect_slot_thumb.visible = not _inspect_drag_moved
		_inspect_slot_lbl.text = _inspect_slot_card.card_name.get_slice(" ", 0).to_upper()
	else:
		_inspect_slot_thumb.texture = null
		_inspect_slot_thumb.visible = true
		_inspect_slot_lbl.text = "INSPECT"


func _show_card_in_inspect_slot(card: CardData, slot_idx: int = -1, source_world_pos: Vector2 = Vector2.ZERO) -> void:
	if card == null:
		return
	if _inspect_slot_card != null and _inspect_slot_card != card:
		_return_held_inspect_card()
	_inspect_slot_card = card
	_inspect_slot_source = slot_idx
	_inspect_source_pos = source_world_pos
	_refresh_inspect_slot_thumb()
	_update_draw_button_text()
	_open_card_inspector(card, -1)


func _return_held_inspect_card(insert_idx: int = -1, force_to_hand: bool = false) -> bool:
	var held := _inspect_slot_card
	if held == null:
		return false
	var from_slot := _inspect_slot_source
	var src_pos := _inspect_source_pos
	_inspect_slot_card = null
	_inspect_slot_source = -1
	_inspect_source_pos = Vector2.ZERO
	_cleanup_inspect_drag_preview()
	_refresh_inspect_slot_thumb()

	if from_slot >= 0 and not force_to_hand and board_manager != null:
		var fallback_pos := src_pos if src_pos != Vector2.ZERO else ArenaBoardManager.DEPLOY_CENTER
		if board_manager.summon_card_to_pos(held, fallback_pos):
			_update_draw_button_text()
			_refresh_hand_poker_state()
			return true

	if hand.size() < _get_max_hand_size():
		if insert_idx >= 0 and insert_idx <= hand.size():
			hand.insert(insert_idx, held)
		else:
			hand.append(held)
		_update_draw_button_text()
		_rebuild_hand_ui()
		return true

	if board_manager != null and board_manager.summon_card_to_pos(held, src_pos if src_pos != Vector2.ZERO else ArenaBoardManager.DEPLOY_CENTER):
		_update_draw_button_text()
		_refresh_hand_poker_state()
		return true
	hand.append(held)
	_update_draw_button_text()
	_rebuild_hand_ui()
	return true


func _cleanup_inspect_drag_preview() -> void:
	_inspect_drag_active = false
	_inspect_drag_moved = false
	_inspect_drag_swap_slot = -1
	if _inspect_drag_preview != null and is_instance_valid(_inspect_drag_preview):
		_inspect_drag_preview.queue_free()
	_inspect_drag_preview = null
	if board_manager != null:
		board_manager.set_deploy_preview(false)


func _on_inspect_slot_gui_input(event: InputEvent) -> void:
	if _inspect_slot_card == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_inspect_drag_active = true
			_inspect_drag_moved = false
			_inspect_drag_swap_slot = -1
			_inspect_drag_start = get_viewport().get_mouse_position()
			AudioManager.play("ui_click", 0.04, -5.0)
		elif _inspect_drag_active:
			_finish_inspect_slot_drag(get_viewport().get_mouse_position())
	elif event is InputEventMouseMotion and _inspect_drag_active:
		var mouse_pos := get_viewport().get_mouse_position()
		if not _inspect_drag_moved and mouse_pos.distance_to(_inspect_drag_start) > 5.0:
			_inspect_drag_moved = true
			_refresh_inspect_slot_thumb()
			_inspect_drag_preview = TextureRect.new()
			_inspect_drag_preview.texture = _get_card_texture(_inspect_slot_card)
			_inspect_drag_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_inspect_drag_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_inspect_drag_preview.size = _get_hand_card_size()
			_inspect_drag_preview.pivot_offset = _inspect_drag_preview.size * 0.5
			_inspect_drag_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_inspect_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_inspect_drag_preview.z_index = 220
			add_child(_inspect_drag_preview)
		if _inspect_drag_moved and _inspect_drag_preview != null and is_instance_valid(_inspect_drag_preview):
			var over_arena := mouse_pos.y < _drop_y_limit()
			_inspect_drag_preview.scale = Vector2(0.45, 0.45) if over_arena else Vector2.ONE
			_inspect_drag_preview.global_position = mouse_pos - _inspect_drag_preview.size * 0.5
			if over_arena:
				var hover_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
				if _inspect_slot_card.exclude_from_fusion:
					_inspect_drag_swap_slot = -1
					board_manager.set_deploy_preview(true, hover_world, false, false)
					hand_status_label.text = "%s IS LOCKED — UNLOCK TO DEPLOY!" % _inspect_slot_card.card_name.to_upper()
					hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
				else:
					var swap_slot := board_manager.find_unit_near_world(hover_world, 38.0) if is_prep_phase else -1
					_inspect_drag_swap_slot = swap_slot
					board_manager.set_deploy_preview(true, hover_world, board_manager.is_in_deploy_zone(hover_world) or swap_slot != -1, swap_slot == -1, -1, swap_slot)
					if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
						hand_status_label.text = "DROP TO SWAP WITH %s!" % board_manager.slot_cards[swap_slot].card_name.to_upper()
					else:
						hand_status_label.text = "DROP TO DEPLOY %s!" % _inspect_slot_card.card_name.to_upper()
					hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
			else:
				board_manager.set_deploy_preview(false)
				if not _inspect_drop_slot.get_global_rect().has_point(mouse_pos):
					hand_status_label.text = "RELEASE TO RETURN CARD TO HAND!"
					hand_status_label.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))


func _finish_inspect_slot_drag(mouse_pos: Vector2) -> void:
	var was_drag := _inspect_drag_moved
	_cleanup_inspect_drag_preview()
	_refresh_inspect_slot_thumb()
	if _inspect_slot_card == null:
		return
	if not was_drag:
		_open_card_inspector(_inspect_slot_card, -1)
		return
	if _inspect_drop_slot.get_global_rect().has_point(mouse_pos):
		return

	if mouse_pos.y < _drop_y_limit():
		var held := _inspect_slot_card
		if held.exclude_from_fusion:
			hand_status_label.text = "CARD IS LOCKED — UNLOCK TO DEPLOY!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
			AudioManager.play("ui_click", 0.0, -6.0)
			return
		var drop_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
		var swap_slot := board_manager.find_unit_near_world(drop_world, 38.0) if is_prep_phase else -1
		if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
			var old_card := board_manager.swap_card_with_slot(held, swap_slot)
			if old_card != null:
				_inspect_slot_card = null
				_inspect_slot_source = -1
				_inspect_source_pos = Vector2.ZERO
				_refresh_inspect_slot_thumb()
				_play_card_place_flip(swap_slot, held)
				hand.append(old_card)
				_update_draw_button_text()
				_rebuild_hand_ui()
				_close_inspector()
				return
		if board_manager.is_in_deploy_zone(drop_world) and board_manager.get_deployed_unit_count() < board_manager.get_max_deployed_units():
			if board_manager.summon_card_to_pos(held, drop_world):
				var placed_slot: int = board_manager.slot_cards.find(held)
				_inspect_slot_card = null
				_inspect_slot_source = -1
				_inspect_source_pos = Vector2.ZERO
				_refresh_inspect_slot_thumb()
				_play_card_place_flip(placed_slot, held)
				_update_draw_button_text()
				_close_inspector()
				return

	# Released outside inspect slot over HUD/hand -> return card into hand!
	if hand.size() < _get_max_hand_size():
		var insert_pos := hand.size()
		for i in range(card_nodes.size()):
			var cn := card_nodes[i]
			if cn != null and is_instance_valid(cn) and mouse_pos.x < cn.global_position.x + cn.size.x * 0.5:
				insert_pos = i
				break
		_return_held_inspect_card(insert_pos, true)
		_close_inspector()
	else:
		hand_status_label.text = "HAND FULL (%d/%d)!" % [hand.size(), _get_max_hand_size()]
		hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.38))


func _find_hand_card_at_screen_pos(screen_pos: Vector2) -> int:
	var best_idx := -1
	var best_z := -999999
	for i in range(card_nodes.size()):
		var cn := card_nodes[i]
		if cn != null and is_instance_valid(cn) and cn.visible and cn.get_global_rect().has_point(screen_pos):
			if cn.z_index >= best_z:
				best_z = cn.z_index
				best_idx = i
	return best_idx


func _card_id(card: CardData) -> String:
	if card == null:
		return ""
	if card.is_joker:
		return "joker_" + ("moon" if card.is_moon_joker() else "sun")
	return "s%d_r%d" % [card.suit, card.rank]

func _get_card_texture(card: CardData) -> Texture2D:
	return CardArt.get_card_texture(card)

func _get_next_draw_cost(cost: int) -> int:
	var discount: float = _get_total_draw_discount()
	var eff_growth := 1.0 + (DRAW_COST_GROWTH - 1.0) * (1.0 - discount)
	return maxi(cost + 10, int(round(float(cost) * eff_growth / 10.0)) * 10)


func _draw_one_card(free_draw: bool = false) -> void:
	var reserved_slot := 1 if (_inspect_slot_card != null and _inspect_slot_source == -1) else 0
	if hand.size() + reserved_slot + _pending_draws >= _get_max_hand_size():
		return
	if not free_draw:
		if not is_prep_phase or _needs_initial_hand_deal or _initial_deal_running:
			return
		if not wave_spawner.spend_chips(current_draw_cost):
			hand_status_label.text = "NEED %dG TO DRAW!" % current_draw_cost
			return
		current_draw_cost = _get_next_draw_cost(current_draw_cost)
		_pending_draws += 1
		AudioManager.play("bag_handle", 0.06, -5.0)
		GameConfig.haptic(12)

	if deck.is_empty():
		_update_draw_button_text()
		_play_deck_shuffle(func(): _deal_one_card(free_draw), true)
		return

	_update_draw_button_text()
	_deal_one_card(free_draw)
	if free_draw:
		_deck_draw_count = 0
		_update_draw_stack()

func _get_hand_slot_transform(idx: int, count: int, is_hovered: bool, in_combo: bool) -> Dictionary:
	var is_mob := _is_mobile()
	var card_size := _get_hand_card_size()
	var card_sc := 0.90 if count >= 7 else (0.95 if count == 6 else 1.0)
	var eff_w := card_size.x * card_sc
	var center_x := hand_container.size.x * 0.5
	var base_y := 6.0
	var base_sp := 62.0 if is_mob else 56.0
	var max_fit_sp := maxf(22.0, (hand_container.size.x - eff_w - 6.0) / float(maxi(1, count - 1)))
	var spacing_x := base_sp if count <= 5 else minf(base_sp, max_fit_sp)
	var t := 0.0 if count <= 1 else (float(idx) / float(count - 1)) * 2.0 - 1.0
	var target_x := center_x + (t * spacing_x * (count - 1) * 0.5) - (card_size.x * 0.5)
	target_x = clampf(target_x, 0.0, maxf(0.0, hand_container.size.x - card_size.x))
	var arch_y := t * t * 3.5
	var lift_y := 0.0
	if is_hovered:
		lift_y = (18.0 if is_mob else 16.0) if is_prep_phase else 4.0
	elif in_combo:
		lift_y = 8.0
	var target_y := base_y + (0.0 if is_hovered else arch_y) - lift_y
	var target_rot := 0.0 if is_hovered else (t * 3.0)
	var hover_sc := 1.10 if is_mob else 1.06
	var target_scale := Vector2(hover_sc, hover_sc) if is_hovered else Vector2(card_sc, card_sc)
	return { "pos": Vector2(target_x, target_y), "rot": target_rot, "scale": target_scale }


func _create_hand_card_node(card: CardData, start_local_pos: Vector2, start_scale: Vector2 = Vector2.ONE, start_rot: float = 0.0) -> TextureRect:
	var card_size := _get_hand_card_size()
	var card_node := TextureRect.new()
	card_node.set_meta("card_ref", card)
	card_node.texture = _get_card_texture(card)
	card_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card_node.size = card_size
	card_node.custom_minimum_size = card_size
	card_node.position = start_local_pos
	card_node.scale = start_scale
	card_node.rotation_degrees = start_rot
	card_node.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
	card_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_node.mouse_filter = Control.MOUSE_FILTER_STOP
	if _combo_sheen_shader == null:
		_combo_sheen_shader = Shader.new()
		_combo_sheen_shader.code = CARD_COMBO_SHEEN_SHADER
	var sheen_mat := ShaderMaterial.new()
	sheen_mat.shader = _combo_sheen_shader
	sheen_mat.set_shader_parameter("sheen_strength", 0.0)
	card_node.material = sheen_mat
	_configure_hand_card_node(card_node, card, card_size)
	hand_container.add_child(card_node)
	card_node.mouse_entered.connect(func():
		if _dragging_idx == -1:
			_hovered_idx = card_nodes.find(card_node)
	)
	card_node.mouse_exited.connect(func():
		if _dragging_idx == -1 and _hovered_idx == card_nodes.find(card_node):
			_hovered_idx = -1
	)
	card_node.gui_input.connect(_on_card_gui_input.bind(card_node))
	return card_node


func _start_initial_hand_deal() -> void:
	if _initial_deal_running:
		return
	if not is_prep_phase or (board_manager != null and board_manager.training_mode):
		_finish_initial_hand_deal_immediately()
		return
	if hand.size() >= _get_max_hand_size():
		return
	_initial_deal_running = true
	_update_draw_button_text()
	_deal_next_initial_card()


func _deal_next_initial_card() -> void:
	if not _initial_deal_running:
		return
	if not is_prep_phase:
		_finish_initial_hand_deal_immediately()
		return
	if hand.size() >= _get_max_hand_size():
		_initial_deal_running = false
		_deck_draw_count = 0
		_update_draw_button_text()
		return
	_pending_draws += 1
	_update_draw_button_text()
	_deal_one_card(false, func():
		if _initial_deal_running and is_prep_phase and hand.size() < _get_max_hand_size():
			_deal_next_initial_card()
		else:
			_initial_deal_running = false
			_deck_draw_count = 0
			_update_draw_button_text()
	, 0.095, 0.115)


func _finish_initial_hand_deal_immediately() -> void:
	var was_pending := _needs_initial_hand_deal or _initial_deal_running
	_needs_initial_hand_deal = false
	_initial_deal_running = false
	for entry in _in_flight_deals:
		var tw: Tween = entry.get("tween")
		if tw != null and tw.is_valid():
			tw.kill()
		var fc: Control = entry.get("node")
		if fc != null and is_instance_valid(fc):
			fc.queue_free()
		var card_obj: CardData = entry.get("card")
		if card_obj != null and hand.size() < _get_max_hand_size():
			hand.append(card_obj)
	_in_flight_deals.clear()
	_pending_draws = 0
	if was_pending:
		while hand.size() < _get_max_hand_size():
			_deal_one_card(true)
		_deck_draw_count = 0
	_resolve_all_joker_morphs_immediately()
	_rebuild_hand_ui()
	_update_draw_button_text()


func _deal_free_bonus_draws(remaining: int) -> void:
	if remaining <= 0 or not is_prep_phase:
		return
	var reserved_slot := 1 if (_inspect_slot_card != null and _inspect_slot_source == -1) else 0
	if hand.size() + reserved_slot + _pending_draws >= _get_max_hand_size():
		return
	_pending_draws += 1
	_update_draw_button_text()
	_deal_one_card(false, func():
		if remaining > 1:
			_deal_free_bonus_draws(remaining - 1)
	, 0.08, 0.10)


func _roll_joker_draw_card(joker_card: CardData) -> CardData:
	if joker_card == null or not joker_card.is_joker:
		return joker_card
	if randf() < JOKER_TRUE_CHANCE:
		return joker_card
	var suit_names := {
		CardData.Suit.SPADE: "Footpad",
		CardData.Suit.HEART: "Herbalist Monk",
		CardData.Suit.CLUB: "Militia Woodsman",
		CardData.Suit.DIAMOND: "Village Hunter",
	}
	var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
	var rolled_suit: CardData.Suit = suits[randi() % suits.size()]
	var rolled := CardData.new()
	rolled.suit = rolled_suit
	rolled.rank = randi_range(2, 14)
	rolled.card_name = str(suit_names[rolled_suit])
	var forge_lvl := GameConfig.get_card_upgrade_level(rolled)
	if forge_lvl > 0:
		var bonus := GameConfig.get_card_upgrade_bonus(rolled.suit, false, forge_lvl)
		rolled.bonus_hp += float(bonus["hp"])
		rolled.bonus_atk += float(bonus["atk"])
		rolled.merge_history.append("Forged +%d" % forge_lvl)
	return rolled


func _build_joker_roulette_samples() -> Array[Texture2D]:
	var pool: Array[Texture2D] = []
	var suits := [CardData.Suit.SPADE, CardData.Suit.HEART, CardData.Suit.CLUB, CardData.Suit.DIAMOND]
	for i in range(6):
		var c := CardData.new()
		c.suit = suits[randi() % suits.size()]
		c.rank = randi_range(2, 14)
		pool.append(_get_card_texture(c))
	var sj := CardData.new()
	sj.is_joker = true
	sj.is_moon_variant = false
	sj.rank = 14
	sj.card_name = "Sun Joker"
	pool.append(_get_card_texture(sj))
	return pool


func _resolve_joker_morph_node(card_node: TextureRect, with_feedback: bool = false) -> void:
	if card_node == null or not is_instance_valid(card_node) or not card_node.has_meta("joker_morphing"):
		return
	var final_card: CardData = card_node.get_meta("joker_final_card") as CardData
	var tw: Variant = card_node.get_meta("joker_morph_tween", null)
	if tw is Tween and (tw as Tween).is_valid():
		(tw as Tween).kill()
	card_node.remove_meta("joker_morphing")
	card_node.remove_meta("joker_final_card")
	card_node.remove_meta("joker_morph_tween")
	if final_card == null:
		return
	var slot := card_nodes.find(card_node)
	if slot != -1 and slot < hand.size():
		hand[slot] = final_card
	card_node.set_meta("card_ref", final_card)
	card_node.texture = _get_card_texture(final_card)
	card_node.scale = Vector2.ONE
	_configure_hand_card_node(card_node, final_card, _get_hand_card_size())
	var f_cid := _card_id(final_card)
	if not discovered_cards.has(f_cid):
		discovered_cards.append(f_cid)
	GameConfig.discover_card(final_card)
	if with_feedback and is_inside_tree():
		var stayed := final_card.is_joker
		AudioManager.play("hand_synergy" if stayed else "magic_ui_1", 0.05, -3.0 if stayed else -5.0)
		var pop := _ui_tween()
		pop.tween_property(card_node, "scale", Vector2(1.22, 1.22), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(card_node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var fx_lbl := Label.new()
		fx_lbl.text = "TRUE JOKER!" if stayed else ("FATE -> %s%s!" % [final_card.get_rank_label(), final_card.get_suit_symbol()])
		fx_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fx_lbl.size = Vector2(120.0, 22.0)
		fx_lbl.global_position = card_node.global_position + Vector2((card_node.size.x - 120.0) * 0.5, -22.0)
		fx_lbl.z_index = 140
		fx_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_lbl.add_theme_font_override("font", FONT_HUD)
		fx_lbl.add_theme_font_size_override("font_size", 11 if _is_mobile() else 10)
		fx_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.30) if stayed else Color(0.62, 0.94, 1.0))
		fx_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.03))
		fx_lbl.add_theme_constant_override("outline_size", 4)
		add_child(fx_lbl)
		var ltw := _ui_tween(true)
		ltw.tween_property(fx_lbl, "global_position:y", fx_lbl.global_position.y - 24.0, 0.72).set_ease(Tween.EASE_OUT)
		ltw.tween_property(fx_lbl, "modulate:a", 0.0, 0.72).set_delay(0.20)
		ltw.chain().tween_callback(func():
			if is_instance_valid(fx_lbl):
				fx_lbl.queue_free()
		)
	_refresh_hand_poker_state()
	_update_draw_button_text()


func _resolve_all_joker_morphs_immediately() -> void:
	for cn in card_nodes:
		if cn is TextureRect and is_instance_valid(cn) and cn.has_meta("joker_morphing"):
			_resolve_joker_morph_node(cn as TextureRect, false)


func _start_joker_roulette_morph(card_node: TextureRect, final_card: CardData) -> void:
	if card_node == null or not is_instance_valid(card_node):
		return
	card_node.set_meta("joker_morphing", true)
	card_node.set_meta("joker_final_card", final_card)
	var samples := _build_joker_roulette_samples()
	var step_durations := [0.055, 0.060, 0.070, 0.080, 0.095, 0.110, 0.125]
	var tw := _ui_tween()
	card_node.set_meta("joker_morph_tween", tw)
	for step_i in range(step_durations.size()):
		var half_d: float = float(step_durations[step_i]) * 0.5
		var sample_tex: Texture2D = samples[step_i % samples.size()]
		tw.tween_property(card_node, "scale:x", 0.14, half_d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			if is_instance_valid(card_node):
				card_node.texture = sample_tex
				AudioManager.play("ui_hover", 0.06, -14.0)
		)
		tw.tween_property(card_node, "scale:x", 1.05, half_d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(card_node, "scale:x", 0.12, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		_resolve_joker_morph_node(card_node, true)
	)


func _deal_one_card(instant: bool = false, on_landed: Callable = Callable(), step_flip: float = 0.11, step_land: float = 0.13) -> void:
	if hand.size() >= _get_max_hand_size():
		if not instant:
			_pending_draws = maxi(0, _pending_draws - 1)
			_update_draw_button_text()
		if on_landed.is_valid():
			on_landed.call()
		return
	if deck.is_empty():
		_build_starter_deck()
	var card: CardData = deck.pop_back()
	var joker_final_card: CardData = card
	var was_joker_draw := card.is_joker
	if was_joker_draw:
		joker_final_card = _roll_joker_draw_card(card)
	codex_stats["cards_drawn"] = int(codex_stats["cards_drawn"]) + 1
	if not was_joker_draw or instant:
		if instant and was_joker_draw:
			card = joker_final_card
		var cid := _card_id(card)
		if not discovered_cards.has(cid):
			discovered_cards.append(cid)
		GameConfig.discover_card(card)
	_deck_draw_count += 1
	_update_draw_stack()

	if instant:
		hand.append(card)
		_update_draw_button_text()
		_rebuild_hand_ui()
		if on_landed.is_valid():
			on_landed.call()
		return

	var card_size := _get_hand_card_size()
	var fly_card := TextureRect.new()
	fly_card.texture = TEX_DRAW_CARD
	fly_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fly_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fly_card.size = card_size
	fly_card.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
	fly_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly_card.z_index = 90
	fly_card.rotation_degrees = -12.0
	fly_card.scale = Vector2(0.88, 0.88)
	var deck_origin := (draw_stack.global_position + (draw_stack.size - card_size) * 0.5) if is_instance_valid(draw_stack) else Vector2(180.0, 410.0)
	fly_card.global_position = deck_origin
	add_child(fly_card)

	var future_count := mini(_get_max_hand_size(), hand.size() + 1)
	var target_idx := maxi(0, future_count - 1)
	var front_tex := _get_card_texture(card)
	var flipped_front := [false]

	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	var flight_entry := {"node": fly_card, "card": joker_final_card if was_joker_draw else card, "tween": tw}
	_in_flight_deals.append(flight_entry)
	var total_dur := maxf(0.04, step_flip + step_land)
	var flip_split := clampf(step_flip / total_dur, 0.2, 0.8)
	tw.tween_method(func(p: float):
		if not is_instance_valid(fly_card):
			return
		var live_origin := (draw_stack.global_position + (draw_stack.size - card_size) * 0.5) if is_instance_valid(draw_stack) else deck_origin
		var live_count := clampi(hand.size() + 1, 1, _get_max_hand_size())
		var live_idx := clampi(target_idx, 0, live_count - 1)
		var live_tf := _get_hand_slot_transform(live_idx, live_count, false, false)
		var live_target := (hand_container.global_position if is_instance_valid(hand_container) else Vector2.ZERO) + (live_tf["pos"] as Vector2)
		var live_mid := live_origin.lerp(live_target, 0.48) + Vector2(0.0, -48.0)
		var live_rot := float(live_tf["rot"])
		if p < flip_split:
			var k := p / flip_split
			var ek := 1.0 - pow(1.0 - k, 2.0)
			fly_card.global_position = live_origin.lerp(live_mid, ek)
			fly_card.scale = Vector2(lerpf(0.88, 0.05, k * k), lerpf(0.88, 1.12, k * k))
			fly_card.rotation_degrees = lerpf(-12.0, -4.0, k)
		else:
			if not flipped_front[0]:
				flipped_front[0] = true
				fly_card.texture = front_tex
				AudioManager.play("card_flip", 0.08, -4.0)
			var k2 := (p - flip_split) / maxf(0.001, 1.0 - flip_split)
			var ek2 := 1.0 - pow(1.0 - k2, 3.0)
			fly_card.global_position = live_mid.lerp(live_target, ek2)
			var s_x := lerpf(0.05, 1.04, ek2)
			var s_y := lerpf(1.12, 1.04, ek2)
			fly_card.scale = Vector2(s_x, s_y)
			fly_card.rotation_degrees = lerpf(-4.0, live_rot, ek2)
	, 0.0, 1.0, total_dur)
	tw.chain().tween_callback(func():
		_in_flight_deals.erase(flight_entry)
		_pending_draws = maxi(0, _pending_draws - 1)
		var final_tf := _get_hand_slot_transform(mini(target_idx, _get_max_hand_size() - 1), mini(_get_max_hand_size(), hand.size() + 1), false, false)
		var fallback_local: Vector2 = final_tf["pos"]
		var fallback_rot := float(final_tf["rot"])
		var final_local_pos := (fly_card.global_position - hand_container.global_position) if is_instance_valid(fly_card) else fallback_local
		var final_rot := fly_card.rotation_degrees if is_instance_valid(fly_card) else fallback_rot
		if is_instance_valid(fly_card):
			fly_card.queue_free()
		if hand.size() < _get_max_hand_size():
			hand.append(card)
			_append_single_card_node(card, final_local_pos, final_rot)
			if was_joker_draw and not card_nodes.is_empty():
				var landed_node := card_nodes[card_nodes.size() - 1] as TextureRect
				if landed_node != null and is_instance_valid(landed_node):
					_start_joker_roulette_morph(landed_node, joker_final_card)
		_update_draw_button_text()
		if deck.is_empty():
			_play_deck_shuffle(Callable(), true)
		if on_landed.is_valid():
			on_landed.call()
	)

func _configure_hand_card_node(card_node: TextureRect, card: CardData, card_size: Vector2) -> void:
	_attach_card_border_fx(card_node, card, card_size)
	_apply_card_excluded_badge(card_node, card)
	var tip := "%s  %s\n%s" % [card.get_rank_label(), card.get_suit_symbol(), card.card_name]
	if not card.is_joker:
		tip += "\n%s" % SUIT_INFO[card.suit]["role"]
	tip += "\nSkill: %s" % BaseUnit.get_card_skill_name(card)
	if card.evolution_tier >= 2:
		tip += "\nTier %d ★%d" % [card.evolution_tier, card.evolution_tier]
	if _is_mobile():
		tip += "\n[Hold: Preview / Inspect • Double-tap: %s]" % ("Unlock" if card.exclude_from_fusion else "Lock")
	else:
		tip += "\n[LOCKED — RMB to Unlock]" if card.exclude_from_fusion else "\n[RMB: Lock Card]"
	if settings_panel == null or settings_panel.show_tooltips:
		card_node.tooltip_text = tip
	else:
		card_node.tooltip_text = ""


func _apply_card_excluded_badge(card_node: TextureRect, card: CardData) -> void:
	if card_node == null or not is_instance_valid(card_node):
		return
	var is_mob_ex := _is_mobile()
	var badge := card_node.get_node_or_null("ExcludeBadge") as Label
	if card != null and card.exclude_from_fusion:
		if badge == null:
			badge = Label.new()
			badge.name = "ExcludeBadge"
			badge.position = Vector2(2.0, 47.0 if is_mob_ex else 41.0)
			badge.size = Vector2(74.0 if is_mob_ex else 62.0, 22.0 if is_mob_ex else 18.0)
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			badge.add_theme_font_override("font", FONT_HUD)
			badge.add_theme_font_size_override("font_size", 10 if is_mob_ex else 8)
			badge.add_theme_color_override("font_color", Color(1.0, 0.35, 0.32))
			badge.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02))
			badge.add_theme_constant_override("outline_size", 4)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_node.add_child(badge)
		badge.text = "LOCKED"
		badge.visible = true
	elif badge != null:
		badge.visible = false


func _append_single_card_node(card: CardData, start_local_pos: Vector2, start_rot: float = 0.0) -> void:
	var card_node := _create_hand_card_node(card, start_local_pos, Vector2(1.04, 1.04), start_rot)
	card_nodes.append(card_node)
	_refresh_hand_poker_state()

func _update_draw_button_text() -> void:
	var reserved_slot := 1 if (_inspect_slot_card != null and _inspect_slot_source == -1) else 0
	var enabled := is_prep_phase and not _needs_initial_hand_deal and not _initial_deal_running and (hand.size() + reserved_slot + _pending_draws) < _get_max_hand_size() and not _shuffling
	draw_button.disabled = not enabled
	draw_button.modulate = Color.WHITE if enabled else Color(0.93, 0.93, 0.96, 1.0)
	draw_button.tooltip_text = "Draw a card (%dG)  [Resets next wave]" % current_draw_cost
	if deck_count_label != null and is_instance_valid(deck_count_label):
		deck_count_label.text = "%dG | %d" % [current_draw_cost, deck.size()]
		var can_afford := wave_spawner == null or wave_spawner.chips >= current_draw_cost
		deck_count_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.34) if can_afford else Color(1.0, 0.42, 0.38))
	_update_draw_stack()

func _input(event: InputEvent) -> void:
	if _relic_info_card != null and is_instance_valid(_relic_info_card) and _relic_info_card.visible:
		var is_press := false
		var pt := Vector2.ZERO
		if event is InputEventMouseButton:
			var rmb := event as InputEventMouseButton
			if rmb.pressed and rmb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
				is_press = true
				pt = rmb.position
		elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
			is_press = true
			pt = (event as InputEventScreenTouch).position
		if is_press:
			var over_card := _relic_info_card.get_global_rect().has_point(pt)
			var over_panel := _active_relic_panel != null and is_instance_valid(_active_relic_panel) and _active_relic_panel.visible and _active_relic_panel.get_global_rect().has_point(pt)
			if not over_card and not over_panel:
				_hide_relic_info_card()
	if _boss_buff_overlay != null and _boss_buff_overlay.visible:
		return
	if _fusion_confirm_overlay != null and _fusion_confirm_overlay.visible:
		if event is InputEventKey:
			var kev := event as InputEventKey
			if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
				_close_fusion_confirm_modal()
			get_viewport().set_input_as_handled()
		return
	if not is_selecting_hand_fusion:
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	if mb.button_index == MOUSE_BUTTON_LEFT:
		if fusion_button != null and is_instance_valid(fusion_button) and fusion_button.get_global_rect().has_point(mb.position):
			return
		var combo_indices: Array = current_hand_result.get("slot_indices", [])
		var hit_idx := _find_hand_card_at_screen_pos(mb.position)
		if hit_idx != -1 and (hit_idx in combo_indices):
			return
		_cancel_hand_fusion_selection()


func _unhandled_input(event: InputEvent) -> void:
	if _boss_buff_overlay != null and _boss_buff_overlay.visible:
		get_viewport().set_input_as_handled()
		return
	if _fusion_confirm_overlay != null and _fusion_confirm_overlay.visible:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and get_tree().get_first_node_in_group("modal_open") == null:
		var kc: int = (event as InputEventKey).keycode
		var map_node_k := get_tree().get_first_node_in_group("arena_map")
		var is_castle_k := map_node_k != null and map_node_k.has_method("is_castle_siege_map") and bool(map_node_k.is_castle_siege_map())
		if is_castle_k and board_manager != null:
			if kc == KEY_Q:
				board_manager.prev_gate()
				AudioManager.play("ui_click", 0.04, -5.0)
				_refresh_castle_siege_hud()
				return
			elif kc == KEY_E or kc == KEY_TAB:
				board_manager.next_gate()
				AudioManager.play("ui_click", 0.04, -5.0)
				_refresh_castle_siege_hud()
				return
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_RIGHT:
		if mb.pressed:
			_rmb_press_pos = mb.position
			return
		# Ignore RMB release when the player was dragging RMB to pan the camera.
		if mb.position.distance_to(_rmb_press_pos) > 5.0:
			return
		if _active_tactical_tool != "":
			_set_tactical_pick_mode("")
			return

func _rebuild_hand_ui() -> void:
	var existing_by_id: Dictionary = {}
	for n in card_nodes:
		if is_instance_valid(n) and n.has_meta("card_ref"):
			var c_ref = n.get_meta("card_ref")
			if c_ref is CardData:
				existing_by_id[c_ref.get_instance_id()] = n
	for child in hand_container.get_children():
		if child == _merge_combo_outline:
			continue
		if not (child in card_nodes):
			child.queue_free()

	var card_size := _get_hand_card_size()
	var new_nodes: Array[Control] = []
	var count := hand.size()
	for i in range(count):
		var card := hand[i]
		if card == null:
			continue
		var cid := card.get_instance_id()
		if existing_by_id.has(cid):
			var kept := existing_by_id[cid] as TextureRect
			existing_by_id.erase(cid)
			if kept != null and is_instance_valid(kept):
				kept.texture = _get_card_texture(card)
				_configure_hand_card_node(kept, card, card_size)
				new_nodes.append(kept)
				continue
		var slot_tf := _get_hand_slot_transform(i, count, false, false)
		var spawn_pos: Vector2 = slot_tf["pos"] + Vector2(0.0, 12.0)
		var created := _create_hand_card_node(card, spawn_pos, Vector2(0.86, 0.86), float(slot_tf["rot"]))
		created.modulate = Color(1.0, 1.0, 1.0, 0.0)
		new_nodes.append(created)

	for leftover in existing_by_id.values():
		if leftover is Node and is_instance_valid(leftover):
			if leftover.get_parent() == hand_container:
				hand_container.remove_child(leftover)
			leftover.queue_free()

	card_nodes = new_nodes
	if _dragging_idx >= card_nodes.size():
		_dragging_idx = -1
		_card_hold_idx = -1
	if _selected_deploy_card_idx >= card_nodes.size():
		_selected_deploy_card_idx = -1
	_hovered_idx = -1
	if _merge_combo_outline != null and is_instance_valid(_merge_combo_outline) and card_nodes.is_empty():
		_merge_combo_outline.visible = false
	_refresh_hand_poker_state()
	if not _sun_joker_claimed and active_relic_ids.has(ShopPanelScript.SUN_JOKER_RELIC_ID) and (_relic_info_card == null or not _relic_info_card.visible):
		_refresh_active_relic_hud()

func _process(delta: float) -> void:
	var has_vis_flag := false
	for fl in _side_left_enemy_flags:
		if fl != null and fl.visible:
			has_vis_flag = true
			break
	if not has_vis_flag:
		for fl in _side_right_enemy_flags:
			if fl != null and fl.visible:
				has_vis_flag = true
				break
	if has_vis_flag:
		var cur_xf := get_viewport().get_canvas_transform()
		if cur_xf != _last_flag_xform:
			_last_flag_xform = cur_xf
			_update_enemy_flag_positions()
	var torch_t := float(Time.get_ticks_msec()) * 0.001
	if _torch_flame_mat != null:
		_torch_flame_mat.set_shader_parameter("time_sec", torch_t)
	if _torch_halo_mat != null:
		_torch_halo_mat.set_shader_parameter("time_sec", torch_t)
	if _stamina_energy_mat != null:
		_stamina_energy_mat.set_shader_parameter("time_sec", torch_t)
	var modal_blocking := _fusion_confirm_overlay != null and _fusion_confirm_overlay.visible
	if modal_blocking:
		_hovered_idx = -1
	var ui_delta := delta / maxf(Engine.time_scale, 0.01)
	if _orb_click_elapsed < 0.56:
		_orb_click_elapsed += minf(ui_delta, 0.05)
		var click_p := clampf(_orb_click_elapsed / 0.56, 0.0, 1.0)
		_orb_click_amt = (1.0 - click_p) * (1.0 - click_p)
		if click_p < 0.25:
			_orb_pulse_scale = lerpf(0.90, 1.09, sin((click_p / 0.25) * PI * 0.5))
		elif click_p < 0.70:
			var k := (click_p - 0.25) / 0.45
			_orb_pulse_scale = lerpf(1.09, 1.0, k * k * (3.0 - 2.0 * k))
		else:
			_orb_pulse_scale = 1.0
		if _orb_fx_mat != null:
			_orb_fx_mat.set_shader_parameter("click_amt", _orb_click_amt)
	elif _orb_click_amt > 0.0 or _orb_pulse_scale != 1.0:
		_orb_click_amt = 0.0
		_orb_pulse_scale = 1.0
		if _orb_fx_mat != null:
			_orb_fx_mat.set_shader_parameter("click_amt", 0.0)
	if _orb_fx_mat != null:
		_orb_fx_mat.set_shader_parameter("time_sec", torch_t)
		_orb_fx_mat.set_shader_parameter("prep_active", 1.0 if is_prep_phase else 0.0)
	if _is_mobile() and _card_hold_idx != -1 and _card_hold_idx == _dragging_idx and not _did_drag_move and not _card_hold_triggered and not is_selecting_hand_fusion:
		if _card_hold_idx < card_nodes.size() and is_instance_valid(card_nodes[_card_hold_idx]) and _card_hold_idx < hand.size() and hand[_card_hold_idx] != null:
			var held_sec := float(Time.get_ticks_msec() - _card_hold_press_msec) * 0.001
			var hold_idx := _card_hold_idx
			var held_node := card_nodes[hold_idx]
			if held_sec >= CARD_PREVIEW_HOLD_SEC:
				var charge_r := clampf((held_sec - CARD_PREVIEW_HOLD_SEC) / maxf(0.05, CARD_FULL_INSPECT_HOLD_SEC - CARD_PREVIEW_HOLD_SEC), 0.0, 1.0)
				if not _card_hold_preview_shown:
					_card_hold_preview_shown = true
					GameConfig.haptic(14)
				if charge_r >= 1.0 and not _card_hold_ready:
					_card_hold_ready = true
					GameConfig.haptic(16)
				# Keep cardlet visible while held; wait for release to open full inspector scroll.
				_show_mobile_card_preview(hand[hold_idx], held_node, charge_r)
		else:
			_card_hold_idx = -1
			_card_hold_ready = false
			_hide_mobile_card_preview()
	if _merge_btn_held:
		var modal_on := modal_blocking or (_boss_buff_overlay != null and _boss_buff_overlay.visible)
		if not is_prep_phase or modal_on or fusion_button == null or not is_instance_valid(fusion_button) or not fusion_button.button_pressed:
			_stop_merge_chain()
		else:
			var now_ms := Time.get_ticks_msec()
			if not _merge_chain_active:
				if now_ms - _merge_hold_press_msec >= int(MERGE_HOLD_CHAIN_SEC * 1000.0):
					_merge_chain_active = true
					_cancel_hand_fusion_selection()
					_step_hold_chain_merge()
					_merge_chain_next_msec = now_ms + int(MERGE_CHAIN_DELAY_SEC * 1000.0)
			elif now_ms >= _merge_chain_next_msec:
				_step_hold_chain_merge()
				if _merge_chain_active:
					_merge_chain_next_msec = now_ms + int(MERGE_CHAIN_DELAY_SEC * 1000.0)
	var count := card_nodes.size()
	var combo_indices: Array = current_hand_result.get("slot_indices", [])
	var has_combo := is_prep_phase and int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE)) != PokerEvaluator.HandType.NONE
	var pos_k := 1.0 - exp(-18.0 * ui_delta)
	var rot_k := 1.0 - exp(-16.0 * ui_delta)
	var scale_k := 1.0 - exp(-20.0 * ui_delta)
	if count > 0:
		var card_size := _get_hand_card_size()

		for i in range(count):
			var node := card_nodes[i]
			if not is_instance_valid(node):
				continue

			var is_excluded := i < hand.size() and hand[i] != null and hand[i].exclude_from_fusion
			var in_combo := has_combo and (i in combo_indices)
			var target_mod := Color.WHITE
			if i == _unit_drag_hover_hand_idx:
				target_mod = Color(1.25, 1.20, 0.72, 1.0)
			elif is_selecting_hand_fusion and has_combo:
				if not in_combo:
					target_mod = Color(0.62, 0.62, 0.68, 1.0)
			elif is_excluded:
				target_mod = Color(0.55, 0.55, 0.62, 0.92)
			if not node.modulate.is_equal_approx(target_mod):
				var nm := node.modulate.lerp(target_mod, pos_k)
				node.modulate = target_mod if (absf(nm.r - target_mod.r) + absf(nm.g - target_mod.g) + absf(nm.b - target_mod.b) + absf(nm.a - target_mod.a)) < 0.01 else nm
			if node.material is ShaderMaterial:
				var sm := node.material as ShaderMaterial
				var want_sheen := in_combo and not is_excluded
				var had_sheen := bool(node.get_meta("_sheen_on", false))
				if want_sheen:
					if not had_sheen:
						sm.set_shader_parameter("sheen_strength", 1.0)
						sm.set_shader_parameter("phase_offset", float(i) * 0.04)
						node.set_meta("_sheen_on", true)
					sm.set_shader_parameter("time_sec", torch_t)
				elif had_sheen:
					sm.set_shader_parameter("sheen_strength", 0.0)
					node.set_meta("_sheen_on", false)
			var bfx := node.get_node_or_null("CardBorderFX") as ColorRect
			if bfx != null and bfx.material is ShaderMaterial:
				(bfx.material as ShaderMaterial).set_shader_parameter("time_sec", torch_t)

			if i == _dragging_idx:
				var mouse_pos := get_viewport().get_mouse_position()
				var over_arena := mouse_pos.y < _drop_y_limit()
				var target_scale := Vector2(0.45, 0.45) if (over_arena and _did_drag_move) else Vector2(1.05, 1.05)
				var drag_vx := (mouse_pos.x - _dragging_prev_x) / maxf(0.001, ui_delta)
				_dragging_prev_x = mouse_pos.x
				var tilt := clampf(drag_vx * 0.015, -14.0, 14.0) if _did_drag_move else 0.0
				node.scale = node.scale.lerp(target_scale, scale_k)
				node.rotation_degrees = lerpf(node.rotation_degrees, tilt, rot_k)
				node.z_index = 100
				continue

			var is_hovered := (i == _hovered_idx or i == _selected_deploy_card_idx) and _dragging_idx == -1
			var slot_tf := _get_hand_slot_transform(i, count, is_hovered, in_combo)
			var target_pos: Vector2 = slot_tf["pos"]
			var target_rot: float = float(slot_tf["rot"])
			var target_scale: Vector2 = slot_tf["scale"]

			node.pivot_offset = Vector2(card_size.x * 0.5, card_size.y)
			if not node.scale.is_equal_approx(target_scale):
				var ns := node.scale.lerp(target_scale, scale_k)
				node.scale = target_scale if ns.distance_to(target_scale) < 0.002 else ns
			if node.position.distance_squared_to(target_pos) > 0.01:
				var np := node.position.lerp(target_pos, pos_k)
				node.position = target_pos if np.distance_squared_to(target_pos) < 0.01 else np
			elif node.position != target_pos:
				node.position = target_pos
			if absf(node.rotation_degrees - target_rot) > 0.03:
				var nr := lerpf(node.rotation_degrees, target_rot, rot_k)
				node.rotation_degrees = target_rot if absf(nr - target_rot) < 0.03 else nr
			elif node.rotation_degrees != target_rot:
				node.rotation_degrees = target_rot
			var want_z := 25 if is_hovered else (12 + i if in_combo else i)
			if node.z_index != want_z:
				node.z_index = want_z
	_update_merge_combo_outline(combo_indices, has_combo)

	if _tactical_map_scroll != null and is_instance_valid(_tactical_map_scroll) and _tactical_map_scroll.visible and not _tactical_scroll_closing:
		_update_tactical_scroll_position(false)

	if is_prep_phase and start_wave_button != null and is_instance_valid(start_wave_button):
		_orb_pulse_t += ui_delta
		var sc := (1.0 + 0.03 * sin(_orb_pulse_t * 2.4) + 0.05 * _orb_hover_amt) * _orb_pulse_scale
		start_wave_button.scale = Vector2(sc, sc)
		if _orb_fx_rect != null and is_instance_valid(_orb_fx_rect):
			_orb_fx_rect.scale = Vector2(sc, sc)
	else:
		if start_wave_button != null and is_instance_valid(start_wave_button):
			start_wave_button.scale = Vector2(_orb_pulse_scale, _orb_pulse_scale)
		if _orb_fx_rect != null and is_instance_valid(_orb_fx_rect):
			_orb_fx_rect.scale = Vector2(_orb_pulse_scale, _orb_pulse_scale)

	if is_prep_phase and _prep_timer_active and auto_start_enabled:
		prep_countdown -= ui_delta
		if prep_countdown <= 0.0:
			_prep_timer_active = false
			prep_countdown = 0.0
			_on_start_wave_pressed()
		_update_prep_timer_label()
	elif is_prep_phase:
		_update_prep_timer_label()

	_minimap_timer += ui_delta
	var tick_10hz := _minimap_timer >= 0.10
	if tick_10hz:
		_minimap_timer = 0.0
		_update_minimap()
	_update_low_hp_vignette(tick_10hz)
	if inspector_panel != null and inspector_panel.visible and not _inspector_closing and _selected_slot != -1:
		_refresh_inspector_live()

func _update_unit_rings() -> void:
	if board_manager == null:
		return
	for i in range(board_manager.slot_units.size()):
		var unit := board_manager.slot_units[i] as BaseUnit
		var card := board_manager.slot_cards[i]
		if unit == null or not is_instance_valid(unit) or card == null:
			continue
		unit.ring_state = "normal"
		unit.queue_redraw()
		unit._setup_rank_badge()

func _toggle_hand_card_lock(idx: int) -> void:
	if idx < 0 or idx >= hand.size() or hand[idx] == null:
		return
	hand[idx].exclude_from_fusion = not hand[idx].exclude_from_fusion
	var locked_now := hand[idx].exclude_from_fusion
	if locked_now and _selected_deploy_card_idx == idx:
		_selected_deploy_card_idx = -1
		if board_manager != null:
			board_manager.set_deploy_preview(false)
	AudioManager.play("ui_click", 0.05, -4.0)
	GameConfig.haptic(16)
	if idx < card_nodes.size() and is_instance_valid(card_nodes[idx]):
		var node := card_nodes[idx]
		if node is TextureRect:
			_configure_hand_card_node(node as TextureRect, hand[idx], node.size)
		FloatingText.spawn(self, node.global_position + Vector2(node.size.x * 0.5, -8.0), "LOCKED!" if locked_now else "UNLOCKED!", Color(1.0, 0.42, 0.36) if locked_now else Color(0.55, 1.0, 0.65), true)
	_refresh_hand_poker_state()
	if _inspected_card == hand[idx] and inspector_panel != null and inspector_panel.visible:
		_refresh_inspector()


func _on_card_gui_input(event: InputEvent, panel: Control) -> void:
	if panel != null and panel.has_meta("joker_morphing"):
		return
	var idx := card_nodes.find(panel)
	if idx == -1:
		return

	if is_selecting_hand_fusion:
		var combo_indices: Array = current_hand_result.get("slot_indices", [])
		var mb := event as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not combo_indices.is_empty() and (idx in combo_indices):
			_try_execute_hand_fusion(idx)
			return
		if mb != null and mb.pressed:
			_cancel_hand_fusion_selection()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_toggle_hand_card_lock(idx)
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging_idx = idx
			_hovered_idx = idx
			_did_drag_move = false
			_card_hold_idx = idx if _is_mobile() else -1
			_card_hold_press_msec = Time.get_ticks_msec()
			_card_hold_triggered = false
			_card_hold_ready = false
			_card_hold_preview_shown = false
			_hide_mobile_card_preview()
			_drag_swap_slot = -1
			_dragging_prev_x = get_viewport().get_mouse_position().x
			_drag_start_pos = panel.global_position
			panel.pivot_offset = panel.size * 0.5
			_drag_offset = get_viewport().get_mouse_position() - panel.global_position
			panel.z_index = 100
			AudioManager.play("ui_click", 0.04, -5.0)
		else:
			var open_full_scroll := _card_hold_ready and _card_hold_idx == idx
			_card_hold_idx = -1
			_card_hold_ready = false
			if open_full_scroll:
				_hide_mobile_card_preview()
				_dragging_idx = -1
				_hovered_idx = -1
				_card_hold_triggered = false
				if idx < hand.size() and hand[idx] != null:
					GameConfig.haptic(18)
					_open_card_inspector(hand[idx], -1)
				return
			if _card_hold_preview_shown:
				_hide_mobile_card_preview()
				_dragging_idx = -1
				_hovered_idx = -1
				_card_hold_triggered = false
				return
			if _card_hold_triggered:
				_card_hold_triggered = false
				return
			if _dragging_idx == idx:
				if _is_mobile() and not _did_drag_move:
					_handle_mobile_card_tap(idx, panel)
					return
				_finish_card_drag(idx)

	elif event is InputEventMouseMotion and _dragging_idx == idx:
		var mouse_pos := get_viewport().get_mouse_position()
		if _did_drag_move and mouse_pos.y < _drop_y_limit():
			panel.pivot_offset = panel.size * 0.5
			panel.global_position = mouse_pos - panel.size * 0.5
		else:
			panel.global_position = mouse_pos - _drag_offset
		if not _did_drag_move and (mouse_pos - (_drag_start_pos + _drag_offset)).length() > 6.0:
			_did_drag_move = true
			_card_hold_idx = -1
			_card_hold_ready = false
			_hide_mobile_card_preview()
			if _selected_deploy_card_idx == idx:
				_selected_deploy_card_idx = -1

		if _inspect_drop_slot != null and _inspect_drop_slot.visible and _did_drag_move and _inspect_drop_slot.get_global_rect().has_point(mouse_pos):
			_set_inspect_slot_hover(true)
			board_manager.set_deploy_preview(false)
			if idx < hand.size() and hand[idx] != null:
				hand_status_label.text = "DROP TO INSPECT %s!" % hand[idx].card_name.to_upper()
				hand_status_label.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
			return
		_set_inspect_slot_hover(false)

		if mouse_pos.y >= _drop_y_limit():
			board_manager.set_deploy_preview(false)
			if _drag_swap_slot != -1:
				_drag_swap_slot = -1
				_refresh_hand_poker_state()
			_check_live_hand_reorder(idx, panel.global_position.x + panel.size.x * 0.5)
		else:
			var hover_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
			if idx < hand.size() and hand[idx] != null and hand[idx].exclude_from_fusion:
				_drag_swap_slot = -1
				hand_status_label.text = "LOCKED: HOLD / RMB TO UNLOCK BEFORE DEPLOYING!"
				hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
				board_manager.set_deploy_preview(true, hover_world, false, false)
			else:
				var swap_slot := board_manager.find_unit_near_world(hover_world, 38.0) if is_prep_phase else -1
				if swap_slot != _drag_swap_slot:
					_drag_swap_slot = swap_slot
					if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
						hand_status_label.text = "DROP TO SWAP WITH %s!" % board_manager.slot_cards[swap_slot].card_name.to_upper()
						hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
					else:
						_refresh_hand_poker_state()
				var can_place := board_manager.is_in_deploy_zone(hover_world) and board_manager.get_deployed_unit_count() < board_manager.get_max_deployed_units()
				board_manager.set_deploy_preview(true, hover_world, can_place or swap_slot != -1, swap_slot == -1, -1, swap_slot)

		sell_zone_panel.modulate = SELL_HOVER_MOD if (is_prep_phase and _did_drag_move) else SELL_IDLE_MOD
		if is_prep_phase and _did_drag_move and sell_zone_panel.get_global_rect().has_point(mouse_pos) and idx < hand.size() and hand[idx] != null:
			var refund_val := board_manager.get_card_sell_value(hand[idx])
			hand_status_label.text = "DROP TO SELL FOR +%d G!" % refund_val
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.32))

func _check_live_hand_reorder(drag_idx: int, drag_center_x: float) -> void:
	for i in range(card_nodes.size()):
		if i == drag_idx:
			continue
		var other := card_nodes[i]
		var other_center_x := other.global_position.x + other.size.x * 0.5
		if (drag_idx < i and drag_center_x > other_center_x) or (drag_idx > i and drag_center_x < other_center_x):
			var tmp_card := hand[drag_idx]
			hand[drag_idx] = hand[i]
			hand[i] = tmp_card

			var tmp_node := card_nodes[drag_idx]
			card_nodes[drag_idx] = card_nodes[i]
			card_nodes[i] = tmp_node

			_dragging_idx = i
			AudioManager.play("card_flip", 0.04, -6.0)
			_refresh_hand_poker_state()
			break

func _finish_card_drag(idx: int) -> void:
	for slot in gallery_slots:
		slot.modulate = Color.WHITE
	board_manager.set_deploy_preview(false)
	var mouse_pos := get_viewport().get_mouse_position()
	_dragging_idx = -1
	_hovered_idx = -1
	_drag_swap_slot = -1
	sell_zone_panel.modulate = SELL_IDLE_MOD
	_set_inspect_slot_hover(false)
	if idx >= 0 and idx < card_nodes.size() and is_instance_valid(card_nodes[idx]):
		var node := card_nodes[idx]
		node.scale = Vector2.ONE
		node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)

	if idx < 0 or idx >= hand.size():
		return
	var card := hand[idx]

	if _did_drag_move and _inspect_drop_slot != null and _inspect_drop_slot.visible and _inspect_drop_slot.get_global_rect().has_point(mouse_pos):
		hand.remove_at(idx)
		_update_draw_button_text()
		_rebuild_hand_ui()
		_show_card_in_inspect_slot(card, -1, Vector2.ZERO)
		return

	if is_prep_phase and sell_zone_panel.get_global_rect().has_point(mouse_pos):
		var refund := board_manager.get_card_sell_value(card)
		# The card flies from where it was dropped to the arena center, then burns.
		_play_card_to_center_then_burn(mouse_pos, card)
		hand.remove_at(idx)
		codex_stats["cards_sold"] = int(codex_stats["cards_sold"]) + 1
		wave_spawner.add_chips(refund)
		AudioManager.play("fire_whoosh", 0.06, -9.0)
		AudioManager.play("coins_clink", 0.05, -3.0)
		GameConfig.haptic(14)
		_selected_deploy_card_idx = -1
		_update_draw_button_text()
		_rebuild_hand_ui()
		return

	if is_prep_phase and _did_drag_move and mouse_pos.y < _drop_y_limit():
		if card.exclude_from_fusion:
			hand_status_label.text = "CARD IS LOCKED — HOLD / RMB TO UNLOCK!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
			AudioManager.play("ui_click", 0.0, -6.0)
			return
		var swap_world := get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
		var swap_slot := board_manager.find_unit_near_world(swap_world, 38.0)
		if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
			var old_card := board_manager.swap_card_with_slot(card, swap_slot)
			if old_card != null:
				_play_card_place_flip(swap_slot, card)
				hand[idx] = old_card
				AudioManager.play("card_flip", 0.04, -2.0)
				_update_draw_button_text()
				_rebuild_hand_ui()
				return

	if not _did_drag_move or mouse_pos.y < _drop_y_limit():
		if card.exclude_from_fusion:
			hand_status_label.text = "CARD IS LOCKED — HOLD / RMB TO UNLOCK!"
			hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
			AudioManager.play("ui_click", 0.0, -6.0)
			return
		var deployed := board_manager.get_deployed_unit_count()
		var max_units := board_manager.get_max_deployed_units()
		if deployed >= max_units:
			hand_status_label.text = "SQUAD LIMIT REACHED (%d/%d)!" % [deployed, max_units]
			AudioManager.play("ui_click", 0.0, -6.0)
			return

		var drop_world: Vector2
		if _did_drag_move and mouse_pos.y < _drop_y_limit():
			drop_world = get_viewport().get_canvas_transform().affine_inverse() * mouse_pos
			if not board_manager.is_in_deploy_zone(drop_world):
				hand_status_label.text = "PLACE INSIDE COURTYARD!"
				AudioManager.play("ui_click", 0.0, -6.0)
				return
		else:
			var angle := float(deployed) * 2.39996
			var rad := 16.0 + float(deployed) * 9.0
			var base_center := ArenaBoardManager.DEPLOY_CENTER
			var gates := board_manager._get_castle_gates()
			if not gates.is_empty():
				base_center = board_manager.get_active_gate_config().get("plaza_center", ArenaBoardManager.DEPLOY_CENTER)
			drop_world = board_manager.clamp_to_deploy_zone(base_center + Vector2(cos(angle) * rad, sin(angle) * rad * 0.55))

		if board_manager.summon_card_to_pos(card, drop_world):
			var placed_slot: int = board_manager.slot_cards.find(card)
			_play_card_place_flip(placed_slot, card)
			if GameConfig.mode == GameConfig.MODE_TOWER and _did_drag_move:
				if Rect2(416.0, 128.0, 128.0, 165.0).has_point(drop_world):
					board_manager.station_unit_on_tower(placed_slot)
			codex_stats["units_summoned"] = int(codex_stats["units_summoned"]) + 1
			AudioManager.play("card_flip", 0.04, -2.0)
			GameConfig.haptic(16)
			_selected_deploy_card_idx = -1
			hand.remove_at(idx)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return

func _find_pedestal_under(screen_pos: Vector2, max_dist: float = 30.0) -> int:
	if prep_gallery != null and prep_gallery.visible:
		for i in range(gallery_slots.size()):
			if gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
		return -1

	var world_pos := get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var best_slot := -1
	var best_dist := max_dist
	for i in range(board_manager.pedestal_markers.size()):
		var d := world_pos.distance_to(board_manager.pedestal_markers[i].global_position)
		if d < best_dist:
			best_dist = d
			best_slot = i
	return best_slot

func _find_nearest_open_pedestal(screen_pos: Vector2) -> int:
	if prep_gallery != null and prep_gallery.visible:
		for i in range(gallery_slots.size()):
			if board_manager.slot_cards[i] == null and gallery_slots[i].get_global_rect().has_point(screen_pos):
				return i
		var best_slot := -1
		var best_dist := INF
		for i in range(gallery_slots.size()):
			if board_manager.slot_cards[i] == null:
				var slot_center := gallery_slots[i].get_global_rect().get_center()
				var d := screen_pos.distance_to(slot_center)
				if d < best_dist:
					best_dist = d
					best_slot = i
		return best_slot

	var world_pos := get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var best_slot := -1
	var best_dist := INF
	for i in range(board_manager.pedestal_markers.size()):
		if board_manager.slot_cards[i] == null:
			var d := world_pos.distance_to(board_manager.pedestal_markers[i].global_position)
			if d < best_dist:
				best_dist = d
				best_slot = i
	return best_slot

func _on_draw_pressed() -> void:
	if _shuffling:
		return
	_draw_one_card(false)

func _update_draw_stack() -> void:
	if draw_stack == null or not is_instance_valid(draw_stack):
		return
	var layers := 0
	if not deck.is_empty():
		layers = clampi(4 - int(_deck_draw_count / 3), 1, 4)
	for i in range(draw_layers.size()):
		var layer := draw_layers[i]
		if layer == null or not is_instance_valid(layer):
			continue
		layer.visible = i < layers
		if i < layers:
			layer.position = Vector2(i * 1.6, i * 1.6)
			layer.rotation_degrees = 0.0
			layer.modulate = Color.WHITE

func _clear_shuffle_cards() -> void:
	for c in _shuffle_cards:
		if is_instance_valid(c):
			c.queue_free()
	_shuffle_cards.clear()
	if draw_stack and is_instance_valid(draw_stack):
		draw_stack.scale = Vector2.ONE
		draw_stack.rotation_degrees = 0.0

func _play_deck_shuffle(on_done: Callable, rebuild_deck: bool = true) -> void:
	if _shuffling:
		return
	_shuffling = true
	_update_draw_button_text()
	if rebuild_deck or deck.is_empty():
		_build_starter_deck()
	else:
		deck.shuffle()
	if _deck_anim_tween and _deck_anim_tween.is_valid():
		_deck_anim_tween.kill()
	_clear_shuffle_cards()

	# Authentic Riffle & Arch Bridge Cascade Shuffle (12 cards: 6 Left half, 6 Right half)
	var card_sz := _card_box_size if _card_box_size != Vector2.ZERO else draw_stack.size
	var total_cards := 12
	for i in range(total_cards):
		var c := TextureRect.new()
		c.texture = TEX_HUD_DECK
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_SCALE
		c.size = card_sz
		c.pivot_offset = card_sz * 0.5
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _card_mat != null:
			c.material = _card_mat
		c.z_index = 2 + i
		c.position = Vector2(0.0, -float(i) * 0.4)
		c.rotation_degrees = 0.0
		c.scale = Vector2(0.94, 0.94)
		c.modulate = Color(1.0, 1.0, 1.0, 0.0)
		draw_stack.add_child(c)
		_shuffle_cards.append(c)

	_deck_anim_tween = create_tween()
	_deck_anim_tween.set_ignore_time_scale(true)
	# Phase 1: Split deck cleanly into two arched halves held out left & right
	for i in range(total_cards):
		var c := _shuffle_cards[i]
		var is_left := (i % 2 == 0)
		var side := -1.0 if is_left else 1.0
		var stack_idx := float(int(i / 2))
		var half_pos := Vector2(side * (24.0 + stack_idx * 0.8), -8.0 - stack_idx * 1.1)
		if i == 0:
			_deck_anim_tween.tween_property(c, "modulate:a", 0.98, 0.12)
		else:
			_deck_anim_tween.parallel().tween_property(c, "modulate:a", 0.98, 0.12)
		_deck_anim_tween.parallel().tween_property(c, "position", half_pos, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_deck_anim_tween.parallel().tween_property(c, "rotation_degrees", side * 14.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Phase 2: Alternating L/R riffle arcing inward into a curved interlocked bridge
	_deck_anim_tween.tween_callback(func(): AudioManager.play("card_flip", 0.10, -4.0))
	for i in range(total_cards):
		var c := _shuffle_cards[i]
		var is_left := (i % 2 == 0)
		var side := -1.0 if is_left else 1.0
		var d_s := 0.052 * float(i)
		var arch_t := float(i) / float(total_cards - 1)
		var peak_pos := Vector2(side * 5.0, -24.0 - sin(arch_t * PI) * 8.0)
		var bridge_pos := Vector2(side * 2.0, -14.0 + (1.0 - absf(arch_t - 0.5) * 2.0) * -4.0)
		if i == 0:
			_deck_anim_tween.tween_property(c, "position", peak_pos, 0.165).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else:
			_deck_anim_tween.parallel().tween_property(c, "position", peak_pos, 0.165).set_delay(d_s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_deck_anim_tween.parallel().tween_property(c, "rotation_degrees", -side * 5.0, 0.165).set_delay(d_s)
		_deck_anim_tween.parallel().tween_property(c, "position", bridge_pos, 0.165).set_delay(d_s + 0.155).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_deck_anim_tween.parallel().tween_property(c, "rotation_degrees", 0.0, 0.165).set_delay(d_s + 0.155)
		if i % 3 == 0:
			_deck_anim_tween.parallel().tween_callback(func(): AudioManager.play("card_flip", 0.15, -7.0)).set_delay(d_s + 0.04)

	# Phase 3: Bridge waterfall cascade dropping cleanly straight down onto deck
	for i in range(total_cards):
		var c := _shuffle_cards[i]
		var cd := 0.032 * float(i)
		var rest_pos := Vector2(0.0, -float(i) * 0.4)
		if i == 0:
			_deck_anim_tween.tween_property(c, "position", rest_pos, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		else:
			_deck_anim_tween.parallel().tween_property(c, "position", rest_pos, 0.18).set_delay(cd).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_deck_anim_tween.parallel().tween_property(c, "modulate:a", 0.0, 0.11).set_delay(cd + 0.12)

	_deck_anim_tween.tween_callback(func(): AudioManager.play("card_flip", 0.08, -5.0))
	_deck_anim_tween.tween_property(draw_stack, "scale", Vector2(1.06, 0.94), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_deck_anim_tween.tween_property(draw_stack, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_deck_anim_tween.tween_callback(func():
		_clear_shuffle_cards()
		for layer in draw_layers:
			if is_instance_valid(layer):
				layer.modulate = Color.WHITE
		_shuffling = false
		_update_draw_stack()
		_update_draw_button_text()
		if on_done.is_valid():
			on_done.call()
	)

func _arrange_combo_cards_side_by_side() -> void:
	var indices_raw: Array = current_hand_result.get("slot_indices", [])
	if indices_raw.size() < 2:
		return
	var combo_sorted: Array[int] = []
	for raw_i in indices_raw:
		var ii := int(raw_i)
		if ii >= 0 and ii < hand.size() and not combo_sorted.has(ii):
			combo_sorted.append(ii)
	combo_sorted.sort()
	if combo_sorted.size() < 2:
		return

	var first_idx := combo_sorted[0]
	var combo_cards: Array[CardData] = []
	var combo_nodes: Array[Control] = []
	var other_cards: Array[CardData] = []
	var other_nodes: Array[Control] = []
	for i in range(hand.size()):
		if combo_sorted.has(i):
			combo_cards.append(hand[i])
			if i < card_nodes.size():
				combo_nodes.append(card_nodes[i])
		else:
			other_cards.append(hand[i])
			if i < card_nodes.size():
				other_nodes.append(card_nodes[i])

	var insert_pos := clampi(first_idx, 0, other_cards.size())
	var new_hand: Array[CardData] = []
	var new_nodes: Array[Control] = []
	for k in range(insert_pos):
		new_hand.append(other_cards[k])
		if k < other_nodes.size():
			new_nodes.append(other_nodes[k])
	for k in range(combo_cards.size()):
		new_hand.append(combo_cards[k])
		if k < combo_nodes.size():
			new_nodes.append(combo_nodes[k])
	for k in range(insert_pos, other_cards.size()):
		new_hand.append(other_cards[k])
		if k < other_nodes.size():
			new_nodes.append(other_nodes[k])

	hand = new_hand
	if new_nodes.size() == card_nodes.size():
		card_nodes = new_nodes
	current_hand_result = PokerEvaluator.evaluate_board(hand)


func _update_merge_combo_outline(combo_indices: Array, has_combo: bool) -> void:
	if _merge_combo_outline == null or not is_instance_valid(_merge_combo_outline):
		return
	if not is_selecting_hand_fusion or not has_combo or combo_indices.size() < 2 or card_nodes.is_empty():
		_merge_combo_outline.visible = false
		return
	var card_size := _get_hand_card_size()
	var min_p := Vector2(INF, INF)
	var max_p := Vector2(-INF, -INF)
	var valid := false
	for raw_idx in combo_indices:
		var idx := int(raw_idx)
		if idx < 0 or idx >= card_nodes.size():
			continue
		var cn := card_nodes[idx]
		if cn == null or not is_instance_valid(cn):
			continue
		valid = true
		var pos := cn.position
		if absf(pos.x) < 0.01 and absf(pos.y) < 0.01 and card_nodes.size() > 1:
			var count := card_nodes.size()
			var t := (float(idx) / float(count - 1)) * 2.0 - 1.0
			pos = Vector2(hand_container.size.x * 0.5 + (t * 54.0 * (count - 1) * 0.5) - (card_size.x * 0.5), -2.0)
		min_p.x = minf(min_p.x, pos.x)
		min_p.y = minf(min_p.y, pos.y)
		max_p.x = maxf(max_p.x, pos.x + card_size.x)
		max_p.y = maxf(max_p.y, pos.y + card_size.y)
	if not valid:
		_merge_combo_outline.visible = false
		return
	var pad := 4.0
	_merge_combo_outline.position = min_p - Vector2(pad, pad)
	_merge_combo_outline.size = (max_p - min_p) + Vector2(pad * 2.0, pad * 2.0)
	_merge_combo_outline.visible = true


func _on_fusion_button_down() -> void:
	if not is_prep_phase or fusion_button == null or fusion_button.disabled:
		return
	_merge_btn_held = true
	_merge_hold_press_msec = Time.get_ticks_msec()
	_merge_chain_active = false
	_merge_chain_did_merge = false
	_suppress_next_fusion_click = false


func _on_fusion_button_up() -> void:
	if _merge_chain_active or _merge_chain_did_merge:
		_suppress_next_fusion_click = true
	_stop_merge_chain()


func _stop_merge_chain() -> void:
	_merge_btn_held = false
	_merge_chain_active = false


func _step_hold_chain_merge() -> void:
	if not is_prep_phase or fusion_button == null or not is_instance_valid(fusion_button):
		_stop_merge_chain()
		return
	_resolve_all_joker_morphs_immediately()
	_refresh_hand_poker_state()
	var ht := int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE))
	var combo_indices: Array = current_hand_result.get("slot_indices", [])
	if ht == PokerEvaluator.HandType.NONE or combo_indices.size() < 2:
		if _merge_chain_did_merge and hand_status_label != null:
			hand_status_label.text = "CHAIN MERGE COMPLETE!"
			hand_status_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.65))
		_stop_merge_chain()
		return
	var anchor := _get_best_anchor_idx(combo_indices)
	if anchor < 0 or anchor >= hand.size():
		_stop_merge_chain()
		return
	var participants: Array = []
	for raw_i in combo_indices:
		var ii := int(raw_i)
		if ii >= 0 and ii < hand.size() and hand[ii] != null:
			participants.append(hand[ii])
	var info := _inspect_merge_downgrade(hand[anchor], participants, ht, str(current_hand_result.get("name", "Pair")))
	if bool(info.get("is_downgrade", false)):
		_stop_merge_chain()
		return
	_merge_chain_did_merge = true
	_execute_hand_fusion(anchor)


func _on_fusion_pressed() -> void:
	if _suppress_next_fusion_click:
		_suppress_next_fusion_click = false
		return
	if not is_prep_phase:
		hand_status_label.text = "FUSE BETWEEN WAVES!"
		return
	if is_selecting_hand_fusion:
		_cancel_hand_fusion_selection()
		return
	_resolve_all_joker_morphs_immediately()
	_refresh_hand_poker_state()
	if int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE)) == PokerEvaluator.HandType.NONE:
		return
	_selected_deploy_card_idx = -1
	_hide_mobile_card_preview()
	if board_manager != null:
		board_manager.set_deploy_preview(false)
	_arrange_combo_cards_side_by_side()
	is_selecting_hand_fusion = true
	_on_hand_evaluated(current_hand_result)
	_update_merge_combo_outline(current_hand_result.get("slot_indices", []), true)
	hand_status_label.text = "MERGE MODE: CLICK A CARD TO FUSE %s" % current_hand_result["name"]
	hand_status_label.add_theme_color_override("font_color", Color(0.45, 0.98, 1.0))
	AudioManager.play("ui_click", 0.0, -3.0)
	GameConfig.haptic(14)


func _cancel_hand_fusion_selection() -> void:
	if not is_selecting_hand_fusion:
		return
	is_selecting_hand_fusion = false
	if _merge_combo_outline != null and is_instance_valid(_merge_combo_outline):
		_merge_combo_outline.visible = false
	_refresh_hand_poker_state()


func _refresh_hand_poker_state() -> void:
	current_hand_result = PokerEvaluator.evaluate_board(hand)
	if not is_prep_phase:
		is_selecting_hand_fusion = false
	_on_hand_evaluated(current_hand_result)


func _estimate_card_base_stats(card: CardData) -> Vector2:
	if card == null:
		return Vector2.ZERO
	var rank_mult := 1.0 + float(card.rank - 2) * 0.06
	var tier_mult := 1.0 + float(card.evolution_tier - 1) * 0.45
	var base_hp := 95.0
	var base_atk := 16.0
	match card.suit:
		CardData.Suit.SPADE:
			base_hp = 85.0
			base_atk = 24.0
		CardData.Suit.HEART:
			base_hp = 90.0
			base_atk = 14.0
		CardData.Suit.CLUB:
			base_hp = 165.0
			base_atk = 22.0
		CardData.Suit.DIAMOND:
			base_hp = 80.0
			base_atk = 26.0
	return Vector2(base_hp * rank_mult * tier_mult + card.bonus_hp, base_atk * rank_mult * tier_mult + card.bonus_atk)


func _execute_hand_fusion(anchor_idx: int) -> void:
	var hand_type: int = int(current_hand_result.get("hand_type", PokerEvaluator.HandType.NONE))
	var indices: Array = current_hand_result.get("slot_indices", [])
	if hand_type == PokerEvaluator.HandType.NONE or indices.is_empty() or not (anchor_idx in indices):
		return
	if anchor_idx < 0 or anchor_idx >= hand.size():
		return
	AudioManager.play_combination_chant(hand_type)

	var hand_name: String = current_hand_result["name"]
	var result_card: CardData = hand[anchor_idx].duplicate()
	var prev_hand := board_manager._resolve_card_hand_rank(result_card) if board_manager != null else 0
	var meta := PokerEvaluator.get_fusion_meta(hand_type)
	var is_higher_combo := PokerEvaluator.hand_power_rank(hand_type) > PokerEvaluator.hand_power_rank(prev_hand)
	var inherit_ratio: float = float(meta["inherit"])

	if hand_type == PokerEvaluator.HandType.FULL_HOUSE or hand_type == PokerEvaluator.HandType.FLUSH_HOUSE or hand_type == PokerEvaluator.HandType.FULL_MANSION:
		for idx in indices:
			var sc := hand[idx]
			if sc != null and sc.suit != result_card.suit and not result_card.inherited_suits.has(sc.suit):
				result_card.inherited_suits.append(sc.suit)

	if is_higher_combo:
		result_card.evolution_tier = maxi(result_card.evolution_tier, int(meta["tier"]))
		var new_form: CardData.AscendedForm = meta["form"]
		if new_form != CardData.AscendedForm.NONE:
			result_card.ascended_form = new_form
			result_card.card_name = CardData.get_creature_name_for(result_card.suit, new_form, result_card.is_joker, result_card.is_moon_joker())
	result_card.is_fusion_locked = false

	result_card.exclude_from_fusion = false

	result_card.highest_fusion_hand = hand_type if is_higher_combo else prev_hand
	var old_tier: int = hand[anchor_idx].evolution_tier
	result_card.evolution_tier = maxi(result_card.evolution_tier, old_tier)

	var combined_parts: Array[String] = [CardData.format_short_label(hand[anchor_idx])]
	for idx in indices:
		if idx == anchor_idx:
			continue
		var sac_card := hand[idx]
		if sac_card != null:
			combined_parts.append(CardData.format_short_label(sac_card))
			var sac_stats := _estimate_card_base_stats(sac_card)
			result_card.bonus_hp += maxf(10.0, sac_stats.x * inherit_ratio)
			result_card.bonus_atk += maxf(3.0, sac_stats.y * inherit_ratio)
			if not result_card.inherited_suits.has(sac_card.suit):
				result_card.inherited_suits.append(sac_card.suit)

	var next_history: Array[String] = result_card.merge_history.duplicate()
	next_history.append("%s: %s -> %s" % [hand_name, "+".join(combined_parts), result_card.card_name])
	result_card.merge_history = next_history

	var fx_pos := Vector2(450.0, 400.0)
	if anchor_idx < card_nodes.size() and is_instance_valid(card_nodes[anchor_idx]):
		fx_pos = card_nodes[anchor_idx].global_position

	hand[anchor_idx] = result_card
	var to_remove: Array[int] = []
	for idx in indices:
		if idx != anchor_idx:
			to_remove.append(int(idx))
	to_remove.sort()
	to_remove.reverse()
	for r_idx in to_remove:
		hand.remove_at(r_idx)

	_play_card_cast(fx_pos, _get_hand_card_size(), result_card)
	GameConfig.discover_card(result_card)
	AudioManager.play("magic_ui_2", 0.04, -3.0)
	if result_card.ascended_form != CardData.AscendedForm.NONE:
		AudioManager.play("hand_synergy", 0.0, -2.0)
	else:
		AudioManager.play("wave_clear", 0.0, -2.0)
	_on_merge_executed(hand_name, result_card)
	# Always exit merge toggle after fusing once; hold-chain evaluates fresh combos on a timer.
	is_selecting_hand_fusion = false
	_selected_deploy_card_idx = -1
	if _merge_combo_outline != null and is_instance_valid(_merge_combo_outline):
		_merge_combo_outline.visible = false
	_update_draw_button_text()
	_rebuild_hand_ui()


func _get_best_anchor_idx(combo_indices: Array) -> int:
	var best_idx := -1
	var best_power_rank := -1
	var best_tier := -1
	var best_stat := -1.0
	for raw_i in combo_indices:
		var idx := int(raw_i)
		if idx < 0 or idx >= hand.size() or hand[idx] == null:
			continue
		var c := hand[idx]
		var c_rank := board_manager._resolve_card_hand_rank(c) if board_manager != null else int(c.highest_fusion_hand)
		var c_pr := PokerEvaluator.hand_power_rank(c_rank)
		var est := _estimate_card_base_stats(c)
		var c_stat := est.x + est.y * 3.0
		if c_pr > best_power_rank or (c_pr == best_power_rank and c.evolution_tier > best_tier) or (c_pr == best_power_rank and c.evolution_tier == best_tier and c_stat > best_stat):
			best_idx = idx
			best_power_rank = c_pr
			best_tier = c.evolution_tier
			best_stat = c_stat
	return best_idx


func _apply_card_crown_badge(card_node: Control, show_crown: bool) -> void:
	if card_node == null or not is_instance_valid(card_node):
		return
	var badge := card_node.get_node_or_null("CardCrown") as Control
	if show_crown:
		if badge == null:
			badge = _PixelCrownBadge.new()
			badge.name = "CardCrown"
			badge.position = Vector2((card_node.size.x - 22.0) * 0.5, -10.0)
			badge.size = Vector2(22.0, 14.0)
			badge.z_index = 22
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card_node.add_child(badge)
		badge.position = Vector2((card_node.size.x - badge.size.x) * 0.5, -10.0)
		badge.visible = true
	elif badge != null:
		badge.visible = false


func _on_hand_evaluated(result: Dictionary) -> void:
	var hand_name: String = result["name"]
	var ht := int(result["hand_type"])
	if PokerEvaluator.hand_power_rank(ht) > PokerEvaluator.hand_power_rank(int(codex_stats["best_hand_type"])):
		codex_stats["best_hand_type"] = ht
		codex_stats["best_hand"] = hand_name
	var deployed := board_manager.get_deployed_unit_count() if board_manager != null else 0
	var max_units := board_manager.get_max_deployed_units() if board_manager != null else 6
	if is_selecting_hand_fusion:
		if ht != PokerEvaluator.HandType.NONE:
			hand_status_label.text = "MERGE MODE: CLICK CARD TO FUSE %s" % hand_name
		else:
			hand_status_label.text = "MERGE MODE ON (CLICK MERGE TO EXIT)"
	elif deployed > max_units:
		hand_status_label.text = "HAND: %s  |  OVERLOADED %d/%d!" % [hand_name, deployed, max_units]
	else:
		hand_status_label.text = "HAND: %s  |  UNITS %d/%d" % [hand_name, deployed, max_units]
	var hcol := UITheme.SUBTLE_TEXT
	if is_selecting_hand_fusion:
		hcol = Color(0.45, 0.98, 1.0)
	elif deployed > max_units:
		hcol = Color(1.0, 0.34, 0.32)
	elif PokerEvaluator.is_impossible_hand(ht):
		hcol = Color(0.42, 0.96, 1.0)
	elif PokerEvaluator.is_myth_hand(ht):
		hcol = Color(1.0, 0.44, 0.72)
	elif PokerEvaluator.hand_power_rank(ht) >= 10:
		hcol = UITheme.GOLD_TEXT
	elif PokerEvaluator.hand_power_rank(ht) >= 4:
		hcol = UITheme.GREEN_TEXT
	elif ht >= int(PokerEvaluator.HandType.PAIR):
		hcol = UITheme.CREAM_TEXT
	hand_status_label.add_theme_color_override("font_color", hcol)
	fusion_button.disabled = (not is_prep_phase) or (ht == PokerEvaluator.HandType.NONE and not is_selecting_hand_fusion)
	fusion_button.modulate = Color(1.25, 1.15, 0.55) if is_selecting_hand_fusion else (Color(1.15, 1.1, 0.75) if not fusion_button.disabled else Color(0.5, 0.5, 0.55, 0.9))
	if merge_hover != null and is_instance_valid(merge_hover):
		merge_hover.visible = not fusion_button.disabled
		merge_hover.modulate = MERGE_HOVER_COLOR if is_selecting_hand_fusion else MERGE_LIT_COLOR
	var has_active_combo := is_prep_phase and ht != int(PokerEvaluator.HandType.NONE)
	var combo_arr: Array = result.get("slot_indices", [])
	_best_anchor_idx = _get_best_anchor_idx(combo_arr) if has_active_combo else -1
	if card_nodes.size() == hand.size():
		for ci in range(card_nodes.size()):
			_apply_card_crown_badge(card_nodes[ci], has_active_combo and ci == _best_anchor_idx)
	_update_unit_rings()

func _on_merge_executed(hand_name: String, result_card: CardData = null) -> void:
	codex_stats["fusions"] = int(codex_stats["fusions"]) + 1
	var counts: Dictionary = codex_stats["hand_counts"]
	counts[hand_name] = int(counts.get(hand_name, 0)) + 1
	hand_status_label.text = "FUSED: " + hand_name + "!"
	_play_massive_merge_banner(hand_name, result_card)
	var is_myth := result_card != null and PokerEvaluator.is_myth_hand(result_card.highest_fusion_hand)
	var is_asc := result_card != null and result_card.ascended_form != CardData.AscendedForm.NONE
	GameConfig.haptic(38 if is_myth else (26 if is_asc else 18))
	if is_asc:
		_show_evolution_showcase(hand_name, result_card)
	_update_unit_rings()


func _on_board_royal_fusion_completed(hand_name: String, result_card: CardData) -> void:
	if result_card != null and result_card.ascended_form != CardData.AscendedForm.NONE:
		_show_evolution_showcase(hand_name, result_card)


func _handle_mobile_card_tap(idx: int, panel: Control) -> void:
	_dragging_idx = -1
	_hovered_idx = -1
	if idx >= 0 and idx < card_nodes.size() and is_instance_valid(card_nodes[idx]):
		panel.scale = Vector2.ONE
		panel.pivot_offset = Vector2(panel.size.x * 0.5, panel.size.y)
	if idx < 0 or idx >= hand.size() or hand[idx] == null:
		return
	var now := Time.get_ticks_msec()
	if _mob_last_tap_idx == idx and (now - _mob_last_tap_msec) <= CARD_DOUBLE_TAP_MS:
		_mob_last_tap_idx = -1
		_mob_last_tap_msec = 0
		_toggle_hand_card_lock(idx)
		return
	_mob_last_tap_idx = idx
	_mob_last_tap_msec = now
	var card := hand[idx]
	if card.exclude_from_fusion:
		_selected_deploy_card_idx = -1
		if board_manager != null:
			board_manager.set_deploy_preview(false)
		hand_status_label.text = "%s IS LOCKED — DOUBLE-TAP TO UNLOCK!" % card.card_name.to_upper()
		hand_status_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36))
		GameConfig.haptic(12)
		return
	_selected_deploy_card_idx = -1 if _selected_deploy_card_idx == idx else idx
	GameConfig.haptic(12)
	if _selected_deploy_card_idx != -1:
		if board_manager != null:
			board_manager.set_deploy_preview(true, Vector2.ZERO, false, false)
		hand_status_label.text = "TAP COURTYARD TO DEPLOY %s (DOUBLE-TAP: LOCK)" % card.card_name.to_upper()
		hand_status_label.add_theme_color_override("font_color", Color(0.55, 0.98, 1.0))
	else:
		if board_manager != null:
			board_manager.set_deploy_preview(false)
		_refresh_hand_poker_state()


func try_tap_deploy_at_world(click_world: Vector2) -> bool:
	if not _is_mobile() or _selected_deploy_card_idx < 0 or _selected_deploy_card_idx >= hand.size() or board_manager == null:
		return false
	var idx := _selected_deploy_card_idx
	var card := hand[idx]
	if card == null or card.exclude_from_fusion:
		_selected_deploy_card_idx = -1
		board_manager.set_deploy_preview(false)
		return false
	var swap_slot := board_manager.find_unit_near_world(click_world, 34.0) if is_prep_phase else -1
	if swap_slot != -1 and board_manager.slot_cards[swap_slot] != null:
		var old_card := board_manager.swap_card_with_slot(card, swap_slot)
		if old_card != null:
			_play_card_place_flip(swap_slot, card)
			hand[idx] = old_card
			_selected_deploy_card_idx = -1
			board_manager.set_deploy_preview(false)
			AudioManager.play("card_flip", 0.04, -2.0)
			GameConfig.haptic(16)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return true
	if board_manager.is_in_deploy_zone(click_world):
		var deployed := board_manager.get_deployed_unit_count()
		var max_units := board_manager.get_max_deployed_units()
		if deployed >= max_units:
			_show_split_second_error("SQUAD LIMIT REACHED (%d/%d)!" % [deployed, max_units])
			return true
		if board_manager.summon_card_to_pos(card, click_world):
			var placed_slot: int = board_manager.slot_cards.find(card)
			_play_card_place_flip(placed_slot, card)
			codex_stats["units_summoned"] = int(codex_stats["units_summoned"]) + 1
			hand.remove_at(idx)
			_selected_deploy_card_idx = -1
			board_manager.set_deploy_preview(false)
			AudioManager.play("card_flip", 0.04, -2.0)
			GameConfig.haptic(16)
			_update_draw_button_text()
			_rebuild_hand_ui()
			return true
	_selected_deploy_card_idx = -1
	board_manager.set_deploy_preview(false)
	_refresh_hand_poker_state()
	return false


func _get_unit_preview_texture(card: CardData) -> Texture2D:
	if card == null:
		return null
	if card.is_joker:
		var variant := "MoonJoker" if card.is_moon_joker() else "SunJoker"
		var j_pref := CardData.get_form_portrait_prefix(card.ascended_form)
		var j_path := ("res://assets/sprites/units/%s%s.png" % [j_pref, variant]) if j_pref != "" else ("res://assets/sprites/units/moonJoker.png" if card.is_moon_joker() else "res://assets/sprites/units/sunJoker.png")
		if ResourceLoader.exists(j_path):
			return load(j_path) as Texture2D
	else:
		var f_pref := CardData.get_form_portrait_prefix(card.ascended_form)
		var s_name: String = str(CARD_SUIT_PREFIX.get(card.suit, "wyvern"))
		if f_pref != "":
			var asc_path := "res://assets/sprites/units/%s%s%s.png" % [f_pref, s_name.substr(0, 1).to_upper(), s_name.substr(1)]
			if ResourceLoader.exists(asc_path):
				return load(asc_path) as Texture2D
	return _get_card_texture(card)


func _setup_evo_showcase() -> void:
	var is_mob := _is_mobile()
	_evo_showcase_panel = PanelContainer.new()
	_evo_showcase_panel.visible = false
	_evo_showcase_panel.z_index = 165
	_evo_showcase_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_evo_showcase_panel.size = Vector2(396.0, 112.0) if is_mob else Vector2(384.0, 106.0)
	_evo_showcase_panel.pivot_offset = _evo_showcase_panel.size * 0.5
	_evo_showcase_panel.add_theme_stylebox_override("panel", _make_ornate_sb(TEX_NB_SHOWCASE_FRAME, 48.0, 34.0, 48.0, 34.0, 14.0, 12.0, 14.0, 12.0))
	add_child(_evo_showcase_panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_PASS
	_evo_showcase_panel.add_child(hb)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(margin)

	var icon_box := PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(64.0, 64.0)
	icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 2, 6))
	margin.add_child(icon_box)

	_evo_showcase_icon = TextureRect.new()
	_evo_showcase_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_evo_showcase_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_evo_showcase_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_evo_showcase_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.add_child(_evo_showcase_icon)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	_evo_showcase_tier = Label.new()
	_evo_showcase_tier.add_theme_font_override("font", FONT_HUD)
	_evo_showcase_tier.add_theme_font_size_override("font_size", 11 if is_mob else 10)
	_evo_showcase_tier.add_theme_color_override("font_color", Color(1.0, 0.85, 0.34))
	_evo_showcase_tier.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_evo_showcase_tier.add_theme_constant_override("outline_size", 3)
	_evo_showcase_tier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_evo_showcase_tier)

	_evo_showcase_name = Label.new()
	_evo_showcase_name.add_theme_font_override("font", FONT_HUD)
	_evo_showcase_name.add_theme_font_size_override("font_size", 16 if is_mob else 15)
	_evo_showcase_name.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92))
	_evo_showcase_name.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	_evo_showcase_name.add_theme_constant_override("outline_size", 4)
	_evo_showcase_name.clip_text = true
	_evo_showcase_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_evo_showcase_name)

	_evo_showcase_meta = Label.new()
	_evo_showcase_meta.add_theme_font_override("font", FONT_BODY)
	_evo_showcase_meta.add_theme_font_size_override("font_size", 11)
	_evo_showcase_meta.add_theme_color_override("font_color", Color(0.84, 0.94, 1.0))
	_evo_showcase_meta.clip_text = true
	_evo_showcase_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_evo_showcase_meta)

	var close_holder := CenterContainer.new()
	close_holder.mouse_filter = Control.MOUSE_FILTER_PASS
	hb.add_child(close_holder)

	_evo_showcase_close_btn = Button.new()
	var x_sz := 32.0 if is_mob else 26.0
	_evo_showcase_close_btn.custom_minimum_size = Vector2(x_sz, x_sz)
	_evo_showcase_close_btn.size = Vector2(x_sz, x_sz)
	_evo_showcase_close_btn.focus_mode = Control.FOCUS_NONE
	_evo_showcase_close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_evo_showcase_close_btn.text = "X"
	_evo_showcase_close_btn.tooltip_text = "Close Evolution Showcase"
	_evo_showcase_close_btn.add_theme_font_override("font", FONT_HUD)
	_evo_showcase_close_btn.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	_evo_showcase_close_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	_evo_showcase_close_btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.36, 0.11, 0.12, 0.94), UITheme.GOLD_BORDER, 1, 5))
	_evo_showcase_close_btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.52, 0.16, 0.18, 0.98), UITheme.GOLD_BORDER_BRIGHT, 1, 5))
	_evo_showcase_close_btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.24, 0.08, 0.09, 0.98), UITheme.GOLD_BORDER, 1, 5))
	_evo_showcase_close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_evo_showcase_close_btn.pressed.connect(_close_evolution_showcase)
	close_holder.add_child(_evo_showcase_close_btn)


func _show_evolution_showcase(hand_name: String, result_card: CardData) -> void:
	if _evo_showcase_panel == null or not is_instance_valid(_evo_showcase_panel) or result_card == null:
		return
	if not GameConfig.mark_evolution_showcase_seen(result_card):
		return
	var is_imp := PokerEvaluator.is_impossible_hand(result_card.highest_fusion_hand)
	var is_myth := PokerEvaluator.is_myth_hand(result_card.highest_fusion_hand)
	_evo_showcase_icon.texture = _get_unit_preview_texture(result_card)
	var stars := "★".repeat(mini(13, maxi(1, result_card.evolution_tier)))
	_evo_showcase_tier.text = "%s  •  %s" % ["IMPOSSIBLE ASCENSION" if is_imp else ("MYTHIC ASCENSION" if is_myth else "ROYAL ASCENSION"), stars]
	_evo_showcase_tier.add_theme_color_override("font_color", Color(0.42, 0.96, 1.0) if is_imp else (Color(1.0, 0.48, 0.84) if is_myth else Color(1.0, 0.86, 0.32)))
	_evo_showcase_name.text = result_card.card_name.to_upper()
	_evo_showcase_meta.text = "%s  •  Skill: %s" % [hand_name.to_upper(), BaseUnit.get_card_skill_name(result_card)]

	if _evo_showcase_tween != null and _evo_showcase_tween.is_valid():
		_evo_showcase_tween.kill()
	_evo_showcase_closing = false
	var base_pos := Vector2((_vp_size().x - _evo_showcase_panel.size.x) * 0.5, 126.0)
	_evo_showcase_panel.position = base_pos + Vector2(0.0, -14.0)
	_evo_showcase_panel.scale = Vector2(0.88, 0.88)
	_evo_showcase_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_evo_showcase_panel.visible = true
	_evo_showcase_tween = _ui_tween()
	_evo_showcase_tween.set_parallel(true)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "position", base_pos, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close_evolution_showcase() -> void:
	if _evo_showcase_panel == null or not is_instance_valid(_evo_showcase_panel) or not _evo_showcase_panel.visible or _evo_showcase_closing:
		return
	_evo_showcase_closing = true
	AudioManager.play("ui_click", 0.04, -5.0)
	if _evo_showcase_tween != null and _evo_showcase_tween.is_valid():
		_evo_showcase_tween.kill()
	var end_pos := _evo_showcase_panel.position + Vector2(0.0, -10.0)
	_evo_showcase_tween = _ui_tween()
	_evo_showcase_tween.set_parallel(true)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "position", end_pos, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "scale", Vector2(0.92, 0.92), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_evo_showcase_tween.tween_property(_evo_showcase_panel, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_evo_showcase_tween.chain().tween_callback(func():
		_evo_showcase_closing = false
		if is_instance_valid(_evo_showcase_panel):
			_evo_showcase_panel.visible = false
			_evo_showcase_panel.scale = Vector2.ONE
			_evo_showcase_panel.modulate = Color.WHITE
	)


func _setup_mobile_card_preview() -> void:
	_mobile_card_preview = PanelContainer.new()
	_mobile_card_preview.visible = false
	_mobile_card_preview.z_index = 175
	_mobile_card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mobile_card_preview.size = Vector2(292.0, 162.0)
	_mobile_card_preview.add_theme_stylebox_override("panel", _make_ornate_sb(TEX_NB_CARDLET_FRAME, 24.0, 24.0, 24.0, 24.0, 14.0, 12.0, 14.0, 12.0))
	add_child(_mobile_card_preview)

	var outer_m := MarginContainer.new()
	outer_m.add_theme_constant_override("margin_left", 10)
	outer_m.add_theme_constant_override("margin_top", 8)
	outer_m.add_theme_constant_override("margin_right", 10)
	outer_m.add_theme_constant_override("margin_bottom", 8)
	outer_m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mobile_card_preview.add_child(outer_m)

	var main_vb := VBoxContainer.new()
	main_vb.add_theme_constant_override("separation", 5)
	main_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer_m.add_child(main_vb)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vb.add_child(top_hb)

	_mobile_preview_icon = TextureRect.new()
	_mobile_preview_icon.custom_minimum_size = Vector2(52.0, 68.0)
	_mobile_preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mobile_preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_mobile_preview_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mobile_preview_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(_mobile_preview_icon)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 2)
	info_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(info_vb)

	_mobile_preview_title = Label.new()
	_mobile_preview_title.add_theme_font_override("font", FONT_HUD)
	_mobile_preview_title.add_theme_font_size_override("font_size", 13)
	_mobile_preview_title.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72))
	_mobile_preview_title.clip_text = true
	_mobile_preview_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vb.add_child(_mobile_preview_title)

	_mobile_preview_sub = Label.new()
	_mobile_preview_sub.add_theme_font_override("font", FONT_BODY)
	_mobile_preview_sub.add_theme_font_size_override("font_size", 11)
	_mobile_preview_sub.add_theme_color_override("font_color", Color(0.84, 0.88, 0.95))
	_mobile_preview_sub.clip_text = true
	_mobile_preview_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vb.add_child(_mobile_preview_sub)

	_mobile_preview_stats = Label.new()
	_mobile_preview_stats.add_theme_font_override("font", FONT_HUD)
	_mobile_preview_stats.add_theme_font_size_override("font_size", 11)
	_mobile_preview_stats.add_theme_color_override("font_color", Color(0.58, 1.0, 0.72))
	_mobile_preview_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vb.add_child(_mobile_preview_stats)

	_mobile_preview_skill = Label.new()
	_mobile_preview_skill.add_theme_font_override("font", FONT_BODY)
	_mobile_preview_skill.add_theme_font_size_override("font_size", 10)
	_mobile_preview_skill.add_theme_color_override("font_color", Color(1.0, 0.90, 0.65))
	_mobile_preview_skill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mobile_preview_skill.custom_minimum_size = Vector2(0.0, 26.0)
	_mobile_preview_skill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vb.add_child(_mobile_preview_skill)

	var track := Panel.new()
	track.custom_minimum_size = Vector2(0.0, 6.0)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t_sb := StyleBoxFlat.new()
	t_sb.bg_color = Color(0.10, 0.08, 0.07, 0.95)
	track.add_theme_stylebox_override("panel", t_sb)
	main_vb.add_child(track)

	_mobile_preview_charge = ColorRect.new()
	_mobile_preview_charge.position = Vector2.ZERO
	_mobile_preview_charge.size = Vector2(0.0, 6.0)
	_mobile_preview_charge.color = Color(1.0, 0.84, 0.28)
	_mobile_preview_charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(_mobile_preview_charge)

	_mobile_preview_hint = Label.new()
	_mobile_preview_hint.text = "Hold longer for full scroll  •  Double-tap card to Lock"
	_mobile_preview_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mobile_preview_hint.add_theme_font_override("font", FONT_BODY)
	_mobile_preview_hint.add_theme_font_size_override("font_size", 9)
	_mobile_preview_hint.add_theme_color_override("font_color", Color(0.82, 0.80, 0.74))
	_mobile_preview_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_vb.add_child(_mobile_preview_hint)


func _show_mobile_card_preview(card: CardData, node: Control, charge_ratio: float) -> void:
	if _mobile_card_preview == null or not is_instance_valid(_mobile_card_preview) or card == null or node == null:
		return
	_mobile_preview_icon.texture = _get_card_texture(card)
	_mobile_preview_title.text = "%s  %s" % [card.card_name.to_upper(), "[LOCKED]" if card.exclude_from_fusion else ""]
	var role_txt := "Wildcard" if card.is_joker else str(SUIT_INFO.get(card.suit, {}).get("role", "Warrior"))
	var stars := "★".repeat(mini(10, maxi(1, card.evolution_tier)))
	_mobile_preview_sub.text = "%s %s  •  %s  •  %s" % [card.get_rank_label(), card.get_suit_symbol(), role_txt, stars]
	var est := _estimate_card_base_stats(card)
	var rng := 105 if card.is_joker else (140 if card.suit == CardData.Suit.DIAMOND else (95 if card.suit == CardData.Suit.HEART else 44))
	_mobile_preview_stats.text = "HP %d  •  ATK %d  •  RNG %d" % [roundi(est.x), roundi(est.y), rng]
	_mobile_preview_skill.text = "%s: %s" % [BaseUnit.get_card_skill_name(card), BaseUnit.get_card_skill_description(card)]
	if _mobile_preview_charge != null and _mobile_preview_charge.get_parent() is Control:
		var track_w := (_mobile_preview_charge.get_parent() as Control).size.x
		var ratio := clampf(charge_ratio, 0.0, 1.0)
		_mobile_preview_charge.size = Vector2(maxf(0.0, track_w) * ratio, 6.0)
		_mobile_preview_charge.color = Color(0.42, 0.94, 1.0) if ratio >= 1.0 else Color(1.0, 0.84, 0.28)
	if _mobile_preview_hint != null:
		_mobile_preview_hint.text = "READY — Release for Full Scroll  •  Keep holding to read" if charge_ratio >= 1.0 else "Hold bar full -> release for Scroll  •  Release early to close"
	var vp_s := _vp_size()
	var card_center_x := node.global_position.x + node.size.x * 0.5
	var px := clampf(card_center_x - _mobile_card_preview.size.x * 0.5, 16.0, vp_s.x - _mobile_card_preview.size.x - 16.0)
	var py := clampf(node.global_position.y - _mobile_card_preview.size.y - 12.0, 56.0, vp_s.y - _mobile_card_preview.size.y - 20.0)
	_mobile_card_preview.position = Vector2(px, py)
	_mobile_card_preview.visible = true


func _hide_mobile_card_preview() -> void:
	_card_hold_preview_shown = false
	_card_hold_ready = false
	if _mobile_card_preview != null and is_instance_valid(_mobile_card_preview):
		_mobile_card_preview.visible = false


func _setup_cam_lock_pill() -> void:
	_cam_lock_pill = Button.new()
	_cam_lock_pill.visible = false
	_cam_lock_pill.z_index = 102
	_cam_lock_pill.focus_mode = Control.FOCUS_NONE
	_cam_lock_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_cam_lock_pill.clip_text = true
	_cam_lock_pill.custom_minimum_size = Vector2(228.0, 26.0)
	_cam_lock_pill.size = Vector2(228.0, 26.0)
	_cam_lock_pill.position = Vector2((_vp_size().x - 228.0) * 0.5, 124.0)
	_cam_lock_pill.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(0.11, 0.14, 0.22, 0.90), Color(0.45, 0.88, 1.0, 0.92), 1, 6))
	_cam_lock_pill.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.16, 0.22, 0.34, 0.95), Color(0.65, 0.96, 1.0, 1.0), 1, 6))
	_cam_lock_pill.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.09, 0.12, 0.18, 0.95), Color(0.45, 0.88, 1.0, 1.0), 1, 6))
	_cam_lock_pill.add_theme_font_override("font", FONT_HUD)
	_cam_lock_pill.add_theme_font_size_override("font_size", 10 if _is_mobile() else 9)
	_cam_lock_pill.add_theme_color_override("font_color", Color(0.75, 0.96, 1.0))
	_cam_lock_pill.pressed.connect(func():
		var cam := get_viewport().get_camera_2d()
		if cam != null and cam.has_method("unlock_follow"):
			cam.call("unlock_follow")
			GameConfig.haptic(12)
	)
	add_child(_cam_lock_pill)


func _connect_camera_signals() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != null and cam.has_signal("camera_follow_changed") and not cam.is_connected("camera_follow_changed", _on_camera_follow_changed):
		cam.connect("camera_follow_changed", _on_camera_follow_changed)


func _on_camera_follow_changed(unit: Node2D) -> void:
	if _cam_lock_pill == null or not is_instance_valid(_cam_lock_pill):
		return
	if unit == null or not is_instance_valid(unit):
		_cam_lock_pill.visible = false
		return
	var u_card: CardData = unit.get("card_data") as CardData
	var u_name := u_card.card_name.to_upper() if u_card != null else "UNIT"
	_cam_lock_pill.text = "CAM: %s  [UNLOCK]" % u_name
	_cam_lock_pill.position = Vector2((_vp_size().x - _cam_lock_pill.size.x) * 0.5, 124.0)
	_cam_lock_pill.visible = true


class _PixelCrownBadge extends Control:
	func _draw() -> void:
		var dark := Color(0.14, 0.08, 0.02, 1.0)
		var gold := Color(1.0, 0.84, 0.22, 1.0)
		var hi := Color(1.0, 0.96, 0.65, 1.0)
		var gem := Color(0.95, 0.22, 0.36, 1.0)
		draw_rect(Rect2(1.0, 4.0, 20.0, 9.0), dark)
		draw_rect(Rect2(1.0, 1.0, 4.0, 4.0), dark)
		draw_rect(Rect2(9.0, 0.0, 4.0, 5.0), dark)
		draw_rect(Rect2(17.0, 1.0, 4.0, 4.0), dark)
		draw_rect(Rect2(2.0, 5.0, 18.0, 7.0), gold)
		draw_rect(Rect2(2.0, 2.0, 2.0, 4.0), gold)
		draw_rect(Rect2(10.0, 1.0, 2.0, 5.0), hi)
		draw_rect(Rect2(18.0, 2.0, 2.0, 4.0), gold)
		draw_rect(Rect2(2.0, 10.0, 18.0, 2.0), Color(0.76, 0.50, 0.08, 1.0))
		draw_rect(Rect2(10.0, 7.0, 2.0, 2.0), gem)
		draw_rect(Rect2(5.0, 7.0, 2.0, 2.0), Color(0.28, 0.86, 1.0, 1.0))
		draw_rect(Rect2(15.0, 7.0, 2.0, 2.0), Color(0.28, 0.86, 1.0, 1.0))

func _is_passive_relic(relic_id: String) -> bool:
	return RelicCatalogScript.is_passive_relic(relic_id)


func _get_max_held_relics() -> int:
	return GameConfig.get_max_held_relics_for_active(active_passive_relic_ids)


func _get_max_active_passives() -> int:
	return GameConfig.get_max_active_passives_for_active(active_passive_relic_ids)


func _get_effective_active_relics() -> Array[String]:
	var out: Array[String] = []
	for rid in active_relic_ids:
		if not _is_passive_relic(rid) or active_passive_relic_ids.has(rid):
			if not out.has(rid):
				out.append(rid)
	return out


func _has_active_relic(relic_id: String) -> bool:
	if _is_passive_relic(relic_id):
		return active_relic_ids.has(relic_id) and active_passive_relic_ids.has(relic_id)
	return active_relic_ids.has(relic_id)


func _auto_activate_passive_if_room(rid: String, notify_if_full: bool = true) -> void:
	if not _is_passive_relic(rid) or not active_relic_ids.has(rid) or active_passive_relic_ids.has(rid):
		return
	var cap_now := _get_max_active_passives()
	if rid == GameConfig.RELIC_CAPACITY_RELIC_ID:
		cap_now += GameConfig.PASSIVE_CAPACITY_BONUS
	if active_passive_relic_ids.size() < cap_now:
		active_passive_relic_ids.append(rid)
	elif notify_if_full and is_inside_tree():
		FloatingText.spawn(self, Vector2(480.0, 220.0) + _center_off(), "PASSIVE CAP (%d/%d) — DEACTIVATE 1 FIRST!" % [active_passive_relic_ids.size(), cap_now], Color(1.0, 0.72, 0.34), true)


func _can_deactivate_passive_relic(rid: String) -> Dictionary:
	if rid == GameConfig.RELIC_CAPACITY_RELIC_ID:
		if active_relic_ids.size() > GameConfig.BASE_MAX_HELD_RELICS_PER_RUN:
			return {
				"ok": false,
				"reason": "HOLDING %d/%d — DISBAND FIRST" % [active_relic_ids.size(), GameConfig.BASE_MAX_HELD_RELICS_PER_RUN],
			}
		if (active_passive_relic_ids.size() - 1) > GameConfig.MAX_ACTIVE_PASSIVE_RELICS:
			return {
				"ok": false,
				"reason": "DEACTIVATE ANOTHER PASSIVE FIRST (%d/%d)" % [active_passive_relic_ids.size() - 1, GameConfig.MAX_ACTIVE_PASSIVE_RELICS],
			}
	return {"ok": true, "reason": ""}


func _toggle_passive_relic(rid: String) -> void:
	if not _is_passive_relic(rid) or not active_relic_ids.has(rid):
		return
	var anchor_slot := _relic_info_hover_slot
	if active_passive_relic_ids.has(rid):
		var chk := _can_deactivate_passive_relic(rid)
		if not bool(chk.get("ok", false)):
			AudioManager.play("ui_click", 0.04, -6.0)
			if is_inside_tree():
				FloatingText.spawn(self, Vector2(240.0, 220.0) + _cx_off(), str(chk.get("reason", "CANNOT DEACTIVATE")), Color(1.0, 0.52, 0.42), true)
			return
		active_passive_relic_ids.erase(rid)
		AudioManager.play("ui_click", 0.04, -5.0)
	else:
		var max_p := _get_max_active_passives()
		var cap_with_this := max_p + (GameConfig.PASSIVE_CAPACITY_BONUS if rid == GameConfig.RELIC_CAPACITY_RELIC_ID else 0)
		if active_passive_relic_ids.size() >= cap_with_this:
			AudioManager.play("ui_click", 0.04, -6.0)
			if is_inside_tree():
				FloatingText.spawn(self, Vector2(240.0, 220.0) + _cx_off(), "ONLY %d PASSIVE RELICS CAN BE ACTIVE! DEACTIVATE ONE FIRST." % max_p, Color(1.0, 0.56, 0.36), true)
			return
		active_passive_relic_ids.append(rid)
		AudioManager.play("magic_ui_1", 0.04, -4.0)
	_sync_active_relics_everywhere()
	_update_draw_button_text()
	_rebuild_hand_ui()
	if _relic_info_card != null and is_instance_valid(_relic_info_card) and _relic_info_card.visible and _relic_info_rid == rid:
		var matched_slot: Control = anchor_slot
		if (matched_slot == null or not is_instance_valid(matched_slot)) and _active_relic_bar != null:
			for ch in _active_relic_bar.get_children():
				if ch is Control and str(ch.get_meta("relic_id", "")) == rid:
					matched_slot = ch
					break
		_show_relic_info_card(rid, matched_slot)


func _is_normal_card_for_mirror(c: CardData) -> bool:
	return c != null and not c.is_joker and c.evolution_tier <= 1 and c.ascended_form == CardData.AscendedForm.NONE and c.highest_fusion_hand <= 0


func _has_normal_card_in_hand() -> bool:
	for c in hand:
		if _is_normal_card_for_mirror(c):
			return true
	return false


func _get_max_hand_size() -> int:
	return MAX_HAND_SIZE + (3 if _has_active_relic("arcane_deck_satchel") else 0)


func _get_total_draw_discount() -> float:
	var base_disc: float = float(board_manager.active_run_buffs.get("draw_discount", 0.0)) if board_manager != null else 0.0
	if _has_active_relic("seers_tactical_spyglass"):
		base_disc = clampf(base_disc + 0.25, 0.0, 0.60)
	if _has_active_relic(ShopPanelScript.SUN_JOKER_RELIC_ID):
		base_disc = clampf(base_disc + 0.15, 0.0, 0.60)
	return base_disc


func _sync_active_relics_everywhere() -> void:
	if board_manager != null and board_manager.has_method("set_active_relics"):
		board_manager.set_active_relics(_get_effective_active_relics())
		if board_manager.has_method("set_drl_policy_level") and shop_panel != null:
			var drl_lvl := int(shop_panel.get("drl_relic_level")) if _has_active_relic(ShopPanelScript.DRL_CODEX_RELIC_ID) else 0
			board_manager.set_drl_policy_level(drl_lvl)
	if shop_panel != null:
		for rid in active_relic_ids:
			if not shop_panel.owned_relic_ids.has(rid):
				shop_panel.owned_relic_ids.append(rid)
		if shop_panel.has_method("set_max_held_relics"):
			shop_panel.call("set_max_held_relics", _get_max_held_relics())
		shop_panel.sync_owned_state()
	_refresh_active_relic_hud()


func _on_shop_relic_purchased(relic_id: String) -> void:
	if relic_id == "" or active_relic_ids.has(relic_id):
		return
	if active_relic_ids.size() >= _get_max_held_relics():
		return
	active_relic_ids.append(relic_id)
	_auto_activate_passive_if_room(relic_id, true)
	if relic_id == ShopPanelScript.SUN_JOKER_RELIC_ID and not _sun_joker_claimed:
		var msg := "SUN JOKER READY — CLICK RELIC TO CLAIM!" if hand.size() < _get_max_hand_size() else "SUN JOKER ACQUIRED — FREE HAND SPACE TO ACTIVATE!"
		FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), msg, UITheme.GOLD_TEXT, true)
	_sync_active_relics_everywhere()
	_update_draw_button_text()


func _on_wave_spawner_relic_dropped(relic_data: Dictionary, _enemy_type: int, drop_pos: Vector2) -> void:
	if relic_data.is_empty():
		return
	var rid := str(relic_data.get("id", ""))
	if rid == "":
		return
	for existing in pending_relic_drops:
		if str(existing.get("id", "")) == rid:
			return
	pending_relic_drops.append(relic_data.duplicate(true))
	var rname := str(relic_data.get("name", "Relic"))
	FloatingText.spawn(get_tree().current_scene, drop_pos + Vector2(0.0, -24.0), "RELIC DROP: %s!" % rname.to_upper(), UITheme.GOLD_TEXT, true)


func _on_phoenix_ash_reborn(card: CardData, world_pos: Vector2) -> void:
	if card == null:
		return
	if hand.size() < _get_max_hand_size():
		hand.append(card)
		_update_draw_button_text()
		_rebuild_hand_ui()
		FloatingText.spawn(get_tree().current_scene, world_pos, "REBORN TO HAND! +SHIELD", Color(1.0, 0.72, 0.28), true)
	else:
		deck.append(card)
		FloatingText.spawn(get_tree().current_scene, world_pos, "REBORN TO TOP OF DECK!", Color(1.0, 0.72, 0.28), true)


func _finalize_run_relic_consumption() -> void:
	if _run_ended_and_consumed:
		return
	_run_ended_and_consumed = true
	active_relic_ids.clear()
	active_passive_relic_ids.clear()
	if board_manager != null and board_manager.has_method("set_active_relics"):
		board_manager.set_active_relics([])
	GameConfig.consume_prepared_relics_for_new_run()
	GameConfig.take_pending_new_run_relics()
	_refresh_active_relic_hud()


func _roll_guaranteed_victory_boss_drop() -> Dictionary:
	var exclude_ids: Array[String] = []
	for rid in GameConfig.get_vault_relics():
		exclude_ids.append(rid)
	for rid in GameConfig.get_prepared_relics():
		if not exclude_ids.has(rid):
			exclude_ids.append(rid)
	return RelicCatalogScript.roll_drop_for_enemy(BaseEnemy.EnemyType.BOSS_OVERLORD, exclude_ids)


func _setup_active_relic_hud_bar() -> void:
	if _active_relic_panel != null and is_instance_valid(_active_relic_panel):
		return
	var is_mob := _is_mobile()
	_active_relic_toggle_btn = Button.new()
	_active_relic_toggle_btn.name = "LeftRelicToggleButton"
	_active_relic_toggle_btn.z_index = 101
	_active_relic_toggle_btn.text = ""
	_active_relic_toggle_btn.visible = false
	_active_relic_toggle_btn.size = Vector2(68.0, 24.0) if is_mob else Vector2(56.0, 20.0)
	_active_relic_toggle_btn.custom_minimum_size = _active_relic_toggle_btn.size
	_active_relic_toggle_btn.focus_mode = Control.FOCUS_NONE
	_active_relic_toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_active_relic_toggle_btn.theme = GameConfig.get_tooltip_theme()
	_active_relic_toggle_btn.add_theme_stylebox_override("normal", UITheme.make_box_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 4))
	_active_relic_toggle_btn.add_theme_stylebox_override("hover", UITheme.make_box_sb(UITheme.OAK_HOVER, UITheme.GOLD_BORDER_BRIGHT, 1, 4))
	_active_relic_toggle_btn.add_theme_stylebox_override("pressed", UITheme.make_box_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_BRIGHT, 1, 4))
	_active_relic_toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_active_relic_toggle_btn.pressed.connect(_toggle_active_relic_panel)
	add_child(_active_relic_toggle_btn)

	var tog_hb := HBoxContainer.new()
	tog_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	tog_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	tog_hb.add_theme_constant_override("separation", 3)
	tog_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_relic_toggle_btn.add_child(tog_hb)

	var tog_ico := TextureRect.new()
	tog_ico.texture = UITheme.TEX_ICON_RELIC_SATCHEL
	tog_ico.custom_minimum_size = Vector2(15.0, 15.0) if is_mob else Vector2(13.0, 13.0)
	tog_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tog_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tog_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tog_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tog_hb.add_child(tog_ico)

	_active_relic_toggle_lbl = Label.new()
	_active_relic_toggle_lbl.text = "0/%d ▾" % GameConfig.BASE_MAX_HELD_RELICS_PER_RUN
	_active_relic_toggle_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_active_relic_toggle_lbl.add_theme_font_override("font", FONT_HUD)
	_active_relic_toggle_lbl.add_theme_font_size_override("font_size", 7 if is_mob else 6)
	_active_relic_toggle_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_active_relic_toggle_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tog_hb.add_child(_active_relic_toggle_lbl)

	_active_relic_panel = PanelContainer.new()
	_active_relic_panel.name = "LeftActiveRelicPanel"
	_active_relic_panel.z_index = 100
	_active_relic_panel.visible = false
	_active_relic_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_active_relic_panel.add_theme_stylebox_override("panel", UITheme.make_relic_strip_sb())
	add_child(_active_relic_panel)

	var outer_vb := VBoxContainer.new()
	outer_vb.add_theme_constant_override("separation", 4)
	outer_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_relic_panel.add_child(outer_vb)

	var hdr := Label.new()
	hdr.text = "RELICS 0/%d" % GameConfig.BASE_MAX_HELD_RELICS_PER_RUN
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_override("font", FONT_HUD)
	hdr.add_theme_font_size_override("font_size", 7 if _is_mobile() else 6)
	hdr.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_relic_hdr = hdr
	outer_vb.add_child(hdr)

	var p_hdr := Label.new()
	p_hdr.text = "PASSIVE 0/%d" % GameConfig.MAX_ACTIVE_PASSIVE_RELICS
	p_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_hdr.add_theme_font_override("font", FONT_HUD)
	p_hdr.add_theme_font_size_override("font_size", 6 if _is_mobile() else 5)
	p_hdr.add_theme_color_override("font_color", Color(0.62, 0.94, 0.72))
	p_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_active_passive_hdr = p_hdr
	outer_vb.add_child(p_hdr)

	_active_relic_bar = GridContainer.new()
	_active_relic_bar.columns = 1
	_active_relic_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_active_relic_bar.add_theme_constant_override("h_separation", 4)
	_active_relic_bar.add_theme_constant_override("v_separation", 4)
	outer_vb.add_child(_active_relic_bar)

	_relic_info_card = PanelContainer.new()
	_relic_info_card.name = "RelicHoverInfoCard"
	_relic_info_card.z_index = 145
	_relic_info_card.visible = false
	_relic_info_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_relic_info_card.custom_minimum_size = Vector2(216.0 if _is_mobile() else 196.0, 0.0)
	_relic_info_card.add_theme_stylebox_override("panel", UITheme.make_relic_card_sb())
	add_child(_relic_info_card)

	_spyglass_btn = Button.new()
	_spyglass_btn.visible = false
	_spyglass_btn.pressed.connect(_open_spyglass_modal)
	add_child(_spyglass_btn)

	_mulligan_btn = Button.new()
	_mulligan_btn.visible = false
	_mulligan_btn.pressed.connect(_open_mulligan_modal)
	add_child(_mulligan_btn)

	_layout_active_relic_panel()
	_refresh_active_relic_hud()


func _layout_active_relic_panel() -> void:
	var is_mob := _is_mobile()
	var left_x := 8.0 if is_mob else 6.0
	var base_y := (shop_button.position.y + shop_button.size.y + 6.0) if (shop_button != null and is_instance_valid(shop_button)) else (207.0 if is_mob else 205.0)
	if _active_relic_toggle_btn != null and is_instance_valid(_active_relic_toggle_btn):
		_active_relic_toggle_btn.position = Vector2(left_x, base_y)
		base_y += _active_relic_toggle_btn.size.y + 4.0
	if _active_relic_panel == null or not is_instance_valid(_active_relic_panel):
		return
	_active_relic_panel.position = Vector2(left_x, base_y)
	_reposition_relic_info_card()


func _toggle_active_relic_panel() -> void:
	AudioManager.play("ui_click", 0.04, -5.0)
	_relic_panel_collapsed = not _relic_panel_collapsed
	if _relic_panel_collapsed:
		_hide_relic_info_card()
	_update_active_relic_toggle_ui()
	_layout_active_relic_panel()


func _update_active_relic_toggle_ui() -> void:
	var has_relics := _active_relic_shown_count > 0
	if _active_relic_toggle_btn != null and is_instance_valid(_active_relic_toggle_btn):
		_active_relic_toggle_btn.visible = has_relics
		_active_relic_toggle_btn.tooltip_text = "Show Relic Display" if _relic_panel_collapsed else "Hide Relic Display"
	if _active_relic_toggle_lbl != null and is_instance_valid(_active_relic_toggle_lbl):
		_active_relic_toggle_lbl.text = "%d/%d %s" % [_active_relic_shown_count, _get_max_held_relics(), "▶" if _relic_panel_collapsed else "▾"]
	if _active_relic_panel != null and is_instance_valid(_active_relic_panel):
		_active_relic_panel.visible = has_relics and not _relic_panel_collapsed


func _get_relic_display_info(rid: String) -> Dictionary:
	if rid == ShopPanelScript.SUN_JOKER_RELIC_ID:
		return {
			"name": "Sun Joker",
			"faction": "Wildcard",
			"rarity": "LEGENDARY",
			"desc": "Active (1x/run, requires open hand slot): Adds a radiant Sun Joker wildcard to your hand + +15% Draw Gold discount for the run.",
		}
	if rid == ShopPanelScript.DRL_CODEX_RELIC_ID:
		var lv := int(shop_panel.get("drl_relic_level")) if shop_panel != null else 1
		var var_name := str(shop_panel.call("get_drl_policy_variant")).to_upper() if (shop_panel != null and shop_panel.has_method("get_drl_policy_variant")) else "400K"
		return {
			"name": "Tactician's War Codex Lv.%d" % maxi(1, lv),
			"faction": "AI Doctrine",
			"rarity": "EPIC",
			"desc": "Hero AI policy: %s. Caution: higher AI levels change positioning and may behave unpredictably." % var_name,
		}
	return RelicCatalogScript.get_relic(rid)


func _show_relic_info_card(rid: String, anchor_slot: Control) -> void:
	if _relic_info_card == null or not is_instance_valid(_relic_info_card):
		return
	var info := _get_relic_display_info(rid)
	if info.is_empty():
		return
	_relic_info_rid = rid
	_relic_info_hover_slot = anchor_slot
	for ch in _relic_info_card.get_children():
		_relic_info_card.remove_child(ch)
		ch.queue_free()

	var is_mob := _is_mobile()
	var is_sun := rid == ShopPanelScript.SUN_JOKER_RELIC_ID
	var r_col := RelicCatalogScript.get_rarity_color(str(info.get("rarity", "RARE")))
	_relic_info_card.add_theme_stylebox_override("panel", UITheme.make_relic_card_sb())

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	_relic_info_card.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	vb.add_child(top)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(30.0, 30.0)
	ico_wrap.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.05, 0.03, 0.02, 0.96), r_col, 2, 4, 2))
	top.add_child(ico_wrap)

	var ico_glow := TextureRect.new()
	ico_glow.texture = UITheme.make_radial_glow_texture(64)
	ico_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico_glow.stretch_mode = TextureRect.STRETCH_SCALE
	ico_glow.modulate = Color(r_col.r, r_col.g, r_col.b, 0.72)
	ico_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ico_gmat := CanvasItemMaterial.new()
	ico_gmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ico_glow.material = ico_gmat
	ico_wrap.add_child(ico_glow)

	var ico := TextureRect.new()
	ico.custom_minimum_size = Vector2(24.0, 24.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.texture = ShopPanelScript.load_relic_icon_texture("card:joker_sun") if is_sun else (ShopPanelScript.load_relic_icon_texture("drl_war_grimoire.png") if rid == ShopPanelScript.DRL_CODEX_RELIC_ID else RelicCatalogScript.load_icon(rid))
	ico_wrap.add_child(ico)

	var title_vb := VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 1)
	top.add_child(title_vb)

	var nm := Label.new()
	nm.text = str(info.get("name", rid)).to_upper()
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.add_theme_font_override("font", FONT_HUD)
	nm.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	nm.add_theme_color_override("font_color", r_col)
	title_vb.add_child(nm)

	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 4)
	title_vb.add_child(meta_row)

	var rarity_lbl := Label.new()
	rarity_lbl.text = str(info.get("rarity", "RARE")).to_upper()
	rarity_lbl.add_theme_font_override("font", FONT_HUD)
	rarity_lbl.add_theme_font_size_override("font_size", 7 if is_mob else 6)
	rarity_lbl.add_theme_color_override("font_color", r_col.lightened(0.15))
	rarity_lbl.add_theme_stylebox_override("normal", UITheme.make_box_sb(Color(r_col.r * 0.22, r_col.g * 0.22, r_col.b * 0.22, 0.94), r_col, 1, 3, 2))
	meta_row.add_child(rarity_lbl)

	var tag := Label.new()
	var is_p := _is_passive_relic(rid)
	var state_tag := ("PASSIVE · ON" if active_passive_relic_ids.has(rid) else "PASSIVE · OFF") if is_p else "ACTIVE USE"
	tag.text = state_tag
	tag.add_theme_font_override("font", FONT_BODY)
	tag.add_theme_font_size_override("font_size", 8 if is_mob else 7)
	tag.add_theme_color_override("font_color", UITheme.GREEN_TEXT if (is_p and active_passive_relic_ids.has(rid)) else (Color(0.75, 0.72, 0.68) if is_p else UITheme.GOLD_TEXT))
	meta_row.add_child(tag)

	var desc := Label.new()
	desc.text = str(info.get("desc", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(188.0 if is_mob else 172.0, 0.0)
	desc.add_theme_font_override("font", FONT_BODY)
	desc.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	desc.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	vb.add_child(desc)

	var act_btn := _make_relic_action_button(rid)
	if act_btn != null:
		vb.add_child(act_btn)

	var disband_btn := Button.new()
	disband_btn.text = "DISBAND RELIC"
	disband_btn.custom_minimum_size = Vector2(0.0, 22.0)
	disband_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_compact_button(disband_btn, 7, false, Color(1.0, 0.56, 0.48))
	var disband_rid := rid
	disband_btn.pressed.connect(func(): _disband_active_relic(disband_rid))
	vb.add_child(disband_btn)

	_relic_info_card.visible = true
	_relic_info_card.reset_size()
	_reposition_relic_info_card()


func _disband_active_relic(rid: String) -> void:
	if rid == "" or not active_relic_ids.has(rid):
		return
	if rid == GameConfig.RELIC_CAPACITY_RELIC_ID and (active_relic_ids.size() - 1) > GameConfig.BASE_MAX_HELD_RELICS_PER_RUN:
		AudioManager.play("ui_click", 0.04, -6.0)
		if is_inside_tree():
			FloatingText.spawn(self, Vector2(220.0, 220.0) + _cx_off(), "DISBAND ANOTHER RELIC FIRST (HOLDING %d/%d)" % [active_relic_ids.size() - 1, GameConfig.BASE_MAX_HELD_RELICS_PER_RUN], Color(1.0, 0.56, 0.42), true)
		return
	var info := _get_relic_display_info(rid)
	var rname := str(info.get("name", rid)).to_upper()
	active_relic_ids.erase(rid)
	active_passive_relic_ids.erase(rid)
	if shop_panel != null and shop_panel.has_method("remove_owned_relic"):
		shop_panel.call("remove_owned_relic", rid)
	if rid == ShopPanelScript.DRL_CODEX_RELIC_ID and board_manager != null and board_manager.has_method("set_drl_policy_level"):
		board_manager.set_drl_policy_level(0)
	_hide_relic_info_card()
	_sync_active_relics_everywhere()
	_update_draw_button_text()
	_rebuild_hand_ui()
	AudioManager.play("ui_click", 0.05, -4.0)
	if is_inside_tree():
		FloatingText.spawn(self, Vector2(220.0, 220.0) + _cx_off(), "DISBANDED %s" % rname, Color(1.0, 0.56, 0.42), true)


func _reposition_relic_info_card() -> void:
	if _relic_info_card == null or not is_instance_valid(_relic_info_card) or not _relic_info_card.visible:
		return
	var vp := _vp_size()
	var card_sz := _relic_info_card.size
	var x := (_active_relic_panel.position.x + _active_relic_panel.size.x + 8.0) if (_active_relic_panel != null and is_instance_valid(_active_relic_panel)) else 64.0
	var y := _relic_info_hover_slot.global_position.y if (_relic_info_hover_slot != null and is_instance_valid(_relic_info_hover_slot)) else (_active_relic_panel.position.y if _active_relic_panel != null else 210.0)
	_relic_info_card.position = Vector2(clampf(x, 12.0, vp.x - card_sz.x - 12.0), clampf(y, 70.0, vp.y - card_sz.y - 16.0))


func _hide_relic_info_card() -> void:
	_relic_info_rid = ""
	_relic_info_hover_slot = null
	if _relic_info_card != null and is_instance_valid(_relic_info_card):
		_relic_info_card.visible = false


func _make_relic_action_button(rid: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0.0, 24.0)
	btn.focus_mode = Control.FOCUS_NONE
	if rid == "seers_tactical_spyglass":
		if is_prep_phase and not _spyglass_used_this_wave and not deck.is_empty() and hand.size() < _get_max_hand_size():
			btn.text = "USE SPYGLASS"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _open_spyglass_modal())
		else:
			btn.text = "USED THIS WAVE" if _spyglass_used_this_wave else ("HAND FULL" if hand.size() >= _get_max_hand_size() else ("PREP ONLY" if not is_prep_phase else "DECK EMPTY"))
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == "twinsoul_mirror_prism":
		if is_prep_phase and not _mirror_used and _has_normal_card_in_hand() and hand.size() < _get_max_hand_size():
			btn.text = "CLONE NORMAL CARD"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _open_mirror_copy_modal())
		else:
			btn.text = "ALREADY USED" if _mirror_used else ("HAND FULL" if hand.size() >= _get_max_hand_size() else ("PREP ONLY" if not is_prep_phase else ("NO NORMAL CARDS" if not hand.is_empty() else "NO CARDS")))
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == "sacred_bastion_chalice":
		if _bastion_chalice_charges > 0 and _can_heal_defended_structure():
			btn.text = "HEAL CASTLE (%d LEFT)" % _bastion_chalice_charges
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _trigger_bastion_chalice())
		else:
			btn.text = "NO CHARGES LEFT" if _bastion_chalice_charges <= 0 else "CASTLE FULL HP"
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == "bastion_lion_aegis":
		if not is_prep_phase:
			btn.text = "ACTIVATE SHIELD (1X)"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _trigger_bastion_aegis())
		else:
			btn.text = "COMBAT ONLY"
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == "chronos_sandglass":
		if not is_prep_phase and not _chronos_used_this_wave:
			btn.text = "FREEZE ENEMIES"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _trigger_chronos_sandglass())
		else:
			btn.text = "USED THIS WAVE" if _chronos_used_this_wave else "COMBAT ONLY"
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == "judgement_cataclysm_seal":
		if not is_prep_phase and not _cataclysm_seal_used:
			btn.text = "PURGE WAVE"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _trigger_cataclysm_seal())
		else:
			btn.text = "ALREADY USED" if _cataclysm_seal_used else "COMBAT ONLY"
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif rid == ShopPanelScript.SUN_JOKER_RELIC_ID:
		if not _sun_joker_claimed and hand.size() < _get_max_hand_size():
			btn.text = "ACTIVATE (GET JOKER)"
			UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
			btn.pressed.connect(func(): _hide_relic_info_card(); _trigger_sun_joker_claim())
		else:
			btn.text = "ALREADY CLAIMED" if _sun_joker_claimed else "HAND FULL"
			btn.disabled = true
			UITheme.style_compact_button(btn, 7, false)
		return btn
	elif _is_passive_relic(rid):
		var is_active_p := active_passive_relic_ids.has(rid)
		var target_rid := rid
		var max_p := _get_max_active_passives()
		var cap_with_this := max_p + (GameConfig.PASSIVE_CAPACITY_BONUS if rid == GameConfig.RELIC_CAPACITY_RELIC_ID else 0)
		if is_active_p:
			var deact_chk := _can_deactivate_passive_relic(rid)
			if bool(deact_chk.get("ok", true)):
				btn.text = "DEACTIVATE (%d/%d)" % [active_passive_relic_ids.size(), max_p]
				UITheme.style_compact_button(btn, 7, false, Color(1.0, 0.80, 0.42))
				btn.pressed.connect(func(): _toggle_passive_relic(target_rid))
			else:
				btn.text = str(deact_chk.get("reason", "LOCKED"))
				btn.disabled = true
				UITheme.style_compact_button(btn, 7, false)
		else:
			if active_passive_relic_ids.size() >= cap_with_this:
				btn.text = "DEACTIVATE 1 FIRST (%d/%d)" % [active_passive_relic_ids.size(), max_p]
				btn.disabled = true
				UITheme.style_compact_button(btn, 7, false)
			else:
				btn.text = "ACTIVATE (%d/%d)" % [active_passive_relic_ids.size(), max_p]
				UITheme.style_compact_button(btn, 8, true, Color(0.85, 1.0, 0.85))
				btn.pressed.connect(func(): _toggle_passive_relic(target_rid))
		return btn
	btn.queue_free()
	return null


func _is_relic_usable_now(rid: String) -> bool:
	if rid == "sacred_bastion_chalice":
		return _bastion_chalice_charges > 0 and _can_heal_defended_structure()
	if rid == ShopPanelScript.SUN_JOKER_RELIC_ID:
		return not _sun_joker_claimed and hand.size() < _get_max_hand_size()
	if is_prep_phase:
		if rid == "seers_tactical_spyglass":
			return not _spyglass_used_this_wave and not deck.is_empty() and hand.size() < _get_max_hand_size()
		if rid == "twinsoul_mirror_prism":
			return not _mirror_used and _has_normal_card_in_hand() and hand.size() < _get_max_hand_size()
	else:
		if rid == "bastion_lion_aegis":
			return true
		if rid == "chronos_sandglass":
			return not _chronos_used_this_wave
		if rid == "judgement_cataclysm_seal":
			return not _cataclysm_seal_used
	return false


func _refresh_active_relic_hud() -> void:
	if _active_relic_panel == null or not is_instance_valid(_active_relic_panel) or _active_relic_bar == null:
		return
	_active_relic_bar.columns = 2 if active_relic_ids.size() > 4 else 1
	for ch in _active_relic_bar.get_children():
		_active_relic_bar.remove_child(ch)
		ch.queue_free()
	var shown := 0
	var is_mob := _is_mobile()
	var slot_sz := 34.0 if is_mob else 28.0
	var ico_sz := 24.0 if is_mob else 20.0
	for rid in active_relic_ids:
		var info := _get_relic_display_info(rid)
		if info.is_empty():
			continue
		shown += 1
		var is_sun := rid == ShopPanelScript.SUN_JOKER_RELIC_ID
		var r_col := RelicCatalogScript.get_rarity_color(str(info.get("rarity", "RARE")))
		var is_passive := _is_passive_relic(rid)
		var passive_on := is_passive and active_passive_relic_ids.has(rid)
		var usable := _is_relic_usable_now(rid)

		var slot := Button.new()
		slot.text = ""
		slot.custom_minimum_size = Vector2(slot_sz, slot_sz)
		slot.size = Vector2(slot_sz, slot_sz)
		slot.pivot_offset = Vector2(slot_sz * 0.5, slot_sz * 0.5)
		slot.focus_mode = Control.FOCUS_NONE
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.set_meta("relic_id", rid)
		var is_off := is_passive and not passive_on
		var border_col := Color(r_col.r * 0.72, r_col.g * 0.72, r_col.b * 0.72, 0.90) if is_off else r_col
		var bg_col := Color(0.05, 0.04, 0.04, 0.90) if is_off else Color(0.08, 0.055, 0.035, 0.96)
		var hi_border := r_col.lightened(0.25)
		slot.add_theme_stylebox_override("normal", UITheme.make_box_sb(bg_col, border_col, 1 if is_off else 2, 4))
		slot.add_theme_stylebox_override("hover", UITheme.make_box_sb(Color(0.16, 0.11, 0.07, 0.98), hi_border, 2, 4))
		slot.add_theme_stylebox_override("pressed", UITheme.make_box_sb(Color(0.12, 0.08, 0.05, 0.98), hi_border, 2, 4))
		slot.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var icon := TextureRect.new()
		icon.position = Vector2((slot_sz - ico_sz) * 0.5, (slot_sz - ico_sz) * 0.5)
		icon.size = Vector2(ico_sz, ico_sz)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture = ShopPanelScript.load_relic_icon_texture("card:joker_sun") if is_sun else (ShopPanelScript.load_relic_icon_texture("drl_war_grimoire.png") if rid == ShopPanelScript.DRL_CODEX_RELIC_ID else RelicCatalogScript.load_icon(rid))
		icon.modulate = Color(0.45, 0.45, 0.50, 0.72) if (is_passive and not passive_on) else Color.WHITE
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)

		if usable or passive_on:
			var pip := ColorRect.new()
			pip.position = Vector2(slot_sz - 8.0, 2.0)
			pip.size = Vector2(5.0, 5.0)
			pip.color = Color(0.42, 1.0, 0.52)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(pip)
		elif is_passive and not passive_on:
			var off_lbl := Label.new()
			off_lbl.text = "OFF"
			off_lbl.position = Vector2(1.0, slot_sz - 10.0)
			off_lbl.size = Vector2(slot_sz - 2.0, 9.0)
			off_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			off_lbl.add_theme_font_override("font", FONT_HUD)
			off_lbl.add_theme_font_size_override("font_size", 5)
			off_lbl.add_theme_color_override("font_color", Color(0.85, 0.56, 0.46))
			off_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.02))
			off_lbl.add_theme_constant_override("outline_size", 2)
			off_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(off_lbl)

		var rid_copy: String = rid
		var slot_ref := slot
		slot.pressed.connect(func():
			AudioManager.play("ui_click", 0.04, -5.0)
			if _relic_info_card != null and _relic_info_card.visible and _relic_info_rid == rid_copy:
				_hide_relic_info_card()
			else:
				_show_relic_info_card(rid_copy, slot_ref)
		)
		_active_relic_bar.add_child(slot)

	if _spyglass_btn != null:
		_spyglass_btn.visible = false
		_spyglass_btn.disabled = _spyglass_used_this_wave
	if _mulligan_btn != null:
		_mulligan_btn.visible = false
		_mulligan_btn.disabled = _mulligan_used_this_wave

	_active_relic_shown_count = shown
	_update_active_relic_toggle_ui()
	if _active_relic_hdr != null and is_instance_valid(_active_relic_hdr):
		_active_relic_hdr.text = "RELICS %d/%d" % [shown, _get_max_held_relics()]
	if _active_passive_hdr != null and is_instance_valid(_active_passive_hdr):
		_active_passive_hdr.text = "PASSIVE %d/%d" % [active_passive_relic_ids.size(), _get_max_active_passives()]
	if shown == 0 or _relic_panel_collapsed:
		_hide_relic_info_card()
	elif _relic_info_card != null and _relic_info_card.visible and _relic_info_rid != "":
		if not active_relic_ids.has(_relic_info_rid):
			_hide_relic_info_card()
	_layout_active_relic_panel()


const TUTORIAL_STEPS := [
	{
		"target": "draw",
		"title": "1. GOLD & DECK PILE",
		"body": "Spend GOLD on the wooden Deck Pile to draw hero cards into your hand. Each new wave raises the base draw price slightly to keep the economy balanced!",
	},
	{
		"target": "hand",
		"title": "2. DEPLOY YOUR HEROES",
		"body": "Drag a card onto the glowing blue Gate Arc to summon a Hero (or tap a card, then tap the arc on mobile). Keep heroes near active gates shown by red enemy path trails & flags!",
	},
	{
		"target": "merge",
		"title": "3. POKER COMBOS & MERGE",
		"body": "Form Poker hands (Pair, Straight, Flush, or Myth hands) with your hand! Glowing cards are combo-ready: click MERGE (or hold MERGE to chain) to fuse them stronger, or double-tap/hold to LOCK a card.",
	},
	{
		"target": "arena",
		"title": "4. COMMAND HEROES & GATES",
		"body": "Click any deployed Hero (or hold & drag a selection box) to open the Tactics Scroll: switch Attack / Defense, Order where they march, or Follow Camera. Double-click / long-hold inspects stats!",
	},
	{
		"target": "bookmarks",
		"title": "5. SHOP, RELICS & CODEX",
		"body": "Open SHOP (left bookmark) to buy powerful Relics & AI Doctrines. Your active Relics stack neatly below SHOP (hover or tap icons to inspect/use). Check CODEX, COMBO & RANKS on the right!",
	},
	{
		"target": "start",
		"title": "6. START WAVE & DEFEND",
		"body": "Press the glowing START WAVE orb when ready! Use << 1x >> to adjust battle speed. Each cleared wave grants bonus Gold and heals your Royal Castle slightly!",
	},
]


func _setup_arena_tutorial() -> void:
	if _tutorial_root != null and is_instance_valid(_tutorial_root):
		return
	_tutorial_root = Control.new()
	_tutorial_root.name = "ArenaTutorialLayer"
	_tutorial_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tutorial_root.z_index = 185
	_tutorial_root.visible = false
	add_child(_tutorial_root)

	_tutorial_backdrop = ColorRect.new()
	_tutorial_backdrop.name = "TutorialSpotlightDim"
	_tutorial_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tutorial_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_tutorial_backdrop.color = Color.WHITE
	var spot_shader := Shader.new()
	spot_shader.code = """
shader_type canvas_item;
uniform vec4 hole_rect = vec4(0.0, 0.0, 120.0, 80.0);
uniform float hole_radius = 10.0;
uniform vec2 viewport_size = vec2(960.0, 540.0);
uniform vec4 dim_color = vec4(0.015, 0.01, 0.025, 0.74);

void fragment() {
	vec2 p = UV * viewport_size;
	vec2 center = hole_rect.xy + hole_rect.zw * 0.5;
	vec2 half_ext = max(hole_rect.zw * 0.5 - vec2(hole_radius), vec2(1.0));
	vec2 d = abs(p - center) - half_ext;
	float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0) - hole_radius;
	float mask = smoothstep(-1.5, 1.5, sdf);
	COLOR = vec4(dim_color.rgb, dim_color.a * mask);
}
"""
	var spot_mat := ShaderMaterial.new()
	spot_mat.shader = spot_shader
	_tutorial_backdrop.material = spot_mat
	_tutorial_root.add_child(_tutorial_backdrop)

	_tutorial_ring = Panel.new()
	_tutorial_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color(1.0, 0.85, 0.25, 0.08)
	r_sb.border_color = Color(1.0, 0.88, 0.30, 0.96)
	r_sb.set_border_width_all(3)
	r_sb.set_corner_radius_all(8)
	_tutorial_ring.add_theme_stylebox_override("panel", r_sb)
	_tutorial_root.add_child(_tutorial_ring)

	var is_mob := _is_mobile()
	_tutorial_panel = PanelContainer.new()
	_tutorial_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_tutorial_panel.size = Vector2(430.0 if is_mob else 390.0, 0.0)
	_tutorial_panel.add_theme_stylebox_override("panel", UITheme.make_tutorial_frame_sb())
	_tutorial_root.add_child(_tutorial_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_tutorial_panel.add_child(vb)

	var top_hb := HBoxContainer.new()
	vb.add_child(top_hb)

	_tutorial_step_lbl = Label.new()
	_tutorial_step_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tutorial_step_lbl.add_theme_font_override("font", FONT_HUD)
	_tutorial_step_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 8)
	_tutorial_step_lbl.add_theme_color_override("font_color", UITheme.SUBTLE_TEXT)
	top_hb.add_child(_tutorial_step_lbl)

	var skip_btn := Button.new()
	skip_btn.text = "SKIP"
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.custom_minimum_size = Vector2(64.0 if is_mob else 54.0, 24.0 if is_mob else 20.0)
	UITheme.style_compact_button(skip_btn, 9 if is_mob else 7, false)
	skip_btn.pressed.connect(_skip_arena_tutorial)
	top_hb.add_child(skip_btn)

	_tutorial_title_lbl = Label.new()
	_tutorial_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_title_lbl.add_theme_font_override("font", FONT_HUD)
	_tutorial_title_lbl.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	_tutorial_title_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	vb.add_child(_tutorial_title_lbl)

	_tutorial_body_lbl = Label.new()
	_tutorial_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_body_lbl.custom_minimum_size = Vector2(396.0 if is_mob else 356.0, 0.0)
	_tutorial_body_lbl.add_theme_font_override("font", FONT_BODY)
	_tutorial_body_lbl.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	_tutorial_body_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	vb.add_child(_tutorial_body_lbl)

	_tutorial_next_btn = Button.new()
	_tutorial_next_btn.text = "NEXT >"
	_tutorial_next_btn.focus_mode = Control.FOCUS_NONE
	_tutorial_next_btn.custom_minimum_size = Vector2(0.0, 30.0 if is_mob else 26.0)
	UITheme.style_compact_button(_tutorial_next_btn, 10 if is_mob else 8, true)
	_tutorial_next_btn.pressed.connect(_advance_arena_tutorial)
	vb.add_child(_tutorial_next_btn)


func _schedule_arena_tutorial_start() -> void:
	if not is_inside_tree():
		return
	get_tree().create_timer(1.15, true, false, true).timeout.connect(func():
		if is_instance_valid(self) and is_prep_phase and not GameConfig.arena_tutorial_done:
			start_arena_tutorial()
	, CONNECT_ONE_SHOT)


func start_arena_tutorial() -> void:
	if _tutorial_root == null or not is_instance_valid(_tutorial_root):
		_setup_arena_tutorial()
	_tutorial_idx = 0
	_tutorial_root.visible = true
	_show_tutorial_step(0)


func _advance_arena_tutorial() -> void:
	AudioManager.play("ui_click", 0.04, -5.0)
	_tutorial_idx += 1
	if _tutorial_idx >= TUTORIAL_STEPS.size():
		_finish_arena_tutorial()
		return
	_show_tutorial_step(_tutorial_idx)


func _skip_arena_tutorial() -> void:
	AudioManager.play("ui_click", 0.04, -6.0)
	_finish_arena_tutorial()


func _finish_arena_tutorial() -> void:
	_tutorial_idx = -1
	if _tutorial_root != null and is_instance_valid(_tutorial_root):
		_tutorial_root.visible = false
	if not GameConfig.arena_tutorial_done:
		GameConfig.arena_tutorial_done = true
		GameConfig.save_player_profile()


func _get_tutorial_target_rect(key: String) -> Rect2:
	var vp := _vp_size()
	match key:
		"draw":
			if draw_button != null and is_instance_valid(draw_button):
				return draw_button.get_global_rect().grow(6.0)
		"hand":
			if hand_container != null and is_instance_valid(hand_container):
				return hand_container.get_global_rect().grow(6.0)
		"merge":
			if fusion_button != null and is_instance_valid(fusion_button):
				return fusion_button.get_global_rect().grow(6.0)
		"start":
			if start_wave_button != null and is_instance_valid(start_wave_button):
				return start_wave_button.get_global_rect().grow(4.0)
		"bookmarks":
			if shop_button != null and is_instance_valid(shop_button):
				return shop_button.get_global_rect().grow(6.0)
	return Rect2(vp.x * 0.25, vp.y * 0.25, vp.x * 0.5, vp.y * 0.34)


func _show_tutorial_step(idx: int) -> void:
	if idx < 0 or idx >= TUTORIAL_STEPS.size() or _tutorial_root == null:
		return
	var st: Dictionary = TUTORIAL_STEPS[idx]
	_tutorial_step_lbl.text = "FIELD GUIDE · STEP %d / %d" % [idx + 1, TUTORIAL_STEPS.size()]
	_tutorial_title_lbl.text = str(st["title"])
	_tutorial_body_lbl.text = str(st["body"])
	_tutorial_next_btn.text = "FINISH!" if idx >= TUTORIAL_STEPS.size() - 1 else "NEXT >"
	_layout_arena_tutorial()


func _layout_arena_tutorial() -> void:
	if _tutorial_root == null or not _tutorial_root.visible or _tutorial_idx < 0 or _tutorial_idx >= TUTORIAL_STEPS.size():
		return
	var vp := _vp_size()
	var key := str(TUTORIAL_STEPS[_tutorial_idx].get("target", "arena"))
	var target_r := _get_tutorial_target_rect(key)
	_tutorial_ring.position = target_r.position
	_tutorial_ring.size = target_r.size
	if _tutorial_backdrop != null and _tutorial_backdrop.material is ShaderMaterial:
		var sm := _tutorial_backdrop.material as ShaderMaterial
		sm.set_shader_parameter("hole_rect", Vector4(target_r.position.x, target_r.position.y, target_r.size.x, target_r.size.y))
		sm.set_shader_parameter("viewport_size", vp)
	_tutorial_panel.reset_size()
	var pw := _tutorial_panel.size.x
	var ph := _tutorial_panel.size.y
	var px := clampf((vp.x - pw) * 0.5, 16.0, vp.x - pw - 16.0)
	var py := 124.0 if target_r.position.y > vp.y * 0.45 else clampf(target_r.end.y + 14.0, 118.0, vp.y - ph - 20.0)
	_tutorial_panel.position = Vector2(px, py)


func _can_heal_defended_structure() -> bool:
	if not is_inside_tree():
		return false
	for grp in ["royal_castle", "tower", "heart_fountain"]:
		for n in get_tree().get_nodes_in_group(grp):
			if n != null and is_instance_valid(n) and n.get("is_dead") != true:
				if float(n.get("hp")) < float(n.get("max_hp")) - 0.5:
					return true
	return false


func _close_relic_prep_modal() -> void:
	if _relic_prep_modal != null and is_instance_valid(_relic_prep_modal):
		_relic_prep_modal.queue_free()
	_relic_prep_modal = null


func _open_spyglass_modal() -> void:
	if not is_prep_phase or _spyglass_used_this_wave or deck.is_empty() or hand.size() >= _get_max_hand_size():
		return
	_close_relic_prep_modal()
	var top_count := mini(3, deck.size())
	var top_cards: Array[CardData] = []
	for i in range(top_count):
		top_cards.append(deck[deck.size() - 1 - i])

	_relic_prep_modal = Control.new()
	_relic_prep_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_relic_prep_modal.z_index = 210
	_relic_prep_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_relic_prep_modal)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = UITheme.DIM_COLOR
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_relic_prep_modal.add_child(dim)

	var win := Panel.new()
	win.size = Vector2(460.0, 310.0)
	win.position = (_vp_size() - win.size) * 0.5
	win.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_relic_prep_modal.add_child(win)

	var title := Label.new()
	title.text = "SEER'S SPYGLASS — PICK 1 OF TOP %d (FREE)" % top_count
	title.position = Vector2(20.0, 18.0)
	title.size = Vector2(win.size.x - 40.0, 22.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_HUD)
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	win.add_child(title)

	var sub := Label.new()
	sub.text = "Choose one card from the top of your deck to draw immediately for 0 Gold."
	sub.position = Vector2(24.0, 44.0)
	sub.size = Vector2(win.size.x - 48.0, 24.0)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", FONT_BODY)
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	win.add_child(sub)

	var cards_row := HBoxContainer.new()
	cards_row.position = Vector2(36.0, 78.0)
	cards_row.size = Vector2(win.size.x - 72.0, 162.0)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_row.add_theme_constant_override("separation", 18)
	win.add_child(cards_row)

	for i in range(top_cards.size()):
		var c: CardData = top_cards[i]
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		cards_row.add_child(vb)

		var ord_lbl := Label.new()
		ord_lbl.text = "#%d (%s)" % [i + 1, c.get_rank_label()]
		ord_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ord_lbl.add_theme_font_override("font", FONT_HUD)
		ord_lbl.add_theme_font_size_override("font_size", 8)
		ord_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT if i == 0 else UITheme.CREAM_TEXT)
		vb.add_child(ord_lbl)

		var img := TextureRect.new()
		img.texture = _get_card_texture(c)
		img.custom_minimum_size = Vector2(68.0, 102.0)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vb.add_child(img)

		var pick_btn := Button.new()
		pick_btn.text = "DRAW FREE"
		pick_btn.custom_minimum_size = Vector2(96.0, 26.0)
		pick_btn.focus_mode = Control.FOCUS_NONE
		UITheme.style_compact_button(pick_btn, 8, true)
		var deck_offset := i
		pick_btn.pressed.connect(func():
			var rm_idx := deck.size() - 1 - deck_offset
			if rm_idx >= 0 and rm_idx < deck.size() and hand.size() < _get_max_hand_size():
				var picked_card: CardData = deck[rm_idx]
				deck.remove_at(rm_idx)
				hand.append(picked_card)
				GameConfig.discover_card(picked_card)
				_spyglass_used_this_wave = true
				AudioManager.play("card_flip", 0.04, -2.0)
				_close_relic_prep_modal()
				_rebuild_hand_ui()
				_update_draw_button_text()
				_refresh_active_relic_hud()
				hand_status_label.text = "SPYGLASS DREW %s (0G)!" % picked_card.get_rank_label()
				_play_relic_trigger_fx("seers_tactical_spyglass", "SPYGLASS FREE DRAW!", Color(0.52, 0.90, 1.0))
		)
		vb.add_child(pick_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CLOSE"
	cancel_btn.position = Vector2(win.size.x * 0.5 - 70.0, 254.0)
	cancel_btn.size = Vector2(140.0, 34.0)
	cancel_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_medieval_button(cancel_btn, 9, UITheme.CREAM_TEXT)
	cancel_btn.pressed.connect(_close_relic_prep_modal)
	win.add_child(cancel_btn)


func _open_mirror_copy_modal() -> void:
	if not is_prep_phase or _mirror_used or not _has_normal_card_in_hand() or hand.size() >= _get_max_hand_size():
		return
	_close_relic_prep_modal()

	_relic_prep_modal = Control.new()
	_relic_prep_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_relic_prep_modal.z_index = 210
	_relic_prep_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_relic_prep_modal)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = UITheme.DIM_COLOR
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_relic_prep_modal.add_child(dim)

	var win := Panel.new()
	win.size = Vector2(minf(_vp_size().x - 28.0, 620.0), 312.0)
	win.position = (_vp_size() - win.size) * 0.5
	win.add_theme_stylebox_override("panel", UITheme.make_frame_sb())
	_relic_prep_modal.add_child(win)

	var title := Label.new()
	title.text = "TWINSOUL MIRROR PRISM — CLONE A NORMAL CARD"
	title.position = Vector2(20.0, 18.0)
	title.size = Vector2(win.size.x - 40.0, 22.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_HUD)
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", Color(0.58, 0.90, 1.0))
	win.add_child(title)

	var sub := Label.new()
	sub.text = "Pick a normal card (non-Joker, base tier) in your hand to mirror a duplicate (1x per run)."
	sub.position = Vector2(20.0, 44.0)
	sub.size = Vector2(win.size.x - 40.0, 20.0)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", FONT_BODY)
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	win.add_child(sub)

	var sc := ScrollContainer.new()
	sc.position = Vector2(20.0, 72.0)
	sc.size = Vector2(win.size.x - 40.0, 166.0)
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UITheme.style_scrollbar(sc)
	win.add_child(sc)

	var cards_row := HBoxContainer.new()
	cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_row.add_theme_constant_override("separation", 10)
	sc.add_child(cards_row)

	for i in range(hand.size()):
		var c: CardData = hand[i]
		var can_clone := _is_normal_card_for_mirror(c)
		var card_btn := Button.new()
		card_btn.custom_minimum_size = Vector2(74.0, 146.0)
		card_btn.focus_mode = Control.FOCUS_NONE
		if can_clone:
			UITheme.style_medieval_button(card_btn, 8, Color(0.62, 0.92, 1.0))
		else:
			UITheme.style_secondary_button(card_btn, 8)
			card_btn.disabled = true
			card_btn.modulate = Color(0.65, 0.65, 0.68, 0.72)
		var vb := VBoxContainer.new()
		vb.position = Vector2(5.0, 6.0)
		vb.size = Vector2(64.0, 134.0)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_btn.add_child(vb)

		var img := TextureRect.new()
		img.texture = _get_card_texture(c)
		img.custom_minimum_size = Vector2(64.0, 96.0)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(img)

		var lbl := Label.new()
		lbl.text = "CLONE" if can_clone else ("JOKER" if (c != null and c.is_joker) else "EVOLVED")
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", FONT_HUD)
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", Color(0.62, 0.92, 1.0) if can_clone else Color(0.85, 0.45, 0.42))
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(lbl)

		if can_clone:
			var src_card: CardData = c
			card_btn.pressed.connect(func():
				if _mirror_used or not _is_normal_card_for_mirror(src_card) or hand.size() >= _get_max_hand_size():
					return
				var cloned := src_card.duplicate(true) as CardData
				if cloned == null:
					return
				cloned.awakened_this_prep = false
				cloned.has_order_point = false
				hand.append(cloned)
				_mirror_used = true
				AudioManager.play("magic_ui_2", 0.04, -2.0)
				_close_relic_prep_modal()
				_rebuild_hand_ui()
				_update_draw_button_text()
				_refresh_active_relic_hud()
				hand_status_label.text = "MIRRORED %s!" % cloned.get_rank_label()
				_spawn_relic_screen_flash(Color(0.45, 0.85, 1.0, 0.24), 0.32, false)
				_play_relic_trigger_fx("twinsoul_mirror_prism", "CLONED %s!" % cloned.get_rank_label(), Color(0.58, 0.88, 1.0))
			)
		cards_row.add_child(card_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCEL"
	cancel_btn.position = Vector2(win.size.x * 0.5 - 70.0, 254.0)
	cancel_btn.size = Vector2(140.0, 34.0)
	cancel_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_medieval_button(cancel_btn, 9, UITheme.CREAM_TEXT)
	cancel_btn.pressed.connect(_close_relic_prep_modal)
	win.add_child(cancel_btn)


func _open_mulligan_modal() -> void:
	_open_mirror_copy_modal()


func _trigger_bastion_chalice() -> void:
	if _bastion_chalice_charges <= 0 or wave_spawner == null or not wave_spawner.has_method("heal_defended_structure"):
		return
	var healed := float(wave_spawner.heal_defended_structure(0.35))
	if healed <= 0.0:
		hand_status_label.text = "BASTION ALREADY AT FULL HP!"
		return
	_bastion_chalice_charges -= 1
	AudioManager.play("magic_ui_2", 0.0, -3.0)
	_spawn_relic_screen_flash(Color(0.35, 1.0, 0.55, 0.22), 0.38, false)
	_refresh_active_relic_hud()


func _trigger_bastion_aegis() -> void:
	if is_prep_phase or board_manager == null or not active_relic_ids.has("bastion_lion_aegis"):
		return
	var cnt := board_manager.activate_bastion_lion_aegis()
	if cnt <= 0:
		hand_status_label.text = "NO LIVING UNITS TO SHIELD!"
		return
	_aegis_used_this_wave = true
	active_relic_ids.erase("bastion_lion_aegis")
	active_passive_relic_ids.erase("bastion_lion_aegis")
	if shop_panel != null and shop_panel.has_method("remove_owned_relic"):
		shop_panel.call("remove_owned_relic", "bastion_lion_aegis")
	_hide_relic_info_card()
	_spawn_relic_screen_flash(Color(1.0, 0.84, 0.32, 0.24), 0.36, false)
	_sync_active_relics_everywhere()
	FloatingText.spawn(self, Vector2(240.0, 220.0) + _cx_off(), "BASTION AEGIS CONSUMED!", UITheme.GOLD_TEXT, true)


func _trigger_chronos_sandglass() -> void:
	if is_prep_phase or _chronos_used_this_wave or board_manager == null:
		return
	_chronos_used_this_wave = true
	board_manager.activate_chronos_sandglass()
	_spawn_relic_screen_flash(Color(0.45, 0.88, 1.0, 0.30), 0.45, false)
	show_wave_banner("CHRONOS SANDGLASS — TIME FROZEN 2.5s!", Color(0.55, 0.94, 1.0), 1.8)
	_refresh_active_relic_hud()


func _trigger_cataclysm_seal() -> void:
	if is_prep_phase or _cataclysm_seal_used or wave_spawner == null or not wave_spawner.has_method("purge_non_boss_wave"):
		return
	_cataclysm_seal_used = true
	var purged := int(wave_spawner.purge_non_boss_wave())
	AudioManager.play("explosion_large", 0.0, -2.0)
	_spawn_relic_screen_flash(Color(1.0, 0.92, 0.72, 0.26), 0.36, true)
	show_wave_banner("JUDGEMENT SEAL — %d ENEMIES OBLITERATED!" % purged, Color(1.0, 0.80, 0.32), 2.0)
	_refresh_active_relic_hud()


func _trigger_sun_joker_claim() -> void:
	if _sun_joker_claimed or not active_relic_ids.has(ShopPanelScript.SUN_JOKER_RELIC_ID):
		return
	if hand.size() >= _get_max_hand_size():
		AudioManager.play("ui_click", 0.04, -6.0)
		FloatingText.spawn(self, Vector2(240.0, 220.0) + _cx_off(), "HAND FULL — FREE A SLOT FIRST!", Color(1.0, 0.56, 0.36), true)
		return
	_sun_joker_claimed = true
	var joker := CardData.new()
	joker.is_joker = true
	joker.is_moon_variant = false
	joker.rank = 14
	joker.card_name = "Sun Joker"
	var j_lvl := GameConfig.get_card_upgrade_level(joker)
	if j_lvl > 0:
		var j_bonus := GameConfig.get_card_upgrade_bonus(joker.suit, true, j_lvl)
		joker.bonus_hp += float(j_bonus["hp"])
		joker.bonus_atk += float(j_bonus["atk"])
		joker.merge_history.append("Forged +%d" % j_lvl)
	hand.append(joker)
	GameConfig.discover_card(joker)
	AudioManager.play("magic_ui_2", 0.04, -3.0)
	AudioManager.play("card_flip", 0.05, -2.0)
	_update_draw_button_text()
	_rebuild_hand_ui()
	_refresh_active_relic_hud()
	FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "SUN JOKER JOINED HAND!", UITheme.GOLD_TEXT, true)


func _build_card_from_merged_entry(entry: Dictionary) -> CardData:
	if entry.is_empty():
		return null
	var mcard := CardData.new()
	var s_idx := clampi(int(entry.get("suit", CardData.Suit.SPADE)), 0, 3)
	mcard.suit = s_idx as CardData.Suit
	mcard.is_joker = bool(entry.get("is_joker", false))
	mcard.is_moon_variant = bool(entry.get("is_moon", false))
	mcard.ascended_form = int(entry.get("form", CardData.AscendedForm.NONE)) as CardData.AscendedForm
	mcard.evolution_tier = clampi(int(entry.get("tier", 3)), 2, 7)
	mcard.highest_fusion_hand = int(entry.get("hand_type", 0))
	mcard.is_fusion_locked = false
	mcard.rank = 14
	mcard.card_name = str(entry.get("name", CardData.get_creature_name_for(mcard.suit, mcard.ascended_form, mcard.is_joker, mcard.is_moon_variant)))
	mcard.merge_history.append("Loadout Merged (Star %d)" % mcard.evolution_tier)
	var upg_lvl := GameConfig.get_card_upgrade_level(mcard)
	if upg_lvl > 0:
		var u_bonus := GameConfig.get_card_upgrade_bonus(mcard.suit, mcard.is_joker, upg_lvl)
		mcard.bonus_hp += float(u_bonus["hp"])
		mcard.bonus_atk += float(u_bonus["atk"])
		mcard.merge_history.append("Forged +%d" % upg_lvl)
	return mcard


func can_purchase_wave_special(special_id: String) -> String:
	if special_id == "suit_recruit":
		if hand.size() + _pending_draws >= _get_max_hand_size():
			return "Your hand is full! Make room before hiring a Mercenary."
	elif special_id == "castle_mason":
		var needs_heal := false
		for grp in ["royal_castle", "tower", "heart_fountain"]:
			for n in get_tree().get_nodes_in_group(grp):
				if n != null and is_instance_valid(n) and n.get("is_dead") != true:
					if float(n.get("hp")) < float(n.get("max_hp")) - 0.5:
						needs_heal = true
						break
			if needs_heal:
				break
		if not needs_heal:
			return "Your Castle / Tower is already at 100% HP!"
	return ""


func _on_shop_wave_special_purchased(special_id: String, _payload: Dictionary) -> void:
	match special_id:
		"suit_recruit":
			var suit_val := (randi() % 4) as CardData.Suit
			var c := CardData.new()
			c.suit = suit_val
			c.is_joker = false
			c.is_moon_variant = false
			c.rank = 7 + (randi() % 4)
			c.card_name = CardData.get_creature_name_for(suit_val, CardData.AscendedForm.NONE, false, false)
			var upg_lvl := GameConfig.get_card_upgrade_level(c)
			if upg_lvl > 0:
				var u_bonus := GameConfig.get_card_upgrade_bonus(c.suit, false, upg_lvl)
				c.bonus_hp += float(u_bonus["hp"])
				c.bonus_atk += float(u_bonus["atk"])
				c.merge_history.append("Forged +%d" % upg_lvl)
			hand.append(c)
			GameConfig.discover_card(c)
			_rebuild_hand_ui()
			_update_draw_button_text()
			AudioManager.play("card_flip", 0.04, -3.0)
			FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "RECRUITED %s!" % c.card_name.to_upper(), UITheme.GOLD_TEXT, true)
		"squad_whetstone":
			var boosted: Array[CardData] = []
			for hc in hand:
				if hc != null and not boosted.has(hc):
					hc.bonus_hp += 40.0
					hc.bonus_atk += 5.0
					boosted.append(hc)
			if board_manager != null:
				for sc in board_manager.slot_cards:
					if sc != null and not boosted.has(sc):
						sc.bonus_hp += 40.0
						sc.bonus_atk += 5.0
						boosted.append(sc)
				for u in board_manager.slot_units:
					if u != null and is_instance_valid(u):
						if u.card_data != null and not boosted.has(u.card_data):
							u.card_data.bonus_hp += 40.0
							u.card_data.bonus_atk += 5.0
							boosted.append(u.card_data)
						if board_manager.active_run_buffs.is_empty():
							u.max_hp += 40.0
							u.hp = minf(u.max_hp, u.hp + 40.0)
							u.attack_damage += 5.0
						else:
							u.apply_run_buffs(board_manager.active_run_buffs)
							u.hp = minf(u.max_hp, u.hp + 40.0)
						if u._hp_bar != null:
							u._hp_bar.set_hp(u.hp, u.max_hp, true)
			_rebuild_hand_ui()
			AudioManager.play("magic_ui_2", 0.04, -3.0)
			FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "ROYAL WHETSTONE: +5 ATK / +40 HP!", UITheme.GOLD_TEXT, true)
		"castle_mason":
			if wave_spawner != null and wave_spawner.has_method("heal_defended_structure"):
				var healed := float(wave_spawner.heal_defended_structure(0.25))
				AudioManager.play("magic_ui_2", 0.04, -3.0)
				FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "BASTION REPAIRED +%d HP!" % roundi(healed), Color(0.45, 1.0, 0.65), true)
		"stamina_tonic":
			if board_manager != null:
				board_manager.reset_squad_stamina()
				if not _espresso_regen_active:
					_espresso_regen_active = true
					board_manager.active_run_buffs["stamina_regen_mult"] = float(board_manager.active_run_buffs.get("stamina_regen_mult", 1.0)) + 0.30
			AudioManager.play("magic_ui_2", 0.04, -3.0)
			FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "STAMINA FULL & +30% REGEN!", Color(0.55, 0.94, 1.0), true)
		"orb_discount":
			AudioManager.play("magic_ui_2", 0.04, -3.0)
			FloatingText.spawn(self, Vector2(480.0, 260.0) + _center_off(), "-1 ENERGY ORB ON SHOP SHELVES!", Color(0.45, 0.90, 1.0), true)


func _spawn_relic_screen_flash(tint: Color, duration: float = 0.38, shake_cam: bool = false) -> void:
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = tint
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.z_index = 95
	add_child(flash)
	var tw := flash.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(flash, "color:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(flash.queue_free)
	if shake_cam and get_parent() != null:
		var cam := get_parent().get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			var stw := create_tween()
			stw.set_ignore_time_scale(true)
			for i in range(6):
				var mag := (1.0 - float(i) / 6.0) * 7.0
				stw.tween_property(cam, "offset", Vector2(randf_range(-mag, mag), randf_range(-mag, mag)), 0.04)
			stw.tween_property(cam, "offset", Vector2.ZERO, 0.05)


func _ensure_relic_fx_toast() -> void:
	if _relic_fx_toast != null and is_instance_valid(_relic_fx_toast):
		return
	_relic_fx_toast = PanelContainer.new()
	_relic_fx_toast.z_index = 120
	_relic_fx_toast.custom_minimum_size = Vector2(168.0, 26.0)
	_relic_fx_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relic_fx_toast.visible = false
	_relic_fx_toast.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.08, 0.048, 0.032, 0.94), UITheme.GOLD_TEXT, 1, 5, 4))
	add_child(_relic_fx_toast)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relic_fx_toast.add_child(hb)

	_relic_fx_icon = TextureRect.new()
	_relic_fx_icon.custom_minimum_size = Vector2(18.0, 18.0)
	_relic_fx_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_relic_fx_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_relic_fx_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_relic_fx_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(_relic_fx_icon)

	_relic_fx_lbl = Label.new()
	_relic_fx_lbl.add_theme_font_override("font", FONT_HUD)
	_relic_fx_lbl.add_theme_font_size_override("font_size", 8 if _is_mobile() else 7)
	_relic_fx_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	_relic_fx_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(_relic_fx_lbl)


func _play_relic_trigger_fx(relic_id: String, msg: String, tint: Color = UITheme.GOLD_TEXT) -> void:
	if _active_relic_bar != null and is_instance_valid(_active_relic_bar):
		for ch in _active_relic_bar.get_children():
			if ch is Control and str(ch.get_meta("relic_id", "")) == relic_id:
				var ftw := create_tween()
				ftw.set_ignore_time_scale(true)
				ftw.tween_property(ch, "scale", Vector2(1.38, 1.38), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				ftw.tween_property(ch, "scale", Vector2.ONE, 0.22)
	_ensure_relic_fx_toast()
	if _relic_fx_toast == null or not is_instance_valid(_relic_fx_toast):
		return
	var tex := RelicCatalogScript.load_icon(relic_id)
	if tex != null:
		_relic_fx_icon.texture = tex
		_relic_fx_icon.visible = true
	else:
		_relic_fx_icon.visible = false
	_relic_fx_lbl.text = msg
	_relic_fx_lbl.add_theme_color_override("font_color", tint)
	_relic_fx_toast.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.08, 0.048, 0.032, 0.96), tint, 1, 5, 4))
	_relic_fx_toast.visible = true
	_relic_fx_toast.reset_size()
	var base_x := (14.0 if _is_mobile() else 20.0) + _cx_off().x
	var base_y := 102.0
	if _active_relic_panel != null and _active_relic_panel.visible:
		base_x = _active_relic_panel.position.x + maxf(96.0, _active_relic_panel.size.x) + 8.0
		base_y = _active_relic_panel.position.y
	_relic_fx_toast.position = Vector2(base_x, base_y + 6.0)
	_relic_fx_toast.modulate.a = 0.25
	if _relic_fx_tween != null and _relic_fx_tween.is_valid():
		_relic_fx_tween.kill()
	_relic_fx_tween = create_tween()
	_relic_fx_tween.set_ignore_time_scale(true)
	_relic_fx_tween.set_parallel(true)
	_relic_fx_tween.tween_property(_relic_fx_toast, "position:y", base_y, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_relic_fx_tween.tween_property(_relic_fx_toast, "modulate:a", 1.0, 0.14)
	_relic_fx_tween.set_parallel(false)
	_relic_fx_tween.tween_interval(1.45)
	_relic_fx_tween.tween_property(_relic_fx_toast, "modulate:a", 0.0, 0.28)
	_relic_fx_tween.tween_callback(func():
		if _relic_fx_toast != null and is_instance_valid(_relic_fx_toast):
			_relic_fx_toast.visible = false
	)


func _build_post_run_reward_section(panel: Panel) -> void:
	_reward_section = PanelContainer.new()
	_reward_section.position = Vector2(44.0, 252.0)
	_reward_section.size = Vector2(452.0, 134.0)
	_reward_section.visible = false
	_reward_section.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.11, 0.075, 0.045, 0.96), UITheme.GOLD_BORDER_BRIGHT, 2, 8
	))
	panel.add_child(_reward_section)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 6)
	_reward_section.add_child(root_vb)

	_reward_source_lbl = Label.new()
	_reward_source_lbl.text = "RELIC SPOILS DROPPED!"
	_reward_source_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reward_source_lbl.add_theme_font_override("font", FONT_HUD)
	_reward_source_lbl.add_theme_font_size_override("font_size", 9)
	_reward_source_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
	root_vb.add_child(_reward_source_lbl)

	var mid_row := HBoxContainer.new()
	mid_row.add_theme_constant_override("separation", 10)
	root_vb.add_child(mid_row)

	var icon_box := PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(58.0, 58.0)
	icon_box.add_theme_stylebox_override("panel", UITheme.make_box_sb(
		Color(0.06, 0.04, 0.025, 0.96), UITheme.GOLD_BORDER, 1, 6
	))
	mid_row.add_child(icon_box)

	_reward_icon = TextureRect.new()
	_reward_icon.custom_minimum_size = Vector2(50.0, 50.0)
	_reward_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reward_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reward_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_box.add_child(_reward_icon)

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 2)
	mid_row.add_child(info_vb)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	info_vb.add_child(name_row)

	_reward_name_lbl = Label.new()
	_reward_name_lbl.add_theme_font_override("font", FONT_HUD)
	_reward_name_lbl.add_theme_font_size_override("font_size", 10)
	_reward_name_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	name_row.add_child(_reward_name_lbl)

	_reward_rarity_lbl = Label.new()
	_reward_rarity_lbl.add_theme_font_override("font", FONT_HUD)
	_reward_rarity_lbl.add_theme_font_size_override("font_size", 8)
	name_row.add_child(_reward_rarity_lbl)

	_reward_desc_lbl = Label.new()
	_reward_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_desc_lbl.clip_text = true
	_reward_desc_lbl.custom_minimum_size = Vector2(340.0, 36.0)
	_reward_desc_lbl.add_theme_font_override("font", FONT_BODY)
	_reward_desc_lbl.add_theme_font_size_override("font_size", 10)
	_reward_desc_lbl.add_theme_color_override("font_color", UITheme.CREAM_TEXT)
	info_vb.add_child(_reward_desc_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	root_vb.add_child(btn_row)

	_reward_keep_btn = Button.new()
	_reward_keep_btn.text = "KEEP IN VAULT"
	_reward_keep_btn.custom_minimum_size = Vector2(150.0, 28.0)
	_reward_keep_btn.focus_mode = Control.FOCUS_NONE
	_reward_keep_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_compact_button(_reward_keep_btn, 9, true, UITheme.GREEN_TEXT)
	_reward_keep_btn.pressed.connect(func(): _resolve_current_drop_choice(true))
	btn_row.add_child(_reward_keep_btn)

	_reward_decline_btn = Button.new()
	_reward_decline_btn.text = "DECLINE"
	_reward_decline_btn.custom_minimum_size = Vector2(130.0, 28.0)
	_reward_decline_btn.focus_mode = Control.FOCUS_NONE
	_reward_decline_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_compact_button(_reward_decline_btn, 9, false, UITheme.CREAM_TEXT)
	_reward_decline_btn.pressed.connect(func(): _resolve_current_drop_choice(false))
	btn_row.add_child(_reward_decline_btn)

	_reward_status_lbl = Label.new()
	_reward_status_lbl.add_theme_font_override("font", FONT_HUD)
	_reward_status_lbl.add_theme_font_size_override("font_size", 9)
	_reward_status_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT)
	_reward_status_lbl.visible = false
	btn_row.add_child(_reward_status_lbl)


func _refresh_post_run_reward_ui() -> void:
	if _victory_panel == null or not is_instance_valid(_victory_panel):
		return
	var has_drops := not pending_relic_drops.is_empty()
	if has_drops:
		_victory_panel.size = Vector2(540.0, 448.0)
		_victory_panel.position = (_vp_size() - _victory_panel.size) * 0.5
		_victory_panel.pivot_offset = _victory_panel.size * 0.5
		var ribbon := _victory_panel.find_child("ResultRibbon", true, false) as TextureRect
		if ribbon != null:
			ribbon.position.x = (_victory_panel.size.x - ribbon.size.x) * 0.5
		if _victory_subtitle != null:
			_victory_subtitle.size.x = _victory_panel.size.x - 72.0
		if _victory_subtitle != null:
			_victory_subtitle.size.x = _victory_panel.size.x - 72.0
		if _victory_parchment != null:
			_victory_parchment.position = Vector2(44.0, 108.0)
			_victory_parchment.size = Vector2(_victory_panel.size.x - 88.0, 134.0)
			if _victory_parchment is TextureRect:
				(_victory_parchment as TextureRect).texture = UITheme.make_hd_parchment_texture(int(_victory_parchment.size.x), int(_victory_parchment.size.y), false)
			var stats := _victory_parchment.get_node_or_null("VictoryStats") as Label
			if stats != null:
				stats.size = Vector2(_victory_parchment.size.x - 36.0, _victory_parchment.size.y - 20.0)
				stats.position = Vector2(18.0, 10.0)
		if _reward_section != null:
			_reward_section.visible = true
			_reward_section.position = Vector2(44.0, 250.0)
			_reward_section.size = Vector2(_victory_panel.size.x - 88.0, 136.0)
		if _victory_play_btn != null:
			_victory_play_btn.position = Vector2(44.0, 396.0)
		if _victory_menu_btn != null:
			_victory_menu_btn.position = Vector2(_victory_panel.size.x - 44.0 - _victory_menu_btn.size.x, 396.0)

		var idx := clampi(_reward_index, 0, pending_relic_drops.size() - 1)
		var drop: Dictionary = pending_relic_drops[idx]
		var rid := str(drop.get("id", ""))
		var rarity := str(drop.get("rarity", "RARE"))
		var faction := str(drop.get("faction", "Neutral"))
		var src_name := str(drop.get("source_name", "Defeated Foe"))
		var resolved_state: String = str(_reward_resolved_indices.get(idx, ""))
		var already_owned := GameConfig.owns_relic_in_vault(rid) and resolved_state == ""

		if _reward_source_lbl != null:
			var count_txt := (" (%d/%d)" % [idx + 1, pending_relic_drops.size()]) if pending_relic_drops.size() > 1 else ""
			_reward_source_lbl.text = "SPOILS FROM %s%s" % [src_name.to_upper(), count_txt]
		if _reward_icon != null:
			_reward_icon.texture = RelicCatalogScript.load_icon(rid)
		if _reward_name_lbl != null:
			_reward_name_lbl.text = str(drop.get("name", rid)).to_upper()
		if _reward_rarity_lbl != null:
			_reward_rarity_lbl.text = "[%s · %s]" % [rarity, faction]
			_reward_rarity_lbl.add_theme_color_override("font_color", RelicCatalogScript.get_rarity_color(rarity))
		if _reward_desc_lbl != null:
			_reward_desc_lbl.text = str(drop.get("desc", ""))

		if _reward_keep_btn != null and _reward_decline_btn != null and _reward_status_lbl != null:
			if resolved_state != "":
				_reward_keep_btn.visible = false
				_reward_decline_btn.visible = false
				_reward_status_lbl.visible = true
				_reward_status_lbl.text = "STORED IN TAVERN RELIC VAULT!" if resolved_state == "kept" else ("ALREADY OWNED IN VAULT" if resolved_state == "duplicate" else "RELIC DECLINED")
				_reward_status_lbl.add_theme_color_override("font_color", UITheme.GREEN_TEXT if resolved_state == "kept" else UITheme.SUBTLE_TEXT)
			elif already_owned:
				_reward_keep_btn.visible = false
				_reward_decline_btn.visible = true
				_reward_decline_btn.text = "DISMISS (OWNED)"
				_reward_status_lbl.visible = true
				_reward_status_lbl.text = "ALREADY IN VAULT"
				_reward_status_lbl.add_theme_color_override("font_color", UITheme.GOLD_TEXT)
			else:
				_reward_keep_btn.visible = true
				_reward_keep_btn.disabled = false
				_reward_decline_btn.visible = true
				_reward_decline_btn.text = "DECLINE"
				_reward_status_lbl.visible = false
	else:
		_victory_panel.size = Vector2(490.0, 384.0)
		_victory_panel.position = (_vp_size() - _victory_panel.size) * 0.5
		_victory_panel.pivot_offset = _victory_panel.size * 0.5
		var ribbon := _victory_panel.find_child("ResultRibbon", true, false) as TextureRect
		if ribbon != null:
			ribbon.position.x = (_victory_panel.size.x - ribbon.size.x) * 0.5
		if _victory_subtitle != null:
			_victory_subtitle.size.x = _victory_panel.size.x - 72.0
		if _victory_parchment != null:
			_victory_parchment.position = Vector2(54.0, 110.0)
			_victory_parchment.size = Vector2(_victory_panel.size.x - 108.0, 178.0)
			if _victory_parchment is TextureRect:
				(_victory_parchment as TextureRect).texture = UITheme.make_hd_parchment_texture(int(_victory_parchment.size.x), int(_victory_parchment.size.y), false)
		if _reward_section != null:
			_reward_section.visible = false
		if _victory_play_btn != null:
			_victory_play_btn.position = Vector2(54.0, 304.0)
		if _victory_menu_btn != null:
			_victory_menu_btn.position = Vector2(_victory_panel.size.x - 54.0 - _victory_menu_btn.size.x, 304.0)


func _resolve_current_drop_choice(keep_relic: bool) -> void:
	if pending_relic_drops.is_empty():
		return
	var idx := clampi(_reward_index, 0, pending_relic_drops.size() - 1)
	if _reward_resolved_indices.has(idx):
		return
	var drop: Dictionary = pending_relic_drops[idx]
	var rid := str(drop.get("id", ""))
	if keep_relic:
		var added := GameConfig.add_relic_to_vault(rid)
		_reward_resolved_indices[idx] = "kept" if added else "duplicate"
		AudioManager.play("shop_purchase" if added else "ui_click", 0.04, -3.0)
	else:
		_reward_resolved_indices[idx] = "declined"
		AudioManager.play("ui_click", 0.04, -5.0)
	if _reward_index + 1 < pending_relic_drops.size():
		_reward_index += 1
	_refresh_post_run_reward_ui()
