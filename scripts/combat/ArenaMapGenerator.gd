class_name ArenaMapGenerator
extends Node2D

const TILE_SIZE: Vector2i = Vector2i(48, 24)
const CLASSIC_GRID_COLS: int = 32
const CLASSIC_GRID_ROWS: int = 74
const CLASSIC_ORIGIN: Vector2 = Vector2(-264.0, -156.0)
const ARENA_CENTER: Vector2 = Vector2(480.0, 248.0)

const CASTLE_GRID_COLS: int = 60
const CASTLE_GRID_ROWS: int = 136
const CASTLE_ORIGIN: Vector2 = Vector2(-240.0, -140.0)
const CASTLE_CENTER: Vector2 = Vector2(1200.0, 385.0)
const MOAT_CENTER: Vector2 = Vector2(1200.0, 400.0)
const MOAT_INNER_RX: float = 204.0
const MOAT_INNER_RY: float = 122.0
const MOAT_OUTER_RX: float = 282.0
const MOAT_OUTER_RY: float = 168.0

const TEX_BRIDGE_SW := preload("res://assets/sprites/props/bridge_sw.png")
const TEX_BRIDGE_EW := preload("res://assets/sprites/props/bridge_ew.png")
const TEX_MOAT_WATER := preload("res://assets/tilesets/moat_water_tile.png")

const CANOPY_SWAY_SHADER := """
shader_type canvas_item;

uniform float phase = 0.0;
uniform float sway_amp = 0.024;
uniform float trunk_cutoff = 0.72;

varying vec4 v_mod;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	float crown = smoothstep(trunk_cutoff, 0.14, UV.y);
	float t_step = floor(TIME * 4.5 + phase * 1.3) * 0.65;
	float gust = sin(t_step + UV.y * 4.5 + phase);
	float offset_x = floor(gust * crown * 1.8 + 0.5) * (TEXTURE_PIXEL_SIZE.x * (sway_amp * 50.0));
	vec2 sample_uv = clamp(vec2(UV.x - offset_x, UV.y), vec2(0.0), vec2(1.0));
	COLOR = texture(TEXTURE, sample_uv) * v_mod;
}
"""

const MOAT_ISLAND_D: float = 117.0
const MOAT_WATER_IN_D: float = 123.0
const MOAT_WATER_OUT_D: float = 183.0
const MOAT_BANK_OUT_D: float = 195.0

const CASTLE_TERRAIN_BAKE_SHADER := """
shader_type canvas_item;
render_mode blend_disabled;

uniform vec2 box_origin;
uniform vec2 box_size;
uniform vec2 moat_center;
uniform vec2 road_a[72];
uniform vec2 road_b[72];
uniform int road_count = 0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.55 * vnoise(p);
	v += 0.30 * vnoise(p * 2.13 + vec2(17.1, 31.7));
	v += 0.15 * vnoise(p * 4.41 - vec2(9.2, 13.5));
	return v;
}

float seg_iso_dist(vec2 p, vec2 a, vec2 b) {
	if (p.x < min(a.x, b.x) - 52.0 || p.x > max(a.x, b.x) + 52.0 || p.y < min(a.y, b.y) - 42.0 || p.y > max(a.y, b.y) + 42.0) {
		return 9999.0;
	}
	vec2 ab = b - a;
	float len2 = dot(ab, ab);
	float t = len2 > 0.001 ? clamp(dot(p - a, ab) / len2, 0.0, 1.0) : 0.0;
	vec2 c = a + ab * t;
	vec2 d = p - c;
	return length(vec2(d.x * 0.86, d.y * 1.42));
}

float moat_shape_d(vec2 rel) {
	float nx = abs(rel.x) / 1.82;
	float ny = abs(rel.y);
	return max((nx + ny) * 0.78, max(nx * 1.12, ny * 1.12));
}

void fragment() {
	vec2 raw_world = box_origin + UV * box_size;
	vec2 p = floor(raw_world / 2.5) * 2.5;
	vec2 rel = p - moat_center;
	float md = moat_shape_d(rel);

	float macro = fbm(p * 0.0042);
	float med = fbm(p * 0.022 + vec2(5.3, 9.1));
	float micro = vnoise(p * 0.14);
	float grain = hash21(p * 0.4);

	vec3 grass_col = vec3(0.41, 0.59, 0.27);
	if (macro > 0.58) {
		grass_col = vec3(0.49, 0.67, 0.32);
	} else if (macro < 0.36) {
		grass_col = vec3(0.35, 0.52, 0.23);
	}
	if (med > 0.62 && grain > 0.45) {
		grass_col += vec3(0.04, 0.05, 0.02);
	} else if (med < 0.34 && grain < 0.45) {
		grass_col -= vec3(0.03, 0.04, 0.02);
	}
	if (micro > 0.76 && grain > 0.72) {
		grass_col = grain > 0.88 ? vec3(0.54, 0.72, 0.36) : vec3(0.31, 0.47, 0.20);
	}

	float min_rd = 9999.0;
	for (int i = 0; i < 72; i++) {
		if (i >= road_count) {
			break;
		}
		min_rd = min(min_rd, seg_iso_dist(p, road_a[i], road_b[i]));
	}
	float road_wobble = (fbm(p * 0.026) - 0.5) * 14.0;
	float rd = min_rd + road_wobble;
	if (rd < 28.0 && md > 175.0) {
		float edge_fade = smoothstep(20.0, 28.0, rd);
		vec3 dirt = vec3(0.62, 0.53, 0.39);
		if (rd < 11.0 && med > 0.46) {
			dirt = vec3(0.69, 0.60, 0.45);
		} else if (rd > 19.0) {
			dirt = vec3(0.52, 0.44, 0.32);
		}
		if (grain > 0.90) {
			dirt -= vec3(0.08, 0.07, 0.05);
		} else if (grain < 0.07 && rd < 21.0) {
			dirt += vec3(0.06, 0.05, 0.03);
		}
		if (edge_fade < 0.55 || grain > edge_fade * 1.15) {
			grass_col = dirt;
		} else {
			grass_col = mix(dirt, grass_col, 0.72);
		}
	}

	float shore_wobble = (fbm(p * 0.020) - 0.5) * 15.0;
	float inner_d = md;
	float outer_d = md + shore_wobble;

	if (inner_d <= 116.0) {
		float u_iso = floor((rel.x * 0.5 + rel.y) / 15.0);
		float v_iso = floor((-rel.x * 0.5 + rel.y) / 15.0);
		float tile_id = hash21(vec2(u_iso, v_iso));
		vec3 stone = vec3(0.49, 0.51, 0.55) + vec3(tile_id * 0.06 - 0.03);
		float seam_a = abs(fract((rel.x * 0.5 + rel.y) / 15.0) - 0.5);
		float seam_b = abs(fract((-rel.x * 0.5 + rel.y) / 15.0) - 0.5);
		if (seam_a > 0.44 || seam_b > 0.44) {
			stone *= 0.80;
		}
		COLOR = vec4(stone, 1.0);
	} else if (inner_d <= 123.0) {
		float brick = mod(floor(p.x / 8.0) + floor(p.y / 5.0), 2.0);
		vec3 wall = brick > 0.5 ? vec3(0.40, 0.43, 0.48) : vec3(0.32, 0.34, 0.39);
		if (inner_d > 121.0) {
			wall = vec3(0.16, 0.22, 0.28);
		}
		COLOR = vec4(wall, 1.0);
	} else if (outer_d <= 183.0) {
		float edge_prox = min(inner_d - 123.0, 183.0 - outer_d);
		COLOR = vec4(clamp(edge_prox / 30.0, 0.0, 1.0), 0.0, 0.0, 0.0);
	} else if (outer_d <= 193.0) {
		float t_bank = (outer_d - 183.0) / 10.0;
		vec3 bank = mix(vec3(0.28, 0.38, 0.24), vec3(0.38, 0.54, 0.27), t_bank);
		if (grain > 0.84) {
			bank *= 0.86;
		}
		COLOR = vec4(bank, 1.0);
	} else {
		COLOR = vec4(grass_col, 1.0);
	}
}
"""

const CASTLE_TERRAIN_LIVE_SHADER := """
shader_type canvas_item;

uniform sampler2D baked_terrain_tex : filter_nearest;
uniform vec2 box_origin;
uniform vec2 box_size;
uniform vec2 moat_center;
uniform vec2 threat_a[72];
uniform vec2 threat_b[72];
uniform float threat_prog_a[72];
uniform float threat_prog_b[72];
uniform int threat_count = 0;
uniform float threat_alpha = 0.0;
uniform sampler2D water_tex : repeat_enable, filter_nearest;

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

float moat_shape_d(vec2 rel) {
	float nx = abs(rel.x) / 1.82;
	float ny = abs(rel.y);
	return max((nx + ny) * 0.78, max(nx * 1.12, ny * 1.12));
}

void fragment() {
	vec4 baked = texture(baked_terrain_tex, UV);
	if (baked.a < 0.5) {
		vec2 p = floor((box_origin + UV * box_size) / 2.5) * 2.5;
		float edge_prox = baked.r * 30.0;
		float scroll_x = floor(TIME * 6.0) * 0.014;
		float scroll_y = sin(floor(TIME * 2.5) * 0.8) * 0.012;
		vec2 w_uv = fract(p / 96.0 + vec2(scroll_x, scroll_y));
		vec3 w_col = texture(water_tex, w_uv).rgb;
		if (edge_prox < 6.5) {
			w_col = mix(vec3(0.28, 0.54, 0.64), w_col, clamp(edge_prox / 6.5, 0.0, 1.0));
		} else if (edge_prox > 22.0) {
			w_col *= 0.92;
		}
		COLOR = vec4(w_col, 1.0);
	} else {
		vec3 grass_col = baked.rgb;
		if (threat_alpha > 0.005 && threat_count > 0) {
			vec2 p = floor((box_origin + UV * box_size) / 2.5) * 2.5;
			float md = moat_shape_d(p - moat_center);
			if (md > 125.0) {
				float min_trd = 9999.0;
				float best_prog = 0.0;
				for (int i = 0; i < 72; i++) {
					if (i >= threat_count) {
						break;
					}
					vec2 a = threat_a[i];
					vec2 b = threat_b[i];
					if (p.x < min(a.x, b.x) - 48.0 || p.x > max(a.x, b.x) + 48.0 || p.y < min(a.y, b.y) - 38.0 || p.y > max(a.y, b.y) + 38.0) {
						continue;
					}
					vec2 ab = b - a;
					float len2 = dot(ab, ab);
					float st = len2 > 0.001 ? clamp(dot(p - a, ab) / len2, 0.0, 1.0) : 0.0;
					vec2 d = p - (a + ab * st);
					float sd = length(vec2(d.x * 0.86, d.y * 1.42));
					if (sd < min_trd) {
						min_trd = sd;
						best_prog = mix(threat_prog_a[i], threat_prog_b[i], st);
					}
				}
				float rd_t = min_trd + (vnoise(p * 0.026) - 0.5) * 10.0;
				if (rd_t < 29.0) {
					float t_fade = 1.0 - smoothstep(13.0, 29.0, rd_t);
					float flow = pow(0.5 + 0.5 * sin(best_prog * 24.0 - TIME * 4.6), 2.4);
					float pulse = 0.80 + 0.20 * sin(TIME * 3.8);
					vec3 warn_col = mix(vec3(0.80, 0.14, 0.14), vec3(1.0, 0.42, 0.22), flow * 0.75);
					grass_col = mix(grass_col, warn_col, clamp((0.46 + flow * 0.36) * t_fade * pulse * threat_alpha, 0.0, 0.85));
				}
			}
		}
		COLOR = vec4(grass_col, 1.0);
	}
}
"""

const DEFAULT_INITIAL_PATHS: int = 2
const MAX_PROCEDURAL_PATHS: int = 6
const MAX_CASTLE_GATES: int = 2
const MAX_BRANCHES_PER_GATE: int = 4

const TERRAIN_GRASS: int = 0
const TERRAIN_COBBLE: int = 1
const TERRAIN_FLAGSTONE: int = 2

const ISO_FLAT_GRASS_SHEET: String = "res://assets/tilesets/iso_flat_grass_sheet.png"
const ISO_FLAT_STONE_SHEET: String = "res://assets/tilesets/iso_flat_stone_sheet.png"
const ISO_MEADOW_VARIANTS: String = "res://assets/tilesets/iso_meadow_variants.png"

const PROP_DEFS: Dictionary = {
	"iso_brazier": {
		"tex": "res://assets/sprites/props/iso_brazier.png",
		"sheet": "res://assets/sprites/props/iso_brazier_sheet.png",
		"frames": 7,
		"fps": 10.0,
		"offset": Vector2(0.0, -15.0),
		"radius": 11.0,
		"glow": true,
	},
	"iso_stone_pillar": {
		"tex": "res://assets/sprites/props/iso_stone_pillar.png",
		"offset": Vector2(0.0, -19.0),
		"radius": 10.5,
		"glow": false,
		"motes": true,
	},
	"iso_banner": {
		"tex": "res://assets/sprites/props/iso_banner.png",
		"sheet": "res://assets/sprites/props/iso_banner_sheet.png",
		"frames": 7,
		"fps": 8.5,
		"offset": Vector2(0.0, -18.0),
		"radius": 8.0,
		"glow": false,
	},
	"iso_rune_obelisk": {
		"tex": "res://assets/sprites/props/iso_rune_obelisk.png",
		"offset": Vector2(0.0, -17.0),
		"radius": 11.5,
		"glow": true,
		"rune_pulse": true,
	},
	"iso_crate": {
		"tex": "res://assets/sprites/props/iso_crate.png",
		"offset": Vector2(0.0, -10.0),
		"radius": 10.5,
		"glow": false,
		"motes": true,
	},
	"iso_tree_oak": {
		"tex": "res://assets/sprites/props/iso_tree_oak.png",
		"offset": Vector2(0.0, -28.0),
		"radius": 13.0,
		"scale": 1.38,
		"glow": false,
		"canopy_sway": true,
		"sway_amp": 0.025,
		"trunk_cutoff": 0.72,
	},
	"iso_tree_pine": {
		"tex": "res://assets/sprites/props/iso_tree_pine.png",
		"offset": Vector2(0.0, -32.0),
		"radius": 11.0,
		"scale": 1.42,
		"glow": false,
		"canopy_sway": true,
		"sway_amp": 0.022,
		"trunk_cutoff": 0.78,
	},
	"iso_tree_cluster": {
		"tex": "res://assets/sprites/props/iso_tree_cluster.png",
		"offset": Vector2(0.0, -30.0),
		"radius": 20.0,
		"scale": 1.48,
		"glow": false,
		"canopy_sway": true,
		"sway_amp": 0.022,
		"trunk_cutoff": 0.70,
	},
	"iso_bush": {
		"tex": "res://assets/sprites/props/iso_bush.png",
		"offset": Vector2(0.0, -10.0),
		"radius": 8.5,
		"scale": 0.96,
		"glow": false,
		"canopy_sway": true,
		"sway_amp": 0.018,
		"trunk_cutoff": 0.85,
	},
	"iso_grass_tuft": {
		"tex": "res://assets/sprites/props/iso_grass_tuft_sheet.png",
		"sheet": "res://assets/sprites/props/iso_grass_tuft_sheet.png",
		"frames": 7,
		"fps": 6.2,
		"offset": Vector2(0.0, -8.0),
		"radius": 0.0,
		"scale": 0.76,
		"z_index": -2,
		"glow": false,
	},
	"iso_wildflower_tuft": {
		"tex": "res://assets/sprites/props/iso_wildflower_tuft_sheet.png",
		"sheet": "res://assets/sprites/props/iso_wildflower_tuft_sheet.png",
		"frames": 7,
		"fps": 5.8,
		"offset": Vector2(0.0, -10.0),
		"radius": 0.0,
		"scale": 0.78,
		"z_index": -2,
		"glow": false,
	},
}

static var _obelisk_rune_shader: Shader = null
static var _canopy_sway_shader: Shader = null
static var _tree_sway_mat_pool: Dictionary = {}

@export var auto_generate_on_ready: bool = true
@export var fixed_seed: int = 0

static var _sprite_frames_cache: Dictionary = {}

var _ground_layer: TileMapLayer = null
var _castle_terrain_rect: ColorRect = null
var _castle_bake_vp: SubViewport = null
var _castle_bake_rect: ColorRect = null
var _moat_root: Node2D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var enemy_spawn_points: Array[Vector2] = []
var _generated_paths: Array = []
var _current_path_count: int = DEFAULT_INITIAL_PATHS
var _branch_tier: int = 1
var _castle_gates: Array[Dictionary] = []
var _is_castle_mode: bool = true
var _tree_occluders: Array[Dictionary] = []
var _tree_grid: Dictionary = {}
var _faded_tree_indices: Array[int] = []
var _tree_occlude_timer: float = 0.0
var _prop_anim_timer: float = 0.0
var _animated_glows: Array[Dictionary] = []
var _animated_motes: Array[Dictionary] = []
var _threat_alpha_tween: Tween = null
var _threat_alpha: float = 0.0
var _ws_bound: bool = false
var _active_map_seed: int = 0
var _obstacle_entries: Array[Dictionary] = []
var _nav_grid: AStarGrid2D = null
var _nav_origin: Vector2 = Vector2.ZERO
var _nav_cols: int = 0
var _nav_rows: int = 0

const TREE_CELL_SIZE: float = 128.0
const NAV_CELL_SIZE: float = 48.0
const CASTLE_DETECTION_RADIUS: float = 470.0


func get_map_seed() -> int:
	return _active_map_seed


func _ready() -> void:
	z_index = -10
	add_to_group("arena_map")
	_setup_tile_layer()
	if auto_generate_on_ready:
		generate_map(fixed_seed)
	_bind_wave_spawner_threats.call_deferred()


func _bind_wave_spawner_threats() -> void:
	if _ws_bound or not is_inside_tree():
		return
	var ws := get_tree().get_first_node_in_group("wave_spawner")
	if ws == null:
		return
	_ws_bound = true
	if ws.has_signal("threatened_gates_changed"):
		ws.threatened_gates_changed.connect(func(_gids):
			update_threatened_paths(ws.get("threatened_gate_ids"), ws.get("threatened_branches"), not bool(ws.get("is_wave_active")))
		)
	if ws.has_signal("threatened_branches_changed"):
		ws.threatened_branches_changed.connect(func(_bmap):
			update_threatened_paths(ws.get("threatened_gate_ids"), ws.get("threatened_branches"), not bool(ws.get("is_wave_active")))
		)
	if ws.has_signal("prep_phase_started"):
		ws.prep_phase_started.connect(func(_w):
			update_threatened_paths(ws.get("threatened_gate_ids"), ws.get("threatened_branches"), true)
		)
	if ws.has_signal("combat_phase_started"):
		ws.combat_phase_started.connect(func(_w):
			_tween_threat_alpha(0.0, 0.90)
		)
	if not bool(ws.get("is_wave_active")):
		update_threatened_paths(ws.get("threatened_gate_ids"), ws.get("threatened_branches"), true)


func _process(delta: float) -> void:
	if _is_castle_mode and (not _animated_glows.is_empty() or not _animated_motes.is_empty()):
		_prop_anim_timer += delta
		if _prop_anim_timer >= 0.055:
			_prop_anim_timer = 0.0
			var now_s := Time.get_ticks_msec() * 0.001
			for g_entry in _animated_glows:
				var g_node := g_entry["node"] as CanvasItem
				if g_node != null and is_instance_valid(g_node):
					g_node.modulate.a = 1.015 + 0.335 * sin(now_s * float(g_entry["speed"]) + float(g_entry["phase"]))
			for m_entry in _animated_motes:
				var m_node := m_entry["node"] as Control
				if m_node != null and is_instance_valid(m_node):
					var p := fmod(now_s * float(m_entry["speed"]) + float(m_entry["phase"]), 1.0)
					m_node.position.y = float(m_entry["base_y"]) - float(m_entry["rise"]) * p
					m_node.modulate.a = sin(p * PI) * 0.85
	if not _is_castle_mode or _tree_occluders.is_empty():
		return
	_tree_occlude_timer += delta
	if _tree_occlude_timer < 0.11:
		return
	var step_dt := _tree_occlude_timer
	_tree_occlude_timer = 0.0
	var actors: Array[Vector2] = []
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.get("is_dead") != true:
			actors.append((e as Node2D).global_position)
	for u in get_tree().get_nodes_in_group("player_units"):
		if is_instance_valid(u) and u.get("is_dead") != true:
			actors.append((u as Node2D).global_position)
	if actors.is_empty() and _faded_tree_indices.is_empty():
		return

	var newly_occluded: Dictionary = {}
	for actor_pos in actors:
		var cx := int(floor(actor_pos.x / TREE_CELL_SIZE))
		var cy := int(floor(actor_pos.y / TREE_CELL_SIZE))
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var key := Vector2i(cx + dx, cy + dy)
				if not _tree_grid.has(key):
					continue
				for ti_var in _tree_grid[key]:
					var ti: int = int(ti_var)
					var entry: Dictionary = _tree_occluders[ti]
					var tpos: Vector2 = entry["pos"]
					if absf(actor_pos.x - tpos.x) <= 44.0 and actor_pos.y <= tpos.y + 8.0 and actor_pos.y >= tpos.y - 82.0:
						newly_occluded[ti] = true

	var step := clampf(step_dt * 12.0, 0.0, 1.0)
	var next_faded: Array[int] = []
	for ti_key in newly_occluded.keys():
		var ti: int = int(ti_key)
		var spr := _tree_occluders[ti]["spr"] as Sprite2D
		if spr != null and is_instance_valid(spr):
			spr.modulate.a = lerpf(spr.modulate.a, 0.34, step)
			next_faded.append(ti)

	for prev_i in _faded_tree_indices:
		if newly_occluded.has(prev_i) or prev_i < 0 or prev_i >= _tree_occluders.size():
			continue
		var spr := _tree_occluders[prev_i]["spr"] as Sprite2D
		if spr != null and is_instance_valid(spr):
			spr.modulate.a = lerpf(spr.modulate.a, 1.0, step)
			if spr.modulate.a < 0.99:
				next_faded.append(prev_i)
			else:
				spr.modulate.a = 1.0

	_faded_tree_indices = next_faded


func is_castle_siege_map() -> bool:
	return _is_castle_mode


func get_castle_center() -> Vector2:
	return CASTLE_CENTER if _is_castle_mode else ARENA_CENTER


func get_world_bounds() -> Rect2:
	if _is_castle_mode:
		return Rect2(CASTLE_ORIGIN, Vector2(float(CASTLE_GRID_COLS * TILE_SIZE.x), float(CASTLE_GRID_ROWS * (TILE_SIZE.y / 2))))
	return Rect2(20.0, 68.0, 920.0, 404.0)


func get_playable_unit_bounds() -> Rect2:
	var wb := get_world_bounds()
	if _is_castle_mode:
		# Keep units and entered enemies inside the visible HUD frame (away from left/right stone pillars & top/bottom bezel).
		return Rect2(wb.position.x + 84.0, wb.position.y + 88.0, wb.size.x - 168.0, wb.size.y - 172.0)
	return Rect2(68.0, 82.0, 824.0, 380.0)


func is_in_unit_detection_zone(world_pos: Vector2, gate_id: String = "") -> bool:
	if not _is_castle_mode or _castle_gates.is_empty():
		return true
	if gate_id != "":
		var g := get_gate_by_id(gate_id)
		var plaza: Vector2 = g.get("plaza_center", CASTLE_CENTER)
		return world_pos.distance_to(plaza) <= CASTLE_DETECTION_RADIUS
	for g in _castle_gates:
		var plaza_g: Vector2 = g.get("plaza_center", CASTLE_CENTER)
		if world_pos.distance_to(plaza_g) <= CASTLE_DETECTION_RADIUS:
			return true
	return false


func get_cached_obstacles() -> Array[Dictionary]:
	return _obstacle_entries


func _is_nav_point_blocked(pt: Vector2, pad: float = 6.0) -> bool:
	if is_point_in_moat_water(pt, pad):
		return true
	if _is_castle_mode and is_inside_tree():
		var castle := get_tree().get_first_node_in_group("royal_castle")
		if castle != null and is_instance_valid(castle) and castle.has_method("push_outside_castle"):
			if (castle.call("push_outside_castle", pt, 0.0) as Vector2).distance_squared_to(pt) > 1.0:
				return true
	for obs in _obstacle_entries:
		var op: Vector2 = obs["pos"]
		var r: float = float(obs["radius"]) + pad
		var diff := pt - op
		if absf(diff.x) <= r and absf(diff.y) <= r and (diff.x * diff.x + (diff.y * 1.35) * (diff.y * 1.35)) < r * r:
			return true
	return false


func _has_clear_nav_line(from_pos: Vector2, to_pos: Vector2) -> bool:
	var dist := from_pos.distance_to(to_pos)
	if dist <= 18.0:
		return true
	var steps := clampi(int(ceil(dist / 28.0)), 2, 16)
	for i in range(1, steps):
		var t := float(i) / float(steps)
		var pt := from_pos.lerp(to_pos, t)
		if _is_nav_point_blocked(pt, 5.0):
			return false
	return true


func _rebuild_nav_grid() -> void:
	var wb := get_world_bounds()
	_nav_origin = wb.position
	_nav_cols = maxi(4, int(ceil(wb.size.x / NAV_CELL_SIZE)))
	_nav_rows = maxi(4, int(ceil(wb.size.y / NAV_CELL_SIZE)))
	_nav_grid = AStarGrid2D.new()
	_nav_grid.region = Rect2i(0, 0, _nav_cols, _nav_rows)
	_nav_grid.cell_size = Vector2(NAV_CELL_SIZE, NAV_CELL_SIZE)
	_nav_grid.offset = _nav_origin + Vector2(NAV_CELL_SIZE * 0.5, NAV_CELL_SIZE * 0.5)
	_nav_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_nav_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav_grid.update()
	for gy in range(_nav_rows):
		for gx in range(_nav_cols):
			var c_pt := _nav_origin + Vector2((float(gx) + 0.5) * NAV_CELL_SIZE, (float(gy) + 0.5) * NAV_CELL_SIZE)
			if _is_nav_point_blocked(c_pt, 4.0):
				_nav_grid.set_point_solid(Vector2i(gx, gy), true)


func _world_to_nav_cell(pos: Vector2) -> Vector2i:
	var gx := clampi(int(floor((pos.x - _nav_origin.x) / NAV_CELL_SIZE)), 0, maxi(0, _nav_cols - 1))
	var gy := clampi(int(floor((pos.y - _nav_origin.y) / NAV_CELL_SIZE)), 0, maxi(0, _nav_rows - 1))
	var c := Vector2i(gx, gy)
	if _nav_grid == null or not _nav_grid.is_point_solid(c):
		return c
	var best_c := c
	var best_d := INF
	for r in range(1, 5):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				var nc := Vector2i(clampi(gx + dx, 0, _nav_cols - 1), clampi(gy + dy, 0, _nav_rows - 1))
				if not _nav_grid.is_point_solid(nc):
					var w_pt := _nav_grid.get_point_position(nc)
					var d2 := pos.distance_squared_to(w_pt)
					if d2 < best_d:
						best_d = d2
						best_c = nc
		if best_d < INF:
			return best_c
	return best_c


func find_nav_direction(from_pos: Vector2, to_pos: Vector2) -> Vector2:
	var raw := to_pos - from_pos
	if raw.length_squared() <= 9.0:
		return Vector2.ZERO
	var direct := raw.normalized()
	if _has_clear_nav_line(from_pos, to_pos):
		return direct
	if _nav_grid == null or _nav_cols <= 0:
		_rebuild_nav_grid()
	if _nav_grid == null:
		return direct
	var c0 := _world_to_nav_cell(from_pos)
	var c1 := _world_to_nav_cell(to_pos)
	if c0 == c1:
		return direct
	var path: PackedVector2Array = _nav_grid.get_point_path(c0, c1)
	if path.size() < 2:
		return direct
	# Pick farthest line-of-sight waypoint along A* path for smooth corner cutting
	var chosen_wp: Vector2 = path[1]
	var max_look := mini(path.size() - 1, 5)
	for i in range(max_look, 0, -1):
		if _has_clear_nav_line(from_pos, path[i]):
			chosen_wp = path[i]
			break
	var to_wp := chosen_wp - from_pos
	return to_wp.normalized() if to_wp.length_squared() > 4.0 else direct


func get_gate_configs() -> Array[Dictionary]:
	return _castle_gates


func get_gate_by_id(gate_id: String) -> Dictionary:
	for g in _castle_gates:
		if str(g.get("id", "")) == gate_id:
			return g
	return _castle_gates[0] if not _castle_gates.is_empty() else {}


func get_enemy_spawn_points() -> Array[Vector2]:
	return enemy_spawn_points


func get_path_count() -> int:
	return _castle_gates.size() if _is_castle_mode else _current_path_count


func get_branch_tier() -> int:
	return _branch_tier


func get_total_branch_count() -> int:
	if not _is_castle_mode:
		return _current_path_count
	var total := 0
	for g in _castle_gates:
		var br: Array = g.get("branches", [])
		total += maxi(1, br.size())
	return maxi(2, total)


static func build_arc_polygon(gate_cfg: Dictionary, steps: int = 18) -> PackedVector2Array:
	var pts := PackedVector2Array()
	if gate_cfg.is_empty():
		return pts
	var c: Vector2 = gate_cfg.get("arc_center", Vector2.ZERO)
	var r_in: float = float(gate_cfg.get("arc_inner_r", 110.0))
	var r_out: float = float(gate_cfg.get("arc_outer_r", 250.0))
	var a0: float = deg_to_rad(float(gate_cfg.get("arc_start_deg", 120.0)))
	var a1: float = deg_to_rad(float(gate_cfg.get("arc_end_deg", 196.0)))
	var iso_y: float = float(gate_cfg.get("arc_iso_y", 0.58))
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var ang := lerpf(a0, a1, t)
		pts.append(c + Vector2(cos(ang) * r_out, sin(ang) * r_out * iso_y))
	for i in range(steps, -1, -1):
		var t := float(i) / float(steps)
		var ang := lerpf(a0, a1, t)
		pts.append(c + Vector2(cos(ang) * r_in, sin(ang) * r_in * iso_y))
	return pts


static func is_point_in_arc(pos: Vector2, gate_cfg: Dictionary, pad_r: float = 0.0, pad_deg: float = 0.0) -> bool:
	if gate_cfg.is_empty():
		return false
	var c: Vector2 = gate_cfg.get("arc_center", Vector2.ZERO)
	var r_in: float = maxf(8.0, float(gate_cfg.get("arc_inner_r", 110.0)) - pad_r)
	var r_out: float = float(gate_cfg.get("arc_outer_r", 250.0)) + pad_r
	var a0: float = float(gate_cfg.get("arc_start_deg", 120.0)) - pad_deg
	var a1: float = float(gate_cfg.get("arc_end_deg", 196.0)) + pad_deg
	var iso_y: float = maxf(0.1, float(gate_cfg.get("arc_iso_y", 0.58)))
	var rel := Vector2(pos.x - c.x, (pos.y - c.y) / iso_y)
	var r := rel.length()
	if r < r_in or r > r_out:
		return false
	var deg := rad_to_deg(atan2(rel.y, rel.x))
	var mid := (a0 + a1) * 0.5
	var half_span := (a1 - a0) * 0.5
	var diff := rad_to_deg(angle_difference(deg_to_rad(mid), deg_to_rad(deg)))
	return absf(diff) <= half_span


static func clamp_point_to_arc(pos: Vector2, gate_cfg: Dictionary, inset_r: float = 8.0, inset_deg: float = 2.0) -> Vector2:
	if gate_cfg.is_empty():
		return pos
	var c: Vector2 = gate_cfg.get("arc_center", Vector2.ZERO)
	var r_in: float = float(gate_cfg.get("arc_inner_r", 110.0)) + inset_r
	var r_out: float = maxf(r_in + 4.0, float(gate_cfg.get("arc_outer_r", 250.0)) - inset_r)
	var a0: float = float(gate_cfg.get("arc_start_deg", 120.0)) + inset_deg
	var a1: float = maxf(a0 + 2.0, float(gate_cfg.get("arc_end_deg", 196.0)) - inset_deg)
	var iso_y: float = maxf(0.1, float(gate_cfg.get("arc_iso_y", 0.58)))
	var rel := Vector2(pos.x - c.x, (pos.y - c.y) / iso_y)
	var r := clampf(rel.length(), r_in, r_out)
	var deg := rad_to_deg(atan2(rel.y, rel.x))
	var mid := (a0 + a1) * 0.5
	var half_span := (a1 - a0) * 0.5
	var diff := clampf(rad_to_deg(angle_difference(deg_to_rad(mid), deg_to_rad(deg))), -half_span, half_span)
	var clamped_rad := deg_to_rad(mid + diff)
	return c + Vector2(cos(clamped_rad) * r, sin(clamped_rad) * r * iso_y)


func is_on_any_bridge(world_pos: Vector2, half_width: float = 26.0) -> bool:
	for g in _castle_gates:
		var a: Vector2 = g.get("gate_anchor", Vector2.ZERO)
		var b: Vector2 = g.get("bridge_outer", Vector2.ZERO)
		var closest := Geometry2D.get_closest_point_to_segment(world_pos, a, b)
		if world_pos.distance_to(closest) <= half_width:
			return true
	return false


static func _moat_shape_distance(rel: Vector2) -> float:
	var nx := absf(rel.x) / 1.82
	var ny := absf(rel.y)
	return maxf((nx + ny) * 0.78, maxf(nx * 1.12, ny * 1.12))


static func _point_at_moat_distance(ang: float, target_d: float) -> Vector2:
	var dir := Vector2(cos(ang), sin(ang))
	var unit_d := maxf(0.001, _moat_shape_distance(dir))
	return MOAT_CENTER + dir * (target_d / unit_d)


func is_point_in_moat_water(world_pos: Vector2, margin_px: float = 0.0) -> bool:
	if not _is_castle_mode:
		return false
	if is_on_any_bridge(world_pos, 26.0 - minf(margin_px, 8.0)):
		return false
	var d := _moat_shape_distance(world_pos - MOAT_CENTER)
	return d >= (MOAT_WATER_IN_D - margin_px) and d <= (MOAT_WATER_OUT_D + margin_px)


func push_outside_moat(world_pos: Vector2, out_margin: float = 12.0) -> Vector2:
	if not is_point_in_moat_water(world_pos, 2.0):
		return world_pos
	var rel := world_pos - MOAT_CENTER
	if rel.length_squared() < 1.0:
		return _point_at_moat_distance(PI * 0.5, MOAT_BANK_OUT_D + out_margin)
	var ang := atan2(rel.y, rel.x)
	return _point_at_moat_distance(ang, MOAT_BANK_OUT_D + out_margin)


func _check_is_castle_mode() -> bool:
	var bm := get_node_or_null("../BoardManager")
	if bm != null and bm.get("training_mode") == true:
		return false
	if GameConfig.mode == GameConfig.MODE_TOWER:
		return false
	return true


func _setup_tile_layer() -> void:
	if _ground_layer != null and is_instance_valid(_ground_layer):
		return

	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_STACKED
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = TILE_SIZE

	_add_wang_atlas_source(tileset, 0, ISO_FLAT_GRASS_SHEET)
	_add_wang_atlas_source(tileset, 1, ISO_FLAT_STONE_SHEET)
	_add_meadow_variant_source(tileset, 2, ISO_MEADOW_VARIANTS)

	_ground_layer = TileMapLayer.new()
	_ground_layer.name = "GroundLayer"
	_ground_layer.position = CLASSIC_ORIGIN
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer.tile_set = tileset
	add_child(_ground_layer)

	_moat_root = Node2D.new()
	_moat_root.name = "MoatAndBridges"
	_moat_root.z_index = 2
	add_child(_moat_root)


func _add_wang_atlas_source(tileset: TileSet, source_id: int, tex_path: String) -> void:
	if not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		return
	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = TILE_SIZE
	for row in range(4):
		for col in range(4):
			atlas.create_tile(Vector2i(col, row))
	tileset.add_source(atlas, source_id)


func _add_meadow_variant_source(tileset: TileSet, source_id: int, tex_path: String) -> void:
	if not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		return
	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = TILE_SIZE
	for col in range(4):
		atlas.create_tile(Vector2i(col, 0))
	tileset.add_source(atlas, source_id)


func generate_map(seed_override: int = 0, path_count_override: int = 0) -> void:
	if _ground_layer == null:
		_setup_tile_layer()
	_ground_layer.clear()
	_clear_moat_visuals()
	_animated_glows.clear()
	_animated_motes.clear()

	if seed_override != 0:
		_active_map_seed = seed_override
	elif _active_map_seed == 0:
		_rng.randomize()
		_active_map_seed = int(_rng.randi()) | 1
	_rng.seed = _active_map_seed

	_is_castle_mode = _check_is_castle_mode()
	if _is_castle_mode:
		_generate_castle_siege_map(path_count_override)
	else:
		_generate_classic_map(path_count_override)
	_sync_arena_walls()
	_rebuild_nav_grid()
	_rebuild_nav_grid.call_deferred()


func _clear_moat_visuals() -> void:
	if _moat_root == null:
		return
	for ch in _moat_root.get_children():
		ch.queue_free()


func _sync_arena_walls() -> void:
	var walls := get_node_or_null("../ArenaWalls/CollisionPolygon2D") as CollisionPolygon2D
	if walls == null:
		return
	var b := get_world_bounds()
	walls.polygon = PackedVector2Array([
		b.position,
		Vector2(b.end.x, b.position.y),
		b.end,
		Vector2(b.position.x, b.end.y),
	])


func _generate_classic_map(path_count_override: int = 0) -> void:
	_castle_gates.clear()
	_ground_layer.visible = true
	if _castle_terrain_rect != null and is_instance_valid(_castle_terrain_rect):
		_castle_terrain_rect.visible = false
	_ground_layer.position = CLASSIC_ORIGIN
	_build_classic_procedural_paths(path_count_override)

	var vw: int = CLASSIC_GRID_COLS * 2 + 3
	var vh: int = CLASSIC_GRID_ROWS + 2
	var verts: Array[int] = []
	verts.resize(vw * vh)
	verts.fill(TERRAIN_GRASS)

	for vy_idx in range(vh):
		var vy: int = vy_idx - 1
		for vx_idx in range(vw):
			var vx: int = vx_idx - 1
			var world_pos: Vector2 = CLASSIC_ORIGIN + Vector2(float(vx) * 24.0, float(vy) * 12.0)
			var dx: float = absf(world_pos.x - ARENA_CENTER.x)
			var dy: float = absf(world_pos.y - ARENA_CENTER.y)
			var iso_d: float = dx + dy * 2.0
			var on_road: bool = _dist_to_paths_iso(world_pos) <= 28.0
			var terrain: int = TERRAIN_GRASS
			if iso_d <= 200.0:
				terrain = TERRAIN_FLAGSTONE
			elif iso_d <= 272.0 or on_road:
				terrain = TERRAIN_COBBLE
			verts[vy_idx * vw + vx_idx] = terrain

	_paint_wang_tiles(CLASSIC_GRID_COLS, CLASSIC_GRID_ROWS, vw, verts)
	_populate_classic_props()


func _generate_castle_siege_map(branch_tier_override: int = 0) -> void:
	_ground_layer.visible = false
	_ground_layer.position = CASTLE_ORIGIN
	_current_path_count = MAX_CASTLE_GATES
	_branch_tier = clampi(branch_tier_override if branch_tier_override > 0 else _branch_tier, 1, MAX_BRANCHES_PER_GATE)
	_build_castle_gates(_branch_tier)
	_build_castle_terrain_surface()
	_build_moat_and_bridges()
	_populate_castle_forest_props()

	var castle := get_tree().get_first_node_in_group("royal_castle")
	if castle != null and castle.has_method("register_gate_configs"):
		castle.register_gate_configs(_castle_gates)


func _build_castle_terrain_surface() -> void:
	var b := get_world_bounds()
	var bake_size := Vector2i(int(round(b.size.x / 2.5)), int(round(b.size.y / 2.5)))
	if _castle_bake_vp == null or not is_instance_valid(_castle_bake_vp):
		_castle_bake_vp = SubViewport.new()
		_castle_bake_vp.name = "CastleTerrainBakeVP"
		_castle_bake_vp.size = bake_size
		_castle_bake_vp.transparent_bg = true
		_castle_bake_vp.disable_3d = true
		_castle_bake_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
		_castle_bake_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(_castle_bake_vp)

		_castle_bake_rect = ColorRect.new()
		_castle_bake_rect.position = Vector2.ZERO
		_castle_bake_rect.size = Vector2(bake_size)
		_castle_bake_rect.color = Color.WHITE
		var bake_sh := Shader.new()
		bake_sh.code = CASTLE_TERRAIN_BAKE_SHADER
		var bake_mat := ShaderMaterial.new()
		bake_mat.shader = bake_sh
		_castle_bake_rect.material = bake_mat
		_castle_bake_vp.add_child(_castle_bake_rect)

	if _castle_terrain_rect == null or not is_instance_valid(_castle_terrain_rect):
		_castle_terrain_rect = ColorRect.new()
		_castle_terrain_rect.name = "CastleTerrainSurface"
		_castle_terrain_rect.color = Color.WHITE
		_castle_terrain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_castle_terrain_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_castle_terrain_rect.z_index = -9
		var sh := Shader.new()
		sh.code = CASTLE_TERRAIN_LIVE_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = sh
		_castle_terrain_rect.material = mat
		add_child(_castle_terrain_rect)

	_castle_terrain_rect.visible = true
	_castle_terrain_rect.position = b.position
	_castle_terrain_rect.size = b.size

	var seg_a: Array[Vector2] = []
	var seg_b: Array[Vector2] = []
	for path_arr in _generated_paths:
		var pts: Array = path_arr
		for i in range(pts.size() - 1):
			if seg_a.size() >= 72:
				break
			var a := pts[i] as Vector2
			var b_pt := pts[i + 1] as Vector2
			if _moat_shape_distance(a - MOAT_CENTER) < 165.0 and _moat_shape_distance(b_pt - MOAT_CENTER) < 165.0:
				continue
			seg_a.append(a)
			seg_b.append(b_pt)
	var count := seg_a.size()
	while seg_a.size() < 72:
		seg_a.append(Vector2(-9999.0, -9999.0))
		seg_b.append(Vector2(-9999.0, -9999.0))

	if _castle_bake_rect != null and _castle_bake_rect.material is ShaderMaterial:
		var b_mat := _castle_bake_rect.material as ShaderMaterial
		b_mat.set_shader_parameter("box_origin", b.position)
		b_mat.set_shader_parameter("box_size", b.size)
		b_mat.set_shader_parameter("moat_center", MOAT_CENTER)
		b_mat.set_shader_parameter("road_a", seg_a)
		b_mat.set_shader_parameter("road_b", seg_b)
		b_mat.set_shader_parameter("road_count", count)
		_castle_bake_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	var t_mat := _castle_terrain_rect.material as ShaderMaterial
	if t_mat != null:
		t_mat.set_shader_parameter("baked_terrain_tex", _castle_bake_vp.get_texture())
		t_mat.set_shader_parameter("box_origin", b.position)
		t_mat.set_shader_parameter("box_size", b.size)
		t_mat.set_shader_parameter("moat_center", MOAT_CENTER)
		t_mat.set_shader_parameter("water_tex", TEX_MOAT_WATER)
	var ws := get_tree().get_first_node_in_group("wave_spawner") if is_inside_tree() else null
	if ws != null:
		update_threatened_paths(ws.get("threatened_gate_ids"), ws.get("threatened_branches"), not bool(ws.get("is_wave_active")))


func _tween_threat_alpha(target_a: float, dur: float) -> void:
	if _threat_alpha_tween != null and _threat_alpha_tween.is_valid():
		_threat_alpha_tween.kill()
	if _castle_terrain_rect == null or not is_instance_valid(_castle_terrain_rect):
		_threat_alpha = target_a
		return
	var t_mat := _castle_terrain_rect.material as ShaderMaterial
	if t_mat == null:
		_threat_alpha = target_a
		return
	if dur <= 0.01:
		_threat_alpha = target_a
		t_mat.set_shader_parameter("threat_alpha", target_a)
		return
	var start_a := _threat_alpha
	_threat_alpha_tween = create_tween()
	_threat_alpha_tween.set_ignore_time_scale(true)
	_threat_alpha_tween.tween_method(func(v: float):
		_threat_alpha = v
		if is_instance_valid(t_mat):
			t_mat.set_shader_parameter("threat_alpha", v)
	, start_a, target_a, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func update_threatened_paths(gate_ids_var: Variant, branches_var: Variant, show_now: bool = true) -> void:
	if not _is_castle_mode or _castle_terrain_rect == null or not is_instance_valid(_castle_terrain_rect):
		return
	var t_mat := _castle_terrain_rect.material as ShaderMaterial
	if t_mat == null:
		return
	var t_a: Array[Vector2] = []
	var t_b: Array[Vector2] = []
	var p_a: Array[float] = []
	var p_b: Array[float] = []
	var gate_ids: Array = gate_ids_var if gate_ids_var is Array else []
	var branches_map: Dictionary = branches_var if branches_var is Dictionary else {}
	for raw_gid in gate_ids:
		var gid := str(raw_gid)
		var g := get_gate_by_id(gid)
		if g.is_empty():
			continue
		var branches: Array = g.get("branches", [])
		var active_indices: Array = branches_map.get(gid, [])
		if active_indices.is_empty() and not branches.is_empty():
			active_indices = [0]
		for raw_bi in active_indices:
			var bi := int(raw_bi)
			if bi < 0 or bi >= branches.size():
				continue
			var pts: Array = (branches[bi] as Dictionary).get("road_pts", [])
			if pts.size() < 2:
				continue
			var denom := float(maxi(1, pts.size() - 1))
			for i in range(pts.size() - 1):
				if t_a.size() >= 72:
					break
				var a := pts[i] as Vector2
				var b_pt := pts[i + 1] as Vector2
				if _moat_shape_distance(a - MOAT_CENTER) < 130.0 and _moat_shape_distance(b_pt - MOAT_CENTER) < 130.0:
					continue
				t_a.append(a)
				t_b.append(b_pt)
				p_a.append(float(i) / denom)
				p_b.append(float(i + 1) / denom)
	var t_cnt := t_a.size()
	while t_a.size() < 72:
		t_a.append(Vector2(-9999.0, -9999.0))
		t_b.append(Vector2(-9999.0, -9999.0))
		p_a.append(0.0)
		p_b.append(0.0)
	t_mat.set_shader_parameter("threat_a", t_a)
	t_mat.set_shader_parameter("threat_b", t_b)
	t_mat.set_shader_parameter("threat_prog_a", p_a)
	t_mat.set_shader_parameter("threat_prog_b", p_b)
	t_mat.set_shader_parameter("threat_count", t_cnt)
	if show_now and t_cnt > 0:
		_tween_threat_alpha(1.0, 0.20)
	elif not show_now:
		_tween_threat_alpha(0.0, 0.25)


func _paint_wang_tiles(cols: int, rows: int, vw: int, verts: Array[int]) -> void:
	# Buffer Flagstone away from Grass by at least 1 Cobble vertex step so Wang lookup never mixes 0 and 2
	for gy in range(rows):
		for gx in range(cols):
			var cx: int = 2 * gx + (gy % 2)
			var cy: int = gy
			var v_idxs: Array[int] = [
				(cy) * vw + (cx + 1),
				(cy + 1) * vw + (cx + 2),
				(cy + 1) * vw + (cx),
				(cy + 2) * vw + (cx + 1),
			]
			var has_flagstone := false
			var has_grass := false
			for vi in v_idxs:
				if verts[vi] == TERRAIN_FLAGSTONE:
					has_flagstone = true
				elif verts[vi] == TERRAIN_GRASS:
					has_grass = true
			if has_flagstone and has_grass:
				for vi in v_idxs:
					if verts[vi] == TERRAIN_GRASS:
						verts[vi] = TERRAIN_COBBLE

	for gy in range(rows):
		for gx in range(cols):
			var cx: int = 2 * gx + (gy % 2)
			var cy: int = gy
			var nw_t: int = verts[(cy) * vw + (cx + 1)]
			var ne_t: int = verts[(cy + 1) * vw + (cx + 2)]
			var sw_t: int = verts[(cy + 1) * vw + (cx)]
			var se_t: int = verts[(cy + 2) * vw + (cx + 1)]

			var uses_stone_sheet: bool = (nw_t == TERRAIN_FLAGSTONE or ne_t == TERRAIN_FLAGSTONE or sw_t == TERRAIN_FLAGSTONE or se_t == TERRAIN_FLAGSTONE)
			var source_id: int = 1 if uses_stone_sheet else 0
			var primary_terrain: int = TERRAIN_FLAGSTONE if uses_stone_sheet else TERRAIN_GRASS

			var b_nw: int = 1 if nw_t == primary_terrain else 0
			var b_ne: int = 1 if ne_t == primary_terrain else 0
			var b_sw: int = 1 if sw_t == primary_terrain else 0
			var b_se: int = 1 if se_t == primary_terrain else 0
			var wang: int = (b_nw << 3) | (b_ne << 2) | (b_sw << 1) | b_se

			var atlas_coord: Vector2i = Vector2i(wang % 4, int(wang / 4))
			if source_id == 0 and wang == 15 and _ground_layer.tile_set.has_source(2):
				var h: int = abs((gx * 73856093) ^ (gy * 19349663)) % 16
				if h >= 6:
					var v_idx: int = (h - 6) % 4
					_ground_layer.set_cell(Vector2i(gx, gy), 2, Vector2i(v_idx, 0))
					continue
			_ground_layer.set_cell(Vector2i(gx, gy), source_id, atlas_coord)


func _make_gate_junction_rng(gate_side: int, salt: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash([_active_map_seed, gate_side, salt])
	return r


func _build_castle_procedural_branch(gate_side: int, branch_idx: int, junc: Vector2, pre_bridge: Vector2, bridge_outer: Vector2, gate_anchor: Vector2) -> Dictionary:
	var br := _make_gate_junction_rng(gate_side, 100 + branch_idx * 37)
	var pts: Array[Vector2] = []
	var spawn_pos := Vector2.ZERO
	if branch_idx == 0:
		# Branch 1 (Mid West / East)
		var sx: float = -150.0 if gate_side < 0 else 2550.0
		var sy: float = br.randf_range(640.0, 820.0)
		var off_x: float = -240.0 if gate_side < 0 else 2640.0
		var off_y: float = clampf(sy + br.randf_range(-18.0, 18.0), 600.0, 860.0)
		spawn_pos = Vector2(sx, sy)
		pts.append(Vector2(off_x, off_y))
		pts.append(spawn_pos)
		var wave_sign: float = -1.0 if br.randf() < 0.5 else 1.0
		var amp: float = br.randf_range(34.0, 76.0)
		for t in [0.27, 0.53, 0.78]:
			var base: Vector2 = spawn_pos.lerp(junc, t)
			var bend: float = sin(t * PI * 1.45) * amp * wave_sign + br.randf_range(-20.0, 20.0)
			var wy: float = clampf(base.y + bend, 520.0, 880.0)
			var wp := Vector2(base.x + br.randf_range(-20.0, 20.0), wy)
			if _moat_shape_distance(wp - MOAT_CENTER) < (MOAT_BANK_OUT_D + 55.0):
				wp.y = maxf(wp.y, 645.0)
			pts.append(wp)
	elif branch_idx == 1:
		# Branch 2 (Bottom Left / Right)
		var sx_s: float = br.randf_range(380.0, 680.0) if gate_side < 0 else br.randf_range(1720.0, 2020.0)
		var off_xs: float = clampf(sx_s + (gate_side * br.randf_range(30.0, 70.0)), 180.0, 2220.0)
		spawn_pos = Vector2(sx_s, 1390.0)
		pts.append(Vector2(off_xs, 1492.0))
		pts.append(spawn_pos)
		var wave_sign_s: float = -1.0 if br.randf() < 0.5 else 1.0
		var amp_s: float = br.randf_range(34.0, 78.0)
		for t in [0.26, 0.52, 0.77]:
			var base_s: Vector2 = spawn_pos.lerp(junc, t)
			var bend_s: float = sin(t * PI * 1.5) * amp_s * wave_sign_s + br.randf_range(-20.0, 20.0)
			var wx: float = clampf(base_s.x + bend_s, 220.0, 1020.0) if gate_side < 0 else clampf(base_s.x + bend_s, 1380.0, 2180.0)
			pts.append(Vector2(wx, base_s.y + br.randf_range(-16.0, 16.0)))
	elif branch_idx == 2:
		# Branch 3 (Upper-Side Left / Right, high flank without going to the very top edge)
		var sx_u: float = -150.0 if gate_side < 0 else 2550.0
		var sy_u: float = br.randf_range(265.0, 410.0)
		var off_xu: float = -240.0 if gate_side < 0 else 2640.0
		var off_yu: float = clampf(sy_u + br.randf_range(-16.0, 16.0), 235.0, 435.0)
		spawn_pos = Vector2(sx_u, sy_u)
		pts.append(Vector2(off_xu, off_yu))
		pts.append(spawn_pos)
		var wave_sign_u: float = -1.0 if br.randf() < 0.5 else 1.0
		var amp_u: float = br.randf_range(26.0, 58.0)
		for t in [0.27, 0.54, 0.79]:
			var base_u: Vector2 = spawn_pos.lerp(junc, t)
			var bend_u: float = sin(t * PI * 1.35) * amp_u * wave_sign_u + br.randf_range(-16.0, 16.0)
			var wy_u: float = clampf(base_u.y + bend_u, 220.0, 620.0)
			var wx_u: float = base_u.x + br.randf_range(-18.0, 18.0)
			var wp_u := Vector2(wx_u, wy_u)
			if _moat_shape_distance(wp_u - MOAT_CENTER) < (MOAT_BANK_OUT_D + 62.0):
				wp_u.x = minf(wp_u.x, MOAT_CENTER.x - 490.0) if gate_side < 0 else maxf(wp_u.x, MOAT_CENTER.x + 490.0)
			pts.append(wp_u)
	else:
		# Branch 4 (Lower-Corner West / East)
		var sx_l: float = -150.0 if gate_side < 0 else 2550.0
		var sy_l: float = br.randf_range(980.0, 1180.0)
		var off_xl: float = -240.0 if gate_side < 0 else 2640.0
		var off_yl: float = clampf(sy_l + br.randf_range(-20.0, 20.0), 940.0, 1220.0)
		spawn_pos = Vector2(sx_l, sy_l)
		pts.append(Vector2(off_xl, off_yl))
		pts.append(spawn_pos)
		var wave_sign_l: float = -1.0 if br.randf() < 0.5 else 1.0
		var amp_l: float = br.randf_range(34.0, 74.0)
		for t in [0.27, 0.54, 0.78]:
			var base_l: Vector2 = spawn_pos.lerp(junc, t)
			var bend_l: float = sin(t * PI * 1.45) * amp_l * wave_sign_l + br.randf_range(-20.0, 20.0)
			var wy_l: float = clampf(base_l.y + bend_l, 660.0, 1240.0)
			pts.append(Vector2(base_l.x + br.randf_range(-20.0, 20.0), wy_l))
	pts.append(junc)
	pts.append(pre_bridge)
	pts.append(bridge_outer)
	pts.append(gate_anchor)
	return {
		"spawn_pos": spawn_pos,
		"road_pts": pts,
	}


func _build_castle_gates(branch_tier: int) -> void:
	_castle_gates.clear()
	enemy_spawn_points.clear()
	_generated_paths.clear()

	var sw_anchor := Vector2(1125.0, 481.0)
	var sw_bridge := Vector2(985.0, 565.0)
	var sw_jr := _make_gate_junction_rng(-1, 7)
	var sw_junc := Vector2(sw_jr.randf_range(735.0, 810.0), sw_jr.randf_range(615.0, 670.0))
	var sw_pre := Vector2(890.0 + sw_jr.randf_range(-10.0, 10.0), 616.0 + sw_jr.randf_range(-12.0, 12.0))

	var se_anchor := Vector2(1275.0, 477.0)
	var se_bridge := Vector2(1415.0, 565.0)
	var se_jr := _make_gate_junction_rng(1, 7)
	var se_junc := Vector2(se_jr.randf_range(1590.0, 1665.0), se_jr.randf_range(615.0, 670.0))
	var se_pre := Vector2(1510.0 + se_jr.randf_range(-10.0, 10.0), 616.0 + se_jr.randf_range(-12.0, 12.0))

	var sw_b0 := _build_castle_procedural_branch(-1, 0, sw_junc, sw_pre, sw_bridge, sw_anchor)
	var se_b0 := _build_castle_procedural_branch(1, 0, se_junc, se_pre, se_bridge, se_anchor)
	var sw_branches: Array = [sw_b0]
	var se_branches: Array = [se_b0]
	var capped_tier := clampi(branch_tier, 1, MAX_BRANCHES_PER_GATE)
	for bi in range(1, capped_tier):
		sw_branches.append(_build_castle_procedural_branch(-1, bi, sw_junc, sw_pre, sw_bridge, sw_anchor))
		se_branches.append(_build_castle_procedural_branch(1, bi, se_junc, se_pre, se_bridge, se_anchor))

	var is_multi_branch := capped_tier >= 2
	var sw_def := {
		"id": "sw_gate",
		"label": "SW GATE",
		"gate_anchor": Vector2(1125.0, 481.0),
		"bridge_outer": Vector2(985.0, 565.0),
		"plaza_center": Vector2(860.0, 590.0),
		"arc_center": Vector2(1018.0, 545.0),
		"arc_inner_r": 92.0 if is_multi_branch else 100.0,
		"arc_outer_r": 348.0 if is_multi_branch else 296.0,
		"arc_start_deg": 104.0 if is_multi_branch else 112.0,
		"arc_end_deg": 216.0 if is_multi_branch else 206.0,
		"arc_iso_y": 0.58,
		"deploy_rect": Rect2(660.0, 455.0, 360.0, 260.0) if is_multi_branch else Rect2(700.0, 475.0, 310.0, 220.0),
		"sector_min": Vector2(36.0, 120.0),
		"sector_max": Vector2(1195.0, 1395.0 if is_multi_branch else 1300.0),
		"cam_prep_pos": Vector2(875.0, 640.0),
		"cam_combat_pos": Vector2(915.0, 595.0),
		"spawn_pos": sw_b0["spawn_pos"],
		"branches": sw_branches,
	}
	var se_def := {
		"id": "se_gate",
		"label": "SE GATE",
		"gate_anchor": Vector2(1275.0, 477.0),
		"bridge_outer": Vector2(1415.0, 565.0),
		"plaza_center": Vector2(1540.0, 590.0),
		"arc_center": Vector2(1382.0, 545.0),
		"arc_inner_r": 92.0 if is_multi_branch else 100.0,
		"arc_outer_r": 348.0 if is_multi_branch else 296.0,
		"arc_start_deg": -36.0 if is_multi_branch else -26.0,
		"arc_end_deg": 76.0 if is_multi_branch else 68.0,
		"arc_iso_y": 0.58,
		"deploy_rect": Rect2(1380.0, 455.0, 360.0, 260.0) if is_multi_branch else Rect2(1390.0, 475.0, 310.0, 220.0),
		"sector_min": Vector2(1205.0, 120.0),
		"sector_max": Vector2(2364.0, 1395.0 if is_multi_branch else 1300.0),
		"cam_prep_pos": Vector2(1525.0, 640.0),
		"cam_combat_pos": Vector2(1485.0, 595.0),
		"spawn_pos": se_b0["spawn_pos"],
		"branches": se_branches,
	}
	sw_def["arc_poly"] = build_arc_polygon(sw_def)
	se_def["arc_poly"] = build_arc_polygon(se_def)

	for g in [sw_def, se_def]:
		_castle_gates.append(g)
		for b in g["branches"]:
			enemy_spawn_points.append(b["spawn_pos"] as Vector2)
			_generated_paths.append(b["road_pts"])


func _is_in_any_gate_plaza(pos: Vector2, pad: float = 0.0) -> bool:
	for g in _castle_gates:
		if is_point_in_arc(pos, g, pad, clampf(pad * 0.25, 0.0, 12.0)):
			return true
	return false


func _build_moat_and_bridges() -> void:
	if _moat_root == null:
		return

	# Compute bridge angular openings so continuous moat walls follow the angled octagon moat outline
	var bridge_angles: Array[float] = []
	for g in _castle_gates:
		var outer_pt: Vector2 = g["bridge_outer"]
		var inner_pt: Vector2 = g["gate_anchor"]
		var mid := outer_pt.lerp(inner_pt, 0.5) - MOAT_CENTER
		var ang := atan2(mid.y, mid.x)
		if ang < 0.0:
			ang += TAU
		bridge_angles.append(ang)
		_create_stone_bridge_visual(str(g.get("id", "")), inner_pt, outer_pt)
	bridge_angles.sort()

	# Continuous gapless CollisionPolygon2D water barrier walls between bridge corridors
	var bridge_gap := 0.22
	for bi in range(bridge_angles.size()):
		var start_a := bridge_angles[bi] + bridge_gap
		var next_a := bridge_angles[(bi + 1) % bridge_angles.size()]
		if bi + 1 == bridge_angles.size():
			next_a += TAU
		var end_a := next_a - bridge_gap
		if end_a <= start_a + 0.06:
			continue
		var seg_steps := maxi(8, int(ceil((end_a - start_a) / 0.12)))
		var poly := PackedVector2Array()
		for s in range(seg_steps + 1):
			var a := lerpf(start_a, end_a, float(s) / float(seg_steps))
			poly.append(_point_at_moat_distance(a, MOAT_WATER_OUT_D + 5.0))
		for s in range(seg_steps, -1, -1):
			var a := lerpf(start_a, end_a, float(s) / float(seg_steps))
			poly.append(_point_at_moat_distance(a, MOAT_WATER_IN_D - 5.0))
		var wall := StaticBody2D.new()
		wall.name = "MoatWaterBarrier_%d" % bi
		wall.add_to_group("map_prop_bodies")
		wall.add_to_group("moat_barriers")
		wall.collision_layer = 1
		wall.collision_mask = 0
		var col := CollisionPolygon2D.new()
		col.polygon = poly
		wall.add_child(col)
		_moat_root.add_child(wall)


func _create_stone_bridge_visual(gate_id: String, inner_pt: Vector2, outer_pt: Vector2) -> void:
	var spr := Sprite2D.new()
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.z_index = 6
	if gate_id == "w_gate" or gate_id == "e_gate":
		spr.texture = TEX_BRIDGE_EW
		spr.position = inner_pt.lerp(outer_pt, 0.5) + Vector2(0.0, 2.0)
		spr.scale = Vector2(1.12, 1.45)
	else:
		spr.texture = TEX_BRIDGE_SW
		spr.flip_h = (gate_id == "se_gate")
		spr.position = inner_pt.lerp(outer_pt, 0.5) + Vector2(0.0, 4.0)
		spr.scale = Vector2(1.42, 1.38)
	_moat_root.add_child(spr)


func _build_classic_procedural_paths(path_count_override: int = 0) -> void:
	enemy_spawn_points.clear()
	_generated_paths.clear()

	var dirs: Array[String] = ["west_upper", "east_lower", "north_west", "south_east", "west_lower", "east_upper"]
	for i in range(dirs.size() - 1, 0, -1):
		var j: int = _rng.randi() % (i + 1)
		var tmp := dirs[i]
		dirs[i] = dirs[j]
		dirs[j] = tmp

	if path_count_override > 0:
		_current_path_count = clampi(maxi(_current_path_count, path_count_override), DEFAULT_INITIAL_PATHS, MAX_PROCEDURAL_PATHS)
	else:
		_current_path_count = clampi(_current_path_count, DEFAULT_INITIAL_PATHS, MAX_PROCEDURAL_PATHS)

	for idx in range(_current_path_count):
		var d: String = dirs[idx]
		var pts: Array[Vector2] = []
		var spawn_pt := Vector2.ZERO
		match d:
			"west_upper":
				var wy: float = _rng.randf_range(135.0, 215.0)
				var wmid_y: float = clampf(wy + _rng.randf_range(-28.0, 28.0), 115.0, 240.0)
				spawn_pt = Vector2(-98.0, wy)
				pts = [Vector2(-220.0, wy), spawn_pt, Vector2(180.0, wmid_y), Vector2(360.0, ARENA_CENTER.y + _rng.randf_range(-25.0, 10.0))]
			"west_lower":
				var wly: float = _rng.randf_range(295.0, 390.0)
				var wlmid_y: float = clampf(wly + _rng.randf_range(-28.0, 28.0), 265.0, 415.0)
				spawn_pt = Vector2(-98.0, wly)
				pts = [Vector2(-220.0, wly), spawn_pt, Vector2(180.0, wlmid_y), Vector2(360.0, ARENA_CENTER.y + _rng.randf_range(-10.0, 30.0))]
			"east_upper":
				var euy: float = _rng.randf_range(135.0, 215.0)
				var eumid_y: float = clampf(euy + _rng.randf_range(-28.0, 28.0), 115.0, 240.0)
				spawn_pt = Vector2(1058.0, euy)
				pts = [Vector2(1180.0, euy), spawn_pt, Vector2(780.0, eumid_y), Vector2(600.0, ARENA_CENTER.y + _rng.randf_range(-25.0, 10.0))]
			"east_lower":
				var ey: float = _rng.randf_range(295.0, 390.0)
				var emid_y: float = clampf(ey + _rng.randf_range(-28.0, 28.0), 265.0, 415.0)
				spawn_pt = Vector2(1058.0, ey)
				pts = [Vector2(1180.0, ey), spawn_pt, Vector2(780.0, emid_y), Vector2(600.0, ARENA_CENTER.y + _rng.randf_range(-10.0, 30.0))]
			"north_west":
				var nx: float = _rng.randf_range(185.0, 390.0) if _rng.randf() < 0.5 else _rng.randf_range(570.0, 775.0)
				var nmid_x: float = clampf(nx + _rng.randf_range(-34.0, 34.0), 175.0, 785.0)
				spawn_pt = Vector2(nx, -18.0)
				pts = [Vector2(nx, -110.0), spawn_pt, Vector2(nmid_x, 152.0), Vector2(ARENA_CENTER.x + _rng.randf_range(-38.0, 38.0), 208.0)]
			"south_east":
				var sx: float = _rng.randf_range(185.0, 775.0)
				var smid_x: float = clampf(sx + _rng.randf_range(-34.0, 34.0), 175.0, 785.0)
				spawn_pt = Vector2(sx, 594.0)
				pts = [Vector2(sx, 630.0), spawn_pt, Vector2(smid_x, 360.0), Vector2(ARENA_CENTER.x + _rng.randf_range(-38.0, 38.0), 292.0)]

		enemy_spawn_points.append(spawn_pt)
		_generated_paths.append(pts)


func _dist_to_polyline_iso(pos: Vector2, pts: Array) -> float:
	var best: float = INF
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pos, a, b)
		var diff: Vector2 = pos - closest
		var d: float = Vector2(diff.x * 0.9, diff.y * 1.35).length()
		if d < best:
			best = d
	return best


func _dist_to_paths_iso(pos: Vector2) -> float:
	var best: float = INF
	for path in _generated_paths:
		best = minf(best, _dist_to_polyline_iso(pos, path as Array))
	return best


func is_point_on_gate_path(pos: Vector2, gate_id: String, max_dist: float = 92.0) -> bool:
	if not _is_castle_mode:
		return _dist_to_paths_iso(pos) <= max_dist
	if gate_id == "":
		return _dist_to_paths_iso(pos) <= max_dist
	var g := get_gate_by_id(gate_id)
	if g.is_empty():
		return false
	for b_var in g.get("branches", []):
		if b_var is Dictionary and _dist_to_polyline_iso(pos, b_var.get("road_pts", [])) <= max_dist:
			return true
	return false


func clamp_point_to_gate_path(pos: Vector2, gate_id: String, max_dist: float = 92.0) -> Vector2:
	var best_pt := pos
	var best_d := INF
	var polylines: Array = []
	if _is_castle_mode and gate_id != "":
		var g := get_gate_by_id(gate_id)
		for b_var in g.get("branches", []):
			if b_var is Dictionary:
				polylines.append(b_var.get("road_pts", []))
	else:
		polylines = _generated_paths
	for pts in polylines:
		var arr: Array = pts
		for i in range(arr.size() - 1):
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pos, arr[i] as Vector2, arr[i + 1] as Vector2)
			var diff := pos - closest
			var d := Vector2(diff.x * 0.9, diff.y * 1.35).length()
			if d < best_d:
				best_d = d
				best_pt = closest
	if best_d <= max_dist or best_d == INF:
		return pos
	var away := pos - best_pt
	var dir := away.normalized() if away.length() > 0.01 else Vector2.ZERO
	return best_pt + dir * (max_dist * 0.95)


func _populate_castle_forest_props() -> void:
	_tree_occluders.clear()
	_tree_grid.clear()
	_faded_tree_indices.clear()
	_obstacle_entries.clear()
	var props_root: Node = get_node_or_null("../Entities/MapProps")
	if props_root == null:
		return
	for child in props_root.get_children():
		child.queue_free()

	# Flanking stone braziers & royal banners just outside each bridgehead entrance
	for g in _castle_gates:
		var bridge_out: Vector2 = g["bridge_outer"]
		var gate_anc: Vector2 = g["gate_anchor"]
		var dir := (bridge_out - gate_anc).normalized()
		var perp := Vector2(-dir.y, dir.x)
		_spawn_prop_node(props_root, "iso_brazier", bridge_out + perp * 38.0 + dir * 10.0)
		_spawn_prop_node(props_root, "iso_brazier", bridge_out - perp * 38.0 + dir * 10.0)
		_spawn_prop_node(props_root, "iso_banner", bridge_out + perp * 52.0 - dir * 8.0)
		_spawn_prop_node(props_root, "iso_banner", bridge_out - perp * 52.0 - dir * 8.0)

	# Very dense outer medieval forest borders & outer roadside woods (500+ lush overlapping trees)
	var tree_kinds: Array[String] = ["iso_tree_cluster", "iso_tree_oak", "iso_tree_pine"]
	var placed_trees: Array[Vector2] = []

	var try_place_tree := func(candidate: Vector2, min_gap: float, road_clear: float, moat_pad: float) -> bool:
		if candidate.x < -215.0 or candidate.x > 2615.0 or candidate.y < -125.0 or candidate.y > 1445.0:
			return false
		if _moat_shape_distance(candidate - MOAT_CENTER) <= (MOAT_BANK_OUT_D + moat_pad):
			return false
		if _is_in_any_gate_plaza(candidate, 42.0):
			return false
		var d_path := _dist_to_paths_iso(candidate)
		if d_path <= road_clear:
			return false
		for prev in placed_trees:
			if prev.distance_to(candidate) < min_gap:
				return false
		placed_trees.append(candidate)
		var near_play := d_path < 115.0 and candidate.x > 160.0 and candidate.x < 2240.0 and candidate.y > 120.0 and candidate.y < 1180.0
		_spawn_prop_node(props_root, tree_kinds[_rng.randi() % tree_kinds.size()], candidate, near_play)
		return true

	# 1. Thick deep northern woodland behind & flanking the castle (y: -120 .. 255)
	for _attempt in range(1200):
		if placed_trees.size() >= 195:
			break
		var tx := _rng.randf_range(-210.0, 2610.0)
		var ty := _rng.randf_range(-120.0, 255.0)
		try_place_tree.call(Vector2(tx, ty), 26.0, 48.0, 28.0)

	# 2. Dense continuous West, East, and South forest walls framing the castle countryside
	for _attempt in range(1800):
		if placed_trees.size() >= 475:
			break
		var edge := _rng.randi() % 3
		var candidate := Vector2.ZERO
		match edge:
			0: # Deep West forest belt
				candidate = Vector2(_rng.randf_range(-210.0, 520.0), _rng.randf_range(220.0, 1435.0))
			1: # Deep East forest belt
				candidate = Vector2(_rng.randf_range(1880.0, 2610.0), _rng.randf_range(220.0, 1435.0))
			2: # Deep Southern forest wall
				candidate = Vector2(_rng.randf_range(-180.0, 2580.0), _rng.randf_range(935.0, 1440.0))
		try_place_tree.call(candidate, 28.0, 48.0, 38.0)

	# 3. Bundled woodland groves lining both sides of outer road branches (away from castle clearing)
	for path_arr in _generated_paths:
		var pts: Array = path_arr
		if pts.size() < 3:
			continue
		for seg_i in range(mini(pts.size() - 2, 3)):
			var seg_a: Vector2 = pts[seg_i]
			var seg_b: Vector2 = pts[seg_i + 1]
			var seg_dir := (seg_b - seg_a).normalized()
			var perp := Vector2(-seg_dir.y, seg_dir.x)
			for side: float in [-1.0, 1.0]:
				var grove_center: Vector2 = seg_a.lerp(seg_b, _rng.randf_range(0.20, 0.85)) + perp * (side * _rng.randf_range(68.0, 118.0))
				for _k in range(8):
					var jitter := Vector2(_rng.randf_range(-52.0, 52.0), _rng.randf_range(-34.0, 34.0))
					try_place_tree.call(grove_center + jitter, 27.0, 46.0, 82.0)

	# 4. Mid-field scenic tree pockets framing upper-mid West & East hills cleanly away from plazas
	for _attempt in range(280):
		if placed_trees.size() >= 560:
			break
		var side_x := _rng.randf_range(440.0, 740.0) if _rng.randf() < 0.5 else _rng.randf_range(1660.0, 1960.0)
		var side_y := _rng.randf_range(240.0, 490.0)
		try_place_tree.call(Vector2(side_x, side_y), 32.0, 52.0, 56.0)

	# 5. Bushes clustered along outer forest skirts & road shoulders
	var placed_bushes: Array[Vector2] = []
	for _attempt in range(360):
		if placed_bushes.size() >= 54:
			break
		var cand := Vector2(_rng.randf_range(160.0, 2240.0), _rng.randf_range(220.0, 1200.0))
		if _moat_shape_distance(cand - MOAT_CENTER) <= (MOAT_BANK_OUT_D + 16.0) or _is_in_any_gate_plaza(cand, 26.0):
			continue
		var d_road := _dist_to_paths_iso(cand)
		if d_road < 34.0 or d_road > 240.0:
			continue
		var near_tree := false
		for tp in placed_trees:
			if tp.distance_to(cand) < 24.0:
				near_tree = true
				break
		if near_tree:
			continue
		var near_bush := false
		for bp in placed_bushes:
			if bp.distance_to(cand) < 46.0:
				near_bush = true
				break
		if near_bush:
			continue
		placed_bushes.append(cand)
		_spawn_prop_node(props_root, "iso_bush", cand, true)

	# 6. Wind-swaying small meadow grass & wildflower tufts across open sunlit grass (zero collision)
	var tuft_kinds: Array[String] = ["iso_grass_tuft", "iso_grass_tuft", "iso_wildflower_tuft"]
	var placed_tufts: Array[Vector2] = []
	for _attempt in range(620):
		if placed_tufts.size() >= 112:
			break
		var cand := Vector2(_rng.randf_range(140.0, 2260.0), _rng.randf_range(220.0, 1180.0))
		if _moat_shape_distance(cand - MOAT_CENTER) <= (MOAT_BANK_OUT_D + 8.0):
			continue
		if _is_in_any_gate_plaza(cand, 10.0) or _dist_to_paths_iso(cand) <= 32.0:
			continue
		var too_close := false
		for pt in placed_tufts:
			if pt.distance_to(cand) < 38.0:
				too_close = true
				break
		if too_close:
			continue
		placed_tufts.append(cand)
		_spawn_prop_node(props_root, tuft_kinds[_rng.randi() % tuft_kinds.size()], cand, false)

	# Subtle stone landmarks framing outer clearings
	var stone_spots: Array[Vector2] = [
		Vector2(690.0, 310.0),
		Vector2(1710.0, 310.0),
		Vector2(1200.0, 825.0),
	]
	for sp in stone_spots:
		if not _is_in_any_gate_plaza(sp, 32.0) and _dist_to_paths_iso(sp) > 48.0:
			_spawn_prop_node(props_root, "iso_stone_pillar" if _rng.randf() < 0.5 else "iso_rune_obelisk", sp)


func _populate_classic_props() -> void:
	_obstacle_entries.clear()
	var props_root: Node = get_node_or_null("../Entities/MapProps")
	if props_root == null:
		return
	for child in props_root.get_children():
		child.queue_free()

	var anchor_props: Array[Dictionary] = [
		{"kind": "iso_brazier", "pos": Vector2(288.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(288.0, 386.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 386.0)},
		{"kind": "iso_banner", "pos": Vector2(240.0, 160.0)},
		{"kind": "iso_banner", "pos": Vector2(720.0, 160.0)},
	]
	for item in anchor_props:
		var p_pos: Vector2 = item["pos"] as Vector2
		if _dist_to_paths_iso(p_pos) > 34.0:
			_spawn_prop_node(props_root, str(item["kind"]), p_pos)

	var perimeter_spots: Array[Vector2] = [
		Vector2(196.0, 118.0),
		Vector2(764.0, 118.0),
		Vector2(158.0, 198.0),
		Vector2(802.0, 198.0),
		Vector2(158.0, 336.0),
		Vector2(802.0, 336.0),
		Vector2(216.0, 412.0),
		Vector2(744.0, 412.0),
		Vector2(78.0, 128.0),
		Vector2(882.0, 128.0),
		Vector2(66.0, 260.0),
		Vector2(894.0, 260.0),
		Vector2(82.0, 416.0),
		Vector2(878.0, 416.0),
		Vector2(340.0, 96.0),
		Vector2(620.0, 96.0),
		Vector2(340.0, 444.0),
		Vector2(620.0, 444.0),
	]
	var outer_kinds: Array[String] = ["iso_stone_pillar", "iso_rune_obelisk", "iso_crate", "iso_banner"]
	for pos in perimeter_spots:
		if _rng.randf() < 0.72:
			var kind: String = outer_kinds[_rng.randi() % outer_kinds.size()]
			var jitter := Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-4.0, 4.0))
			var candidate: Vector2 = pos + jitter
			if _dist_to_paths_iso(candidate) > 34.0:
				_spawn_prop_node(props_root, kind, candidate)


func _spawn_prop_node(parent_node: Node, kind: String, world_pos: Vector2, add_collision: bool = true) -> void:
	var def: Dictionary = PROP_DEFS.get(kind, {})
	if def.is_empty():
		return

	var prop := Node2D.new()
	prop.position = world_pos
	var prop_scale: float = float(def.get("scale", 1.0))
	var prop_offset: Vector2 = def.get("offset", Vector2(0.0, -16.0))
	var sheet_path: String = str(def.get("sheet", ""))
	var anim_created: bool = false

	if sheet_path != "" and ResourceLoader.exists(sheet_path):
		var frame_count: int = int(def.get("frames", 7))
		var sf: SpriteFrames = _sprite_frames_cache.get(kind, null)
		if sf == null:
			var sheet := load(sheet_path) as Texture2D
			if sheet != null and frame_count > 1:
				sf = SpriteFrames.new()
				sf.add_animation("idle")
				sf.set_animation_speed("idle", float(def.get("fps", 9.0)))
				sf.set_animation_loop("idle", true)
				var fw := int(sheet.get_width() / frame_count)
				var fh := sheet.get_height()
				for i in range(frame_count):
					var atlas := AtlasTexture.new()
					atlas.atlas = sheet
					atlas.region = Rect2(i * fw, 0, fw, fh)
					sf.add_frame("idle", atlas)
				_sprite_frames_cache[kind] = sf
		if sf != null:
			var anim := AnimatedSprite2D.new()
			anim.sprite_frames = sf
			anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim.offset = prop_offset
			anim.scale = Vector2.ONE * prop_scale
			anim.z_index = int(def.get("z_index", 0))
			anim.play("idle")
			anim.frame = _rng.randi() % frame_count
			anim.speed_scale = _rng.randf_range(0.84, 1.16)
			prop.add_child(anim)
			anim_created = true

	if not anim_created:
		var tex_path: String = str(def.get("tex", ""))
		if not ResourceLoader.exists(tex_path):
			return
		var tex := load(tex_path) as Texture2D
		if tex == null:
			return
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.offset = prop_offset
		spr.scale = Vector2.ONE * prop_scale
		if bool(def.get("rune_pulse", false)):
			if _obelisk_rune_shader == null:
				_obelisk_rune_shader = Shader.new()
				_obelisk_rune_shader.code = """
shader_type canvas_item;
uniform float phase = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float rune_mask = step(0.15, c.b - c.r) * step(0.10, c.g - c.r * 0.6) * c.a;
	float pulse = 0.85 + 0.55 * sin(TIME * 3.0 + phase);
	c.rgb += vec3(0.10, 0.36, 0.50) * rune_mask * pulse;
	COLOR = c;
}
"""
			var mat := ShaderMaterial.new()
			mat.shader = _obelisk_rune_shader
			mat.set_shader_parameter("phase", _rng.randf_range(0.0, TAU))
			spr.material = mat
		elif bool(def.get("canopy_sway", false)):
			if _canopy_sway_shader == null:
				_canopy_sway_shader = Shader.new()
				_canopy_sway_shader.code = CANOPY_SWAY_SHADER
			# Pool shared ShaderMaterials across 8 phase buckets to keep tree draw calls batched.
			var p_bucket := posmod(int(roundf((world_pos.x * 0.012 + world_pos.y * 0.008) / (TAU / 8.0))), 8)
			var mat_key := "%s_%d" % [kind, p_bucket]
			var mat: ShaderMaterial = _tree_sway_mat_pool.get(mat_key, null)
			if mat == null:
				mat = ShaderMaterial.new()
				mat.shader = _canopy_sway_shader
				mat.set_shader_parameter("phase", float(p_bucket) * (TAU / 8.0))
				mat.set_shader_parameter("sway_amp", float(def.get("sway_amp", 0.022)))
				mat.set_shader_parameter("trunk_cutoff", float(def.get("trunk_cutoff", 0.72)))
				_tree_sway_mat_pool[mat_key] = mat
			spr.material = mat
			if kind.begins_with("iso_tree_"):
				var idx := _tree_occluders.size()
				_tree_occluders.append({ "spr": spr, "pos": world_pos })
				var cell := Vector2i(int(floor(world_pos.x / TREE_CELL_SIZE)), int(floor(world_pos.y / TREE_CELL_SIZE)))
				if not _tree_grid.has(cell):
					_tree_grid[cell] = []
				_tree_grid[cell].append(idx)
		prop.add_child(spr)

	var col_radius: float = float(def.get("radius", 10.0)) if add_collision else 0.0
	if kind.begins_with("iso_tree_") or kind == "iso_bush":
		col_radius = 0.0
	if col_radius > 0.0:
		_obstacle_entries.append({ "pos": world_pos, "radius": col_radius })
		prop.add_to_group("map_obstacles")
		prop.set_meta("obstacle_radius", col_radius)
		var body := StaticBody2D.new()
		body.add_to_group("map_prop_bodies")
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var cap := CapsuleShape2D.new()
		cap.radius = col_radius * 0.55
		cap.height = col_radius * 2.0
		col.shape = cap
		col.rotation = PI * 0.5
		body.add_child(col)
		prop.add_child(body)

	if bool(def.get("glow", false)):
		var glow := Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(12):
			var a: float = (TAU / 12.0) * i
			pts.append(Vector2(cos(a) * 18.0, sin(a) * 9.0))
		glow.polygon = pts
		glow.z_index = -2
		glow.color = Color(1.0, 0.62, 0.22, 0.24) if kind == "iso_brazier" else Color(0.25, 0.88, 1.0, 0.20)
		prop.add_child(glow)
		_animated_glows.append({
			"node": glow,
			"speed": _rng.randf_range(3.6, 5.8),
			"phase": _rng.randf_range(0.0, TAU),
		})

	if bool(def.get("motes", false)) or kind == "iso_rune_obelisk":
		var mote_col: Color = Color(0.35, 0.95, 1.0, 0.85) if kind == "iso_rune_obelisk" else (Color(0.95, 0.92, 0.72, 0.65) if kind == "iso_stone_pillar" else Color(0.85, 0.95, 0.55, 0.7))
		for m_i in range(2):
			var mote := ColorRect.new()
			mote.size = Vector2(2.0, 2.0)
			mote.color = mote_col
			mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var start_x: float = _rng.randf_range(-9.0, 9.0)
			var start_y: float = _rng.randf_range(-24.0, -8.0) if kind != "iso_crate" else _rng.randf_range(-16.0, -6.0)
			mote.position = Vector2(start_x, start_y)
			mote.modulate.a = 0.0
			prop.add_child(mote)
			var rise: float = _rng.randf_range(8.0, 14.0)
			var dur: float = _rng.randf_range(1.2, 1.9)
			_animated_motes.append({
				"node": mote,
				"base_y": start_y,
				"rise": rise,
				"speed": 1.0 / maxf(0.4, dur),
				"phase": _rng.randf_range(0.0, 1.0) + float(m_i) * 0.45,
			})

	parent_node.add_child(prop)
